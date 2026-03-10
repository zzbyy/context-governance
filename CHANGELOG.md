# Changelog

All notable changes to this project will be documented here.
Format follows [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).
Versioning follows [Semantic Versioning](https://semver.org/).

---

## [Unreleased]

---

## [0.0.0] — 2025-03-10

### Added
- `install.sh` — single-file installer that deploys the full system
- `~/context/` directory structure with all governance files
- `~/.claude/CLAUDE.md` — global Claude Code behavioral contract
- Proactive monitoring loop: decisions, patterns, cross-pollination, context pressure, recovery phrases
- Session close protocol: evaluate → inbox staging → user approval → commit
- Inbox staging layer — all proposed write-backs require explicit approval
- Checkpoint system for session recovery
- 7 slash commands: `cg-setup`, `cg-new-project`, `cg-review`, `cg-status`, `cg-close`, `cg-checkpoint`, `cg-archive`
- `governance/skill.md` — cross-tool pipeline rules
- `governance/triggers.yaml` — externalized trigger conditions
- Project template with `context.yaml`, `brief.md`, `memory.md`, `decisions.md`, `tasks.md`, `CLAUDE.md`
- Domain memory system — empty at init, created through guided setup
- `registry.yaml` — master index of all projects and domains
- `projects/_active/` and `projects/_archived/` separation
- History log with three granularity levels (light / medium / heavy), user-prompted each session
- Cross-pollination tracker in `global/cross-pollination.md`
- CLAUDE.md symlink mechanism for per-project repo integration
