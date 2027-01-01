{
  inputs,
  lib,
  ...
}: {
  den.aspects = {
    nix-secrets-host = {
      settings = {
        storageFolder = lib.mkOption {
          type = lib.types.path;
          description = "The folder where the .enc files are";
        };
        agePubKeyFile = lib.mkOption {
          type = lib.types.path;
          description = "The file where the host's recipients sits";
        };
        hostIdentityPath = lib.mkOption {
          type = lib.types.str;
          default = "/var/lib/secrets/identities.txt";
          description = "The private key used to decrypt the secrets on the host";
        };
      };

      preserve = {host, ...}: {
        files = [host.settings.nix-secrets-host.hostIdentityPath];
      };

      os = {
        host,
        lib,
        ...
      }: {
        imports = [inputs.nix-secrets.nixosModules.default];

        security.nix-secrets = {
          enable = true;
          storage = host.settings.nix-secrets-host.storageFolder;
          identityPaths = [host.settings.nix-secrets-host.hostIdentityPath];
          recipientAliases.${host.name} = lib.trim (
            builtins.readFile host.settings.nix-secrets-host.agePubKeyFile
          );
          defaultRecipients = [host.name];
        };
      };
    };

    nix-secrets-user = {
      settings = {
        storageFolder = lib.mkOption {
          type = lib.types.path;
          description = "The folder where the .enc files are";
        };
        agePubKeyFile = lib.mkOption {
          type = lib.types.path;
          description = "The file where the host's recipients sits";
        };
        hostIdentityPath = lib.mkOption {
          type = lib.types.str;
          default = ".config/secrets/identities.txt";
          description = "The private key used to decrypt the secrets on the host";
        };
      };

      preserve = {user, ...}: {
        files = [user.settings.nix-secrets-user.hostIdentityPath];
      };

      hjem = {
        user,
        lib,
        ...
      }: {
        imports = [inputs.nix-secrets.hjemModules.default];

        security.nix-secrets = {
          enable = true;
          storage = user.settings.nix-secrets-user.storageFolder;
          identityPaths = [user.settings.nix-secrets-user.hostIdentityPath];
          recipientAliases.${user.name} = lib.trim (
            builtins.readFile user.settings.nix-secrets-user.agePubKeyFile
          );
          defaultRecipients = [user.name];
          activate.method = "systemd";
        };
      };
    };
  };
}
