{ pkgs, ... }:

{
  blaze = {
    host = {
      name = "net-control";
      domain = "hosts.voldemota.xyz";
      address = "net-control.hosts.voldemota.xyz";
    };
    users = {
      net = { description = "Network user"; };
      deploy = { description = "Deploy user"; isDeploy = true; };
    };
  };

  imports = [
    ../../disks/disko
    ../../networking/nginx
    ../../networking/pi-hole
    ./hardware.nix
  ];
}
