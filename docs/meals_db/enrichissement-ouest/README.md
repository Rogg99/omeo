# Plats d'Afrique de l'Ouest, du Nord, de l'Est et australe

Même principe que `../enrichissement/` (Afrique centrale) : 50 plats par pays, grammes crus pour une portion adulte, kcal et macronutriments calculés depuis les tables officielles.

| Classeur | Pays | Plats | Fichiers de plats |
|---|---|---|---|
| `Plats-Afrique-ouest.xlsx` | 16 | 800 | `dishes_sahel.py`, `dishes_golfe.py`, `dishes_atlantique.py`, `dishes_cotes.py` |
| `Plats-Afrique-nord.xlsx` | 6 | 300 | `dishes_nord.py` |
| `Plats-Afrique-est.xlsx` | 14 | 700 | `dishes_est_corne.py`, `dishes_est_grands_lacs.py`, `dishes_est_iles.py` |
| `Plats-Afrique-australe.xlsx` | 10 | 500 | `dishes_australe_sud.py`, `dishes_australe_nord.py` |

- `vocab_ouest.py` : ingrédient → aliment, FAO WAFCT 2019 prioritaire, CIFOR 2023 en repli.
- `vocab_afrique.py` : ajoute les aliments du Nord, de l'Est et austraux. Seules ces deux tables sont dans le dépôt : hors Afrique de l'Ouest et centrale, beaucoup d'aliments sont « approchés » (~). Une table régionale (Kenya KFCT 2018, Tanzanie, SAFOODS, Maroc) affinerait les valeurs.
- `build_region.py` : écrit un classeur par région (feuilles Lisez-moi, Plats, Croisement tables, Ingrédients, Sources).

Régénérer (depuis `docs/meals_db`, openpyxl requis) :

```bash
python -I enrichissement-ouest/build_region.py <ouest|nord|est|australe> wafct2019.csv fctcb2023.csv Plats-Afrique-<région>.xlsx
```
