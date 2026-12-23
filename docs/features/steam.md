---
layout: default
title: Steam
parent: Funcionalidades
nav_order: 24
---

# Steam

## Qué hace

Instala [Steam](https://store.steampowered.com/) mediante el paquete oficial `steam-installer` del
repositorio `multiverse` de Ubuntu/Linux Mint, habilitando la arquitectura multiarch `i386`
requerida por las librerías de 32 bits del cliente.

## Estado

- Estable.
- Plataformas: Linux Ubuntu-like `amd64` con escritorio (`not ephemeral`, `not is_headless`, perfiles
  `personal` y `work`).
- Desde: 2026-12-19.

## Archivos implicados

| Archivo | Rol |
| --- | --- |
| `home/.chezmoiscripts/linux/run_onchange_before_25_install_steam.sh.tmpl` | Habilita `i386` si falta e instala `steam-installer` vía APT de forma idempotente. |

## Variables y condiciones

No añade claves a `[data]`. El script solo se renderiza cuando se cumplen todas estas condiciones:

| Condición | Efecto |
| --- | --- |
| `eq .chezmoi.os "linux"` | Solo Linux. |
| `is_ubuntu_like` | Solo Ubuntu y derivadas (Linux Mint, Pop!_OS, etc., donde existe `steam-installer` en `multiverse`). |
| `eq .chezmoi.arch "amd64"` | `steam-installer` solo existe para arquitectura x86_64. |
| `not is_headless` | Se omite en servidores y WSL. |
| `not ephemeral` | Se omite en contenedores, CI y entornos desechables. |

Se aplica tanto en `personal` como en `work`.

## Instalación

En cada `chezmoi apply` donde cambie el script:

1. Comprueba con `dpkg-query` si `steam-installer` o `steam-launcher` ya están instalados; si alguno
   lo está, sale sin pedir `sudo` ni tocar paquetes.
2. Verifica con `dpkg --print-foreign-architectures` si `i386` está habilitada; si falta, ejecuta
   `dpkg --add-architecture i386`.
3. Ejecuta `apt-get update` y `DEBIAN_FRONTEND=noninteractive apt-get install -y steam-installer`.

Equivalente manual:

```bash
sudo dpkg --add-architecture i386
sudo apt-get update
sudo apt-get install -y steam-installer
```

## Verificación

```bash
dpkg-query -W -f='${Status}\n' steam-installer
command -v steam
```

Resultado esperado: `install ok installed` y la ruta `/usr/games/steam` (o `/usr/bin/steam`).

## Configuración

- Al abrir Steam por primera vez, el lanzador descarga el cliente y su runtime en
  `~/.local/share/Steam`.
- Si usas el driver propietario de NVIDIA, Ubuntu recomienda instalar también las librerías 32-bit
  de vídeo y Vulkan:

```bash
sudo apt-get install -y nvidia-driver-libs:i386 nvidia-vulkan-icd:i386
```

## Desactivar o eliminar

1. Borra `home/.chezmoiscripts/linux/run_onchange_before_25_install_steam.sh.tmpl`.
2. Desinstala el paquete y, opcionalmente, limpia la caché/juegos en `~/.local/share/Steam`:

```bash
sudo apt-get purge -y steam-installer
sudo apt-get autoremove -y
```

## Problemas conocidos

| Síntoma | Causa | Solución |
| --- | --- | --- |
| `Unable to locate package steam-installer` | El componente `multiverse` no está habilitado en APT. | Ejecuta `sudo add-apt-repository multiverse && sudo apt-get update` y vuelve a correr `chezmoi apply`. |
| Error de OpenGL / Vulkan al iniciar juegos en GPU NVIDIA | Faltan las librerías 32-bit del driver propietario. | Instala `nvidia-driver-libs:i386` y `nvidia-vulkan-icd:i386`. |

## Notas de diseño

- Se eligió `steam-installer` (APT) en lugar de Flathub (`com.valvesoftware.Steam`) para evitar
  restricciones de sandbox al montar bibliotecas en discos secundarios, usar mandos, Proton o
  herramientas del sistema.
- Si el equipo ya tiene `steam-launcher` (instalado desde el `.deb` oficial de Valve), el script lo
  detecta y sale con éxito para evitar conflictos (`steam-installer` declara `Conflicts: steam-launcher`).
- No añade nuevas claves a `[data]`, por lo que en máquinas existentes basta con `chezmoi apply`.
