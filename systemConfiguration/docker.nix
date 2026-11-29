{ ... }:
{
  virtualisation.docker.enable = true;
  virtualisation.docker.daemon.settings = {
    "default-address-pools" = [
      {
        base = "10.10.0.0/16";
        size = 24;
      }
    ];
    "default-ulimits" = {
      nofile = {
        Name = "nofile";
        Soft = 65535;
        Hard = 65535;
      };
    };
  };
}
