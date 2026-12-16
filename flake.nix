{
  description = "NixOS VM server configuration";

  inputs = {
    colmena = {
      url = "github:zhaofengli/colmena/main";
      inputs.nixpkgs.follows = "unstable";
    };
    disko.url = "github:nix-community/disko";
    dot-nix-neovim.url = "github:acmota2/dot-nix-neovim";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixos-anywhere.url = "github:nix-community/nixos-anywhere";
    sops-nix.url = "github:Mic92/sops-nix";
    unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = {
    colmena,
    dot-nix-neovim,
    nixos-anywhere,
    nixpkgs,
    ...
  }@inputs:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      lib = nixpkgs.lib;
    in
    {
      # Colmena + NixOS
      colmenaHive = import ./hosts {
        inherit colmena inputs lib nixpkgs;
      };
      nixosConfigurations = import ./hosts {
        inherit colmena inputs lib nixpkgs;
      };

      # Shell
      devShells.${system}.default = pkgs.mkShell {
        packages = with pkgs; [
          age
          colmena.packages.${system}.colmena
          just
          nixos-anywhere.packages.${system}.default
          openssl
          ssh-to-age
          sops
        ];
      };
    };
}
