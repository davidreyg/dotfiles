---
layout: default
title: Claude Cursors
parent: Funcionalidades
nav_order: 12
render_with_liquid: false
---

# Claude Cursors

## Qué hace

Instala el tema de cursores animado [Claude Cursors](https://github.com/justinnguyen1073-creator/claude-cursors)
y lo deja seleccionado en Cinnamon y GNOME. El puntero es el *spark* de Claude y los cursores de
ocupado usan la mascota Duet; incluye todos los cursores estándar en 11 tamaños (12–72 px).

## Estado

- Estable.
- Plataformas: Linux con escritorio (probado en Linux Mint 22.3 Cinnamon).
- Desde: 2026-12-05.

## Archivos implicados

| Archivo | Rol |
| --- | --- |
| `home/.chezmoiexternal.toml.tmpl` | Descarga el asset `claude-cursors.tar.xz` de la última release y lo extrae |
| `home/.chezmoiscripts/linux/run_after_60_set-cursor-theme.sh.tmpl` | Selecciona `claude-cursors` con `gsettings` |
| `~/.icons/claude-cursors` | Tema instalado (53 archivos y 96 symlinks, ~223 MB) |

## Variables y condiciones

| Variable | Efecto |
| --- | --- |
| `ephemeral` | Si es `true`, no se descarga ni se activa. |
| `is_headless` | Si es `true`, no se descarga ni se activa (no hay escritorio). |
| `.chezmoi.os` | Solo se aplica en Linux. |

No añade claves nuevas a `[data]`: usa las existentes.

## Instalación

1. El external descarga el asset de la última release y lo extrae en `~/.icons`:

   ```toml
   [".icons/claude-cursors"]
       type = "archive"
       url = {{ gitHubLatestReleaseAssetURL "justinnguyen1073-creator/claude-cursors" "claude-cursors.tar.xz" | quote }}
       stripComponents = 1
       exact = true
       refreshPeriod = "168h"
   ```

   `stripComponents = 1` elimina la carpeta `claude-cursors/` del tarball y `exact = true` borra
   archivos obsoletos dentro de `~/.icons/claude-cursors` cuando cambia la release. El resto de
   `~/.icons` no se toca.

2. El script `run_after_60` selecciona el tema en Cinnamon y GNOME:

   ```bash
   gsettings set org.cinnamon.desktop.interface cursor-theme "'claude-cursors'"
   gsettings set org.gnome.desktop.interface cursor-theme "'claude-cursors'"
   ```

No cambia `cursor-size`: se respeta el tamaño actual del escritorio (el tema incluye 12–72 px y
Xcursor elige el más cercano). Si el tema no existe, el script avisa y sale con 0.

## Verificación

```bash
ls ~/.icons/claude-cursors/index.theme
find ~/.icons/claude-cursors -type f | wc -l          # 53
find ~/.icons/claude-cursors -type l | wc -l          # 96
du -sh ~/.icons/claude-cursors                        # ~223 MB
gsettings get org.cinnamon.desktop.interface cursor-theme   # 'claude-cursors'
gsettings get org.gnome.desktop.interface cursor-theme      # 'claude-cursors'
```

Resultado esperado: el tema existe, ocupa ~223 MB y ambos esquemas devuelven `'claude-cursors'`.
Un segundo `chezmoi apply` no vuelve a descargar hasta que expire `refreshPeriod` o cambie la release.
Antes del primer apply, `chezmoi status` lista los archivos del external; es normal y queda limpio
después de aplicarlo.

## Configuración

- Ruta: `~/.icons/claude-cursors` (la ruta que documenta el upstream y que busca libXcursor).
- Tamaños incluidos: 12, 18, 24, 30, 36, 42, 48, 54, 60, 66 y 72 px.
- Herencia: `Inherits=breeze_cursors` en `index.theme`. Linux Mint no trae Breeze por defecto; el
  tema define los cursores estándar, así que solo se usa como respaldo para nombres no incluidos.
- Actualización: el external resuelve la última release al renderizar (la consulta a la API de GitHub
  se cachea 12 h) y `refreshPeriod = "168h"` evita descargar el asset en cada apply. Para fijar una
  versión concreta, sustituye la URL por la del tag correspondiente.
- KDE Plasma no se configura automáticamente: se puede elegir en *Preferencias del sistema* o con
  `plasma-apply-cursortheme claude-cursors`.
- Aplicaciones Flatpak: si siguen usando el cursor del sistema, se puede forzar con
  `flatpak override --user --env=XCURSOR_THEME=claude-cursors`.

## Desactivar o eliminar

1. Borra del `home/.chezmoiexternal.toml.tmpl` el bloque `[".icons/claude-cursors"]`.
2. Borra `home/.chezmoiscripts/linux/run_after_60_set-cursor-theme.sh.tmpl`.
3. Restaura el cursor anterior y limpia el tema:

   ```bash
   gsettings set org.cinnamon.desktop.interface cursor-theme "'Bibata-Modern-Classic'"
   gsettings set org.gnome.desktop.interface cursor-theme "'Bibata-Modern-Classic'"
   rm -rf ~/.icons/claude-cursors
   chezmoi apply --dry-run --verbose
   ```

## Problemas conocidos

| Síntoma | Causa | Solución |
| --- | --- | --- |
| El tema ocupa mucho | Cada cursor está animado en 11 tamaños | Es el tamaño real del upstream (~223 MB); no se puede reducir sin recortar tamaños al compilar. |
| `No se pudo configurar ... (¿sesión sin DBus?)` | `chezmoi apply` por SSH sin bus de sesión | Ejecuta `chezmoi apply` desde la sesión gráfica o fija el cursor a mano. |
| El cursor no cambia en aplicaciones Flatpak | Flatpak usa su propio entorno de cursores | `flatpak override --user --env=XCURSOR_THEME=claude-cursors` y reinicia la aplicación. |
| El cursor no cambia hasta cerrar sesión | Caché del escritorio o del compositor | Cierra sesión y vuelve a entrar; comprueba `gsettings get`. |
| Faltan cursores concretos | El tema no define ese nombre y hereda de `breeze_cursors` | Instala `breeze-cursor-theme` o usa otro tema para esos casos. |

## Notas de diseño

- **External y no script**: a diferencia de Agata o Tela Circle, este repo publica un asset de release
  listo para usar y el árbol solo tiene 53 archivos + 96 symlinks. Gestionarlo con un external es
  declarativo, permite `exact = true` y no hace falta un sello de versión.
- **Ruta `~/.icons`**: es la que documenta el upstream y la que busca libXcursor; no se usa
  `~/.local/share/icons` para evitar depender de la implementación de XDG de cada sistema.
- **Script mínimo**: el external no puede cambiar `gsettings`, así que `run_after_60` solo selecciona
  el tema. No descarga ni copia nada.
- **`exact = true` acotado**: el external apunta a `~/.icons/claude-cursors`, no a `~/.icons`, así que
  puede limpiar archivos obsoletos del tema sin tocar otros cursores del usuario.
- **Última release**: se usa `gitHubLatestReleaseAssetURL` y `refreshPeriod = "168h"`. Para fijar una
  versión concreta, sustituye la URL por el tag correspondiente, por ejemplo
  `.../releases/download/v1.7.0/claude-cursors.tar.xz`.
- **Proyecto no oficial**: el repositorio no declara licencia y es un proyecto fan; Claude, el logo de
  Claude y Claude Duet pertenecen a Anthropic. No está afiliado ni respaldado por Anthropic.

## Referencias

- [Repositorio Claude Cursors](https://github.com/justinnguyen1073-creator/claude-cursors)
- [Última release](https://github.com/justinnguyen1073-creator/claude-cursors/releases/latest)
- [Documentación de externals de chezmoi](https://www.chezmoi.io/reference/special-files/chezmoiexternal/)
