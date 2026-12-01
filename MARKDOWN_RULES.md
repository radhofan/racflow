<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# Repo MD Rules

1. Always start every `.md` file with the exact AI agent sentinel comment on line 1 (`<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->`).
2. Keep the repository root clean: only `README.md`, `AGENTS.md`, `MARKDOWN_RULES.md`, and `CLAUDE.md` live at the root. Every other `.md` file lives in `docs/` (or `deprecated/README.md` when snapshots exist).
3. Use Split Mode so public `README.md` pages look polished while internal `docs/*.md` stay fast and consistent:
   - **`README.md` (Landing Page Mode):** Allowed to use centered hero blocks (`<p align="center">`), dark/light responsive `<picture>` graphics stored in `docs/assets/`, flat-square Shields.io badges, collapsible `<details><summary>` drawers, GitHub Alerts (`> [!NOTE]`, `> [!TIP]`, `> [!IMPORTANT]`, `> [!WARNING]`, `> [!CAUTION]`), clean headings without forced `### 1.` numbering, and standard responsive Markdown tables. Prefer custom colorful SVG/PNG graphics over Mermaid diagrams.
   - **Internal docs (`docs/*.md`, `presets/*.md`, `prompts/*.md`, `template/docs/*.md`):** Start with `#` heading, use `##` for sections, and number `###` subheadings (`### 1.`, `### 2.`) when used. Keep prose crisp and direct with zero fluff.
4. For code blocks, always specify the real language tag (`bash`, `json`, `yaml`, `ts`, `python`, `dart`, `text`, etc.) — never leave a bare opening fence (` ``` `). Use inline backticks for paths, commands, and identifiers.
5. Use GitHub Alerts (`> [!NOTE]`, `> [!TIP]`, `> [!IMPORTANT]`, `> [!WARNING]`, `> [!CAUTION]`) sparingly for real callouts; never write generic unstructured `>` quote walls.
6. Use clean, responsive native Markdown tables — do not insert hacky `<img width="..." height="0">` pixel spacers that break on mobile or narrow panes.
7. Write direct, clear technical English and fix grammar and punctuation when creating or editing Markdown files.
