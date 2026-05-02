# ShellTools (Ratatoskr; squirrel carrying insults up/down the World Tree)

ShellTools (known as `ratatoskr` inside the [Asgard](https://github.com/AstroKriel/Asgard) workspace), bootstraps remote HPC shell environments. It keeps remote login environments close to the main DotFiles setup, while leaving system-specific choices, like scheduler details (`pbs` or `slurm`), explicit at install time.

It is intentionally thin. DotFiles owns the reusable shell and `tmux` config; ShellTools only selects the remote profile and adds the local GitHelpers path.

---

## What It Configures

| Component | Source | Purpose |
|---|---|---|
| Bash config | `dotfiles` | Shared shell aliases, prompt, paths, and shell options |
| `tmux` config | `dotfiles` | Shared terminal multiplexer config |
| Scheduler aliases | `dotfiles` | `pbs` or `slurm` helpers through HPC extras |
| Git helpers | `git_helpers` | CLI helpers added to `PATH` from the local virtual environment |
| Environment modules | `setup.sh` | Optional modules loaded before setup and persisted in `~/.shell_local` |
| Local shell glue | `shell/git.sh` | ShellTools-specific path setup |

---

## Setup

Clone the repo on the remote machine:

```bash
git clone --recurse-submodules git@github.com:AstroKriel/ShellTools.git ~/ratatoskr
cd ~/ratatoskr
```

> **Note:** `--recurse-submodules` is required to pull in `dotfiles` and `git_helpers`.

Run the setup script and pass the relevant scheduler:

```bash
./setup.sh <pbs|slurm>
source ~/.bashrc
```

If a system provides required tools through environment modules, pass each module with `--load-module`. Use `--unload-module` first when a default module conflicts with the requested module:

```bash
./setup.sh <pbs|slurm> --unload-module <module-name> --load-module <module-name>
source ~/.bashrc
```

Requested module unloads and loads are written to a Ratatoskr-managed block in `~/.shell_local`. Running setup again replaces that block, so stale module versions are removed.

For example, if `tmux` is only available through a module, load that module before DotFiles config is applied:

```bash
./setup.sh <pbs|slurm> --load-module tmux
source ~/.bashrc
```

If the system starts with a conflicting module loaded, unload it first:

```bash
./setup.sh <pbs|slurm> --unload-module tmux/3.2 --load-module tmux/3.4
source ~/.bashrc
```

Profile selection:

| Setup argument | DotFiles profile | Scheduler aliases |
|---|---|---|
| `pbs` | `profiles/remote-pbs.toml` | `qme`, `qwatch` |
| `slurm` | `profiles/remote-slurm.toml` | `sme`, `swatch` |

---

## Updating

Pull the latest ShellTools commit and refresh submodules:

```bash
cd ~/ratatoskr
git pull --recurse-submodules
git submodule update --init --recursive
source ~/.bashrc
```

Run setup again after profile or setup script changes:

```bash
./setup.sh <pbs|slurm>
source ~/.bashrc
```

---

## Login Shell

ShellTools expects the remote account to load `~/.bashrc` on login. It does not change the login shell, because remote clusters often manage shells centrally.

If the detected login shell is not Bash, setup prints a warning. In that case, either source `~/.bashrc` manually after login or configure the remote account according to the system's shell policy.

---

## File Layout

```text
ratatoskr/
├── dotfiles/      # shared DotFiles setup as a submodule
├── git_helpers/   # GitHelpers CLI as a submodule
├── shell/         # ShellTools-specific shell glue
├── setup.sh       # remote bootstrap entry point
└── README.md
```

---

## Design Decisions

| Decision | Reason |
|---|---|
| Use DotFiles as a submodule | Remote systems reuse the same shell and `tmux` config as workstations |
| Keep ShellTools thin | Scheduler choice and GitHelpers path setup are the only ShellTools-specific shell concerns |
| Use separate `pbs` and `slurm` profiles | Scheduler aliases are mutually exclusive and should be selected explicitly |
| Keep module changes in ShellTools | HPC module systems are remote-specific; DotFiles only configures tools once they are available |
| Do not change the login shell | Remote clusters may restrict or centrally manage login shells |
