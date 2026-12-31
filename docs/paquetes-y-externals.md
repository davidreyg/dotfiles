---
layout: default
title: Paquetes y externals
nav_order: 5
render_with_liquid: false
---

# Paquetes y externals

Dos mecanismos distintos:

- **Paquetes del sistema** → scripts con `apt` (solo familia Debian/Ubuntu).
- **Binarios y fuentes** → `.chezmoiexternal.toml.tmpl` (chezmoi los descarga y verifica).

## Scripts

### Paquetes base — `run_onchange_before_10_install-packages.sh.tmpl`

Corre solo en `is_apt_based` y solo cuando cambia su contenido renderizado.

Lista actual:

```text
bat  build-essential  curl  fd-find  fzf  git  git-lfs  libfuse2t64 (o libfuse2)
libnss3-tools  mkcert  openssh-server  ripgrep  shellcheck  units  zsh
```

Condicionales:

| Condición | Paquete extra |
| --- | --- |
| `is_ubuntu_like` | `btop` |
| `not is_headless` | `xclip` |
| `is_ubuntu_like` y `not is_headless` | `flatpak` |

El script renderiza un array y ejecuta:

```bash
PACKAGES=(
    "bat"
    # ...
)
sudo apt-get update
sudo apt-get install -y "${PACKAGES[@]}"
```

Si el usuario es `root`, `sudo` se omite. En distribuciones sin `apt`, el archivo renderiza vacío.

**Añadir un paquete:** edita la lista `$packages` en el template y haz `chezmoi apply`. El cambio de
texto altera el hash y vuelve a ejecutar el script.

**Forzar la reejecución sin cambiar la lista:**

```bash
chezmoi state delete-bucket --bucket=scriptState
chezmoi apply
```

### Docker — `run_onchange_before_12_install_docker.sh.tmpl`

Corre en Linux con `apt` y sin entornos efímeros. Añade el repositorio oficial de Docker y instala
`docker-ce`, `docker-ce-cli`, `containerd.io`, `docker-buildx-plugin` y `docker-compose-plugin`.
Después agrega el usuario al grupo `docker` y habilita el servicio cuando systemd es PID 1.

- Si `docker` y `docker compose` ya funcionan, sale sin tocar nada.
- Mint y derivadas usan `UBUNTU_CODENAME` (Mint 22.x → `noble`), no el codename de Mint.
- No instala `docker-compose` v1; Compose v2 se usa como `docker compose`.
- Se instala también en máquinas headless: Docker es útil en servidores.

Detalle completo en [Docker](features/docker.md).

### QEMU/KVM — `run_onchange_before_14_install_qemu_kvm.sh.tmpl`

Instala QEMU con aceleración KVM, libvirt, `virt-install`, firmware UEFI y TPM emulado en Linux
x86_64 basado en `apt`. En equipos con escritorio añade también `virt-manager`.

- Solo Linux `amd64` con `apt` y sin entornos efímeros.
- En headless instala la pila de virtualización, pero omite `virt-manager`.
- Añade el usuario a los grupos `kvm` y `libvirt`, habilita `libvirtd` y deja la red NAT `default`
  arrancada y en autostart.
- `qemu-kvm` es un paquete virtual en Ubuntu/Mint; el paquete real es `qemu-system-x86`.

Detalle completo en [QEMU/KVM](features/qemu-kvm.md).

### Ulauncher — `run_onchange_before_15_install_ulauncher.sh.tmpl`

Reemplaza a Albert e instala Ulauncher v5 estable (`5.16.3`) desde el `.deb` oficial de GitHub
Releases junto con `wmctrl`.

- Solo Linux basado en `apt`, no efímero y **no headless**.
- Si `albert` o su repositorio/clave OBS siguen presentes, los limpia automáticamente antes de
  instalar Ulauncher.
- Comprueba la versión instalada con `dpkg-query` y `dpkg --compare-versions`: si `ulauncher` ya
  está en `>= 5.16.3` y `wmctrl` está instalado, sale sin descargar nada.
- `run_after_85_configure-ulauncher.sh.tmpl` configura el inicio automático vía XDG en
  `~/.config/autostart/ulauncher.desktop` (deshabilitando `ulauncher.service` si estaba activo),
  desactiva `hotkey-show-app` en `settings.json`, libera `<Alt>space` de `activate-window-menu` y
  registra `Alt+Space` → `ulauncher-toggle` en Cinnamon y GNOME, tolerando sesiones sin DBus.
- La extensión **Bluetooth Manager** (`fahchouchsm/ulauncher-bluetooth-manager-extention`) se instala
  vía `.chezmoiexternal.toml.tmpl` (`type = "git-repo"`) con el mismo gate.

Detalle completo en [Ulauncher](features/ulauncher.md).

### Teclado Fn — `run_onchange_before_16_fix_apple_fnkeys.sh.tmpl`

Corre en Linux no headless. Escribe `options <módulo> fnmode=2` en `/etc/modprobe.d/` y regenera el
initramfs solo si la línea no existía. Aplica el valor en caliente si el módulo está cargado.

Detalle completo en [Teclado Apple](features/teclado-apple.md).

### Remmina — `run_onchange_before_17_install_remmina.sh.tmpl`

Instala Remmina desde Flathub con Flatpak en escritorios Ubuntu-like. Flatpak se añade al paquete
APT de escritorio y el script configura el remoto Flathub del usuario e instala la aplicación en
ese mismo ámbito.

- Solo Linux Ubuntu-like, no headless y no efímero.
- No instala Flatpak en servidores ni entornos efímeros.
- Si Flatpak no está disponible al ejecutar el script, falla con un mensaje explícito.

Detalle completo en [Remmina](features/remmina.md).

### NormCap — `run_onchange_before_18_install_normcap.sh.tmpl`

Instala NormCap desde Flathub con Flatpak en escritorios Ubuntu-like. Reutiliza el paquete Flatpak
del script base y configura el remoto Flathub del usuario.

- Solo Linux Ubuntu-like, no headless y no efímero.
- No instala Flatpak en servidores ni entornos efímeros.
- Si Flatpak no está disponible al ejecutar el script, falla con un mensaje explícito.

Detalle completo en [NormCap](features/normcap.md).

### Limpieza de Plank Reloaded — `run_onchange_before_19_remove-plank-reloaded.sh.tmpl`

Retira cualquier instalación previa de `plank-reloaded` (reemplazado por Mint-Dock por soporte
Wayland) junto con su PPA `/etc/apt/sources.list.d/zquestz.list`, su keyring
`/usr/share/keyrings/zquestz-archive-keyring.gpg` y posibles archivos `.desktop` de autostart.

- Solo Linux basado en `apt`, no efímero y no headless.
- En equipos donde `plank-reloaded` nunca estuvo instalado, sale sin invocar `sudo`.

Detalle completo en [Mint-Dock](features/cinnamon-mint-dock.md).

### Visual Studio Code — `run_onchange_before_20_install_vscode.sh.tmpl`

Configura el repositorio APT oficial de Microsoft con una clave dedicada en `Signed-By` e instala
`code`.

- Solo Linux Ubuntu-like con escritorio (no efímero ni headless).
- Gestiona `/usr/share/keyrings/microsoft.gpg` y `/etc/apt/sources.list.d/vscode.sources`.
- Reaplica `apt-get install -y code` para que el paquete quede asociado al repositorio oficial y
  reciba actualizaciones de APT, incluso si ya está instalado.

Detalle completo en [Visual Studio Code](features/vscode.md).

### Brave Browser — `run_onchange_before_21_install_brave.sh.tmpl`

Configura el repositorio APT oficial DEB822 de Brave con clave firmada en
`/usr/share/keyrings/brave-browser-archive-keyring.gpg` e instala `brave-browser`.

- Solo Linux basado en `apt` con escritorio (no efímero ni headless).

Detalle completo en [Brave Browser](features/brave.md).

### Stremio — `run_onchange_before_23_install_stremio.sh.tmpl`

Instala `com.stremio.Stremio` desde Flathub en ámbito de usuario.

- Solo Linux Ubuntu-like, no headless y no efímero.

Detalle completo en [Stremio](features/stremio.md).

### Steam — `run_onchange_before_25_install_steam.sh.tmpl`

Habilita la arquitectura multiarch `i386` (si falta) e instala `steam-installer` desde `multiverse`
mediante APT.

- Solo Linux Ubuntu-like `amd64`, no headless y no efímero (perfiles `personal` y `work`).
- Si `steam-installer` o `steam-launcher` ya están instalados, sale sin invocar `sudo`.

Detalle completo en [Steam](features/steam.md).

### RustDesk — `run_onchange_before_27_install_rustdesk.sh.tmpl`

Descarga e instala RustDesk (`1.5.5`) desde el paquete `.deb` oficial de GitHub Releases (`x86_64` o
`aarch64`), incluyendo su servicio de `systemd` para acceso desatendido.

- Solo Linux basado en `apt` (`amd64`/`arm64`), no headless y no efímero (perfiles `personal` y
  `work`).
- Comprueba la versión instalada con `dpkg-query` y `dpkg --compare-versions`: si `rustdesk` ya está
  en `>= 1.5.5`, sale sin descargar nada ni invocar `sudo`.

Detalle completo en [RustDesk](features/rustdesk.md).

### VPN Hospital de Huaycán — `run_onchange_before_22_install_vpn_huaycan.sh.tmpl` y `run_after_88_configure_vpn_huaycan.sh.tmpl`

Instala `strongswan`, `strongswan-swanctl` e `iptables`, habilita `strongswan-starter.service`,
despliega `/etc/strongswan.d/docker-snat.sh` y genera `/etc/swanctl/conf.d/forticlient_vpn.conf`
(`0600`) leyendo el ítem `VPN Hospital Huaycan` desde Bitwarden vía `rbw`.

- Solo Linux basado en `apt`, no efímero y perfil **`personal`** (se omite en `work`).
- Si `rbw` está bloqueado o el ítem aún no existe, avisa y sale con 0 sin romper `chezmoi apply`.

Detalle completo en [VPN Hospital de Huaycán](features/vpn-huaycan.md).

### Tema de iconos — `run_after_40_install-tela-circle.sh.tmpl`

Descarga el tag de Tela Circle en un directorio temporal, ejecuta el `install.sh` oficial con
`-d ~/.local/share/icons` y fija `Tela-circle` con `gsettings`. Un sello en
`~/.local/share/icons/.tela-circle.version` evita repetir la descarga en cada apply.

- Solo Linux con escritorio (no efímero y no headless).
- No usa external: el repositorio tiene ~28.000 archivos y gestionarlos con chezmoi haría lento
  `status`/`apply`.
- Si no hay red, el script falla y no escribe el sello; el siguiente apply lo reintenta.

Detalle completo en [Tela Circle](features/tela-circle.md).

### Tema GTK — `run_after_50_install-agata-theme.sh.tmpl`

Descarga el tag de Agata GTK en un directorio temporal, ejecuta el `install.sh` oficial con
`--dest ~/.local/share/themes` e instala Nord Dark y Nord Light. Después fija `Agata-Nord-Dark` en
los componentes GTK, de ventana y de escritorio de Cinnamon, y el tema GTK de GNOME con
`color-scheme=prefer-dark`. Un sello en `~/.local/share/themes/.agata.version` evita repetir la
descarga en cada apply.

- Solo Linux con escritorio (no efímero y no headless).
- No usa external: el tema tiene cientos de archivos CSS/SVG y gestionarlos con chezmoi haría lento
  `status`/`apply`.
- No activa la integración libadwaita (`--libadwaita`) porque crea un enlace en `~/.config/gtk-4.0`
  fuera de chezmoi; se documenta como paso manual.
- Si no hay red, el script falla y no escribe el sello; el siguiente apply lo reintenta.

Detalle completo en [Agata GTK](features/agata.md).

### Tema de cursores — `run_after_60_set-cursor-theme.sh.tmpl`

No descarga nada: el external ya extrae el tema en `~/.icons/claude-cursors`. El script solo fija
`cursor-theme=claude-cursors` en Cinnamon y GNOME con `gsettings`.

- Solo Linux con escritorio (no efímero y no headless).
- Si el tema no existe, avisa y sale con 0 para no romper el apply.
- No cambia `cursor-size`; el tema incluye tamaños de 12 a 72 px.

Detalle completo en [Claude Cursors](features/claude-cursors.md).

### Extensión de Cinnamon — `run_after_70_install-cinnamon-transparent-panels.sh.tmpl`

Descarga el ZIP oficial de **Transparent panels** desde Cinnamon Spices, lo copia en
`~/.local/share/cinnamon/extensions/`, compila las traducciones `.po` con `msgfmt` si está
disponible y añade `transparent-panels@germanfr` a `org.cinnamon enabled-extensions` con
`gsettings`. Un sello en `~/.local/share/cinnamon/extensions/.transparent-panels@germanfr.version`
evita repetir la descarga en cada apply.

- Solo Linux con Cinnamon y escritorio (no efímero y no headless). Si `cinnamon` no existe, el
  script renderiza vacío.
- Usa el ZIP de Cinnamon Spices y no el `master` de GitHub: el repositorio original no se actualiza
  desde 2019 y su `master` no incluye el soporte para Cinnamon 5.4+.
- Si no hay DBus (por ejemplo, `apply` por SSH), avisa y sale con 0.

Detalle completo en [Transparent panels](features/cinnamon-transparent-panels.md).

### Dock de Cinnamon (Mint-Dock) — `run_after_80_install-cinnamon-mint-dock.sh.tmpl`

Reemplaza a Plank Reloaded con la extensión nativa **Mint-Dock** (`mint-dock@hilyxx`), compatible
con Wayland y X11. Descarga el ZIP oficial de Cinnamon Spices (`1.0.1`), lo instala en
`~/.local/share/cinnamon/extensions/` con sello de versión, compila las traducciones `.po` con
`msgfmt` si está disponible y configura Cinnamon vía `gsettings`:

- Inicializa o actualiza `~/.config/cinnamon/spices/mint-dock@hilyxx/mint-dock@hilyxx.json` con las
  preferencias personales (`dock-position = "bottom"`, `click-animation-type = "bounce"`) sin pisar
  `pinned-apps` ni el resto de ajustes.
- Añade `mint-dock@hilyxx` a `org.cinnamon enabled-extensions` (así arranca automáticamente en cada
  inicio de sesión con Cinnamon).
- Mueve los paneles inferiores arriba, quita `grouped-window-list@cinnamon.org` preservando los
  demás applets y añade `Ctrl+Alt+W` a cerrar ventanas sin reemplazar atajos existentes.
- Solo Linux con Cinnamon y escritorio (no efímero y no headless); no requiere Ubuntu Noble ni APT.
- Si no hay DBus (por ejemplo, `apply` por SSH), avisa y sale con 0.

Detalle completo en [Mint-Dock](features/cinnamon-mint-dock.md).

### Starship — `run_after_20_install_starship.sh`

Se ejecuta en **cada** apply, pero es idempotente: solo descarga si falta `~/.local/bin/starship`.

```bash
if [ ! -f ~/.local/bin/starship ]; then
    curl -sS https://starship.rs/install.sh | sh -s -- -y -b ~/.local/bin
fi
```

### mise — `run_after_30_setup_mise.sh`

No instala mise (eso lo hace el external); genera el autocompletado `_mise`, ejecuta
`mise install --yes` cuando existe `~/.config/mise/config.toml` (instalando herramientas como `gh`,
`glab` y `zellij`) y genera los autocompletados `_gh`, `_glab` y `_zellij` en
`~/.local/share/zsh/site-functions/`.

Detalle en [mise](features/mise.md), [GitHub y GitLab CLI (gh / glab)](features/git-clis.md) y
[Zellij](features/zellij.md).

### Fuentes del sistema y terminal — `run_after_35_configure-fonts.sh.tmpl`

Refresca la caché de `fontconfig` si hace falta y configura `MesloLGS NF 10` como fuente
monoespaciada del sistema (`org.gnome.desktop.interface monospace-font-name`) y `MesloLGS NF 12` en
el perfil predeterminado de GNOME Terminal (`use-system-font = false`).

- Solo Linux con escritorio (no efímero y no headless).
- Si no hay DBus (por ejemplo, `apply` por SSH), avisa y sale con 0.

### Shell — `run_after_90_change-shell.sh.tmpl`

Cambia el shell de login a `/usr/bin/zsh` con `chsh`. Sale sin error cuando:

- `zsh` no está instalado.
- `/usr/bin/zsh` no está en `/etc/shells`.
- Ya es el shell actual.
- No hay TTY (en ese caso imprime el comando manual).

## Externals

`.chezmoiexternal.toml.tmpl` se renderiza con `[data]` y descarga en `$HOME`.

| Destino | Origen | Refresh | Gate |
| --- | --- | --- | --- |
| `~/.local/bin/age` | `FiloSottile/age` (última release) | release | `is_ubuntu_like` |
| `~/.local/bin/age-keygen` | `FiloSottile/age` | release | `is_ubuntu_like` |
| `~/.local/bin/rbw` | `doy/rbw` | release | `is_ubuntu_like` |
| `~/.local/bin/rbw-agent` | `doy/rbw` | release | `is_ubuntu_like` |
| `~/.local/share/zsh/site-functions/_rbw` | `doy/rbw` | release | `is_ubuntu_like` |
| `~/.local/bin/eza` | `eza-community/eza` | release | `is_ubuntu_like` |
| `~/.local/bin/mise` | `jdx/mise` | 168 h | `is_ubuntu_like` |
| `~/.local/share/zinit/zinit.git` | `zdharma-continuum/zinit` | 168 h | `is_ubuntu_like` |
| `~/.local/share/fonts/MesloLGS NF *.ttf` | `romkatv/powerlevel10k-media` | 168 h | no ephemeral y no headless |
| `~/.icons/claude-cursors` | `justinnguyen1073-creator/claude-cursors` (asset de la última release) | 168 h | Linux, no ephemeral y no headless |
| `~/.local/share/ulauncher/extensions/com.github.fahchouchsm.ulauncher-bluetooth-manager-extention` | `fahchouchsm/ulauncher-bluetooth-manager-extention` (`git-repo`) | 168 h | Linux, `is_apt_based`, no ephemeral y no headless |

Notas:

- Todos los externals se omiten si `ephemeral = true`.
- `eza` usa un asset **x86_64**. En ARM falla; por eso Debian/Raspbian quedan fuera del bloque de
  externals (comparten el gate `is_ubuntu_like`).
- `age` se descarga pero aún no se usa para cifrar secretos; está disponible para el futuro.
- Tela Circle no usa external: su script descarga el tag, ejecuta el instalador y borra la fuente, así
  chezmoi no gestiona miles de SVGs.
- Agata GTK sigue el mismo patrón que Tela Circle: script con sello, instalador oficial y borrado del
  directorio temporal; no aparece en esta tabla porque no usa external.
- Claude Cursors sí usa external porque su release publica un asset listo para extraer. Ocupa ~223 MB
  (53 archivos y 96 symlinks) y usa `exact = true` sobre `~/.icons/claude-cursors`, así que no toca
  otros temas de `~/.icons`.
- Hay entradas comentadas (`gh`, `golangci-lint`, `jj`, `uv`, oh-my-zsh) como referencia.

### Añadir un external

```toml
[".local/bin/mi-herramienta"]
    type = "archive-file"
    url = {{ gitHubLatestReleaseAssetURL "owner/repo" (printf "tool_*_%s_%s.tar.gz" .chezmoi.os .chezmoi.arch) | quote }}
    executable = true
    path = "tool"
    refreshPeriod = "168h"
```

Aplica y verifica:

```bash
chezmoi apply --dry-run --verbose
chezmoi apply
ls -l ~/.local/bin/mi-herramienta
```

### Forzar la actualización de un external

```bash
chezmoi apply --refresh-externals
```

## Orden recomendado para una feature que necesita un binario

1. Añade el external (descarga).
2. Añade un script `run_after_*` que lo configure (autocompletado, permisos, etc.).
3. Documenta en `docs/features/<nombre>.md`.
