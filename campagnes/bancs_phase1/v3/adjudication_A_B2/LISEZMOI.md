# L'adjudication à l'aveugle des désaccords entre A et B2 (29/11)

- **Ce qui a été adjugé :** les 161 désaccords entre l'annotation A (en dossier partagé) et l'annotation B2 (isolée) de
  trois familles (`comparaisons_isolees/*.A_B2.json`).
- **Qui :** un auditeur sémantique, à l'aveugle. L'ordre X/Y est tiré au hasard avec la graine 20261129, et la clé
  (`cle_X_Y.json`) ne lui a pas été montrée.
- **Ce qu'il a lu :** seulement `entree.json`, le guide, les fondements et le § 3.13 des décisions du 29/11. Le contrôle
  d'isolation, fait sur sa transcription, ne trouve aucun accès hors de son dossier.
- **Les fichiers :** `adjudication.json` (les verdicts en X/Y) et `synthese.md` (sa synthèse).

**Une fois l'anonymat levé :**

| famille | A juste | B2 juste | aucune | dépend des noms propres |
|---|---|---|---|---|
| reference_quantification | 18 | 23 | 0 | 11 |
| espace_partie_temps | 9 | 50 | 0 | 4 |
| modalite_negation_contextes | 25 | 8 | 1 | 12 |
| total | 52 | 81 | 1 | 27 |

**Les causes :**
- 42 désaccords tombent en faveur de B2 au titre d'une règle du 29/11 (D1, D3 ou D4) que A ne suivait pas, parce qu'il lui
  était antérieur ;
- 35 tombent en faveur de A par une lacune du guide, que B2 a comblée autrement ;
- 35 sont des écarts mineurs ;
- 27 dépendent de la question des noms propres ;
- les vraies erreurs sont rares : 5 de A et 1 de B2.

**Aucune référence n'est modifiée par cette adjudication.** La réadjudication des références attend la décision sur les noms
propres.
