---
layout: default
title: Plank Reloaded
parent: Funcionalidades
nav_order: 15
---

# Plank Reloaded

Instala [Plank Reloaded](https://github.com/zquestz/plank-reloaded) desde su PPA oficial en Linux
Mint/Ubuntu Noble con Cinnamon y escritorio. Mueve los paneles inferiores de Cinnamon arriba para
dejar espacio al dock, quita el applet de lista de ventanas del panel y añade `Ctrl+Alt+W` a los
atajos para cerrar ventanas. Plank queda como dock y el panel superior conserva el menú y los
indicadores del sistema.

## Estado

- Estable.
- Plataformas: Linux Mint 22.x / Ubuntu 24.04, Cinnamon con sesión de escritorio.
- Requiere X11; Plank Reloaded no soporta Wayland.
- No configura el inicio automático del dock.

## Archivos implicados

| Archivo | Rol |
| --- | --- |
| `home/.chezmoiscripts/linux/run_onchange_before_19_install-plank-reloaded.sh.tmpl` | Añade el PPA oficial firmado e instala el paquete |
| `home/.chezmoiscripts/linux/run_after_80_configure-cinnamon-plank.sh.tmpl` | Mueve paneles inferiores arriba y añade el atajo de cierre |
| `docs/features/plank-reloaded.md` | Esta documentación |

## Variables y condiciones

No añade variables a `[data]`. Los scripts solo se renderizan en Linux Ubuntu-like con codename
Ubuntu `noble`, sin perfil efímero ni headless y con Cinnamon instalado. Se omite en otras versiones
de Ubuntu y otras distribuciones.

## Instalación

1. El script `run_onchange_before_19` descarga la clave del PPA, la instala como keyring dedicado
   `/usr/share/keyrings/zquestz-archive-keyring.gpg` y registra
   `https://zquestz.github.io/ppa/ubuntu`.
2. Instala `plank-reloaded` con APT.
3. En una sesión Cinnamon con DBus, el script `run_after_80` cambia cada panel con ubicación
   `bottom` a `top`, quita solo `grouped-window-list@cinnamon.org` de `enabled-applets` y agrega
   `<Primary><Alt>w` al atajo de cierre de ventanas. Conserva los demás applets, paneles y atajos;
   si el atajo ya existe, no lo duplica.

El dock puede iniciarse desde el menú de aplicaciones o con:

```bash
plank
```

## Verificación

```bash
dpkg-query -W plank-reloaded
gsettings get org.cinnamon panels-enabled
gsettings get org.cinnamon enabled-applets
gsettings get org.cinnamon.desktop.keybindings.wm close
```

`panels-enabled` no debe contener ubicaciones `bottom` y la lista de `close` debe incluir
`<Primary><Alt>w` (Ctrl+Alt+W); los atajos que ya estuvieran configurados, incluido Alt+F4, se
mantienen. `enabled-applets` ya no debe contener `grouped-window-list@cinnamon.org`; el menú, la
bandeja y los indicadores se conservan.

## Configuración

- El PPA y la clave quedan en `/etc/apt/sources.list.d/zquestz.list` y
  `/usr/share/keyrings/zquestz-archive-keyring.gpg`.
- Los paneles y atajos se guardan en la configuración de Cinnamon (`gsettings`).
- Para autoiniciar el dock, añádelo manualmente a Aplicaciones al inicio. Esta feature no cambia esa
  preferencia.

## Desactivar o eliminar

1. Elimina las entradas de los scripts de instalación/configuración del origen y aplica chezmoi.
2. Elimina el paquete y el PPA si ya no los necesitas:

   ```bash
   sudo apt remove plank-reloaded
   sudo rm -f /etc/apt/sources.list.d/zquestz.list
   sudo rm -f /usr/share/keyrings/zquestz-archive-keyring.gpg
   ```

3. Restaura manualmente en la configuración de paneles la ubicación anterior (por ejemplo,
   `bottom`), vuelve a añadir el applet de lista de ventanas desde la gestión de applets de Cinnamon
   y quita `<Primary><Alt>w` de los atajos si quieres volver al estado previo. El script no cambia
   esos valores automáticamente al retirarlo.

## Problemas conocidos

| Síntoma | Causa | Solución |
| --- | --- | --- |
| El dock no aparece en Wayland | Plank Reloaded solo soporta X11 | Inicia sesión en Cinnamon con X11 |
| Los ajustes no cambian al aplicar por SSH | La sesión no tiene acceso al bus DBus de Cinnamon | Ejecuta `chezmoi apply` desde la sesión gráfica |
| `sudo: no hay programa askpass especificado` | Se solicitó `sudo -A` sin `SUDO_ASKPASS` configurado | En una terminal interactiva, `run_root` usa el prompt normal de `sudo`; si configuras `SUDO_ASKPASS`, se usa ese mecanismo |
| El paquete no se instala | La distribución no usa Ubuntu Noble como base o ya hay un paquete incompatible | Usa Linux Mint 22.x/Ubuntu 24.04; revisa el error de APT y no desinstales paquetes automáticamente |

## Notas de diseño

- Se usa el PPA oficial recomendado por el proyecto para Linux Mint/Ubuntu Noble, no el paquete
  `plank` de Ubuntu, que es el dock original.
- El cambio de panel conserva paneles no inferiores y todos los applets excepto la lista de
  ventanas, que se retira para evitar duplicar las aplicaciones mostradas por Plank. El atajo se
  añade a la lista existente, sin reemplazar Alt+F4 ni otras combinaciones.
- No se inicia Plank automáticamente: el usuario decide cuándo activar el dock.

## Referencias

- [Repositorio y guía oficial de instalación](https://github.com/zquestz/plank-reloaded)
- [PPA oficial de Plank Reloaded](https://zquestz.github.io/ppa/ubuntu/)
