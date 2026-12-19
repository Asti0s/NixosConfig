{...}: {
  den.aspects.git.hjem = {config, lib, ...}: {
    options.gitIdentity = lib.mkOption {
      type = lib.types.submodule {
        options = {
          email = lib.mkOption {
            type = lib.types.str;
            description = "Email used for Git commits";
          };
          name = lib.mkOption {
            type = lib.types.str;
            description = "Name used for Git commits";
          };
        };
      };
    };

    config.xdg.config.files."git/config".text = lib.generators.toGitINI {
      user = config.gitIdentity;
    };
  };
}
