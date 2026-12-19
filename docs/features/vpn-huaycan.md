---
layout: default
title: VPN Hospital de Huaycán
parent: Funcionalidades
nav_order: 17
render_with_liquid: false
---

# VPN Hospital de Huaycán (strongSwan / swanctl)

## Qué hace

Instala **strongSwan** (`swanctl`), despliega el script `updown` `/etc/strongswan.d/docker-snat.sh`
(para que los contenedores Docker en `172.30.0.0/24` puedan acceder a la subred interna de la VPN) y
genera `/etc/swanctl/conf.d/forticlient_vpn.conf` con permisos `0600` leyendo las credenciales desde
Bitwarden mediante [`rbw`](rbw.md), sin almacenar secretos en el repositorio.

Además añade alias en Zsh para levantar, cerrar y consultar la conexión.

## Estado

- Estable.
- Plataformas: Linux basado en `apt` (solo perfil `personal`).
- Desde: 2026-12-18.

## Archivos implicados

| Archivo | Rol |
| --- | --- |
| `home/.chezmoiscripts/linux/run_onchange_before_22_install_vpn_huaycan.sh.tmpl` | Instala `strongswan`, `strongswan-swanctl` e `iptables`, habilita `strongswan-starter.service` y despliega `/etc/strongswan.d/docker-snat.sh`. |
| `home/.chezmoiscripts/linux/run_after_88_configure_vpn_huaycan.sh.tmpl` | Lee el ítem `VPN Hospital Huaycan` de `rbw`, genera `/etc/swanctl/conf.d/forticlient_vpn.conf` (`0600`) y ejecuta `swanctl --load-all`. |
| `home/dot_zshrc.tmpl` | Define los alias `vpn-huaycan-up`/`down`/`status` y `vpn-up`/`down`/`status` en máquinas personales Linux. |

## Variables y condiciones

| Variable | Efecto |
| --- | --- |
| `personal` | Debe ser `true`. En máquinas `work` o `ephemeral` los scripts renderizan vacíos (0 bytes) y los alias no se cargan. |
| `is_apt_based` | Debe ser `true` (Ubuntu, Linux Mint, Debian). |
| `ephemeral` | Debe ser `false`. |

Se desactiva eligiendo `work` en `chezmoi init` o eliminando los dos scripts.

## Configuración en Bitwarden (`rbw`)

Crea un ítem de tipo **Login** en Bitwarden con el nombre exacto **`VPN Hospital Huaycan`** y los
siguientes campos:

| Campo en Bitwarden | Obligatorio | Uso en `forticlient_vpn.conf` | Valor por defecto si se omite |
| --- | --- | --- | --- |
| `username` (o campo `vpn_huaycan_user`) | Sí | `xauth_id` y `secrets.xauth-hh.id` | — |
| `password` (o campo `vpn_huaycan_password`) | Sí | `secrets.xauth-hh.secret` | — |
| Campo personalizado `vpn_huaycan_psk` (Hidden) | Sí | `secrets.ike-fortivpn.secret` | — |
| Campo personalizado `vpn_huaycan_remote` (Text) | No | `remote_addrs` | `190.12.83.224` |
| Campo personalizado `vpn_huaycan_local_id` (Text) | No | `local.id` | `hh` |
| Campo personalizado `vpn_huaycan_remote_ts` (Text) | No | `children.net.remote_ts` | `172.16.0.0/23` |

Después de crear o editar el ítem en Bitwarden:

```bash
rbw sync
rbw unlock
chezmoi apply
```

## Uso diario

```bash
vpn-up      # equivalente a: sudo swanctl --load-all && sudo swanctl --initiate --ike fortivpn --child net
vpn-status  # equivalente a: sudo swanctl --list-sas
vpn-down    # equivalente a: sudo swanctl --terminate --ike fortivpn
```

También están disponibles las variantes explícitas `vpn-huaycan-up`, `vpn-huaycan-down` y
`vpn-huaycan-status`.

## Verificación

```bash
sudo stat -c '%a %U:%G %n' /etc/swanctl/conf.d/forticlient_vpn.conf /etc/strongswan.d/docker-snat.sh
sudo swanctl --list-conns
```

Resultado esperado:

- `/etc/swanctl/conf.d/forticlient_vpn.conf` con permisos `600 root:root`.
- `/etc/strongswan.d/docker-snat.sh` con permisos `755 root:root`.
- `swanctl --list-conns` muestra la conexión `fortivpn` con el hijo `net`.

## Desactivar o eliminar

1. Borra `home/.chezmoiscripts/linux/run_onchange_before_22_install_vpn_huaycan.sh.tmpl` y
   `home/.chezmoiscripts/linux/run_after_88_configure_vpn_huaycan.sh.tmpl`.
2. Quita el bloque de alias de `home/dot_zshrc.tmpl`.
3. En la máquina local, elimina `/etc/swanctl/conf.d/forticlient_vpn.conf` y
   `/etc/strongswan.d/docker-snat.sh` si ya no los necesitas.

## Problemas conocidos

| Síntoma | Causa | Solución |
| --- | --- | --- |
| `rbw está bloqueado` al hacer `chezmoi apply` | Sesión nueva sin desbloquear Bitwarden | Ejecuta `rbw unlock && chezmoi apply`. El `apply` no falla por este motivo. |
| `No se encontró el ítem "VPN Hospital Huaycan"` | Falta crear el ítem o sincronizar `rbw` | Créalo en Bitwarden con ese nombre exacto y ejecuta `rbw sync && chezmoi apply`. |
| Los contenedores Docker no llegan a la VPN | La red Docker no está en `172.30.0.0/24` | Asegúrate de que la red del contenedor use la subred `172.30.0.0/24` o ajusta `DOCKER_SUBNET` en el script. |

## Notas de diseño

- **Solo `personal`**: la VPN solo se necesita fuera del equipo de trabajo (`work`), por lo que el
  gate exige `.personal`.
- **Sin secretos en git**: el archivo de strongSwan se renderiza en un directorio temporal `0700`
  con `rbw get --raw` y se instala con `0600` (`root:root`), sin exponer las credenciales en
  argumentos de procesos ni en el repositorio.
- **Limpieza completa en `down-client`**: `docker-snat.sh` limpia tanto `ip rule` y `SNAT` como las
  reglas `FORWARD` y `TCPMSS` al cerrar la VPN.
