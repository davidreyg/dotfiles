---
layout: default
title: mkcert
parent: Funcionalidades
nav_order: 25
render_with_liquid: false
---

# mkcert

## Qué hace

Instala [`mkcert`](https://github.com/FiloSottile/mkcert) y `libnss3-tools` mediante APT para
generar certificados TLS locales de confianza en desarrollo (`localhost`, `*.local`, IPs locales).
`libnss3-tools` aporta `certutil`, necesario para que `mkcert -install` registre la CA local en
Chrome, Chromium, Brave y Firefox.

## Estado

- Estable.
- Plataformas: Linux basado en `apt` (Ubuntu, Linux Mint, Debian, WSL; incluye máquinas headless).
- Desde: 2026-12-22.

## Archivos implicados

| Archivo | Rol |
| --- | --- |
| `home/.chezmoiscripts/linux/run_onchange_before_10_install-packages.sh.tmpl` | Incluye `mkcert` y `libnss3-tools` en el array de paquetes APT base. |

## Variables y condiciones

| Variable | Efecto |
| --- | --- |
| `is_apt_based` | Debe ser `true` para que el script de paquetes APT se renderice y ejecute. |
| `is_headless` | No aplica: ambos paquetes se instalan también en WSL y servidores headless. |

No añade claves nuevas a `[data]`, por lo que las máquinas existentes solo necesitan
`chezmoi apply`.

## Instalación

Al ejecutar `chezmoi apply`, el cambio en `run_onchange_before_10_install-packages.sh.tmpl` altera
su hash y ejecuta:

```bash
sudo apt-get update
sudo apt-get install -y ... libnss3-tools mkcert ...
```

La generación e instalación de la autoridad certificadora local (`mkcert -install`) **no** se
automatiza: se ejecuta manualmente en cada máquina donde quieras usar certificados locales:

```bash
mkcert -install
```

## Verificación

```bash
mkcert -version
command -v certutil
```

Resultado esperado: `mkcert` muestra la versión instalada (por ejemplo `v1.4.4`) y `certutil`
resuelve en `/usr/bin/certutil`.

## Configuración

Uso habitual para generar certificados en el directorio actual:

```bash
mkcert -install
mkcert localhost 127.0.0.1 ::1
```

La CA raíz local se guarda en `~/.local/share/mkcert/` (`mkcert -CAROOT`). Nunca subas
`rootCA-key.pem` al repositorio ni lo compartas.

## Desactivar o eliminar

1. Elimina `"libnss3-tools"` y `"mkcert"` de `home/.chezmoiscripts/linux/run_onchange_before_10_install-packages.sh.tmpl`.
2. Si ya instalaste la CA local y quieres retirarla del almacén de confianza del sistema y navegadores:

```bash
mkcert -uninstall
sudo apt-get remove -y mkcert libnss3-tools
```

## Problemas conocidos

| Síntoma | Causa | Solución |
| --- | --- | --- |
| Los navegadores basados en Chromium/Firefox no confían en el certificado | Falta `certutil` o no se ejecutó `mkcert -install` tras instalar `libnss3-tools` | Ejecuta `mkcert -install` y reinicia el navegador. |
| `mkcert` no aparece tras editar la lista | No se ejecutó `chezmoi apply` | Ejecuta `chezmoi apply`. |

## Notas de diseño

- **Paquetes APT en lugar de external**: `mkcert` y `libnss3-tools` están en los repositorios
  oficiales de Ubuntu/Mint/Debian, por lo que se actualizan junto con el resto del sistema sin
  añadir descargas manuales.
- **`mkcert -install` manual**: evita generar una clave privada de CA raíz e invocar la instalación
  en el almacén de confianza del sistema de forma silenciosa en todas las máquinas.

## Referencias

- [Repositorio oficial de mkcert](https://github.com/FiloSottile/mkcert)
- [Paquetes y externals](../paquetes-y-externals.md)
