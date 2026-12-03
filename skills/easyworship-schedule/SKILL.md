---
name: easyworship-schedule
description: >-
  Creates complete, livestream-ready EasyWorship 7 (.ewsx) schedules from church liturgy documents (.docx), including custom per-song backgrounds, OBS Virtual Camera lower-third overlays, transparent logo processing, Song DB lookup, and SQLite verification. Use when asked to build, update, or troubleshoot an EasyWorship schedule (.ewsx) or church service presentation package.
---

# EasyWorship Schedule Builder

Build production-ready EasyWorship 7 `.ewsx` schedules for church worship services with projector lyrics and OBS Virtual Camera livestreaming lower-thirds.

## Workflow

### 1. Gather Complete Context & Materials Before Building
Before generating any graphics or building `.ewsx`, inspect the target service folder and ask the user upfront for **every missing reference or asset** so the full picture is clear before work begins:

1. **Tata Kebaktian / Liturgy Reference**:
   - Locate the liturgy `.docx`/text in the service folder. If none is provided, ask the user for the liturgy document/order of service first.
   - Extract text and yellow highlights (`[HL:yellow]`) using [Extract-DocxLiturgy.ps1](./scripts/Extract-DocxLiturgy.ps1) (uses `FileShare.ReadWrite` so it works even if Word is open).
2. **Reference Schedule & Local Song DB**:
   - Inspect any previous reference `.ewsx` in the workspace (especially livestream schedules) to capture exact `OBS Virtual Camera` `resource_feed_pc` settings (`device_name`, `device_uid`, `color_compression`, resolution) and `Global`/`Blank`/`OBS` structures.
   - Search `D:\EasyWorship\v6.1\Databases\Data\Songs.db` & `SongWords.db` using [Search-EasyWorshipSongs.ps1](./scripts/Search-EasyWorshipSongs.ps1) for every highlighted song.
3. **Core Visual & Media Assets (Ask if Not Already Provided)**:
   - **Opening**: Check if an opening video/image (e.g., `opening_video_loop.mp4`, `opening.jpeg`) exists; if not, ask whether the user will supply one or wants one created.
   - **Background Clean (Event/Theme Backdrop)**: If an event poster/opening image contains text, ask whether the user already has or prefers to provide a clean text-free background (`clean.jpg`) for special slides and `Closing` instead of editing out text automatically.
   - **Logo (Church / Event Logo)**: Check whether a specific event logo (e.g., `logo_hut.jpg`) or standard church logo (`logo GKJW`) should be used on camera lower-thirds, and whether a transparent PNG or `.jpg` to convert is available.
   - **Special Song / Performance Videos**: For items mentioning an official/choir/youth video, ask whether the video file exists (and its path) or if lyrics slides should be created instead.
   - **Closing**: Confirm whether to include a themed `Closing` slide and any specific wording/theme quote.
4. **Liturgical & Speaker Details (Never Guess)**:
   - Ask the user in one concise batch for:
     - Any song whose lyrics are missing from `Songs.db`, or when multiple lyric variants exist.
     - Speaker/liturgist names (`P`, `PF`, Scripture reader, special ceremony leads) for each camera lower-third, and which sessions should omit names or use slides instead of camera.
     - Whether `Bacaan Alkitab` should display full verses or intro/title slides only, and whether creeds/prayers (`Pengakuan Iman Rasuli`, `Doa Bapa Kami`) use spoken text slides, sung lyrics, or camera.
     - Any wording rules (e.g., replacing `"ibadah"` with `"kebaktian"`, noting that `"Panggilan Ibadah"` / `"Panggilan Kebaktian"` must specifically become `"Panggilan Berbakti"`) and background style preferences per song.
5. **Confirm the Full Outline**: Only start generating backgrounds/overlays and building the `.ewsx` once all materials, lyrics, speaker attributions, and special slide formats are clear.

### 2. Prepare & Organize Visual Assets
Keep all generated assets cleanly inside `<ServiceFolder>\Assets\` (`Backgrounds\`, `LowerThird\`, `Closing\`):
- **Logos / Emblems**: Convert `.jpg` logos to transparent PNG via [Remove-LogoWhiteBg.ps1](./scripts/Remove-LogoWhiteBg.ps1) (perimeter flood-fill + anti-aliased edge feathering so interior white details are preserved).
- **Per-song / Bible backgrounds**: Create or prepare cohesive 16:9 (`1920x1080`) backgrounds matching each song's theme, with a darkened/softened center vignette so white lyric text remains readable.
- **Event / Clean backgrounds & Closing**: When building on a user-supplied clean backdrop (e.g., `clean.jpg` or `opening.jpeg`), resize cleanly to `1920x1080` and render crisp Indonesian typography with GDI+ (`Book Antiqua` / `Palatino Linotype` / `Segoe UI`).
- **Opening Video**: Inspect `.mp4` `mvhd`/`tkhd` atoms for exact `width`, `height`, and `duration` (`seconds * 10000000` in 100-ns units), and configure `Mute=1`, `RepeatingType=1`.

### 3. Build the `.ewsx` Schedule Database
Clone a working reference `main.db` (preserving `info`, `Global`, `Blank`, `OBS`, and `resource_feed_pc` OBS camera settings), prune unused presentations with `PRAGMA foreign_keys = ON;`, and populate all schedule items in exact liturgical order (`group_level=0`, `order_index=0..N`).

Follow the critical EasyWorship 7 schema rules in [ewsx-schema-and-gotchas.md](./references/ewsx-schema-and-gotchas.md) and church conventions in [liturgy-conventions.md](./references/liturgy-conventions.md):
- Always run SQLite scripts via **32-bit PowerShell** (`C:\Windows\SysWOW64\WindowsPowerShell\v1.0\powershell.exe`) using [SqliteHelper.cs](./scripts/SqliteHelper.cs), which registers EasyWorship's custom `UTF8_U_CI` collation.
- **Song / Liturgy items (`presentation_type=6`)**: Must use `element_uid` `'CONTENT_SONG'`, `'COPYRIGHT'`, and `'CONTENT_SCRIPTURE'` with `from_master=1` and `thumbnail_slide_id=NULL` so lyrics appear in EasyWorship Preview and remain editable.
- **Camera Lower-Third items (`presentation_type=8`)**: Link every slide to a real Presentation Theme (`presentation_type=12`, `layout_flag=15`, `theme_slide_uid='TITLE'`). Never place a full-screen `element_type=2` PNG behind `TITLE`/`SUBTITLE`—use native `element_type=7` `roundRect` shapes ([roundRect.xml](./scripts/roundRect.xml)) with `resource_color` BGR integers for cards/borders, and keep `element_type=2` PNGs strictly in non-overlapping zones.

### 4. Verify Before Delivering
Run [Verify-Ewsx.ps1](./scripts/Verify-Ewsx.ps1) against the packaged `.ewsx` and confirm:
- `PRAGMA integrity_check;` = `ok`
- `PRAGMA foreign_key_check;` = `0` violations
- `file` table count equals `media\` ZIP entry count (`Missing: 0`)
- Zero malformed `element_property` rows (`Bad element_property rows: 0`)
- Zero unwanted terms (e.g., `"ibadah"` when `"kebaktian"` is required)
- Visually inspect rendered previews of custom graphics (`Closing`, `LowerThird`, special text placements) to confirm zero clipping or overlap.
