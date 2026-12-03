# EasyWorship 7 `.ewsx` Schema & Hard-Won Gotchas

## 1. Archive & Database Basics
- `.ewsx` is a standard ZIP archive containing `main.db` (SQLite) at root and media files under `media\<filename>`.
- `file.file_hash` is the lowercase 64-char SHA-256 hex digest of the media file.
- `C:\Program Files (x86)\Softouch\EasyWorship 7\sqlite3.dll` is **32-bit**. Always execute PowerShell scripts loading `SqliteHelper.cs` with `C:\Windows\SysWOW64\WindowsPowerShell\v1.0\powershell.exe`.

## 2. Collation & Foreign Keys
- Indexed text columns (`presentation.title`, `resource.title`, etc.) use `COLLATE UTF8_U_CI`. Register `UTF8_U_CI` via `sqlite3_create_collation` (`SqliteHelper.cs` does this automatically).
- SQLite disables foreign-key cascades by default. Always run `PRAGMA foreign_keys = ON;` **before** `BEGIN IMMEDIATE;` when deleting old `presentation` or `resource` rows, otherwise `resource_image`, `resource_video`, `resource_powerpoint`, and `file` rows remain orphaned.
- After pruning unused presentations/resources, delete unreferenced `file` rows and run `VACUUM;`.

## 3. Songs & Liturgy Slides (`presentation_type = 6`)
- **Preview blank & uneditable bug**: EasyWorship requires exact `element_uid` values on both the Theme Master (`presentation_type = 13`) and Song slides (`presentation_type = 6`):
  - `BACKGROUND` (`element_type = 0` on slide, `1` video / `2` image on theme)
  - `AUDIO` (`element_type = 5`)
  - `CONTENT_SONG` (`element_type = 6, element_style_type = 4, from_master = 1` on slide)
  - `COPYRIGHT` (`element_type = 6, element_style_type = 8, from_master = 1` on slide)
  - `CONTENT_SCRIPTURE` (`element_type = 6, element_style_type = 5, from_master = 1` on slide)
- Using `'SONG'`, `'FOOTER'`, or `from_master = 0` causes EasyWorship's Preview list to appear empty and disables the Song Editor.
- Keep `presentation.thumbnail_slide_id = NULL`, `ready = 1`, `error_no = 0`.
- For non-centered / custom-colored text slides (e.g., Pengakuan Iman Rasuli over a parchment background), apply the custom `x, y, width, height`, `Text_Format: Capitalize_All=0`, and `Text_Style_101` (`Font_Color`, `Outline_Enabled=0`, `Shadow_Enabled=0`) on **both** the Theme Master `CONTENT_SONG` slot and the slide `CONTENT_SONG` element, and use direct RTF without `\sdewtemplatestyle101` overriding `\cf1`.

## 4. Camera Lower-Thirds & OBS Feed (`presentation_type = 8` + Theme `12`)
- **Z-order & editability bug**:
  - Never place a full-screen (`0,0,1,1`) `element_type = 2` PNG behind `TITLE`/`SUBTITLE`—EasyWorship's image layer will paint over the text.
  - Build cards with EasyWorship's native `element_type = 7` `roundRect` shapes (`roundRect.xml`) and `resource_color` BGR fills (`0x00BBGGRR`). To create a crisp colored border, layer an outer `roundRect` (border color) slightly larger behind an inner `roundRect` (card fill).
  - Keep `element_type = 2` transparent PNGs (logos, badges) in coordinates that do not overlap `TITLE` or `SUBTITLE`.
  - Link camera presentation slides (`presentation_type = 8`) to a real Presentation Theme (`presentation_type = 12`, `layout_flag = 15`, `theme_slide_uid = 'TITLE'`, `from_master = 1` on inherited shapes/text) so text remains editable in Presentation Editor.
  - Use direct RTF (`\sdastextstyle0\plain ... \cf1\sdnotstroke\sdnotshad`) without `\sdewtemplatestyle300` so `\cf1` text color is not overridden to dark/black.

## 5. Color Encoding (`resource_color.color` & `Font_Color`)
EasyWorship stores colors as Windows Delphi `TColor` **BGR** integers:
$$\text{BGR} = (B \times 65536) + (G \times 256) + R$$
Examples:
- Rich Maroon `#520A10` -> `1051218`
- Warm Gold `#E0B24E` -> `5157600`
- Title Gold `#F8DA78` -> `7920376`
- Cream White `#FFF8E8` -> `15268095`
- Dark Maroon Text `#480C0E` -> `920648`

## 6. PowerShell 5.1 Pitfalls
- **Single-element array unwrapping**: `@(@("Key", "Val", 5))` in a PowerShell hashtable unwraps to a 1D array, causing `foreach` to iterate over string characters (`key='R', value='e', value_type='p'`, triggering Delphi's `'e' is not a valid integer value`). Always guard with `if ($list[0] -isnot [System.Array]) { $list = ,$list }` and validate `[int]$prop[2]`.
- **Reserved `$pid`**: PowerShell `$pid` is read-only (process ID); always use `$presId`.
- **Smart quotes / en-dash**: Windows PowerShell 5.1 reads UTF-8 without BOM as Windows-1252. Use `[char]0x201C`, `[char]0x201D`, `[char]0x2013` in `.ps1` scripts.
