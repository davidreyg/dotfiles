---
layout: default
title: Transparent panels
parent: Funcionalidades
nav_order: 13
render_with_liquid: false
---

# Transparent panels

## Qué hace

Instala y activa [Transparent panels](https://github.com/germanfr/cinnamon-transparent-panels), una
extensión de Cinnamon que vuelve transparentes los paneles cuando no hay ninguna ventana maximizada
y los devuelve a su color normal cuando alguna lo está. Se puede elegir el tipo de transparencia y a
qué paneles (arriba, abajo, izquierda, derecha) afecta.

## Estado

- Estable.
- Plataformas: Linux con Cinnamon y escritorio (probado en Linux Mint 22.3, Cinnamon 6.6.9).
- Desde: 2026-12-05.

## Archivos implicados

| Archivo | Rol |
| --- | --- |
| `home/.chezmoiscripts/linux/run_after_70_install-cinnamon-transparent-panels.sh.tmpl` | Descarga, instala, traduce y activa la extensión |
| `~/.local/share/cinnamon/extensions/transparent-panels@germanfr/` | Extensión instalada |
| `~/.local/share/cinnamon/extensions/.transparent-panels@germanfr.version` | Sello de versión para no reinstalar en cada apply |
| `~/.local/share/locale/<idioma>/LC_MESSAGES/transparent-panels@germanfr.mo` | Traducciones compiladas con `msgfmt` |

No usa `.chezmoiexternal.toml.tmpl`: el ZIP se descarga en un directorio temporal y solo se copia la
carpeta de la extensión.

## Variables y condiciones

| Variable / condición | Efecto |
| --- | --- |
| `ephemeral` | Si es `true`, el script renderiza vacío y no se instala nada. |
| `is_headless` | Si es `true`, el script renderiza vacío (no hay escritorio). |
| `.chezmoi.os` | Solo se aplica en Linux. |
| `command -v cinnamon` | Si Cinnamon no está instalado, el script renderiza vacío. |

No añade claves nuevas a `[data]`: usa las existentes y detecta Cinnamon en tiempo de render.

## Instalación

1. Si falta la extensión o el sello no coincide con la versión, descarga el ZIP oficial de Cinnamon
   Spices y lo copia en `~/.local/share/cinnamon/extensions/`:

   ```bash
   UUID="transparent-panels@germanfr"
   VERSION="4.0~20220727"
   URL="https://cinnamon-spices.linuxmint.com/files/extensions/${UUID}.zip"
   ```

   Se usa el ZIP de **Cinnamon Spices** y no el `master` de GitHub porque el repositorio original no
   recibe cambios desde 2019 y su `master` no incluye el arreglo para Cinnamon 5.4+. El ZIP de Spices
   es el canal oficial de distribución y sí lo incluye.

2. Compila las traducciones `.po` a `.mo` con `msgfmt` si está disponible. Es *best-effort*: sin
   `msgfmt` la extensión funciona en inglés.

3. Añade la UUID a `org.cinnamon enabled-extensions` con `gsettings`, sin duplicarla. Cinnamon
   detecta el cambio y carga la extensión en la sesión actual.

Un segundo `chezmoi apply` no vuelve a descargar mientras el sello coincida con `VERSION`. Para
actualizar, cambia `VERSION` en el script y aplica de nuevo.

## Verificación

```bash
# Extensión instalada
ls ~/.local/share/cinnamon/extensions/transparent-panels@germanfr/metadata.json

# Activa en Cinnamon
gsettings get org.cinnamon enabled-extensions
# ['transparent-panels@germanfr']

# Cargada en la sesión actual (requiere DBus de la sesión gráfica)
timeout 10 dbus-send --session --print-reply --dest=org.Cinnamon /org/Cinnamon \
  org.Cinnamon.Eval string:'imports.ui.extensionSystem.runningExtensions.join(",")'
# ... string ""transparent-panels@germanfr""

# Traducción al español (si msgfmt estaba disponible)
ls ~/.local/share/locale/es/LC_MESSAGES/transparent-panels@germanfr.mo
```

Resultado esperado: el panel se vuelve transparente al desmaximizar todas las ventanas y recupera su
color al maximizar una. Si se acaba de instalar, Cinnamon muestra una notificación la primera vez.

## Configuración

- Abre la configuración desde *Menú → Preferencias → Extensiones → Transparent panels* (engranaje) o
  con `xlet-settings extension transparent-panels@germanfr`.
- Opciones del `settings-schema.json`:
  - `transparency-type`: tipo de transparencia (por defecto, con sombra o semitransparente).
  - `theme-defined`: usar los estilos del tema actual en lugar de los internos.
  - `opacify`: ajustar también la opacidad del fondo del panel.
  - `panel-top`, `panel-right`, `panel-bottom`, `panel-left`: qué paneles se ven afectados.
- Los ajustes se guardan en la base de datos de Cinnamon (`~/.cinnamon/configs/`), no en este
  repositorio.

## Desactivar o eliminar

1. Borra `home/.chezmoiscripts/linux/run_after_70_install-cinnamon-transparent-panels.sh.tmpl`.
2. Quita la extensión de la lista de activas y limpia los archivos:

   ```bash
   gsettings set org.cinnamon enabled-extensions "[]"
   rm -rf ~/.local/share/cinnamon/extensions/transparent-panels@germanfr
   rm -f ~/.local/share/cinnamon/extensions/.transparent-panels@germanfr.version
   find ~/.local/share/locale -name 'transparent-panels@germanfr.mo' -delete
   chezmoi apply --dry-run --verbose
   ```

   Si tienes otras extensiones activas, edita el array de `enabled-extensions` en lugar de vaciarlo.

## Problemas conocidos

| Síntoma | Causa | Solución |
| --- | --- | --- |
| No aparece la opción en Extensiones | Cinnamon no está instalado o el apply se hizo en headless | Ejecuta `chezmoi apply` en la sesión gráfica. |
| `No se pudo activar ... (¿sesión sin DBus?)` | `chezmoi apply` por SSH sin bus de sesión | Aplícalo desde la sesión gráfica; el script no falla y lo intenta en el siguiente apply. |
| Sigue el código viejo tras actualizar | Cinnamon no recarga el código ya cargado | Cierra sesión y vuelve a entrar, o reinicia Cinnamon con `Ctrl+Alt+Esc`. |
| La transparencia no cambia al maximizar | Sesión Wayland o extensión no cargada | Cinnamon 6.6 usa X11 por defecto en Mint; en Wayland esta extensión no está soportada. |
| El panel no cambia con algunos temas | El tema define sus propios estilos de panel | Activa `theme-defined` o prueba otro tipo de transparencia. |

## Notas de diseño

- **Script y no external**: chezmoi puede extraer un ZIP, pero no puede activar la extensión en
  Cinnamon ni compilar traducciones. El script hace las tres cosas y usa un sello para ser
  idempotente.
- **Cinnamon Spices y no GitHub `master`**: el `master` del repositorio original está congelado en
  2019 y no soporta Cinnamon 5.4+; el ZIP de Spices contiene la versión mantenida por Linux Mint.
- **Gate por `cinnamon`**: la extensión no tiene sentido en un servidor sin Cinnamon. Se comprueba
  con `output` en la plantilla, así que en esas máquinas el script renderiza 0 bytes.
- **Traducciones best-effort**: `cinnamon-json-makepot -i` requiere `python3-polib`, que no está
  garantizado; `msgfmt` viene con `gettext` y compila los `.po` directamente. Si falla, se ignora.
- **`set -f`**: los scripts del repo usan `set -eufo pipefail`; `-f` desactiva los comodines, por eso
  el bucle de traducciones usa `find` en lugar de un glob.

## Referencias

- [Repositorio original](https://github.com/germanfr/cinnamon-transparent-panels)
- [Ficha en Cinnamon Spices](https://cinnamon-spices.linuxmint.com/extensions/view/81)
- [Extensiones de Cinnamon: documentación](https://projects.linuxmint.com/reference/git/cinnamon-tutorials/extension-system.html)
