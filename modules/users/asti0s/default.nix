{den, ...}: {
  den = {
    users.asti0s = {
      classes = ["hjem"];
      settings = {
        git = {
          name = "asti0s";
          email = "contact@astios.dev";
        };
        secrets = {
          storageFolder = ./secrets;
          agePubKeyFile = ./age.pub;
        };
      };
    };

    aspects.asti0s = {
      includes = with den; [
        batteries.primary-user
        batteries.define-user
        aspects.pi-agent
        aspects.zsh
        aspects.nvim
        aspects.git
        aspects.proton-pass-cli
        aspects.secrets.for-user
        aspects.cli-tools
        aspects.dev-tools
      ];

      user = {
        uid = 1000;
        initialPassword = "changeme";
      };

      hjem = {
        enable = true;
        clobberFiles = true;
      };
    };
  };
}
