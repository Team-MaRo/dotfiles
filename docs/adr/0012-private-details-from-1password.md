---
status: proposed
date: 2026-12-01
decision-makers: [D3strukt0r]
---

# Private details in a public repository: rendered from 1Password at apply time

## Context and Problem Statement

The repository is public. Some configuration holds details that should not be: the SSH config
named servers by their IP addresses and work hosts with their usernames. The dotbot setup this
repository had until December 2026 kept them in git anyway.

Where do such details live, and how do they reach the machines?

## Decision Drivers

- Nothing private in a public repository.
- Machines set up by one command, without copying files by hand.
- Cloud environments, which have no password manager, still install without errors
  ([0006](0006-ephemeral-profile.md)).

## Considered Options

- A 1Password item per detail, read by a chezmoi template at apply time into a generated file
- Files encrypted with age in the repository, decrypted at apply time
- DNS names instead of addresses, the rest kept in the repository

## Decision Outcome

Chosen option: "1Password, read at apply time", recommended by Claude on 2026-12-01 and accepted.

- A template reads the item with `onepasswordRead` and writes a generated, `private_` file, e.g.
  [`home/private_dot_ssh/config.d/private_hosts.tmpl`](../../home/private_dot_ssh/config.d/private_hosts.tmpl)
  from the 1Password item "SSH config hosts" in the personal account's `Private` vault.
- The plain file that is linked into the repository includes the generated one
  ([0004](0004-symlinks-into-the-repo.md)): `~/.ssh/config` has `Include config.d/*`.
- Every lookup is guarded by the profile (`not .ephemeral`, and `eq .person "d3strukt0r"` where only
  that person has the item), so cloud environments never call `op`, and by `lookPath "op"`, so a new
  machine without the 1Password CLI skips the file instead of failing the whole apply. The
  install steps in [README.md](../../README.md) put 1Password first.
- A lookup names the 1Password account: the work laptop is signed in to a personal and a work
  account. Templates name the personal account `my` (changed on 2026-12-06 from
  `my.1password.com`). chezmoi does not pass the name to `op`: it looks it up among the names
  it derives per account (URL, shorthand, the URL's first part, IDs) and drops a name that fits
  one account twice. `my.1password.com` only fits where `op` reports the URL without `https://`
  (the Macs, where the app provides the account). `my` fits on the Macs as the URL's first
  part, and on the Steam Deck, whose CLI is signed in on its own and reports
  `https://my.1password.com`, as the account's shorthand. It would be lost on a machine that
  reports both a shorthand `my` and the URL without `https://`. `op` itself, as in the GPG
  script, takes `my.1password.com`.
- On Windows a lookup names no account (2026-12-27). The 1Password app there refuses an `op` call
  that follows another within about a second ("cannot connect to 1Password app"), and chezmoi
  runs `op account list` right before the read to look a name up. The shared template
  [`onepassword-read.tmpl`](../../home/.chezmoitemplates/onepassword-read.tmpl) also pauses before
  each read, and `onepassword.prompt` is off. A Windows PC signed in to more than one account
  would need the name again.
- Each person's git name and address come from the item "Git" in their own `Private` vault, those
  for work from the same item in the work account (user rule, 2026-12-28: as little personal data
  in the repository as possible). Without them git refuses to commit: `user.useConfigOnly` in
  [`home/dot_gitconfig`](../../home/dot_gitconfig) keeps it from making an identity up from the
  computer account, and the work file then sets an empty name, so that the personal identity is
  not used for work.
- Not covered, by the user's decision of 2026-12-01: addresses in an office network (the work
  printer's internal IP), which cannot be reached from outside, and the name of a client's
  remote-access service. They stay in the repository.

### Consequences

- Good, because the repository holds no addresses or usernames of private hosts.
- Good, because a new machine gets them with the installer, once the 1Password app is signed in.
- Bad, because `chezmoi apply` and `chezmoi diff` ask 1Password on every run, which needs the app
  unlocked.
- Bad, because changing a host means editing the 1Password item and running `chezmoi apply`, not
  editing a file in place.

## Pros and Cons of the Options

### age-encrypted files

- Good, because works without 1Password.
- Bad, because the key has to reach every machine first, and with two people it means sharing
  recipients.

### DNS names instead of addresses

- Good, because no secret store involved.
- Bad, because DNS records are needed for every server, and usernames stay public.

## More Information

- chezmoi and 1Password: https://www.chezmoi.io/user-guide/password-managers/1password/
