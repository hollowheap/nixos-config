{ config, pkgs, lib, ... }:

let
  cfgPills = config.styles.pills;
  inherit (cfgPills) detectContrast;
  ensureTrailingSpace = s: if lib.hasSuffix " " s || lib.hasPrefix "$" s then s else "${s} ";
  ensureLeadingSpace = s: if lib.hasPrefix " " s || lib.hasPrefix "$" s then s else " ${s}";

  pills = {
    mode =
      {
        text,
        color,
        fg ? detectContrast color,
        outerBg ? "default",
        bold ? true,
      }:
      let
        boldAttr = if bold then "#,bold" else "";
      in
      "#[fg=${color}#,bg=${outerBg}]${cfgPills.symbols.left}#[fg=${fg}${boldAttr}#,bg=${color}] ${text} #[fg=${color}#,bg=${outerBg}]${cfgPills.symbols.right}";

    left =
      {
        icon,
        text,
        accent,
        iconFg ? detectContrast accent,
        outerBg ? "default",
        charcoal ? "brightblack",
        charcoalFg ? "brightwhite",
        boldIcon ? false,
        boldText ? false,
      }:
      let
        boldIconAttr = if boldIcon then "#,bold" else "";
        boldTextAttr = if boldText then "#,bold" else "";
        iconStr = ensureTrailingSpace icon;
      in
      "#[fg=${accent}#,bg=${outerBg}]${cfgPills.symbols.left}#[fg=${iconFg}${boldIconAttr}#,bg=${accent}]${iconStr}#[fg=${charcoalFg}${boldTextAttr}#,bg=${charcoal}] ${text} #[fg=${charcoal}#,bg=${outerBg}]${cfgPills.symbols.right}";

    right =
      {
        text,
        icon,
        accent,
        iconFg ? detectContrast accent,
        outerBg ? "default",
        charcoal ? "brightblack",
        charcoalFg ? "brightwhite",
        boldIcon ? false,
        boldText ? false,
      }:
      let
        boldIconAttr = if boldIcon then "#,bold" else "";
        boldTextAttr = if boldText then "#,bold" else "";
        iconStr = ensureLeadingSpace icon;
      in
      "#[fg=${charcoal}#,bg=${outerBg}]${cfgPills.symbols.left}#[fg=${charcoalFg}${boldTextAttr}#,bg=${charcoal}] ${text} #[fg=${iconFg}${boldIconAttr}#,bg=${accent}]${iconStr}#[fg=${accent}#,bg=${outerBg}]${cfgPills.symbols.right}";
  };

  colors = [
    "cyan"
    "blue"
    "magenta"
    "green"
    "yellow"
    "red"
  ];

  mkColorCycle =
    cols:
    let
      len = builtins.length cols;
      buildCond =
        i:
        if i == len - 1 then
          builtins.elemAt cols i
        else
          "#{?#{==:#{e|%:#{window_index},${toString len}},${toString (i + 1)}},${builtins.elemAt cols i},${buildCond (i + 1)}}";
    in
    buildCond 0;

  windowColor = mkColorCycle colors;
  windowIcons = "#{?window_active, 󰖯,}#{?window_last_flag, 󰁍,}#{?window_bell_flag, 󰂞,}#{?window_activity_flag, 󱅫,}#{?window_silence_flag, 󰂛,}#{?window_zoomed_flag, 󰁌,}#{?window_marked_flag, 󰃀,}#{?pane_synchronized, 󰓦,}";
  modeText = "#{?client_prefix,PREFIX,#{?pane_in_mode,COPY,NORMAL}}";
  modeColor = "#{?client_prefix,yellow,#{?pane_in_mode,magenta,blue}}";

  batteryBin = "${pkgs.tmux-battery}/bin/tmux-battery";
  continuumSave = "${pkgs.tmuxPlugins.continuum}/share/tmux-plugins/continuum/scripts/continuum_save.sh";

  popupPicker = pkgs.writeShellApplication {
    name = "tmux-popup";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.fzf
      pkgs.gawk
      pkgs.tmux
    ];
    text = ''
      set -euo pipefail

      case "''${1:-windows}" in
        sessions)
          selection="$(tmux list-sessions -F '#{session_id},#{session_name},#{session_windows},#{session_attached}' |
            awk -F, '{
              state = ($4 == "1") ? "attached" : "detached";
              printf "%s,%s,%s,%s,%-24s %3s windows  %s\\n", $1, $2, $3, $4, $2, $3, state;
            }' |
            FZF_DEFAULT_OPTS="" fzf --reverse --height=100% --border=rounded \
              --border-label=' Sessions ' --border-label-pos=0 \
              --marker='❯' --pointer='❯' \
              --delimiter=',' --with-nth=5 --accept-nth=1 \
              --header='  SESSION                  WINDOWS  STATE' \
              --preview='tmux list-windows -t {1} -F "#{window_index}: #{window_name}" 2>/dev/null' \
              --preview-window='right:55%,border-rounded' \
              --prompt='Session ❯ ')" || exit 0
          [ -n "$selection" ] || exit 0
          tmux switch-client -t "$selection"
          ;;
        windows)
          selection="$(tmux list-windows -a -F '#{session_id},#{window_id},#{session_name},#{window_index},#{window_name},#{window_active}' |
            awk -F, '{
              active = ($6 == "1") ? "*" : " ";
              printf "%s,%s,%s,%s,%s,%s,%s %2s %-24s %s\\n", $1, $2, $3, $4, $5, $6, active, $4, $5, $3;
            }' |
            FZF_DEFAULT_OPTS="" fzf --reverse --height=100% --border=rounded \
              --border-label=' Windows ' --border-label-pos=0 \
              --marker='❯' --pointer='❯' \
              --delimiter=',' --with-nth=7 --accept-nth=1,2 \
              --header='  #  WINDOW                    SESSION' \
              --preview='tmux capture-pane -p -t {2} 2>/dev/null' \
              --preview-window='right:55%,border-rounded' \
              --prompt='Window ❯ ')" || exit 0
          [ -n "$selection" ] || exit 0
          session="''${selection%%,*}"
          window="''${selection#*,}"
          tmux switch-client -t "$session"
          tmux select-window -t "$window"
          ;;
        *)
          echo "usage: tmux-popup [sessions|windows]" >&2
          exit 2
          ;;
      esac
    '';
  };
in
{
  programs.tmux = {
    enable = true;
    prefix = "C-Space";
    terminal = "tmux-256color";
    baseIndex = 1;
    mouse = true;
    historyLimit = 10000;
    focusEvents = true;
    plugins = with pkgs.tmuxPlugins; [
      {
        plugin = resurrect;
        extraConfig = ''
          set -g @resurrect-dir '~/.local/state/tmux/resurrect'
          set -g @resurrect-capture-pane-contents 'on'
          set -g @resurrect-pane-contents-area 'visible'
          set -g @resurrect-delete-backup-after '30'
          set -g @resurrect-strategy-vim 'session'
          set -g @resurrect-strategy-nvim 'session'
          set -g @resurrect-hook-post-save-all 'chmod -R go-rwx "$HOME/.local/state/tmux/resurrect"'
        '';
      }
      {
        plugin = smart-splits;
        extraConfig = ''
          set -g @smart-splits_no_wrap \'\' # to disable wrapping. (any value disables wrapping)

          set -g @smart-splits_move_left_key  'C-h' # key-mapping for navigation with Alt
          set -g @smart-splits_move_down_key  'C-j' #  --"--
          set -g @smart-splits_move_up_key    'C-k' #  --"--
          set -g @smart-splits_move_right_key 'C-l' #  --"--

          set -g @smart-splits_resize_left_key  'M-h' # key-mapping for resizing with Ctrl
          set -g @smart-splits_resize_down_key  'M-j' #  --"--
          set -g @smart-splits_resize_up_key    'M-k' #  --"--
          set -g @smart-splits_resize_right_key 'M-l' #  --"--

          set -g @smart-splits_resize_step_size '5' # change the step-size for resizing.
        '';
      }
      {
        plugin = continuum;
        extraConfig = ''
          set -g @continuum-restore 'on'
          set -g @continuum-save-interval '5'
        '';
      }
    ];
    extraConfig = ''
      set -g pane-base-index 1
      setw -g pane-base-index 1
      set -g renumber-windows on

      set -s escape-time 0
      set -s extended-keys on
      set -s extended-keys-format csi-u
      set -as terminal-features ",*:RGB,*:extkeys"
      set -ga terminal-overrides ",*:Tc"

      set -g set-clipboard on
      set -g allow-passthrough on
      set -g status-interval 5

      # Prefix + C-<key> passes the control key to the active pane.
      # Do not bind these to tmux actions; that makes the keys unreachable
      # inside shells, editors, and other full-screen programs.
      bind C-Space send-prefix
      bind C-b send-keys C-b
      bind C-d send-keys C-d
      bind C-g send-keys C-g
      bind C-h send-keys C-h
      bind C-j send-keys C-j
      bind C-k send-keys C-k
      bind C-l send-keys C-l
      bind C-n send-keys C-n
      bind C-p send-keys C-p
      bind C-t send-keys C-t
      bind C-y send-keys C-y

      # Remove old prefix popup bindings left by earlier configs.
      unbind -q g
      unbind -q y
      unbind -q b
      unbind -q d
      unbind -q t

      # Clear legacy root bindings that stole these keys before the prefix
      # pass-through rules existed.
      unbind -n C-1
      unbind -n C-2
      unbind -n C-3
      unbind -n C-4
      unbind -n C-5
      unbind -n C-6
      unbind -n C-7
      unbind -n C-8
      unbind -n C-9

      # Show every prefix binding, not just the few with -N notes.
      bind -N "List all key bindings" ? list-keys -T prefix
      bind / command-prompt -k -p key { list-keys -T prefix "%%" }

      bind x kill-pane
      bind X kill-window
      bind B break-pane

      unbind r
      bind r source-file ~/.config/tmux/tmux.conf

      # Window navigation (C-p/C-n previous/next; C-Tab last)
      bind c new-window -c "#{pane_current_path}"
      bind -N "Choose session" s display-popup -E -w 80% -h 60% -T " Sessions " "${popupPicker}/bin/tmux-popup sessions"
      bind -N "Choose window" w display-popup -E -w 80% -h 60% -T " Windows " "${popupPicker}/bin/tmux-popup windows"
      bind Tab last-window
      bind -n C-p previous-window
      bind -n C-n next-window
      bind -n C-Tab last-window
      bind -n C-S-Tab last-pane
      bind -n C-BTab last-pane

      bind -n M-1 select-window -t 1
      bind -n M-2 select-window -t 2
      bind -n M-3 select-window -t 3
      bind -n M-4 select-window -t 4
      bind -n M-5 select-window -t 5
      bind -n M-6 select-window -t 6
      bind -n M-7 select-window -t 7
      bind -n M-8 select-window -t 8
      bind -n M-9 select-window -t 9

      # Splits & Layout equalizers (Shift key symmetry)
      unbind %
      bind \\ split-window -h -c "#{pane_current_path}"

      unbind \"
      bind - split-window -v -c "#{pane_current_path}"

      bind | select-layout even-horizontal
      bind _ select-layout even-vertical
      bind = select-layout tiled

      bind -r m resize-pane -Z

      set -g mode-keys vi
      set -g status-keys vi

      unbind v
      bind v copy-mode
      bind -T copy-mode-vi v send -X begin-selection
      bind -T copy-mode-vi C-v send -X rectangle-toggle
      bind -T copy-mode-vi H send -X start-of-line
      bind -T copy-mode-vi L send -X end-of-line
      bind -T copy-mode-vi J send -X halfpage-down
      bind -T copy-mode-vi K send -X halfpage-up
      bind -T copy-mode-vi y send -X copy-pipe-and-cancel "wl-copy 2>/dev/null || xclip -selection clipboard"
      bind -T copy-mode-vi Escape send -X cancel
      bind -T copy-mode-vi MouseDragEnd1Pane send -X copy-pipe-and-cancel "wl-copy 2>/dev/null || xclip -selection clipboard"

      # Fine-grained 2-line scroll step for touchscreen finger-drag and trackpad scrolling
      bind -n WheelUpPane if-shell -F -t = "#{mouse_any_flag}" "send-keys -M" "if -Ft= '#{pane_in_mode}' 'send-keys -M' 'select-pane -t=; copy-mode -e; send-keys -M'"
      bind -n WheelDownPane select-pane -t= \; send-keys -M
      bind -T copy-mode-vi WheelUpPane select-pane \; send-keys -X -N 2 scroll-up
      bind -T copy-mode-vi WheelDownPane select-pane \; send-keys -X -N 2 scroll-down

      # Popups live under the prefix; C-g/C-y/C-b stay available to panes.
      bind -N "Lazygit" g display-popup -d "#{pane_current_path}" -w 90% -h 90% -E "lazygit"
      bind -N "Yazi" y display-popup -d "#{pane_current_path}" -w 90% -h 90% -E "yazi"
      bind -N "btop" b display-popup -d "#{pane_current_path}" -w 90% -h 90% -E "btop"
      bind -N "Lazydocker" d display-popup -d "#{pane_current_path}" -w 90% -h 90% -E "lazydocker"

      # Status bar configuration
      set -g status-position top
      set -g status-justify centre
      set -g status-style "bg=default,fg=brightwhite"

      set -g status-left-length 80
      set -g status-right-length 80
      # Continuum's autosave hook must survive this status-right definition.
      set -g status-right '#(${continuumSave}) ${pills.right { text = "%d %b${cfgPills.symbols.separator}%H:%M"; icon = "󱑂"; accent = "magenta"; }} '

      # Left status: Mode pill at left-most, followed by Session pill and Battery pill
      set -g status-left ' ${pills.mode { text = modeText; color = modeColor; }}  ${pills.left { icon = ""; text = "#S"; accent = modeColor; boldIcon = true; }}#{?#(${batteryBin} pct),  ${pills.left { icon = "#(${batteryBin} icon)"; text = "#(${batteryBin} pct)%"; accent = "#(${batteryBin} color)"; iconFg = "white"; }},}'

      # Window status: Rotating color pills across all windows; active window distinguished with illuminated body
      set -g window-status-separator "  "
      set -g window-status-activity-style default
      set -g window-status-bell-style default
      set -g window-status-current-style default
      set -g window-status-format '${
        pills.left {
          icon = "#I";
          text = "#W${windowIcons}";
          accent = windowColor;
          charcoal = "#{?#{||:#{window_bell_flag},#{||:#{window_activity_flag},#{window_silence_flag}}},white,brightblack}";
          charcoalFg = "#{?#{||:#{window_bell_flag},#{||:#{window_activity_flag},#{window_silence_flag}}},black,brightwhite}";
        }
      }'

      set -g window-status-current-format '${pills.left { icon = "#I"; text = "#W${windowIcons}"; accent = windowColor; charcoal = "white"; charcoalFg = "black"; boldText = true; boldIcon = true; }}'

      # Pane & floating popup borders
      set -s theme terminal
      set -g pane-border-lines single
      set -g pane-border-indicators both
      set -g pane-border-style "fg=brightblack,bg=default"
      set -g pane-active-border-style "fg=${modeColor},bg=default"
      set -g popup-border-lines rounded
      set -g popup-style "bg=default,fg=default"
      set -g popup-border-style "fg=${modeColor},bg=default"
      set -g menu-border-lines rounded
      set -g menu-style "bg=default,fg=default"
      set -g menu-border-style "fg=${modeColor},bg=default"
      set -g display-panes-border-style "fg=${modeColor},bg=default"
      set -g tree-mode-border-style "fg=${modeColor},bg=default"
    '';
  };

  home.packages = [
    pkgs.workmux
    pkgs.xclip
    popupPicker
  ];

  home.activation.tmuxReload = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    ${pkgs.coreutils}/bin/install -d -m 700 "${config.xdg.stateHome}/tmux/resurrect"
    if ${pkgs.tmux}/bin/tmux info >/dev/null 2>&1; then
      ${pkgs.tmux}/bin/tmux source-file ~/.config/tmux/tmux.conf >/dev/null 2>&1 || true
    fi
  '';
}
