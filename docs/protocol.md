# Protocolo y arquitectura

## Modelo conceptual

```mermaid
flowchart LR
    U[Cliente local autorizado]
    D[Dispositivo multimedia propio]
    S[Descripción de servicios]
    O[Observaciones anonimizadas]
    U -->|Interfaz local HTTP| D
    D -->|Metadatos del servicio| S
    U -.->|Registro manual| O
    S -.->|Resumen sin identificadores| O
```

| Concepto | Función |
| --- | --- |
| ECP | Interfaz de control local expuesta por determinados dispositivos Roku. |
| HTTP | Transporte de solicitudes y respuestas de la interfaz. |
| SSDP | Mecanismo de descubrimiento de servicios en redes locales; no se realizan barridos en este proyecto. |
| UPnP | Modelo de descripción e identificación de dispositivos y servicios. |
| DIAL | Mecanismo relacionado con el descubrimiento y la interacción con aplicaciones multimedia. |
| HDMI-CEC | Comunicación de control entre equipos HDMI compatibles; es independiente de la interfaz ECP. |

Una descripción de servicios puede incluir datos sobre el dispositivo, las funciones anunciadas y otros atributos. La presencia de estos campos no confirma por sí misma que todas las funciones estén disponibles, sean compatibles o estén autorizadas.

## Solicitudes y respuestas

En una interfaz HTTP conviene distinguir entre conexión establecida, respuesta del servicio y efecto observado en el dispositivo. Una respuesta HTTP favorable no demuestra por sí sola que una operación haya producido el efecto físico esperado. Una salida vacía tampoco prueba éxito ni fracaso.

La configuración de control local, el tipo de dispositivo y el software pueden afectar las operaciones aceptadas. Se debe consultar la documentación oficial aplicable y respetar los controles de acceso. La interfaz no debe exponerse a Internet.

## Energía

Los estados de reproducción, pantalla, suspensión y alimentación eléctrica no son equivalentes. Un reproductor externo puede mantener actividad aunque la pantalla esté apagada. No se concluye que una orden de navegación permita cortar la alimentación del equipo.

Los resultados se documentan como observados, no confirmados o no evaluados; nunca se extrapolan a otros equipos sin evidencia.

Referencia: [documentación oficial de ECP](https://developer.roku.com/dev/docs/external-control-api).
