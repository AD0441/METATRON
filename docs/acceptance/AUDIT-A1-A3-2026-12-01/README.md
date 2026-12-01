# Primer bloque de fiabilidad · A1 y A3

> Corte histórico de este bloque: las referencias a 2.3.1 instalada corresponden al momento de sus pruebas. Los tres bloques se integran en [2.3.2 build 12](../../RELEASE-2.3.2.md); la comprobación final está en [A4/A5](../AUDIT-A4-A5-2026-12-01/README.md).

**Fecha:** 1 de diciembre de 2026. **Base:** `d0ba9ca83fe77b54097f097ddd9e249405eee9f5` (2.3.1 build 10). **Rama:** `codex/audit-reliability`.

Aplicación del primer bloque de la [auditoría](../../AUDIT-TANGERINE-2.0.4-2026-11-30.md): calidad de imágenes y ciclo de vida de las bandejas. Los cambios son propios de METATRON; no incorporan código distribuido de Tangerine ni nuevas dependencias.

## Comportamiento corregido

- **A1:** «Limitar tamaño» respeta `preserveMetadata`. Redimensionar y limitar conservan los campos EXIF/GPS y XMP compatibles con ImageIO cuando se solicita. La orientación se normaliza después de girar los píxeles; las dimensiones EXIF y los alias TIFF de XMP que se conservan se actualizan tras redimensionar. Ambos pasos pueden encadenarse sin perder el marcador XMP de la muestra.
- Si no se alcanza el límite conservando los metadatos, el trabajo falla con una explicación y retira sus temporales. El usuario puede aumentar el límite o cambiar su preferencia. No se desactiva la conservación de forma implícita.
- **Fallo adicional reproducido durante A1:** `URL.resourceValues` devolvía el peso anterior de una ruta que se estaba recodificando. Una sonda de Foundation devolvió `cached=1000 actual=10` después de reescribir el mismo archivo. `FileIntegrity.bytes` consulta ahora los atributos actuales. Esto permite reconocer los resultados reducidos que ya cumplen el límite.
- **Muestreo de carpetas:** el vigilante reutilizaba la misma caché de URL entre muestras. Dos pruebas previas a la corrección devolvieron tamaño/fecha antiguos y aceptaron como regular un archivo reemplazado por un enlace simbólico. Cada muestra invalida ahora esos datos antes de comprobar tipo, tamaño y modificación.
- **A3:** la bandeja mantiene un delegado compartido de cierre. Al recibir `windowWillClose`, retira el panel del almacén y libera su contenido. Cerrar una bandeja conserva las demás que siguen abiertas.

## Pruebas y evidencia

Los tests nuevos están en [RecipeMetadataTests.swift](../../../Tests/MetatronWorkflowTests/Execution/RecipeMetadataTests.swift), [FileIntegrityTests.swift](../../../Tests/MetatronWorkflowTests/Execution/FileIntegrityTests.swift), [FloatingShelfTests.swift](../../../Tests/MetatronAppTests/Workbench/Stores/FloatingShelfTests.swift) y las dos nuevas regresiones de [FolderWatcherTests.swift](../../../Tests/MetatronCoreTests/FolderWatcherTests.swift).

| Comprobación | Alcance |
| --- | --- |
| Antes de corregir | La base reproducía la pérdida EXIF/GPS, la eliminación implícita de metadatos para cumplir 1 KB y la retención de paneles y contenido. La extracción de `makePanel` solo separó construcción/presentación, conservando la retención original. |
| Conservación activada/desactivada | JPEG con orientación EXIF 6, comentario, GPS y marcador XMP propio; limitar, redimensionar y encadenar ambos, seis combinaciones. Dimensiones y SHA-256 del original verificados. |
| Reducción obligatoria | Imagen con ruido determinista de 512×256. Límite calculado a partir de una codificación a calidad mínima; exige reducir dimensiones y actualizar EXIF. |
| Límite imposible | Imagen de 8×8 con comentario de 16 KB y objetivo de 1 KB. Conservar falla sin publicar; retirar metadatos permite cumplir el límite. Original intacto. |
| Composición y cancelación | Quitar metadatos antes de limitar no restaura los campos; cancelar después de procesar y antes de publicar conserva el original y no deja salidas parciales. |
| Reescritura de tamaño | Misma URL con 4096 → 64 → 8192 bytes, incluyendo lectura previa que ceba la caché de Foundation. |
| Muestras de carpetas | Cambios de tamaño, reescritura del mismo tamaño con fecha distinta y sustitución por un enlace simbólico después de cebar la caché. |
| Pausa/reinicio | Se compara el estado tras `stop()` con el estado posterior a la pausa, sin exigir que un temporizador de 60 ms se reanude antes de una muestra de 150 ms. Un evento ya entregado antes de parar es válido; no se admiten eventos nuevos durante la pausa ni se reprocesan sus llegadas al reiniciar. |
| Ciclo de vida | Referencias débiles de panel y contenido nulas tras veinte ciclos de construcción/cierre; segunda bandeja abierta permanece retenida hasta su propio cierre. |
| Suite completa debug | 50 XCTest y 97 Swift Testing: **147 funciones de prueba**, cero fallos y cero omisiones. Los casos parametrizados se cuentan dentro de su función. |
| Release | Compilación optimizada de app/CLI y **14 funciones en cuatro suites**, cero fallos. Incluye las regresiones dirigidas y el vigilante. |
| CLI release | La muestra EXIF de la auditoría se volvió a ejecutar con el binario corregido: comentario conservado, 256×128, dentro de 500 KB y original intacto. |

Los tests AppKit verifican propiedad y liberación de objetos sin mostrar ventanas. No constituyen una inspección visual ni un perfil de RAM. No se repitió el ensayo de treinta minutos porque no se modificó la cola ni las aperturas contextuales.

Se ejecutó en una copia temporal fuera de Escritorio/iCloud, usando la toolchain de Xcode (Apple Swift 6.4.2, arm64). El primer intento de suite completa omitía en esa copia `docs/assets/icon.png`; se repuso el fixture del repositorio y se repitió la suite correctamente. Los avisos previos de concurrencia en tests Swift 5 y la deprecación de `--build-system native` siguen fuera del alcance de estas correcciones.

Resultados estructurados y huella del fuente probado en [results.json](results.json); resúmenes de [debug](debug-tests.txt) y [release](release-tests.txt). El inventario y SHA-256 de todos los fuentes/tests y Package.swift coincidieron entre el repositorio y la copia compilada.

## Reproducción

Desde una copia completa del repositorio:

```sh
./script/test.sh --filter 'RecipeMetadataTests|FloatingShelfTests|FileIntegrityTests|FolderWatcherTests'
./script/test.sh
./script/test.sh --configuration release --filter 'RecipeMetadataTests|FloatingShelfTests|FileIntegrityTests|FolderWatcherTests'
```

## Límites de esta pasada

- La garantía comprobada corresponde a los pasos `resize` y `targetSize` y a las muestras descritas. No certifica todos los metadatos propietarios, formatos ni motores; otras acciones pueden tener sus propias pérdidas pendientes de revisar.
- ImageIO omite en JPEG los alias `tiff:ImageWidth`/`tiff:ImageLength` de la muestra; las dimensiones EXIF y las del archivo deben corresponder a los píxeles. En PNG los alias permanecen y se comprueba su actualización. La conservación no garantiza todos los campos de cada formato.
- «Limitar tamaño» sigue produciendo JPEG, con pérdida de transparencia ya anunciada por la simulación. Conserva el presupuesto y el número de intentos existentes.
- No se modifican preferencias del usuario ni originales. La versión publicada e instalada sigue siendo 2.3.1 build 10; este bloque queda en desarrollo, sin nueva release ni sustitución de la app instalada.

## Siguientes bloques y criterio de salida

1. **A2 · Excel fiable:** resolver `workbook.xml` y sus relaciones; elegir primera visible, activa, por nombre o todas; persistir elección en recetas y CLI. Probar orden lógico distinto de `sheet1.xml`, hojas ocultas, Unicode y nombres duplicados de salida. Explicar qué hojas se exportan y las pérdidas de fórmulas/estilos/gráficos. Medir lectura por eventos después de corregir la selección.
2. **A4/A5 · Garantías y respuesta:** validar propiedades esperadas por acción con un corpus multimedia; agrupar aperturas y descartar callbacks de generaciones anteriores. Comparar preparación, espera y renderizado por separado.
3. **Documentos y recursos:** modos de apariencia/editabilidad y presupuestos medidos de píxeles, páginas, celdas y temporales. Mantener los motores pesados opcionales y la firma local acordada.
