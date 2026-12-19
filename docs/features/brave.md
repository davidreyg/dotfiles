---
layout: default
title: Brave Browser
parent: Funcionalidades
nav_order: 19
---

# Brave Browser

## Qué hace

Configura el repositorio APT oficial de [Brave](https://brave.com/) en formato DEB822 con clave
firmada dedicada e instala `brave-browser` en escritorios Linux basados en `apt`.

## Estado

- Estable.
- Plataformas: Linux basado en `apt` con escritorio (`not ephemeral`, `not is_headless`).
- Desde: 2026-12-19.

## Archivos implicados

| Archivo | Rol |
| --- | --- |
| `home/.chezmoiscripts/linux/run_onchange_before_21_install_brave.sh.tmpl` | Configura `/usr/share/keyrings/brave-browser-archive-keyring.gpg` y `/etc/apt/sources.list.d/brave-browser-release.sources`, e instala `brave-browser`. |

## Variables y condiciones

No añade claves a `[data]`. Se ejecuta solo en Linux `is_apt_based`, `not ephemeral` y
`not is_headless`.

## Verificación

```bash
brave-browser --version
```

## Desactivar o eliminar

1. Borra `home/.chezmoiscripts/linux/run_onchange_before_21_install_brave.sh.tmpl`.
2. Si deseas desinstalarlo del sistema:

```bash
sudo apt-get purge -y brave-browser
sudo rm -f /etc/apt/sources.list.d/brave-browser-release.sources /usr/share/keyrings/brave-browser-archive-keyring.gpg
```
