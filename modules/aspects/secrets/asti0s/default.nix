{den, ...}: {
  den = {
    users.asti0s.settings.nix-secrets-user = {
      storageFolder = ./storage;
      agePubKeyFile = ./age.pub;
      hostIdentityPath = ".config/secrets/identities.txt";
    };

    aspects.asti0s-secrets = {
      includes = [den.aspects.nix-secrets-user];

      hjem = {
        config,
        lib,
        pkgs,
        osConfig,
        user,
        ...
      }: {
        security.nix-secrets = {
          secrets = {
            OPENROUTER_API_KEY.path = "/run/user/${
              toString osConfig.users.users.${user.userName}.uid
            }/pi/openrouter-api-key";
            TAVILY_API_KEY.path = "/run/user/${
              toString osConfig.users.users.${user.userName}.uid
            }/pi/tavily-api-key";
            PROTON_PASS_PERSONAL_ACCESS_TOKEN = {
              path = "/run/user/${toString osConfig.users.users.${user.userName}.uid}/proton-pass/access-token";
              reloadUnits = ["proton-pass-ssh-agent.service"];
            };
          };

          # Tavily config file does not support commands to find secrets so templates are required
          templates."tavily/config.json" = {
            path = "${config.directory}/.tavily/config.json";
            content = ''
              {
                "api_key": "${config.security.nix-secrets.secrets.TAVILY_API_KEY}"
              }
            '';
          };
        };

        # ------------------------
        # Proton pass ssh-agent
        # -----------------------
        packages = [pkgs.proton-pass-cli];

        environment.sessionVariables.SSH_AUTH_SOCK = "${config.directory}/.ssh/proton-pass-agent.sock";

        systemd.services.proton-pass-ssh-agent = {
          description = "Proton Pass SSH Agent";
          wantedBy = ["default.target"];
          after = ["nix-secrets-activate.service"];
          requires = ["nix-secrets-activate.service"];

          environment.PROTON_PASS_KEY_PROVIDER = "fs";

          serviceConfig = {
            ExecStartPre = "${pkgs.writeShellScript "proton-pass-login" ''
              ${lib.getExe pkgs.proton-pass-cli} info >/dev/null 2>&1 || {
                ${lib.getExe pkgs.proton-pass-cli} logout --force >/dev/null 2>&1 || true
                PROTON_PASS_PERSONAL_ACCESS_TOKEN="$(${pkgs.coreutils}/bin/cat ${config.security.nix-secrets.secrets.PROTON_PASS_PERSONAL_ACCESS_TOKEN.path})" ${lib.getExe pkgs.proton-pass-cli} login
              }
            ''}";
            ExecStart = "${lib.getExe pkgs.proton-pass-cli} ssh-agent start --socket-path %h/.ssh/proton-pass-agent.sock --refresh-interval 60";
            Restart = "on-failure";
            RestartSec = 5;
          };
        };

        # -----------------------
        # pi-agent autologin
        # -----------------------
        files = {
          ".pi/agent/models.json" = {
            generator = lib.generators.toJSON {};
            value = {
              "$schema" = "https://pi.dev/schemas/models.schema.json";
              providers.openrouter.apiKey = "!${pkgs.coreutils}/bin/cat ${config.security.nix-secrets.secrets.OPENROUTER_API_KEY.path}";
            };
          };
        };
      };
    };
  };
}
