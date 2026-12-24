# Campagne B, lot 1 bis : D1c, noms joints par une particule (spécification v1, orchestrateur, 22/12)

## 0. Motif

Fiches du pilote v2 (`pilote_v2/COMPARAISON.md` § 4) : dans un texte, « Joseph of Arimathaea » et « Joseph d'Arimathie »
sont lus comme le nom `JOSEPH` plus un autre nom (`ARIMATHAEA`). `JOSEPH` désigne alors, à tort, Joseph de Nazareth
(`11H(JOSEPH)`, 25 notations, et les scènes qui l'exigent). C'est une **fausse désignation** : le défaut le plus grave
pour des annotations fiables. Même mécanisme pour « Mary of Egypt », « Catherine of Siena » sans titre, « Paris de
Troie »…

Aujourd'hui (`interpretation.pl`, `dans_grappe/2`, troisième branche), un nom propre complément d'un nom propre par
« de »/« of »/« d' » n'est joint au nom que si **un titre de saint est attaché** à la tête (« Saint Catherine of
Siena »). La condition évite « Crucifixion de Rubens », « Sacrifice d'Isaac », « Adoration of the Magi » (têtes que
l'analyseur étiquette parfois PROPN). On garde cette prudence, mais on ajoute une seconde voie, **guidée par la
ressource** : la jonction est faite quand le nom joint est un nom attesté par Iconclass.

## 1. Règle

R-J. Dans un texte de langue L, soit P une racine de grappe nom propre (tête) et T un nom propre dépendant de P par
`nmod` avec un mot de cas C (lemme ∈ {of, de, d', d’, du, des, von, van, da, di}), éventuellement suivi d'un article, d'un
seul tenant (`d_un_seul_tenant/4`). Si la condition actuelle (titre attaché) n'est pas remplie, T est joint au nom de P
**si et seulement si** la clé normalisée (`normaliser_nom/2`, clé v1 du moteur) de la forme jointe « mots du nom de P,
C, [article,] mots du nom de T » (graphie de surface du texte, élision sans espace : « Joseph d'Arimathie ») appartient
au **lexique des noms joints** (§ 2). Sinon, rien ne change (deux référents, comme avant).

R-J ne fait que joindre : elle ne crée jamais un mot du nom qui n'était pas déjà un mot du nom (P et T sont déjà des noms
propres ; C et l'article restent des mots de liaison, comme dans « Catherine de Sienne » aujourd'hui).

## 2. Lexique des noms joints (donnée de la ressource, non sortie du moteur)

Construit à la construction de la base, une fois, **depuis Iconclass seul** (pas depuis l'index des requêtes, pour
éviter toute circularité avec la compilation des libellés) :
- le nom entre parenthèses des notations d'individu (`11H(JOSEPH OF ARIMATHAEA)` → « JOSEPH OF ARIMATHAEA ») ;
- la tête des mots clés en/fr de la forme « Nom (rôle) » (`raisonnement:tete_mot_cle/2`) : « Joseph of Arimathaea (St.) »,
  « Joseph d'Arimathie (St) » ;
- ne sont gardées que les clés qui contiennent, entre deux mots, une particule de l'ensemble du § 1 (mot entier, ou
  élision d'/d’ collée au mot suivant).
Le lexique est un module Prolog de la base (`noms_joints_index.pl`), avec son empreinte, et il entre dans l'empreinte de la
base (péremption, comme les autres index). Il est **commun aux deux langues** (les listes de noms mêlent déjà les deux).
Pas de repli silencieux : si le lexique est absent, la lecture s'arrête avec une erreur explicite, sauf dans les tests
qui le fournissent.

## 3. Invariants

- I-J1. R-J ne change un texte que si le texte contient une forme jointe dont la clé est dans le lexique.
- I-J2. Sur un texte changé, la seule différence de lecture est la fusion de deux faits `nom` (P et T) en un fait `nom`
  joint (mêmes entités fusionnées, passage couvrant P..T) ; aucun autre fait n'apparaît ou ne disparaît, hors ce qui en
  découle mécaniquement (relation `de`/`of` entre P et T retirée).
- I-J3. Compilation des libellés : l'index des requêtes **ne doit pas s'affaiblir**. Tout changement d'une ligne d'index
  est listé ; une requête dont un atome `nom` devient `type`, ou dont une liste de noms perd sa seule clé propre, ou
  qui passe de `compilee` à `partielle` sans raison, ARRÊTE l'intégration (escalade).
- I-J4. Performance : le surcoût de lecture est linéaire (consultation d'un ensemble) ; mesuré sur les 1 015 caractères du
  cas D1b et sur le lot de la CI.

## 4. Exemples (tests d'après la spécification)

| texte | lecture attendue |
|---|---|
| « Joseph of Arimathaea holds the Grail. » | un nom `JOSEPH OF ARIMATHAEA` ; pas de `JOSEPH` seul |
| « Joseph d'Arimathie tient le Graal. » | un nom `JOSEPH D'ARIMATHIE` |
| « Saint Catherine of Siena » | inchangé (déjà joint par le titre) |
| « Joseph of Arimathea » (graphie absente du lexique) | inchangé : `JOSEPH` + `ARIMATHEA` (limite déclarée : alias, clés v2) |
| « The Adoration of the Magi » | inchangé (« ADORATION OF THE MAGI » n'est pas un nom du lexique) |
| « Crucifixion de Rubens », « Sacrifice d'Isaac » | inchangés |
| « Paris of Troy » | joint seulement si « PARIS OF TROY » est dans le lexique (le test vérifie la conformité au lexique, pas une valeur) |
| « Mary of Burgundy » (absent du lexique) | inchangé (limite déclarée : faux `MARY` possible, à mesurer) |

## 5. Mesures demandées (après la fusion de la PR #84 sur la reproductibilité de la lecture, bases reconstruites)

- index avant/après (I-J3), lexique (taille, exemples, empreinte) ;
- corpus réel de la campagne B (4 000 textes) : textes changés, noms joints obtenus, codes gagnés/perdus ; pour P-1 :
  désignations `JOSEPH` retirées au profit de `JOSEPH OF ARIMATHAEA`/`JOSEPH D'ARIMATHIE` ;
- deux exécutions du même état pour établir le bruit (attendu : nul après #84).

## 6. Hors lot

D1b (noms propres en minuscules), GRAAL (mot clé « Graal (Saint) » : inversion de « Saint-Graal », 2 notations ; laissé
au relecteur, affiché « hors famille » dans la fiche), graphies voisines (alias, clés v2).

## 7. Amendement v2 (orchestrateur, 22/12, après l'implémentation 4c7701b5 et les tests d'après la v1)

- **Lexique restreint aux individus (ambiguïté 2, cause des 309 lignes d'index changées).** Une clé n'entre au lexique
  que si elle vient d'une notation d'individu au sens d'Iconclass : une notation dont le code porte un nom entre
  parenthèses (`11H(…)`, `11HH(…)`, `92B(…)`, `95A(…)`…). Sources : (1) ce nom entre parenthèses ; (2) la tête des mots
  clés en/fr **de ces notations seulement**, de la forme « Nom (rôle) » où le rôle est un titre de saint au sens de A3
  (« (St) », « (St.) », « (Ste) », « (Saint) », « (Sainte) »… ) ou un rôle de personne déjà reconnu par
  `tete_mot_cle/2`. « FILS DE NOE », « NEF DES FOUS », « SONGE D'UNE NUIT D'ETE » sortent du lexique.
- **I-J3 précisé.** Une requête de libellé dont deux atomes (`nom` + `nom`/`type` reliés par `de`/`of`) deviennent un seul
  `nom` joint est un **changement de lecture** à lister et à justifier ligne à ligne, pas un affaiblissement ; le
  critère d'arrêt reste : `nom` devenu `type`, clé propre perdue, `compilee` → `partielle` sans raison. Après la
  restriction, toute ligne d'index changée est listée avec la clé jointe en cause.
- **Articles (ambiguïté 1).** L'article après la particule est lu dans l'ensemble existant étendu de `der`, `den`,
  `die`, `het`, `del`, `della` (mots entiers, en minuscules).
- **Apostrophe (ambiguïté 3).** Pour la seule consultation du lexique, `’` est ramenée à `'` dans la forme jointe du texte
  et dans les clés du lexique (pas de changement de la clé v1 ailleurs). Si l'analyse en `flat:name` de « d’ » empêche
  la jonction, c'est une limite déclarée, mesurée, non corrigée ici.
- **Chaînes (ambiguïté 4).** Un seul niveau : P de T. « A de B de C » : seule la jonction de la tête avec son complément
  direct est examinée (la plus longue clé du lexique qui commence à P et finit au dernier mot d'un complément direct
  d'un seul tenant).
- **Titre dans T (ambiguïté 5)** : hors lot (inchangé).
- **Lexique absent (ambiguïté 6)** : lecture acceptée (erreur au premier candidat ; la commande, au chargement).
  **Iconclass sans nom à particule (ambiguïté 7)** : lexique vide, sans erreur (un lexique vide est une donnée valide ;
  seul un lexique **absent** est une erreur).
- **Test existant `test_paires.pl`** : il reçoit un lexique fourni par le test (fixture, attendus inchangés), avec un
  commentaire qui cite ce paragraphe ; aucun attendu n'est modifié.
- **Base** : rebaser sur `origin/main` à jour (reproductibilité de la lecture, PR #84) avant toute mesure.

## 8. Décisions après la revue ciblée (orchestrateur, 23/12)

- **D1 (homonymes laïcs d'un saint du lexique : « Louis d'Anjou, roi de Naples » → `11H(LOUIS OF TOULOUSE)`)** : option (a),
  limite déclarée. Raisons : effet nul mesuré sur le corpus réel ; la règle est générale (aucune exception propre à un nom) ;
  la distinction entre homonymes relève du K de la campagne B (distinctions et clôture de portée déclarées par la
  relecture), qui est le mécanisme prévu pour cela ; le titre de saint attaché, déjà admis avant le lot, a le même risque.
  À remesurer avec le K de B ; si une désignation fausse est observée, l'option (c) (hypothèse propre aux désignations par
  R-J seul) sera spécifiée.
- **C1 (« d’ » analysé en `flat:name` par UDPipe en français)** : limite déclarée et mesurée (53 occurrences de « d’ » suivi
  d'une capitale dans 32 textes du corpus français ; « Joseph d’Arimathie » garde `JOSEPH`). La règle ’ → ' reste (sans
  effet tant que l'analyse est `flat:name`). Correction à traiter avec la lecture des grappes `flat`, hors lot.
- **C2** : tests de l'amendement v2 écrits d'après la spécification par un autre auteur que l'implémenteur, puis mutations
  rejouées sur la tête de la branche.

## 9. Précisions après les tests de l'amendement (orchestrateur, 23/12)

- **Source 2 du lexique** (lecture du § 7 fixée) : seuls les mots clés en/fr « Nom (X) » d'une notation d'individu dont
  le rôle X est un **titre de saint** (A3) entrent au lexique. L'élargissement à tout rôle a été essayé (23/12) : il
  ajoute 3 clés (« Icarus of Caria (King) », « Icare de Carie (roi) », « Chastelaine de Vergi (la) ») sans effet sur
  l'index, mais il admet aussi des noms de groupe (« Frères de la Merci (order) »). Il n'est pas retenu. Limite déclarée :
  un nom joint qui n'a qu'un rôle autre qu'un titre de saint n'est pas lu comme un seul nom. Les tests d'après la
  spécification qui attendaient ces clés suivent cette lecture.
- **Notation d'individu** : critère de l'implémentation (nom entre parenthèses et gabarit de personnes, plus 95A/95B) ;
  le critère littéral (tout nom entre parenthèses) ferait entrer des objets et des animaux (`25F35(BIRD OF PARADISE)`).
- **Chaîne** : seule « B de C » au lexique dans « A de B de C » : B et C sont joints (§ 1, un niveau par tête).
- **Articles** : comparés sans tenir compte de la casse ; « van de » n'est pas joint (`de` n'est pas un article) :
  limite déclarée.

## 10. Reconnaître un nom composé n'est pas identifier l'individu (orchestrateur, 24/12, arbitrage de Marcel du 24/12, § 4)

R-J est une règle de **lecture** : elle décide seulement qu'une suite « P particule T » du texte forme **un nom propre
composé**. Le lexique tiré d'Iconclass sert de critère de lexicalisation (la forme jointe est un nom attesté), **pas**
d'identification du référent. L'identification reste à la charge du noyau, inchangé :
- un fait `nom` du texte ne relie le référent à une notation que par une **hypothèse explicite**
  `designation_supposee(Mention, Cle, Cles)` (nature `designation`), portée par chaque preuve ;
- une preuve qui dépend de cette hypothèse a le statut `conditionnel`, la raison de non-établissement
  `hypothese_requise`, une certification positive fausse, et n'est pas exploitable (`exploitabilite.raison =
  conditionnel`) ; seule une connaissance attestée de K (`designe/3`, `exhaustif/1`, NOYAU_0_4 § 6) peut lever cette
  hypothèse, ce que ce lot ne touche pas.

Constaté sur la tête de la PR (commande publique, réglages par défaut, textes construits de la revue ciblée) :
« Louis d'Anjou, roi de Naples » donne `11H(LOUIS OF TOULOUSE)` avec l'hypothèse
`designation_supposee(_, 'LOUIS D''ANJOU', ['LOUIS D''ANJOU'])`, statut `conditionnel`, `hypothese_requise`,
certification positive fausse ; de même pour « Guillaume d'Aquitaine » et « Joseph of Arimathaea ». Sur le corpus réel,
aucun code des familles du pilote n'est `etabli`. L'ambiguïté d'un homonyme (§ 8, D1) reste donc représentée comme une
hypothèse et ne mène à aucune certification.
