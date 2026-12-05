---
layout: default
title: QEMU/KVM
parent: Funcionalidades
nav_order: 14
render_with_liquid: false
---

# QEMU/KVM + libvirt

## Qué hace

Instala la pila de virtualización nativa de Linux para crear y gestionar máquinas virtuales x86_64:
QEMU con aceleración KVM, el demonio y las herramientas de libvirt, utilidades de disco, firmware
UEFI, emulación de TPM y, en equipos con escritorio, Virtual Machine Manager (`virt-manager`).

## Estado

- Estable.
- Plataformas: Linux x86_64 basado en `apt` (paquetes y resolución verificados con `apt-get -s` en
  Linux Mint 22.3; la instalación real se ejecuta en el primer `chezmoi apply` con `sudo`).
- Desde: 2026-12-05.

## Archivos implicados

| Archivo | Rol |
| --- | --- |
| `home/.chezmoiscripts/linux/run_onchange_before_14_install_qemu_kvm.sh.tmpl` | Instala paquetes, añade grupos y configura libvirtd |
| `/dev/kvm` | Dispositivo de aceleración por hardware (lo crea el kernel) |
| `libvirtd.service` | Demonio de libvirt |
| `default` (red de libvirt) | Red NAT por defecto para las máquinas virtuales |

No usa `.chezmoiexternal.toml.tmpl`: los paquetes vienen del repositorio APT de la distro.

## Variables y condiciones

| Variable / condición | Efecto |
| --- | --- |
| `ephemeral` | Si es `true`, el script renderiza vacío y no se instala nada. |
| `is_apt_based` | Obligatorio: usa `apt-get`. |
| `.chezmoi.os` | Solo se aplica en Linux. |
| `.chezmoi.arch` | Solo se aplica en `amd64` (x86_64). |
| `is_headless` | Si es `true`, instala QEMU/libvirt pero **no** `virt-manager`. |

No añade claves nuevas a `[data]`.

## Instalación

1. Instala estos paquetes desde los repositorios de la distro:

   ```text
   qemu-system-x86  qemu-utils  libvirt-daemon-system  libvirt-clients
   bridge-utils     virtinst    ovmf                  swtpm
   virt-manager     # solo si hay escritorio
   ```

   - `qemu-kvm` es un paquete **virtual** en Ubuntu/Mint; el paquete real que lo proporciona es
     `qemu-system-x86`.
   - `qemu-utils` aporta `qemu-img`; `virtinst` aporta `virt-install`.
   - `ovmf` permite arrancar invitados con UEFI y `swtpm` emula un TPM 2.0.
   - `virt-manager` se omite en servidores headless para no arrastrar dependencias gráficas.

2. Añade el usuario invocador a los grupos `kvm` y `libvirt` si aún no pertenece a ellos. El cambio
   de grupo se aplica al cerrar y volver a iniciar sesión.

3. Habilita y arranca `libvirtd` cuando systemd es PID 1.

4. Deja la red NAT `default` definida, arrancada y en autostart. Si el paquete no la hubiera creado,
   el script la define desde `/usr/share/libvirt/networks/default.xml`.

Un segundo `chezmoi apply` no reinstala nada: `run_onchange_` solo se ejecuta cuando cambia el
contenido renderizado del script.

## Verificación

```bash
# Paquetes instalados
dpkg -l qemu-system-x86 qemu-utils libvirt-daemon-system virt-manager

# Aceleración por hardware
ls -l /dev/kvm

# Servicio de libvirt
systemctl is-enabled libvirtd
systemctl is-active libvirtd

# Grupos (hay que cerrar sesión después de añadirlos)
groups | tr ' ' '\n' | grep -E '^(kvm|libvirt)$'

# Conexión y red por defecto
virsh -c qemu:///system list --all
virsh -c qemu:///system net-list --all
```

Resultado esperado:

- `virsh list --all` responde sin errores (puede estar vacío si aún no hay VMs).
- `virsh net-list --all` muestra `default` con `active yes` y `autostart yes`.
- `virt-manager` abre y conecta con `qemu:///system`.

Si el usuario acaba de ser añadido a `libvirt`, `virsh` puede dar *Permission denied* hasta cerrar
sesión. Mientras tanto se puede usar `sudo virsh`.

## Configuración

- **Imágenes de disco:** por defecto en `/var/lib/libvirt/images` (propiedad de `libvirt-qemu`).
- **Red:** `default` es una NAT con `192.168.122.0/24`; se gestiona con
  `virsh net-edit default`.
- **Almacenamiento:** `virt-manager` crea pools en `/var/lib/libvirt/images`. Para otra ruta, crea un
  pool nuevo desde la interfaz.
- **UEFI/TPM:** al crear una VM, selecciona el firmware OVMF y añade un TPM 2.0 si el sistema
  invitado lo necesita (Windows 11, por ejemplo).
- **Virtualización anidada:** solo hace falta si el host es a su vez una VM. En ese caso, en el host
  físico hay que exponer `vmx`/`svm`; dentro del invitado se puede comprobar con
  `grep -Eoc '(vmx|svm)' /proc/cpuinfo` y, para KVM anidado, con
  `cat /sys/module/kvm_intel/parameters/nested` (o `kvm_amd`).
- **Usuario:** no se usa `sudo` para gestionar VMs si se pertenece a `libvirt`; `virt-manager` usa
  `qemu:///system` por defecto.

## Desactivar o eliminar

1. Borra `home/.chezmoiscripts/linux/run_onchange_before_14_install_qemu_kvm.sh.tmpl`.
2. Deshabilita el servicio y quita los grupos:

   ```bash
   sudo systemctl disable --now libvirtd
   sudo deluser "$USER" libvirt
   sudo deluser "$USER" kvm
   ```

3. Desinstala los paquetes (sin borrar las imágenes de tus VMs):

   ```bash
   sudo apt-get remove qemu-system-x86 qemu-utils libvirt-daemon-system \
     libvirt-clients bridge-utils virtinst ovmf swtpm virt-manager
   ```

   Las imágenes de `/var/lib/libvirt/images` y la configuración de `/etc/libvirt` se conservan. Si
   quieres borrarlas también, hazlo manualmente y con cuidado.

## Problemas conocidos

| Síntoma | Causa | Solución |
| --- | --- | --- |
| `No existe /dev/kvm` | VT-x/AMD-V desactivado en la BIOS/UEFI o host virtualizado sin anidamiento | Actívalo en la BIOS o expón la virtualización al invitado. |
| `Permission denied` al conectar a `qemu:///system` | El usuario no está en el grupo `libvirt` o no ha vuelto a iniciar sesión | `sudo usermod -aG libvirt "$USER"` y cerrar sesión. |
| `Failed to connect to the hypervisor` | `libvirtd` no está arrancado | `sudo systemctl enable --now libvirtd`. |
| La red `default` no está activa | El paquete no la arrancó o se detuvo | `sudo virsh net-start default` y `sudo virsh net-autostart default`. |
| `virt-manager` no aparece | Instalación headless o paquete omitido | Instálalo a mano con `sudo apt install virt-manager`. |
| Windows 11 no arranca | Falta TPM 2.0 o UEFI | Añade `swtpm`/TPM y selecciona OVMF en la configuración de la VM. |

## Notas de diseño

- **Script y no external**: son paquetes del sistema, requieren `root` y el repositorio APT; un
  external de chezmoi no puede instalarlos.
- **`qemu-system-x86` y no `qemu-kvm`**: en Ubuntu noble/Mint 22.3 `qemu-kvm` es un paquete virtual
  que resuelve a `qemu-system-x86`. Instalar el paquete real evita depender del alias.
- **Gate `amd64`**: la pila se documenta y se prueba para virtualización x86_64. En ARM no se
  instala; si se necesita, el paquete equivalente es `qemu-system-arm`.
- **Headless**: en un servidor se instala QEMU/libvirt (útil para `virsh` y `virt-install`), pero no
  `virt-manager`, que arrastra GTK y dependencias gráficas.
- **Grupos después de instalar**: el grupo `libvirt` lo crea `libvirt-daemon-system`; por eso el
  `usermod` va después del `apt-get install`.
- **Red `default` tolerante**: si `virsh` aún no responde porque el demonio está arrancando, el
  script reintenta unas veces y no falla si la red ya estaba activa.
- **Nested virtualization no automático**: activar `nested=1` en el host solo tiene sentido si el
  host es una VM; hacerlo siempre añade complejidad y no aporta nada en un equipo físico.

## Referencias

- [Install KVM with Virt-Manager on Linux Mint 22](https://computingforgeeks.com/install-kvm-with-virt-manager-on-linux-mint/)
- [Documentación de libvirt](https://libvirt.org/docs.html)
- [QEMU documentation](https://www.qemu.org/docs/master/)
- [Virtual Machine Manager](https://virt-manager.org/)
