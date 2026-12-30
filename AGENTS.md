# AGENTS.md — Project Instructions for AI Coding Agents

This project follows **Spec-Driven Development (SDD)**. Read these files at the start of each session before proposing any code or plan:

| File | Purpose |
| --- | --- |
| `dbv-specs-ops/project.config.md` | Project identity: name, author, license and file header template |
| `dbv-specs-ops/docs/MASTER_PROMPT.md` | Mandatory workflow, rules and boundaries |
| `dbv-specs-ops/docs/SPECIFICATIONS.md` | Current project requirements |
| `dbv-specs-ops/docs/ARCHITECTURE.md` | Stack and technical decisions |
| `dbv-specs-ops/docs/DESIGN.md` | Visual design system: color tokens, typography, components and philosophy *(if it exists)* |
| `dbv-specs-ops/memory.md` | **Context and Decisions:** Qualitative knowledge (ADRs, lessons learned, active context) |
| `dbv-specs-ops/task.md` | Current state + Context Snapshot |


## ⚠️ Core Rules (Strong Pointer)

**Read `dbv-specs-ops/docs/MASTER_PROMPT.md` and follow its workflow strictly. If you detect contradictions between the prompt and project specs, halt and report before proceeding.**
All initialization logic (Bootstrap), state checking (Specs Check), lifecycle (Workflow) and coding standards are centrally defined there to avoid cognitive redundancy.

**Phases:** if the user writes «fase build» or “build phase” (or spec, plan, test, code-simplify, ship, maintain), read `dbv-specs-ops/docs/MASTER_PROMPT.md` and then `dbv-specs-ops/docs/phases/build.md`, the file of that phase, before acting.

**Code review:** when reviewing a change or a pull request, follow `dbv-specs-ops/docs/REVIEW.md` (passes, severities and how to filter findings).

---

> 🛠️ SDD Framework created by **[David Bueno Vallejo](https://github.com/davidbuenov)** — free and open source · [dbv-specs-ops](https://github.com/davidbuenov/dbv-specs-ops)

## Starting knowledge

Before `/dbv-spec` or writing content, read `docs/conocimiento/` (project root): analysis of the Rust course, syllabus and slide coverage, and the AI method.
