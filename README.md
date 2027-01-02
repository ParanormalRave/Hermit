<p align="center">
  <img src="docs/images/cover.webp" alt="Hermit. Same you, new shell. Move your files and apps to your next Linux machine." width="100%">
</p>

<h3 align="center">Back up to a drive. Restore on a new Linux machine with one command.</h3>

<p align="center">
  <a href="#install">Install</a> ·
  <a href="docs/USAGE.md">Using Hermit</a> ·
  <a href="docs/HOW-IT-WORKS.md">How it works</a> ·
  <a href="docs/FAQ.md">FAQ</a> ·
  <a href="ROADMAP.md">Roadmap</a>
</p>

<p align="center">
  <a href="https://github.com/ParanormalRave/Hermit/actions/workflows/ci.yml"><img src="https://github.com/ParanormalRave/Hermit/actions/workflows/ci.yml/badge.svg" alt="CI status"></a>
  <a href="https://github.com/ParanormalRave/Hermit/releases"><img src="https://img.shields.io/github/v/release/ParanormalRave/Hermit?color=111112" alt="Latest release"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-111112" alt="MIT license"></a>
</p>

A new laptop usually costs you a weekend: copying folders, then trying to remember every app you had. Hermit saves your files and your list of apps to a drive, then puts them back where they belong.

```bash
hermit backup /media/mydrive                        # on the old machine
hermit restore /media/mydrive --install-packages    # on the new one
```

## What goes on the drive

![The drive holds three things: files, packages.tsv and manifest.tsv](docs/images/drive.webp)

- **Your files.** Documents, Downloads, Desktop, Pictures, Videos and Music, as plain copies you can open without Hermit.
- **Your list of apps.** On Debian and Ubuntu, the apt packages you installed. Hermit saves the names, not the programs, and reinstalls them on the new machine.
- **A manifest.** What was saved and where it goes.

## Install

```bash
curl -fsSL https://raw.githubusercontent.com/ParanormalRave/Hermit/master/install.sh | bash
```

![The installer in a terminal, with a hermit crab drawn in letters](docs/images/terminal.webp)

You need `git` and `rsync`. It installs into your home folder and never asks for sudo. Make sure `~/.local/bin` is in your `PATH`, then check it with `hermit --version`.

<details>
<summary>Read the script first, or install by hand</summary>

```bash
curl -fsSLO https://raw.githubusercontent.com/ParanormalRave/Hermit/master/install.sh
less install.sh
bash install.sh
```

```bash
git clone https://github.com/ParanormalRave/Hermit.git ~/.local/share/hermit
mkdir -p ~/.local/bin
ln -s ~/.local/share/hermit/hermit ~/.local/bin/hermit
```

</details>

## From one laptop to another

![An old laptop with the drive plugged in, next to a new laptop](docs/images/move.webp)

1. **Pack.** Plug the drive into the old laptop and run `hermit backup /media/mydrive`.
2. **Look.** On the new laptop, run `hermit restore /media/mydrive --dry-run`. It shows the whole plan and changes nothing.
3. **Unpack.** Run `hermit restore /media/mydrive`. Add `--install-packages` to bring your apps back too.

A new username is fine. Files go into the home folder of whoever runs the restore.

## It asks first

![Hermit shows the exact apt command and waits for a yes](docs/images/ask.webp)

- **Never overwrites.** A file that is already there is skipped. Run a restore twice and the second one copies nothing.
- **Shows the command.** You see exactly what will be installed. Anything but `y` installs nothing.
- **Stays in your home folder.** Every path on the drive is checked, and Hermit refuses to write anywhere else.
- **Checks the drive.** It tests that it can write and that there is room before it copies.

## Good to know

- **The backup is not encrypted.** It may hold private files, so treat the drive like a password.
- **Use a Linux drive (ext4).** FAT32, exFAT and NTFS lose Linux permissions. Hermit warns you when it finds one.
- **Read the package list before you say yes.** It can include drivers or a boot loader that only suit the old computer. [How to leave one out](docs/USAGE.md#reinstalling-your-packages-debian-and-ubuntu).
- **Some things are skipped, with a warning:** symlinks, and file names containing a tab or a new line.
- **App settings and dotfiles are not saved yet.** They come in v0.3.

## Where it works

| System | Files | Apps |
| --- | --- | --- |
| Debian, Ubuntu | Yes, tested on Ubuntu in CI | Yes, with apt |
| Fedora, Arch and other Linux | Yes, developed on Fedora | Later |
| macOS | Later | Later |

## Roadmap

| Version | What | Status |
| --- | --- | --- |
| v0.1 | Files, manifest and dry run | Done |
| v0.2 | Apps, on Debian and Ubuntu | Done |
| v0.3 | Your own folders, app settings and dotfiles | Next |
| v0.4 | Fedora and Red Hat apps, old paths fixed for a new username | Planned |
| v0.5 | Encryption | Planned |
| v0.6 | One command to move between two servers | Planned |
| v0.7 | A visual app, running on your own computer | Planned |
| v1.0 | Stable | Planned |
| v1.1 | Windows, starting with files | Planned |

More detail, and ideas for later, in [ROADMAP.md](ROADMAP.md).

## Develop

Hermit is plain bash. The tests run in a temporary fake home and never touch your real files.

```bash
bash tests/test_lib.sh       # the building blocks
bash tests/test_v01.sh       # a full backup and restore
bash tests/test_install.sh   # the installer
```

| Path | Holds |
| --- | --- |
| `hermit` | The command itself |
| `lib/` | Paths, manifest, restore, drive checks, packages |
| `install.sh` | The one-command installer |
| `tests/` | Tests. `test_real_apt.sh` is for throwaway machines only |
| `website/` | The landing page (React and Vite) |
| `docs/` | [Usage](docs/USAGE.md), [how it works](docs/HOW-IT-WORKS.md), [exit codes](docs/EXIT-CODES.md), [FAQ](docs/FAQ.md) |

## Help and contributing

Found a bug? [Open an issue](https://github.com/ParanormalRave/Hermit/issues) with the output of `hermit --version`, your distribution, the command you ran and everything it printed. Pull requests are welcome. For anything bigger than a small fix, open an issue first.

## License

[MIT](LICENSE)
