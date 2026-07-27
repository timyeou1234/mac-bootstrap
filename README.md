# mac-bootstrap

> A safe, repeatable, and inspectable macOS development-machine bootstrap.

`mac-bootstrap` prepares a fresh macOS installation for backend, frontend, iOS, and
DevOps-oriented development. It is designed to be rerun as the machine evolves rather
than discarded after its first use.

## Design goals

- **Idempotent:** repeated runs converge on the same configuration.
- **Safe:** existing dotfiles and Git identity are not overwritten.
- **Inspectable:** scripts are small, composable, and use ordinary system tools.
- **Configurable:** optional and opinionated changes require explicit flags.
- **Verifiable:** doctor and CI checks make partial failures visible.

## Quick start

Review the repository before running scripts from the internet:

```bash
git clone git@github.com:timyeou1234/mac-bootstrap.git
cd mac-bootstrap
./bootstrap.sh --dry-run
./bootstrap.sh
```

The default run installs Homebrew packages and applications, Node.js, Java, shell
integration, Git defaults, and VS Code extensions. It also launches Docker Desktop and
waits for its daemon with a bounded timeout. It does **not** change macOS preferences
or install App Store applications.

## Options

```text
--dry-run                 Print commands without changing the machine
--non-interactive         Disable confirmation prompts
--with-macos-defaults     Apply opinionated macOS preferences
--with-mas                Enable the optional App Store phase
--skip-vscode             Skip VS Code extension installation
--skip-casks              Skip Homebrew GUI applications
--help                    Show usage
```

Examples:

```bash
./bootstrap.sh --dry-run --with-macos-defaults
./bootstrap.sh --skip-casks --skip-vscode
./bootstrap.sh --non-interactive
```

## What is installed

The [Brewfile](Brewfile) contains CLI tools and GUI applications. Major runtimes are
configured separately:

- Node.js: latest LTS through `fnm`
- Package manager: Corepack-managed `pnpm`
- TypeScript: installed globally through npm
- Java: Homebrew OpenJDK 21

IntelliJ IDEA Ultimate and GitHub Copilot require their own licenses. Docker Desktop
may have commercial licensing requirements. The bootstrap installs software; it does
not grant licenses.

## Existing configuration

The project intentionally avoids owning entire user files:

- `~/.zshrc` receives one managed source line for `shell/bootstrap.zsh`.
- Global Git config receives one `include.path` entry for `git/.gitconfig`.
- Git name, email, signing key, credentials, and authentication are never set.
- VS Code user settings are supplied as a reference and are not copied automatically.

Set machine- or company-specific values in your existing dotfiles or in
`~/.config/mac-bootstrap/local.zsh`, which is sourced when present.

## Docker Desktop first launch

Docker Desktop requires an interactive first launch before its daemon is available.
The bootstrap runs the following command automatically:

```bash
open -a Docker
```

Accept Docker's terms and any macOS permission prompts while the bootstrap waits. It
stops with recovery instructions if the daemon does not become ready within three
minutes. After Docker Desktop reports that the engine is running, verify both the CLI
and daemon:

```bash
docker version
docker compose version
```

Homebrew may request the macOS administrator password while installing Docker Desktop
CLI links. Enter that password only in your own interactive terminal; never provide it
to this repository, an issue, a log, or an automation agent.

## Commands

```bash
make help
make lint
make test
make doctor
make verify
make dry-run
```

`doctor.sh` reports each required tool as `PASS` or `FAIL`. `verify.sh` additionally
checks architecture-specific runtime expectations.

## Repository architecture

```text
bootstrap.sh             Thin CLI and phase orchestrator
Brewfile                 Declarative Homebrew dependencies
config/defaults.env      Supported configuration defaults
scripts/lib/             Logging, safety, platform, and filesystem primitives
scripts/install/         Package and runtime installation
scripts/configure/       Git, shell, editor, and optional macOS configuration
scripts/verify/          Health checks
shell/                   Versioned shell modules
git/                     Reusable Git include
vscode/                  Extension list and reference settings
tests/                   Dependency-free shell tests
```

See [ADR-001](docs/adr/0001-safe-composable-bootstrap.md) for the architectural
reasoning.

## Failure and recovery

The bootstrap stops on unexpected errors and prints the failed phase. Homebrew and
runtime managers are naturally resumable, so rerunning the same command is the normal
recovery path. Managed file edits are additive and do not delete existing content.

Use `./scripts/doctor.sh` after a partial run. Follow the
[Docker Desktop first-launch steps](#docker-desktop-first-launch) before diagnosing a
missing Docker daemon.

## Security

Read [SECURITY.md](SECURITY.md). Never store tokens, SSH private keys, company
configuration, or credentials in this repository. Pinning every Homebrew formula is
deliberately avoided; review Brewfile and Dependabot changes before applying updates.

## Contributing

Changes should preserve idempotency, macOS Bash 3.2 compatibility, and dry-run
behavior. See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE)
