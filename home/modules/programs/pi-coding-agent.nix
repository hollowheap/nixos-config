{
  config,
  lib,
  pkgs,
  ...
}: let
  inherit (lib) concatStringsSep mapAttrsToList optionalAttrs;

  aiRender = config.ai.render;

  luna = "openai-codex/gpt-6-luna";

  models = aiRender.mkRoleMap {
    primary = luna;
  };

  efforts = aiRender.mkRoleMap {
    primary = "xhigh";
    worker = "high";
    light = "low";
    overrides.code-reviewer = "high";
  };

  configDir = config.programs.pi-coding-agent.configDir;

  roster = concatStringsSep "\n" (
    mapAttrsToList (name: agent: "- ${name}: ${agent.description}") config.ai.agents
  );

  bodyFor = aiRender.agentBodyFor;

  agentFiles =
    mapAttrsToList (name: agent: {
      name = "${configDir}/agents/${name}.md";
      value.text = ''
        ---
        name: ${name}
        description: ${builtins.toJSON agent.description}
        model: ${models.${name}}${lib.optionalString (efforts.${name} != null) ":${efforts.${name}}"}${lib.optionalString (agent.availableAgents != []) "\nagents: ${concatStringsSep ", " agent.availableAgents}"}
        mode: ${
          if agent.capabilities.write
          then "ask"
          else "plan"
        }
        ---

        ${bodyFor agent}
      '';
    })
    config.ai.agents;

  dashboardFile = [
    {
      name = "${configDir}/dashboard.json";
      value.text = builtins.toJSON {
        width = 80;
        sections = [
          {
            type = "terminal";
            command = "${pkgs.hollowpi-colorscript}/bin/hollowpi-colorscript";
            args = [];
            intervalMs = 150;
            align = "center";
            gap = 1;
          }
          {
            type = "version";
            gap = 1;
          }
        ];
      };
    }
  ];

  statuslineContent = builtins.toJSON {
    extensions = [
      "mode-guard"
      "agent"
      "usage"
      "usage-pct"
    ];
    options = {
      componentSeparator = " ";
      sectionSeparator = "  ";
      gitIntervalMs = 5000;
    };
    sections = {
      a = [
        (pi.mode {
          type = "mode-guard";
          accent = "bright-yellow";
        })
      ];
      b = [
        (pi.left {
          icon = "󰘧";
          component = {
            type = "agent";
          };
          accent = "bright-green";
          bold = false;
        })
      ];
      c = [
        (pi.left {
          icon = "";
          component = {
            type = "git_branch";
          };
          accent = "bright-cyan";
          bold = false;
        })
      ];
      d = [
        (pi.left {
          icon = "";
          component = {
            type = "cwd";
            depth = 3;
            homeAsTilde = true;
          };
          accent = "bright-blue";
          bold = false;
        })
      ];
      w = [
        (pi.right {
          icon = "󰚩";
          component = {
            type = "model-effort";
          };
          accent = "bright-purple";
          bold = false;
        })
      ];
      y = [
        (pi.right {
          icon = "󰕲";
          component = {
            type = "tokens";
            showInput = true;
            showOutput = true;
          };
          accent = "bright-blue";
          bold = false;
        })
        (pi.right {
          icon = "󰍛";
          component = {
            type = "context";
          };
          accent = "bright-green";
          bold = false;
        })
        (pi.right {
          icon = "󰃖";
          component = {
            type = "cost";
            decimals = 3;
          };
          accent = "bright-green";
          bold = false;
        })
        (pi.right {
          icon = "󰇁";
          component = {
            type = "usage-pct";
          };
          accent = "bright-yellow";
          bold = false;
        })
      ];
    };
  };

  usagePctExtensionFile = [
    {
      name = "${configDir}/extensions/statusline-usage-pct.ts";
      value.source = ./pi-extensions/statusline-usage-pct.ts;
    }
  ];

  cfgPills = config.styles.pills;
  mkPiPill = side:
    {
      icon,
      text ? null,
      component ? null,
      accent ? "bright-yellow",
      iconFg ? "black",
      charcoal ? cfgPills.charcoal,
      charcoalFg ? cfgPills.charcoalFg,
      bold ? true,
    }:
    let
      body =
        if component != null then
          component
        else
          { type = "text"; inherit text; };
    in
    body
    // {
      inherit accent icon iconFg bold;
      iconSide = side;
      bg = charcoal;
      fg = charcoalFg;
      leftCap = cfgPills.symbols.left;
      rightCap = cfgPills.symbols.right;
    };

  pi = {
    mode =
      {
        type ? "text",
        text ? null,
        accent ? "bright-yellow",
        fg ? cfgPills.detectContrast accent,
        bold ? true,
      }:
      {
        inherit type accent fg bold;
        leftCap = cfgPills.symbols.left;
        rightCap = cfgPills.symbols.right;
      }
      // lib.optionalAttrs (text != null) { inherit text; };
    left = mkPiPill "left";
    right = mkPiPill "right";
  };

  statuslineFile = [
    {
      name = "${configDir}/statusline.json";
      value.text = statuslineContent;
    }
  ];

  # Keep Pi's default prompt and shorten only its docs section.
  docsExtensionFile = [
    {
      name = "${configDir}/extensions/system-prompt-docs.ts";
      value.text = builtins.replaceStrings ["@piPkg@"] ["${pkgs.pi-coding-agent}"] (
        builtins.readFile ./pi-extensions/system-prompt-docs.ts
      );
    }
  ];

  mcpFile = [
    {
      name = "${configDir}/mcp.json";
      value = {
        force = true;
        text = builtins.toJSON (aiRender.renderMcpServers config.programs.mcp.servers);
      };
    }
  ];

  decideFile = [
    {
      name = "${configDir}/decide.json";
      value = {
        force = true;
        text = builtins.toJSON {
          model = "perplexity/pplx-decider-v1.3:free";
          timeoutMs = 5000;
        };
      };
    }
  ];

  skills = aiRender.mkSkillFileEntries {
    baseDir = "${configDir}/skills";
    skills = config.ai.skills;
    invocation = name: "/skill:${name}";
    includeDisableModelInvocation = true;
  };

  memoryFile = [
    {
      name = "${configDir}/memory.json";
      value = {
        force = true;
        text = builtins.toJSON {
          enabled = true;
          model = models.scout;
          observeAfterTokens = 20000;
          maxObservations = 40;
          injectionTokens = 2000;
          deterministicCompaction = true;
          redactSecrets = true;
          notifyErrors = true;
        };
      };
    }
  ];

  agentDefaultFile = [
    {
      name = "${configDir}/agent.json";
      value = {
        force = true;
        text = builtins.toJSON {
          default = "engineer";
        };
      };
    }
  ];

  permissionsFile = [
    {
      name = "${configDir}/permissions.json";
      value = {
        force = true;
        text = builtins.toJSON {
          rules =
            map (pat: "deny shell ${lib.removeSuffix "*" pat}") config.ai.guards.bashDeny
            ++ [
              "allow shell head"
              "allow shell tail"
            ]
            ++ map (pat: "allow shell ${lib.removeSuffix "*" pat}") config.ai.guards.scoutAllow;
        };
      };
    }
  ];

  hooksFile = let
    piHooks = aiRender.hooksFor "pi" config.ai.hooks;
    byEvent = event: lib.filterAttrs (_: h: h.event == event) piHooks;
    mkHookEntry = _: hook: let
      m = aiRender.matcherFor "pi" hook;
    in
      {
        inherit (hook) command;
        args =
          hook.args
          ++ lib.optionals (hook.event == "pre-tool") [
            "--format"
            "block"
          ];
        timeoutMs = hook.timeout * 1000;
      }
      // optionalAttrs (hook.event != "session-start") {
        matcher =
          if m != null
          then m
          else if hook.event == "pre-tool"
          then "bash"
          else "";
      };
    preTool = mapAttrsToList mkHookEntry (byEvent "pre-tool");
    postTool = mapAttrsToList mkHookEntry (byEvent "post-tool");
    sessionStart = mapAttrsToList mkHookEntry (byEvent "session-start");
  in [
    {
      name = "${configDir}/hooks.json";
      value = {
        force = true;
        text = builtins.toJSON (
          {
            sandbox = {
              enabled = false;
              offline = false;
            };
          }
          // optionalAttrs (preTool != []) {inherit preTool;}
          // optionalAttrs (postTool != []) {inherit postTool;}
          // optionalAttrs (sessionStart != []) {inherit sessionStart;}
        );
      };
    }
  ];

  subagentsFile = [
    {
      name = "${configDir}/subagents.json";
      value = {
        force = true;
        text = builtins.toJSON {
          maxConcurrent = 8;
          sandbox = {
            enabled = false;
            offline = false;
          };
          agents = {
            scout.sandbox = {
              enabled = false;
              offline = true;
            };
            code-reviewer.sandbox = {
              enabled = false;
              offline = true;
            };
          };
        };
      };
    }
  ];

  tasksFile = [
    {
      name = "${configDir}/tasks.json";
      value = {
        force = true;
        text = builtins.toJSON {
          sandbox = {
            enabled = false;
            offline = false;
          };
        };
      };
    }
  ];

  tuiFile = [
    {
      name = "${configDir}/tui.json";
      value = {
        force = true;
        text = builtins.toJSON {
          borderStyle = "rounded";
          overlaySurface = "transparent";
          colored = true;
          loadingIndicator = "arc";
          loadingIndicatorColor = "gradient";
          loadingIndicatorFade = true;
          markdownRender = true;
          thinkingDisplay = "one-line";
          thinkingVerbosity = "medium";
          thinkingAnimate = true;
          toolVerbosity = "medium";
          modeIndicator = true;
          shimmerSpeed = "normal";
          verbPack = "playful";
          panel = {
            enabled = true;
            mode = "box";
            borderStyle = "rounded";
            surface = "transparent";
            accentStripe = false;
            outcomeBadges = true;
            reuseSpinner = true;
            customVerbs = {};
          };
        };
      };
    }
  ];

  languageToolsFile = [
    {
      name = "${configDir}/language-tools.json";
      value = {
        force = true;
        text = builtins.toJSON {
          servers = config.toolchain.piLsp;
        };
      };
    }
  ];
in {
  programs.pi-coding-agent = {
    enable = true;
    package = aiRender.wrapWithKeys "pi" pkgs.pi-coding-agent {
      GEMINI_API_KEY = "google-ai-studio";
    };
    extraPackages = [
      pkgs.git
      pkgs.nodejs
    ];
    settings = {
      enableInstallTelemetry = false;
      defaultProvider = "openai-codex";
      enabledModels = [
        "openai-codex/gpt-6-luna"
        "google/*"
        "openrouter/*/*:free"
      ];
      defaultThinkingLevel = efforts.engineer;
      compaction = {
        enabled = true;
        reserveTokens = config.ai.compaction.reserveTokens;
        keepRecentTokens = config.ai.compaction.keepRecentTokens;
      };
      packages = [
        "git:github.com/hollowheap/pi-extensions@main"
      ];
      extensions = [
        "-builtin:tool-search"
        "-builtin:llama.cpp"
      ];
    };
    appendSystem = bodyFor config.ai.agents.engineer;
    context = ''
      # Available agents (full briefs in agents/*.md)

      ${roster}
    '';
  };

  home.file = lib.mkIf config.programs.pi-coding-agent.enable (
    builtins.listToAttrs (
      skills
      ++ agentFiles
      ++ dashboardFile
      ++ statuslineFile
      ++ usagePctExtensionFile
      ++ docsExtensionFile
      ++ mcpFile
      ++ decideFile
      ++ memoryFile
      ++ agentDefaultFile
      ++ permissionsFile
      ++ tuiFile
      ++ hooksFile
      ++ subagentsFile
      ++ tasksFile
      ++ languageToolsFile
    )
  );

  home.activation.piGuardTrust = lib.mkIf config.programs.pi-coding-agent.enable (
    lib.hm.dag.entryAfter ["writeBoundary"] ''
      agentDir="${config.home.homeDirectory}/${configDir}"
      skillsDir="$agentDir/skills"
      guardFile="$agentDir/guard.json"
      mkdir -p "$agentDir"
      if [ ! -f "$guardFile" ]; then
        printf '{"trustedRoots":[],"decisions":{}}\n' > "$guardFile"
      fi
      tmp="$(mktemp "$guardFile.XXXXXX")"
      ${pkgs.jq}/bin/jq \
        --arg skillsDir "$skillsDir" \
        '
          .trustedRoots = ((.trustedRoots // []) | if any(.path == $skillsDir) then . else . + [{path: $skillsDir, tags: ["read", "search"]}] end)
        ' "$guardFile" > "$tmp"
      mv "$tmp" "$guardFile"
    ''
  );
}
