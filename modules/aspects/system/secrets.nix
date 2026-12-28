{
  inputs,
  lib,
  ...
}: {
  den.schema.aspect.options.for-host = lib.mkOption {
    type = lib.types.attrs;
    default = {};
  };

  den.schema.aspect.options.for-user = lib.mkOption {
    type = lib.types.attrs;
    default = {};
  };

  den.aspects.secrets = {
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

    for-host = {
      preserve = {host, ...}: {
        files = [host.settings.secrets.hostIdentityPath];
      };

      os = {
        host,
        lib,
        ...
      }: {
        imports = [inputs.nix-secrets.nixosModules.default];

        security.nix-secrets = {
          enable = true;
          storage = host.settings.secrets.storageFolder;
          identityPaths = [host.settings.secrets.hostIdentityPath];
          recipientAliases.${host.name} = lib.trim (builtins.readFile host.settings.secrets.agePubKeyFile);
          defaultRecipients = [host.name];
        };
      };
    };

    for-user = {
      preserve = {user, ...}: {
        files = [user.settings.secrets.hostIdentityPath];
      };

      hjem = {
        user,
        config,
        lib,
        ...
      }: {
        imports = [inputs.nix-secrets.hjemModules.default];

        security.nix-secrets = {
          enable = true;
          storage = user.settings.secrets.storageFolder;
          identityPaths = [user.settings.secrets.hostIdentityPath];
          recipientAliases.${user.name} = lib.trim (builtins.readFile user.settings.secrets.agePubKeyFile);
          defaultRecipients = [user.name];
          activate.method = "systemd";
        };
      };
    };
  };
}
