# dotfiles

Personal configuration, **public**. Each app's config lives in its own directory
here and is symlinked into place:

| Here | Linked as |
|---|---|
| `nvim/` | `~/.config/nvim` (LazyVim) |
| `mise-global/config.toml` | `~/.config/mise/config.toml` (user-level runtimes) |

The [workstation](https://github.com/rvanhoepen/workstation) repo installs the
software. Its phase 5 (`./bootstrap.sh personalize`) applies these dotfiles and
installs the tools they declare. Secrets never go here: they live sops-encrypted
in the private `workstation-private` repo.

`mise-global/` isn't named `mise/` on purpose. mise treats `<dir>/mise/config.toml`
as a project config, so every `mise` command run inside this repo would pick it up.

Hooks: `pre-commit install` (gitleaks plus syntax checks). CI runs the same checks
on every push.
