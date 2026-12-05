---
layout: default
title: Visual Studio Code
parent: Funcionalidades
nav_order: 16
---

# Visual Studio Code

Gestiona Visual Studio Code con chezmoi en escritorios Ubuntu y derivados. Configura el repositorio
APT oficial de Microsoft con su clave firmada e instala el paquete `code`, que recibe actualizaciones
mediante APT.

## Estado

- Estable.
- Plataformas: Linux Ubuntu-like con escritorio.
- En el equipo actual, `code` ya está instalado desde el repositorio de Microsoft; chezmoi pasa a
  gestionar el repositorio y a asegurar el paquete.

## Archivos implicados

| Archivo | Rol |
| --- | --- |
| `home/.chezmoiscripts/linux/run_onchange_before_20_install_vscode.sh.tmpl` | Configura la clave y fuente APT oficiales e instala `code` |
| `docs/features/vscode.md` | Esta documentación |

## Variables y condiciones

No añade variables a `[data]`. El script solo se renderiza en Linux Ubuntu-like con escritorio, sin
perfil efímero ni headless.

## Instalación

El script descarga la clave de firma de Microsoft, la instala como
`/usr/share/keyrings/microsoft.gpg`, crea `/etc/apt/sources.list.d/vscode.sources`, actualiza el
índice APT e instala `code`. La fuente usa el repositorio `stable` oficial para `amd64`, `arm64` y
`armhf`.

## Verificación

```bash
code --version
apt-cache policy code
cat /etc/apt/sources.list.d/vscode.sources
```

La versión debe imprimirse y el candidato de APT debe provenir de
`https://packages.microsoft.com/repos/code`.

## Configuración

Las actualizaciones del paquete se distribuyen a través de APT. Esta feature no administra
extensiones, preferencias del editor ni el inicio automático.

## Desactivar o eliminar

1. Elimina `home/.chezmoiscripts/linux/run_onchange_before_20_install_vscode.sh.tmpl` del origen.
2. Si ya no necesitas VS Code ni el repositorio:

   ```bash
   sudo apt remove code
   sudo rm -f /etc/apt/sources.list.d/vscode.sources
   sudo rm -f /usr/share/keyrings/microsoft.gpg
   ```

3. Ejecuta `sudo apt update` para actualizar el índice de APT.

## Problemas conocidos

| Síntoma | Causa | Solución |
| --- | --- | --- |
| `code` no se instala | La máquina no es Ubuntu-like, es headless o efímera | Instálalo manualmente o usa una máquina de escritorio compatible |
| APT no encuentra el paquete | No pudo descargar la clave o actualizar el repositorio | Revisa la conectividad y vuelve a ejecutar `chezmoi apply` |

## Notas de diseño

- Se usa el repositorio APT oficial en lugar de Snap, por lo que las actualizaciones las controla el
  gestor de paquetes.
- El script instala `code` incluso si ya está instalado: así el repositorio y el paquete quedan bajo
  el mismo aprovisionamiento y APT conserva la actualización normal.
- La clave se limita a este repositorio con `Signed-By`; no se añade a un almacén global de claves.

## Referencias

- [Instalación oficial de VS Code en Linux](https://code.visualstudio.com/docs/setup/linux)
- [Repositorio APT de Visual Studio Code](https://packages.microsoft.com/repos/code)
