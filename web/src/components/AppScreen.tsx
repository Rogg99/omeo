import Image from "next/image";

/** Écrans de l'app, photographiés depuis previews/mobile par scripts/capture-app-screens.mjs. */
export type ScreenName = "home" | "photo" | "portions" | "journal" | "progress" | "sport" | "balance" | "challenge";

type AppScreenProps = { name: ScreenName; sizes: string; priority?: boolean; className?: string };

/** Un écran de l'app dans un cadre de téléphone. Décoratif : le texte voisin dit ce qu'il montre. */
export function AppScreen({ name, sizes, priority = false, className }: AppScreenProps) {
  return (
    <div className={`dev${className ? ` ${className}` : ""}`}>
      <Image src={`/screens/${name}.webp`} alt="" width={600} height={1340} sizes={sizes} priority={priority} />
    </div>
  );
}
