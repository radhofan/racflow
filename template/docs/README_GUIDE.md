<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# How to Write a Good README

Guideline for writing and reviewing `README.md` in this repository. Combines Alexey Grigorev's README framework (`https://aishippingblog.com/p/how-to-write-a-good-readme`) with Radhofan's section-based README template and `MARKDOWN_RULES.md`.

## Who Reads Your README

Write for three readers at once: a reviewer scanning in 10 seconds for concrete evidence, a technical teammate evaluating architecture and trade-offs, and your future self returning months later to run and extend the repo.

## The Four Questions Every README Answers

| Reader Question | Section in `README.md`<img width="330" height="0"> | What to include |
|---|---|---|
| 1. What is this project? | `# Project Name` intro + `## Features` (or `## Models` / `## Sites`) | concrete 1-paragraph summary (user, problem, solution — never open with a bare tech list), live link or demo if deployed |
| 2. How was it built? | `## Project Architecture` (`### 1. Layout`, `### 2. Tools`, `### 3. Decisions`, `### 4. Where to Read`) | folder table, single-job tools table, why-X-over-Y decisions table, links to deeper `docs/` |
| 3. Can I run and reproduce it? | `## How to Run` | shortest reliable path from a clean machine: prerequisites, install, `.env.example`, migrations or data pulls, run and test commands |
| 4. Does it work well and where does it stop? | `## Evaluation`, `## Testing`, `## Monitoring`, or `## Limitations` (when applicable) + `## Core Engineering Value` | real test commands, evaluation metrics for AI/ML repos, honest boundaries, and Radhofan + external core values |

## Required Section Order

### 1. Title and Concrete Overview

Start with `# <Project Name>` and one plain-English paragraph answering who uses it, what problem it solves, and what the system does. Avoid buzzwords and do not open with a list of technologies.

### 2. Project Architecture

Summarize the pattern in 2 to 3 sentences, then include four numbered `###` tables: `### 1. Layout`, `### 2. Tools`, `### 3. Decisions`, and `### 4. Where to Read`.

### 3. Domain Inventory (`## Features`, `## Models`, or `## Sites`)

One full-width table mapping each user-facing feature, model, or site to what it does and its folder path.

### 4. How to Run

Exact ```` ```bash ```` commands from clean clone to running app and tests, documenting prerequisites, required vs optional environment variables (`.env.example`), and any external services.

### 5. Evidence and Limitations (when applicable)

Report real evaluation metrics, monitoring, deployment, and known limitations honestly. Use present tense only for behavior that already exists; never describe planned features as shipped.

### 6. Core Engineering Value

Close with Radhofan's core engineering values table (`AGENTS.md`, `MARKDOWN_RULES.md`, `README.md`, repo-local `.agents/skills/`, CodeGraph, read-only git) and external core values specific to the repo (crediting `How to write a good README` plus stack guides).

## Verification Checklist (`MARKDOWN_RULES.md`)

- Line 1 starts with `<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->`.
- Every `###` subheading is numbered (`### 1.`, `### 2.`).
- Code blocks use ```` ```bash ```` or inline backticks only; zero `>` blockquotes or callouts.
- Every short table includes an `<img width="..." height="0">` spacer directly after its widest header text with no space to fill GitHub's 838px README width.
- Every command, file path, env var, and link is verified against the actual repo before finishing.
