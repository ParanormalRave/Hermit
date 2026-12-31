// The installer's own animation: the text and the rhythm of type_out in install.sh
// (a row of the crab every 20 ms, three letters every 12 ms), slowed down a little so it can be enjoyed.
import { useEffect, useRef, useState } from 'react';
import { CRAB, INSTALL, PRINTED } from '../content.jsx';
import CopyButton from './CopyButton.jsx';
import { Icon } from './Icon.jsx';
import Rise from './Rise.jsx';
import Window from './Window.jsx';

const SLOW = 2.6;
const KEY = 22; // ms for one typed letter
const NOTE_AT = INSTALL.length * KEY + 250;
const CRAB_AT = NOTE_AT + 450;
const TEXT_AT = CRAB_AT + 7 * 20 * SLOW;
const END = Math.max(CRAB_AT + CRAB.length * 20 * SLOW, TEXT_AT + PRINTED.length * 4 * SLOW) + 300;
const ART = CRAB.join('\n');
const calm = matchMedia('(prefers-reduced-motion: reduce)').matches;

// text that has not been printed yet stays in place, invisible, so nothing on the page jumps
const Printed = ({ text, n, caret }) => (
  <>
    {text.slice(0, n)}
    {caret && n < text.length && <i className="caret" />}
    <span className="off" aria-hidden="true">{text.slice(n)}</span>
  </>
);

export default function Terminal() {
  const box = useRef(null);
  const [run, setRun] = useState(0); // 0 waits, every play adds one
  const [time, setTime] = useState(calm ? END : 0);

  useEffect(() => {
    if (calm) return;
    const watch = new IntersectionObserver(
      ([entry]) => {
        if (!entry.isIntersecting) return;
        setRun(1);
        watch.disconnect();
      },
      { threshold: 0.3 },
    );
    watch.observe(box.current);
    return () => watch.disconnect();
  }, []);

  useEffect(() => {
    if (!run) return;
    const start = performance.now();
    let id = requestAnimationFrame(function frame(now) {
      setTime(Math.max(0, now - start));
      if (now - start < END) id = requestAnimationFrame(frame);
    });
    return () => cancelAnimationFrame(id);
  }, [run]);

  const rows = Math.max(0, Math.floor((time - CRAB_AT) / (20 * SLOW)));
  return (
    <section id="install">
      <Rise as="h2">One line, and it's installed.</Rise>
      <Rise as="p" className="lead">Paste it into your terminal. This is what the installer really prints, crab included.</Rise>
      <Window chip="Terminal" title="rave@old-laptop: ~" cut>
        <div className="term" ref={box}>
          <p className="prompt"><b>rave@old-laptop</b>:~$ <Printed text={INSTALL} n={Math.floor(time / KEY)} caret /></p>
          <p id="note" className={time < NOTE_AT ? 'off' : ''}>[hermit-install] downloading Hermit into ~/.local/share/hermit</p>
          <div className="panel">
            <pre id="crab" aria-label="A hermit crab drawn with letters"><Printed text={ART} n={CRAB.slice(0, rows).join('\n').length} /></pre>
            <pre id="facts"><Printed text={PRINTED} n={Math.max(0, Math.floor((time - TEXT_AT) / (12 * SLOW)) * 3)} /></pre>
          </div>
        </div>
        <div className="float">
          <button className="btn" type="button" onClick={() => setRun((n) => n + 1)}>Play again</button>
          <CopyButton className="btn" label="Copy"><i className="ball"><Icon name="copy" /></i></CopyButton>
        </div>
      </Window>
    </section>
  );
}
