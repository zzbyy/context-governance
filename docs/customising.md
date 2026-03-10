# Customising

The system is designed to be adapted. Everything is a file — change any file and the change takes effect in the next session.

---

## Adding or renaming domains

During `/cg-setup`, Claude asks what domains you work in and creates them. To add one later:

```bash
mkdir -p ~/context/domains/your-domain
```

Then ask Claude to seed it: *"Add a new domain called 'product' and help me fill in its memory file."*

To rename a domain, rename the directory and update `registry.yaml`.

---

## Changing trigger thresholds

Open `~/context/governance/triggers.yaml` and edit directly.

For example, to change the context pressure threshold from 40 to 60 messages:

```yaml
monitor:
  triggers:
    - signal: session_length_40_messages   # rename this key
      threshold: 60_messages               # add a threshold field
```

Then update the corresponding instruction in `~/.claude/CLAUDE.md` to match.

---

## Changing history log format

Open `~/context/history/FORMAT.md` and edit the templates. The format is free-form — Claude reads this file to understand what a history log should look like.

If you always want heavy logs without being asked, update the session close section of `~/.claude/CLAUDE.md`:

Find: *"ask: Summary only, summary + decisions + outcomes, or more detail? Default is middle."*
Replace with: *"Always use heavy format."*

---

## Changing the session manifest

Edit `~/context/governance/templates/manifest.md`. Claude uses this as the format for `scratchpad/manifest.md`.

---

## Adjusting what counts as a "decision worth keeping"

In `~/.claude/CLAUDE.md`, find the **Decision detected** monitoring section. The current threshold is:

> *"A meaningful choice was made — architectural, strategic, or directional. Not every small choice, only ones the user would want to reconstruct later."*

Make it more or less sensitive by rewriting this description. More specific language produces more consistent behavior.

---

## Disabling specific monitoring signals

If you find a particular signal too noisy (e.g. Claude flags patterns too often), comment it out in `governance/triggers.yaml` and remove or modify the corresponding section in `~/.claude/CLAUDE.md`.

---

## Adapting for other AI tools

`~/context/governance/skill.md` describes the pipeline in tool-agnostic terms. To adapt for another tool:

1. Create an adapter file that reads `skill.md` and translates it to that tool's instruction format
2. Point the adapter at `~/context/` as the data directory
3. Implement the same inbox staging and approval mechanism

The governance rules and data format stay the same — only the instruction delivery mechanism changes.

Cursor: use `.cursorrules` or `cursor_instructions.md`
Codex: use `codex.md`
Windsurf: use `.windsurfrules`

Contributions of working adapters are welcome — see `CONTRIBUTING.md`.

---

## Using multiple machines

The installer runs identically on each machine. Install it on each Mac or Linux machine you use.

Your `~/context/` repo syncs via GitHub — each machine pushes and pulls. The `~/.claude/` files (CLAUDE.md and commands) are installed fresh on each machine from the repo.

For machines you use occasionally, run the installer and then:

```bash
cd ~/context
git remote add origin https://github.com/YOUR-USERNAME/my-context.git
git pull origin main
```

---

## Resetting or starting over

To reset the context home without removing governance:

```bash
# Archive all active projects
# Clear scratchpad
rm ~/context/scratchpad/*

# Clear inbox
rm ~/context/inbox/*

# Start fresh project setup
# /cg-new-project in Claude Code
```

To fully uninstall:

```bash
rm -rf ~/context
rm ~/.claude/CLAUDE.md
rm ~/.claude/commands/cg-*.md
```

Your original `~/.claude/CLAUDE.md` is backed up as `CLAUDE.md.bak` if one existed before installation.
