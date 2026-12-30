{
  lib,
  config,
  ...
}:
let
  cfg = config.gitea;
in
{

  options.gitea = with lib; {

    enable = mkEnableOption ''
      Enable Gitea, reachable on the local network
    '';

    host = mkOption {
      type = types.str;
      example = "192.168.50.10";
      description = "IP or hostname other machines use to reach this host; used for links and clone URLs";
    };

    port = mkOption {
      type = types.port;
      default = 3340;
      description = "HTTP port for the web UI and API";
    };

    domain = mkOption {
      type = types.nullOr types.str;
      default = null;
      example = "git.arpa";
      description = "Name served by an nginx vhost on port 80; becomes the URL in links and clone URLs. Clients must resolve it to this host";
    };

    stateDir = mkOption {
      type = types.str;
      default = "/var/lib/gitea";
      description = "Where repositories, LFS objects and the sqlite database live";
    };

    openFirewall = mkOption {
      type = types.bool;
      default = true;
      description = "Open the HTTP port (and built-in SSH port when used) on all interfaces";
    };

    allowRegistration = mkOption {
      type = types.bool;
      default = false;
      description = "Allow self sign-up from the web UI";
    };

    ssh = {
      builtinServer = mkOption {
        type = types.bool;
        default = false;
        description = "Use Gitea's own SSH server instead of the host's openssh";
      };

      port = mkOption {
        type = types.port;
        default = 2222;
        description = "Port for Gitea's built-in SSH server; ignored when using the host's openssh";
      };
    };
  };

  config = lib.mkIf cfg.enable {

    assertions = [
      {
        assertion = cfg.ssh.builtinServer || config.services.openssh.enable;
        message = "gitea: git over SSH needs services.openssh.enable on this host, or set gitea.ssh.builtinServer = true";
      }
    ];

    services.gitea = {
      enable = true;
      user = "gitea";
      group = "gitea";
      stateDir = cfg.stateDir;
      repositoryRoot = "${cfg.stateDir}/repositories";

      database = {
        type = "sqlite3";
        path = "${cfg.stateDir}/data/gitea.db";
        createDatabase = true;
      };

      lfs = {
        enable = true;
        contentDir = "${cfg.stateDir}/data/lfs";
      };

      settings = {
        server = {
          PROTOCOL = "http";
          HTTP_ADDR = "0.0.0.0";
          HTTP_PORT = cfg.port;
          ROOT_URL =
            if cfg.domain != null then
              "http://${cfg.domain}/"
            else
              "http://${cfg.host}:${toString cfg.port}/";
          DISABLE_SSH = false;
          START_SSH_SERVER = cfg.ssh.builtinServer;
          SSH_PORT = if cfg.ssh.builtinServer then cfg.ssh.port else 22;
        }
        // lib.optionalAttrs cfg.ssh.builtinServer {
          SSH_LISTEN_PORT = cfg.ssh.port;
        };
        service.DISABLE_REGISTRATION = !cfg.allowRegistration;
        session.COOKIE_SECURE = false;
        # Chroma has no LFE lexer; map .lfe to Common Lisp (linguist highlights
        # LFE as source.lisp too). Covers file view, diff and blame.
        "highlight.mapping" = {
          ".lfe" = "Common Lisp";
        };
      };
    };

    services.nginx = lib.mkIf (cfg.domain != null) {
      enable = true;
      virtualHosts.${cfg.domain} = {
        forceSSL = false;
        enableACME = false;
        # nginx's 1M default rejects larger git pushes over HTTP and LFS uploads
        extraConfig = ''
          client_max_body_size 512M;
        '';
        locations."/" = {
          proxyPass = "http://127.0.0.1:${toString cfg.port}";
          recommendedProxySettings = true;
        };
      };
    };

    networking.firewall.allowedTCPPorts = lib.mkIf cfg.openFirewall (
      [ cfg.port ]
      ++ lib.optional (cfg.domain != null) 80
      ++ lib.optional cfg.ssh.builtinServer cfg.ssh.port
    );
  };
}
