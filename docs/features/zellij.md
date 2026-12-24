---
layout: default
title: Zellij
parent: Funcionalidades
nav_order: 26
render_with_liquid: false
---

# Zellij

## Qué hace

Instala el multiplexor de terminal [Zellij](https://zellij.dev/) mediante [mise](mise.md) junto con
su autocompletado de Zsh (`_zellij`) en `~/.local/share/zsh/site-functions/`, sin requerir permisos
de administrador (`sudo`).

## Estado

- Estable.
- Plataformas: Linux Ubuntu-like (`not ephemeral`, incluye máquinas headless y WSL).
- Desde: 2026-12-23.

## Archivos implicados

| Archivo | Rol |
| --- | --- |
| `home/dot_config/mise/config.toml` | Declara `zellij = "latest"` entre las herramientas globales de `mise`. |
| `home/dot_config/zellij/config.kdl.tmpl` | Configuración gestionada de Zellij (`catppuccin-mocha`, layout por defecto con barra de atajos, esquinas redondeadas, `mouse_mode`, `copy_on_select`, y `copy_command` hacia `copy-clipboard` en escritorios Linux). |
| `home/dot_config/zellij/executable_copy-clipboard` | Wrapper POSIX que usa `wl-copy` en Wayland (`WAYLAND_DISPLAY`) y `xclip -selection clipboard` en X11 (`DISPLAY`), desplegado solo en escritorios Linux. |
| `home/dot_config/zellij/layouts/homelab-sgd.kdl` | Layout KDL personal (`personal`) para levantar `~/apps/sgd` y `~/containers/windows` en paralelo más una shell interactiva. |
| `home/.chezmoiignore` | Omite `mise/config.toml` y `zellij/config.kdl` cuando `ephemeral` es `true` o `is_ubuntu_like` es `false`; omite `layouts/homelab-sgd.kdl` fuera de Linux Ubuntu-like `personal`. |
| `home/.chezmoiscripts/linux/run_after_30_setup_mise.sh` | Ejecuta `mise install --yes` y genera el autocompletado `_zellij` en `~/.local/share/zsh/site-functions/`. |
| `home/dot_zshrc.tmpl` | Activa `mise`, añade `~/.local/share/zsh/site-functions` al `fpath` y define la función `sgd-up` (solo `personal`). |

## Variables y condiciones

| Variable | Efecto |
| --- | --- |
| `ephemeral` | Si es `true`, se omiten el binario de `mise` y `config.toml` (por tanto `zellij`). |
| `is_ubuntu_like` | Debe ser `true` para desplegar `mise` y `config.toml`. |
| `is_headless` | No aplica: `zellij` se instala también en servidores y WSL. |

No añade claves nuevas a `[data]`, por lo que las máquinas existentes solo necesitan `chezmoi apply`.

## Instalación

1. `chezmoi apply` despliega `~/.config/mise/config.toml` con `zellij = "latest"`.
2. `run_after_30_setup_mise.sh` ejecuta `mise install --yes` (descargando `aqua:zellij-org/zellij`
   si falta) y genera `_zellij` en `~/.local/share/zsh/site-functions/`.

Para actualizar `zellij` en el futuro:

```bash
mise upgrade zellij
```

## Verificación

```bash
mise which zellij
zellij --version
ls -lh ~/.local/share/zsh/site-functions/_zellij
```

Resultado esperado: el binario resuelve bajo `~/.local/share/mise/installs/`, muestra su versión
instalada y el archivo `_zellij` existe en `~/.local/share/zsh/site-functions/`.

## Configuración

La configuración se gestiona en `home/dot_config/zellij/config.kdl.tmpl` (desplegada en
`~/.config/zellij/config.kdl`) con:

- **Tema**: `catppuccin-mocha` (integrado en Zellij).
- **Layout por defecto**: `default` (mantiene visible la barra inferior con los atajos de teclado;
  `compact` queda comentado para activarlo cuando ya no la necesites).
- **UI**: `simplified_ui false` (aprovecha los iconos de `MesloLGS NF`), `pane_frames true` y
  `rounded_corners true`.
- **Comodidad**: `mouse_mode true`, `copy_on_select true`, `show_startup_tips true` y
  `show_release_notes false`.
- **Portapapeles**: en Linux con escritorio (`not is_headless`), fija
  `copy_command "~/.config/zellij/copy-clipboard"` (ruta absoluta renderizada por chezmoi). El
  wrapper selecciona `wl-copy` (`wl-clipboard`) cuando `WAYLAND_DISPLAY` está definido y
  `xclip -selection clipboard` en X11, porque GNOME Terminal descarta en silencio las secuencias
  OSC 52. En máquinas headless/WSL se omite para mantener el comportamiento OSC 52 por defecto.

Si necesitas otros ajustes en tu máquina, edita `home/dot_config/zellij/config.kdl.tmpl` o ejecuta
`chezmoi edit ~/.config/zellij/config.kdl`.

### Layout `homelab-sgd` (solo perfil `personal`)

En Linux Ubuntu-like con perfil `personal` también se despliega
`~/.config/zellij/layouts/homelab-sgd.kdl` y la función `sgd-up` en `~/.zshrc`:

- **Panel `sgd-compose`**: entra en `~/apps/sgd`, ejecuta `docker compose up -d` y muestra
  `docker compose logs -f --tail=100` (si falla o se detiene, cae a la shell en vez de cerrarse).
- **Panel `dockurr-windows`**: lo mismo en `~/containers/windows`.
- **Panel `shell`**: shell interactiva en `~/apps/sgd` con el foco inicial.
- Mantiene visibles `tab-bar` y `status-bar` (atajos de teclado) mediante `default_tab_template`.

```bash
sgd-up              # crea la sesión sgd-work con el layout o se reconecta si ya existe
zellij attach sgd-work
```

## Desactivar o eliminar

1. Elimina `zellij = "latest"` de `home/dot_config/mise/config.toml`.
2. Desinstala la herramienta y limpia el autocompletado:

```bash
mise uninstall zellij
rm -f ~/.local/share/zsh/site-functions/_zellij
chezmoi apply
```

## Problemas conocidos

| Síntoma | Causa | Solución |
| --- | --- | --- |
| El autocompletado de `zellij` no aparece en la sesión actual | `compinit` cargó antes de crear `_zellij` | Ejecuta `exec zsh` o `rm -f ~/.zcompdump* && exec zsh`. |
| `zellij` no aparece en `PATH` en una sesión recién migrada | La shell actual aún no recargó `mise activate zsh` | Ejecuta `exec zsh` o `eval "$(~/.local/bin/mise activate zsh)"`. |
| Al seleccionar texto dice "copiado" pero no pega nada en el escritorio | GNOME Terminal no soporta OSC 52 y lo descarta en silencio | Resuelto en `config.kdl.tmpl` + `copy-clipboard` (`wl-copy` en Wayland, `xclip -selection clipboard` en X11) en Linux con escritorio. Si usas Zellij por SSH/VM, necesitas una terminal host con soporte OSC 52. |

## Notas de diseño

- **Gestionado con `mise`**: evita mantener un external adicional o depender de repositorios
  externos/Cargo, unificando instalación, multi-arquitectura y actualizaciones (`mise upgrade`) con
  el resto de herramientas declaradas en `config.toml` (siguiendo el mismo patrón que
  [GitHub y GitLab CLI](git-clis.md)).
- **Idempotencia**: `mise install --yes` omite en milisegundos las herramientas ya instaladas y no
  descarga nada si ya existe una versión instalada.

## Referencias

- [Zellij](https://zellij.dev/)
- [Documentación de mise](mise.md)
