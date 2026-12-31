# Hermit website

React and Vite.

```bash
cd website
npm install      # once
npm run dev      # work on it: open the address it prints
npm run build    # makes dist/, the finished site
npm run preview  # look at the finished site
```

| Where | What |
|---|---|
| `src/content.jsx` | Links, facts, versions, questions and footer text |
| `src/components/` | One file for each section, in the order of `src/App.jsx` |
| `src/style.css` | Colours and sizes are in the first block, `:root` |
| `src/three/` | The 3D drive: `drive.js` is the model, `scene.js` moves it as you scroll |
| `public/media/` | Film, pictures, logo |

To deploy on Vercel, import the repository and set **Root Directory** to `website`. Vercel finds Vite by itself.

Fonts: Manrope and JetBrains Mono, both under the SIL Open Font License (`src/fonts`).
