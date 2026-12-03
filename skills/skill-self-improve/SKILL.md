---
name: skill-self-improve
description: >-
  Analyzes past Antigravity or OpenCode session transcripts to extract user corrections, tool errors, root causes, and undocumented environment quirks, then updates target skills (SKILL.md, references, scripts) cleanly without bloating them. Use when the user asks to learn from a session, improve a skill from transcripts, or persist fixes discovered during debugging.
---

# Skill Self-Improvement from Session Transcripts

Turn real debugging lessons, user corrections, and verified fixes from session transcripts into durable, concise skill updates.

## Workflow

### 1. Locate & Extract the Transcript
See [transcript-locations.md](./references/transcript-locations.md) for Antigravity and OpenCode paths.
Run [Inspect-Transcript.ps1](./scripts/Inspect-Transcript.ps1) on the target `transcript.jsonl` (or latest Antigravity conversation) to surface:
- User requests and follow-up corrections (e.g., UI bugs, formatting preferences, domain rules).
- Failed commands / non-zero exit codes / tool errors and what resolved them.
- Referenced files and modified skill/script paths.

If a line in Antigravity `transcript.jsonl` has `truncated_fields`, inspect only that specific line number in `transcript_full.jsonl`.

### 2. Distill High-Signal Lessons (Avoid Bloat)
Only promote findings that are **reusable across future sessions** and **directly verified in tool output or user confirmation**:
- **Root-cause bugs & invariants** (e.g., required schema fields, collation registration, z-order behavior, PowerShell quirks).
- **Missing pre-flight checks or verification gates** (e.g., adding a check to `Verify-*.ps1` so the same failure cannot recur).
- **Domain/user preferences** that apply broadly (e.g., terminology rules, asset folder organization).

Do **not** add one-off filenames, temporary paths, or unverified guesses to a skill.

### 3. Update the Target Skill Cleanly
1. Locate all copies of the target skill that should stay in sync:
   - Source repository copy (e.g., `church-skills/skills/<skill-name>/`)
   - Installed copies in Antigravity (`~/.gemini/config/skills/` or `<workspace>/.agents/skills/`) and OpenCode (`~/.config/opencode/skills/` or `<workspace>/.opencode/skills/`).
2. Place concise procedural steps in `SKILL.md`, move deep technical tables/pitfalls to `references/*.md`, and encode deterministic checks directly into `scripts/*.ps1`.
3. Re-run the install script (if updating the source repo) so Antigravity and OpenCode receive the improved skill.

### 4. Verify the Improvement
- Confirm YAML frontmatter (`name`, `description`) is valid and intact.
- Confirm any edited helper script executes cleanly with `-WhatIf` or on a sample input.
- Summarize to the user: what transcript evidence drove each change, which files were updated, and where they were synced.
