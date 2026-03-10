# Context Governance System

**A personal AI operating system for Claude Code.**

Context Governance gives Claude Code a persistent memory — across sessions, projects, and domains. Instead of re-explaining your work every time you open a new session, Claude reads structured files it maintains itself, watches for moments worth saving, and prompts you to approve before anything becomes permanent.

You work. Claude governs the context. You stay in control.

---

## The problem

Claude Code is stateless. Every session starts from zero. Over time this means:

- Re-explaining your stack, preferences, and decisions repeatedly
- Losing hard-won context when a session gets too long and you restart
- Insights from one project never reaching another project that could use them
- No record of *why* decisions were made, only *what* was built

## The solution

A structured `~/context/` directory — version-controlled, GitHub-synced — that Claude reads from and writes to. Inspired by the Unix philosophy *"everything is a file"* and the paper [*Everything is Context*](https://arxiv.org/abs/2512.05470) (Xu et al., 2025).

```
You open Claude Code
  → Claude reads your identity, principles, active project memory
  → Claude works with you
  → Claude notices a decision worth keeping → prompts you
  → You say yes → staged to inbox
  → Session ends → Claude proposes what to save → you approve
  → Claude commits to ~/context/
  → Next session: Claude already knows
```

---

## Quick start

```bash
# 1. Download and run the installer
bash <(curl -fsSL https://raw.githubusercontent.com/YOUR-USERNAME/context-governance/main/install.sh)

# 2. Open Claude Code in your context home
cd ~/context && claude

# 3. Run guided setup (one time only)
/cg-setup
```

That's it. Claude walks you through the rest interactively.

> **Requires:** [Claude Code](https://claude.ai/code), macOS or Linux, Git

---

## What gets installed

**`~/context/`** — your context home directory, git-initialized:

```
~/context/
├── registry.yaml              # Index of all your projects and domains
├── global/                    # Identity, principles, cross-domain insights
├── human/                     # Your hard constraints and preferences (always wins)
├── projects/
│   ├── _active/               # One folder per active project
│   └── _archived/             # Completed or paused projects
├── domains/                   # Domain knowledge (coding, writing, design, etc.)
│   └── {domain}/memory.md     # Created during /cg-setup based on your work
├── inbox/                     # Staged write-backs awaiting your approval
├── scratchpad/                # Ephemeral session workspace
├── history/                   # Immutable session logs
└── governance/                # The system's rules and pipeline logic
```

**`~/.claude/CLAUDE.md`** — global Claude Code instructions. Every session on your machine picks this up automatically.

**`~/.claude/commands/cg-*.md`** — 7 slash commands for explicit control.

---

## How it works

### The pipeline

Claude runs a three-stage loop every session:

**1. Construct** — at session start, Claude reads the right files for your current task. Not everything — only what's relevant. It writes a manifest and confirms its understanding before starting work.

**2. Monitor** — during the session, Claude watches for:
- Decisions worth keeping
- Patterns or lessons that will save time later
- Insights that could apply to other projects (cross-pollination)
- Context pressure (long sessions, coherence degrading)

When it spots something, it prompts you inline — one question, yes or no. No commands needed.

**3. Evaluate** — when the session ends, Claude surfaces everything worth saving as a review block. You approve, edit, or discard each item. Nothing is written to permanent memory without your confirmation. Then Claude commits.

### The inbox

Proposed write-backs land in `~/context/inbox/` as staged files before they become permanent. You review them with `/cg-review` or inline during closure. This is your checkpoint — Claude never silently modifies your knowledge base.

### Recovery

If a session goes long or off-track, Claude writes a checkpoint automatically. Starting fresh costs one file-read. You never lose context when you restart.

---

## Commands

You rarely need these — Claude handles most governance automatically. These are for explicit control.

| Command | What it does |
|---|---|
| `/cg-setup` | One-time guided initiation |
| `/cg-new-project` | Scaffold a new project with guided setup |
| `/cg-review` | Review and approve pending inbox items |
| `/cg-status` | Show active projects, inbox count, session state |
| `/cg-close` | Force session closure |
| `/cg-checkpoint` | Force save state for restart |
| `/cg-archive` | Move a project to archived |

---

## Customising

The system is designed to be adapted. See [`docs/customising.md`](docs/customising.md) for:
- Adding or renaming domains
- Modifying trigger thresholds
- Changing history log formats
- Adapting for other AI tools (Cursor, Codex, etc.)

---

## Philosophy and design

This system is built on one idea from the paper it's based on: **context is infrastructure, not a prompt**.

The full design rationale is in [`docs/philosophy.md`](docs/philosophy.md).

---

## Contributing

Contributions are welcome — but this project's contribution model is different from most. See [`CONTRIBUTING.md`](CONTRIBUTING.md).

---

## License

MIT — see [`LICENSE`](LICENSE).

---

## Acknowledgements

Inspired by *"Everything is Context: Agentic File System Abstraction for Context Engineering"* by Xiwei Xu, Xuewu Gu, Robert Mao, Yechao Li, Quan Bai, and Liming Zhu (2025). [arXiv:2512.05470](https://arxiv.org/abs/2512.05470)
