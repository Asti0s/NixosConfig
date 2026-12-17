{
  den.aspects.pi-agent = {user, ...}: {
    secrets = {
      OPENROUTER_API_KEY = {
        owner = "${user.name}";
        mode = "0400";
        path = "/run/secrets/OPENROUTER_API_KEY";
      };
      TAVILY_API_KEY = {
        owner = "${user.name}";
        mode = "0400";
        path = "/run/secrets/TAVILY_API_KEY";
      };
    };

    hjem = {
      pkgs,
      lib,
      ...
    }: {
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
            providers.openrouter.apiKey = "!cat /run/secrets/OPENROUTER_API_KEY";
          };
        };
        ".pi/agent/APPEND_SYSTEM.md".text = ''
          Never read or write any file unless you have been asked for
          Ask for the user approval before editing anything
          If you need to test something temporary, do it in /tpm and avoid leaving traces of your tests
        '';
        ".pi/agent/skills/tavily-search/SKILL.md".source = ./skills/tavily-search.md;
        ".tavily/config.json" = {
          generator = lib.generators.toJSON {};
          value = {
            api_key = "!cat /run/secrets/TAVILY_API_KEY";
          };
        };
      };
    };
  };
}
