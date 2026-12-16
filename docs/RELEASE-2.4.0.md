# METATRON 2.4.0 · Ayuda integrada en español e inglés

**Build 15 · Apple Silicon · firma local ad hoc.**

## Español

La ayuda está incluida en la aplicación y funciona sin conexión. Se abre en **Ayuda → Ayuda de METATRON**, en el menú del icono superior o con el signo de interrogación de la barra y Ajustes. Sigue el idioma elegido en la app: español o inglés; otros idiomas usan inglés.

- 21 temas por idioma: primeros pasos, guías por tarea, problemas frecuentes, datos y requisitos.
- Glosario de 26 términos, buscador y 31 enlaces internos por idioma.
- CSV sintético guardable desde la ayuda para seguir la primera conversión a Markdown.
- Etiquetas y mensajes reales, incluidos los controles que aún aparecen en español con interfaz inglesa.
- Requisitos y límites de motores, permisos, OCR, transcripción, IA local, recuperación y Atajos. Se aclaran dos descripciones de Ajustes sobre vigilancia y diseño Office.

[Manual en español](help/es.md) · [Informe de validación](help/VALIDATION.md).

Validación: **221 funciones locales** sin fallos ni omisiones, apertura nativa de ayuda en ambos idiomas, conversión guiada del CSV en la cola real, prueba del ejecutable distribuido, comprobación de enlaces/recursos y firma estricta del paquete. La inspección visual con clics del menú, buscador, guardado y anclas sigue pendiente porque el controlador visual del entorno no pudo arrancar; no se presenta como verificada.

## English

Help is bundled with the app and works offline. Open **Help → METATRON Help**, the menu bar icon menu, or the question-mark button in the toolbar and Settings. It follows the selected app language: Spanish or English; other languages fall back to English.

- 21 topics per language: getting started, task guides, troubleshooting, data and requirements.
- A 26-term glossary, search and 31 internal links per language.
- A synthetic CSV you can save from Help to follow the first Markdown conversion.
- Actual control labels and messages, including controls that remain in Spanish with the English interface.
- Engine, permission, OCR, transcription, local AI, recovery and Shortcuts requirements and limits. Two Settings descriptions about folder watching and Office layout were clarified.

[English manual](help/en.md) · [Validation report](help/VALIDATION.md).

Validation: **221 local test functions** with no failures or skips, native help-window opening in both languages, the guided CSV workflow through the real queue, distributed executable checks, link/resource checks and strict package signature verification. Click-through visual inspection of the menu, search, save panel and anchors remains pending because the environment’s visual controller could not start; it is not claimed as verified.

## Instalación / Installation

Descomprime `METATRON.zip` y mueve `METATRON.app` a Aplicaciones. / Unzip `METATRON.zip` and move `METATRON.app` to Applications.

Se mantiene firma ad hoc sin notarización Apple; las acciones nativas de archivos de Atajos conservan su requisito de identidad Apple. macOS 14–25 tiene compatibilidad declarada experimental. / Signing remains ad hoc without Apple notarization; native Shortcuts file actions retain their Apple identity requirement. Declared macOS 14–25 compatibility remains experimental.

CODEX conserva las dos distribuciones verificadas más recientes, 2.4.0 y 2.3.3; las releases históricas de GitHub se conservan. / CODEX retains the two latest verified distributions, 2.4.0 and 2.3.3; historical GitHub releases remain available.
