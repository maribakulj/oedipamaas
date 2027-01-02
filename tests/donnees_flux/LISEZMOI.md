# Références de la commande en flux (tests/test_chaine_ci_flux.py, propriété (b))

Sorties de la **version de référence** (commit `c5f8ca7`, avant le passage de la commande au flux, **fusionné avec `c6745e4`**, main,
sans le flux, **puis augmenté du seul changement de F-5 (a), puis du seul changement du lot 1 (L11s), puis du seul changement du lot 2 (C15 à C19), puis du seul changement du lot 3 (C20 et C21), puis du seul changement du lot 1 de la campagne B (D2), puis du seul changement de la lecture indépendante du lot (UDPipe `--immediate`), puis du seul changement de l'étape 0 de la V1 (la règle d'usage 2 exige une définition compilée), puis du seul changement de FCR, puis du seul changement de FCR v0.8, puis du portage déclaré des dépendances de la PR 132 (options du lecteur, R-J) et du seul changement de cette PR (R-P v3.4, désignation relationnelle), puis la clôture des extraits de la CI pour WOLF et WordNet, puis sa clôture hyperonymique, puis le seul changement de R-P § 7.5, puis le seul changement des mots de genre et du degré (DEG), puis le seul changement de la règle DIS** : voir « Provenance ») de la commande publique
(`oedipamaas/socle/commande.pl`, réglages par défaut) sur les extraits redistribuables de la CI :

| fichier | entrée | contenu |
|---|---|---|
| `sortie_reference_descriptions_ci.jsonl.gz` | `tests/donnees_ci/textes/descriptions.jsonl` (10 documents, fr et en) | la sortie JSONL |
| `sortie_reference_avec_fautes.jsonl.gz` | `tests/donnees_flux/entree_avec_fautes.jsonl` (6 documents dont 3 erreurs d'entrée et une ligne vide) | la sortie JSONL |
| `sortie_reference_texte.jsonl.gz` | `--texte "A hermit prays beside a sleeping lion." --langue en` | la ligne de la sortie standard |
| `manifeste_reference_*.json`, `recapitulatif_reference_*.json` | les mêmes lots | le manifeste du lot et le récapitulatif de la sortie standard |

**Production** : `produire_attendu.py` (voir son en-tête), lancé dans l'extraction décrite ci-dessous avec la base de la CI construite
par `outils/ci/construire_base_ci.sh` dans cette extraction. Ce sont des références : elles ne se régénèrent jamais d'après la sortie du
moteur à tester (le code avec le flux).

**Provenance** (références refaites après la fusion de main, dont la sortie diffère de celle de `c5f8ca7` : protocole 1.2, `usage`, `appui_lexical`,
`compilation.raisons`, hypothèses de la tranche 2, `versions.base`). La base de référence est un arbre détaché au commit `c5f8ca7`, sur
lequel on a fait `git merge --no-commit c6745e4`, avec ces résolutions :

| fichier | provenance |
|---|---|
| `oedipamaas/socle/oedipamaas.pl` | version de `c6745e4` (main, sans flux) + les seuls changements de la préférence entre l'ancêtre commun `3cddcfc` et `c5f8ca7` (fusion sans conflit ; même résultat en appliquant `git diff 3cddcfc c5f8ca7` sur `c6745e4`) |
| `oedipamaas/socle/satisfaction.pl`, `oedipamaas/socle/protocole.pl`, `docs/NOYAU_0_4.md` (les trois fichiers en conflit) | copie exacte des fichiers de la fusion de main dans la branche de préférence (résolue à la main) |
| `outils/preference/rangs_construction.pl` | `c5f8ca7` (sans le rognage des blancs de bord du commit `0908a1d` ; sans effet ici : la base de la CI ne construit pas l'index des rangs, `construire_base_ci.sh` n'appelle pas `--rangs`, et la commande, politique `historique` par défaut, ne le lit pas) |
| tous les autres fichiers | fusion automatique de git |

Cette base ne diffère de la fusion de la branche de préférence que par le passage au flux (`0908a1d` : `oedipamaas.pl`, `rangs_construction.pl`, le workflow,
les tests et les données du flux), et, dans `docs/POLITIQUE_PREFERENCE.md` (un document, jamais exécuté), par les deux phrases que la fusion a mises à jour pour le protocole 1.2.

**Provenance, seconde étape : F-5 (a)** (la compilation séparée de la condition nécessaire, PR #54 : `docs/NECESSAIRE_SEPAREE.md`). La sortie de
la commande change légitimement avec ce lot (la nécessaire de certains codes, des notes `limite_necessaire(_)` en fin des raisons de compilation, et
l'empreinte de l'index dans `versions.base`) ; la version de référence a donc été refaite, une seconde fois, avec la MÊME procédure : l'arbre ci-dessus
(`c5f8ca7` ⊕ `c6745e4`, résolutions du tableau précédent), **augmenté du seul diff de F-5 (a)**, qui est `git diff origin/main...origin/claude/a-f5a-necessaire`
restreint à cinq fichiers (aucun autre fichier de la branche : ni docs, ni tests, ni `outils/requetes/mesurer_necessaire.pl`), appliqué en trois voies
(`git apply --3way`), avec ces résolutions. Le diff est établi contre main, qui contient en plus F-27, F-28 Q1 et C14, absents de cette version de
référence : trois fichiers ont un contexte différent, et la résolution n'y garde que les lignes du lot (aucune ligne de renforcement, de registre
des défauts ni de `--sans-registre`) :

| fichier | provenance |
|---|---|
| `oedipamaas/socle/necessaire_separee.pl` (nouveau) | diff du lot, sans conflit ; identique, octet pour octet, à celui de la branche |
| `oedipamaas/socle/analyse_corrigee.pl` | diff du lot, sans conflit (`note(limite_necessaire(_))`) |
| `oedipamaas/socle/empreinte_code.pl` | diff du lot ; conflit de contexte résolu : le contrôle de péremption de l'index (`parametre_perime/3`, `paliers_de_l_environnement/1`, la raison `parametre(_)`) sans la raison `registre_ajoute` de C14 (absente de cette version) |
| `oedipamaas/socle/requetes_iconclass.pl` | diff du lot ; conflit de contexte résolu : `compiler/3` appelle `compiler_brute/3` (le corps de l'ancienne `compiler/3`, renommé) puis `necessaire_separee:affiner_compilation/2`, sans le contrôle `renforcement:controler_raisons/1` de F-28 (absent de cette version) ; le paragraphe d'en-tête de F-5 (a) sans celui de F-28 |
| `outils/requetes/compiler_tout.pl` | diff du lot ; conflit de contexte résolu : le palier est écrit dans les paramètres de l'empreinte de l'index s'il n'est pas `[p1]`, sans le paramètre `sans_registre` de C14 (absent de cette version) |
| tous les autres fichiers, dont `oedipamaas/socle/oedipamaas.pl` et `outils/preference/rangs_construction.pl` (le code du flux) | inchangés : ceux de la version de référence sans flux |

La procédure est contrôlée de deux façons : l'arbre AVANT le lot, avec la même base de la CI, reproduit les anciennes références octet pour octet (preuve
que l'environnement et l'arbre n'ont pas changé) ; et l'écart entre l'ancienne et la nouvelle référence est tout entier dans les classes que F-5 (a)
autorise (valeur de `satisfaction.necessaire`, notes `limite_necessaire(_)` dans `compilation.raisons` et leur recopie dans la raison de non-établissement
`compilation_partielle`, empreinte de l'index dans `versions.base`) : aucun statut, aucune preuve, aucune hypothèse, aucun code ajouté, retiré ou déplacé ne
change. Les références ne s'écrivent que si ce contrôle passe (un écart hors de ces classes arrête la procédure).

**Arbre de référence F-5 (a), pour le refaire.**
- Arbre avant le lot : `0b6067c641d56264296ff91c3f14cd3c70693030`. C'est l'objet arbre git de la fusion `c5f8ca7` ⊕ `c6745e4`, avec les trois
  fichiers de `ede42b4`. Il ne contient **pas** le harnais (`tests/test_chaine_ci_flux.py`, `tests/donnees_flux/produire_attendu.py`,
  `tests/donnees_flux/entree_avec_fautes.jsonl`) : aucun fichier ne manque au tableau ci-dessus, et ajouter ces trois fichiers de `ede42b4`
  donne un autre objet, `4ae981143bbd4d305e8c9d241dcb7baf701ca1a9`. Le harnais se pose sur l'extraction de l'arbre, après les remplacements
  et les diffs : les arbres résultants des étapes plus bas sont eux aussi sans lui. L'objet `0b6067c6…` est archivé hors du dépôt
  (bundle git `arbre_0b6067c6.bundle`, pièces du projet, `campagne_b_rp/ref_flux_2712/`).
- Arbre après le lot : le même arbre, avec cinq fichiers remplacés :

| fichier | source | sha256 |
|---|---|---|
| `oedipamaas/socle/necessaire_separee.pl` | `370529a` | `6a68ff4a0981ac5ce6dbcdebdd5673565ae4d45cd4e3bf7920889fb29b58b797` |
| `oedipamaas/socle/analyse_corrigee.pl` | `370529a` | `0ee38e4500c8f593806a57c8ab7fa0337a54ce66fa60d9f1ee3ed60039fbaecf` |
| `oedipamaas/socle/empreinte_code.pl` | `provenance_f5a/empreinte_code.pl.resolu` | `fe0457878527b56ea7bfb9707039256809ecb2bfa938a003ff4f8e50e072f6ed` |
| `oedipamaas/socle/requetes_iconclass.pl` | `provenance_f5a/requetes_iconclass.pl.resolu` | `974b4394361e6047d0abe7ac98353a445ec0938a70617a420661d01f223da1bc` |
| `outils/requetes/compiler_tout.pl` | `provenance_f5a/compiler_tout.pl.resolu` | `4ad91782b76104039c48f4ee1dad389474aa738bdbffbadaaa0250f9920d1b4f` |

Les trois fichiers résolus à la main sont gardés dans `provenance_f5a/`. Une revue indépendante a refait toute la procédure à partir
d'extractions `git archive`. Elle a obtenu les sept anciens et les sept nouveaux fichiers octet pour octet. Elle a aussi contrôlé que chaque résolution ne
garde que les lignes du lot, et que les sept codes dont la nécessaire est vidée relèvent bien des règles de F-5 (a). Une étape suivante (un
lot de la compilation) partira de cet arbre « après ».

**Provenance, troisième étape : lot 1 (L11s)** (la levée de la garde `evenement_sans_participant(V)` pour les libellés d'un seul verbe, branche
`claude/a-lot1-l11s`). La sortie de la commande change légitimement avec ce lot (quelques lignes de l'index passent de `partielle` à `compilee` et portent la note
`recuperee(l11_verbe_seul)` ; l'empreinte de l'index dans `versions.base`) ; la version de référence a été refaite, une troisième fois, avec la MÊME procédure
(un outil de réfection, hors du dépôt, qui enchaîne : classes gelées et relues AVANT toute production, arbre décrit, base, production, contrôle de l'arbre de départ, comparaison aux classes, installation) : l'arbre « après » de F-5 (a), **augmenté du seul diff du lot 1**, qui est
`git diff 9c5aa552a97e33faf63dacbd8dc436e1bca9ac91 890a7a1c9ff758fe1684c00467dc5e921526a120` (main, tête poussée de la branche) restreint à quatre fichiers moteur (ni docs, ni
tests), appliqué en trois voies. Le diff est établi contre main, qui contient en plus F-28, C14 et F-27, absents de cette version de référence : trois fichiers ont un contexte
différent, et la résolution n'y garde que les lignes du lot qui s'appliquent. Chaque écart entre la résolution et le diff du lot est LISTÉ ligne par ligne par la procédure
(contrôle hunk par hunk) et déclaré dans la configuration du lot avec sa raison :

| fichier | provenance et déclarations |
|---|---|
| `oedipamaas/socle/analyse_corrigee.pl` | diff du lot, sans conflit ; identique, octet pour octet, à celui de la branche |
| `oedipamaas/socle/fidelite.pl` | diff du lot ; conflit de contexte résolu. Liste d'exports : celle de l'arbre de départ plus les seuls exports du lot (`corriger_voisinage/3`, `verbe_seul/3`, `candidats_l11s/2`, `lever_verbes_seuls/3`, `sans_recuperation/2`) ; NON REPRIS : les exports de C14 (`corriger_defauts/2`, `registre_des_defauts_charge/0`, `params_de_l_empreinte/2`, absents de cette version) et les deux hunks de `appliquer_defauts/4` (`sans_recuperation` après les ajouts de C14 : la clause n'existe pas ici) |
| `oedipamaas/socle/requetes_iconclass.pl` | diff du lot ; conflit de contexte résolu. (1) `compiler_avec_voisins/3` : `corriger_voisinage(Cs0, Univers, Cs)` au lieu de `…, Cs1)` (`Cs1` ne sert qu'à l'étape C14 qui suit, absente ici) ; (2) **F-28** : dans `compiler_sans_garde_l11s/3`, les deux lignes `Compilation = compilation(_, …, Raisons, _)` et `renforcement:controler_raisons(Raisons)` ne sont PAS reprises (le module `renforcement` de F-28 n'existe pas dans cette version ; la clause finit sur `necessaire_separee:affiner_compilation(C0, Compilation).`, comme `compiler/3` dans F-5 (a) ; ce contrôle ne lève une erreur que sur une note `renforcee(R)` hors registre, qu'aucun code de cette version ne produit) ; (3) **dépendance C14 connue** : `fraicheur_de_l_index_charge/0` (clause du lot, reprise telle quelle) appelle `fidelite:params_de_l_empreinte/2`, défini par C14 et absent ici, sous `catch(…, _, fail)` : la journalisation d'un index partiel est donc muette dans cette version ; portée : `compiler_avec_voisins/3` seulement, ni la commande ni `compiler_tout.pl` ; sans effet sur l'index ni sur les références |
| `outils/requetes/compiler_tout.pl` | diff du lot ; conflit de contexte résolu : `corriger_voisinage(Cs0, Univers, Cs)` sans l'étape `Sans`/`Cs1` de C14 |
| tous les autres fichiers, dont `oedipamaas/socle/oedipamaas.pl` et `outils/preference/rangs_construction.pl` (le code du flux) | inchangés |

Contrôles de la procédure (tous passés) : (1) **périmètre** : seuls les quatre fichiers du lot changent ; chaque ligne de résolution hors du lot et chaque ligne du lot non reprise
est déclarée exactement ; (2) **prédicats indéfinis** : l'arbre « après » n'a qu'un prédicat indéfini de plus que l'arbre de départ (36 -> 37), `fidelite:params_de_l_empreinte/2` (ci-dessus, déclaré) ;
(3) **construction de la base** de la CI dans une copie de l'arbre « après » ; (4) l'arbre AVANT le lot, avec la même base, reproduit les références de F-5 (a) octet pour octet ;
(5) les classes ont été gelées et relues avant toute production ; l'écart est tout entier dans les classes du lot. **Une revue indépendante** a refait les résolutions et construit l'arbre
résolu et la base : l'index obtenu est identique, octet pour octet, à celui de la branche (sha256 `81e81d87…717833d`).

Écarts autorisés (classes `classes_lot1`, d'après la décision de classes du 17/12 avec son amendement S6) : l'index passe de `dd6c067b…` à `81e81d87…`, avec **4 lignes** de l'index
modifiées, toutes en français et de type `scene` : `41C11` (ligne 644), `41C12` (648), `42A56` (702), `46B411` (966). Chacune : statut `partielle` -> `compilee` et raison
`[evenement_sans_participant(v_1_1)]` -> `[recuperee(l11_verbe_seul)]` ; type, Q_s, Q_n et famille identiques. Dans les sorties, **5 codes** changent, dans trois documents de
`descriptions_ci` : `41C12` (lignes 6, 8 et 9 du JSONL, en français) et `46B411` (lignes 6 et 9). Pour chacun : `compilation.statut` (`partielle` -> `compilee`), `compilation.raisons` (la
garde remplacée par la note), et le retrait de la raison de non-établissement `compilation_partielle` (5 feuilles chacun). Les autres classes autorisées par la décision (statut du code,
`complet`, exploitabilité, classe d'usage, comptes du manifeste) n'ont aucun écart : le statut des codes reste `conditionnel`, aucune preuve, aucune hypothèse, aucune nécessaire,
aucun code ajouté, retiré ou déplacé ne change ; les manifestes ne changent que par l'empreinte de l'index dans `versions.base` (19 feuilles : 17 lignes de sortie et 2 manifestes) ; les récapitulatifs sont identiques.
Les lignes d'index `41C11` et `42A56` n'ont aucun code dans ces extraits.

**Arbre de référence du lot 1, pour le refaire** : la description est `arbre_apres_lot1.json` (rejouable : objet arbre git, fichiers remplacés avec leur sha256, résolutions dans
`provenance_f5a/` et `provenance_lot1/`).
- Arbre avant le lot : celui de F-5 (a) « après », `d5f26f2e2a9f4f180e3c07bdb9033193612516f6` (objet `0b6067c641d56264296ff91c3f14cd3c70693030` plus les cinq fichiers de F-5 (a)).
- Arbre après le lot : `3cb6564851eb1d4ef5a670880fb9e06d9bc110ba`, avec six fichiers remplacés :

| fichier | source | sha256 |
|---|---|---|
| `oedipamaas/socle/necessaire_separee.pl` | `370529a` (F-5 (a)) | `6a68ff4a0981ac5ce6dbcdebdd5673565ae4d45cd4e3bf7920889fb29b58b797` |
| `oedipamaas/socle/empreinte_code.pl` | `provenance_f5a/empreinte_code.pl.resolu` (F-5 (a)) | `fe0457878527b56ea7bfb9707039256809ecb2bfa938a003ff4f8e50e072f6ed` |
| `oedipamaas/socle/analyse_corrigee.pl` | `890a7a1` (la branche du lot 1) | `a5923e99273bb1c0ad8e6b278e9fbf1a78771542fef56ccfc5d509b21686b69c` |
| `oedipamaas/socle/fidelite.pl` | `provenance_lot1/fidelite.pl.resolu` | `4f6aa526373d7f7915e24720bd7fafb3ae6d4cc57d3e5917decfeb67545209ea` |
| `oedipamaas/socle/requetes_iconclass.pl` | `provenance_lot1/requetes_iconclass.pl.resolu` | `8f0823b321ec307bd27326950b878257d04199a172c7f682a5763ead5a0220d7` |
| `outils/requetes/compiler_tout.pl` | `provenance_lot1/compiler_tout.pl.resolu` | `d9a99521aa1cbf92c8f4ca25364da2fcf758b62098f655792e0b9eec03ade041` |

Le lot suivant partira de cet arbre « après » (`arbre_apres_lot1.json`).

**Provenance, quatrième étape : lot 2 (C15 à C19)** (cinq détecteurs de pertes de sens démontrées : négation de modificateur, génitif lu comme identité, absolue lue comme apposition,
repère temporel perdu, adversaire mal rattaché ; branche `claude/a-lot2-detecteurs`, tête `b99570359ae816d01931ea1147ebd697ac19929d`, qui contient main `217482c`, le lot 1 compris, et le contrôle R3 final).
La sortie de la commande change légitimement avec ce lot (des raisons du lot 2 s'ajoutent À LA FIN des raisons de l'index, une ligne `compilee` qui en reçoit devient `partielle`, la note
`recuperee(l11_verbe_seul)` disparaît d'une ligne qui passe de `compilee` à `partielle` ; l'empreinte de l'index dans `versions.base`). La version de référence a été refaite, une quatrième fois, avec la MÊME procédure
(classes gelées et relues AVANT toute production, arbre décrit, base, production, contrôle de l'arbre de départ, comparaison aux classes, installation) : l'arbre « après » du lot 1, **augmenté du seul diff du lot 2**, qui est
`git diff 217482c14c1c63c2abe262a108cdb0d00b3c8d92 b99570359ae816d01931ea1147ebd697ac19929d` (main après le lot 1, tête poussée de la branche) restreint à trois fichiers moteur (ni docs, ni
tests, ni `renforcement.pl`), appliqué en trois voies. Le diff est établi contre main, qui contient en plus F-28 et C14, absents de cette version de référence : les trois fichiers ont un contexte
différent, et la résolution n'y garde que les lignes du lot qui s'appliquent. Chaque écart entre la résolution et le diff du lot est LISTÉ ligne par ligne par la procédure
(contrôle hunk par hunk) et déclaré dans la configuration du lot avec sa raison :

| fichier | provenance et déclarations |
|---|---|
| `oedipamaas/socle/fidelite.pl` | diff du lot ; conflits de contexte résolus (le texte du lot 2 vient après la section C14, absente ici : seules les lignes du lot sont gardées : en-tête, section « LOT 2 », exports, détecteurs C15 à C19 et `corriger_lot2/2`) ; aucun écart entre la résolution et le diff du lot |
| `oedipamaas/socle/requetes_iconclass.pl` | diff du lot ; conflit de contexte résolu. (1) `compiler_avec_voisins/3` : `corriger_voisinage(Cs0, Univers, Cs14)` (le nom `Cs14` est celui que le lot donne à la sortie de l'étape C14, absente ici : la ligne du lot `corriger_lot2(Cs14, Cs)` est reprise telle quelle) ; (2) **F-28** : la ligne `renforcement:controler_compilations(Cs)` n'est PAS reprise (le module `renforcement` de F-28 n'existe pas dans cette version ; même précédent que le lot 1 : option A de la revue B1 ; ce contrôle ne lève une erreur que sur une note `renforcee(R)` hors registre, le registre est vide) ; la ligne `(Sans/registre_absent_declare -> Cs14 = Cs1 ; corriger_defauts(...))` de C14 n'est pas reprise non plus ; le commentaire de tête du lot (5 lignes, qui cite ce contrôle) est repris tel quel |
| `outils/requetes/compiler_tout.pl` | diff du lot ; conflits de contexte résolus : mêmes écarts (`Cs14`, `renforcement:controler_compilations/1` non repris, C14 non repris) ; la ligne `format(user_error, "~w~n", [Cl])` finit par une virgule pour accueillir les lignes du lot (comptes des raisons du lot 2, atomes sans position P-9), dont la dernière finit par un point ; le relevé `releve_des_defauts/4` de C14 n'est pas repris ; les comptes R7 et C14 de main ne sont pas dans le lot |
| tous les autres fichiers, dont `oedipamaas/socle/oedipamaas.pl` et `outils/preference/rangs_construction.pl` (le code du flux) | inchangés |

Contrôles de la procédure (tous passés) : (1) **périmètre** : seuls les trois fichiers du lot changent ; chaque ligne de résolution hors du lot et chaque ligne du lot non reprise
est déclarée exactement ; (2) **prédicats indéfinis** : l'arbre « après » n'a aucun prédicat indéfini de plus que l'arbre de départ (37 -> 37) ; (3) **construction de la base** de la CI dans une copie de l'arbre « après » ;
(4) l'arbre AVANT le lot, avec la même base, reproduit les références du lot 1 octet pour octet ; (5) les classes ont été gelées et relues avant toute production ; l'écart est tout entier dans les classes du lot.

Écarts autorisés (classes `classes_lot2`, d'après la décision de classes du 17/12 avec son amendement) : l'index passe de `81e81d87…717833d` à `6b79896b…`, avec **7 lignes** de l'index modifiées, toutes par la seule raison
`repere_temporel_perdu(Mot)` ajoutée à la fin : `31G3` en et fr (lignes 517 et 518, `partielle` -> `partielle`), `45B8` en et fr (875 et 876, `compilee` -> `partielle`), `47F` en et fr (1069 et 1070, `compilee` -> `partielle` ; en fr deux raisons,
`après` puis `avant`), `71S` fr (1328, `partielle` -> `partielle`). Quatre lignes passent de `compilee` à `partielle`, aucune ne portait la note `recuperee(l11_verbe_seul)` ; type, Q_s, Q_n et famille sont identiques. Les quatre autres détecteurs ne retiennent aucune ligne de ces extraits.
Dans les sorties, **un code** change : `47F`, document 2 de `descriptions_ci` (ligne 2 du JSONL, en anglais) : `compilation.statut` `compilee` -> `partielle`, `compilation.raisons` `[]` -> `[repere_temporel_perdu(after)]`, et la raison de non-établissement
`compilation_partielle` ajoutée (3 feuilles). Le statut du code reste `conditionnel` (classe d'usage `exploratoire` inchangée) ; aucune preuve, hypothèse, nécessaire, qualification, aucun code ajouté, retiré ou déplacé ne change ; les manifestes ne changent que par
l'empreinte de l'index dans `versions.base` (19 feuilles : 17 lignes de sortie et 2 manifestes) ; les récapitulatifs sont identiques. Aucune raison `detecteur_en_erreur` ni `detecteur_en_echec`.

**Arbre de référence du lot 2, pour le refaire** : la description est `arbre_apres_lot2.json` (rejouable : objet arbre git, fichiers remplacés avec leur sha256, résolutions dans
`provenance_f5a/`, `provenance_lot1/` et `provenance_lot2/`). Le dossier `provenance_lot2/` contient les trois fichiers résolus de ce lot.
- Arbre avant le lot : celui du lot 1 « après », `3cb6564851eb1d4ef5a670880fb9e06d9bc110ba`.
- Arbre après le lot : `4c0c33b57cc284468256ab2cb1b39d8b91b71697`, avec six fichiers remplacés :

| fichier | source | sha256 |
|---|---|---|
| `oedipamaas/socle/necessaire_separee.pl` | `370529a` (F-5 (a)) | `6a68ff4a0981ac5ce6dbcdebdd5673565ae4d45cd4e3bf7920889fb29b58b797` |
| `oedipamaas/socle/empreinte_code.pl` | `provenance_f5a/empreinte_code.pl.resolu` (F-5 (a)) | `fe0457878527b56ea7bfb9707039256809ecb2bfa938a003ff4f8e50e072f6ed` |
| `oedipamaas/socle/analyse_corrigee.pl` | `890a7a1` (la branche du lot 1) | `a5923e99273bb1c0ad8e6b278e9fbf1a78771542fef56ccfc5d509b21686b69c` |
| `oedipamaas/socle/fidelite.pl` | `provenance_lot2/fidelite.pl.resolu` | `d083d95855d48f3024762c855d112ab58c15f3c50191f939180e4aa0eccbc972` |
| `oedipamaas/socle/requetes_iconclass.pl` | `provenance_lot2/requetes_iconclass.pl.resolu` | `bd776043ea35b8a55d2263e3cf5f75398d34792d2c14d20d9c36627c75c3c6c2` |
| `outils/requetes/compiler_tout.pl` | `provenance_lot2/compiler_tout.pl.resolu` | `c5fec48e176eea7500f427cea8aaa4cd07a2f990f86cbe296e6cf8b30c02cfef` |

Le lot suivant partira de cet arbre « après » (`arbre_apres_lot2.json`).

**Provenance, cinquième étape : lot 3 (C20, C21)** (deux détecteurs de la perte du rôle d'une préposition de lieu ou d'instrument : C20, la préposition de lieu lue comme un rôle générique ; C21, la préposition d'instrument ; branche `claude/a-lot3-detecteurs`, tête `3fc66e908b7d77ab64d063a2070da3951335e956`, qui contient main `95a908b`, le lot 2 compris, et le contrôle R3 final).
La sortie de la commande change légitimement avec ce lot (une raison `relation_generalisee(Prep, Rôle)` s'ajoute À LA FIN des raisons d'une ligne de l'index, par détecteur, C20 avant C21 ; l'empreinte de l'index dans `versions.base`). La version de référence a été refaite, une cinquième fois, avec la MÊME procédure
(classes gelées et relues AVANT toute production, arbre décrit, base, production, contrôle de l'arbre de départ, comparaison aux classes, oracle indépendant, installation) : l'arbre « après » du lot 2, **augmenté du seul diff du lot 3**, qui est
`git diff 95a908bd229935456b7127c4fc446e84c81f65a5 3fc66e908b7d77ab64d063a2070da3951335e956` (main, tête poussée de la branche) restreint à trois fichiers moteur (ni docs, ni
tests, ni `renforcement.pl`), appliqué en trois voies. Le diff est établi contre main, qui contient en plus F-28 et C14, absents de cette version de référence : deux fichiers ont un contexte
différent, et la résolution n'y garde que les lignes du lot qui s'appliquent. Chaque écart entre la résolution et le diff du lot est LISTÉ ligne par ligne par la procédure
(contrôle hunk par hunk) et déclaré dans la configuration du lot avec sa raison :

| fichier | provenance et déclarations |
|---|---|
| `oedipamaas/socle/fidelite.pl` | diff du lot, fusion automatique sans conflit ni déclaration (`provenance_lot3/fidelite.pl.resolu` est le résultat de cette fusion) ; contient le fait `interrupteur_detecteur(c21, actif).`, contrôlé dans l'arbre « après » |
| `oedipamaas/socle/requetes_iconclass.pl` | diff du lot ; conflit de contexte résolu : le texte du lot (`Cs2`, `corriger_lot3(Cs2, Cs)`, après `corriger_lot2(Cs14, Cs2)`) est repris ; la seule ligne non reprise est `renforcement:controler_compilations(Cs)` (F-28, absent ici : même précédent que les lots 1 et 2) |
| `outils/requetes/compiler_tout.pl` | diff du lot ; conflits de contexte résolus : `comptes_du_lot3/2` et son appel sont repris ; le relevé des défauts de C14 (`releve_des_defauts/4`) n'est pas repris (de main, non du lot) ; la ligne `format(user_error, …, [SansPosition])` finit par une virgule pour accueillir l'appel. **Décision de l'orchestrateur** : l'arbre de référence n'appelle aucun prédicat absent du départ, même dans une branche que la CI n'exécute pas. L'ajout F-28 L2 du dernier commit du lot (`dont N renforcees avant`, qui appelle `renforcement:part_compilee/2`, du module absent d'ici) n'est donc PAS repris : la transition `compilee` -> `partielle` est gardée sans ce suffixe, comme avant ce commit (une ligne de la sortie d'erreur seulement ; 10 lignes du lot non reprises et 7 lignes en plus, toutes déclarées dans la configuration) |
| tous les autres fichiers, dont `oedipamaas/socle/oedipamaas.pl` et `outils/preference/rangs_construction.pl` (le code du flux) | inchangés |

Contrôles de la procédure (tous passés) : (1) **périmètre** : seuls les trois fichiers du lot changent ; chaque ligne de résolution hors du lot et chaque ligne du lot non reprise
est déclarée exactement ; (2) **prédicats indéfinis** : l'arbre « après » n'a aucun prédicat indéfini de plus que l'arbre de départ (105 -> 105 ; le contrôle comprend, depuis ce lot, une passe statique qui lit TOUS les fichiers `.pl` de l'arbre, chargés ou non, et relève tout appel qualifié `Module:But` à toute profondeur vers un module absent de l'arbre) ; (3) **faits exigés** : `interrupteur_detecteur(c21, actif).` est le seul fait de ce genre de l'arbre « après » ; (4) **construction de la base** de la CI dans une copie de l'arbre « après » ;
(5) l'arbre AVANT le lot, avec la même base, reproduit les références du lot 2 octet pour octet ; (6) les classes ont été gelées et relues avant toute production ; l'écart est tout entier dans les classes du lot ; (7) **oracle indépendant** (C15, C16, C18 recalculés ; C20 et C21 : conditions nécessaires de chaque raison émise) : 0 écart, 0 signalement.

Écarts autorisés (classes `classes_lot3`, d'après la décision de classes du 17/12 avec son amendement) : l'index passe de `6b79896b…` à `04289bde…`, avec **15 lignes** de l'index modifiées, toutes `partielle` avant et après, par la seule raison
`relation_generalisee(Prep, Rôle)` ajoutée à la fin (16 raisons : 12 de rôle `lieu`, 4 de rôle `instrument`) : `11D331` en (ligne 21, `with`/instrument), `11Q33` fr (114, `dans`), `25I1451` en et fr (303 et 304, `in` et `dans`), `25I14511` en (305, `in` puis `with`),
`31A2313` en (355, `on`), `31A5111` en (445, `in`), `33A53` en (543, `in`), `33C231` en (563, `in`), `46A12532` en et fr (917 et 918, `with` et `sous`), `46C131` fr (986, `sur`), `47I2212` fr (1124, `avec`), `49L64` en (1281, `on`), `96A` en (1407, `in`).
Aucune ligne ne passe de `compilee` à `partielle` (la CI n'a aucune ligne `compilee` portant un rôle `lieu` ou `instrument`) ; type, Q_s, Q_n et famille sont identiques.
Dans les sorties, **un code** change : `47I2212`, document fr-04 de `descriptions_ci` (9e ligne du JSONL, en français) : `compilation.raisons` `[non_lie([v(e_1_10),v(e_1_7)])]` -> `[non_lie([v(e_1_10),v(e_1_7)]), relation_generalisee(avec,instrument)]`, et la recopie de cette raison dans la raison de non-établissement `compilation_partielle` (1 feuille ; le détail de la raison de non-établissement suit celui des raisons de compilation). Le statut du code reste `conditionnel` ; aucune preuve, hypothèse, nécessaire, qualification, aucun code ajouté, retiré ou déplacé ne change ; les manifestes ne changent que par
l'empreinte de l'index dans `versions.base` (19 feuilles : 17 lignes de sortie et 2 manifestes) ; les récapitulatifs sont identiques. Aucune raison `detecteur_en_erreur` ni `detecteur_en_echec`. Les lignes d'index `73C72216` en et `43C734` en (exception I4 de la décision) ne sont pas dans ces extraits.

**Arbre de référence du lot 3, pour le refaire** : la description est `arbre_apres_lot3.json` (rejouable : objet arbre git, fichiers remplacés avec leur sha256, résolutions dans
`provenance_f5a/`, `provenance_lot1/`, `provenance_lot2/` et `provenance_lot3/`). Le dossier `provenance_lot3/` contient les trois fichiers résolus de ce lot.
- Arbre avant le lot : celui du lot 2 « après », `4c0c33b57cc284468256ab2cb1b39d8b91b71697`.
- Arbre après le lot : `3adbe6d9e5a004db2c20e4c5f1d4568efec5be41`, avec six fichiers remplacés :

| fichier | source | sha256 |
|---|---|---|
| `oedipamaas/socle/necessaire_separee.pl` | `370529a` (F-5 (a)) | `6a68ff4a0981ac5ce6dbcdebdd5673565ae4d45cd4e3bf7920889fb29b58b797` |
| `oedipamaas/socle/empreinte_code.pl` | `provenance_f5a/empreinte_code.pl.resolu` (F-5 (a)) | `fe0457878527b56ea7bfb9707039256809ecb2bfa938a003ff4f8e50e072f6ed` |
| `oedipamaas/socle/analyse_corrigee.pl` | `890a7a1` (la branche du lot 1) | `a5923e99273bb1c0ad8e6b278e9fbf1a78771542fef56ccfc5d509b21686b69c` |
| `oedipamaas/socle/fidelite.pl` | `provenance_lot3/fidelite.pl.resolu` | `ee9e30879386e91003a73314543d9807d21a2ca05fe22ef665dd428dea088b13` |
| `oedipamaas/socle/requetes_iconclass.pl` | `provenance_lot3/requetes_iconclass.pl.resolu` | `1f5ffc51eed2c121c380dde0391dbdeb81637651cad07e52864477e309cc1c3a` |
| `outils/requetes/compiler_tout.pl` | `provenance_lot3/compiler_tout.pl.resolu` | `ae9525307543338b8cc542d7578165c3de825216a64ab949776304fc3d80f517` |

Le lot suivant partira de cet arbre « après » (`arbre_apres_lot3.json`).

**Provenance, sixième étape : campagne B, lot 1 (D2)** (le retrait des clés parasites des listes de noms des requêtes de type `individu` : R-C, le complément d'un nom de relation du premier segment ; R-K, les noms des autres personnes citées par les mots clés d'un groupe ; `docs/CAMPAGNE_B_LOT1.md` ; PR #78, branche `claude/project-thread-hiyi2g`, tête `2fb3cfbedfca31999412cf95093733e3e96a76cb`).
La sortie de la commande change légitimement avec ce lot (des éléments disparaissent des listes `nom(v(_), Liste)` de l'index, une ligne passe de `partielle` à `compilee` ; l'empreinte de l'index dans `versions.base`). La version de référence a été refaite, une sixième fois, avec la MÊME procédure
(classes gelées et relues AVANT toute production, arbre décrit, base, production, contrôle de l'arbre de départ, comparaison aux classes, installation ; un outil de réfection, hors du dépôt, rejoue ces étapes) : l'arbre « après » du lot 3, **augmenté du seul diff du lot D2**, qui est
`git diff 777ed064c7d8b24c7533049b130b816997f796f1 2fb3cfbedfca31999412cf95093733e3e96a76cb` (main, tête poussée de la branche) restreint à deux fichiers moteur, `oedipamaas/socle/definitions.pl` et `oedipamaas/socle/fidelite.pl` (ni docs, ni
tests, ni outils), appliqué en trois voies. Le diff est établi contre main, qui contient en plus C14, F-28, F-27 et la suite, absents de cette version de référence. Chaque écart entre la résolution et le diff du lot est LISTÉ ligne par ligne par la procédure
(contrôle hunk par hunk : `provenance_lot_d2/controle_hunks.txt`) :

| fichier | provenance et déclarations |
|---|---|
| `oedipamaas/socle/definitions.pl` | diff du lot, fusion automatique sans conflit (`provenance_lot_d2/definitions.pl.resolu` est le résultat de cette fusion) ; 139 lignes ajoutées et 10 retirées, exactement celles du lot, aucune ligne hors lot. Le `definitions.pl` de l'arbre de départ ne diffère de celui de main que par 9 lignes de commentaires d'en-tête (la définition de `classe` et de `tete/2`, F-12 (a), de main, absentes ici), sans effet sur le contexte du lot |
| `oedipamaas/socle/fidelite.pl` | diff du lot ; **un conflit de contexte, résolu en ne gardant AUCUNE ligne** : l'unique hunk du lot dans ce fichier modifie `cles_propres/3` (11 lignes : 5 ajoutées, 6 retirées), qui n'existe que dans la section « C14 : défaut de la ressource » (`cle_importee/4`, `corriger_defauts/2`), absente de cette version de référence (le fichier de départ a 1008 lignes, celui de main 1185 : les sections de C14 et des autres chantiers de main, absents ici) ; le prédicat n'existe pas ici, le hunk n'a donc rien à modifier, et l'ajouter en entier serait ajouter du code qui n'est pas du lot. `fidelite.pl` est donc celui de l'arbre de départ (`provenance_lot3/fidelite.pl.resolu`, octet pour octet). Les 11 lignes non reprises sont listées dans `provenance_lot_d2/controle_hunks.txt` ; la modification de `cles_propres/3` ne sert qu'à C14 (la provenance des clés importées), dont le registre est déclaré absent dans la base de la CI (`--sans-registre`) |
| tous les autres fichiers, dont `oedipamaas/socle/oedipamaas.pl` et `outils/preference/rangs_construction.pl` (le code du flux) | inchangés |

Contrôles de la procédure (tous passés) : (1) **périmètre** : seul `definitions.pl` change entre l'arbre de départ et l'arbre « après » ; chaque ligne de résolution hors du lot et chaque ligne du lot non reprise
est déclarée exactement (aucune ligne hors lot ; 11 lignes non reprises, toutes dans `fidelite.pl`) ; (2) **prédicats indéfinis** : l'arbre « après » n'a aucun prédicat indéfini de plus que l'arbre de départ (57 -> 57 par parcours du code chargé, listes identiques ; 235 -> 235 appels qualifiés `Module:But` vers un module absent de l'arbre par la passe statique, listes identiques : l'outil de cette étape est refait, ses comptes ne se comparent pas à ceux de l'étape précédente) ;
(3) **construction de la base** de la CI (`outils/ci/construire_base_ci.sh`) dans une copie de chacun des deux arbres ; (4) l'arbre AVANT le lot, avec la même base, reproduit les références du lot 3 octet pour octet (les sept fichiers) ; (5) les classes (`CLASSES_LOT_D2`, gelées avant toute production) : l'écart est tout entier dans les classes du lot ; (6) **recoupement** : la base construite depuis l'arbre complet de la branche (tête `2fb3cfbe`, code du flux compris) a un `requetes_index.pl` identique, octet pour octet, à celui de l'arbre « après » (même empreinte `edc28049…`).

Écarts autorisés (classes du lot D2) : l'index passe de `04289bde…` à `edc28049…`, avec **2 lignes** de l'index modifiées (lignes 49 et 50 de `requetes_index.pl`), de type `individu` : `11H(FOURTEEN HOLY HELPERS)` en et fr. Chacune : la liste de `nom(v(p), Liste)` de la requête et de la nécessaire passe de
26 noms à `['FOURTEEN HOLY HELPERS']` (retrait pur de 25 clés : les noms des membres du groupe, R-K, sans ajout ni réordonnancement), le statut passe de `partielle` à `compilee` et la raison `groupe_lu_comme_union` (C11) est retirée ; type, famille et notation identiques.
Dans les sorties, **2 codes** disparaissent, tous deux `11H(FOURTEEN HOLY HELPERS)`, statut `conditionnel`, dans `descriptions_ci` : document `en-04` (4e ligne du JSONL, en anglais), dont le nom déclencheur est `GEORGE` (clé retirée `GEORGE`), et document `fr-03` (8e ligne, en français), dont le nom déclencheur est `GEORGES` (clé retirée `GEORGES`) ;
chacun n'avait pour appui que la désignation par cette clé d'un membre du groupe (`designation_par_cle`), et ses autres codes (`11H(GEORGE)`, `11H` en `en-04`) restent. Aucun code ajouté ni déplacé, aucun statut, aucune preuve, aucune hypothèse ne change pour un code gardé (aucun code gardé n'a une ligne d'index modifiée). Les manifestes ne changent que par l'empreinte de l'index dans `versions.base` et, pour
`descriptions_ci`, par les comptes qui découlent exactement des retraits (`conditionnel` 493 -> 491 ; `codes_appui_lexical_direct_sans_appui_lexical` 7 -> 5, recalculés depuis les lignes de la sortie) ; le manifeste `avec_fautes` et les deux récapitulatifs sont identiques à l'empreinte près (les récapitulatifs, tout à fait identiques).
Le fichier `sortie_reference_texte.jsonl.gz` ne change que par l'empreinte de l'index dans `versions.base` (mêmes 15 codes). Au total, les feuilles qui changent sont : `versions.base` dans 17 lignes de sortie et 2 manifestes, les 2 codes retirés de `descriptions_ci` et 2 comptes de son manifeste.

**Arbre de référence du lot D2, pour le refaire** : la description est `arbre_apres_lot_d2.json` (rejouable : objet arbre git, fichiers remplacés avec leur sha256, résolutions dans
`provenance_f5a/`, `provenance_lot1/`, `provenance_lot2/`, `provenance_lot3/` et `provenance_lot_d2/`). Le dossier `provenance_lot_d2/` contient le fichier résolu de ce lot (`definitions.pl.resolu`), le diff du lot (`lot_d2.diff`) et le contrôle hunk par hunk (`controle_hunks.txt`). Le `fidelite.pl` est celui du lot 3.
- Arbre avant le lot : celui du lot 3 « après », `3adbe6d9e5a004db2c20e4c5f1d4568efec5be41`.
- Arbre après le lot : `0a61e781df89bb103780836c27af7d74e05a6e88`, avec sept fichiers remplacés :

| fichier | source | sha256 |
|---|---|---|
| `oedipamaas/socle/necessaire_separee.pl` | `370529a` (F-5 (a)) | `6a68ff4a0981ac5ce6dbcdebdd5673565ae4d45cd4e3bf7920889fb29b58b797` |
| `oedipamaas/socle/empreinte_code.pl` | `provenance_f5a/empreinte_code.pl.resolu` (F-5 (a)) | `fe0457878527b56ea7bfb9707039256809ecb2bfa938a003ff4f8e50e072f6ed` |
| `oedipamaas/socle/analyse_corrigee.pl` | `890a7a1` (la branche du lot 1) | `a5923e99273bb1c0ad8e6b278e9fbf1a78771542fef56ccfc5d509b21686b69c` |
| `oedipamaas/socle/fidelite.pl` | `provenance_lot3/fidelite.pl.resolu` | `ee9e30879386e91003a73314543d9807d21a2ca05fe22ef665dd428dea088b13` |
| `oedipamaas/socle/requetes_iconclass.pl` | `provenance_lot3/requetes_iconclass.pl.resolu` | `1f5ffc51eed2c121c380dde0391dbdeb81637651cad07e52864477e309cc1c3a` |
| `outils/requetes/compiler_tout.pl` | `provenance_lot3/compiler_tout.pl.resolu` | `ae9525307543338b8cc542d7578165c3de825216a64ab949776304fc3d80f517` |
| `oedipamaas/socle/definitions.pl` | `provenance_lot_d2/definitions.pl.resolu` | `2f3daf04af167c02f30029c89e187565c75d89c2191a00af3a7bb1bb5ea9b35f` |

Le lot suivant partira de cet arbre « après » (`arbre_apres_lot_d2.json`).

**Provenance, septième étape : la lecture d'un texte ne dépend plus de son lot** (UDPipe `--immediate` ; `docs/REPRODUCTIBILITE_LECTURE.md` ; PR #84,
branche `claude/project-thread-9gjbpo`, commit `bd0b80f86be74bf576ec536d9b52a5e7a572e547`). La sortie change légitimement : `udpipe.pl` est dans l'empreinte des
trois maillons de la base (`versions.base`), et la base de la CI lit ses libellés avec UDPipe par lots de 2 000 : les libellés qui y étaient lus autrement que
seuls le sont maintenant comme seuls. Même procédure : classes gelées AVANT toute production (`provenance_lot_lecture/CLASSES_LOT_LECTURE.md`, sha256
`032fd00d…`) ; l'arbre « après » du lot D2, **augmenté du seul diff du lot** (`provenance_lot_lecture/lot_lecture.diff` : `git diff 34131652 bd0b80f8 --
oedipamaas/socle/udpipe.pl`, appliqué sans conflit : le `udpipe.pl` de l'arbre de départ est identique à celui de main) ; base de la CI construite dans chacun
des deux arbres ; production par `produire_attendu.py` (celui de `ede42b4`).

Contrôles : (1) l'arbre AVANT le lot (`0a61e781…`), avec sa base, reproduit les sept références du lot D2 **octet pour octet** ; (2) écarts dans les classes :
37 lignes de `libelles_lus.pl` changent : 35 `partie/7` (35 notations ; chacune lue autrement dans son lot que seule) et 2 `type/2` (`25I`, `92I749`), qui en découlent ; 34 notations de `definitions_index.pl` et
25 de `requetes_index.pl` changent, toutes parmi ces 35 notations ou dépendant d'elles par l'arbre (`92I7`, parent de `92I749` : le motif de son sens de
« monster » passe de `unique` à `hierarchie`) ; l'index passe de `edc28049…` à `a205d9ce…`. Dans `descriptions_ci`, les codes qui changent ont tous une ligne
d'index modifiée : 4 gagnés (`92I749` en-05 et fr-04, `31A72` et `33C22` fr-02), 5 perdus (`25F9` en-04, `11Q61` et `31A5111` fr-02 et fr-05), 6 modifiés
(raisons de compilation, statut inchangé : `31A72` en-03, `47I221` en-05, `25F9` fr-03, `49D3214` fr-01, fr-04, fr-05) ; tous `conditionnel`, aucun code d'une
notation à l'index inchangé ne bouge. Le manifeste de `descriptions_ci` change par l'empreinte et `conditionnel` 491 -> 490 ; celui d'`avec_fautes` par
l'empreinte seule ; les récapitulatifs sont identiques ; `avec_fautes` et `sortie_reference_texte.jsonl.gz` ne changent que par l'empreinte. (3) **Recoupement** :
la base construite depuis l'arbre complet de la branche a un `requetes_index.pl` et un `libelles_lus.pl` identiques, octet pour octet, à ceux de l'arbre
« après ». Une lecture seule n'est pas toujours meilleure qu'une lecture en lot (`mis-shapen` est maintenant coupé en `mis` + `-shapen`) : le lot rend la
lecture reproductible, il ne prétend pas l'améliorer.

**Arbre de référence du lot, pour le refaire** : `arbre_apres_lot_lecture.json` (l'arbre du lot D2 plus `oedipamaas/socle/udpipe.pl`, sha256
`102de055a32a52326699c2d51c6fd1f6854df6ef8356b0385509fa1a36941fe1`, du commit `bd0b80f8`) ; arbre résultant `0a628bf6e4e28621eac52cf853c5ca65f39f35f2`.
L'objet arbre de départ `0b6067c6…` se refait par `git merge --no-commit c6745e4` sur `c5f8ca7`, puis les trois fichiers de `ede42b4` (contrôlé : même objet).

Le lot suivant partira de cet arbre « après » (`arbre_apres_lot_lecture.json`).

**Provenance, huitième étape : le début d'un texte lu seul, et la mémoire de la commande** (`docs/REPRODUCTIBILITE_LECTURE.md`, § 8 ;
`docs/MEMOIRE_COMMANDE.md` ; branche `claude/project-thread-9gjbpo`). La sortie change légitimement : `udpipe.pl` (relecture d'un
texte dont la première phrase commence par une abréviation coupée ou un guillemet collé) et `oedipamaas.pl` (relecture d'une ligne
hors des piles, ligne trop grande signalée, hachage par `crypto_file_hash/3`) sont dans les empreintes. Même procédure : classes
gelées AVANT toute production (`provenance_lot_debut/CLASSES_LOT_DEBUT.md`, sha256 `579be7b1…`, amendée avant production pour
ajouter `oedipamaas.pl`) ; l'arbre « après » de la septième étape, **augmenté du seul diff du lot** (`provenance_lot_debut/lot_debut.diff`,
diff de main `a22866fa` à la branche, deux fichiers) : `udpipe.pl` s'applique sans conflit (celui de l'arbre de départ est celui de
main) ; `oedipamaas.pl` s'applique en 3 hunks sur 4 (décalés de 13, 331 et 337 lignes, deux avec un écart de contexte d'une
ligne, `patch` « fuzz 1 », sans changement des lignes du lot) ; le 4e (hachage de la sortie) ne s'applique pas, l'arbre de départ n'ayant pas
`sha256_du_fichier/2` (`provenance_lot_debut/controle_hunks.txt`). Fichiers résolus : `provenance_lot_debut/udpipe.pl.resolu` et
`provenance_lot_debut/oedipamaas.pl.resolu`.

Contrôles : (1) l'arbre AVANT le lot (`0a628bf6…`), avec sa base, reproduit les sept références **octet pour octet** ; (2) écarts
dans les classes : dans la base de la CI, **1 ligne** de `libelles_lus.pl` change, `partie('32B36', en, 1, …)` (« 'primitive',
'pre-modern' peoples » : le guillemet ouvrant redevient un mot à part ; la lecture est celle d'avant la septième étape), d'où 2
lignes de `definitions_index.pl` et 1 de `requetes_index.pl` (`32B36` en) ; l'index passe de `a205d9ce…` à `7abde957…`. Dans les
sorties, seule la feuille `versions.base` change (17 lignes de sortie et 2 manifestes) ; aucun code, statut, preuve ou compte ne
bouge ; les récapitulatifs sont identiques. (3) **Recoupement** : la base construite depuis l'arbre complet de la branche a un
`libelles_lus.pl` et un `requetes_index.pl` identiques, octet pour octet, à ceux de l'arbre « après ».

**Arbre de référence du lot, pour le refaire** : `arbre_apres_lot_debut.json` (l'arbre de la septième étape plus les deux fichiers
résolus) ; arbre résultant `a921e52cf4e4e49fa2c29c87fb4a83cdae38c4ae`.

Le lot suivant partira de cet arbre « après » (`arbre_apres_lot_debut.json`).

**Provenance, neuvième étape : étape 0 de la V1** (une définition partielle ne certifie rien : `docs/USAGES_SORTIE.md`, §§ 3 et 4 ; protocole 1.6).
La sortie change légitimement : la règle d'usage 2 exige une requête `compilee`. Même procédure : l'arbre « après » de la huitième étape
(`a921e52c…`, `arbre_apres_lot_debut.json`), **augmenté du seul changement de l'étape 0** (`provenance_lot_etape0/etape0.diff` : le diff de
`sortie_noyau.pl` et de `protocole.pl` depuis `0a6b919e`). Aucun hunk de `protocole.pl` n'est repris (version 1.6 et règle propre à la 1.6 ;
l'arbre de référence écrit la 1.2) ; `sortie_noyau.pl` : deux conflits de contexte (commentaire d'en-tête, exports), résolus
(`provenance_lot_etape0/controle_hunks.txt`, `provenance_lot_etape0/sortie_noyau.pl.resolu`).

Contrôles : (1) l'arbre AVANT, avec sa base, reproduit les sept références **octet pour octet** ; (2) la base de la CI des deux arbres a les mêmes
`libelles_lus.pl`, `definitions_index.pl` et `requetes_index.pl` (`7abde957…` pour ce dernier) ; (3) **contrôle obligatoire** : la différence entre
anciennes et nouvelles références se limite à `usage.classe` et `usage.raison` des codes qui étaient `appui_lexical_direct` avec une
compilation non `compilee`, à la `usage.raison` des codes `appui_lexical_direct` compilés (« définition compilée » : mention voulue, écart validé le 24/12, option (a)),
et au compteur `codes_appui_lexical_direct_sans_appui_lexical` du manifeste (5 -> 4 dans `descriptions_ci`) ; `protocole` reste « 1.2 ».
Comptes : 39 codes rétrogradés en `exploratoire` (30 dans `descriptions_ci`, 7 dans `avec_fautes`, 2 dans le mode texte), dont 1 sans appui
lexical ; 24 codes compilés de `descriptions_ci` ne changent que de raison. Aucun autre écart ; récapitulatifs identiques.

**Arbre de référence du lot, pour le refaire** : `arbre_apres_lot_etape0.json` ; arbre résultant `6dd1c4fb89b9957a4611c875e2db11fca60339d6`.

Le lot suivant partira de cet arbre « après » (`arbre_apres_lot_etape0.json`).

**Provenance, dixième étape : FCR** (un mot du libellé non représenté interdit `compilee` : `docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md`, § 13 ;
spécification `SPEC_COMPLEMENT_NON_REPRESENTE.md` v0.6 ; les références de la v0.2 et de la v0.3 sont remplacées, celles de la v0.4 sont reproduites à l'identique). La sortie change légitimement : la raison `complement_non_represente(Mots)` s'ajoute à la fin des raisons de l'index (une ligne
`compilee` devient `partielle`, une ligne déjà `partielle` la reçoit pour information) et l'empreinte de l'index dans `versions.base`. Même procédure : classes
écrites et gelées AVANT toute production (`provenance_lot_fcr/CLASSES_LOT_FCR.md`, sha256 `14cb2a4b…`) ; l'arbre « après » de la neuvième étape
(`6dd1c4fb…`, `arbre_apres_lot_etape0.json`), **augmenté du seul diff du lot** (`provenance_lot_fcr/lot_fcr.diff` : `git diff a6267f35 75804d5f`, restreint à
cinq fichiers moteur, ni docs ni tests), appliqué en trois voies. Chaque écart entre la résolution et le diff du lot est listé ligne à ligne
(`provenance_lot_fcr/controle_hunks.txt`) :

| fichier | provenance et déclarations |
|---|---|
| `oedipamaas/socle/bilan_mots.pl` (nouveau) | diff du lot, sans conflit ; identique, octet pour octet, à celui de la branche |
| `oedipamaas/socle/fidelite.pl` | conflits de contexte résolus : l'export `parenthese_gabarit_non_lue/4` (C24, absent ici) n'est pas repris |
| `oedipamaas/socle/requetes_iconclass.pl` | conflit de contexte résolu : `corriger_complements(Cs3, Cs)` après le lot 3 ; `renforcement:controler_compilations/1` (F-28, absent ici) n'est pas repris |
| `outils/requetes/compiler_tout.pl` | conflits de contexte résolus : ni le relevé C14 ni la part renforcée de F-28 L2 (`renforcement:part_compilee/2`, absent ici) ne sont repris |
| `outils/definitions/compiler_definitions.pl` | s'applique sans conflit ; la part renforcée de F-28 L2 (module `renforcement` absent ici) est retirée à la main |

Contrôles : (1) **périmètre** : seuls ces cinq fichiers changent ; (2) **prédicats indéfinis** : la même liste dans les deux arbres (56 entrées, parcours du code
des modules de `socle/` chargés) ; (3) base de la CI construite dans une extraction de chacun des deux arbres ; les `libelles_lus.pl` sont identiques
(commentaires à part) ; (4) l'arbre AVANT, avec sa base, reproduit les sept références de la neuvième étape **octet pour octet** ; (5) écarts dans les classes :
0 feuille hors classe.

Écarts : l'index passe de `7abde957…` à `89e7cbf3…`. **326 lignes** de `requetes_index.pl` changent, par la seule raison ajoutée : **10** passent de `compilee`
à `partielle` (`25H232` en, `31A2523` en, `42B` en et fr, `45C17` en, `46A163` fr, `48B2` fr, `48C812` en et fr, `71S22` fr) et **316**, déjà `partielle`, la reçoivent ;
18 définitions de `definitions_index.pl` passent de `compilee` à `partielle`, aucune définition déjà partielle ne la reçoit. Chaque ligne, avec ses mots, leur
catégorie dans le bilan et leur fonction dans l'arbre, est dans `provenance_lot_fcr/lignes_et_causes.tsv`. Dans les sorties : `versions.base` (17 lignes et
2 manifestes) ; **deux codes** passent de `compilee` à `partielle` (`31A2523`, document en-05, `[against,each,other]` ; `48C812`, document fr-05,
`[derrière]`), avec la raison de non-établissement `compilation_partielle` ; 155 occurrences de codes déjà partiels reçoivent la raison dans
`compilation.raisons` et dans sa recopie (139 dans `descriptions_ci`, 12 dans `avec_fautes`, 4 en mode texte). Par rapport aux références de la v0.3,
aucun code des sorties ne change (seule l'empreinte de l'index) ; dans l'index, 7 lignes de requêtes et 1 définition changent. Par rapport aux références de la v0.4, rien ne change : index (`89e7cbf3…`), définitions et les sept fichiers sont identiques octet pour octet (la v0.6 ne concerne aucune ligne de ces extraits). Aucun statut de code, preuve, hypothèse,
nécessaire, usage, compteur ou récapitulatif ne change.

**Arbre de référence du lot, pour le refaire** : `arbre_apres_lot_fcr.json` ; arbre résultant `de1891f85dcd08da8335397f74bb76c9e65ff499`. Les cinq fichiers
résolus sont dans `provenance_lot_fcr/`. La description a été rejouée depuis un clone neuf : sept références identiques octet pour octet.

Le lot suivant partira de cet arbre « après » (`arbre_apres_lot_fcr.json`).

**Provenance, onzième étape : FCR v0.8** (M1 unité à tête dispensée, M2 `case` couvert par son seul gouverneur, M5 requête `invalide` avec
exception ou échec, M6 ; `docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md`, § 13). La sortie change légitimement : seule l'empreinte de l'index dans
`versions.base` change dans les sorties. Même procédure : classes écrites et gelées AVANT toute production de sorties
(`provenance_lot_fcr_v08/CLASSES_LOT_FCR_V08.md`, sha256 `8b209c9a…` ; la comparaison des seuls index de la base de la CI avait été faite pour savoir
si les références devaient être refaites, et le fichier le dit) ; l'arbre « après » de la dixième étape (`de1891f8…`, `arbre_apres_lot_fcr.json`,
rejoué), **augmenté du seul diff du lot** (`provenance_lot_fcr_v08/lot_fcr_v08.diff` : `git diff d0c569ab`, restreint à quatre fichiers moteur, ni docs
ni tests), appliqué en trois voies. Chaque écart entre la résolution et le diff du lot est listé ligne à ligne
(`provenance_lot_fcr_v08/controle_hunks.txt`) :

| fichier | provenance et déclarations |
|---|---|
| `oedipamaas/socle/bilan_mots.pl`, `oedipamaas/socle/requetes_iconclass.pl` | diff du lot, sans conflit |
| `oedipamaas/socle/fidelite.pl` | conflits de contexte résolus : D5 garde sa forme de la v0.6 (ni le `catch` de la v0.7 ni la v0.7.1, absents ici) et reçoit la branche M5 et `corriger_statut_de_definition/8` ; `parenthese_gabarit_non_lue/4` (C24, absent ici) n'est pas repris |
| `outils/definitions/compiler_definitions.pl` | conflits résolus : seul l'ajout de l'origine de l'examen (`l/8`) est repris ; ni l'arrêt de la v0.7.1, ni les comptes d'examens impossibles, ni la part renforcée de F-28 L2 (absents ici) |

Contrôles : (1) **périmètre** : seuls ces quatre fichiers changent ; (2) l'arbre AVANT, avec sa base, reproduit les sept références de la dixième étape
**octet pour octet** ; (3) les `libelles_lus.pl` des deux arbres sont identiques ; (4) les index de la base de la CI de l'arbre « après » sont
identiques à ceux du code complet de la branche ; (5) écarts dans les classes : 0 feuille hors classe.

Écarts : l'index passe de `89e7cbf3…` à `a1a78dba…`. **Une ligne** de `requetes_index.pl` change (`47C` en français, déjà `partielle`, reçoit
`complement_non_represente([de])`), et aucun code des sorties ne la porte ; 22 définitions de `definitions_index.pl` passent de `compilee` à `partielle`
par `detecteur_en_echec(fcr)` (M5), que la commande ne lit pas. Dans les sorties, seul `versions.base` change (17 lignes et 2 manifestes) ; les
récapitulatifs sont identiques.

**Arbre de référence du lot, pour le refaire** : `arbre_apres_lot_fcr_v08.json` ; arbre résultant `978c1c7dee7bdc248e803fe79d9d2e5edae46c8d`.

Le lot suivant partira de cet arbre « après » (`arbre_apres_lot_fcr_v08.json`).

**FCR v0.8.1** (après revue : classes de membres sous M1, référent du gouverneur sous M2, arrêt sur exception absorbée sous M5) : les références ne
changent pas, l'index des requêtes de la base de la CI étant le même à l'octet (`a1a78dba…`). L'arbre de la onzième étape reste celui de la v0.8.

**Provenance, douzième étape : R-P v3.4 et désignation relationnelle** (PR 132 ; `docs/CAMPAGNE_B_RP.md`,
`docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md`). La sortie change légitimement : le lecteur ajoute au graphe d'un document des faits sur la tête
et le relatum (`nombre_grammatical`, `determination`, `coordonne`, etc.), donc l'empreinte `graphe(H)` portée par les preuves. La procédure des
étapes précédentes (l'arbre de référence augmenté du seul diff du lot) ne suffisait pas : le lot se branche sur du code de main que l'arbre
n'avait pas (aucun argument d'options au lecteur ; pas de R-J), et la résolution « sans appel à un prédicat absent » aurait laissé la
désignation inactive. L'étape est donc faite en deux temps, déclarés ; cet élargissement de la procédure (le portage) a été retenu par le
coordinateur et accepté sous conditions par le fil d'intégration.

Cette étape a d'abord été la dixième, partie de l'arbre de la neuvième (`6dd1c4fb…`). Elle a été relue là par une revue ciblée du fil
d'intégration, verdict non bloquant, qui a reproduit la référence depuis un arbre reconstruit par elle (pièces du projet,
`revues_2612/pr132_ref_flux/`). Main ayant ajouté FCR, elle a été refaite en onzième depuis l'arbre « après » de la dixième étape
(`de1891f8…`), puis relue et reproduite à l'octet par la revue du 1er janvier (pièces du projet, `revues_0101/pr132/REVUE_OPUS.md`).
Main ayant ajouté FCR v0.8, elle est **refaite** en douzième depuis l'arbre « après » de la onzième étape (`978c1c7d…`,
`arbre_apres_lot_fcr_v08.json`, rejoué à l'identique). Cette reprise (étapes 12 à 15) a été relue et rejouée à l'identique
par le fil d'intégration (1er janvier, sept fichiers identiques à l'octet).

0. **Contrôle 0** : l'arbre `978c1c7d…`, avec sa base de la CI, reproduit les sept références de la onzième étape **octet pour octet**.
1. **Portage des seules dépendances**, sans le lot : (a) D0-b, la seule transmission des options du lecteur (`interpreter/7`,
   `option_de_lecture/1`, `options_de_lecture([])` dans la commande) et `coref_atteint/3` (commit `0fb526dc` ; aucune règle de D0-b :
   ni ancrage requis, ni récit rapporté) ; (b) R-J (D1c, PR 107 : `git diff 0ed963ac^1 0ed963ac`, restreint à `oedipamaas/` et `outils/`).
   Les deux diffs de la première production s'appliquent sans changement (`provenance_lot_pr132/controle_hunks_sur_etape0.txt`).
   **Contrôle 1** : l'arbre porté (`8bab0006…`), avec sa base de la CI, reproduit les sept références de la onzième étape **octet pour octet**.
2. **Le seul changement du lot** : le lot résolu à la reprise après FCR (`provenance_lot_pr132/lot.diff`, inchangé ; issu de
   `provenance_lot_pr132/lot_sur_etape0.diff`, `git diff 343dbcee e7e1e44d`). Il s'applique sans conflit sur l'arbre porté après FCR
   v0.8, ce qui donne `f98aadcc…`. Ses deux conflits d'origine, sur les fichiers que FCR avait changés (`requetes_iconclass.pl`,
   `compiler_tout.pl`), restent résolus dans l'ordre du § 17.5 : FCR, puis la désignation relationnelle
   (`provenance_lot_pr132/controle_hunks.txt`).

Classes d'écart (`provenance_lot_pr132/CLASSES_LOT_DR.md`, sha256 `d1db3719…`, inchangées) : l'argument `H` des termes `graphe(H)` dans
`sortie_reference_descriptions_ci.jsonl.gz`, rien d'autre. Elles ont été écrites à la première production ; elles sont antérieures à toute
production de la reprise. Résultat : six fichiers identiques octet pour octet ; dans `sortie_reference_descriptions_ci.jsonl.gz`,
**613 termes `graphe(H)` sur 663** changent, dans 9 documents sur 10, et chaque ligne est identique une fois `H` masqué.
**Contrôle 2** (chaque terme expliqué) : la commande est rejouée dans l'arbre porté avec le lot, chaque graphe dont l'empreinte est calculée
est relevé ; privé des faits du lot, il redonne l'ancienne empreinte à la même place, pour les 613 termes (0 sans explication ; R-P n'ajoute
aucun nom dans ces extraits). `en-03` ne reçoit aucun fait et garde ses 50 empreintes. L'index (`a1a78dba…`), les définitions et les
libellés lus de la base sont identiques avec et sans le lot. La référence est produite par `produire_attendu.py` dans l'arbre de
référence, jamais copiée d'une sortie de la tête ; aucun test ni la projection ne masque `graphe(H)`.

**Arbre de référence du lot, pour le refaire** : `arbre_apres_lot_pr132.json` (les trois diffs de `provenance_lot_pr132/`, à appliquer
dans l'ordre sur `978c1c7d…`, puis le harnais, posé sur l'extraction) ; arbre résultant `f98aadccacd3a041a155fa3abc95fc4b7995be98`.

Le lot suivant partira de cet arbre « après » (`arbre_apres_lot_pr132.json`).

**Provenance, treizième étape : la clôture des extraits pour WOLF et WordNet** (PR 132 ;
`docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md`, § 12.1). Ce sont les DONNÉES de la CI qui changent, pas le code. L'extrait de WOLF
gardait 564 synsets nominaux (sur 1 223) dont `wn_s.pl` n'avait pas le mot de tête : la désignation relationnelle levait
`existence_error(mot_de_tete_wordnet, _)` sur « Une image de Dieu. ». `outils/ci/extraire_donnees_ci.py` ajoute désormais, dans
`wn_s.pl` seul, le mot 1 de ces synsets (564 lignes ajoutées, aucune retirée ni modifiée), et `outils/ci/construire_base_ci.sh`
échoue si un synset de WOLF compilé n'a pas son mot de tête (`outils/ci/controler_cloture.pl`).

**Voie choisie.** L'autre voie, retirer ces synsets de l'extrait de WOLF, ne changeait aucun code dans les sorties (mesure de la
première production), mais elle supprimait l'inventaire des sens pour lequel l'extraction les garde (`docs/SPECIFICATION_K.md`,
§ 7.1 : sinon un mot paraîtrait moins ambigu qu'il ne l'est). L'ajout suit la procédure déclarée, au prix de la mesure défavorable
ci-dessous.

**Régénération de l'extrait.** Les ressources intégrales de DBnary et de l'AAT n'étaient pas sur la machine. Le script a été lancé
avec les extraits committés à leur place : NON MODIFIÉ, il redonne ainsi tous les extraits octet pour octet, seules les quatre
empreintes de sources de DBnary et de l'AAT différant dans le manifeste. Après la modification, seul `wn_s.pl` change. Dans
`MANIFESTE.json`, ces quatre empreintes restent celles des sources intégrales. `--verifier` sur les sources intégrales reste à
jouer par la campagne intégrale.

**Production.** L'arbre de la douzième étape (`f98aadcc…`) est augmenté du seul diff des données (`provenance_lot_cloture/lot.diff`,
inchangé), ce qui donne `e2f6465b…` (`arbre_apres_lot_cloture.json`) ; les références sont produites par `produire_attendu.py` dans
cet arbre, avec la base de la CI construite dans cet arbre. Son `requetes_index.pl` passe de `a1a78dba…` à `4926f6ec…`.

Classes d'écart (`provenance_lot_cloture/CLASSES_LOT_CLOTURE.md`, inchangées, antérieures à toute production de la reprise ; sha256
`a9cdc436…` à la première production, `b1b98df8…` depuis l'ajout d'une note de numérotation ; les rangs cités dans cette note datent
d'avant FCR v0.8 : ajouter un). Tous les écarts y entrent :

| fichier | lignes changées | ce qui change |
|---|---|---|
| `sortie_reference_descriptions_ci.jsonl.gz` | 10 | `versions.base` ; en plus, ligne 3 (`en-03`), le code `46E223` est retiré (45 -> 44) |
| `sortie_reference_avec_fautes.jsonl.gz` | 6 | `versions.base` |
| `sortie_reference_texte.jsonl.gz` | 1 | `versions.base` |
| `manifeste_reference_descriptions_ci.json` | 2 feuilles | `versions.base` ; `codes.conditionnel` 490 -> 489 (le code retiré) |
| `manifeste_reference_avec_fautes.json` | 1 feuille | `versions.base` |
| les deux récapitulatifs | 0 | identiques |

**Chaque écart expliqué**, rejoué sur l'arbre de la reprise :
- `46E223` (« parcel, packet ») : la seule ligne du mot `parcel` ajoutée à l'ancien `wn_s.pl` suffit à le faire disparaître, et sans
  elle (les 563 autres lignes ajoutées) il reste. `parcel` entre dans le WordNet de la CI sans `packet` (qui n'est le mot 1 d'aucun des
  synsets ajoutés) : la définition passe de `compilee`, disjonction, type `classe`, à `partielle` (`divergence_des_langues`), type
  `scene`. Le code retiré était `conditionnel`, sur l'hypothèse `sens_suppose(e_1_13,garden,parcel)`. **Mesure défavorable, gardée** :
  la base intégrale a pour `46E223` la définition d'avant (`compilee`) ; l'écart de la CI vient de son WordNet partiel.
- L'index change de 5 lignes, les mêmes qu'à la première production : `46E223` en et fr ; `23U2` en et fr (type `classe` -> `scene`,
  comme dans la base intégrale ; mots `measurement` et `instrument`) ; `47D8(PLANE)` en (`compilee` -> `partielle`,
  `genre_du_gabarit_incompatible` ; mots `tool` et `plane`, ajoutés sans hyperonymes ; la base intégrale a `compilee`). Aucun code de
  ces deux dernières notations n'est dans les sorties. Aucune raison `complement_non_represente` (FCR) ne change.

**Limite de la clôture.** Les synsets ajoutés n'ont que leur mot de tête : ni hyperonymes, ni `lexfile`. 50 d'entre eux descendent de
`person.n.01` dans WordNet 3.0 et 379 n'ont pas de ligne dans `dict/data.noun` : dans la base de la CI, le test « nom de personne »
ne les voit pas comme des personnes. La base de la CI ne vaut pas la base intégrale sur ce point. (Limite de cet état ; levée à la
quatorzième étape.)

**Provenance, quatorzième étape : la clôture hyperonymique** (PR 132 ; `docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md`, § 12.1,
précision du 28/12). Chaque synset ajouté à la treizième étape apporte sa chaîne d'hyperonymes (`wn_hyp.pl` seul) jusqu'aux
racines, avec le mot 1 de chaque synset de la chaîne : `wn_s.pl` gagne 470 lignes (1 034 depuis la douzième étape), `wn_hyp.pl`
1 049, sans ligne retirée ni modifiée. `outils/ci/controler_cloture.pl` contrôle la chaîne : mot de tête de chaque synset, et
chaîne nominale arrêtée seulement sur une instance ou sur un bout déclaré au manifeste (la racine `entity` et les instances,
lues dans les sources). Les 50 synsets de personnes parmi les 564 sont reconnus comme tels, et `jugement_personne/3` en
français donne sur les 1 426 lemmes de l'extrait de WOLF les mêmes réponses qu'avec WordNet entier (mesure de la première
production ; les données n'ont pas changé).

**Extrait.** DBnary intégral présent (empreintes du manifeste vérifiées) ; l'AAT intégral ne l'est pas, son extrait committé a
été donné en entrée et son empreinte de source dans le manifeste reste celle de l'archive intégrale. Le script non modifié
redonne ainsi tous les extraits octet pour octet.

**Production.** L'arbre de la treizième étape (`e2f6465b…`) augmenté de `provenance_lot_cloture_hyp/lot.diff` (inchangé) donne
`88c03273…` (`arbre_apres_lot_cloture_hyp.json`). L'arbre `0b6067c6…` vient du paquet git archivé avec les pièces du projet
(`campagne_b_rp/ref_flux_2712/arbre_0b6067c6.bundle`). `requetes_index.pl` passe de `4926f6ec…` à `9c9309d0…`. Classes :
`provenance_lot_cloture_hyp/CLASSES_LOT_CLOTURE_HYP.md` (inchangées, antérieures à toute production de la reprise ; sha256
`994ed7b9…` à la première production, `c427998b…` depuis la note de numérotation). Le recoupement avec la base de la tête est fait
à la quinzième étape.

Lignes changées, par rapport à la référence de la douzième étape :

| fichier | ce qui change | cause |
|---|---|---|
| les trois sorties (17 lignes) et les deux manifestes | `versions.base` | lignes de l'index (ci-dessous) |
| `descriptions_ci`, ligne 3 (`en-03`) ; manifeste | `46E223` retiré (45 -> 44) ; `codes.conditionnel` 490 -> 489 | `parcel` sans `packet` (treizième étape, inchangé) |
| `descriptions_ci`, ligne 2 (`en-02`) | `11P342`, `11P3612` : `coordination_non_resolue` et `non_couvert('etc.')` remplacées par `non_couvert(assembly)`, et la recopie dans `raisons_non_etablissement` ; la raison de FCR reste | `assembly`, mot de tête d'un hyperonyme de `chamber` (la seule ligne `assembly`, ajoutée à l'arbre de la treizième étape, donne les mêmes sorties hors `versions.base`) |
| les deux récapitulatifs | rien | |

**Index** (par rapport à la treizième étape, 24 lignes ; les mêmes qu'à la première production, où chacune a été reproduite par
l'ajout d'UNE chaîne ; à la reprise, seuls `parcel` et `assembly` ont été rejoués) :

| chaîne ajoutée (synset de départ) : mots apportés | lignes de l'index |
|---|---|
| `chamber` : assembly | `11P342` en, `11P3612` en |
| `person` (105217688) : body, human body | `31A22`, `31A27`, `31A271` en |
| `corner kick` : motion, stroke, kick… | `31A273` en et fr |
| `sight` : sense… | `31A3` en |
| `deference` : manner… | `46A8` en |
| `house` (108224580) : community | `46A821` en |
| `capacity` : industry… | `47D8` en |
| `plane` : hand tool, edge tool… | `47D8(PLANE)` en et fr |
| `objet d'art` : art, work of art | `48A7` en et fr |
| `abstraction` : art, graphic art, painting | `48C5`, `48C51` en |
| `part` (105256358) : line | `49D32` en et fr, `49D321` fr |
| `element` (113877408) : line, straight line | `49D321` en |
| `surgery` : medical science… | `49G` en |
| `none` : hour… | `92D2`, `92D22` en |

Depuis la douzième étape s'y ajoutent `46E223` en et fr et `23U2` en et fr (treizième étape) ; `47D8(PLANE)` en, rendue
`partielle` à la treizième, revient à son texte d'avant.

**Mesure de la première production** (avant FCR ; comparaison de l'index de la CI à celui de la base intégrale lue par UDPipe,
`base_ref_2712b`, numéros de variables ignorés) : 1 164 lignes sur 1 414 identiques avant la clôture hyperonymique, 1 175 après.
**Défavorables, gardées** : `46E223` (intégrale `compilee`, CI `partielle`) et `48C51` en (intégrale `compilee`, CI `partielle`,
`non_couvert(painting)`). Le WordNet de la CI reste partiel : les mots des chaînes sont les seuls mots de tête. La comparaison
n'a pas été refaite après FCR.

**Provenance, quinzième étape : le nombre de la tête et le partitif** (PR 132 ; `docs/CAMPAGNE_B_RP.md`, § 7.5). La forme
relationnelle qui ne vient que de notations au pluriel n'est plus jointe à une tête au singulier ou prise dans un partitif, et
`nombre_grammatical` n'est plus exposé quand le déterminant contredit le trait Number. La règle ne fait que retirer.

Une étape à part, après les clôtures, plutôt qu'un ajout au diff de la douzième : les diffs, les classes et les références des
étapes 12 à 14 restent ceux du lot tel qu'ils le décrivaient, et l'effet du § 7.5 se mesure seul.

Même procédure : classes écrites et gelées AVANT toute production (`provenance_lot_nombre/CLASSES_LOT_NOMBRE.md`, sha256
`2acb6f90…`) ; l'arbre « après » de la quatorzième étape (`88c03273…`), **augmenté du seul diff du point**
(`provenance_lot_nombre/lot.diff` : `git diff 20be345f ad9ff0a1`, restreint à `oedipamaas/` et `outils/`, sept fichiers), appliqué
en trois voies. Un seul conflit, sur les imports de `outils/noms_joints/construire_noms_joints.pl` : seuls les deux imports du point
sont repris ; les lignes `+`/`-` de chaque fichier sont celles du diff d'origine (`provenance_lot_nombre/controle_hunks.txt`).

Contrôles : (1) l'arbre AVANT, avec sa base de la CI, donne les références de la quatorzième étape ; (2) aucun prédicat indéfini
de plus (passe statique sur tous les `.pl` de `oedipamaas/` et `outils/`) ; (3) l'index, les définitions et les libellés lus sont
identiques avant et après ; seul `noms_joints_index.pl` change (il déclare `nombre_relationnel/2`, vide).

Écarts : **aucun**, les sept fichiers sont identiques à l'octet à ceux de la quatorzième étape. La base de la CI n'a aucun nom
relationnel (`0 noms relationnels` à la construction du lexique) : ces références **n'exercent pas** la règle du § 7.5, que seuls
ses tests couvrent (`tests/plunit/test_rp_nombre_spec.pl`).

**Recoupement** : `requetes_index.pl`, `definitions_index.pl` et `noms_joints_index.pl` de l'arbre `d56b4303…` sont identiques à ceux
de la base construite depuis la tête de la branche ; `libelles_lus.pl` n'en diffère que par la déclaration de l'analyseur, que
l'arbre de référence ne connaît pas. L'écrivain JSON à mise en forme fixée (PR 180) redonne les mêmes octets que celui de
SWI-Prolog 11.0.3, par lequel les références sont écrites : les sorties brutes de la tête et de cet arbre (JSONL, manifestes,
récapitulatifs) sont réécrites à l'identique par les deux écrivains.

**Arbre de référence du point, pour le refaire** : `arbre_apres_lot_nombre.json` ; arbre résultant
`d56b430354e3a63a4460c0a6919f309f53efd012`.

Le lot suivant partira de cet arbre « après » (`arbre_apres_lot_nombre.json`).

**Provenance, seizième étape : les mots de genre et le degré** (PR 185 ; `docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md`, § 14 et, pour le
degré, § 13.1). La sortie change légitimement : seule l'empreinte de l'index dans `versions.base` change dans les sorties. Les mots de genre avaient
d'abord été produits en douzième étape sur la branche (commit `81330569`), avant que `main` n'ajoute les étapes 12 à 15 ; cette étape n'a jamais
été sur `main`. Elle est **refaite** ici, avec le degré, depuis l'arbre « après » de la quinzième étape ; ses pièces sont gardées dans
`provenance_lot_genre_deg/ancienne_douzieme/`.

Même procédure : classes écrites et gelées AVANT toute production (`provenance_lot_genre_deg/CLASSES_LOT_GENRE_DEG.md`, sha256 `241392c9…` ; ce
qui avait été vu avant de les écrire y est déclaré ; leur « `lot.diff`, quatre fichiers » est aujourd'hui `lot_origine.diff`) ; l'arbre « après » de la
quinzième étape (`d56b4303…`, rejoué à l'identique), **augmenté du seul diff du lot** (`provenance_lot_genre_deg/lot_origine.diff` : `git diff
f655d5ac a9d5905b -- oedipamaas outils`), appliqué en trois voies. La résolution est `provenance_lot_genre_deg/lot.diff` (trois fichiers) ; chaque
écart avec le diff d'origine est listé ligne à ligne (`provenance_lot_genre_deg/controle_hunks.txt`) :

| fichier | provenance et déclarations |
|---|---|
| `oedipamaas/socle/requetes_iconclass.pl` | le genre (G1 à G4, composés à trait d'union compris) ; la coordination des classes (donc G5), absente de cet arbre, n'est pas reprise |
| `oedipamaas/socle/bilan_mots.pl` | la règle DEG sur le code v0.8 de l'arbre ; une ligne hors du lot (`Ms` lié dans la tête d'`entree/5`) |
| `oedipamaas/socle/fidelite.pl` | la ligne de version de l'en-tête |
| `outils/definitions/compiler_definitions.pl` | inchangé : le message modifié par le lot est celui de l'arrêt de la v0.7.1, absent de cet arbre |

Contrôles : (1) l'arbre AVANT, avec sa base de la CI, reproduit les sept références de la quinzième étape **octet pour octet** ; (2) les trois
fichiers résolus se chargent sans avertissement ; (3) les `libelles_lus.pl` des arbres avant et après sont identiques, `definitions_index.pl` aussi ;
(4) écarts dans les classes : 0 hors classe ; (5) **recoupement** : `requetes_index.pl`, `definitions_index.pl` et `noms_joints_index.pl` de l'arbre
`d3a055d0…` sont identiques à ceux de la base construite depuis le code fusionné ; `libelles_lus.pl` n'en diffère que par la déclaration de
l'analyseur.

Écarts : l'index passe de `9c9309d0…` à `45ac0701…`. **Dix lignes** de `requetes_index.pl` changent, toutes de type genre (`11P1`, `23K`, `25H1`,
`25H2` et `48C14`, en anglais et en français) : la suffisante ne garde que les mots de genre, et des mots passent à `complement_non_represente` ;
aucun statut ne change. Le degré ne change aucune ligne de ces extraits : leurs six libellés à trait `Degree` ont une forme égale au lemme. Dans les
sorties, seul `versions.base` change (17 lignes et 2 manifestes) ; les récapitulatifs sont identiques.

**Arbre de référence du lot, pour le refaire** : `arbre_apres_lot_genre_deg.json` ; arbre résultant
`d3a055d050449f7a2f7b40537cc954020ba76582`.

Le lot suivant partira de cet arbre « après » (`arbre_apres_lot_genre_deg.json`).

**Provenance, dix-septième étape : la règle DIS v0.2** (une identité dite par la forme lève `distincts` ; sinon `identite_non_etablie` ;
`docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md`, § 15 ; `docs/mesures/DISTINCTION_0101.md`). La sortie change légitimement : seule l'empreinte de
l'index dans `versions.base` change dans les sorties. Elle remplace l'étape écrite pour la v0.1, qui n'a jamais été intégrée (D-3 non tenu ; elle
reste dans l'historique de la branche).

Même procédure : classes écrites et gelées AVANT la production de l'arbre « après » (`provenance_lot_dis/CLASSES_LOT_DIS.md`, sha256 `a438a913…` ;
ce qui avait été vu avant de les écrire y est déclaré) ; l'arbre « après » de la seizième étape (`d3a055d0…`, rejoué à l'identique), **augmenté du
seul diff du lot** (`provenance_lot_dis/lot_origine.diff` : `git diff 8330dc2d 02c5525e -- oedipamaas outils`), appliqué en trois voies. La
résolution est `provenance_lot_dis/lot.diff` ; les lignes du diff d'origine non reprises sont listées une à une
(`provenance_lot_dis/controle_hunks.txt`) :

| fichier | provenance et déclarations |
|---|---|
| `oedipamaas/socle/requetes_iconclass.pl` | la règle et la dernière étape ; la distribution d'un dépendant et `sans_distinctions_dites/2`, code de la coordination des classes absent de cet arbre, ne sont pas repris, ni les commentaires de tête |
| `oedipamaas/socle/fidelite.pl` | l'appel de la définition (`compiler_sans_identites/3`) |
| `outils/requetes/compiler_tout.pl` | la dernière étape d'ensemble |

Contrôles : (1) l'arbre AVANT, avec sa base de la CI, reproduit les sept références de la seizième étape **octet pour octet** ; (2) la construction
de la base ne donne aucun avertissement sur les fichiers résolus ; (3) les `libelles_lus.pl` et `definitions_index.pl` des arbres avant et après
sont identiques ; (4) écarts dans les classes : 0 hors classe ; (5) **recoupement** : `requetes_index.pl`, `definitions_index.pl` et
`noms_joints_index.pl` de l'arbre `856b6773…` sont identiques à ceux de la base construite depuis le code de la tête ; `libelles_lus.pl` n'en
diffère que par la déclaration de l'analyseur.

Écarts : l'index passe de `45ac0701…` à `bd1d6852…`. **Une ligne** de `requetes_index.pl` change (`71A3`, anglais) : elle reçoit
`identite_non_etablie('GARDEN','GENESIS')` en gardant ses `distincts`, et reste `partielle`. Dans les sorties, seul `versions.base` change (17 lignes
et 2 manifestes) ; les récapitulatifs sont identiques.

Le lot a été refait après une correction de structure (`compiler/3` reste le point d'entrée d'une ligne), sous les mêmes classes : les sept
références produites sont identiques à l'octet à celles de la première production.

**Arbre de référence du lot, pour le refaire** : `arbre_apres_lot_dis.json` ; arbre résultant
`856b6773a140ccbfc3e7907ec8d050564e92b253`.

Le lot suivant partira de cet arbre « après » (`arbre_apres_lot_dis.json`).

**Neutralisation** (la seule) : ce que deux exécutions de la même version ne reproduisent pas. Les coûts mesurés (`couts_ms` de chaque ligne,
`couts_ms`, `duree_s` et `sha256_sortie` du manifeste, `chargement_ms` et `ms_par_document` du récapitulatif) et `versions.regles`
(l'empreinte SHA-256 des sources du noyau, dont `oedipamaas.pl` : elle change avec tout changement de ce fichier). Tout le reste (codes,
preuves, statuts, versions, ordre, erreurs) est comparé octet pour octet. La sortie d'erreur n'est pas comparée.
