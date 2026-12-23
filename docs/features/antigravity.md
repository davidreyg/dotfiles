---
layout: default
title: Google Antigravity
parent: Funcionalidades
nav_order: 23
---

# Google Antigravity

## Qué hace

Instala y mantiene actualizado **Google Antigravity App** (`antigravity-app`) en escritorios Linux
basados en APT (Debian, Ubuntu, Linux Mint) desde el **repositorio APT oficial de Google**, con
clave de firma en `/etc/apt/keyrings/antigravity-repo-key.gpg` y fuente en
`/etc/apt/sources.list.d/antigravity-app.list`.

Además, limpia automáticamente cualquier instalación previa hecha con el antiguo `.tar.gz` /
`update-antigravity` sin tocar los datos de usuario (`~/.gemini/antigravity` ni
`~/.config/Antigravity`).

## Estado

- Estable.
- Plataformas: Linux con escritorio basado en APT (`not ephemeral`, `not is_headless`, `is_apt_based`).
- Actualizado a repositorio APT oficial: 2026-12-22 (antes `.tar.gz` desde 2026-12-19).

## Archivos implicados

| Archivo | Rol |
| --- | --- |
| `home/.chezmoiscripts/linux/run_onchange_before_26_install_antigravity.sh.tmpl` | Configura el repositorio APT oficial firmado de Google, instala `antigravity-app` y elimina restos de la instalación previa en `.tar.gz` (`~/.local/opt/antigravity`, wrapper `~/.local/bin/antigravity`, `update-antigravity`, `.desktop` e icono locales). |

## Variables y condiciones

No añade claves a `[data]`. Se renderiza únicamente cuando:

- `eq .chezmoi.os "linux"`
- `not .ephemeral`
- `not .is_headless`
- `.is_apt_based`

## Instalación y uso

En una máquina con escritorio basado en APT, `chezmoi apply` configura el repositorio, instala
`antigravity-app` y limpia la instalación antigua en `.tar.gz` si existía.

Las actualizaciones posteriores entran por el gestor de paquetes del sistema:

```bash
sudo apt update && sudo apt upgrade
```

La integración con el menú de aplicaciones (Ulauncher, Cinnamon, Mint-Dock) y el sandbox de
Electron los gestiona el propio paquete `.deb`.

## Verificación

```bash
dpkg -s antigravity-app
test -f /etc/apt/sources.list.d/antigravity-app.list
test -f /etc/apt/keyrings/antigravity-repo-key.gpg
test ! -e ~/.local/opt/antigravity
```

## Desactivar o eliminar

1. Desinstala el paquete y elimina el repositorio/clave:

```bash
sudo apt remove --purge antigravity-app
sudo rm -f /etc/apt/sources.list.d/antigravity-app.list /etc/apt/keyrings/antigravity-repo-key.gpg
sudo apt update
```

2. Si no quieres volver a instalarlo en futuras máquinas, borra
   `home/.chezmoiscripts/linux/run_onchange_before_26_install_antigravity.sh.tmpl`.

## Problemas conocidos

| Síntoma | Causa | Solución |
| --- | --- | --- |
| `Falta curl` o `Falta gpg` | Dependencia previa no disponible | Instalar `curl` y `gnupg` (incluido en `run_onchange_before_10_install-packages.sh.tmpl`). |
| La ruta del repositorio contiene `-dev` (`antigravity-auto-updater-dev`) | Nombre del proyecto GCP del repositorio oficial de Google | Es la URL oficial documentada en `antigravity.google/docs/getting-started`. |

## Notas de diseño

- Se migró de `.tar.gz` + `update-antigravity` al repositorio APT oficial (`antigravity-app-debian`)
  para alinear Antigravity con el mismo patrón de VS Code y Brave, delegar las actualizaciones en
  `apt upgrade` y evitar wrappers manuales de AppArmor/`--no-sandbox` y `.desktop`.
- La limpieza automática elimina solo binarios/lanzadores locales heredados en `~/.local/` y nunca
  toca `~/.gemini/antigravity` ni `~/.config/Antigravity`.

## Referencias

- [Google Antigravity — Getting Started](https://antigravity.google/docs/getting-started)
- [Google Antigravity — Descargas](https://antigravity.google/download)
