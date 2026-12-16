{ colmena, inputs, lib, nixpkgs, ... }:

let
  system = "x86_64-linux";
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

  colmenaBuilder = hostname: config: {
    meta.nixpkgs = import nixpkgs { inherit system; };
    meta.specialArgs = { blaze.host.name = hostname; blaze.host.address = config.address; };
  };

  nixosBuilder = hostname: config:
    nixpkgs.lib.nixosSystem {
      inherit system;
      modules = [
        ./common.nix
        config.specificModules
      ];
    };
in
{
  colmenaHive = colmena.lib.makeHive (
    {
      meta.nixpkgs = import nixpkgs { inherit system; };
      meta.specialArgs = mkSystem colmenaBuilder;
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
