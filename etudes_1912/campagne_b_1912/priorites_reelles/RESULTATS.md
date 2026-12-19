# Priorités des clés de désignation sur des descriptions réelles (campagne B), 19/12/2026

Rôle : `python-engineer` (Sonnet 5.5). **Mesure seule** : aucune correction du moteur, aucun fichier du dépôt ni des dossiers d'entrée modifié, rien de commité.
Les tableaux de ce fichier sont générés (`outils/generer_tableaux.py`) depuis les TSV ; la prose est de l'agent (`RESULTATS.gabarit.md`).
Tout est rejouable par `outils/rejouer_tout.sh SORTIE` ; empreintes SHA-256 des entrées (avant et après) et des sorties dans `MANIFESTE.sha256` et `entrees_avant.sha256`.

> **Ce que ce document n'est pas.** Les types (personne, lieu, objet…) sont un **jugement de l'agent**, non vérifié par un tiers (`typologie_provisoire.tsv`). Une « clé » est ce que
> le moteur lit (`normaliser_nom/2` actuelle), pas un individu. Les fréquences décrivent de la prose de catalogue (Joconde) et de cartel (AIC, Cleveland), pas la population des œuvres.

## 0. Synthèse

- **Lecture** : 4 000 textes (2 000 FR Joconde, 2 000 EN AIC/Cleveland) lus par le moteur (UDPipe 1, un texte par appel) : 0 échec, 0 repli. 6 901 faits `nom` FR, 14 458 EN ; 3 464 clés FR, 6 553 EN ; 306 FR et 779 EN lues dans ≥ 3 textes (toutes typées).
- **Part des textes contenant au moins un nom de personne/groupe** : borne basse (clés typées, ≥ 3 textes) FR 20,8 % [19,0 – 22,6], EN 44,1 % [41,9 – 46,3], ensemble 32,4 %. Estimation avec l'audit des noms rares (n = 120, un juge) : FR ≈ 53 % [47 – 58], EN ≈ 81 % [75 – 85]. Les noms rares pèsent donc plus que les clés de tête : **la queue est longue**.
- **Concentration faible** : les 48 premières clés du critère A couvrent 34 % des occurrences de personnes/groupes typées (FR 69 %, EN 33 %) et, avec le dénominateur corrigé par l'audit, **14 %** (FR 23 %, EN 15 %). Les 10 premières : 18 % (typé), 7 % (corrigé). Même 100 clés ne dépassent pas 44 % (typé) / 18 % (corrigé).
- **Tête du classement** (textes ; langue) : PARIS (EN 74, FR 66, ville bien plus que Pâris de Troie : décision n° 1), CHRIST (EN 63, FR 28), JESUS (FR 36), GOD (EN 35, ambigu), LOUIS (FR 32), HENRI (FR 24), VIERGE (FR 21), BUDDHA et VIRGIN (EN 21).
- **Comparaison avec les 48 clés du 17/12** : 24 d'entre elles seulement sont lues dans ≥ 3 textes réels ; **14 n'ont aucun texte** (2 des 33 clés A). Le nouveau top 48 (critère A) garde 13 des anciennes clés : 35 entrées, 35 sorties. Spearman (rang ancien vs textes réels) : 0,54 sur les 33 clés A (bootstrap 0,20 – 0,73), 0,74 sur les 48 (0,53 – 0,87) : l'ordre est partiellement conservé, la liste ne l'est pas.
- **Clés lues sans notation** : FR 89 % des clés distinctes, 77 % des occurrences, 76 % des textes ; EN 92 %, 80 %, 97 %. Pour les clés typées personne/groupe : FR 51 % des clés (31 % des occurrences), EN 71 % (61 %). Une grande part de ces clés sont des artistes, auteurs et noms d'institutions, qui ne devraient pas avoir de notation ; les manques *attribuables à un défaut de lecture* sont mesurés § 7.
- **Défauts D1 à D4** (voir § 7) : trait d'union D1a (FR 310 clés, 7,1 % des noms, 15,9 % des textes ; EN 0,4 %) ; minuscule D1b (FR 5,3 % des textes, EN 11,3 %) ; « of/de » D1c (EN 5,7 % des textes avec nom joint ; paires disjointes FR 228 textes, EN 305) ; accents D4 (FR 2,7 % des textes, EN 4,5 %) ; saintes 11HH D3 (noms propres des 11HH : FR 0,5 % des textes, EN 1,2 %). **Appariements manqués réels** (clé sans notation dont la variante corrigée en a) : très rares (FR 4 clés, 17 occurrences par D1a ; D4 : 0).
- **hyp** (`designation_supposee`, 705 textes, 130 clés) : 623 documents « ok », 80 « interrompu » (délai 30 s, dépendant de la charge : hyp alors borne basse, ±1 d'une exécution à l'autre), 2 « erreur » ; 92 des 111 clés personnes/groupes mesurées ont hyp ≥ 1.
- **Décisions à prendre** (§ 11) : homonymes de tête (PARIS…), unité clé/référent, auteurs vs figurés, relecture de la typologie. Aucune correction du moteur n'a été faite.

## 1. Ce qui a été fait

| étape | outil (`outils/`) | sortie |
|---|---|---|
| 1. lecture des noms par le moteur, 4 000 textes, UDPipe 1, un texte par appel, genre inconnu, titre + `. ` + description comme la commande | `lire_corpus.py` + `lire_corpus.pl` (copie adaptée de `diagnostic_noms/scripts/lire_noms.pl`) | `lecture/faits_nom.tsv` (forme brute, clé du moteur, assertion, positions), `lecture/statuts.tsv` |
| 2. poids de tirage (post-stratification musée × strate en FR, institution × strate en EN), contrôlés contre `tirage.json` | `poids_tirage.py` | `poids/poids.tsv`, `poids/poids_resume.json` |
| 3. atomes `nom` de la base `main` : S, N par (langue, clé) | `extraire_nom_cles.py` (copie conforme du script du 17/12, SHA-256 `31260fce…`) | `nom_cles.tsv` |
| 4. fréquences réelles, agrégation, clés à typer | `freq_reel.py` | `freq/freq_reel.tsv`, `freq/nom_cles_agreg.tsv`, `freq/cles_a_typer.tsv`, `freq/resume_lecture.json` |
| 5. typage provisoire (jugement de l'agent) des 1 085 clés lues dans ≥ 3 textes ; audit de 120 occurrences rares | `typer_aide.py`, `echantillon_audit.py` | `typologie_provisoire.tsv`, `entrees_jugement/` |
| 6. hyp (`designation_supposee`) par la commande complète, sur les textes qui contiennent une clé retenue | `hyp_noyau.py`, `cles_pour_hyp.py` | `hyp/` |
| 7. classement, comparaison avec les 48 clés, couverture, parts de textes | `classer_cles.py` | `classement/` |
| 8. appariements manqués, D1 à D4, saintes 11HH | `defauts_d1_d4.py` | `defauts/` |

Entrées : corpus `/home/user/donnees/campagne_b_1912/corpus/` (4 000 textes ; limites dans son `RAPPORT_CORPUS.md`, § 5), base `/home/user/donnees/base_main_1912/` (compilée depuis `main` au commit `16e54e6`,
UDPipe 1, sans registre C14 : voir `diagnostic_noms/DIAGNOSTIC.md`, § 1), chaîne du 17/12 (`entrees_17_12/`, copies dont les SHA-256 sont ceux de `sources/MANIFESTE.md`).
Python (`python3 -I`) pour l'outillage de mesure, justifié comme la chaîne du 17/12 : instrument externe au moteur ; le moteur n'est appelé que par ses commandes Prolog.

### Lecture

| mesure | valeur |
|---|---|
| textes lus (fr / en) | 2000 / 2000 sur 2000 / 2000 |
| textes en échec (compte, part) | 0 (0.00 %) |
| lectures reprises texte par texte après échec d'un lot (repli visible) | 0 |
| faits nom (fr / en) | 6901 / 14458 |
| clés distinctes (fr / en) | 3464 / 6553 |
| clés lues dans au moins 3 textes, à typer (fr / en) | 306 / 779 |
| textes sans aucun nom lu (fr / en) | 365 / 33 |
| taille effective de Kish des poids (fr / en), sur 2 000 chacun | 661 / 1843 |

Le script `lire_corpus.pl` donne exactement les mêmes faits `nom` que le `lire_noms.pl` d'origine sur les 7 textes à une seule ligne essayés avant un arrêt mémoire (38 faits identiques ; `FinTitre` n'y change rien).
**Sensibilité du moteur au lot (mesurée, gardée)** : lus par lots de 20 textes au lieu de un à un, 80 textes donnent des noms différents (par exemple « Henri IV. PALAIS DU LOUVRE » fusionné ou non en un seul nom, 76 lignes de différence sur 474) : la segmentation d'UDPipe dépend du contexte.
Tous les chiffres ci-dessous sont donc **à un texte par appel**.

### Poids de tirage

FR : vivier de 295 552 notices, 837 cellules (musée × strate), 374 échantillonnées ; **18,8 % du vivier est dans des cellules sans aucun texte tiré** (pas de poids possible : musées absents de l'échantillon).
Les parts pondérées FR décrivent donc les 81 % du vivier couverts. EN : vivier de 21 880 notices, 4 cellules (institution × strate), toutes échantillonnées.
Taille effective de Kish des poids : FR 661 sur 2 000, EN 1 843 sur 2 000 : **les parts pondérées FR sont nettement moins précises que les parts brutes** ; les intervalles de Wilson sont donnés sur la part brute seulement.

## 2. Typologie provisoire (jugement de l'agent)

`typologie_provisoire.tsv` : 1 085 clés (306 FR, 779 EN) lues dans au moins 3 textes, avec `type` (personne, groupe_nomme, lieu, objet, technique, autre, non_nom, personne_ou_lieu), `sous_type`,
`ambigu` (oui : la clé fusionne plusieurs référents ou lectures), `note` et le contexte vu par l'agent (première occurrence, ±35 caractères, `freq/cles_a_typer.tsv`). Codes saisis : `entrees_jugement/typage_codes.txt`.
Règles : *groupe_nomme* = groupe d'individus défini par un nom propre (famille ou dynastie, peuple, groupe biblique ou mythologique) ; institutions de conservation, ateliers, collectifs d'artistes, mouvements = *autre* ou *lieu* ;
les auteurs, artistes, conservateurs cités dans la notice sont des *personnes* (sous-types `artiste_ou_auteur`, `historique`) : **ils ne sont pas les figures représentées**, c'est l'écart que `RAPPORT_CORPUS.md` § 5.2 signale ;
les fragments de noms composés (Jean de « Jean-Baptiste », Louis de « Louis XIV ») sont des *personnes/autre* avec la note « fragment ».
Un homonyme dont la lecture dominante n'a pu être fixée est marqué `ambigu` ; `personne_ou_lieu` (PARIS, ORLÉANS, WASHINGTON…) reste dans le classement mais **séparément comptable** (variante stricte).

**Audit des noms rares.** Les clés lues dans moins de 3 textes ne sont pas typées. Pour borner le résultat, 120 occurrences de telles clés (60 FR, 60 EN, tirage `random.Random("20261219:audit")`) ont été jugées une à une
(`entrees_jugement/audit_a_juger.tsv`, jugements `audit_rares.tsv`) :

| langue | n_juges | dont_personne_ou_groupe | part | ic95_bas | ic95_haut |
|---|---|---|---|---|---|
| fr | 60 | 27 | 0.450 | 0.331 | 0.575 |
| en | 60 | 23 | 0.383 | 0.271 | 0.510 |

(effectifs faibles : un intervalle large ; un seul juge.)

## 3. Classement des clés de personnes et de groupes nommés sur le corpus réel

Critère A (comme `selectionner_cles.py` du 17/12) : clé de personne ou de groupe typée, lue dans **au moins 3 textes** (le banc comptait des « cas » ; un corpus réel n'a que des textes) et **S ≥ 1** (au moins une notation dont la condition
suffisante compilée exige la clé). Rang par (textes, S) décroissants. Colonnes : part brute (textes contenant la clé / 2 000 de la langue) avec intervalle de Wilson, part pondérée, nombre d'institutions
(FR : musées ; EN : 2 au plus, AIC et Cleveland : **ce n'est pas une mesure de diversité** : une série de cartels décrivant la même suite d'estampes compte pour autant de textes), S, hyp (voir § 8), « (?) » = clé ambiguë.
Les fichiers complets (toutes les clés typées personne/groupe, avec leur rang de fréquence sans le filtre S, FR, EN et les deux) : `classement/classement_personnes_groupes*.tsv`.

### 3.1 Les deux langues (48 premières)

| rang | langue | clé | type | textes | part brute | IC 95 % (Wilson) | part pondérée | institutions | S | hyp | critère |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | en | PARIS (?) | personne_ou_lieu | 74 | 3.7 % | 3.0 % – 4.6 % | 3.8 % | 2 | 73 | 72 | A |
| 2 | fr | PARIS (?) | personne_ou_lieu | 66 | 3.3 % | 2.6 % – 4.2 % | 4.3 % | 42 | 39 | 52 | A |
| 3 | en | CHRIST | personne/sacree_ou_biblique | 63 | 3.1 % | 2.5 % – 4.0 % | 3.4 % | 2 | 551 | 60 | A |
| 4 | fr | JESUS | personne/sacree_ou_biblique | 36 | 1.8 % | 1.3 % – 2.5 % | 1.1 % | 16 | 194 | 26 | A |
| 5 | en | GOD (?) | personne/sacree_ou_biblique | 35 | 1.8 % | 1.3 % – 2.4 % | 1.9 % | 2 | 258 | 2 | A |
| 6 | fr | LOUIS | personne/autre | 32 | 1.6 % | 1.1 % – 2.2 % | 1.9 % | 27 | 30 | 0 | A |
| 7 | fr | CHRIST | personne/sacree_ou_biblique | 28 | 1.4 % | 1.0 % – 2.0 % | 1.1 % | 24 | 254 | 25 | A |
| 8 | fr | HENRI | personne/autre | 24 | 1.2 % | 0.8 % – 1.8 % | 0.9 % | 14 | 8 | 0 | A |
| 9 | fr | VIERGE | personne/sacree_ou_biblique | 21 | 1.1 % | 0.7 % – 1.6 % | 0.7 % | 16 | 25 | 13 | A |
| 10 | en | BUDDHA | personne/sacree_ou_biblique | 21 | 1.1 % | 0.7 % – 1.6 % | 1.2 % | 2 | 17 | 21 | A |
| 11 | en | VIRGIN | personne/sacree_ou_biblique | 21 | 1.1 % | 0.7 % – 1.6 % | 1.2 % | 2 | 3 | 0 | A |
| 12 | fr | MARIE | personne/sacree_ou_biblique | 20 | 1.0 % | 0.6 % – 1.5 % | 0.7 % | 12 | 268 | 18 | A |
| 13 | en | JOHN | personne/autre | 20 | 1.0 % | 0.6 % – 1.5 % | 0.9 % | 2 | 179 | 16 | A |
| 14 | en | JESUS | personne/sacree_ou_biblique | 19 | 0.9 % | 0.6 % – 1.5 % | 1.1 % | 2 | 2 | 0 | A |
| 15 | fr | JOSEPH | personne/sacree_ou_biblique | 18 | 0.9 % | 0.6 % – 1.4 % | 0.6 % | 10 | 252 | 16 | A |
| 16 | en | MARY | personne/autre | 16 | 0.8 % | 0.5 % – 1.3 % | 0.9 % | 2 | 263 | 15 | A |
| 17 | fr | JEAN | personne/sacree_ou_biblique | 14 | 0.7 % | 0.4 % – 1.2 % | 1.0 % | 13 | 132 | 10 | A |
| 18 | en | JOSEPH | personne/sacree_ou_biblique | 13 | 0.7 % | 0.4 % – 1.1 % | 0.6 % | 2 | 249 | 12 | A |
| 19 | fr | FRANCOIS | personne/autre | 13 | 0.7 % | 0.4 % – 1.1 % | 0.5 % | 9 | 57 | 0 | A |
| 20 | en | JEAN | personne/autre | 13 | 0.7 % | 0.4 % – 1.1 % | 0.6 % | 2 | 8 | 11 | A |
| 21 | en | APOLLO | personne/mythologique | 11 | 0.5 % | 0.3 % – 1.0 % | 0.6 % | 2 | 101 | 8 | A |
| 22 | en | BACCHUS | personne/mythologique | 11 | 0.5 % | 0.3 % – 1.0 % | 0.6 % | 2 | 48 | 9 | A |
| 23 | fr | CHARLES | personne/autre | 11 | 0.5 % | 0.3 % – 1.0 % | 1.2 % | 9 | 1 | 9 | A |
| 24 | en | RAPHAEL (?) | personne/artiste_ou_auteur | 10 | 0.5 % | 0.3 % – 0.9 % | 0.5 % | 2 | 3 | 9 | A |
| 25 | en | VENUS | personne/mythologique | 9 | 0.4 % | 0.2 % – 0.9 % | 0.4 % | 2 | 82 | 9 | A |
| 26 | en | EVE | personne/sacree_ou_biblique | 9 | 0.4 % | 0.2 % – 0.9 % | 0.5 % | 2 | 42 | 7 | A |
| 27 | fr | DIEU | personne/sacree_ou_biblique | 8 | 0.4 % | 0.2 % – 0.8 % | 0.6 % | 8 | 199 | 1 | A |
| 28 | en | JUPITER | personne/mythologique | 8 | 0.4 % | 0.2 % – 0.8 % | 0.4 % | 2 | 121 | 7 | A |
| 29 | en | MADONNA | personne/sacree_ou_biblique | 8 | 0.4 % | 0.2 % – 0.8 % | 0.4 % | 2 | 50 | 6 | A |
| 30 | en | LOUIS | personne/autre | 8 | 0.4 % | 0.2 % – 0.8 % | 0.4 % | 2 | 21 | 0 | A |
| 31 | fr | VIERGE MARIE | personne/sacree_ou_biblique | 8 | 0.4 % | 0.2 % – 0.8 % | 0.5 % | 3 | 7 | 8 | A |
| 32 | en | MEDICI | groupe_nomme/famille_ou_dynastie | 8 | 0.4 % | 0.2 % – 0.8 % | 0.3 % | 1 | 1 | 0 | A |
| 33 | fr | JESUS-CHRIST | personne/sacree_ou_biblique | 7 | 0.4 % | 0.2 % – 0.7 % | 0.6 % | 3 | 476 | 7 | A |
| 34 | fr | MERCURE | personne/mythologique | 7 | 0.4 % | 0.2 % – 0.7 % | 0.2 % | 4 | 60 | 4 | A |
| 35 | en | FRANCIS (?) | personne/autre | 7 | 0.4 % | 0.2 % – 0.7 % | 0.3 % | 2 | 48 | 0 | A |
| 36 | en | JOHN THE BAPTIST | personne/sacree_ou_biblique | 7 | 0.4 % | 0.2 % – 0.7 % | 0.4 % | 2 | 47 | 7 | A |
| 37 | en | VIRGIN MARY | personne/sacree_ou_biblique | 7 | 0.4 % | 0.2 % – 0.7 % | 0.4 % | 2 | 34 | 7 | A |
| 38 | en | PAN (?) | personne/mythologique | 7 | 0.4 % | 0.2 % – 0.7 % | 0.4 % | 2 | 30 | 7 | A |
| 39 | en | CATHERINE | personne/sacree_ou_biblique | 7 | 0.4 % | 0.2 % – 0.7 % | 0.4 % | 2 | 29 | 0 | A |
| 40 | fr | FLORE (?) | personne/mythologique | 7 | 0.4 % | 0.2 % – 0.7 % | 0.1 % | 2 | 19 | 0 | A |
| 41 | en | OVID | personne/artiste_ou_auteur | 7 | 0.4 % | 0.2 % – 0.7 % | 0.3 % | 2 | 13 | 6 | A |
| 42 | en | MAGI | groupe_nomme/autre | 7 | 0.4 % | 0.2 % – 0.7 % | 0.4 % | 2 | 1 | 0 | A |
| 43 | en | PETER | personne/sacree_ou_biblique | 6 | 0.3 % | 0.1 % – 0.7 % | 0.3 % | 2 | 117 | 6 | A |
| 44 | fr | VENUS | personne/mythologique | 6 | 0.3 % | 0.1 % – 0.7 % | 0.6 % | 6 | 88 | 4 | A |
| 45 | en | GEORGE (?) | personne/sacree_ou_biblique | 6 | 0.3 % | 0.1 % – 0.7 % | 0.3 % | 2 | 73 | 6 | A |
| 46 | en | DIANA | personne/mythologique | 6 | 0.3 % | 0.1 % – 0.7 % | 0.3 % | 2 | 60 | 5 | A |
| 47 | en | ZEUS | personne/mythologique | 6 | 0.3 % | 0.1 % – 0.7 % | 0.3 % | 2 | 53 | 6 | A |
| 48 | en | MATTHEW | personne/sacree_ou_biblique | 6 | 0.3 % | 0.1 % – 0.7 % | 0.3 % | 2 | 45 | 5 | A |

### 3.2 Français (30 premières)

| rang | langue | clé | type | textes | part brute | IC 95 % (Wilson) | part pondérée | institutions | S | hyp | critère |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | fr | PARIS (?) | personne_ou_lieu | 66 | 3.3 % | 2.6 % – 4.2 % | 4.3 % | 42 | 39 | 52 | A |
| 2 | fr | JESUS | personne/sacree_ou_biblique | 36 | 1.8 % | 1.3 % – 2.5 % | 1.1 % | 16 | 194 | 26 | A |
| 3 | fr | LOUIS | personne/autre | 32 | 1.6 % | 1.1 % – 2.2 % | 1.9 % | 27 | 30 | 0 | A |
| 4 | fr | CHRIST | personne/sacree_ou_biblique | 28 | 1.4 % | 1.0 % – 2.0 % | 1.1 % | 24 | 254 | 25 | A |
| 5 | fr | HENRI | personne/autre | 24 | 1.2 % | 0.8 % – 1.8 % | 0.9 % | 14 | 8 | 0 | A |
| 6 | fr | VIERGE | personne/sacree_ou_biblique | 21 | 1.1 % | 0.7 % – 1.6 % | 0.7 % | 16 | 25 | 13 | A |
| 7 | fr | MARIE | personne/sacree_ou_biblique | 20 | 1.0 % | 0.6 % – 1.5 % | 0.7 % | 12 | 268 | 18 | A |
| 8 | fr | JOSEPH | personne/sacree_ou_biblique | 18 | 0.9 % | 0.6 % – 1.4 % | 0.6 % | 10 | 252 | 16 | A |
| 9 | fr | JEAN | personne/sacree_ou_biblique | 14 | 0.7 % | 0.4 % – 1.2 % | 1.0 % | 13 | 132 | 10 | A |
| 10 | fr | FRANCOIS | personne/autre | 13 | 0.7 % | 0.4 % – 1.1 % | 0.5 % | 9 | 57 | 0 | A |
| 11 | fr | CHARLES | personne/autre | 11 | 0.5 % | 0.3 % – 1.0 % | 1.2 % | 9 | 1 | 9 | A |
| 12 | fr | DIEU | personne/sacree_ou_biblique | 8 | 0.4 % | 0.2 % – 0.8 % | 0.6 % | 8 | 199 | 1 | A |
| 13 | fr | VIERGE MARIE | personne/sacree_ou_biblique | 8 | 0.4 % | 0.2 % – 0.8 % | 0.5 % | 3 | 7 | 8 | A |
| 14 | fr | JESUS-CHRIST | personne/sacree_ou_biblique | 7 | 0.4 % | 0.2 % – 0.7 % | 0.6 % | 3 | 476 | 7 | A |
| 15 | fr | MERCURE | personne/mythologique | 7 | 0.4 % | 0.2 % – 0.7 % | 0.2 % | 4 | 60 | 4 | A |
| 16 | fr | FLORE (?) | personne/mythologique | 7 | 0.4 % | 0.2 % – 0.7 % | 0.1 % | 2 | 19 | 0 | A |
| 17 | fr | VENUS | personne/mythologique | 6 | 0.3 % | 0.1 % – 0.7 % | 0.6 % | 6 | 88 | 4 | A |
| 18 | fr | AUGUSTE | personne/autre | 6 | 0.3 % | 0.1 % – 0.7 % | 0.1 % | 4 | 23 | 4 | A |
| 19 | fr | PAUL | personne/sacree_ou_biblique | 5 | 0.2 % | 0.1 % – 0.6 % | 0.1 % | 4 | 209 | 5 | A |
| 20 | fr | APOLLON | personne/mythologique | 5 | 0.2 % | 0.1 % – 0.6 % | 0.6 % | 4 | 111 | 4 | A |
| 21 | fr | GEORGES | personne/autre | 5 | 0.2 % | 0.1 % – 0.6 % | 0.3 % | 5 | 73 | 4 | A |
| 22 | fr | DIANE | personne/mythologique | 5 | 0.2 % | 0.1 % – 0.6 % | 0.5 % | 5 | 62 | 3 | A |
| 23 | fr | NEPTUNE | personne/mythologique | 5 | 0.2 % | 0.1 % – 0.6 % | 0.2 % | 5 | 62 | 1 | A |
| 24 | fr | ANTOINE | personne/sacree_ou_biblique | 5 | 0.2 % | 0.1 % – 0.6 % | 0.3 % | 4 | 30 | 5 | A |
| 25 | fr | GUILLAUME | personne/autre | 5 | 0.2 % | 0.1 % – 0.6 % | 0.5 % | 5 | 17 | 0 | A |
| 26 | fr | HERCULE | personne/mythologique | 4 | 0.2 % | 0.1 % – 0.5 % | 0.4 % | 4 | 152 | 3 | A |
| 27 | fr | ALEXANDRE | personne/autre | 4 | 0.2 % | 0.1 % – 0.5 % | 0.2 % | 4 | 78 | 3 | A |
| 28 | fr | MINERVE | personne/mythologique | 4 | 0.2 % | 0.1 % – 0.5 % | 0.1 % | 4 | 65 | 2 | A |
| 29 | fr | JUNON | personne/mythologique | 4 | 0.2 % | 0.1 % – 0.5 % | 0.1 % | 3 | 54 | 3 | A |
| 30 | fr | BACCHUS | personne/mythologique | 4 | 0.2 % | 0.1 % – 0.5 % | 0.1 % | 4 | 49 | 2 | A |

### 3.3 Anglais (30 premières)

| rang | langue | clé | type | textes | part brute | IC 95 % (Wilson) | part pondérée | institutions | S | hyp | critère |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | en | PARIS (?) | personne_ou_lieu | 74 | 3.7 % | 3.0 % – 4.6 % | 3.8 % | 2 | 73 | 72 | A |
| 2 | en | CHRIST | personne/sacree_ou_biblique | 63 | 3.1 % | 2.5 % – 4.0 % | 3.4 % | 2 | 551 | 60 | A |
| 3 | en | GOD (?) | personne/sacree_ou_biblique | 35 | 1.8 % | 1.3 % – 2.4 % | 1.9 % | 2 | 258 | 2 | A |
| 4 | en | BUDDHA | personne/sacree_ou_biblique | 21 | 1.1 % | 0.7 % – 1.6 % | 1.2 % | 2 | 17 | 21 | A |
| 5 | en | VIRGIN | personne/sacree_ou_biblique | 21 | 1.1 % | 0.7 % – 1.6 % | 1.2 % | 2 | 3 | 0 | A |
| 6 | en | JOHN | personne/autre | 20 | 1.0 % | 0.6 % – 1.5 % | 0.9 % | 2 | 179 | 16 | A |
| 7 | en | JESUS | personne/sacree_ou_biblique | 19 | 0.9 % | 0.6 % – 1.5 % | 1.1 % | 2 | 2 | 0 | A |
| 8 | en | MARY | personne/autre | 16 | 0.8 % | 0.5 % – 1.3 % | 0.9 % | 2 | 263 | 15 | A |
| 9 | en | JOSEPH | personne/sacree_ou_biblique | 13 | 0.7 % | 0.4 % – 1.1 % | 0.6 % | 2 | 249 | 12 | A |
| 10 | en | JEAN | personne/autre | 13 | 0.7 % | 0.4 % – 1.1 % | 0.6 % | 2 | 8 | 11 | A |
| 11 | en | APOLLO | personne/mythologique | 11 | 0.5 % | 0.3 % – 1.0 % | 0.6 % | 2 | 101 | 8 | A |
| 12 | en | BACCHUS | personne/mythologique | 11 | 0.5 % | 0.3 % – 1.0 % | 0.6 % | 2 | 48 | 9 | A |
| 13 | en | RAPHAEL (?) | personne/artiste_ou_auteur | 10 | 0.5 % | 0.3 % – 0.9 % | 0.5 % | 2 | 3 | 9 | A |
| 14 | en | VENUS | personne/mythologique | 9 | 0.4 % | 0.2 % – 0.9 % | 0.4 % | 2 | 82 | 9 | A |
| 15 | en | EVE | personne/sacree_ou_biblique | 9 | 0.4 % | 0.2 % – 0.9 % | 0.5 % | 2 | 42 | 7 | A |
| 16 | en | JUPITER | personne/mythologique | 8 | 0.4 % | 0.2 % – 0.8 % | 0.4 % | 2 | 121 | 7 | A |
| 17 | en | MADONNA | personne/sacree_ou_biblique | 8 | 0.4 % | 0.2 % – 0.8 % | 0.4 % | 2 | 50 | 6 | A |
| 18 | en | LOUIS | personne/autre | 8 | 0.4 % | 0.2 % – 0.8 % | 0.4 % | 2 | 21 | 0 | A |
| 19 | en | MEDICI | groupe_nomme/famille_ou_dynastie | 8 | 0.4 % | 0.2 % – 0.8 % | 0.3 % | 1 | 1 | 0 | A |
| 20 | en | FRANCIS (?) | personne/autre | 7 | 0.4 % | 0.2 % – 0.7 % | 0.3 % | 2 | 48 | 0 | A |
| 21 | en | JOHN THE BAPTIST | personne/sacree_ou_biblique | 7 | 0.4 % | 0.2 % – 0.7 % | 0.4 % | 2 | 47 | 7 | A |
| 22 | en | VIRGIN MARY | personne/sacree_ou_biblique | 7 | 0.4 % | 0.2 % – 0.7 % | 0.4 % | 2 | 34 | 7 | A |
| 23 | en | PAN (?) | personne/mythologique | 7 | 0.4 % | 0.2 % – 0.7 % | 0.4 % | 2 | 30 | 7 | A |
| 24 | en | CATHERINE | personne/sacree_ou_biblique | 7 | 0.4 % | 0.2 % – 0.7 % | 0.4 % | 2 | 29 | 0 | A |
| 25 | en | OVID | personne/artiste_ou_auteur | 7 | 0.4 % | 0.2 % – 0.7 % | 0.3 % | 2 | 13 | 6 | A |
| 26 | en | MAGI | groupe_nomme/autre | 7 | 0.4 % | 0.2 % – 0.7 % | 0.4 % | 2 | 1 | 0 | A |
| 27 | en | PETER | personne/sacree_ou_biblique | 6 | 0.3 % | 0.1 % – 0.7 % | 0.3 % | 2 | 117 | 6 | A |
| 28 | en | GEORGE (?) | personne/sacree_ou_biblique | 6 | 0.3 % | 0.1 % – 0.7 % | 0.3 % | 2 | 73 | 6 | A |
| 29 | en | DIANA | personne/mythologique | 6 | 0.3 % | 0.1 % – 0.7 % | 0.3 % | 2 | 60 | 5 | A |
| 30 | en | ZEUS | personne/mythologique | 6 | 0.3 % | 0.1 % – 0.7 % | 0.3 % | 2 | 53 | 6 | A |

Lecture du classement. « Textes » = nombre de textes (sur 2 000 par langue) où la clé est lue ; les IC sont de Wilson, sur la part brute. Rang du critère A : (textes, S) décroissants, avec S ≥ 1 ; **121 clés** (FR 43, EN 78) le remplissent, ce qui est le plafond du critère A à ce seuil (≥ 3 textes) : au-delà, la couverture n'augmente plus (§ 9). Le critère E (hyp ≥ 1) n'ajoute qu'une clé hors A. Le critère B (groupes de taille fixe) n'est pas rejoué : les groupes nommés typés sont 15 clés, trop peu pour un rang.

Les clés marquées « (?) » sont ambiguës dans la typologie (PARIS, GOD, RAPHAEL, FRANCIS, PAN…) : la décision n° 1 de § 11 dit comment les traiter. Les colonnes hyp valent « non mesuré » hors des 130 clés passées par la commande complète.

Un biais de lecture : S est très variable à fréquence égale (LOUIS FR : 32 textes, S = 30 ; JESUS EN : 19 textes, S = 2 ; GOD EN : S = 258 mais hyp = 2 sur 35 textes). Le rang A ne dit pas si la désignation par cette clé peut *aboutir* ; hyp et l'inspection des notations visées le diraient.

## 4. Comparaison avec les 48 clés du 17/12

| mesure | valeur |
|---|---|
| clés du 17/12 | 48 |
| dont A | 33 |
| dont E | 7 |
| dont B | 8 |
| clés de personnes/groupes typées (>= 3 textes), toutes langues | 364 |
| dont critère A (>= 3 textes et S >= 1) | 121 |
| critère A, fr : clés par sous-type | sacree_ou_biblique 17 ; mythologique 14 ; autre 9 ; artiste_ou_auteur 2 ; personne_ou_lieu 1 |
| critère A, en : clés par sous-type | sacree_ou_biblique 29 ; autre 21 ; mythologique 13 ; historique 6 ; artiste_ou_auteur 5 ; peuple 2 ; personne_ou_lieu 1 ; famille_ou_dynastie 1 |
| critère A : clés dont le type est ambigu (« ? » de la typologie) | 17 |
| top 48 nouveau (critère A, rang par (textes, S)) : entrées par rapport au 17/12 | 35 |
| top 48 nouveau : clés du 17/12 conservées | 13 |
| sorties : clés du 17/12 absentes du nouveau top 48 | 35 |
| clés A du 17/12 (33) présentes dans le nouveau top 48 | 13 |
| top 33 nouveau (comparable à la tier A du 17/12) : clés communes avec la tier A du 17/12 | 12 |
| clés A du 17/12 lues dans >= 3 textes réels | 22 |
| clés A du 17/12 avec 0 texte réel | 2 |
| clés du 17/12 (48) avec 0 texte réel | 14 |
| clés du 17/12 (48) lues dans >= 3 textes réels | 24 |
| rho de Spearman, 33 clés A : rang ancien vs nombre de textes réels (ex æquo moyennés) | 0.539 (bootstrap 95 % : 0.202 à 0.728) |
| rho de Spearman, 48 clés : rang ancien (1 à 48) vs nombre de textes réels | 0.739 (bootstrap 95 % : 0.525 à 0.869) |
| rho de Spearman, clés A du 17/12 présentes dans le classement A nouveau (n=20) : rang ancien vs rang A nouveau | 0.789 |

« rho » : corrélation de rang de Spearman, ex æquo moyennés, intervalle par bootstrap (2 000 tirages de clés). Elle compare le **rang du 17/12** et la **fréquence réelle** ; beaucoup de clés anciennes ont 0 texte réel, d'où des ex æquo massifs : la valeur est donnée pour qu'on voie qu'elle est faible
(33 clés A) ou gonflée par les clés E et B à fréquence nulle (48 clés), pas pour la lire comme un accord.

### 4.1 Les 48 clés du 17/12 : fréquence réelle

(cas = nombre de cas du banc de développement /216 ; textes réels /2 000 de la langue ; « rang A nouveau » = rang dans le classement A ci-dessus, vide si la clé n'y est pas ; S 17/12 : base périmée du 15/12.)

| rang 17/12 | critère | langue | clé | cas /216 | textes réels /2 000 | rang A nouveau | rang fréquence nouveau | S 17/12 | S nouveau | hyp 17/12 | hyp nouveau | type (agent) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | A | fr | VIERGE | 24 | 21 | 9 | 11 | 26 | 25 | 0 | 13 | personne |
| 2 | A | en | VIRGIN | 24 | 21 | 11 | 9 | 6 | 3 | 1 | 0 | personne |
| 3 | A | fr | CHRIST | 23 | 28 | 7 | 7 | 251 | 254 | 0 | 25 | personne |
| 4 | A | en | CHRIST | 22 | 63 | 3 | 3 | 504 | 551 | 3 | 60 | personne |
| 5 | A | en | JOHN | 12 | 20 | 13 | 12 | 187 | 179 | 0 | 16 | personne |
| 6 | A | en | PARIS | 11 | 74 | 1 | 1 | 74 | 73 | 0 | 72 | personne_ou_lieu |
| 7 | A | fr | PARIS | 11 | 66 | 2 | 2 | 42 | 39 | 0 | 52 | personne_ou_lieu |
| 8 | A | fr | JOSEPH | 10 | 18 | 15 | 23 | 251 | 252 | 0 | 16 | personne |
| 9 | A | en | JOSEPH | 9 | 13 | 18 | 33 | 250 | 249 | 0 | 12 | personne |
| 10 | A | fr | JEAN | 9 | 14 | 17 | 29 | 106 | 132 | 0 | 10 | personne |
| 11 | A | en | PETER | 6 | 6 | 43 | 110 | 125 | 117 | 0 | 6 | personne |
| 12 | A | fr | PIERRE | 6 | 40 |  |  | 123 | 124 | 0 | 38 | technique |
| 13 | A | fr | JEROME | 6 | 0 |  |  | 42 |  | 0 | 0 | (non typé : < 3 textes) ; personne au 17/12 |
| 14 | A | fr | JUDITH | 6 | 1 |  |  | 29 | 27 | 0 | 1 | (non typé : < 3 textes) ; personne au 17/12 |
| 15 | A | fr | HOLOPHERNE | 6 | 1 |  |  | 24 | 24 | 0 | 1 | (non typé : < 3 textes) ; personne au 17/12 |
| 16 | A | en | TOBIAS | 5 | 1 |  |  | 48 | 47 | 0 | 0 | (non typé : < 3 textes) ; personne au 17/12 |
| 17 | A | fr | TOBIE | 5 | 1 |  |  | 48 | 48 | 0 | 0 | (non typé : < 3 textes) ; personne au 17/12 |
| 18 | A | en | JEROME | 5 | 5 | 62 | 156 | 41 | 41 | 0 | 4 | personne |
| 19 | A | en | JUDITH | 5 | 3 | 104 | 308 | 29 | 26 | 0 | 3 | personne |
| 20 | A | fr | HERODE | 5 | 0 |  |  | 27 |  | 0 | 0 | (non typé : < 3 textes) ; personne au 17/12 |
| 21 | A | fr | MARIE | 4 | 20 | 12 | 13 | 265 | 268 | 0 | 18 | personne |
| 22 | A | fr | MARTIN | 4 | 1 |  |  | 41 | 41 | 0 | 1 | (non typé : < 3 textes) ; personne au 17/12 |
| 23 | A | en | MARY MAGDALENE | 4 | 3 | 100 | 270 | 39 | 36 | 0 | 0 | personne |
| 24 | A | fr | SALOME | 4 | 1 |  |  | 15 | 11 | 0 | 1 | (non typé : < 3 textes) ; personne au 17/12 |
| 25 | A | fr | RAPHAEL | 4 | 3 | 115 | 290 | 7 | 7 | 0 | 0 | personne |
| 26 | A | en | MARY | 3 | 16 | 16 | 25 | 288 | 263 | 0 | 15 | personne |
| 27 | A | fr | ABRAHAM | 3 | 2 |  |  | 163 | 162 | 0 | 2 | (non typé : < 3 textes) ; personne au 17/12 |
| 28 | A | en | BAPTIST | 3 | 7 |  |  | 75 | 69 | 0 | 4 | autre |
| 29 | A | fr | ANNE | 3 | 2 |  |  | 73 | 72 | 0 | 1 | (non typé : < 3 textes) ; personne au 17/12 |
| 30 | A | en | MINERVA | 3 | 2 |  |  | 68 | 66 | 0 | 2 | (non typé : < 3 textes) ; figure_mythologique au 17/12 |
| 31 | A | en | MARTIN | 3 | 5 | 63 | 151 | 41 | 41 | 0 | 5 | personne |
| 32 | A | en | HOLOFERNES | 3 | 3 | 108 | 310 | 26 | 23 | 0 | 3 | personne |
| 33 | A | en | JOHN THE EVANGELIST | 3 | 4 | 79 | 178 | 25 | 35 | 0 | 3 | personne |
| 34 | E | en | MARGARET | 1 | 0 |  |  | 30 |  | 2 | 0 | (non typé : < 3 textes) ; personne au 17/12 |
| 35 | E | en | ABRAHAM | 2 | 5 | 53 | 140 | 163 | 162 | 1 | 5 | personne |
| 36 | E | en | ISAAC | 2 | 1 |  |  | 90 | 90 | 1 | 1 | (non typé : < 3 textes) ; personne au 17/12 |
| 37 | E | en | ABEL | 2 | 0 |  |  | 39 |  | 1 | 0 | (non typé : < 3 textes) ; personne au 17/12 |
| 38 | E | fr | ABEL | 2 | 0 |  |  | 39 |  | 1 | 0 | (non typé : < 3 textes) ; personne au 17/12 |
| 39 | E | en | CAIN | 1 | 0 |  |  | 31 |  | 1 | 0 | (non typé : < 3 textes) ; personne au 17/12 |
| 40 | E | fr | CAIN | 2 | 0 |  |  | 30 |  | 1 | 0 | (non typé : < 3 textes) ; personne au 17/12 |
| 41 | B | en | SEVEN SLEEPERS | 0 | 0 |  |  | 34 |  | 0 | 0 | (non typé : < 3 textes) ; groupe_denombre au 17/12 |
| 42 | B | en | FOURTEEN HOLY HELPERS | 0 | 0 |  |  | 30 |  | 0 | 0 | (non typé : < 3 textes) ; groupe_denombre au 17/12 |
| 43 | B | en | SEVEN MACCABEES | 0 | 0 |  |  | 30 |  | 0 | 0 | (non typé : < 3 textes) ; groupe_denombre au 17/12 |
| 44 | B | en | MUSES | 0 | 3 | 114 | 294 | 25 | 13 | 0 | 3 | groupe_nomme |
| 45 | B | en | DIOSCURI | 0 | 0 |  |  | 19 |  | 0 | 0 | (non typé : < 3 textes) ; groupe_denombre au 17/12 |
| 46 | B | en | SEVEN SAGES | 0 | 0 |  |  | 13 |  | 0 | 0 | (non typé : < 3 textes) ; groupe_denombre au 17/12 |
| 47 | B | en | THREE HEBREWS | 0 | 0 |  |  | 10 |  | 0 | 0 | (non typé : < 3 textes) ; groupe_denombre au 17/12 |
| 48 | B | en | CROWNED MARTYRS, FOUR | 0 | 0 |  |  | 5 |  | 0 | 0 | (non typé : < 3 textes) ; groupe_denombre au 17/12 |

### 4.2 Entrées : les clés du nouveau top 48 qui n'étaient pas dans les 48

| rang nouveau | langue | clé | type | textes | S |
|---|---|---|---|---|---|
| 4 | fr | JESUS | personne | 36 | 194 |
| 5 | en | GOD | personne | 35 | 258 |
| 6 | fr | LOUIS | personne | 32 | 30 |
| 8 | fr | HENRI | personne | 24 | 8 |
| 10 | en | BUDDHA | personne | 21 | 17 |
| 14 | en | JESUS | personne | 19 | 2 |
| 19 | fr | FRANCOIS | personne | 13 | 57 |
| 20 | en | JEAN | personne | 13 | 8 |
| 21 | en | APOLLO | personne | 11 | 101 |
| 22 | en | BACCHUS | personne | 11 | 48 |
| 23 | fr | CHARLES | personne | 11 | 1 |
| 24 | en | RAPHAEL | personne | 10 | 3 |
| 25 | en | VENUS | personne | 9 | 82 |
| 26 | en | EVE | personne | 9 | 42 |
| 27 | fr | DIEU | personne | 8 | 199 |
| 28 | en | JUPITER | personne | 8 | 121 |
| 29 | en | MADONNA | personne | 8 | 50 |
| 30 | en | LOUIS | personne | 8 | 21 |
| 31 | fr | VIERGE MARIE | personne | 8 | 7 |
| 32 | en | MEDICI | groupe_nomme | 8 | 1 |
| 33 | fr | JESUS-CHRIST | personne | 7 | 476 |
| 34 | fr | MERCURE | personne | 7 | 60 |
| 35 | en | FRANCIS | personne | 7 | 48 |
| 36 | en | JOHN THE BAPTIST | personne | 7 | 47 |
| 37 | en | VIRGIN MARY | personne | 7 | 34 |
| 38 | en | PAN | personne | 7 | 30 |
| 39 | en | CATHERINE | personne | 7 | 29 |
| 40 | fr | FLORE | personne | 7 | 19 |
| 41 | en | OVID | personne | 7 | 13 |
| 42 | en | MAGI | groupe_nomme | 7 | 1 |
| 44 | fr | VENUS | personne | 6 | 88 |
| 45 | en | GEORGE | personne | 6 | 73 |
| 46 | en | DIANA | personne | 6 | 60 |
| 47 | en | ZEUS | personne | 6 | 53 |
| 48 | en | MATTHEW | personne | 6 | 45 |

### 4.3 Sorties : les clés du 17/12 absentes du nouveau top 48

| langue | clé | rang 17/12 | critère | textes réels | S nouveau | type nouveau |
|---|---|---|---|---|---|---|
| fr | PIERRE | 12 | A | 40 | 124 | technique |
| fr | JEROME | 13 | A | 0 |  |  |
| fr | JUDITH | 14 | A | 1 | 27 |  |
| fr | HOLOPHERNE | 15 | A | 1 | 24 |  |
| en | TOBIAS | 16 | A | 1 | 47 |  |
| fr | TOBIE | 17 | A | 1 | 48 |  |
| en | JEROME | 18 | A | 5 | 41 | personne |
| en | JUDITH | 19 | A | 3 | 26 | personne |
| fr | HERODE | 20 | A | 0 |  |  |
| fr | MARTIN | 22 | A | 1 | 41 |  |
| en | MARY MAGDALENE | 23 | A | 3 | 36 | personne |
| fr | SALOME | 24 | A | 1 | 11 |  |
| fr | RAPHAEL | 25 | A | 3 | 7 | personne |
| fr | ABRAHAM | 27 | A | 2 | 162 |  |
| en | BAPTIST | 28 | A | 7 | 69 | autre |
| fr | ANNE | 29 | A | 2 | 72 |  |
| en | MINERVA | 30 | A | 2 | 66 |  |
| en | MARTIN | 31 | A | 5 | 41 | personne |
| en | HOLOFERNES | 32 | A | 3 | 23 | personne |
| en | JOHN THE EVANGELIST | 33 | A | 4 | 35 | personne |
| en | MARGARET | 34 | E | 0 |  |  |
| en | ABRAHAM | 35 | E | 5 | 162 | personne |
| en | ISAAC | 36 | E | 1 | 90 |  |
| en | ABEL | 37 | E | 0 |  |  |
| fr | ABEL | 38 | E | 0 |  |  |
| en | CAIN | 39 | E | 0 |  |  |
| fr | CAIN | 40 | E | 0 |  |  |
| en | SEVEN SLEEPERS | 41 | B | 0 |  |  |
| en | FOURTEEN HOLY HELPERS | 42 | B | 0 |  |  |
| en | SEVEN MACCABEES | 43 | B | 0 |  |  |
| en | MUSES | 44 | B | 3 | 13 | groupe_nomme |
| en | DIOSCURI | 45 | B | 0 |  |  |
| en | SEVEN SAGES | 46 | B | 0 |  |  |
| en | THREE HEBREWS | 47 | B | 0 |  |  |
| en | CROWNED MARTYRS, FOUR | 48 | B | 0 |  |  |

## 5. Part des textes réels qui contiennent au moins un nom de personne ou de groupe

| ensemble | langues | textes | borne basse (clés typées) | IC bas | IC haut | pondérée | stricte (sans personne_ou_lieu) | borne haute (noms rares inclus) | estimation avec audit | estim. bas | estim. haut |
|---|---|---|---|---|---|---|---|---|---|---|---|
| tous | fr | 2000 | 20.8 % | 19.0 % | 22.6 % | 20.1 % | 18.4 % | 69.5 % | 53.2 % | 47.5 % | 58.1 % |
| tous | en | 2000 | 44.1 % | 41.9 % | 46.3 % | 44.2 % | 42.5 % | 93.5 % | 80.7 % | 74.9 % | 85.2 % |
| tous | deux | 4000 | 32.4 % | 31.0 % | 33.9 % | 32.2 % | 30.4 % | 81.5 % | 66.9 % | 61.2 % | 71.6 % |
| joconde | fr | 2000 | 20.8 % | 19.0 % | 22.6 % | 20.1 % | 18.4 % | 69.5 % | 53.2 % | 47.5 % | 58.1 % |
| joconde | deux | 2000 | 20.8 % | 19.0 % | 22.6 % | 20.1 % | 18.4 % | 69.5 % | 53.2 % | 47.5 % | 58.1 % |
| cleveland | en | 1000 | 38.2 % | 35.2 % | 41.2 % | 40.0 % | 36.5 % | 91.8 % | 76.1 % | 69.6 % | 81.3 % |
| cleveland | deux | 1000 | 38.2 % | 35.2 % | 41.2 % | 40.0 % | 36.5 % | 91.8 % | 76.1 % | 69.6 % | 81.3 % |
| aic | en | 1000 | 50.0 % | 46.9 % | 53.1 % | 50.4 % | 48.5 % | 95.2 % | 85.3 % | 80.1 % | 89.0 % |
| aic | deux | 1000 | 50.0 % | 46.9 % | 53.1 % | 50.4 % | 48.5 % | 95.2 % | 85.3 % | 80.1 % | 89.0 % |
| strate_longue | fr | 1200 | 26.8 % | 24.4 % | 29.4 % | 30.6 % | 23.8 % | 74.4 % | 60.0 % | 54.6 % | 64.5 % |
| strate_longue | en | 1911 | 45.5 % | 43.2 % | 47.7 % | 44.4 % | 43.8 % | 94.6 % | 82.3 % | 76.6 % | 86.7 % |
| strate_longue | deux | 3111 | 38.3 % | 36.6 % | 40.0 % | 37.5 % | 36.1 % | 86.8 % | 73.7 % | 68.1 % | 78.1 % |
| strate_courte | fr | 800 | 11.6 % | 9.6 % | 14.0 % | 12.2 % | 10.4 % | 62.3 % | 42.9 % | 36.7 % | 48.5 % |
| strate_courte | en | 89 | 14.6 % | 8.7 % | 23.4 % | 14.6 % | 14.6 % | 70.8 % | 46.1 % | 38.9 % | 52.9 % |
| strate_courte | deux | 889 | 11.9 % | 10.0 % | 14.2 % | 13.4 % | 10.8 % | 63.1 % | 43.2 % | 37.0 % | 48.9 % |

Lecture. *Borne basse (clés typées)* : textes contenant au moins une clé typée personne/groupe (≥ 3 textes) : c'est un minimum, les noms rares n'y sont pas. *Borne haute* : on ajoute les textes qui contiennent au moins un nom rare non typé
(il suffit qu'il y en ait un). *Estimation avec audit* : chaque nom rare est une personne ou un groupe avec la probabilité de l'audit de sa langue ; l'intervalle ne propage que l'incertitude de l'audit (pas l'indépendance supposée entre noms ni le juge unique).
*Stricte* : sans `personne_ou_lieu`. *Pondérée* : poids de tirage ; pour « deux » : moyenne des deux langues (les poids FR et EN n'ont pas la même échelle). Les noms comptés incluent les auteurs, donateurs et artistes cités dans les notices.

## 6. Clés lues sans aucune notation (appariements manqués)

« Sans notation » : aucune requête compilée de la base `main` ne contient la clé dans un atome `nom` (n_notations = 0, définition de `agreger_cles.py`). C'est plus large que l'« appariement manqué » du 17/12
(qui exigeait en plus qu'une variante de graphie ait des notations) : les deux sont donnés.

| langue | mesure | valeur |
|---|---|---|
| fr | clés distinctes lues | 3464 |
| fr | clés sans aucune notation | 3090 |
| fr | part des clés distinctes sans notation | 0.8920 |
| fr | occurrences de noms | 6901 |
| fr | occurrences de clés sans notation | 5345 |
| fr | part des occurrences sans notation | 0.7745 |
| fr | textes avec au moins un nom sans notation | 1524 sur 2000 (0.7620) |
| fr | clés typées personne/groupe (>= 3 textes) | 89 |
| fr | dont sans aucune notation | 45 (0.5056) |
| fr | occurrences de ces clés typées personne/groupe | 975 |
| fr | dont sans notation | 302 (0.3097) |
| fr | clés sans notation dont une variante corrigée (trait d'union, pli complet des accents, mots minuscules retirés) a des notations | 6 |
| fr | occurrences de ces clés à variante | 20 |
| fr | clés typées P/G sans notation avec une variante qui en a | 2 |
| en | clés distinctes lues | 6553 |
| en | clés sans aucune notation | 6020 |
| en | part des clés distinctes sans notation | 0.9187 |
| en | occurrences de noms | 14458 |
| en | occurrences de clés sans notation | 11625 |
| en | part des occurrences sans notation | 0.8041 |
| en | textes avec au moins un nom sans notation | 1937 sur 2000 (0.9685) |
| en | clés typées personne/groupe (>= 3 textes) | 275 |
| en | dont sans aucune notation | 196 (0.7127) |
| en | occurrences de ces clés typées personne/groupe | 2379 |
| en | dont sans notation | 1447 (0.6082) |
| en | clés sans notation dont une variante corrigée (trait d'union, pli complet des accents, mots minuscules retirés) a des notations | 21 |
| en | occurrences de ces clés à variante | 26 |
| en | clés typées P/G sans notation avec une variante qui en a | 0 |

Par type de clé (clés lues dans ≥ 3 textes, typées par l'agent) :

| type | langue | cles | cles_sans_notation | occurrences | occurrences_sans_notation | part_occurrences_sans_notation |
|---|---|---|---|---|---|---|
| personne | fr | 85 | 42 | 820 | 242 | 0.295 |
| personne | en | 260 | 188 | 2209 | 1401 | 0.634 |
| groupe_nomme | fr | 2 | 2 | 37 | 37 | 1.000 |
| groupe_nomme | en | 13 | 7 | 81 | 40 | 0.494 |
| personne_ou_lieu | fr | 2 | 1 | 118 | 23 | 0.195 |
| personne_ou_lieu | en | 2 | 1 | 89 | 6 | 0.067 |
| lieu | fr | 75 | 55 | 616 | 403 | 0.654 |
| lieu | en | 149 | 110 | 1756 | 1071 | 0.610 |
| objet | fr | 12 | 11 | 66 | 62 | 0.939 |
| objet | en | 31 | 27 | 313 | 285 | 0.911 |
| technique | fr | 26 | 24 | 269 | 212 | 0.788 |
| technique | en | 3 | 2 | 51 | 28 | 0.549 |
| autre | fr | 6 | 5 | 30 | 24 | 0.800 |
| autre | en | 102 | 72 | 840 | 508 | 0.605 |
| non_nom | fr | 98 | 87 | 654 | 601 | 0.919 |
| non_nom | en | 219 | 171 | 1389 | 1097 | 0.790 |

### 6.1 Les 30 premières, par nombre de textes (toutes natures)

| langue | clé | textes | forme(s) lue(s) | type (agent) | variante avec notation |
|---|---|---|---|---|---|
| fr | CHINE | 47 | Chine (51) | technique |  |
| fr | TITRE | 36 | Titre (36) | non_nom |  |
| fr | FOLIO | 26 | Folio (27) | non_nom |  |
| fr | QU’ | 22 | qu’ (28) | non_nom |  |
| fr | AUMALE | 19 | Aumale (31) | personne |  |
| fr | FEMME | 19 | Femme (19) | non_nom |  |
| fr | ALBUM OZANNE PIERRE | 18 | Album Ozanne Pierre (18) | objet |  |
| fr | :OZANNE | 17 | :Ozanne (17) | personne |  |
| fr | CRAYON | 16 | Crayon (16) | technique |  |
| fr | PLATRE | 16 | Plâtre (16) | technique |  |
| fr | NAVAL | 15 | Naval (15) | non_nom |  |
| fr | LEGENDE | 14 | Légende (14) | non_nom |  |
| fr | CHANTILLY | 13 | Chantilly (23) | lieu |  |
| fr | PAYSAGE | 13 | Paysage (13) | non_nom |  |
| fr | PLANCHE | 13 | Planche (16) | non_nom |  |
| fr | SCENE | 13 | Scène (14) | non_nom |  |
| fr | CARNET | 12 | Carnet (14) | non_nom |  |
| fr | ESTAMPE | 12 | Estampe (11)\|estampe (1) | non_nom |  |
| fr | ORLEANS | 12 | Orléans (20)\|Orleans (2)\|ORLEANS (1) | personne_ou_lieu |  |
| fr | ALGERIE | 11 | Algérie (11) | lieu |  |
| fr | BOURBON | 11 | Bourbon (20) | groupe_nomme |  |
| fr | ETUDE | 11 | Etude (11) | non_nom |  |
| fr | SEINE | 11 | Seine (14) | lieu |  |
| fr | ARCHES | 10 | Arches (10) | technique |  |
| fr | DESSIN | 10 | Dessin (10) | non_nom |  |
| fr | ENCRE | 10 | Encre (10) | technique |  |
| fr | OZANNE | 10 | Ozanne (10) | personne |  |
| fr | AQUARELLE | 9 | Aquarelle (9) | technique |  |
| fr | BORDEAUX | 9 | Bordeaux (21) | lieu |  |
| fr | DE | 9 | DE (17) | non_nom |  |
| en | ART INSTITUTE | 81 | Art Institute (85) | lieu |  |
| en | CHICAGO | 76 | Chicago (120) | lieu |  |
| en | NEW YORK | 62 | New York (65) | lieu |  |
| en | ART | 51 | Art (56) | non_nom |  |
| en | BUDDHIST | 44 | Buddhist (53) | autre |  |
| en | CHINA | 42 | China (47) | lieu |  |
| en | UNITED STATES | 33 | United States (36) | lieu |  |
| en | SPAIN | 27 | Spain (31) | lieu |  |
| en | CMA | 26 | CMA (29) | autre |  |
| en | PAINTING | 25 | Painting (28) | non_nom |  |
| en | CLEVELAND | 22 | Cleveland (27) | lieu |  |
| en | METROPOLITAN MUSEUM | 22 | Metropolitan Museum (22) | lieu |  |
| en | PRADO MUSEUM | 20 | Prado Museum (20) | lieu |  |
| en | WOMAN | 20 | Woman (21) | non_nom |  |
| en | BEN BELITT | 19 | Ben Belitt (19) | personne |  |
| en | JOHN MCKENDRY | 19 | John McKendry (19) | personne |  |
| en | LA PINTURA | 19 | la Pintura (38) | objet |  |
| en | MEXICO | 19 | Mexico (22) | lieu |  |
| en | MOTHERWELL | 19 | Motherwell (57) | personne |  |
| en | PINTURA | 19 | Pintura (19) | objet |  |
| en | RAPHAEL ALBERTI | 19 | Raphael Alberti (38) | personne |  |
| en | ROBERT MOTHERWELL | 19 | Robert Motherwell (38) | personne |  |
| en | SPANIARD PABLO PICASSO | 19 | Spaniard Pablo Picasso (19) | personne |  |
| en | 17TH | 18 | 17th (18) | non_nom |  |
| en | ALBRECHT DURER | 18 | Albrecht Dürer (18) | personne |  |
| en | IRAN | 18 | Iran (22) | lieu |  |
| en | KYOTO | 18 | Kyoto (23) | lieu |  |
| en | LEAF | 18 | Leaf (18) | non_nom |  |
| en | ROCOCO | 18 | Rococo (22) | autre |  |
| en | SCHOOL | 18 | School (18) | non_nom |  |

### 6.2 Les 30 premières parmi les personnes et groupes typés

| langue | clé | textes | forme(s) lue(s) | type (agent) | variante avec notation |
|---|---|---|---|---|---|
| fr | AUMALE | 19 | Aumale (31) | personne |  |
| fr | :OZANNE | 17 | :Ozanne (17) | personne |  |
| fr | ORLEANS | 12 | Orléans (20)\|Orleans (2)\|ORLEANS (1) | personne_ou_lieu |  |
| fr | BOURBON | 11 | Bourbon (20) | groupe_nomme |  |
| fr | OZANNE | 10 | Ozanne (10) | personne |  |
| fr | CONDE | 8 | Condé (17) | groupe_nomme |  |
| fr | JEAN-BAPTISTE | 8 | Jean-Baptiste (8)\|JEAN-BAPTISTE (1) | personne | trait_d_union |
| fr | BOUCHER | 7 | Boucher (7) | personne |  |
| fr | DANIEL CAZES | 7 | Daniel Cazes (8) | personne |  |
| fr | JEANNE-MARIE BARBEY | 7 | Jeanne-Marie Barbey (7) | personne |  |
| fr | NAPOLEON | 7 | Napoléon (7)\|NAPOLÉON (1) | personne |  |
| fr | RAFFET | 7 | Raffet (7) | personne |  |
| fr | DELACROIX | 6 | Delacroix (6) | personne |  |
| fr | LANSYER | 6 | Lansyer (6) | personne |  |
| fr | LEBEL | 6 | Lebel (7) | personne |  |
| fr | PASCAL CAPUS | 6 | Pascal Capus (6) | personne |  |
| fr | MARIE-MADELEINE | 5 | Marie-Madeleine (6) | personne | trait_d_union |
| fr | REDOUTE | 5 | Redouté (9) | personne |  |
| fr | BALTHAZAR | 4 | Balthazar (4) | personne |  |
| fr | JANNET MONIQUE | 4 | JANNET Monique (4) | personne |  |
| fr | JOUBERT FABIENNE | 4 | JOUBERT Fabienne (4) | personne |  |
| fr | MARIE-AMELIE | 4 | Marie-Amélie (4) | personne |  |
| fr | MELCHIORE | 4 | Melchiore (4) | personne |  |
| fr | SHAKESPEARE | 4 | Shakespeare (4) | personne |  |
| fr | TASSE | 4 | Tasse (4) | personne |  |
| fr | VENTENAT | 4 | Ventenat (4) | personne |  |
| fr | ZIEM | 4 | Ziem (4) | personne |  |
| fr | ADRIEN HEBRARD | 3 | Adrien Hébrard (6) | personne |  |
| fr | BERGER STEPHANIE | 3 | BERGER Stéphanie (3) | personne |  |
| fr | BRAEMER | 3 | Braemer (3) | personne |  |
| en | BEN BELITT | 19 | Ben Belitt (19) | personne |  |
| en | JOHN MCKENDRY | 19 | John McKendry (19) | personne |  |
| en | MOTHERWELL | 19 | Motherwell (57) | personne |  |
| en | RAPHAEL ALBERTI | 19 | Raphael Alberti (38) | personne |  |
| en | ROBERT MOTHERWELL | 19 | Robert Motherwell (38) | personne |  |
| en | SPANIARD PABLO PICASSO | 19 | Spaniard Pablo Picasso (19) | personne |  |
| en | ALBRECHT DURER | 18 | Albrecht Dürer (18) | personne |  |
| en | PICASSO | 16 | Picasso (39) | personne |  |
| en | BONTECOU | 15 | Bontecou (17) | personne |  |
| en | PABLO PICASSO | 15 | Pablo Picasso (15) | personne |  |
| en | FRANKENTHALER | 14 | Frankenthaler (19) | personne |  |
| en | YOHEI III | 14 | Yohei III (23) | personne |  |
| en | DURER | 13 | Dürer (17) | personne |  |
| en | GOYA | 11 | Goya (20) | personne |  |
| en | TONY TOWLE | 10 | Tony Towle (10) | personne |  |
| en | DEGAS | 9 | Degas (17) | personne |  |
| en | LENORE TAWNEY | 9 | Lenore Tawney (9) | personne |  |
| en | MALCOLM | 9 | Malcolm (10) | personne |  |
| en | SIGMUND FREUD | 9 | Sigmund Freud (9) | personne |  |
| en | SMITH | 9 | Smith (16) | personne |  |
| en | WHISTLER | 9 | Whistler (14) | personne |  |
| en | CARL | 8 | Carl (8) | personne |  |
| en | DOLLY PARTON | 8 | Dolly Parton (8) | personne |  |
| en | ED RUSCHA | 8 | Ed Ruscha (8) | personne |  |
| en | KATHERINE KUH | 8 | Katherine Kuh (8) | personne |  |
| en | MATISSE | 8 | Matisse (14) | personne |  |
| en | PETER PAUL RUBENS | 8 | Peter Paul Rubens (8) | personne |  |
| en | ROUSSEL | 8 | Roussel (10) | personne |  |
| en | TAWNEY | 8 | Tawney (9) | personne |  |
| en | AKBAR | 7 | Akbar (13) | personne |  |

Observations :

- **Beaucoup de ces clés n'ont pas lieu d'avoir une notation** (artistes, auteurs, institutions, titres) : la part « sans notation » n'est donc pas une mesure de défaut. Pour les clés typées personne/groupe, le défaut éventuel est celui des *figures* sans notation : en tête FR, AUMALE (19 textes, titre de duc), ORLEANS, BOURBON, CONDE (maisons), NAPOLEON ; la plupart sont des personnes sans notation Iconclass attendue (portraits), non des appariements manqués.
- **Les appariements manqués attribuables à une variante simple sont rares** : 6 clés FR (trait d'union, accents, mots minuscules) ont une variante qui a des notations ; ce sont JEAN-BAPTISTE et MARIE-MADELEINE en tête (§ 7).
- **Clés parasites** vues en tête : `:OZANNE` (17 textes) et `OZANNE` (10) sont deux clés pour un même nom ; `QU’`, `JUSQU’`, `TITRE`, `FOLIO`, `FEMME` sont des non-noms lus comme noms propres (classe D2, non mesurée par ailleurs).
- Les « variantes » testées sont limitées à trois transformations explicites (trait d'union → espace, pli complet des accents, mots minuscules retirés) ; un nom composé mal lu hors de ces cas n'est pas compté.

## 7. Défauts D1 à D4 du diagnostic, mesurés sur la prose réelle

Définitions : `diagnostic_noms/DIAGNOSTIC.md`, § 2 à § 5 ; mesures `defauts/defauts_resume.tsv`, clés touchées une à une dans `defauts/defauts_cles.tsv`. « Manque » = la clé lue n'a aucune notation et la variante corrigée en a.

### D1a : traits d'union conservés dans la clé

| langue | mesure | valeur |
|---|---|---|
| fr | clés touchées | 310 |
| fr | occurrences | 487 (0.0706 des noms) |
| fr | textes touchés | 317 sur 2000 (0.1585) |
| fr | dont clés typées personne/groupe (>= 3 textes) : clés, occurrences | 9 ; 46 |
| fr | clés touchées sans aucune notation : clés, occurrences | 304 ; 462 |
| fr | appariement manqué (clé sans notation, variante corrigée avec notation) : clés, occurrences, textes | 4 ; 17 ; 15 |
| en | clés touchées | 36 |
| en | occurrences | 56 (0.0039 des noms) |
| en | textes touchés | 54 sur 2000 (0.0270) |
| en | dont clés typées personne/groupe (>= 3 textes) : clés, occurrences | 0 ; 0 |
| en | clés touchées sans aucune notation : clés, occurrences | 35 ; 55 |
| en | appariement manqué (clé sans notation, variante corrigée avec notation) : clés, occurrences, textes | 3 ; 3 ; 3 |

| langue | cle | n_textes | n_notations | type | formes |
|---|---|---|---|---|---|
| fr | EAU-FORTE | 9 | 0 | technique | Eau-forte (9) |
| fr | JEAN-BAPTISTE | 8 | 0 | personne | Jean-Baptiste (8)\|JEAN-BAPTISTE (1) |
| fr | SAINT-PIERRE | 7 | 0 | lieu | Saint-Pierre (9)\|SAINT-PIERRE (1) |
| fr | BEAUX-ARTS | 7 | 0 | non_nom | Beaux-arts (5)\|Beaux-Arts (5) |
| fr | NOTRE-DAME | 7 | 2 | lieu | Notre-Dame (8) |
| fr | JESUS-CHRIST | 7 | 492 | personne | Jésus-Christ (7) |
| fr | JEANNE-MARIE BARBEY | 7 | 0 | personne | Jeanne-Marie Barbey (7) |
| fr | RUEIL-MALMAISON | 6 | 0 | lieu | Rueil-Malmaison (6) |
| fr | MARIE-MADELEINE | 5 | 0 | personne | Marie-Madeleine (6) |
| fr | SOUS-TITRE | 4 | 0 | non_nom | Sous-titre (4) |
| fr | MARIE-AMELIE | 4 | 0 | personne | Marie-Amélie (4) |
| fr | LOUIS-PHILIPPE | 3 | 0 | personne | Louis-Philippe (3) |
| fr | DEESSE-MERE | 3 | 0 | non_nom | Déesse-mère (3)\|Déesse-Mère (1) |
| fr | SAINT-ANTOINE | 3 | 0 | personne | Saint-Antoine (3) |
| fr | PAYS-BAS | 3 | 0 | lieu | Pays-Bas (3)\|Pays-bas (1) |

### D1b : mot en minuscule lu comme partie du nom (PROPN minuscule)

| langue | mesure | valeur |
|---|---|---|
| fr | clés touchées | 89 |
| fr | occurrences | 135 (0.0196 des noms) |
| fr | textes touchés | 105 sur 2000 (0.0525) |
| fr | dont clés typées personne/groupe (>= 3 textes) : clés, occurrences | 0 ; 0 |
| fr | clés touchées sans aucune notation : clés, occurrences | 87 ; 132 |
| fr | appariement manqué (clé sans notation, clé sans mots minuscules avec notation) : clés, occurrences, textes | 2 ; 3 ; 3 |
| fr | mots minuscules les plus fréquents (hors particules) | qu’ (28) ; jusqu’ (15) ; saint (9) ; épouse (2) ; sensō-e (2) ; hyakuban (2) ; in-folio (2) ; boa (2) ; émail (2) ; d'Alexandrie (2) ; liberata (1) ; familie (1) ; punch (1) ; -la-Jolie (1) ; mappa (1) |
| en | clés touchées | 189 |
| en | occurrences | 263 (0.0182 des noms) |
| en | textes touchés | 226 sur 2000 (0.1130) |
| en | dont clés typées personne/groupe (>= 3 textes) : clés, occurrences | 2 ; 11 |
| en | clés touchées sans aucune notation : clés, occurrences | 172 ; 230 |
| en | appariement manqué (clé sans notation, clé sans mots minuscules avec notation) : clés, occurrences, textes | 18 ; 23 ; 22 |
| en | mots minuscules les plus fréquents (hors particules) | god (28) ; 17th (18) ; royal (9) ; millefiori (9) ; in (7) ; with (7) ; 16th (6) ; era (5) ; series (5) ; en (4) ; pseudo-Kufic (4) ; myth (3) ; river (3) ; earth (3) ; president (3) |

| langue | cle | n_textes | n_notations | type | formes |
|---|---|---|---|---|---|
| fr | QU’ | 22 | 0 | non_nom | qu’ (28) |
| en | 17TH | 18 | 0 | non_nom | 17th (18) |
| en | MILLEFIORI | 9 | 0 | technique | millefiori (9) |
| en | GOD | 8 | 265 | personne | God (32)\|god (8) |
| fr | JUSQU’ | 7 | 0 | non_nom | jusqu’ (13) |
| en | 16TH | 5 | 0 | non_nom | 16th (6) |
| en | ROYAL | 4 | 9 | non_nom | royal (4)\|Royal (1) |
| en | PSEUDO-KUFIC | 4 | 0 | autre | pseudo-Kufic (4) |
| en | EARTH | 3 | 2 | non_nom | Earth (4)\|earth (3) |
| en | ROMAN GOD | 3 | 0 | non_nom | Roman god (3) |
| en | ROMAN NOBLEMAN CAMILLO BORGHESE | 3 | 0 | personne | Roman nobleman Camillo Borghese (3) |
| en | NAMA | 3 | 0 | non_nom | nama (3) |
| en | HAIGA | 3 | 0 | non_nom | haiga (3)\|Haiga (3) |
| fr | SENSŌ-E | 2 | 0 |  | sensō-e (2) |
| fr | HYAKUBAN | 2 | 0 |  | hyakuban (2) |

Manques D1b (clé sans les mots minuscules a des notations) et D1c (clé jointe `A OF B` / `A DE B` existe dans Iconclass) :

| defaut | langue | cle | n_textes | n_notations |
|---|---|---|---|---|
| D1c_paire_jointe_dans_iconclass | fr | LOUIS DE GONZAGUE | 2 | 33 |
| D1c_paire_jointe_dans_iconclass | fr | FRANCOIS DE ASSISE | 1 | 0 |
| D1c_paire_jointe_dans_iconclass | fr | LOUIS DE TOULOUSE | 1 | 9 |
| D1c_paire_jointe_dans_iconclass | fr | ANTOINE DE PADOUE | 1 | 37 |
| D1c_paire_jointe_dans_iconclass | fr | NICOLAS DE MYRE | 1 | 32 |
| D1b_manque_cle_sans_minuscules=ROMAN | en | ROMAN GOD | 3 | 0 |
| D1b_manque_cle_sans_minuscules=ATLAS | fr | ATLAS IN-FOLIO | 2 | 0 |
| D1b_manque_cle_sans_minuscules=APOLLO | en | GOD APOLLO | 2 | 0 |
| D1b_manque_cle_sans_minuscules=GABRIEL | en | ANGEL GABRIEL | 2 | 0 |
| D1b_manque_cle_sans_minuscules=GREEK | en | GREEK GOD | 2 | 0 |
| D1b_manque_cle_sans_minuscules=ADAM | fr | ADAM BARBU | 1 | 0 |
| D1b_manque_cle_sans_minuscules=GREEK | en | GREEK MYTH | 1 | 0 |
| D1b_manque_cle_sans_minuscules=CHRISTIAN | en | CHRISTIAN SOLDIER | 1 | 0 |
| D1b_manque_cle_sans_minuscules=VULCAN | en | GOD VULCAN | 1 | 0 |
| D1b_manque_cle_sans_minuscules=GREEK | en | GREEK AMPHORA | 1 | 0 |
| D1b_manque_cle_sans_minuscules=ENGLAND | en | CENTURY ENGLAND | 1 | 0 |
| D1b_manque_cle_sans_minuscules=GANYMEDE | en | YOUTH GANYMEDE | 1 | 0 |
| D1b_manque_cle_sans_minuscules=GREEK | en | GREEK WARRIOR | 1 | 0 |
| D1b_manque_cle_sans_minuscules=CLEOPATRA | en | FRESCO CLEOPATRA | 1 | 0 |
| D1b_manque_cle_sans_minuscules=DIONYSOS | en | GOD DIONYSOS | 1 | 0 |

### D1c : compléments « of / de »

Deux mesures : (i) le nom lu contient lui-même la particule (jointure déjà faite, avec un titre de saint), (ii) deux noms disjoints séparés exactement par « of » (EN) ou « de / du / des / d' » (FR), tous deux en capitale
(la jointure exigerait un titre de saint, `interpretation.pl:198`).

| langue | mesure | valeur |
|---|---|---|
| fr | clés touchées | 15 |
| fr | occurrences | 16 (0.0023 des noms) |
| fr | textes touchés | 14 sur 2000 (0.0070) |
| fr | dont clés typées personne/groupe (>= 3 textes) : clés, occurrences | 0 ; 0 |
| fr | clés touchées sans aucune notation : clés, occurrences | 14 ; 14 |
| en | clés touchées | 118 |
| en | occurrences | 160 (0.0111 des noms) |
| en | textes touchés | 114 sur 2000 (0.0570) |
| en | dont clés typées personne/groupe (>= 3 textes) : clés, occurrences | 0 ; 0 |
| en | clés touchées sans aucune notation : clés, occurrences | 115 ; 153 |

| langue | mesure | valeur |
|---|---|---|
| fr | paires « Nom of/de Nom » lues comme deux noms disjoints (deux majuscules) | 367 dans 228 textes |
| fr | dont la clé jointe existe (même graphie) dans Iconclass : paires, textes | 8 ; 5 |
| fr | dont la clé gauche a des notations (peut déclencher un autre référent) | 111 |
| en | paires « Nom of/de Nom » lues comme deux noms disjoints (deux majuscules) | 392 dans 305 textes |
| en | dont la clé jointe existe (même graphie) dans Iconclass : paires, textes | 0 ; 0 |
| en | dont la clé gauche a des notations (peut déclencher un autre référent) | 60 |

Exemples de paires disjointes (`defauts/defauts_paires_of.tsv`, 759 lignes) :

| langue | gauche | separateur | droite | jointe_dans_iconclass | gauche_a_notation |
|---|---|---|---|---|---|
| fr | Don Pedro | de | Tolède | non | non |
| fr | Plan | de | Strasbourg | non | non |
| fr | Plan | de | Strasbourg | non | non |
| fr | Ringel | d' | Illzach | non | non |
| fr | Casimir | de | Rathsamhausen | non | non |
| fr | Casimir | de | Rathsamhausen | non | non |
| fr | Duc | de | Bordeaux | non | non |
| fr | Comte | de | Chambord | non | non |
| fr | Tabac | de | Clérac | non | non |
| fr | Duc | de | Bordeaux | non | non |
| fr | Duc | de | Bordeaux | non | non |
| fr | Duc | de | Bordeaux | non | non |

Les paires « Nom of/de Nom » lues comme deux noms disjoints sont **nombreuses** (FR 367 dans 228 textes ; EN 392 dans 305 textes, soit 11 % et 15 % des textes), mais le complément joint existe comme clé Iconclass dans peu de cas : FR 8 paires (5 textes) (LOUIS DE GONZAGUE, ANTOINE DE PADOUE, NICOLAS DE MYRE, FRANCOIS DE ASSISE, LOUIS DE TOULOUSE), EN 0. Le risque réel est ailleurs : la clé gauche (« Louis », « Saint Jean ») a elle-même des notations (FR 111 paires, EN 60) et peut déclencher un autre référent (le roi au lieu du saint). La mesure donne la fréquence ; le tort fait n'est pas mesuré ici.

### D4 : pli des accents

| langue | mesure | valeur |
|---|---|---|
| fr | clés touchées | 54 |
| fr | occurrences | 106 (0.0154 des noms) |
| fr | textes touchés | 53 sur 2000 (0.0265) |
| fr | dont clés typées personne/groupe (>= 3 textes) : clés, occurrences | 0 ; 0 |
| fr | clés touchées sans aucune notation : clés, occurrences | 54 ; 106 |
| fr | appariement manqué (clé sans notation, variante corrigée avec notation) : clés, occurrences, textes | 0 ; 0 ; 0 |
| en | clés touchées | 91 |
| en | occurrences | 147 (0.0102 des noms) |
| en | textes touchés | 90 sur 2000 (0.0450) |
| en | dont clés typées personne/groupe (>= 3 textes) : clés, occurrences | 1 ; 3 |
| en | clés touchées sans aucune notation : clés, occurrences | 91 ; 147 |
| en | appariement manqué (clé sans notation, variante corrigée avec notation) : clés, occurrences, textes | 0 ; 0 ; 0 |

| langue | cle | n_textes | n_notations | type | formes |
|---|---|---|---|---|---|
| fr | QU’ | 22 | 0 | non_nom | qu’ (28) |
| fr | JUSQU’ | 7 | 0 | non_nom | jusqu’ (13) |
| fr | NŌGAKU | 4 | 0 | autre | Nōgaku (4) |
| fr | KYŌTO | 2 | 0 |  | Kyōto (2) |
| fr | SENSŌ-E | 2 | 0 |  | sensō-e (2) |
| fr | GEKKŌ | 2 | 0 |  | Gekkō (2) |
| fr | 能楽百番 | 2 | 0 |  | 能楽百番 (2) |
| fr | LAUBSÄGEVORLAGEN | 2 | 0 |  | Laubsägevorlagen (2) |
| fr | QING JUSQU’ | 2 | 0 |  | Qing jusqu’ (2) |
| fr | ŒUVRES | 1 | 0 |  | Œuvres (2) |
| fr | SOTHEBY’S | 1 | 0 |  | Sotheby’s (1) |
| fr | BELLE-ÎLE-EN-MER | 1 | 0 |  | Belle-Île-en-Mer (2) |
| fr | BELLE-ÎLE | 1 | 0 |  | Belle-Île (1) |
| fr | GESETZMÄSSIGKEIT | 1 | 0 |  | Gesetzmässigkeit (1) |
| fr | COMMEDIA DELL’ | 1 | 0 |  | Commedia dell’ (1) |

### D3 : noms de saintes dont les notations 11HH ne sont pas compilées

| langue | mesure | valeur |
|---|---|---|
| fr | noms PROPRES des notations 11HH(NOM) non compilées (le nom entre parenthèses) : clés ; lues dans le corpus | 56 ; 6 |
| fr | textes contenant un de ces noms propres | 10 sur 2000 (0.0050) |
| fr | dont les noms propres sans AUCUNE autre notation (compilée ou partielle) contenant la clé : clés lues ; textes | 2 ; 3 sur 2000 (0.0015) |
| fr | lignes d'index 11HH (notation, langue) lues dans definitions_index | 2612 |
| fr | clés de TOUTES les listes de noms des notations 11HH non compilées (lettres_doublees), y compris clés parasites des listes (D2) | 185 |
| fr | dont clés lues dans le corpus réel (>= 1 texte) | 21 |
| fr | textes contenant une de ces clés | 65 sur 2000 (0.0325) |
| fr | occurrences de ces clés | 84 |
| fr | clés sans AUCUNE notation compilée : clés lues, textes | 8 ; 11 sur 2000 (0.0055) |
| fr | textes avec clé de sainte non compilée ET typée personne/groupe (>= 3 textes) | 0 |
| en | noms PROPRES des notations 11HH(NOM) non compilées (le nom entre parenthèses) : clés ; lues dans le corpus | 56 ; 13 |
| en | textes contenant un de ces noms propres | 24 sur 2000 (0.0120) |
| en | dont les noms propres sans AUCUNE autre notation (compilée ou partielle) contenant la clé : clés lues ; textes | 3 ; 3 sur 2000 (0.0015) |
| en | lignes d'index 11HH (notation, langue) lues dans definitions_index | (total FR+EN ci-contre) |
| en | clés de TOUTES les listes de noms des notations 11HH non compilées (lettres_doublees), y compris clés parasites des listes (D2) | 184 |
| en | dont clés lues dans le corpus réel (>= 1 texte) | 26 |
| en | textes contenant une de ces clés | 53 sur 2000 (0.0265) |
| en | occurrences de ces clés | 74 |
| en | clés sans AUCUNE notation compilée : clés lues, textes | 9 ; 10 sur 2000 (0.0050) |
| en | textes avec clé de sainte non compilée ET typée personne/groupe (>= 3 textes) | 38 |
| fr+en | lignes d'index 11HH lues ; dont non compilées (lettres_doublees) | 2612 ; 2612 |

Noms propres des notations 11HH(NOM) lus dans le corpus (`defauts/saintes_11HH_cles.tsv` : toutes les clés des listes, y compris les parasites) :

| langue | cle | nom_propre_d_une_notation_11HH | n_textes | n_occurrences | n_notations_11HH_non_compilees | n_notations_compilees_avec_cette_cle | exemple_notation | type |
|---|---|---|---|---|---|---|---|---|
| en | CATHERINE | oui | 7 | 13 | 12 | 29 | 11HH(CATHERINE) | personne |
| en | BARBARA | oui | 4 | 5 | 31 | 31 | 11HH(BARBARA) | personne |
| en | MARY MAGDALENE | oui | 3 | 3 | 24 | 36 | 11HH(MARY MAGDALENE) | personne |
| en | MONICA | oui | 3 | 3 | 25 | 2 | 11HH(MONICA) | personne |
| en | VERONICA | oui | 3 | 3 | 28 | 3 | 11HH(VERONICA) | personne |
| en | ANNA | oui | 2 | 3 | 30 | 50 | 11HH(ANNA) |  |
| en | MARTHA | oui | 2 | 3 | 25 | 35 | 11HH(MARTHA) |  |
| fr | AGNES | oui | 2 | 5 | 19 | 1 | 11HH(AGNES) |  |
| fr | CATHERINE | oui | 2 | 2 | 12 | 32 | 11HH(CATHERINE) |  |
| fr | ELISABETH | oui | 2 | 2 | 59 | 20 | 11HH(ELISABETH OF PORTUGAL) |  |
| fr | GENEVIEVE | oui | 2 | 3 | 22 | 0 | 11HH(GENEVIEVE) |  |
| en | AGNES | oui | 1 | 1 | 19 | 1 | 11HH(AGNES) |  |
| en | GERTRUDE | oui | 1 | 1 | 22 | 0 | 11HH(GERTRUDE) |  |
| en | HELENA | oui | 1 | 1 | 30 | 4 | 11HH(HELENA) |  |
| en | LUCY | oui | 1 | 1 | 24 | 0 | 11HH(LUCY) |  |
| en | SCHOLASTICA | oui | 1 | 1 | 27 | 2 | 11HH(SCHOLASTICA) |  |
| en | URSULA | oui | 1 | 1 | 18 | 0 | 11HH(URSULA) |  |
| fr | ANNA | oui | 1 | 1 | 30 | 28 | 11HH(ANNA) |  |
| fr | JULIANA | oui | 1 | 1 | 25 | 0 | 11HH(JULIANA) |  |

- **Noms propres des notations 11HH(NOM) non compilées** (le nom entre parenthèses) : FR 10 textes (0,5 %), EN 24 textes (1,2 %). Ceux dont le nom n'a *aucune autre notation* (compilée ou partielle) : FR 3 textes, EN 3 textes. Les 2 612 lignes d'index 11HH lues (FR+EN) sont toutes non compilées (`lettres_doublees`).
- **Mesure large** (toutes les clés des listes de noms de ces notations, y compris clés parasites D2 : « pierre » dans « pierre noire », etc.) : FR 185 clés, 65 textes (3,25 %) ; EN 184 clés, 53 textes (2,65 %). Cette mesure surestime l'effet (clés parasites) ; elle n'est donnée que comme borne haute.
- **Saintes** (tableau ci-dessus) : EN CATHERINE (7 textes), BARBARA (4), MARY MAGDALENE, MONICA, VERONICA (3 chacune) ; FR AGNES, CATHERINE, ELISABETH, GENEVIEVE (2). L'effet sur les priorités est faible : c'est un défaut de compilation à *fréquence réelle basse* (≤ 1,2 % des textes), à comparer à D1a et D1b.

## 8. hyp : hypothèses `designation_supposee` du noyau

Mesure : commande complète (`commande.pl`, base `main`) sur les 705 textes (FR 318, EN 387) qui contiennent au moins une des 130 clés retenues (les 48 du 17/12 et les 100 premières du critère A). « hyp d'une clé » = nombre de textes dont la sortie contient une `designation_supposee` pour cette clé (extraction par motif sur la sortie JSON ; `hyp_noyau.py`). Pour les clés hors de ces 130, hyp est « non mesuré », pas 0.

Statuts des documents : 623 « ok », 80 « interrompu » (délai de 30 s par document : la sortie est partielle, **hyp est alors une borne basse**), 2 « erreur » (`joconde:01610014721`, `joconde:M0809029343`) ; tous comptés, aucun écarté (`hyp/hyp_statuts.tsv`). La commande a dû être lancée par blocs de 50 documents pour tenir la mémoire.

Résultats : 92 des 111 clés personnes/groupes mesurées ont hyp ≥ 1 (A : 91 sur 110). hyp ressemble au nombre de textes de la clé pour les figures sacrées (CHRIST EN 60 sur 63, JESUS FR 26 sur 36, BUDDHA 21 sur 21, PARIS EN 72 sur 74, PARIS FR 52 sur 66), est nul pour des clés à S ≥ 1 (LOUIS, HENRI, FRANCOIS FR, JESUS EN : cause non examinée ici). La colonne `hyp 17/12` du § 4 vient du banc de 216 cas du 17/12 (autres textes) : elle n'est pas comparable terme à terme ; l'écart (PARIS EN : 0 contre 72) n'est pas expliqué ici.

**Reproductibilité de hyp** : le délai de 30 s dépend de la charge ; deux exécutions complètes ont donné 630 / 73 / 2 puis 623 / 80 / 2 (ok / interrompu / erreur) et des hyp qui diffèrent de ±1 pour quelques clés (PARIS FR 51 puis 52, CHRIST FR 26 puis 25, VIERGE FR 12 puis 13, JOSEPH EN 13 puis 12…). Les valeurs affichées sont celles de la seconde exécution, rejouée par `rejouer_tout.sh` ; la première est conservée dans le brouillon de l'agent. Quelques chunks de la commande meurent par dépassement de pile (1 Go) ; `hyp_noyau.py` relance les documents restants et isole le document suspect ; tous les 705 documents ont fini par produire une sortie.

## 9. Couverture : part des occurrences de noms de personnes et de groupes couverte par les k premières clés

« Occurrences » : faits `nom` du lecteur. *Dénominateur typé* = occurrences des clés typées personne/groupe (≥ 3 textes) : **borne basse** du vrai total. *Dénominateur corrigé* = + occurrences des clés non typées × part de
personnes/groupes de l'audit : estimation, incertaine (voir § 2). *Ordre critère A* : les k premières clés du classement ci-dessus (FR et EN : classements de la langue) ; *ordre occurrences* : les k clés les plus fréquentes
quelle que soit S (borne haute de ce que k clés peuvent couvrir). Pour FR, le classement A n'a que 43 clés (S ≥ 1 et ≥ 3 textes) : au-delà, la couverture n'augmente plus. Lignes `les_48_du_17_12` / `les_33_A_du_17_12` : les clés du 17/12
jugées personnes/groupes aujourd'hui (ou non typées), couverture réelle.

| langues | k | ordre des clés | clés prises | occurrences couvertes | occurrences P/G typées (dénominateur) | part (dénominateur typé) | part (dénominateur corrigé par l'audit) | part pondérée (dén. typé) | part des textes touchés |
|---|---|---|---|---|---|---|---|---|---|
| fr | 10 | ordre_critere_A | 10 | 422 | 975 | 43.3 % | 14.5 % | 48.5 % | 10.0 % |
| fr | 10 | ordre_occurrences_(borne_haute) | 10 | 437 | 975 | 44.8 % | 15.0 % | 46.2 % | 10.2 % |
| fr | 20 | ordre_critere_A | 20 | 530 | 975 | 54.4 % | 18.2 % | 62.6 % | 12.3 % |
| fr | 20 | ordre_occurrences_(borne_haute) | 20 | 603 | 975 | 61.9 % | 20.8 % | 64.2 % | 13.1 % |
| fr | 48 | ordre_critere_A | 43 | 669 | 975 | 68.6 % | 23.0 % | 77.8 % | 14.9 % |
| fr | 48 | ordre_occurrences_(borne_haute) | 48 | 820 | 975 | 84.1 % | 28.2 % | 85.9 % | 17.3 % |
| fr | 100 | ordre_critere_A | 43 | 669 | 975 | 68.6 % | 23.0 % | 77.8 % | 14.9 % |
| fr | 100 | ordre_occurrences_(borne_haute) | 89 | 975 | 975 | 100.0 % | 33.6 % | 100.0 % | 20.8 % |
| en | 10 | ordre_critere_A | 10 | 428 | 2379 | 18.0 % | 8.0 % | 19.1 % | 11.2 % |
| en | 10 | ordre_occurrences_(borne_haute) | 10 | 516 | 2379 | 21.7 % | 9.7 % | 21.4 % | 11.7 % |
| en | 20 | ordre_critere_A | 20 | 553 | 2379 | 23.2 % | 10.3 % | 24.4 % | 14.1 % |
| en | 20 | ordre_occurrences_(borne_haute) | 20 | 733 | 2379 | 30.8 % | 13.7 % | 30.3 % | 14.6 % |
| en | 48 | ordre_critere_A | 48 | 781 | 2379 | 32.8 % | 14.6 % | 34.4 % | 17.6 % |
| en | 48 | ordre_occurrences_(borne_haute) | 48 | 1125 | 2379 | 47.3 % | 21.1 % | 46.8 % | 22.4 % |
| en | 100 | ordre_critere_A | 78 | 925 | 2379 | 38.9 % | 17.3 % | 40.4 % | 19.9 % |
| en | 100 | ordre_occurrences_(borne_haute) | 100 | 1592 | 2379 | 66.9 % | 29.8 % | 66.5 % | 30.3 % |
| deux | 10 | ordre_critere_A | 10 | 600 | 3354 | 17.9 % | 7.3 % | 25.5 % | 9.0 % |
| deux | 10 | ordre_occurrences_(borne_haute) | 10 | 621 | 3354 | 18.5 % | 7.5 % | 24.2 % | 9.2 % |
| deux | 20 | ordre_critere_A | 20 | 850 | 3354 | 25.3 % | 10.3 % | 33.8 % | 10.6 % |
| deux | 20 | ordre_occurrences_(borne_haute) | 20 | 959 | 3354 | 28.6 % | 11.6 % | 34.1 % | 11.0 % |
| deux | 48 | ordre_critere_A | 48 | 1143 | 3354 | 34.1 % | 13.9 % | 43.7 % | 13.5 % |
| deux | 48 | ordre_occurrences_(borne_haute) | 48 | 1477 | 3354 | 44.0 % | 17.9 % | 48.1 % | 15.3 % |
| deux | 100 | ordre_critere_A | 100 | 1490 | 3354 | 44.4 % | 18.1 % | 55.8 % | 16.7 % |
| deux | 100 | ordre_occurrences_(borne_haute) | 100 | 2049 | 3354 | 61.1 % | 24.8 % | 62.9 % | 20.8 % |
| fr | 18 | les_48_du_17_12 | 18 | 277 | 975 | 28.4 % | 9.5 % | 31.5 % | 7.3 % |
| en | 28 | les_48_du_17_12 | 28 | 373 | 2379 | 15.7 % | 7.0 % | 16.4 % | 9.6 % |
| deux | 46 | les_48_du_17_12 | 46 | 650 | 3354 | 19.4 % | 7.9 % | 23.9 % | 8.4 % |
| fr | 16 | les_33_A_du_17_12 | 16 | 277 | 975 | 28.4 % | 9.5 % | 31.5 % | 7.3 % |
| en | 15 | les_33_A_du_17_12 | 15 | 357 | 2379 | 15.0 % | 6.7 % | 15.6 % | 9.2 % |
| deux | 31 | les_33_A_du_17_12 | 31 | 634 | 3354 | 18.9 % | 7.7 % | 23.6 % | 8.2 % |

## 10. Limites, mesures défavorables gardées

Mesures défavorables et limites, toutes gardées :

1. **La prose de catalogue n'est pas la population des figures.** Les clés lues incluent des auteurs, donateurs, artistes, lieux de conservation, titres de séries. Seule la colonne « type » (jugement de l'agent) sépare ce qui est figuré ou nommé comme personne/groupe ; elle ne dit pas si la personne est *figurée* dans l'œuvre ou seulement *mentionnée* (auteur, dédicataire).
2. **Typage = un seul juge, à partir du contexte de la première occurrence** (plus l'échantillon d'audit de 120 occurrences rares, un seul juge). Aucun tiers n'a relu. Les clés qui fusionnent plusieurs référents sont marquées `ambigu = oui` (39 clés), non scindées.
3. **Sensibilité du lecteur au lot.** UDPipe segmente différemment selon les textes qui l'entourent dans un même appel (lot de 20 contre lot de 1 : 76 lignes différentes sur 474, sur 80 textes). La mesure est faite à un texte par appel (le plus reproductible) ; la commande complète de production n'est pas forcément dans ce cas.
4. **EN : deux institutions seulement** (AIC, Cleveland). Des séries quasi identiques gonflent des comptes de textes (par ex. 19 textes autour d'une même série Motherwell/Pintura). Les rangs EN décrivent ces deux catalogues, pas « l'anglais ».
5. **FR : 18,8 % du vivier est dans des cellules (musée × strate) sans aucun texte tiré** ; les poids ne les représentent pas. Taille effective de Kish : FR 661, EN 1 843 (sur 2 000 chacun). Les parts « pondérées » ne corrigent pas ce biais, elles sont données à côté des parts brutes.
6. **Les S et N viennent de la base `main`** (UDPipe 1, sans registre C14), non de la base périmée du 17/12 : un rang « 17/12 » et un rang « réel » ne reposent donc pas sur les mêmes S. Les S sont comptés comme le script du 17/12, copie conforme.
7. **Spearman** : petits effectifs (33 à 48 clés), beaucoup d'ex æquo (la plupart des clés des 48 ont 0 ou 1-2 textes réels) ; l'intervalle bootstrap est large et à lire comme tel.
8. **hyp** n'est mesuré que sur les textes contenant au moins une des 130 clés retenues (48 anciennes ∪ 100 premières du critère A) ; le délai par défaut (30 s par document) peut donner des statuts « incomplet » ; la commande complète accumule de la mémoire (limite de pile de 1 Go atteinte vers 120-170 documents par processus) : le lancement se fait par blocs de 50 documents, avec reprise. Les statuts sont dans `hyp/hyp_statuts.tsv` ; un document sans résultat est compté, non écarté.
9. **D1c** : seule l'orthographe exacte « X of Y » / « X de Y » est comptée. **D2** (clés parasites) n'est pas mesuré.
10. **Clés du 17/12** : 24 des 48 ont au moins 3 textes réels, 14 n'en ont aucun (mesure défavorable à la liste du 17/12, gardée).
11. Les parts de textes contenant un nom de personne/groupe sont des **bornes basses** (clés typées ≥ 3 textes) ; la borne haute (toute clé rare) et l'estimation par audit sont données à côté, avec leur incertitude (n = 120).
12. Rien n'a été corrigé dans le moteur ; les défauts D1 à D4 sont **mesurés sur les clés lues**, pas corrigés puis remesurés.

## 11. Décisions et points à trancher (escalades)

Points qui demandent une décision de la propriétaire ou de l'orchestrateur ; l'agent n'a pas tranché.

1. **Homonymes de personne et de lieu parmi les clés de tête.** `PARIS` est, selon la mesure, parmi les toutes premières clés (rang 1 ou 2), typée `personne_ou_lieu` : sur le corpus, la ville domine (très peu de contextes de Pâris de Troie : 2 textes FR, 3 EN avec un indice mythologique). Même question pour `ORLEANS`, `WASHINGTON`, `BOURBON`, `CONDE`, `AUMALE`, `LORRAINE`, `BERRY`. Le classement « personnes/groupes » fournit à la fois la variante large (ambigus inclus) et la variante stricte (ambigus exclus) ; **laquelle sert à choisir les familles du pilote ?**
2. **Clés fusionnant plusieurs référents** (`GOD`, `RAPHAEL`, `FRANCIS`, `PAN`, `DAVID`, `GEORGE`, `PAUL`, `CHARLES`, `GABRIEL`…) : l'unité « clé du moteur » est-elle l'unité de relecture humaine, ou faut-il relire par référent ? (La question est conceptuelle ; l'agent n'y répond pas.)
3. **Auteurs, donateurs, artistes** : le pilote est limité aux personnes et groupes nommés, mais les clés de tête mêlent figurés et mentionnés. Faut-il un critère de rôle (figure / auteur / donateur) avant la relecture ? Aucun n'existe dans la mesure.
4. **Choix des deux familles contrastées du pilote** : non fait ici (hors de cette mesure). Les éléments sont aux § 3 (rang réel), § 6 (clés sans notation), § 7 (défauts D1 à D4, 11HH) et § 9 (couverture) ; la préparation des défauts de compilation, des appariements manqués et des 11HH doit précéder l'investissement humain.
5. **Typologie à faire relire** par un tiers (au moins les 345 clés « personne » et 15 « groupe_nommé », et les 39 ambiguës) avant de s'en servir comme critère d'entrée du pilote.
6. **Observations hors périmètre**, signalées pour mémoire : (a) la segmentation UDPipe dépend du lot ; (b) la commande complète `commande.pl` consomme ≈ 4 Go par processus et atteint la limite de pile de 1 Go vers 120 à 170 documents par exécution. Aucune correction faite.

## 12. Reproduction

`sh outils/rejouer_tout.sh SORTIE` (≈ 25 min de lecture + 5 min de poids + ≈ 35 min de commande complète pour hyp ; `--sans-hyp` saute la commande complète). Il vérifie les empreintes des entrées, arrête avec le code 5 si l'échantillon d'audit
tiré après la lecture n'est pas celui qui a été jugé, relit les SHA-256 des entrées après coup (code 4 si l'une a changé) et écrit `MANIFESTE.sha256`.
Les fichiers de jugement de l'agent (`typologie_provisoire.tsv`, `entrees_jugement/audit_rares.tsv`, `typage_codes.txt`) sont des **entrées** : toute clé lue dans ≥ 3 textes sans typage arrête le script (pas de repli).

Les fragments de prose (`prose/*.md`) et ce gabarit sont de l'agent, hachés dans `prose.sha256` ; `outils/assembler_final.sh SORTIE` régénère les tableaux, `RESULTATS.md` et `MANIFESTE.sha256` sans relire le corpus. Les statuts de hyp dépendent de la charge (§ 8).
