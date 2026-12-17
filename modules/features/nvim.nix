{inputs, ...}: {
  den.aspects.nvim = {host, ...}: {
    hjem = {
      environment.sessionVariables = {
        EDITOR = "nvim";
        VISUAL = "nvim";
        SUDO_EDITOR = "nvim";
      };
      packages = [
        inputs.self.packages.${host.system}.nvim
      ];
    };
  };
}
