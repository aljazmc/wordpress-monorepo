#!/bin/bash

## Tests a plugin or a theme, named <slug>-plugin or <slug>-theme as in
## .github/packages.sh, with PHPUnit: the universal tests of tests/, which every
## plugin and theme passes, given its folder in $PACKAGE, then its own tests of
## <folder>/tests/.
##
##   ./test.sh <slug>-plugin|<slug>-theme

set -euo pipefail

cd "$(dirname "$0")"

package=${1:-}
[ -n "$package" ] || { echo "usage: ./test.sh <slug>-plugin|<slug>-theme" >&2; exit 1; }
path=$(.github/packages.sh path "$package")
[ -d "$path/tests" ] || { echo "no $path/tests/" >&2; exit 1; }

PACKAGE=$path phpunit --do-not-record-test-run-history tests
phpunit --do-not-record-test-run-history "$path/tests"
echo "$package: ok"
