{ ... }:

{
  nether = {
    host = {
      name = "net-control";
    };

    ingress.routes = {
      git = {
        host = "192.168.1.11";
        port = 3000;
      };
      infisical = {
        host = "192.168.1.10";
        port = 8080;
      };
      omv = {
        host = "192.168.1.2";
        port = 80;
      };
      pelican = {
        host = "192.168.1.6";
        port = 80;
      };
      pi-hole = {
        host = "127.0.0.1";
        port = 8080;
        websockets = false;
      };
      pve-apps = {
        host = "192.168.1.222";
        port = 8006;
        tls = true;
        tlsVerify = false;
      };
      pve-infra = {
        host = "192.168.1.223";
        port = 8006;
        tls = true;
        tlsVerify = false;
      };
      wg = {
        host = "192.168.1.3";
        port = 10086;
      };
    };

    users = {
      net = { description = "Network user"; };
      deploy = { description = "Deploy user"; isDeploy = true; };
    };
  };

  imports = [
    ../../disks/disko
    ../../networking/acme
    ../../networking/nginx
    ../../networking/pi-hole
    ./hardware.nix
  ];
}
