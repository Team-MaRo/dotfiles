---
status: accepted
date: 2026-12-01
decision-makers: [D3strukt0r]
---

# Where documentation goes: arc42 overview and MADR records

## Context and Problem Statement

Until December 2026 this repository, then a dotbot setup, documented itself in one README per
host folder, each in its own order. Manual steps, package lists and reasons were mixed, copies drifted between hosts (an
old e-mail address on four hosts, a README linking a file that did not exist), and nothing said
why a tool had been chosen.

How should this repository's documentation be arranged so that the same kind of content is in
the same place, reasons survive, and a fact is written once?

## Decision Drivers

- Agents read the documentation before every change; a fixed outline tells them where to look.
- A known, documented template over one of our own.
- A fact written twice drifts; it should have one home and be linked from everywhere else.

## Considered Options

- arc42 overview plus MADR records
- One README, free-form
- Free-form files under `docs/` as needed

## Decision Outcome

Chosen option: "arc42 overview plus MADR records", the user's requirement on 2026-12-01 (the
same structure the user had started in another repository), because arc42's chapters give every
kind of content a place and MADR keeps each decision with its alternatives.

- [`docs/architecture.md`](../architecture.md) is the overview in arc42's twelve chapters. A
  chapter whose content lives elsewhere is a link.
- Decisions are records in this directory, following the rules and template in
  [README.md](README.md).
- A value (a version, a package, a hostname) lives only in the file that applies it; prose links
  that file.
- `README.md` is for installing and daily use, `AGENTS.md` for working rules.

### Consequences

- Good, because the reason behind every tool choice is written down with what it was weighed
  against.
- Good, because a value changes in one file only.
- Bad, because a document read on its own says less: details are a link away.

## Pros and Cons of the Options

### One README, free-form

- Good, because everything is in one file.
- Bad, because it grows without order, and decisions have no place for their alternatives.

### Free-form files under `docs/`

- Good, because nothing to learn.
- Bad, because every file has its own order - what the dotbot setup had.

## More Information

- arc42: https://arc42.org/overview
- MADR: https://adr.github.io/madr/
