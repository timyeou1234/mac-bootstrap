# ADR-001: Use a safe, composable bootstrap architecture

- **Status:** Accepted
- **Date:** 2026-07-27

## Context

A machine bootstrap modifies a long-lived, personal environment. A monolithic install
script is difficult to review, test, resume, or adapt, while a full configuration
management platform would add disproportionate complexity for one macOS workstation.

The project must support fresh machines and existing machines without silently
replacing user configuration.

## Decision

Use a thin Bash orchestrator backed by phase-specific scripts and a small shared
library. Maintain compatibility with the Bash version shipped by macOS.

Apply these safety rules:

- Every mutating command passes through a dry-run-aware helper where practical.
- Opinionated macOS preferences and App Store work are opt-in.
- Existing shell and Git files are extended through source/include directives.
- Personal identity, credentials, and secrets remain outside the repository.
- Installation and verification are separate phases.
- Homebrew is the declarative package boundary; runtime-specific setup remains explicit.

## Consequences

The design remains understandable without a framework and can resume after failures.
Scripts can be tested independently. It does require discipline to keep shared helpers
small, preserve idempotency, and avoid bypassing dry-run behavior.

## Alternatives considered

- **One large shell script:** rejected because recovery, testing, and ownership become
  unclear.
- **Ansible:** capable but introduces Python and framework concepts before the target
  machine is prepared.
- **Nix:** highly reproducible but imposes a package and configuration model beyond the
  intended audience and does not remove all macOS-specific configuration concerns.
- **Replacing dotfiles:** rejected because bootstrap should compose with existing user
  configuration.
