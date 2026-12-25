# Capacidades, energía y HDMI-CEC

## Matriz conceptual de capacidades

La finalidad de la matriz es interpretar estados, no construir un inventario de modelos o identificar un dispositivo real.

| Aspecto | Interpretación | Evidencia adicional necesaria |
| --- | --- | --- |
| Identificación como TV integrada | Indica la clase reportada por el dispositivo | Documentación del fabricante y configuración. |
| Capacidad de suspensión | Indica si se anuncia una función de suspensión | Observación del estado antes y después. |
| Capacidad de control de energía de TV | Puede indicar compatibilidad con control del televisor | Compatibilidad y configuración HDMI-CEC. |
| Estado lógico de energía | Describe un estado informado por el software | Verificar si coincide con el estado físico. |
| Alimentación eléctrica | Presencia o ausencia de corriente | Indicador físico o medición independiente. |

No se presupone que campos faltantes equivalgan a falsos. Tampoco se utiliza el modelo comercial ni el firmware exacto como sustituto de una medición de capacidades.

## Energía y HDMI-CEC

HDMI-CEC permite que ciertos dispositivos HDMI compatibles intercambien mensajes de control. Una TV puede cambiar su estado sin que el reproductor externo deje de recibir energía.

Por tanto, distinguir:

1. Salir de una aplicación.
2. Cambiar el estado de reproducción.
3. Apagar la pantalla de la TV.
4. Suspender el equipo, si es compatible.
5. Interrumpir físicamente su alimentación.

En la prueba documentada no se confirmó el estado físico a partir de la respuesta HTTP. El comportamiento de otros equipos queda fuera de las conclusiones.

## Alternativas

Una interrupción física autorizada de alimentación mediante un equipo eléctrico adecuado puede apagar un reproductor externo sin depender de su interfaz de software. Deben respetarse las recomendaciones del fabricante, evitar interrupciones durante actualizaciones y utilizar dispositivos certificados. No se incluyen integraciones, credenciales ni detalles de la infraestructura real.

La documentación no equipara un cambio de estado de la TV con un apagado del reproductor.
