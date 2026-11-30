<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# How to Write a Good README

Guideline for writing and reviewing `README.md` across every Radhofan repository. It combines Alexey Grigorev's README framework (`https://aishippingblog.com/p/how-to-write-a-good-readme`) with Radhofan's section-based README template and `MARKDOWN_RULES.md`.

## Who Reads Your README

Write for three readers at the same time:

- A reviewer or collaborator who scans the README in 10 seconds to understand what the project is and verify claims without digging through folders.
- A technical stakeholder or hiring team deciding whether the architecture, engineering rigor, and evidence justify going deeper.
- Your future self returning months later who needs to know how the system works, why decisions were made, and how to run it from scratch.

## The Four Questions Every README Answers

| Reader Question | Where it lives in Radhofan's README<img width="330" height="0"> | What to include |
|---|---|---|
| 1. What is this project? | `# Project Name` intro + `## Features` (or `## Models` / `## Sites`) | concrete 1-paragraph overview (who, problem, solution — never open with a bare tech list), live link or demo if deployed |
| 2. How was it built? | `## Project Architecture` (`### 1. Layout`, `### 2. Tools`, `### 3. Decisions`, `### 4. Where to Read`) | folder table, single-job tools table, why-we-chose-X-over-Y decisions table, links to deeper `docs/` |
| 3. Can I run and reproduce it? | `## How to Run` | shortest reliable path from a clean machine: prerequisites, install, `.env.example` copy, data/migrations, startup, and verification commands |
| 4. Does it work well and where does it stop? | `## Evaluation`, `## Testing`, `## Monitoring`, or `## Limitations` (when relevant) + `## Core Engineering Value` | real test command, evaluation metrics for AI/ML repos, honest limitations, and Radhofan + external core engineering values |

## Required Section Order (Radhofan Standard Template)

Every project `README.md` starts with the AI agent sentinel on line 1, obeys `MARKDOWN_RULES.md` strictly, and follows this section skeleton:

### 1. Title and Concrete Overview

Start with `# <Project Name>` followed by one plain-English paragraph answering who the project is for, what problem it solves, and what the system does. Avoid hype phrases ("AI-powered platform", "innovative solution") and do not start with a list of frameworks.

### 2. Project Architecture

Open with 2 to 3 sentences explaining the overall pattern (for example MVVM with layers, feature-sliced Vite kiosk, Kedro monorepo, or subdomain Next.js App Router) followed by four numbered `###` subsections:

- `### 1. Layout` — full-width table mapping each important top-level folder and key file to what goes inside. Skip noisy generated folders.
- `### 2. Tools` — full-width table (`Tool`, `What it does here`, `Docs`) where each tool has one clear job so nothing has two sources of truth.
- `### 3. Decisions` — full-width table (`Decision`, `Why`) capturing material trade-offs (chose X over Y because of constraint Z).
- `### 4. Where to Read` — full-width index table (`Need`, `What it covers`, `Docs`) linking every doc in `docs/`, `AGENTS.md`, `MARKDOWN_RULES.md`, and the daily workflow playbook.

### 3. Domain Inventory (`## Features`, `## Models`, or `## Sites`)

One full-width table listing every user-facing feature, ML model, or subdomain site alongside what it does and its folder path.

### 4. How to Run

Shortest reliable sequence of ```` ```bash ```` commands to go from a clean checkout to a running system. State prerequisites, required services, environment variables (pointing to `.env.example` and stating which keys are required vs optional), database migrations or data pulls, and the exact test/check commands.

### 5. Evidence, Monitoring, and Limitations (include when applicable)

- For AI/ML or production apps, summarize evaluation metrics (linking to detailed evaluation docs or notebooks), monitoring dashboards, and deployment steps.
- Be honest about missing tests, unimplemented features, or known boundaries. Use present tense only for behavior that already exists in the codebase; never present planned work as shipped.

### 6. Core Engineering Value

Close with two full-width tables:

- Radhofan's core engineering values (`AGENTS.md`, `MARKDOWN_RULES.md`, `README.md`, repo-local `.agents/skills/`, CodeGraph, and read-only git).
- External core engineering values specific to the project (always crediting `How to write a good README` plus stack references like Effective Dart, Kedro concepts, Thinking in React, etc.).

## Formatting and Verification Checklist (`MARKDOWN_RULES.md`)

- Line 1 has `<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->`.
- Every `###` subheading is numbered (`### 1.`, `### 2.`, `### 3.`, `### 4.`).
- Code snippets use ```` ```bash ```` or inline backticks only.
- Zero `>` blockquotes or GitHub alert callouts.
- Minimal, crisp, plain-English prose matching existing `README.md` voice; bullets, bold, and italic only when genuinely necessary.
- Every short table uses an `<img width="..." height="0">` header spacer right after the widest column header text with no leading space so all tables span the full 838px GitHub README width without header wrapping.
- Verify every path, command, link, env var, and claim directly against the live repository before finishing. Never trust an AI draft without checking every command and link.
