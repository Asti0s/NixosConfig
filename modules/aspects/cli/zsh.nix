{inputs, ...}: {
  den.aspects.zsh = {host, ...}: {
    preserveHome = {user, ...}: {
      login = user.userName;
      directories = [
        ".local/state/zsh"
        ".local/share/zoxide"
      ];
    };

    user.shell = inputs.self.packages.${host.system}.zsh;

    hjem = {config, ...}: {
      files.".config/hjem/session-vars.sh".text = "source ${config.environment.loadEnv}\n";
    };
  };
}
