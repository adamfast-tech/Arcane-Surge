#!/usr/bin/env bash
# Installe les outils nécessaires dans un répertoire utilisateur dédié.
set -euo pipefail

version=4.7.2
prefix=${ARCANE_CLOUD_DIR:-${TMPDIR:-/tmp}/arcane-cloud-$UID}
export XDG_DATA_HOME=${XDG_DATA_HOME:-$prefix/data}
export XDG_CACHE_HOME=${XDG_CACHE_HOME:-$prefix/cache}
export PATH="$prefix/bin:$PATH"
mkdir -p "$prefix/bin" "$XDG_CACHE_HOME"

for tool in curl unzip python3 node npm; do
    command -v "$tool" >/dev/null || { echo "Prérequis système absent : $tool" >&2; exit 1; }
done

scratch=$(mktemp -d "$prefix/setup.XXXXXXXX")
trap 'rm -rf -- "$scratch"' EXIT
base="https://github.com/godotengine/godot/releases/download/$version-stable"
download() {
    curl -fsSL --retry 2 -o "$scratch/$1" "$base/$1"
}

if ! command -v godot >/dev/null || [[ $(godot --version) != "$version.stable.official."* ]]; then
    [[ $(uname -sm) == 'Linux x86_64' ]] || { echo "Installation Godot automatisée pour Linux x86_64." >&2; exit 1; }
    binary="Godot_v$version-stable_linux.x86_64"
    download "$binary.zip"
    unzip -q "$scratch/$binary.zip" "$binary" -d "$scratch"
    install -m 755 "$scratch/$binary" "$prefix/bin/godot"
fi

templates="$XDG_DATA_HOME/godot/export_templates/$version.stable"
if [[ ! -s "$templates/web_nothreads_release.zip" || ! -s "$templates/web_nothreads_debug.zip" ]]; then
    archive="Godot_v$version-stable_export_templates.tpz"
    archive_path=${ARCANE_GODOT_TEMPLATES_ARCHIVE:-$scratch/$archive}
    if [[ -z ${ARCANE_GODOT_TEMPLATES_ARCHIVE:-} ]]; then
        download "$archive"
    fi
    unzip -q -j "$archive_path" 'templates/web_nothreads_*.zip' templates/version.txt -d "$scratch"
    grep -Fxq "$version.stable" "$scratch/version.txt" || {
        echo "L’archive de modèles ne correspond pas à Godot $version." >&2
        exit 1
    }
    mkdir -p "$templates"
    install -m 644 "$scratch"/web_nothreads_*.zip "$scratch/version.txt" "$templates"
fi

export PYTHONPATH="$prefix/python${PYTHONPATH:+:$PYTHONPATH}"
if ! python3 -c 'from PIL import Image' 2>/dev/null; then
    python3 -m pip install --no-cache-dir --only-binary=:all: --target "$prefix/python" Pillow==13.0.0
fi

export NODE_PATH="$prefix/node/node_modules${NODE_PATH:+:$NODE_PATH}"
export PLAYWRIGHT_BROWSERS_PATH=${PLAYWRIGHT_BROWSERS_PATH:-$prefix/browsers}
if ! node -e 'require("playwright")' 2>/dev/null; then
    npm --cache "$prefix/npm-cache" install --prefix "$prefix/node" --no-audit --no-fund playwright@1.62.1
fi
if [[ -z ${ARCANE_CHROMIUM:-} ]] && ! command -v chromium >/dev/null; then
    if ! node -e 'require("node:fs").accessSync(require("playwright").chromium.executablePath(), require("node:fs").constants.X_OK)' 2>/dev/null; then
        playwright_dir=$(dirname "$(node -p 'require.resolve("playwright/package.json")')")
        node "$playwright_dir/cli.js" install chromium --no-shell
    fi
fi

echo "Installation vérifiable avec tools/verify_cloud.sh"
