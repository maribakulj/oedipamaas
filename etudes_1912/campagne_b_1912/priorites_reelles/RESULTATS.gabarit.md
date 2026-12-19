# Priorités des clés de désignation sur des descriptions réelles (campagne B), 19/12/2026

Rôle : `python-engineer` (Sonnet 5.5). **Mesure seule** : aucune correction du moteur, aucun fichier du dépôt ni des dossiers d'entrée modifié, rien de commité.
Les tableaux de ce fichier sont générés (`outils/generer_tableaux.py`) depuis les TSV ; la prose est de l'agent (`RESULTATS.gabarit.md`).
Tout est rejouable par `outils/rejouer_tout.sh SORTIE` ; empreintes SHA-256 des entrées (avant et après) et des sorties dans `MANIFESTE.sha256` et `entrees_avant.sha256`.

> **Ce que ce document n'est pas.** Les types (personne, lieu, objet…) sont un **jugement de l'agent**, non vérifié par un tiers (`typologie_provisoire.tsv`). Une « clé » est ce que
> le moteur lit (`normaliser_nom/2` actuelle), pas un individu. Les fréquences décrivent de la prose de catalogue (Joconde) et de cartel (AIC, Cleveland), pas la population des œuvres.

## 0. Synthèse

{{inc:synthese}}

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

{{inc:lecture}}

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

{{inc:audit}}

(effectifs faibles : un intervalle large ; un seul juge.)

## 3. Classement des clés de personnes et de groupes nommés sur le corpus réel

Critère A (comme `selectionner_cles.py` du 17/12) : clé de personne ou de groupe typée, lue dans **au moins 3 textes** (le banc comptait des « cas » ; un corpus réel n'a que des textes) et **S ≥ 1** (au moins une notation dont la condition
suffisante compilée exige la clé). Rang par (textes, S) décroissants. Colonnes : part brute (textes contenant la clé / 2 000 de la langue) avec intervalle de Wilson, part pondérée, nombre d'institutions
(FR : musées ; EN : 2 au plus, AIC et Cleveland : **ce n'est pas une mesure de diversité** : une série de cartels décrivant la même suite d'estampes compte pour autant de textes), S, hyp (voir § 8), « (?) » = clé ambiguë.
Les fichiers complets (toutes les clés typées personne/groupe, avec leur rang de fréquence sans le filtre S, FR, EN et les deux) : `classement/classement_personnes_groupes*.tsv`.

### 3.1 Les deux langues (48 premières)

{{inc:classement_deux}}

### 3.2 Français (30 premières)

{{inc:classement_fr}}

### 3.3 Anglais (30 premières)

{{inc:classement_en}}

{{inc:note_classement}}

## 4. Comparaison avec les 48 clés du 17/12

{{inc:comparaison_synthese}}

« rho » : corrélation de rang de Spearman, ex æquo moyennés, intervalle par bootstrap (2 000 tirages de clés). Elle compare le **rang du 17/12** et la **fréquence réelle** ; beaucoup de clés anciennes ont 0 texte réel, d'où des ex æquo massifs : la valeur est donnée pour qu'on voie qu'elle est faible
(33 clés A) ou gonflée par les clés E et B à fréquence nulle (48 clés), pas pour la lire comme un accord.

### 4.1 Les 48 clés du 17/12 : fréquence réelle

(cas = nombre de cas du banc de développement /216 ; textes réels /2 000 de la langue ; « rang A nouveau » = rang dans le classement A ci-dessus, vide si la clé n'y est pas ; S 17/12 : base périmée du 15/12.)

{{inc:comparaison_48}}

### 4.2 Entrées : les clés du nouveau top 48 qui n'étaient pas dans les 48

{{inc:entrees}}

### 4.3 Sorties : les clés du 17/12 absentes du nouveau top 48

{{inc:sorties}}

## 5. Part des textes réels qui contiennent au moins un nom de personne ou de groupe

{{inc:parts_textes}}

Lecture. *Borne basse (clés typées)* : textes contenant au moins une clé typée personne/groupe (≥ 3 textes) : c'est un minimum, les noms rares n'y sont pas. *Borne haute* : on ajoute les textes qui contiennent au moins un nom rare non typé
(il suffit qu'il y en ait un). *Estimation avec audit* : chaque nom rare est une personne ou un groupe avec la probabilité de l'audit de sa langue ; l'intervalle ne propage que l'incertitude de l'audit (pas l'indépendance supposée entre noms ni le juge unique).
*Stricte* : sans `personne_ou_lieu`. *Pondérée* : poids de tirage ; pour « deux » : moyenne des deux langues (les poids FR et EN n'ont pas la même échelle). Les noms comptés incluent les auteurs, donateurs et artistes cités dans les notices.

## 6. Clés lues sans aucune notation (appariements manqués)

« Sans notation » : aucune requête compilée de la base `main` ne contient la clé dans un atome `nom` (n_notations = 0, définition de `agreger_cles.py`). C'est plus large que l'« appariement manqué » du 17/12
(qui exigeait en plus qu'une variante de graphie ait des notations) : les deux sont donnés.

{{inc:defaut_SN}}

Par type de clé (clés lues dans ≥ 3 textes, typées par l'agent) :

{{inc:sans_notation_par_type}}

### 6.1 Les 30 premières, par nombre de textes (toutes natures)

{{inc:sans_notation_top30}}

### 6.2 Les 30 premières parmi les personnes et groupes typés

{{inc:sans_notation_top30_pg}}

{{inc:note_sans_notation}}

## 7. Défauts D1 à D4 du diagnostic, mesurés sur la prose réelle

Définitions : `diagnostic_noms/DIAGNOSTIC.md`, § 2 à § 5 ; mesures `defauts/defauts_resume.tsv`, clés touchées une à une dans `defauts/defauts_cles.tsv`. « Manque » = la clé lue n'a aucune notation et la variante corrigée en a.

### D1a : traits d'union conservés dans la clé

{{inc:defaut_D1a_trait_d_union}}

{{inc:cles_D1a_trait_d_union}}

### D1b : mot en minuscule lu comme partie du nom (PROPN minuscule)

{{inc:defaut_D1b_minuscule}}

{{inc:cles_D1b_minuscule}}

Manques D1b (clé sans les mots minuscules a des notations) et D1c (clé jointe `A OF B` / `A DE B` existe dans Iconclass) :

{{inc:manques_D1b_D1c}}

### D1c : compléments « of / de »

Deux mesures : (i) le nom lu contient lui-même la particule (jointure déjà faite, avec un titre de saint), (ii) deux noms disjoints séparés exactement par « of » (EN) ou « de / du / des / d' » (FR), tous deux en capitale
(la jointure exigerait un titre de saint, `interpretation.pl:198`).

{{inc:defaut_D1c_particule_dans_le_nom_joint}}

{{inc:defaut_D1c_paires_disjointes_of_de}}

Exemples de paires disjointes (`defauts/defauts_paires_of.tsv`, 759 lignes) :

{{inc:paires_of_exemples}}

{{inc:note_of}}

### D4 : pli des accents

{{inc:defaut_D4_accent_non_plie}}

{{inc:cles_D4_accent_non_plie}}

### D3 : noms de saintes dont les notations 11HH ne sont pas compilées

{{inc:defaut_D3}}

Noms propres des notations 11HH(NOM) lus dans le corpus (`defauts/saintes_11HH_cles.tsv` : toutes les clés des listes, y compris les parasites) :

{{inc:saintes_11HH}}

{{inc:note_d3}}

## 8. hyp : hypothèses `designation_supposee` du noyau

{{inc:note_hyp}}

## 9. Couverture : part des occurrences de noms de personnes et de groupes couverte par les k premières clés

« Occurrences » : faits `nom` du lecteur. *Dénominateur typé* = occurrences des clés typées personne/groupe (≥ 3 textes) : **borne basse** du vrai total. *Dénominateur corrigé* = + occurrences des clés non typées × part de
personnes/groupes de l'audit : estimation, incertaine (voir § 2). *Ordre critère A* : les k premières clés du classement ci-dessus (FR et EN : classements de la langue) ; *ordre occurrences* : les k clés les plus fréquentes
quelle que soit S (borne haute de ce que k clés peuvent couvrir). Pour FR, le classement A n'a que 43 clés (S ≥ 1 et ≥ 3 textes) : au-delà, la couverture n'augmente plus. Lignes `les_48_du_17_12` / `les_33_A_du_17_12` : les clés du 17/12
jugées personnes/groupes aujourd'hui (ou non typées), couverture réelle.

{{inc:couverture}}

## 10. Limites, mesures défavorables gardées

{{inc:limites}}

## 11. Décisions et points à trancher (escalades)

{{inc:decisions}}

## 12. Reproduction

`sh outils/rejouer_tout.sh SORTIE` (≈ 25 min de lecture + 5 min de poids + ≈ 35 min de commande complète pour hyp ; `--sans-hyp` saute la commande complète). Il vérifie les empreintes des entrées, arrête avec le code 5 si l'échantillon d'audit
tiré après la lecture n'est pas celui qui a été jugé, relit les SHA-256 des entrées après coup (code 4 si l'une a changé) et écrit `MANIFESTE.sha256`.
Les fichiers de jugement de l'agent (`typologie_provisoire.tsv`, `entrees_jugement/audit_rares.tsv`, `typage_codes.txt`) sont des **entrées** : toute clé lue dans ≥ 3 textes sans typage arrête le script (pas de repli).

Les fragments de prose (`prose/*.md`) et ce gabarit sont de l'agent, hachés dans `prose.sha256` ; `outils/assembler_final.sh SORTIE` régénère les tableaux, `RESULTATS.md` et `MANIFESTE.sha256` sans relire le corpus. Les statuts de hyp dépendent de la charge (§ 8).
