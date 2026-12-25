# Alternativas de energía

## 1. Enchufe inteligente (recomendado)

Corta la corriente de verdad. El Roku arranca solo al volver la energía.

- **Tasmota** (ESP8266/ESP32, local, sin nube):
  `curl "http://$PLUG/cm?cmnd=Power%20Off"`
- **ESPHome**: `POST http://$PLUG/switch/roku/turn_off`
- **Shelly** (Gen2+): `POST http://$PLUG/rpc/Switch.Set?id=0&on=false`
- **Kasa** (local): `kasa --host $PLUG off`

`rokuctl` ya soporta los tres primeros con `plug.type` + `plug.host`.
Ventaja extra: el enchufe te da el estado real, que ECP nunca te va a dar.

## 2. Puente CEC con libcec

Con un adaptador USB-CEC (Pulse-Eight) o una Raspberry Pi con `cec-utils` en el
mismo bus HDMI:

```bash
echo 'standby 0' | cec-client -s -d 1   # apaga la TV
echo 'on 0'      | cec-client -s -d 1   # enciende
```
Útil cuando la TV no coopera con el CEC del Roku, o cuando el player cuelga de
un receptor A/V. Sigue sin apagar el Roku.

## 3. IR

Un emisor IR (Broadlink, ESPHome remote_transmitter, Flirc) replica el botón
del remoto. Sirve para TV y para el Roku si el modelo tiene receptor IR: los
Express y Premiere lo tienen; los Stick y el Ultra con remoto RF, no.

## 4. Home Assistant

# configuration.yaml
roku:
  - host: 192.168.XXX.XXX

Da media_player con las teclas base. Para energía real, combínalo con un
switch del enchufe y automatiza:

automation:
  - alias: Apagar Roku de verdad
    triggers:
      - trigger: state
        entity_id: media_player.roku_22
        to: "off"
        for: "00:00:30"
    actions:
      - action: switch.turn_off
        target: { entity_id: switch.enchufe_roku }

Fragmento listo en contrib/ha-package.yaml.

## 5. Lo que no funciona

    Wake-on-LAN: el firmware no lo implementa. Da igual, el equipo nunca se
    apaga.
    keypress/PowerOff en players: no-op.
    Cortar por HDMI: el pin 18 (+5 V) alimenta solo la lógica de EDID, no el
    SoC.
    Temporizador nativo: Roku no tiene apagado programado. Solo el salvapantillas
    y ahorro de energía (que reduce el brillo y activa el salvapantillas, no
    apaga).

---

## `contrib/zsh-aliases.zsh`

```zsh
# Alias para control rápido de un Roku por ECP.
# Cárgalo desde ~/.zshrc:  source /ruta/a/zsh-aliases.zsh
# Usa comillas simples para que $ROKU_IP se resuelva en ejecución.

export ROKU_IP="${ROKU_IP:-192.168.XXX.XXX}"
export ROKU_PORT="${ROKU_PORT:-8060}"

_roku_key() { curl -s --max-time 3 -X POST -d '' "http://$ROKU_IP:$ROKU_PORT/keypress/$1"; }

alias rup='_roku_key Up'
alias rdown='_roku_key Down'
alias rleft='_roku_key Left'
alias rright='_roku_key Right'
alias rok='_roku_key Select'
alias rhome='_roku_key Home'
alias rback='_roku_key Back'
alias rplay='_roku_key Play'
alias rinfo='_roku_key Info'
alias rpower='_roku_key Power'
alias rpoweron='_roku_key PowerOn'
alias rpoweroff='_roku_key PowerOff'

# Energía con diagnóstico en vez de silencio
rpowerstate() {
  curl -s --max-time 3 "http://$ROKU_IP:$ROKU_PORT/query/device-info" \
    | sed -n 's:.*<\(is-tv\|supports-suspend\|supports-tv-power-control\|power-mode\)>\(.*\)</\1>.*:\1=\2:p'
}

rpowercheck() {
  local s
  s=$(rpowerstate)
  if [[ $s == *"supports-suspend=true"* ]]; then
    _roku_key PowerOff; print "suspendido"
  elif [[ $s == *"supports-tv-power-control=true"* ]]; then
    _roku_key PowerOff; print "TV apagada por CEC; el Roku sigue encendido"
  else
    print "player sin standby ni CEC: PowerOff no hace nada"
  fi
}
