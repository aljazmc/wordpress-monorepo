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
| `pack.sh` | Packs every plugin and theme into `build/plugins/<slug>-plugin.<version>.zip` and `build/themes/<slug>-theme.<version>.zip`, named like WordPress.org's downloads, `<slug>.<version>.zip`, with the kind added, as a plugin and a theme may share a slug. The version must be a semantic version, such as `1.2.3`. |
| `test.sh` | Tests a plugin or theme with PHPUnit: the universal tests of `tests/`, then its own tests of `<folder>/tests/`. |
| `tests/` | The universal tests, which every plugin and theme passes; they read its folder from `$PACKAGE`. It is not a package. |
| `phpcs.xml.dist` | The WordPress Coding Standards configuration for every plugin and theme. |
| `.github/act/ci.yml` | The local continuous integration workflow. |
| `.github/packages.sh` | The packages, their versions and release tags, shared by the local CI and the release workflow. |
| `.github/workflows/publish.yml` | The release workflow. Only its `lint` job (ShellCheck) is active until there is something to release. |

A plugin's main file is `plugins/<slug>/<slug>.php`, and a theme's header is in `themes/<slug>/style.css`; `pack.sh` reads the version from their `Version:` field. Each has its own PHPUnit tests in `tests/` of its folder, which `pack.sh` and `phpcs` leave out. To install a zip, upload it in the WordPress admin under *Plugins → Add New → Upload Plugin* or *Appearance → Themes → Add New → Upload Theme*.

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
./project.sh test <name>            # test a plugin or theme, <slug>-plugin or <slug>-theme
./project.sh check [name]           # lint, test and pack every plugin and theme, or one, as the release workflow does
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

## Naming conventions

A plugin's or theme's folder is its slug, in kebab case, which is also its text domain: `plugins/<slug>/<slug>.php` or `themes/<slug>/style.css`. Its `Version:` is a semantic version, which `pack.sh` checks. As a plugin and a theme may share a slug, the kind is added to the package's name: it is released as `<slug>-plugin` or `<slug>-theme`, tagged `<package>-v<version>`, and its file follows WordPress.org's downloads, `<slug>.<version>.zip`, as `<slug>-plugin.<version>.zip` or `<slug>-theme.<version>.zip`, with the folder `<slug>/` inside: for example, `hello-monorepo-plugin-v0.1.0` and `hello-monorepo-plugin.0.1.0.zip`.

## Releases

Each plugin and theme is a package of its own: it is tested, versioned and released independently, while the tooling at the root is shared. `.github/packages.sh` defines the packages, `<slug>-plugin` for `plugins/<slug>/` and `<slug>-theme` for `themes/<slug>/`, versioned by the `Version:` of their header, for the local CI and the release workflow alike:

```sh
.github/packages.sh list                       # the packages
.github/packages.sh tag hello-monorepo-plugin  # its release tag, hello-monorepo-plugin-v0.1.0
.github/packages.sh unreleased                 # the packages whose version has no release yet
```

`.github/workflows/publish.yml` releases on every push to `main`: each package whose version has no tag `<package>-v<version>` yet is linted and packed, released on GitHub with that tag, its `.zip`, and the commits since its previous release as notes, and published to WordPress.org: a plugin, after Plugin Check, through its Subversion repository, and a theme manually through the upload form, since WordPress.org offers no API for themes; the summary of the run links to it. Raising a package's version is therefore what releases it; a package that changed without a new version only produces a warning. A failed job can be rerun, as it keeps the release of its first run. To run the same checks locally, before raising a version or at any other time, use `./project.sh check`, or `./project.sh check <package>` for one package.

The workflow stays commented out until there is something to release, except for its `lint` job, which runs ShellCheck on every push to `main`. To enable it, remove the `# ` at the start of the remaining lines; the header of the file lists what has to be set up before the first run.

## GitHub workflows

`.github/workflows/` contains the equivalent workflows for GitHub, running on `ubuntu-latest`. They stay commented out until the accounts on the target sites are ready, except for these checks:

- the JSON check and ShellCheck in `ci.yml`, on every push and pull request;
- the `lint` job in `publish.yml`, which runs ShellCheck on every push to `main`;
- the `lint` job in `updates.yml`, which runs ShellCheck every Monday.

Once enabled, `ci.yml` lints, packs and runs Plugin Check on every push and pull request; `updates.yml` checks every Monday whether a newer WordPress version has been released; and `publish.yml` releases the plugins and themes, as described under [Releases](#releases). The header of each file lists what has to be set up first.

## License

Released under the [MIT License](LICENSE).
