# ShellTools (`ratatoskr`; the squirrel who travels between worlds)

Sets up a cluster with the shell configs and command line tools that I use on my own machines.

---

## Getting set up

Setup requires `git` and [uv](https://docs.astral.sh/uv/getting-started/installation/), and expects Bash as the login shell. Run it on a login node:

```bash
git clone https://github.com/AstroKriel/ShellTools.git
cd ShellTools
./setup.sh
source ~/.bashrc
```

| Setup adds | From |
|---|---|
| shell configs | [SystemConfigs](https://github.com/AstroKriel/SystemConfigs) |
| `git_helpers` | [GitHelpers](https://github.com/AstroKriel/GitHelpers) |
| the command line tools that suit a cluster | [DevTools](https://github.com/AstroKriel/DevTools) |

Existing configs are kept as backups.

---

## Available commands

```bash
./setup.sh                           # set up the cluster; run it again after each git pull
./setup.sh --load-module <module>    # run setup with a module loaded, and load it in every new shell
./setup.sh --unload-module <module>  # run setup without a module, and stop loading it in new shells
./setup.sh --list-modules            # list the modules that every new shell loads
```

Run `./setup.sh --help` for the details.

---

## License

This project is licensed under the MIT License; see the [LICENSE](./LICENSE) file for details.
