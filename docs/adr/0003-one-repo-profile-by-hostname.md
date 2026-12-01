---
status: accepted
date: 2026-12-01
decision-makers: [D3strukt0r]
---

# Machines of two people in one repository: one source, a profile chosen by hostname

## Context and Problem Statement

The repository serves two people's machines - work and personal laptops, gaming PCs, a Steam
Deck - on three operating systems. Their needs differ: one machine needs the work git identity,
another only creative apps. The dotbot setup this repository had until December 2026 kept a
folder per host, and the installer had to be run from inside the right folder.

How does one source know which machine it is applied to, and what that machine needs?

## Decision Drivers

- Installing on a machine must not need choosing a folder or remembering a flag.
- A new machine should need one entry, not a new folder of copies.
- Files should depend on what a machine is (work, GUI, whose), not on its name, so that two
  similar machines share everything.

## Considered Options

- A host map in chezmoi's config template, keyed by hostname, giving each machine a profile
- Prompts on every new machine, answers kept in its local config
- A folder per host, as before

## Decision Outcome

Chosen option: "a host map keyed by hostname", the user's requirement on 2026-12-01, because the
hostname is known on every machine without asking, and a profile of a few flags lets templates
branch on what a machine is.

- [`home/.chezmoi.toml.tmpl`](../../home/.chezmoi.toml.tmpl) holds the host map and writes the
  profile (`person`, `work`, `gui`, `ephemeral`, `steamdeck`, `wsl`) into chezmoi's data.
- Templates branch on the profile, never on a hostname.
- An unknown host asks once in an interactive terminal; without one it gets the ephemeral profile
  ([0006](0006-ephemeral-profile.md)).
- On macOS the hostname is `scutil --get LocalHostName`: the kernel hostname carried the network's
  domain on 2026-12-01 (`<name>.client.<company domain>` on the work network), which changes with
  DHCP and VPN.
- Hostnames are compared lower-cased; Windows reports them upper-case.

### Consequences

- Good, because a new machine is one line in the host map.
- Good, because the installer is the same command everywhere.
- Bad, because renaming a machine changes its profile until the host map is updated.
- Bad, because the hostnames of every machine are in a public repository.

## Pros and Cons of the Options

### Prompts on every new machine

- Good, because no hostname in the repository.
- Bad, because the answers live only on the machine; reinstalling means answering again, and the
  repository does not know its machines.

### A folder per host

- Good, because explicit.
- Bad, because it is what produced drifting copies and the "run it from the right folder" step.
