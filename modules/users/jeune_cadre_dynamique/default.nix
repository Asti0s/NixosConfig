{
  den,
  inputs,
  ...
}: {
  den.aspects.jeune_cadre_dynamique = {user, ...}: {
    includes = with den; [
      batteries.primary-user
      batteries.define-user
      aspects.pi-agent
      aspects.zsh
      aspects.nvim
      aspects.git
      aspects.proton-pass-ssh-agent
      aspects.cli-tools
      aspects.dev-tools
    ];

    user.initialPassword = "changeme";

    hjem = {
      config,
      lib,
      ...
    }: {
      imports = [inputs.nix-secrets.hjemModules.default];

      enable = true;
      clobberFiles = true;

      gitIdentity = {
        email = "jeune_cadre_dynamique@immersion.fr";
        name = "jeune_cadre_dynamique";
      };

      security.nix-secrets = {
        enable = true;
        storage = ./secrets;
        identityPaths = ["${config.xdg.config.directory}/sops/age/keys.txt"];
        recipientAliases.${user.name} = lib.trim (builtins.readFile ./age.pub);
        defaultRecipients = [user.name];
        activate.method = "systemd";

        secrets.PROTON_PASS_PERSONAL_ACCESS_TOKEN = {};
      };
    };
  };
}
