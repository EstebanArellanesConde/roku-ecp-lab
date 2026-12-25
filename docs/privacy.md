# Política de privacidad de los artefactos

El repositorio contiene documentación redactada desde cero, ejemplos ficticios y conclusiones generales. No constituye un inventario de la red ni de los equipos del laboratorio.

## Datos excluidos

| Categoría | Ejemplos de información omitida |
| --- | --- |
| Identidad | Nombres personales, usuarios de sistema, alias, correos, nombres de hosts. |
| Red | Direcciones públicas o privadas, MAC, SSID, BSSID, dominios internos, topología, información de enrutamiento. |
| Dispositivos | Números de serie, identificadores UUID/UDN, modelos exactos, identificadores de aplicaciones o dispositivo. |
| Software | Versiones instaladas, firmware, compilaciones, extensiones y configuración particular. |
| Acceso | Contraseñas, tokens, llaves, cookies, archivos de sesión y credenciales. |
| Contexto | Rutas de usuario, ubicación, fechas precisas de pruebas, historial de consola, capturas y sus metadatos. |

Los nombres de protocolos y tecnologías son conceptos generales; no se usan para identificar un equipo concreto.

## Método de publicación

1. Conservar las evidencias originales fuera del repositorio, con acceso restringido.
2. Escribir un resumen a partir de las observaciones pertinentes; usar identificadores ficticios como `OBS-01` y marcadores como `[REDACTED]`.
3. No copiar respuestas completas, configuración personal de shell ni volcados de red.
4. Revisar texto, nombres de archivo, imágenes, metadatos y enlaces antes de preparar el commit.
5. Revisar `git status --short` y `git diff --cached` localmente antes de publicar; no compartir sus salidas sin sanitizar.
6. Mantener los ejemplos sintéticos, sin datos reales ni destinos de red funcionales.
7. Si se detecta información sensible, detener la publicación y aplicar la política de [seguridad](../SECURITY.md).

## Git y GitHub

- Usar un correo de commit protegido por la función de privacidad de GitHub y revisar los campos de autor y committer.
- Entender que el propietario, el perfil asociado, la actividad pública y el historial del repositorio pueden vincularse con una cuenta. Un correo no-reply no garantiza anonimato.
- `.gitignore` evita incorporaciones accidentales de archivos no rastreados; no elimina archivos ya versionados ni reemplaza la revisión manual.
- Eliminar un dato en un commit nuevo no lo elimina de los commits anteriores, forks, clones, cachés, pull requests ni otros artefactos publicados.
- Si datos irreversibles ya fueron publicados, evaluar una limpieza de historial coordinada, después de respaldar y revisar las referencias afectadas. Si una credencial real se expuso, revocarla o rotarla primero.

Referencias: [correo de commit](https://docs.github.com/en/account-and-profile/how-tos/email-preferences/setting-your-commit-email-address) y [eliminación de datos sensibles](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/removing-sensitive-data-from-a-repository).
