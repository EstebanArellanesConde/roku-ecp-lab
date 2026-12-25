# roku-ecp-lab

Investigación y herramienta CLI sobre el **External Control Protocol (ECP)** de Roku:
qué se puede hacer, qué *parece* que se puede hacer, y por qué `PowerOff` devuelve
`200 OK` en equipos que jamás se van a apagar.

> ECP es un servicio HTTP en el puerto **8060**, sin autenticación, pensado para
> control por LAN. No es una API con contrato estable: Roku la cambia sin avisar.

## El hallazgo que originó esto

El objetivo es comprender qué operaciones anuncia una interfaz, cuáles tienen un efecto observable y por qué una solicitud de apagado puede recibir una respuesta HTTP favorable sin apagar físicamente el dispositivo.
ECP es una interfaz HTTP de control local cuyo puerto convencional es **8060**. La disponibilidad de operaciones depende, entre otros factores, de la configuración de acceso, el tipo de producto y las capacidades del dispositivo. Consultar siempre la [documentación oficial de ECP](https://developer.roku.com/dev/docs/external-control-api).

> Laboratorio educativo independiente. Los ejemplos están sanitizados o son sintéticos. Las pruebas se limitan a dispositivos propios o expresamente autorizados.

## 1. El hallazgo que originó el proyecto

Durante una prueba manual de energía, la interfaz devolvió una respuesta favorable sin que se confirmara un apagado físico. El siguiente extracto reproduce únicamente los campos no identificables del registro aportado al laboratorio:

```text
Operación evaluada: PowerOff

HTTP/1.1 200 OK
Content-Length: 0
```

Fragmento de capacidades reportadas:

```xml
<is-tv>false</is-tv>
<supports-suspend>false</supports-suspend>
```

El encabezado de software, modelo exacto, nombre del dispositivo, valores de red y demás metadatos fueron omitidos.

**Hallazgo:** un estado HTTP exitoso no demuestra por sí mismo que el dispositivo haya ejecutado una operación ni que haya cambiado su estado físico. Los indicadores sugieren que el equipo evaluado es un reproductor externo sin capacidad de suspensión anunciada, pero no permiten demostrar todas sus opciones de energía.

No se afirma que exista una vulnerabilidad. El resultado tampoco se extrapola a todos los dispositivos Roku.

Véase la [bitácora sanitizada](docs/lab-notes.md).

## 2. Semántica real de energía

La pregunta central es qué significa «apagar» para cada clase de dispositivo.

| Clase conceptual | Pantalla | Reproductor | Consideración |
| --- | --- | --- | --- |
| TV con plataforma integrada | Puede cambiar de estado mediante las funciones soportadas | Integrado en la TV | Apagar la pantalla no equivale necesariamente a desconectar alimentación. |
| Reproductor externo con CEC | La TV puede responder a operaciones compatibles de CEC | Puede continuar alimentado | El efecto en la TV y en el reproductor debe medirse por separado. |
| Reproductor externo sin CEC compatible | Sin efecto confirmado por CEC | Depende de sus propias capacidades | No inferir un apagado por la respuesta HTTP. |

No existe una regla universal deducible únicamente del nombre comercial o de un indicador XML. Los campos reportados por el equipo orientan el análisis; el estado físico es la evidencia decisiva.

- **Energía lógica:** estado informado por el software.
- **Suspensión:** transición a un estado de menor actividad, si está soportada.
- **Pantalla apagada:** estado visual de la TV o monitor.
- **Alimentación eléctrica:** presencia o ausencia de energía física.

Más detalles: [capacidades, energía y HDMI-CEC](docs/energy.md).

## 3. Arquitectura y flujo del laboratorio

```mermaid
flowchart TD
    A[Dispositivo propio identificado]
    B[Descripción del protocolo y capacidades]
    C[Interpretación de capacidades]
    D[Prueba manual autorizada]
    E[Respuesta HTTP]
    F[Estado observado]
    G[Clasificación del resultado]
    H[Registro sanitizado]

    A --> B --> C --> D
    D --> E --> G
    D --> F --> G
    G --> H
```

El flujo separa la identificación del entorno autorizado, la información que anuncia el equipo, la prueba y la verificación del resultado. La documentación pública nunca contiene datos que permitan reconstruir la red de origen.

## 4. Diseño previsto de `rokuctl`

El README original planteaba un cliente CLI dedicado a organizar la interacción con ECP y evitar interpretar una respuesta exitosa como un efecto garantizado.

| Componente previsto | Responsabilidad |
| --- | --- |
| Identificación del entorno | Seleccionar explícitamente el dispositivo propio y autorizado. |
| Información | Interpretar los metadatos pertinentes del servicio. |
| Capacidades | Distinguir funciones anunciadas, desconocidas y no soportadas. |
| Diagnóstico | Separar respuestas HTTP, errores del cliente y observaciones físicas. |
| Interacción de navegación | Documentar las operaciones de control compatibles en el laboratorio propio. |
| Energía | Diferenciar suspensión, pantalla y alimentación; explicar resultados no confirmados. |
| Reportes | Registrar únicamente información sanitizada y resultados reproducibles. |

**Estado actual:** esta versión del repositorio contiene documentación y diseño. La implementación del CLI, integraciones externas y pruebas de compatibilidad son trabajo futuro; no se anuncian como funcionalidad terminada.

La arquitectura debe respetar las restricciones de acceso y uso publicadas por el fabricante. No se pretende automatizar descubrimiento masivo, controlar dispositivos de terceros ni eludir restricciones.

## 5. Instalación y consulta

Este repositorio no requiere dependencias para leer su documentación. Desde su directorio raíz:

```bash
ls -la
git status --short
```

La implementación prevista podrá tener requisitos específicos cuando se incorpore y se valide. No se publica la configuración personal del intérprete de comandos ni del cliente original.

## 6. Configuración y manejo de datos

La configuración de un laboratorio físico debe mantenerse separada del repositorio. Nunca se deben registrar destinos reales, credenciales o identificadores en el código fuente o en las evidencias públicas.

| Categoría de configuración | Tratamiento |
| --- | --- |
| Destino local | Se conserva exclusivamente fuera del repositorio. |
| Puerto del protocolo | Se documenta la convención pública; no una configuración de red personal. |
| Tiempo de espera | Parámetro del diseño, sin afirmar una configuración particular. |
| Capacidades | Solo campos estrictamente necesarios para interpretar un resultado. |
| Integraciones | Diseños conceptuales; credenciales y configuraciones locales excluidas. |

## 7. Alternativas de energía

- **HDMI-CEC:** puede producir cambios en la TV u otros equipos HDMI compatibles; no implica automáticamente un corte eléctrico del reproductor.
- **Enchufe inteligente:** representa una alternativa física para un equipo propio cuando debe interrumpirse voluntariamente su alimentación. Utilizar productos certificados, revisar las recomendaciones del fabricante y evitar cortes durante actualizaciones.
- **Modo de reposo o navegación:** son estados diferentes al apagado eléctrico y no deben etiquetarse como equivalentes.

No se publican configuraciones reales, direcciones, credenciales ni comandos de control de equipos externos.

## 8. Troubleshooting

| Síntoma | Interpretación inicial |
| --- | --- |
| HTTP exitoso, sin efecto visible | Se recibió una respuesta favorable; el efecto no está confirmado. |
| Error o rechazo HTTP | Revisar la documentación y las configuraciones autorizadas del fabricante. No eludir controles. |
| Operación de energía sin cambio observable | Identificar qué estado se está midiendo y qué capacidades se anunciaron. |
| Salida vacía de la terminal | No demuestra que la operación haya tenido éxito. |
| Error del intérprete de comandos | Diferenciar errores locales de errores del servicio. |

Véase [guía de diagnóstico](docs/troubleshooting.md).

## 9. Seguridad y privacidad

ECP proporciona una superficie de interacción local. Su disponibilidad puede variar y algunas operaciones están restringidas por las configuraciones del fabricante.

- Mantener el laboratorio aislado y limitar el acceso a equipos autorizados.
- No exponer servicios de control local a Internet.
- Conservar los registros originales y capturas fuera de Git.
- No publicar direcciones IP, MAC, SSID, hostnames, números de serie, versiones instaladas, credenciales ni nombres amistosos reales.
- Registrar tanto resultados negativos como positivos y no atribuir vulnerabilidades sin evidencia.
- Revisar la identidad registrada en los commits antes de publicar.

## 10. Documentación

| Documento | Contenido |
| --- | --- |
| [Protocolo y arquitectura](docs/protocol.md) | Conceptos de ECP, HTTP, SSDP, UPnP y DIAL. |
| [Bitácora del caso](docs/lab-notes.md) | Hallazgo de energía, evidencia sanitizada, limitaciones. |
| [Energía y capacidades](docs/energy.md) | Matriz conceptual, HDMI-CEC y alternativas. |
| [Troubleshooting](docs/troubleshooting.md) | Método de diagnóstico y clasificación de errores. |
| [Privacidad](docs/privacy.md) | Exclusión de datos y precauciones con Git. |
| [Plantilla de reporte](docs/report-template.md) | Formato reproducible para observaciones. |
| [Ejemplo ficticio](examples/observation.example.md) | Registro de prueba sintético. |

## 11. Roadmap

- [X] Definir el alcance y separar las evidencias privadas.
- [X] Documentar el hallazgo `200 OK` frente a un efecto físico no confirmado.
- [X] Separar las distintas interpretaciones de energía.
- [X] Establecer pruebas controladas sobre dispositivos autorizados o simulaciones.
- [X] Validar capacidades y resultados independientemente de la respuesta HTTP.
- [X] Evaluar el diseño de un cliente CLI limitado al entorno autorizado.
- [ ] Incorporar documentación de compatibilidad cuando existan mediciones verificables.

## Referencias

- [Roku Developer — External Control Protocol](https://developer.roku.com/dev/docs/external-control-api)
- [GitHub Docs — Keeping your email address private](https://docs.github.com/en/account-and-profile/how-tos/email-preferences/setting-your-commit-email-address)
- [GitHub Docs — Removing sensitive data from a repository](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/removing-sensitive-data-from-a-repository)

## Descargo y licencia

Este proyecto es educativo, no está afiliado a Roku y no garantiza la disponibilidad de ninguna operación en un dispositivo concreto. El uso debe respetar las restricciones del fabricante y la autorización del propietario.

Licencia MIT. Véase [LICENSE](LICENSE).
