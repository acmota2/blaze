{ config, lib, ... }:
let
  inherit (config.nether) ingress;

  mkRoute = route:
    let
      scheme = if route.tls then "https" else "http";
    in
    {
      forceSSL = true;
      useACMEHost = ingress.domain;
      locations."/" =
        {
          proxyPass = "${scheme}://${route.host}:${toString route.port}";
          proxyWebsockets = route.websockets;
        }
        // lib.optionalAttrs (route.tls && !route.tlsVerify) {
          extraConfig = "proxy_ssl_verify off;";
        };
    };
in
{
  networking.firewall = {
    enable = true;
    allowedTCPPorts = [
      80
      443
    ];
  };

  services.nginx = {
    enable = true;
    recommendedTlsSettings = true;
    recommendedProxySettings = true;

    virtualHosts =
      lib.mapAttrs' (
        name: route: lib.nameValuePair "${name}.${ingress.domain}" (mkRoute route)
      ) ingress.routes
      // {
        "_" = {
          default = true;
          rejectSSL = true;
          locations."/" = {
            return = "444";
          };
        };
      };
  };
}
