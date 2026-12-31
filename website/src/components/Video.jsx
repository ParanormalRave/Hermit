// A film that plays silently while it is on screen. The button starts it again with sound.
import { useEffect, useRef, useState } from 'react';
import { Icon } from './Icon.jsx';
import Window from './Window.jsx';

export default function Video({ chip, file, poster, label }) {
  const video = useRef(null);
  const [sound, setSound] = useState(false);

  useEffect(() => {
    const quiet = matchMedia('(prefers-reduced-motion: reduce)').matches || navigator.connection?.saveData;
    const watch = new IntersectionObserver(
      ([entry]) => {
        if (!entry.isIntersecting) video.current.pause();
        else if (!quiet && !sound) video.current.play().catch(() => {});
      },
      { threshold: 0.35 },
    );
    watch.observe(video.current);
    return () => watch.disconnect();
  }, [sound]);

  const playWithSound = () => {
    setSound(true);
    video.current.muted = false;
    video.current.currentTime = 0;
    video.current.play().catch(() => {});
    video.current.focus();
  };

  return (
    <Window chip={chip} title={file}>
      <video ref={video} src={`./media/${file}`} poster={`./media/${poster}`} width="1280" height="720"
        muted={!sound} loop={!sound} controls={sound} playsInline preload="none" aria-label={label} />
      {!sound && (
        <div className="float">
          <button className="btn" type="button" onClick={playWithSound}><span>Play with sound</span><i className="ball"><Icon name="play" /></i></button>
        </div>
      )}
    </Window>
  );
}
