{ config, pkgs, ... }:
let
  lib = pkgs.lib;
  users = config.nether.users;
  # Generate with: mkpasswd -m yescrypt 'your_password'
  # Replace this hash with your desired password hash.
  adminPasswordHash = "$y$j9T$yuw/4Y4P8t7PoUw4768TM/$Td8NLkw96rff9Nt1fwkTGAeL1xRLTVyhOz0Rt1jiJY8";
in
{
  users = {
    mutableUsers = false;
    groups.deploy = { };
    users = lib.mapAttrs (
      name:
      {
        description,
        isDeploy ? false,
        hashedPassword ? null,
      }:
      let
        password =
          if isDeploy then
            null
          else if hashedPassword != null then
            hashedPassword
          else
            adminPasswordHash;
      in
      {
        inherit description password;
        shell = pkgs.bash;
        isNormalUser = true;
        extraGroups =
          if isDeploy then
            [ "deploy" ]
          else
            [
              "docker"
              "networkmanager"
              "podman"
              "wheel"
            ];
        openssh.authorizedKeys.keys = [
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIB1Bu1KY2x3DGuvOGFhDh00BrXXddgatGno21uEtpOLu acmota2@EnderDragon"
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJhL+Z4YaPU5hDtjjsl9HlKCUPekgGKMI3acWEGfffrp acmota2@Allay"
        ];
      }
    ) users;
  };

  security.sudo = {
    enable = true;
    extraRules = [
      {
        groups = [ "deploy" ];
        commands = [
          {
            command = "ALL";
            options = [ "NOPASSWD" ];
          }
        ];
      }
    ];
  };
}
