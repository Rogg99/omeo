# Médias de lancement (Cameroun)

> Pièces finies, produites à partir des textes de [02-videos.md](../02-videos.md) et [03-visuels.md](../03-visuels.md), avec des photos libres de Wikimedia Commons. Police : Nunito (licence OFL, [source/fonts/OFL.txt](source/fonts/OFL.txt)).

## Contenu

| Dossier | Pièces |
|---|---|
| [visuels/](visuels/) | Posts 1080 × 1350 : « Ce que contient ton plat » (ndolé, eru, en FR et EN), liste d'attente (FR, EN), « Vrai ou faux » plantain (2 images, carrousel), parrainage. Stories 1080 × 1920 : liste d'attente (FR, EN), Nouvel An, 20 mai, Black Friday. Bannières Google Play 1024 × 500 et 1500 × 500 |
| [affiches/](affiches/) | PDF A4 à 300 dpi (agrandissables en A3) avec QR code vers my-omeo.app : liste d'attente, salle de sport, pharmacie. Un aperçu JPG pour chacune |
| `videos/` | MP4 H.264, 30 i/s, sans son, texte incrusté et sous-titres `.srt` : « Ce que contient ton plat » ndolé et eru (9:16, FR et EN, 18,5 s), « Vrai ou faux » plantain (9:16, FR, 14 s), lancement (9:16 et 16:9, FR et EN, 25,5 s). **Hors git** (environ 75 Mo) : régénérer avec `source/make.py` |

## Avant diffusion

1. **Valeurs nutritionnelles** : ndolé 788 kcal et 43 g de protéines, eru 691 kcal et 32 g, pour la portion entière de la fiche (455 g et 465 g, accompagnement compris). Elles sont calculées depuis le **catalogue de démo** (`api/seeds/demo`). Il faut les revérifier sur le catalogue réel (WAFCT) et régénérer les pièces si elles changent (`source/nutri.json`).
2. **QR codes** : ils mènent à `my-omeo.app` avec des paramètres UTM. Une fois les liens suivis créés dans l'admin, remplace-les par `/l/{slug}` dans `make.py`.
3. **Crédits** : les photos CC BY et CC BY-SA demandent de **citer l'auteur** dans la légende ou la description de la publication. Les visuels qui en dérivent sont sous la même licence (CC BY-SA). Pour la **publicité payante**, utilise de préférence les pièces tirées de la photo CC0 (`ndole_3`) ou de photos qu'Omeo possède.
4. Chaque pièce passe la validation de l'opérateur dans le studio, comme tout nouveau modèle.
5. Vidéos sans musique ni voix : ajouter une musique libre de droits avec `render_music_key` ou au montage.

## Crédits des photos

| Fichier | Œuvre | Auteur | Licence | Pièces |
|---|---|---|---|---|
| `ndole_3.jpg` | [Ndole.jpg](https://commons.wikimedia.org/wiki/File:Ndole.jpg) | Adesolive | CC0 | Post et vidéo ndolé, bannières, affiche liste d'attente, Nouvel An, lancement |
| `ndole_4.jpg` | [Ndole and Ripe Plantains.jpg](https://commons.wikimedia.org/wiki/File:Ndole_and_Ripe_Plantains.jpg) | Giftcup | CC BY-SA 4.0 | Post liste d'attente, lancement |
| `eru_2.jpg` | [Eru traditionnel.jpg](https://commons.wikimedia.org/wiki/File:Eru_traditionnel.jpg) | Étienne Talla | CC BY-SA 4.0 | Post et vidéo eru, story liste d'attente, affiche salle, lancement |
| `eru_4.jpg` | [Garri and Eru.jpg](https://commons.wikimedia.org/wiki/File:Garri_and_Eru.jpg) | Giftcup | CC BY-SA 4.0 | Parrainage, affiche pharmacie |
| `baton_manioc_1.jpg` | [Baton de manioc du Village.jpg](https://commons.wikimedia.org/wiki/File:Baton_de_manioc_du_Village.jpg) | Minette Lontsie | CC BY-SA 4.0 | Story 20 mai, lancement |
| `plantain_2.jpg` | [African Fried Rice with Fried Plantain and Beef.jpg](https://commons.wikimedia.org/wiki/File:African_Fried_Rice_with_Fried_Plantain_and_Beef.jpg) | Globalgab | CC BY-SA 4.0 | « Vrai ou faux » (post et vidéo) |
| `sauce_arachide_1.jpg` | [African Peanut Soup.jpg](https://commons.wikimedia.org/wiki/File:African_Peanut_Soup.jpg) | Wesley Fryer | CC BY 2.0 | Black Friday, lancement |

Mention type pour une légende : « Photo : Étienne Talla, CC BY-SA 4.0, via Wikimedia Commons. »

## Régénérer

```sh
python -m venv .venv && .venv/Scripts/pip install pillow segno
.venv/Scripts/python docs/marketing/medias/source/make.py docs/marketing/medias          # tout (ffmpeg requis pour les vidéos)
.venv/Scripts/python docs/marketing/medias/source/make.py docs/marketing/medias poster   # une famille seulement
```

`source/fetch_commons.py` cherche d'autres photos libres (licences CC0, domaine public, CC BY, CC BY-SA) et écrit leurs crédits. Vérifie chaque photo à l'œil : la recherche « Poulet DG » a renvoyé des photos de guêpes, et les photos où l'on voit un visage sont écartées.
