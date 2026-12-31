import { VERSIONS } from '../content.jsx';
import CopyButton from './CopyButton.jsx';
import Rise from './Rise.jsx';

export default function Versions() {
  return (
    <section id="versions">
      <Rise as="h2">Pick up where it is today</Rise>
      <Rise as="p" className="lead">Every version is free. After 0.3 comes a fix for old paths under a new username, then encrypted backups, then 1.0.</Rise>
      <ul className="plans">
        {VERSIONS.map(({ number, name, now, points, link }, i) => (
          <Rise as="li" className={`plan ${now ? 'now' : ''}`} delay={i * 0.09} key={number}>
            <strong>{number}</strong>
            <h3>{name}</h3>
            <ul>{points.map((point) => <li key={point}>{point}</li>)}</ul>
            {link ? <a className="btn" href={link[1]}>{link[0]}</a> : <CopyButton className="btn dark" label="Copy the install command" />}
          </Rise>
        ))}
      </ul>
    </section>
  );
}
