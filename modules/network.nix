{ config, lib, ... }:
let
  cfg = config.network;
  public = cfg.profile == "public";

  removeForwardRules = ''
    ip46tables -t mangle -D FORWARD -j public-forward 2> /dev/null || true
    ip46tables -t mangle -F public-forward 2> /dev/null || true
    ip46tables -t mangle -X public-forward 2> /dev/null || true
  '';
in
{
  options.network.profile = lib.mkOption {
    type = lib.types.enum [
      "home"
      "public"
    ];
    default = "home";
    description = "How much the machine trusts the network it is on: home keeps the configured open ports, public closes every inbound port.";
  };

  config = lib.mkMerge [
    {
      environment.etc.network-profile.text = "${cfg.profile}\n";
      networking.firewall.extraStopCommands = removeForwardRules;
      services.syncthing.settings.options.localAnnounceEnabled = !public;
    }

    (lib.mkIf public {
      networking.firewall = {
        enable = lib.mkForce true;
        allowedTCPPorts = lib.mkForce [ ];
        allowedUDPPorts = lib.mkForce [ ];
        allowedTCPPortRanges = lib.mkForce [ ];
        allowedUDPPortRanges = lib.mkForce [ ];
        interfaces = lib.mkForce { };
        allowPing = lib.mkForce false;

        # docker's published ports are forwarded, so the port lists above don't cover them
        extraCommands = ''
          ip46tables -t mangle -N public-forward
          for iface in wl+ ww+ en+ eth+ usb+; do
            ip46tables -t mangle -A public-forward -i "$iface" -m conntrack --ctstate NEW -j DROP
          done
          ip46tables -t mangle -A FORWARD -j public-forward
        '';
      };

      services.openssh.enable = lib.mkForce false;

      services.resolved.settings.Resolve = {
        DNS = lib.mkForce [
          "1.1.1.1#one.one.one.one"
          "9.9.9.9#dns.quad9.net"
          "2606:4700:4700::1111#one.one.one.one"
          "2620:fe::fe#dns.quad9.net"
        ];
        DNSOverTLS = lib.mkForce true;
        LLMNR = lib.mkForce false;
        MulticastDNS = lib.mkForce false;
      };
    })
  ];
}
