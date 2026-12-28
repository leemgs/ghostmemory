<p align="center">
  <img src="assets/repo-logo.svg" alt="ghostmemory logo" width="100%">
</p>

[![Build Status](https://travis-ci.org/leemgs/ghostmemory.svg?branch=dev)](https://travis-ci.org/leemgs/ghostmemory)

## Ghost Memory
Ghost memory aims to provide a network filesystem-based more flexible memory management to solve a memory shortage issue due to various situations in distributed environment. Also, It is to dynamically (re-)computes a required memory space based on on-demand mecahnism to fit the current RAM size to avoid Out-of-Memory issue while build source codes. Moreover, it guarantees stable software update without physicial hardware support in case that IoT devices have to need more memory capacity to update the existing software packages.


### Background
My First quesiton is "Find a bad man in real situation without a simulation!" in case that Out-of-Memory issue frequently happends.
This issue repeatedly happends among Server, Desktop, Embedded Devices, and IoT devices.


### Design
Ghost Memory is desigend and implemented based on the exisitng [swapspace](https://launchpad.net/ubuntu/+source/swapspace) project.
Whenever we try to allocate a partition for swap mechanism, We lost felxibility and utilizaiton of our storage. So, Ghost memory has to autogenerate and use a swap file dynamically with on-demand approach So, we do not need to have a fixed size swap partition. The `/etc/init.d/***` script has to be existed easy-to-usage to users. It enables or disables the swap file, with file size (re-)computed automatically to fit the current RAM size instead of a swap partition.

The current source tree is swapspace 1.10 (Debian/Ubuntu package version `1.10-4ubuntu4`, see `debian/changelog`). The daemon watches `/proc/meminfo`; when the free share of virtual memory drops below `lower_freelimit` it creates a new swap file in the swap directory (default `/var/lib/swapspace`), and when it rises above `upper_freelimit` it releases swap files again. Every swap file is between `min_swapsize` and `max_swapsize` in size. The program, init script, package and paths are still named `swapspace`.


### Source tree
```
.
├── Makefile              # top-level build: src/ and doc/, install / uninstall / dist
├── src/                  # daemon sources (main.c, memory.c, swaps.c, state.c, opts.c, ...)
│   └── hog.c             # "hog" test helper: allocates and holds N megabytes of memory
├── swapspace.conf        # default configuration, installed as /etc/swapspace.conf
├── doc/                  # man page swapspace.8, state machine diagram fsm.dot / fsm.png
├── debian/               # Debian/Ubuntu packaging (rules, control, init script, quilt patches)
├── README                # original swapspace README
├── VERSION, DATE         # version string and date used for the build
└── COPYING               # GPL-2.0
```


### Requirements
* Linux, `gcc` (the code is built with `--std=gnu99`) and `make`
* For the Debian package: `debhelper`, `quilt`, `devscripts` (`debuild`)
* Optional: `circo` from graphviz to regenerate `doc/fsm.png`


### Build
```bash
$ make                       # builds src/swapspace and src/hog
$ ./src/swapspace --version
$ ./src/swapspace --help     # list all command line options
$ make clean                 # remove object files (make distclean also removes the binaries)
```


### How to use
We assume that you use Ubuntu 16.04 x86_64 distribution (the latest changelog entry targets Ubuntu 18.04 "bionic").

Install with the Debian package:
```bash
$ debuild -us -uc
$ tree ./debian/swapspace
$ ls -al ../swapspace_*.deb
$ sudo apt install ../swapspace_*.deb
```

Or install directly from the source tree (`sudo make uninstall` removes it again):
```bash
$ sudo make install
```

And then, start the daemon as follows.
```bash
$ sudo /etc/init.d/swapspace start
$ sudo /etc/init.d/swapspace status
$ sudo ls /var/lib/swapspace
```

To check the configuration without starting the daemon, run `sudo swapspace --inspect`. `sudo swapspace --erase` tries to free all swap files and exits.


### Configuration
Settings are read from `/etc/swapspace.conf` (or the file given with `-c`); every setting also has a command line option. Available settings:
`swappath`, `lower_freelimit`, `upper_freelimit`, `freetarget`, `min_swapsize`, `max_swapsize`, `cooldown`, `buffer_elasticity`, `cache_elasticity`, `paranoid`, `pidfile`, `daemon`, `quiet`, `verbose`. See `doc/swapspace.8` and the comments in `swapspace.conf` for their meaning and defaults.


### Testing
CI (`.travis.yml`) builds the tree with `make` and runs `./src/swapspace --version`. After building, run `sh tests/test-options.sh` for offline command-line parsing regression tests. These exercise valid and invalid sizes and path lengths without starting the daemon or allocating swap. Actual swap management and the `hog` helper require an isolated test system; they can change the system swap configuration or exhaust memory.


### License
GNU General Public License v2.0, see `COPYING`.


### Contact
If you have any quesitons, Please do not hesitate to contact me. My email address is leemgs.at.gmail.com.
