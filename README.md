# wordpress-monorepo

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![WordPress: 6.8+](https://img.shields.io/badge/WordPress-6.8%2B-21759b?logo=wordpress&logoColor=white)](https://wordpress.org/)
[![PHP: 8.2+](https://img.shields.io/badge/PHP-8.2%2B-777bb4?logo=php&logoColor=white)](https://www.php.net/)
[![phpcs: WordPress Coding Standards](https://img.shields.io/badge/phpcs-WordPress%20Coding%20Standards-21759b)](https://github.com/WordPress/WordPress-Coding-Standards)
[![CI: local, act](https://img.shields.io/badge/CI-local%2C%20act-6b4fbb?logo=githubactions&logoColor=white)](#continuous-integration)

A monorepo of WordPress plugins and themes. Each has its own folder and is packed into the zip format that WordPress installs.

## Repository layout

| Path | Purpose |
| --- | --- |
| [plugins/hello-monorepo](plugins/hello-monorepo) | A plugin providing the `[hello]` shortcode; the template for new plugins. |
| [themes/hello-monorepo](themes/hello-monorepo) | A minimal block theme; the template for new themes. |
| `docker-compose.yml`, `project.sh` | A local WordPress site on <http://localhost:8080> with the plugins and themes mounted as they are edited, and the development tools. |
| `pack.sh` | Packs every plugin and theme into `build/plugins/<slug>-<version>.zip` and `build/themes/<slug>-<version>.zip`. |
| `phpcs.xml.dist` | The WordPress Coding Standards configuration for every plugin and theme. |
| `.github/act/ci.yml` | The local continuous integration workflow. |

A plugin's main file is `plugins/<slug>/<slug>.php`, and a theme's header is in `themes/<slug>/style.css`; `pack.sh` reads the version from their `Version:` field. To install a zip, upload it in the WordPress admin under *Plugins → Add New → Upload Plugin* or *Appearance → Themes → Add New → Upload Theme*.

## Adding a plugin or theme

1. Copy `plugins/hello-monorepo` to `plugins/<slug>` and rename `hello-monorepo.php` to `<slug>.php`, or copy `themes/hello-monorepo` to `themes/<slug>`. Choose a slug that no plugin or theme on WordPress.org uses; otherwise WordPress may offer that project's updates for yours.
2. Update the header: the name, the description, `Version:` and `Text Domain: <slug>`.
3. Add the text domain and the function prefix to `phpcs.xml.dist`.
4. Add the folder to `x-wordpress-volumes` in `docker-compose.yml`, then run `./project.sh start` again and activate it.

## Local WordPress

Docker is the only requirement: WordPress, MariaDB, WP-CLI and the tools all run in containers. The tools container uses `aljazmc/actions-debian`, the same image as the CI, pinned by tag and digest.

```sh
./project.sh start                  # start WordPress on http://localhost:8080; admin at /wp-admin (admin, admin)
./project.sh wp plugin list         # run any WP-CLI command
./project.sh lint                   # run php -l, phpcs and ShellCheck, as the CI does
./project.sh pack                   # pack the zips into build/
./project.sh stop                   # stop the site, keeping its data
./project.sh clean [-n]             # remove the site, including its database, and build/ (-n only lists them)
```

The first `start` installs WordPress, activates every plugin and the first theme; subsequent runs leave the site as it is. Each plugin and theme folder is mounted into WordPress individually, so changes appear on the next page reload. To use another port, set `WORDPRESS_PORT`, for example `WORDPRESS_PORT=8081 ./project.sh start`. To apply the fixes phpcs can make automatically, run `docker compose run --rm tools phpcbf`.

`clean` removes only files that git ignores and does not track, so it never touches a committed file or a secret. It works from any directory and prints nothing unless something fails.

## Continuous integration

The CI runs locally only, with [act](https://github.com/nektos/act):

```sh
gh act --trust-project-actrc
```

act reads `.actrc`, which runs `.github/act/ci.yml` in `aljazmc/actions-debian`. Without `--trust-project-actrc`, act ignores the container options in `.actrc`, which mount the output volume. The workflow checks the PHP syntax and the JSON files, lints with phpcs and ShellCheck, packs every plugin and theme, and copies the zips to the `wordpress-monorepo-ci` Docker volume, under `build/`.

## GitHub workflows

`.github/workflows/` contains the equivalent workflows for GitHub, running on `ubuntu-latest`. They stay commented out until the accounts on the target sites are ready, except for these checks:

- the JSON check and ShellCheck in `ci.yml`, on every push and pull request;
- the `lint` job in `publish.yml`, which runs ShellCheck when the workflow is started manually;
- the `lint` job in `updates.yml`, which runs ShellCheck every Monday.

Once enabled, `ci.yml` lints, packs and runs Plugin Check on every push and pull request; `updates.yml` checks every Monday whether a newer WordPress version has been released; and `publish.yml`, started manually, publishes a plugin to WordPress.org through Subversion, or packs a theme for WordPress.org's upload form. The header of each file lists what has to be set up first.

## License

Released under the [MIT License](LICENSE).
