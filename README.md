# ShellTools (Ratatoskr; squirrel carrying insults up/down the World Tree)

Portable shell setup for remote systems. Clone once, run `setup.sh` once, and `git pull` to update. Includes [DotFiles](https://github.com/AstroKriel/DotFiles) and [git_helpers](https://github.com/AstroKriel/GitHelpers) as submodules.

---

## Setup

> **Note:** `--recurse-submodules` is required to pull in `dotfiles` and `git_helpers`.

```bash
git clone --recurse-submodules git@github.com:AstroKriel/ShellTools.git ~/ratatoskr
cd ~/ratatoskr
./setup.sh <pbs|slurm>
source ~/.bashrc
```

The profile selects the DotFiles remote profile:

| Profile | DotFiles profile |
|---|---|
| `pbs` | `profiles/remote-pbs.toml` |
| `slurm` | `profiles/remote-slurm.toml` |

---

## Updating

```bash
cd ~/ratatoskr
git pull --recurse-submodules
git submodule update --init --recursive
source ~/.bashrc
```
