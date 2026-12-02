{ templatesDir
, wallustConfigDir
, stateFile
, wallust-palette
, noctalia
, gawk
, jq
, mactahoe-gtk-accent
, mactahoe-icon-accent
, openrgb-with-all-plugins
, procps
, hyprland
, writeShellScript
}:
let
  base16 = import ../lib/base16-default-dark.nix;
in
writeShellScript "noctalia-wallpaper-hook" ''
  set -o pipefail
  wp="$NOCTALIA_WALLPAPER_PATH"
  if [ ! -f "$wp" ]; then
    wp="$(${gawk}/bin/awk -F'"' '/^\[wallpaper\.last\]/{f=1;next} /^\[/{f=0} f&&/^path =/{print $2; exit}' "${stateFile}" 2>/dev/null || true)"
  fi

  render_theme() {
    ${wallust-palette}/bin/wallust-palette --config-dir "${wallustConfigDir}" \
      --templates-dir "${templatesDir}" --apply "$@"
  }

  wallpaper_accent() {
    ${noctalia}/bin/noctalia theme "$wp" --dark "$@" 2>/dev/null |
      ${jq}/bin/jq -er '.primary | strings | select(test("^#[0-9a-fA-F]{6}$"))'
  }

  if [ -f "$wp" ] && color="$(wallpaper_accent --scheme faithful || wallpaper_accent)" && render_theme --image "$wp"; then
    source=wallpaper
    scheme=faithful
  else
    render_theme --fallback || exit "$?"
    source=custom
    scheme=base16-default-dark
    color="${base16.base0D}"
  fi

  if current="$(${noctalia}/bin/noctalia msg color-scheme-get 2>/dev/null)" &&
      [ "$current" != "$source $scheme" ]; then
    ${noctalia}/bin/noctalia msg color-scheme-set "$source" "$scheme"
  fi

  ${mactahoe-gtk-accent}/bin/mactahoe-gtk-accent "$color"
  ${mactahoe-icon-accent}/bin/mactahoe-icon-accent --apply "$color" dark
  rgb="''${color#\#}"
  ${openrgb-with-all-plugins}/bin/openrgb --noautoconnect --client 127.0.0.1:6742 -m static -c "$rgb" 2>/dev/null || \
    ${openrgb-with-all-plugins}/bin/openrgb --noautoconnect --client 127.0.0.1:6742 -c "$rgb" 2>/dev/null || true
  ${hyprland}/bin/hyprctl reload config-only 2>/dev/null || true
  ${procps}/bin/pkill wvkbd-mobintl 2>/dev/null || true
''
