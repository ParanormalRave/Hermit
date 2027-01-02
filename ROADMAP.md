# Roadmap

Where Hermit is going. The versions are the plan, in order. The ideas at the end are only ideas, not promises.

## Done

- **v0.1:** back up and restore the standard folders, with a manifest and a dry run.
- **v0.2:** save the list of apt packages and reinstall them, after showing the command and asking.

## Planned

- **v0.3, your own folders, app settings and dotfiles.** Add any folder in your home to the backup. Save a short list of settings files, such as `.bashrc` and `.gitconfig`, and ask before replacing one. Files that seem to hold a key or a password are left out until backups can be encrypted.
- **v0.4, Fedora and Red Hat, and path fixing.** Save and reinstall apps with dnf on Fedora, RHEL, Rocky and Alma. An app list only moves within one family, because Ubuntu and Red Hat often use different names. Also fix paths like `/home/oldname` inside restored settings files.
- **v0.5, encryption and safety checks.** Using an existing, well-reviewed tool, never home-made cryptography.
- **v0.6, server to server.** One command to send a backup to another machine over SSH. Files in your home folder and apps, not databases or system services.
- **v0.7, a visual app.** `hermit ui` opens a page in your browser that runs on your own computer. Nothing is uploaded.
- **v1.0, stable.** Docs, tests and a format that will not change under you.
- **v1.1, Windows.** Starting with moving files from Windows to Linux.

## Ideas for later

- Other package managers: pacman, Homebrew, Snap and Flatpak.
- macOS support.
- A skill that teaches AI agents to use Hermit safely: dry run first, and never install without a person saying yes.
- Named profiles, so one setup can be reused on several machines.
- Moving whole servers, with services, system settings and databases. Hermit does not touch these today.
- For teams: shared profiles and help with setup.
- Hosted, encrypted backups. Not before encryption exists and people have asked for it.

The command-line tool is open source under the [MIT license](LICENSE).

Have a need or an idea? Open an [issue](https://github.com/ParanormalRave/Hermit/issues).
