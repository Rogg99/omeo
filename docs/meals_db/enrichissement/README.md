# Enrichissement de Plats-Afrique-centrale.xlsx

- `dishes.py` : composition de chacun des 400 plats (grammes crus pour une portion adulte), priorité, confiance, autres noms, sources.
- `vocab.py` : chaque ingrédient → aliment des tables officielles (`c:` CIFOR 2023 en priorité, `w:` FAO WAFCT 2019 en repli ; `~` = approché, `None` = absent).
- `build.py` : écrit les colonnes d'enrichissement et les feuilles « Croisement tables », « Ingrédients », « Sources » et « Lisez-moi ».

Régénérer, en partant d'une copie du classeur avec ses 4 colonnes d'origine (le script ajoute ses colonnes après la dernière) :

```bash
python -I build.py <classeur_origine.xlsx> ../fctcb2023.csv ../wafct2019.csv ../Plats-Afrique-centrale.xlsx
```

Nécessite `openpyxl`. Contrôle intégré : Koki ≈ 135 kcal/100 g (mesuré par Ponka et al. 2016 : 135,2).
