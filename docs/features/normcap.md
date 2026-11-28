---
layout: default
title: NormCap
parent: Funcionalidades
nav_order: 9
---

# NormCap

## Qué hace

Instala [NormCap](https://github.com/dynobo/normcap), una herramienta gráfica que captura texto de
la pantalla mediante OCR, desde [Flathub](https://flathub.org/apps/com.github.dynobo.normcap).

## Estado

- Estable.
- Plataformas: Linux Ubuntu-like con escritorio.
- Instalación por usuario.

## Archivos implicados

| Archivo | Rol |
| --- | --- |
| `home/.chezmoiscripts/linux/run_onchange_before_10_install-packages.sh.tmpl` | Instala Flatpak en escritorios Ubuntu-like. |
| `home/.chezmoiscripts/linux/run_onchange_before_18_install_normcap.sh.tmpl` | Configura Flathub e instala NormCap. |

## Variables y condiciones

No añade claves a `[data]`. Se ejecuta solo en Linux Ubuntu-like, no headless y no efímero. Flatpak
se instala únicamente en escritorios Ubuntu-like.

El remoto `flathub` y la aplicación se configuran en ámbito de usuario. Debian no Ubuntu-like,
servidores y entornos efímeros quedan excluidos.

## Instalación

Al ejecutar `chezmoi apply`:

1. El script de paquetes instala `flatpak` en una máquina apt-based Ubuntu-like con escritorio.
2. El script de NormCap crea el remoto Flathub para el usuario si aún no existe.
3. Instala `com.github.dynobo.normcap` para el usuario si todavía no está instalada.

Comandos equivalentes para instalación manual:

```bash
sudo apt-get update
sudo apt-get install -y flatpak
flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install --user --noninteractive --assumeyes flathub com.github.dynobo.normcap
```

## Verificación

```bash
flatpak info --user com.github.dynobo.normcap
```

El comando debe mostrar los metadatos de NormCap instalada en el ámbito de usuario. La aplicación
también debe aparecer en el menú de aplicaciones.

## Configuración

No se gestionan preferencias de NormCap ni atajos de teclado; se conservan los valores por defecto
de la aplicación.

## Desactivar o eliminar

1. Elimina `run_onchange_before_18_install_normcap.sh.tmpl`.
2. Ejecuta `chezmoi apply`.
3. Para quitar la aplicación:

   ```bash
   flatpak uninstall --user com.github.dynobo.normcap
   ```

4. Si ya no usas Flathub para ninguna otra aplicación, puedes quitar el remoto:

   ```bash
   flatpak remote-delete --user flathub
   ```

Flatpak se mantiene instalado porque Remmina u otras aplicaciones pueden necesitarlo.

## Problemas conocidos

| Síntoma | Causa | Solución |
| --- | --- | --- |
| El script indica que falta Flatpak | La instalación APT no se completó antes de instalar NormCap | Revisa la salida de apt y vuelve a ejecutar `chezmoi apply`. |
| No aparece NormCap en el menú | El entorno no refrescó el menú o la instalación no terminó | Comprueba `flatpak info --user com.github.dynobo.normcap` y vuelve a iniciar sesión si hace falta. |

## Notas de diseño

- Se usa Flatpak porque es el método recomendado por el proyecto para Linux; no se instala el
  paquete Python ni se descarga el AppImage, que upstream marca como obsoleto.
- La instalación y el remoto son por usuario para evitar modificar la configuración de otros
  usuarios del sistema.
- El script es idempotente: conserva el remoto existente y no reinstala una aplicación ya instalada
  para ese usuario.

## Referencias

- [Repositorio y guía de instalación de NormCap](https://github.com/dynobo/normcap)
- [NormCap en Flathub](https://flathub.org/apps/com.github.dynobo.normcap)
