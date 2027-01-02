# ShellTools (`ratatoskr`; the squirrel who travels between worlds)

ShellTools (known as `ratatoskr` inside the [Asgard](https://github.com/AstroKriel/Asgard) workspace), bootstraps remote HPC shell environments. It keeps remote login environments close to the main [SystemConfigs](https://github.com/AstroKriel/SystemConfigs) setup, while leaving system-specific choices, like scheduler details (`pbs` or `slurm`), explicit at install time.

It is intentionally thin. SystemConfigs owns the reusable shell and `tmux` config; ShellTools only selects the remote profile and adds the local [GitHelpers](https://github.com/AstroKriel/GitHelpers) path.

---

## What it configures

| Component | Source | Purpose |
|---|---|---|
| Bash config | `dotfiles` | Shared shell aliases, prompt, paths, and shell options |
| `tmux` config | `dotfiles` | Shared terminal multiplexer config |
| Scheduler aliases | `dotfiles` | `pbs` or `slurm` helpers through HPC extras |
| Git helpers | `git_helpers` | CLI helpers added to `PATH` from the local virtual environment |
| Environment modules | `setup.sh` | Optional modules loaded before setup and persisted in `~/.shell_local` |
| Local glue | `shell/git.sh` | ShellTools-specific path setup |

---

## Getting set up

Before you start, you'll need `git` and [uv](https://docs.astral.sh/uv/) on the remote machine. Setup stops before it changes anything when `uv` is missing; if `uv` is provided through an environment module, pass it with `--load-module`, as described below.

Clone the repo on the remote machine:

```bash
git clone --recurse-submodules git@github.com:AstroKriel/ShellTools.git
cd ~/ShellTools
```

> **Note:** `--recurse-submodules` is required to pull in `dotfiles` and `git_helpers`.

Run the setup script and pass the relevant scheduler:

```bash
./setup.sh <pbs|slurm>
source ~/.bashrc
```

Setup links the configs first, and then asks before it clones the `tmux` plugins. It installs no system packages: a program that is missing, such as `tmux`, is skipped. To see how the machine differs from its profile without changing anything:

```bash
cd ~/ShellTools/dotfiles
uv run --no-dev system-configs check
```

---

## How to use it

If a system provides required tools through environment modules, pass each module with `--load-module`. Use `--unload-module` to remove a module from the saved load list:

```bash
./setup.sh <pbs|slurm> --unload-module <module-name> --load-module <module-name>
source ~/.bashrc
```

Requested module loads are written to a ShellTools-managed block in `~/.shell_local`. Later `--load-module` calls add to that list, and `--unload-module` calls remove from it.

Setup loads requested modules before saving them, so invalid module names stop setup. Removing a module that is not in the saved list prints a no-op message.

These module entries are for shell startup sessions that source the SystemConfigs Bash config. Batch jobs should load their own required modules in the job script.

Show the saved module load list without running setup:

```bash
./setup.sh --list-modules
```

To show the saved list after setup has applied any requested changes, add `--list-modules` to the setup command:

```bash
./setup.sh <pbs|slurm> --load-module <module-name> --list-modules
```

For example, if `tmux` is only available through a module, load that module before SystemConfigs config is applied:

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

| Setup argument | SystemConfigs profile | Scheduler aliases |
|---|---|---|
| `pbs` | `config-profiles/remote-pbs.toml` | `qme`, `qwatch` |
| `slurm` | `config-profiles/remote-slurm.toml` | `sme`, `swatch` |

---

## Keeping it up to date

Pull the latest ShellTools commit, then run setup again:

```bash
cd ~/ShellTools
git pull
./setup.sh <pbs|slurm>
source ~/.bashrc
```

> **Note:** setup refreshes the submodules itself. Refreshing them without running setup can leave `~/.bashrc` pointing at a file that has moved, because the shell config is linked into the `dotfiles` submodule.

---

## Login shell

ShellTools expects the remote account to load `~/.bashrc` on login. It does not change the login shell, because remote clusters often manage shells centrally. If the detected login shell is not Bash, the setup prints a warning. In that case, you will need to either source `~/.bashrc` manually after login or configure the remote account according to the system's shell policy.

---

## Project layout

```text
ShellTools/
├── dotfiles/     # SystemConfigs submodule
├── git_helpers/  # GitHelpers submodule
├── shell/        # ShellTools glue
├── setup.sh      # entry point
└── README.md     # this file
```

---

## License

This project is licensed under the MIT License; see the [LICENSE](./LICENSE) file for details.
