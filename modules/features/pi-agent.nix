{den, ...}: {
  den.aspects.pi-agent = {user, ...}: {
    secrets = {
      openrouterApiKey = {
        owner = "${user.name}";
        mode = "0400";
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
            steeringMode = "all";
            defaultProvider = "openrouter";
            defaultModel = "deepseek/deepseek-v4.1-flash-1017";
            packages = ["npm:pi-web-access"];
            defaultThinkingLevel = "medium";
            compaction.enabled = false;
            defaultProjectTrust = "always";
            defaultTools = [
              "+codemode"
            ];
          };
        };
      };
    };
  };
}
