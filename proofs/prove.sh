#!/usr/bin/env bash
# Checks the Lean model of the power evidence check, then replays scripts/power_observer.py against it.
# Needs Linux x64 or arm64, Node 24.20 or later, npm, curl and Python 3.
set -euo pipefail
cd "$(dirname "$0")"
version=0.0.14
if [ "$(pdd-kit --version 2>/dev/null)" != "pdd-kit $version" ]; then
  case "$(uname -sm)" in
    'Linux x86_64') arch=x64; digest=6d462302a821f026a0dcdb345d1c297eace6e797ae51c11e7634cc31f365e0ce ;;
    'Linux aarch64') arch=arm64; digest=9a1f9b809afe8d3f09228ca853fe617a36b893768c6ebe38a7204929aa087c67 ;;
    *) echo 'Run the proofs on Linux x64 or arm64.' >&2; exit 1 ;;
  esac
  work=$(mktemp -d)
  trap 'rm -rf "$work"' EXIT
  curl --proto '=https' --proto-redir '=https' --retry 3 -fsSL -o "$work/kit.tar.gz" \
    "https://github.com/githubnext/pdd-kit/releases/download/$version/pdd-kit-$version-linux-$arch.tar.gz"
  echo "$digest  $work/kit.tar.gz" | sha256sum --check
  tar xzf "$work/kit.tar.gz" -C "$work"
  (cd "$work/pdd-kit" && npm ci --omit=dev --ignore-scripts --no-audit --no-fund)
  pdd-kit() { node "$work/pdd-kit/bin/pdd-kit.mjs" "$@"; }
fi
export PATH="${ELAN_HOME:-$HOME/.elan}/bin:$PATH"
pdd-kit tool lean install
lake --wfail build
python3 -B replay.py
