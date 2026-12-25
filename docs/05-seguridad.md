# Seguridad

ECP es **sin autenticación y sin TLS**. Cualquiera en la LAN puede:

- Leer `query/device-info`: número de serie, MAC Wi-Fi, modelo, UDN, versión de
  firmware, zona horaria.
- Enumerar canales instalados con `query/apps` (perfil de gustos del hogar).
- Pulsar teclas, escribir texto, lanzar e instalar canales.
- Abrir fichas de tienda con `install`, lo que puede derivar en instalación.

## Mitigaciones

1. *Control por apps móviles* en **Limitado** o **Deshabilitado** cuando no se
   use. Rompe `rokuctl`, así que documéntalo.
2. Segmentar la IoT en una VLAN sin acceso a la LAN de administración.
3. No exponer el 8060 a internet. Si hace falta, túnel VPN o proxy con auth;
   jamás un port forward desnudo.
4. Revisar `query/apps` de vez en cuando: un canal que no instalaste es señal.
5. En `install`, el `appID` es el único parámetro; un ID manipulado abre fichas
   arbitrarias. No ejecuta código por sí solo, pero combinado con ingeniería
   social sí.

## Lo que ECP no permite

- Ejecutar shell.
- Leer archivos del equipo (salvo `query/registry` y `query/sgnodes` en modo
  desarrollador).
- Cambiar la contraseña de desarrollador ni la configuración de red.

## Modo desarrollador

Habilita el puerto 8085 (consola BrightScript), sideload con digest auth y
captura de pantalla. También amplía la superficie: la consola filtra nombres de
archivo y rutas. Si no desarrollas, mantenlo apagado.
