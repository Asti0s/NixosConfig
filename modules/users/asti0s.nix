{den, ...}: {
  den.aspects.asti0s = {
    includes = with den; [
      batteries.primary-user
      batteries.define-user
      aspects.pi-agent
      aspects.zsh
    ];

    user = {
      initialPassword = "changeme";
    };

    hjem = {
      enable = true;
    };
  };
}
