---
layout: default
title: RustDesk
parent: Funcionalidades
nav_order: 27
---

# RustDesk

## Qué hace

Instala [RustDesk](https://rustdesk.com/), un cliente y servidor de escritorio remoto de código
abierto, desde el paquete `.deb` oficial publicado en
[GitHub Releases](https://github.com/rustdesk/rustdesk/releases). A diferencia de Flatpak, el
paquete `.deb` nativo registra e inicia el servicio de `systemd` (`rustdesk.service`) para
permitir acceso desatendido y reconexión tras reiniciar.

## Estado

- Estable.
- Plataformas: Linux basado en `apt` (`amd64` / `arm64`) con escritorio (`personal` y `work`).
- Desde: 2026-12-30.

## Archivos implicados

| Archivo | Rol |
| --- | --- |
| `home/.chezmoiscripts/linux/run_onchange_before_27_install_rustdesk.sh.tmpl` | Descarga e instala el `.deb` oficial de RustDesk (`1.5.5`) para `x86_64` o `aarch64`. |

## Variables y condiciones

No añade claves a `[data]`. El script renderiza vacío (0 bytes) si no se cumple todo lo siguiente:

| Condición | Efecto |
| --- | --- |
| `eq .chezmoi.os "linux"` | Solo Linux. |
| `not .ephemeral` | Omitido en contenedores, CI y usuarios efímeros. |
| `not .is_headless` | Solo máquinas con escritorio. |
| `.is_apt_based` | Solo distribuciones de la familia Debian/Ubuntu/Mint. |
| `amd64` o `arm64` | Mapeado a `x86_64` o `aarch64` según los `.deb` publicados por RustDesk. |

## Instalación

Al ejecutar `chezmoi apply`:

1. Comprueba con `dpkg-query` y `dpkg --compare-versions` si `rustdesk` ya está instalado en una
   versión `>= 1.5.5`. Si es así, sale sin descargar ni invocar `sudo`.
2. Descarga `rustdesk-1.5.5-<arch>.deb` desde GitHub Releases en un directorio temporal con
   permisos `0755` (y `0644` para el `.deb`, evitando avisos de `_apt`).
3. Ejecuta `apt-get update` y `DEBIAN_FRONTEND=noninteractive apt-get install -y "$deb_path"` para
   instalar el paquete y resolver sus dependencias.

Equivalente manual (ejemplo en `amd64`):

```bash
curl -fsSL https://github.com/rustdesk/rustdesk/releases/download/1.5.5/rustdesk-1.5.5-x86_64.deb -o /tmp/rustdesk.deb
sudo apt-get update
sudo apt-get install -y /tmp/rustdesk.deb
rm -f /tmp/rustdesk.deb
```

## Verificación

```bash
command -v rustdesk
dpkg-query -W -f='${Status} ${Version}\n' rustdesk
systemctl status rustdesk --no-pager
```

Debe mostrar `install ok installed 1.5.5` (o superior) y el servicio `rustdesk` disponible.

## Configuración

- La configuración de usuario y los IDs se gestionan desde la interfaz de RustDesk (sin secretos en
  el repositorio).
- Para actualizar a una nueva versión, sube la variable `VERSION` en
  `home/.chezmoiscripts/linux/run_onchange_before_27_install_rustdesk.sh.tmpl` y ejecuta
  `chezmoi apply`.

## Desactivar o eliminar

1. Borra `home/.chezmoiscripts/linux/run_onchange_before_27_install_rustdesk.sh.tmpl`.
2. Desinstala el paquete del sistema:

   ```bash
   sudo apt-get purge -y rustdesk
   sudo apt-get autoremove -y
   ```

## Problemas conocidos

| Síntoma | Causa | Solución |
| --- | --- | --- |
| El script indica que falta `curl` | `curl` no está disponible antes de ejecutar el script | Ejecuta `chezmoi apply` para que `run_onchange_before_10` instale los paquetes base. |
| Acceso desatendido limitado en pantalla de inicio bajo Wayland | El `.deb` estándar usa PipeWire/`xdg-desktop-portal` en sesión activa | Revisa si tu entorno requiere sesión X11 o una build DRM específica de RustDesk. |

## Notas de diseño

- Se eligió el `.deb` oficial en lugar de Flatpak (`com.rustdesk.RustDesk`) porque el paquete
  nativo registra el servicio `systemd` de sistema y evita las restricciones del sandbox para
  acceso desatendido.
- La versión está fijada (`VERSION="1.5.5"`) siguiendo el mismo patrón que
  [Ulauncher](ulauncher.md), garantizando instalaciones reproducibles e idempotencia con
  `dpkg --compare-versions`.

## Referencias

- [RustDesk — Releases en GitHub](https://github.com/rustdesk/rustdesk/releases)
- [Documentación oficial de RustDesk](https://rustdesk.com/docs/)
