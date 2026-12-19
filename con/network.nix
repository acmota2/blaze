{ config, ... }:
{
  networking = {
    networkmanager.enable = true;
    hostName = config.nether.host.name;
  };
}
