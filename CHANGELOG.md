# Historial de cambios

## 2.4.0 · Ayuda integrada (sin publicación de release)

- Ayuda local en español e inglés, con búsqueda, enlaces entre temas y glosario, desde el menú Ayuda, la barra superior y Ajustes.
- Guías por tarea y CSV sintético para empezar; requisitos, permisos, motores opcionales y límites explicados con las etiquetas reales de la interfaz.
- Aclaraciones de vigilancia de carpetas y conversión Office para evitar prometer destinos o fidelidad que el motor no garantiza.
- El paquete incluye ambos manuales y el ejemplo; las comprobaciones detectan recursos faltantes, enlaces rotos y divergencias de la documentación exportada.

## 2.3.3 · 2 de diciembre de 2026

- Finalización única de lotes; la Papelera solo se usa tras éxito completo. Las transcripciones conservan cada grabación incluso en selecciones mixtas.
- Deshacer conserva parejas de originales y ubicaciones, informa conflictos y comparte coordinación con los movimientos.
- Salidas homónimas separadas en imágenes, PDF y medios; ZIP conserva todos los miembros y admite nombres con guion. Se respetan enlaces colgantes y nombres de carpetas con puntos.
- Las recetas JSON no seleccionan ejecutables; siguen disponibles los motores configurados localmente y `--engine-path`.
- Perfiles de revisión separados, restauración de ajustes con relanzamiento seguro y rechazo del perfil estable.
- 216 funciones completas, 38 dirigidas en release y transcripción local sintética verificadas. Se mantienen firma ad hoc y límites de comprobación visual.
- Política local: conservar las dos últimas distribuciones verificadas en `Versiones/`.

## 2.3.2 · 1 de diciembre de 2026

- Build 11. Verificación multimedia por duración, pistas, geometría e intención; datos estructurados revisados antes de publicar. AAC nativo admite audio de baja frecuencia sin imponer 256 kb/s. Aperturas agrupadas, catálogo visible idéntico reutilizado y callbacks protegidos por generación.
- Entrega de los tres bloques; pruebas, alcances y firma local en [las notas 2.3.2](docs/RELEASE-2.3.2.md).

- «Limitar tamaño» respeta la conservación de metadatos. Redimensionar y limitar mantienen los campos EXIF/GPS/XMP compatibles, normalizando orientación y dimensiones. Un límite que no se alcanza conservándolos falla sin publicar, con una explicación.
- El peso se consulta después de cada recodificación sin reutilizar el tamaño anterior de la caché de URL. Las muestras de carpetas también actualizan tipo, tamaño y fecha para reconocer cambios reales y rechazar sustituciones por enlaces simbólicos.
- Las bandejas flotantes cerradas liberan su panel y contenido, conservando las bandejas abiertas.
- Excel nativo respeta el orden lógico del libro y permite primera visible, activa, por nombre o todas, incluidas ocultas. Elección persistente en Ajustes/recetas y opciones de CLI; advertencias sobre valores guardados y pérdidas. Exportación por hoja con nombres reconocibles, sin sobrescribir. Ver [pruebas y límites de A2](docs/acceptance/AUDIT-A2-2026-12-01/README.md).
- Pruebas y alcance del primer bloque de la auditoría en [el informe](docs/acceptance/AUDIT-A1-A3-2026-12-01/README.md).

## 2.3.1 · 25 de noviembre de 2026

- Build 10. PDF de documentos Office mediante la vista previa local de macOS: conserva el logo, los colores y el tamaño de página del formulario reproducido. Prueba sintética multipágina con tablas, encabezado y pie. La sustitución de fuentes y la paginación requieren revisión.
- Las conversiones nuevas respetan Guardado: junto al original, subcarpeta o carpeta fija; el destino explícito de una receta tiene prioridad. El comprobante JSON es opcional y Actividad conserva la verificación y reversión. Los paquetes documentales mantienen sus archivos propios.
- Las carpetas vigiladas comprueban el destino efectivo para impedir ciclos, incluido el guardado en la misma carpeta de entrada.
- Cubo con la opción «Estructura del cubo»: triángulos y hexágono más legibles, trama secundaria tenue y círculos independientes. Revisión de fuentes, contraste, controles y espaciado en ventanas y seis accesos. El espacio de trabajo muestra el destino y la preferencia de comprobante antes de ejecutar.
- Medición local de apertura contextual sin rutas ni contenido; cierre prolongado en M1 y prueba de red con alcances explícitos. Matriz actualizada a 90 requisitos, con corte histórico conservado.
- Verificación y limitaciones en [las notas de entrega](docs/RELEASE-2.3.1.md) y [el cierre](docs/acceptance/FINAL-2026-11-25/README.md). Firma local ad hoc, como en 2.3.0.

## 2.3.0 · integrada localmente

- Build 8. Actividad guarda los fallos de conversión con el mismo diagnóstico traducido que el aviso. La cola continúa con el siguiente archivo cuando uno falla.
- M2 midió la CLI release con PNG, PDF y voz sintética, y la app gráfica en reposo sobre M1/8 GiB. Los resultados, incluida la primera demora de OCR, están en [el informe](docs/M2-RESULTS.md).

- Ensayo de aceptación M1/S1 de la copia instalada: resultados y evidencias publicados en docs/M1-S1-RESULTS.md; diez comprobaciones acotadas, con arrastre verificado y menú confirmado manualmente. Sin cambios de código ni nueva build.

- Especificación consolidada, matriz de estado y CSV de 88 requisitos, con 20 casos de aceptación y prioridades para cerrar 2.3. La revisión documental no reemplaza pruebas prácticas ni publica una nueva versión.

- Acciones y recetas contextuales limitadas a los tipos de archivo compatibles y motores disponibles. Los lotes ofrecen operaciones válidas para todos sus archivos. Textos, Excel y otros documentos no ofrecen transcripción de audio.
- Validación de cada paso según el resultado anterior, filtro del editor de recetas, restricciones de entrada exportables y rechazo antes de crear salidas. Las carpetas vigiladas omiten archivos incompatibles con su receta.
- La indexación documental admite tablas Excel mediante su lector estructurado y excluye audio, vídeo y binarios no compatibles.

- Audio a TXT y Markdown mediante SpeechAnalyzer/SpeechTranscriber de Apple, con macOS 26+ y hardware compatible.
- Acción contextual «Audio a texto · Apple local», dos recetas y uso desde carpetas vigiladas y terminal.
- Idioma configurable y consulta del modelo instalado. La descarga solo se inicia desde el botón o comando explícito; sin reconocimiento remoto ni resumen.
- Progreso por tiempo reconocido, cancelación del análisis y conservación del audio incluso si está activado enviar originales a la Papelera tras convertir.
- Compatible con las opciones JSON de recetas previas. Idioma opcional por receta/CLI; el valor predeterminado de la app es español de Chile.


Validación de desarrollo: 50 XCTest y 78 Swift Testing (128 pruebas), sin fallos ni omisiones.

## 2.2.1 · en preparación

Mantenimiento de estabilidad, sin nuevas capacidades de conversión.

- Cancelación y tiempo límite de motores externos con grupo de procesos, cierre de ayudantes del mismo grupo y diagnósticos acotados. Audio del sistema usa el mismo ejecutor; la exportación nativa recibe cancelación.
- Cerrar la aplicación detiene la recepción de carpetas, cancela y espera los trabajos antes de salir. Cancelar el trabajo actual conserva el resto de la cola; cancelar desde Atajos afecta solo a su lote.
- Los errores del bloqueo de inicio se explican y se distinguen de una segunda instancia. La actividad dañada se respalda antes del siguiente guardado.
- Carpetas vigiladas: parada que invalida comprobaciones pendientes, tres muestras estables de tamaño y fecha, reinicio sin repetir archivos existentes y conservación de vigilancias que no cambiaron. Se rechazan destinos que forman ciclos entre entradas vigiladas.
- Los recibos de conversión no reemplazan otro recibo si se reutiliza un identificador. Fallos y cancelación antes de confirmar la publicación retiran las salidas parciales. LibreOffice usa un perfil aislado por trabajo.
- La CLI cancela con Ctrl+C/SIGTERM y falla explícitamente al vigilar una carpeta inexistente.
- Información de versión y enlace de actualizaciones corregidos para METATRON.
- Puente de acceso rápido con raíz concreta para evitar un fallo del optimizador de Swift 6.3 al compilar release.
- CI comprueba todas las suites y el paquete real: firma, arquitectura, recursos, tres App Intents, conversión, recibo, carpeta vigilada y Ctrl+C. Versión centralizada en Info.plist y checksum regenerado al empaquetar.

Validación local: 50 pruebas XCTest (una omitida por faltar Ghostscript) y 53 Swift Testing, cero fallos. Firma ad hoc; falta identidad Apple/Team ID y notarización. Las acciones nativas de Atajos siguen pendientes de ejecución con firma Apple. Ver [informe de estabilización](docs/STABILITY-2.2.1.md).

## 2.2.0 · 28 de octubre de 2026

METATRON amplía el flujo contextual con recetas reutilizables, procesamiento documental y controles para mantener la app en segundo plano.

### Cambios desde 2.0

- Cubo de Metatrón y Burbujas flotan alrededor del archivo, con fondo transparente y objetivos circulares separados.
- Seis familias contextuales: Convertir, Herramientas, Acciones, Destinos, Recetas y Documentos. Las listas y la búsqueda conservan el catálogo completo.
- Recetas guardadas accesibles desde el contexto y la CLI; objetivos editables «Preparar para la web» y «Documento para análisis».
- Simulación con peso de entrada, dimensiones, resolución prevista y advertencias de pérdidas; Actividad muestra tamaños reales de entrada y salida.
- Markdown con procedencia, OCR nativo, extracción de imágenes raster incrustadas compatibles y combinación de PDF, imágenes y documentos convertibles en un PDF final.
- Configuración de motores documentales opcionales: MarkItDown y adaptador Docling. No se incluyen sus entornos ni modelos en la descarga.
- Instancia única con bloqueo del sistema, ventana recuperable, modo sin Dock y controles superiores para abrir, pausar, entrar en Ajustes y salir.
- Pausar detiene también nuevas entradas de carpetas vigiladas. Las recetas utilizan la cola común y conservan los originales.
- Proyecto Xcode para generar metadatos de App Intents; SwiftPM conserva núcleo, CLI y pruebas. Empaquetado preparado para una identidad Apple configurable.
- Comparativa documentada con Kumquat y Tangerine; capturas actualizadas y atribución MIT conservada.

### Verificación

83 pruebas locales en total, sin fallos; una omitida por faltar Ghostscript. Se comprobó el paquete arm64, su firma ad hoc, la transparencia de los círculos, el proceso único, el modo sin Dock y la ejecución real de MarkItDown sobre datos sintéticos.

### Límites de esta distribución

- macOS 14+ en Apple Silicon. Las acciones de archivos de Atajos requieren macOS 15+; el asistente Apple requiere macOS 26+ y disponibilidad del sistema.
- Firma local **ad hoc**, sin notarización Apple. Las tres acciones aparecen en Atajos, pero **no se pueden ejecutar en esta copia por falta de Team ID Apple**. La CLI y las recetas de la app siguen disponibles.
- Docling dispone de adaptador; sus modelos no se instalaron ni validaron en este equipo. La estructura, tablas y fidelidad de documentos necesitan revisión.
- Los motores externos y sus dependencias se instalan por separado. La conversión normal no utiliza un LLM.

## 2.0.0 · 27 de octubre de 2026

Primera publicación de METATRON: identidad geométrica, espacio de trabajo, recetas, historial, destinos favoritos, herramientas documentales, cinco paletas y seis presentaciones. Conserva la base MIT de Kumquat y documenta Tangerine como referencia de comportamiento.
