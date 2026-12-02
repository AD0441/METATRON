# METATRON · distribución local

- Al publicar una versión, conservar en `Versiones/` las dos versiones completas más recientes. Usar `python3 script/archive_release.py dist/METATRON.zip --root Versiones --metadata <procedencia>` después de verificar el paquete normal.
- El archivador comprueba identidad y firma antes de podar; elimina solo carpetas de versiones que él gestiona y cuyos hashes siguen coincidiendo. Nunca eliminar proyectos ajenos, originales, datos del usuario o contenido sin identificar.
- Tras promover una candidata, retirar su app y clon temporales después de incorporar código y evidencias. No instalar el bundle de revisión como si fuera la aplicación normal: compilar el paquete con identidad `local.metatron.app`.
- Las releases históricas en GitHub no se borran por la política de dos copias locales.
