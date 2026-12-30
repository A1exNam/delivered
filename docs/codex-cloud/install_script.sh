#!/bin/sh
bash <<'GODOT_48_SETUP'
set -euo pipefail
umask 077
cd /workspace
test "$(uname -sm)" = "Linux x86_64"
for tool in git curl unzip sha512sum python3 zip; do command -v "$tool" >/dev/null; done
git --version
python3 -c 'from playwright.sync_api import sync_playwright'
if command -v chromium >/dev/null; then
  chromium --version
else
  echo "Chromium не найден. После checkout проекта выполните: python3 tools/chromium_runner.py --install-only"
fi
root=/workspace/.godot-4.8
exe=Godot_v4.8-stable_linux.x86_64
tpl="$root/data/godot/export_templates/4.8.stable"
mkdir -p "$root"/{bin,config,cache} "$(dirname "$tpl")"
stage=$(mktemp -d "$root/.setup.XXXXXXXX")
trap 'rm -rf -- "$stage"' EXIT
cd "$stage"
base=https://github.com/godotengine/godot-builds/releases/download/4.8-stable
fetch() {
  local asset="$1" digest="$2"
  curl -fsSL --proto '=https' --retry 3 --connect-timeout 20 --max-time 1200 -o "$asset" "$base/$asset"
  printf '%s  %s\n' "$digest" "$asset" | sha512sum -c -
}
# SHA-512 pinned from the official 4.8-stable SHA512-SUMS.txt.
if [[ ! -e "$root/$exe" ]]; then
  fetch "$exe.zip" 3b56f9fe8f0ea24c9af9ed820d6f7897664aef4aa0fba5fa8cfc2ed6022782bba1a7a1ca69b940e680b0e942b3e154c651db1609c9eb9c96f31f2fad8352193b
  unzip -q "$exe.zip" "$exe"
  chmod 755 "$exe"
  mv -T "$exe" "$root/$exe"
fi
printf '%s  %s\n' 6d85ecb672228d38d829077729121e6f353bc1fefba60009524afcb833093b4a1f73ff27de118998f82fc2ae1c5a718fbfce3493f61ff1ac277c3714dcee7ee7 "$root/$exe" | sha512sum -c -
if [[ ! -e "$tpl" ]]; then
  archive=Godot_v4.8-stable_export_templates.tpz
  fetch "$archive" 1a9f118018565249d83751c9278940b08c1c00bf5c02951a55741a122cefed497fe7178832ec3818b3887f7adab03b0e4f07b0526080325292d2a08679f7e307
  unzip -q "$archive"
  test "$(cat templates/version.txt)" = 4.8.stable
  mv -T templates "$tpl"
fi
# Check the complete, sorted list of installed template hashes on every run.
manifest=$(cd "$tpl" && export LC_ALL=C && sha512sum -- * | sha512sum)
test "${manifest%% *}" = 7e61343f39c6acfa2ab930a834f518dd888f8e6f9fba2986a0493024125252088205cde26990ffb18fdf572ea44d1554a35d4699e56b499f3e3f40a1ad87e16a
for web in "$tpl"/web*.zip; do unzip -tq "$web"; done
# Only Godot gets these writable paths. Keep the system editor untouched.
cat > godot <<'LAUNCH'
#!/bin/sh
root=/workspace/.godot-4.8
export XDG_DATA_HOME="$root/data" XDG_CONFIG_HOME="$root/config" XDG_CACHE_HOME="$root/cache"
exec "$root/Godot_v4.8-stable_linux.x86_64" "$@"
LAUNCH
if [[ -e "$root/bin/godot" ]]; then
  cmp godot "$root/bin/godot"
else
  install -m 755 godot "$root/bin/godot"
fi
# Reference only, kept outside all project checkouts.
cat > Web.example.cfg <<'WEB'
[preset.0]
name="Web"
platform="Web"
runnable=true
export_filter="all_resources"
include_filter=""
exclude_filter=""
export_path=""

[preset.0.options]
variant/extensions_support=false
variant/thread_support=false
vram_texture_compression/for_desktop=true
vram_texture_compression/for_mobile=true
html/export_icon=true
html/canvas_resize_policy=2
html/focus_canvas_on_start=true
progressive_web_app/enabled=false
WEB
if [[ -e "$root/Web.example.cfg" ]]; then
  cmp Web.example.cfg "$root/Web.example.cfg"
else
  install -m 644 Web.example.cfg "$root/Web.example.cfg"
fi
if [[ ! -e "$root/bin/godot4" ]]; then ln -s godot "$root/bin/godot4"; fi
# Use the existing user PATH when possible. The workspace launchers also
# work on hosts where the home directory is mounted read-only.
if [[ -w "$HOME" && ! -d "$HOME/.local/bin" ]]; then mkdir -p "$HOME/.local/bin"; fi
for name in godot godot4; do
  link="$HOME/.local/bin/$name"
  if [[ -w "$HOME/.local/bin" && ! -L "$link" && ! -e "$link" ]]; then
    ln -s "$root/bin/godot" "$link"
  fi
done
export PATH="$root/bin:$PATH"
for name in godot godot4; do
  version=$("$name" --headless --version)
  echo "$name $version"
  test "$version" = 4.8.stable.official.6b1d9928d
done
GODOT_48_SETUP
