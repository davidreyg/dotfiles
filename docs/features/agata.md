---
layout: default
title: Agata GTK
parent: Funcionalidades
nav_order: 11
---

# Agata GTK

## Qué hace

Instala el tema de escritorio [Agata GTK](https://github.com/deividsonorio/agata-gtk-theme) y activa
la edición **Nord oscura** (`Agata-Nord-Dark`) como tema GTK de Cinnamon y GNOME. Agata incluye
estilos para GTK 3, GTK 4, GNOME Shell, Cinnamon, Metacity y XFCE, y no requiere compilación.

## Estado

- Estable.
- Plataformas: Linux con escritorio (probado en Linux Mint 22.3 Cinnamon).
- Desde: 2026-12-05.

## Archivos implicados

| Archivo | Rol |
| --- | --- |
| `home/.chezmoiscripts/linux/run_after_50_install-agata-theme.sh.tmpl` | Descarga el tag, ejecuta `install.sh` y activa el tema con `gsettings` |
| `~/.local/share/themes/Agata-Nord-Dark` | Tema GTK/Metacity/Cinnamon/GNOME Shell instalado |
| `~/.local/share/themes/Agata-Nord-Light` | Variante clara instalada para poder cambiar sin reinstalar |
| `~/.local/share/themes/.agata.version` | Sello con la versión instalada |

## Variables y condiciones

| Variable | Efecto |
| --- | --- |
| `ephemeral` | Si es `true`, no se descarga ni se instala. |
| `is_headless` | Si es `true`, no se descarga ni se instala (no hay escritorio). |
| `.chezmoi.os` | Solo se aplica en Linux. |

No añade claves nuevas a `[data]`: usa las existentes. El directorio de destino respeta
`XDG_DATA_HOME`.

## Instalación

1. El script `run_after_50` descarga el tag `v1.1.3` en un directorio temporal y ejecuta el instalador
   oficial con el destino del usuario:

   ```bash
   tmp=$(mktemp -d)
   curl -fsSL https://github.com/deividsonorio/agata-gtk-theme/archive/refs/tags/v1.1.3.tar.gz |
       tar -xz -C "$tmp" --strip-components=1
   bash "$tmp/install.sh" install nord both --dest ~/.local/share/themes
   ```

   Eso instala `Agata-Nord-Dark` y `Agata-Nord-Light` (GTK 2/3/4, GNOME Shell, Cinnamon, Metacity,
   Plank y XFWM). Las ediciones Gruvbox no se instalan.
2. El mismo script activa la variante oscura en Cinnamon y GNOME:

   ```bash
   gsettings set org.cinnamon.desktop.interface gtk-theme "'Agata-Nord-Dark'"
   gsettings set org.cinnamon.desktop.wm.preferences theme "'Agata-Nord-Dark'"
   gsettings set org.cinnamon.theme name "'Agata-Nord-Dark'"
   gsettings set org.gnome.desktop.interface gtk-theme "'Agata-Nord-Dark'"
   gsettings set org.gnome.desktop.interface color-scheme "'prefer-dark'"
   ```

3. Si existe el esquema `org.gnome.shell.extensions.user-theme` (extensión **User Themes**
   instalada), también aplica el tema a GNOME Shell:

   ```bash
   gsettings set org.gnome.shell.extensions.user-theme name "'Agata-Nord-Dark'"
   ```

El directorio temporal se borra al terminar. El sello `~/.local/share/themes/.agata.version` evita
repetir la descarga en cada `chezmoi apply`.

## Verificación

```bash
ls ~/.local/share/themes/Agata-Nord-Dark/index.theme
ls ~/.local/share/themes/Agata-Nord-Light/index.theme
gsettings get org.cinnamon.desktop.interface gtk-theme        # 'Agata-Nord-Dark'
gsettings get org.cinnamon.desktop.wm.preferences theme       # 'Agata-Nord-Dark'
gsettings get org.cinnamon.theme name                         # 'Agata-Nord-Dark'
gsettings get org.gnome.desktop.interface gtk-theme           # 'Agata-Nord-Dark'
gsettings get org.gnome.desktop.interface color-scheme        # 'prefer-dark'
```

Resultado esperado: ambos temas existen y los valores anteriores coinciden. Un segundo
`chezmoi apply` no vuelve a descargar ni a ejecutar el instalador.

## Configuración

- Temas instalados: `Agata-Nord-Dark` y `Agata-Nord-Light` en `~/.local/share/themes` (respeta
  `XDG_DATA_HOME`).
- Variante activa: `Agata-Nord-Dark` en controles GTK, bordes de ventana y componentes de escritorio
  de Cinnamon, y en GNOME.
- Instalador: `install.sh` del repositorio con `--dest` para escribir en el home, sin `sudo`.
- Versión: constante `VERSION` del script; la URL se construye con ese valor.
- Integración GTK 4/libadwaita: **desactivada** por defecto (ver notas de diseño).
- XFCE no se configura automáticamente: hay que elegir el tema en *Apariencia* y en *Gestor de
  ventanas*.

Para usar la variante clara, cambia `THEME="Agata-Nord-Dark"` por `THEME="Agata-Nord-Light"` y
`'prefer-dark'` por `'prefer-light'` en el script, y vuelve a aplicar. Para Gruvbox, cambia el comando
del instalador a `install gruvbox both`, ajusta `THEME="Agata-Gruvbox-Dark"` y borra el sello
`~/.local/share/themes/.agata.version` antes de aplicar.

Para habilitar la integración GTK 4/libadwaita manualmente:

```bash
tmp=$(mktemp -d)
curl -fsSL https://github.com/deividsonorio/agata-gtk-theme/archive/refs/tags/v1.1.3.tar.gz |
    tar -xz -C "$tmp" --strip-components=1
bash "$tmp/install.sh" install nord both --dest ~/.local/share/themes --libadwaita
rm -rf "$tmp"
```

Eso crea el enlace `~/.config/gtk-4.0`; el script no lo hace porque ese archivo no está gestionado
por chezmoi.

## Desactivar o eliminar

1. Borra `home/.chezmoiscripts/linux/run_after_50_install-agata-theme.sh.tmpl`.
2. Restaura el tema anterior y limpia los archivos generados:

   ```bash
   gsettings set org.cinnamon.desktop.interface gtk-theme "'Mint-Y-Aqua'"
   gsettings set org.cinnamon.desktop.wm.preferences theme "'Mint-Y'"
   gsettings set org.cinnamon.theme name "'Mint-Y-Dark-Aqua'"
   gsettings set org.gnome.desktop.interface gtk-theme "'Mint-Y-Aqua'"
   gsettings set org.gnome.desktop.interface color-scheme "'default'"
   rm -rf ~/.local/share/themes/Agata-Nord-Dark \
          ~/.local/share/themes/Agata-Nord-Light \
          ~/.local/share/themes/.agata.version
   chezmoi apply --dry-run --verbose
   ```

## Problemas conocidos

| Síntoma | Causa | Solución |
| --- | --- | --- |
| `No se pudo configurar ... (¿sesión sin DBus?)` | `chezmoi apply` por SSH sin bus de sesión | Ejecuta `chezmoi apply` desde la sesión gráfica o fija el tema a mano. |
| GNOME Shell sigue con el tema por defecto | Falta la extensión **User Themes** o el esquema no existe | Instala y activa `user-theme@gnome-shell-extensions.gcampax.github.com`, cierra sesión y vuelve a aplicar. |
| Las aplicaciones GTK 4/libadwaita ignoran el tema | La integración libadwaita está desactivada | Ejecuta el instalador con `--libadwaita` o usa la configuración manual del upstream. |
| El tema no cambia visualmente | Caché del escritorio | Cierra sesión y vuelve a entrar; comprueba `gsettings get`. |
| El script falla al descargar el tarball | Sin red o GitHub no responde | Vuelve a ejecutar `chezmoi apply`; el sello no se escribe hasta que la instalación termina. |

## Notas de diseño

- **Script y no external**: el repositorio publica los temas ya compilados dentro de un tarball, pero
  gestionarlos con un external `archive` obligaría a chezmoi a seguir cientos de archivos CSS y SVG en
  cada `status`/`apply`. El script extrae en un directorio temporal, instala y lo borra.
- **`run_after` con sello de versión**: `install.sh` reemplaza el tema completo en cada ejecución; el
  sello evita repetirlo en cada `apply`, pero un `run_after` (en lugar de `run_onchange`) permite
  recuperar el tema si se borra o si cambia la versión.
- **Instalación por usuario**: se pasa `--dest "$XDG_DATA_HOME/themes"`, así no hace falta `sudo` y
  el tema queda en el home.
- **Dos variantes, una activa**: se instalan Nord Dark y Nord Light porque el instalador las copia
  juntas; solo se activa la oscura. Gruvbox queda fuera para no duplicar espacio.
- **Sin libadwaita por defecto**: `--libadwaita` crea un enlace en `~/.config/gtk-4.0` que chezmoi no
  gestiona y puede pisar configuración existente. Se documenta como paso manual opcional.
- **GNOME Shell opcional**: el instalador detecta `gnome-shell` y aplica el parche de la versión; en
  Cinnamon no hay GNOME Shell y no pasa nada. El esquema de User Themes se comprueba antes de escribir
  para no fallar en Cinnamon ni en sesiones sin DBus.

## Referencias

- [Repositorio Agata GTK Theme](https://github.com/deividsonorio/agata-gtk-theme)
- [Documentación de scripts de chezmoi](https://www.chezmoi.io/user-guide/use-scripts-to-perform-actions/)
