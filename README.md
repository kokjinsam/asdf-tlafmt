# asdf-tlafmt

asdf plugin for [tlafmt](https://github.com/domodwyer/tlafmt), a formatter for
TLA+ specs.

## Install

```bash
asdf plugin add tlafmt https://github.com/kokjinsam/asdf-tlafmt.git
asdf install tlafmt 0.4.1
```

Then select a version in `.tool-versions`:

```text
tlafmt 0.4.1
```

## Commands

The plugin installs this asdf shim:

```text
tlafmt
```

## Notes

The plugin downloads official release archives from `domodwyer/tlafmt` and
verifies them against the upstream `.sha256sum` file for each asset.

Supported release assets:

- macOS arm64
- Linux x86_64
- Windows x86_64

Required tools:

- `curl`
- `git`
- `tar` or `unzip`, depending on the platform archive
- `sha256sum` or `shasum`
