---
layout: default
title: Stremio
parent: Funcionalidades
nav_order: 20
---

# Stremio

## Qué hace

Instala [Stremio](https://www.stremio.com/) desde
[Flathub](https://flathub.org/apps/com.stremio.Stremio) mediante Flatpak en ámbito de usuario.

## Estado

- Estable.
- Plataformas: Linux Ubuntu-like con escritorio (`not ephemeral`, `not is_headless`).
- Desde: 2026-12-19.

## Archivos implicados

| Archivo | Rol |
| --- | --- |
| `home/.chezmoiscripts/linux/run_onchange_before_10_install-packages.sh.tmpl` | Instala `flatpak` en escritorios Ubuntu-like. |
| `home/.chezmoiscripts/linux/run_onchange_before_23_install_stremio.sh.tmpl` | Configura Flathub por usuario e instala `com.stremio.Stremio`. |

## Variables y condiciones

No añade claves a `[data]`. Se ejecuta solo en Linux `is_ubuntu_like`, `not is_headless` y
`not ephemeral`.

## Verificación

```bash
flatpak info --user com.stremio.Stremio
```

## Desactivar o eliminar

1. Borra `home/.chezmoiscripts/linux/run_onchange_before_23_install_stremio.sh.tmpl`.
2. Desinstala la aplicación:

```bash
flatpak uninstall --user com.stremio.Stremio
```
