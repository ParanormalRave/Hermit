// Wraps anything that should rise in when it is reached: <Rise as="li" className="card" delay={0.1}>
import { useEffect, useRef, useState } from 'react';

export default function Rise({ as: Tag = 'div', className = '', delay = 0.05, children, ...rest }) {
  const ref = useRef(null);
  const [seen, setSeen] = useState(false);
  useEffect(() => {
    const watch = new IntersectionObserver(
      ([entry]) => {
        if (!entry.isIntersecting) return;
        setSeen(true);
        watch.disconnect();
      },
      { rootMargin: '0px 0px -8% 0px' },
    );
    watch.observe(ref.current);
    return () => watch.disconnect();
  }, []);
  return (
    <Tag ref={ref} className={`rise ${seen ? 'in' : ''} ${className}`} style={{ '--d': `${delay}s` }} {...rest}>
      {children}
    </Tag>
  );
}
