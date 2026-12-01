# Tangerine 2.0.4 y METATRON 2.3.1 · revisión de código y mejoras

Investigación iniciada el 30 de noviembre de 2026. Objetivo: encontrar mejoras verificables para METATRON. Esta revisión no modifica las aplicaciones ni incorpora código propietario.

## Alcance y método

Se aplicó la skill craft-anything. Su motor MCP no está expuesto en esta sesión y no se encontró su CLI en PATH ni en las rutas consultadas. Se utilizó el recorrido alternativo previsto por la skill: inventario estático de macOS, lectura de los recursos distribuidos, parser de bytecode Java y lectura del fuente de METATRON. No se instalaron motores ni se cambió la configuración de Codex.

Tangerine no se ejecutó. Su Swift nativo se inventarió mediante metadatos, dependencias y literales; no se recuperó el fuente original ni se obtuvo un grafo completo de llamadas nativas. Sí se analizaron los recursos JavaScript legibles y referencias de invocación en su helper Java. Las pruebas de ejecución se hicieron únicamente con la CLI de METATRON y archivos sintéticos.

| Objetivo | Identidad |
| --- | --- |
| Tangerine instalada | 2.0.4, build 11, arm64, mínimo declarado macOS 13; SHA-256 del ejecutable `e94b293414beb3fd0ee155f5a5fe529c60d51e08f01447bd9a4d2915f112072d`. |
| METATRON instalada | 2.3.1, build 10; SHA-256 del ejecutable de app `8977b90afb359a6c380728952999a6844a175608f573796c8125426ac53c5fea`. |
| Fuente de METATRON | Commit `d0ba9ca83fe77b54097f097ddd9e249405eee9f5`. |
| Referencia anterior | Tangerine 2.0.2, build 9; investigación del 27 de octubre. Se conserva por separado. |

Los IDs LOC-* y SHELL-* son etiquetas locales del registro de investigación. No son Evidence IDs devueltos por Craft Anything o REA. Las evidencias brutas, scripts y fixtures están en `Research/craft-2026-11-30`, excluido de Git.

## Qué cambió en la referencia

- El binario de Tangerine cambió. El inventario seleccionado pasó de 78 a 85 entradas de nombres Swift/Objective-C. Aparecen nombres vinculados a SVG/PDF y controles del tutorial; los nombres no prueban que esas rutas estén accesibles o activas.
- `OfficePreview.js` y `PagesWriter.js` conservan exactamente los hashes del análisis anterior. No corresponde anunciar un motor documental nuevo basándose solo en el número de versión.
- Cambió `tangerine-powerpoint.jar`. Dentro de él, `TangerinePowerPoint.class` conserva su hash y `TangerineSpreadsheet.class` cambió.
- En el helper actual se siguió una referencia desde `main` a `streamXlsxToDelimited`. Ese método invoca `XSSFReader`, `XMLReader`, `XSSFSheetXMLHandler` y `DataFormatter`: evidencia estática de una ruta de lectura por eventos y formateo de celdas. No se comprobó la llamada desde el ejecutable Swift ni se midió esa conversión en Tangerine.
- El grupo `PowerPoint/x86_64` que figuraba en la evidencia antigua ya no está en la copia actual; el grupo arm64 contiene unos 51,3 MB lógicos. Son tamaños de archivos, no memoria residente ni velocidad.

Fuente de estos puntos: inventarios y hashes LOC-01/02; parser de invocaciones LOC-03. La página oficial anuncia rueda contextual, Markdown y Float, entre otras funciones: [producto](https://www.tangerineformac.com/). El [press kit](https://www.tangerineformac.com/press) todavía declara versión 1.4, por lo que no se usa como identificación de la app 2.0.4.

## Hallazgos prioritarios en METATRON

### A1 · Conservar metadatos se incumple en «Limitar tamaño»

**Prioridad alta. Reproducido en la CLI instalada.**

Una receta con `preserveMetadata=true`, un único paso `targetSize` y límite de 500 KB recibió un JPEG de 256×128 con comentario EXIF `METATRON_AUDIT_KEEP`. El resultado mantuvo las dimensiones, pero el comentario desapareció. El original conservó su SHA-256.

La causa está en [RecipeExecutor.swift:144](../Sources/MetatronWorkflow/Execution/RecipeExecutor.swift): `fitSize` toma únicamente los píxeles y llama a `Images.write` sin propiedades. El contexto de conservación de metadatos no llega a ese helper. [LOC-04]

**Mejora:** propagar una política de metadatos consistente por cada paso; mantener los campos compatibles y actualizar los que dependen de las dimensiones. Si los metadatos impiden cumplir un límite, explicar el conflicto y permitir elegir, sin descartarlos silenciosamente.

**Aceptación:** JPEG con EXIF/XMP, conservar activado/desactivado, límite alcanzable/no alcanzable y cancelación. Comprobar los campos del resultado y el hash del original.

El paso actualmente produce JPEG y puede retirar transparencia. Simulation ya advierte esa pérdida: no se presenta como un descubrimiento nuevo ni como una promesa de preservar alfa.

### A2 · Excel se exporta por nombre físico de hoja, sin selección

**Prioridad alta. Reproducido con dos libros sintéticos.**

Un XLSX con dos hojas exportó a Markdown solo el contenido de `sheet1.xml`. En un segundo XLSX se invirtió el orden lógico del libro: «Detalle», asociado a sheet2, quedó primero y «Resumen», asociado a sheet1, segundo. METATRON siguió exportando el contenido de sheet1. Ambos originales conservaron su hash.

[DataFiles.swift:216](../Sources/MetatronCore/DataFiles.swift) enumera los archivos de `xl/worksheets`, ordena sus nombres y toma el primero. No resuelve el orden y relaciones del workbook ni ofrece selección de hoja. [LOC-05]

**Mejora:** leer workbook.xml y sus relaciones; permitir hoja activa, primera visible, hoja por nombre o todas. Para varias hojas, generar archivos con nombres reconocibles o un paquete; anunciar las pérdidas de estilos, fórmulas y gráficos según la salida elegida.

**Aceptación:** orden lógico distinto de los nombres físicos, hojas ocultas, nombres Unicode y elección persistida en recetas/CLI. Exportar una hoja no debe presentarse como exportar todo el libro.

### A3 · Las bandejas flotantes cerradas quedan retenidas

**Prioridad alta. Confirmado por lectura de referencias; impacto de RAM no medido.**

[FloatingShelf, FileActions.swift:51](../Sources/Metatron/Workbench/Stores/FileActions.swift) añade cada NSPanel a un array estático, configura `isReleasedWhenClosed=false` y no lo retira al cerrar. Cada nueva apertura crea otra ventana. Ese almacén conserva la ventana y su vista durante la vida de la aplicación. [LOC-06]

**Mejora:** retirar el panel al recibir el cierre, liberar su contenido y gestionar su ciclo de vida con un controlador compartido. La bandeja ya existe: el trabajo es corregir su retención y después mejorar su uso.

**Aceptación:** abrir/cerrar muchas bandejas y verificar mediante referencias débiles o un perfil de memoria que se liberan. Distinguir ventanas intencionalmente abiertas de ventanas cerradas.

### A4 · Validación por propiedades de salida, además de hashes

**Prioridad media-alta. Brecha verificada en código; no se reprodujo una conversión multimedia defectuosa.**

[FileIntegrity.swift:34](../Sources/MetatronWorkflow/Execution/FileIntegrity.swift) comprueba existencia/tamaño y añade decodificación básica para imágenes y PDF. Audio, vídeo y datos caen en el caso genérico. [Media.swift:106](../Sources/MetatronCore/Media.swift) comprueba el estado de exportación, sin cotejar después duración y pistas con el objetivo de la operación. Los hashes detectan cambios del archivo, pero no acreditan que una conversión haya conservado su contenido. [LOC-07]

Los literales de Tangerine mencionan verificaciones de duración/pistas y de imágenes; son indicios estáticos, no una auditoría de todas sus rutas.

**Mejora:** definir resultados esperados por acción: dimensiones, alfa y fotogramas; páginas PDF; duración/pistas en medios; parseabilidad y estructura en tablas. Aplicar tolerancias y excepciones coherentes con la intención: silenciar elimina audio deliberadamente, recortar cambia duración y comprimir puede reducir resolución.

### A5 · Agrupar solicitudes de apertura y descartar callbacks obsoletos

**Prioridad media-alta. Antecedente reproducido en el cierre de la misma versión.**

El [ensayo final](acceptance/FINAL-2026-11-25/README.md) conserva una ráfaga de 31 aperturas con callbacks de más de 30 segundos. Las aperturas secuenciales dieron p95 de preparación de 122,41 ms. Son escenarios distintos; no hay una medición equivalente de Tangerine. [LOC-08]

[RingController.swift:53](../Sources/Metatron/Ring/RingController.swift) vuelve a preparar y ordenar el panel en cada solicitud. La revelación diferida del modelo no comprueba su `presentationID`.

**Mejora:** agrupar solicitudes equivalentes, procesar la más reciente cuando corresponda, vincular callbacks a su generación y evitar trabajo de ventana redundante. Medir primero preparación, cola de eventos y renderizado por separado. El coste de renderizado observado no demuestra por sí solo que todo el retraso provenga del catálogo.

## Evolución que sí aporta valor después de las correcciones

| Mejora | Referencia y situación actual | Criterio de salida |
| --- | --- | --- |
| XLSX/CSV con lectura por eventos | El helper de Tangerine contiene una ruta SAX; METATRON extrae XML y acumula tablas y cadenas. | Medir un libro grande en M1; escribir filas incrementalmente y acotar memoria, celdas y campos. La tabla de cadenas compartidas también necesita límites. |
| Modo de fidelidad documental | En Tangerine hay opciones estáticas preservePages/editable. METATRON exporta PDF a formatos de texto mediante texto atribuido. | Elegir «apariencia» o «editable» con consecuencias claras; probar columnas, imágenes, notas y tablas. No prometer fidelidad universal. |
| Presupuesto de recursos por motor | Hay límites parciales en METATRON —por ejemplo páginas Office y lienzo de PDF largo—, sin un presupuesto común. | Preflight de píxeles, tamaño expandido, páginas, celdas y temporales; errores claros y cancelación segura. Ajustar los valores con mediciones. |
| Catálogo declarativo de capacidades y garantías | METATRON ya comparte catálogo y comprueba compatibilidad; la información de pérdidas/validación está repartida. | Cada acción declara qué acepta, qué cambia, cómo valida y qué opciones de conservación soporta. Mantener pruebas de paridad entre receta, simulación, app y CLI. |

No es necesario añadir otra rueda, Markdown, carpetas favoritas o una bandeja básica: esas capacidades ya existen en METATRON. Las conversiones comunes tampoco requieren un nuevo modelo de lenguaje. Se mantiene la decisión de motores opcionales y firma local; no se propone instalar LibreOffice en esta pasada.

## Seguimiento de implementación

El 1 de diciembre comenzó el primer bloque A1/A3; sus correcciones y pruebas se documentan por separado en [el informe de fiabilidad](acceptance/AUDIT-A1-A3-2026-12-01/README.md). El segundo bloque A2 continúa con [Excel fiable](acceptance/AUDIT-A2-2026-12-01/README.md). El tercer bloque A4/A5 está en [garantías y respuesta contextual](acceptance/AUDIT-A4-A5-2026-12-01/README.md). Los hallazgos anteriores describen la base auditada, no una afirmación de que los fallos continúen en la rama corregida.

## Orden de trabajo recomendado

1. **Corrección de calidad y recursos:** A1 y A3; pruebas pequeñas dirigidas a los defectos, sin cambios de interfaz general.
2. **Excel fiable:** orden lógico, selección y advertencias de hojas de A2; después lectura por eventos y formatos de celda.
3. **Garantías y respuesta:** A4 y A5, con corpus multimedia y aperturas controladas.
4. **Documentos avanzados:** modos de fidelidad y presupuestos medidos, manteniendo los originales.

Durante la revisión inicial no se alteraron la app instalada, los motores, la release ni el código de producción. El seguimiento anterior enlaza las correcciones posteriores. El informe COMPARISON.md conserva su fecha y alcance históricos.
