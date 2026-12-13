<!-- @format -->

# SOPS secrets

Depends on the published [`devcontainers-extra`](https://github.com/devcontainers-extra/features) `sops`, `age` and `age-keygen` features (nothing is installed here: pin their versions with their own `version` options in your `devcontainer.json`), and on container start migrates the project's Doppler secrets into an age-encrypted root `.env.sops` (plus `.sops.yaml`) when that file does not exist yet. The Doppler CLI dependency is temporary and will be removed once every project has migrated.

## Quick Start — devcontainer.json

```json
"features": {
    "ghcr.io/tomgrv/devcontainer-features/sops:11": {}
}
```

## Quick Install — console

```sh
npx tomgrv/devcontainer-features -- add sops
```

## Options

- `doppler` (string, default empty): Doppler config name exported as `DOPPLER_CONFIG` for the migration. Leave empty to let Doppler resolve it.

## Migration

`configure-sops.sh` (run by `feature-configure sops` at `postCreateCommand`) does nothing if `.env.sops` exists, or if `doppler secrets download` fails (not installed or not logged in). Otherwise it uses the age key from `SOPS_AGE_KEY`, `SOPS_AGE_KEY_FILE` or `~/.config/sops/age/keys.txt` (generated if missing: back it up), writes `.sops.yaml` if absent and encrypts the secrets into `.env.sops`. Commit both files.

## Whole-file encrypted text (`*.priv-sops.<ext>`)

`configure-sops.sh` also adds a `.sops.yaml` creation rule for `*.priv-sops.txt`, `.md`, `.markdown`, `.rst`, `.log`, `.csv`, `.tsv`, `.toml`, `.conf`, `.cfg` and `.sh` (sops encrypts these whole, as `binary`), using the age key above. `common-utils` sets `sops.creationEnabled` for the `signageos.signageos-vscode-sops` extension, so a new `notes.priv-sops.md` is encrypted when saved in VS Code, and decrypted when opened. The rule is only added when an age key exists, and only to a `.sops.yaml` whose last key is `creation_rules` (otherwise a warning shows the rule to add). Edit `.sops.yaml` to change the extension list.
