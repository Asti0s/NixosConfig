{
  den,
  lib,
  ...
}: {
  den = {
    migrations.user-host-content.acknowledged = true;

    attributes = {
      preserve = {
        description = "System paths an aspect wants to preserve";
        type = lib.types.submodule {
          options = {
            directories = lib.mkOption {
              type = lib.types.listOf lib.types.str;
              default = [];
            };
            files = lib.mkOption {
              type = lib.types.listOf lib.types.str;
              default = [];
            };
          };
        };
      };

      preserveHome = {
        description = "Home relative paths a user aspect wants to preserve";
        type = lib.types.submodule {
          options = {
            login = lib.mkOption {type = lib.types.str;};
            directories = lib.mkOption {
              type = lib.types.listOf lib.types.str;
              default = [];
            };
            files = lib.mkOption {
              type = lib.types.listOf lib.types.str;
              default = [];
            };
          };
        };
      };
    };

    reservedKeys = ["settings"];

    schema = {
      host.imports = [
        {
          options.settings = lib.mkOption {
            type = import ./_settings-type.nix {inherit den lib;};
            default = {};
            description = "Per-aspect typed settings";
          };
        }
      ];

      user.imports = [
        {
          options.settings = lib.mkOption {
            type = import ./_settings-type.nix {inherit den lib;};
            default = {};
          };
        }
      ];
    };
  };
}
