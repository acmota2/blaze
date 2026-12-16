{ colmena, inputs, lib, nixpkgs, ... }:

let
  system = "x86_64-linux";
  neovimPkg = inputs.dot-nix-neovim.packages.${system}.default;

  # Host-specific module directories, discovered statically so flake
  # path-copying works (no dynamic `./. + "/${name}"`).
  specificModules = {
    k3s-control = ./k3s-control;
    net-control = ./net-control;
  };

  # Shared modules + the neovim package, identical for NixOS and Colmena.
  commonModules = [
    ./common.nix
    { blaze.neovim = neovimPkg; }
  ];

  mkNixos = name: _:
    nixpkgs.lib.nixosSystem {
      inherit system;
      specialArgs = { inherit inputs; };
      modules = commonModules ++ [ specificModules.${name} ];
    };

  # A Colmena node: imports the host module dir, exports deployment settings.
  # `targetHost` is read from the host's own `blaze.host.address` option.
  mkColmenaNode = name: { config, ... }: {
    imports = [ specificModules.${name} ];
    deployment.targetHost = config.blaze.host.address;
  };
in
{
  nixosConfigurations = lib.mapAttrs mkNixos specificModules;

  colmenaHive = colmena.lib.makeHive {
    meta = {
      nixpkgs = import nixpkgs { inherit system; };
      # A single attrset applied to every node (NOT a per-host map).
      specialArgs = { inherit inputs; };
    };

    defaults = {
      imports = [ ./common.nix ];
      blaze.neovim = neovimPkg;
      deployment = {
        targetUser = "deploy";
        buildOnTarget = true;
        privilegeEscalationCommand = [
          "sudo"
          "-H"
          "--"
        ];
      };
    };

    k3s-control = mkColmenaNode "k3s-control";
    net-control = mkColmenaNode "net-control";
  };
}
