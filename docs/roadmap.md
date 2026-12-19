---
layout: default
title: Roadmap
nav_order: 8
---

# Roadmap

Pendientes ordenados por impacto. Cada uno incluye la motivación y una pista de implementación para
que se pueda retomar sin contexto.

## Instalación de aplicaciones

- [x] **NormCap**
  - Implementación: instalación por usuario desde Flathub en Linux Ubuntu-like con escritorio.
  - Verificación: `flatpak info --user com.github.dynobo.normcap`.

- [x] **Tela Circle**
  - Implementación: script `run_after_40` que descarga el tag `2026-07-07`, ejecuta el instalador
    oficial y fija `Tela-circle` con `gsettings`, solo en Linux con escritorio.
  - Verificación: `gsettings get org.cinnamon.desktop.interface icon-theme` devuelve `'Tela-circle'`.

- [x] **Agata GTK**
  - Implementación: script `run_after_50` que descarga el tag `v1.1.3`, instala Nord Dark/Light con
    `install.sh --dest` y fija `Agata-Nord-Dark` con `gsettings`, solo en Linux con escritorio.
  - Verificación: `gsettings get org.cinnamon.desktop.interface gtk-theme` devuelve
    `'Agata-Nord-Dark'`.

- [x] **Claude Cursors**
  - Implementación: external `archive` con `gitHubLatestReleaseAssetURL` que extrae
    `claude-cursors.tar.xz` en `~/.icons/claude-cursors`, más `run_after_60` para fijar el cursor con
    `gsettings`, solo en Linux con escritorio.
  - Verificación: `gsettings get org.cinnamon.desktop.interface cursor-theme` devuelve
    `'claude-cursors'`.

- [x] **Transparent panels (Cinnamon)**
  - Implementación: script `run_after_70` que descarga el ZIP de Cinnamon Spices, lo copia en
    `~/.local/share/cinnamon/extensions/`, compila traducciones con `msgfmt` y activa la UUID con
    `gsettings`, solo en Linux con Cinnamon y escritorio.
  - Verificación: `gsettings get org.cinnamon enabled-extensions` incluye
    `'transparent-panels@germanfr'` y `runningExtensions` la lista como cargada.

- [x] **QEMU/KVM + libvirt**
  - Implementación: script `run_onchange_before_14` que instala `qemu-system-x86`, libvirt,
    `virtinst`, OVMF, `swtpm` y `qemu-utils`; añade `virt-manager` solo con escritorio, agrega el
    usuario a `kvm`/`libvirt` y deja `libvirtd` y la red `default` listos.
  - Verificación: `virsh -c qemu:///system list --all` responde y
    `virsh net-list --all` muestra `default` activa con autostart.

- [x] **Plank Reloaded** *(reemplazado posteriormente por Mint-Dock por soporte Wayland)*
  - Implementación: PPA oficial para Ubuntu Noble/Mint 22.x con Cinnamon y escritorio; mueve los
    paneles inferiores arriba, quita el applet de lista de ventanas y agrega Ctrl+Alt+W a cerrar
    ventanas.
  - Verificación: `enabled-applets` no incluye `grouped-window-list@cinnamon.org`,
    `panels-enabled` no contiene paneles `bottom` y la lista
    `org.cinnamon.desktop.keybindings.wm close` incluye `<Primary><Alt>w`.

- [ ] **Brave Browser**
  - Motivación: navegador principal en una máquina nueva.
  - Implementación: repositorio APT oficial con clave firmada, o snap. Añadir al script de paquetes
    solo en `not is_headless`.
  - Verificación: `brave-browser --version`.

- [ ] **OpenCode**
  - Motivación: `~/.zshrc` ya añade `~/.opencode/bin` al `PATH`, pero el binario no se instala.
  - Implementación: script `run_after_*` con el instalador oficial, idempotente (`command -v`).
  - Verificación: `opencode --version`.

- [x] **Visual Studio Code**
  - Implementación: script `run_onchange_before_20` que configura el repo APT oficial de Microsoft
    con clave dedicada y asegura el paquete `code`, solo en escritorios Ubuntu-like.
  - Verificación: `code --version`.

- [x] **Ulauncher (reemplazo de Albert)**
  - Implementación: `run_onchange_before_15_install_ulauncher.sh.tmpl` limpia Albert y su repo OBS
    e instala `ulauncher` `5.16.3` desde el `.deb` oficial de GitHub Releases junto con `wmctrl`;
    `run_after_85_configure-ulauncher.sh.tmpl` habilita el autostart XDG, desactiva el atajo
    interno en `settings.json` y registra `Alt+Space` → `ulauncher-toggle` en Cinnamon y GNOME
    (solo escritorio Linux basado en `apt`).
  - Verificación: `command -v ulauncher ulauncher-toggle wmctrl` y pulsar `Alt+Space`.

- [x] **Mint-Dock (reemplazo de Plank Reloaded)**
  - Implementación: `run_onchange_before_19_remove-plank-reloaded.sh.tmpl` limpia `plank-reloaded`
    y el PPA `zquestz` si estaban presentes; `run_after_80_install-cinnamon-mint-dock.sh.tmpl`
    instala `mint-dock@hilyxx` (`1.0.1`) desde Cinnamon Spices, compila traducciones con `msgfmt`,
    activa la extensión en `org.cinnamon enabled-extensions` (inicio automático con Cinnamon en
    Wayland y X11), mueve paneles inferiores arriba, quita `grouped-window-list@cinnamon.org` y
    mantiene `Ctrl+Alt+W` para cerrar ventanas.
  - Verificación: `gsettings get org.cinnamon enabled-extensions` incluye `'mint-dock@hilyxx'` y
    `dpkg-query -W plank-reloaded` ya no encuentra el paquete.

## Operación

- [ ] **Desbloqueo automático de rbw**
  - Motivación: `rbw unlock` se pierde en cada reinicio; el primer push falla.
  - Implementación: unidad de usuario `rbw-agent.service` con `systemd`, o `pam_exec` bien acotado.
  - Cuidado: no guardar la contraseña maestra en texto plano.

- [ ] **Backup y recuperación de secretos**
  - Motivación: la clave SSH y el vault son un punto único de fallo.
  - Implementación: documentar exportación del vault y recuperación de la clave SSH.

- [ ] **Docker rootless**
  - Motivación: el grupo `docker` equivale a root; rootless reduce el impacto de un contenedor
    comprometido.
  - Implementación: script `run_after_*` con `dockerd-rootless-setuptool.sh install` para el usuario,
    documentar límites (puertos < 1024, cgroups) y cómo convivir con el modo actual.
  - Alternativa mientras tanto: publicar puertos en `127.0.0.1` y no montar el socket en contenedores
    que no lo necesiten.

## Plataformas

- [ ] **Soporte macOS completo**
  - Motivación: hoy solo se aplican archivos y fuentes.
  - Implementación: bootstrap con Homebrew, `chsh` equivalente y paquetes (`eza`, `bat`, `fzf`, …).

- [ ] **Detección de teclado Apple más fina**
  - Motivación: `fnmode=2` se aplica a cualquier Linux no headless.
  - Implementación: condicionar el script a la presencia de `hid_apple`/`mac_hid` o a un USB vendor
    ID, y documentar cómo desactivarlo.

## Calidad

- [ ] **CI de validación**
  - Motivación: detectar plantillas rotas antes de aplicar.
  - Implementación: GitHub Actions con `chezmoi init --apply` en un contenedor y `shellcheck` sobre
    los scripts renderizados.

- [ ] **Documentación publicada**
  - Motivación: la wiki ya está en `docs/`.
  - Implementación: activar GitHub Pages desde la carpeta `/docs` (o sincronizar la wiki).

- [ ] **Plantilla de feature aplicada por la skill**
  - Motivación: que `skills/agregar-feature` genere automáticamente la página en `docs/features/`.
  - Implementación: añadir un esqueleto copiable y referenciarlo desde la skill. (Ya existe la
    [plantilla](plantillas/nueva-feature.md); falta el copiado automático.)

## Cómo proponer algo

1. Describe el problema y el resultado esperado.
2. Indica en qué sección del repo encaja (paquete, external, script, archivo gestionado).
3. Añade la página en `docs/features/` cuando esté implementado.
4. Actualiza este roadmap al cerrar el ítem.
