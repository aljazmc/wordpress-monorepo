# wordpress-monorepo

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![WordPress: 6.8+](https://img.shields.io/badge/WordPress-6.8%2B-21759b?logo=wordpress&logoColor=white)](https://wordpress.org/)
[![PHP: 8.2+](https://img.shields.io/badge/PHP-8.2%2B-777bb4?logo=php&logoColor=white)](https://www.php.net/)
[![phpcs: WordPress Coding Standards](https://img.shields.io/badge/phpcs-WordPress%20Coding%20Standards-21759b)](https://github.com/WordPress/WordPress-Coding-Standards)
[![CI: local, act](https://img.shields.io/badge/CI-local%2C%20act-6b4fbb?logo=githubactions&logoColor=white)](#ci)

WordPress plugins and themes, one folder each, packed into the zips that WordPress installs.

| Path | What it is |
| --- | --- |
| [plugins/hello-monorepo](plugins/hello-monorepo) | A plugin with the `[hello]` shortcode, the template for new plugins. |
| [themes/hello-monorepo](themes/hello-monorepo) | A minimal block theme, the template for new themes. |
| `pack.sh` | Packs every plugin and theme into `build/plugins/<slug>-<version>.zip` and `build/themes/<slug>-<version>.zip`. |
| `phpcs.xml.dist` | The WordPress coding standards, for every plugin and theme. |
| `.github/act/ci.yml` | The local CI. |

A plugin's main file is `plugins/<slug>/<slug>.php`, a theme's header is `themes/<slug>/style.css`; `pack.sh` reads the version from their `Version:`. Upload a zip in the WordPress admin, under *Plugins → Add New → Upload Plugin* or *Appearance → Themes → Add New → Upload Theme*.

## A new plugin or theme

1. Copy `plugins/hello-monorepo` to `plugins/<slug>` and rename `hello-monorepo.php` to `<slug>.php`, or copy `themes/hello-monorepo` to `themes/<slug>`. Pick a slug that no plugin or theme of WordPress.org has, or WordPress may offer its updates for yours.
2. Change the header: the name, the description, `Version:` and `Text Domain: <slug>`.
3. Add the text domain and the prefix of its functions to `phpcs.xml.dist`.

## Running things

PHP, phpcs with the WordPress coding standards and Python run in Docker, nothing is installed on the host:

```sh
A="docker run --rm -u $(id -u):$(id -g) -v $PWD:/w -w /w --entrypoint bash aljazmc/actions-debian:13.8-20261217 -c"
$A phpcs        # lint the PHP
$A phpcbf       # fix what phpcs can fix
$A ./pack.sh    # pack the zips into build/
```

## CI

The CI is local only, run from the root with `gh act --trust-project-actrc` ([act](https://github.com/nektos/act)), never on GitHub. It reads `.actrc`; act ignores its container options, which mount the volume, without `--trust-project-actrc`. `.actrc` runs `.github/act/ci.yml` in `aljazmc/actions-debian`: it checks the PHP syntax and the JSON, lints with phpcs and ShellCheck, packs every plugin and theme and copies the zips into the `wordpress-monorepo-ci` Docker volume, under `build/`.

## License

[MIT](LICENSE)
