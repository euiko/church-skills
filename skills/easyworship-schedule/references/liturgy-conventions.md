# GKJW Pepanthan Sumberdem Liturgy & Livestream Conventions

## Terminology
- Check whether the user requires replacing **"ibadah"** with **"kebaktian"** across all presentation titles, notes, lower-third titles, and slide text.
- **Exception for Call to Worship**: **"Panggilan Ibadah"** / **"Panggilan Kebaktian"** must specifically be written as **"Panggilan Berbakti"** (e.g., `PANGGILAN BERBAKTI` in presentation titles and lower-third overlays), never `"Panggilan Kebaktian"`.

## Livestreaming Structure (Reference: 15 Nov 2026 & 3 Dec 2026)
- **Camera Feed**: Use `OBS Virtual Camera - (DirectShow)` (`device_uid = ezFN:OBS Virtual Camera`, `1920x1080`, `frame_rate = 333333`).
- **Schedule Ordering**: Interleave camera session items (`presentation_type = 8`) directly between songs/readings in exact liturgical order so operators can step downward sequentially during live service, plus include a clean `Kamera OBS (Polos)` (`presentation_type = 3`) fallback at the end.
- **Speaker Attribution**:
  - Sessions led by the pastor/pelayan firman (`PF`) show the session title + pastor name (e.g., `VOTUM DAN SALAM` / `Pdt. Bil Clinten Sudirman, S.Si`).
  - `Tema Kebaktian` shows `TEMA KEBAKTIAN` + the full theme quote in italics.
  - Special non-speaker sessions (e.g., `Prosesi Pemotongan Tumpeng`) or `P` sessions without an assigned majelis name show the session title + church/event subtitle without fabricating a speaker name.
- **Bible Reading (`Bacaan Alkitab`)**: Usually presented as title/intro slides (`PELAYANAN FIRMAN TUHAN` -> `BACAAN ALKITAB` -> `HALELUYA` -> `AMIN...`) unless the user explicitly requests full verses on screen.
- **Song Database**: Located at `D:\EasyWorship\v6.1\Databases\Data\Songs.db` and `SongWords.db`. Always check there first before asking the user for lyrics, and confirm when multiple lyric variants exist (e.g., *Indah Rencana-Mu Tuhan*).
