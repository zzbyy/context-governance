# Philosophy

## The problem with prompt engineering

Most people who use AI coding assistants spend significant time on *prompt engineering* — crafting the right instructions to get useful output from a stateless model. The instructions work for one session. The next session, you start over.

This is the wrong level of abstraction. The real problem isn't the prompt — it's that there's no persistent, structured, governed place for the AI to accumulate knowledge about you, your projects, and your work.

Context Governance treats this as an infrastructure problem, not a prompting problem.

---

## The paper this is built on

This system is a direct application of ideas from:

> *"Everything is Context: Agentic File System Abstraction for Context Engineering"*
> Xiwei Xu, Xuewu Gu, Robert Mao, Yechao Li, Quan Bai, Liming Zhu (2025)
> [arXiv:2512.05470](https://arxiv.org/abs/2512.05470)

The paper proposes treating AI context management the way Unix treats resources: **everything is a file**. Instead of fragmented integrations for different knowledge sources, you create a unified file system namespace where memory, tools, history, and human input are all mounted uniformly and accessed through standard operations.

The paper formalises three architectural constraints that make this necessary:

1. **Token window** — LLMs have a hard limit on what they can attend to in one session. Context must be curated, compressed, and selectively loaded.
2. **Statelessness** — models retain nothing between sessions. An external persistent store is required.
3. **Probabilistic output** — non-determinism means outputs must be evaluated and validated before becoming permanent knowledge.

And proposes a three-component pipeline to address them:

- **Context Constructor** — selects and compresses relevant context into the token window
- **Context Updater** — manages the token window during the session (incremental loading, checkpoint, refresh)
- **Context Evaluator** — validates outputs and writes verified knowledge back to the persistent store

---

## How this system implements those ideas

### The file system is `~/context/`

Not a database, not an API, not an embedding store — a directory of Markdown and YAML files. This is intentional. It means the knowledge base is:
- Human-readable — you can open any file and understand it
- Human-editable — you can correct mistakes directly
- Version-controlled — every change is tracked in git
- Tool-agnostic — any AI tool that can read files can use it

### The pipeline runs in Claude Code via CLAUDE.md

`~/.claude/CLAUDE.md` is Claude Code's global instruction file — it's read automatically at the start of every session. This is where the Constructor, Updater, and Evaluator are implemented as behavioral instructions rather than code.

The pipeline isn't a library you call. It's a contract Claude follows.

### Human-in-the-loop is structural, not optional

The paper emphasises that human judgment must be a first-class element of any AI system operating in consequential domains. In this system, that's enforced architecturally:

- Nothing is written to permanent memory without user approval
- The `inbox/` staging layer makes all proposed write-backs visible and reviewable
- `human/non-negotiables.md` is always loaded first and always wins
- The history log is immutable — past sessions can't be silently revised

### Proactive governance, not manual commands

The key design decision that separates this from a CLAUDE.md template is that Claude monitors the session continuously and *initiates* governance moments — it doesn't wait for commands. This matches how the paper describes the Context Evaluator: a continuous process that detects when outputs are worth preserving, not a step you run at the end.

---

## Key design decisions and why

**`~/context/` is a separate git repo, not inside any project.**
Context is cross-project infrastructure. It shouldn't be committed to any individual codebase. The symlink mechanism lets project repos reference it without containing it.

**Domains are empty at init, not pre-populated.**
Pre-populated domain templates assume your work. The system learns your domains through the guided setup conversation, then creates exactly what applies to you.

**`projects/_active/` and `projects/_archived/` are separate directories.**
Claude should never accidentally load context for a project you finished six months ago. Separation makes this structural rather than requiring careful filtering logic.

**The inbox is a directory of files, not a list in a file.**
Individual files can be approved, edited, or discarded independently. A list in a file would require more complex partial-edit logic and is harder to inspect.

**Medium history granularity is the default, but the user is asked every time.**
Session logs have different value depending on what happened. A 10-minute fix deserves a light log. A major architectural decision deserves a heavy one. Asking at closure lets users calibrate without changing a setting.

**`human/non-negotiables.md` has a corrections log section.**
Corrections are a form of supervised learning for the system. Logging them explicitly ("Claude did X → I want Y") builds a record that makes future corrections easier and helps identify patterns in what the system consistently gets wrong.

---

## What this system is not

It is not an autonomous agent. Claude does not take actions without prompting you. It does not commit without confirmation. It does not merge memory without approval.

It is not a replacement for good judgment. The system captures and surfaces context — it doesn't make decisions for you.

It is not permanent. Every file in `~/context/` is yours. You can edit, delete, or restructure anything at any time. The system works for you, not the other way around.
