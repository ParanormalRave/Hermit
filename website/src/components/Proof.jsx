// The real test between two servers, made from the terminal recordings
import Rise from './Rise.jsx';
import Video from './Video.jsx';

export default function Proof() {
  return (
    <section id="proof">
      <Rise as="h2">Tested from Frankfurt to New York.</Rise>
      <Rise as="p" className="lead">One file and one app, moved between two real Ubuntu servers. The terminal text is exactly what the servers printed.</Rise>
      <Video chip="Test" file="hermit-frankfurt-new-york.mp4" poster="proof.jpg" label="Hermit moves a file and an app between two servers" />
    </section>
  );
}
