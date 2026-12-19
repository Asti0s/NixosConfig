{
  den,
  lib,
  ...
}: {
  den = {
    migrations.user-host-content.acknowledged = true;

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
