#!/usr/bin/env bash
set -euo pipefail

# Install helper for Holyrics on Omarchy (Hyprland/Wayland).
# Review before running. Assumes Holyrics is already installed in /opt/Holyrics.
# Optional overrides:
#   PRIMARY_OUTPUT=eDP-1 PROJECTOR_OUTPUT=HDMI-A-1 ./install.sh

PRIMARY_OUTPUT="${PRIMARY_OUTPUT:-eDP-1}"
PROJECTOR_OUTPUT="${PROJECTOR_OUTPUT:-HDMI-A-1}"

HYPR_DIR="$HOME/.config/hypr"
HOLYRICS_LUA="$HYPR_DIR/holyrics.lua"
HYPR_LAND="$HYPR_DIR/hyprland.lua"
AUTOSTART="$HYPR_DIR/autostart.lua"
MONITORS="$HYPR_DIR/monitors.lua"
GTK2_URL="https://archive.archlinux.org/packages/g/gtk2/gtk2-2.24.33-5-x86_64.pkg.tar.zst"
GTK2_PKG="/tmp/gtk2-holyrics.pkg.tar.zst"

if [ ! -f "/opt/Holyrics/Holyrics.jar" ]; then
  cat >&2 <<'EOF'
Warning: /opt/Holyrics/Holyrics.jar not found. Install Holyrics first:
  cd ~/Downloads
  aria2c -x 8 -s 8 -k 1M -o Holyrics-linux-setup.zip 'https://holyrics.com.br/download/app/download-setup-linux.php'
  unzip -o Holyrics-linux-setup.zip
  ./Holyrics-linux-setup-2.30.0.run --appimage-extract
  cd squashfs-root && ./AppRun --mode text --prefix /opt/Holyrics
Then run this script again.
EOF
fi

echo "==> Checking GTK2 (JavaFX 8 dependency)..."
if ! ldconfig -p 2>/dev/null | grep -q "libgtk-x11-2.0.so.0"; then
  echo "GTK2 not found. Downloading from Arch Linux Archive..."
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$GTK2_URL" -o "$GTK2_PKG"
  elif command -v wget >/dev/null 2>&1; then
    wget -q "$GTK2_URL" -O "$GTK2_PKG"
  else
    echo "Error: neither curl nor wget is installed." >&2
    exit 1
  fi
  sudo pacman -U --noconfirm "$GTK2_PKG"
  rm -f "$GTK2_PKG"
else
  echo "GTK2 already present."
fi

echo "==> Creating desktop entry and icon..."
mkdir -p "$HOME/.local/share/applications" "$HOME/.local/share/icons"
if [ -f "/opt/Holyrics/holyrics.png" ]; then
  cp -f "/opt/Holyrics/holyrics.png" "$HOME/.local/share/icons/holyrics.png"
fi

cat > "$HOME/.local/share/applications/holyrics.desktop" <<'DESKTOP'
[Desktop Entry]
Name=Holyrics
Comment=Agilidade, praticidade e organização na apresentação de letras e versículos
Icon=holyrics
Exec=/opt/Holyrics/Holyrics/jre/bin/java -Xmx800m -Xms800m -XX:MaxDirectMemorySize=512m -Dfile.encoding=UTF-8 -Dsun.java2d.d3d=false -jar /opt/Holyrics/Holyrics.jar
Categories=AudioVideo;
Keywords=projection,multimedia,videos,music,songs,worship
StartupNotify=false
Terminal=false
Type=Application
DESKTOP

if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true
fi

echo "==> Writing Hyprland window rules for Holyrics (projector: $PROJECTOR_OUTPUT)..."
cat > "$HOLYRICS_LUA" <<LUA
-- Holyrics é um app X11/Java; manter janelas flutuantes para o tiler
-- do Hyprland não gerenciá-las (foi feito para WMs não-tiling).
o.window("Holyrics", { float = true, no_blur = true, opaque = true })

-- Camadas de vídeo de fundo do Holyrics: só vão para o projetor ($PROJECTOR_OUTPUT),
-- sem fullscreen para não competir com a janela pública.
o.window({ class = "Holyrics", title = "^Presentation - Video BG Layer.*$" }, {
  float = true,
  monitor = "$PROJECTOR_OUTPUT",
  no_anim = true,
  no_focus = true,
  no_blur = true,
  opaque = true,
  no_dim = true,
  no_shadow = true,
  ["hyprbars:no_bar"] = true,
})

-- Só a janela pública e o papel de parede público vão para o projetor em
-- fullscreen, sem roubar foco, sem blur/dim/sombra e mantendo a tela acesa.
o.window({ class = "Holyrics", title = "^(Presentation - Public|Wallpaper - Public)$" }, {
  float = true,
  fullscreen = true,
  monitor = "$PROJECTOR_OUTPUT",
  no_anim = true,
  no_focus = true,
  no_blur = true,
  opaque = true,
  no_dim = true,
  no_shadow = true,
  idle_inhibit = "always",
  ["hyprbars:no_bar"] = true,
})
LUA

echo "==> Ensuring hyprland.lua loads holyrics rules..."
if ! grep -q 'require("hypr.holyrics")' "$HYPR_LAND"; then
  if grep -q 'require("default.hypr.toggles")' "$HYPR_LAND"; then
    sed -i '/require("default.hypr.toggles")/i require("hypr.holyrics")' "$HYPR_LAND"
  else
    echo 'require("hypr.holyrics")' >> "$HYPR_LAND"
  fi
fi

echo "==> Ensuring autostart sets XWayland primary output ($PRIMARY_OUTPUT)..."
if ! grep -q "xrandr --output $PRIMARY_OUTPUT --primary" "$AUTOSTART"; then
  cat >> "$AUTOSTART" <<LUA

hl.on("hyprland.start", function()
  hl.exec_cmd("xrandr --output $PRIMARY_OUTPUT --primary")
end)
LUA
fi

echo "==> Ensuring projector scale rule (scale 1) for $PROJECTOR_OUTPUT in monitors.lua..."
touch "$MONITORS"
if ! grep -q "hl.monitor({ output = \"$PROJECTOR_OUTPUT\"" "$MONITORS"; then
  cat >> "$MONITORS" <<LUA

-- Projetor BenQ (800x600): escala 1. Sem isso o Hyprland usa escala 2 e a
-- projeção fica com metade da resolução lógica (400x300).
hl.monitor({ output = "$PROJECTOR_OUTPUT", mode = "preferred", position = "auto", scale = 1 })
LUA
fi

echo "==> Installing Bebas Neue font (optional)..."
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ -d "$SCRIPT_DIR/fonts/bebas-neue" ]; then
  shopt -s nullglob
  font_files=("$SCRIPT_DIR/fonts/bebas-neue/"*.ttf "$SCRIPT_DIR/fonts/bebas-neue/"*.otf)
  shopt -u nullglob
  if [ ${#font_files[@]} -gt 0 ]; then
    mkdir -p "$HOME/.local/share/fonts/bebas-neue"
    cp "${font_files[@]}" "$HOME/.local/share/fonts/bebas-neue/"
    fc-cache -f
    echo "Bebas Neue installed."
  else
    echo "No font files found in $SCRIPT_DIR/fonts/bebas-neue; skipping."
  fi
else
  echo "Font directory not found in repo; skipping."
fi

echo "==> Reloading Hyprland..."
hyprctl reload
echo "Config errors:"
hyprctl configerrors || true

echo "Done. Open Holyrics and test the projection."
