{
  config,
  lib,
  pkgs,
  ...
}: let
  cfgPills = config.styles.pills;
  ensureTrailingSpace = s: if lib.hasSuffix " " s || lib.hasPrefix "$" s then s else "${s} ";
  ensureLeadingSpace = s: if lib.hasPrefix " " s || lib.hasPrefix "$" s then s else " ${s}";

  pills = {
    mode =
      {
        text,
        accent,
        fg ? "0",
      }:
      "[${cfgPills.symbols.left}](${accent})[ ${text} ](bg:${accent} fg:${fg} bold)[${cfgPills.symbols.right}](${accent})";

    left =
      {
        icon,
        content,
        accent,
        charcoal ? "8",
        charcoalFg ? "15",
        iconFg ? "0",
        extra ? "",
      }:
      let
        iconStr = ensureTrailingSpace icon;
      in
      "[${cfgPills.symbols.left}](${accent})[${iconStr}](bg:${accent} fg:${iconFg})[ ${content} ](bg:${charcoal} fg:${charcoalFg})${extra}[${cfgPills.symbols.right}](${charcoal})";

    right =
      {
        content,
        icon,
        accent,
        charcoal ? "8",
        charcoalFg ? "15",
        iconFg ? "0",
        extra ? "",
      }:
      let
        iconStr = ensureLeadingSpace icon;
      in
      "[${cfgPills.symbols.left}](${charcoal})[ ${content} ](bg:${charcoal} fg:${charcoalFg})${extra}[${iconStr}](bg:${accent} fg:${iconFg})[${cfgPills.symbols.right}](${accent})";
  };
in {
  home.sessionVariables.STARSHIP_CONFIG = lib.mkForce "${config.xdg.cacheHome}/wallust/starship.toml";

  # Ensure zsh shells inside an already-running session update stale STARSHIP_CONFIG
  # even when __HM_SESS_VARS_SOURCED=1 causes hm-session-vars.sh to return early.
  programs.zsh.envExtra = lib.mkAfter ''
    export STARSHIP_CONFIG="${config.xdg.cacheHome}/wallust/starship.toml"
  '';

  programs.wallust.settings = {
    templates.starship = {
      template = "starship-palette.toml";
      target = "${config.xdg.cacheHome}/wallust/starship-palette.toml";
    };
    hooks.starship = ''
      base="${config.xdg.configHome}/starship.toml"
      pal="${config.xdg.cacheHome}/wallust/starship-palette.toml"
      out="${config.xdg.cacheHome}/wallust/starship.toml"
      if [ -f "$base" ] && [ -f "$pal" ]; then
        ${pkgs.coreutils}/bin/mkdir -p "$(dirname "$out")"
        ${pkgs.coreutils}/bin/cat "$base" "$pal" > "$out"
      fi
    '';
  };

  programs.starship = {
    enable = true;
    enableZshIntegration = true;
    settings = {
      palette = "wallust";
      format = lib.concatStrings [
        "$username"
        "$directory"
        "$character"
      ];
      right_format = "$git_branch$git_status$nix_shell$cmd_duration";
      add_newline = false;
      line_break.disabled = true;

      character = {
        success_symbol = "[◎](bold italic fg:11)";
        error_symbol = "[○](italic fg:5)";
        vimcmd_symbol = "[■](italic dimmed fg:2)";
      };

      directory = {
        style = "4";
        format =
          pills.left {
            icon = "󰉋";
            content = "$path";
            accent = "$style";
            extra = "[$read_only](bg:8 fg:9)";
          }
          + " ";
        truncation_length = 4;
        read_only = "󰌾 ";
      };

      git_branch = {
        format =
          pills.right {
            icon = "";
            content = "$branch";
            accent = "6";
          }
          + " ";
      };

      git_status = {
        format =
          pills.right {
            icon = "󰊢";
            content = "$all_status$ahead_behind";
            accent = "11";
          }
          + " ";
        staged = "[+](bg:8 fg:10)";
        modified = "[!](bg:8 fg:11)";
        renamed = "[»](bg:8 fg:12)";
        deleted = "[-](bg:8 fg:9)";
        untracked = "[?](bg:8 fg:9)";
        stashed = "[≡](bg:8 fg:13)";
        conflicted = "[✖](bg:8 fg:9 bold)";

        ahead = "[↑$count](bg:8 fg:14)";
        behind = "[↓$count](bg:8 fg:9)";
        diverged = "[↕ ↑$ahead_count ↓$behind_count](bg:8 fg:13)";
      };

      cmd_duration = {
        format =
          pills.right {
            icon = "󱑂";
            content = "$duration";
            accent = "4";
          }
          + " ";
      };

      nix_shell = {
        format =
          pills.right {
            icon = "";
            content = "$state";
            accent = "4";
          }
          + " ";
      };

      package = {
        symbol = "󰏗 ";
        format =
          pills.mode {
            text = "$symbol";
            accent = "5";
          }
          + " ";
      };
    };
  };
}
