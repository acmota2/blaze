{ config, pkgs, ... }:
{
  services.k3s = {
    role = "server";
    enable = true;

    # TODO: upgrade to 1.36 when migrating homelab
    package = pkgs.k3s_1_35;

    extraFlags = [
      "--bind-address 0.0.0.0"
      "--disable-cloud-controller"
      "--disable local-storage"
      "--disable servicelb"
      "--disable traefik"
      "--tls-san=${config.nether.host.address}"
    ];
  };

  networking.firewall = {
    enable = true;
    allowedTCPPorts = [ 6443 ];
  };

  systemd = {
    network.wait-online.enable = true;

    services.k3s = {
      after = [
        "network-online.target"
        "local-fs.target"
      ];
      wants = [
        "network-online.target"
      ];
      serviceConfig = {
        TimeoutStopSec = "2min";
        KillSignal = "SIGTERM";
        ExecStartPre = "/run/current-system/sw/bin/sleep 10";
      };
    };
  };
}
