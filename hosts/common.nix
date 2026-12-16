{ inputs, pkgs, ... }:

{
  imports = [
    ./options.nix
    ../default.nix
    ../users
    # Wrap sops module to pass inputs (it expects inputs, not the default module args)
    {
      imports = [
        (import ../sops/default.nix { inherit inputs; })
      ];
    }
  ];

  blaze = {
    neovim = inputs.dot-nix-neovim.packages.${pkgs.stdenv.hostPlatform.system}.default;
  };
}
