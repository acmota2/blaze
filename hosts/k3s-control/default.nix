{ pkgs, ... }:

{
  blaze = {
    host = {
      name = "k3s-control";
      domain = "hosts.voldemota.xyz";
      address = "k3s-control.hosts.voldemota.xyz";
      tags = [ "k8s" ];
    };
    users = {
      k8s = { description = "Kubernetes user"; };
      deploy = { description = "Deploy user"; isDeploy = true; };
    };
  };

  imports = [
    ../../disks/disko/k3s-control.nix
    ../../disks/iscsi
    ../../disks/nfs
    ../../k3s/control-plane.nix
    ../../k3s
    ./hardware.nix
  ];
}
