---
layout: default
title: JetBrains Toolbox
parent: Funcionalidades
nav_order: 22
render_with_liquid: false
---

# JetBrains Toolbox

## Qué hace

Instala [JetBrains Toolbox App](https://www.jetbrains.com/toolbox-app/) en ámbito de usuario
(`~/.local/share/JetBrains/Toolbox/`) y crea su entrada de escritorio
`~/.local/share/applications/jetbrains-toolbox.desktop` para gestionar e instalar IDEs de JetBrains
(como **IntelliJ IDEA** y **DataGrip**), sin forzar autostart ni modificar los iconos pineados de
Mint-Dock.

## Estado

- Estable.
- Plataformas: Linux Ubuntu-like con escritorio (`not ephemeral`, `not is_headless`), `x86_64` y `arm64`.
- Desde: 2026-12-19.

## Archivos implicados

| Archivo | Rol |
| --- | --- |
| `home/.chezmoiscripts/linux/run_onchange_before_24_install_jetbrains_toolbox.sh.tmpl` | Descarga el `.tar.gz` oficial de JetBrains Toolbox, instala el paquete en `~/.local/share/JetBrains/Toolbox/` y crea `~/.local/share/applications/jetbrains-toolbox.desktop` si falta. |

## Variables y condiciones

| Variable | Efecto |
| --- | --- |
| `ephemeral` | Si es `true`, el script renderiza vacío. |
| `is_headless` | Si es `true`, el script renderiza vacío. |
| `is_ubuntu_like` | Debe ser `true` para ejecutarse. |

No añade claves nuevas a `[data]`, por lo que las máquinas existentes solo necesitan `chezmoi apply`.

## Instalación

1. Comprueba si `~/.local/share/JetBrains/Toolbox/bin/jetbrains-toolbox` ya existe y es ejecutable;
   si es así, solo garantiza que exista el `.desktop` y sale sin sobrescribir la instalación ni sus
   auto-actualizaciones.
2. Detecta la arquitectura (`x86_64` → `platform=linux`, `aarch64`/`arm64` → `platform=linuxARM64`).
3. Descarga el archivo oficial desde
   `https://data.services.jetbrains.com/products/download?platform=<platform>&code=TBA` en un
   directorio temporal.
4. Extrae e instala el contenido en `~/.local/share/JetBrains/Toolbox/` y crea
   `~/.local/share/applications/jetbrains-toolbox.desktop` (actualizando la caché de `.desktop` si
   `update-desktop-database` está disponible).

## Verificación

```bash
ls -lh ~/.local/share/JetBrains/Toolbox/bin/jetbrains-toolbox
cat ~/.local/share/applications/jetbrains-toolbox.desktop
```

Resultado esperado: el binario existe con permisos de ejecución y el archivo `.desktop` apunta a
`~/.local/share/JetBrains/Toolbox/bin/jetbrains-toolbox %u`. Al abrir **Ulauncher** (`Alt+Space`)
aparecerá *JetBrains Toolbox*.

## Configuración

- **Sin autostart forzado**: el script no crea `~/.config/autostart/jetbrains-toolbox.desktop`. Si
  quieres que arranque al iniciar sesión (o desactivarlo), configúralo desde *Settings → Run at
  login* dentro de Toolbox.
- **Lanzadores independientes por IDE**: al instalar **IntelliJ IDEA** o **DataGrip** desde Toolbox,
  cada IDE crea su propio `.desktop` en `~/.local/share/applications/`, por lo que puedes abrirlos
  directamente desde Ulauncher o pinearlos en Mint-Dock sin tener Toolbox pineado en el dock.
- **Scripts de terminal (opcional)**: en *Settings → Tools → Generate shell scripts*, apunta la ruta
  a `~/.local/bin` (ya incluida en el `PATH` de Zsh) para lanzar proyectos con `idea .` o `datagrip`.

## Desactivar o eliminar

1. Borra `home/.chezmoiscripts/linux/run_onchange_before_24_install_jetbrains_toolbox.sh.tmpl`.
2. Elimina la instalación local y el acceso directo (si también quieres borrar los IDEs instalados
   por Toolbox, desinstálalos antes desde la app):

```bash
rm -rf ~/.local/share/JetBrains/Toolbox
rm -f ~/.local/share/applications/jetbrains-toolbox.desktop
rm -f ~/.config/autostart/jetbrains-toolbox.desktop
```

## Problemas conocidos

| Síntoma | Causa | Solución |
| --- | --- | --- |
| Toolbox no aparece inmediatamente en el menú o Ulauncher | La caché de aplicaciones aún no se refrescó | Ejecuta `update-desktop-database ~/.local/share/applications` o reinicia Ulauncher. |
| Toolbox no arranca en una versión antigua basada en AppImage | Falta `libfuse2` en el sistema | Las versiones recientes son binarios nativos sin FUSE; si usas una build antigua, instala `sudo apt install libfuse2t64` (o `libfuse2`). |

## Notas de diseño

- **Script `run_onchange_before_` en lugar de `chezmoiexternal`**: JetBrains Toolbox se auto-actualiza
  y almacena estado e IDEs dentro de `~/.local/share/JetBrains/Toolbox/`. Gestionarlo como external
  con `exact = true` provocaría deriva o sobrescribiría actualizaciones; el script solo realiza la
  instalación inicial si falta el binario.
- **Copia completa del directorio extraído**: las builds recientes de Toolbox distribuyen
  `bin/jetbrains-toolbox` junto a librerías y recursos hermanos (`lib/`, iconos), por lo que el
  script copia todo el contenido del paquete extraído y mantiene compatibilidad con el formato
  antiguo de binario único.

## Referencias

- [JetBrains Toolbox App](https://www.jetbrains.com/toolbox-app/)
- [Ulauncher](ulauncher.md)
- [Mint-Dock](cinnamon-mint-dock.md)
