#!/bin/bash

## The local WordPress and the tools of wordpress-monorepo, in Docker:
##
##   ./project.sh start          start WordPress on http://localhost:8080; the first
##                               time install it and activate the plugins and a theme
##   ./project.sh stop           stop it, keeping the site
##   ./project.sh wp <command>   run wp-cli, e.g. ./project.sh wp plugin list
##   ./project.sh lint           php -l, phpcs and ShellCheck, as the CI does
##   ./project.sh pack           pack the zips into build/ (pack.sh)
##   ./project.sh test <name>    test a plugin or theme, <slug>-plugin or <slug>-theme: the
##                               universal tests of tests/ and its own tests (test.sh)
##   ./project.sh check [name]   lint, test and pack every plugin and theme, or one, named
##                               <slug>-plugin or <slug>-theme, as the release workflow does
##   ./project.sh clean [-n]     remove the containers, the site, database included, and build/
##
## WORDPRESS_PORT=8081 ./project.sh start uses another port.

set -euo pipefail

cd "$(dirname "$(readlink -f "$0")")"

PORT=${WORDPRESS_PORT:-8080}
export HOST_UID HOST_GID
HOST_UID=$(id -u)
HOST_GID=$(id -g)

compose() {
    docker compose --progress quiet "$@"
}

wp() {
    compose run --rm wpcli wp "$@"
}

tools() {
    compose run --rm tools bash -c "$1"
}

start() {
    compose up -d --wait db wordpress
    ## the wordpress container writes wp-config.php as it starts
    compose run --rm wpcli sh -c 'until [ -f wp-config.php ]; do sleep 1; done'
    ## the first time: install WordPress, activate every plugin and the first theme
    if ! wp core is-installed 2> /dev/null; then
        wp core install --url="http://localhost:$PORT" --title="wordpress-monorepo" \
            --admin_user=admin --admin_password=admin --admin_email=admin@example.com \
            --skip-email
        local dir
        for dir in plugins/*/; do
            [ -d "$dir" ] && wp plugin activate "$(basename "$dir")"
        done
        for dir in themes/*/; do
            [ -d "$dir" ] && wp theme activate "$(basename "$dir")" && break
        done
    fi
    echo "WordPress: http://localhost:$PORT, admin: http://localhost:$PORT/wp-admin (admin, admin)"
}

## check [package]: lints every plugin and theme of .github/packages.sh, or the one
## given, with php -l and phpcs, packs them and tests the zip, as the release
## workflow does; Plugin Check runs only there, in a WordPress of its own
check() {
    local packages=() package
    if [ -n "${1:-}" ]; then
        .github/packages.sh path "$1" > /dev/null
        packages=("$1")
    else
        mapfile -t packages < <(.github/packages.sh list)
    fi
    tools ./pack.sh > /dev/null
    for package in "${packages[@]}"; do
        local path zip
        path=$(.github/packages.sh path "$package")
        zip="build/${path%%/*}/$package.$(.github/packages.sh version "$package").zip"
        tools "find '$path' -name '*.php' -print0 | xargs -0 -r -n1 php -l > /dev/null && phpcs '$path' && ./test.sh '$package' > /dev/null && python3 -m zipfile -t '$zip' > /dev/null"
        echo "$package: ok"
    done
}

clean() {

    ## Removes the containers, the site and its database, and the zips of
    ## pack.sh in build/: ./project.sh clean [-n], -n listing them only;
    ## without -n it prints nothing unless something fails. It works in the
    ## repository of this script whichever directory it runs from, and removes
    ## only files git ignores and does not track, so never a committed file, a
    ## secret or the editor's and Claude's files.
    local dry=""
    case "${1:-}" in
        "") ;;
        -n | --dry-run) dry=1 ;;
        *)
            echo "usage: ./project.sh clean [-n]" >&2
            exit 1
            ;;
    esac

    local root
    # the folder of this script, which it changed to at the start
    root=$PWD
    cd "$root" || exit 1
    if [[ "$(git rev-parse --show-toplevel 2> /dev/null)" != "$root" ]]; then
        echo "clean: $root is not the root of a git repository, nothing removed" >&2
        exit 1
    fi

    # whole folders, each only if git ignores it and tracks nothing in it
    local folders=(build) folder
    local file

    local remove=()
    for folder in "${folders[@]}"; do
        [[ -e "$folder" ]] || continue
        if ! git check-ignore -q "$folder/"; then
            echo "clean: keeping $folder, git does not ignore it" >&2
        elif [[ -n "$(git ls-files -- "$folder")" ]]; then
            echo "clean: keeping $folder, git tracks files in it" >&2
        else
            remove+=("$folder")
        fi
    done

    if [[ -n "$dry" ]]; then
        if docker info > /dev/null 2>&1; then
            echo "would stop and remove the containers, the site and its database"
        fi
        for file in "${remove[@]}"; do
            echo "would remove $file"
        done
        return 0
    fi

    if docker info > /dev/null 2>&1; then
        docker compose --progress quiet --profile tools down --volumes --remove-orphans
    fi
    for file in "${remove[@]}"; do
        rm -rf -- "$file"
    done

}

case "${1:-}" in
    start) start ;;
    stop) compose stop ;;
    wp) shift; wp "$@" ;;
    lint) tools "find plugins themes tests -name '*.php' -print0 | xargs -0 -r -n1 php -l && phpcs && shellcheck pack.sh project.sh test.sh" ;;
    test) [ -n "${2:-}" ] || { echo "usage: ./project.sh test <name>" >&2; exit 1; }
        tools "./test.sh '$2'" ;;
    pack) tools ./pack.sh ;;
    check) check "${2:-}" ;;
    clean) shift; clean "$@" ;;
    *)
        sed -n '3,/^$/s/^## \{0,1\}//p' "$0"
        exit 1
        ;;
esac
