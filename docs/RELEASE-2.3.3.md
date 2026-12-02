# METATRON 2.3.3 · integridad de lotes y recuperación

**Build 14 · Apple Silicon · firma local ad hoc.**

La revisión corrige el retiro prematuro de originales en lotes, las asociaciones de Deshacer, colisiones entre archivos homónimos y la pérdida silenciosa de miembros ZIP. Las selecciones mixtas que transcriben audio conservan las grabaciones. Mover y deshacer comparten la protección de su registro de recuperación.

Las recetas importadas no pueden elegir ejecutables locales; los motores siguen configurándose en Ajustes, mediante entorno explícito o con `--engine-path`. El perfil de revisión queda separado del estable y conserva su identidad al restablecer ajustes. También se rechazan enlaces de perfil cuyo destino todavía no existe; este caso se reprodujo en el entorno limpio de GitHub.

Validación local: 216 funciones completas y 38 dirigidas en release sin fallos ni omisiones; voz sintética local a TXT/Markdown y cancelación; CLI empaquetado con imágenes homónimas, ZIP, hojas XLSX, audio de 16 kHz, vigilancia y Ctrl+C. La [revisión](QUALITY-REVIEW.md) conserva reproducciones previas, mutación controlada y límites.

La promoción usa el paquete normal `local.metatron.app`, con sus integraciones declaradas. La candidata de revisión se retira después de instalar. En CODEX se conservan las dos últimas distribuciones completas y sus hashes.

Se mantiene firma ad hoc, sin notarización Apple; la ejecución nativa de Atajos sigue condicionada a identidad Apple. No se hizo una nueva inspección visual automatizada de ventanas y seis presentaciones por el bloqueo del controlador visual. No se certifican todos los documentos, audios o versiones de macOS. Las comprobaciones multimedia no equivalen a decodificación completa o fidelidad perceptual. No se descargaron modelos ni se añadieron dependencias externas.
