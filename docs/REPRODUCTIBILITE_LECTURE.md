# Reproductibilité des conclusions : la lecture d'un texte dépendait de son lot (22/12/2026)

Objet : la priorité 1 du 22/12 (« identifier et résoudre la cause des divergences observées sur 12 textes parmi 600 lors de
deux exécutions du même état du moteur ; distinguer les effets du délai des éventuels défauts de déterminisme »).

## 1. Le constat d'origine

Mesure du lot 1 de la campagne B (`docs/CAMPAGNE_B_LOT1.md` ; détail : branche de données, `etudes_1912/campagne_b_1912/lot1/mesure/MESURE.md`,
§ 4). Deux exécutions de l'état « avant » (code `ec1dec2b`, base `base_main_1912`, commande, délai 30 s), sur 600 textes
réels complets dans les deux, avec des blocs de 50 documents de composition différente : 12 textes rendent des codes
différents (78 codes perdus, 32 gagnés) et 23 textes des hypothèses différentes (sens supposés : « island → earth »,
« porter → redouter »). Les textes durent bien moins que le délai. La cause n'avait pas été étudiée.

## 2. La cause : un défaut de déterminisme de la lecture, pas le délai

La commande lit tous les documents d'une langue d'un fichier d'entrée en **un seul appel d'UDPipe**
(`udpipe:analyser_lot/3` : les textes sont joints par une ligne vide). Sans l'option `--immediate`, UDPipe 1 lit toute son
entrée comme **un seul bloc** (`src/model/pipeline.cpp` : `getwhole` ; avec `--immediate`, `read_block`, c'est-à-dire un
paragraphe, jusqu'à une ligne vide). Son segmenteur est un réseau récurrent sur les caractères : sur un bloc unique, la
coupe des mots et des phrases d'un texte dépend des textes qui l'entourent et de sa position. Le même texte, dans deux
lots différents, n'est donc pas toujours lu de la même façon ; l'étiquetage et l'arbre suivent la coupe.

Preuves (scripts et sorties : archive privée du fil, § 7) :

1. **Un texte, deux lots.** `joconde:08940005280` : 179 codes seul et dans son bloc de l'exécution « avant », 156 dans son
   bloc du contrôle. Dans le bloc du contrôle, UDPipe lit « bras. » comme un seul mot (au lieu de « bras » et « . ») :
   « bras. » n'a aucun sens, et les codes du corps humain (`31A2541`…) tombent. Rejoué avec la commande sur les 7 premiers
   documents du bloc seulement : 179 (la lecture dépend aussi des textes qui suivent).
2. **Les 12 textes sur 12.** Chacun des 12 textes dont les codes changent est lu autrement par UDPipe dans son bloc de
   l'une et de l'autre exécution : coupe différente pour 7 (« bras. », « mains; », « neuf. », mots composés), catégories
   ou arbre différents pour 5 (« Redouté » nom propre ou verbe *redouter*, « Island » nom propre ou nom commun, « Pope »
   nom ou adjectif). Aucun autre mécanisme n'est nécessaire pour les expliquer.
3. **Les écarts « non attribués » du lot 1.** La mesure avant/après de D2 gardait 33 textes aux différences sans lien
   avec une liste de noms (`MESURE.md`, § 3 et § 4). Les trois états y avaient des blocs de même nom mais **pas de même
   composition** (les documents déjà rendus par une première passe n'étaient pas relancés, et ce n'étaient pas les mêmes
   d'un état à l'autre). Pour les 33 textes sur 33, la lecture d'UDPipe diffère entre le bloc de l'état « avant » et
   celui de l'état « d2seul » (qui ont le même `interpretation.pl`). Ces écarts sont donc du bruit de lecture, non des
   effets de D2.
4. **Un cas synthétique.** Un texte écrit pour l'essai (« La Vierge assise tient l'Enfant dans ses bras. ») répété
   400 fois entre des remplissages tirés au hasard (graine fixe) : 32 copies sur 400 (8 %) sont lues autrement que le
   texte seul ; 0 sur 400 avec `--immediate`.

Ce n'est pas un effet du délai : un même lot donne toujours la même lecture (UDPipe est déterministe à entrée égale), et
la lecture ne dépend pas de l'horloge. C'est un défaut de déterminisme **par rapport au document** : la sortie d'un
document dépendait des autres documents envoyés avec lui. Le contrat de la commande (une ligne par document) suppose le
contraire.

## 3. La correction

`oedipamaas/socle/udpipe.pl` passe `--immediate` à UDPipe : chaque paragraphe, donc chaque texte du lot, est segmenté à
part. Les positions (`TokenRange`) restent comptées depuis le début de l'entrée (contrôlé). Un texte n'a jamais de ligne
vide (`analyser_lot/4` les remplace par « espace + saut de ligne », même longueur) : un texte seul est lu exactement comme
avant. Le modèle reste chargé une fois par appel : le coût d'un lot ne change pas.
Un appel **direct** d'`udpipe:analyser/3` ou `/4` sur un texte qui contient une ligne vide le segmente désormais
paragraphe par paragraphe (`analyser_lot/4`, lui, retire ces lignes vides de chaque texte). Cette précision n'est pas écrite
dans `udpipe.pl` : le fichier entre dans l'empreinte de la base, et un commentaire de plus la rendrait périmée.

`outils/comparaisons/lemmes.py` (les lignes de base lexicales du banc comparatif), qui doit appeler UDPipe « avec les
mêmes options que le moteur » et lit aussi ses fragments par lots, reçoit la même option.

Test de non-régression : `tests/plunit/test_lecture_independante.pl` (lot **synthétique**, aucune notice de musée ; joué
par le job « chaîne complète sur extraits » de la CI, où UDPipe est installé). Sans la correction, 3 tests sur 4
échouent (une copie de la cible lue « bras. », un texte du contexte lu « tableau; », l'ordre du lot change la lecture) ;
avec elle, les 4 passent : chaque texte est lu comme seul, quel que soit l'ordre du lot.

## 4. Vérification sur les textes réels (code `ec1dec2b` + la correction, base `base_main_1912`)

- **Le bloc du contrôle** (50 textes) rejoué dans son ordre et dans l'ordre inverse (chaque texte y a un autre
  voisinage et un autre passé du processus) : `joconde:08940005280` rend 179 codes ; 49 documents sont identiques champ
  pour champ (hors temps) ; le 50e (`joconde:50060000286`) a les mêmes codes et le même statut décisionnel
  (`complet: true`) et ne diffère que par son diagnostic des conditions nécessaires, interrompu par le délai dans les
  deux exécutions (515 et 590 nécessaires interrompues, `complet_diagnostic` et `necessaire_etat` d'un code) : c'est un
  effet du délai, signalé dans la sortie (§ 5).
- **Les 600 textes du contrôle**, deux exécutions de blocs et d'ordres différents (blocs de 50, graine 20261221 ; blocs
  de 40, graine 7 ; deux processus par exécution, les deux exécutions en même temps, soit 4 processus sur 4 cœurs) :
  - **570 textes complets des deux côtés : 0 écart décisionnel** (codes, statuts, preuves, hypothèses, vérification), contre
    12 textes aux codes différents avant la correction ;
  - 557 de ces 570 ont aussi leur diagnostic des nécessaires complet des deux côtés : tous identiques champ pour champ (hors
    temps) ;
  - les 13 autres ont leur diagnostic des nécessaires interrompu par le délai dans au moins une exécution
    (`complet_diagnostic: false`) ; 12 en diffèrent, uniquement par ce diagnostic ;
  - 30 textes sont interrompus dans au moins une exécution (16 dans les deux, 14 dans une seule) : sous une charge de
    4 processus pour 4 cœurs, le délai de 30 s est atteint plus souvent (23 par exécution, contre 0 dans le contrôle
    d'origine, qui avait 3 processus). Ce sont des effets du délai, signalés, exclus de la comparaison (§ 5).

## 5. Le délai : ce qui dépend encore de l'horloge, et comment le lire

Le délai par document (30 s par défaut) reste, par construction, une source de variation entre exécutions. Elle est
**signalée** dans la sortie et ne touche que :

1. **Les documents interrompus** (`complet: false`, `interruption: {cause: "delai", phase}`) : ce qu'ils rendent dépend du
   moment de l'interruption, donc de la machine et de sa charge (`qualification` le dit). Le fil du banc l'a observé
   (fr-142, fr-156 : codes différents à chaque exécution ; la phase interrompue peut changer). Ils ne se comparent pas.
2. **Le diagnostic des nécessaires d'un document complet** (`complet: true`, `complet_diagnostic: false`,
   `interruption_diagnostique: {cause: "delai", necessaires_interrompues: N}`) : les champs décisionnels (codes,
   suffisantes, vérification) sont stables ; les champs de diagnostic (`necessaire`, `necessaire_etat`, `N`) varient.

Règle de comparaison entre deux exécutions : ne comparer que les documents `complet: true` des deux côtés ; ne comparer
les champs de diagnostic des nécessaires que si `complet_diagnostic` est vrai des deux côtés. Une variation hors de ces
deux cas est un défaut de déterminisme, à signaler.

## 6. Limites et risques restants, déclarés

- **Mesures antérieures.** Toute mesure faite par lots avec UDPipe (commande, harnais de c5 et `outils/vertical/coder.pl`,
  banc comparatif) contient ce bruit de lecture, de l'ordre de 2 % des textes. Deux exécutions **aux mêmes lots** restent
  identiques (c'est ce que le banc a vu : 75 945 couples identiques entre E7 et `main`) ; une comparaison entre lots
  différents ne l'est pas. Les résultats publiés ne sont pas recalculés ici ; une mesure qui en compare deux devrait être
  rejouée avec la correction. Après la correction, la lecture d'un texte change par rapport aux anciennes mesures pour les
  textes qui y étaient lus autrement que seuls.
- **Chaîne de la base.** `udpipe.pl` fait partie de l'empreinte du code des trois maillons de la base : une base
  construite avant la correction est désormais `index_perime`. La reconstruire (`swipl outils/base/reconstruire_chaine.pl
  BASE --tout --analyses=<libelles_lus.pl>`, recette du banc : environ 15 minutes) ; avec `--analyses`, les libellés ne
  sont pas relus et leur contenu ne change pas. La base intégrale lit les libellés avec Stanza (D18), non touchée par
  cette correction. La base de la CI lit ses libellés avec UDPipe par lots de 2 000 : sa lecture des libellés change pour
  ceux qui dépendaient de leur lot.
- **Stanza** (`OEDIPAMAAS_ANALYSEUR=stanza`) n'a pas été vérifié : il n'est pas installé dans cet environnement ; il lit
  aussi un lot en un appel.
- **Interruption avalée** (risque identifié, **non observé**) : sous le délai, une interruption asynchrone
  (`call_with_time_limit` de la lecture et de l'indexation, garde dure) qui tomberait dans un `catch(_, _, fail)` situé à
  l'intérieur d'un calcul tabulé ou mis en mémoire pour tout le processus (par exemple `specialisation:alternatives/2`,
  tabulé, qui appelle `catch(notation:analyser(...), _, fail)`) y laisserait une table complète mais fausse pour les
  documents suivants. Aucune des exécutions de ce fil ne le montre (§ 4). Un garde-fou possible : vider les tables et les
  mémoires après tout document interrompu ; non fait (coût et champ à mesurer d'abord).

## 7. Données

Les sorties brutes, les scripts de diagnostic et les journaux de ce fil sont dans l'archive privée
`/mnt/project-files/reproductibilite_2212/` (textes de musées : conservation privée). Aucun texte de notice n'est dans le
dépôt.

## 8. Le début d'un texte lu seul (23/12/2026)

**Constat** (fil « Préparer le pilote de la campagne B », base de `main` `a22866fa`). La lecture texte par texte (§ 3)
change 4 482 lignes de `requetes_index.pl` sur 81 394. Deux dégradations : « St. Joseph of Arimathaea » donnait les noms
JOSEPH et ARIMATHAEA dans des scènes de `11H(JOSEPH OF ARIMATHAEA)` (une fausse désignation de Joseph de Nazareth), et les
noms à apostrophe initiale passaient de 6 à 33 lignes (`'ANNA`, de « 'Anna selbdritt' with Joseph present », `73A2221`).

**Cause.** Avec `--immediate`, le segmenteur d'UDPipe 1 repart d'un état vide au premier caractère de chaque texte. Là, et
seulement là, il coupe une abréviation (« St. Adrian » lu « St » « . » « Adrian » ; « L. Junius Brutus » lu « L » « . »,
puis une autre phrase) et colle un guillemet ouvrant au mot qui suit (« 'Anna »). Au milieu d'un texte, la même suite est
bien lue. Dans les anciens lots, seul le premier texte de chaque lot était lu ainsi ; lus seuls, tous le sont. Sur les
libellés anglais distincts de la base : 645 commencent par une abréviation coupée, 260 par un guillemet collé ; aucun
libellé français.

**Correction** (`udpipe:relire_debuts/5`). Un texte dont la première phrase commence ainsi (`debut_defectueux/1`) est relu
une seconde fois, précédé de « . » (une phrase d'un seul point, puis une espace) : le segmenteur aborde alors le texte comme
une suite. La relecture est retenue si et seulement si ce point forme à lui seul la première phrase ; ses positions sont
ramenées de 2 caractères. La décision et la relecture ne dépendent que du texte : la propriété du § 3 reste vraie
(`tests/plunit/test_debut_de_texte.pl`, 7 tests, dont le lot retourné et deux lectures du même lot ; les 4 qui portent sur
la correction échouent sans elle). L'étiquetage et l'analyse se font phrase par phrase : la phrase du point ne change pas les autres. Stanza
n'est pas concerné. Le même code lit les descriptions des documents : un texte qui commence par « St. Jérôme » ou par un
guillemet est lu de la même façon.

**Bilan sur la base intégrale lue par UDPipe** (trois bases reconstruites sur `a22866fa`, `--udpipe --sans-registre` :
« avant » = sans `--immediate`, lots de 2 000 ; « seul » = `main` ; « corrigé » = `main` + cette correction) :

| | avant | seul | corrigé |
|---|---|---|---|
| requêtes `compilee` | 9 864 | 9 823 | 9 897 |
| requêtes `partielle` | 54 792 | 54 837 | 54 770 |
| requêtes `invalide` | 684 | 680 | 673 |
| lignes avec un nom à apostrophe initiale | 6 | 33 | 6 |
| lignes `11H(JOSEPH OF ARIMATHAEA)…` avec le nom JOSEPH seul | 0 | 2 | 0 |
| lignes avec un nom d'une seule lettre (« L », « C », « P ») | 73 | 316 | 89 |
| lignes différentes de « avant » | — | 4 482 | 2 712 |

- **De « avant » à « seul »** (4 482 lignes) : 934 lignes changent de noms, 288 de statut (108 `partielle` → `compilee`,
  146 `compilee` → `partielle`, 16 sortent d'`invalide`, 12 y entrent).
- **De « seul » à « corrigé »** (2 280 lignes) : 453 changent de noms, 142 de statut (103 `partielle` → `compilee`, 30
  `compilee` → `partielle`, 7 sortent d'`invalide`, dont 1 vers `compilee`). Des 30 passages à `partielle`, 28 reviennent à
  l'état « avant » ; les 2 autres, `11H(RUMBOLD)52` fr et `13C241` fr, sont des pertes nettes. La lecture coupée faisait de « St . Adrian as plague-patron » (`11H(ADRIAN)11`) une simple requête de nom, `compilee`, qui ignorait
  « as plague-patron » ; bien lue, c'est une scène `partielle` (`type(_, st)`, défaut connu, traité par le fil des
  arbitrages F-0 à F-30, règle R4).
- **De « avant » à « corrigé »** (2 712 lignes) : ce qui reste est l'effet propre de la lecture texte par texte, hors début
  de texte (644 lignes changent de noms, 177 de statut : 93 `partielle` → `compilee`, 59 `compilee` → `partielle`, 16
  sorties d'`invalide`, dont 1 vers `compilee`, 5 entrées, dont 2 depuis `compilee` ; le tableau donne les totaux). C'est le prix de la
  reproductibilité : il n'y a pas d'ancienne lecture « juste » à retrouver, puisqu'elle dépendait du lot.

**Effets de bord, déclarés** (revue ciblée de la PR #94). La relecture refait toute la segmentation du texte, pas seulement
son début : plus loin, elle peut couper autrement (`pre-modern` lu `pre` `-modern` dans `32B36`, comme avant #84 ; `sets`
lu `set` `s` dans un autre libellé). Un mot seul entre guillemets (« 'Anna » sans suite) est relu `'` `An` `na`. En
français, « St. Jérôme » est relu sans gain. Ces cas sont rares, mais la correction ne garantit pas que le reste du texte
soit mieux lu : elle garantit que son début l'est, et que la lecture ne dépend que du texte.

**Limites.** (1) Un guillemet collé que le segmenteur colle encore après le point (« 'Et in Arcadia ego' ») reste collé : 51
des 260 libellés. (2) Deux noms propres lus comme deux phrases (« Marcus Sextus », `98B(SEXTUS, M.)2`) ne sont pas repris :
la phrase du point ne change rien à ce cas. (3) Seul le début du texte est traité, pas celui d'un paragraphe intérieur
(un texte de document n'a pas de ligne vide : `analyser_lot/4` les retire). (4) Les données des trois bases (bilan ligne à
ligne, empreintes) : `/mnt/project-files/lecture_debut_2312/`.

