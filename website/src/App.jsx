// The page, top to bottom. Each section is one file in components/, and the longer lists of text are in content.jsx.
import Hero from './components/Hero.jsx';
import Marquee from './components/Marquee.jsx';
import Terminal from './components/Terminal.jsx';
import HowItWorks from './components/HowItWorks.jsx';
import Film from './components/Film.jsx';
import Proof from './components/Proof.jsx';
import Versions from './components/Versions.jsx';
import Safety from './components/Safety.jsx';
import Questions from './components/Questions.jsx';
import LastCall from './components/LastCall.jsx';
import Footer from './components/Footer.jsx';

export default function App() {
  return (
    <>
      <a className="skip" href="#install">Skip to the content</a>
      <main className="page">
        <Hero />
        <Marquee />
        <Terminal />
        <HowItWorks />
        <Film />
        <Proof />
        <Versions />
        <Safety />
        <Questions />
        <LastCall />
        <Footer />
      </main>
    </>
  );
}
