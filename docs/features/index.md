---
layout: default
title: Funcionalidades
nav_order: 10
has_children: true
description: Una página por funcionalidad del repositorio, con su instalación, verificación y desactivación.
---

# Funcionalidades

Cada funcionalidad del repositorio tiene su propia página con la misma estructura: qué hace, archivos
implicados, variables y condiciones, verificación, desactivación y notas de diseño.

| Página | Estado | Resumen |
| --- | --- | --- |
| [Zsh + Zinit](zsh.md) | Estable | Historial, autosugerencias, resaltado, completados y plugins. |
| [Starship](starship.md) | Estable | Prompt instalado y cargado de forma diferida. |
| [mise](mise.md) | Estable | Gestor de runtimes con autocompletado. |
| [Ulauncher](ulauncher.md) | Estable | Lanzador gráfico compatible con Wayland/X11 desde `.deb` oficial, con autostart y `Alt+Space`. |
| [rbw](rbw.md) | Estable | Bitwarden + agente SSH. |
| [Teclado Apple / Fn](teclado-apple.md) | Estable | `fnmode=2` para que F1-F12 funcionen sin Fn. |
| [Docker Engine + Compose](docker.md) | Estable | `docker-ce` + plugin Compose desde el repositorio oficial. |
| [Remmina](remmina.md) | Estable | Cliente de escritorio remoto instalado por usuario desde Flathub. |
| [NormCap](normcap.md) | Estable | Captura texto de la pantalla con OCR, instalado por usuario desde Flathub. |
| [Tela Circle](tela-circle.md) | Estable | Tema de iconos instalado y activado por defecto en Cinnamon/GNOME. |
| [Agata GTK](agata.md) | Estable | Tema GTK Nord oscuro instalado y activado por defecto en Cinnamon/GNOME. |
| [Claude Cursors](claude-cursors.md) | Estable | Tema de cursores animado instalado y activado en Cinnamon/GNOME. |
| [Transparent panels](cinnamon-transparent-panels.md) | Estable | Extensión de Cinnamon que hace transparentes los paneles sin ventanas maximizadas. |
| [QEMU/KVM](qemu-kvm.md) | Estable | Virtualización x86_64 con QEMU, libvirt y Virtual Machine Manager. |
| [Mint-Dock](cinnamon-mint-dock.md) | Experimental | Extensión dock nativa para Cinnamon compatible con Wayland/X11, con inicio automático, paneles arriba y `Ctrl+Alt+W`. |
| [Visual Studio Code](vscode.md) | Estable | Editor instalado y actualizado desde el repositorio APT oficial de Microsoft. |
| [VPN Hospital de Huaycán](vpn-huaycan.md) | Estable | strongSwan/`swanctl`, `docker-snat.sh` y credenciales desde `rbw` (solo `personal`). |
| [Bridge LAN (KVM)](lan-bridge.md) | Estable | Comando configurable `setup-lan-bridge` para crear `br0` + esclava Ethernet + red en `libvirt`. |
| [Brave Browser](brave.md) | Estable | Navegador instalado desde el repositorio APT oficial DEB822. |
| [Stremio](stremio.md) | Estable | Aplicación de streaming instalada por usuario desde Flathub. |
| [GitHub y GitLab CLI (gh / glab)](git-clis.md) | Estable | Clientes CLI oficiales `gh` y `glab` gestionados con `mise` + autocompletados de Zsh. |
| [JetBrains Toolbox](jetbrains-toolbox.md) | Estable | Gestor oficial de IDEs de JetBrains instalado en `~/.local/share/JetBrains/Toolbox/` con acceso `.desktop` (sin autostart forzado). |
| [Google Antigravity](antigravity.md) | Estable | Instalado y actualizado desde el repositorio APT oficial (`antigravity-app`) en escritorios basados en APT. |
| [Steam](steam.md) | Estable | Cliente de juegos instalado vía APT (`steam-installer` + multiarch `i386`) en escritorios Ubuntu-like `amd64`. |
| [mkcert](mkcert.md) | Estable | Paquetes APT `mkcert` y `libnss3-tools` para generar certificados TLS locales en desarrollo (`mkcert -install` manual). |
| [Zellij](zellij.md) | Estable | Multiplexor de terminal gestionado con `mise` + autocompletado de Zsh. |
| [RustDesk](rustdesk.md) | Estable | Cliente/servidor de escritorio remoto desde el `.deb` oficial (con servicio `systemd`) en escritorios basados en APT (`amd64`/`arm64`). |

Para añadir una página nueva:

1. Copia [`plantillas/nueva-feature.md`](../plantillas/nueva-feature.md).
2. Añade el front matter con `layout`, `title`, `parent: Funcionalidades` y `nav_order`.
3. Añade la fila en la tabla anterior y en el [índice](../index.md).
