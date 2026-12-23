#!/bin/bash

## Packs every plugin and theme into build/plugins/<slug>-plugin.<version>.zip
## and build/themes/<slug>-theme.<version>.zip, named like the downloads of
## WordPress.org, <slug>.<version>.zip, and the packages of
## .github/packages.sh, as a plugin and a theme may share a slug. Each is a zip
## with the folder of the plugin or theme in it, as WordPress installs it. The
## tests/ of a plugin or theme stays out of it. The
## version is the "Version:" of the header, in plugins/<slug>/<slug>.php or
## themes/<slug>/style.css, and has to be a semantic version, like 1.2.3.

set -euo pipefail

cd "$(dirname "$0")"
rm -rf build

for dir in plugins/*/ themes/*/; do
    [ -d "$dir" ] || continue
    type=${dir%%/*}
    slug=$(basename "$dir")
    if [ "$type" = plugins ]; then
        header="$dir$slug.php"
    else
        header="${dir}style.css"
    fi
    version=$(sed -n 's/^[ *]*Version: *//p' "$header" 2> /dev/null | head -n1)
    if [ -z "$version" ]; then
        echo "ERROR: no Version: in $header" >&2
        exit 1
    fi
    # https://semver.org: major.minor.patch, with an optional pre-release and build
    if ! [[ "$version" =~ ^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)(-[0-9A-Za-z.-]+)?(\+[0-9A-Za-z.-]+)?$ ]]; then
        echo "ERROR: Version: $version in $header is not a semantic version, like 1.2.3" >&2
        exit 1
    fi
    zip="build/$type/$slug-${type%s}.$version.zip"
    mkdir -p "build/$type"
    (cd "$type" && python3 - "../$zip" "$slug" <<'PY'
import os
import sys
import zipfile

output, slug = sys.argv[1:]
with zipfile.ZipFile(output, "w", zipfile.ZIP_DEFLATED) as archive:
    for directory, folders, files in os.walk(slug):
        folders[:] = sorted(f for f in folders if (directory, f) != (slug, "tests"))
        archive.write(directory)
        for file in sorted(files):
            archive.write(os.path.join(directory, file))
PY
    )
    echo "$zip"
done
