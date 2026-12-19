{
  den.aspects.git = {lib, ...}: {
    settings = {
      name = lib.mkOption {type = lib.types.str;};
      email = lib.mkOption {type = lib.types.str;};
    };

    hjem = {user, ...}: {
      config.xdg.config.files."git/config".text = lib.generators.toGitINI {
        user = {
          email = user.settings.git.email;
          name = user.settings.git.name;
        };
      };
    };
  };
}
