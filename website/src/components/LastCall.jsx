import { GITHUB } from '../content.jsx';
import CopyButton from './CopyButton.jsx';

export default function LastCall() {
  return (
    <section className="end">
      <div className="call">
        <i /><i /><i /><i />
        <h2>Ready to move?</h2>
        <p>Install Hermit on the old laptop, plug in a drive, and pack.</p>
        <div className="row">
          <CopyButton className="btn dark" label="Copy the install command" />
          <a className="btn" href={GITHUB}>See the code <b aria-hidden="true">›</b></a>
        </div>
      </div>
    </section>
  );
}
