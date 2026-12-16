# Référence v3.1 des familles rq, ep et mn (06/12/2026)

- **Version :** v3.1, du 6 décembre 2026.
- **Familles :**
  - `reference_quantification` : 183 éléments (cas et variantes) ;
  - `espace_partie_temps` : 171 éléments ;
  - `modalite_negation_contextes` : 149 éléments.
- **Établie par :** semantic-auditor, en position d'adjudicateur de référence.
  - Je n'ai lu aucune sortie du moteur. Je n'ai rien lu du code.
  - Aucune valeur ne vient d'un résultat du moteur.
- **Historique :**
  - la v3 reste dans `../reference/` ;
  - ses fichiers sont inchangés, comme le montrent les empreintes dans `MANIFESTE.json` ;
  - les cinq autres familles n'ont pas de v3.1 : leur référence reste la v3.

## Les décisions appliquées

- **D1 (29/11) :** une réfutation locale n'est jamais une réfutation globale. Un F demande l'un de deux cas :
  - (a) une proposition négative qui couvre le domaine ;
  - (b) une fermeture dite (`seul`, `exactement n`, `aucun autre`), avec chaque élément réfuté.
- **D3 (29/11) :** la préparation, l'événement projeté et l'événement commencé sont distincts. Devant une préparation, la
  valeur est N, jamais F. L'exclusivité des ancrages n'est plus un fondement négatif.
- **D4 (29/11) :** un appui négatif vient seulement :
  - d'une négation explicite ;
  - d'une implication négative attestée (incompatibilité contextualisée, ou distinction documentaire pertinente) ;
  - d'une quantification énoncée selon D1.
- **06/12, la propriétaire :**
  - « un individu nommé ne ferme pas le domaine » ;
  - « le monde reste ouvert par défaut » ;
  - « une fermeture doit reposer sur une information explicite et suffisante, conformément à D1 ».

Ces décisions sont dans `docs/LANGAGE_REFERENCE.md` (§ 3.13), `docs/ANNOTATION_REFERENCE.md` (§ 3 et § 7) et
`docs/ONTOLOGIE_EVENTUALITES.md` (§ 1.2), sur `origin/main`.

## Comment la v3.1 est faite

1. **Les verdicts.** Je pars des 161 désaccords entre A et B2 (`../adjudication_A_B2/adjudication.json`). L'anonymat est
   levé par `cle_X_Y.json`. Pour les 27 éléments « noms propres », le verdict est celui de la réadjudication du 06/12
   (`readjudication.json`, dont le chemin est dans `MANIFESTE.json`).
2. **La comparaison.** L'élément gagnant, ou le profil de l'adjudicateur pour un verdict « aucune », est comparé à la v3
   au niveau (a) : statut, valeurs, dimensions des points, natures des hypothèses, contextes et énonciateurs.
3. **La modification.** S'il diffère, l'élément de la v3.1 prend la valeur adjugée.
   - Quatre exceptions sont imposées par le contrôle de sûreté : rq-008#4, ep-010#6, ep-018 et ses variantes, rq-011#7.
     Elles sont dites dans `JOURNAL.md`, § 4.
   - Tout le reste est repris littéralement.
4. **Hors des 161.** Les autres éléments ne changent pas. Ceux qui contredisent une décision sont listés dans
   `a_revoir.md`.

## Le résultat

**99 modifications sur 161 verdicts.** 64 changent le statut.

| cause | modifications |
|---|---|
| D1 | 23 |
| D3 | 17 |
| D4 | 0 |
| noms propres (06/12) | 24 |
| erreur de A | 1 |
| erreur de B2 | 0 |
| lacune du guide | 13 |
| écart mineur | 20 |
| ambiguïté du texte | 1 |

| famille | modifications |
|---|---|
| rq | 33 |
| ep | 51 |
| mn | 15 |

Le rapprochement avec `synthese.md` et avec le rapport du 06/12 est dans `JOURNAL.md`, § 2.

## Les éléments provisoires

**55 éléments portent `provisoire: "lacune_du_guide:<n>"`,** où `<n>` est le groupe de `synthese.md`, § 4 :
- **les 47 verdicts de cause `lacune_du_guide` :** 13 sont modifiés, 34 sont inchangés ;
- **8 verdicts du 06/12 qui tiennent sous une lacune ouverte**, selon le rapport du 06/12, § 4 : rq-019#3, rq-020, #0, #1,
  #4, #5, #6, et ep-018#3.

Leur valeur s'applique, mais la règle du guide n'est pas encore écrite. Ils seront revus quand elle le sera. La liste est
dans `JOURNAL.md`, § 5.

## À revoir

**28 éléments hors des 161** (`a_revoir.md`) contredisent D1, D3 ou la décision du 06/12. A et B2 les ont annotés de la
même façon, ou la v3 s'écarte de leur accord (mn-017#4).
- Ils ne sont pas modifiés. Une seconde adjudication les traitera.
- **La plupart sont des négations ou des incompatibilités sur un individu nommé ou un défini :** ep-008, ep-009, ep-023,
  rq-024#2.
- **Cinq dépendent de la question du numéral nu,** que la synthèse dit ouverte : rq-014 et ses variantes.

## Les fichiers

- **`reference_quantification.json`, `espace_partie_temps.json`, `modalite_negation_contextes.json` :** même schéma que
  `../reference/`.
  - Un élément modifié a `source` à `adjudication_A_B2_29_11` ou `readjudication_noms_propres_06_12`.
  - Son `historique` garde `statut_reference_v3` et `source_v3`.
  - Un élément provisoire porte le champ `provisoire`.
- **`JOURNAL.json` :** les 161 verdicts.
  - `modifications` donne l'ancienne valeur, la nouvelle, la cause, le verdict et la confiance.
  - `sans_changement` donne la raison.
- **`JOURNAL.md` :** la synthèse par famille et par cause, et les statuts avant et après.
- **`a_revoir.md` :** les éléments hors des 161 à revoir.
- **`MANIFESTE.json` :** les empreintes SHA-256 des entrées et des sorties.
