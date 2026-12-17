# FreeBSD-Certimate

Distfile hosting for the FreeBSD port **security/certimate**.

[Certimate](https://github.com/certimate-go/certimate) is a self-hosted
tool to request, deploy and renew SSL/TLS certificates through ACME, with
a web interface and workflows.  The FreeBSD port builds the web interface
from source and embeds it into the server binary.

## What is in the releases?

Each release contains one file:

    certimate-buildkit-<version>.tar.xz

It exists because the port must build offline (poudriere builds have no
network access) and because npm packages ship prebuilt platform binaries.

| File | Content |
|---|---|
| `buildkit` | The `ui/node_modules` tree needed to build the web interface, installed from the pinned `package-lock.json` of the upstream release, and the `vendor` tree with the Go modules of the server |

The Go modules are vendored without the providers for China Mobile eCloud
(`cmcccloud`): the eCloud SDK they need carries no license, so neither the
archive nor the FreeBSD package contains it.

## Rebuilding the archive

`make-kits.sh` builds the archive from the upstream release:

    sh make-kits.sh 0.4.40 /path/to/output

It needs a network connection, Node.js 24 or newer with npm 11.10 or
newer, Go 1.26, xz and fetch(1), and has to run on FreeBSD amd64 because the npm
packages bring native binaries for the platform they are installed on.
The install scripts of the npm packages are not run.  At the end the
script prints the SHA256 sum for the `distinfo` file of the port.

## Licensing

Certimate is licensed under the MIT License. The npm packages and Go
modules in the archive are covered by their respective upstream licenses.

What is in this repository, the README and `make-kits.sh`, is
BSD 2-Clause, see [LICENSE](LICENSE). That covers neither the release
artifacts nor anything they are built from.

## Support the maintainer

If you like my work on FreeBSD ports, consider sponsoring me on
[GitHub Sponsors](https://github.com/sponsors/joneum).
