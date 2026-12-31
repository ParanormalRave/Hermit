// The headline and the drive. The 3D part loads after the text, so the page shows at once.
import { useEffect, useRef } from 'react';
import { GITHUB, INSTALL, LABELS } from '../content.jsx';
import CopyButton from './CopyButton.jsx';
import { Icon, Mark } from './Icon.jsx';

export default function Hero() {
  const track = useRef(null);
  useEffect(() => {
    let stop = () => {};
    let gone = false;
    import('../three/scene.js')
      .then(({ startScene }) => {
        if (!gone) stop = startScene(track.current);
      })
      .catch(() => {}); // the picture of the drive stays
    return () => {
      gone = true;
      stop();
    };
  }, []);

  return (
    <div className="track" id="top" ref={track}>
      <section className="hero" aria-label="Hermit">
        <a className="logo" href="#top"><Mark />Hermit</a>
        <div className="words">
          <p className="badge fade"><i />Version 0.2 is out</p>
          <h1>Same you, new shell.<br />Wherever you move.</h1>
          <p className="sub fade">Hermit packs your files and your list of apps onto a drive, then maps them back onto your new Linux machine.</p>
          <div className="bar fade">
            <span className="chip">Install</span>
            <code tabIndex={0}>{INSTALL}</code>
            <CopyButton className="round"><Icon name="copy" /></CopyButton>
          </div>
          <div className="row fade">
            <a className="btn dark" href="#film">Watch the film</a>
            <a className="btn" href={GITHUB}>See the code <b aria-hidden="true">›</b></a>
          </div>
        </div>
        <div className="stage">
          <canvas role="img" aria-label="A USB drive that opens to show its parts" />
          <img className="fallback" src="./media/drive.webp" width="1000" height="1000" alt="" />
        </div>
        <svg id="lines" aria-hidden="true" />
        <ul className="labels" aria-label="What is on the drive">
          {LABELS.map(({ icon, name, text }) => (
            <li key={name}><Icon name={icon} /><div><b>{name}</b><span>{text}</span></div></li>
          ))}
        </ul>
      </section>
    </div>
  );
}
