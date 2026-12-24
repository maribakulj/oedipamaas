# Attribution par la preuve (`attribution_preuve.py`)

Mesure courante de l'étape 0 de la V1 : pour les codes rendus par la commande, leur volume et, avec des jugements,
leur précision, selon la définition compilée et la preuve. L'outil lit les sorties JSON ; il ne recalcule rien du
moteur et ne dépend pas de lui.

```
python3 outils/mesure/attribution_preuve.py SORTIE.jsonl [SORTIE2.jsonl ...] \
    [--jugements JUGEMENTS.jsonl] --json RESULTAT.json --md RESULTAT.md \
    [--echantillon-faux N --graine G [--faux-a-classer FAUX.jsonl]]
```

Les résultats, comme les entrées, restent sous `/home/user/donnees/`, jamais dans une branche de code.

## Entrées

- Les sorties JSONL de la commande (un document par ligne).
- Facultatif : des jugements JSONL `{document, notation, reponse, poids}`. `reponse` vaut `juste`, `fausse`,
  `trop_generale` (compte faux) ou `indecidable` (hors du dénominateur). `poids` est le poids d'estimation : une
  fraction en chaîne (`"3/4"`) ou un nombre > 0 ; 1 par défaut.
- Les lignes de jugements sans champ `poids` sont comptées dans `entrees.jugements.sans_poids` (toutes les lignes du
  fichier, jointes ou non à un code). `entrees.jugements.melange_pondere` est vrai quand le fichier en a et a aussi des
  lignes pondérées ; l'outil écrit alors une ligne d'avertissement dans le `.md` (section « Jointure ») et sur stderr.
  Ce n'est pas un refus, et les estimations ne changent pas : ces lignes valent 1.

## Sorties (par langue du texte, `versions.langues.texte`)

- `tableau` : définition (`compilee`, `partielle`, `non_prise_en_charge`) × preuve. Les quatre cases sont `compilee`
  et `partielle` × `mot_egal_type` et `inclusion_entre_sens`. `direct` et `inclusion` détaillent
  `inclusion_entre_sens`. `aucune` : `usage.appui_lexical` est null.
- `certifies` (la sortie certifiée), `par_usage`, `par_natures_hypotheses` : mêmes colonnes.
- `raisons_de_compilation` (JSON seulement) : par statut, le nombre de codes par tête de raison.
- En tête : empreintes SHA-256 des entrées, versions de protocole lues, documents en erreur, jointure.

Colonnes :

| colonne | sens |
|---|---|
| `codes`, `part_du_volume` | nombre de codes ; part des codes rendus de la langue, sans poids |
| `part_du_volume_ponderee` | somme des poids des codes **jugés** de la case sur celle de tous les codes jugés ; null si aucun jugement ne donne de `poids` |
| `preuves_acceptees` | somme des preuves dont le `verificateur` est `accepte` |
| `justes`, `faux`, `dont_trop_generales`, `indecidables` | comptes non pondérés des jugements |
| `precision_ponderee` | poids des justes sur poids des justes et des faux |
| `part_des_justes` | poids des justes de la case sur poids de tous les justes de la langue |

Deux choix que la spécification ne fixait pas, confirmés :

- la **part pondérée** se calcule sur les **seuls codes jugés** (un code sans jugement n'a pas de poids) ;
- la **part des justes** d'une case est la part de **tous les justes de la langue** qui tombent dans cette case (ce
  n'est pas la proportion de justes à l'intérieur de la case, que donne la précision).

Aucun intervalle de confiance : les précisions par case sont descriptives. La décision de qualification reste au § 7.3
du banc comparatif, sur la sortie certifiée.

## Familles d'erreurs (`familles`, par langue)

**Un indicateur n'est pas une cause.** Il dit qu'une prémisse de cette famille est ouverte ou incomplète. Un code peut
porter plusieurs indicateurs, et un code juste en porter. La cause d'un faux n'est établie que par un classement manuel
d'un échantillon, que l'outil prépare et ne fait pas.

| famille | indicateurs lus dans la sortie |
|---|---|
| `compilation_des_definitions` | `compilation_partielle`, `compilation_non_prise_en_charge`, et une `raison:<tête>` par tête de raison de ces codes |
| `alignement_lexical` | `hypothese:connaissance_non_attestee` |
| `interpretation_syntaxique_et_semantique` | `hypothese:designation`, `hypothese:identite` |
| `selection_des_sens` | `hypothese:lecture_sens`, `hypothese:inventaire_non_exhaustif`, `appui:direct`, `appui:inclusion` |
| `raisonnement_formel` | aucun par code (voir ci-dessous) |

- Les erreurs de lecture du texte (négation, complément de nom, support) ne laissent pas de trace dans la preuve :
  elles ne sont **pas détectables** ici.
- **Raisonnement formel** : aucune trace dans une preuve acceptée. L'outil compte les preuves rejetées par le
  vérificateur et les codes `hors_usage` (et, pour que « zéro rejet » ne se lise pas « tout vérifié », les preuves
  `non_verifie`). Ces comptes n'étiquettent aucun code : la famille n'entre ni dans `par_famille` ni dans les
  combinaisons. Voir les contre-modèles et les oracles indépendants ; le noyau n'est pas mis en cause quand une
  conclusion valide repose sur une prémisse fausse.
- Toute autre nature d'hypothèse (dont `connaissance_contestee`, que la spécification ne range pas) va dans
  `non_classee` et est listée dans `natures_non_classees`.
- Les hypothèses lues sont celles du code (`codes[].hypotheses`).

Sorties : `par_famille`, `par_indicateur`, `par_combinaison` (multi-étiquettes : les parts par famille ne
s'additionnent pas), `raisonnement_formel`, `natures_non_classees`. Aux colonnes des cases s'ajoutent `part_des_faux`
(part, en nombre, des faux jugés de la langue qui portent l'indicateur) et `part_des_faux_ponderee` (la même en poids ;
null sans `poids`). La « part des codes » est `part_du_volume`.

## Échantillon de faux à classer à la main

`--echantillon-faux N --graine G` demande des jugements. Il écrit un JSONL (par défaut `faux_a_classer.jsonl` à côté de
`--json`) : `{document, notation, langue, case, indicateurs}`, **sans aucun texte de notice**.

- Pour chaque langue et chacune des quatre cases : N faux jugés (`fausse` ou `trop_generale`), tous s'il y en a moins.
- Tirage uniforme, sans les poids : les N plus petits SHA-256 de `[graine, document, notation]`. Il ne dépend ni de
  l'ordre des entrées ni de la version de Python. Une exploitation chiffrée du classement devra tenir compte des poids
  (ils restent dans le fichier de jugements).
- Les faux hors des quatre cases (`non_prise_en_charge`, ou sans appui lexical) ne sont pas tirés ; leur nombre est
  donné (`hors_des_quatre_cases`).

## Refus (code de sortie 2, rien n'est écrit)

Champ attendu absent (le chemin est donné), valeur inconnue (statut de compilation, usage, appui lexical, réponse),
jugement en double, poids ≤ 0, `certifie` qui contredit `exploitable`, document en double entre les lignes ou les
fichiers, notation en double dans un document, verdict du vérificateur inconnu, raison de compilation qui n'est pas un
terme, `--echantillon-faux` sans jugements ni graine ou avec N ≤ 0.

Un document en erreur n'est pas un refus : il est compté et listé (sans son message, qui peut contenir le texte). Une
sortie filtrée par l'option `usages` n'en est pas un non plus : les codes omis sont comptés dans
`codes_omis_par_usage` et signalés.
