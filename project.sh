#!/bin/bash

## The local WordPress and the tools of wordpress-monorepo, in Docker:
##
##   ./project.sh start          start WordPress on http://localhost:8080; the first
##                               time install it and activate the plugins and a theme
##   ./project.sh stop           stop it, keeping the site
##   ./project.sh wp <command>   run wp-cli, e.g. ./project.sh wp plugin list
##   ./project.sh lint           php -l, phpcs and ShellCheck, as the CI does
##   ./project.sh pack           pack the zips into build/ (pack.sh)
##   ./project.sh clean          remove the containers and the site, database included
##
## WORDPRESS_PORT=8081 ./project.sh start uses another port.

set -euo pipefail

cd "$(dirname "$0")"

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

case "${1:-}" in
    start) start ;;
    stop) compose stop ;;
    wp) shift; wp "$@" ;;
    lint) tools "find plugins themes -name '*.php' -print0 | xargs -0 -r -n1 php -l && phpcs && shellcheck pack.sh project.sh" ;;
    pack) tools ./pack.sh ;;
    clean) compose --profile tools down --volumes --remove-orphans ;;
    *)
        sed -n '3,/^$/s/^## \{0,1\}//p' "$0"
        exit 1
        ;;
esac
