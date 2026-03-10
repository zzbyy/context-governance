# Contributing

Thanks for your interest. This project has a different contribution model than most — understanding it will save you time.

---

## What this project is

Context Governance is a *behavioral system*, not a traditional software library. The core deliverable is a set of instruction files that shape how Claude Code behaves. There is no runtime, no build step, no test suite in the traditional sense. A "bug" here is usually "Claude didn't do what the instruction intended" — and a "feature" is usually a better way to express a governance rule.

This means contributions are mostly:
- Improvements to instruction clarity and precision in `CLAUDE.md` or `governance/skill.md`
- Better trigger conditions in `governance/triggers.yaml`
- Better templates in `governance/templates/`
- Better slash command logic in `commands/cg-*.md`
- Installer improvements in `install.sh`
- Documentation and examples

---

## Before opening a PR

1. **Open an issue first** for anything beyond a small fix. Describe the problem you're solving, not the solution you have in mind. Governance logic changes can have non-obvious ripple effects.

2. **Test your change** by actually running the modified system with Claude Code. Describe what you tested in your PR.

3. **Keep changes focused.** One problem per PR. Mixed changes are hard to evaluate.

---

## Types of contributions

### Bug reports
Use the **Bug Report** issue template. Include:
- What you expected Claude to do
- What it actually did
- The relevant instruction file and section
- Your Claude Code version

### Governance suggestions
Use the **Governance Suggestion** issue template. These are proposals to change *how* Claude behaves — new triggers, different closure flows, alternative memory classification rules, etc. Explain the use case, not just the change.

### Documentation
Always welcome. Especially:
- Clearer explanations in `docs/`
- Better examples in `examples/`
- Corrections to anything inaccurate

### Installer improvements
The `install.sh` should work on macOS and Linux. If you've found a compatibility issue or a better approach for a specific environment, PRs are welcome. Include what you tested on.

### Adapters for other AI tools
The `governance/skill.md` is designed to be tool-agnostic. If you've built an adapter for Cursor, Codex, or another tool, that belongs in `adapters/` — open an issue to discuss before building.

---

## What we won't merge

- Changes that remove user approval from write-backs — the inbox and confirmation step are non-negotiable
- Auto-commit behavior without explicit user confirmation
- Features that add complexity without clear use cases
- Changes to `examples/` that make them less realistic

---

## Style guide

**Instruction files** — write in second person, present tense, imperative mood. "You read X before Y." Not "Claude should read X."

**Templates** — use `{PLACEHOLDER}` in all-caps with underscores for values to be filled in.

**YAML** — 2-space indent, no tabs, quoted strings for values with special characters.

**Shell script** — POSIX-compatible where possible. Comment non-obvious sections. Test on both macOS and Linux.

---

## Code of conduct

Be direct, be kind, assume good intent. This is a small project — there's no formal process, just people trying to build something useful.
