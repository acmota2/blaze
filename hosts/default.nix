{ colmena, inputs, lib, nixpkgs, ... }:

let
  system = "x86_64-linux";
  neovimPkg = inputs.dot-nix-neovim.packages.${system}.default;

  systems = {
    k3s-control = {
      specificModules = [
        ./k3s-control
      ];
    };

    net-control = {
      specificModules = [
        ./net-control
      ];
    };
  };

  mkSystem = format: lib.mapAttrs format systems;

  colmenaSpecialArgs = hostname: config:
    { blaze.host.name = hostname; blaze.host.address = config.address; };

  nixosBuilder = hostname: config:
    nixpkgs.lib.nixosSystem {
      inherit system;
      specialArgs = { inherit inputs; };
      modules = [
        ./common.nix
        config.specificModules
        { config.blaze.neovim = neovimPkg; }
      ];
    };
in
{
  colmenaHive = colmena.lib.makeHive (
    {
      meta = {
        nixpkgs = import nixpkgs { inherit system; };
        specialArgs = mkSystem colmenaSpecialArgs;
      };
    }
    // mkSystem (
      hostname: config: {
        imports = config.specificModules;
        deployment = {
          targetUser = "deploy";
          targetHost = config.address;
          buildOnTarget = true;
          privilegeEscalationCommand = [
            "sudo"
            "-H"
            "--"
          ];
        };
      }
    )
  );

  nixosConfigurations = mkSystem nixosBuilder;
}
