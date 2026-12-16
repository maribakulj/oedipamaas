# Errata du guide v2.1 (hors du dossier gelé `guide_v2_1/`, dont les empreintes restent valides)

## E-1 (15/12) : le constat F1 de `CHANGEMENTS_V2_1.md`, § 6, est inexact

- **Ce que dit F1 :** sur 31D172 « ugly old woman, hag », C et D auraient écrit deux référents conjoints, sans union ni
  disjonction.
- **Ce que montrent les fiches.** Les fiches `developpement/pilote/annotations_v2/{C,D}/fiches.json` ont des empreintes
  inchangées (`sha256sum -c` OK). Elles écrivent toutes deux `disjonctions: [[e1,e2,e3],[e4]]`, c'est-à-dire
  `ou([et([woman, old, ugly]), hag])`, ce qui est conforme au § 3.1.
- **Vérifications :**
  - l'orchestrateur a lu les deux fiches ;
  - `banc_compilation/outils_controle/controle_conformite.py` (règle R-F1) juge conformes les fiches de C et de D, et
    les exemples : 0 non conforme, 0 indéterminé ;
  - la contre-épreuve `nc01` montre que le contrôle rejette bien la version sans disjonction.
- **Conséquences :**
  - la règle 5a (union de types composés) et le reste de la v2.1 ne changent pas ;
  - le contrôle R-F1 est gardé comme mesure de conformité, distincte de l'accord ;
  - la phrase « un accord parfait ne prouve pas la conformité » reste vraie en principe, mais ce pilote n'en donne pas
    d'exemple.

## E-2 (15/12) : une tension signalée, non tranchée

- Le § 3.10 dit que la catégorie dont un titre est l'espèce n'est pas un référent. Le § 5.2 prend pourtant « contes et
  contes de fées » comme exemple d'union.
- Elle est renvoyée à l'adjudication des lots, avec les cas réels.

## E-3 (15/12) : le motif `cle_nom` du schéma 2.1 refuse des clés réelles

- Le motif refuse la virgule et l'esperluette, alors que le guide demande de recopier la clé de la notation telle
  quelle. Exemples : 98B(AQUILIUS, M'.)1 et 11H(GERVASE & PROTASE)36.
- Les annotateurs G et H ont relevé ce défaut indépendamment l'un de l'autre et l'ont contourné, chacun à sa façon.
- À corriger dans la v2.2 (schéma seulement). L'adjudication des lots compare ces unités modulo la clé.
- Le guide ne dit pas non plus comment traiter une notation qui nomme deux personnes.

## E-4 (15/12) : un défaut de la ressource Iconclass, pas du générateur

- Les libellés fr et de de 25F72(SQUID) appartiennent à une autre notation : fr « Persès (+ apothéose,
  déification) », de « Perses (+ Apotheose, Vergöttlichung) ». Le défaut est dans `entrees/iconclass.pl`,
  l. 291805 et 184990.
- C'est un défaut propre à la ressource (chantier B, distinction ressource / transformation). Les annotateurs ne se
  sont pas servis de ces libellés.
- Autre défaut de la même nature, relevé par l'annotateur E : le parent français de 95B(HERO & LEANDER) dit « Ino »,
  alors que l'anglais dit « Hero and Leander ». Vérifié dans `iconclass.pl` (l. 314533) : le libellé fr est « (histoire d') Ino ». C'est un défaut de la ressource. L'annotateur a suivi l'anglais.

## E-5 (15/12) : une unité sans désaccord va aussi à l'arbitre si une fiche est non conforme ou indéterminée (R-F1)
- Décision de l'orchestrateur, qui complète le § 2 de `GUIDE_ADJUDICATION.md` : le motif « conformité » s'ajoute aux cinq désaccords.
- Raison : un accord ne prouve pas la justesse (E-1) ; le relevé marque ce motif à part, et l'arbitre de phase 1 ne le voit pas.
- Application : `banc_compilation/developpement/adjudication/outil/preparer_adjudication.py` (voir son `LISEZMOI.md`).

## E-6 (15/12) : une lettre doublée n'a pas toujours deux parents dans la ressource

- L'annotateur T l'a relevé. L'orchestrateur l'a vérifié dans `entrees/iconclass.pl` :
  - 46AA63 n'a qu'un parent, `enfant('46A63','46AA63',8)` ;
  - 11HH(PETRONILLA)13 n'a qu'un parent, 11HH(PETRONILLA)1.
- Le générateur de feuilles n'est pas en cause : il rend tous les parents de la ressource.
- Le § 4.10 suppose deux parents (cas 44GG522). La v2.2 doit dire comment marquer une lettre doublée quand la
  ressource ne lie pas le parent qualifié. L'adjudication compare ces unités en tenant compte de ce point.

## E-7 (15/12) : d'autres défauts de la ressource (même nature que E-4)

Les annotateurs les ont relevés ; l'orchestrateur les a vérifiés dans `entrees/iconclass.pl` :
- **92L7213.** Le libellé fr (l. 311439) est « activités et relations non-agressives, amicales ou neutres de Chiron ».
  Le libellé en (l. 245321) est « (story of) Chiron - most important deeds ». Les deux langues ne disent pas la même
  chose.
- **95B(POLYXENA).** Le libellé fr (l. 314939) est « (histoire de) Scylla ». Le libellé en est « Polyxena ».

Ces défauts sont à verser au relevé des défauts propres aux ressources (chantier B). Pour une unité dont l'autre
langue est fautive, l'adjudication ne la retient pas comme source.

## E-8 (15/12, lecture première du lot 04 de l'adjudication)

- **92L72168 (unité 51184852), parent fr 92L7216.** Le parent français se lit « Chiron - attributs », incohérent avec la notation ; le parent
  anglais est cohérent. Défaut de ressource, même nature que E-4 et E-7 ; l'adjudication suit l'autre langue.
- **Feuille de 73B3 (unité ddb3a703), enfant 73B31.** L'enfant « by Mary » rendrait trop étroite toute lecture fidèle
  au libellé « by the priest » : conflit interne à la feuille (libellé contre enfant). L'enfant n'exclut aucune lecture
  du libellé (même pratique que K21 de l'arbitre A1). À examiner au relevé des défauts de ressource.

## E-9 (15/12, lectures premières des lots 05 et 07 de l'adjudication)

- **11H(LUKE)52 (unité 5a6fb55f).** Le libellé fr est « St Luc montrant le portrait à la Madone » (txt_fr_0_1.txt) ; le
  libellé en est « St. Luke showing the portrait of the Madonna ». Le fr fait de la Madone la destinataire, l'en en fait le
  sujet du portrait. Les deux scènes existent dans l'iconographie : c'est une divergence entre les langues, pas
  nécessairement un défaut d'une seule. Vérifiée par l'orchestrateur dans les textes de la ressource. À verser au relevé
  des défauts de ressource (chantier B) ; l'adjudication juge chaque langue sur son propre libellé.
- **Parent fr de 2f8c4d84 : « (histoire des) Danaïdes ».** Signalé par l'arbitre A5 comme défaut de la ressource
  (incohérent avec la notation, l'arbitre a suivi le parent anglais). Non encore vérifié par l'orchestrateur.

## E-10 (15/12, lectures premières des lots 09 et 10 de l'adjudication)

- **11H(JOHN)4 (sœur citée à la feuille ff1dcede).** Libellé fr : « autres métamorphoses de femmes (avec NOM) en eau, air ou
  un autre élément (+ variante) » ; libellé en : « the apostle John the Evangelist; … - non-miraculous activities and events
  ~ male saint ». Le fr est sans rapport avec la notation. Vérifié par l'orchestrateur (txt_fr_0_1.txt) ; même nature que
  E-7. L'adjudication ne prend pas ce libellé comme source.
- **98B(VESPASIAN)9 : libellé fr écrit en anglais** (signalé par A9) ; **71N1342 : « Elisha's servant » (en) contre « Élisée »
  (fr)** (signalé par A10). Non encore vérifiés par l'orchestrateur ; chaque langue est jugée sur son propre libellé.
  À verser au relevé des défauts de ressource (chantier B).
