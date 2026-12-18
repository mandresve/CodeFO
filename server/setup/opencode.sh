#!/bin/sh
# Install (or update) the OpenCode CLI in its own folder, without root and without touching the shell profile:
#   sh opencode.sh FOLDER      -> FOLDER/bin/opencode
# The official package comes from the npm registry and its SHA-512 is checked before it is used.
# CodeFO runs it as `cfo agent install opencode`. CFO_NPM_REGISTRY names another registry (a mirror, the tests).
set -eu
dest=${1:?usage: opencode.sh FOLDER}
reg=${CFO_NPM_REGISTRY:-https://registry.npmjs.org}
for c in curl tar openssl; do command -v "$c" >/dev/null 2>&1 || { echo "opencode.sh: '$c' is missing" >&2; exit 1; }; done
case "$(uname -s)" in Linux) os=linux ;; Darwin) os=darwin ;; *) echo "opencode.sh: no package for $(uname -s)" >&2; exit 1 ;; esac
case "$(uname -m)" in x86_64|amd64) cpu=x64 ;; arm64|aarch64) cpu=arm64 ;; *) echo "opencode.sh: no package for $(uname -m)" >&2; exit 1 ;; esac
pkg="cli-$os-$cpu"
if [ "$os" = linux ]; then
  [ "$cpu" = x64 ] && ! grep -q avx2 /proc/cpuinfo 2>/dev/null && pkg="$pkg-baseline"
  ldd --version 2>&1 | grep -qi musl && pkg="$pkg-musl"
fi
mkdir -p "$dest"; tmp=$(mktemp -d "$dest/new.XXXXXX"); trap 'rm -rf "$tmp"' EXIT
curl -fsSL "$reg/@opencode/$pkg/latest" -o "$tmp/meta.json"
field() { tr ',{}' '\n\n\n' < "$tmp/meta.json" | sed -n "s/^ *\"$1\" *: *\"\([^\"]*\)\".*/\1/p" | head -1; }
url=$(field tarball); want=$(field integrity)
case "$want" in sha512-*) ;; *) echo "opencode.sh: the registry gave no SHA-512" >&2; exit 1 ;; esac
curl -fsSL "$url" -o "$tmp/p.tgz"
got="sha512-$(openssl dgst -sha512 -binary "$tmp/p.tgz" | openssl base64 -A)"
[ "$got" = "$want" ] || { echo "opencode.sh: the download does not match its SHA-512; nothing installed" >&2; exit 1; }
mkdir "$tmp/x"; tar xzf "$tmp/p.tgz" -C "$tmp/x"
[ -f "$tmp/x/package/bin/opencode" ] || { echo "opencode.sh: unexpected package layout" >&2; exit 1; }
chmod +x "$tmp/x/package/bin/opencode"; mkdir -p "$dest/bin"
mv -f "$tmp/x/package/bin/opencode" "$dest/bin/opencode"   # a rename: agents already running keep the old file
"$dest/bin/opencode" --version
