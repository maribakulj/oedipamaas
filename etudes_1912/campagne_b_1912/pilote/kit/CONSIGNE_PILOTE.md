# Consigne du relecteur : pilote de la campagne B (deux familles)

Pilote : **P-1 « Joseph »** (personnes ; une clé, plusieurs référents) et **P-2 « les Mages »** (groupe nommé ; ni l'effectif ni les noms ne sont donnés par la source primaire). Il sert à **mesurer la charge** et à repérer les défauts de la fiche. Procédure complète : `PROCEDURE_RELECTURE.md` (§ 2 à § 4, § 6, § 7). **La relecture n'est pas encore faite : aucune fiche n'est remplie, aucune clôture n'existe.**

## Ce que vous faites

1. Vous ouvrez `../fiches/fiche_P-1_v1.md` (puis `fiche_P-2_v1.md`). Les champs A, D.1 et les annexes sont pré-remplis par script ; **tout le reste est à vous** : portée (B), sources (C), individus (D.2), alias et distinctions (E), critères (F), décision de clôture (G), remarques (H), signature (I).
2. Vous construisez la liste des individus **d'après des sources que vous nommez** (tableau C), pas d'après Iconclass. Les candidats d'Iconclass (D.1) sont un point de départ ; leur présence ne prouve rien (§ 2 : la présence dans K, dans Iconclass ou dans une base d'autorité n'est jamais une clôture).
3. Vous **déclarez la portée** de chaque clôture (B) : `portee(Id, Corpus, Edition, Date, TypesIndividus, Langues)`. Pour les Mages, une portée par liste de source ; les listes ne se fusionnent pas. Chaque décision du champ G cite l'identifiant de sa portée et garde la ligne obligatoire : « cette clôture vaut pour la portée X ; elle n'affirme rien hors de X ; sa transposition au domaine du K exige un postulat de portée distinct, affiché ».
4. Vous écrivez « non trouvé » sans combler, « non rempli » pour un critère non atteint, et laissez O (non close) quand les critères ne sont pas tous remplis. Un identifiant externe est relevé **dans la base consultée** (URL, date), jamais de mémoire.
5. Les doutes (consigne, sources, clés parasites, appariements manqués, notations non compilées) vont en H. **Vous ne corrigez rien d'office.**

## Ce que vous ne voyez pas

Ni le moteur, ni ses sorties, ni les textes du banc ou du corpus, ni les statuts, ni les références scellées, ni le jeu indépendant. La fiche ne contient que des clés, des effectifs agrégés, des notations Iconclass avec leurs libellés. Vous construisez la liste d'après les sources : sinon elle se règle sur ce que lit le moteur et la clôture perd son sens (§ 7.3). Si vous rencontrez un texte du corpus ou une sortie du moteur, **arrêtez-vous, ne le lisez pas et signalez-le** en H.

## Séances et durées

- **90 minutes au plus par séance.** Notez l'heure de début et de fin.
- Consignez les minutes **par phase** dans le tableau A.2 de la fiche (prise en main, ouverture, sources, individus, alias, critères, décision, relecture), puis ajoutez la séance au journal (ci-dessous). Ces durées remplacent les hypothèses du § 8 ; elles ne servent pas à vous évaluer.

## Versions et journal

- Vous travaillez dans `fiche_<famille>_v1.md`. **Une fiche signée ne change plus** : une correction est une nouvelle version (`_v2`, copie de la v1 signée, que vous modifiez), l'ancienne reste.
- Le journal `journal.tsv` est **en ajout seul**, chaîné par empreintes SHA-256 ; il n'existe aucune commande pour modifier ou supprimer une ligne, et `journal.py` refuse d'ajouter si une ligne passée a été altérée. Depuis ce dossier (`kit/`) :

```
python3 -I journal.py ajouter --relecteur H1 --fiche ../fiches/fiche_P-1_v1.md --duree 85 --action ouverture
python3 -I journal.py ajouter --relecteur H1 --fiche ../fiches/fiche_P-1_v1.md --duree 90 --action seance
python3 -I journal.py ajouter --relecteur H1 --fiche ../fiches/fiche_P-1_v1.md --duree 20 --action signature
python3 -I journal.py verifier --fiches ../fiches
```

  Actions : `ouverture` (première séance sur une version), `seance` (chaque séance suivante), `signature`, `seconde_lecture`, `desaccord`, `retrait`. La durée est celle de la séance ou de l'acte, en minutes. Notez l'empreinte de tête affichée après chaque ajout.
- En cas de désaccord entre deux lectures, les deux sont gardées (§ 7.5) ; on ouvre une version, on ne réécrit pas.

## Clés du moteur

`python3 -I cles.py "Joseph d'Arimathie" "Jean-Baptiste"` donne la **clé v1** (celle du moteur aujourd'hui) et la **clé v2** (proposition non adoptée : tirets et apostrophes typographiques ramenés, accents pliés après les capitales). La clé v1 sert aux colonnes « clés produites » de D.2 ; une clé produite par un nom incertain est marquée. Deux graphies que ni v1 ni v2 ne rapprochent sont un alias à déclarer en E, pas une variante de clé.

## Rappels

Aucune exhaustivité ne se déduit de la présence d'individus dans K ; aucune clôture par postulat n'est une attestation empirique ; une attestation relative à un corpus n'est jamais une exhaustivité globale. Le pilote ne corrige ni la fiche ni les critères d'après vos difficultés : elles sont consignées en H et reprises sur d'autres familles.
