---
name: markdown-rules
description: Enforce Radhofan's Split-Mode MARKDOWN_RULES.md whenever creating or editing Markdown files — Landing Page Mode for README.md (hero graphics, badges, collapsible drawers, alerts) and crisp structured engineering docs for docs/*.md, with sentinel headers, real code fence languages, and responsive native tables.
disable-model-invocation: true
---

# markdown-rules

Use this skill whenever you create or edit any `.md` file inside a repository governed by `MARKDOWN_RULES.md`.

## Checklist

1. Start every `.md` file with the exact sentinel comment on line 1:
   `<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->`
2. Place every `.md` file under `docs/` except `README.md`, `AGENTS.md`, `MARKDOWN_RULES.md`, and the thin `CLAUDE.md` pointer at the repo root (and `deprecated/README.md` when snapshots exist).
3. Follow **Split Mode**:
   - **`README.md` (Landing Page Mode):** Allowed to use `<p align="center">`, `<picture>` light/dark graphics (`docs/assets/`), flat-square Shields.io badges, `<details><summary>` drawers, GitHub Alerts, and clean unnumbered headings. Prefer custom colorful SVG/PNG graphics over Mermaid diagrams.
   - **Internal docs (`docs/*.md`, `presets/*.md`, `prompts/*.md`):** Start with `#`, use `##` for sections, and number `###` subheadings (`### 1.`, `### 2.`) when used. Keep prose crisp and direct.
4. Always include a real language tag on every opening code fence (`bash`, `json`, `yaml`, `ts`, `python`, `dart`, `text`, etc.). Never leave a bare opening ` ``` ` fence.
5. GitHub Alerts (`> [!NOTE]`, `> [!TIP]`, `> [!IMPORTANT]`, `> [!WARNING]`, `> [!CAUTION]`) are allowed sparingly for real callouts. Avoid generic unstructured `>` quote walls.
6. Use clean native Markdown tables without `<img width="..." height="0">` pixel spacers.

## Validation

Before finishing any Markdown edit:

- Verify line 1 has the AI agent sentinel comment.
- Verify every opening fenced code block specifies a real language tag.
- Verify internal `docs/*.md` `###` headings start with a number (`### 1.`).
- Verify no `<img width="..." height="0">` hack spacers remain in tables.
- Verify every linked file, asset, and command exists and is accurate.
