{ lib, ... }:
{
  specialisation.public-wifi.configuration.network.profile = lib.mkForce "public";
}
