#!/bin/sh
#
# Builds the distfile of the FreeBSD port security/certimate from the
# upstream release.  Usage: sh make-kits.sh <version> <output directory>
#
# Needs a network connection, Node.js 24 or newer with npm 11.10 or newer,
# Go 1.26 (set GO if it is not called go), xz and fetch(1).  Run it on
# FreeBSD amd64, because the npm packages bring native binaries for the
# platform they are installed on.
#
# Result:
#   certimate-buildkit-<version>.tar.xz   node_modules to build the web UI
#                                         and the vendored Go modules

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

# The China Mobile eCloud SDK carries no license, the port builds without
# the providers that use it.  Same removal as in post-patch of the port.
(cd "${src}" && rm -rf internal/certacme/certifiers/sp_cmcccloud_dns.go \
    internal/certmgmt/deployers/sp_cmcccloud_cdn.go \
    internal/certmgmt/deployers/sp_cmcccloud_vlb.go \
    pkg/core/certifier/challengers/dns01/cmcccloud \
    pkg/core/certmgr/providers/cmcccloud-vlb \
    pkg/core/certmgr/providers-tester/cmcccloud-vlb \
    pkg/core/deployer/providers/cmcccloud-cdn \
    pkg/core/deployer/providers/cmcccloud-vlb \
    pkg/core/deployer/providers-tester/cmcccloud-cdn \
    pkg/core/deployer/providers-tester/cmcccloud-vlb \
    pkg/sdk3rd-trimmed/gitlab.ecloud.com &&
    sed -i '' '/gitlab\.ecloud\.com/d' go.mod)
(cd "${src}" && env GOPATH="${work}/gopath" GOFLAGS=-modcacherw \
    GOTOOLCHAIN=local ${GO:-go} mod vendor)
mv "${src}/vendor" buildkit/vendor
tar -C buildkit -cJf "${out}/certimate-buildkit-${version}.tar.xz" ui vendor

chmod -R u+w "${work}"
rm -rf "${work}"
(cd "${out}" && sha256 certimate-buildkit-"${version}".tar.xz)
