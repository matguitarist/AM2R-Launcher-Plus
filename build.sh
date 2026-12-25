#!/bin/zsh
# Builds AM2RLauncherPlus and installs it to ~/Applications/AM2RLauncherPlus.app.
# Build products live in ~/Library/Developer/AM2RLauncherPlus, outside the repo
# (and outside Dropbox or iCloud, which would try to sync them).
#
# Usage: ./build.sh            release build, install
#        ./build.sh --debug    debug build, install
#        ./build.sh --open     install, then quit the running copy and open the new one
set -euo pipefail
here=${0:A:h}
name="AM2RLauncherPlus"
scratch="$HOME/Library/Developer/$name/build"
config=release
[[ " $* " == *" --debug "* ]] && config=debug

# Signs with your Apple Development certificate (Xcode > Settings > Accounts), else your
# Developer ID one, else ad hoc, which is fine for your own Mac.
# Each certificate is tried on a small file first: one can be listed and still not sign (its
# intermediate certificate is missing, the keychain is locked).
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
can_sign() {
  cp /usr/bin/true "$work/probe"
  codesign --force --timestamp=none --sign "$1" "$work/probe" >/dev/null 2>&1
}
identity="${SIGN_IDENTITY:-}"
if [[ -z "$identity" ]]; then
  # The certificate's hash, not its name: two certificates can share a name.
  known=$(security find-identity -v -p codesigning 2>/dev/null || true)
  for kind in "Apple Development" "Developer ID Application"; do
    for hash in $(print -r -- "$known" | grep "\"$kind: " | awk '{print $2}'); do
      if can_sign $hash; then identity=$hash; break 2; fi
      echo "warning: the certificate $hash ($kind) can't sign, trying the next one"
    done
  done
fi
[[ -n "$identity" ]] || identity=-

compile() {
  local result=0
  swift build -c $config --package-path "$here" --scratch-path "$scratch" >"$work/build.log" 2>&1 || result=$?
  grep -E "error|warning|Build complete" "$work/build.log" | grep -v "^\[" || true
  return $result
}
bin="$scratch/$config/$name"
newer_source() { find "$here/Sources" -name '*.swift' -newer "$bin" | head -1; }
compile || { echo "build failed"; exit 1; }
[[ -x "$bin" ]] || { echo "build failed: no $bin"; exit 1; }
# The build worked, so a binary older than a source only means that nothing had to be linked (a
# branch switch, a comment). Linking it again gives it a new date; if not, something was skipped.
if [[ -n "$(newer_source)" ]]; then
  rm -f "$bin"
  compile || { echo "build failed"; exit 1; }
  [[ -x "$bin" && -z "$(newer_source)" ]] || { echo "build failed: the binary is still older than its sources"; exit 1; }
fi

# Put together beside the build, and installed only once its signature is good.
installed="$HOME/Applications/$name.app"
app="$scratch/stage/$name.app"
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp "$bin" "$app/Contents/MacOS/$name"
# Version from VERSION (tools/release.sh sets it); the build number is the date, so it always grows (Sparkle compares it).
sed -e "s/__BUILD__/$(date +%Y%m%d%H%M)/" -e "s/__VERSION__/$(cat "$here/VERSION")/" "$here/Info.plist.in" > "$app/Contents/Info.plist"
# Package resources (LogKit's viewer strings): Bundle.module finds them in Contents/Resources.
for bundle in "$scratch/$config"/*.bundle(N); do cp -R "$bundle" "$app/Contents/Resources/"; done
# Sparkle (launcher updates, S-032), next to the executable's @executable_path/../Frameworks rpath.
mkdir -p "$app/Contents/Frameworks"
cp -R "$scratch/$config/Sparkle.framework" "$app/Contents/Frameworks/"
# The About window's credits.
cp -X "$here/Resources/Credits.rtf" "$app/Contents/Resources/"
# Release notes: What's New shows release-notes/<version>.md the first time a new version opens.
[[ -d "$here/release-notes" ]] && cp -R "$here/release-notes" "$app/Contents/Resources/"
# The icon: Icon/AppIcon.icon -> Resources/Assets.car + AppIcon.icns, rebuilt when it changed.
if [[ -d "$here/Icon/AppIcon.icon" ]]; then
  car="$here/Resources/Assets.car"
  if [[ ! -f "$car" || -n "$(find "$here/Icon/AppIcon.icon" -newer "$car" | head -1)" ]]; then
    "$here/tools/make_icon.sh"
  fi
  cp -X "$car" "$here/Resources/AppIcon.icns" "$app/Contents/Resources/"
fi
# The game engine: Butterscotch (AGPL-3.0) as the helper app AM2R.app, with its source pointers (S-007).
"$here/tools/build-butterscotch.sh"
engine="$HOME/Library/Developer/$name/engine"
helper="$app/Contents/Helpers/AM2R.app"
mkdir -p "$helper/Contents/MacOS" "$helper/Contents/Resources" "$app/Contents/Resources/Engine"
cp "$engine/butterscotch" "$helper/Contents/MacOS/butterscotch"
cp "$here/Engine/Info.plist" "$helper/Contents/Info.plist"
[[ -f "$here/Resources/AppIcon.icns" ]] && cp -X "$here/Resources/AppIcon.icns" "$helper/Contents/Resources/"
cp "$engine/LICENSE" "$app/Contents/Resources/Engine/LICENSE"
cp "$engine/VERSION" "$app/Contents/Resources/Engine/VERSION"
cp "$here/patches/butterscotch/all-current.patch" "$app/Contents/Resources/Engine/butterscotch-am2r.patch"
cp "$here/Engine/README.md" "$app/Contents/Resources/Engine/README.md"
xattr -cr "$app"
# Inside out: Sparkle's helpers, the framework, the engine, then the app. SIGN_OPTIONS adds the hardened runtime for releases.
sign() {
  local options=(--force --sign "$identity" ${=SIGN_OPTIONS:-})
  [[ "$identity" == - || -n "${SIGN_OPTIONS:-}" ]] || options+=(--timestamp=none)
  codesign $options "$@" >"$work/sign.log" 2>&1 && return
  cat "$work/sign.log"
  echo "signing failed with $identity; $installed is unchanged"
  exit 1
}
sparkle="$app/Contents/Frameworks/Sparkle.framework/Versions/B"
for item in "$sparkle/XPCServices/Installer.xpc" "$sparkle/XPCServices/Downloader.xpc" "$sparkle/Autoupdate" "$sparkle/Updater.app"; do
  [[ -e "$item" ]] && sign "$item"
done
sign "$app/Contents/Frameworks/Sparkle.framework"
sign "$helper"
sign "$app"
codesign --verify --deep --strict "$app" || { echo "the signature doesn't verify; $installed is unchanged"; exit 1; }
mkdir -p "$HOME/Applications"
rm -rf "$installed"
mv "$app" "$installed"
echo "installed $installed (signed: ${identity})"

if [[ " $* " == *" --open "* ]]; then
  osascript -e "quit app \"$name\"" 2>/dev/null || true
  sleep 0.5
  open "$installed"
fi
