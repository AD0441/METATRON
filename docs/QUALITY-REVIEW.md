# Revisión de calidad de METATRON

**Fecha:** 2 de diciembre de 2026. **Base:** `4b75e3ede27b20a490d59fa167d2afea58b8e25d` (2.3.2 build 12). **Código de la candidata:** `ead5c480466ec333c7827bbc482e00385861d595` (2.3.3 build 13).

Se aplicó `code-review-and-quality`: contexto, lectura de pruebas antes de implementar, revisión de corrección, legibilidad, arquitectura, seguridad y rendimiento; reproducción de fallos, correcciones pequeñas y verificación. Se trabajó sobre clones limpios separados; el original contiene materiales de marketing ajenos a esta revisión y no se modificó. No hubo pushes ni operaciones de publicación. Las revisiones secundarias de lógica/arquitectura y de seguridad/Workflow fueron de solo lectura y usaron modelos distintos del implementador.

## Hallazgos y correcciones

Todos los siguientes defectos existían en la base, salvo los límites de aislamiento que se reforzaron al crear la candidata. No se atribuyen a una supuesta regresión de terceros.

| ID | Severidad | Problema y resultado corregido | Evidencia |
| --- | --- | --- | --- |
| Q01 | Critical | El primer éxito de un lote contextual podía enviar todos los originales a Papelera, incluidos los pendientes. Se reutiliza la finalización agregada de WorkspaceStore: una sola notificación final y limpieza solo tras éxito completo. Ante fallo parcial o cancelación se conservan todos los originales; las salidas exitosas siguen en Actividad. | ActionRunnerBatchTests; `070b2ae` reproduce ocho fallos; `batch-after.log`, suite final y prueba de cancelación. |
| Q02 | Critical | Una receta JSON podía seleccionar un ejecutable local mediante documentEnginePath. Ese campo ya no se importa ni exporta: solo permanece en memoria desde Ajustes, entorno local explícito o --engine-path. | RecipeTrustTests y prueba del CLI empaquetado: un campo no confiable no reemplaza el motor local del entorno; la ruta explícita continúa funcionando. |
| Q03 | Required | Imágenes, PDF, paquetes documentales y medios homónimos compartían temporales, con sobrescritura o fallo al publicar. Cada salida usa el planificador canónico de nombres. | BatchOutputNamesTests (cinco acciones), MediaValidationTests (recorte, mono y normalización), imágenes reales de 1600×1200 y 400×300 en el CLI empaquetado. |
| Q04 | Required | Deshacer podía asociar una ubicación en Papelera con el original equivocado cuando otro envío a Papelera fallaba. Se guardan parejas explícitas. Los conflictos al restaurar ya no se silencian ni sobrescriben archivos. | OriginalTrashTests; `72c0cc6` reproduce el error silenciado; prueba de identidad y conflicto con ambos contenidos conservados. |
| Q05 | Required | Mover y deshacer podían competir por last-move.json y perder el último registro. Un coordinador por workspace protege la operación hasta terminar su escritura o borrado. | FileMoveHistoryTests con Undo suspendido y otro movimiento; mutación de la guarda rechazada. |
| Q06 | Required | Un enlace simbólico colgante se consideraba nombre libre. La publicación fallaba aunque hubiera un sufijo disponible. Se detecta la entrada ocupada, se conserva y se elige otro nombre. Se mantienen también nombres de carpetas con puntos. | Prueba de enlace colgante y carpetas report.v1/report.tar; pruebas de planificación y publicación. |
| Q07 | Required | Dos archivos homónimos quedaban como un solo miembro ZIP; un nombre con guion se interpretaba como opción. Se reservan todos los nombres, se renombran solo duplicados y se usa ./nombre. Las entradas únicas no se copian innecesariamente. | ArchiveBatchTests y comprobación del ZIP empaquetado con los dos hashes de entrada. |
| Q08 | Required | Audio dentro de una selección mixta con documentos no quedaba protegido al transcribir. La política de limpieza ahora excluye cada grabación en TXT/Markdown. | OriginalTrashTests parametrizado en TXT y MD. |
| Q09 | Required | --data-dir no aislaba lease, preferencias, migración ni reinicio. Un contexto único los separa; rechaza rutas del perfil estable y aliases antes de iniciar servicios. Reset conserva el perfil y relanza después de drenar trabajos y liberar el lease. | AppProfileTests, verificación del bundle y comprobación del perfil separado. |

La segunda revisión detectó una regresión durante la corrección de nombres de carpetas acabadas en .tar; se corrigió y se agregó al caso parametrizado. También detectó copiado innecesario de directorios únicos al construir ZIP con duplicados; se conserva su ruta original. Un supuesto ciclo de vigilancia por diferencias de mayúsculas se descartó tras una sonda de Foundation, por lo que no se alteró esa guarda.

## Cinco ejes

- **Corrección:** pruebas sobre resultados, conservación de originales, finalización/cancelación y recuperación; los fallos de nombres y recetas se reprodujeron antes de corregir.
- **Legibilidad:** limpieza por archivo explícita, parejas original/Papelera y una sola finalización del lote; no se mezclaron cambios visuales generales con las reparaciones.
- **Arquitectura:** se reutiliza la ejecución agregada, un solo planificador de nombres y un contexto de perfil; mover y deshacer tienen un propietario común. No se añadieron dependencias externas.
- **Seguridad:** recetas transferibles no autorizan ejecutables, se mantienen las entradas ocupadas y el perfil de revisión no puede apuntar al estable. Los nombres ZIP no se pasan como opciones.
- **Rendimiento:** desaparece el recuento repetido de todos los originales y la finalización visual por cada archivo. El ZIP prepara alias solo para duplicados, conservando rutas de entradas únicas. No se presenta esta revisión como un nuevo ensayo prolongado de memoria.

## Verificación registrada

| Comprobación | Resultado |
| --- | --- |
| Base limpia 4b75e3e | 50 XCTest + 145 Swift Testing = 195 funciones; sin fallos. |
| Regresiones antes de corregir, dbc2e1c | Cinco funciones con diez incidencias, incluidos cinco casos homónimos y la ruta ejecutable importada. |
| Lote antes de corregir, 070b2ae | Una función parametrizada con ocho incidencias; no se usó la Papelera real. |
| ZIP antes de corregir, 77d309d | Tres funciones que reproducen pérdida de miembros o nombres inválidamente interpretados. |
| Mutación 88147e3 | Se invirtió la guarda de Undo. FileMoveHistoryTests falló; se restauró el archivo desde copia y se volvió al código correcto. No es una puntuación global de mutación. |
| Código final limpio ead5c48 | 50 XCTest + 165 Swift Testing = **215 funciones**, cero fallos y cero omisiones. |
| Release optimizada | **37 funciones** en diez suites, sin fallos. |
| Paquete real | Compilación Xcode correcta y verify_package.sh: firma, arquitectura, recursos, metadatos del bundle normal, CSV/Markdown, hojas XLSX, audio 16 kHz, vigilancia y Ctrl+C. |
| Bundle de revisión | Identidad local.metatron.review, flag de perfil aislado, firma/ZIP estrictos; sin servicios, asociaciones ni registro de Atajos. |
| CLI de la candidata | CSV→Markdown, dos imágenes homónimas con dimensiones distintas, ZIP con todos los hashes y confianza de rutas de motores verificados. |
| Apple Speech local | Voz sintética Paulina y es-CL ya instalados: TXT/Markdown y cancelación correctos; sin descarga de modelos. |

Los logs completos, resultados del CLI y comprobaciones de proceso se encuentran en esta carpeta. Las funciones parametrizadas cuentan una vez; sus casos se detallan en los logs. En una ejecución intermedia se corrigió la preparación de un directorio de prueba de movimientos inexistente; el resultado final corresponde al fixture correcto. Los cambios se probaron fuera de Escritorio/iCloud sobre el mismo código versionado para evitar coordinación de archivos.

## Límites y siguiente validación

La herramienta visual no arranca por la configuración de una raíz de trabajo con symlink en su sandbox. No se alteró esa configuración ni se sustituyó el control visual por automatización oculta. Por tanto, ventanas, seis presentaciones, Escape y menús necesitan revisión manual de esta candidata. Los tests de AppKit comprueban coordinación y propiedad, no píxeles o accesibilidad de SwiftUI.

La candidata no registra Finder, asociaciones, inicio de sesión ni Atajos, para no interferir con la instalada. Las integraciones nativas de Atajos y notarización siguen condicionadas a una identidad Apple; se mantiene la decisión de firma local. Transferencia entre dos dispositivos, versiones anteriores de macOS y un corpus amplio de documentos y audios reales conservan sus límites previos. La transcripción es automática y requiere revisar nombres y cifras; las verificaciones multimedia no decodifican todo el contenido ni certifican fidelidad perceptual.

**Dictamen técnico:** reparaciones comprobadas y candidata preparada para validación manual separada. **No promover todavía** a Aplicaciones/GitHub hasta completar esa comprobación, según la solicitud de mantenerla aparte. No se declara que todo formato o integración esté certificado universalmente.

## Comprobación final del artefacto

El CLI empaquetado conservó dos imágenes homónimas con dimensiones 1600×1200 y 400×300 y todos sus bytes dentro del ZIP. Una receta con un ejecutable embebido no reemplazó el motor confiable del entorno; --engine-path explícito siguió funcionando. La voz sintética local produjo TXT/Markdown y se canceló sin alterar el audio.

La candidata arrancó con identidad local.metatron.review y perfil propio. Una segunda apertura dejó el mismo PID único; cinco solicitudes explícitas llegaron en dos entregas (2 + 3). El extremo medido es recepción/preparación, no pantalla: preparación inicial del Cubo 301,17 ms, reutilización 1,38 ms. En una observación de 2 s, la CPU acumulada quedó en 1,38 s y el RSS pasó de 80.720 a 71.040 KiB. Es una muestra corta, no un ensayo prolongado ni una comparación universal de rendimiento.

Los hashes del ejecutable y CLI de Aplicaciones y del workspace estable permanecieron iguales. Las asociaciones de archivos y servicios de la candidata están ausentes; no se publicaron cambios remotos.

Se reprodujo un problema del directorio coordinado: la app adquiría com.apple.FinderInfo al abrirla y la firma estricta rechazaba esos metadatos, aunque el ZIP limpio era válido. Se conservó un respaldo y se extrajo el mismo ZIP a una carpeta local independiente de Soporte de aplicaciones. CODEX mantiene accesos a esa app y a su Perfil; firma y código se verificaron después de arrancar. No se retiraron cuarentena, procedencia ni atributos del sistema, ni se modificó la configuración de Codex. El script de revisión reproduce esa ubicación local para futuras candidatas.

## Promoción autorizada

El 2 de diciembre de 2026 el usuario autorizó actualizar Aplicaciones y GitHub, retirar la candidata y mantener las dos últimas versiones en CODEX. Se genera el bundle normal, conservando la evidencia y los límites visuales anteriores; no se interpreta esa autorización como una nueva prueba visual.

## Paquete normal de promoción · build 14

La comprobación en GitHub reprodujo un alias de perfil con destino todavía inexistente en una instalación limpia. Se añadió una regresión específica y el control de cada componente del enlace. El código `c8c8786` pasó localmente **50 XCTest + 166 Swift Testing = 216 funciones**, y **38 dirigidas en release**, sin fallos ni omisiones. El paquete normal conserva identidad `local.metatron.app`; se verificaron firma estricta, tres App Intents declarados, CLI, hojas XLSX, audio de 16 kHz y vigilancia con Ctrl+C. La evidencia de la candidata build 13 anterior conserva sus recuentos históricos.
