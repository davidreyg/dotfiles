---
layout: default
title: Mint-Dock
parent: Funcionalidades
nav_order: 15
render_with_liquid: false
---

# Mint-Dock

## Qué hace

Reemplaza a Plank Reloaded por [Mint-Dock](https://github.com/Hilyxx/cinnamon-spices-extensions/tree/mint-dock/mint-dock%40hilyxx)
(`mint-dock@hilyxx`), una extensión nativa de Cinnamon con soporte para **Wayland** y **X11**.
Descarga e instala la extensión desde Cinnamon Spices, compila sus traducciones, la activa en
Cinnamon para que arranque automáticamente en cada inicio de sesión, mueve los paneles inferiores
de Cinnamon arriba, quita el applet de lista de ventanas del panel y mantiene el atajo `Ctrl+Alt+W`
para cerrar ventanas. Además, limpia automáticamente cualquier instalación previa de
`plank-reloaded` y su PPA.

## Estado

- Experimental (proyecto joven, adoptado para reemplazar Plank Reloaded por soporte Wayland).
- Plataformas: Linux con Cinnamon (`5.8`–`6.8`) y sesión de escritorio (probado en Linux Mint 22.3,
  Cinnamon 6.6.9).
- Compatible con **Wayland** y **X11**.
- Reemplaza la antigua feature de Plank Reloaded (limitada a X11).

## Archivos implicados

| Archivo | Rol |
| --- | --- |
| `home/.chezmoiscripts/linux/run_onchange_before_19_remove-plank-reloaded.sh.tmpl` | Limpia `plank-reloaded`, su PPA/keyring (`zquestz`) y posibles `.desktop` de autostart si existían |
| `home/.chezmoiscripts/linux/run_after_80_install-cinnamon-mint-dock.sh.tmpl` | Descarga e instala `mint-dock@hilyxx`, compila `.po`, activa la extensión (inicio automático con Cinnamon) y ajusta paneles, applets y atajo `Ctrl+Alt+W` |
| `~/.local/share/cinnamon/extensions/mint-dock@hilyxx/` | Extensión instalada |
| `~/.local/share/cinnamon/extensions/.mint-dock@hilyxx.version` | Sello de versión para no reinstalar en cada apply |
| `~/.config/cinnamon/spices/mint-dock@hilyxx/mint-dock@hilyxx.json` | Preferencias de Mint-Dock (`dock-position` y `click-animation-type`, inicializado/actualizado sin pisar `pinned-apps`) |
| `~/.local/share/locale/<idioma>/LC_MESSAGES/mint-dock@hilyxx.mo` | Traducciones compiladas con `msgfmt` |
| `docs/features/cinnamon-mint-dock.md` | Esta documentación |

No usa `.chezmoiexternal.toml.tmpl`: el ZIP se descarga en un directorio temporal y solo se copia la
carpeta de la extensión.

## Variables y condiciones

Script de instalación y configuración (`run_after_80_install-cinnamon-mint-dock.sh.tmpl`):

```gotemplate
{{- if and (eq .chezmoi.os "linux") (not .ephemeral) (not .is_headless) (eq (output "sh" "-c" "command -v cinnamon >/dev/null 2>&1 && echo yes || echo no" | trim) "yes") -}}
```

Script de limpieza de Plank Reloaded (`run_onchange_before_19_remove-plank-reloaded.sh.tmpl`):

```gotemplate
{{- if and (eq .chezmoi.os "linux") (not .ephemeral) (not .is_headless) .is_apt_based -}}
```

| Variable / condición | Efecto |
| --- | --- |
| `ephemeral` | Si es `true`, ambos scripts renderizan vacíos. |
| `is_headless` | Si es `true`, ambos scripts renderizan vacíos (no hay escritorio). |
| `.chezmoi.os` | Solo se aplican en Linux. |
| `is_apt_based` | Requisito para el script de limpieza del paquete/PPA de `plank-reloaded`. |
| `command -v cinnamon` | Si Cinnamon no está instalado, el script de Mint-Dock renderiza vacío. |

No añade claves nuevas a `[data]`, así que en máquinas existentes basta con ejecutar `chezmoi apply`.

## Instalación

1. **Limpieza automática de Plank Reloaded** (`run_onchange_before_19_remove-plank-reloaded.sh.tmpl`):
   - Si `plank-reloaded` está instalado, detiene el proceso `plank` si está corriendo y ejecuta
     `apt-get purge -y plank-reloaded`.
   - Elimina `/etc/apt/sources.list.d/zquestz.list` y
     `/usr/share/keyrings/zquestz-archive-keyring.gpg` si existen, y solo entonces refresca
     `apt-get update`.
   - Borra `~/.config/autostart/plank.desktop` y `~/.config/autostart/plank-reloaded.desktop` si
     existen.
   - En máquinas nuevas donde Plank nunca estuvo instalado, sale sin invocar `sudo`.
2. **Descarga e instalación de Mint-Dock** (`run_after_80_install-cinnamon-mint-dock.sh.tmpl`):
   - Si falta `metadata.json` o el sello `.mint-dock@hilyxx.version` no coincide con `1.0.1`,
     descarga el ZIP oficial de Cinnamon Spices (`https://cinnamon-spices.linuxmint.com/files/extensions/mint-dock@hilyxx.zip`),
     lo extrae en un directorio temporal y copia `mint-dock@hilyxx/` a
     `~/.local/share/cinnamon/extensions/`.
   - Compila las traducciones `.po` a `.mo` con `msgfmt` si está disponible (best-effort).
3. **Preferencias de Mint-Dock**:
   - Inicializa `~/.config/cinnamon/spices/mint-dock@hilyxx/mint-dock@hilyxx.json` a partir de
     `settings-schema.json` (con su `__md5__`) si aún no existe, y fija las preferencias personales:
     - `dock-position`: `"bottom"` (en lugar del valor por defecto `"left"`).
     - `click-animation-type`: `"bounce"` (en lugar de `"none"`).
   - Solo escribe el archivo si faltaba o si alguno de esos dos valores difería, preservando
     `pinned-apps` y cualquier otro ajuste hecho desde la interfaz gráfica.
4. **Activación, inicio automático y ajuste de Cinnamon**:
   - Añade `mint-dock@hilyxx` a `org.cinnamon enabled-extensions` sin duplicarla ni perder otras
     extensiones activas (como `transparent-panels@germanfr`). Al ser una extensión nativa de
     Cinnamon, estar en `enabled-extensions` hace que se cargue inmediatamente y **arranque
     automáticamente al iniciar sesión** tanto en Wayland como en X11 (no necesita archivo
     `.desktop` en `~/.config/autostart/`).
   - Cambia los paneles de Cinnamon con ubicación `bottom` a `top` en `org.cinnamon panels-enabled`.
   - Quita `grouped-window-list@cinnamon.org` de `org.cinnamon enabled-applets` conservando el resto
     de applets (menú, bandeja, indicadores).
   - Añade `<Primary><Alt>w` (`Ctrl+Alt+W`) a `org.cinnamon.desktop.keybindings.wm close` sin
     reemplazar los atajos existentes (incluido `Alt+F4`).
   - Si no hay bus DBus de sesión (por ejemplo, `chezmoi apply` por SSH), avisa y sale con código
     `0`.

Un segundo `chezmoi apply` no vuelve a descargar mientras el sello coincida con `VERSION`. Para
actualizar, cambia `VERSION` en el script y ejecuta `chezmoi apply`.

## Verificación

```bash
# Extensión instalada
ls ~/.local/share/cinnamon/extensions/mint-dock@hilyxx/metadata.json

# Activa en Cinnamon (se inicia automáticamente en cada sesión)
gsettings get org.cinnamon enabled-extensions
# Debe incluir 'mint-dock@hilyxx'

# Ajustes de paneles, applets y atajo de cierre
gsettings get org.cinnamon panels-enabled
gsettings get org.cinnamon enabled-applets
gsettings get org.cinnamon.desktop.keybindings.wm close

# Preferencias de Mint-Dock
python3 -c 'import json, os; d=json.load(open(os.path.expanduser("~/.config/cinnamon/spices/mint-dock@hilyxx/mint-dock@hilyxx.json"))); print(d["dock-position"]["value"], d["click-animation-type"]["value"])'
# bottom bounce

# Traducción al español (si msgfmt estaba disponible)
ls ~/.local/share/locale/es/LC_MESSAGES/mint-dock@hilyxx.mo

# Confirmar retirada de Plank Reloaded
dpkg-query -W plank-reloaded 2>/dev/null || echo "plank-reloaded eliminado"
ls -la /etc/apt/sources.list.d/zquestz.list 2>/dev/null || echo "PPA zquestz eliminado"
```

Resultado esperado: `enabled-extensions` incluye `'mint-dock@hilyxx'`, `panels-enabled` no tiene
paneles `bottom`, `enabled-applets` no incluye `grouped-window-list@cinnamon.org`, `close` incluye
`<Primary><Alt>w`, y Mint-Dock aparece automáticamente en el escritorio al iniciar sesión (tanto en
Wayland como en X11).

## Configuración

- Abre la configuración desde *Menú → Preferencias → Extensiones → Mint-Dock* (engranaje) o con:

  ```bash
  xlet-settings extension mint-dock@hilyxx
  ```

- Opciones principales disponibles en `settings-schema.json`:
  - Pantalla: monitor principal o selector de monitor (`use-primary-monitor`, `monitor-index`).
  - Apariencia: posición (`dock-position`), alineación (`dock-alignment`), ancho completo, color y
    opacidad de fondo, radio de borde y tamaño de iconos.
  - Animaciones y comportamiento: animaciones, tooltips, separadores, papelera, ocultar apps no
    fijadas (`hide-unpinned`), ocultado automático o inteligente (`Intellihide`) y acción de rueda.
- Las preferencias del dock se guardan en
  `~/.config/cinnamon/spices/mint-dock@hilyxx/mint-dock@hilyxx.json`. El script fija únicamente
  `dock-position = "bottom"` y `click-animation-type = "bounce"`; las aplicaciones fijadas
  (`pinned-apps`) y el resto de ajustes quedan libres para editarse desde la interfaz gráfica.

## Desactivar o eliminar

1. Elimina del origen:
   - `home/.chezmoiscripts/linux/run_after_80_install-cinnamon-mint-dock.sh.tmpl`
   - `home/.chezmoiscripts/linux/run_onchange_before_19_remove-plank-reloaded.sh.tmpl` (si ya no
     necesitas limpieza en máquinas antiguas)
2. Desactiva la extensión en *Preferencias → Extensiones* (o quítala de `org.cinnamon
   enabled-extensions`) y borra sus archivos:

   ```bash
   rm -rf ~/.local/share/cinnamon/extensions/mint-dock@hilyxx
   rm -f ~/.local/share/cinnamon/extensions/.mint-dock@hilyxx.version
   find ~/.local/share/locale -name 'mint-dock@hilyxx.mo' -delete
   ```

3. Si quieres volver al diseño clásico de Cinnamon, mueve el panel de vuelta a `bottom`, vuelve a
   añadir el applet *Lista de ventanas agrupadas* y quita `<Primary><Alt>w` si no lo necesitas.

## Problemas conocidos

| Síntoma | Causa | Solución |
| --- | --- | --- |
| El dock no aparece tras aplicar por SSH | Sin bus DBus en la sesión SSH, `gsettings` omite los cambios | Ejecuta `chezmoi apply` desde la sesión gráfica |
| Sigue cargada la versión anterior tras actualizar | Cinnamon no recarga en caliente el JS de una extensión ya cargada | Cierra sesión y vuelve a entrar, o reinicia Cinnamon (`Ctrl+Alt+Esc` en X11) |
| La extensión aparece como incompatible | Versión de Cinnamon fuera de `5.8`–`6.8` | Revisa `cinnamon --version` y actualiza Mint-Dock o su lista en `metadata.json` |
| No aparece la opción en Extensiones | Cinnamon no está instalado o `is_headless` está en `true` | Comprueba `chezmoi data` y aplica en una sesión de escritorio con Cinnamon |

## Notas de diseño

- **Canal Cinnamon Spices frente a la rama de desarrollo en GitHub**: el ZIP oficial de Cinnamon
  Spices contiene exactamente la misma versión `1.0.1` publicada desde la rama `mint-dock` del autor
  (`Hilyxx/cinnamon-spices-extensions`), ya empaquetada con `mint-dock@hilyxx/` en la raíz y con las
  traducciones comunitarias (incluido español `po/es.po`), siguiendo el mismo patrón que
  [Transparent panels](cinnamon-transparent-panels.md).
- **Inicio automático nativo**: al ser una extensión de Cinnamon y no un binario externo como Plank,
  registrar `mint-dock@hilyxx` en `org.cinnamon enabled-extensions` es el mecanismo oficial y único
  necesario para que Cinnamon la arranque en cada inicio de sesión (X11 y Wayland).
- **Sin restricción a Ubuntu Noble**: a diferencia del antiguo PPA de Plank Reloaded, Mint-Dock solo
  depende de Cinnamon, así que el gate únicamente comprueba Linux, escritorio y `command -v cinnamon`.
- **Parcheo selectivo del JSON de preferencias en lugar de dotfile completo**:
  `~/.config/cinnamon/spices/mint-dock@hilyxx/mint-dock@hilyxx.json` incrusta el esquema completo,
  su `__md5__` y `pinned-apps`. Gestionar solo las claves deseadas (`dock-position` y
  `click-animation-type`) desde el script evita deriva en `chezmoi diff` cuando fijas o reordenas
  aplicaciones o cuando Mint-Dock actualiza su esquema.
- **Migración limpia desde Plank Reloaded**: `run_onchange_before_19_remove-plank-reloaded.sh.tmpl`
  purga `plank-reloaded` y retira el PPA `zquestz` si existen, pero no pide `sudo` en equipos nuevos.

## Referencias

- [Rama del proyecto en GitHub (Hilyxx)](https://github.com/Hilyxx/cinnamon-spices-extensions/tree/mint-dock/mint-dock%40hilyxx)
- [Ficha en Cinnamon Spices](https://cinnamon-spices.linuxmint.com/extensions/view/Mint-Dock)
- [Extensiones de Cinnamon: documentación](https://projects.linuxmint.com/reference/git/cinnamon-tutorials/extension-system.html)
