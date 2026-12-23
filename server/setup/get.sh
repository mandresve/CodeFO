#!/bin/sh
# Install (or update) a program CodeFO's projects need in its own folder, without root and without touching the shell profile:
#   sh get.sh node FOLDER [MIN]   -> FOLDER/bin/node, npm, npx: the newest LTS that runs here, MIN (22.22) or newer
#   sh get.sh uv FOLDER           -> FOLDER/bin/uv
# Official packages; the published SHA-256 is checked before anything is used. What was in FOLDER stays if something fails.
# CodeFO runs it by itself (cfo init, cfo deps, cfo tools). CFO_NODE_DIST and CFO_UV_DIST name mirrors (or the tests).
set -eu
what=${1:-}; dest=${2:?usage: get.sh node|uv FOLDER [MIN]}; min=${3:-0.0}
bad() { echo "get.sh: $*" >&2; exit 1; }
for c in curl tar awk; do command -v "$c" >/dev/null 2>&1 || bad "'$c' is missing"; done
case "$(uname -s)" in Linux) os=linux ;; Darwin) os=darwin ;; *) bad "no package for $(uname -s)" ;; esac
case "$(uname -m)" in x86_64|amd64) cpu=x64 ;; arm64|aarch64) cpu=arm64 ;; *) bad "no package for $(uname -m)" ;; esac
mkdir -p "$(dirname "$dest")"; tmp=$(mktemp -d "$dest.new.XXXXXX"); trap 'rm -rf "$tmp"' EXIT; trap 'exit 1' HUP INT TERM
sum() { if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d' ' -f1; }
fetch() {   # fetch URL WANTED_SUM — unpacked in $tmp/x
  rm -rf "$tmp/x"; mkdir "$tmp/x"; [ -n "$2" ] || return 1
  curl -fsSL "$1" -o "$tmp/p.tgz" || return 1
  [ "$(sum "$tmp/p.tgz")" = "$2" ] || bad "the download does not match its SHA-256; nothing installed"
  tar xzf "$tmp/p.tgz" -C "$tmp/x" --strip-components 1
}
put() {   # the new folder takes the place of the old one
  [ ! -e "$dest" ] || mv "$dest" "$tmp/old"
  mv "$1" "$dest"
}
case "$what" in
  node)
    base=${CFO_NODE_DIST:-https://nodejs.org/dist}
    curl -fsSL "$base/index.tab" -o "$tmp/index"
    # Newest first; the newest version of each LTS line that is MIN or newer. An old Linux may not run the newest line.
    list=$(awk -F '\t' -v min="$min" 'NR == 1 { for (i = 1; i <= NF; i++) if ($i == "lts") l = i; next }
      l && $l != "-" { split(substr($1, 2), v, "."); split(min, m, "."); if (seen[v[1]]++) next
        if (v[1] + 0 > m[1] + 0 || (v[1] + 0 == m[1] + 0 && v[2] + 0 >= m[2] + 0)) print $1 }' "$tmp/index" | head -3)
    [ -n "$list" ] || bad "no LTS version of Node is $min or newer"
    for v in $list; do
      f="node-$v-$os-$cpu.tar.gz"
      curl -fsSL "$base/$v/SHASUMS256.txt" -o "$tmp/sums" || continue
      fetch "$base/$v/$f" "$(awk -v f="$f" '$2 == f { print $1 }' "$tmp/sums")" || continue
      "$tmp/x/bin/node" --version >/dev/null 2>&1 || continue
      put "$tmp/x"; echo "node $("$dest/bin/node" --version)"; exit 0
    done
    bad "none of these runs here: $(echo $list)" ;;
  uv)
    case "$cpu" in x64) a=x86_64 ;; *) a=aarch64 ;; esac
    case "$os" in linux) f="uv-$a-unknown-linux-musl.tar.gz" ;; *) f="uv-$a-apple-darwin.tar.gz" ;; esac
    base=${CFO_UV_DIST:-https://github.com/astral-sh/uv/releases/latest/download}
    curl -fsSL "$base/$f.sha256" -o "$tmp/sums"
    fetch "$base/$f" "$(cut -d' ' -f1 "$tmp/sums")" || bad "cannot download uv"
    "$tmp/x/uv" --version >/dev/null 2>&1 || bad "uv does not run here"
    mkdir "$tmp/y" "$tmp/y/bin"; mv "$tmp/x/uv" "$tmp/y/bin/uv"; put "$tmp/y"; "$dest/bin/uv" --version ;;
  *) bad "unknown program '$what' (node, uv)" ;;
esac
