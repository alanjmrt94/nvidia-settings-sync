# nvidia-settings-sync

<small>by [alanjmrt94](https://github.com/alanjmrt94) · Launchpad: [~alanjmrt94](https://launchpad.net/~alanjmrt94) · PPA: [ubuntu-tools](https://launchpad.net/~alanjmrt94/+archive/ubuntu/ubuntu-tools) · umbrella: [ubuntu-tools](https://github.com/alanjmrt94/ubuntu-tools) · <a href="README-es.md">Leer en Español</a></small>

Keep `nvidia-settings` aligned with the installed NVIDIA driver. Ubuntu’s `nvidia-settings` package often lags behind the driver.

**Status:** 1.1.0. Published on GitHub and on the PPA `ppa:alanjmrt94/ubuntu-tools`. Apply is not the default. Part of the [ubuntu-tools](https://github.com/alanjmrt94/ubuntu-tools) umbrella.

The Debian package **must not** be named `nvidia-settings` (Ubuntu already ships that package).

## Install

```bash
sudo add-apt-repository ppa:alanjmrt94/ubuntu-tools
sudo apt update
sudo apt install nvidia-settings-sync
```

## Usage

```bash
nvidia-settings-sync status
nvidia-settings-sync sync --dry-run
sudo nvidia-settings-sync sync --apply
nvidia-settings-sync --version
nvidia-settings-sync autostart-enable
nvidia-settings-sync sudo-enable --nopasswd
nvidia-settings-sync cleanup
```

With no arguments, `status` shows the intro, version and a compact status: driver package, installed driver, loaded driver and `nvidia-settings`. Press `m` for more detail (on-disk module, NVML, recommended package); the prompt says so (`m = show more`). If `nvidia-settings` does not match the installed driver, it asks whether to install that version now; the default is yes (`[Y/n/m]`, Enter is enough). Confirming asks for `sudo` so you can enter the password and install. If `nvidia-settings` is already aligned, it does not ask to show more detail. It always validates autostart: if it is present and valid, it exits; if it is missing or outdated, it asks (default yes, `[Y/n]`). When configuring it, it asks whether to allow passwordless sudo (default no). That can be enabled later with `sudo-enable` or `--nopasswd`: it asks for the password, checks it, and only then turns it on. If not, sudo is always requested. The summary reports a pending reboot, NVML mismatch and missing tools. A leftover `~/.local/bin` wrapper is removed automatically. If old `.so` files from another version remain, it asks whether to delete them; if a reboot is still pending, it waits until login and then removes them. After an `apt` driver update, the hook aligns on its own. On a terminal, an aligned `nvidia-settings` version is green, a mismatched one is red, and a loaded driver that differs from the installed package is yellow.

`--apply` downloads the NVIDIA tarball over HTTPS, checks the published `sha256sum`, installs missing build dependencies, compiles as the user who ran `sudo` (errors only) and installs the binary, GTK/Wayland libraries and an XWayland wrapper under `NVIDIA_SETTINGS_SYNC_PREFIX` (default `/usr/local`). If it fails and does not install, it summarizes what was missing or not found. NVIDIA does not publish a detached GPG signature for this archive.

UI language: Spanish and English. Default `auto` (system locale). Override with `UI_LANG=es|en|auto`.

## Donations

If this tool helps you, you can support the work here:

[https://cafecito.app/alanjmrt94](https://cafecito.app/alanjmrt94)

## Changelog

All versions, changes and fixes: **[CHANGELOG.md](CHANGELOG.md)**. Spanish notes: [CHANGELOG-es.md](CHANGELOG-es.md).

## License

[MIT](LICENSE)
