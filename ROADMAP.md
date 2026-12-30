# Roadmap

Where Hermit is going. The versions are the plan, in order. The ideas at the end are only ideas, not promises.

## Done

- **v0.1:** back up and restore the standard folders, with a manifest and a dry run.
- **v0.2:** save the list of apt packages and reinstall them, after showing the command and asking.

## Planned

- **v0.3, app settings and dotfiles.** A short list of files known to be safe, such as `.bashrc` and `.gitconfig`. Keys, tokens and browser logins stay out until backups can be encrypted.
- **v0.4, username and path remapping.** Fix paths like `/home/oldname` inside restored settings files.
- **v0.5, encryption and safety checks.** Using an existing, well-reviewed tool, never home-made cryptography.
- **v1.0, stable.** Docs, tests and a format that will not change under you.

## Ideas for later

- Other package managers: dnf, pacman, Homebrew, plus Snap and Flatpak.
- macOS support.
- A skill that teaches AI agents to use Hermit safely: dry run first, and never install without a person saying yes.
- Named profiles, so one setup can be reused on several machines.
- Moving between servers. This needs services, system settings and databases, which Hermit does not touch today.
- For teams: shared profiles and help with setup.
- Hosted, encrypted backups. Not before encryption exists and people have asked for it.

The command-line tool is open source under the [MIT license](LICENSE).

Have a need or an idea? Open an [issue](https://github.com/ParanormalRave/Hermit/issues).
