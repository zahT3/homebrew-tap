#!/bin/bash
# Installs Formula/copperkey.rb from this checkout and uses the installed copperkey on a throwaway keychain.
# For CI: it adds a tap and a formula to the Homebrew it runs on.
set -euo pipefail
unset COPPERKEY_AUTH
cd "$(dirname "$0")/.."
brew --version
brew tap-new --no-git zaht3/tap >/dev/null
TAPPED=$(brew --repository)/Library/Taps/zaht3/homebrew-tap/Formula/copperkey.rb
F=zaht3/tap/copperkey
# Start from 0.2.0, the first release in this tap, so that the formula under test is reached by an upgrade.
sed -e 's|^  url .*|  url "https://github.com/zahT3/copperkey/archive/refs/tags/v0.2.0.tar.gz"|' \
    -e 's|^  sha256 .*|  sha256 "648d24c84b3af544e8829601733aa7e554e5123f40e28b84c8b9bc7e55e4e266"|' \
    -e '/^  version /d' Formula/copperkey.rb > "$TAPPED"
brew install --build-from-source "$F"

CK=$(brew --prefix)/bin/copperkey
HELPER=$(brew --prefix)/opt/copperkey/libexec/copperkey-auth
T=$(mktemp -d)
export COPPERKEY_KEYCHAIN="$T/test.keychain-db" COPPERKEY_HOME="$T/state"
trap 'security delete-keychain "$COPPERKEY_KEYCHAIN" 2>/dev/null || true; rm -rf "$T"' EXIT
security create-keychain -p test "$COPPERKEY_KEYCHAIN"
security unlock-keychain -p test "$COPPERKEY_KEYCHAIN"

value=sk-test-homebrew-0123456789
printf '%s\n' "$value" | "$CK" add BREW_API_KEY
[ "$("$CK" get BREW_API_KEY)" = "$value" ]

cp Formula/copperkey.rb "$TAPPED"
brew upgrade --build-from-source "$F"
[ "$("$CK" --version)" != "copperkey 0.2.0" ]
brew style "$F"
brew audit --strict "$F"
brew test "$F"
# The key stored before the upgrade is still there.
[ "$("$CK" get BREW_API_KEY)" = "$value" ]
# The child sees the key; captured output does not.
[ "$("$CK" run BREW_API_KEY -- sh -c 'echo "${#BREW_API_KEY} $BREW_API_KEY"')" = "${#value} [copperkey:BREW_API_KEY]" ]
# Protected keys must trust the path that survives `brew upgrade`, not the one with the version in it.
"$CK" edit BREW_API_KEY --protect
security dump-keychain -a "$COPPERKEY_KEYCHAIN" > "$T/acl"
grep -qF "$HELPER" "$T/acl"
! grep -qF "/Cellar/" "$T/acl" || { echo "the access list names a versioned path" >&2; exit 1; }
# init moves a key out of a file and reads it back. HOME is a scratch folder: init also looks at app configs.
mkdir -p "$T/home/app"
echo 'APP_API_KEY=sk-test-init-0123456789' > "$T/home/app/.env"
HOME="$T/home" "$CK" init "$T/home/app" --yes
! grep -qF sk-test-init "$T/home/app/.env" || { echo "init left the key in .env" >&2; exit 1; }
[ "$("$CK" get APP_API_KEY)" = sk-test-init-0123456789 ]
echo "homebrew: ok"
