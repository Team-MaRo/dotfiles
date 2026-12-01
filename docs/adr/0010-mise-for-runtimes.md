---
status: proposed
date: 2026-12-01
decision-makers: [D3strukt0r]
---

# Node, PHP and Python versions: mise instead of nvm, phpenv and pyenv

## Context and Problem Statement

Node came from nvm, PHP from phpenv, Python earlier from pyenv, Ruby from rbenv on one machine.
nvm alone cost about 1.6 s of every shell start (measured 2026-12-01), phpenv about 0.15 s.
None of them runs natively on Windows.

How should language runtimes be installed and switched?

## Decision Drivers

- No start-up cost per shell beyond a few milliseconds.
- One tool on macOS, Linux (including SteamOS, without root) and Windows.
- Projects' existing version files (`.nvmrc`, `.node-version`) keep working.

## Considered Options

- mise
- nvm and phpenv, loaded lazily on first use

## Decision Outcome

Chosen option: "mise", recommended by Claude on 2026-12-01 and accepted.

### Consequences

- Good, because one tool and one configuration for every runtime and operating system.
- Good, because it installs into the home folder, which SteamOS keeps across updates.
- Bad, because the existing nvm and phpenv installations have to be removed by hand once mise
  works.

## Pros and Cons of the Options

### nvm and phpenv, loaded lazily

- Good, because familiar.
- Bad, because the first use in every shell still pays the cost, and Windows needs other tools.

## More Information

- mise: https://mise.jdx.dev/
