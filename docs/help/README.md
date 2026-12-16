# Ayuda integrada / Integrated help

La ayuda de uso se abre desde el menú macOS **Ayuda / Help → Ayuda de METATRON / METATRON Help**, el menú del icono superior, el signo de interrogación de la barra principal o el de Ajustes. Los accesos de cada pantalla abren su tema. La búsqueda, los manuales y el CSV de demostración están incluidos en el paquete y funcionan sin conexión.

- [Español](es.md)
- [English](en.md)
- [CSV sintético](../../Sources/Metatron/Help/HelpContent/demostracion.csv)

## Fuente y mantenimiento

Los libros canónicos son `Sources/Metatron/Help/HelpContent/es.json` y `en.json`. Cada artículo y sección tiene un identificador compartido entre idiomas; conserva sus IDs al traducir. `HelpBook.swift` carga los libros una vez y `HelpView.swift` presenta texto seleccionable, búsqueda, pasos y enlaces locales en una ventana nativa. No hay webview, dependencias adicionales ni consultas de red al abrir la ayuda. El castellano se selecciona con `AppLanguage.es`; los demás idiomas usan inglés, incluido el inglés explícito. `system` resuelve primero el idioma como el resto de la app.

Los títulos, ejemplos, pasos y advertencias deben ser equivalentes. Muchas etiquetas de la mesa de trabajo permanecen en español incluso con English; no traduzcas una etiqueta que la app no traduce. Las cadenas nuevas del acceso y la ventana usan `L` y `Translations.es`. El nombre nativo del menú Ayuda/Help puede seguir el idioma del sistema.

1. Comprueba el control, la salida y los requisitos en el código y, cuando sea posible, en la app.
2. Edita ambos JSON, manteniendo grupos, IDs y cantidades de pasos/avisos equivalentes.
3. Usa enlaces `metatron-help://articulo#seccion`, solo a IDs existentes. Un enlace interno no ejecuta comandos ni abre rutas locales.
4. Ejecuta `python3 script/export_help.py` para actualizar las versiones Markdown. No edites a mano los Markdown exportados.
5. Ejecuta `python3 script/export_help.py --check` y las pruebas de ayuda con `./script/test.sh --no-parallel --filter 'HelpContentTests|HelpWindowTests'`.
6. Regenera el proyecto con `python3 script/generate_xcode_project.py` si añades fuentes. Comprueba el paquete con `script/verify_package.sh` al distribuir.

SwiftPM copia `Help/HelpContent` y usa `Bundle.module`; el proyecto Xcode copia esa carpeta como recurso y usa `Bundle.main`. El verificador del ZIP exige ambos libros y el CSV. CI comprueba que los Markdown no se hayan desfasado.

[Informe de validación de esta entrega](VALIDATION.md).

## Alcance de la validación

Las pruebas de contenido revisan paridad estructural, enlaces, búsquedas, temas de los accesos contextuales y selección de idioma. Las pruebas nativas de ventana comprueban apertura, título y reutilización en español e inglés. La prueba de primeros pasos usa el CSV incluido, la receta real y la cola real, comprueba Markdown/comprobante y conservación del original. Esto no equivale a recorrer con ratón la interfaz ni a certificar visualmente todas sus pantallas. El informe de esta entrega distingue las comprobaciones ejecutadas de las pendientes.

La compatibilidad declarada con macOS 14–25 sigue siendo experimental, y la firma continúa siendo local ad hoc. No ampliar garantías de OCR, fidelidad documental, verificación multimedia, Apple Intelligence, motores externos o Atajos a partir de una prueba de ayuda.
