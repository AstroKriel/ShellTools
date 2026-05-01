# ShellTools (Ratatoskr; squirrel carrying insults up/down the World Tree)

Portable shell setup for remote systems. Clone once, run `setup.sh` once, and `git pull` to update. Includes [git_helpers](https://github.com/AstroKriel/GitHelpers) as a submodule.

---

## Setup

> **Note:** `--recurse-submodules` is required to pull in `git_helpers`.

```bash
git clone --recurse-submodules git@github.com:AstroKriel/ShellTools.git ~/ratatoskr
cd ~/ratatoskr
./setup.sh <pbs|slurm>
source ~/.bashrc
```

---

## Updating

```bash
cd ~/ratatoskr
git pull --recurse-submodules
source ~/.bashrc
```
