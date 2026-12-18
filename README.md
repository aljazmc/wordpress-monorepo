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
| `docker-compose.yml`, `project.sh` | The local WordPress on <http://localhost:8080>, with the plugins and themes in it as they are edited, and the tools. |
| `pack.sh` | Packs every plugin and theme into `build/plugins/<slug>-<version>.zip` and `build/themes/<slug>-<version>.zip`. |
| `phpcs.xml.dist` | The WordPress coding standards, for every plugin and theme. |
| `.github/act/ci.yml` | The local CI. |

A plugin's main file is `plugins/<slug>/<slug>.php`, a theme's header is `themes/<slug>/style.css`; `pack.sh` reads the version from their `Version:`. Upload a zip in the WordPress admin, under *Plugins → Add New → Upload Plugin* or *Appearance → Themes → Add New → Upload Theme*.

## A new plugin or theme

1. Copy `plugins/hello-monorepo` to `plugins/<slug>` and rename `hello-monorepo.php` to `<slug>.php`, or copy `themes/hello-monorepo` to `themes/<slug>`. Pick a slug that no plugin or theme of WordPress.org has, or WordPress may offer its updates for yours.
2. Change the header: the name, the description, `Version:` and `Text Domain: <slug>`.
3. Add the text domain and the prefix of its functions to `phpcs.xml.dist`.
4. Add its folder to `x-wordpress-volumes` in `docker-compose.yml`, then run `./project.sh start` again and activate it.

## Local WordPress

Docker is all it needs: WordPress, MariaDB, wp-cli and the tools run in containers, and the tools are those of the CI, `aljazmc/actions-debian`.

```sh
./project.sh start                  # WordPress on http://localhost:8080, admin: /wp-admin (admin, admin)
./project.sh wp plugin list         # any wp-cli command
./project.sh lint                   # php -l, phpcs and ShellCheck, as the CI does
./project.sh pack                   # the zips, into build/
./project.sh stop                   # stop it, keeping the site
./project.sh clean [-n]             # remove it, database included, and build/ (-n only lists it)
```

`clean` removes only what git ignores and does not track, so never a committed file or a secret, works from whichever directory it is run, and prints nothing unless something fails.

The first `start` installs WordPress and activates the plugins and the first theme; later ones keep the site as it is. Each plugin and theme folder is mounted into WordPress on its own, so a change shows on the next reload. `WORDPRESS_PORT=8081 ./project.sh start` uses another port. To fix what phpcs can fix: `docker compose run --rm tools phpcbf`.

## CI

The CI is local only, run from the root with `gh act --trust-project-actrc` ([act](https://github.com/nektos/act)), never on GitHub. It reads `.actrc`; act ignores its container options, which mount the volume, without `--trust-project-actrc`. `.actrc` runs `.github/act/ci.yml` in `aljazmc/actions-debian`: it checks the PHP syntax and the JSON, lints with phpcs and ShellCheck, packs every plugin and theme and copies the zips into the `wordpress-monorepo-ci` Docker volume, under `build/`.

`.github/workflows/` has the same for GitHub, commented out until the accounts on the websites are ready, but for the JSON check and ShellCheck of `ci.yml`, which already run, and the jobs `lint` of `publish.yml` and `updates.yml`, ShellCheck, the first by hand before publishing, the second every Monday with the ShellCheck of the runner: `ci.yml` lints, packs and runs Plugin Check on every push and pull request, `updates.yml` checks every Monday whether a newer WordPress came out, and `publish.yml` publishes a plugin to WordPress.org through Subversion, or packs a theme for its upload form, by hand. The head of each file says what to set up first.

## License

[MIT](LICENSE)
