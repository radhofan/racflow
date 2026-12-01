<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# How to Write a Good README

Guideline for writing and reviewing `README.md` across every Radhofan repository. It combines Alexey Grigorev's four-question substance framework (`https://aishippingblog.com/p/how-to-write-a-good-readme`) with **30k-star Landing Page Mode** under Split-Mode `MARKDOWN_RULES.md`.

## Who Reads Your README

- A collaborator or reviewer scanning the top screen in 10 seconds to understand what the project is and verify rigor without digging through folders.
- A technical stakeholder or user deciding whether the architecture, verification quality, and quick start justify adopting or contributing.
- Your future self returning months later who needs the exact commands, architecture, and decisions fast.

## The Four Questions + Landing Page Polish

| Reader Question | Where it lives in `README.md` | What to include |
|---|---|---|
| 1. What is this project? | Centered Hero Banner + 1-paragraph overview | dark/light `<picture>` hero graphic (`docs/assets/`), flat-square Shields.io badges, anchor nav, crisp 1-paragraph summary (never open with a bare tech list) |
| 2. Can I run it in 30 seconds? | `## Quick Start` (near the top!) | shortest reliable copy-paste commands from a clean checkout |
| 3. How does it work & why? | Visual Graphic + `## Architecture` + `## Features` | clean custom SVG/PNG architecture or workflow graphic (no Mermaid!), concise folder & feature tables |
| 4. How is it verified & where to read deeper? | `## Verification` + `## Documentation` + `<details>` drawers | real test/security commands, honest limitations, links to `docs/`, and verbose reference tables tucked inside `<details><summary>` drawers |

## Visual Polish Rules (Landing Page Mode)

### 1. Use Custom Colorful Graphics Instead of Mermaid

- Store custom SVG/PNG visuals inside `docs/assets/` with `-light` and `-dark` variants rendered via `<picture>` (`prefers-color-scheme: dark` / `light`).
- Give every visual a clean rounded background card, harmonious color bands, generous padding, and crisp legible text. Visually inspect rendered images before shipping.

### 2. Keep the Main Scroll Airy

- Put **Quick Start** in the top 25% of the page, right after the hero block.
- Never stack 5+ giant tables back-to-back on the main scroll — tuck verbose inventories (full layouts, long tool lists, upstream attributions) into `<details><summary><strong>...</strong></summary>...</details>` drawers.
- Use clean responsive native Markdown tables — never insert `<img width="400" height="0">` pixel spacers.

### 3. Formatting and Verification Checklist

- Line 1 has `<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->`.
- Every opening code fence specifies its real language (`bash`, `ts`, `python`, `dart`, `json`, `yaml`, `text`).
- GitHub Alerts (`> [!NOTE]`, `> [!TIP]`, `> [!IMPORTANT]`, `> [!WARNING]`) are used sparingly for real callouts only.
- Verify every path, image asset, badge link, command, and claim directly against the live repository before finishing.
