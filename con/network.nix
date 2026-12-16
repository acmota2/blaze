{ config, ... }:
{
  networking = {
    networkmanager.enable = true;
    hostName = config.blaze.host.name;
  };
}
