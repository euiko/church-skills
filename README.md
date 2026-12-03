# Church Skills (EasyWorship & Self-Improvement)

Koleksi skill untuk **Antigravity** dan **OpenCode** di folder `Pujian Tata Ibadah 2026`.

## Daftar Skill

1. **`easyworship-schedule`** (`skills/easyworship-schedule/`)
   - Membuat jadwal EasyWorship 7 (`.ewsx`) lengkap dari file tata kebaktian `.docx` (termasuk membaca highlight kuning, mencari lirik di `Songs.db`, menyiapkan background per lagu/bacaan, memproses logo transparan, dan membuat lower-third kamera OBS yang bisa diedit).
   - Dilengkapi skrip helper (`Extract-DocxLiturgy.ps1`, `Search-EasyWorshipSongs.ps1`, `Remove-LogoWhiteBg.ps1`, `Verify-Ewsx.ps1`, `SqliteHelper.cs`) dan dokumentasi teknis (`references/ewsx-schema-and-gotchas.md`, `references/liturgy-conventions.md`).

2. **`skill-self-improve`** (`skills/skill-self-improve/`)
   - Membaca transkrip sesi Antigravity (`transcript.jsonl`) atau ekspor sesi OpenCode untuk mengekstrak koreksi pengguna, error tool, dan akar masalah, lalu memperbarui skill terkait secara ringkas dan terverifikasi.
   - Dilengkapi `scripts/Inspect-Transcript.ps1` dan `references/transcript-locations.md`.

## Cara Install

### Windows (PowerShell)
Install ke **Global** (Antigravity + OpenCode):
```powershell
.\install.ps1
```

Atau install hanya ke salah satu / ke folder **Workspace** (`Pujian Tata Ibadah 2026`):
```powershell
# Hanya ke Antigravity (Global: ~/.gemini/config/skills)
.\install.ps1 -Target antigravity -Scope global

# Hanya ke OpenCode (Global: ~/.config/opencode/skills)
.\install.ps1 -Target opencode -Scope global

# Ke Workspace (.agents/skills dan .opencode/skills)
.\install.ps1 -Target all -Scope workspace

# Gunakan -Link (Junction) agar perubahan di folder ini langsung sinkron
.\install.ps1 -Target all -Scope global -Link
```

### Bash / Git Bash / WSL / macOS / Linux
```bash
./install.sh --target all --scope global
# atau:
./install.sh --target all --scope workspace --link
```

## Lokasi Tujuan Install
- **Antigravity Global**: `~/.gemini/config/skills/`
- **Antigravity Workspace**: `<workspace>/.agents/skills/`
- **OpenCode Global**: `~/.config/opencode/skills/`
- **OpenCode Workspace**: `<workspace>/.opencode/skills/`
