# Changelog

Spanish notes: [CHANGELOG-es.md](CHANGELOG-es.md).

## 1.1.0 — 2026-12-30

- First publication on GitHub and on the `ubuntu-tools` PPA.
- Includes stable 1.0.0 and later work: wrapper/`.so` cleanup, opt-in passwordless sudo, and the `autostart-enable`, `sudo-enable`, `sudo-disable` and `cleanup` commands.
- Package tests do not depend on `nvidia-settings` being installed, and they do not enable autostart if passwordless sudo is available.
- ShellCheck is clean for CI and for the package build.
- The package uses debhelper-compat 12 so it can also build on Ubuntu 20.04.
- Next local packaging: compat 13 by default, 12 only on Focal, and the `stonking` series (`1.1.0-5`). Not uploaded yet.
- Release notes: English in `CHANGELOG.md`, Spanish in `CHANGELOG-es.md`.

## 1.0.0 — 2026-12-30

- First stable version.
- If nvidia-settings is already aligned, do not ask whether to show more detail.
- Always validate autostart: if it is valid, close; if it is missing or stale, ask. Default is yes.
- Prefer `/usr/local/bin/nvidia-settings`, warn if `~/.local/bin` shadows it, and show reboot/NVML in the summary.
- Tarball cache, lock, clean old `.so` files, apt hook after a driver update, and a desktop notice.
- After a package update, refresh the autostart helper if it was already enabled. `postrm` removes hook, sudoers, helper and desktop file.
- The `~/.local/bin` wrapper is removed on its own. Old `.so` files are asked about; if a reboot is still needed, they are revalidated at login and only then deleted.
- When configuring autostart, ask whether to allow passwordless sudo. It can be enabled with `--nopasswd` or `sudo-enable` (asks for and checks the password). Otherwise sudo is always requested. Commands: `autostart-enable`, `sudo-enable`, `sudo-disable`, `cleanup`.

## 0.4.2-beta — 2026-12-30

- The download shows a progress bar and the checksum as `Checksum OK`.
- The close-out prints bold `Listo`/`Done`. The autostart prompt is shorter.
- The script is parsed in full at startup, so it does not break if the file changes during the build.

## 0.4.1-beta — 2026-12-30

- The build only shows errors. If it fails and does not install, it summarizes what is missing or not found.
- At startup, the summary warns if tools required to run are missing.
- `--apply` installs missing build dependencies. The Debian package declares them in Depends.

## 0.4.0-beta — 2026-12-30

- At the end, ask whether to add autostart: at login it validates and, if needed, applies the update without asking.
- Look for GTK libraries in both `_out/<arch>/` and the `gtk3/` or `gtk2/` subdirectory.

## 0.3.2-beta — 2026-12-30

- Compact status lists package, installed driver (bold) and then the loaded driver.
- The install prompt defaults to yes (`[S/n/m]` / `[Y/n/m]`) and notes that `m` shows more detail.
- On confirm, request `sudo` so the password can be entered and the install can proceed.

## 0.3.1-beta — 2026-12-30

- Compact status: loaded driver, installed driver, package and nvidia-settings.
- `m` shows the rest of the detail. Ask whether to install the new version now.
- Colors: aligned nvidia-settings in green, misaligned in red; loaded driver mismatch in yellow.

## 0.3.0-beta — 2026-12-30

- Distinguishes loaded driver, installed package, on-disk module and NVML.
- If there is a mismatch (new package without reboot), warn and propose `nvidia-settings` for the installed version.
- Show the package recommended by `ubuntu-drivers`.

## 0.2.4 — 2026-12-30

- `status` and `sync` show intro and version, like the other tools.

## 0.2.3 — 2026-12-30

- `--apply` installs the binary, GTK/Wayland libraries from the same build, and an XWayland wrapper.
- The build runs as the `sudo` user; root only installs.
- Prefix limited to `/usr/local`, `/opt/…` or `/tmp/…`. HTTPS-only downloads. Backup of the previous install.
- `--dry-run` and `--version` as flags; versions `620.73.04` and `620.73.4` are treated as equal.

## 0.2.2 — 2026-12-30

- If `nvidia-smi` fails (for example an NVML mismatch), read the module version from `/proc/driver/nvidia/version`.
- Messages with `%s` keep the value (version, prefix, option).

## 0.2.1 — 2026-12-29

- Compare versions normalizing `550.120` and `550.120.0`.
- The extracted directory is chosen by exact name; `find` remains a sorted fallback.
- Install prefix: absolute path, no `..`.
- `curl`, compiler and GTK headers move to Depends because `--apply` needs them.

## 0.2.0 — 2026-12-28

- `status` and `sync` (dry-run by default).
- `--apply`: download, verify NVIDIA `.sha256sum`, and only then extract, build and install.

## 0.1.0 — 2026-12-24

- Project stub. No sync logic.
