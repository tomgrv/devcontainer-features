<!-- @format -->

# Laravel Settings

This feature provides a set of settings and utilities for working with Laravel projects.

## Quick Start — devcontainer.json

```json
"features": {
    "ghcr.io/tomgrv/devcontainer-features/larasets:11": {}
}
```

## Quick Install — console

```sh
npx tomgrv/devcontainer-features -- add larasets
# or, without node/npm:
curl -fsSL https://raw.githubusercontent.com/tomgrv/devcontainer-features/develop/setup.sh | sh -s -- add larasets
```

## Quick Install — npm

```sh
npm install --save-dev @tomgrv/devcontainer-features-larasets
```

## Functional Coverage

- Configures Laravel environment variables.
- Ships a single environment-aware `🚀 Start` VS Code task plus optimize, migrate refresh, install, and IDE helper tasks.
- Starts the dev environment in order: optimize, serve, logs, schedule, then smee.
- Supports Laravel Sail for containerized development (wrappers auto-target the Sail container when it is running).
- Loads secrets into `art`/`run`/`srv`/`serve`/`smee`/`dep` via `secret`: sops-age `.env.sops` when present, else `.env` (`seed` inherits this through `art`).
- Installs necessary extensions and tools for Laravel development.
- Installs Pest's browser testing plugin (Playwright-backed, per [Livewire's browser testing docs](https://livewire.laravel.com/docs/4.x/testing)) and its browser binaries.

## Configuration

The following environment variables are set by default (`containerEnv`):

- `APP_DEBUG`: `true`
- `APP_ENV`: `local`
- `DB_CONNECTION`: `sqlite`
- `SAIL_XDEBUG_CONFIG`: `client_host=host.docker.internal idekey=vscode`
- `XDEBUG_CONFIG`: `client_host=localhost idekey=vscode`

### Secrets

The `sops` feature (a dependency) installs age + sops and migrates Doppler secrets into `.env.sops` on first start (see its `doppler` option). Encrypt secrets with sops + age into a root `.env.sops` (dotenv format); `secret` decrypts it with `sops exec-env`. The age key comes from `SOPS_AGE_KEY`, `SOPS_AGE_KEY_FILE` or sops' default `~/.config/sops/age/keys.txt`. Doppler is a temporary dependency of `sops`.

## Customizations

The feature also includes the following VS Code customizations:

- Extensions:
    - `aaron-bond.better-comments`
    - `alexcvzz.vscode-sqlite`
    - `bmewburn.vscode-intelephense-client`
    - `christian-kohler.npm-intellisense`
    - `davidanson.vscode-markdownlint`
    - `signageos.signageos-vscode-sops`
    - `entexa.tall-stack`
    - `formulahendry.auto-close-tag`
    - `formulahendry.auto-rename-tag`
    - `gruntfuggly.triggertaskonsave`
    - `laravel.vscode-laravel`
    - `marabesi.php-import-checker`
    - `onecentlin.laravel-blade`
    - `pcbowers.alpine-intellisense`
    - `xdebug.php-debug`

- Deployed `.vscode/` stubs:
    - `tasks.json`: `🚀 Start` (env-aware full dev environment, started sequentially: optimize, serve, logs, schedule, smee), Optimize, Refresh, Install, IDE Helper, and the save-triggered `art-cache-*` tasks.
    - `launch.json`: `Listen for XDebug` launch configuration (port 9003).
    - `mcp.json`: `laravel-boost` + headless `playwright` MCP servers.
    - `settings.json`: `triggerTaskOnSave` cache refresh.

- Save-triggered cache refresh (`triggerTaskOnSave.tasks`, via `gruntfuggly.triggertaskonsave`):
    - `art-cache-config` (`art config:cache`): `**/config.php`, `config/*.php`, `.env`
    - `art-cache-views` (`art view:cache`): `packages/**/*.blade.php`
    - `art-cache-routes` (`art route:cache`): `**/[Rr]outes/*.php`

## Shell Utilities

The following utilities are included by default:

- `serve` - Start the app server, auto-selecting Laravel Sail or local PHP and binding `0.0.0.0:$APP_PORT` so forwarded ports work in Codespaces, dev containers, web, or local. Prompts for Sail only when the choice is ambiguous.
- `sail` - Run Laravel Sail commands.
- `seed` - Run database migrations and seed the database.
- `art` - Run Laravel Artisan commands, locally or within the Laravel Sail environment if it is running.
    - Use `art <...>` as you would do with `[php|sail] artisan <...>`
- `srv` - Start and manage PM2 processes, locally or within the Laravel Sail environment if it is running.
    - Use `srv <name>` as you would do with `<sail> npm run <name>`
    - Use `srv <name> <command...>` to manage an arbitrary command under that pm2 process name (e.g. `srv queue art queue:work`)
    - Add `-q` to skip following logs after start/restart (used by `serve` to orchestrate several processes)
- `fwd` - Manage port forwarding from `local` to `remote`.
- `run` - Run npm scripts, locally or within the Laravel Sail environment if it is running.
    - Use `run <...>` as you would do with `<sail> npm run <...>`
- `smee` - Forward smee.io webhook deliveries to the local app (`APP_URL`/`SMEE_TARGET`, channel `SMEE_CHANNEL`).
- `dep` - Run Deployer (`dep`) with the SSH key loaded and secrets injected via `secret`.
- `secret` - Run any command with the SSH agent loaded and secrets injected: sops-age `.env.sops` when present, else `.env`, else run as-is.

`art`, `run`, `srv`, `serve`, `smee`, and `dep` all run their underlying command through `secret`, so the environment is loaded before it starts, without changing how you call them (`seed` gets this for free by calling `art`).

## Composer Utilities

The following utilities are added to root composer:

- `inst` - Install dependencies ignoring platform requirements.
- `link` - Configure local repositories.
- `lint` - Run Pint linter on staged files (--dirty by default), including Blade template formatting (`--blade`: Alpine attributes, Livewire `wire:` bindings, Tailwind class sorting).
- `lock` - Validate and update composer.lock with minimal changes.
- `req` - Require a package with all dependencies ignoring platform requirements.
- `reqdev` - Require a development package with all dependencies.
- `rmv` - Remove a package with all dependencies ignoring platform requirements.
- `test` - Run Pest tests.
- `test-changed` - Run Pest only for the parts changed since the base branch (core / `modules/*` / `packages/*/*`), via `php-list-changed`.
- `test-coverage` - Run Pest tests with coverage.
- `pestphp/pest-plugin-browser` (installed as a dev dependency) enables `Livewire::visit(...)` browser tests via Playwright — see [Livewire browser testing](https://livewire.laravel.com/docs/4.x/testing). Playwright's Chromium binary is installed automatically (`configure-sail`, and in CI before `run-php-tests`). Screenshots under `tests/Browser/Screenshots` are gitignored.
- `upg` - Update dependencies with all dependencies ignoring platform requirements.

## Per-part PHP tests

Tests are placed by part so a PR only runs the suites it can impact:

- `core` → `tests/{Unit,Feature}`; core tests never import `Modules\*` or package classes.
- `modules/<X>` and `packages/<org>/<pkg>` → `<part>/tests/{Unit,Feature}`; a module never imports another module. Parts may boot on the core app (`Tests\TestCase`, `User`, `Team`).
- Every part with tests has a `phpunit.xml` testsuite pointing at its `tests` directory.

The deployed `validate-pr-php.yml` runs `tomgrv/actions/list-php-parts` to build a matrix and runs one `run-php-tests` job per affected part (`paths: <part>/tests`) (a core/shared change — `app/`, `config/`, `composer.*`, `phpunit.xml`, … — runs everything). Locally, `composer test-changed` does the same, and `php-test-layout` reports tests that break the placement rules.

The deployed `validate-pr-browser.yml` runs the Pest browser tests in `tests/Browser` (skipped when the repository has none) and posts their screenshots in a single PR comment, updated on each push. The images live on the orphan `ci-screenshots` branch so they render inline, and the PR's folder there is cleared when it closes. Fork PRs keep the screenshots as an artifact but get no comment.

## Contributing

If you have a feature that you would like to add to this repository, please open an issue or submit a pull request.

## GitLab CI

Each workflow above has a GitLab counterpart, deployed as a fragment merged into the repository's `.gitlab-ci.yml` (`stubs/_<workflow>...gitlab-ci.yml`). `tomgrv/actions` steps run through `zz-use -x tomgrv/actions/<name>`, with the action inputs set as environment variables.

- `.zz-use-php`: shared base (PHP, Composer, reviewdog) of the jobs below.
- `validate-php-code`, `run-php-tests`, `security-audit`: run on merge requests (`check-laravel` has no script to run through `zz-use`, only its pint step is ported).
- `fix-phpinsights`: manual job, opens a merge request through the GitLab API (tomgrv/actions#152) with a `GITLAB_TOKEN` variable.
