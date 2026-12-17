#!/bin/sh
#
# Builds the distfile of the FreeBSD port security/certimate from the
# upstream release.  Usage: sh make-kits.sh <version> <output directory>
#
# Needs a network connection, Node.js 24 or newer with npm 11.10 or newer,
# xz and fetch(1).  Run it on FreeBSD amd64, because the npm packages bring
# native binaries for the platform they are installed on.
#
# Result:
#   certimate-buildkit-<version>.tar.xz   node_modules to build the web UI

set -e

if [ $# -ne 2 ]; then
	echo "usage: $0 <version> <output directory>" >&2
	exit 1
fi

version=$1
out=$(cd "$2" && pwd)
work=$(mktemp -d /tmp/certimate-kits.XXXXXX)
export HOME="${work}"
cd "${work}"

fetch -q -o upstream.tar.gz "https://github.com/certimate-go/certimate/archive/refs/tags/v${version}.tar.gz"
tar -xzf upstream.tar.gz
src="${work}/certimate-${version}"

# The pinned package-lock.json resolves every package from a mirror of the
# npm registry.  The integrity hashes are the same, so the packages are
# fetched from registry.npmjs.org instead.  The install scripts are not
# run, none of them is needed to build the web UI.
(cd "${src}/ui" && npm ci --ignore-scripts \
    --registry=https://registry.npmjs.org/ --replace-registry-host=always)
mkdir -p buildkit/ui
mv "${src}/ui/node_modules" buildkit/ui/node_modules
rm -rf buildkit/ui/node_modules/.vite buildkit/ui/node_modules/.vite-temp \
    buildkit/ui/node_modules/.cache
tar -C buildkit -cJf "${out}/certimate-buildkit-${version}.tar.xz" ui

rm -rf "${work}"
(cd "${out}" && sha256 certimate-buildkit-"${version}".tar.xz)
