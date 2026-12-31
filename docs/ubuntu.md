# Ubuntu

No empaquetar como `nvidia-settings`. Ese nombre ya lo usa el archivo de Ubuntu.

Instalación publicada: `sudo add-apt-repository ppa:alanjmrt94/ubuntu-tools` y `sudo apt install nvidia-settings-sync`. Series de upload: `focal`, `jammy`, `noble`, `resolute`. El empaquetado local siguiente suma `stonking`; Focal usa `debhelper-compat` 12 y el resto 13. Todavía no subido.

`--apply` instala en `/usr/local` (o `NVIDIA_SETTINGS_SYNC_PREFIX`): el binario real en `libexec`, un wrapper en `bin` que fuerza XWayland, y las `.so` GTK/Wayland del mismo build.

La compilación corre como el usuario de `sudo` y solo muestra errores. Si faltan paquetes de build, `--apply` intenta instalarlos; `apt install nvidia-settings-sync` ya los trae en Depends. Si al iniciar falta algo, el resumen avisa. En terminal, si se confirma el prompt, el comando pide `sudo` y la contraseña. También se puede correr `sudo nvidia-settings-sync sync --apply`.

Si el estado ya está alineado, no pregunta por más detalle. Siempre revisa el autostart: `.desktop`, copia root `/usr/local/libexec/nvidia-settings-sync` y que el helper coincida con la tool actual. Al configurarlo pregunta si dejar sudo sin contraseña; si no, siempre se pide la clave. `sudo-enable` / `--nopasswd` piden y validan sudo antes de activarlo. Al inicio o tras `apt`, si no está alineado, aplica sin preguntar solo si sudo sin clave está activo. `autostart-disable` quita desktop, helper, sudoers y el hook.

Un wrapper de usuario en `~/.local/bin` que apunta a `/usr/local/bin/nvidia-settings` se quita solo. Las `.so` viejas en `/usr/local/lib` se preguntan; si el kernel todavía no cargó el driver nuevo, se dejan hasta el inicio después del reinicio y ahí se borran.

Si `nvidia-driver-*-open` ya está en una versión nueva y el kernel sigue con el módulo anterior, `nvidia-smi` puede fallar por mismatch NVML. El objetivo de sync es la versión del paquete instalado; hay que reiniciar para cargar ese módulo.
