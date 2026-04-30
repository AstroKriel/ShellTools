# ratatoskr

Portable shell setup for remote systems. Clone once, run `setup.sh` once, then `git pull` to update.

## Setup

```bash
git clone --recurse-submodules git@github.com:AstroKriel/ShellTools.git ~/ratatoskr
cd ~/ratatoskr
./setup.sh <pbs|slurm>
source ~/.bashrc
```

## Updating

```bash
cd ~/ratatoskr
git pull --recurse-submodules
source ~/.bashrc
```
