import { FACTS } from '../content.jsx';
import { Icon } from './Icon.jsx';

const Row = (props) => (
  <ul {...props}>{FACTS.map(([icon, text]) => <li key={text}><Icon name={icon} />{text}</li>)}</ul>
);

// two copies side by side, so the line never runs out
export default function Marquee() {
  return <div className="marquee"><Row /><Row aria-hidden="true" /></div>;
}
