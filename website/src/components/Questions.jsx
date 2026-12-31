import { QUESTIONS } from '../content.jsx';
import Rise from './Rise.jsx';

export default function Questions() {
  return (
    <section id="faq">
      <Rise as="h2">Previously asked questions</Rise>
      <div className="asks">
        {QUESTIONS.map(({ q, a }, i) => (
          <Rise delay={(i % 4) * 0.09} key={q}>
            <details open={i === 0}><summary>{q}</summary><p>{a}</p></details>
          </Rise>
        ))}
      </div>
    </section>
  );
}
