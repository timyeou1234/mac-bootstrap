# Contributing

Open an issue before implementation. Describe the machine state before and after the
change, failure behavior, and how reruns remain safe.

## Requirements

- Preserve macOS Bash 3.2 compatibility.
- Route mutations through `run` or document why that is impossible.
- Make optional or opinionated changes explicit.
- Do not add credentials, personal Git identity, private keys, or company settings.
- Update doctor/verification checks when adding a required tool.
- Run `make lint` and `make test`.

Use Conventional Commits and keep pull requests narrowly scoped.
