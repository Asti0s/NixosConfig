{inputs, ...}: {
  flake.modules.nixos.pi = {config, ...}: {
    imports = [inputs.self.wrappers.pi.install];

    sops.secrets = {
      OPENROUTER_API_KEY = {};
      TINYFISH_API_KEY = {};
      EXA_API_KEY = {};
    };

    wrappers.pi = {
      enable = true;
      openrouterApiKeyFile = config.sops.secrets.OPENROUTER_API_KEY.path;
      tinyfishApiKeyFile = config.sops.secrets.TINYFISH_API_KEY.path;
      exaApiKeyFile = config.sops.secrets.EXA_API_KEY.path;
    };
  };
}
