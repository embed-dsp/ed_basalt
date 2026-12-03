
# Installation of Basalt

This repository contains bash scripts for the build and installation of the 
[basalt](https://github.com/jesdga95/basalt) LLM inference engine on **Linux**.


## Overview

The `bin` directory contains the following bash scripts:

```text
bin/
├── download_install.sh     # Installer: downloads a basalt release into /opt/basalt.
├── run_basalt.sh           # Launcher: execs `basalt serve` with the config.
├── download_models.sh      # Downloads the .basalt models with `hf download`.
└── create_venv.sh          # Stale (fully commented out); do not use.
```

The `etc` directory contains the following configuration file:

```text
etc/
└── basalt_config.json      # Configuration of basalt server and local LLMs.
```


## Local Installation

Enter the `bin` directory.

Type the following command, where `<release-number>` is an optional release number.
Without it, the latest release from GitHub is used.

```sh
# Command
./download_install.sh [<release-number>]
```

```text
/opt/basalt
├── bin
│   ├── basalt              # basalt inference engine (from the release archive)
│   └── run_basalt.sh       # Copied from this repo's bin/run_basalt.sh
├── etc
│   └── basalt_config.json  # Copied from this repo's etc/basalt_config.json
└── .venv
    └── (Python environment built by the installer)
```

```text
/opt/bin/
    run_basalt -> /opt/basalt/bin/run_basalt.sh
```

FIXME: `patches/server.py.patch`


## Links

* https://basalt.jgulfo.com
* https://github.com/jesdga95/basalt
* https://huggingface.co/jesdga
