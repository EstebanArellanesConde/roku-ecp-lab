# Protocolo ECP

ECP (*External Control Protocol*) es un servicio HTTP en el puerto **8060** que
Roku expone en la LAN para control remoto. Es la misma base que usa la app
móvil de Roku.

## Superficie

| Método | Ruta | Efecto |
|---|---|---|
| POST | `/keypress/<Key>` | pulsa y suelta |
| POST | `/keydown/<Key>` | mantiene pulsado |
| POST | `/keyup/<Key>` | suelta |
| POST | `/launch/<appID>` | lanza canal |
| POST | `/install/<appID>` | abre ficha de tienda |
| POST | `/input?k=v` | eventos roInput al canal activo |
| GET | `/query/device-info` | identidad y capacidades |
| GET | `/query/apps` | canales instalados |
| GET | `/query/active-app` | app en primer plano |
| GET | `/query/media-player` | estado de reproducción |
| GET | `/query/icon/<appID>` | icono |

`keypress` acepta POST sin cuerpo. `curl -d ''` es lo idiomático; `-X POST` con
`Content-Length: 0` es equivalente.

## Teclas

Base, en todos los equipos:

- Home
- Back
- Up
- Down
- Left
- Right
- Select
- Play
- Rev
- Fwd
- Info
- InstantReplay
- Backspace
- Search
- Enter

Condicionadas al hardware:

| Tecla | Requisito |
|---|---|
| `VolumeUp` `VolumeDown` `VolumeMute` | Roku TV, o player con `supports-audio-volume-control` |
| `PowerOff` `PowerOn` `Power` | `supports-suspend=true`, o `supports-tv-power-control=true` |
| `ChannelUp` `ChannelDown` `InputHDMI1..4` `InputAV1` `InputTuner` | solo Roku TV |
| `DisplayOff` | Roku TV |
| `FindRemote` | `supports-find-remote=true` |

Texto: prefijo `Lit_` más el carácter (`Lit_a`) o su URL-encoding UTF-8
(`Lit_%E2%82%AC` para €). Solo con teclado en pantalla activo.

## Respuestas

`200 OK` = comando **reconocido**. No implica efecto. En un player sin
`suspend`, `keypress/PowerOff` devuelve 200 y no pasa nada. Nunca valides por
código HTTP; valida por estado.

## Límites de firmware

- **Roku OS 14.1+**: `keypress`, `keydown`, `keyup`, `query/icon`,
  `query/tv-channels`, `query/tv-active-channel`, `query/audio-device` exigen
  *Ajustes > Sistema > Ajustes avanzados > Control por apps móviles* = Habilitado.
  Bloqueado devuelve error HTTP.
- **Roku OS 12.0**: se retiró `/search`.
- Consultas de depuración (`query/sgnodes`, `query/registry`, `query/chanperf`,
  `exit-app`…) requieren además modo desarrollador.
- ECP dentro de canales está descontinuado; los canales solo reciben deep links.

## Semántica de `power-mode`

`PowerOn` es el único valor en players. En Roku TV puede aparecer `DisplayOff`
(pantalla apagada, audio vivo), `Headless` y `PowerOff` (con *Inicio rápido de
TV* desactivado, el equipo pierde red y ECP deja de responder).

Consecuencia práctica: en un TV sin *Inicio rápido*, `PowerOff` funciona pero
luego **`PowerOn` por red no llega**. Hay que despertar por CEC desde otro
dispositivo, por IR, o con la app.
