import { FOOTER } from '../content.jsx';
import { Mark } from './Icon.jsx';

export default function Footer() {
  return (
    <footer>
      <div className="cols">
        <div><a className="logo" href="#top"><Mark />Hermit</a><p>Your files and apps, mapped onto your next Linux machine.</p></div>
        {FOOTER.map(([title, links]) => (
          <nav aria-label={title} key={title}>
            <h3>{title}</h3>
            {links.map(([text, href]) => <a href={href} key={text}>{text}</a>)}
          </nav>
        ))}
      </div>
      <div className="last"><p>Made by <a href="https://github.com/ParanormalRave">ParanormalRave</a>. MIT licence.</p></div>
    </footer>
  );
}
