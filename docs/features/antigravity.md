---
layout: default
title: Google Antigravity
parent: Funcionalidades
nav_order: 23
---

# Google Antigravity

## Qué hace

Instala y actualiza **Google Antigravity App** en Linux desde la distribución oficial (`.tar.gz`),
crea un lanzador XDG (`~/.local/share/applications/antigravity.desktop`) para que aparezca en
Ulauncher, Cinnamon y Mint-Dock, y expone el comando `update-antigravity` para actualizar bajo
demanda mediante reemplazo atómico (sin sobreescribir archivos encima ni perder la versión previa
si falla la descarga).

## Estado

- Estable.
- Plataformas: Linux con escritorio (`x86_64` y `arm64`, `not ephemeral`, `not is_headless`).
- Desde: 2026-12-19.

## Archivos implicados

| Archivo | Rol |
| --- | --- |
| `home/dot_local/bin/executable_update-antigravity` | CLI desplegado en `~/.local/bin/update-antigravity` que consulta la última URL oficial, descarga/extrae el tarball en una carpeta temporal, hace un swap atómico a `~/.local/opt/antigravity`, genera el wrapper `~/.local/bin/antigravity`, instala el icono y actualiza `antigravity.desktop`. |
| `home/.chezmoiscripts/linux/run_after_25_install_antigravity.sh.tmpl` | Ejecuta `update-antigravity` solo si `~/.local/opt/antigravity/antigravity-app` aún no existe (instalación inicial en máquinas nuevas). |
| `home/.chezmoiignore` | Omite `.local/bin/update-antigravity` en entornos fuera de Linux, `ephemeral` o `is_headless`. |

## Variables y condiciones

No añade claves a `[data]`. Se aplica únicamente en Linux cuando `not is_headless` y `not ephemeral`.

## Instalación y uso

En una máquina nueva con escritorio Linux, `chezmoi apply` despliega `~/.local/bin/update-antigravity`
y ejecuta la instalación inicial automáticamente.

A partir de ahí, `chezmoi apply` no vuelve a descargar nada; las actualizaciones se lanzan cuando
quieras con:

```bash
# Comprobar si hay una versión oficial nueva
update-antigravity --check

# Instalar o actualizar (cierra la app primero; usa --force para omitir el aviso)
update-antigravity

# Ver versión instalada, rutas y estado del .desktop
update-antigravity --status
```

### Cómo reemplaza los archivos al actualizar

1. Descarga y extrae el `.tar.gz` nuevo en `~/.local/opt/.antigravity.new.XXXXXX` (mismo sistema de archivos).
2. Comprueba que `antigravity-app` existe dentro de la carpeta temporal.
3. Mueve `~/.local/opt/antigravity` a `~/.local/opt/.antigravity.old.XXXXXX`, mueve `.new` a `~/.local/opt/antigravity` y borra `.old` solo si el cambio tuvo éxito (con restauración automática en caso de error).
4. Los datos de usuario (`~/.gemini/antigravity` y `~/.config/Antigravity`) no se tocan.

## Verificación

```bash
update-antigravity --status
update-antigravity --check
test -f ~/.local/share/applications/antigravity.desktop
```

## Desactivar o eliminar

1. Desinstala los binarios y el acceso directo locales:

```bash
update-antigravity --remove
```

2. Si no quieres volver a instalarlo en futuras máquinas, borra
   `home/dot_local/bin/executable_update-antigravity`,
   `home/.chezmoiscripts/linux/run_after_25_install_antigravity.sh.tmpl` y su bloque en
   `home/.chezmoiignore`.

## Problemas conocidos

| Síntoma | Causa | Solución |
| --- | --- | --- |
| La app no abre en Ubuntu 24.04 / Linux Mint 22 | `kernel.apparmor_restrict_unprivileged_userns=1` bloquea `chrome-sandbox` sin setuid | El wrapper `~/.local/bin/antigravity` detecta esta condición automáticamente y pasa `--no-sandbox`. |
| `update-antigravity` avisa que la app está en ejecución | Se protege contra reemplazar binarios en uso | Cierra Google Antigravity y vuelve a ejecutar `update-antigravity` (o usa `--force`). |
| No aparece de inmediato en Ulauncher | Índice de `.desktop` aún en caché | El script ejecuta `update-desktop-database`; si persiste, reinicia Ulauncher. |

## Notas de diseño

- Google distribuye Antigravity App en Linux como tarball oficial con un `<version>-<build>`
  dinámico en `storage.googleapis.com`, por lo que `chezmoiexternal` no puede apuntar a una URL fija
  sin acoplar `chezmoi diff`/`status` a la red ni vigilar cientos de archivos internos de Electron.
- Extraer con `--strip-components=1` normaliza `Antigravity-x64/` y `Antigravity-arm64/` bajo
  `~/.local/opt/antigravity`.

## Referencias

- [Google Antigravity — Getting Started](https://antigravity.google/docs/getting-started)
- [Google Antigravity — Descargas](https://antigravity.google/download)
