{ config, lib, ... }:
let
  inherit (config.nether) ingress;

  hosts = {
    a = {
      "nether" = {
        "git" = "192.168.1.11";
        "k3s-control" = "192.168.1.9";
        "net-control" = "192.168.1.4";
        "nfs" = "192.168.1.2";
        "wings" = "192.168.1.7";
      };

      "." = {
        "mc" = "192.168.1.7";
      };

      "svc" = {
        "nfs" = "192.168.1.2";
      };
    };
  };
  inherit (hosts) a;
  topHost = "voldemota.xyz";
  mkFqdn =
    base: record: if base == "." then "${record}.${topHost}" else "${record}.${base}.${topHost}";
in
{
  # sops.secrets = {
  #   pihole-pwhash = {
  #     sopsFile = ../../secrets/pihole.yaml;
  #     format = "yaml";
  #     key = "pwhash";
  #   };

  #   pihole-app-pwhash = {
  #     sopsFile = ../../secrets/pihole.yaml;
  #     format = "yaml";
  #     key = "app_pwhash";
  #   };
  # };

  services = {
    pihole-web = {
      enable = true;
      hostName = "pi-hole.${ingress.domain}";
      ports = [ "8080o" ];
    };

    pihole-ftl = {
      enable = true;

      openFirewallDNS = true;
      queryLogDeleter.enable = true;

      settings = {
        dhcp.active = false;
        domain = topHost;
        domainNeeded = true;
        expandHosts = true;

        dns = {
          hosts = lib.concatLists (
            lib.mapAttrsToList (
              base: records: lib.mapAttrsToList (record: ip: "${ip} ${mkFqdn base record}") records
            ) a
          );

          upstreams = [
            "1.1.1.1"
            "1.0.0.1"
          ];
        };

        misc = {
          dnsmasq_lines = [
            "address=/${ingress.domain}/${ingress.address}"
          ];
          # external-dns writes records via the Pi-hole API.
          readOnly = false;
        };
      };
    };

    resolved.settings.Resolve = {
      DNSStubListener = false;
      MulticastDNS = false;
    };
  };
}
