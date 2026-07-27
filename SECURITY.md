# Security Policy

Machine-bootstrap repositories have elevated supply-chain risk because they install
software and modify developer environments.

## Safe use

- Read scripts and Brewfile changes before running them.
- Clone through a trusted transport and verify the repository owner.
- Start with `./bootstrap.sh --dry-run`.
- Never execute a bootstrap from an unreviewed pull request.
- Do not commit tokens, credentials, SSH private keys, signing keys, or company data.

## Reporting

Do not open a public issue for a vulnerability. Contact the repository owner privately
through GitHub until private vulnerability reporting is enabled.

## Scope

The project installs third-party software but does not independently audit it. Homebrew,
application vendors, and runtime distribution channels remain part of the trust chain.
