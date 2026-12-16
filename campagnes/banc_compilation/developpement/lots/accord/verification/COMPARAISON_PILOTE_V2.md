# Contrôle : le script redonne les chiffres du pilote v2 (C, D)

Option de compatibilité v2 (`indexer(..., compat_v2=True)` : schéma `fiche-banc-definitions/2`), mêmes briques `V2.mesurer_v2` et `V2.rendre_md_v2`, exclusions par défaut du script v2 (`47D8(PLANE)|en, 98B(HYPERIDES)68|fr`), comparaison v1 / v2 comprise (fiches A, B, `resultats_accord.json`). Référence : `pilote/accord_v2/resultats_accord_v2.json` et `RESULTATS_ACCORD_V2.md`.

**Résultat : IDENTIQUE.** Clés comparées (hors `meta`) : 11 ; différences : 0 ; rapport MD recalculé identique au publié : oui.

| mesure | recalculé | publié |
|---|---|---|
| κ fonction avec D8 | 0,967 | 0,967 |
| IC 95 % avec D8 | [0,918 ; 1,000] | [0,918 ; 1,000] |
| κ fonction sans D8 | 0,961 | 0,961 |
| IC 95 % sans D8 | [0,900 ; 1,000] | [0,900 ; 1,000] |
| κ représentabilité (1re lecture) | 1,000 | 1,000 |
| κ ambiguïté | 1,000 | 1,000 |
| Φ identique (sans marque) | 32 | 32 |
| constructions non appariées (C, D) | 0, 0 | 0, 0 |

Différences par clé : aucune.

