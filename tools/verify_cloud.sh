#!/usr/bin/env bash
# Vérifie les outils installés sans modifier le projet ni consommer de crédits PixelLab.
set -uo pipefail

version=4.7.2
prefix=${ARCANE_CLOUD_DIR:-${TMPDIR:-/tmp}/arcane-cloud-$UID}
export PATH="$prefix/bin:$PATH"
export XDG_DATA_HOME=${XDG_DATA_HOME:-$prefix/data}
export XDG_CACHE_HOME=${XDG_CACHE_HOME:-$prefix/cache}
export PYTHONPATH="$prefix/python${PYTHONPATH:+:$PYTHONPATH}"
export NODE_PATH="$prefix/node/node_modules${NODE_PATH:+:$NODE_PATH}"
export PLAYWRIGHT_BROWSERS_PATH=${PLAYWRIGHT_BROWSERS_PATH:-$prefix/browsers}
mkdir -p "$XDG_CACHE_HOME" || exit 1

fail=0
check() {
    if ! "$@"; then
        printf 'Échec : %s\n' "$1" >&2
        fail=1
    fi
}

check git --version
check python3 --version
check python3 -c 'from PIL import Image; print("Pillow", Image.__version__)'
check node --version

godot_version=$(godot --version) || godot_version=
if [[ "$godot_version" == "$version.stable.official."* ]]; then
    printf 'Godot %s\n' "$godot_version"
else
    printf 'Godot %s attendu, version détectée : %s\n' "$version" "${godot_version:-absente}" >&2
    fail=1
fi

templates="$XDG_DATA_HOME/godot/export_templates/$version.stable"
for variant in debug release; do
    template="$templates/web_nothreads_$variant.zip"
    if unzip -tq "$template" >/dev/null 2>&1; then
        printf 'Modèle Web sans threads (%s) : OK\n' "$variant"
    else
        printf 'Modèle Web sans threads (%s) absent ou illisible\n' "$variant" >&2
        fail=1
    fi
done

export ARCANE_CHROMIUM=${ARCANE_CHROMIUM:-$(command -v chromium || true)}
check node <<'JS'
const { chromium } = require('playwright');
(async () => {
    const browser = await chromium.launch({
        executablePath: process.env.ARCANE_CHROMIUM || undefined,
        channel: process.env.ARCANE_CHROMIUM ? undefined : 'chromium',
        args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'],
    });
    try {
        const page = await browser.newPage();
        const renderer = await page.evaluate(() => {
            const gl = document.createElement('canvas').getContext('webgl2');
            const debug = gl?.getExtension('WEBGL_debug_renderer_info');
            return debug && gl.getParameter(debug.UNMASKED_RENDERER_WEBGL);
        });
        if (!/swiftshader/i.test(renderer || '')) throw new Error('WebGL 2 avec SwiftShader indisponible');
        console.log('Playwright', require('playwright/package.json').version, '– Chromium', browser.version());
        console.log('WebGL 2 :', renderer);
    } finally {
        await browser.close();
    }
})().catch(error => { console.error(error.message); process.exitCode = 1; });
JS

check python3 <<'PY'
import os
import urllib.error
import urllib.request


class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        return None


key = os.environ.get("PIXELLAB_API_KEY")
print("PIXELLAB_API_KEY :", "présente" if key else "absente", flush=True)
request = urllib.request.Request("https://api.pixellab.ai/v2/balance")
if key:
    request.add_header("Authorization", "Bearer " + key)
try:
    with urllib.request.build_opener(NoRedirect).open(request, timeout=15) as response:
        status = response.status
except urllib.error.HTTPError as error:
    status = error.code
except (OSError, ValueError):
    print("PixelLab : requête HTTPS impossible")
    raise SystemExit(1)
print(f"PixelLab GET /v2/balance : HTTP {status}")
raise SystemExit(status != 200 and not (not key and status in (401, 403)))
PY

exit "$fail"
