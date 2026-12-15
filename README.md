# dotfiles

[yadm](https://yadm.io) config for macOS and Omarchy.

## New machine

Install [Homebrew](https://brew.sh) first on macOS, then:

```shell
brew install yadm
yadm clone --bootstrap https://github.com/socialviolation/dotfiles.git
```

## Layout

- `##os.Darwin` and `##h.omarchy` files apply to that system only.
- `.config/yadm/bootstrap` installs packages, plugins and fonts.
- `.config/yadm/omarchy/` is a reference snapshot. Nothing loads it.
- `.claude/settings.json` is machine-local and not tracked.
