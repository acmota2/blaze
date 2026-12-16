{ lib, ... }:

{
  imports = [
    ./options.nix
    ../default.nix
    ../users
  ];
}
