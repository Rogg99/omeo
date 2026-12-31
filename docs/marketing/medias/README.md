# Médias de lancement (Cameroun)

> Pièces finies, produites à partir des textes de [02-videos.md](../02-videos.md) et [03-visuels.md](../03-visuels.md), avec des photos libres de Wikimedia Commons. Police : Nunito (licence OFL, [source/fonts/OFL.txt](source/fonts/OFL.txt)).

## Contenu

| Dossier | Pièces |
|---|---|
| [visuels/](visuels/) | Posts 1080 × 1350 : « Ce que contient ton plat » (ndolé, eru, en FR et EN), liste d'attente (FR, EN), « Vrai ou faux » plantain (2 images, carrousel), parrainage. Stories 1080 × 1920 : liste d'attente (FR, EN), Nouvel An, 20 mai, Black Friday. Bannières Google Play 1024 × 500 et 1500 × 500 |
| [affiches/](affiches/) | PDF A4 à 300 dpi (agrandissables en A3) avec QR code vers my-omeo.app : liste d'attente, salle de sport, pharmacie. Un aperçu JPG pour chacune |
| [offres/](offres/) | Offres Omeo Plus, en post 1080 × 1350 et en story 1080 × 1920, FR et EN : forfaits mensuel et annuel (`forfaits/`, téléphone en plein scan du ndolé CC0), promos de -5 % à -75 % puis gratuit, de couleur de plus en plus chaude, chacune avec un téléphone qui montre Omeo en train de scanner un vrai plat, kcal et macros tirés de `source/nutri.json` (`promos/`, crédit des photos CC BY-SA inscrit en bas de l'image ; pour la pub payante, préférer les paliers sur `ndole_3`, CC0 : -5 %, -25 %, -60 %), forfaits offerts 7 jours, 1 mois, 1 an (`cadeaux/`, téléphone et paquet cadeau). Régénérer : `py source/offres.py offres --code CODE --fin "31 janvier" --plafond 500`. Les prix (4,49 $ et 46,99 $, encore à confirmer) sont dans `PRICES`. Sans `--fin` et `--plafond`, la mention de promo reste générique : à compléter avant toute diffusion |
| `videos/` | MP4 H.264, 30 i/s, musique originale et voix off (EN), texte incrusté et sous-titres `.srt` : « Ce que contient ton plat » ndolé et eru (9:16, FR et EN, 18,5 s), « Vrai ou faux » plantain (9:16, FR, 14 s), lancement (9:16 et 16:9, FR et EN, 25,5 s). **Hors git** (environ 75 Mo) : régénérer avec `source/make.py` |

## Avant diffusion

1. **Valeurs nutritionnelles** : ndolé 788 kcal et 43 g de protéines, eru 691 kcal et 32 g, pour la portion entière de la fiche (455 g et 465 g, accompagnement compris). Elles sont calculées depuis le **catalogue de démo** (`api/seeds/demo`). Il faut les revérifier sur le catalogue réel (WAFCT) et régénérer les pièces si elles changent (`source/nutri.json`).
2. **QR codes** : ils mènent à `my-omeo.app` avec des paramètres UTM. Une fois les liens suivis créés dans l'admin, remplace-les par `/l/{slug}` dans `make.py`.
3. **Crédits** : les photos CC BY et CC BY-SA demandent de **citer l'auteur** dans la légende ou la description de la publication. Les visuels qui en dérivent sont sous la même licence (CC BY-SA). Pour la **publicité payante**, utilise de préférence les pièces tirées de la photo CC0 (`ndole_3`) ou de photos qu'Omeo possède.
4. Chaque pièce passe la validation de l'opérateur dans le studio, comme tout nouveau modèle.
5. **Voix anglaise de synthèse** : elle passe par `edge-tts`, un accès non officiel aux voix Microsoft. Pour une diffusion commerciale, régénère la même voix (`en-NG-EzinneNeural`) avec une clé **Azure Speech** (licence commerciale) ou remplace-la par un enregistrement.

## Son

- **Musique** : `source/music.py`, un groove afro-pop original à 104 BPM (kalimba, basse, congas, shaker), **synthétisé de zéro sans aucun échantillon**. Il appartient à Omeo et ne demande aucune licence. Une autre graine donne une variante : `python music.py groove.wav 32 12`.
- **Voix** :
  - **Anglais** : voix nigériane `en-NG-EzinneNeural`, la plus proche de l'anglais camerounais disponible en synthèse.
  - **Français** : aucune voix de synthèse à accent camerounais ou africain n'existe chez Microsoft. Les vidéos françaises ont donc **la musique seule** en attendant un enregistrement.
- **Mixage** : `source/sound.py`. La musique baisse automatiquement sous la voix, et le son est normalisé à −16 LUFS. Un fichier présent dans `voix/<langue>/<vidéo>/<n>.wav` (ou `.mp3`) **remplace** la voix de synthèse pour la phrase n.

### Texte à enregistrer par une voix camerounaise (français)

Ton chaleureux, souriant, rythme posé. Une phrase par fichier, sans blanc au début ni à la fin. Chaque durée est le maximum que la phrase peut occuper.

| Vidéo (dossier) | n | Texte | Durée max |
|---|---|---|---|
| `video-dish-truth_ndole_fr` | 1 | Ton ndolé, en vrai ? | 3 s |
| | 2 | Une photo. Omeo le reconnaît. | 3,8 s |
| | 3 | Sept cent quatre-vingt-huit calories. Quarante-trois grammes de protéines. | 7,3 s |
| | 4 | Scanne ton plat sur Omeo. Bientôt sur Android. | 3,8 s |
| `video-dish-truth_eru_fr` | 1 à 4 | Mêmes phrases, avec « eru », « six cent quatre-vingt-onze calories » et « trente-deux grammes de protéines » | idem |
| `video-launch_9x16_fr` et `_16x9_fr` (mêmes fichiers) | 1 | Ton ndolé, les autres applis ne le connaissent pas. | 3,4 s |
| | 2 | Omeo le reconnaît en une photo. | 3,4 s |
| | 3 | Tu vois ce que tu manges vraiment. | 3,4 s |
| | 4 | Sept cent quatre-vingt-huit calories. Quarante-trois grammes de protéines. | 4,4 s |
| | 5 | Pensée ici, pour nos plats. | 2,9 s |
| | 6 | Ndolé, eru, sauce d'arachide… | 2,9 s |
| | 7 | Omeo. Scanne. Comprends. Mange mieux. | 4,4 s |
| `video-true-false_plantain_fr` | 1 | Le plantain fait grossir. Vrai ou faux ? | 3,4 s |
| | 2 | Faux. Tout dépend de la portion et de la cuisson. | 6,4 s |
| | 3 | Teste tes connaissances dans Omeo. | 3,9 s |

Pistes pour la voix : un comédien ou une comédienne de Douala ou de Yaoundé (studio local ou plateforme de voix off), un micro-créateur partenaire, ou une voix clonée **avec l'accord écrit** de la personne (ElevenLabs, par exemple). Jamais de voix imitant une personne réelle sans accord.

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
python -m venv .venv && .venv/Scripts/pip install pillow segno numpy edge-tts
.venv/Scripts/python docs/marketing/medias/source/make.py docs/marketing/medias          # tout (ffmpeg requis pour les vidéos)
.venv/Scripts/python docs/marketing/medias/source/make.py docs/marketing/medias poster   # une famille seulement
.venv/Scripts/python docs/marketing/medias/source/music.py groove.wav 32                  # musique
.venv/Scripts/python docs/marketing/medias/source/sound.py docs/marketing/medias/videos groove.wav docs/marketing/medias/voix  # son
```

`source/fetch_commons.py` cherche d'autres photos libres (licences CC0, domaine public, CC BY, CC BY-SA) et écrit leurs crédits. Vérifie chaque photo à l'œil : la recherche « Poulet DG » a renvoyé des photos de guêpes, et les photos où l'on voit un visage sont écartées.
