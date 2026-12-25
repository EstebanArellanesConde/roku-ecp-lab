# Descubrimiento SSDP

Roku se anuncia por SSDP. Es más limpio que escanear la subred con `nmap` y no
depende de la tabla ARP.

## M-SEARCH

Multicast a `239.255.255.250:1900`:
M-SEARCH * HTTP/1.1
HOST: 239.255.255.250:1900
MAN: "ssdp:discover"
MX: 2
ST: roku:ecp

Cada equipo responde `200 OK` con cabeceras `LOCATION`, `USN`, `ST`, `SERVER`.
`LOCATION` apunta a un `device-desc.xml` con `friendlyName`, `modelName`,
`modelNumber`, `serialNumber` y `UDN`.

`rokuctl discover` hace exactamente eso: M-SEARCH, deduplica por `LOCATION`, lee
el descriptor y emite TSV. Nada de escritura.

## Filtro equivalente con nmap

```bash
nmap -sn 192.168.0.0/24
```

El OUI D4:E2:2F es de Roku. Ojo: muchos equipos Roku usan MAC aleatoria
para la interfaz Wi-Fi (42:3F:8C, 4E:B9:EA, 02:10:18… son localmente
administradas). Por eso en el caso del 3930MX la MAC no delataba el modelo y
nmap marcaba "Unknown". SSDP sí lo identifica.

### Identidad estable

UDN (uuid:...) es estable entre reinicios; la IP no. Si vas a automatizar,
guarda el UDN y resuelve por SSDP en cada ejecución en vez de fijar la IP en
un alias.

---

# Troubleshooting

## `200 OK` y no pasa nada

Causa más frecuente: el equipo es un player (`supports-suspend=false`) y
`PowerOff` no tiene dónde aplicarse. Comprueba `is-tv` y `supports-suspend`.
No es un fallo; es la arquitectura del producto.

## HTTP 403 o error en `keypress`

*Control por apps móviles* está en Deshabilitado o Limitado. Ruta: *Ajustes >
Sistema > Ajustes avanzados > Control por apps móviles* → Habilitado. Obligatorio
desde Roku OS 14.1.

## `keypress` funciona, `Power` no

CEC deshabilitado en el Roku, en la TV, o ambos. Ver `02-energia-y-cec.md`.
Comprueba también que el player esté directo a la TV y con cable de alta
velocidad.

## El alias apunta a otro equipo

Con `alias roff="curl ... $ROKU_IP ..."` y comillas dobles, `$ROKU_IP` se
expande al definir el alias y queda fijo. Si cambias la variable después, el
alias sigue con el valor viejo. Usa comillas simples y expansión en tiempo de
ejecución, o mejor una función:

```zsh
roku() { curl -s --max-time 3 -X POST "http://${ROKU_IP}:8060/keypress/$1"; }
```

### Varios Rokus en la LAN

nmap los lista todos. Define ROKU_HOST por equipo o guarda un UDN por
habitación y resuelve por SSDP. rokuctl sin -d falla a propósito si hay más
de uno.

### Comandos que no existen

Shutdown, Shutoff, shutoff no están en ECP. Los válidos son PowerOff,
PowerOn y Power. DisplayOff existe solo en Roku TV.

### El equipo desapareció de la red tras PowerOff

Si es un Roku TV sin Inicio rápido de TV. Está apagado de verdad. Enciéndelo por
CEC desde otro equipo, por IR o con la app; luego activa Inicio rápido si
quieres recuperar el control por red.
