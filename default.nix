{ config, pkgs, ... }:
{
  imports = [
    { system.stateVersion = "26.05"; }
    ./boot/default.nix
    ./con/default.nix
    ./localization/default.nix
    ./sops/default.nix
  ];

  environment.systemPackages = with pkgs; [
    btop
    coreutils-full
    curl
    file
    git
    # Use blaze.neovim if set, otherwise fall back to pkgs.neovim
    config.blaze.neovim
    unzip
    wget
    zip
    zsh
  ];
}
