{ config, lib, ... }:

{
  options = {
    blaze = {
      host = {
        name = lib.mkOption {
          type = lib.types.str;
          description = "Hostname";
        };

        domain = lib.mkOption {
          type = lib.types.str;
          default = "blaze.voldemota.xyz";
          description = "Domain for the host";
        };

        address = lib.mkOption {
          type = lib.types.str;
          default = "${config.blaze.host.name}.${config.blaze.host.domain}";
          defaultText = lib.literalExpression ''"''${config.blaze.host.name}.''${config.blaze.host.domain}"'';
          description = "Full address of the host, derived from name and domain";
        };

        tags = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [ ];
          description = "Colmena tags for grouping";
        };
      };

      users = lib.mkOption {
        type = lib.types.attrsOf (lib.types.submodule {
          options = {
            description = lib.mkOption {
              type = lib.types.str;
            };
            isDeploy = lib.mkEnableOption "deploy user";
            hashedPassword = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "Pre-hashed password for sudo/console auth (null for deploy users).";
            };
          };
        });
        description = "Users for the host";
      };

      neovim = lib.mkOption {
        type = lib.types.package;
        description = "Neovim package from dot-nix-neovim";
      };
    };
  };
}
