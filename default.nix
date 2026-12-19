{ config, pkgs, ... }:
{
  imports = [
    { system.stateVersion = "26.11"; }
    ./options.nix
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
    config.nether.neovim
    unzip
    wget
    zip
    zsh
  ];
}
