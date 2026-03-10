# How It Works

## The three-beat session loop

Every Claude Code session runs the same loop automatically.

### Beat 1 — Construct (session open)

When you open Claude Code, before any work begins, Claude:

1. Reads `~/context/registry.yaml` to understand your projects
2. Detects the current project from your working directory
3. Loads the right memory files for the task
4. Checks for an open checkpoint from a previous session
5. Checks if there are pending items in the inbox
6. Writes a session manifest confirming what it loaded and what it understood
7. Presents the manifest and waits for your confirmation

You see: a brief summary of Claude's understanding of the task. You correct anything wrong, then work begins.

### Beat 2 — Monitor (during session)

Claude watches continuously for five things:

**Decisions** — A meaningful choice was made. Claude asks: *"That feels like a decision worth keeping — stage it?"* You say yes or no. Takes two seconds.

**Patterns and lessons** — Something was solved in a reusable way. Claude asks: *"I noticed a pattern here — save it to domain memory?"*

**Cross-domain insights** — Something from this session could apply to a different project. Claude flags it immediately.

**Context pressure** — The session is getting long or Claude is losing coherence with earlier context. Claude writes a checkpoint automatically and tells you. You can keep going or start fresh — either way, nothing is lost.

**Recovery phrases** — If you say "restart", "start fresh", "you've lost the thread", etc., Claude writes a checkpoint instantly without asking.

### Beat 3 — Evaluate (session close)

When the task is done, Claude initiates closure without being asked:

1. Lists every meaningful decision made this session
2. Shows every proposed memory update with exact content
3. Surfaces any cross-pollination candidates
4. Asks how much detail you want in the history log
5. Asks what to do with the scratchpad
6. Proposes a git commit message

You see it all as a single review block. You approve, edit, or reject each item. Then Claude commits.

---

## The inbox

`~/context/inbox/` is the staging layer between Claude's proposals and your permanent memory.

Every time Claude suggests saving something, it writes a file to inbox:

```
inbox/20250310-1423--tessera--decision.md
inbox/20250310-1445--coding--lesson.md
```

Each file contains the proposed content, where it would be written, why it's worth keeping, and a confidence level.

Nothing in inbox becomes permanent until you approve it — either inline during closure, or later via `/cg-review`.

---

## Memory hierarchy

Context is loaded in layers, with later layers taking priority:

```
human/non-negotiables.md       ← always loaded, always wins
human/preferences.yaml         ← always loaded
global/identity.md             ← always loaded
global/principles.md           ← always loaded
registry.yaml                  ← always loaded
projects/_active/{slug}/...    ← loaded when project is identified
domains/{domain}/memory.md     ← loaded based on task type
global/cross-pollination.md    ← loaded for synthesis tasks
scratchpad/checkpoint.md       ← loaded if exists (resuming)
```

Claude loads incrementally — only what the task needs. It can load more mid-session if needed, and tells you when it does.

---

## Project integration

For coding projects, you can symlink the context system directly into the repo:

```bash
ln -sf ~/context/projects/_active/{slug}/CLAUDE.md ./CLAUDE.md
```

When you open Claude Code from that repo's directory, it automatically loads that project's context. No command needed.

The project CLAUDE.md extends the global one — it adds project-specific instructions without replacing the global governance rules.

---

## The recovery path

Your context system handles session restarts natively.

When a session gets too long or goes off-track:

1. Claude writes `~/context/scratchpad/checkpoint.md` with a full summary of current state
2. You start a new session
3. Claude reads the checkpoint at session open
4. Work resumes from exactly where you left off

The checkpoint costs one file-read. The restart overhead is near zero.

---

## Git and GitHub sync

`~/context/` is a git repository. Claude commits at the end of each session after your approval.

To sync to GitHub:

```bash
cd ~/context
git remote add origin https://github.com/YOUR-USERNAME/my-context.git
git push -u origin main
```

Your context is now backed up, versioned, and accessible from any machine.

> **Keep your context repo private.** It contains your identity, preferences, project details, and decision history.
