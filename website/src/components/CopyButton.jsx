// Copies the install command, and says so.
import { useEffect, useState } from 'react';
import { INSTALL } from '../content.jsx';

export default function CopyButton({ className, label, children }) {
  const [state, setState] = useState('');
  useEffect(() => {
    if (!state) return;
    const back = setTimeout(() => setState(''), 1800);
    return () => clearTimeout(back);
  }, [state]);

  const copy = async () => {
    try {
      await navigator.clipboard.writeText(INSTALL);
      setState('Copied');
    } catch {
      // no clipboard access: select the command in the hero so it can be copied by hand
      getSelection().selectAllChildren(document.querySelector('.bar code'));
      setState('Selected at the top');
    }
  };
  return (
    <button className={className} type="button" onClick={copy} aria-label={label ? undefined : state || 'Copy the install command'}>
      {label && <span>{state || label}</span>}
      {children}
    </button>
  );
}
