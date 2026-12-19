{inputs, ...}: {
  den.aspects.zsh = {host, ...}: {
    user.shell = inputs.self.packages.${host.system}.zsh;

    hjem = {config, ...}: {
      files.".config/hjem/session-vars.sh".text = "source ${config.environment.loadEnv}\n";
    };
  };
}
