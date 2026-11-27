#!/bin/sh
# Installs the Intel Mac build of Herdr from github.com/alzza/herdr-app-intel:
#   curl -fsSL https://github.com/alzza/herdr-app-intel/releases/latest/download/install.sh | sh
# Same layout as upstream's installer: ~/Applications/Herdr.app and
# ~/.local/bin/herdr-app; herdr-core (official macos-x86_64) if missing.
set -eu
repo=${HERDR_INTEL_REPO:-alzza/herdr-app-intel}
bin="$HOME/.local/bin"
fail() { printf 'herdr: %s\n' "$*" >&2; exit 1; }
[ "$(uname -s)" = Darwin ] || fail "macOS only"
[ "$(uname -m)" = x86_64 ] || fail "this build is for Intel Macs"
base="https://github.com/$repo/releases/latest/download"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
curl -fsSL "$base/herdr-app-macos-x86_64.tar.gz" -o "$tmp/app.tar.gz" || fail "download failed"
curl -fsSL "$base/SHA256SUMS" -o "$tmp/SHA256SUMS" || fail "checksum download failed"
want=$(awk '/herdr-app-macos-x86_64.tar.gz/ {print $1}' "$tmp/SHA256SUMS")
[ "$(shasum -a 256 "$tmp/app.tar.gz" | cut -d' ' -f1)" = "$want" ] || fail "checksum mismatch"
tar -xzf "$tmp/app.tar.gz" -C "$tmp"
# Ad hoc build: Finder doesn't pass a login PATH, so give it one (as upstream does).
/usr/libexec/PlistBuddy -c "Add :LSEnvironment:PATH string $bin:/usr/local/bin:/usr/bin:/bin" "$tmp/Herdr.app/Contents/Info.plist" 2>/dev/null || true
/usr/bin/codesign --force --sign - "$tmp/Herdr.app" >/dev/null 2>&1
xattr -dr com.apple.quarantine "$tmp/Herdr.app" 2>/dev/null || true
mkdir -p "$HOME/Applications" "$bin"
rm -rf "$HOME/Applications/Herdr.app"
mv "$tmp/Herdr.app" "$HOME/Applications/Herdr.app"
ln -sfn "$HOME/Applications/Herdr.app/Contents/MacOS/Herdr" "$bin/herdr-app"
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$HOME/Applications/Herdr.app" 2>/dev/null || true
if [ ! -e "$bin/herdr-core" ] && ! command -v herdr-core >/dev/null 2>&1; then
  curl -fsSL https://releases.herdr.dev/core/install.sh | HC_INSTALL_DIR="$bin" sh || printf 'herdr-core did not install; Herdr will offer it.\n'
fi
printf 'Installed %s (%s)\n' "$HOME/Applications/Herdr.app" "$("$bin/herdr-app" --version 2>/dev/null || echo '?')"
