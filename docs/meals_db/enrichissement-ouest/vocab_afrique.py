"""Vocabulaire étendu pour l'Afrique du Nord, de l'Est et australe.

Reprend vocab_ouest.V (WAFCT 2019 prioritaire, CIFOR 2023 en repli) et ajoute les aliments propres à ces régions.
Seules ces deux tables sont dans le dépôt : les aliments nord-africains, est-africains et austraux sont donc souvent
« approchés » (~). Une table régionale (Kenya KFCT 2018, Tanzanie TFCT, Afrique du Sud SAFOODS, Maroc) affinerait le calcul.
"""

import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from vocab_ouest import V as V_OUEST  # noqa: E402

EXTRA = {
    # céréales
    "teff": ("w:01_184", "teff"),
    "avoine": ("w:01_101", "flocons d'avoine"),
    "orge": ("w:01_074~", "orge (≈ blé entier)"),
    "ble_concasse": ("w:01_074", "blé entier concassé (frik, bulgur, freekeh)"),
    "vermicelle": ("w:01_052~", "vermicelles, cheveux d'ange (≈ pâtes sèches)"),
    "feuilles_brick": ("w:01_043~", "feuilles de brick / malsouqa (≈ farine de blé)"),
    "mealie_meal": ("w:01_080", "farine de maïs blanc (pap, ugali, nshima, sadza)"),
    "samp": ("w:01_094", "maïs blanc concassé décortiqué (samp)"),
    # légumineuses, oléagineux, fruits secs
    "feve": ("w:03_024", "fèves sèches (ful)"),
    "feve_fraiche": ("w:03_024~", "fèves fraîches (≈ fèves sèches)"),
    "pois_angole": ("c:80080", "pois d'Angole (pigeon pea, ambrevade)"),
    "pois_casses": ("c:8009", "pois cassés"),
    "amande": ("w:06_005~", "amandes (≈ amande de coco séchée, à confirmer)"),
    "noix": ("w:06_005~", "noix, pistaches (≈ amande de coco séchée, à confirmer)"),
    "raisin_sec": ("w:05_033~", "raisins secs (≈ figue sèche)"),
    "figue_seche": ("w:05_033", "figue sèche"),
    "figue": ("w:05_032", "figue fraîche"),
    "grenade": ("w:05_041", "grenade"),
    "pomme": ("w:05_026", "pomme"),
    "raisin": ("w:05_051", "raisin frais"),
    "olive": (None, "olives"),
    "tahini": ("w:06_039~", "tahini (≈ graines de sésame)"),
    # légumes
    "navet": ("w:04_068", "navet"),
    "courgette": ("w:04_051~", "courgette (≈ courge)"),
    "betterave": (None, "betterave"),
    "persil_w": ("w:04_045", "persil, coriandre fraîche"),
    "sukuma": ("w:04_131~", "chou frisé / sukuma wiki (≈ légumes-feuilles verts)"),
    "brede": ("w:04_131", "brèdes, morogo, legumes-feuilles verts"),
    "molokhia": ("w:04_038", "corète (mloukhiya)"),
    "artichaut": (None, "artichaut"),
    "citron_confit": ("w:05_014~", "citron confit (≈ citron)"),
    "harissa": ("w:04_046~", "harissa (≈ piment frais)"),
    "berbere": ("w:13_006~", "berbéré, mitmita (≈ piment rouge séché)"),
    "ras_hanout": (None, "ras el-hanout, épices mélangées"),
    "coriandre_graines": (None, "coriandre, carvi en graines"),
    "safran": (None, "safran, curcuma"),
    "eau_fleur": (None, "eau de fleur d'oranger, eau de rose"),
    # viandes, poissons
    "chameau_v": ("w:07_064", "viande de chameau"),
    "autruche": ("w:07_067", "viande d'autruche"),
    "lapin": ("w:07_007", "lapin"),
    "canard": ("c:70050", "canard"),
    "dinde": ("w:07_070~", "dinde (≈ pintade)"),
    "boerewors": ("w:07_014~", "boerewors, saucisse de bœuf (≈ bœuf gras)"),
    "merguez": ("w:07_004~", "merguez (≈ agneau mi-gras)"),
    "biltong": ("w:07_017", "biltong (viande séchée)"),
    "mopane": ("w:07_056", "chenilles mopane"),
    "kapenta": ("c:120110", "kapenta, dagaa, omena (petits poissons séchés)"),
    "poisson_lac": ("w:09_041", "poisson du lac (tilapia, nile perch, chambo)"),
    "oeuf_cane": ("w:08_009", "œuf de cane"),
    # laitages, boissons
    "ayib": ("w:10_028", "fromage frais (ayib, jben)"),
    "smen": ("w:11_015~", "smen, niter kibbeh, ghee épicé (≈ beurre clarifié)"),
    "lait_ferm": ("w:10_022", "lait fermenté (lben, mursik, amasi, maas)"),
    "chai": ("w:12_008", "thé infusé"),
    "the_lait": ("w:10_001", "lait du thé au lait (chai)"),
    "cafe_w": ("w:12_005", "café"),
    "sorgho_biere": ("w:12_004", "bière de sorgho (umqombothi, chibuku, tella)"),
    "tej": ("w:12_006~", "tej, hydromel (≈ vin de palme)"),
    "rhum": ("c:10007~", "rhum, alcool fort"),
    "vin": (None, "vin"),
    "soda": (None, "boisson gazeuse"),
    "datte_sirop": ("w:05_031~", "sirop de dattes / rob (≈ dattes)"),
    "sucre_glace": ("w:13_002", "sucre"),
}

V = {**V_OUEST, **EXTRA}
