{ ... }:

{
  blaze = {
    host = {
      name = "net-control";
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
