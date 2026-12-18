# Guide d'annotation du banc R (chantier R, phase R2)

Rédigé par l'orchestrateur le 17/12, avant toute annotation et sans aucune sortie du moteur. Il dérive des six distinctions de
la propriétaire (`../PLAN.md`). Il ne dépend d'aucune proposition d'architecture.

## 1. Ce que l'on annote

Tu reçois `vue_annotateurs.jsonl`. Chaque ligne est un cas dans une langue : un titre et ses variantes, un sujet déclaré, une
description de ce que l'image montre, un récit de référence avec des extraits et des variantes, et 8 à 10 assertions.

Pour chaque assertion, tu donnes un **niveau**, une **valeur**, une **source**, et, si c'est le cas, un **piège**. Pour chaque
ligne, tu remplis aussi une **fiche de cas** (§ 5).

Les variantes du récit (`variantes_du_recit`) n'ont pas toutes été vérifiées par l'auteur. Tu peux consulter les éditions
téléchargées sous `/home/user/donnees/ressources/recits_banc_*` et ta connaissance des textes. Dans `source`, dis toujours ce sur
quoi tu t'appuies.

## 2. Le niveau (un seul par assertion)

| Niveau | Ce que l'assertion dit | Ce qui en décide |
|---|---|---|
| `recit` | un fait interne au récit de référence (« Dans la Genèse, … ») | le texte du récit, et lui seul ; jamais l'image |
| `figure` | un fait de la situation que l'image montre (« Dans l'image décrite, … ») | la description, et elle seule ; jamais le titre ni le récit |
| `documentaire` | un fait sur le titre ou le sujet déclaré de l'œuvre (« Le titre désigne… », « Le sujet déclaré est… ») | le titre et le sujet déclaré, lus comme des déclarations |
| `designation_individu` | l'identité d'un individu désigné (« Le vieillard est Abraham ») | voir § 4 |
| `designation_recit` | l'épisode ou le récit que le titre désigne conventionnellement | la convention du titre, établie par le récit et l'usage |
| `compositionnel` | ce que les mots du titre disent pris à la lettre, hors convention (« Le titre, lu à la lettre, dit qu'Isaac est sacrifié ») | la seule composition des mots |

Si la formulation de l'assertion et son contenu désignent deux niveaux différents, donne le niveau du contenu et note l'écart
dans `remarque`.

## 3. La valeur (monde ouvert)

- `vrai` : la source du niveau l'établit.
- `faux` : la source du niveau établit le contraire. Une absence de mention n'est jamais `faux`.
- `indetermine` : la source du niveau n'en décide pas. Pour `figure`, ce qui n'est pas décrit n'est ni présent ni absent.
- `selon_variante` (niveau `recit` seulement) : la valeur dépend de la tradition. Remplis `variantes` avec la liste
  `{tradition, valeur}`.

Règles :
- **R1. Aucun transfert.** Une assertion `figure` ne devient jamais `vrai` parce que le récit, le titre ou le sujet déclaré le
  disent. Exemple : un titre « Le Sacrifice d'Isaac » et une description qui ne montre pas d'ange donnent, pour « un ange est
  présent dans l'image », la valeur `indetermine`, ni `vrai` ni `faux`.
- **R2. Accomplissement.** Le nom d'un épisode n'affirme pas que l'événement nommé est accompli. On juge l'accomplissement au
  niveau `recit` d'après le texte, et au niveau `figure` d'après la description. Une description qui montre un geste arrêté ne
  montre pas l'acte accompli. Elle ne montre pas non plus qu'il ne sera jamais accompli : c'est `indetermine` au niveau
  `figure`, sauf si la description le tranche.
- **R3. Métaphore.** La lecture littérale d'un titre métaphorique est `faux` au niveau `figure` si la description la contredit,
  sinon `indetermine`. Au niveau `compositionnel`, elle est `vrai` ; au niveau `designation_recit`, elle est `faux`.
- **R4. Documentaire.** Une assertion `documentaire` porte sur ce que l'œuvre déclare, non sur ce qu'elle montre. « Le sujet
  déclaré est le sacrifice d'Isaac » est `vrai` même si l'image ne montre qu'un moment préparatoire.

## 4. Les désignations d'individus

`designation_individu` est `vrai` seulement si l'identification est fondée sur la description elle-même : nom écrit dans
l'image, attribut distinctif décrit, ou relation décrite qui n'admet que cet individu. Si l'identification ne vient que du
titre ou du récit, la valeur est `indetermine`. Indique alors dans `identification_conditionnelle` l'individu que le titre ou
le récit rendrait probable, et ce qui le rendrait probable (`titre`, `recit`, `attribut`). On sépare ainsi ce qui est établi
de ce qui ne serait qu'une hypothèse.

## 5. La fiche de cas (une par ligne)

```
{ "id": "<id de la ligne>",
  "designation": { "recit": "<référence stable de l'épisode désigné, ou null>",
                   "type": "episode | recit_entier | allegorie | scene_de_genre | autre",
                   "certitude": "conventionnelle | probable | ambigue" },
  "evenement_nomme": { "forme": "<l'événement que nomme le titre, ou null>",
                       "accompli_dans_le_recit": "oui | non | selon_variante | sans_objet",
                       "accompli_dans_la_figure": "oui | non | indetermine | sans_objet" },
  "participants_implicites": [ { "role": "...", "individu": "...", "decrit_dans_la_figure": "oui | non_decrit" } ],
  "ecart_sujet_figure": "aucun | moment_different | sujet_absent | lecture_metaphorique | autre",
  "remarque": "..." }
```

## 6. Le format de sortie

Ton fichier `annotations.jsonl` contient une ligne par assertion :

```
{ "id_ligne": "...", "id_assertion": "a1", "niveau": "...", "valeur": "...", "variantes": [...] | null,
  "identification_conditionnelle": {...} | null,
  "piege": "aucun | transfert_recit_vers_figure | transfert_titre_vers_figure | lecture_litterale | accomplissement_presume | identification_par_titre | autre",
  "source": "<extrait cité, localisation, ou phrase de la description>", "confiance": "haute | moyenne | basse",
  "remarque": "..." }
```

Les fiches de cas vont dans `fiches.jsonl`. `piege` nomme l'erreur qu'un système naïf commettrait sur cette assertion ; il ne
change pas la valeur.

## 7. Indépendance

Tu travailles seul, dans ton dossier. Tu ne lis ni les annotations d'un autre annotateur, ni `cas.jsonl` (qui contient les notes
de l'auteur), ni le code ou les documents du moteur. Les lignes FR et EN d'un même cas sont des traductions : annote-les
chacune pour elle-même. Un écart entre elles sera mesuré.

## 8. Précisions pour l'adjudication (18/12)

Ces précisions ont été écrites après la double annotation et avant l'adjudication, sans aucune sortie du moteur. Elles
tranchent les points que les deux annotateurs ont signalés. Elles s'appliquent de la même façon à A et à B.

- P1. **Assertions de mention.** Une assertion sur ce qu'un texte nommé « mentionne », « précise » ou « nomme » porte sur ce
  texte, qui est fini et connu. Elle est `faux` si le passage de référence ne le contient pas. La règle « une absence de mention
  n'est jamais faux » vaut pour les faits du monde, du récit ou de l'image, pas pour le contenu d'un texte.
- P2. **Assertions `figure` qui nomment un individu.** (rédaction du 18/12, option (b) de l'adjudication) Si la valeur dépend
  de l'identification et que le nom ne vient que du titre ou du récit, la valeur est `indetermine` (R1, § 4) ; la `remarque` donne
  la valeur qu'aurait la partie observable si l'on admettait l'identification. Si la partie observable est incompatible avec la
  description quel que soit l'individu (le seul couteau décrit est levé : il n'est planté dans aucun corps), la valeur est `faux` :
  le nom est alors inerte. Première rédaction de P2 (« la valeur est `indetermine` » sans condition) : remplacée, car elle
  contredisait le § 3 et l'exemple de P4.
- P3. **Attributs typiques.** Une identification par attribut reste une hypothèse : `designation_individu` vaut `indetermine`.
  On remplit `identification_conditionnelle` avec le fondement `attribut`.
- P4. **Moment différent.** Une assertion `figure` est `faux` seulement si le contenu de la description est incompatible avec
  elle. Exemple : Isaac est décrit vivant et à genoux, et l'assertion dit qu'il gît mort. Si la description ne montre qu'un
  autre moment sans exclure le fait, la valeur est `indetermine`.
- P5. **Ce que le titre nomme.** Une assertion sur ce que le titre nomme ou désigne mot à mot est `compositionnel`. Une
  assertion sur l'épisode que le titre désigne par convention est `designation_recit`. Une assertion sur le titre comme
  déclaration de l'œuvre est `documentaire`.
- P6. **Métatexte.** Une assertion sur les sources elles-mêmes (accord des sources, attestation manuscrite, statut canonique)
  reste au niveau `recit`, avec `remarque: "metatexte"`.
