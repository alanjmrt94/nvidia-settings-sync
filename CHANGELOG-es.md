# Changelog

Notas en inglés: [CHANGELOG.md](CHANGELOG.md).

## 1.1.0 — 2026-12-30

- Primera publicación en GitHub y en el PPA `ubuntu-tools`.
- Incluye la 1.0.0 estable y lo posterior: limpieza de wrapper/`.so`, sudo sin contraseña opt-in y comandos `autostart-enable`, `sudo-enable`, `sudo-disable` y `cleanup`.
- Los tests del paquete no dependen de que `nvidia-settings` esté instalado, y no activan el autostart si hay sudo sin contraseña.
- ShellCheck queda limpio para CI y para el build del paquete.
- El paquete usa debhelper-compat 12 para poder construirse también en Ubuntu 20.04.
- Empaquetado local siguiente: compat 13 por defecto, 12 solo en Focal, y serie `stonking` (`1.1.0-5`). Todavía no subido.
- Notas de versión: inglés en `CHANGELOG.md`, español en `CHANGELOG-es.md`.

## 1.0.0 — 2026-12-30

- Primera versión estable.
- Si nvidia-settings ya está alineado, no pregunta si mostrar más detalle.
- Siempre valida el autostart: si es válido cierra; si falta o está viejo, pregunta. El default es sí.
- Prefiere `/usr/local/bin/nvidia-settings`, avisa si `~/.local/bin` lo tapa, y muestra reinicio/NVML en el resumen.
- Caché del tarball, lock, limpia `.so` viejas, hook apt tras update del driver y aviso de escritorio.
- Tras actualizar el paquete, se refresca el helper de autostart si ya estaba activo. `postrm` saca hook, sudoers, helper y desktop.
- El wrapper de `~/.local/bin` se quita solo. Las `.so` viejas se preguntan; si falta reiniciar, se revalidan al inicio y recién ahí se borran.
- Al configurar el autostart se pregunta si permitir sudo sin contraseña. Se puede activar con `--nopasswd` o `sudo-enable` (pide y valida la clave). Si no, siempre se pide sudo. Comandos: `autostart-enable`, `sudo-enable`, `sudo-disable`, `cleanup`.

## 0.4.2-beta — 2026-12-30

- La descarga muestra una barra de progreso y el checksum como `Checksum OK`.
- El cierre imprime `Listo`/`Done` en negrita. El prompt de autostart queda más corto.
- El script se parsea entero al arrancar, para no romper si el archivo cambia durante la compilación.

## 0.4.1-beta — 2026-12-30

- La compilación solo muestra errores. Si falla y no instala, resume lo faltante o no encontrado.
- Al iniciar, el resumen avisa si faltan herramientas para ejecutarse.
- `--apply` instala las dependencias de compilación que falten. El paquete Debian las declara en Depends.

## 0.4.0-beta — 2026-12-30

- Al terminar, pregunta si agregar al autostart: al inicio valida y, si hace falta, aplica la actualización sin preguntar.
- Busca las bibliotecas GTK tanto en `_out/<arch>/` como en el subdirectorio `gtk3/` o `gtk2/`.

## 0.3.2-beta — 2026-12-30

- El estado compacto lista paquete, driver instalado (en negrita) y después el driver cargado.
- El prompt de instalación tiene default sí/yes (`[S/n/m]` / `[Y/n/m]`) y aclara que `m` muestra más detalle.
- Al confirmar, pide `sudo` para que se pueda ingresar la contraseña e instalar.

## 0.3.1-beta — 2026-12-30

- Estado compacto: driver cargado, instalado, paquete y nvidia-settings.
- `m` muestra el resto del detalle. Pregunta si instalar ya la versión nueva.
- Colores: nvidia-settings alineado en verde, desalineado en rojo; driver cargado desfasado en amarillo.

## 0.3.0-beta — 2026-12-30

- Distingue driver cargado, paquete instalado, módulo en disco y NVML.
- Si hay desfase (paquete nuevo sin reinicio), avisa y propone `nvidia-settings` de la versión instalada.
- Muestra el paquete recomendado por `ubuntu-drivers`.

## 0.2.4 — 2026-12-30

- `status` y `sync` muestran intro y versión, como el resto de las tools.

## 0.2.3 — 2026-12-30

- `--apply` instala el binario, las bibliotecas GTK/Wayland del mismo build y un wrapper XWayland.
- La compilación corre como el usuario de `sudo`; root solo instala.
- Prefijo limitado a `/usr/local`, `/opt/…` o `/tmp/…`. Descargas solo HTTPS. Respaldo de la instalación anterior.
- `--dry-run` y `--version` como flags; las versiones `620.73.04` y `620.73.4` se consideran iguales.

## 0.2.2 — 2026-12-30

- Si `nvidia-smi` falla (p. ej. mismatch NVML), lee la versión del módulo en `/proc/driver/nvidia/version`.
- Los mensajes con `%s` conservan el valor (versión, prefijo, opción).

## 0.2.1 — 2026-12-29

- Compara versiones normalizando `550.120` y `550.120.0`.
- El directorio extraído se elige por nombre exacto; `find` queda de respaldo ordenado.
- Prefijo de instalación: ruta absoluta, sin `..`.
- `curl`, compilador y headers GTK pasan a Depends porque `--apply` los necesita.

## 0.2.0 — 2026-12-28

- `status` y `sync` (dry-run por defecto).
- `--apply`: descarga, verifica `.sha256sum` de NVIDIA, y recién entonces extrae, compila e instala.

## 0.1.0 — 2026-12-24

- Stub del proyecto. Sin lógica de sincronización.
