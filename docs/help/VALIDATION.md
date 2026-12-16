# Validación de la ayuda integrada · METATRON 2.4.0 build 15

**Código de la integración:** `3792099bd42689d7e3c90d5be05cdc583d19f7e7`. Los manuales canónicos se incorporaron en `6cd7aca`. La app normal con identidad `local.metatron.app` quedó instalada en Aplicaciones. La integración se verificó primero como entrega local. El usuario autorizó posteriormente subir la actualización a GitHub; se conserva este informe con sus límites de comprobación visual.

## Contenido y acceso

- Español e inglés: 21 artículos, 89 secciones y 26 entradas de glosario por idioma; mismos identificadores, cantidades de pasos y advertencias y destinos de enlaces. Hay 31 enlaces internos por idioma, a 26 destinos distintos, todos válidos.
- Accesos: menú macOS Ayuda/Help, menú del icono superior, botón de interrogación de la barra principal y botón contextual de Ajustes. No existían botones de interrogación enlazados que reutilizar; se conservan los tooltips anteriores.
- El idioma se resuelve mediante AppLanguage/SettingsStore y las nuevas etiquetas mediante L/Translations.es. Las etiquetas que la mesa de trabajo aún muestra en español se mantienen así en la guía inglesa.
- Manual y buscador locales; CSV sintético guardable desde la ayuda. Exportaciones Markdown sincronizadas con los JSON mediante `script/export_help.py --check`.

## Comprobaciones ejecutadas

1. **Suite completa: 221 funciones de prueba**, 51 XCTest y 170 Swift Testing, sin fallos ni omisiones. Una primera ejecución en la copia temporal falló por no haberse copiado `docs/assets/icon.png`, fixture que usa una prueba existente. Se incorporó ese archivo original y se ejecutó nuevamente la suite completa con resultado correcto; no se alteró la conversión para ocultar ese fallo de preparación.
2. **Ventana nativa:** se abrió el controlador de ayuda en español e inglés, verificando visibilidad de NSWindow, título, presencia del contenido, tema seleccionado, cierre/reapertura y reutilización de la misma ventana. Es una prueba nativa dentro del proceso, no una sesión de clics de usuario.
3. **Primeros pasos, en ambos idiomas:** se guardó el CSV incluido, se seleccionó la receta real Documento a Markdown, se simuló sin generar salida y se ejecutó por WorkspaceStore/cola real. Se comprobaron nombre `demostracion-metatron.md`, cabecera y filas (curso/estudiantes; Fisica/24; Quimica/18), comprobante y bytes del CSV original intactos.
4. **Navegación y búsqueda:** recursos ES/EN, temas de cada pantalla/pestaña, enlaces con ancla, rechazo de esquemas/destinos no permitidos y búsqueda en título/cuerpo. Se invirtió temporalmente la condición del esquema interno: la prueba falló por la expectativa correspondiente; se restauró el archivo byte a byte antes de las pruebas positivas y del empaquetado.
5. **Paquete real:** compilación Xcode/SwiftPM en arm64, firma ad hoc estricta, ambos libros y CSV dentro del ZIP, búsqueda mediante Foundation.Bundle con la estructura de la app distribuida y bytes de libros iguales a los canónicos. Se preservan los tres App Intents declarados; ello no acredita su ejecución con firma ad hoc.
6. **Ejemplo con CLI distribuido:** simulate y convert del mismo CSV sintético; Markdown y comprobante reales, fuente intacta. El verificador del paquete también comprobó selección XLSX, audio de 16 kHz, vigilancia y detención con Ctrl+C.
7. **Revisión de etiquetas y requisitos:** contraste contra vistas, diccionarios de traducción, motores y reglas implementadas; revisión independiente de equivalencia y de límites. Se corrigieron instrucciones de selección acumulativa, CLI, hojas Excel, resultados documentales por tipo y códecs; también dos descripciones engañosas de Ajustes (destino de vigilancia y promesa de diseño Office exacto).

## Pendiente de observación visual

El controlador de Computer Use no pudo arrancar por una raíz de trabajo con enlace simbólico en la configuración de su sandbox. No se modificó la configuración ni se sustituyó por AppleScript/AX para evitar el bloqueo. Por tanto, falta una revisión con ratón/teclado del menú Ayuda, el panel Guardar CSV, búsqueda y desplazamiento real a enlaces profundos: entrar desde otro tema al glosario y moverse entre dos anclas del mismo glosario. Las pruebas nativas no certifican píxeles, foco, VoiceOver o aspecto en todas las escalas.

Las comprobaciones de esta ayuda no vuelven a certificar todos los formatos, idiomas de Speech, motores externos, transferencia entre dos dispositivos o versiones de macOS. Se conservan los límites descritos en los manuales, incluida la compatibilidad experimental de macOS 14–25 y el requisito de identidad Apple para acciones nativas de archivos de Atajos.

Los logs completos y resultados de instalación/prueba se guardan localmente en `Respaldos-Datos/ayuda-2.4.0`, fuera de Git. CODEX conserva las dos distribuciones verificadas más recientes: 2.4.0 y 2.3.3.
