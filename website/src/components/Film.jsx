// The launch film
import Rise from './Rise.jsx';
import Video from './Video.jsx';

export default function Film() {
  return (
    <section id="film">
      <Rise as="h2">From one laptop to another.</Rise>
      <Rise as="p" className="lead">The whole move, start to finish, in 45 seconds.</Rise>
      <Video chip="Film" file="hermit-launch.mp4" poster="launch.jpg" label="Hermit launch film" />
    </section>
  );
}
