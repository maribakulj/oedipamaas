# R-A : rappel de bout en bout par deux instruments déterministes (protocole PROTOCOLE_C5_SUIVANTE_RAPPEL.md, § 10.1)

Rôle : `python-engineer` (délégation rappel-ra-2). Python justifié : outil de mesure indépendant du moteur (§ 12 du protocole ; `docs/ARCHITECTURE_LANGAGES.md`, § 5) ;
aucun composant du moteur n'est créé, aucune connaissance n'est construite ou transformée. Aucun fichier du dépôt, aucun commit. Aucune référence scellée, aucun jeu indépendant.
Commandes exactes : `LISEZMOI.md`. Identité des états : `MANIFESTE_ETATS.json`. Résultats détaillés : `rappel_ra.json`, `ra1/`, `ra2/`.

Ces instruments sont **construits** (§ 10.1) : leur rappel ne s'étend pas à une population ; ils servent à suivre les états et à attribuer les omissions.

## 1. R-A1 : fiches de P-comp (français)

Code attendu = notation de la fiche de chacun des 100 textes français positifs de P-comp, **sous l'hypothèse déclarée que le texte la justifie** (non vérifiée ; R-B la contrôle).
Retrouvé : le code est produit par le codage libre de l'état (tout statut). Retrouvé en amont : il ne l'est pas, mais un ancêtre strict (parents canoniques d'Iconclass, `arbre:parent/2`)
l'est. Omis : ni l'un ni l'autre. Dépouillement de `couples.jsonl`, `candidats.jsonl` et `textes_exclus.json` de E0 à E7 ; aucun nouveau codage.

| état | retrouvé (exact) | retrouvé en amont | omis | dont texte interrompu | retrouvé ou en amont | codes produits par texte |
|---|---|---|---|---|---|---|
| E0 | 12 | 33 | 55 | 1 | 45 | 255.2 |
| E1 | 12 | 33 | 55 | 1 | 45 | 255.2 |
| E2 | 12 | 33 | 55 | 1 | 45 | 255.2 |
| E3 | 12 | 33 | 55 | 1 | 45 | 255.2 |
| E4 | 12 | 33 | 55 | 1 | 45 | 255.2 |
| E5 | 12 | 33 | 55 | 1 | 45 | 255.2 |
| E6 | 12 | 34 | 54 | 0 | 46 | 258.9 |
| E7 | 12 | 34 | 54 | 0 | 46 | 258.9 |

- Les 12 codes retrouvés sont les mêmes fiches de E0 à E7, tous de statut `conditionnel` (aucun `etabli`, aucun `etablissable`). Pour les fiches « en amont », le statut de l'ancêtre produit est `conditionnel`, sauf en E0 : {'conditionnel': 26, 'etablissable': 7} (les `etablissable` de E0 deviennent conditionnels en E1). Un code retrouvé l'est parmi environ 258.9 codes produits par texte en E7.
- E0 à E5 : le texte positif 156 est interrompu par le délai (300 s), donc omis ; en E6 et E7 il est codé. Le seul changement de classe de la chaîne est E5 → E6 (fiche 68 : omis → en amont).
- En amont, E7 : 34 fiches, dont 5 à 1 pas, 9 à 2 pas, 20 à 3 pas ou plus ; aucun ancêtre n'est une racine de l'arbre.
  Un ancêtre produit n'est pas le code : « en amont » ne dit pas que le moteur propose la bonne spécificité.

### Pertes des lectures filtrées de E7 (codes attendus produits par E7 puis écartés)

| lecture de E7 | gardés | écartés | null (comptés non retenus) | rappel exact restant (sur 100 fiches) |
|---|---|---|---|---|
| A-c | 7 | 5 | 0 | 7 |
| A-cert | 0 | 12 | 0 | 0 |
| A-lex | 1 | 11 | 0 | 1 |
| A-lex (variante vacuité vraie) | 1 | 11 | 0 | 1 |
| A-pref (historique) | 5 | 7 | 0 | 5 |
| A-pref (rang_traduction_cumule) | 7 | 5 | 0 | 7 |
| A-renf | 12 | 0 | 0 | 12 |

Sur les 12 codes retrouvés : A-c en perd 5, A-pref (rang de traduction) 5 (sous la politique historique : 7),
A-lex 11 (la variante où la vacuité est vraie donne la même chose), A-cert 12 (aucun code n'est certifié), A-renf 0. Aucun `null` de filtre sur ces 12 codes.
Effectif de 12 : une perte se lit en nombre de codes, pas en proportion.

### Attribution des omissions de E7 par la requête fermée de la vraie notation

Omission = code attendu non produit exactement par E7 : 88 fiches (54 omises, 34 retrouvées seulement en amont).
**Outil** : `complement.pl` (script de mesure de la mesure NOYAU 0.4, branche de données, hors dépôt) pose la requête suffisante donnée à `satisfaction:satisfaire/5` sur le graphe du lecteur, avec le K de E7,
et rend les atomes manquants avec leurs éléments d'attribution. La requête est celle de la **vraie notation**, lue dans `requetes_index.pl` de E7 (français). Aucun Prolog n'est écrit ;
la copie de `complement.pl` ne diffère de l'original que par deux chemins absolus (diff dans `LISEZMOI.md`). **Aucun outil du dépôt ne pose cette requête** : `outils/vertical/coder.pl` rend le statut de la notation visée
dans le codage libre (pas d'atomes), `outils/croise/croiser.pl` demande des graphes et des requêtes de référence que ces fiches n'ont pas, `mesurer_moteur.pl` passe par l'adaptateur de banc. À confirmer par l'orchestration.

Contrôle : la requête fermée conclut (`etablie_sous_hypotheses`) pour exactement les 12 codes retrouvés, et pour aucune des 88 omissions
(`{"omission_requete_fermee_ne_conclut_pas": 88, "retrouve_et_requete_fermee_conclut": 12}`). **La cause 5 « sélection, génération » est donc vide** : le codage libre produit tout ce que la requête fermée établit.
Cause 5 « budget ou délai » : aucun texte positif interrompu en E7.

Première cause (§ 10.3), selon la lecture de K (littérale : un seul mot candidat sans sens suffit pour la lexicalisation ; stricte : tous les candidats sans sens) :

| lecture K | groupe | n | hors_portee | compilation | lexicalisation | connaissances | lecteur | noyau | selection_generation | mixte | non_attribuee |
|---|---|---|---|---|---|---|---|---|---|---|---|
| litterale | toutes | 88 | 39 | 39 | 2 | 2 | 3 | 1 | 0 | 2 | 0 |
| litterale | omis | 54 | 27 | 19 | 2 | 2 | 3 | 0 | 0 | 1 | 0 |
| litterale | en_amont | 34 | 12 | 20 | 0 | 0 | 0 | 1 | 0 | 1 | 0 |
| stricte | toutes | 88 | 39 | 39 | 0 | 5 | 3 | 1 | 0 | 1 | 0 |
| stricte | omis | 54 | 27 | 19 | 0 | 5 | 3 | 0 | 0 | 0 | 0 |
| stricte | en_amont | 34 | 12 | 20 | 0 | 0 | 0 | 1 | 0 | 1 | 0 |

Ensemble des causes (une omission mixte compte dans chacune ; « hors portée » et « compilation » viennent des règles 0 et 1, les autres causes des atomes manquants de la requête fermée, y compris dans les requêtes partielles) :

| lecture K | n | hors_portee | compilation | lexicalisation | connaissances | lecteur | noyau | selection_generation | non_attribuee |
|---|---|---|---|---|---|---|---|---|---|
| litterale | 88 | 39 | 39 | 26 | 25 | 15 | 3 | 0 | 10 |
| stricte | 88 | 39 | 39 | 10 | 36 | 15 | 3 | 0 | 10 |

- **Hors portée (règle 0)** : 39 omissions, soit {"[gabarit_a_remplir]": 1, "[lettres_doublees]": 24, "[type(attribut)]": 8, "[type(concept)]": 6} : la notation n'a pas de requête par principe
  (`pas_pris_en_charge/3` de `requetes_iconclass.pl` : lettres doublées, gabarit à remplir, type concept ou attribut). Elles ne dépendent ni de K ni du lecteur.
- **Compilation (règle 1)** : 39 omissions (requête `partielle`, ou `non_prise_en_charge` avec requête : fiche 156, construction négative). Ces requêtes sont aussi manquantes par ailleurs : voir l'ensemble des causes.
- **Au-delà de la compilation** : 10 omissions seulement (requêtes `compilee`) : lecteur, K (lexicalisation, connaissances), un cas du noyau (fiche 12, 48C241 : tous les atomes satisfaits, requête non établie).
- Sensibilité de la lecture de K : de la lecture littérale à la stricte, la lexicalisation passe de 2 à 0 et les connaissances de 2 à 5 (omissions de requêtes compilées) ; dans l'ensemble des causes, lexicalisation 26 → 10, connaissances 25 → 36.

## 2. R-A2 : banc de développement, requête fermée (216 cas, 1 494 textes, référence de développement v3.2 `6c7e243d…`)

Commande de la mesure NOYAU 0.4 (`mesurer_moteur.py --k …/k`, comme `lancer.sh`), puis `complement.pl` pour les atomes. K de E7 pour les deux états ; base de chaque état refaite par son code
(E10 : chaîne refaite en 965s, produits `libelles_lus`, `definitions_index` et `requetes_index` **octet pour octet identiques** à ceux de E7 : vérifié par empreinte).
E7 = `853b607a` ; E10 = tête de `origin/main` au moment de la mesure, `d6c41d5d` (PR #65), worktree détaché `/home/user/wt/E10`, `git status` vide.
Durées de mesure : E7 336.6 s, E10 191.3 s ; pic 2.93 Go.

Omissions (référence `etablie`, moteur ni `etablie` ni `etablie_sous_hypotheses`) : **E7 : 250 fr / 238 en ; E10 : 250 / 238** ;
bilan 0.4, c5 : 250 / 238. Devenues conditionnelles : E7 et E10 11 fr / 19 en (0.4 : 11 / 16).

Première cause (§ 10.3), toutes lectures, avec la ligne du bilan 0.4 (lecture littérale ; « représentation » du bilan = « noyau » ici) :

| état | lecture K | langue | omissions | hors_portee | compilation | lexicalisation | connaissances | lecteur | noyau | selection_generation | mixte | non_attribuee |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| E7 | litterale | fr | 250 | 0 | 162 | 19 | 11 | 7 | 1 | 0 | 42 | 8 |
| E7 | litterale | en | 238 | 0 | 143 | 34 | 10 | 5 | 10 | 0 | 32 | 4 |
| E7 | stricte | fr | 250 | 0 | 162 | 10 | 25 | 7 | 1 | 0 | 37 | 8 |
| E7 | stricte | en | 238 | 0 | 143 | 8 | 27 | 5 | 10 | 0 | 41 | 4 |
| E10 | litterale | fr | 250 | 0 | 162 | 19 | 11 | 7 | 1 | 0 | 42 | 8 |
| E10 | litterale | en | 238 | 0 | 143 | 34 | 10 | 5 | 10 | 0 | 32 | 4 |
| E10 | stricte | fr | 250 | 0 | 162 | 10 | 25 | 7 | 1 | 0 | 37 | 8 |
| E10 | stricte | en | 238 | 0 | 143 | 8 | 27 | 5 | 10 | 0 | 41 | 4 |
| bilan 0.4 (c5) | litterale | fr | 250 | 0 | 162 | 19 | 11 | 7 | 1 | 0 | 42 | 8 |
| bilan 0.4 (c5) | litterale | en | 238 | 0 | 143 | 34 | 10 | 5 | 10 | 0 | 32 | 4 |

Ensemble des causes :

| état | lecture K | langue | hors_portee | compilation | lexicalisation | connaissances | lecteur | noyau | selection_generation | non_attribuee |
|---|---|---|---|---|---|---|---|---|---|---|
| E7 | litterale | fr | 0 | 162 | 181 | 135 | 65 | 4 | 0 | 89 |
| E7 | litterale | en | 0 | 143 | 154 | 97 | 67 | 15 | 0 | 46 |
| E7 | stricte | fr | 0 | 162 | 107 | 200 | 65 | 4 | 0 | 89 |
| E7 | stricte | en | 0 | 143 | 66 | 187 | 67 | 15 | 0 | 46 |
| E10 | litterale | fr | 0 | 162 | 181 | 135 | 65 | 4 | 0 | 89 |
| E10 | litterale | en | 0 | 143 | 154 | 97 | 67 | 15 | 0 | 46 |
| E10 | stricte | fr | 0 | 162 | 107 | 200 | 65 | 4 | 0 | 89 |
| E10 | stricte | en | 0 | 143 | 66 | 187 | 67 | 15 | 0 | 46 |

### Lecture

- **E7 contre E10 : aucune omission ne change de cause, ni de statut.** Les 1 494 paires ont le même statut, la même requête compilée, le même graphe de lecture, les mêmes atomes manquants (`ra2/comparaison_E7_E10.json` : {"cause inchangée": 488}).
  Observation, sans diagnostic de code : E10 contient les PR postérieures à E7 (titre, genres, récit rapporté, garde-fous…) ; les descriptions du banc n'ont ni titre ni genre déclaré, ce qui est l'explication attendue (protocole § 2, « contrôle »), non démontrée ici.
- **E7 contre le bilan 0.4 (c5, commit 6f09031) : les 14 nombres de la première cause (lecture littérale) sont identiques**, en français et en anglais (vérifié par le script).
  Le décompte total (488 omissions), les 11 + 19 paires conditionnelles (0.4 : 11 + 16, plus 3 paires `etablie` de dc-017 devenues conditionnelles, voir ci-dessous) et la répartition des définitions (89 `compilee`, 126 `partielle`, 1 `non_prise_en_charge`) sont ceux de 0.4.
  **Une comparaison paire par paire avec 0.4 n'est pas possible** : la sortie par paire de la mesure c5 de 0.4 (`resultats_c5_iconclass.json`, `complement_c5_iconclass.json`) n'est pas conservée
  (la branche de données ne garde que `complement_c1/c3/c4`, les tableaux et l'évolution 3eccd53 → 6f09031 des paires dont le statut change). L'identité des totaux ne prouve pas celle des paires.
  Pour ce qui est mesurable : « quelles omissions ont changé de cause » n'a pas de réponse paire par paire pour 0.4 → E7 ; pour E7 → E10 la réponse est : aucune.
- **Seul écart visible avec 0.4 (hors omissions)** : en 0.4, 4 paires de dc-017 (anglais) étaient `etablie` sans hypothèse ; en E7 et E10 elles sont `etablie_sous_hypotheses`, avec une hypothèse de **désignation**
  (`designation_supposee(…'COLOSSEUM'…)` : noms propres, tranche 2, intégrée après 0.4). Trois sont de référence `etablie` (base, #1, #5 : elles passent du côté « conditionnelles », ce qui donne 19 au lieu de 16),
  une de référence `ecartee` (#2). Elles ne sont pas des omissions. Le bilan 0.4 ne nomme que #2 : les trois autres sont **inférées** (les quatre paires de dc-017 qui sont `etablie_sous_hypotheses` avec désignation en E7, et l'arithmétique 257 − 3 − 238 = 16 du bilan) ; la cause est lue dans les hypothèses de E7.
- **Attribution littérale et stricte** : l'écart entre les deux lectures est la sensibilité de l'attribution (non chiffrée au bilan 0.4). En première cause, fr : lexicalisation 19 → 10, connaissances 11 → 25, mixte 42 → 37 ;
  en : lexicalisation 34 → 8, connaissances 10 → 27, mixte 32 → 41. La compilation (162 / 143) et le lecteur ne bougent pas : la lecture ne touche que les atomes lexicaux. En ensemble des causes, la lexicalisation vaut 181 / 154 (littérale)
  ou 107 / 66 (stricte) ; les connaissances 135 / 97 ou 200 / 187.
- **Règle 0 sur le banc** : aucune paire n'est « hors portée » (toute définition a une requête). Les 4 paires de mn-016 (`non_prise_en_charge`, construction négative, requête présente) restent en « compilation ».

## 3. Divergences et réserves

- **Outil de la requête fermée hors dépôt** (voir § 1) : à valider ou à refuser par l'orchestration. Pour R-A2 c'est l'outil de 0.4.
- **Règle 0, opérationnalisation** : « hors portée » = statut `non_prise_en_charge` **et** requête suffisante `aucune` (raisons de `pas_pris_en_charge/3`). « Structure déclarée hors langage » (construction négative, modale) avec requête présente est comptée « compilation » ;
  si l'orchestration veut l'autre lecture, 1 fiche (156) et 4 paires du banc (mn-016) passent en « hors portée ». Les trois exemples du protocole ne désignent pas ce cas.
- **Statuts hors de la table du § 10.3** (`ecartee`, `contradictoire`, `non_certifiee`, `incomplet` de la requête fermée) : « non attribuée », jamais une cause inventée ; il n'y en a aucun en R-A1 ni dans les omissions du banc (toutes `inconnue`).
- **Hypothèse du texte** (R-A1) : 88 omissions peuvent comprendre des textes qui ne justifient pas leur notation ; R-A1 ne le sait pas.
- **Stanza** : non installé dans cet environnement ; installé pour la campagne dans un venv (`/home/user/scratch/rappel-ra/venv_stanza`, stanza 1.10.1, torch 2.5.1 : torch 2.16 ne lit pas les modèles) avec les modèles anglais UD par défaut de `stanza.download`
  sous `/home/user/donnees/stanza`. Un contrôle d'équivalence avec la mesure 0.4 existe : les 14 nombres de la première cause sont identiques ; l'empreinte des modèles de 0.4 n'étant pas conservée, l'identité des modèles n'est pas démontrée (sha256 des modèles employés dans `MANIFESTE_ETATS.json`).
- **Tests** : `scripts/tests/test_causes_lire_index.py` (5 cas construits d'après les règles écrites) lancé et passé ; écrit par l'auteur des scripts, il ne satisfait pas l'exigence d'auteurs distincts du § 12.1.
- Non fait : comparaison paire par paire avec 0.4 (sortie perdue) ; R-A1 sur E10 ; relecture des omissions de cause 4 par un agent qui n'a pas implémenté l'étape (§ 10.3) ; contrefactuels (délai long, K d'essai) ; contre-épreuve `k_tout_certain`.
