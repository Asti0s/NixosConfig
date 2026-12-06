{
  flake.wrappers.pi =
    {
      wlib,
      pkgs,
      lib,
      config,
      ...
    }:
    let
      version = "1.4.0";

      piBolt = pkgs.stdenvNoCC.mkDerivation {
        pname = "pi-bolt";
        inherit version;

        src = pkgs.fetchurl {
          url = "https://github.com/opensec-git/Pi-Bolt/releases/download/bolt-v${version}/pi-bolt-linux-x64.tar.xz";
          hash = "sha256-cHVmi7H97tw0Lzt6VSmM+tpu2t+/oJiUDrcGySG+rSc=";
        };

        nativeBuildInputs = [ pkgs.autoPatchelfHook ];
        buildInputs = [ pkgs.stdenv.cc.cc.lib ];
        autoPatchelfIgnoreMissingDeps = [ "libxcb.so.1" ];

        installPhase = ''
          runHook preInstall
          mkdir -p $out/bin $out/share/pi-bolt
          cp -a . $out/share/pi-bolt/
          ln -s $out/share/pi-bolt/pi $out/bin/pi
          ln -s $out/share/pi-bolt/pi $out/bin/pi-bolt
          runHook postInstall
        '';

        dontStrip = true;

        meta = {
          description = "Pi coding agent, compiled to native code";
          homepage = "https://github.com/opensec-git/Pi-Bolt";
          license = lib.licenses.mit;
          platforms = lib.platforms.linux;
          mainProgram = "pi";
          sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
        };
      };
    in
    {
      imports = [ wlib.modules.default ];

      options = {
        openrouterApiKeyFile = lib.mkOption {
          type = lib.types.path;
          default = "/run/secrets/OPENROUTER_API_KEY";
          description = "A path to a file containing your openrouter api key";
        };
        tinyfishApiKeyFile = lib.mkOption {
          type = lib.types.path;
          default = "/run/secrets/TINYFISH_API_KEY";
          description = "A path to a file containing your tinyfish api key";
        };
        exaApiKeyFile = lib.mkOption {
          type = lib.types.path;
          default = "/run/secrets/EXA_API_KEY";
          description = "A path to a file containing your exa api key";
        };
        defaultModel = lib.mkOption {
          type = lib.types.str;
          default = "deepseek/deepseek-v4.1-flash-1017";
          description = "Model selected on first start";
        };
      };

      config = {
        package = piBolt;
        binName = "pi";

        constructFiles = {
          settings = {
            relPath = "share/pi/settings.json";
            content = builtins.toJSON {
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
              defaultModel = config.defaultModel;
              packages = [ "npm:pi-web-access" ];
              defaultThinkingLevel = "medium";
              compaction.enabled = false;
              defaultProjectTrust = "always";
              cacheWarming = "idle";
              defaultTools = [
                "+codemode"
                "+tool_search"
              ];
            };
          };

          models = {
            relPath = "share/pi/models.json";
            content = builtins.toJSON {
              "$schema" = "https://pi.dev/schemas/models.schema.json";
              providers.openrouter.apiKey = "!${pkgs.coreutils}/bin/cat ${config.openrouterApiKeyFile}";
            };
          };

          web-search = {
            relPath = "share/pi/web-search.json";
            content = builtins.toJSON {
              tinyfishApiKey = "!${pkgs.coreutils}/bin/cat ${config.tinyfishApiKeyFile}";
              exaApiKey = "!${pkgs.coreutils}/bin/cat ${config.exaApiKeyFile}";
              workflow = "none";
              searchRouting = {
                providers = [
                  "tinyfish"
                  "exa"
                ];
                fallbackOn = [
                  "transient"
                  "quota"
                  "network"
                  "invalid-response"
                ];
              };
              fetchRouting = {
                providers = [
                  "tinyfish"
                  "exa"
                ];
                allowRemoteHostedProviders = true;
                fallbackOn = [
                  "transient"
                  "quota"
                  "network"
                  "invalid-response"
                ];
              };
            };
          };

          appendSystemMd = {
            relPath = "share/pi/APPEND_SYSTEM.md";
            content = ''
              **web_search.** Use these defaults on every call; override only when the user explicitly asks or the task clearly demands it:
              - `numResults: 6`; raise to ~10 only for multi-source comparisons or literature sweeps.
              - `domainFilter` SEO-farm exclusions: `["-geeksforgeeks.org", "-w3schools.com", "-tutorialspoint.com", "-javatpoint.com", "-medium.com"]`.
              - Avoid `includeContent: true`; fetch the specific sources instead.
              - If results are poor, rephrase the queries rather than escalating parameters.
            '';
          };
        };

        runShell = [
          ''
            agentDir="''${HOME}/.pi-agent"
            mkdir -p "$agentDir"
            ${lib.concatStrings (
              lib.mapAttrsToList (_: file: ''
                ln -sf ${file.path} "$agentDir/${baseNameOf file.path}"
              '') config.constructFiles
            )}
            export PI_CODING_AGENT_DIR="$agentDir"
          ''
        ];

        env.PIBOLT_NO_AUTO_UPDATE = "1";

        meta = {
          description = "Pi coding agent, wrapped with a declarative agent directory";
          platforms = lib.platforms.linux;
          maintainers = lib.mkForce [ ];
        };
      };
    };
}
