# E3, première partie : méthode, précisions du protocole, rejeu

Chercheur (Sonnet), 20/12/2026. Fichiers : EPISODES.tsv, ECARTES.tsv, SOURCES/, SOURCES.tsv, FAITS_ICONO.tsv,
REGLE_DECOUPAGE.md, CONTROLE_MOTS_AJOUTES.tsv, scripts/.

## 1. Règle de rang appliquée

- Compte d'une notation N : nombre de QID distincts de l'extrait v2 dont une notation P1257 commence par N (N comprise).
- Candidates : les notations des libellés Iconclass (commit 0595358b) de préfixe 71, 73 ou 9, de compte non nul.
- Ordre : compte décroissant, puis ordre des notations. Deux groupes parcourus séparément : bible (71, 73), jusqu'à 12 ;
  division 9, jusqu'à 8.
- Une notation qui prolonge une notation déjà prise est écartée (code E5, calculé par le script).
- L'extrait v2 est lu seul ; aucun banc du projet n'a été ouvert.

## 2. Précision que le protocole ne donne pas : ce qu'est un « épisode »

Appliquée à la lettre, la règle prendrait d'abord « 73 » (Nouveau Testament, 9989), puis « 71 », et exclurait tout le
reste par la clause de prolongement. Le protocole ne dit pas quelle notation est un épisode. Le chercheur a donc écrit,
notation par notation, un jugement dans `scripts/DECISIONS.tsv` (un code pour chacune des 166 notations parcourues). Le
script échoue si une notation parcourue n'a pas de jugement : l'ordre reste mécanique, le jugement est explicite et
rejouable. Ce jugement est une décision du chercheur, à valider ou à refaire par l'orchestrateur ; ce n'est pas
une mesure.

Critère d'un épisode (INCLUS) : le libellé désigne un événement ou une scène délimitée, racontée par un passage continu
de la Bible ou des *Métamorphoses*. Codes d'écart :

- E1 cycle, vie, livre, histoire d'une personne ou d'un récit à plusieurs scènes (« story of Abraham », « the story of the
  three Wise Men ») ;
- E2 division large ou groupe de plusieurs événements (« Passion », « arrest, trial and torture ») ;
- E3 catégorie de personnages, d'attributs ou de figures (dieux, putti) ;
- E4 type de représentation non narratif (Sainte Famille) ;
- E5 prolonge une notation déjà prise (script) ;
- E6 source hors Bible ou *Métamorphoses* : tradition non biblique (déploration, Pietà, Assomption), Iliade, Odyssée,
  Énéide, histoire ancienne, allusion seulement dans les *Métamorphoses* ;
- E7 source absente des versions fixées : additions à Daniel (Suzanne), deutérocanonique, absente de la Louis Segond 1910
  (la KJV d'eBible contient les Apocryphes, la LSG non) ;
- E8 scène générique sans épisode narratif unique (« Diana bathing »).

Conséquences à connaître :

- Le groupe biblique compte 11 épisodes du Nouveau Testament et 1 de l'Ancien (71A4). C'est l'effet du rang par compte
  Wikidata ; on n'a pas équilibré.
- Six épisodes de la Passion sont retenus (73D6, 73D4, 73D71, 73D31, 73D2, 73D36), plus 73E1 (Résurrection).
  Ils sont contigus dans le récit, mais leurs notations ne se prolongent pas.
- Les passages bibliques sont choisis par le chercheur à partir des références du libellé Iconclass et des sous-notations
  (SOURCES_PREVUES.tsv). Ils sont plus larges que la référence du libellé pour 73D6, 73D71, 73D2, 73D36, 73E1.
  Plusieurs épisodes ont des récits parallèles dans les quatre Évangiles (fichiers regroupés).
- Un jugement de source est douteux : 92B423 (Mars et Vénus, *Mét.* IV, 171-189, passage court, récit enchâssé) et
  94C22 (Achille à Scyros, écarté parce que *Mét.* XIII ne fait qu'y faire allusion). Ces deux sont à surveiller.

## 3. Sources (voir SOURCES.tsv)

- Bible : eBible.org, `fraLSG` (Louis Segond 1910) et `eng-kjv` (KJV 1769 avec Apocryphes), domaine public ; la KJV porte
  la réserve des lettres patentes de la Couronne au Royaume-Uni (sans effet hors Royaume-Uni). Les fichiers USFM
  contiennent des étiquettes Strong dont l'origine n'est pas vérifiée ; elles sont retirées.
- Latin : Perseus, Hugo Magnus (1892). Anglais : Perseus, Brookes More (1922). Licence : CC BY-SA 3.0 US d'après la page
  Perseus de chaque texte. DOUTE : l'en-tête TEI du fichier dit autre chose (libre distribution, usage non commercial,
  citer Perseus, offrir les modifications). Les deux mentions sont notées dans SOURCES.tsv ; on traite le texte comme
  CC BY-SA avec attribution et on déclare les modifications (extraction, retrait des balises).
- Français : traduction Puget, Guiard, Chevriau, Fouquier (Nisard, Firmin-Didot, 1850), transcription Wikisource,
  CC BY-SA 4.0 (siteinfo de fr.wikisource.org). Les dates de décès des traducteurs ne sont pas vérifiées ; la
  traduction est du XIXe siècle.
- La traduction anglaise de More n'est pas numérotée par vers : le passage est l'ensemble de lignes qui encadre le passage
  latin (marqueurs de cartes et de contes du fichier). Il peut le déborder de quelques dizaines de vers (97CC6, 92C35211,
  94P21 notamment). La prose française de Nisard n'a pas de numéros de vers : le passage est cadré à la phrase près
  d'après le contenu du latin. Le latin est le seul passage exact au vers.
- Les numéros de vers latins sont calculés en comptant les éléments `<l>` à partir des attributs `n` du fichier (un sur
  cinq) ; on a vérifié aux bornes que les vers cités commencent et finissent comme prévu.

## 4. Rejeu

Les ressources téléchargées sont sous `/home/user/donnees/ressources/e3_*` (un dossier par ressource, avec MANIFESTE.json).
Les scripts de `scripts/` ne lisent les données qu'en lecture seule (`python3 -I`).

    S=/home/user/donnees/etudes/chantier_r_2012/etudes_s9/E3/scripts ; R=/home/user/donnees/ressources
    python3 -I $S/episodes.py $R/wikidata_iconclass_2012/extrait_v2_2026-12-20.jsonl /home/user/donnees/iconclass-data \
        $S/DECISIONS.tsv $S/SOURCES_PREVUES.tsv SORTIE
    python3 -I $S/build_sources.py $S $R SORTIE_E3        # lit SORTIE_E3/EPISODES.tsv ; écrit SOURCES/ et SOURCES.tsv
    python3 -I $S/build_faits.py /home/user/donnees/iconclass-data $S/DECOUPAGE_MAIN.tsv SORTIE_E3 $S

Le rejeu d'`episodes.py` donne EPISODES.tsv et ECARTES.tsv identiques à l'octet (vérifié).

## 5. Limites

- Les 20 épisodes dépendent du jugement du § 2 ; une autre lecture de « épisode » donnerait une autre liste.
- Le compte Wikidata mesure la fréquence des notations sur des éléments Wikidata (œuvres), non l'importance des récits.
- Le découpage des faits est fait à la main, par un seul lecteur ; il n'est pas relu. Le contrôle mécanique des mots
  absents (CONTROLE_MOTS_AJOUTES.tsv) ne signale que des mots de liaison, des formes verbales et des mots structurels
  (« scene », « participant »).
- Aucune confrontation faits-textes n'a été faite ; aucun fait de récit n'a été écrit.
