# METATRON Help

Help works offline. Several screens keep Spanish labels even when you choose English; these guides quote the labels you will actually see. To change language, open Settings… → General → Language and choose Español or English.

[CSV de demostración / Demo CSV](../../Sources/Metatron/Help/HelpContent/demostracion.csv)

**Getting started**

- [Get your first result](#start)

**How to use METATRON**

- [Convert files and check the output](#convert)
- [Choose where files and receipts are saved](#saving)
- [Use the Cube, wheel and menu bar](#context)
- [Create and reuse a recipe](#recipes)
- [Prepare, compress and annotate images](#images)
- [Extract text and prepare documents](#documents)
- [Convert Excel sheets and tables](#spreadsheets)
- [Transcribe audio to text or Markdown](#audio)
- [Move files to favorite folders](#organize)
- [Process new files in a watched folder](#automation)
- [Review jobs, cancel and undo](#activity)
- [Compare two PDFs](#compare)
- [Search inside documents](#library)
- [Ask the local assistant for a suggestion](#assistant)
- [Share a result or send it over a LAN](#sharing)
- [Convert video or extract audio](#media)
- [Create a ZIP or extract an archive](#archives)

**Troubleshooting**

- [Fix common problems](#troubleshooting)

**Data and requirements**

- [Data, formats, permissions and engines](#requirements)

**Glossary**

- [Understand terms and results](#glossary)

<a id="start"></a>

## Get your first result

METATRON converts and transforms files, runs multi-step recipes and moves files to saved folders. Start with a small table; you do not need the contextual wheel or any additional engines.

<a id="start--first-result"></a>

### From CSV to Markdown

1. Click **Save demo CSV…** in this help window. Save **demostracion.csv** in an easy-to-find test folder, such as Documents/METATRON Test. It contains two fictional courses: Fisica, 24; Quimica, 18.

2. Open the main window. If you only see the METATRON menu bar icon, click it and choose **Abrir METATRON**. Select **Convertir** in the sidebar. If files are already prepared, click **Quitar todos** before adding the CSV: selections accumulate.

3. Click **Elegir archivos…** and select demostracion.csv. Under **Qué quieres hacer**, open the recipe picker and choose **Documento a Markdown**.

4. Check **Destino**. To change it, click **Cambiar…** and follow [Choose where files are saved](#saving). A folder specified in a recipe takes priority over Settings.

5. Click **Simular**. Check the path under **Simulación · sin modificar archivos**. Simulation does not create the file or predict its final size.

6. Click **Ejecutar receta**. Open **Actividad**; when the job finishes, click **Mostrar resultados**. Open the .md file in a text editor and check for Fisica, Quimica, 24 and 18.

<a id="start--result"></a>

### What to expect

With the initial settings, you get **demostracion-metatron.md** next to the CSV. A number is added if the name is taken. You may also see metatron-<UUID>.json when receipts are enabled. This workflow keeps the CSV. See the glossary for [Markdown](#glossary--markdown), [receipt](#glossary--receipt) and [verified output](#glossary--verification).

<a id="start--find-help"></a>

### Find instructions again

Choose **METATRON Help** from the macOS **Ayuda / Help** menu (its name follows the system language) or the menu bar icon menu. The question-mark button in the toolbar opens help for the current screen; Settings has another beside its heading. Use **Search help** to enter a format, a control label or a symptom, such as JSON, Simular or audio. Links open other topics and glossary entries. Help falls back to English for app languages other than Spanish or English.

<a id="convert"></a>

## Convert files and check the output

Prepare files in Convertir and choose a quick action or a recipe. Available options depend on the selected files and the preceding steps.

<a id="convert--steps"></a>

### Convert with a recipe

1. In **Convertir**, click **Elegir archivos…** or **Añadir archivos** (⌘O). You can also drag files from Finder. **Quitar todos** clears the selection without deleting files.

2. Choose a compatible recipe under **Qué quieres hacer**. Use **Documento a Markdown** for our CSV; for images, **Preparar para la web** resizes to 1600 px, removes metadata and converts to WebP.

3. Review the steps and **Destino**. **Editar esta receta** opens its configuration. Enable **Copiar resultado al terminar** to copy the first result to the clipboard.

4. Click **Simular** (⇧⌘R) and review its warnings, then **Ejecutar receta** (⌘↩). Open **Actividad** for progress, errors and **Mostrar resultados**.

<a id="convert--quick"></a>

### Run a single operation

With files prepared, open **Conversión o herramienta rápida** and choose a format, such as **Markdown**, or a tool. You can also click **Acciones** or press ⌘K to open the contextual presentation. The quick menu and wheel are separate from the recipe editor. [See presentations and gestures](#context).

<a id="convert--result"></a>

### Interpret the result

Actividad shows duration in seconds, input/output size and the number of results; a receipt may count as an additional result. **Salida verificada** checks readability, structure and integrity, not visual fidelity. Open the document, image or audio before sharing it. A batch can contain both successful and failed jobs; check each row. [Recovery and cancellation](#activity).

<a id="convert--clipboard"></a>

### Add files from the clipboard

**Portapapeles** or **Añadir del portapapeles** (⇧⌘V) accepts files copied in Finder or an image, not arbitrary text. An image is saved as a TIFF under Clipboard/Captura-<identifier>.tiff in the local profile. **Restaurar portapapeles** works only when METATRON saved previous clipboard contents before copying a result.

<a id="saving"></a>

## Choose where files and receipts are saved

Save next to the original, in a subfolder or in a folder you choose. JSON receipts are optional.

<a id="saving--steps"></a>

### Set the default destination

1. Open **Settings… → Saving**. You can also use **Destino → Cambiar…** in Convertir.

2. Under **Save results**, choose **Next to the original**, **In a subfolder** or **In a folder I choose**. For a subfolder, set **Subfolder name** (METATRON by default); for a fixed folder, click **Choose…**.

3. Under **Comprobante de conversión**, turn **Guardar comprobante JSON junto al resultado** on or off. The change is saved automatically.

4. Return to Convertir. Check **Destino** and run **Simular** again before converting.

<a id="saving--priority"></a>

### When a recipe uses a different folder

In **Recetas → Salida → Carpeta**, an explicitly chosen folder takes priority over the default destination. Click **Restablecer** there to use Settings again. A job fails if the folder is not writable or the disk is full; choose an accessible test folder and retry. An occupied filename receives a number to avoid overwriting.

<a id="saving--json"></a>

### Which JSON files are optional

The **metatron-<UUID>.json** receipt records the operation and output hashes. Disabling it does not delete older receipts or disable Actividad verification. Document packages still create their content files and **procedencia.json**, and a PDF comparison creates **comparacion.json**: these belong to those results rather than the optional receipt.

<a id="saving--originals"></a>

### Keep original files

When starting out, leave **Move the original to the Trash** off. This preference applies to quick actions after the entire batch succeeds; it is not a universal rule for every recipe. Errors or cancellation keep batch originals, and transcription protects recordings. Moving to a favorite does move the original. [Understand the different Undo actions](#activity--undo).

<a id="context"></a>

## Use the Cube, wheel and menu bar

The six presentations share compatible actions; choose whichever is easiest for you to point to or search.

<a id="context--presentation"></a>

### Choose a presentation

1. Open **Settings… → General → Presentación**. Choose **Cubo de Metatrón**, **Ruleta clásica**, **Menú compacto**, **Panel flotante**, **Paleta de comandos** or **Burbujas**.

2. In Convertir, prepare a file and click **Acciones** or press ⌘K. Click an action. In Paleta de comandos, you can search, select with ↑/↓ and run with ↩.

3. In the wheel, Cube or Burbujas, click the center to switch categories: **Convertir**, **Herramientas**, **Acciones**, **Destinos**, **Recetas** and **Documentos**. Press Escape to close.

<a id="context--finder"></a>

### Drag from Finder or use its selection

With METATRON active, drag a file a short distance, then press the trigger key while still holding it; the default is **⇧**. Drop it onto an action. Pressing the trigger again while dragging changes category. Configure the key in **General → Trigger key**. For files selected in Finder, use **⌃⌥K** if the shortcut is enabled; it requires permission to control Finder. ⌘K belongs to the main window and is a different shortcut. If an option is missing, [check compatibility](#troubleshooting--missing-action). The wheel limits each category to 12 items; use Menu, Panel or Palette for longer lists.

<a id="context--background"></a>

### Close a window, pause or quit

Closing the main window keeps METATRON running in the background. In the menu bar icon menu, **Abrir METATRON** brings it back; **Pausar automatizaciones** pauses monitoring/activation and **Reanudar automatizaciones** resumes them. **Dejar en segundo plano (ocultar Dock)** hides the Dock icon and windows. **Mostrar icono en el Dock** restores the icon. To terminate the process, choose **Salir METATRON completamente**. Opening the app again uses the existing instance. Files arriving in watched folders during a pause are not processed retroactively when monitoring resumes.

<a id="recipes"></a>

## Create and reuse a recipe

A recipe runs steps in order. Save a sequence to repeat it without choosing every operation again.

<a id="recipes--steps"></a>

### Build a recipe from steps

1. Before editing, return to **Convertir**; if files are already prepared, click **Quitar todos**. Prepare only a test image. Open **Recetas** and click **Nueva receta**. Enter Image for email in **Nombre de la receta**.

2. A new recipe starts with **Convertir a JPG**. Keep it or remove it with **Quitar paso**. Use **Archivos de entrada** to restrict accepted input types if needed.

3. Under **Pasos · se ejecutan en este orden**, use **Añadir paso** and **Añadir**. For an image, add **Redimensionar · 1920 px** and set **Lado mayor (px)** to 1600. Use **Subir paso** to place it before Convertir a JPG.

4. Set **Salida → Sufijo**, **Calidad**, metadata and folder as needed. Changes are saved automatically; there is no Save button.

5. Return to **Convertir**, check that only the test image is prepared, select your recipe, click **Simular**, then **Ejecutar receta**. Check the file from Actividad.

<a id="recipes--reuse"></a>

### Import, export and choose steps

The import/export buttons in Recetas use **.metatron.json** files. Review an imported recipe before running it, especially its steps and output folder. Imported executable paths are not trusted or applied: engines are configured locally in Settings. Available steps depend on prepared files and the output of preceding steps; not all steps can be combined. Start interactive tools such as cropping from contextual actions.

<a id="recipes--result"></a>

### Results from a chain

Each step feeds the next; final results are published. The app runs one heavy task at a time. If an error occurs, check each job before retrying: earlier jobs in the batch may have completed. **Limitar tamaño** attempts to meet a maximum in decimal KB and can fail if it cannot reach it; it does not guarantee the original quality. [Understand limits and units](#glossary--size).

<a id="images"></a>

## Prepare, compress and annotate images

Convert images, resize them, remove metadata or save an annotated copy. Check transparency and readability before sharing.

<a id="images--web"></a>

### Prepare an image for the web

1. Add an image to **Convertir** and choose **Preparar para la web**. Review the steps: longest side 1600 px, remove metadata and WebP.

2. If WebP is unavailable on your Mac, check **Rendimiento y motores**. You can create another recipe using PNG or JPG instead of WebP.

3. Click **Simular**, then **Ejecutar receta**. In Actividad, use **Mostrar resultados**; open the image and compare dimensions, file size and appearance with the original.

<a id="images--markup"></a>

### Save an annotated copy

1. Prepare a single image and open **Acciones** (⌘K). In the **Acciones** category, choose **Anotar imagen**.

2. Under **Herramienta**, choose **Lápiz**, **Rectángulo**, **Ocultar región** or **Texto**. Draw or drag over the image; for Texto, fill in **Texto de la anotación**. **Deshacer trazo** removes the last stroke.

3. Click **Guardar copia**. **Copia añadida a Actividad. Revisa la salida antes de compartir.** confirms the job was added. Check the new PNG in Actividad and make sure all sensitive information is covered.

<a id="images--limits"></a>

### Choose quality and format

**Settings → Quality** controls general quality, dimensions and metadata; a recipe may use its own values. JPG and BMP flatten transparency onto white. Converting animated GIF, multipage TIFF or animated images to a still format may keep only one image. Removing EXIF does not guarantee removal of visible personal information, filenames or every metadata field in every format. Vision provides local OCR and subject cutout when supported; it does not need the generative assistant. [EXIF](#glossary--metadata) · [Transparency](#glossary--alpha) · [Quality](#glossary--quality).

<a id="documents"></a>

## Extract text and prepare documents

Choose text, Markdown, PDF or a document package according to what you need to retain. Conversion does not guarantee an exact layout match.

<a id="documents--text"></a>

### Get Markdown or text from a PDF

1. In **Convertir**, add an unlocked PDF or an image containing text. Choose **PDF a texto editable** for a PDF; for Markdown, use **Documento a Markdown** or **Documento para análisis**.

2. **Documento para análisis** uses **Documento estructurado · native**. In **Recetas**, you can change **Motor documental** to an installed local engine; the native mode does not require one.

3. Click **Simular**, run the recipe and open its result from Actividad. Check names, numbers, columns and reading order against the original: OCR and inferred tables can be wrong.

<a id="documents--packages"></a>

### What a document package contains

The native engine in Documento para análisis creates **documento.md** and **procedencia.json**. For PDFs and images it adds **estructura.json**; for PDFs it adds page previews and may extract compatible embedded raster images. CSV tables are not extracted automatically: use the separate **Extraer tablas a CSV** step. It infers columns from positions and needs review; it does not guarantee structural recognition. **Paquete de investigación** also groups document extraction according to its steps. Structured document processing limits inputs to **50 MB (50,000,000 bytes)** and unlocked PDFs to **40 pages**. Split larger files. Internal package files remain even when optional receipts are off. [OCR](#glossary--ocr) · [Provenance](#glossary--provenance).

<a id="documents--word"></a>

### Convert Word to PDF or combine documents

For Word → PDF, choose **PDF** in **Conversión o herramienta rápida** or use a compatible **Convertir a PDF** recipe. The native engine uses the local macOS preview; LibreOffice is optional. **Use LibreOffice for Word → PDF when installed** is in Quality. Check logos, fonts, tables and page breaks with either engine, including when using LibreOffice. To combine supported input types, prepare several files and use **Combinar documentos en un PDF**; it publishes a combined PDF with the recipe suffix; use **Mostrar resultados** for its name and path. Locked PDFs or damaged files need to be fixed first.

<a id="documents--compression"></a>

### Compress and redact carefully

In **Quality → Compress PDF**, **Strongest: pages become images** rasterizes pages and loses selectable text and structure, even with Ghostscript installed. **Balanced: text stays selectable** aims to preserve text; check the output. **Anonimizar texto en PDF** also changes the representation to remove matched text; review every page and match before sharing. Native OCR uses Spanish/English; generated headings and notices may remain in Spanish when the interface is English.

<a id="spreadsheets"></a>

## Convert Excel sheets and tables

Tabular conversions preserve basic data; they do not replace an Excel workbook with formulas, macros, charts and layout.

<a id="spreadsheets--steps"></a>

### Choose sheets and convert

1. Add an **XLSX** file to Convertir. Choose **Documento a Markdown**, **Tabla para Excel** where appropriate, or a compatible CSV/JSON/HTML quick action.

2. Open **Settings → Quality → Excel · conversiones tabulares** for the default sheet selection. A recipe can override it under **Excel · conversiones tabulares nativas**.

3. Under **Hoja a exportar**, choose **Primera hoja visible**, **Hoja activa**, **Por nombre** or **Todas las hojas**. For Por nombre, fill in **Nombre exacto de la hoja**. Todas las hojas includes hidden sheets. Review the selection in **Simular** before running.

4. Run the job and open all results from Actividad. Formats that hold a single table may produce separate files for multiple sheets. Check names, order, rows, accents and values.

<a id="spreadsheets--limits"></a>

### Interpret exported values

Native XLSX processing uses stored values and does not recalculate formulas; a stale calculated value may remain stale. It does not preserve macros, charts or all formatting. Legacy XLS and other Office formats may require LibreOffice. XLSX sheet selection requires **Nativo (Vision/PDFKit)** for structured documents; another engine cannot honor the selection and is rejected. [CSV](#glossary--csv) · [JSON](#glossary--json). At most one million selected cells are read; dates may appear as internal values and formulas without a stored result can be blank.

<a id="audio"></a>

## Transcribe audio to text or Markdown

Transcription uses on-device Apple Speech. It produces text without a summary or guaranteed speaker separation.

<a id="audio--steps"></a>

### Prepare the language and transcribe

1. Open **Settings → Documentos → Audio a texto · Apple local**. You need macOS 26 or later, hardware compatible with SpeechTranscriber and a supported language.

2. Choose **Idioma del audio** (initially es-CL) and wait for the status check. If the model is missing, click **Descargar idioma desde Apple…**; this explicit action requires Internet.

3. Add an audio file to Convertir. Choose **Audio a texto · Apple local** or **Audio a Markdown · Apple local**. You can also choose TXT/Markdown in quick actions or **Audio to Text · Apple local** under **Herramientas**.

4. Run the recipe and follow progress in Actividad. Click **Cancelar trabajo** to stop it. Open the TXT or .md using **Mostrar resultados** and check names, numbers and punctuation against the recording.

<a id="audio--limits"></a>

### Requirements, privacy and limits

Once the model is installed, transcription works locally and does not automatically download models while converting. It does not record microphone or system audio, or require Accessibility permission to transcribe files. The source audio is kept even if moving originals to the Trash is enabled. Each file allows up to **4 hours** and **1,000,000 recognized characters**; excess input/output is rejected. Formats AVFoundation cannot read need FFmpeg to prepare a local temporary WAV. Cancellation before confirmation does not publish partial text. For another language, set **Idioma del audio (vacío = Ajustes; ej. es-CL)** in a recipe; multilingual detection is not guaranteed.

<a id="organize"></a>

## Move files to favorite folders

Save destinations and move originals with one click. This workflow changes their location rather than creating a converted copy.

<a id="organize--steps"></a>

### Save a destination and move files

1. Open **Settings → Organización → Añadir carpeta…**. Select one or more folders and confirm with **Guardar destinos**.

2. Edit **Nombre del destino** to make each folder recognizable. The arrows change their order; **Quitar favorito; conserva la carpeta** removes only the shortcut.

3. In **Convertir**, prepare a test file. Under **Mover a favoritos**, click the destination name. It also appears in the **Destinos** category of contextual actions.

4. Check that the file is in the selected folder. To reverse the last move, open **Actividad → Deshacer movimiento** and confirm that the file returned to its original location.

<a id="organize--limits"></a>

### What Undo Move can recover

Only the most recent move record is retained; the next move replaces it. Undo does not overwrite an unrelated file that now occupies the original location. Before moving important files, test with a synthetic one and check the destination and permissions. [How this differs from undoing a conversion](#activity--undo).

<a id="automation"></a>

## Process new files in a watched folder

A rule applies a recipe to new files while METATRON is running and automation is active.

<a id="automation--steps"></a>

### Create and test a rule

1. Create an empty input folder for testing. In **Settings → Saving**, choose a subfolder or a fixed folder outside all watched inputs. Output cannot be the watched folder itself.

2. In **Recetas**, select **Documento a Markdown**. Open **Automatización** and check **Receta elegida** before clicking **Elegir carpeta de entrada…**. The new rule is enabled.

3. Copy a new CSV into the folder after creating the rule. Wait a few seconds for size and modification time to settle. Check Actividad and open the result.

4. Turn off the rule switch to stop it or use **Quitar regla** to remove it. Quick-action rules also exist under **Settings → Automation → Watch folders**; avoid unnecessary duplicate rules for the same input.

<a id="automation--limits"></a>

### What is processed automatically

Monitoring does not recurse into subfolders or follow symbolic links. It ignores files already present when a rule is activated, hidden files and temporary files such as .tmp or .part. It waits for three stable samples, approximately 3 seconds; a file that never settles is abandoned after about 10 minutes. Originals are kept. Files received while a rule or the app was paused/closed are not processed retroactively: copy them again under a new name with the rule active. Use a subfolder or another folder to avoid feedback.

<a id="automation--shortcuts"></a>

### CLI and macOS Shortcuts

The bundled CLI supports Terminal automation. Use its full path, for example: `"/Applications/METATRON.app/Contents/MacOS/metatron-cli" convert demostracion.csv --to md -o salida`. Run this example from the folder containing demostracion.csv; it creates the salida subfolder. To install the **metatron** link, open **Settings → Automation → Command line → Install the metatron Command**. Its message confirms the chosen path; reopen Terminal or add that directory to PATH if needed. You can then use `metatron help` and `metatron convert demostracion.csv --to md -o salida`. Native **Atajos de macOS** actions are implemented, but this ad-hoc distribution cannot run file actions without a valid Apple identity. Use the CLI instead; appearing in Shortcuts does not mean an action is ready to run. [Engines and permissions](#requirements).

<a id="activity"></a>

## Review jobs, cancel and undo

Actividad collects results, errors and recovery actions. Deleting a record and undoing an operation have different effects.

<a id="activity--jobs"></a>

### Review or retry a job

1. Open **Actividad**. Use **Mostrar** to filter **Todos**, **Completados**, **Fallidos** or **Pendientes**, or search with **Buscar archivo o receta**.

2. For a successful job, **Mostrar resultados** reveals its location in Finder. **Copiar** copies the first result; **Compartir…** opens system sharing options.

3. To stop the current job, click **Cancelar trabajo**. The queue can continue with the next job; canceling one does not cancel the entire queue.

4. For a failed, canceled, interrupted or undone job, read its message and choose **Reintentar** after fixing the issue. Operations requiring parameters must be started from the wheel when the message directs you there.

<a id="activity--undo"></a>

### Choose the right Undo action

- **Deshacer in Actividad:** moves verified outputs into the local recovery archive at ~/Library/Application Support/METATRON/Undo/<id>/. It does not universally restore originals sent to the Trash. If an output has changed since creation, Undo may be rejected to protect it.

- **Undo in the quick notification:** sends that action’s results to the Trash and restores originals removed by that same action. Check whether another file now occupies the original location; it must not be overwritten.

- **Deshacer movimiento:** reverses the latest move to favorites; a new move replaces the record. None of these mechanisms is a substitute for backing up your files.

<a id="activity--history"></a>

### Export, retain or clear records

1. Under **Historial**, choose **Conservar todo**, **Conservar 7 días**, **Conservar 14 días** or **Conservar 30 días**. The same setting is under **Organización → Retención del historial**.

2. To save a report, open **Gestionar historial → Exportar historial…** and choose a folder. The suggested filename is **Metatron-actividad.json**.

3. To clear the list, use **Gestionar historial → Borrar todo el historial…** and confirm **Borrar registros**. Completed records and their Undo access are removed; original files, generated files and the pending queue remain.

<a id="compare"></a>

## Compare two PDFs

Get difference images and a per-page report. The percentage does not measure changes in meaning.

<a id="compare--steps"></a>

### Save a comparison

1. Open **Comparar PDF**. Click **Elegir PDF original…** and **Elegir PDF revisado…**. Both PDFs must be unlocked.

2. Click **Comparar**. Under **Elige dónde guardar la comparación**, choose a folder.

3. Review the **Página n** cards and **Abrir imagen**. The **Comparación-<identifier>** folder contains pagina-001.png, the remaining pages and **comparacion.json**.

<a id="compare--interpret"></a>

### Interpret the percentage

Pages are rasterized at 90 dpi and resized to a maximum side of 1500 px. The percentage counts pixels whose difference exceeds 12/255; a page missing from one PDF is marked 100%. A font, scale or position change can affect many pixels without changing the text. A low percentage does not guarantee semantic equivalence either. Review both full documents. [Visual difference](#glossary--difference).

<a id="library"></a>

## Search inside documents

Biblioteca stores a local text index for searches by content, filename or tag.

<a id="library--steps"></a>

### Index and search

1. In **Convertir**, prepare supported PDFs, images, documents or tables. Click **Indexar para buscar**. Convert audio to TXT or Markdown first.

2. When indexing finishes, open **Biblioteca** and enter a query under **Nombre, etiqueta o texto del documento**.

3. Select a row. Read the text and use **Abrir original** or **Mostrar en Finder** to check it against the actual file.

<a id="library--limits"></a>

### What the index contains

The index keeps at most the first 100,000 characters of each document. PDFs and images may use OCR when there is no text layer; check recognition errors. Reindexing the same URL replaces its entry. Tags such as Investigación or Informe are suggested from keywords; they do not certify the content or necessarily use generative AI. Indexed text is stored in the local profile; clearing an Actividad record does not delete the index or original.

<a id="assistant"></a>

## Ask the local assistant for a suggestion

The optional assistant suggests recipes from your written prompt. It does not convert files or run a recipe by itself.

<a id="assistant--steps"></a>

### Ask for and review a suggestion

1. Open **Asistente local** and read its availability status. It requires macOS 26 or later, compatible hardware and Apple Intelligence enabled and ready.

2. Write a short goal, such as Prepare an image for email. Click **Pedir sugerencia**.

3. Read the response and decide which steps to use. To convert files, create or select a recipe in **Recetas** and run it from **Convertir**; a suggestion does not automatically create jobs.

<a id="assistant--limits"></a>

### Availability and scope

Only your written text is passed to the local model; your files are not attached. At most 6,000 characters of the prompt are used. This implementation asks the model to respond in Spanish even when the interface is English. Responses can be wrong or suggest unavailable operations: check this help and the actions that actually appear. If the model is not ready or the button is disabled, native conversions, recipes and OCR still work without the assistant. Neural Engine use is not forced or guaranteed for every operation.

<a id="sharing"></a>

## Share a result or send it over a LAN

Use macOS sharing options or temporarily enable a link on a trusted local network.

<a id="sharing--steps"></a>

### Share from Actividad

1. For a completed job in **Actividad**, choose **Compartir…** to open the macOS sharing panel.

2. For the local network, click **Enviar por LAN**, then **Activar enlace de este archivo** and **Copiar enlace**. This selects only the first individual result; ZIP a folder first if you need to send one.

3. Open the link on another device on the same network. The downloaded filename is metatron.<extension>. Check that it opens correctly; the link expires after 10 minutes.

4. Click **Detener transferencia** or close the sheet to stop serving the file.

<a id="sharing--privacy"></a>

### Network and confidentiality

The transfer uses **unencrypted HTTP** and serves the selected file to anyone with the link on an accessible network. Use it only on a trusted network, testing with sample files before sending sensitive information. It may require macOS Local Network or firewall permission. If it fails, check the network and permission; do not open router ports or disable all protections. The feature is available, but compatibility between your two devices needs testing on your network. [LAN and HTTP](#glossary--lan).

<a id="media"></a>

## Convert video or extract audio

Choose a supported format and check playback, duration and sound; conversion can lose quality.

<a id="media--steps"></a>

### Create a copy in another format

1. In Convertir, click **Quitar todos** and add only a test video or audio file. For video, choose **Compartir vídeo** or open **Conversión o herramienta rápida** and choose MP4 or another offered format.

2. To extract audio from video, choose a supported audio format, such as M4A; MP3 is available with FFmpeg. MP3 and other formats/steps may need FFmpeg; check Rendimiento y motores if they are missing.

3. Review Destino, run the job and open the output from Actividad. Play its beginning, a middle section and its end; compare duration, picture and sound with the original.

<a id="media--advanced"></a>

### Trim, normalize or create a GIF

In Recetas, **Recortar vídeo** uses **Inicio,fin en segundos: 0,10**; that example takes the first 10 seconds. **Normalizar audio**, **Audio mono** and **Unir vídeos** require their engines and supported input types. Check file order before joining. For GIF or frames, use the offered actions and limits in Quality; limiting duration or dimensions reduces size. Automatic validation does not play the entire file. [Codec](#glossary--engine) · [FPS and audio](#glossary--media). Frame extraction is limited to 5,000 JPGs; for long videos it does not represent every frame. Lowering FPS covers more duration before the limit.

<a id="archives"></a>

## Create a ZIP or extract an archive

Use ZIP to group files and folders, or extract an archive to a new output.

<a id="archives--steps"></a>

### Compress or extract

1. In Convertir, clear the selection and add the test files or folders to group. Choose **Copia de archivo ZIP** and run it, checking Destino first.

2. To extract, prepare only the archive and choose **Conversión o herramienta rápida → Extract**. In the wheel, choose Extract under Herramientas.

3. In Actividad, click Mostrar resultados. Open the ZIP or extracted folder and check for the expected files. Repeated ZIP names are made distinct to retain each member.

<a id="archives--limits"></a>

### Compatibility and precautions

ZIP may barely shrink files already compressed, such as JPG or MP4. RAR, 7Z and variants depend on macOS tar/libarchive support. Do not assume a folder is recursively converted to any format: it can be an input for ZIP. Extract unfamiliar archives into a test folder and review their contents before opening executables.

<a id="requirements"></a>

## Data, formats, permissions and engines

Available features depend on file type, macOS, installed languages and local engines. Menus filter options, but a damaged file or a different codec can still fail.

<a id="requirements--availability"></a>

### Available, conditional or experimental

The declared minimum is macOS 14 on Apple Silicon. macOS 14–25 compatibility is experimental and has not been run through validation; historical checks used macOS 26/27. Transcription and the assistant require macOS 26+ and their own prerequisites. Heuristic table extraction and document-layout preservation are approximations to review; the interface does not provide installable third-party plug-ins.

<a id="requirements--formats"></a>

### Formats and components

- **Images:** JPG/JPEG, PNG, HEIC/HEIF, TIFF, BMP and GIF; WebP needs cwebp or FFmpeg with the libwebp encoder; other formats depend on macOS encoders and detected engines. AVIF/SVG/ICO/ICNS and RAW have their own routes or restrictions: use the offered actions and test the result.

- **PDFs and documents:** PDF, TXT, Markdown, HTML/RTF, DOC/DOCX/ODT and other supported formats depend on the route. Word → PDF has a native preview route; LibreOffice expands Office support and may improve layout without guaranteeing it. EPUB has native routes; other e-books and variants are not guaranteed.

- **Tables:** CSV, TSV, JSON and XLSX have native routes; formulas are not recalculated and the full workbook is not preserved. Other Office formats may need LibreOffice.

- **Audio/video:** AVFoundation handles common formats such as WAV, M4A, MP4 and MOV depending on the codec. FFmpeg adds conversions, MP3/non-native formats and advanced steps. An extension and a codec are different concepts.

- **Archives:** ZIP is native; others such as RAR/7Z depend on macOS /usr/bin/tar (libarchive) support for that variant. A format mentioned in a description does not guarantee that your Mac can write it or read every variant.

- **Optional engines:** FFmpeg for media; LibreOffice for Office; Ghostscript for some PDF compression; cwebp/FFmpeg depending on the WebP route. MarkItDown and Docling are optional document adapters configured in **Documentos**. None is required for the first CSV → Markdown example.

<a id="requirements--engines"></a>

### Detect or configure an engine

Open **Rendimiento y motores → Volver a detectar** to see paths and **Opcional · no instalado**. **Settings → Engines** shows components; **Documentos** configures adapter paths and the Speech language. Install components only through an explicit action and from their official source; checking availability does not install them. Docling/MarkItDown may need their own packages or models prepared in advance: METATRON runs them locally and requests supported engines’ no-download/no-remote-service modes. This is not a process-level network block: prepare dependencies/models in advance and check the installed version’s behavior and compatibility. [If an option is missing](#troubleshooting--missing-action).

<a id="requirements--permissions"></a>

### Permissions and offline operation

- Help and native conversions work offline with accessible local files. An iCloud file that has not been downloaded still needs connectivity to become available.

- The Finder-selection shortcut may need **Privacy & Security → Automation → Finder** permission in macOS. Normal dragging/conversion does not require Accessibility; file transcription does not capture your microphone.

- You need read access to inputs and write access to the destination. Protected folders, disconnected drives or low disk space can prevent completion. Choose an allowed folder through the system picker.

- Explicit installation of engines/language models, opening the GitHub releases page and external donation/documentation links require Internet. **Ver versiones de METATRON…** opens that page; this implementation does not automatically check for or install updates.

- Generative AI needs Apple Intelligence to be ready. OCR, subject cutout and transcription are separate features. LAN sends only the file you select when you activate its link; network/firewall permission may be needed.

- The app is locally ad-hoc signed without Apple notarization. Native Shortcuts integration cannot execute with this signature; use the CLI. Universal compatibility with every macOS version or file variant is not certified.

<a id="requirements--storage"></a>

### Where data and settings are stored

The normal profile is **~/Library/Application Support/METATRON/**. **workspace.json** stores recipes, jobs and the Biblioteca index; it can contain file paths and extracted text. **Undo/** holds outputs removed for recovery; **Clipboard/** can hold copied images. Normal preferences use the **local.metatron.app** domain. Results and receipts go to the chosen destination, not necessarily into the profile. Do not delete the profile to fix a conversion problem without backing it up: you would lose history, recipes and the index. An isolated review profile uses a different location. [History and recovery](#activity).

<a id="requirements--performance"></a>

### Understand CPU, Metal and local AI

The app limits heavy tasks to control memory, processes PDFs page by page and uses native routes. Core Image can use Metal; simple resizing uses Core Graphics. Under **Rendimiento y motores → Medir CPU y Metal**, times in ms come from a synthetic 4000 × 3000 image and three runs after warm-up. They do not predict every conversion or prove that all operations use the GPU or Neural Engine. [Units](#glossary--performance).

<a id="troubleshooting"></a>

## Fix common problems

Start with the symptom, read the job message and test with a small file in an accessible folder.

<a id="troubleshooting--missing-action"></a>

### An action or recipe is missing

Check that all selected files are compatible: mixed types can leave fewer shared actions. **No hay recetas compatibles con los archivos preparados.** means the current selection cannot run that recipe. Test one file. Check enabled formats under **Formats & Tools** and engines in Rendimiento y motores. An Excel table does not offer transcription because it is not audio. The Command Palette may show more options than the wheel. Confirm recovery when the action appears and its output opens successfully.

<a id="troubleshooting--no-wheel"></a>

### The wheel does not appear when dragging

Check that METATRON is running and not paused. Move the file slightly before pressing the configured trigger while still dragging. Check **General → Trigger key**. To isolate the gesture, load the file in Convertir and press ⌘K; if actions open, the file is accepted. For ⌃⌥K in Finder, select files and check Automation → Finder permission; a message about no selection may also hide a permission denial. Use Elegir archivos… instead and confirm with a test conversion.

<a id="troubleshooting--not-found"></a>

### I cannot find the result, or there are extra JSON files

In Actividad, clear filters, find the file and click **Mostrar resultados**. Check **Destino** in Convertir, the recipe’s own folder and any number added to an occupied filename. Structured output may be a folder rather than a single file. Turn off **Guardar comprobante JSON junto al resultado** to omit future receipts; procedencia.json and comparacion.json may still belong to the result. Repeat with the demo CSV and check the displayed path. [Saving](#saving).

<a id="troubleshooting--layout"></a>

### Word-to-PDF layout changes, or OCR is wrong

Open both original and output and check available fonts, logos, tables, page breaks and locked pages. Try the same copy with native preview or an installed LibreOffice, selecting the preference in Quality; neither guarantees exact fidelity. If macOS reports **macOS no pudo preparar el diseño de este documento para PDF.** or **Se interrumpió el renderizado del documento. Vuelve a intentarlo.**, retry with a local copy closed in other apps. For OCR, use a clear, correctly oriented scan and verify names and numbers. Visually check the new output before using it.

<a id="troubleshooting--speech"></a>

### Transcription will not start

Check macOS 26+, hardware availability and **Documentos → Audio a texto · Apple local → Idioma del audio**. If the model is missing, use the explicit download with Internet; converting again does not install it. Check that duration is no more than 4 hours and the audio plays. For non-native formats, check FFmpeg. Test a short demo recording in the same language; confirm recognized speech in TXT/.md and that the source recording is intact. [Audio guide](#audio).

<a id="troubleshooting--watch"></a>

### A watched folder is not processing files

The app and rule must be active. Choose output outside all watched input folders: saving beside the original is rejected to prevent a loop. Try a new regular file copied after activating the rule and wait for its size and modification time to settle. Existing files, subfolders, links and files received during a pause are not processed. Check Actividad to distinguish detection from a conversion error. Confirm recovery by getting output from a newly copied CSV. [Set up watching](#automation).

<a id="troubleshooting--undo-fails"></a>

### Undo fails or is unavailable

Check which Undo you are using. Retention or **Borrar registros** can remove history access. A modified output or an occupied original path prevents safe restoration; keep both files and check locations before deciding what to move manually. Do not delete files just to force Undo. Check the profile’s **Undo/** folder and the Trash according to the workflow. Confirm by checking both the original and output. [Recovery scope](#activity--undo).

<a id="troubleshooting--interrupted"></a>

### A job fails, is interrupted or stays queued

Read the message in Actividad. Check read/write permission, free space, connected drives and that iCloud has downloaded the file. After quitting completely, pending jobs may show **Interrumpido al cerrar. Puedes reintentar.**: they do not resume blindly. Fix the cause and use Reintentar. If the message says **Esta operación requiere parámetros. Iníciala desde la rueda.**, start the tool from Acciones. First test a small CSV in a local folder and confirm **Salida verificada** and a readable file; that does not certify layout for other formats.

<a id="troubleshooting--assistant"></a>

### The assistant or Shortcuts is unavailable

The assistant needs compatible Apple Intelligence enabled and ready; its status explains what is missing. Conversion and OCR can work without it. Native Shortcuts actions have an Apple-signing limitation in this ad-hoc distribution: use the CLI. Do not reinstall conversion engines or delete your profile to solve these requirements. [Assistant](#assistant) · [Automation](#automation--shortcuts).

<a id="glossary"></a>

## Understand terms and results

Find what each term means, where it appears and what you can infer from it. Spanish labels are included to help you recognize the interface.

<a id="glossary--recipe"></a>

### Recipe, step and queue

A recipe is a saved sequence; each step transforms the preceding output; the queue orders jobs. See Recetas and Actividad. Example: resize → JPG → remove metadata. One heavy task runs at a time; canceling it does not empty the whole queue.

<a id="glossary--simulation"></a>

### Simulation

A preview of input details, compatibility, warnings and an indicative destination under Convertir → Simular. It does not change files or calculate final file size. Some multi-output paths are finalized during execution.

<a id="glossary--output"></a>

### Original, output, destination and suffix

The original is the input; output is generated content; destination is the save folder; a suffix is text added to the name. See Convertir/Recetas/Saving. demostracion.csv may create demostracion-metatron.md. Moving to favorites moves the original rather than making a new output.

<a id="glossary--markdown"></a>

### Markdown (.md)

Plain text with markup for headings, lists and tables, such as # Heading or | column |. It appears as the Markdown format and in Documento a Markdown. Open it in a text editor; it does not preserve the exact layout of Word/PDF.

<a id="glossary--csv"></a>

### CSV and TSV

Text tables separated by commas or tabs. They appear as tabular formats and extracted tables. In the example, curso,estudiantes is the header. They do not store multiple sheets, macros or layout; check delimiters, accents and values.

<a id="glossary--json"></a>

### JSON

Structured text containing fields and values. Used in exported tables, .metatron.json recipes, history and receipts. JSON is not necessarily disposable: it can be content, configuration or an operation record. Identify its role before deleting it.

<a id="glossary--receipt"></a>

### Receipt and SHA-256 (digest/hash)

The metatron-<UUID>.json receipt records results, paths, byte counts and SHA-256 fingerprints. A hash identifies bytes: changing a byte changes the expected hash. Used for verification/Undo, not proof of visual fidelity, authorship, safety or quality. A URL is a location; a UUID is an identifier.

<a id="glossary--verification"></a>

### Verified output — Salida verificada

An Actividad message after structural, readability and integrity-record checks. It does not guarantee matching document layout or full video decoding: some media checks inspect metadata and the first packet. Review the actual content before sharing.

<a id="glossary--provenance"></a>

### Provenance and document package

Depending on its steps and engine, a package may group Markdown, images, tables and files such as procedencia.json describing the source, engine and warnings. See Documento para análisis and Paquete de investigación. Keep them together to interpret the output; they are not all optional receipts.

<a id="glossary--ocr"></a>

### OCR and text layer — optical character recognition

OCR recognizes characters in an image; a text layer already contains selectable characters in a PDF. See Get Text, PDF a texto editable and Biblioteca. Vision may use OCR when text is absent. For example, 0 can be mistaken for O; check numbers and names. Native OCR uses Spanish/English.

<a id="glossary--metadata"></a>

### Metadata and EXIF

Descriptive data such as camera, date and location; EXIF is a common image metadata format. See Quality and Metadata removal. Removing it can improve privacy but does not remove visible information, filenames or necessarily every metadata field in each format.

<a id="glossary--alpha"></a>

### Transparency or alpha

A channel allowing transparent pixels, common in PNG. It matters for conversion and background removal. JPG/BMP do not keep it; output is flattened onto white. Check the edges and background in the actual image.

<a id="glossary--size"></a>

### File size, bytes, KB and MB

File size is storage used, not image dimensions. Actividad displays it; Limitar tamaño uses decimal KB: 1 MB = 1,000,000 bytes and 1 KB = 1,000 bytes, so 500 KB = 500,000 bytes. macOS formatters may use different units/rounding. Final size is known only after conversion.

<a id="glossary--resolution"></a>

### Resolution, px and dpi/DPI

px counts pixels; a longest side of 1600 px limits dimensions. dpi relates pixels to inches for rendering/printing. See recipes, Quality and PDF tools. More dpi usually increases detail and size, but cannot recover missing source detail.

<a id="glossary--quality"></a>

### Quality and compression

An encoder setting, not a percentage of information retained. See Quality and recipe Salida. 80% does not guarantee 80% of the file size or fidelity. Compression can lose detail or rasterize text; open and review the output.

<a id="glossary--difference"></a>

### Visual difference (%)

The proportion of differing pixels in Comparar PDF at its threshold and rendering scale. It does not measure changed words, meaning or document accuracy. A missing page is marked 100%. Small position changes can increase the percentage.

<a id="glossary--engine"></a>

### Engine, adapter and codec

An engine performs a conversion; an adapter connects an external engine; a codec encodes/decodes audio or video. See Engines/Documentos and errors. FFmpeg, LibreOffice, Ghostscript, MarkItDown and Docling have different roles. A .mp4 extension does not guarantee codec support.

<a id="glossary--index"></a>

### Index and suggested tag

Biblioteca stores extracted text and suggests a category from keywords. An index helps searching but can be incomplete due to OCR or the 100,000-character limit. Investigación is a suggestion, not academic validation or guaranteed classification.

<a id="glossary--undo"></a>

### Retention, Undo and recovery archive

Retention controls how long Actividad records are kept. Undo has different scopes for a notification, job or move. The profile’s Undo/ folder stores outputs removed through Actividad. Clearing records removes recovery access without deleting originals/results. It is not a complete backup.

<a id="glossary--lan"></a>

### LAN, HTTP and temporary link

A LAN is the local network shared by your devices. HTTP is the protocol used by Enviar por LAN and does not encrypt data here. The link serves the first selected file for up to 10 minutes. Use a trusted network and stop the transfer when finished.

<a id="glossary--cli"></a>

### CLI, Terminal and PATH

The CLI is the command-line interface used in Terminal. metatron-cli is the bundled executable; metatron is the optional link installed in the directory confirmed by the installer, for example /opt/homebrew/bin, /usr/local/bin or ~/.local/bin. PATH lists directories where Terminal looks for commands. If metatron is not found, use the executable path or configure PATH; it does not mean conversion is broken.

<a id="glossary--performance"></a>

### CPU, Metal, unified memory and ms

The CPU is the general-purpose processor; the GPU is the graphics processor and Metal enables work on it. Unified memory is shared across Apple Silicon processors. ms means milliseconds: 1,000 ms = 1 s. See Rendimiento y motores. A synthetic benchmark does not predict all workloads or guarantee Neural Engine use.

<a id="glossary--model"></a>

### Local model, language and Apple Intelligence

A model is a recognition or generation resource. The Speech language describes the recording and is independent of the interface language. Apple Intelligence powers the optional assistant, not every conversion. Having an M1 or a prepared Speech model does not guarantee all AI features are available.

<a id="glossary--raster"></a>

### Rasterize

Convert text/drawing into image pixels. Used in strongest PDF compression, redaction and comparison. A page may look similar while losing selectable text, links or structure. Later OCR does not necessarily reconstruct what was lost.

<a id="glossary--media"></a>

### FPS, Hz/kHz and mono

FPS means video/animation frames per second. Hz/kHz describes audio sample rate; 16 kHz means 16,000 samples per second. Mono uses one channel; stereo uses two. See quality and media operations. More FPS or kHz cannot recover missing detail or guarantee better sound.

<a id="glossary--signing"></a>

### Ad hoc signing, Team ID and notarization

A local ad hoc signature identifies the signed content but does not supply an Apple developer identity (Team ID). Notarization is a separate Apple distribution check. These terms appear in installation/Shortcuts requirements. This distribution uses local signing; it does not imply notarization or enable Shortcuts file actions.
