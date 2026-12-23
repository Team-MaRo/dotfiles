---
name: free-storage
description: Find out what takes up storage on this Mac and hand over the commands to free it, check whether a project folder can be deleted without losing anything, and report the SSD's wear (TBW, how long it lasts). Use it whenever the user asks where the storage went, wants to free up or clean up disk space, sends a screenshot of the storage settings, asks which projects, Docker volumes, caches or Claude chats can go, wants to delete a project folder, or asks about SSD wear or lifetime.
---

# Free storage

You measure and explain; the user deletes. Hand every deleting command over as `! <command>`, one
group at a time, and wait for the result before the next. Never run one yourself, not even for a
cache.

## What always stays

Never propose removing these, only list them when the user asks where the storage is:

- apps, and LM Studio's models (`~/.lmstudio`)
- iOS simulators, the Android SDK and NDK: needed for app development
- `~/Projects/server-config`: data of the old server, until its migrations are done

## 1. Measure

```sh
bash ~/.claude/skills/free-storage/scripts/storage.sh
```

It takes about 40 seconds and only reads. Sizes are decimal, like macOS shows them; `df -h` shows
the same space as a smaller number. Lead with what is free now and what can be gained, as a table,
largest first.

What macOS calls "Dokumente" (Documents) in its storage settings is everything it cannot place,
mostly models, projects and Docker's disk image, not the Documents folder.

## 2. Safe

Everything under "Safe" is downloaded or built again when needed; its command is next to it. Hand
over only what is worth it (above about 0.5 GB). For Docker, usually the largest part:

```sh
docker builder prune -a -f && docker image prune -a -f && docker volume prune -f
```

- `docker image prune -a` also removes the images of projects that are not running; they are built
  or pulled again. An image that was only built locally and cannot be rebuilt has to be named first.
- `docker volume prune` only takes unnamed volumes, never databases.
- OrbStack returns the space to macOS bit by bit, so compare the free space again later.
- `uv cache prune` waits while a program started through `uvx` runs (Serena); leave it out if it
  hangs.
- The JetBrains backup goes through Toolbox's own button, after the new IDE versions have started
  once. Toolbox then knows the old ones are gone.

## 3. Ask first

- **Docker volumes without a project folder**: name them and let the user choose. Databases
  (`dbdata`, `mongodb`, `keycloak`, `matomo-conf`) go only when the user says so. Point out one that
  might hold data entered by hand, which no server has.
- **VS Code's `Backups`** are unsaved files. Say so before proposing anything.
- **Caches of JetBrains and Android Studio**: only folders of versions that are no longer installed.
- **Projects**: section 4, one by one.

## 4. Deleting a project

```sh
bash ~/.claude/skills/free-storage/scripts/project.sh <folder>
```

Read the whole output, then judge each point; "changes: 0" alone is no clearance. Several projects
can be checked at the same time.

- **Commits not on a server** and changes: show them, the user decides.
- **Discarded work** is mostly early versions. For the user's own commits, compare the content with
  the main branch and name what never arrived there.
- **Ignored files**: look into every one that is not obviously generated. Scripts in `tools/`,
  notes, plans, API descriptions and screenshots have been overlooked here before.
- **Settings and keys**: compare `.env.local`, `docker-compose.yml` and secrets files with their
  templates by name. A key that exists nowhere else has to be saved, in 1Password or where the
  user says. Compare values by hash and never print one, also not a value inside JSON.
- **Dumps** of production databases contain personal data: a reason to delete them.
- **Claude's notes** of that project: what is general belongs in `~/.claude/CLAUDE.md`, what is
  about the project in its docs.

Then hand over, in this order: what to save, stopping the stack, the folder, the volumes, the
images, Claude's folder (`~/.claude/projects/-Users-…`). `rm -rf` on a large project takes minutes
and continues in the background.

## 5. The SSD

```sh
bash ~/.claude/skills/free-storage/scripts/ssd.sh
```

- 100% wear is what the manufacturer planned for, not the moment the SSD fails. The SSD reports
  whole percent only, so at low wear the forecast is rough; say so.
- The average since the setup includes a long time without use. The
  recent pace is the better forecast.
- A daily launchd job (`dev.d3strukt0r.ssd-wear`) stores one value per day in
  `~/.local/state/free-storage/ssd.csv`. For a graph, plot `tb_written` over `date` from it.

## 6. Finish

Say how much was gained, measured before and after, and what is left for the user to decide. When a
new place turned up that fills up again and again, add it to `scripts/storage.sh`.
