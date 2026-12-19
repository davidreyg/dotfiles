---
layout: default
title: Bridge LAN (KVM)
parent: Funcionalidades
nav_order: 18
render_with_liquid: false
---

# Bridge LAN para KVM (`setup-lan-bridge`)

## Qué hace

Instala el comando configurable `~/.local/bin/setup-lan-bridge` para convertir la interfaz Ethernet
cableada en un puerto esclavo (`bridge-slave`) de un puente Linux (`br0`) con NetworkManager y
registrar la red puente en `libvirt`. Así las máquinas virtuales de [QEMU/KVM](qemu-kvm.md)
obtienen su propia IP directamente del router de tu LAN.

No se ejecuta automáticamente durante `chezmoi apply` para evitar cortes de red, conflictos de IP
estática al migrar equipos o intentos sobre Wi-Fi.

## Estado

- Estable.
- Plataformas: Linux no efímero con NetworkManager (`nmcli`).
- Desde: 2026-12-18.

## Archivos implicados

| Archivo | Rol |
| --- | --- |
| `home/dot_local/bin/executable_setup-lan-bridge` | Comando ejecutable instalado en `~/.local/bin/setup-lan-bridge`. |
| `home/.chezmoiignore` | Omite `.local/bin/setup-lan-bridge` fuera de Linux o en entornos efímeros. |

## Variables y condiciones

| Variable | Efecto |
| --- | --- |
| `.chezmoi.os` | Solo se despliega en `linux`. |
| `ephemeral` | Se omite cuando `ephemeral = true`. |

## Uso

```bash
# 1. Crear br0 con DHCP detectando automáticamente la interfaz Ethernet cableada
setup-lan-bridge

# 2. Crear br0 con IP fija, gateway y DNS personalizados
setup-lan-bridge --ip 192.168.0.100/24 --gw 192.168.0.1 --dns 1.1.1.1,8.8.8.8

# 3. Especificar otra interfaz o simular sin tocar nada
setup-lan-bridge --dry-run --iface eno1 --ip 192.168.1.50/24 --gw 192.168.1.1

# 4. Consultar estado actual
setup-lan-bridge --status

# 5. Revertir (elimina br0, br0-port1 y la red en libvirt, y reactiva la conexión cableada previa)
setup-lan-bridge --remove
```

### Opciones principales

- `--bridge <nombre>`: nombre del bridge y perfil de NetworkManager (por defecto `br0`).
- `--iface <dev>`: interfaz Ethernet física (si se omite, la autodetecta).
- `--dhcp`: IPv4 por DHCP (por defecto si no se pasa `--ip`).
- `--ip <CIDR>` + `--gw <IP>`: IPv4 estática y gateway.
- `--dns <IP1,IP2>`: servidores DNS separados por coma.
- `--ipv6 <auto|ignore|disabled>`: modo IPv6 (por defecto `auto`).
- `--libvirt-net <nombre>` / `--no-libvirt`: controla el registro de la red puente en `libvirt`.
- `--dry-run`: imprime los comandos sin aplicar cambios.

## Verificación

```bash
setup-lan-bridge --status
```

Resultado esperado:

- `ip -br addr` muestra `br0` en estado `UP` con su IP de la LAN.
- `bridge link` muestra la NIC física (ej. `enp7s0`) con `master br0 state forwarding`.
- `virsh -c qemu:///system net-list --all` lista `br0` activa y con `Autostart: yes` (lista para
  elegir en `virt-manager`).

## Desactivar o eliminar

1. En el equipo local, ejecuta `setup-lan-bridge --remove`.
2. Para quitarlo del repo, elimina `home/dot_local/bin/executable_setup-lan-bridge` y su entrada en
   `home/.chezmoiignore`.

## Problemas conocidos

| Síntoma | Causa | Solución |
| --- | --- | --- |
| `El bridge solo es compatible con red cableada` | Se intentó usar una interfaz Wi-Fi | Conecta por cable Ethernet o usa la red NAT `default` de libvirt en Wi-Fi. |
| `Se detectaron varias interfaces Ethernet` | El equipo tiene más de una NIC cableada | Pasa `--iface <dispositivo>` (consulta `nmcli device status`). |
| Conflicto de IP al migrar a otra PC | Dos equipos con la misma IP estática | Usa `--dhcp` durante la migración o asigna una IP temporal distinta. |

## Notas de diseño

- **Ejecución bajo demanda**: la interfaz física (`enp7s0`, `eno1`, etc.) y la topología de red
  cambian entre equipos y redes, por lo que es más seguro invocar el comando explícitamente con
  `--dry-run` primero.
- **STP desactivado (`bridge.stp no`)**: evita retardos de ~15 s al levantar la red en entornos
  domésticos/oficina sin bucles L2.
- **Integración con `libvirt`**: al registrar la red puente `br0`, aparece directamente en el
  selector de red de `virt-manager` sin tener que escribir el nombre del dispositivo a mano.
