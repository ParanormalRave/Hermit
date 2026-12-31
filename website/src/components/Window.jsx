// The grey backdrop and the window frame, used by the terminal and the films
import Rise from './Rise.jsx';

export default function Window({ chip, title, cut = false, children }) {
  return (
    <Rise className="desk">
      <div className={`window ${cut ? 'cut' : ''}`}>
        <div className="tools"><span className="chip">{chip}</span><span>{title}</span><i className="dot" /></div>
        {children}
      </div>
    </Rise>
  );
}
