{ lib, ... }:

{
  options.nether = {
    ingress = {
      domain = lib.mkOption {
        type = lib.types.str;
        default = "home.voldemota.xyz";
        description = "Domain under which ingress routes are published.";
      };

      address = lib.mkOption {
        type = lib.types.str;
        default = "192.168.1.4";
        description = "Address the ingress wildcard DNS record points at.";
      };

      routes = lib.mkOption {
        type = lib.types.attrsOf (
          lib.types.submodule {
            options = {
              host = lib.mkOption {
                type = lib.types.str;
                description = "Backend host or address.";
              };

              port = lib.mkOption {
                type = lib.types.port;
                description = "Backend port.";
              };

              tls = lib.mkOption {
                type = lib.types.bool;
                default = false;
                description = "Connect to the backend over HTTPS.";
              };

              tlsVerify = lib.mkOption {
                type = lib.types.bool;
                default = true;
                description = "Verify the backend TLS certificate.";
              };

              websockets = lib.mkOption {
                type = lib.types.bool;
                default = true;
                description = "Proxy WebSocket upgrades.";
              };
            };
          }
        );
        default = { };
        description = "Routes published as <name>.<domain>.";
      };
    };

    acme = {
      group = lib.mkOption {
        type = lib.types.str;
        default = "nginx";
        description = "Group that can read issued certificates.";
      };

      reloadServices = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ "nginx" ];
        description = "Services restarted after certificate renewal.";
      };
    };
  };
}
