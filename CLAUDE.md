# Working on this repository

- Keep the [README](README.md) focused on installation and first use. Put
  machine-specific tips in [the usage guide](docs/usage.md) and maintenance
  instructions in [the contributor guide](CONTRIBUTING.md).
- Keep repo instructions here. [Global rules](home/dot_claude/CLAUDE.md)
  install as `~/.claude/CLAUDE.md`. OpenCode shares them through
  [a relative symlink](home/dot_config/opencode/symlink_AGENTS.md) from
  `~/.config/opencode/AGENTS.md`. Leave sessions, credentials and caches local.
- Use `mise run lint` and `mise run test` to validate changes. The apply test
  uses a temporary home. Running `chezmoi apply` directly can change the
  user's home, install packages and update their Git settings.
