import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

// base './' makes every link relative, so the build works on a domain, in a sub-folder or on GitHub Pages
export default defineConfig({
  base: './',
  plugins: [react()],
  build: { chunkSizeWarningLimit: 700 }, // three.js is big; it is a separate file that loads after the text
});
