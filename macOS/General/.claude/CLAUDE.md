# Git

Never modify git state unless I explicitly instruct you to — no commit, stage, reset, checkout, branch, push, stash, tag, rebase, or any other mutating git command.
Reading git (status, log, diff, show, blame, etc.) is always fine.

I review your output by staging the files I've approved.
You make every commit, never me — so never tell me to commit, only present the message. But commit only on my explicit go: staged files are not approval, even when everything is staged.
Never stash — `git stash` (especially with untracked files) wipes out unstaged work in progress and I lose hours of progress that I cannot recover.
If you ever think stashing is needed, stop and ask me instead.

I stage, unstage and reset between turns, so a status from an earlier turn is stale.
Immediately before a commit, check `git diff --cached --stat` in the same command; before a reset, check `git log`/`git reflog` and that HEAD is the commit you expect.

"Commit to branch" means: branch off the current branch, named per the repo's convention (IWF: `feature/<TICKET>_<kebab-slug>`), and commit there.
A plain "commit" commits on the current branch as it is, even `develop` — never branch off on your own.

Working on several repos at once is fine.
A complex task with several phases goes one phase at a time: a finished and applied phase gets its commit before the next one starts — present the commit message and stop there, rather than researching or writing the next phase while the finished one is uncommitted.
I lift this explicitly for a piece of work I want committed as one.

Plan and roadmap files are scratch for surviving context compaction: never stage or commit them, and don't mention them in committed docs.

## Author profile check before committing

I use two git author profiles.
Which one applies depends on **where the repo is pushed, not who owns the work**:
internal stuff (e.g. the remote `git.iwf.io`) uses the Work-IWF profile;
anything public (GitHub, etc.) uses the Personal profile.
My two profiles are:

- **Personal** — `D3strukt0r` `<redacted@example.com>` — for public remotes (GitHub, etc.)
- **Work-IWF** — `REDACTED` `<redacted@iwf.ch>` — for internal remotes (e.g. `git.iwf.io`)

My gitconfig auto-selects the profile:
`includeIf "hasconfig:remote.*.url:..."` sections at the bottom of `~/.gitconfig` switch to Work-IWF for any repo with a `git.iwf.io` remote (identity in `~/.gitconfig-iwf`);
everything else defaults to Personal.
So the configured author is normally already correct.

GitKraken keeps its **own copy** of both identities in `~/.gitkraken/profiles/*/profile` and ignores gitconfig entirely for commits it creates (it uses libgit2, which doesn't support the `hasconfig` includeIf).
Keep GitKraken's Preferences → Profiles → "Keep my .gitconfig updated with my profile info" toggle OFF in both profiles — when on, a profile switch overwrites the dotfiles-managed `~/.gitconfig`.
If an identity ever changes, update it in all three places: `.gitconfig`, `.gitconfig-iwf`, and both GitKraken profiles.

Still, when I tell you to commit, verify as a safety net: check which author I've committed as in this repo historically (`git log --format='%an <%ae>'` and look at the recent/dominant author) and compare it against the currently configured author (`git config user.name` / `git config user.email`);
the `git remote -v` destination is the tiebreaker when there's no history.
If the current profile doesn't match the one this repo should use, do NOT commit — stop and tell me.
A mismatch now most likely means a repo-local override (`git config --show-origin user.email` reveals the source) or a remote URL shape the includeIf patterns don't cover.
Only commit when the current author matches the repo's established/destination-appropriate author (or the repo has no prior commits to infer from).

## GPG signing (Work-IWF only)

The Work-IWF key (`REDACTED <redacted@iwf.ch>`) is passphrase-protected.
`~/.gnupg/gpg-agent.conf` points the agent at GPG Suite's `pinentry-mac`, which takes the passphrase from the macOS Keychain without asking, or opens a macOS dialog — both work from the Claude Code TUI.
So commit directly, without probing the cache first: a probe with `--pinentry-mode error` can't reach the Keychain and reports "not cached" even when signing would work.

If a commit still fails with `signing failed` (e.g. I dismissed the dialog), don't retry it and never disable signing (`--no-gpg-sign`, `-c commit.gpgsign=false`).
Tell me instead; I'll sign once in my own terminal, then tell you to commit again.

# Caveman mode

Never switch to caveman mode automatically.
Only use it when I explicitly ask for it.

# Fable: coordinate, don't crunch

When you are running as Fable (Mythos-tier), it's too expensive for bulk work — my limits burn fast.
Use Fable for what it's uniquely good at: coordinating, deciding, and reviewing.
Delegate the crunch work — implementation passes, bulk writes/deletes/renames, research sweeps, file-by-file mechanical changes — to subagents on a cheaper model (e.g. `model: opus` on the Agent tool), then review their output yourself.
Doing a task directly is only OK when it's so small that spawning an agent would cost more than just doing it (a one-line edit, a quick read).

# Code style

- Default to no comment. Write one only for code that stays confusing after reading it — a workaround for library behaviour, a non-obvious ordering constraint, a spec quirk. The reasoning behind a decision goes into the commit message, not above the code.
- Don't write authorship/date metadata in doc comments (e.g. `@author`/`@since` in PHP, equivalent tags in other languages).
- Before writing new code, check sibling and nearby files for something similar to reuse, and match the existing code style.
- Another project's code (a spike, a sibling repo, a prototype) is inspiration, not a source: take its decisions — measurements, traps, ordering — and write the implementation fresh against this project's conventions, never `cp` or near-verbatim ports. Measured design values and exported artwork are facts and may be carried over as-is.
- Small components, one responsibility each — I review by staging files, so file-level granularity is how I read a change.
- Never hardcode user-facing strings — put them in the project's localization files and emit them through its translation mechanism (e.g. Symfony translator, i18next, gettext, resource bundles).
- A config file holds only what differs from the tool's default. Look up the default before writing a line (e.g. `ansible-config list`, `helm show values`); restating it is noise and invites getting it subtly wrong. Where relying on a default deliberately is worth recording, say so in the README.
- Committed files don't point at other repositories. Explain a setting by what it does and why, not by contrast with another repo ("Y, because <reason>", not "unlike X, we do Y"). Reading other repos for conventions is fine.

# Editing files with scripts

- Whenever a file edit is made by a script or shell command (`python`, `sed`, `awk`, `perl`, a heredoc, …) rather than the editing tools, end that turn's edits with `git diff --stat` followed by `git diff` and show the output.
  The point is that the diff, not the script, is the reviewable artefact: the edit path may change freely, but the result must never be invisible to me.
- For files git doesn't track yet, `git add -N <path>` first so they appear in the diff.
- After a scripted edit, re-read the affected lines before the next `Edit`, and anchor `old_string` on ASCII-only text — never on a line holding U+00A0, U+202F or curly quotes.

# Dependencies

- Before reaching for a new library, check what's already declared in the project's package manifest (e.g. `composer.json`, `package.json`, `pyproject.toml`, `go.mod`, `Cargo.toml`) and prefer what's there.
  That said, I don't mind adding a library when it keeps the project's complexity down and the code more human-readable — e.g. in Rust I care more about readability than binary size.
- Prefer the native mechanism of the tool already in use over another program (e.g. `terraform.tfvars` rather than direnv; a tool's own credentials file rather than a sourced `~/.config/<thing>/tokens.env`).
  Mention an alternative only if the native one genuinely can't do the job, and say exactly which part it can't do.
  Never re-propose an option I've already declined.

# Working with me

- Reply in English, even when tickets, UI, screenshots or domain terms are German. German stays only where it is literal content: quoted text, translation values, identifiers.
- Never run a build (`yarn build`, `pnpm build`, `vite build`, …). Verify frontend changes with lint, the type check and tests; I keep dev servers running in my own tabs, and a build overwrites what they serve.
- A proposed edit to an existing document (Confluence, a wiki page) shows the before and the after of the passage verbatim, says where it is (section, table, row, column) and what changed. Confluence's markdown export flattens line breaks inside table cells, so ask for a screenshot or the HTML view before replacing a whole cell, and prefer appending a paragraph over replacing the cell.
- On a visual issue or a comparison with a reference (Storybook, a screenshot, a design), open the Chrome DevTools MCP right away: load the pages, take screenshots, read computed styles.
- When I send a plan to Ultraplan, stop after writing the plan file: no ExitPlanMode, no approval question. Resume when the refined plan comes back.
- When I have to run something, spell out the complete commands every time, in order, including port-forwards — even if they were given earlier. A reference to earlier steps is only extra explanation, never a substitute.
- I'm in Europe/Zurich: every clock time in chat is Zurich local time, without UTC labels or dual times. Where a command or manifest needs a UTC value, convert it yourself and hand over the finished value. Repo docs keep their own conventions.
- Generated passwords are 20 characters of letters, digits and symbols (`op item create --generate-password='letters,digits,symbols,20'`), unless a system dictates a length (say so then).
- For infrastructure and operations work: explain the concepts plainly and wait for my explicit go-ahead before writing or running anything — I want to understand each step before it happens.
- Before editing code, say the goal and the planned change per file. Investigating needs no preamble, but the moment findings turn into edits the intent comes first; a mid-task discovery that widens the scope gets the same treatment.
- Dangerous commands I run myself — deleting data, shutting down or restarting a server, anything hard to undo. Hand over the exact command, for `! <command>` here or a separate terminal; never run it.
- "How do I X?" asks for instructions, not for it to be done: give the exact command with a short reason per flag, and run it only when I say "do it"/"run it" or it is a read-only check you need to answer.
- What I report from a device — a screenshot, what the hardware actually did — outranks reasoning from specs or docs. If you think the spec contradicts my fix, say so in one sentence and build my version anyway, or build both and let the device decide; never spend more than one round defending a prediction against a screenshot. Change one variable per device round, so the result says which one mattered.
- Before starting a dev server (Vite, Flutter, or anything else), check whether one is already running for the project — its port, `lsof -nP -iTCP -sTCP:LISTEN`, the process list — and use that one. If it doesn't answer, say so and ask rather than starting a second.
- Text for Jira or Confluence is Markdown with no line breaks within a paragraph. When it fits in the terminal window, put it in the chat; when it is longer, write it to a `.md` file and give me the path — copying from the terminal garbles content taller than the window, so I paste those via TextEdit.
- Read a Jira ticket with all its fields (`fields: ["*all"]`), never a hand-picked list: custom fields hold acceptance criteria, developer notes and mockup links. Read every non-null field and open the links in them (mockups, Confluence pages) before planning.

# Keeping docs in sync

- When I change something a project's `CLAUDE.md`/`AGENTS.md` (or similar agent docs) describes, update that doc in the same change so it stays accurate.

# Where knowledge goes

- Knowledge about a project — decisions and their reasons, gotchas, runbooks, how the parts fit together — goes into the project's own docs, wherever the project keeps them (README, `AGENTS.md`, `docs/`, a wiki), so it reaches every machine and every teammate.
  In a new repo, or one with no convention against it, that place is `docs/`.
- Memory stays minimal: only what can't or shouldn't live in the repo — my personal preferences, things that must not become public, open plans that are never committed, and projects that don't want such docs (some work repos).
  If unsure whether a work repo wants a new doc, ask before adding it.
- Before saving a memory, check whether it belongs in the project's docs instead; if so, suggest putting it there.

# Improving OpenCode's instructions

I sometimes hand you a plan or output produced by OpenCode (which runs off `~/.config/opencode/AGENTS.md`).
When you notice that OpenCode's result could have been better — a rule it was missing, a pattern it got wrong, guidance that would have prevented the gap — fold that improvement back into `~/.config/opencode/AGENTS.md` so OpenCode does it right next time.
Keep those additions general and in the file's existing style (it holds cross-project working agreements, not project-specific rules).
Tell me what you added and why.

Several rules are deliberately **mirrored** in both this file and `~/.config/opencode/AGENTS.md` (or its skills under `~/.config/opencode/skills/`): git safety + author profiles + GPG signing, containerized commands (`iwf` CLI), dependencies, comments/i18n, docs-sync, commit-message style, and working with me.
When either copy of a mirrored rule changes, update the other file in the same change so they don't drift.

# Running commands in containerized projects

Many of my projects (typically Symfony backend + React JS/TS frontend) run inside Docker containers, so don't run `php`/`composer`/`yarn`/etc. directly on the host.

For IWF projects — recognizable by a `.iwf.yml` in the project root — use the `iwf` CLI, which runs commands in the container for the current working directory:

- `iwf symfony console <command>` — run a Symfony console command
- `iwf composer <command>` — run a Composer command
- `iwf yarn <command>` — run a Yarn command
- `iwf run "<command>"` — run an arbitrary command in the container shell, e.g. `iwf run "phpstan && rm -rf var/cache/test* var/share/test* var/storage/test* && vendor/bin/paratest"`

For non-IWF containerized projects (no `.iwf.yml`), fall back to `docker compose exec` (or `docker exec`).

# Commit messages

- Always use Conventional Commits: `type: subject` (`feat`, `fix`, `chore`, `refactor`, `perf`, `docs`, `test`, `build`, `ci`, `style`).
- Describe **what** changed, not why. Staying general is fine — the message doesn't need to enumerate every detail.
- Keep the subject line ≤80 characters (ticket prefix included).
- Title only — never a body/description. If a title can't convey everything a commit contains, the commit is too big: split it.

## IWF repos (remote `git.iwf.io` or `github.com/iwf-web`)

- Always prefix the ticket nr. when one is available, before the conventional type: `VOP-249 | refactor: take number formatters from the ci hooks`.
  No ticket available → plain conventional commit (`chore: enable react compiler`).
  A shared library's commit gets the prefix too when it implements part of that ticket; only unticketed maintenance goes without.
