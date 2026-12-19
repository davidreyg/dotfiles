---
layout: default
title: GitHub y GitLab CLI (gh / glab)
parent: Funcionalidades
nav_order: 21
render_with_liquid: false
---

# GitHub y GitLab CLI (`gh` / `glab`)

## Qué hace

Instala los clientes oficiales de línea de comandos para GitHub ([`gh`](https://cli.github.com/)) y
GitLab ([`glab`](https://gitlab.com/gitlab-org/cli)) mediante [mise](mise.md) junto con sus
autocompletados de Zsh (`_gh` y `_glab`) en `~/.local/share/zsh/site-functions/`, sin requerir
permisos de administrador (`sudo`).

## Estado

- Estable.
- Plataformas: Linux Ubuntu-like (`not ephemeral`, incluye máquinas headless y WSL).
- Desde: 2026-12-19.

## Archivos implicados

| Archivo | Rol |
| --- | --- |
| `home/dot_config/mise/config.toml` | Declara `gh = "latest"` y `glab = "latest"` entre las herramientas globales de mise. |
| `home/.chezmoiignore` | Omite `.config/mise/config.toml` cuando `ephemeral` es `true` o `is_ubuntu_like` es `false`. |
| `home/.chezmoiscripts/linux/run_after_30_setup_mise.sh` | Ejecuta `mise install --yes` y genera los autocompletados `_gh` y `_glab` en `~/.local/share/zsh/site-functions/`. |
| `home/dot_zshrc.tmpl` | Activa `mise` y añade `~/.local/share/zsh/site-functions` al `fpath`. |

## Variables y condiciones

| Variable | Efecto |
| --- | --- |
| `ephemeral` | Si es `true`, se omiten el binario de `mise` y `config.toml` (por tanto `gh` y `glab`). |
| `is_ubuntu_like` | Debe ser `true` para desplegar `mise` y `config.toml`. |
| `is_headless` | No aplica: ambos CLIs se instalan también en servidores y WSL. |

No añade claves nuevas a `[data]`, por lo que las máquinas existentes solo necesitan `chezmoi apply`.

## Instalación

1. `chezmoi apply` despliega `~/.config/mise/config.toml` con `gh = "latest"` y `glab = "latest"`.
2. `run_after_30_setup_mise.sh` ejecuta `mise install --yes` (descargando `aqua:cli/cli` y
   `gitlab:gitlab-org/cli` si faltan) y genera `_gh` y `_glab` en
   `~/.local/share/zsh/site-functions/`.

Para actualizar ambos CLIs en el futuro:

```bash
mise upgrade gh glab
```

## Verificación

```bash
mise which gh
mise which glab
gh --version
glab --version
ls -lh ~/.local/share/zsh/site-functions/_gh ~/.local/share/zsh/site-functions/_glab
```

Resultado esperado: ambos binarios resuelven bajo `~/.local/share/mise/installs/`, muestran su
versión instalada y los archivos `_gh` y `_glab` existen en `~/.local/share/zsh/site-functions/`.

## Configuración

Los tokens y sesiones no se guardan en el repositorio. Inicia sesión en cada máquina con:

```bash
gh auth login
glab auth login
```

Las configuraciones locales quedan en `~/.config/gh/` y `~/.config/glab-cli/`.

## Desactivar o eliminar

1. Elimina `gh = "latest"` y `glab = "latest"` de `home/dot_config/mise/config.toml`.
2. Desinstala las herramientas y limpia los autocompletados:

```bash
mise uninstall gh glab
rm -f ~/.local/share/zsh/site-functions/_gh ~/.local/share/zsh/site-functions/_glab
chezmoi apply
```

## Problemas conocidos

| Síntoma | Causa | Solución |
| --- | --- | --- |
| El autocompletado de `gh` o `glab` no aparece en la sesión actual | `compinit` cargó antes de crear `_gh`/`_glab` | Ejecuta `exec zsh` o `rm -f ~/.zcompdump* && exec zsh`. |
| `gh` o `glab` no aparecen en `PATH` en una sesión recién migrada | La shell actual aún no recargó `mise activate zsh` | Ejecuta `exec zsh` o `eval "$(~/.local/bin/mise activate zsh)"`. |

## Notas de diseño

- **Gestionados con `mise`**: evita mantener un external adicional para `gh` y un script custom de
  descarga contra la API de GitLab para `glab`, unificando instalación, multi-arquitectura y
  actualizaciones (`mise upgrade`) con el resto de herramientas declaradas en `config.toml`.
- **Idempotencia**: `mise install --yes` omite en milisegundos las herramientas ya instaladas y no
  descarga nada si ya existe una versión instalada.

## Referencias

- [GitHub CLI (`cli/cli`)](https://github.com/cli/cli)
- [GitLab CLI (`gitlab-org/cli`)](https://gitlab.com/gitlab-org/cli)
- [Documentación de mise](mise.md)
