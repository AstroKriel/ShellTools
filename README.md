# ShellTools (`ratatoskr`; the squirrel who travels between worlds)

Every cluster starts with a bare shell, and setting each one up by hand leaves them all slightly different. ShellTools, known as `ratatoskr` inside [Asgard](https://github.com/AstroKriel/Asgard), gives every cluster that I work on the same shell configs and command line tools, with one command. It only brings together [SystemConfigs](https://github.com/AstroKriel/SystemConfigs), [GitHelpers](https://github.com/AstroKriel/GitHelpers), and [DevTools](https://github.com/AstroKriel/DevTools), each of which describes what it provides.

---

## Getting set up

You'll need `git` and [uv](https://docs.astral.sh/uv/getting-started/installation/) on the cluster. Run setup on a login node:

```bash
git clone https://github.com/AstroKriel/ShellTools.git
cd ShellTools
./setup.sh
source ~/.bashrc
```

---

## Quick start

### Updating

```bash
git pull
./setup.sh
source ~/.bashrc
```

> **Note:** always run setup after a pull, since this is what moves the submodules to their new versions.

### Loading environment modules

If the cluster provides a program through an environment module, name the module during setup, which loads it then and in every new shell:

```bash
./setup.sh --load-module <module>
```

To stop loading it, or to see every module that is loaded this way:

```bash
./setup.sh --unload-module <module>
./setup.sh --list-modules
```

> **Note:** batch jobs should load their own modules in the job script.

---

## Project layout

```text
ShellTools/
└── submodules/
    ├── DevTools/  # tools for working in the terminal
    ├── GitHelpers/  # common git workflows as single commands
    └── SystemConfigs/  # configs for every machine that I use
```

---

## License

This project is licensed under the MIT License; see the [LICENSE](./LICENSE) file for details.
