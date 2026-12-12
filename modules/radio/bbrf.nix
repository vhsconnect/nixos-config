{
  lib,
  config,
  pkgs,
  user,
  ...
}:
let
  cfg = config.services.bbrf-radio;

  # CLI controlling the always-on radio via mpv's IPC socket (fish).
  radioCli = pkgs.writeScriptBin "radio" (
    builtins.concatStringsSep "\n" [
      ''
        #! ${pkgs.fish}/bin/fish
        set -q SOCKET; or set SOCKET "$XDG_RUNTIME_DIR/radio.sock"
        set DEFAULT_STATION "${cfg.radioBroadcast}"
        set FAVORITES "${cfg.favoritesFile}"
        set JQ "${pkgs.jq}/bin/jq"
        set SOCAT "${pkgs.socat}/bin/socat"
        set SORT "${pkgs.coreutils}/bin/sort"
        set PY "${pkgs.python3.interpreter}"
        set FLOCK "${pkgs.util-linux}/bin/flock"
        set LN "${pkgs.coreutils}/bin/ln"
        set MV "${pkgs.coreutils}/bin/mv"
        set SLEEP "${pkgs.coreutils}/bin/sleep"
      ''
      (builtins.readFile ./radio-cli.fish)
    ]
  );

  # One of the two always-on mpv decks. $XDG_RUNTIME_DIR/radio.sock symlinks to
  # the live one; the other idles until radio-cli crossfades onto it.
  radioDeck = deck: {
    description = "bbrf always-on radio, deck ${deck} (mpv, IPC-controlled)";
    wantedBy = [ "default.target" ];
    wants = [ "pipewire.service" ];
    after = [ "pipewire.service" ];

    startLimitIntervalSec = 0; # restart forever, really "always on"

    serviceConfig = {
      Type = "simple";
      Restart = "always";
      RestartSec = "5s";
      MemoryMax = "400M";
      MemorySwapMax = 0;
      CPUQuota = "50%";
      TimeoutStopSec = "5s";
    };

    script = ''
      live="$XDG_RUNTIME_DIR/radio.sock"
      state="$XDG_RUNTIME_DIR/radio.station"

      ${lib.optionalString (deck == "a") ''
        [ -L "$live" ] || ${pkgs.coreutils}/bin/ln -sfn radio-a.sock "$live"
      ''}

      url=""
      if [ "$(${pkgs.coreutils}/bin/readlink "$live")" = "radio-${deck}.sock" ]; then
        # read once, here: edits to the file apply on the next restart
        until [ -r "${cfg.favoritesFile}" ]; do
          echo "Waiting for favorites file ${cfg.favoritesFile}..."
          ${pkgs.coreutils}/bin/sleep 2
        done
        favorites=$(${pkgs.coreutils}/bin/cat "${cfg.favoritesFile}")

        resolve() {
          ${pkgs.jq}/bin/jq -e -r --arg NAME "$1" 'first(.[] | select(.name == $NAME) | .url)' <<< "$favorites"
        }

        name=$(${pkgs.coreutils}/bin/cat "$state" 2>/dev/null || true)
        if [ -z "$name" ] || ! url=$(resolve "$name"); then
          name="${cfg.radioBroadcast}"
          url=$(resolve "$name")
          echo "$name" > "$state"
        fi
      fi

      exec ${pkgs.mpv}/bin/mpv \
        --no-video \
        --ytdl=no \
        --ao=pipewire \
        --stream-lavf-o=reconnect=1,reconnect_streamed=1,reconnect_on_network_error=1,reconnect_delay_max=30 \
        --idle=yes \
        --volume=0 \
        --cache-secs=10 \
        --audio-client-name=bbrf-radio-${deck} \
        --msg-level=all=error \
        --script=${./radio-deck.lua} \
        --input-ipc-server="$XDG_RUNTIME_DIR/radio-${deck}.sock" \
        ''${url:+"$url"}
    '';
  };
in
{

  options.services.bbrf-radio = with lib; {

    enable = mkEnableOption ''
      Enable bbrf
    '';

    withNginxProxy = mkOption {
      type = types.bool;
      default = false;
      description = "Proxy bbrf through an Nginx reverse proxy";
    };

    radioBroadcast = mkOption {
      type = types.str;
      description = "Always on radio";
    };

    favoritesFile = mkOption {
      type = types.str;
      default = "/home/common/Folder/bbrf/favorites.json";
      example = "/etc/radio/favorites.json";
      description = ''
        JSON file holding the favorite stations: an array of
        { stationuuid, url, name, countrycode, bitrate }, as bbrf's
        GET /favorites returns. Read once when a deck starts (edits apply
        on the next restart) and by each radio(1) invocation. $HOME is expanded.
      '';
    };

    role = mkOption {
      type = types.str;
      description = "role: all, ingest or hub";
    };

    node = mkOption {
      type = types.str;
      description = "Can be either hub, ingest or ingest-<suffix>";
    };

    enableApiAccess = mkOption {
      type = types.bool;
      description = "Run the bandit server on this node";
    };

    user = mkOption {
      type = types.str;
      default = "vhs";
      description = "User account under which bbrf and the always-on radio run";
    };

    port = mkOption {
      type = types.int;
      default = 8898;
      description = "Port the bbrf service listens on";
    };

  };

  config = lib.mkMerge [
    {
      networking.firewall.allowedTCPPorts =
        let
          ports = if cfg.withNginxProxy then [ 80 ] else [ ];
        in
        ports;
      services.nginx = {
        enable = cfg.withNginxProxy;
        virtualHosts = {
          localhost = {
            default = true;
            forceSSL = false;
            enableACME = false;
            locations."/" = {
              proxyPass = "http://localhost:${toString cfg.port}";
            };
          };
        };
      };
    }
    {
      services.bbrf = {
        enable = true;
        user = cfg.user;
        port = cfg.port;
        node = cfg.node;
        role = cfg.role;
        openFirewall = cfg.role != "ingest";
        distribution.openFirewall = cfg.role == "hub";
        nodes = [
          {
            name = "ingest";
            address = "192.168.50.178";
          }
          {
            name = "hub";
            address = "192.168.50.121";
          }
          {
            name = "ingest-19";
            address = "192.168.50.19";
          }
        ];
        secrets = ./secrets;
        settings = {
          # components
          BBRF_API = cfg.enableApiAccess;
          BBRF_INGESTER = cfg.role != "hub";
          LOG_LEVEL = "info";

          # database
          JOURNAL_MODE = "delete";
          DB_POOL_SIZE = 5;
          DB_CACHE_KB = 8000;

          # api
          ITEMS_PER_PAGE = 1000;
          TRACKS_PER_PAGE = 200;
          FADER_VALUE = 20;

          # sync, ingest -> hub
          SYNC_INTERVAL_HOURS = 24;

          # ingester
          FULL_SYNC_HOURS = 168;
          PRUNE_HOURS = 24;
          RETENTION_DAYS = 365;
          REPORT_SECONDS = 10;
          POLL_LIMIT = 1000;
          CHANGES_POLL_MINUTES = 10;
          CLICKS_POLL_MINUTES = 360;
          WORK_SLOTS = 56;
          EMPTY_MINUTES = 60;

          TRACK_STRATEGY = "full-sweep";
          TRACK_CYCLE_MINUTES = 1;
          WAVE_DEADLINE_SECONDS = 60;
          WAVE_MAX_STATIONS = 10000;
          LOG_NETWORK_STATS = false;
          SWEEP_CYCLE_MINUTES = 60;
          SWEEP_RETRIES_PER_WAVE = 500;

          # artist credits, resolved through MusicBrainz
          ARTIST_RESOLVE_MINUTES = 10;
          ARTIST_RESOLVE_BATCH = 300;

          # external services
          MUSICBRAINZ_BASE_URL = "https://musicbrainz.org/ws/2";
          MUSICBRAINZ_INTERVAL_MS = 1200;
        };
      };
    }
    {
      users.users.${cfg.user}.linger = lib.mkDefault true;

      systemd.user.services = lib.listToAttrs (
        map (deck: lib.nameValuePair "radio-${deck}" (radioDeck deck)) [
          "a"
          "b"
        ]
      );

      environment.systemPackages = [ radioCli ];
    }
  ];
}
