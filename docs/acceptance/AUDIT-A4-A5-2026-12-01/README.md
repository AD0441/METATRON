# Paso 3 · garantías y respuesta contextual

**1 de diciembre de 2026 · base `6754c59` · candidata 2.3.2 build 12.**

## A4 · comprobaciones según intención

`MediaValidation` inspecciona duración, pistas y geometría de presentación mediante AVFoundation, con lectura de una muestra inicial; usa ffprobe local cuando el formato lo necesita. `MediaExpectation` expresa el resultado esperado y se conecta a conversiones nativas/FFmpeg, silenciar, comprimir, recortar, unir, normalizar y mono. Al fallar la comprobación, la receta retira sus temporales y no publica el resultado.

Los tests generan audio PCM de 16/44,1/48 kHz y vídeo H.264 con/sin audio. Verifican audio nativo, silencio, recorte, unión y rechazo de resultados que pierden duración/pistas o cambian geometría. Las expectativas de mono se prueban por contrato; no se presenta como ensayo perceptual de normalización. Se descubrió y reprodujo un fallo de bitrate AAC fijo a 16 kHz; Core Audio elige ahora una tasa compatible.

Imágenes comprueban dimensiones después de codificar; PDF generado desde imágenes exige las páginas esperadas. La validación de publicación rechaza bytes no multimedia y datos estructurados dañados. Una tabla vacía válida, comillas duplicadas y JSON vacío siguen admitidos.

## A5 · eventos y generaciones

Las solicitudes Open With se agrupan en una ventana fija de 40 ms, sin reiniciar indefinidamente el temporizador. Conservan orden y todos los archivos distintos. La prueba determinista introduce 31 lotes idénticos de 50 archivos y uno distinto: una entrega de 51 archivos y 32 solicitudes. Cancelar invalida el callback pendiente sin consumir el siguiente lote.

Se vuelve a calcular el catálogo para detectar cambios; cuando sigue idéntico y la presentación radial está visible en el mismo punto, tamaño y estilo, se conserva el estado en lugar de publicar de nuevo todos sus valores. El marco y las restricciones de vidrio no se reconstruyen si la geometría no cambió. Cada callback diferido, progreso y cierre comprueba su generación.

La primera candidata (build 11) conservaba el atasco: 31 envíos produjeron una primera entrega y otra de 30 solicitudes unos 161 s después. Un muestreo nativo situó el trabajo en `SwiftUI.AppWindowsController.activateWindowForExternalEvent` y layout de la ventana principal, antes de nuestro delegado. La build 12 excluye las escenas de trabajo y Ajustes del enrutamiento automático de eventos; `AppDelegate` conserva la apertura de archivos. Se usan los modificadores documentados de [escena](https://developer.apple.com/documentation/swiftui/scene/handlesexternalevents(matching:)) y [vista](https://developer.apple.com/documentation/swiftui/view/handlesexternalevents(preferring:allowing:)); no se sustituye el delegado de SwiftUI ni se interceptan Apple Events privados.

Los tests son de lógica/coordinación y no automatizan vistas SwiftUI. La comprobación nativa siguiente no equivale a una inspección visual de los seis modos ni mide latencia de compositor.

## Pruebas y distribución

- Suite debug: 50 XCTest + 145 Swift Testing = 195 funciones, cero fallos y omisiones en la ejecución final previa al paquete.
- Release: 13 funciones dirigidas a medios, datos y coordinación; parámetros adicionales para frecuencias, errores y estructura.
- ZIP: firma estricta, arquitectura, recursos, App Intents, Excel por hojas, audio 16 kHz → M4A → WAV, hashes, carpetas vigiladas e interrupción.

Resultados y huellas completos en [results.json](results.json); resúmenes de [debug](debug-tests.txt) y [release](release-tests.txt). La app instalada coincide en hash con el ZIP verificado. Se conservó la copia privada de recuperación de 2.3.1 build 10.

## Aperturas de la copia instalada

Fixture: 50 copias de un PNG sintético de 1600×1200, 51.011 bytes por copia. Las solicitudes usan `open -a /Applications/METATRON.app` con las 50 rutas; recepción y preparación se leen de los logs nativos `context-timing` del PID. La ráfaga lanza 31 procesos productores concurrentes; la secuencia espera cada productor y deja 150 ms entre envíos. p95 por rango más cercano; el tiempo total usa reloj de pared desde el inicio del productor hasta el último log de presentación.

| Escenario | Envíos / recibidos | Entregas agrupadas | Preparación p50 / p95 | Inicio → última presentación |
| --- | ---: | ---: | ---: | ---: |
| Primera apertura | 1 / 1 | 1 | 236,30 / 236,30 ms | 0,702 s |
| Ráfaga | 31 / 31 | 14 | 35,90 / 62,19 ms | 1,848 s |
| Secuenciales | 10 / 10 | 10 | 64,79 / 75,47 ms | 3,337 s |

La comprobación por polling acabó la ráfaga en 2,689 s; no se confunde ese intervalo con la duración medida por los logs. Se ejecutó `open -n` y quedó un solo proceso, el mismo PID. Una observación posterior de 2 s mantuvo CPU acumulada en 4,82 s y RSS en 50.512 KiB; es un control corto de reposo, no un nuevo ensayo de treinta minutos.

Las 12 recetas y la biblioteca se conservaron. El perfil tenía retención de **7 días**: de 13 registros se mantuvieron los 2 aún vigentes y se retiraron los 11 vencidos conforme al ajuste existente. La copia privada previa conserva los 13; no se suben a GitHub sus rutas ni contenido. No se afirma conservación ilimitada de Actividad cuando el usuario eligió caducidad.

## Alcance

La comprobación de medios acredita propiedades, presencia de pistas y una muestra inicial, no la decodificación completa ni la conservación de cada pista alternativa. La comparación geométrica admite 2 px; al comprimir exige dimensiones no mayores y diferencia de proporción ≤0,03. La duración admite un error máximo de `max(0.1, min(0.5, duración * 0.02))` segundos. JSON/PLIST se vuelven a analizar; la comprobación de tablas es básica, no un validador universal de dialectos.

Los límites de firma, Atajos, compatibilidad y fidelidad se mantienen en [las notas 2.3.2](../../RELEASE-2.3.2.md). La revisión está dirigida a los cambios y dudas abiertas; no se repite como nuevo el ensayo de treinta minutos de la versión anterior.

## Incidencia de CI y entorno

El primer trabajo remoto (`46745389068`, macOS 26 ARM, Swift 6.3.3) compiló y completó los 50 XCTest; Swift Testing inició casos sin registrar finalizaciones y agotó 30 min. Un trabajo duplicado no obtuvo runner. Se conserva esta incidencia; no es un resultado correcto de la suite remota. El diagnóstico ARM posterior se identifica como `46765080421`.

La CI ahora aísla primero `FloatingShelfTests`, ejecuta toda la suite sin paralelismo y captura procesos/stacks tras 90 s sin salida, conservando los diagnósticos aunque falle. No omite casos ni convierte errores en éxito. Los pushes de ramas con PR ya no duplican el trabajo. El runner habitual pasa a `macos-26-intel`, manteniendo la validación arm64 del paquete en el M1 local, por la falta de capacidad observada en ARM alojado.

Se encontró además una selección local incoherente de herramientas: el compilador era Xcode pero SwiftPM usó el SDK de CLT, sin el plugin de macros SwiftUI. Los scripts fijan ahora `SDKROOT` desde el mismo `xcrun`. Con el SDK correcto, la suite local secuencial completó 50 XCTest + 145 Swift Testing sin fallos; el límite de inactividad se probó con un proceso que termina y otro que se detiene, incluida una salida grande. Estas correcciones son de infraestructura; los binarios instalados siguen siendo los del ZIP ya verificado, compilado con el SDK de Xcode.
