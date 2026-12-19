# Consignes du juge : fiches M1 (16/12)

## Ce que vous jugez

`fiches.tsv` contient 484 fiches, dans un ordre aléatoire. Chaque fiche est une paire de mots tirée du libellé d'une
notation Iconclass. Elle donne :
- `fiche` : l'identifiant ;
- `notation` et `langue` (fr ou en) ;
- `libelle` : le texte lu ;
- `mot_X` et `mot_Y` : les deux mots, X avant Y dans le libellé ;
- `libelle_marque` : le même texte découpé en mots, où X et Y sont marqués `[X: …]` et `[Y: …]`. Il sert à repérer la
  bonne occurrence quand un mot revient plusieurs fois.

**La seule question : dans ce libellé, X et Y désignent-ils le même référent ?**

Répondez :
- `oui` : X et Y désignent exactement la même chose, le même individu ou le même groupe. C'est le cas d'une apposition
  (« Rhoda, la servante »), d'un titre (« le roi Salomon »), d'un générique ou d'une catégorie suivie de son espèce
  (« la nymphe Écho »), ou d'une apparence (« X en Y », quand Y est la figure même de X) ;
- `non` : X et Y désignent deux choses différentes. C'est aussi le cas quand l'un désigne un groupe et l'autre un seul
  de ses membres, ou quand Y se rapporte en réalité à un autre mot du libellé ;
- `douteux` : vous ne pouvez pas trancher sur le libellé.

Ajoutez une **note** brève à chaque `non` et à chaque `douteux` : à quoi se rapporte Y, ou pourquoi vous hésitez. La note
est facultative pour un `oui`.

Jugez d'après le libellé et votre lecture de la langue. Vous pouvez vous servir de vos connaissances générales sur les
personnages et les récits. Ne cherchez pas comment un programme a lu la phrase : la question porte sur le sens.

## Ce que vous rendez

Un fichier `jugements.tsv`, placé dans votre propre dossier de travail et non dans celui-ci, avec un en-tête et une ligne
par fiche :

    fiche	jugement	note

Les 484 fiches doivent y être, chacune une fois, avec pour jugement `oui`, `non` ou `douteux`. Ne modifiez pas
`fiches.tsv`.

## Ce que vous n'ouvrez pas

Votre jugement doit rester aveugle et indépendant. N'ouvrez donc rien d'autre que ce dossier (`fiches_aveugles_m1/`).
En particulier, ne lisez pas :
- `cle_m1/` ;
- `revue_opus/` et `revue_opus_fusion/` ;
- `m1/` ;
- les documents `SPEC_FUSION_M1*.md`, `ANALYSE_M1_JUMEAU.md`, `PREUVE_VARIANTES_VIRGULE.md` et `MESURE.md` ;
- l'index des requêtes et les fichiers de références ;
- tout fichier interdit par `docs/ORGANISATION_AGENTS.md` § 3.
