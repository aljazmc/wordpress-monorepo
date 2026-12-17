#!/bin/bash

## Packs every plugin and theme into build/plugins/<slug>-<version>.zip and
## build/themes/<slug>-<version>.zip, as WordPress installs them: a zip with
## the folder of the plugin or theme in it. The version is the "Version:" of
## the header, in plugins/<slug>/<slug>.php or themes/<slug>/style.css.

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
    mkdir -p "build/$type"
    (cd "$type" && python3 -m zipfile -c "../build/$type/$slug-$version.zip" "$slug")
    echo "build/$type/$slug-$version.zip"
done
