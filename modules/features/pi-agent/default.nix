{
  den.aspects.pi-agent = {user, ...}: {
    hjem = {
      config,
      pkgs,
      lib,
      ...
    }: {
      security.nix-secrets = {
        secrets = {
          OPENROUTER_API_KEY = {};
          TAVILY_API_KEY = {};
        };

        templates."tavily/config.json" = {
          path = "${config.directory}/.tavily/config.json";
          content = ''
            {
              "api_key": "${config.security.nix-secrets.secrets.TAVILY_API_KEY}"
            }
          '';
        };
      };

      packages = with pkgs; [pi-coding-agent nodejs];
      files = {
        ".pi/agent/settings.json" = {
          generator = lib.generators.toJSON {};
          value = {
            "$schema" = "https://pi.dev/schemas/settings.schema.json";
            enableAnalytics = false;
            markdown.codeBlockIndent = "";
            terminal.showTerminalProgress = true;
            outputPad = 0;
            notices = {
              cacheMisses = true;
              cacheWarming = true;
              compactionCosts = true;
              reasoningDrops = true;
            };
            defaultTools = ["bash"];
            steeringMode = "all";
            defaultProvider = "openrouter";
            defaultModel = "meta/muse-ember-1.1";
            defaultThinkingLevel = "high";
            compaction.enabled = false;
            defaultProjectTrust = "always";
          };
        };
        ".pi/agent/models.json" = {
          generator = lib.generators.toJSON {};
          value = {
            "$schema" = "https://pi.dev/schemas/models.schema.json";
            providers.openrouter.apiKey = "!cat ${config.security.nix-secrets.secrets.OPENROUTER_API_KEY.path}";
          };
        };
        ".pi/agent/APPEND_SYSTEM.md".text = ''
          Never read or write any file unless you have been asked for
          Ask for the user approval before editing anything
          If you need to test something temporary, do it in /tmp and avoid leaving traces of your tests
        '';
        ".pi/agent/skills/tavily-search/SKILL.md".source = ./skills/tavily-search.md;
      };
    };
  };
}
