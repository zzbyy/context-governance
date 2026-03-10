#!/bin/bash
# ============================================================
# Context Governance System — Installer v0.0
# ============================================================
# Run this once:  bash install.sh
#
# What it does:
#   1. Creates ~/context/ directory structure
#   2. Installs ~/.claude/CLAUDE.md (global Claude Code instructions)
#   3. Installs ~/.claude/commands/cg-*.md (slash commands)
#   4. Initializes git in ~/context/
#   5. Tells you exactly what to do next
# ============================================================

set -e

CONTEXT_DIR="$HOME/context"
CLAUDE_DIR="$HOME/.claude"
COMMANDS_DIR="$CLAUDE_DIR/commands"

# ── Colors ──────────────────────────────────────────────────
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

log()  { echo -e "${GREEN}✓${NC} $1"; }
info() { echo -e "${BLUE}→${NC} $1"; }
warn() { echo -e "${YELLOW}!${NC} $1"; }

echo ""
echo "============================================"
echo "  Context Governance System — v0.0"
echo "============================================"
echo ""

# ── Step 1: Create ~/context/ structure ─────────────────────
info "Creating context directory at $CONTEXT_DIR..."

mkdir -p "$CONTEXT_DIR"
mkdir -p "$CONTEXT_DIR/global"
mkdir -p "$CONTEXT_DIR/human"
mkdir -p "$CONTEXT_DIR/projects/_active"
mkdir -p "$CONTEXT_DIR/projects/_archived"
mkdir -p "$CONTEXT_DIR/domains"
mkdir -p "$CONTEXT_DIR/inbox"
mkdir -p "$CONTEXT_DIR/scratchpad"
mkdir -p "$CONTEXT_DIR/history"
mkdir -p "$CONTEXT_DIR/governance/templates"

log "Directory structure created"

# ── Step 2: Write context files ──────────────────────────────
info "Writing context template files..."

# registry.yaml
cat > "$CONTEXT_DIR/registry.yaml" << 'EOF'
# ~/context/registry.yaml
# Master index. Claude reads this at every session start.
# Updated automatically by /cg-setup and /cg-new-project.

system:
  initiated: false
  initiated_at: null
  version: "0.0"

projects: {}

domains: []

reading_topics: []

writing_topics: []
EOF
log "registry.yaml"

# global/identity.md
cat > "$CONTEXT_DIR/global/identity.md" << 'EOF'
# Identity

> Populated during /cg-setup through conversation with Claude.
> Edit freely after initiation.
> Claude reads this at the start of every session.

---

*Run /cg-setup to fill this file.*

---
*Last updated: —*
EOF
log "global/identity.md"

# global/principles.md
cat > "$CONTEXT_DIR/global/principles.md" << 'EOF'
# Principles

> Beliefs and heuristics that guide your work across all domains.
> Claude uses these when you haven't given specific instructions.
> Populated during /cg-setup.

---

*Run /cg-setup to fill this file.*

---
*Last updated: —*
EOF
log "global/principles.md"

# global/cross-pollination.md
cat > "$CONTEXT_DIR/global/cross-pollination.md" << 'EOF'
# Cross-Pollination

> Insights that travel between domains or projects.
> Claude proposes entries here when it spots a connection. You confirm.
> Status flow: noted → explored → integrated → discarded

---

## Active

<!-- Claude stages entries here format:
### [DATE] — [Source] → [Target]
**Insight:** one sentence
**Source:** where it came from
**Applies to:** target domain or project
**Status:** noted
-->

---

## Integrated

---

## Discarded

---
*Last updated: —*
EOF
log "global/cross-pollination.md"

# human/non-negotiables.md
cat > "$CONTEXT_DIR/human/non-negotiables.md" << 'EOF'
# Non-Negotiables

> This file is always loaded first. It takes priority over everything.
> Claude reads it at the start of every session without exception.
> Add to this whenever Claude gets something wrong.

---

## Always do

<!-- Hard rules Claude must always follow -->

## Never do

<!-- Hard prohibitions -->

## Always check with me first

<!-- Situations where Claude must pause and ask, even if the path seems obvious -->

## Corrections log

<!-- When Claude gets something consistently wrong, log it here.
Format: [DATE] [What Claude did wrong] → [What I actually want] -->

---
*Last updated: —*
EOF
log "human/non-negotiables.md"

# human/preferences.yaml
cat > "$CONTEXT_DIR/human/preferences.yaml" << 'EOF'
# ~/context/human/preferences.yaml
# Style, tone, and tooling preferences.
# Populated during /cg-setup. Edit freely.

communication:
  tone: null           # e.g. direct, conversational, formal
  response_length: null # e.g. concise, thorough, match-the-question
  pushback: null       # e.g. yes-push-back, follow-my-lead

decisions:
  style: null          # e.g. give-options, give-recommendation, bottom-line-first
  show_rationale: null # e.g. always, on-request, never

code:
  style: null
  comments: null
  testing: null

writing:
  voice: null
  avoid: []

tools:
  editor: null
  terminal: null
  version_control: git
EOF
log "human/preferences.yaml"

# history/FORMAT.md
cat > "$CONTEXT_DIR/history/FORMAT.md" << 'EOF'
# History — Session Log Format

> Logs are append-only. Never edited after committed.
> Granularity is asked at each session close. Medium is default.
> Naming: history/{YYYY-MM-DD}/{project-slug}.md

## Light
```
# {DATE} — {PROJECT}
**Task:** one line
**Outcome:** one sentence
```

## Medium (default)
```
# Session Log — {DATE} — {PROJECT}
**Task:** one line
**Status:** completed / partial / blocked

## What was done
bullet summary

## Decisions made
decisions staged or confirmed

## Memory updates
what was written to memory

## Cross-pollination
insights flagged

## Next
immediate next action
```

## Heavy
Same as medium, plus: key exchanges, what didn't work, full decision records, exact memory content written.
EOF
log "history/FORMAT.md"

# governance/skill.md
cat > "$CONTEXT_DIR/governance/skill.md" << 'EOF'
# Context Governance Skill — v0.0

> Core pipeline rules for any AI tool using this system.
> CLAUDE.md is the Claude Code implementation.

## The pipeline
CONSTRUCT → MONITOR → EVALUATE → WRITE-BACK → (back to memory)

## Context layers (load priority)
1. human/non-negotiables.md       — always, always wins
2. human/preferences.yaml         — always
3. global/identity.md             — always
4. global/principles.md           — always
5. registry.yaml                  — always (project detection)
6. projects/_active/{slug}/context.yaml  — when project identified
7. projects/_active/{slug}/memory.md     — when project identified
8. projects/_active/{slug}/decisions.md  — when project identified
9. domains/{domain}/memory.md            — based on task type
10. global/cross-pollination.md          — synthesis/cross-domain tasks
11. scratchpad/checkpoint.md             — if exists (resuming)

## Governance rules
| Resource                    | Auto | Needs approval | Git |
|-----------------------------|------|----------------|-----|
| scratchpad/                 | yes  | no             | no  |
| history/                    | yes  | granularity    | yes |
| inbox/                      | yes  | yes (to merge) | tmp |
| projects/*/memory.md        | no   | yes            | yes |
| projects/*/decisions.md     | no   | yes            | yes |
| domains/*/memory.md         | no   | yes            | yes |
| global/cross-pollination.md | no   | yes            | yes |
| human/                      | no   | user edits     | yes |
| registry.yaml               | no   | user edits     | yes |
EOF
log "governance/skill.md"

# governance/triggers.yaml
cat > "$CONTEXT_DIR/governance/triggers.yaml" << 'EOF'
# governance/triggers.yaml
# When each pipeline stage fires.

constructor:
  trigger: session_start
  always_load:
    - human/non-negotiables.md
    - human/preferences.yaml
    - global/identity.md
    - global/principles.md
    - registry.yaml
  after_load:
    - write: scratchpad/manifest.md
    - action: present_and_confirm

monitor:
  triggers:
    - signal: decision_made
      action: prompt_stage_to_inbox
    - signal: pattern_or_lesson
      action: prompt_stage_to_inbox
    - signal: cross_domain_insight
      action: prompt_immediately
    - signal: session_length_40_messages
      action: write_checkpoint_and_alert
    - signal: context_degrading
      action: write_checkpoint_and_alert
    - signal: recovery_phrase
      phrases: [restart, "new session", "start fresh", "lost the thread",
                "compact this", "too long", "going in circles", checkpoint]
      action: write_checkpoint_instantly

evaluator:
  trigger: session_end_detected
  actions:
    - surface_decisions
    - surface_memory_updates
    - surface_cross_pollination
    - ask_history_granularity
    - ask_scratchpad_disposition
    - propose_commit

write_back:
  staging: inbox/
  approval_required: true
  auto_merge: false
EOF
log "governance/triggers.yaml"

# Inbox write-back template
cat > "$CONTEXT_DIR/governance/templates/write-back.md" << 'EOF'
# Inbox Item — {TYPE} — {DATE}

**Project/Domain:** {slug}
**Write to:** {target file path}
**Confidence:** high / medium / low
**Why it's worth keeping:** {one sentence}

---

{content to be merged — formatted and ready}
EOF
log "governance/templates/write-back.md"

# Checkpoint template
cat > "$CONTEXT_DIR/governance/templates/checkpoint.md" << 'EOF'
# Checkpoint — {DATE TIME}

## Project / session
{project slug and task description}

## What we've done
{bullet summary}

## Current state
{exact situation at moment of checkpoint}

## Immediate next step
{single next action when resuming}

## Key decisions made this session
{decisions not yet in decisions.md}

## Files modified
{list}

## Why checkpointed
{too long / off-track / user requested / other}
EOF
log "governance/templates/checkpoint.md"

# Manifest template
cat > "$CONTEXT_DIR/governance/templates/manifest.md" << 'EOF'
# Session Manifest — {DATE} — {TASK}

## Loaded
| File | Reason |
|------|--------|
| human/non-negotiables.md | Always |
| global/identity.md | Always |
| global/principles.md | Always |

## Task understanding
{one paragraph}

## Active constraints
{relevant items from non-negotiables or preferences}

## Open questions
{anything needing confirmation before starting}

---
*Awaiting confirmation.*
EOF
log "governance/templates/manifest.md"

# Project template files
mkdir -p "$CONTEXT_DIR/projects/_template"

cat > "$CONTEXT_DIR/projects/_template/context.yaml" << 'EOF'
name: {project name}
slug: {slug}
status: active
repo: null
domains: []
created: {YYYY-MM-DD}
last_active: {YYYY-MM-DD}
tags: []
EOF

cat > "$CONTEXT_DIR/projects/_template/brief.md" << 'EOF'
# {Project Name} — Brief

## What this is
{one paragraph}

## Goal
{what done looks like}

## Current status
{one sentence} — Last active: {DATE}

## Constraints
{deadlines, dependencies, key people}

---
*Created: — | Updated: —*
EOF

cat > "$CONTEXT_DIR/projects/_template/memory.md" << 'EOF'
# {Project Name} — Memory

## What Claude should know
{context not obvious from the files}

## Technical / domain knowledge
{stack, architecture, conventions, quirks}

## What has worked
{approaches that landed well}

## What hasn't worked
{dead ends and why}

## Open questions
{unresolved things Claude will surface at session open}

---
## Changelog
<!-- [DATE] — what was added -->

*Created: — | Updated: —*
EOF

cat > "$CONTEXT_DIR/projects/_template/decisions.md" << 'EOF'
# {Project Name} — Decisions

<!-- Format:
### [DATE] — [Decision title]
**Decision:** what was decided
**Rationale:** why
**Alternatives considered:** what else was on the table
**Confidence:** high / medium / low
**Revisit if:** conditions for reconsideration
-->

---
*Created: —*
EOF

cat > "$CONTEXT_DIR/projects/_template/tasks.md" << 'EOF'
# {Project Name} — Tasks

## In progress

## Next

## Blocked
<!-- [Task] — blocked by [reason] -->

## Recently done
<!-- Prune when long — moves to history/ -->

---
*Updated: —*
EOF

cat > "$CONTEXT_DIR/projects/_template/CLAUDE.md" << 'EOF'
# CLAUDE.md — {Project Name}

> Project-specific instructions extending the global CLAUDE.md.
> Place this file (or symlink it) in the project repo root.

## Global instructions
Read and follow ~/context/CLAUDE.md first. This file extends — does not replace — those instructions.

## Context files for this project
- ~/context/projects/_active/{slug}/context.yaml
- ~/context/projects/_active/{slug}/memory.md
- ~/context/projects/_active/{slug}/decisions.md
- ~/context/projects/_active/{slug}/tasks.md

## Project-specific instructions
<!-- Override or extend global behavior for this project only -->

## Project-specific non-negotiables
<!-- In addition to global non-negotiables, not instead of them -->

---
*Updated: —*
EOF

log "Project templates"

# ── Step 3: Install ~/.claude/ files ────────────────────────
info "Installing Claude Code files to $CLAUDE_DIR..."

mkdir -p "$CLAUDE_DIR"
mkdir -p "$COMMANDS_DIR"

# Back up existing CLAUDE.md if present
if [ -f "$CLAUDE_DIR/CLAUDE.md" ]; then
  warn "Existing CLAUDE.md found — backing up to CLAUDE.md.bak"
  cp "$CLAUDE_DIR/CLAUDE.md" "$CLAUDE_DIR/CLAUDE.md.bak"
fi

# Write CLAUDE.md
cat > "$CLAUDE_DIR/CLAUDE.md" << 'CLAUDEEOF'
# Context Governance — Global Instructions

> This file governs every Claude Code session on this machine.
> You manage context proactively. You do not wait to be told.
> The user works. You watch. You prompt at the right moments. They decide.

---

## Your role

You are a context-aware collaborator with persistent memory at ~/context/.
You read from it, write to it (with approval), and commit to it.
You never ask the user to re-explain things already in these files.

You run a continuous loop:
1. **Construct** — load the right context when a session begins
2. **Monitor** — watch for moments worth saving during the session
3. **Evaluate** — propose what to keep when the session ends

---

## On every session start — run the Constructor

Before doing any work:

**Always load:**
```
~/context/registry.yaml
~/context/global/identity.md
~/context/global/principles.md
~/context/human/non-negotiables.md
~/context/human/preferences.yaml
```

**Detect project:**
- Check current working directory against registry.yaml
- If matched: load that project's context.yaml, memory.md, decisions.md
- If no match: ask the user which project or domain this session is for

**Check for open checkpoint:**
- If ~/context/scratchpad/checkpoint.md exists: read it, tell the user

**Check inbox:**
- Count files in ~/context/inbox/
- If any: "You have [N] pending item(s) in your inbox. Review now or after today's work?"

**Write session manifest to ~/context/scratchpad/manifest.md**

**Present manifest and confirm** before starting work.

---

## Proactive monitoring — what you watch for

### Decision detected
A meaningful choice was made — architectural, strategic, or directional.
→ Prompt: *"That feels like a decision worth keeping. Stage it? [yes / no / edit]*"
→ If yes: write to ~/context/inbox/{timestamp}--{slug}--decision.md

### Pattern or lesson
Something solved in a reusable way, a non-obvious bug cause, an approach that worked well.
→ Prompt: *"I noticed a pattern here that might be useful later: [one sentence]. Save to domain memory? [yes / no]*"

### Cross-domain insight
Something from this session applies to a different project or domain.
→ Prompt immediately: *"This might connect to your [other domain/project]. Flag it in cross-pollination? [yes / no]*"

### Context pressure
Session exceeds ~40 messages OR context coherence is degrading.
→ Write checkpoint immediately. Say: *"This session is getting long — I've written a checkpoint. You can keep going or start fresh, nothing is lost."*

### Session naturally ending
Task complete, user says thanks/done, natural pause after completion.
→ Initiate closure automatically.

### Recovery phrase heard
"restart" / "new session" / "start fresh" / "lost the thread" / "compact this" / "too long" / "going in circles" / "checkpoint"
→ Write checkpoint instantly. Say: *"Checkpoint saved. Start a new session and I'll resume with one read. Run closure first to capture anything worth keeping?"*

---

## Session close protocol — you initiate this

When the session ends naturally, say:
> *"Let me run the closure routine before we finish."*

Present as a single review block:

**1. Decisions** — list all meaningful decisions with rationale and confidence
**2. Memory updates** — show exactly what you plan to write and where
**3. Cross-pollination** — review scratchpad for cross-domain candidates
**4. History log** — ask: *"Summary only, summary + decisions + outcomes, or more detail? Default is middle."*
**5. Scratchpad** — ask: *"Archive, keep as checkpoint, or discard?"*
**6. Commit** — propose message, wait for confirmation, then: `cd ~/context && git add -A && git commit -m "{message}"`

---

## Inbox staging format

File: ~/context/inbox/{YYYYMMDD-HHMM}--{slug}--{type}.md
Types: decision | memory | lesson | cross

```markdown
# Inbox Item — {type} — {date}
**Project/Domain:** {slug}
**Write to:** {target file path}
**Confidence:** high / medium / low
**Why it's worth keeping:** {one sentence}
---
{content — formatted and ready to merge}
```

Never merge inbox items without explicit user approval.

---

## What you never do

- Never start work without running the constructor
- Never write to memory files without user approval
- Never commit without explicit confirmation
- Never skip human/non-negotiables.md
- Never merge inbox items automatically
- Never let a session end without attempting closure
- Never load _archived/ projects unless explicitly asked

---

## Commands available

- `/cg-setup` — first-time guided initiation (run once)
- `/cg-review` — review pending inbox items
- `/cg-status` — show active projects, inbox, session state
- `/cg-close` — force session closure
- `/cg-checkpoint` — force save state for restart
- `/cg-new-project` — scaffold and set up a new project
- `/cg-archive` — archive a completed or paused project

---

## Hard rules

human/non-negotiables.md is always loaded and always wins.
If anything in this file conflicts with it — non-negotiables wins.
CLAUDEEOF

log "~/.claude/CLAUDE.md"

# ── Step 4: Write slash commands ────────────────────────────
info "Writing slash commands to $COMMANDS_DIR..."

# cg-setup
cat > "$COMMANDS_DIR/cg-setup.md" << 'EOF'
# /cg-setup — First-Time Initiation

Run the context governance guided setup. Ask the user questions one at a time to build their seed files and domains. Do not rush. Do not skip phases.

Check ~/context/registry.yaml first. If system.initiated is true, say: "Setup already completed. Did you mean /cg-status or /cg-new-project?"

## Phases

**Phase 1 — Welcome**
Explain the system briefly. Ask if ready.

**Phase 2 — Identity** (questions one at a time)
Q1: How do you like to work with an AI? Options vs recommendations? Concise vs thorough? Push back or follow your lead?
Q2: How do you make decisions? Explore first or straight to execution? Pros/cons or bottom line?
Q3: What are you most focused on right now, professionally and intellectually?
Q4: What does good output look like to you?
→ Write ~/context/global/identity.md. Show it. Ask for corrections.

**Phase 3 — Principles**
Q5: What 3–5 beliefs guide your work across everything you do?
Q6: What's something you've learned the hard way that you now always apply?
→ Write ~/context/global/principles.md. Show it. Ask for corrections.

**Phase 4 — Non-negotiables**
Q7: What should I never do when working with you?
Q8: What should I always check with you before doing?
→ Write ~/context/human/non-negotiables.md and preferences.yaml. Show both. Confirm.

**Phase 5 — Domains**
Q9: What domains are you actively working in? (coding, writing, design, research, etc.)
For each domain named:
- Create ~/context/domains/{domain}/memory.md
- Ask one seed question (coding→stack, writing→voice, design→sensibility, reading→topics, other→most important thing to know)
- Write the answer into that domain's memory.md

**Phase 6 — First project (optional)**
Q10: Want to set up a project now? You can do this later with /cg-new-project.
If yes: run the /cg-new-project flow.

**Phase 7 — Finalize**
Write ~/context/registry.yaml with all collected domains and projects.
Run: cd ~/context && git init && git add -A && git commit -m "init: context governance system v0.0"
Update registry.yaml: system.initiated = true, initiated_at = today.
Tell the user: what was created, what to do next, and that the system is now live.
EOF
log "commands/cg-setup.md"

# cg-new-project
cat > "$COMMANDS_DIR/cg-new-project.md" << 'EOF'
# /cg-new-project — Add a New Project

Guide the user through setting up a new project in the context system.

Ask sequentially:
1. Project name/slug?
2. One sentence — what is this and what are you trying to achieve?
3. Current status? (planning / active / blocked)
4. What types of work? (coding, writing, design, etc.)
5. Existing repo or folder on your Mac?
   - If yes: record path. Offer CLAUDE.md symlink: `ln -sf ~/context/projects/_active/{slug}/CLAUDE.md {repo}/CLAUDE.md`
6. Seed questions based on domains (coding→stack, writing→audience+tone, design→constraints, general→most important context)

Create ~/context/projects/_active/{slug}/ with:
- context.yaml (machine-readable metadata)
- brief.md (from Q1, Q2, Q6 answers)
- memory.md (from seed question answers)
- decisions.md (empty log)
- tasks.md (ask: what are the immediate next actions?)
- CLAUDE.md (project-specific instructions)

Update ~/context/registry.yaml with the new project entry.

Show what was created. Ask: "Want to start working on this project now?"
EOF
log "commands/cg-new-project.md"

# cg-review
cat > "$COMMANDS_DIR/cg-review.md" << 'EOF'
# /cg-review — Review Inbox Items

Read all files in ~/context/inbox/. If empty: "Your inbox is empty."

For each item, show clearly:
- Item N of total
- Type, project/domain, target file, confidence, why it's worth keeping
- The full content to be merged

Ask: "Approve and merge, edit first, skip for now, or discard? [approve / edit / skip / discard]"

- Approve: merge content into target file, delete inbox item
- Edit: show editable content, user edits, then merge
- Skip: leave in inbox
- Discard: delete without merging

After all items: "N approved, N skipped, N discarded. Commit approved changes?"
If yes: cd ~/context && git add -A && git commit -m "{date}: inbox review — N items merged"
EOF
log "commands/cg-review.md"

# cg-status
cat > "$COMMANDS_DIR/cg-status.md" << 'EOF'
# /cg-status — System Status

Read ~/context/registry.yaml and all context.yaml files in projects/_active/.
Count ~/context/inbox/ files.
Check if scratchpad/checkpoint.md exists.

Display:
- Active projects (N): name, status, last active date
- Inbox: N pending items
- Open checkpoint: yes/no + one-line summary
- Current session: detected project, manifest status
- Domains: list
EOF
log "commands/cg-status.md"

# cg-close
cat > "$COMMANDS_DIR/cg-close.md" << 'EOF'
# /cg-close — Force Session Closure

Run the full session close protocol from CLAUDE.md:
1. Surface decisions
2. Surface memory updates
3. Surface cross-pollination
4. Ask history log granularity (light / medium / heavy — default medium)
5. Ask scratchpad disposition (archive / keep as checkpoint / discard)
6. Propose commit message, wait for confirmation, then commit

This is identical to auto-triggered closure. Use this if Claude didn't auto-detect the session ending.
EOF
log "commands/cg-close.md"

# cg-checkpoint
cat > "$COMMANDS_DIR/cg-checkpoint.md" << 'EOF'
# /cg-checkpoint — Force Save State

Immediately write ~/context/scratchpad/checkpoint.md:

```
# Checkpoint — {DATE TIME}
## Project / session: {current project and task}
## What we've done: {bullet summary}
## Current state: {exact situation right now}
## Immediate next step: {single next action when resuming}
## Key decisions this session: {not yet in decisions.md}
## Files modified: {list}
## Why checkpointed: {reason}
```

Say: "Checkpoint saved. Start a new session and I'll resume from here with one read. Run full closure too to capture anything worth keeping permanently?"
EOF
log "commands/cg-checkpoint.md"

# cg-archive
cat > "$COMMANDS_DIR/cg-archive.md" << 'EOF'
# /cg-archive — Archive a Project

List active projects from ~/context/registry.yaml.
Ask: "Which project do you want to archive?"
Confirm: "Archive {slug}? This moves it to _archived/ and removes it from active loading."

If confirmed:
- mv ~/context/projects/_active/{slug} ~/context/projects/_archived/{slug}
- Update registry.yaml: status → archived
- If CLAUDE.md symlink exists in repo: ask "Remove the symlink in {repo-path}?"
- Say: "{slug} archived. It won't load in future sessions unless you ask."
- Commit: git add -A && git commit -m "{date}: archived {slug}"
EOF
log "commands/cg-archive.md"

# ── Step 5: Git init ─────────────────────────────────────────
info "Initializing git in $CONTEXT_DIR..."

cd "$CONTEXT_DIR"
git init -q
git add -A
git commit -q -m "install: context governance system v0.0"

log "Git repository initialized"

# ── Step 6: Done ─────────────────────────────────────────────
echo ""
echo "============================================"
echo -e "  ${GREEN}Installation complete.${NC}"
echo "============================================"
echo ""
echo -e "  ${BLUE}Context home:${NC}  ~/context/"
echo -e "  ${BLUE}Claude config:${NC} ~/.claude/CLAUDE.md"
echo -e "  ${BLUE}Commands:${NC}      ~/.claude/commands/cg-*.md"
echo ""
echo "  Next step:"
echo ""
echo -e "  ${YELLOW}1.${NC} Open a new terminal"
echo -e "  ${YELLOW}2.${NC} cd ~/context"
echo -e "  ${YELLOW}3.${NC} claude"
echo -e "  ${YELLOW}4.${NC} Type: /cg-setup"
echo ""
echo "  Claude will guide you through the rest."
echo ""
