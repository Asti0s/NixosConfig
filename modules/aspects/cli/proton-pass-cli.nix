{
  den.aspects.proton-pass-cli = {
    hjem =
      {
        config,
        lib,
        osConfig,
        pkgs,
        user,
        ...
      }:
      {
        security.nix-secrets.secrets.PROTON_PASS_PERSONAL_ACCESS_TOKEN = {
          path = "/run/user/${toString osConfig.users.users.${user.userName}.uid}/proton-pass/access-token";
          reloadUnits = [ "proton-pass-ssh-agent.service" ];
        };

        packages = [ pkgs.proton-pass-cli ];

        environment.sessionVariables.SSH_AUTH_SOCK = "${config.directory}/.ssh/proton-pass-agent.sock";

        systemd.services.proton-pass-ssh-agent = {
          description = "Proton Pass SSH Agent";
          wantedBy = [ "default.target" ];
          after = [ "nix-secrets-activate.service" ];
          requires = [ "nix-secrets-activate.service" ];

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
      };
  };
}
