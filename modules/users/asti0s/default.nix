{
  den,
  inputs,
  ...
}: {
  den.aspects.asti0s = {user, ...}: {
    includes = with den; [
      batteries.primary-user
      batteries.define-user
      aspects.pi-agent
      aspects.zsh
      aspects.nvim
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
