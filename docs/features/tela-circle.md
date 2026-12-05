---
layout: default
title: Tela Circle
parent: Funcionalidades
nav_order: 10
---

# Tela Circle

## Qué hace

Instala el tema de iconos [Tela Circle](https://github.com/vinceliuice/Tela-circle-icon-theme) y deja
la variante estándar (`Tela-circle`) seleccionada como tema de iconos predeterminado en escritorios
Cinnamon y GNOME.

## Estado

- Estable.
- Plataformas: Linux con escritorio (probado en Linux Mint 22.3 Cinnamon).
- Desde: 2026-12-05.

## Archivos implicados

| Archivo | Rol |
| --- | --- |
| `home/.chezmoiscripts/linux/run_after_40_install-tela-circle.sh.tmpl` | Descarga el tag, ejecuta `install.sh` y fija el tema con `gsettings` |

## Variables y condiciones

| Variable | Efecto |
| --- | --- |
| `ephemeral` | Si es `true`, no se descarga ni se instala. |
| `is_headless` | Si es `true`, no se descarga ni se instala (no hay escritorio). |
| `.chezmoi.os` | Solo se aplica en Linux. |

No añade claves nuevas a `[data]`: usa las existentes.

## Instalación

1. El script `run_after_40` descarga el tag `2026-07-07` en un directorio temporal y ejecuta el
   instalador oficial con el destino del usuario:

   ```bash
   tmp=$(mktemp -d)
   curl -fsSL https://github.com/vinceliuice/Tela-circle-icon-theme/archive/refs/tags/2026-07-07.tar.gz |
       tar -xz -C "$tmp" --strip-components=1
   bash "$tmp/install.sh" -d ~/.local/share/icons
   ```

   Eso genera `Tela-circle`, `Tela-circle-light` y `Tela-circle-dark`.
2. El mismo script fija la variante estándar en Cinnamon y GNOME:

   ```bash
   gsettings set org.cinnamon.desktop.interface icon-theme "'Tela-circle'"
   gsettings set org.gnome.desktop.interface icon-theme "'Tela-circle'"
   ```

El directorio temporal se borra al terminar. El script guarda la versión instalada en
`~/.local/share/icons/.tela-circle.version` para no repetir la descarga en cada `chezmoi apply`.

## Verificación

```bash
ls ~/.local/share/icons/Tela-circle/index.theme
gsettings get org.cinnamon.desktop.interface icon-theme   # 'Tela-circle'
gsettings get org.gnome.desktop.interface icon-theme      # 'Tela-circle' (si el esquema existe)
```

Resultado esperado: el tema existe y el valor es `'Tela-circle'`. Un segundo `chezmoi apply` no
vuelve a descargar ni a ejecutar el instalador.

## Configuración

- Temas generados: `Tela-circle`, `Tela-circle-light`, `Tela-circle-dark` en
  `~/.local/share/icons` (respeta `XDG_DATA_HOME`).
- Variante activa: `Tela-circle` (carpeta azul estándar).
- Instalador: `install.sh` del propio repositorio, con la opción `-d` para no escribir en
  `/usr/share/icons`.
- Versión: constante `VERSION` del script; la URL se construye con ese valor.

Para usar la variante oscura, cambia `THEME="Tela-circle"` por `THEME="Tela-circle-dark"` en el
script y vuelve a aplicar.

## Desactivar o eliminar

1. Borra `home/.chezmoiscripts/linux/run_after_40_install-tela-circle.sh.tmpl`.
2. Restaura el tema anterior y limpia los archivos generados:

   ```bash
   gsettings set org.cinnamon.desktop.interface icon-theme "'Mint-Y-Sand'"
   rm -rf ~/.local/share/icons/Tela-circle \
          ~/.local/share/icons/Tela-circle-light \
          ~/.local/share/icons/Tela-circle-dark \
          ~/.local/share/icons/.tela-circle.version
   chezmoi apply --dry-run --verbose
   ```

## Problemas conocidos

| Síntoma | Causa | Solución |
| --- | --- | --- |
| El script falla en `gtk-update-icon-cache: command not found` | Falta la herramienta de caché de iconos | Instala el paquete que la proporciona (`libgtk-3-bin` en Debian/Ubuntu) y vuelve a aplicar. |
| El script falla al descargar el tarball | Sin red o GitHub no responde | Vuelve a ejecutar `chezmoi apply`; el sello no se escribe hasta que la instalación termina. |
| `No se pudo aplicar Tela-circle ... (¿sesión sin DBus?)` | `chezmoi apply` por SSH sin bus de sesión | Ejecuta `chezmoi apply` desde la sesión gráfica o fija el tema a mano. |
| El tema no cambia visualmente | Caché del escritorio | Cierra sesión y vuelve a entrar; comprueba `gsettings get`. |

## Notas de diseño

- **Script y no external**: el repositorio solo publica código fuente e `install.sh`, sin assets. Un
  external `archive` tendría que gestionar ~28.000 archivos SVG y hacer `status`/`apply` muy lentos;
  el script descarga y extrae en un directorio temporal, instala y lo borra.
- **`run_after` con sello de versión**: el instalador copia miles de archivos; el sello evita
  repetirlo en cada `apply`, pero un `run_after` (en lugar de `run_onchange`) permite recuperar el
  tema si se borra o si cambia la versión.
- **Instalación por usuario**: se pasa `-d "$XDG_DATA_HOME/icons"`, así no hace falta `sudo` y el
  tema queda en el home.
- **Tres variantes**: el instalador genera también `-light` y `-dark`; se aceptan porque es el
  comportamiento del upstream y permiten cambiar de variante sin reinstalar.
- **No falla el apply sin DBus**: si `gsettings` no puede escribir, el script avisa y sale con 0.

## Referencias

- [Repositorio Tela Circle](https://github.com/vinceliuice/Tela-circle-icon-theme)
- [Documentación de scripts de chezmoi](https://www.chezmoi.io/user-guide/use-scripts-to-perform-actions/)
