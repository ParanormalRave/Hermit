// Links, facts, versions, questions and footer text. Headings are in the components.
export const GITHUB = 'https://github.com/ParanormalRave/Hermit';
export const INSTALL = 'curl -fsSL https://raw.githubusercontent.com/ParanormalRave/Hermit/master/install.sh | bash';

export const LABELS = [
  { icon: 'folder', name: 'files/', text: 'Your folders, as they are' },
  { icon: 'list', name: 'packages.tsv', text: 'The apps you installed' },
  { icon: 'map', name: 'manifest.tsv', text: 'What goes where' },
];

export const FACTS = [
  ['shield', 'Never overwrites your files'],
  ['check', 'Free and open source'],
  ['info', 'Asks before it installs'],
  ['folder', 'Plain copies, no lock-in'],
  ['nocloud', 'No account, no cloud'],
];

export const VERSIONS = [
  { number: 'v0.1', name: 'Files', points: ['Six main folders', 'Dry run first', 'Never overwrites'], link: ['See the releases', `${GITHUB}/releases`] },
  { number: 'v0.2', name: 'Apps (out now)', now: true, points: ['Everything in 0.1', 'Saves your list of apps', 'Reinstalls them with apt', 'Works with a new username'] },
  { number: 'v0.3', name: 'Settings (next)', points: ['Everything in 0.2', 'App settings', 'Dotfiles'], link: ['See the roadmap', `${GITHUB}/blob/master/ROADMAP.md`] },
];

export const SAFETY = [
  { icon: 'eye', title: 'Look before you restore', text: 'A dry run lists every file and app it would handle, and changes nothing.' },
  { icon: 'shield', title: 'Never overwrites', text: 'If a file is already there, Hermit skips it. Run it twice and the second run copies nothing.' },
  { icon: 'home', title: 'Stays in your home folder', text: 'Hermit checks every path on the drive and refuses to write anywhere else.' },
];

export const QUESTIONS = [
  {
    q: "Does Hermit copy my installed programs?",
    a: <>It saves the list, not the programs. On Debian and Ubuntu, <code>hermit restore DRIVE --install-packages</code> reinstalls that list on the new machine after you say yes.</>,
  },
  {
    q: "Will it overwrite files on my new laptop?",
    a: <>Never. A file that already exists is skipped. Run it with <code>--dry-run</code> first to see what would be copied and what would be skipped.</>,
  },
  {
    q: "What if my username is different?",
    a: <>That's fine. Paths are saved relative to your home folder, so your files go into the home folder of whoever runs the restore.</>,
  },
  {
    q: "Is the backup encrypted?",
    a: <>No, not yet. Treat the drive like a password. If it could be lost or stolen, use an encrypted drive, for example one set up with LUKS.</>,
  },
  {
    q: "Which drive format should I use?",
    a: <>A Linux format such as ext4 keeps permissions, dates and names. FAT32, exFAT and NTFS can't store Linux permissions, and Hermit warns you when it finds one.</>,
  },
  {
    q: "Can I open the backup without Hermit?",
    a: <>Yes. Open <code>hermit-backup/files/</code> on the drive in any file manager. They are ordinary copies.</>,
  },
  {
    q: "Do I need Hermit on the new machine?",
    a: <>To restore with one command, yes. Install it, plug in the drive, then run <code>hermit restore</code>. You can also copy the files out by hand.</>,
  },
  {
    q: "Does it work on Fedora, Arch or macOS?",
    a: <>Files work on Linux in general. Reinstalling apps only works with apt for now, so Debian and Ubuntu. macOS comes later.</>,
  },
];

export const FOOTER = [
  ['Product', [['Install', '#install'], ['How it works', '#how'], ['Film', '#film'], ['Real test', '#proof']]],
  ['Project', [['Code', GITHUB], ['Releases', `${GITHUB}/releases`], ['Roadmap', `${GITHUB}/blob/master/ROADMAP.md`]]],
  ['Help', [['Questions', '#faq'], ['Docs', `${GITHUB}/tree/master/docs`], ['Report a bug', `${GITHUB}/issues`]]],
];

// What install.sh prints
export const PRINTED = [
  'installed: hermit 0.2.0',
  'command:   ~/.local/bin/hermit',
  'code:      ~/.local/share/hermit',
  'next:      hermit --help',
  'docs:      github.com/ParanormalRave/Hermit',
].join('\n');

export const CRAB = [
  "                                      %%%.......%:%%",
  "                                   %%................%:%",
  "                                 %:.....................:%",
  "                                %..........................%",
  "                              %%............................:%",
  "                           %%.................................%",
  "                         %:....................................%",
  "             OOooO     OoooO..............::...::..............:%",
  "            Ooo%ooO   Oo@@oo.....:.....:...........:............%",
  "             O@ooo    :O%OoO....%....:..............::...........%",
  "               OO    %..OO......%....%....:.....%....:...........%",
  "               OO    %..O......%.........:.......%....%..........%",
  "                O    %.%O%%%%%%%%%...%....:::....%....%..........%",
  "                OOOOO%%OO%%%%%%%%%%:..%.........%:...::........::%",
  "    OO        OOOOOOOOOOOOOOOO%%%%%%....:.....:%.....%........::%",
  " OOOOOOOO    OOOOOOOOOOOOOOOOOOO%%%%%..............%:........:::%",
  "OOOOOOOOOO  OOOOOOOOOOOOOOOOOOOOOO%%%:%..........:..........:::%",
  "OOOOOOOOOO OOOOOOOOOOOOOOOOOOOOOOO%%%......................:::%",
  " OOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOO%%%....................::::%",
  "  OOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOO%%..................::::::%",
  "    OOOOOO  OOOOOOOOOOOOOOOOOOOOOO%................:::::::%",
  "             OOOOOOOOOOOOOOOOOOO%..............::::::::%%",
  "           OOOOOOOOOOOOOOOOOOOOO:%::::...::::::::::%%",
  "           OOOOO OOOOOOOOOO   OOO     %%%%%%%%%%",
  "            OOO OO      OO      OO",
  "               OOO      OO       OOO",
  "                        OO         O",
];
