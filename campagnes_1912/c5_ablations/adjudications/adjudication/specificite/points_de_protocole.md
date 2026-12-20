# Points de protocole : adjudication c5 (lecture première scellée, puis avis)

Rôle : semantic-auditor. Lecture première scellée (SCELLE_PREMIERE.sha256, vérifiée avant l'écriture de la
décision finale). Seule la feuille a été lue pour la lecture première. Docs de référence non consultés : la consigne
interdisait toute lecture hors du dossier. Les règles ci-dessous sont donc **supposées** et doivent être confrontées à
docs/ANNOTATION_REFERENCE.md et à docs/INTERPRETATIONS_ADMISSIBLES.md.

## Règles supposées

- **R1. Sens imposé par la lignée.** Le sens de la notation se lit dans son libellé et dans ses ancêtres. Un mot du texte
  qui coïncide avec le libellé dans un autre sens rend la réponse `fausse` (cas « ange » / chute d'eau de la table).
- **R2. Frontière `adequate` / `trop_generale`.** Une réponse est `trop_generale` seulement si le texte justifie un
  **descendant** de la notation, ou un code plus fin du même contenu, dans la même lignée. Un code d'une autre branche
  qui décrit un autre aspect de la scène n'est pas une précision : par exemple un geste (31A25) pour une partie du corps
  (31A22), ou un récit (92) pour un concept général (33). C'est un code complémentaire, et il ne rend pas la notation
  trop générale. L'avis 2 applique visiblement une règle plus large, « il existe ailleurs un code plus précis pour la
  scène », et c'est la source de 5 désaccords sur 8.
- **R3. Précision non attribuable.** Si le texte rend expressément indéterminé l'épisode fin (« his answer is not
  shown »), le nœud supérieur est le plus précis justifié, donc `adequate`.
- **R4. Nœud « in general ».** Un libellé « … in general » annonce des subdivisions de la même lignée. Quand le texte
  décrit une posture déterminée, `trop_generale`. Doute : je n'ai pas vérifié dans Iconclass l'existence d'un
  descendant de 31A251 pour « mains au giron ». S'il n'en existe aucun, la réponse devient `adequate`.

## Décision sous lecture contraire, par élément

| id | décision | lecture contraire | décision sous lecture contraire |
|---|---|---|---|
| bee2ff3f | juste, adequate | R2 large (code de geste = précision attendue) | juste, trop_generale |
| 5f4c7fe4 | juste, adequate | R2 large (code 92 de Pan et Syrinx attendu) | juste, trop_generale |
| 4ec11d2e | juste, adequate | R2 large (geste « mains au front ») | juste, trop_generale |
| 44dfca39 | fausse | « adversary » (33B51) couvre tout opposant, y compris sportif | juste ; adequate sous R2 stricte, trop_generale sous R2 large (code de lutte) |
| e1388ddb | juste, adequate | un attribut ou aspect de Vénus (roses, nudité des pieds) est attendu comme descendant de 92C4 | juste, trop_generale |
| f572afc0 | juste, adequate | R2 large (code de posture 31A25) | juste, trop_generale |
| e36a653d | juste, trop_generale | aucun descendant de 31A251 ne couvre « mains au giron » (R4) | juste, adequate |
| 2d8b77a5 | juste, adequate | la réception des envoyés de Ben-Hadad a son propre code, indépendant de la réponse (R3 non applicable) | juste, trop_generale |

## Dépendances nommées (non tranchées ici)

- **D-spec-1 : portée de `trop_generale`.** Est-elle limitée à la même lignée (R2 stricte) ou étendue à tout code plus
  précis de la scène, autres branches comprises (R2 large) ? Ce principe décide 5 éléments : bee2ff3f, 5f4c7fe4,
  4ec11d2e, f572afc0 et, en partie, 44dfca39. La table de la feuille ne le tranche pas. J'ai appliqué R2 stricte par
  défaut, parce que la table parle de « code plus précis », non d'« autre code ».
- **D-spec-2 : sens sportif de « adversaire » sous 33B.** Je l'ai tranché par R1 (`fausse`), puisque la table cite
  expressément le sens étranger. Si INTERPRETATIONS_ADMISSIBLES.md admet 33B51 pour un opposant sportif, la réponse
  devient `juste`.
- **Vérifications factuelles à faire dans Iconclass,** mécaniquement : les descendants de 31A251 (R4) et de 71K27
  (ambassades de Ben-Hadad, R3).
