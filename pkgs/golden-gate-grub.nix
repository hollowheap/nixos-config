{
  fetchFromGitHub,
  imagemagick,
  resolution ? "2560x1440",
  runCommand,
}:

runCommand "golden-gate-grub" {
  src = fetchFromGitHub {
    owner = "vinceliuice";
    repo = "grub2-themes";
    rev = "4c5a77125b93f833edc9bf7b14a899faa8ac79c6";
    hash = "sha256-H4IIqM+fmq9t3ZPHGs9kiuoQzau9AhCGQBSfClqQ/44=";
  };
  nativeBuildInputs = [ imagemagick ];
} ''
  mkdir -p "$out"
  cp -r "$src/assets/assets-whitesur/icons-2k" "$out/icons"
  cp "$src/assets/info-2k.png" "$out/info.png"
  cp "$src/common/"{dejavu_sans_24,terminus-18}.pf2 "$out/"

  magick "$src/backgrounds/2k/background-whitesur.jpg" \
    -resize '${resolution}^' -gravity center -extent ${resolution} \
    -colorspace gray -colorspace sRGB -blur 0x16 -fill black -colorize 88% \
    "PNG24:$out/background.png"

  # GRUB stretches the center and edges while preserving the 20 px corners.
  makeBox() {
    local name="$1" fill="$2" part crop
    magick -size 48x48 xc:none -fill "$fill" -draw 'roundrectangle 0,0 47,47 20,20' "$name.png"
    while read -r part crop; do
      magick "$name.png" -crop "$crop" +repage "PNG32:$out/''${name}_$part.png"
    done <<'SLICES'
  nw 20x20+0+0
  n 8x20+20+0
  ne 20x20+28+0
  w 20x8+0+20
  c 8x8+20+20
  e 20x8+28+20
  sw 20x20+0+28
  s 8x20+20+28
  se 20x20+28+28
  SLICES
  }

  # MacTahoe's darker base at 84% opacity and the local 8% filled focus row.
  makeBox panel '#1f1f1fd6'
  makeBox select '#dedede14'

  cp "$src/config/theme-2k.txt" "$out/theme.txt"
  chmod u+w "$out/theme.txt"
  sed -i '/^terminal-box:/d' "$out/theme.txt"
  substituteInPlace "$out/theme.txt" \
    --replace-fail 'desktop-image: "background.jpg"' 'desktop-image: "background.png"' \
    --replace-fail 'left = 30%' 'left = 20%' \
    --replace-fail 'top = 30%' 'top = 24%' \
    --replace-fail 'width = 40%' 'width = 60%' \
    --replace-fail 'height = 40%' 'height = 52%' \
    --replace-fail 'left = 32%' 'left = 20%' \
    --replace-fail 'width = 36%' 'width = 60%' \
    --replace-fail 'item_color = "#cccccc"' 'item_color = "#dadada"' \
    --replace-fail 'selected_item_pixmap_style = "select_*.png"' \
      $'menu_pixmap_style = "panel_*.png"\n  selected_item_pixmap_style = "select_*.png"' \
    --replace-fail 'color = "#cccccc"' 'color = "#afafaf"'
''
