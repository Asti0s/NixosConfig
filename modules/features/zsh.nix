{inputs, ...}: {
  den.aspects.zsh = {host, ...}: {
    user.shell = inputs.self.packages.${host.system}.zsh;
  };
}
