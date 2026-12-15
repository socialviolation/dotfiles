# dotfiles

[yadm](https://yadm.io) config for macOS and Omarchy.

## New machine

Install yadm with your package manager (on macOS, install
[Homebrew](https://brew.sh) first). Then:

```shell
yadm clone --bootstrap https://github.com/socialviolation/dotfiles.git
```

Works on macOS, Arch, Debian/Ubuntu and Fedora. Linux gets its tools from mise.
Run `yadm bootstrap` again at any time to add what is missing.

## Sync

```shell
yadm pull
yadm add -u && yadm commit -m "what changed" && yadm push
```

## Layout

- `##os.Darwin` and `##h.omarchy` files apply to that system only. `##default`
  covers the rest.
- `.config/yadm/bootstrap` installs packages, plugins and fonts.
- `.config/yadm/omarchy/` is a reference snapshot. Nothing loads it.
- `.claude/settings.json` is machine-local and not tracked.
