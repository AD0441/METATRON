# Ayuda de METATRON

La ayuda funciona sin conexión. Varias pantallas conservan etiquetas en español aunque elijas English: las guías usan el texto que verás. Para cambiar el idioma: Ajustes → General → Idioma; elige Español o English.

[CSV de demostración / Demo CSV](../../Sources/Metatron/Help/HelpContent/demostracion.csv)

**Primeros pasos**

- [Conseguir tu primer resultado](#start)

**Cómo se usa**

- [Convertir archivos y revisar la salida](#convert)
- [Elegir carpeta de salida y comprobantes](#saving)
- [Usar el Cubo, la ruleta y el menú superior](#context)
- [Crear y reutilizar una receta](#recipes)
- [Preparar imágenes, comprimir y anotar](#images)
- [Extraer texto y preparar documentos](#documents)
- [Convertir hojas de Excel y tablas](#spreadsheets)
- [Transcribir audio a texto o Markdown](#audio)
- [Mover archivos a carpetas favoritas](#organize)
- [Procesar archivos nuevos de una carpeta](#automation)
- [Revisar trabajos, cancelar y deshacer](#activity)
- [Comparar dos PDF](#compare)
- [Buscar dentro de documentos](#library)
- [Pedir una sugerencia al asistente local](#assistant)
- [Compartir un resultado o enviarlo por LAN](#sharing)
- [Convertir vídeo o extraer audio](#media)
- [Crear un ZIP o extraer un archivo](#archives)

**Problemas frecuentes**

- [Resolver problemas frecuentes](#troubleshooting)

**Datos y requisitos**

- [Datos, formatos, permisos y motores](#requirements)

**Glosario**

- [Entender términos y resultados](#glossary)

<a id="start"></a>

## Conseguir tu primer resultado

METATRON convierte y transforma archivos, ejecuta recetas de varios pasos y permite mover archivos a carpetas guardadas. Empieza con una tabla pequeña; no necesitas usar la rueda ni instalar motores adicionales.

<a id="start--first-result"></a>

### De un CSV a Markdown

1. Pulsa **Guardar CSV de ejemplo…** en esta ayuda. Guarda **demostracion.csv** en una carpeta de prueba que puedas encontrar, por ejemplo Documentos/Prueba METATRON. Contiene dos cursos ficticios: Fisica, 24; Quimica, 18.

2. Abre la ventana principal. Si solo ves el icono superior de METATRON, haz clic en él y elige **Abrir METATRON**. En la barra lateral entra a **Convertir**. Si ya hay archivos preparados, pulsa **Quitar todos** antes de añadir el CSV: las selecciones se acumulan.

3. Pulsa **Elegir archivos…** y selecciona demostracion.csv. En **Qué quieres hacer**, abre el selector de receta y elige **Documento a Markdown**.

4. Revisa **Destino**. Si quieres cambiarlo, pulsa **Cambiar…** y sigue [Elegir dónde guardar](#saving). La carpeta indicada en una receta tiene prioridad sobre Ajustes.

5. Pulsa **Simular**. Revisa la ruta en **Simulación · sin modificar archivos**. La simulación no genera el archivo ni predice su peso final.

6. Pulsa **Ejecutar receta**. Entra a **Actividad**; al completar, pulsa **Mostrar resultados**. Abre el archivo .md con un editor de texto y comprueba que aparecen Fisica, Quimica, 24 y 18.

<a id="start--result"></a>

### Qué deberías obtener

Con los ajustes iniciales, obtendrás **demostracion-metatron.md** junto al CSV. Un nombre ocupado recibe un número. Puede aparecer también metatron-<UUID>.json si está activado el comprobante. El CSV se conserva en este flujo. [Markdown](#glossary--markdown), [comprobante](#glossary--receipt) y [salida verificada](#glossary--verification) se explican en el glosario.

<a id="start--find-help"></a>

### Volver a encontrar instrucciones

Abre **Ayuda de METATRON** en el menú **Ayuda** de macOS o en el menú del icono superior. El botón de signo de interrogación de la barra abre la guía de la pantalla actual; Ajustes tiene otro junto al título. Usa **Buscar en la ayuda**: puedes escribir un formato, una etiqueta o un síntoma, como JSON, Simular o audio. Los enlaces de la ayuda abren otros temas y términos. Si eliges un idioma distinto de español o inglés, la ayuda se muestra en inglés.

<a id="convert"></a>

## Convertir archivos y revisar la salida

Prepara archivos en Convertir y elige una acción rápida o una receta. Las opciones se filtran según la selección y los pasos anteriores.

<a id="convert--steps"></a>

### Convertir con una receta

1. En **Convertir**, pulsa **Elegir archivos…** o **Añadir archivos** (⌘O). Puedes arrastrar archivos desde Finder. **Quitar todos** limpia la selección, no borra los archivos.

2. Elige una receta compatible en **Qué quieres hacer**. Para nuestro CSV, usa **Documento a Markdown**; para imágenes, **Preparar para la web** ajusta a 1600 px, quita metadatos y convierte a WebP.

3. Revisa los pasos y **Destino**. **Editar esta receta** abre su configuración. Activa **Copiar resultado al terminar** si quieres copiar el primer resultado al portapapeles.

4. Pulsa **Simular** (⇧⌘R) y revisa las advertencias. Luego pulsa **Ejecutar receta** (⌘↩). Abre **Actividad** para ver el progreso, los errores y **Mostrar resultados**.

<a id="convert--quick"></a>

### Hacer una sola operación

Con archivos preparados, abre **Conversión o herramienta rápida** y elige un formato, por ejemplo **Markdown**, o una herramienta. También puedes pulsar **Acciones** o ⌘K para abrir la presentación contextual. El menú rápido y la rueda no son el editor de recetas. [Ver presentaciones y gestos](#context).

<a id="convert--result"></a>

### Interpretar el resultado

Actividad muestra duración en segundos, peso de entrada/salida y cantidad de resultados; un comprobante puede contarse como resultado adicional. **Salida verificada** comprueba aspectos de lectura, estructura e integridad, no fidelidad visual. Abre el documento, imagen o audio antes de compartirlo. Un lote puede tener trabajos correctos y fallidos; revisa cada fila. [Recuperación y cancelación](#activity).

<a id="convert--clipboard"></a>

### Añadir archivos desde el portapapeles

**Portapapeles** o **Añadir del portapapeles** (⇧⌘V) acepta archivos copiados en Finder o una imagen; no texto arbitrario. Una imagen se guarda como TIFF en Clipboard/Captura-<identificador>.tiff dentro del perfil local. **Restaurar portapapeles** solo funciona si METATRON guardó un contenido anterior al copiar un resultado.

<a id="saving"></a>

## Elegir carpeta de salida y comprobantes

Puedes guardar junto al original, en una subcarpeta o en una carpeta elegida. El comprobante JSON es opcional.

<a id="saving--steps"></a>

### Configurar el destino general

1. Abre **Ajustes… → Guardado**. Desde Convertir también puedes usar **Destino → Cambiar…**.

2. En **Guardar resultados**, elige **Junto al original**, **En una subcarpeta** o **En una carpeta que yo elija**. Para subcarpeta, indica **Nombre de la subcarpeta** (por defecto METATRON); para carpeta fija, usa **Elegir…**.

3. En **Comprobante de conversión**, activa o desactiva **Guardar comprobante JSON junto al resultado**. El cambio se guarda automáticamente.

4. Vuelve a Convertir. Revisa **Destino** y ejecuta **Simular** otra vez antes de convertir.

<a id="saving--priority"></a>

### Si una receta guarda en otra carpeta

En **Recetas → Salida → Carpeta**, una carpeta elegida expresamente tiene prioridad sobre el destino general. Pulsa **Restablecer** allí para volver a usar Ajustes. Si la carpeta no permite escritura o el disco está lleno, el trabajo fallará; elige una carpeta de prueba accesible y reintenta. Un nombre ocupado recibe un número para evitar sobrescribir.

<a id="saving--json"></a>

### Qué archivos JSON son opcionales

El comprobante **metatron-<UUID>.json** registra la operación y hashes de salida. Desactivarlo no borra comprobantes previos ni impide la verificación de Actividad. Los paquetes documentales siguen creando archivos de contenido y **procedencia.json**, y una comparación PDF crea **comparacion.json**: forman parte de esos resultados, no del comprobante opcional.

<a id="saving--originals"></a>

### Conservar los originales

Para empezar, deja desactivado **Mover el original a la Papelera**. Esta preferencia se aplica a acciones rápidas tras completarse todo el lote correctamente, no es una regla universal de todas las recetas. Los errores o la cancelación mantienen originales del lote; la transcripción protege las grabaciones. Mover a favoritos sí mueve el original. [Distinguir los tipos de Deshacer](#activity--undo).

<a id="context"></a>

## Usar el Cubo, la ruleta y el menú superior

Las seis presentaciones comparten las acciones compatibles; elige la que te resulte más fácil de apuntar o buscar.

<a id="context--presentation"></a>

### Elegir una presentación

1. Abre **Ajustes… → General → Presentación**. Elige **Cubo de Metatrón**, **Ruleta clásica**, **Menú compacto**, **Panel flotante**, **Paleta de comandos** o **Burbujas**.

2. En Convertir, prepara un archivo y pulsa **Acciones** o ⌘K. Haz clic en una acción. En Paleta de comandos puedes buscar, elegir con ↑/↓ y ejecutar con ↩.

3. En rueda, Cubo o Burbujas, pulsa el centro para cambiar de categoría. Las categorías son **Convertir**, **Herramientas**, **Acciones**, **Destinos**, **Recetas** y **Documentos**. Pulsa Escape para cerrar.

<a id="context--finder"></a>

### Arrastrar desde Finder o usar su selección

Con METATRON activa, arrastra un archivo un poco y, sin soltarlo, pulsa la tecla de activación; por defecto **⇧**. Suéltalo sobre una acción. Pulsar otra vez la tecla al arrastrar cambia de categoría. La tecla se configura en **General → Tecla de activación**. Para archivos seleccionados en Finder usa **⌃⌥K** si habilitaste el atajo; requiere permiso para controlar Finder. ⌘K pertenece a la ventana principal y no es ese atajo. Si un formato no aparece, [revisa compatibilidad](#troubleshooting--missing-action). La rueda limita a 12 elementos por categoría; usa Menú, Panel o Paleta para consultar listas más largas.

<a id="context--background"></a>

### Cerrar una ventana, pausar o salir

Cerrar la ventana principal mantiene METATRON en segundo plano. En el icono superior, **Abrir METATRON** la recupera; **Pausar automatizaciones** detiene la vigilancia/activación y **Reanudar automatizaciones** las reanuda. **Dejar en segundo plano (ocultar Dock)** oculta el Dock y las ventanas. **Mostrar icono en el Dock** lo recupera. Para terminar el proceso, usa **Salir METATRON completamente**. Una segunda apertura utiliza la instancia existente. Los archivos que llegan a carpetas vigiladas durante una pausa no se recuperan automáticamente al reanudar.

<a id="recipes"></a>

## Crear y reutilizar una receta

Una receta encadena pasos en orden. Puedes guardar una secuencia para repetirla sin elegir cada operación de nuevo.

<a id="recipes--steps"></a>

### Crear una receta a partir de pasos

1. Antes de editar, vuelve a **Convertir**; si ya hay archivos preparados, pulsa **Quitar todos**. Prepara solo una imagen de prueba. Entra a **Recetas** y pulsa **Nueva receta**. Escribe Imagen para correo en **Nombre de la receta**.

2. La receta nueva empieza con **Convertir a JPG**. Conserva o quita ese paso con **Quitar paso**. En **Archivos de entrada** puedes limitar los tipos admitidos.

3. En **Pasos · se ejecutan en este orden**, usa **Añadir paso** y **Añadir**. Para una imagen, añade **Redimensionar · 1920 px** y establece **Lado mayor (px)** en 1600. Usa **Subir paso** para ponerlo antes de Convertir a JPG.

4. Ajusta **Salida → Sufijo**, **Calidad**, metadatos y carpeta si corresponde. Los cambios se guardan automáticamente; no hay un botón Guardar.

5. Vuelve a **Convertir**, comprueba que solo está la imagen de prueba, elige tu receta, pulsa **Simular** y después **Ejecutar receta**. Comprueba el archivo desde Actividad.

<a id="recipes--reuse"></a>

### Importar, exportar y elegir pasos

Los botones de importar/exportar de Recetas usan archivos **.metatron.json**. Revisa una receta importada antes de ejecutarla, especialmente sus pasos y carpeta de salida. Las rutas de motores ejecutables importadas no se confían ni se aplican: los motores se configuran localmente en Ajustes. La lista de pasos cambia según los archivos preparados y la salida del paso anterior; no todos se pueden combinar. Para pasos interactivos como recortar, inicia la herramienta desde las acciones contextuales.

<a id="recipes--result"></a>

### Resultados de una cadena

La salida de cada paso alimenta al siguiente; se publican los resultados finales. Una tarea pesada se procesa a la vez. Si hay errores, revisa cada trabajo antes de reintentar: los trabajos anteriores del lote pueden haber terminado. **Limitar tamaño** intenta cumplir un máximo en KB decimales y puede fallar si no puede alcanzarlo; no garantiza mantener la calidad inicial. [Entender los límites y unidades](#glossary--size).

<a id="images"></a>

## Preparar imágenes, comprimir y anotar

Convierte imágenes, cambia dimensiones, quita metadatos o guarda una copia anotada. Revisa transparencia y legibilidad antes de compartir.

<a id="images--web"></a>

### Preparar una imagen para la web

1. Añade una imagen a **Convertir** y elige **Preparar para la web**. Revisa los pasos: 1600 px de lado mayor, quitar metadatos y WebP.

2. Si WebP no está disponible en el equipo, revisa **Rendimiento y motores**. Puedes crear otra receta con PNG o JPG en lugar de WebP.

3. Pulsa **Simular** y **Ejecutar receta**. En Actividad usa **Mostrar resultados**; abre la imagen y compara dimensiones, peso y aspecto con el original.

<a id="images--markup"></a>

### Guardar una copia anotada

1. Prepara una sola imagen y abre **Acciones** (⌘K). En la categoría **Acciones**, elige **Anotar imagen**.

2. En **Herramienta**, elige **Lápiz**, **Rectángulo**, **Ocultar región** o **Texto**. Dibuja o arrastra sobre la imagen; para Texto, completa **Texto de la anotación**. **Deshacer trazo** retira el último trazo.

3. Pulsa **Guardar copia**. El mensaje **Copia añadida a Actividad. Revisa la salida antes de compartir.** confirma que se añadió el trabajo. Revisa la nueva PNG en Actividad y asegúrate de que toda información sensible está cubierta.

<a id="images--limits"></a>

### Elegir calidad y formato

**Ajustes → Calidad** controla calidad, dimensiones y metadatos generales; una receta puede tener sus propios valores. JPG y BMP aplanan la transparencia sobre blanco. Pasar GIF, TIFF multipágina o imágenes animadas a un formato estático puede conservar solo una imagen. Quitar EXIF no garantiza anonimizar lo visible, el nombre o todo metadato de cualquier formato. Vision permite OCR y recorte de sujetos localmente cuando el equipo lo admite; no necesita el asistente generativo. [EXIF](#glossary--metadata) · [Transparencia](#glossary--alpha) · [Calidad](#glossary--quality).

<a id="documents"></a>

## Extraer texto y preparar documentos

Elige texto, Markdown, PDF o un paquete documental según lo que necesites conservar. La conversión no garantiza copiar exactamente el diseño.

<a id="documents--text"></a>

### Obtener Markdown o texto de un PDF

1. En **Convertir**, añade un PDF desbloqueado o una imagen con texto. Elige **PDF a texto editable** para un PDF; para Markdown usa **Documento a Markdown** o **Documento para análisis**.

2. **Documento para análisis** usa el paso **Documento estructurado · native**. En **Recetas**, puedes cambiar **Motor documental** a un motor local instalado; no hace falta para el modo nativo.

3. Pulsa **Simular**, ejecuta y abre el resultado desde Actividad. Revisa nombres, cifras, columnas y orden de lectura contra el original: OCR y tablas inferidas pueden equivocarse.

<a id="documents--packages"></a>

### Qué contiene un paquete documental

El motor nativo de Documento para análisis genera **documento.md** y **procedencia.json**. Para PDF e imágenes añade **estructura.json**; para PDF añade vistas de páginas y puede extraer imágenes raster incrustadas compatibles. Las tablas CSV no se extraen automáticamente: usa por separado el paso **Extraer tablas a CSV**. Esta extracción infiere columnas por posiciones y necesita revisión; no garantiza reconocimiento estructural. **Paquete de investigación** también reúne extracción documental según sus pasos. El modo documental estructurado limita la entrada a **50 MB (50.000.000 bytes)** y los PDF a **40 páginas**, desbloqueados. Divide archivos mayores. Sus archivos internos permanecen aunque desactives el comprobante opcional. [OCR](#glossary--ocr) · [Procedencia](#glossary--provenance).

<a id="documents--word"></a>

### Convertir Word a PDF o combinar documentos

Para Word → PDF, elige **PDF** en **Conversión o herramienta rápida** o una receta **Convertir a PDF** compatible. El motor nativo usa la vista previa local de macOS; LibreOffice es opcional. La preferencia **Usar LibreOffice para Word → PDF si está instalado** está en Calidad. Revisa logos, fuentes, tablas y saltos de página con cualquiera de los motores, también con LibreOffice. Para unir formatos admitidos, prepara varios archivos y usa **Combinar documentos en un PDF**; publica un PDF combinado con el sufijo de la receta; consulta **Mostrar resultados** para su nombre y ruta. PDF bloqueados o archivos dañados requieren solución previa.

<a id="documents--compression"></a>

### Comprimir y anonimizar con cuidado

En **Calidad → Comprimir PDF**, **Máximo: las páginas se vuelven imágenes** rasteriza las páginas y pierde texto seleccionable y estructura, incluso con Ghostscript. **Equilibrado: el texto se puede seleccionar** intenta preservar el texto; comprueba la salida. **Anonimizar texto en PDF** también cambia la representación para retirar texto encontrado; revisa todas las páginas y las coincidencias antes de compartir. El OCR nativo usa español/inglés; encabezados y avisos generados pueden permanecer en español con interfaz inglesa.

<a id="spreadsheets"></a>

## Convertir hojas de Excel y tablas

Las conversiones tabulares conservan datos básicos; no sustituyen un libro Excel con fórmulas, macros, gráficos y diseño.

<a id="spreadsheets--steps"></a>

### Elegir hojas y convertir

1. Añade un **XLSX** a Convertir. Elige **Documento a Markdown**, **Tabla para Excel** cuando corresponda, o una acción rápida CSV/JSON/HTML compatible.

2. Abre **Ajustes → Calidad → Excel · conversiones tabulares** para la selección general de hojas. Una receta puede definir su selección en **Excel · conversiones tabulares nativas** y prevalece sobre el valor general.

3. En **Hoja a exportar**, elige **Primera hoja visible**, **Hoja activa**, **Por nombre** o **Todas las hojas**. Para Por nombre, completa **Nombre exacto de la hoja**. Todas las hojas incluye las ocultas. Revisa la selección en **Simular** antes de ejecutar.

4. Ejecuta y abre todos los resultados desde Actividad. Para formatos de una sola tabla, varias hojas pueden generar archivos separados. Verifica nombres, orden, filas, tildes y valores.

<a id="spreadsheets--limits"></a>

### Interpretar los valores exportados

El modo nativo de XLSX usa valores almacenados y no recalcula fórmulas; un valor calculado desactualizado puede seguir desactualizado. No conserva macros, gráficos ni todo el formato. XLS antiguo y otros formatos Office pueden requerir LibreOffice. La selección de hojas XLSX requiere el motor **Nativo (Vision/PDFKit)** cuando usas Documento estructurado; otro motor no respeta esa selección y se rechaza. [CSV](#glossary--csv) · [JSON](#glossary--json). Se leen como máximo un millón de celdas seleccionadas; las fechas pueden aparecer como valores internos y las fórmulas sin un resultado guardado pueden quedar vacías.

<a id="audio"></a>

## Transcribir audio a texto o Markdown

La transcripción usa Apple Speech en el equipo. Produce texto, sin resumen ni separación garantizada de hablantes.

<a id="audio--steps"></a>

### Preparar el idioma y transcribir

1. Abre **Ajustes → Documentos → Audio a texto · Apple local**. Necesitas macOS 26 o posterior, hardware compatible con SpeechTranscriber y un idioma admitido.

2. Elige **Idioma del audio** (inicialmente es-CL). Espera la comprobación. Si falta el modelo, pulsa **Descargar idioma desde Apple…**; esta acción sí requiere Internet y es explícita.

3. Añade un audio a Convertir. Elige **Audio a texto · Apple local** o **Audio a Markdown · Apple local**. También puedes elegir TXT/Markdown en acciones rápidas o **Audio a texto · Apple local** en Herramientas.

4. Ejecuta la receta y sigue el progreso en Actividad. Si necesitas detenerla, pulsa **Cancelar trabajo**. Abre el TXT o .md desde **Mostrar resultados** y compara nombres, cifras y puntuación con la grabación.

<a id="audio--limits"></a>

### Requisitos, privacidad y límites

Una vez instalado el modelo, la transcripción funciona localmente y no descarga modelos automáticamente al convertir. No graba micrófono ni sonido del sistema, ni solicita Accesibilidad para transcribir archivos. El audio original se conserva aun si activaste enviarlo a la Papelera. Cada archivo admite hasta **4 horas** y **1.000.000 de caracteres** reconocidos; los excesos se rechazan. Formatos que AVFoundation no puede leer requieren FFmpeg para preparar un WAV temporal local. Una cancelación antes de confirmar no publica texto parcial. Para otro idioma, configura una receta con **Idioma del audio (vacío = Ajustes; ej. es-CL)**; no hay detección multilingüe garantizada.

<a id="organize"></a>

## Mover archivos a carpetas favoritas

Guarda destinos y mueve los originales con un clic. Este flujo cambia su ubicación; no crea una copia de conversión.

<a id="organize--steps"></a>

### Guardar un destino y mover

1. Abre **Ajustes → Organización → Añadir carpeta…**. Selecciona una o varias carpetas y confirma **Guardar destinos**.

2. Edita **Nombre del destino** para reconocer cada carpeta. Las flechas cambian su orden; **Quitar favorito; conserva la carpeta** retira solo el acceso.

3. En **Convertir**, prepara un archivo de prueba. En **Mover a favoritos**, pulsa el nombre del destino. También aparece en la categoría **Destinos** de las acciones contextuales.

4. Comprueba que el archivo está en la carpeta elegida. Para revertir el último movimiento, abre **Actividad → Deshacer movimiento** y verifica que volvió a su ubicación inicial.

<a id="organize--limits"></a>

### Alcance de Deshacer movimiento

Solo se conserva el registro del último movimiento; el siguiente lo reemplaza. Deshacer no sobrescribe un archivo ajeno que ahora ocupe la ubicación original. Antes de mover archivos importantes, prueba con uno sintético y comprueba destino y permisos. [Diferencias con Deshacer una conversión](#activity--undo).

<a id="automation"></a>

## Procesar archivos nuevos de una carpeta

Una regla aplica una receta a archivos nuevos mientras METATRON está abierta y la automatización está activa.

<a id="automation--steps"></a>

### Crear una regla y probarla

1. Crea una carpeta de entrada vacía para la prueba. En **Ajustes → Guardado**, elige una subcarpeta o una carpeta fija fuera de todas las entradas vigiladas. La salida no puede ser la propia carpeta vigilada.

2. En **Recetas**, selecciona **Documento a Markdown**. Entra a **Automatización** y comprueba **Receta elegida** antes de pulsar **Elegir carpeta de entrada…**. La regla se añade habilitada.

3. Copia un CSV nuevo a esa carpeta después de crear la regla. Espera unos segundos para que tamaño y fecha se estabilicen. Revisa Actividad y abre el resultado.

4. Desactiva el interruptor de la regla para detenerla o usa **Quitar regla** para retirarla. También existen reglas de acción rápida en **Ajustes → Automatización → Carpetas vigiladas**; no las dupliques sobre la misma entrada sin necesidad.

<a id="automation--limits"></a>

### Qué se procesa automáticamente

La vigilancia no recorre subcarpetas ni enlaces simbólicos. Ignora archivos existentes al activar la regla, ocultos y temporales como .tmp o .part. Espera tres muestras estables, aproximadamente 3 segundos; un archivo que nunca se estabiliza se abandona tras unos 10 minutos. Los originales se conservan. Los archivos recibidos mientras la regla o la app estaban pausadas/cerradas no se procesan retroactivamente: vuelve a copiarlos con nombre nuevo cuando la regla esté activa. Usa una subcarpeta u otra carpeta para evitar realimentación.

<a id="automation--shortcuts"></a>

### CLI y Atajos de macOS

La CLI incluida permite automatizar desde Terminal. Usa la ruta completa, por ejemplo: `"/Applications/METATRON.app/Contents/MacOS/metatron-cli" convert demostracion.csv --to md -o salida`. Ejecuta ese ejemplo desde la carpeta donde guardaste demostracion.csv; crea la subcarpeta salida. Para instalar el enlace **metatron**, abre **Ajustes → Automatización → Línea de comandos → Instalar el comando metatron**. El mensaje confirma la ruta elegida; abre Terminal otra vez o añade esa carpeta a PATH si hace falta. Después puedes usar `metatron help` y `metatron convert demostracion.csv --to md -o salida`. Las acciones nativas de **Atajos de macOS** están implementadas, pero esta distribución ad hoc no puede ejecutar las acciones de archivos sin una identidad Apple válida. Usa la CLI como alternativa; que una acción aparezca en Atajos no significa que esté lista para ejecutarse. [Motores y permisos](#requirements).

<a id="activity"></a>

## Revisar trabajos, cancelar y deshacer

Actividad reúne resultados, errores y recuperación. Eliminar un registro y deshacer una operación tienen efectos distintos.

<a id="activity--jobs"></a>

### Revisar o reintentar un trabajo

1. Entra a **Actividad**. Usa **Mostrar** para filtrar **Todos**, **Completados**, **Fallidos** o **Pendientes**, o busca con **Buscar archivo o receta**.

2. En un trabajo correcto, **Mostrar resultados** abre su ubicación en Finder. **Copiar** copia el primer resultado; **Compartir…** abre las opciones del sistema.

3. Si necesitas detener el trabajo actual, pulsa **Cancelar trabajo**. La cola puede seguir con el siguiente trabajo; cancelar uno no cancela toda la cola.

4. En un trabajo fallido, cancelado, interrumpido o deshecho, revisa el mensaje y usa **Reintentar** después de resolver el problema. Las operaciones que necesitan parámetros deben iniciarse desde la rueda cuando el mensaje así lo indique.

<a id="activity--undo"></a>

### Elegir el Deshacer correcto

- **Deshacer en Actividad:** retira salidas verificadas al archivo local de recuperación, en ~/Library/Application Support/METATRON/Undo/<id>/. No restaura universalmente los originales enviados a la Papelera. Si la salida cambió desde que se creó, la operación puede rechazarse para proteger el archivo.

- **Deshacer en la notificación rápida:** envía los resultados de esa acción a la Papelera y recupera los originales que esa misma acción retiró. Revisa si el destino original fue ocupado por otro archivo; no se debe sobrescribir.

- **Deshacer movimiento:** recupera el último movimiento a favoritos; un nuevo movimiento reemplaza ese registro. Ninguno de estos mecanismos sustituye un respaldo de tus archivos.

<a id="activity--history"></a>

### Exportar, conservar o borrar registros

1. En **Historial**, elige **Conservar todo**, **Conservar 7 días**, **Conservar 14 días** o **Conservar 30 días**. La misma preferencia está en **Organización → Retención del historial**.

2. Para guardar un informe, abre **Gestionar historial → Exportar historial…** y elige una carpeta. Se propone **Metatron-actividad.json**.

3. Para limpiar la lista, usa **Gestionar historial → Borrar todo el historial…** y confirma **Borrar registros**. Se retiran registros terminados y sus accesos a Deshacer; se conservan los archivos originales, los generados y la cola pendiente.

<a id="compare"></a>

## Comparar dos PDF

Obtén imágenes con diferencias visuales y un informe por página. El porcentaje no mide cambios de significado.

<a id="compare--steps"></a>

### Guardar una comparación

1. Abre **Comparar PDF**. Pulsa **Elegir PDF original…** y **Elegir PDF revisado…**. Ambos deben estar desbloqueados.

2. Pulsa **Comparar**. En **Elige dónde guardar la comparación**, elige una carpeta.

3. Revisa las tarjetas **Página n** y **Abrir imagen**. La carpeta **Comparación-<identificador>** contiene pagina-001.png, las demás páginas y **comparacion.json**.

<a id="compare--interpret"></a>

### Interpretar el porcentaje

Las páginas se rasterizan a 90 dpi y se reducen a un lado máximo de 1500 px. El porcentaje cuenta píxeles con una diferencia superior a 12/255; una página ausente en un PDF se marca 100 %. Un cambio de fuente, escala o posición puede afectar muchos píxeles sin cambiar el texto. Un porcentaje bajo tampoco garantiza equivalencia semántica. Revisa los documentos completos. [Diferencia visual](#glossary--difference).

<a id="library"></a>

## Buscar dentro de documentos

La Biblioteca guarda un índice local de texto para buscar por contenido, nombre o etiqueta.

<a id="library--steps"></a>

### Indexar y buscar

1. En **Convertir**, prepara PDF, imágenes, documentos o tablas compatibles. Pulsa **Indexar para buscar**. Si hay audio, conviértelo primero a TXT o Markdown.

2. Al terminar, entra a **Biblioteca** y escribe en **Nombre, etiqueta o texto del documento**.

3. Selecciona una fila. Lee el texto y usa **Abrir original** o **Mostrar en Finder** para comprobarlo contra el archivo real.

<a id="library--limits"></a>

### Qué contiene el índice

El índice conserva como máximo los primeros 100.000 caracteres por documento. PDF e imágenes pueden usar OCR cuando no hay capa de texto; revisa errores de reconocimiento. Reindexar la misma URL reemplaza su entrada. Una etiqueta como Investigación o Informe se sugiere por palabras clave, no certifica el contenido ni usa necesariamente IA generativa. El texto indexado se guarda en el perfil local; borrar un registro de Actividad no borra este índice ni el original.

<a id="assistant"></a>

## Pedir una sugerencia al asistente local

El asistente opcional sugiere recetas a partir de lo que escribas. No convierte archivos ni ejecuta una receta por sí solo.

<a id="assistant--steps"></a>

### Pedir y revisar una sugerencia

1. Abre **Asistente local** y lee su estado de disponibilidad. Requiere macOS 26 o posterior, un equipo compatible y Apple Intelligence activado y preparado.

2. Escribe un objetivo breve, por ejemplo Preparar una imagen para enviarla por correo. Pulsa **Pedir sugerencia**.

3. Lee la respuesta y decide qué pasos aplicar. Para convertir, crea o elige una receta en **Recetas** y ejecútala desde **Convertir**; la sugerencia no crea trabajos automáticamente.

<a id="assistant--limits"></a>

### Disponibilidad y alcance

Solo se envía al modelo local el texto escrito; no se adjuntan tus archivos. Se usan como máximo 6.000 caracteres del mensaje. Esta implementación pide al modelo responder en español incluso cuando la interfaz está en inglés. Las respuestas pueden ser incorrectas o proponer algo no disponible: contrástalas con esta ayuda y con las acciones que realmente aparecen. Si el modelo no está preparado o el botón está deshabilitado, puedes seguir usando conversiones nativas, recetas y OCR sin el asistente. No se fuerza ni se garantiza el Neural Engine para todas las operaciones.

<a id="sharing"></a>

## Compartir un resultado o enviarlo por LAN

Puedes compartir con las opciones de macOS o activar temporalmente un enlace en una red local de confianza.

<a id="sharing--steps"></a>

### Compartir desde Actividad

1. En un trabajo completado de **Actividad**, usa **Compartir…** para abrir el panel de compartir de macOS.

2. Para la red local, pulsa **Enviar por LAN**, luego **Activar enlace de este archivo** y **Copiar enlace**. Este flujo selecciona solo el primer resultado individual; comprime una carpeta como ZIP si necesitas enviarla.

3. Abre el enlace en otro dispositivo de la misma red. El archivo descargado se llama metatron.<extensión>. Comprueba que se abre correctamente; el enlace caduca a los 10 minutos.

4. Pulsa **Detener transferencia** o cierra la hoja para dejar de servir el archivo.

<a id="sharing--privacy"></a>

### Red y confidencialidad

La transferencia es **HTTP sin cifrar** y sirve el archivo elegido a quien tenga el enlace dentro de una red accesible. Úsala solo en una red de confianza y con archivos de prueba antes de enviar información sensible. Puede requerir permiso de Red local o del firewall de macOS. Si falla, comprueba misma red y permiso; no abras puertos del router ni desactives todas las protecciones. Es una función disponible pero la compatibilidad entre tus dos dispositivos debe probarse en tu red. [LAN y HTTP](#glossary--lan).

<a id="media"></a>

## Convertir vídeo o extraer audio

Elige un formato compatible y comprueba reproducción, duración y sonido; una conversión puede perder calidad.

<a id="media--steps"></a>

### Obtener una copia en otro formato

1. En Convertir pulsa **Quitar todos** y añade solo un vídeo o audio de prueba. Para vídeo, selecciona **Compartir vídeo** o abre **Conversión o herramienta rápida** y elige MP4 u otro formato ofrecido.

2. Para extraer audio de vídeo, elige un formato de audio compatible, por ejemplo M4A; MP3 si FFmpeg está disponible. MP3 y otros formatos/pasos pueden necesitar FFmpeg; consulta Rendimiento y motores si no aparecen.

3. Revisa Destino, ejecuta y abre la salida desde Actividad. Reproduce el inicio, un tramo intermedio y el final; comprueba duración, imagen y sonido contra el original.

<a id="media--advanced"></a>

### Recortar, normalizar o generar GIF

En Recetas, **Recortar vídeo** usa **Inicio,fin en segundos: 0,10**; ese ejemplo toma los primeros 10 segundos. **Normalizar audio**, **Audio mono** y **Unir vídeos** requieren sus motores y tipos compatibles. Revisa el orden de los archivos antes de unir. Para GIF o fotogramas, usa las opciones ofrecidas y los límites de Calidad; limitar duración o dimensiones reduce peso. La validación automática no reproduce todo el archivo. [Códec](#glossary--engine) · [FPS y audio](#glossary--media). La extracción de fotogramas se limita a 5.000 JPG; en vídeos largos no representa todos los fotogramas. Reducir FPS permite cubrir más duración antes del límite.

<a id="archives"></a>

## Crear un ZIP o extraer un archivo

Usa ZIP para reunir archivos y carpetas, o extrae un comprimido a una salida nueva.

<a id="archives--steps"></a>

### Comprimir o extraer

1. En Convertir, limpia la selección y añade los archivos o carpetas de prueba que quieras reunir. Elige **Copia de archivo ZIP** y ejecuta; revisa Destino antes de hacerlo.

2. Para extraer, prepara solo el comprimido y abre **Conversión o herramienta rápida → Extraer**. Si usas la rueda, elige Extraer en Herramientas.

3. Desde Actividad pulsa Mostrar resultados. Abre el ZIP o la carpeta extraída y comprueba que están los archivos esperados. Los nombres repetidos del ZIP se distinguen para conservar cada miembro.

<a id="archives--limits"></a>

### Compatibilidad y precauciones

ZIP no reduce mucho archivos que ya están comprimidos, como JPG o MP4. RAR, 7Z y variantes dependen del tar/libarchive de macOS. No supongas que una carpeta se convierte recursivamente a cualquier formato: puede servir como entrada para ZIP. Extrae archivos de origen desconocido en una carpeta de prueba y revisa su contenido antes de abrir ejecutables.

<a id="requirements"></a>

## Datos, formatos, permisos y motores

Las funciones disponibles dependen del tipo de archivo, macOS, idiomas instalados y motores locales. Los menús filtran opciones, pero un archivo dañado o un códec distinto aún puede fallar.

<a id="requirements--availability"></a>

### Disponible, condicionado o experimental

El mínimo declarado es macOS 14 en Apple Silicon. La compatibilidad con macOS 14–25 es experimental y pendiente de ejecución; las comprobaciones históricas se hicieron en macOS 26/27. Transcripción y asistente requieren macOS 26+ y sus propios requisitos. La extracción heurística de tablas y la conservación del diseño documental deben tratarse como aproximaciones para revisión; no hay complementos de terceros instalables desde la interfaz.

<a id="requirements--formats"></a>

### Formatos y componentes

- **Imágenes:** JPG/JPEG, PNG, HEIC/HEIF, TIFF, BMP y GIF; WebP requiere cwebp o FFmpeg con el codificador libwebp; otros formatos dependen de los codificadores de macOS y motores detectados. AVIF/SVG/ICO/ICNS y RAW tienen rutas o restricciones propias: usa solo las opciones que se ofrezcan y prueba el resultado.

- **PDF y documentos:** PDF, TXT, Markdown, HTML/RTF, DOC/DOCX/ODT y otros formatos admitidos según la ruta. Vista previa nativa para Word → PDF; LibreOffice amplía Office y puede mejorar el diseño, sin garantizarlo. EPUB tiene rutas nativas; otros libros y variantes no se garantizan.

- **Tablas:** CSV, TSV, JSON y XLSX tienen rutas nativas; no se recalculan fórmulas ni se conserva todo el libro. Otros formatos Office pueden necesitar LibreOffice.

- **Audio/vídeo:** AVFoundation cubre formatos habituales como WAV, M4A, MP4 y MOV según el códec. FFmpeg amplía conversiones, MP3/formatos no nativos y pasos avanzados. Extensión y códec son conceptos distintos.

- **Archivos comprimidos:** ZIP nativo; otros como RAR/7Z dependen del soporte de /usr/bin/tar (libarchive) de macOS para esa variante. Un formato que aparece en una descripción no garantiza que tu Mac pueda escribirlo o leer cualquier variante.

- **Motores opcionales:** FFmpeg para multimedia; LibreOffice para Office; Ghostscript para ciertas compresiones PDF; cwebp/FFmpeg según la ruta WebP. MarkItDown y Docling son adaptadores documentales opcionales, configurables en **Documentos**. No son requisitos para el primer ejemplo CSV → Markdown.

<a id="requirements--engines"></a>

### Detectar o configurar un motor

Abre **Rendimiento y motores → Volver a detectar** para ver rutas y **Opcional · no instalado**. **Ajustes → Motores** permite revisar componentes; **Documentos** configura rutas de adaptadores y el idioma de Speech. Instala componentes solo por una acción explícita y desde su fuente oficial; consultar disponibilidad no significa instalarlos. Docling/MarkItDown pueden necesitar sus propios paquetes o modelos preparados de antemano: METATRON los ejecuta localmente y solicita los modos sin descargas ni servicios remotos de los motores compatibles. Esto no es un bloqueo de red del proceso: prepara sus dependencias/modelos de antemano y revisa el comportamiento y compatibilidad de la versión instalada. [Si falta una opción](#troubleshooting--missing-action).

<a id="requirements--permissions"></a>

### Permisos y funcionamiento sin conexión

- La ayuda y las conversiones nativas funcionan sin conexión con archivos locales accesibles. Un archivo de iCloud pendiente de descargar todavía requiere conectividad para obtenerse.

- Para el atajo de selección de Finder, macOS puede pedir **Privacidad y seguridad → Automatización → Finder**. No se requiere Accesibilidad para arrastrar o convertir de forma normal; no se captura el micrófono en la transcripción de archivos.

- Debes poder leer la entrada y escribir en el destino. Carpetas protegidas, discos desconectados o poco espacio pueden impedir completar un trabajo. Elige una carpeta permitida mediante el selector del sistema.

- La instalación explícita de motores o modelos de idioma, abrir la página de versiones en GitHub y los enlaces externos de donación/documentación requieren Internet. **Ver versiones de METATRON…** abre esa página; no existe instalación ni comprobación automática de actualizaciones en esta implementación.

- La IA generativa necesita Apple Intelligence preparado. OCR, recorte de sujetos y transcripción son funciones separadas. LAN solo envía el archivo que eliges, al activar el enlace; puede necesitar permiso de red/firewall.

- La app usa firma local ad hoc, sin notarización Apple. La integración nativa de Atajos no es ejecutable con esta firma; usa CLI. No se certifica funcionamiento universal en toda versión de macOS o variante de archivo.

<a id="requirements--storage"></a>

### Dónde se guardan datos y ajustes

El perfil normal está en **~/Library/Application Support/METATRON/**. **workspace.json** guarda recetas, trabajos e índice de Biblioteca; puede incluir rutas y texto extraído. **Undo/** contiene salidas retiradas para recuperación; **Clipboard/** puede guardar imágenes copiadas. Las preferencias normales usan el dominio **local.metatron.app**. Los resultados y comprobantes se guardan en el destino elegido, no necesariamente dentro del perfil. No borres el perfil para solucionar un error de conversión sin respaldarlo: perderías historial, recetas e índice. Una copia de revisión con perfil aislado tiene otra ubicación. [Historial y recuperación](#activity).

<a id="requirements--performance"></a>

### Entender CPU, Metal e IA local

La app limita las tareas pesadas para controlar memoria, procesa PDF página por página y usa rutas nativas. Core Image puede usar Metal; las reducciones simples usan Core Graphics. En **Rendimiento y motores → Medir CPU y Metal**, los tiempos en ms provienen de una imagen sintética de 4000 × 3000 y tres repeticiones tras calentamiento. No predicen todas tus conversiones ni prueban que toda operación use GPU o Neural Engine. [Unidades](#glossary--performance).

<a id="troubleshooting"></a>

## Resolver problemas frecuentes

Empieza por el síntoma, revisa el mensaje del trabajo y prueba con un archivo pequeño en una carpeta accesible.

<a id="troubleshooting--missing-action"></a>

### No aparece una acción o una receta

Revisa que todos los archivos seleccionados sean compatibles: una mezcla puede dejar menos acciones comunes. **No hay recetas compatibles con los archivos preparados.** indica que no puedes ejecutar esa receta con la selección actual. Prueba solo un archivo. Comprueba formatos habilitados en **Formatos y herramientas** y motores en Rendimiento y motores. Una tabla Excel no ofrece transcripción porque no es audio. Si usas la rueda, puede haber más opciones en Paleta de comandos. Confirma la solución cuando la acción aparezca y el trabajo termine con una salida que puedas abrir.

<a id="troubleshooting--no-wheel"></a>

### La ruleta no aparece al arrastrar

Comprueba que METATRON esté abierta y no pausada. Mueve el archivo un poco antes de pulsar la tecla configurada, manteniendo el arrastre. Revisa **General → Tecla de activación**. Para aislar el gesto, carga el archivo en Convertir y pulsa ⌘K; si abre acciones, el archivo es aceptado. Para ⌃⌥K con Finder, selecciona archivos y revisa el permiso de Automatización → Finder; el mensaje de selección vacía también puede ocultar una denegación del permiso. Usa Elegir archivos… como alternativa y confirma con una conversión de prueba.

<a id="troubleshooting--not-found"></a>

### No encuentro el archivo generado o hay JSON extra

En Actividad, quita filtros, busca el archivo y pulsa **Mostrar resultados**. Revisa **Destino** en Convertir, la carpeta propia de la receta y el número añadido al nombre si ya existía. Una salida estructurada puede ser una carpeta, no un único archivo. Para omitir comprobantes futuros desactiva **Guardar comprobante JSON junto al resultado**; procedencia.json y comparacion.json pueden seguir siendo parte del resultado. Repite con el CSV de ejemplo y verifica la ruta indicada. [Guardado](#saving).

<a id="troubleshooting--layout"></a>

### Word a PDF cambia el formato o el OCR se equivoca

Abre el original y el resultado: revisa fuentes disponibles, logos, tablas, saltos y páginas bloqueadas. Prueba la misma copia con la vista previa nativa o LibreOffice instalado, seleccionando la preferencia en Calidad; ninguno garantiza fidelidad exacta. Si macOS muestra **macOS no pudo preparar el diseño de este documento para PDF.** o **Se interrumpió el renderizado del documento. Vuelve a intentarlo.**, reintenta con una copia local cerrada en otras apps. En OCR usa un escaneo nítido, orientado y legible; verifica nombres y números. Comprueba visualmente la nueva salida antes de usarla.

<a id="troubleshooting--speech"></a>

### La transcripción no se inicia

Revisa macOS 26+, disponibilidad de hardware y **Documentos → Audio a texto · Apple local → Idioma del audio**. Si falta el modelo usa la descarga explícita con Internet; volver a convertir no lo instala. Comprueba duración menor o igual a 4 horas y que el audio pueda reproducirse. Para formatos no nativos, revisa FFmpeg. Prueba un audio corto de demostración del mismo idioma; confirma que el TXT/.md contiene voz reconocida y la grabación sigue intacta. [Guía de audio](#audio).

<a id="troubleshooting--watch"></a>

### La carpeta vigilada no procesa nada

La app y la regla deben estar activas. Elige una salida diferente de todas las carpetas vigiladas: guardar junto al original se rechaza para evitar un bucle. Prueba un archivo regular nuevo copiado después de activar la regla; espera estabilidad de tamaño y fecha. No se procesan existentes, subcarpetas, enlaces ni archivos recibidos durante pausa. Verifica Actividad para distinguir detección de un error de conversión. La solución se confirma al generar la salida de un CSV nuevo. [Configurar vigilancia](#automation).

<a id="troubleshooting--undo-fails"></a>

### Deshacer falla o no aparece

Comprueba qué Deshacer estás usando. Retención o **Borrar registros** puede retirar el acceso del historial. Un archivo de salida modificado o una ruta original ahora ocupada bloquean una restauración segura; conserva ambos archivos y revisa el destino antes de decidir qué mover manualmente. No borres archivos para forzar Deshacer. Revisa **Undo/** del perfil y la Papelera según el flujo. Confirma revisando tanto original como resultado. [Alcance de recuperación](#activity--undo).

<a id="troubleshooting--interrupted"></a>

### El trabajo falla, se interrumpe o queda pendiente

Lee el mensaje en Actividad. Revisa permiso de lectura/escritura, espacio libre, disco conectado y que iCloud haya descargado el archivo. Si cerraste completamente la app, los trabajos pendientes pueden mostrar **Interrumpido al cerrar. Puedes reintentar.**: no se reanudan ciegamente. Resuelve la causa y usa Reintentar. Si indica **Esta operación requiere parámetros. Iníciala desde la rueda.**, inicia esa herramienta desde Acciones. Prueba primero un CSV pequeño en una carpeta local y confirma **Salida verificada** y un archivo legible; esa comprobación no certifica el diseño de otros formatos.

<a id="troubleshooting--assistant"></a>

### El asistente o Atajos no está disponible

El asistente necesita Apple Intelligence compatible, activado y preparado; su estado explica qué falta. Puedes convertir y usar OCR sin él. Las acciones nativas de Atajos tienen una limitación de firma Apple en esta distribución ad hoc: usa la CLI. No reinstales motores de conversión ni elimines tu perfil para solucionar esos requisitos. [Asistente](#assistant) · [Automatización](#automation--shortcuts).

<a id="glossary"></a>

## Entender términos y resultados

Consulta el significado, dónde aparece y qué puedes concluir de cada término. Los equivalentes ingleses ayudan a reconocer documentación externa.

<a id="glossary--recipe"></a>

### Receta, paso y cola (recipe, step, queue)

Una receta es una secuencia guardada; un paso transforma la salida del anterior; la cola ordena trabajos. Aparecen en Recetas y Actividad. Ejemplo: redimensionar → JPG → quitar metadatos. Una tarea pesada se ejecuta a la vez; cancelar la actual no vacía toda la cola.

<a id="glossary--simulation"></a>

### Simulación (simulation)

Vista previa de entrada, compatibilidad, advertencias y destino orientativo, en Convertir → Simular. No modifica archivos ni calcula el peso final. Algunas rutas de salidas múltiples se concretan al ejecutar.

<a id="glossary--output"></a>

### Original, salida, destino y sufijo (original, output, destination, suffix)

Original es la entrada; salida es lo generado; destino es la carpeta de guardado; sufijo es texto añadido al nombre. Aparecen en Convertir/Recetas/Guardado. demostracion.csv puede generar demostracion-metatron.md. Mover a favoritos mueve el original: no es una salida nueva.

<a id="glossary--markdown"></a>

### Markdown (.md)

Texto simple con marcas para títulos, listas y tablas, como # Título o | columna |. Aparece como formato Markdown y en Documento a Markdown. Se puede abrir en un editor de texto; no conserva el diseño exacto de Word/PDF.

<a id="glossary--csv"></a>

### CSV y TSV

Tablas de texto separadas por comas o tabulaciones. Aparecen como formatos tabulares y en extracción de tablas. En el ejemplo curso,estudiantes es la cabecera. No guardan varias hojas, macros ni diseño; revisa separadores, tildes y valores.

<a id="glossary--json"></a>

### JSON

Texto estructurado con campos y valores. Se usa en tablas exportadas, recetas .metatron.json, historial y comprobantes. Un JSON no es necesariamente basura: puede ser contenido, configuración o evidencia de una operación. Antes de borrarlo identifica su función.

<a id="glossary--receipt"></a>

### Comprobante y SHA-256 (receipt, digest/hash)

El comprobante metatron-<UUID>.json registra resultados, rutas, bytes y huellas SHA-256. La huella identifica los bytes: cambiar un byte cambia la huella esperada. Se usa para verificación/Deshacer, no para probar fidelidad visual, autoría, seguridad o calidad. URL es una ubicación; UUID es un identificador.

<a id="glossary--verification"></a>

### Salida verificada (verified output)

Mensaje de Actividad tras controles de estructura, lectura y registro de integridad. No garantiza que un documento se vea igual ni que todo un vídeo esté decodificado: algunas comprobaciones multimedia inspeccionan metadatos y el primer paquete. Revisa el contenido real antes de compartir.

<a id="glossary--provenance"></a>

### Procedencia y paquete documental (provenance, document package)

Según los pasos y el motor, un paquete puede reunir Markdown, imágenes, tablas y archivos como procedencia.json que indican fuente, motor y advertencias. Aparece en Documento para análisis y Paquete de investigación. Mantenlos juntos para interpretar el resultado; no todos son comprobantes opcionales.

<a id="glossary--ocr"></a>

### OCR y capa de texto (optical character recognition)

OCR reconoce caracteres dentro de una imagen; una capa de texto ya contiene caracteres seleccionables en un PDF. Aparecen en Texto, PDF a texto editable y Biblioteca. Vision puede usar OCR si no hay texto. Ejemplo: 0 puede confundirse con O; revisa cifras y nombres. El OCR nativo usa español/inglés.

<a id="glossary--metadata"></a>

### Metadatos y EXIF (metadata)

Datos descriptivos como cámara, fecha y ubicación; EXIF es una forma habitual en imágenes. Aparecen en Calidad y Quitar metadatos. Retirarlos puede mejorar privacidad, pero no borra información visible, nombres ni necesariamente todos los metadatos de cada formato.

<a id="glossary--alpha"></a>

### Transparencia o alfa (alpha)

Canal que permite píxeles transparentes, habitual en PNG. Afecta conversiones y recorte de fondo. JPG/BMP no conservan ese canal y la salida se aplana sobre blanco. Revisa los bordes y el fondo en la imagen real.

<a id="glossary--size"></a>

### Peso, bytes, KB y MB (file size)

Peso es espacio de archivo, no dimensiones. Se muestra en Actividad; Limitar tamaño usa KB decimales: 1 MB = 1.000.000 bytes y 1 KB = 1.000 bytes, de modo que 500 KB = 500.000 bytes. Los formateadores de macOS pueden mostrar otras unidades/redondeos. El peso final solo se conoce tras convertir.

<a id="glossary--resolution"></a>

### Resolución, px y dpi/DPI (resolution)

px cuenta píxeles; 1600 px de lado mayor limita dimensiones. dpi relaciona píxeles con pulgadas al renderizar/imprimir. Aparecen en recetas, Calidad y PDF. Más dpi suele aumentar detalle y peso; no recupera detalle que el original no tenía.

<a id="glossary--quality"></a>

### Calidad y compresión (quality, compression)

Un ajuste del codificador, no un porcentaje de información conservada. Aparece en Calidad y Salida de recetas. 80 % no garantiza 80 % del tamaño ni 80 % de fidelidad. Una compresión puede perder detalle o rasterizar texto; abre la salida y revisa.

<a id="glossary--difference"></a>

### Diferencia visual (%)

Proporción de píxeles distintos en Comparar PDF, con su umbral y escala de renderizado. No mide palabras cambiadas, significado ni exactitud del documento. Una página ausente se marca 100 %. Cambios pequeños de posición pueden aumentar el porcentaje.

<a id="glossary--engine"></a>

### Motor, adaptador y códec (engine, adapter, codec)

Un motor ejecuta una conversión; un adaptador conecta un motor externo; un códec codifica/decodifica audio o vídeo. Aparecen en Motores/Documentos y errores. FFmpeg, LibreOffice, Ghostscript, MarkItDown y Docling cumplen funciones diferentes. Tener un .mp4 no garantiza que su códec esté admitido.

<a id="glossary--index"></a>

### Índice y etiqueta sugerida (index, suggested tag)

La Biblioteca guarda texto extraído y propone una categoría por palabras clave. Un índice ayuda a buscar, pero puede estar incompleto por OCR o por el límite de 100.000 caracteres. Investigación es una sugerencia, no validación académica ni clasificación garantizada.

<a id="glossary--undo"></a>

### Retención, Deshacer y archivo de recuperación (retention, undo)

Retención controla cuánto tiempo conservas registros de Actividad. Deshacer tiene alcances distintos según la notificación, el trabajo o un movimiento. Undo/ del perfil guarda salidas retiradas por Actividad. Borrar registros quita accesos de recuperación, pero no borra originales/resultados. No es un respaldo completo.

<a id="glossary--lan"></a>

### LAN, HTTP y enlace temporal

LAN es la red local compartida por tus dispositivos. HTTP es el protocolo del enlace de Enviar por LAN y aquí no cifra los datos. El enlace sirve el primer archivo seleccionado durante hasta 10 minutos. Úsalo en una red de confianza y detén la transferencia al terminar.

<a id="glossary--cli"></a>

### CLI, Terminal y PATH

La CLI es la interfaz de comandos de Terminal. metatron-cli es el ejecutable incluido; metatron es el enlace opcional instalado en una carpeta que confirme el instalador, por ejemplo /opt/homebrew/bin, /usr/local/bin o ~/.local/bin. PATH es la lista de carpetas donde Terminal busca comandos. Si no encuentra metatron, usa la ruta del ejecutable o configura PATH; no significa que la conversión esté dañada.

<a id="glossary--performance"></a>

### CPU, Metal, memoria unificada y ms

CPU es el procesador general; la GPU es el procesador gráfico y Metal permite ejecutar tareas en ella. La memoria unificada se comparte entre procesadores de Apple Silicon. ms son milisegundos: 1.000 ms = 1 s. Se muestran en Rendimiento y motores. Una medición sintética no predice todo el trabajo ni garantiza uso del Neural Engine.

<a id="glossary--model"></a>

### Modelo local, idioma y Apple Intelligence

Un modelo es un recurso de reconocimiento o generación. El idioma de Speech corresponde a la grabación y es independiente del idioma de la interfaz. Apple Intelligence alimenta el asistente opcional, no todas las conversiones. Tener M1 o un modelo Speech preparado no garantiza que todas las funciones de IA estén disponibles.

<a id="glossary--raster"></a>

### Rasterizar

Convertir texto/dibujo a píxeles de imagen. Aparece al comprimir PDF al máximo, anonimizar y comparar. La página puede parecerse, pero perder texto seleccionable, enlaces o estructura. Un OCR posterior no reconstruye necesariamente lo perdido.

<a id="glossary--media"></a>

### FPS, Hz/kHz y mono

FPS son fotogramas por segundo de vídeo o animación. Hz/kHz es la frecuencia de muestreo de audio; 16 kHz son 16.000 muestras por segundo. Mono combina un canal; estéreo usa dos. Aparecen en calidad y operaciones multimedia. Más FPS o kHz no recupera detalle ausente ni garantiza mejor sonido.

<a id="glossary--signing"></a>

### Firma ad hoc, Team ID y notarización

La firma ad hoc local identifica el contenido firmado, pero no aporta una identidad de desarrollador Apple (Team ID). La notarización es otra revisión de distribución de Apple. Aparecen como requisitos de instalación/Atajos. Esta distribución usa firma local; no la interpretes como notarización ni como habilitación de acciones de archivos de Atajos.
