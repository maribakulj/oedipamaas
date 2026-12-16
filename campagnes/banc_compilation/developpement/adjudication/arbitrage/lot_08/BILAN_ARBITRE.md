# Bilan de l'arbitre A8 : lot 08, vague 4 (15/12/2026)

## Périmètre

- 47 unités, toutes décidées.
- Sorties :
  - `decisions/<notation>_<langue>.json` (47 décisions, schéma `decision-arbitre/2`) ;
  - `adjugees/<id>.json` (47 fiches, annotateur `adjudication`) ;
  - `regles_proposees.md` (A8-1 à A8-7).
- Textes appliqués :
  - guide v2.1 et errata ;
  - journal R-1 à R-36, figé (sha256 `e157fe31…6848`, inchangé à la fin du travail) ;
  - décisions de l'orchestrateur O-1 à O-18.
- Les décisions O-19 et suivantes ont été inscrites pendant mon second temps. O-19 ne touche aucune unité du lot 08 :
  aucun accord n'y est contraire à R-9.
- La lecture première est restée intacte : `sha256sum -c SCELLE_PREMIERE.sha256` donne 47/47 OK, et le scellé a
  toujours le sha256 `3f8cc5c5…6d30`.

## Comptes par classement

96 points sur 47 unités, soit 2,0 points par unité.

| classement | points | fiche fautive |
|---|---|---|
| erreur_annotation | 65 | X 26, Y 39 |
| erreur_des_deux | 22 | X et Y (22 chacune) |
| desaccord_de_forme | 9 | aucune |
| intrinseque | 0 | |
| lecture_ajoutee | 0 | |

- Retenue :
  - X : 42 ;
  - Y : 32 ;
  - premiere : 13 ;
  - nouvelle : 9.
- Erreurs imputées à chaque fiche (erreur_annotation et erreur_des_deux réunies) : X 48, Y 61.
- Types de points :
  - phi : 71, dont 13 points de sorte ;
  - constructions : 8 ;
  - etendue : 6 ;
  - marquage : 5 ;
  - representabilite : 3 ;
  - ambiguite : 2 ;
  - fonctions : 1.

## Ventilation O-11

Un point compte « avec règle » s'il a un champ `regles` non vide, ou s'il cite une règle A8-k dans son motif (O-13).

| classement | texte du guide seul | avec règle | dont règle A8 |
|---|---|---|---|
| erreur_annotation | 32 | 33 | 3 (A8-1, A8-2, A8-3) |
| erreur_des_deux | 12 | 10 | 2 (A8-5, A8-6) |
| desaccord_de_forme | 4 | 5 | 3 (A8-4 deux fois, A8-7) |

- Règles du journal citées :
  - R-25 ×9 ;
  - R-7 ×7 ;
  - R-23 ×5 ;
  - R-31 ×5 ;
  - R-19 ×3 ;
  - R-3, R-4 et R-28 ×2 chacune ;
  - R-10, R-11, R-13, R-14, R-16, R-27, R-32 et R-35 ×1 chacune.

### Points comptés à part

- **Points de rôle, patient ou theme (O-15) : 6.**
  - Unités : 628e70c7, 17b797e4, 7db38721, c91178c0, ce2bdc0b, 21d3c13e.
  - Ils sont classés selon R-7 (en erreur), qui est la dépendance nommée de O-15.
  - Le point `erreur_des_deux` de 3a2fcbb7 dépend aussi de R-7 pour l'une de ses composantes.
- **Points de sorte (O-8) : 13.** Chacun est écrit `l1.phi` avec la mention « Point de sorte (O-8) ».
  - Unités : 29092501, 2da2e0e8, 89f32b55, d7c09ebd, 5c80da08, 22847b7f, 14545aa1 (2 points), 1430110c, 8309b918,
    19df9797, 8d339fd6, fdb022ba.
- **Désaccords de forme dus à E-3 (clé à virgule) : 2.** Unités 21d3c13e et 8d339fd6.
  - Ils sont comparés modulo la clé, sans erreur.
  - Les fiches adjugées écrivent la clé selon A8-4.

## Accords rouverts

6 points, comptés à part (O-9).

- 4 de ces points retiennent ma lecture première : b7b082f8, 22e9d437, 22847b7f et 48552508.
- Les 2 autres ne la retiennent pas :
  - 0e0d2552 : ma première suivait l'accord de X et de Y, que R-F1 met en défaut ;
  - 0302ac2d : ma première s'écartait de l'accord X/Y, mais autrement que la décision.

| unité | point | fondement |
|---|---|---|
| b7b082f8 | l1.phi | O-9, texte explicite du 5.3 : une origine n'est pas une clé (clé « ANTOINE DE PADOUE ») |
| 22e9d437 | l1.phi | O-9, 5.3 : un groupe écrit avec majuscule dans les deux langues est un nom (MYRRHOPHORES) |
| 0302ac2d | l1.phi | O-9, R-25 : distincts dans l'aspect |
| 22847b7f | l1.phi | O-9, 5.3 : nom ISRAELITES |
| 48552508 | l1.phi | O-9, 4.3 : « l'argent » parmi les sujets du theme |
| 0e0d2552 | l1.phi | O-4 et O-14 : non-conformité R-F1 d'un accord |

Ces points sont à contrôler en priorité par un second arbitre, comme ceux des lots 03 et 10.

## Accords contraires à une règle née après eux, non rouverts (O-10)

Liste pour la réannotation de la v2.2 :

- 0302ac2d (43C751, en) :
  - « mischief » est un référent relié par `'s` (contraire à R-30) ;
  - « children » est en `entite` dans l'aspect (R-25 donnerait `concept`).
- 81735781 (31A35, en) : le toucher, dans l'aspect, n'est pas en sorte concept (R-25).
- 8b600958 (71C1291, en) : « to Abraham » est en rôle `destinataire` (R-3 donnerait une relation).
- 0220e8ff (11HH(SOPHIA)7, fr) : `lex:saint` pour « la sainte » (R-1).
- 29092501 (11H(JOHN GUALBERTO), fr) : D1 d'épithètes sur une chaîne d'appositions (R-15).
- 940705a5 (71P34, fr) : Darius est en `individu` dans l'aspect (R-25).
- 3a2fcbb7 (11H(BENEDICT)531, fr) : `lex:briser` pour « se brise » (A8-7 donnerait `lex:se_briser`).

### Accords non rouverts qui s'écartent de ma lecture première, sans règle en jeu

Ni O-4 ni un texte explicite du guide ne s'appliquent ; ces accords sont maintenus. Liste pour mémoire, car ils pèsent
sur l'ancrage :

- 14545aa1 : D1 `autre` ; verset écrit en événements.
- 22e9d437 : ambiguïté du numéral.
- 05bd3907 : un seul événement de tentation.
- 22847b7f : gloire en `theme`.
- 21d3c13e : D2 « traîné devant ».
- 1430110c : Sainte Famille héritée.
- fdb022ba et 8d339fd6 : épithètes coordonnées.
- b7b082f8 : type saint, doublé dans ma première.
- 4e756de5 : classe du résidu.
- 8b600958 : « army commander ».
- 48552508 : livre des Nombres.

## Unités touchées par O-16

fdb022ba (98B(PAETUS)8, en) et 8d339fd6 (98B(AQUILIUS, M'.)8, fr).

- Dans les deux unités, la fiche exemplaire HYPERIDES (« history »/« antiquité » en `concept`) l'emporte sur R-25 pour le
  cas exact qu'elle couvre.

## Ancrage

| mesure | points | taux |
|---|---|---|
| décision = lecture première | 80/96 | 83 % |
| lecture première = X | 46/96 | 48 % |
| lecture première = Y | 26/96 | 27 % |

- La décision s'écarte de ma lecture première (`premiere_differe: true`) dans 23 unités. Ce sont surtout des accords
  maintenus (liste ci-dessus) et des cas corrigés par une règle du journal que ma première n'appliquait pas.
- Méthode :
  - la table est tenue à la main, point par point, dans `ancrage.txt` (brouillon) ;
  - « égale » veut dire que la valeur que la première donne au point coïncide avec la valeur décidée, ou avec celle de
    X ou de Y.

## Unités non tranchées

Aucune.

## Dépendances possibles envers des questions ouvertes entre lots

Les observations de la vague 4 nomment deux questions ouvertes. Je n'ai pas vu leur détail : il se trouve dans les
dossiers des autres lots, que je n'ouvre pas. Mes décisions ne portent pas de mention `dependance`, puisque le schéma
n'a pas ce champ. Je liste ici les points qui peuvent en dépendre, pour que l'orchestrateur en juge.

- **Lecture de « implique » au § 6, pour le marquage.**
  - Points concernés :
    - 71C1291 en, `marquage:e12` ;
    - 71H751 en, `marquage:e8` ;
    - 11HH(SOPHIA)7 fr, `marquage:e4`.
  - J'ai lu « implique » comme une implication de sens par le parent, les contraintes étant prises avec leurs termes
    (le parent « Abraham et Abimélek… » implique deux figures).
  - 71P34 fr (`marquage:e8`, 4.3 et § 6) et 83(OVID, Metamorphoses II:90-110) en (`marquage:e1`, R-32) en sont plus
    loin.
- **Sorte d'un nom d'action écrit comme référent.**
  - Point concerné : 41B123 fr, `l1.phi` (`erreur_des_deux`).
  - Le motif juge, selon le 5.6, qu'un nom d'action est un événement. Il reproche à Y un référent `concept` que rien ne
    marque comme non figuré.

## Écarts entre mon validateur et les fiches des paquets

Sur 94 fiches (X et Y), mon validateur en rejette 3 :

- 023f9ee0 X : q_ref `'''s'`, avec le guillemet doublé à la manière de Prolog, que mon analyseur refuse.
  - C'est un écart de validateur, non une erreur d'annotation.
  - La fiche adjugée régénère son q_ref depuis Φ.
- 3a2fcbb7 X et 52fd5779 Y : notation `Racine(NOM)Suffixe` sans D8.
  - Les deux décisions classent ce défaut en `erreur_annotation`.

Mon validateur est aussi plus permissif qu'une lecture stricte du 7.1 sur un point : il accepte le q_ref de 628e70c7 Y,
où `nombre` est placé hors du `ou`. Le q_ref de la fiche adjugée de 628e70c7 est écrit à la main (`Q_MANUEL`) et passe
la lecture stricte.

## Vérifications

Tous les scripts sont dans le brouillon de A8, et tous ont été relancés après la dernière écriture.

- `valider.py` :
  - sur les fiches adjugées : 47 fiches, 0 erreur ;
  - sur les fiches des paquets : 94 fiches, 3 rejets (ci-dessus), consignés dans `ecarts_paquets.txt`.
- `valider_dec.py` : 47 décisions, 0 erreur. Il contrôle :
  - le schéma `decision-arbitre/2` ;
  - l'empreinte de la première, recalculée ;
  - la présence des fiches ;
  - l'unité et l'annotateur de la fiche adjugée ;
  - l'absence de A8-k dans `regles`.
- `strict.py` (lecture stricte du 7.1 sur les q_ref adjugés) : 0 problème.
- `rf1_mots.py` (approximation du contrôle R-F1 : les mots de l'union couvrent l'étendue du D1) : 11 constructions, toutes
  conformes. L'alignement de 940705a5 et de 0e0d2552 est expliqué dans le commentaire de leur fiche adjugée.
- `etendues.py` : il a relevé 6 écarts d'étendue entre X et Y, tous traités par un point `cN.etendue`.
- `comptes.py` : il donne les comptes de ce bilan.
- q_ref des fiches adjugées : chacun est régénéré depuis Φ au moment de l'écriture (`dec.py`, fonction `ecrire`), sauf
  pour 628e70c7, écrit à la main.
  - Un premier comparateur (`verif_qref.py`) a été abandonné. Il signalait 15 faux écarts, parce que l'analyseur perdait
    les constantes et ne renommait pas la variable d'événement des rôles.
