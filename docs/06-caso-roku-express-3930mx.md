# Caso: Roku Express 3930MX — "PowerOff devuelve 200 y no apaga"

Expediente del reporte original. Se conserva porque ilustra el error de
interpretación más común de ECP.

## Entorno

- Roku Express, `model-number` 3930MX, firmware 16.0.4, `friendly-device-name`
  "Roku 22".
- Segundo Roku en la misma LAN: `.46`, "Roku Nuevo", también 3930MX.
- Cliente: Kali + zsh, alias de `curl` en `~/.zshrc`.

## Secuencia observada

1. `rpower` (`keypress/Power`) → sin efecto.
2. `roff` (`keypress/PowerOff`) → sin efecto.
3. `curl -i` → `HTTP/1.1 200 OK`, `Content-Length: 0`. **Aquí se asumió éxito.**
4. `query/device-info` → `is-tv=false`, `supports-suspend=false`,
   `power-mode=PowerOn` siempre.
5. Pruebas descartadas: `keydown`/`keyup`, `Shutdown`, `Shutoff`, `shutoff`.
6. Se cambió `roff` a `Home`, que sí produce un efecto visible.

## Diagnóstico

`supports-suspend=false` cierra el caso: el firmware no implementa estado de
energía. `PowerOff` es válido sintácticamente y nulo semánticamente. El 200 OK
solo confirma que el endpoint existe.

`is-tv=false` descarta volumen, canales y entradas. Sin `supports-tv-power-control`
(no consultado en su momento), no había ni ruta CEC.

## Errores de método en la sesión

| Error | Consecuencia |
|---|---|
| Validar por código HTTP | Falso positivo durante toda la sesión |
| Probar nombres inventados (`Shutdown`, `Shutoff`) | Ruido; no existen en ECP |
| `nmap` para identificar el equipo | Inútil: MAC aleatoria, OUI "Unknown" |
| Alias con comillas dobles | `$ROKU_IP` fijado al definir; quedó hardcodeado |
| `roff` redefinido a `Home` | Nombre engañoso, dos alias en conflicto |
| Pegar el prompt en la terminal | `zsh: substitution failed`, `no se encontró la orden` |

## Salida correcta

1. Verificar `supports-suspend` **antes** de mandar energía.
2. Si es `false`, comprobar `supports-tv-power-control` (OS 15+). Si es `true`,
   `PowerOff` apaga la TV por CEC, con la salvedad de que el Roku sigue vivo.
3. Si no hay CEC, enchufe inteligente. No hay otra ruta por software.
4. `Home` como "apagado" cosmético: saca de la app y deja el salvapantallas.

## Reproducción

```bash
curl -s http://$IP:8060/query/device-info | grep -E 'is-tv|supports-suspend'
curl -i -d '' http://$IP:8060/keypress/PowerOff    # 200 OK, sin efecto
```
