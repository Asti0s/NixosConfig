{
  den,
  inputs,
  ...
}: {
  den = {
    quirks.secrets.description = "Secrets for the host to expose";

    # Expose user secrets
    policies.expose-user-secrets = {user, ...}: [
      (den.lib.policy.pipe.from "secrets" [den.lib.policy.pipe.expose])
    ];
    schema.user.includes = [den.policies.expose-user-secrets];

    aspects.secrets = {lib, ...}: {
      settings = {
        keyFile = lib.mkOption {
          type = lib.types.path;
          default = null;
          description = "The place to find the sops key that will decrypt the secrets";
        };
        sopsFile = lib.mkOption {
          type = lib.types.path;
          default = null;
          description = "The place to find the file the file containing the secrets";
        };
      };

      os = {
        host,
        lib,
        secrets,
        ...
      }: {
        imports = [inputs.sops-nix.nixosModules.sops];

        sops = {
          age.keyFile = host.settings.secrets.keyFile;
          useSystemdActivation = true;
          defaultSopsFile = host.settings.secrets.sopsFile;
          secrets = lib.mkMerge secrets;
        };
      };
    };
  };
}
