# METATRON 2.3.2 · fiabilidad, Excel y respuesta contextual

**1 de diciembre de 2026 · build 12 · Apple Silicon · firma local ad hoc.**

Esta entrega reúne los tres bloques de revisión sobre 2.3.1: [metadatos y recursos](acceptance/AUDIT-A1-A3-2026-12-01/README.md), [Excel por hojas](acceptance/AUDIT-A2-2026-12-01/README.md) y [verificación/respuesta](acceptance/AUDIT-A4-A5-2026-12-01/README.md).

## Cambios

- Redimensionar y limitar tamaño conservan los metadatos EXIF/GPS/XMP compatibles, con orientación y dimensiones actualizadas. Un límite incompatible con su conservación falla con explicación; no se retiran metadatos sin pedirlo.
- Se consulta el tamaño actual después de recodificar y en cada muestra de carpetas vigiladas. La vigilancia vuelve a comprobar tipo, fecha y tamaño; rechaza una sustitución por enlace simbólico.
- Las bandejas cerradas liberan panel y contenido.
- XLSX respeta orden lógico y relaciones: primera visible, activa, por nombre o todas (incluidas ocultas). Ajustes, recetas y CLI comparten la elección. Cada salida múltiple identifica su hoja; hay advertencias de valores guardados y pérdidas de diseño.
- Audio/vídeo comprueban duración y presencia de pistas según la operación. Silenciar exige ausencia de audio; recortar/unir verifican la duración solicitada; mono comprueba un canal. La compresión permite reducir dimensiones, conservando proporción.
- AAC nativo usa una tasa seleccionada por Core Audio, evitando el fallo reproducido de 256 kb/s fijos con audio de 16 kHz.
- La escritura de imágenes verifica dimensiones codificadas y PDF de imágenes comprueba su número de páginas. Antes de publicar se comprueba integridad básica y se vuelven a analizar JSON/PLIST; CSV/TSV comprueban UTF-8, ausencia de NUL y cierre de comillas.
- Aperturas seguidas desde Finder se agrupan durante 40 ms, conservando archivos distintos y eliminando duplicados. Una selección radial visible e idéntica mantiene su estado; no se reconstruye la ventana. Los callbacks de mostrar, progreso y cierre se limitan a su generación. Las ventanas principales no se activan por cada archivo recibido: se corrigió el atasco reproducido en SwiftUI.

## Validación

195 funciones de prueba sin fallos; 13 funciones dirigidas también en release. En M1, una ráfaga de 31 aperturas con 50 PNG recibió las 31 solicitudes en 14 entregas, con última presentación a 1,848 s y p95 de preparación de 62,19 ms. Es un ensayo sintético y no mide píxeles visibles. Detalles, paquete y huellas en el informe A4/A5. La suite incluye regresiones de los tres bloques y verificación del ZIP real: firma, arm64, recursos, tres App Intents, Excel, audio de 16 kHz, comprobantes y carpeta vigilada con Ctrl+C.

## Validación continua

La CI ejecuta las pruebas y el empaquetado en macOS 26 Intel; la distribución pública sigue siendo arm64 y se verifica en el M1 local. Se fijó el SDK correspondiente a Xcode y se añadió captura de stacks tras 90 s sin salida de Swift Testing. El primer ensayo paralelo en el runner ARM virtual quedó detenido hasta el timeout; otro trabajo ARM no obtuvo runner. No se presenta esa ejecución como validada. Los ensayos locales paralelo y secuencial completaron las 195 funciones.

## Límites que se mantienen

- Firma ad hoc, sin notarización Apple. Las acciones nativas de Atajos siguen condicionadas a una identidad/Team ID Apple; no se anuncia su ejecución como validada.
- macOS 14–25 conserva su condición de compatibilidad experimental; el ensayo local corresponde a macOS 27.3 en M1. Audio a texto de Apple requiere macOS 26+, hardware/modelo compatibles e idioma instalado.
- La verificación multimedia compara propiedades y presencia de pistas y lee una muestra/paquete inicial; no decodifica el contenido completo ni certifica fidelidad perceptual, todas las pistas alternativas, subtítulos o metadatos. La tolerancia de duración es 0,1–0,5 s (2 %, acotado).
- Formatos que AVFoundation no puede inspeccionar requieren ffprobe local, instalado junto a FFmpeg. No se descarga automáticamente.
- CSV/TSV no se validan contra todos los dialectos posibles. XLSX exporta valores almacenados; no recalcula fórmulas ni conserva todos los estilos o gráficos. Se mantiene el límite de un millón de celdas expandidas por selección.
- PDF/Office puede sustituir fuentes o cambiar disposición; se conserva el original para revisar. No se afirma fidelidad universal ni independencia completa de las bases históricas.
- Los tiempos del contexto miden recepción/preparación y solicitud de ventana; no la latencia del compositor hasta el píxel visible.

METATRON conserva la atribución MIT de Kumquat. Tangerine sigue siendo referencia investigada, sin incorporar su código propietario. Creado por Sebastián Pastén F.
