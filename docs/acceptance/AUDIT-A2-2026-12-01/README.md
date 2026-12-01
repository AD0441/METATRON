# Excel fiable · segundo bloque A2

> Corte histórico de este bloque: las referencias a 2.3.1 instalada corresponden al momento de sus pruebas. Los tres bloques se integran en [2.3.2 build 12](../../RELEASE-2.3.2.md); la comprobación final está en [A4/A5](../AUDIT-A4-A5-2026-12-01/README.md).

**Fecha:** 1 de diciembre de 2026. **Base:** `7e7e710` (primer bloque A1/A3). **Rama:** `codex/audit-reliability`. Desarrollo posterior a la entrega 2.3.1 build 10.

## Resultado

METATRON resuelve el libro desde `_rels/.rels`, lee `workbook.xml` y sus relaciones y respeta el orden lógico de las hojas. Ya no elige el primer archivo físico de `xl/worksheets`. Las cadenas compartidas también se obtienen por su relación, incluso en rutas distintas de la habitual.

| Elección | Comportamiento |
| --- | --- |
| Primera hoja visible | Predeterminada para recetas anteriores. Primera hoja de celdas visible, en el orden del libro. |
| Hoja activa | Índice almacenado en la primera vista del libro. No consulta una sesión abierta de Excel. Si está oculta, no existe o no es tabular, se pide otra selección. |
| Por nombre | Coincidencia exacta, con equivalencia Unicode. Puede elegir explícitamente una hoja oculta. Un nombre ausente o ambiguo falla sin publicar. |
| Todas | Incluye las ocultas. Una conversión tabular genera un archivo por hoja con ordinal y nombre, sin colisiones tras sanearlos. Las pestañas no tabulares producen un error que pide seleccionar una hoja de celdas. |

La elección se guarda en Ajustes → Calidad → Excel y puede sobrescribirse en cada receta. «Usar ajustes» conserva la herencia; una selección explícita de receta prevalece. La importación de opciones antiguas sigue admitiendo la ausencia del campo nuevo.

Las conversiones XLSX nativas a **CSV, TSV, JSON, HTML, PDF y Markdown** propagan las advertencias a Actividad y a stderr en la CLI. Las salidas de todas las hojas conservan nombres reconocibles al publicar, encadenar conversiones y repetir la receta. PDF/HTML/Markdown incluyen un título que identifica la hoja. Una hoja vacía mantiene su salida y se advierte que no tiene valores guardados.

El procesamiento documental Nativo respeta la selección y reúne las hojas elegidas en secciones de su Markdown. Los motores documentales externos conservan su comportamiento previo si no hay una selección explícita; si se intenta imponer una, se pide elegir Nativo. No se presenta una selección ignorada como aplicada.

## Uso desde terminal

```sh
metatron-cli sheets "Libro.xlsx" --json
metatron-cli convert "Libro.xlsx" --to csv --sheets first-visible -o salida
metatron-cli convert "Libro.xlsx" --to md --sheets active -o salida
metatron-cli convert "Libro.xlsx" --to csv --sheet "Detalle ñ" -o salida
metatron-cli run "Libro.xlsx" --recipe receta.metatron.json --sheets all --json
metatron-cli simulate "Libro.xlsx" --to csv --sheets all
```

`--sheets` y `--sheet` son excluyentes. El selector de CLI sobrescribe la elección guardada en la receta. `--json` conserva stdout como JSON; los avisos se escriben en stderr. Un nombre que parece una opción, como `--json`, se conserva como valor de `--sheet`.

## Pruebas

El [libro sintético](../../../Tests/Fixtures/Spreadsheet/README.md) tiene orden lógico distinto de sus archivos físicos, una hoja oculta, nombres Unicode, un prefijo XML alternativo y hoja activa distinta de la primera visible. Antes de corregirlo, el test devolvía `PHYSICAL_FIRST` en lugar de `LOGICAL_FIRST_VISIBLE`.

- [Lector](../../../Tests/MetatronCoreTests/Spreadsheets/SpreadsheetTests.swift): selección, visibilidad, Unicode, cadenas compartidas, fórmulas con resultado guardado, hojas vacías, nombres que colisionan tras sanear, extensiones XML, XML/relaciones dañadas, rutas y coordenadas.
- [Recetas](../../../Tests/MetatronWorkflowTests/Execution/SpreadsheetWorkflowTests.swift): seis formatos, nombres durante cadenas y repeticiones, cancelación, ausencia de publicación ante errores, simulación sin publicar y Markdown documental Nativo.
- [Ajustes](../../../Tests/MetatronAppTests/SpreadsheetSettingsTests.swift): herencia, prioridad y conservación del comportamiento de motores externos.
- [CLI](../../../Tests/MetatronCLITests/SpreadsheetArgumentTests.swift): modos, nombres Unicode o parecidos a flags, conflictos, valores ausentes y separación de argumentos.

La copia compilada está fuera de Escritorio/iCloud e incluye todos los fuentes, tests, fixtures y Package.swift. Resultados y huellas en [results.json](results.json), con resúmenes de [debug](debug-tests.txt), [release](release-tests.txt) y [CLI](cli-results.json). Los inventarios y SHA-256 de la copia compilada y el repositorio coincidieron, incluido el proyecto Xcode regenerado. La compilación de los controles no sustituye una inspección visual o una prueba de accesibilidad.

## Resultado de verificación y carga M1

- **182 funciones de prueba** en debug: 50 XCTest + 132 Swift Testing, cero fallos y cero omisiones. **35 funciones dirigidas** también pasan con optimización release. Los casos parametrizados se cuentan dentro de su función.
- Xcode compiló la app release arm64 y generó los metadatos de App Intents. La compilación se hizo con `CODE_SIGNING_ALLOWED=NO`; no es una nueva distribución firmada ni una prueba de ejecución de Atajos.
- Diez comprobaciones de la CLI real: listado lógico, predeterminada/activa/nombre/todas, persistencia JSON, sobrescritura desde flags, nombre parecido a un flag, errores sin publicación y simulación. Los nombres de archivos se compararon normalizados a NFC por la representación Unicode del sistema de archivos de macOS.

| Carga sintética | Observación de una ejecución |
| --- | --- |
| Equipo | Apple M1, 8 GiB físicos |
| Datos | 20.000 filas × 5 columnas: 100.000 celdas de datos y 5 de encabezado |
| Entrada / salida | XLSX de 355.527 bytes → CSV de 644.530 bytes; 20.001 filas comprobadas |
| Tiempo observado | 0,430 s de pared, incluyendo arranque del comando |
| Pico RSS reportado por `/usr/bin/time -l` | 32.358.400 bytes, aproximadamente 30,9 MiB |

La medición corresponde a CSV con valores numéricos sencillos y cachés ya utilizadas por las verificaciones previas. No mide la interfaz ni procesos auxiliares de forma separada, ni representa libros con estilos complejos, PDF, fórmulas sin caché o cargas mayores. Sirve como línea base para medir una futura lectura incremental.

## Alcance y límites

- Se exportan **valores almacenados**: no se recalculan fórmulas, no se preserva el diseño completo ni gráficos y los formatos de fechas/números pueden aparecer como valores internos. Una fórmula sin valor guardado queda vacía. No se anuncia fidelidad equivalente a Excel.
- El lector de celdas y la tabla de cadenas siguen trabajando en memoria. Se limita a **1.000.000 de celdas expandidas en la selección**, para rechazar expansiones desproporcionadas; este límite no es una garantía general de RAM, disco o tamaño expandido de ZIP. La lectura incremental y los formatos de celda siguen siendo trabajo posterior.
- Las relaciones externas, partes ausentes o fuera del paquete, XML incompleto y referencias inexistentes a cadenas se rechazan; no se busca otra hoja física para ocultar esos errores.
- XLS/ODS/Numbers y motores externos mantienen su alcance propio. Esta mejora corresponde al lector **XLSX nativo**.
- La versión instalada y la release pública continúan en 2.3.1 build 10. No se cambian certificados, motores ni preferencias del usuario durante estas pruebas.

## Referencias del formato

La [estructura oficial de SpreadsheetML](https://learn.microsoft.com/en-us/office/open-xml/spreadsheet/structure-of-a-spreadsheetml-document) explica las relaciones entre libro y hojas. El código nuevo se desarrolló en Swift con Foundation/XMLParser, sin trasladar código propietario de Tangerine.
