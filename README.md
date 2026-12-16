<div align="center">
  <img src="docs/assets/brand/app-icon.png" width="112" alt="Icono de METATRON">
  <h1>METATRON</h1>
  <p><strong>Ordena tus archivos. Recupera tu tiempo.</strong></p>
  <p>Convierte, organiza y automatiza archivos desde tu Mac.</p>
  <p>
    <img alt="macOS 14 o posterior" src="https://img.shields.io/badge/macOS-14%2B-183B4A?style=flat-square&amp;logo=apple&amp;logoColor=white">
    <img alt="Apple Silicon" src="https://img.shields.io/badge/Apple_Silicon-arm64-365D72?style=flat-square">
    <img alt="Versión 2.4.0" src="https://img.shields.io/badge/versi%C3%B3n-2.4.0-58616B?style=flat-square">
  </p>
  <p><a href="https://github.com/AD0441/METATRON/releases/tag/v2.4.0">Descargar 2.4.0</a> · <a href="#qué-nos-diferencia">Ventajas</a> · <a href="#en-uso">En uso</a> · <a href="#empezar">Empezar</a> · <a href="docs/FEATURES.md">Alcance</a> · <a href="https://ko-fi.com/C0C51WQ1T0">Apoyar</a></p>
</div>

![METATRON: cubo de acciones sobre un archivo del escritorio, logo sobre el nombre y eslogan. Simplicidad con impacto.](docs/assets/promo/photographic-cover.png)

*Composición promocional generada con IA a partir de recursos reales de la app. [Procedencia y capturas originales](docs/assets/promo/photographic-cover.md).*

**METATRON** reúne conversiones de archivos, recetas de varios pasos, carpetas favoritas y una cola con resultados verificables. Su identidad parte del cubo de Metatrón: círculos y conexiones, con una interpretación gráfica propia y sin figuras antropomórficas.

**Creado por Sebastián Pastén F.** Construido sobre [Kumquat](https://github.com/iandifilippo/Kumquat), bajo MIT, e inspirado en el flujo de trabajo de Tangerine. Se conserva la atribución de la base en [UPSTREAM.md](UPSTREAM.md).

> Nuevo en 2.4.0: ayuda integrada en español e inglés, búsqueda, guías por tarea, glosario y ejemplo CSV. [Manual en español](docs/help/es.md) · [English manual](docs/help/en.md) · [Notas de entrega](docs/RELEASE-2.4.0.md).

## Simplicidad con impacto

**Concéntrate en lo que vale la pena.** Creamos herramientas nativas para Mac que reúnen lo necesario en un flujo claro: menos pasos repetidos, decisiones visibles y control sobre tu trabajo. En METATRON, eso significa resolver las tareas repetidas con archivos y volver al trabajo que estabas haciendo.

Compartimos una filosofía y una [identidad visual](docs/FAMILY.md); cada aplicación conserva su propósito, su sello y sus límites.

## Qué nos diferencia

| Lo que necesitas | Nuestra ventaja práctica | Alcance que debes conocer |
| --- | --- | --- |
| Repetir una tarea con varios pasos | Recetas editables con calidad, metadatos y destino; simulación antes de ejecutar. | El resultado y los formatos disponibles dependen de cada motor. |
| Revisar un lote y sus salidas | Cola, actividad exportable, hashes y recibos en el mismo espacio de trabajo. | La fidelidad de documentos complejos requiere revisión. |
| Actuar desde donde estás trabajando | Acceso contextual, destinos favoritos y seis presentaciones con las mismas acciones. | Las acciones nativas de Atajos siguen bloqueadas en la distribución ad hoc. |

Sobre la base MIT de **Kumquat**, METATRON añade su espacio de trabajo, recetas encadenadas y publicación verificable. **Tangerine** ya ofrece [conversión local y acciones contextuales](https://www.tangerineformac.com/press); el aporte de METATRON es reunir esos accesos con la cola, las recetas y la revisión de resultados. [Comparativa, atribuciones y límites](docs/COMPARISON.md).

## Mejoras respecto a Kumquat y Tangerine

METATRON amplía la base MIT de Kumquat con un espacio de trabajo, recetas encadenadas, destinos predefinidos, actividad exportable y publicación de salidas con hashes y recibos. Tangerine es la referencia del gesto contextual; su código propietario no forma parte del proyecto.

La [comparativa con Kumquat, Tangerine y las versiones anteriores](docs/COMPARISON.md) distingue funciones heredadas, mejoras propias y limitaciones. El procesamiento local, OCR y Markdown no se presentan como novedades exclusivas.

**Versión: [METATRON 2.4.0](https://github.com/AD0441/METATRON/releases/tag/v2.4.0), build 15, para Apple Silicon.** Incorpora ayuda local en español e inglés con 21 temas, 26 términos de glosario y un ejemplo para conseguir el primer resultado. Conserva las conversiones, recetas, transcripción local y comprobantes de las versiones anteriores. La firma sigue siendo local ad hoc. Consulta las [notas y límites de la entrega](docs/RELEASE-2.4.0.md).

## Ayuda de uso · español e inglés

La ayuda se abre en **Ayuda → Ayuda de METATRON / Help → METATRON Help**, desde el icono superior o con el signo de interrogación de la barra y de Ajustes. Incluye búsqueda, guías por tarea, glosario y resolución de problemas; funciona sin conexión y sigue el idioma elegido en la app (español/inglés; otros idiomas usan inglés).

[Manual en español](docs/help/es.md) · [English manual](docs/help/en.md) · [Mantenimiento y validación](docs/help/README.md). Las guías conservan las etiquetas españolas que algunas pantallas todavía muestran con la interfaz inglesa.

## Audio a texto · Apple local

Transcribe archivos de audio a **TXT o Markdown** con Apple Speech local. Requiere macOS 26 y un Mac compatible; el idioma se elige en **Ajustes → Documentos → Audio a texto**. La descarga del modelo es explícita. Conserva el audio original e integra recetas, carpetas vigiladas y CLI. No genera resumen. [Guía y validación](docs/AUDIO-TRANSCRIPTION.md).

## Requerimientos y trabajo pendiente

La [especificación de requerimientos](docs/REQUIREMENTS.md) consolida las decisiones de producto, los criterios de aceptación y las prioridades. La [matriz de estado](docs/STATUS.md) distingue funciones implementadas, mejoras parciales, validaciones pendientes y el cierre de 2.3.1 y las ampliaciones posteriores. También está disponible como [CSV para revisión](docs/REQUIREMENTS_REVIEW.csv).

## Cubo de Metatrón · 2.3.1

Vistas nativas renderizadas con archivos sintéticos. La estructura principal está reforzada y los espacios entre círculos son transparentes. No son capturas interactivas del escritorio.

| Claro | Oscuro |
| --- | --- |
| ![Cubo claro](docs/screenshots/2.3.1-native/cubo-claro.png) | ![Cubo oscuro](docs/screenshots/2.3.1-native/cubo-oscuro.png) |

## En uso

Las imágenes siguientes documentan la interfaz de 2.2 con archivos sintéticos; la geometría y el destino se actualizaron en 2.3.1. La [revisión visual de 2.3.1](docs/REVIEW-2.3.1.md) distingue los renders nativos de las pruebas interactivas.

![Ventana de trabajo de METATRON](docs/screenshots/convertir.png)

| Cubo de Metatrón | Paleta de comandos |
| --- | --- |
| ![Acciones en círculos](docs/screenshots/access-metatron.png) | ![Búsqueda de acciones](docs/screenshots/access-commands.png) |

| Panel flotante | Burbujas |
| --- | --- |
| ![Panel por categorías](docs/screenshots/access-panel.png) | ![Botones circulares](docs/screenshots/access-bubbles.png) |

## Qué puedes hacer

- **Convertir** imágenes, PDF, documentos, datos, audio, vídeo, subtítulos y archivos comprimidos, según el formato y los motores disponibles.
- **Exportar Markdown** desde PDF, imágenes con OCR, documentos, tablas y subtítulos. También desde recetas y terminal.
- **Guardar recetas**: combinar pasos, calidad, tamaño, metadatos, sufijo y destino. Simular antes de ejecutar.
- **Organizar** con carpetas favoritas: un clic para mover, resolver nombres repetidos y deshacer el último movimiento.
- **Revisar Actividad**: buscar, filtrar, exportar y limpiar registros; conservar todo, 7, 14 o 30 días. Limpiar el historial conserva los archivos.
- **Trabajar con PDF**: comparar páginas visualmente, organizar, dividir, unir, proteger y producir copias rasterizadas con términos retirados.
- **Usar herramientas locales**: OCR y sujetos con Vision; asistente de Apple Intelligence cuando el sistema lo declara disponible.

Consulta la [matriz de funciones y límites](docs/FEATURES.md). La conversión de documentos complejos y tablas OCR requiere revisar el resultado; no se promete fidelidad universal.

## Seis formas de trabajar

Elige en **Ajustes → General → Presentación**. Todas comparten las acciones y los destinos configurados.

| Presentación | Para qué sirve |
| --- | --- |
| **Cubo de Metatrón** | Círculos flotantes sobre el entorno, con el archivo en el centro y las conexiones geométricas. Sin marco, barra de título ni fondo rectangular. |
| **Ruleta clásica** | Sectores radiales para quienes prefieren el gesto tradicional. |
| **Menú compacto** | Acciones agrupadas en una lista, con nombres completos. |
| **Panel flotante** | Pestañas de conversión, herramientas, acciones, destinos, recetas y documentos. |
| **Paleta de comandos** | Buscar `md`, `Markdown`, un formato, una herramienta o una carpeta y pulsar Enter. |
| **Burbujas** | Burbujas distribuidas en órbita alrededor del archivo y del cursor, sobre una superficie transparente. |

En la ventana, **Acciones** o **⌘K** abre la presentación elegida. También puedes usar «Abrir con», la barra de menús y la selección de Finder. macOS puede pedir permiso para leer esa selección cuando usas el atajo.

Durante un arrastre, los modificadores permiten abrir las categorías:

| Tecla | Categoría |
| --- | --- |
| **Shift** — o el disparador elegido | Convertir; nuevas pulsaciones recorren categorías |
| **Command** | Herramientas |
| **Control** | Acciones de archivos |
| **Option** | Destinos favoritos |
| **Control + Option** | Destinos incluso si Option es el disparador principal |

El cubo, Burbujas y la ruleta muestran hasta doce acciones por categoría. En los tres, pulsa el centro, Tab o espacio para cambiar de categoría; Escape o un clic fuera los cierra. El círculo central muestra el icono del archivo. Solo los círculos de acción aceptan el archivo soltado; los huecos entre ellos no activan operaciones. Las listas y la paleta permiten buscar las acciones disponibles de las seis familias. Los iconos tienen ayuda contextual con el nombre completo.

## Recetas, documentos y automatización

Ejecuta tus recetas desde los círculos de **Recetas** y **Documentos**, desde la CLI. También se incluyen tres acciones App Intents para Atajos: aparecen en su buscador, pero **esta compilación ad hoc no puede ejecutarlas porque carece de un Team ID Apple**. La ejecución nativa debe validarse tras firmar con una identidad Apple. «Preparar para la web» y «Documento para análisis» son secuencias explícitas que puedes editar; no necesitan un modelo de lenguaje.

Las acciones y recetas se filtran según todos los archivos seleccionados y los motores disponibles: por ejemplo, un Excel o texto no ofrece transcripción de audio. El editor también filtra el siguiente paso según el resultado de los anteriores. La ejecución valida la cadena antes de crear salidas; las carpetas vigiladas omiten las entradas incompatibles.

La simulación muestra el peso de entrada, resolución y posibles pérdidas. Actividad muestra los tamaños reales después de verificar las salidas. La exportación básica de DOC/DOCX/ODT a PDF utiliza la vista previa local de macOS para conservar tablas, colores e imágenes de encabezado. Las fuentes, los saltos y la repetición de encabezados/pies pueden variar; revisa el PDF antes de compartirlo. No requiere instalar LibreOffice. El procesamiento documental incluye OCR, Markdown con procedencia, imágenes raster incrustadas compatibles y combinación de imágenes, PDF y documentos en un PDF final. MarkItDown y Docling son motores opcionales configurables: consulta [Documentos](docs/DOCUMENTS.md) y los [límites de la versión](docs/PREPUBLICATION.md).

## Barra superior y segundo plano

METATRON mantiene **una sola instancia**. Cerrar la ventana conserva la app en la barra de menús. Su símbolo permite abrir la ventana, acceder a Recetas o Actividad, pausar automatizaciones, ocultar o mostrar el Dock, abrir Ajustes y **salir completamente**. «Dejar en segundo plano» oculta ventana y Dock; «Iniciar en segundo plano» controla el próximo inicio. La integración utiliza la barra de menús de macOS, junto a los controles del sistema.

Pausar detiene los nuevos accesos contextuales y la recepción de carpetas vigiladas. El trabajo ya activo termina su paso; no se borran originales.

## Apariencia y organización

Cinco paletas sobrias: **Petróleo, Bosque, Grafito, Pizarra y Burdeos**. Las superficies y el texto usan colores semánticos del sistema; el acento se adapta a claro y oscuro.

En **Ajustes → Organización**, añade carpetas, ponles nombre y ordena tus favoritos. En **Ajustes → Guardado**, elige si las conversiones nuevas se guardan junto al original, en una subcarpeta con nombre o en una carpeta fija. Un destino explícito de la receta tiene prioridad. Las recetas antiguas ejecutadas directamente desde la CLI mantienen su subcarpeta Metatron si no indican destino. La publicación verifica salidas, crea hashes y evita reemplazar archivos existentes. Puedes desactivar el comprobante JSON en Guardado; Actividad mantiene los datos de verificación y reversión. Esta preferencia no elimina resultados cuyo formato sea JSON ni los archivos de contenido y procedencia de los paquetes documentales. Las carpetas vigiladas requieren un destino fuera de las entradas vigiladas para evitar ciclos. Los originales se conservan durante las conversiones; **Mover** es una acción explícita distinta.

Deshacer una salida comprueba que no haya cambiado y la archiva para recuperación. La limpieza o caducidad de un registro retira su acceso a Deshacer, sin borrar archivos. Los movimientos guardan un registro reversible del último traslado.

## Empezar

[Descargar METATRON para Apple Silicon](https://github.com/AD0441/METATRON/releases/latest) · [Compilar desde el código](#empezar)

El binario declara macOS 14 como mínimo. Esta entrega se ha comprobado en macOS 26 (CI) y macOS 27.3 (M1 de 8 GB); macOS 14–25 conserva compatibilidad declarada, pendiente de ejecución y considerada experimental. Para compilar se requiere Xcode con Swift 6.2 o posterior; la compilación local utilizó Swift 6.4. Las acciones de archivos de Atajos requieren macOS 15+. Apple Intelligence requiere macOS 26+ y disponibilidad del modelo en el sistema.

```sh
git clone https://github.com/AD0441/METATRON.git
cd METATRON
./script/build_and_run.sh
```

El script crea **`dist/METATRON.app`** con **`metatron-cli`** dentro del paquete, con compilación release y firma local ad hoc. El proyecto Xcode genera los metadatos de App Intents; SwiftPM mantiene el núcleo, la CLI y las pruebas. La compilación usa una copia temporal para evitar bloqueos de coordinación de Escritorio/iCloud. Usa Xcode mediante `DEVELOPER_DIR` sin cambiar la configuración global. La firma local no equivale a notarización de Apple.

```sh
./script/test.sh
./script/build_and_run.sh --verify
./dist/METATRON.app/Contents/MacOS/metatron-cli convert archivo.pdf --to md
./dist/METATRON.app/Contents/MacOS/metatron-cli simulate foto.png --to jpg
./dist/METATRON.app/Contents/MacOS/metatron-cli engines
```

FFmpeg, WebP, LibreOffice y Ghostscript amplían algunas rutas. Se detectan localmente; METATRON no los descarga automáticamente. El envío LAN actual ofrece un enlace HTTP temporal: úsalo en una red de confianza; todavía no implementa el protocolo cifrado de LocalSend.

Las instalaciones previas de Citrino pueden copiar sus preferencias y espacio de trabajo al primer inicio; se conserva la copia anterior.

## Apple Silicon: medir antes de acelerar

SwiftUI/AppKit, ImageIO, PDFKit, AVFoundation y Vision forman la base nativa. Core Image comparte un contexto Metal; la cola limita el trabajo pesado a una tarea simultánea y usa lectura por bloques para hashes y transferencias.

La reducción simple de imágenes usa Core Graphics porque fue más rápida que la ruta Metal ensayada en el M1. No se fuerza la GPU para operaciones donde añade coste.

En un PDF sintético de 24 páginas, la imagen larga pasó de **524 MB a 117 MB** de memoria residente máxima y de **2,52 a 1,18 segundos**. La nueva ruta dibuja en un solo lienzo limitado a **24 megapíxeles y 32.000 px de alto**. Su resolución es menor: esta medición no compara la misma cantidad de píxeles ni representa el rendimiento de toda la aplicación. [Datos y límites de medición](docs/performance-pdf-m1.json).

Vision y macOS deciden el uso del hardware. No se afirma disponer de un modelo propio entrenado ni una ejecución garantizada en Neural Engine.

## Contribuir

Los aportes son bienvenidos: [errores y propuestas](https://github.com/AD0441/METATRON/issues), pruebas con formatos reales anonimizados, accesibilidad, traducciones y rendimiento medido. Consulta [CONTRIBUTING.md](CONTRIBUTING.md) y [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md).

Antes de integrar motores adicionales, revisamos coste de memoria, distribución, licencia y fidelidad. Las siguientes propuestas están en [IDEAS.md](docs/IDEAS.md): reglas de organización, renombrado por lotes, vista previa y extracción estructural opcional.

## Apoyar el proyecto

Los aportes voluntarios ayudan a mantener el desarrollo y las pruebas de METATRON.

[![ko-fi](https://ko-fi.com/img/githubbutton_sm.svg)](https://ko-fi.com/C0C51WQ1T0)

## Identidad y licencia

El símbolo y los iconos de documentación usan geometría original, con SVG, PNG, ICNS y [generador reproducible](script/make_brand.swift). La portada actual aplica la [identidad común de la familia](docs/FAMILY.md) mediante una ilustración promocional generada; conserva el sello propio. La imagen original aportada por el usuario no se redistribuye. [Criterios de identidad y referencias](docs/BRAND.md).

MIT. Se mantiene el copyright de Kumquat y se identifican los aportes de METATRON. No existe afiliación con Tangerine, Apple o los proyectos citados.

<div align="center">
  <p><strong>Simplicidad con impacto.</strong><br>Concéntrate en lo que vale la pena.</p>
  <p><a href="https://github.com/AD0441/NABERIUS">NABERIUS</a> · <a href="https://github.com/AD0441/RAZIEL">RAZIEL</a> · <a href="https://github.com/AD0441/METATRON">METATRON</a> · <a href="https://github.com/AD0441/PAIMON">PAIMON</a> · <a href="https://github.com/AD0441/VAPULA">VAPULA</a></p>
  <p><strong>Creado por Sebastián Pastén F.</strong></p>
  <p><a href="https://www.sebastianpasten.com/desarrollos-aplicaciones-para-mac-software-sdr">Más aplicaciones para Mac</a> · <a href="https://ko-fi.com/C0C51WQ1T0">Apoyar en Ko-fi</a></p>
</div>

La [guía de privacidad](docs/PRIVACY.md) explica almacenamiento local, comprobantes, modelos opcionales y las conexiones que solo se abren por petición explícita.
