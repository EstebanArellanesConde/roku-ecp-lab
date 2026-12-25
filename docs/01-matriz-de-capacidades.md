# Matriz de capacidades por modelo

`supports-suspend` es el discriminante real, no la gama. Un Ultra es tan
incapaz de apagarse como un Express: ambos son players.

| Familia | Ejemplos | is-tv | suspend | PowerOff | Power (CEC) | Volumen | Entradas | Apagado real |
|---|---|---|---|---|---|---|---|---|
| Roku TV | TCL S4xx, Hisense A4, Onn 1000, Sharp, JVC, Philips | true | true | suspende | apaga TV | sí | sí | sí (suspend) |
| Streambar / Streambar Pro | 9101X, 9102X | false | false | no-op | CEC | sí (salida propia) | no | solo enchufe |
| Ultra | 4670X, 4800X, 4850X | false | false | no-op | CEC | CEC | no | solo enchufe |
| Streaming Stick 4K / 4K+ | 3820X, 3821X | false | false | no-op | CEC | CEC | no | solo enchufe |
| Express 4K / 4K+ | 3940X, 3941X | false | false | no-op | CEC | CEC | no | solo enchufe |
| Express / Express+ | 3900X, 3910X, 3930X, 3960X | false | false | no-op | CEC variable | CEC variable | no | solo enchufe |
| Premiere / Premiere+ | 3920X, 3921X | false | false | no-op | CEC | CEC | no | solo enchufe |
| Roku 1/2/3/4 | 2400X, 2700X, 4200X, 4400X | false | false | no-op | no | no | no | solo enchufe |

Notas:

- "CEC variable" en Express: depende de firmware y del modelo exacto. El remoto
  simple IR de esos equipos no tiene botón de power, así que el fabricante no
  garantiza la función. Compruébalo en `query/device-info`
  (`supports-tv-power-control`) y en *Ajustes > Sistema > Control de otros
  dispositivos (CEC)*.
- Los Roku TV baratos con `supports-suspend=true` sí responden a `PowerOff`,
  pero pueden tardar varios segundos y consumen más en standby que un player
  apagado por enchufe.
- Ningún Roku soporta Wake-on-LAN. No hace falta: en players el equipo nunca se
  apaga; en TV el despertar es por CEC o IR.
- `supports-find-remote` indica que el equipo acepta `FindRemote`, no que el
  remoto emparejado tenga buzzer.
- Streambar y Streambar Pro responden a volumen porque tienen salida de audio
  propia; el volumen de un Express solo funciona por CEC hacia la TV.

## Cómo se detecta sin adivinar

```bash
curl -s http://$IP:8060/query/device-info \
  | grep -E 'is-tv|supports-suspend|supports-tv-power-control|supports-audio-volume-control'
```

Los dos últimos campos existen desde Roku OS 15.0. Su ausencia no significa
"no soportado": significa firmware viejo. En ese caso hay que probar y observar
*power-mode*.

---

## `docs/02-energia-y-cec.md`

# Energía, suspend y HDMI-CEC

## Qué es "apagar" en cada equipo

En un Roku TV, `PowerOff` entra en standby: el SoC sigue alimentado en bajo
consumo, la pantalla y el sintonizador se apagan. Con *Inicio rápido de TV*
activado, la red sigue viva y `PowerOn` por ECP funciona. Sin *Inicio rápido*,
el equipo corta red y ECP muere.

En un player no hay standby. `supports-suspend=false` significa literalmente
que el firmware no implementa el estado. El equipo consume 2–3 W de forma
permanente: unos 26 kWh/año, alrededor de 4 USD a tarifa residencial típica.
`PowerOff` se acepta y se descarta.

## HDMI-CEC

CEC es un bus de un hilo en el pin 13 del HDMI. Permite que el player le pida a
la TV "apágate". Es la única ruta de energía que tiene un player.

Habilitación, en el Roku: *Ajustes > Sistema > Control de otros dispositivos
(CEC)* → activar **TV Power** y **1-touch play**. En la TV hay que habilitar su
propio CEC, con nombres distintos por marca:

| Marca | Nombre |
|---|---|
| Samsung | Anynet+ |
| LG | SIMPLINK |
| Sony | BRAVIA Sync |
| Panasonic | VIERA Link |
| Philips | EasyLink |
| Toshiba | Regza Link |
| Hisense / TCL | CEC |

Con eso, `keypress/Power` y `keypress/PowerOff` apagan la TV.

Requisitos que Roku documenta para que funcione:

- Cable HDMI de alta velocidad.
- Player conectado **directo** a la TV; barras de sonido y receptores estorban.
- CEC habilitado en la TV y en el Roku.
- `supports-tv-power-control=true`.

## Lo que CEC **no** hace

- No apaga el Roku. El player sigue encendido, en red, consumiendo.
- No enciende la TV si el player está sin corriente. Roku recomienda enchufar el
  player directo a la pared para que `PowerOn` funcione.
- No funciona con un enchufe que corte la corriente al player: si el player no
  tiene energía, tampoco tiene CEC.

## Encender

En players, cualquier tecla (excepto volumen y mute) despierta la TV por
1-touch play si está activo. `rokuctl power on` manda `Home` para eso.

## Apagar de verdad

Solo hay tres rutas: enchufe inteligente, tira de contactos con control, o
cortar a mano. Ver [`07-alternativas-de-energia.md`](07-alternativas-de-energia.md).

El Roku tolera bien el corte seco: no hay sistema de archivos que sincronizar en
escritura crítica. Aun así, evita cortar durante una actualización de firmware
(indicador parpadeando en *Ajustes > Sistema > Actualización del sistema*).
