#!/usr/bin/env bash
# Build a release-style DMG from the macOS 11 build tree.
#
# The DMG bundles the whole pixi environment next to FreeCAD.app, so it can be
# downloaded and opened without a local pixi installation. It is ad-hoc signed:
# macOS Gatekeeper still requires the user to confirm the first launch.

set -euo pipefail

root="$(git rev-parse --show-toplevel)"
cd "$root"

cmake --install build/macos11-release

prefix="${CONDA_PREFIX:?CONDA_PREFIX is not set; run this through pixi}"
mv "$prefix/bin/FreeCAD" "$prefix/bin/freecad" 2>/dev/null || true
mv "$prefix/bin/FreeCADCmd" "$prefix/bin/freecadcmd" 2>/dev/null || true

bundle_bin="$root/package/bundle/.pixi/envs/default/bin"
if [[ ! -x "$bundle_bin/dmgbuild" ]]; then
    echo "dmgbuild is missing; run 'pixi install --locked' in package/bundle first" >&2
    exit 1
fi
export PATH="$PATH:$bundle_bin"

export BUNDLE_PREFIX="$prefix"
export BUNDLE_PIXI_MANIFEST="$root/contrib/macos11/pixi.toml"
export BUILD_TAG="${BUILD_TAG:-macos11-local}"
export MACOS_DEPLOYMENT_TARGET="${MACOS_DEPLOYMENT_TARGET:-11.0}"
export UPLOAD_RELEASE=false

cd "$root/package/bundle/osx"
bash create_bundle.sh
