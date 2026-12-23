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
(que crea la interfaz XFRM dedicada `xfrm-huaycan` con `if_id 42`, configura **Split-DNS** en
`systemd-resolved` para `~hospitalhuaycan.gob.pe` hacia `172.16.1.14` y `172.16.1.4` sin depender de
Pi-hole, y aplica SNAT para que los contenedores Docker en la red dedicada `vpn-huaycan`
(`10.202.0.0/24`) accedan a la subred de la VPN (`172.16.0.0/23`)) y genera `/etc/swanctl/conf.d/forticlient_vpn.conf` con permisos `0600` leyendo las credenciales
desde Bitwarden mediante [`rbw`](rbw.md), sin almacenar secretos en el repositorio.

Además añade alias en Zsh para levantar, cerrar y consultar la conexión.

## Estado

- Estable.
- Plataformas: Linux basado en `apt` (solo perfil `personal`).
- Desde: 2026-12-18.

## Archivos implicados

| Archivo | Rol |
| --- | --- |
| `home/.chezmoiscripts/linux/run_onchange_before_22_install_vpn_huaycan.sh.tmpl` | Instala `strongswan`, `strongswan-swanctl` e `iptables`, habilita `strongswan-starter.service`, despliega `/etc/strongswan.d/docker-snat.sh` (interfaz `xfrm-huaycan`, Split-DNS con `resolvectl` y SNAT Docker para `10.202.0.0/24` → `172.16.0.0/23`) y crea la red Docker `vpn-huaycan` (`10.202.0.0/24`) si Docker está activo. |
| `home/.chezmoiscripts/linux/run_after_88_configure_vpn_huaycan.sh.tmpl` | Lee el ítem `VPN Hospital Huaycan` de `rbw`, genera `/etc/swanctl/conf.d/forticlient_vpn.conf` (`0600`, con `if_id_in`/`if_id_out = 42`) y ejecuta `swanctl --load-all`. |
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

## Conectar contenedores Docker a la VPN

`run_onchange_before_22_install_vpn_huaycan.sh.tmpl` crea la red persistente **`vpn-huaycan`**
(`10.202.0.0/24`) si Docker está activo. Solo los contenedores conectados a esta red reciben el
enrutamiento hacia `172.16.0.0/23` y el `SNAT` hacia la IP virtual de la VPN cuando el túnel está
arriba.

### Con Docker Compose

Declara la red como `external: true` y asígnala únicamente a los servicios que necesiten alcanzar
la red del hospital (si el servicio también habla con otros contenedores locales como una base de
datos, mantén su red `default`):

```yaml
services:
  app:
    image: mi-app:latest
    networks:
      - default
      - vpn-huaycan

networks:
  vpn-huaycan:
    external: true
```

### Con `docker run`

```bash
docker run --rm -it --network vpn-huaycan curlimages/curl http://172.16.0.X
```

### Conectar o desconectar un contenedor existente

```bash
docker network connect vpn-huaycan <contenedor>
docker network disconnect vpn-huaycan <contenedor>
```

### Comportamiento con la VPN apagada

- La red `vpn-huaycan` sigue existiendo aunque hagas `vpn-down`, por lo que `docker compose up`
  **no falla**.
- Mientras la VPN está caída, los contenedores simplemente pierden acceso a `172.16.0.0/23` sin
  afectar su comunicación en otras redes Docker.
- Al volver a ejecutar `vpn-up`, el acceso se restablece automáticamente sin reiniciar los
  contenedores.

## Verificación

```bash
sudo stat -c '%a %U:%G %n' /etc/swanctl/conf.d/forticlient_vpn.conf /etc/strongswan.d/docker-snat.sh
sudo swanctl --list-conns
# Con la VPN levantada (vpn-up):
ip link show xfrm-huaycan
resolvectl status xfrm-huaycan
# Red Docker dedicada para la VPN:
docker network inspect vpn-huaycan --format '{{range .IPAM.Config}}{{.Subnet}}{{end}}'
```

Resultado esperado:

- `/etc/swanctl/conf.d/forticlient_vpn.conf` con permisos `600 root:root`.
- `/etc/strongswan.d/docker-snat.sh` con permisos `755 root:root`.
- `swanctl --list-conns` muestra la conexión `fortivpn` con el hijo `net`.
- Al hacer `vpn-up`, existe la interfaz `xfrm-huaycan` y `resolvectl status xfrm-huaycan` muestra `~hospitalhuaycan.gob.pe`, `DefaultRoute: no` y los DNS `172.16.1.14` / `172.16.1.4`.
- `docker network inspect vpn-huaycan` devuelve `10.202.0.0/24`.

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
| Los contenedores Docker no llegan a la VPN | El contenedor no está conectado a la red `vpn-huaycan` (`10.202.0.0/24`) | Conéctalo a la red externa `vpn-huaycan` (`docker network connect vpn-huaycan <contenedor>` o declárala como `external: true` en `docker-compose.yml`). |

## Notas de diseño

- **Solo `personal`**: la VPN solo se necesita fuera del equipo de trabajo (`work`), por lo que el
  gate exige `.personal`.
- **Sin secretos en git**: el archivo de strongSwan se renderiza en un directorio temporal `0700`
  con `rbw get --raw` y se instala con `0600` (`root:root`), sin exponer las credenciales en
  argumentos de procesos ni en el repositorio.
- **Interfaz XFRM + Split-DNS sin conflicto con Pi-hole**: strongSwan vincula el child SA `net` a la
  interfaz XFRM `xfrm-huaycan` (`if_id 42`) para que `systemd-resolved` enrute exclusivamente
  `~hospitalhuaycan.gob.pe` hacia `172.16.1.14` y `172.16.1.4` con `DefaultRoute=no` y `DNSSEC=no`.
  Así funciona en máquinas sin Pi-hole y convive sin solaparse con un Pi-hole local o en la LAN.
- **Limpieza completa en `down-client`**: `docker-snat.sh` revierte `resolvectl`, elimina las rutas y
  la interfaz `xfrm-huaycan`, y limpia `ip rule`, `SNAT`, `FORWARD` y `TCPMSS` al cerrar la VPN.
