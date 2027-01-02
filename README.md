# ShellTools (`ratatoskr`; the squirrel who travels between worlds)

Every cluster that I work on starts with a bare shell. ShellTools, known as `ratatoskr` inside [Asgard](https://github.com/AstroKriel/Asgard), turns it into the environment of my own machines with one command. It is cloned on the cluster, and is thin on purpose: it picks the versions of my other repositories that a cluster gets, and runs their setup.

---

## Getting set up

You'll need `git` and [uv](https://docs.astral.sh/uv/getting-started/installation/) on the cluster. Clone the repository, and run setup with the scheduler of the cluster:

```bash
git clone https://github.com/AstroKriel/ShellTools.git
cd ShellTools
./setup.sh <pbs|slurm>
source ~/.bashrc
```

| Setup adds | From |
|---|---|
| Bash and `tmux` configs | [SystemConfigs](https://github.com/AstroKriel/SystemConfigs) |
| shortcuts for the queue: `qme` and `qwatch` for PBS, `sme` and `swatch` for Slurm | SystemConfigs |
| `git_helpers` | [GitHelpers](https://github.com/AstroKriel/GitHelpers) |
| `file_helpers`, `program_insight`, `quokka_helpers`, `tmux_helpers`, and `vim_helpers` | [DevTools](https://github.com/AstroKriel/DevTools) |

A config that is already there, such as `~/.bashrc`, is kept beside the new one as a backup. Setup asks before it clones the `tmux` plugins, and installs no system packages: if `tmux` is missing, its config is skipped.

> **Note:** setup expects Bash as the login shell, and warns if it is another one. It does not change it, since clusters often manage this centrally.

---

## Quick start

### Updating

```bash
git pull
./setup.sh <pbs|slurm>
source ~/.bashrc
```

Always run setup after a pull, since the configs are linked into `submodules/`, where a file may have moved.

### Loading environment modules

If the cluster provides a program through a module, such as `uv` or `tmux`, name it during setup. It is loaded for setup, and in every new shell from then on:

```bash
./setup.sh <pbs|slurm> --load-module <module>
```

To swap it for another version, or to stop loading it:

```bash
./setup.sh <pbs|slurm> --unload-module <module> --load-module <other-module>
./setup.sh <pbs|slurm> --unload-module <module>
```

The list is kept in `~/.shell_local`; `./setup.sh --list-modules` shows it. Batch jobs should load their own modules in the job script.

### Checking a cluster

This shows how the cluster differs from its profile, without changing anything:

```bash
cd submodules/SystemConfigs
uv run --no-dev system-configs check
```

---

## Project layout

```text
ShellTools/
└── submodules/
    ├── DevTools/  # tools for the terminal; setup installs the ones that suit a cluster
    ├── GitHelpers/  # git workflows as single commands
    └── SystemConfigs/  # configs, and a profile for each scheduler
```

---

## License

This project is licensed under the MIT License; see the [LICENSE](./LICENSE) file for details.
