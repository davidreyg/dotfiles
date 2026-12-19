---
layout: default
title: Ulauncher
parent: Funcionalidades
nav_order: 4
render_with_liquid: false
---

# Ulauncher

## Qué hace

Reemplaza por completo a Albert por [Ulauncher](https://ulauncher.io/) (rama estable v5,
actualmente `5.16.3`), un lanzador de aplicaciones con soporte para Wayland y X11. Instala el
paquete `.deb` oficial desde GitHub Releases junto con `wmctrl`, limpia automáticamente restos de
Albert si estaba instalado, configura el inicio automático al entrar en sesión, desactiva el atajo
interno de Ulauncher (`Ctrl+Space`), registra un único atajo global `Alt+Space` apuntando a
`ulauncher-toggle` en Cinnamon y GNOME e instala la extensión **Bluetooth Manager** como external
`git-repo` en `~/.local/share/ulauncher/extensions/`.

## Estado

- Estable.
- Plataformas: Linux con escritorio basado en `apt` (Ubuntu, Linux Mint, Debian y derivadas).
- Reemplaza la antigua feature de Albert (sin soporte en Wayland).

## Archivos implicados

| Archivo | Rol |
| --- | --- |
| `home/.chezmoiscripts/linux/run_onchange_before_15_install_ulauncher.sh.tmpl` | Limpia Albert/OBS e instala `ulauncher` (`.deb` oficial) y `wmctrl` |
| `home/.chezmoiscripts/linux/run_after_85_configure-ulauncher.sh.tmpl` | Configura autostart XDG, desactiva `hotkey-show-app` interno y registra `Alt+Space` → `ulauncher-toggle` en Cinnamon/GNOME |
| `home/.chezmoiexternal.toml.tmpl` | Clona la extensión Bluetooth Manager (`com.github.fahchouchsm.ulauncher-bluetooth-manager-extention`) como external `git-repo` |
| `docs/features/ulauncher.md` | Esta documentación |

## Variables y condiciones

```gotemplate
{{- if and (eq .chezmoi.os "linux") (not .ephemeral) (not .is_headless) .is_apt_based -}}
```

| Variable | Efecto |
| --- | --- |
| `ephemeral` | Si es `true`, ambos scripts renderizan vacíos. |
| `is_headless` | Si es `true`, ambos scripts renderizan vacíos (no se instala en servidores ni WSL). |
| `is_apt_based` | Requisito: solo Linux con `apt` (Ubuntu, Mint, Debian y derivadas). |

No añade variables nuevas a `[data]`, así que en máquinas existentes basta con `chezmoi apply`.

## Instalación

1. **Limpieza automática de Albert** (`run_onchange_before_15_install_ulauncher.sh.tmpl`):
   - Si el paquete `albert` está instalado, detiene el proceso si está corriendo y ejecuta
     `apt-get purge -y albert`.
   - Elimina el repositorio y clave OBS heredados (`/etc/apt/sources.list.d/home:manuelschneid3r.list`
     y `/etc/apt/trusted.gpg.d/home_manuelschneid3r.gpg`) y `~/.config/autostart/albert.desktop` si
     existen.
2. **Instalación de Ulauncher y `wmctrl`**:
   - Si `ulauncher` ya está instalado en una versión `>= 5.16.3` y `wmctrl` ya está presente, sale
     sin descargar nada (tras refrescar `apt-get update` solo si limpió Albert).
   - En caso contrario, descarga `ulauncher_5.16.3_all.deb` desde GitHub Releases en un directorio
     temporal legible por `_apt` (`0755`), actualiza el índice APT e instala el `.deb` y `wmctrl`
     con `apt-get install -y`.
3. **Configuración post-instalación** (`run_after_85_configure-ulauncher.sh.tmpl`):
   - **Inicio automático**: escribe `~/.config/autostart/ulauncher.desktop` (estándar XDG con
     `Exec=env GDK_BACKEND=x11 /usr/bin/ulauncher --autostart-method-xdg --hide-window` y
     `X-GNOME-Autostart-enabled=true`), el mismo formato que usan *Aplicaciones al inicio* de
     Linux Mint y las preferencias del propio Ulauncher. Si `ulauncher.service` estaba habilitado en
     systemd de usuario, lo deshabilita para evitar conflictos o arranques duplicados.
   - **Atajo interno de Ulauncher**: fija `"hotkey-show-app": ""` en
     `~/.config/ulauncher/settings.json` (preservando el resto de claves) para desactivar el
     capturador interno de X11 (`Ctrl+Space` por defecto) y evitar que dos atajos abran Ulauncher a
     la vez.
   - **Atajo global**: libera `<Alt>space` de `activate-window-menu` y registra un único atajo
     personalizado `Ulauncher` con comando `ulauncher-toggle` y combinación `Alt+Space`
     (`<Alt>space`) en Cinnamon (`org.cinnamon.desktop.keybindings`) y GNOME
     (`org.gnome.settings-daemon.plugins.media-keys`), eliminando duplicados de `ulauncher-toggle` y
     preservando el resto de atajos personalizados. En sesiones sin DBus (por ejemplo, `apply` por
     SSH) avisa y sale con código `0`.

Equivalente manual de instalación:

```bash
curl -fsSL -o /tmp/ulauncher_5.16.3_all.deb \
  https://github.com/Ulauncher/Ulauncher/releases/download/5.16.3/ulauncher_5.16.3_all.deb
sudo apt-get update
sudo apt-get install -y /tmp/ulauncher_5.16.3_all.deb wmctrl
```

## Verificación

```bash
command -v ulauncher ulauncher-toggle wmctrl
dpkg-query -W -f='${Status}\t${Version}\n' ulauncher
dpkg-query -W -f='${Status}\n' albert 2>/dev/null || echo "albert eliminado"
ls -la /etc/apt/sources.list.d/home:manuelschneid3r.list 2>/dev/null || echo "repo OBS eliminado"
```

Comprobar inicio automático y atajo:

```bash
cat ~/.config/autostart/ulauncher.desktop
gsettings get org.cinnamon.desktop.keybindings custom-list 2>/dev/null || true
gsettings get org.gnome.settings-daemon.plugins.media-keys custom-keybindings 2>/dev/null || true
```

Al pulsar `Alt+Space` en el escritorio (tanto en Wayland como en X11) debe abrirse y cerrarse
Ulauncher, mientras `Ctrl+Space` queda libre para otras aplicaciones.

Comprobar la extensión Bluetooth Manager:

```bash
ls -la ~/.local/share/ulauncher/extensions/com.github.fahchouchsm.ulauncher-bluetooth-manager-extention
command -v bluetoothctl
```

Reinicia Ulauncher si estaba abierto y escribe `bl` para listar y conectar/desconectar dispositivos
Bluetooth emparejados.

## Extensiones

### Bluetooth Manager

Gestionada vía `home/.chezmoiexternal.toml.tmpl` (`type = "git-repo"`, `refreshPeriod = "168h"`)
con el mismo gate que Ulauncher (`linux`, `not .ephemeral`, `not .is_headless`, `.is_apt_based`),
clonada en `~/.local/share/ulauncher/extensions/com.github.fahchouchsm.ulauncher-bluetooth-manager-extention`.

- **Requisito**: `bluetoothctl` (paquete `bluez`, preinstalado en escritorios Ubuntu/Linux Mint). No
  requiere dependencias Python adicionales.
- **Keywords por defecto**:

  | Keyword | Acción |
  | --- | --- |
  | `bl` | Listar dispositivos emparejados y conectar o desconectar uno. |
  | `bf` | Listar dispositivos emparejados y olvidar uno. |
  | `bs` | Escanear dispositivos cercanos y emparejar uno. |

- **Actualizar**: automáticamente cada 7 días al ejecutar `chezmoi apply`, o al momento con
  `chezmoi apply --refresh-externals`.
- **Personalizar keywords**: desde las preferencias de Ulauncher (*Extensions → Bluetooth Manager*);
  chezmoi no sobreescribe las preferencias de extensión en `~/.config/ulauncher/ext_preferences/`.

## Configuración

- **Atajo global del escritorio**: `Alt+Space` (`<Alt>space`) ejecutando `ulauncher-toggle`.
  Este enfoque delega la captura global al compositor/gestor de ventanas, por lo que funciona igual
  en Wayland (donde las aplicaciones no pueden capturar atajos globales directamente) y en X11.
- **Preferencias internas de Ulauncher**: viven en `~/.config/ulauncher/settings.json`. El script
  solo fija `"hotkey-show-app": ""` y respeta intactos el resto de ajustes, temas y extensiones.
- **Actualizar versión**: cambia `VERSION="5.16.3"` en
  `run_onchange_before_15_install_ulauncher.sh.tmpl` y ejecuta `chezmoi apply`.

## Desactivar o eliminar

1. Elimina del origen:
   - `home/.chezmoiscripts/linux/run_onchange_before_15_install_ulauncher.sh.tmpl`
   - `home/.chezmoiscripts/linux/run_after_85_configure-ulauncher.sh.tmpl`
   - El bloque de la extensión Bluetooth Manager en `home/.chezmoiexternal.toml.tmpl` (si solo quieres
     quitar la extensión, basta con eliminar ese bloque y borrar
     `~/.local/share/ulauncher/extensions/com.github.fahchouchsm.ulauncher-bluetooth-manager-extention`).
2. Desinstala el paquete y limpia el inicio automático:

   ```bash
   systemctl --user disable --now ulauncher.service 2>/dev/null || true
   rm -f ~/.config/autostart/ulauncher.desktop
   sudo apt-get purge -y ulauncher
   ```

3. Elimina el atajo personalizado `Ulauncher` desde la configuración de teclado de Cinnamon/GNOME.

## Problemas conocidos

| Síntoma | Causa | Solución |
| --- | --- | --- |
| `Ctrl+Space` sigue abriendo Ulauncher tras el primer `apply` | Ulauncher ya estaba corriendo en memoria con el `settings.json` anterior | Reinicia Ulauncher (o cierra y vuelve a abrir sesión) para que recargue `"hotkey-show-app": ""` |
| `Alt+Space` no abre Ulauncher tras aplicar por SSH | Sin bus DBus en la sesión SSH, `gsettings` omite el cambio | Ejecuta `chezmoi apply` dentro de la sesión gráfica |
| Falla la descarga del `.deb` | Sin conexión o versión retirada de GitHub | Revisa conectividad y actualiza `VERSION` en el script |
| Se instaló en un servidor | `is_headless` mal detectado | `CHEZMOI_HEADLESS=1 chezmoi init` y desinstala `ulauncher` |

## Notas de diseño

- **`.deb` oficial de GitHub Releases en lugar del PPA**: el `.deb` funciona en cualquier distro
  `is_apt_based` (Ubuntu, Linux Mint, Debian) sin depender de si el PPA `agornostal/ulauncher`
  publica un codename concreto ni de avisos de firma OpenPGP de su clave histórica en versiones
  recientes de `apt`. `apt-get install -y` sobre el `.deb` local resuelve todas las dependencias
  GTK/Python desde los repositorios oficiales.
- **Rama estable v5 (`5.16.3`) frente a v6 beta**: v5 mantiene compatibilidad con todo el
  ecosistema de extensiones e incluye mejoras de Wayland (posicionamiento multimonitor y manejo de
  sesiones Wayland); v6 sigue en beta y cambia la API de extensiones.
- **Versión fijada en el script**: igual que Tela Circle y Agata GTK, evita llamadas a la API de
  GitHub durante el renderizado y garantiza actualizaciones controladas al cambiar `VERSION`.
- **XDG autostart (`~/.config/autostart/ulauncher.desktop`) en lugar de `ulauncher.service`**:
  la unidad `ulauncher.service` que trae el `.deb` depende de `graphical-session.target`, que
  Cinnamon en Linux Mint no activa al iniciar sesión. Usar `~/.config/autostart/ulauncher.desktop`
  con `X-GNOME-Autostart-enabled=true` y `Exec=env GDK_BACKEND=x11 /usr/bin/ulauncher
  --autostart-method-xdg --hide-window` funciona en Cinnamon, GNOME y otros escritorios, aparece en
  *Aplicaciones al inicio* y mantiene sincronizado el interruptor *Launch at Login* de Ulauncher.
- **`customN` + `__dummy__` en Cinnamon**: `KeybindingTable.py` de Cinnamon espera identificadores
  `custom0`, `custom1`, … (parsea el sufijo numérico con `int()`) y recarga los atajos al detectar
  cambios en `custom-list`, por lo que el script sigue exactamente ese contrato para no romper el
  panel de configuración de teclado.

## Referencias

- [Sitio oficial de Ulauncher](https://ulauncher.io/)
- [Releases oficiales en GitHub](https://github.com/Ulauncher/Ulauncher/releases)
- [Bluetooth Manager para Ulauncher](https://github.com/fahchouchsm/ulauncher-bluetooth-manager-extention)
