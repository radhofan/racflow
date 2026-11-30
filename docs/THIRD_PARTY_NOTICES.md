<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# Third-Party Notices and Attribution

Original workflow templates, presets, scripts, and Radhofan custom skills in this repository are authored by Radhofan. Incorporated upstream skills, templates, and engineering frameworks retain their original copyrights and MIT licenses.

## Upstream Projects

| Project | Author | License | What is incorporated<img width="310" height="0"> |
|---|---|---|---|
| `mattpocock/skills` (`aihero.dev`) | Matt Pocock | MIT | all 39 engineering, productivity, in-progress, and misc skills plus the idea-to-ship main flow and phase-boundary tree |
| `obra/superpowers` | Jesse Vincent | MIT | 11 core process skills (`using-superpowers`, `brainstorming`, `writing-plans`, `executing-plans`, `systematic-debugging`, `test-driven-development`, `verification-before-completion`, `requesting-code-review`, `receiving-code-review`, `dispatching-parallel-agents`, `subagent-driven-development`) |
| `ChrisTitusTech/titstack` | Chris Titus Tech | MIT | `ai-project-manager` skill, portable `.agents/skills/` convention, `SPEC`/`ROADMAP`/`TASKS` structure, `pr-readiness` concepts, and validation script patterns |
| `vaibhav-space/my-ai-coding-workflow` | Vaibhav | MIT | lifecycle routing (`Spike`/`Bounded`/`Architectural`), three-stage fresh-context review prompts, `plan-template.html`, `GOTCHAS.md`, and optional hard gates |
| `DietrichGebert/ponytail` | Dietrich Gebert | MIT | Ponytail ladder (YAGNI-first) and minimal surgical-edit principles |
| `ayghri/i-have-adhd` | ayghri | MIT | lead-with-the-answer high-signal communication rules |
| `@colbymchenry/codegraph` | Colby McHenry | MIT | local codebase knowledge graph CLI and MCP tool (`codegraph_explore`), initialized automatically during project setup |
| `cloudflare/security-audit-skill` | Cloudflare, Inc. | MIT | `security-audit` skill covering trust-boundary security guidance, attack classes, hunting, and reporting |
| `nextlevelbuilder/ui-ux-pro-max-skill` | Next Level Builder | MIT | `ui-ux-pro-max` skill providing searchable UI/UX design intelligence and stack references |
| `pbakaus/impeccable` | Paul Bakaus | Apache-2.0 | `impeccable` skill for frontend craft, visual polish, accessibility, and UI critique |
| `semgrep/semgrep` and `github/codeql` | Semgrep, Inc. / GitHub, Inc. | LGPL-2.1 / MIT | local SAST and dataflow vulnerability scanners invoked by `security-sast-fix` (installed separately by user) |
| How to Write a Good README | Alexey Grigorev (`aishippingblog.com`) | Reference | four-question README structure synthesized into `docs/README_GUIDE.md` |

## MIT License Notice

Permission is hereby granted, free of charge, to any person obtaining a copy of the incorporated upstream software and associated documentation files, to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, subject to preserving the copyright and permission notices of the respective authors above.
