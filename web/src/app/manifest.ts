import type { MetadataRoute } from "next";

/** Manifeste web : nom, icônes et couleurs (aperçus mobiles, ajout à l'écran d'accueil). */
export default function manifest(): MetadataRoute.Manifest {
  return {
    name: "Omeo",
    short_name: "Omeo",
    description: "Scanne. Comprends. Mange mieux.",
    start_url: "/",
    display: "standalone",
    background_color: "#fbf8f2",
    theme_color: "#fbf8f2",
    categories: ["health", "food", "fitness", "lifestyle"],
    icons: [
      { src: "/icon.svg", sizes: "any", type: "image/svg+xml" },
      { src: "/apple-icon.png", sizes: "180x180", type: "image/png" },
    ],
  };
}
