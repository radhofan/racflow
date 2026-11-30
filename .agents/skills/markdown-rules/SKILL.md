---
name: markdown-rules
description: Enforce Radhofan's MARKDOWN_RULES.md whenever creating or editing Markdown files in a repository, including the top AI agent sentinel comment, heading hierarchy, bash-only code blocks, minimal plain prose, no blockquotes, and 838px full-width GitHub tables.
---

# markdown-rules

Use this skill whenever you create or edit any `.md` file inside a repository governed by `MARKDOWN_RULES.md`.

## Checklist

1. Start every `.md` file with the exact sentinel comment on line 1:
   `<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->`
2. Place every `.md` file under `docs/` except `README.md`, `AGENTS.md`, `MARKDOWN_RULES.md`, and the thin `CLAUDE.md` pointer at the repo root (and `deprecated/README.md` when snapshots exist).
3. Start the body with a `#` heading. Use `##` for major sections. Always number `###` subheadings (`### 1.`, `### 2.`).
4. Use only ```` ```bash ```` fenced code blocks or inline backticks. Never use other code fence languages such as `text`, `markdown`, `json`, or `mermaid` in repo docs.
5. Write concise, raw prose. Use bullet points, numbering, bold, and italic only when genuinely necessary.
6. Never use `>` blockquotes or GitHub alert boxes (`> [!NOTE]`, `> [!TIP]`, etc.) for notes, warnings, or callouts.
7. Match the plain, direct voice and structure of `README.md` and fix grammar and punctuation.
8. Make every table fill the 838px GitHub README width. For tables whose content is short, place an inline spacer right after the widest column header with no leading space:
   `| Column | What it does<img width="400" height="0"> | Docs |`
   Size the spacer so the table spans the full width without wrapping the header onto a second line.

## Validation

Before finishing any Markdown edit:

- Verify line 1 has the AI agent sentinel comment.
- Verify no lines begin with `>`.
- Verify every fenced code block opens with ```` ```bash ```` (never another language tag or bare fence).
- Verify every `###` heading starts with a number (`### 1.`).
- Verify short tables include a properly sized `<img width="..." height="0">` spacer in their widest column header.
