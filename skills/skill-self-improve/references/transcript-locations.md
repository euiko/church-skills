# Session Transcript Locations

## Antigravity (Windows / macOS / Linux)
- **Compact transcript**:
  `%USERPROFILE%\.gemini\antigravity\brain\<conversation-id>\.system_generated\logs\transcript.jsonl`
  *(macOS/Linux: `~/.gemini/antigravity/brain/<conversation-id>/.system_generated/logs/transcript.jsonl`)*
- **Full untruncated transcript** (when `truncated_fields` appears in `transcript.jsonl`):
  `%USERPROFILE%\.gemini\antigravity\brain\<conversation-id>\.system_generated\logs\transcript_full.jsonl`
- **Tip**: Sort folders under `brain\` by `LastWriteTime` descending to find the most recent sessions.

## OpenCode
- **Export a session transcript as JSON**:
  `opencode session list` then `opencode export <session-id> > session.json`
- **Local storage directory**:
  - Windows: `%USERPROFILE%\.local\share\opencode\storage\` (or `%APPDATA%\opencode\`)
  - macOS / Linux: `~/.local/share/opencode/storage/`
