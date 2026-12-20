# Campagne B : préparation du pilote de relecture des désignations (19/12/2026)

> **Aucune relecture n'est faite, aucune clôture n'est attestée.** Ce document exécute la partie 3 des arbitrages de la
> propriétaire du 19/12 (campagne B). Il ne lance pas les 29 familles de relecture. Les numéros de registre des
> arbitrages du 19/12 sont attribués ailleurs (section XII du registre, F-38 et suivants) ; ce document n'en crée pas.

Dossier d'origine : `CLES_PRIORITAIRES.md` et `PROCEDURE_RELECTURE.md` du 17/12 (archivés sur `donnees/banc-graphes`,
`etudes_1712/campagne_b_1712/`). Données et scripts de ce document : `/home/user/donnees/campagne_b_1912/` (archivage :
§ 8). Aucune référence scellée, aucun jeu indépendant ni aucun script de construction de qualification n'a été ouvert.

## 0. Résumé

| arbitrage du 19/12 | ce qui est fait | où |
|---|---|---|
| Confirmer l'usage des clés du moteur, distinctes des clés `(+…)` d'Iconclass | appliqué : une clé est un couple (langue, `normaliser_nom`) ; les clés `(+…)` restent hors campagne | § 1 |
| Limiter le premier pilote aux personnes et groupes nommés | appliqué ; lieux, objets, techniques, artistes et auteurs hors pilote | § 1, § 6 |
| Recalculer les priorités sur un échantillon de véritables descriptions | 4 000 descriptions réelles (2 000 fr, 2 000 en), lues par le moteur : 0 échec | § 2, § 3 |
| Représentation explicite du périmètre des clôtures | spécification de la **portée** et du **postulat de portée** ; appliquée aux fiches ; implémentation dans K différée | § 5 |
| Préparer la résolution des défauts de compilation des noms, des appariements manqués et des 11HH | diagnostic complet (D1 à D4), mesuré sur la base compilée depuis `main` puis sur la prose réelle ; plan de résolution en trois lots | § 4 |
| Deux familles contrastées | **P-1 « Joseph »** (une clé, plusieurs référents) et **P-2 « Jupiter (Zeus) »** (plusieurs clés, un référent probable) ; fiches pré-remplies et kit du relecteur | § 6 |

**Ce que la prose réelle change** (§ 3) : la liste du 17/12 n'est que partiellement confirmée (14 des 48 clés n'ont aucun
texte réel, 13 restent dans le nouveau top 48) ; la queue des noms est longue (les 48 premières clés couvrent entre 14 %
et 34 % des occurrences de noms de personnes et de groupes selon le dénominateur) ; et beaucoup de noms d'une notice
réelle ne désignent pas une figure représentée (auteurs, donateurs, institutions). **La relecture humaine des
désignations ne peut, seule, rendre fiable le codage par nom** : elle doit venir après la correction des défauts de
lecture (§ 4) et se concentrer sur les clés à fort effet (S élevé), avec une portée explicite (§ 5).

## 1. Le sens de « clé » et le périmètre du pilote

- **Clé du moteur (confirmée).** Une clé est le couple (L, `normaliser_nom(Nom)`), lu par `designe(L, Cle, I)` et
  `exhaustif(designe(L, Cle))` (`NOYAU_0_4.md`, § 6). Les clés `(+…)` d'Iconclass (qui nuancent une notation, sans désigner
  d'individu) ne sont pas l'objet de la campagne.
- **Personnes et groupes nommés.** Le pilote ne relit ni les lieux, ni les objets, ni les techniques. Les noms d'artistes,
  d'auteurs et de donateurs, très fréquents dans la prose réelle, sont aussi hors pilote : ce ne sont pas des figures
  représentées (§ 3.3).
- **Clé d'un lieu homonyme d'une personne** (PARIS, la ville et Pâris de Troie ; ORLEANS, BOURBON…) : le pilote retient la
  variante **stricte** du classement (clés ambiguës exclues), pour ne pas mesurer la charge sur un cas atypique.

## 2. L'échantillon de descriptions réelles

| source | langue | textes | licence du texte (vérifiée le 19/12, URL et extraits dans le manifeste) |
|---|---|---|---|
| Joconde (export POP) | fr | 2 000 (267 musées ; 1 200 longs, 800 courts) | Licence Ouverte 2.0 (CGU de POP § 5.3) ; POP précise que les textes sont « pour partie soumis au droit d'auteur » |
| Cleveland Museum of Art, Open Access | en | 1 000 | CC0, y compris le champ `description` |
| Art Institute of Chicago, API | en | 1 000 | CC BY 4.0 pour `description` (attribution exigée) |

- **Méthode** : peinture, dessin, estampe, sculpture et arts décoratifs ; texte = titre + description (+ précisions sur
  le sujet pour Joconde), sans les champs d'indexation contrôlée ; **aucun filtre sur les noms propres** ; plafond de 60
  notices par musée ; graine 20261219 ; tirage rejoué à l'identique depuis les ressources brutes.
- **Séparation** : 4 000 identifiants source sont écrits dans `exclusion_qualification.txt`, à exclure de tout futur jeu
  de qualification qui emploierait des descriptions réelles (`QUALIFICATION_SEMANTIQUE.md`, § 4). Les identifiants des
  anciens tirages Joconde ne sont plus sur la machine : l'exclusion est faite par construction (empreinte de la référence
  sous 3 %), non vérifiée identifiant par identifiant.
- **Limites** : deux institutions seulement en anglais, qui ne décrivent que les œuvres commentées (la strate courte n'y
  existe presque pas) ; strates et plafonds non proportionnels (taille effective de Kish : 661 en fr, 1 843 en en ; les
  parts pondérées sont données) ; prose catalographique ; Joconde change chaque semaine (un rejeu à une autre date donne
  d'autres octets).

## 3. Les priorités recalculées

Lecture par le moteur (base compilée depuis `main` au commit `16e54e6`, UDPipe 1, un texte par appel) : 4 000 textes,
0 échec, 0 repli ; 6 901 faits `nom` en fr, 14 458 en en ; 3 464 et 6 553 clés distinctes.

### 3.1 La tête du classement (personnes et groupes nommés, deux langues)

PARIS (en 74 textes, fr 66 ; la ville domine très largement), CHRIST (en 63, fr 28), JESUS (fr 36), GOD (en 35, ambigu),
LOUIS (fr 32), HENRI (fr 24), VIERGE (fr 21), BUDDHA et VIRGIN (en 21), MARIE (fr 20), JOHN (en 20), JOSEPH (fr 18, en 13).
Les figures mythologiques (APOLLO, BACCHUS, VENUS, JUPITER, ZEUS, DIANA) entrent dans le top 48 ; aucun des huit groupes
dénombrés du 17/12 n'apparaît dans la prose réelle ; le seul groupe nommé fréquent est MAGI (7 textes), dont la clé
n'est requise par presque aucune notation (S = 1).

### 3.2 Comparaison avec les 48 clés du 17/12

| mesure | valeur |
|---|---|
| clés du 17/12 sans aucun texte réel | 14 (dont 2 clés A) |
| clés du 17/12 lues dans au moins 3 textes réels | 24 |
| clés du 17/12 conservées dans le nouveau top 48 | 13 (35 entrées, 35 sorties) |
| corrélation de rang (Spearman), 33 clés A : rang ancien contre fréquence réelle | 0,54 (bootstrap 95 % : 0,20 à 0,73) |

L'ordre ancien est partiellement conservé ; **la liste ne l'est pas**. Le banc de développement reflétait son plan de test.

### 3.3 Concentration et rôle des noms

- **Part des textes avec un nom de personne ou de groupe** : borne basse (clés typées, au moins 3 textes) fr 20,8 %,
  en 44,1 % ; avec l'audit des noms rares (120 clés, un seul juge) fr ≈ 53 %, en ≈ 81 %.
- **Couverture des occurrences** (deux langues) : 10 premières clés 18 % (dénominateur typé) ou 7 % (corrigé par
  l'audit) ; 48 premières 34 % ou 14 % ; 100 premières 44 % ou 18 %. La relecture de 48 clés ne touche donc qu'une
  petite part des noms d'une prose réelle.
- **Clés lues sans aucune notation** : 89 % des clés fr, 92 % des clés en. La plupart sont des artistes, des auteurs, des
  donateurs ou des institutions, qui ne doivent pas avoir de notation. Les appariements manqués réels, attribuables à une
  variante de graphie, sont rares (4 clés fr par le trait d'union, aucune par les accents).
- **Rôle** : un nom d'une notice n'est souvent pas une figure (« donné par », « d'après Raphaël », « collection du duc
  d'Aumale »). Aucun critère de rôle n'existe aujourd'hui dans la lecture. C'est la distinction entre occurrence lexicale
  et désignation d'un référent (Q-R11, différée par la propriétaire) et la séparation des données documentaires (Q-R4) :
  elle n'ouvre pas de chantier ici, mais elle borne ce que la campagne B peut apporter.

Hypothèses du noyau (`designation_supposee`) mesurées sur les 705 textes qui portent une clé des familles candidates :
92 des 111 clés de personnes et de groupes mesurées en ont au moins une (80 documents interrompus par le délai de 30 s :
borne basse).

## 4. Les défauts de noms : diagnostic et plan de résolution

Base compilée depuis `main` (`/home/user/donnees/base_main_1912/`, 81 394 lignes de requêtes). Fréquences réelles : § 3.

| défaut | cause exacte | étendue (base) | fréquence réelle | correction proposée | décision requise |
|---|---|---|---|---|---|
| **D1a** trait d'union conservé dans la clé (JEAN-BAPTISTE : 0 notation ; JEAN BAPTISTE : 110) | `socle/noms_propres.pl:21` | 75 clés fr, 14 en | 15,9 % des textes fr ont une clé à trait d'union ; 4 appariements manqués réels | **clé v2 versionnée** (traits d'union, tirets, apostrophe typographique), v1 gardée pour T1/T2 par un paramètre | oui, de l'orchestrateur (§ 4.2) |
| **D1b** mot en minuscule lu comme partie d'un nom (« angel Raphael ») | `socle/interpretation.pl:173` | 248 formes de libellés | 5,3 % des textes fr, 11,3 % en | majuscule exigée pour un mot de nom, sauf particules | non (correction de lecture) |
| **D1c** complément « of / de » non joint (« Joseph of Arimathea » lu Joseph) | `socle/interpretation.pl:198` | 1 175 notations au motif | 228 textes fr, 305 en à paires disjointes | jointure « NOM de/of LIEU » par les sens de lieu de WordNet, à mesurer sur la prose réelle avant adoption | non |
| **D2** clés parasites (CHRIST dans 11H(JOSEPH), PARIS dans 11H(DENIS), MARY dans 11H(JOACHIM), 25 noms pour les Quatorze auxiliaires) | `socle/definitions.pl:486` (nom unique gardé sans contrôle), `:474` (mots clés « (St) ») | 1 038 clés parasites sur 43 892 ; 514 notations | non mesurée directement (faux positifs de codage) | règle générale : **R-C** (complément d'un nom de relation exclu) et **R-K** (mots clés qui nomment au moins deux personnes), appliquées après le filtre existant ; suppression pure : 0 clé ajoutée, 0 clé de notation perdue ; 13 lignes sur 81 394 changent de statut | non (compilation, sans invariant du noyau) ; revue ciblée |
| **D3** notations à lettre doublée non compilées | `socle/requetes_iconclass.pl:213` et `:726` : la lettre doublée **de la notation** (11HH), jamais un nom entre parenthèses (ISAAC, ANNE sont compilés) | 5 607 notations ; 1 386 individus nommés, dont 1 306 en 11HH | 0,5 % des textes fr, 1,2 % en | lever l'exclusion pour les seuls types `individu` et `recit` (mesuré : 187 lignes compilées, 2 585 partielles, aucun effet sur les autres lignes) | **oui, de la propriétaire** : le sens d'une lettre doublée pour un individu nommé |
| **D4** pli des accents asymétrique et incomplet (JÉRÔME → JERÔME ≠ JEROME ; Œ non plié ; 22 clés finissent par `;`) | `socle/noms_propres.pl:21-28` | 88 lettres sur 94 non ou à moitié pliées | 2,7 % des textes fr, 4,5 % en | même clé v2 : pli après la mise en capitales, `œ` → `OE`, ponctuation finale retirée ; Pâris et Paris restent fusionnés | avec D1a |

### 4.1 Ordre de résolution proposé

1. **Lot 1, sans décision** : D2 (R-C + R-K) et D1b. Corrections de compilation et de lecture, sans invariant du noyau ;
   tests écrits d'après la spécification par un autre agent, revue ciblée (les requêtes compilées alimentent le
   codage). Mesure avant et après sur l'échantillon réel et sur le banc de développement, défavorables gardées.
2. **Lot 2, après la décision du § 4.2** : la clé v2 (D1a, D4). Elle touche `normaliser_nom`, lue par les requêtes, le
   noyau (`k/cle_noyau.pl`) et le compilateur de K : reconstruction de toutes les bases, contrôle INV-N1 (collisions
   rapportées, pas fusionnées). D1c ensuite, mesuré sur la prose réelle.
3. **Lot 3, après la décision de la propriétaire** (Q-B2, § 7) : D3. Option prudente en attendant : compiler ces lignes en
   `partielle` avec une raison propre (`lettre_doublee_trait_implicite`) : le candidat existe, l'établissement non.

Le relecteur humain n'est pas sollicité avant le lot 1. Les fiches du pilote donnent déjà les variantes v1 et v2 des
clés (§ 6), pour que la relecture ne dépende pas de l'ordre des corrections.

### 4.2 Clé v2 : position de l'orchestrateur

`SPECIFICATION_K.md`, § 4 dit `normaliser_nom` « figée pour T1/T2 » et prévoit que les index soient « reconstruits avec
ces clés, et versionnés ». Une **clé v2 versionnée**, la v1 restant celle de T1/T2, respecte cette règle sans la dégeler.
C'est un choix technique conforme aux décisions existantes : il ne demande pas d'arbitrage de la propriétaire. La v2 ne
plie pas plus que la clé de recherche de la spécification (Pâris et Paris restent une clé ; la distinction est une
affaire de K, pas de clé). Le lot 2 suit la condition de Q-A1 (§ 5.4).

### 4.3 Points différés, sans chantier ouvert

- Les épithètes dans un nom (ATHANASIUS THE GREAT, DOMINICAN, ROMAN) et les paires « A & B » (COSMAS & DAMIAN).
- « le Baptiste » comme désignation : Q-R11, différée.
- Le critère de rôle (figure, auteur, donateur) : § 3.3.

## 5. La portée explicite des clôtures

### 5.1 Le problème

`exhaustif(designe(L, Cle))` n'a pas de périmètre : il dit que **tous** les individus de clé Cle sont connus. Une source
ou un relecteur ne peut attester qu'une liste **relative à un corpus** : « tous les Joseph du canon biblique (Nova
Vulgata) ». L'arbitrage du 19/12 interdit le passage implicite de l'un à l'autre : « une attestation relative à un corpus
ne peut pas être transformée implicitement en exhaustivité globale ».

### 5.2 La représentation

1. **La portée est un terme de K**, identifié et versionné :
   `portee(Id, Corpus, Edition, Date, TypesIndividus, Langues)`,
   par exemple `portee(p_vulgate, 'Nova Vulgata', 'editio typica altera', '2026-12-19', [personne], [la, fr, en])`.
2. **La relation d'exhaustivité porte sa portée** : l'espèce `exhaustivite_designation` passe de
   `[L, Cle, Individus]` à `[L, Cle, Individus, IdPortee]`. Elle affirme seulement « dans la portée P, les individus de
   clé Cle sont exactement ceux-ci ». Elle se juge comme toute relation (source, méthode, `perimetre` du jugement).
3. **Le passage au domaine du K est un postulat distinct et affiché** : `postulat_de_portee(IdPortee, Perimetre, L, Cle)`,
   un `postulat/6` ordinaire (énoncé « hors de P, aucun individu de clé Cle n'est pertinent pour le domaine Perimetre »,
   justification, version de la sémantique, cas, **au moins un contre-exemple testé**, `SPECIFICATION_K.md`, § 2.5).
4. **Compilation** : `exhaustif(designe(L, Cle))` n'est compilé que si une relation d'exhaustivité **et** un postulat de
   portée de même (L, Cle, IdPortee) sont présents. Le fondement compilé est le plus faible des deux : **`postulat`**,
   affiché dans `qualification.postulats` avec les deux identifiants (la relation attestée et le postulat de portée).
   Le noyau ne change pas : il lit `exhaustif/1` et `fondement/2` comme aujourd'hui.
5. **Invariants nouveaux du valideur de K** :
   - INV-X3 : une relation `exhaustivite_designation` sans portée déclarée est refusée, sauf d'origine
     `postulat_reference` (elle est alors elle-même un postulat) ;
   - INV-X4 : un postulat de portée cite une portée déclarée et porte au moins un contre-exemple ;
   - INV-X1 et INV-X2 inchangés (membres attestés ; liste égale aux individus de Dom(L, Cle)).
6. **Compatibilité** : aucune source de clôture n'est déclarée à ce jour (`compiler.pl`, `exhaustivites_designation/8`) ;
   la forme à trois arguments n'a pas d'usage en production. Elle reste lue pour les postulats de référence existants
   (K synthétique de la campagne A), qui gardent leur sens.

### 5.3 Ce que cela entraîne

- **Une clôture attestée par source ou par relecteur ne rend jamais, seule, une conclusion inconditionnelle exploitable
  pour l'entraînement** : le postulat de portée la conditionne, et il est affiché. C'est la conséquence directe de F-1
  (réserves) et de Q-A4 (a) : accessible, inexploitable pour des données d'entraînement fiables.
- Ce que la relecture apporte quand même : un postulat **étroit, nommé et testable** (« hors du canon, aucun Joseph n'est
  pertinent pour l'iconographie chrétienne ») à la place de `designation_supposee` sur la clé entière, et une mesure
  possible de ce postulat : la part des occurrences réelles d'une clé dont le référent tombe hors de la portée (étape 7 de
  la procédure, sur l'échantillon réel). Cette mesure **estime** le postulat ; elle ne le transforme pas en attestation.
  Le faire est une décision de la propriétaire (Q-B1, § 7).
- **Implémentation différée** après le pilote : modification critique de K (format, qualifieur, compilateur, valideur),
  avec revue ciblée. Les fiches du pilote portent déjà la portée (§ 6) ; l'export vers K attendra.

### 5.4 Lien avec Q-A1 (campagne A)

Q-A1 (a) (le constructeur émet en `complet` les alias, distinctions et désignations non attestés avec leur fondement)
doit être prête avant la construction du K de la campagne B. Aucune construction de K n'est faite ici ; l'export des
fiches vers K (étape 8 de la procédure) attend Q-A1 (a) et l'implémentation du § 5.2.

## 6. Le pilote : deux familles contrastées

| famille | contraste | clés relevées (base ou corpus réel ; aucune inventée) | candidats Iconclass |
|---|---|---|---|
| **P-1 « Joseph »** | une clé, plusieurs référents (Joseph de Nazareth, le patriarche, Joseph d'Arimathie ; homonymes hors Bible) ; clé parasite connue (CHRIST dans 11H(JOSEPH)) ; défaut D1c (« Joseph of Arimathea ») ; portée bornable par un corpus (le canon) | 9 : fr et en JOSEPH, JOSEPH DE NAZARETH, JOSEPH OF ARIMATHAEA, JOSEPH D'ARIMATHIE ; fr `JOSEPH;` (défaut D4) | 288 notations, dont 4 à nom entre parenthèses |
| **P-2 « Jupiter (Zeus) »** | plusieurs clés, un référent probable, selon la tradition (latine, grecque) : l'alias JUPITER = ZEUS est-il certain ou incertain, et dans quelle portée ? homonyme astronomique (la planète) ; portée sans canon fermé | 5 : fr et en JUPITER, ZEUS ; en JOVE (corpus seul) | 126 notations |

- **Les Mages ont été écartés** : aucune notation à nom entre parenthèses, clés jamais requises pour les membres ; une
  clôture n'aurait eu aucun effet sur le codage. Leur fiche est gardée (`pilote/ecartees/`). Les huit groupes dénombrés
  du 17/12 n'apparaissent pas dans la prose réelle : aucun groupe nommé ne justifie aujourd'hui une relecture pilote.
- **Hors lot 1, sans 11HH** : aucune des deux familles n'est une sainte (D3 ne les touche pas) ; P-1 est du lot 1 du 17/12,
  ce qui s'écarte du § 6.3 de la procédure (pilote hors lot 1). L'écart est voulu : Joseph est l'une des clés à plus fort
  effet sur la prose réelle (S ≈ 250) et le pilote doit mesurer une famille représentative. Ses fiches seront refaites sur
  une version neuve si la famille entre dans un lot.
- **Fiches et kit** (`/home/user/donnees/campagne_b_1912/pilote/`) : fiches A à I pré-remplies, **vides de tout
  jugement** ; portée structurée au champ B et ligne obligatoire au champ G (« cette clôture vaut pour la portée X ; elle
  n'affirme rien hors de X ; sa transposition au domaine du K exige un postulat de portée distinct, affiché ») ; variantes
  de clés v1 et v2 ; durées par phase ; consigne d'une page ; journal en ajout seul chaîné par empreintes ; calcul des
  clés. Aveugle : aucun texte, aucune sortie du moteur sur un texte ; seulement les clés, leurs effectifs agrégés et les
  libellés d'Iconclass. 57 tests (chaîne d'empreintes, refus de réécriture, clés v1 égales à `normaliser_nom` du moteur sur
  plus de 2 000 noms et tous les points de code).
- **Avenant à `PROCEDURE_RELECTURE.md`** : le champ B devient la portée structurée ; le champ G cite la portée ; le § 9,
  point 1 est réglé par le § 5 ci-dessus. Le § 8 sera réécrit avec les durées mesurées du pilote, sans effacer
  l'estimation du 17/12.

**Ce qui reste avant le lancement du pilote** : le lot 1 du § 4.1, puis la désignation d'un relecteur (§ 9, point 6 de la
procédure, question à la propriétaire quand le dossier est prêt).

## 7. Questions regroupées pour la propriétaire (aucune ne bloque les autres travaux)

> **Tranchées le 20/12** (registre, section XIV) : voir le § 9. Le texte ci-dessous est gardé tel qu'il a été soumis.

- **Q-B1. Mesure d'un postulat de portée.** Faut-il estimer, sur des descriptions réelles, la part des occurrences d'une
  clé dont le référent sort de la portée, et publier cette estimation à côté du postulat ? (a) oui, comme instrument de
  diagnostic, sans effet sur le fondement (recommandé) ; (b) non ; (c) oui, et une portée dont l'estimation passe un seuil
  préinscrit pourrait fonder autre chose qu'un postulat (contraire à l'esprit de F-1 : déconseillé).
- **Q-B2. Lettre doublée d'un individu nommé (D3).** (a) Pour un individu nommé (11HH(BARBARA)), la lettre doublée
  n'ajoute rien au nom : lever l'exclusion pour les types `individu` et `recit` (recommandé ; mesuré sans effet de bord) ;
  (b) compiler ces lignes en `partielle` seulement ; (c) garder l'exclusion.
- **Q-B3. Relecteur du pilote.** Qui relit les deux familles, avec quel code, et si « nommé » veut dire nommé dans K ou
  dans une table gardée hors du dépôt (procédure, § 7.4). À poser quand le lot 1 sera fait.
- **Q-B4. Archivage public des textes de notices.** Joconde est sous Licence Ouverte, mais POP précise que les textes sont
  « pour partie soumis au droit d'auteur » ; Cleveland (CC0) et AIC (CC BY 4.0) le permettraient, mais `NOTICES.md` de la
  branche de données affirme qu'elle ne contient aucune notice de musée. Par prudence, aucun texte n'est archivé (§ 8) ;
  seuls les identifiants, les empreintes et le moyen de les régénérer le sont. Faut-il archiver les textes CC0 et CC BY
  (et amender `NOTICES.md`) ?

## 8. Données et reproduction

| contenu | chemin local (`/home/user/donnees/campagne_b_1912/`) | archivé sur `donnees/banc-graphes` (`etudes_1912/campagne_b_1912/`, commits `1d7f96c2` et `417cd073` ; voir § 9.6) |
|---|---|---|
| échantillon réel, manifeste, liste d'exclusion | `corpus/`, `outils_corpus/` | manifeste, licences, liste d'exclusion et scripts ; **aucun texte** : ni Joconde (Q-B4), ni Cleveland et AIC (la branche déclare dans `NOTICES.md` ne contenir aucune suite de 12 mots commune avec des notices de musées) ; les fichiers filtrés ou retirés sont décrits, avec empreinte et régénération, dans `NON_ARCHIVES.md` |
| diagnostic D1 à D4 | `diagnostic_noms/` | oui |
| priorités recalculées | `priorites_reelles/` (`RESULTATS.md`, `outils/rejouer_tout.sh`, ≈ 1 h 40) | oui, sans les lignes qui recopient des textes de notices (14 fichiers filtrés, 14 retirés) |
| fiches et kit du pilote | `pilote/` (`outils/rejouer.sh`) | oui |

Base compilée : `/home/user/donnees/base_main_1912/` (construite depuis `main`, 25 min ; écarts : libellés lus par
UDPipe 1, sans registre C14) ; non archivée, régénérable par `diagnostic_noms/scripts/construire_base_main_1912.sh`.

Observations hors périmètre, gardées : la segmentation d'UDPipe dépend du lot (lecture un texte par appel) ; la commande
complète `commande.pl` consomme environ 4 Go par processus et dépasse sa pile vers 120 à 170 documents (contournement par
blocs de 50 dans la mesure `hyp`).

## 9. Arbitrages du 20/12 et compléments de méthode

Les décisions sont inscrites au registre (`REGISTRE_DECISIONS.md`, section XIV) ; ce paragraphe dit seulement comment la
campagne B les applique.

### 9.1 Les cinq axes, appliqués à la campagne B

| axe (arbitrage du 20/12, § 1) | ce qui le touche dans la campagne B | ce qui ne suffit pas à le régler |
|---|---|---|
| fidélité de la compilation au libellé et à la notation contextualisée | D2 (clés parasites), D3 (lettres doublées) | qu'une notation soit compilable |
| fidélité de la représentation du texte | D1b (minuscules), D1c (« of / de »), clé v2 (D1a, D4) | qu'un nom soit lu |
| validité formelle de la conclusion | portée et postulat de portée (§ 5) ; INV-X3, INV-X4 | qu'une liste soit relue |
| pertinence empirique du code | rôle des noms (§ 3.3) ; mesure des référents hors portée (Q-B1) | une clôture, même attestée |
| exploitabilité pour l'entraînement | fondement `postulat` de toute exhaustivité compilée ; F-1 (réserves) | une fréquence observée |

Chaque mesure de la campagne déclare l'axe qu'elle mesure ; une amélioration sur un axe n'est jamais reportée sur un autre.

### 9.2 Q-B1 : référents hors portée (diagnostic seulement)

- **Objet** : pour une famille relue et une portée P, la proportion des occurrences réelles d'une clé dont le référent est
  hors de P (« Joseph » désignant un donateur, un roi, un peintre ; « Jupiter » désignant la planète).
- **Protocole** : tirage seedé des occurrences de la clé dans l'échantillon réel (§ 2), stratifié par langue et par
  institution ; jugement du référent par deux agents isolés qui ne voient ni le moteur ni la fiche, adjudication à
  l'aveugle des désaccords ; intervalle de Wilson (ou exact si l'effectif est petit) publié avec l'effectif ; résultat du
  premier lecteur publié aussi.
- **Ce que la mesure n'est pas** : une attestation d'exhaustivité, ni un critère qui change le fondement du postulat de
  portée (§ 5.3). **Ne pas observer de référent hors portée dans un échantillon ne prouve pas qu'il n'y en a pas** : on
  publie la borne haute de la proportion, jamais « aucun ».
- Faite après la relecture du pilote (la portée doit être écrite par le relecteur, pas par l'instrument).

### 9.3 Q-B2 : levée ciblée de l'exclusion des lettres doublées

- **Périmètre** : notations de type `individu` et `recit` dont la lettre doublée est le seul obstacle (variante V1 du
  diagnostic : 2 772 lignes). Classes, genres et scènes restent exclus.
- **Analyse de fidélité avant la levée**, ligne par ligne ou par classe d'équivalence :
  1. la requête compilée dit-elle ce que disent le libellé **et** la notation contextualisée (la lettre doublée a un sens :
     11HH = sainte) ? Un nom porté par une seule notation (11HH(BARBARA) sans 11H(BARBARA)) : le trait n'ajoute rien à
     l'individu ;
  2. un nom porté à la fois par 11H(X) et 11HH(X), ou dont la clé couvre des individus de sexes différents (ANNE,
     CHRISTINE / CHRISTIAN), ou un récit dont le libellé ne nomme pas la sainte : le trait distingue ; **`partielle`** avec
     la raison `lettre_doublee_trait_implicite` ;
  3. un cas indéterminé : **`partielle`**.
- **Compilable n'est pas fidèle, fidèle n'est pas qualifié.** La levée change seulement le statut de compilation ; la
  qualification d'une famille de notations reste celle de sa propre campagne. L'analyse de fidélité reçoit une revue
  ciblée (modification de la compilation qui alimente le codage).

### 9.4 Lots de correction

- **Lot 1** (D2 : règles R-C et R-K ; D1b : majuscule exigée) : spécifié d'après le diagnostic, implémenté, testé
  d'après la spécification par un autre agent, revu ; mesuré avant et après sur l'échantillon réel et sur le banc de
  développement, sur un ensemble commun de textes dont l'exécution est complète ; résultats défavorables gardés.
- **Clé v2** (D1a, D4) : inventaire des collisions (INV-N1 : rapportées, pas fusionnées), reconstruction versionnée de
  tous les index, clé v1 gardée pour T1/T2 et pour les états historiques ; une base porte la version de sa clé dans son
  manifeste.
- **D1c** après la clé v2, mesuré sur la prose réelle avant adoption.

### 9.5 Clôtures

La portée explicite est confirmée (§ 5). Raisonner **relativement** à une portée dans le noyau, sans supposer son
extension globale, est une étude à terme : elle n'est pas engagée avant la mesure d'utilité du pilote. D'ici là, le
§ 5.2 (portée dans K, postulat de portée affiché, noyau inchangé) est la seule représentation.

### 9.6 Pilote (Q-B3) et données (Q-B4)

- La relecture de Joseph et de Jupiter (Zeus) est préparée **après le lot 1** : les fiches sont régénérées sur la base
  corrigée (nouvelle version, l'ancienne gardée) ; la propriétaire désigne les relecteurs quand le dossier est prêt.
- Q-B4 appliquée le 20/12 : textes Cleveland (CC0) et AIC (CC BY 4.0, attribution) archivés publiquement dans des
  fichiers séparés par licence, avec provenance et licence par ligne, et une exception datée dans `NOTICES.md` de la
  branche de données (commit `417cd073`) ; textes Joconde en conservation privée seulement (licence de réutilisation
  incertaine), avec identifiants, empreintes et recette de récupération en public. Archive privée complète (campagne,
  base compilée, ressources brutes) dans le dossier privé du projet ; **restauration vérifiée** dans un dossier neuf :
  319 fichiers, 0 écart, base rechargée par SWI-Prolog.

