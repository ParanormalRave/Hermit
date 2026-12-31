// Four cards, each with a small picture
import { AppTile, Icon, Mark } from './Icon.jsx';
import Rise from './Rise.jsx';

const Pack = () => (
  <div className="pic one">
    <span className="tag t1">One command</span>
    <svg className="doodle a" viewBox="0 0 70 40" aria-hidden="true"><path d="M66 6C40 2 14 8 8 32M2 24l6 9 9-6" /></svg>
    <div className="dock"><Icon name="folder" /><Icon name="photo" /><Icon name="music" /><code>hermit backup</code></div>
    <svg className="doodle b" viewBox="0 0 80 44" aria-hidden="true"><path d="M4 34c14 10 30-2 24-14s-18 2-8 10 34 2 48-20M58 8l11 1-1 11" /></svg>
  </div>
);

const Move = () => (
  <div className="pic two">
    {[['folder', 'Documents', 86], ['photo', 'Pictures', 64], ['list', 'Your list of apps', 92]].map(([icon, name, width]) => (
      <div className="line" key={name}><Icon name={icon} /><div><b>{name}</b><i style={{ '--w': `${width}%` }} /></div></div>
    ))}
  </div>
);

const Unpack = () => (
  <div className="pic three">
    <div className="fan">{['git', 'neovim', 'vlc', 'zsh'].map((name) => <AppTile key={name} name={name} />)}</div>
    <svg className="pit" viewBox="0 0 300 150" preserveAspectRatio="none" aria-hidden="true">
      <defs><linearGradient id="pg" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stopColor="#2c2c2e" /><stop offset=".95" stopColor="#ebebeb" /></linearGradient></defs>
      <path d="M14 22c22-20 250-20 272 0-8 34-30 40-26 128H40C44 62 22 56 14 22z" />
      <path d="M30 24c22-14 218-14 240 0-12 12-22 30-40 24-14-5-20 8-36 4-18-5-28 10-48 4-16-5-28 6-44 0-22 6-46-10-72-32z" />
    </svg>
  </div>
);

const Careful = () => (
  <div className="pic four">
    <span className="ring r1"><i /></span><span className="ring r2"><i /></span>
    <span className="hub"><Mark /></span>
    <span className="tag t2">Dry run</span><span className="tag t3">Asks first</span>
  </div>
);

const CARDS = [
  { Picture: Pack, title: 'Pack the old laptop', text: 'Copies your six main folders to the drive, and saves the names of the apps you installed.' },
  { Picture: Move, title: 'Move the drive', text: 'Everything is a plain copy. Open the drive on any Linux machine and your files are right there.' },
  { Picture: Unpack, title: 'Unpack on the new one', text: 'One command maps your files back to where they belong. Say yes, and your apps install themselves too.' },
  { Picture: Careful, title: 'Nothing happens by surprise', text: <>Add <code>--dry-run</code> to see the whole plan first. Nothing installs until you type <code>y</code>.</> },
];

export default function HowItWorks() {
  return (
    <section className="grey" id="how">
      <Rise as="h2">Your files. Your apps.<br />Wherever you move.</Rise>
      <ul className="cards">
        {CARDS.map(({ Picture, title, text }, i) => (
          <Rise as="li" className="card" delay={i * 0.09} key={title}><Picture /><h3>{title}</h3><p>{text}</p></Rise>
        ))}
      </ul>
    </section>
  );
}
