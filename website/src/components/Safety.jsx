import { SAFETY } from '../content.jsx';
import { AppTile, Icon } from './Icon.jsx';
import Rise from './Rise.jsx';

export default function Safety() {
  return (
    <section className="grey" id="safety">
      <Rise as="p" className="badge outline">Safe on a new machine</Rise>
      <Rise as="h2">It won't touch what<br />you didn't ask it to.</Rise>
      <Rise as="p" className="lead">Your new laptop is still yours. Hermit looks first, shows you its plan, and waits.</Rise>
      <div className="split">
        <Rise className="card box">
          <div className="pic five">
            <div className="pour">{['git', 'vlc', 'neovim', 'blender', 'python3', 'inkscape'].map((name) => <AppTile key={name} name={name} />)}</div>
            <svg viewBox="0 0 320 190" aria-hidden="true">
              <path d="M52 62 8 100l60 22 34-44zM268 62l44 38-60 22-34-44z" />
              <path d="M74 60h172v52H74z" />
              <path d="M58 90h204v92H58z" />
              <path d="M58 90h204l-8 22H66z" />
            </svg>
          </div>
        </Rise>
        <ul className="points">
          {SAFETY.map(({ icon, title, text }, i) => (
            <Rise as="li" delay={i * 0.09} key={title}><Icon name={icon} /><div><h3>{title}</h3><p>{text}</p></div></Rise>
          ))}
        </ul>
      </div>
    </section>
  );
}
