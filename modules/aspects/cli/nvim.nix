{inputs, ...}: {
  den.aspects.nvim = {host, ...}: {
    preserveHome = {user, ...}: {
      login = user.userName;
      directories = [
        ".local/state/nvim/undo"
        ".local/state/nvim/shada"
      ];
    };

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
