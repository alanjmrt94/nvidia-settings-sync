# nvidia-settings-sync

<small>por [alanjmrt94](https://github.com/alanjmrt94) · Launchpad: [~alanjmrt94](https://launchpad.net/~alanjmrt94) · PPA: [ubuntu-tools](https://launchpad.net/~alanjmrt94/+archive/ubuntu/ubuntu-tools) · paraguas: [ubuntu-tools](https://github.com/alanjmrt94/ubuntu-tools) · <a href="README.md">Read in English</a></small>

Alinea `nvidia-settings` con el driver NVIDIA instalado. El paquete `nvidia-settings` de Ubuntu suele quedar atrás respecto del driver.

**Estado:** 1.1.0. Publicado en GitHub y en el PPA `ppa:alanjmrt94/ubuntu-tools`. Apply no es el default. Forma parte del paraguas [ubuntu-tools](https://github.com/alanjmrt94/ubuntu-tools).

El paquete Debian **no** puede llamarse `nvidia-settings` (Ubuntu ya publica ese paquete).

## Instalación

```bash
sudo add-apt-repository ppa:alanjmrt94/ubuntu-tools
sudo apt update
sudo apt install nvidia-settings-sync
```

## Uso

```bash
nvidia-settings-sync status
nvidia-settings-sync sync --dry-run
sudo nvidia-settings-sync sync --apply
nvidia-settings-sync --version
nvidia-settings-sync autostart-enable
nvidia-settings-sync sudo-enable --nopasswd
nvidia-settings-sync cleanup
```

Sin argumentos, `status` muestra la intro, la versión y un estado compacto: paquete, driver instalado, driver cargado y `nvidia-settings`. `m` abre el detalle (módulo en disco, NVML, recomendado) y el prompt lo aclara (`m = ver más`). Si `nvidia-settings` no coincide con el driver instalado, pregunta si instalar ya esa versión; el default es sí (`[S/n/m]`, Enter alcanza). Si confirmás, pide `sudo` para ingresar la contraseña e instalar. Si `nvidia-settings` ya está alineado, no pregunta si mostrar más detalle. Siempre valida el autostart: si está activo y es válido, cierra; si falta o quedó viejo, pregunta (default sí, `[S/n]`). Al configurarlo pregunta si permitir sudo sin contraseña (default no). Eso se puede activar después con `sudo-enable` o `--nopasswd`: pide la clave, la valida y recién ahí queda activo. Si no, siempre pide sudo. El resumen avisa reinicio pendiente, mismatch NVML y herramientas faltantes. Un wrapper viejo en `~/.local/bin` se quita solo. Si quedan `.so` de otra versión, pregunta si borrarlas; si todavía no reiniciaste, espera al inicio y ahí las borra. Tras un `apt` que actualiza el driver, el hook alinea solo. En terminal, la versión de `nvidia-settings` sale en verde si está alineada y en rojo si no; el driver cargado sale en amarillo si no coincide con el instalado.

`--apply` baja el tarball NVIDIA por HTTPS, verifica el `sha256sum` publicado, instala dependencias de compilación si faltan, compila como el usuario que corrió `sudo` (solo muestra errores) e instala el binario, las bibliotecas GTK/Wayland y un wrapper XWayland en `NVIDIA_SETTINGS_SYNC_PREFIX` (default `/usr/local`). Si falla y no instala, resume lo faltante o no encontrado. NVIDIA no publica una firma GPG suelta de este archivo.

Idioma de la UI: español e inglés. Por defecto `auto` (locale del sistema). Forzar con `UI_LANG=es|en|auto`.

## Donaciones

Si esta herramienta te sirve, podés apoyar el trabajo acá:

[https://cafecito.app/alanjmrt94](https://cafecito.app/alanjmrt94)

## Novedades

Todas las versiones, cambios y correcciones: **[CHANGELOG-es.md](CHANGELOG-es.md)**. Inglés: [CHANGELOG.md](CHANGELOG.md).

## Licencia

[MIT](LICENSE)
