# Format commun des sorties du banc comparatif (spécification de l'orchestrateur, 20/12)

Référence : `docs/mesures/BANC_COMPARATIF_CODAGE_LIBRE.md` (protocole 0.2, dans `main`), § 2.

## Identité d'un texte

Un texte est identifié par le triplet `(langue, fiche, type_de_texte)`, `type_de_texte` ∈ {`positif`, `negatif`,
`indetermine`}. Une même fiche existe sous plusieurs types : la fiche seule n'identifie rien. Corpus T-c5 :
`textes/textes_c5.json` (liste de 200 fiches ; champs `k` = fiche, `langue`, `notation` = notation visée de la fiche,
`positif`, `negatif`, `indetermine` = textes, ou `null` quand le texte est perdu). Un texte `null` n'est pas un texte :
il n'est ni codé ni compté comme exclu.

## Une ligne JSONL par couple (texte, notation)

Fichier `<systeme>.jsonl`, encodage UTF-8, une ligne par couple émis, triée par (langue, fiche, type_de_texte, rang) :

| champ | type | sens |
|---|---|---|
| `systeme` | chaîne | `O`, `L0`, `L1a`, `L1b`, `H1`, `H2`, `H3` (et `L2`, `L3` si le lot 2 est fait) |
| `version` | chaîne | commit du code qui a produit la ligne, et empreinte courte de la configuration (`<commit>+<sha256[:12]>`) |
| `langue`, `fiche`, `type_de_texte` | | identité du texte |
| `notation` | chaîne | notation Iconclass, telle que dans `notations.txt` des données Iconclass |
| `score` | nombre | plus grand = plus sûr ; comparable seulement à l'intérieur d'un même système |
| `rang` | entier ≥ 1 | rang dans le texte, par score décroissant ; égalités départagées par la notation (ordre lexicographique) |
| `details` | objet | propre au système (mots appariés pour L0 et L1 ; statut, usage, niveau du score ordinal pour O) |

Un fichier compagnon `<systeme>.textes.jsonl` donne, pour chaque texte traité : identité, `etat` ∈ {`complet`,
`interrompu`, `erreur`}, `temps_cpu`, `temps_mur`, nombre de couples émis. Un texte sans aucun couple émis y figure avec 0.

## Univers de notations

- `univers_tout.txt` : une notation par ligne, toutes les notations de `notations.txt` sauf celles qui contiennent `+`
  (clés) ou `(` (texte libre entre parenthèses). Lot 1.
- `univers_k.txt` : les notations pour lesquelles le K employé a une requête compilée (`requetes_index`). Lot 3.

Toute sortie est restreinte à `univers_tout.txt` ; une notation hors univers émise par un système est une erreur signalée.
