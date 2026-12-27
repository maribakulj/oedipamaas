# Références de la commande en flux (tests/test_chaine_ci_flux.py, propriété (b))

Sorties de la **version de référence** (commit `c5f8ca7`, avant le passage de la commande au flux, **fusionné avec `c6745e4`**, main,
sans le flux, **puis augmenté du seul changement de F-5 (a), puis du seul changement du lot 1 (L11s), puis du seul changement du lot 2 (C15 à C19), puis du seul changement du lot 3 (C20 et C21), puis du seul changement du lot 1 de la campagne B (D2), puis du seul changement de la lecture indépendante du lot (UDPipe `--immediate`), puis du seul changement de l'étape 0 de la V1 (la règle d'usage 2 exige une définition compilée), puis du seul changement de la coordination de classe (un « et » exige ses termes)** : voir « Provenance ») de la commande publique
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
  fichiers de `ede42b4`.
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

**Provenance, dixième étape : la coordination de classe** (un « et » d'un libellé de classe exige ses termes ;
`docs/preuves/COORDINATION_DE_CLASSE.md` ; PR #142, branche `claude/project-thread-fg1g4c-coord-classes`, tête `730ef523f7be09667d5f5519710b4670ac685a98`, qui contient main `c85995ac`). La sortie de la
commande change légitimement avec ce lot : **la règle retire des codes ou en plafonne, elle n'en ajoute aucun**. Même procédure : classes gelées AVANT toute production
(`provenance_lot_coord/CLASSES_LOT_COORD.md`, sha256 `3802d546…`, sixième rédaction, gelée avant sa production ; la troisième
avait été gelée après le lancement de la sienne, son texte (commit `f270997f`) le dit) ;
l'arbre « après » de la neuvième étape (`6dd1c4fb…`, `arbre_apres_lot_etape0.json`, refait à l'identique), **augmenté du seul diff du lot**
(`provenance_lot_coord/lot_coord.diff` : `git diff c85995ac 730ef523f7be09667d5f5519710b4670ac685a98` restreint à `definitions.pl`, `necessaire_separee.pl`, `requetes_iconclass.pl` et `compiler_tout.pl` ;
ni docs, ni tests), appliqué en trois voies. `renforcement.pl` (F-28) et `typage/adaptateur_iconclass.pl` (R7) n'existent pas dans l'arbre de référence : leurs lignes ne
sont pas reprises. Chaque écart entre la résolution et le diff du lot est listé ligne par ligne dans `provenance_lot_coord/controle_hunks.txt` :

| fichier | provenance et déclarations |
|---|---|
| `oedipamaas/socle/definitions.pl` | diff du lot ; un conflit de contexte dans l'en-tête : les lignes de l'arbre de départ sont gardées, avec la seule phrase du lot (les lignes F-12 (a) de main, absentes ici, ne sont pas reprises) |
| `oedipamaas/socle/necessaire_separee.pl` | diff du lot, sans conflit ; identique, octet pour octet, à celui de la branche |
| `oedipamaas/socle/requetes_iconclass.pl` | diff du lot ; cinq conflits de contexte. (1) En-tête : le seul paragraphe de la coordination (celui de F-28 n'est pas repris). (2) `compiler/3` et (3) `compiler_sans_garde_l11s/3` : la coordination est séparée puis appliquée, **sans** `renforcement:controler_raisons/1`, retiré aussi de `compiler_sans_coordination/4`. (4) La décision de statut de l'arbre de départ (écrite en ligne ; `decision_de_statut/3` et `statut_apres_corrections/4` sont de F-28) est gardée ; le seul changement du lot y est reporté (`Raisons` -> `Raisons1`, cinq fois). (5) `compiler_avec_voisins/3` : `corriger_coordination/3`, sans `renforcement:controler_compilations/1` |
| `outils/requetes/compiler_tout.pl` | diff du lot ; deux conflits de contexte : l'import de `corriger_coordination/3` et son appel ; aucune ligne du lot non reprise |
| tous les autres fichiers, dont `oedipamaas/socle/oedipamaas.pl`, `sortie_noyau.pl` et `outils/preference/rangs_construction.pl` | inchangés |

Les commentaires d'en-tête repris du lot citent encore le contrôle F-28 (`renforcement:…`), qui n'existe pas ici : aucun appel.

Contrôles : (1) **périmètre** : seuls les quatre fichiers changent ; (2) **prédicats indéfinis** du code chargé : 56 -> 56, listes identiques ; la passe statique des
appels qualifiés (outil refait à cette étape, ses comptes ne se comparent pas à ceux des étapes précédentes) passe de 450 à 451 : `ressources:wolf/2` dans
`definitions.pl`, un module produit dans la base, chargé à l'exécution ; (3) **construction de la base** de la CI dans une copie de chacun des deux arbres ;
(4) l'arbre AVANT le lot, avec sa base, reproduit les sept références **octet pour octet** ; (5) l'écart est tout entier dans les classes (aucune violation) ; sur les 193
suffisantes changées de la base de la CI, `inclusion.pl` répond « oui » pour « la nouvelle implique l'ancienne » ; (6) **recoupement** : la base construite depuis
l'arbre complet de la branche (`730ef523f7be09667d5f5519710b4670ac685a98`) a un `libelles_lus.pl`, un `definitions_index.pl` et un `requetes_index.pl` identiques, octet pour octet, à ceux de
l'arbre « après ».

Écarts : l'index passe de `7abde957…` à `9e43dab7…`, avec **197 lignes** de `requetes_index.pl` modifiées sur 1 414, toutes de type `classe` (nécessaire et type
identiques, aucune raison retirée, une seule passe de `compilee` à `partielle`, aucune ne gagne `compilee`) ; `definitions_index.pl` : 194 définitions sur 1 409,
identiques à celles d'avant quand on les relit en union ; `libelles_lus.pl` inchangé. Dans les sorties : **116 codes retirés** (97 dans `descriptions_ci`, 14 dans
`avec_fautes`, 5 dans le mode texte), tous `conditionnel` et `exploratoire` ; **19 codes gardés changent** (statut inchangé) ; **aucun code ajouté ni déplacé** ;
`versions.base` change partout ; les manifestes ne changent que par elle et par `conditionnel` (490 -> 393 et 46 -> 32) ; les récapitulatifs sont identiques.

**`49L` et la liste des lignes touchées.** 21 des 197 lignes d'index n'apparaissent pas dans la mesure sur la base intégrale : leurs notations (`31F`, `42A`, `43A37`,
`43C`, `43C2`, `46B`, `46C29`, `49L`, `71E1`, `91B`, `92I`) y sont typées `scene` (tout déjà exigé) et sont typées `classe` sur les extraits. Une seule change
une sortie : `49L` en et fr (deux codes retirés) ; sur la base intégrale, sa requête exige déjà les deux termes.

**Les codes retirés, un libellé par ligne** (une ligne par code, avec le jugement, dans `provenance_lot_coord/changements.tsv`). La raison est la même pour tous : la
suffisante est passée de la disjonction à la conjonction des termes (note `renforcee(coordination_de_classe)`), et un terme exigé n'a pas de preuve dans le document.

| notation | langue | libellé | terme sans témoin | codes | documents |
|---|---|---|---|---:|---|
| `11F243` | en | « Mary and the unicorn » | Mary / Marie (la femme n'est pas nommée) | 1 | en-03 |
| `11F243` | fr | « Marie et la licorne » | Mary / Marie (la femme n'est pas nommée) | 1 | fr-02 |
| `11I4261` | fr | « Tétramorphe : figure humaine à quatre têtes différentes, celle d'un homme, d'un boeuf, d'un d'aigle et d'un lion » | aigle, lion ou bœuf selon le document | 6 | fr-01, fr-02, fr-03, fr-04, fr-05, fr-1 |
| `11P3` | en | « organization, functionaries and dignitaries in churches and in related institutions » | functionaries, dignitaries, institutions | 1 | en-02 |
| `11P31` | en | « organization, functionaries and dignitaries in Roman Catholic church; clergy in general » | functionaries, dignitaries | 1 | en-02 |
| `23K41` | fr | « octobre et ses 'travaux » | octobre | 1 | fr-01 |
| `24D1` | fr | « étoiles et constellations » | étoiles | 1 | fr-03 |
| `25G4` | en | « plants and herbs » | herbs | 1 | en-05 |
| `31A25` | en | « postures and gestures of arms and hands » | gestes des bras | 1 | en-05 |
| `31A25` | fr | « positions et gestes des bras et des mains » | gestes des bras | 3 | fr-02, fr-04, fr-05 |
| `31A251` | en | « postures and gestures of arms and hands in general » | gestures of arms | 1 | en-05 |
| `31A252` | fr | « positions et gestes corrélés des bras et des mains » | gestes corrélés des bras | 3 | fr-02, fr-04, fr-05 |
| `31A255` | fr | « positions et gestes des mains et des doigts » | gestes des mains et des doigts | 2 | fr-02, fr-05 |
| `31A2554` | fr | « positions et gestes du pouce et des autres doigts » | gestes du pouce et des doigts | 2 | fr-02, fr-05 |
| `31A2556` | fr | « positions et gestes de l'index et du médius » | gestes de l'index et du médius | 2 | fr-02, fr-05 |
| `31A28` | fr | « l'homme et son ombre » | ombre | 6 | fr-01, fr-02, fr-03, fr-04, fr-05, fr-1 |
| `31D82` | en | « the individual and his name » | name / nom (un nom propre dans le texte n'est pas le thème « le nom ») | 8 | en-01, en-02, en-03, en-04, en-05, ok-1, ok-2, texte |
| `31D82` | fr | « l'individu et son nom » | name / nom (un nom propre dans le texte n'est pas le thème « le nom ») | 6 | fr-01, fr-02, fr-03, fr-04, fr-05, fr-1 |
| `32B3` | en | « peoples and nationalities » | nationalities | 1 | en-03 |
| `32B383` | en | « persons of Spanish and indigenous South-American ancestry » | Spanish and indigenous South-American ancestry | 8 | en-01, en-02, en-03, en-04, en-05, ok-1, ok-2, texte |
| `34B121` | en | « cat and mouse » | mouse | 5 | en-01, en-02, ok-1, ok-2, texte |
| `34F` | en | « man and animal » | man / homme ou animal | 7 | en-01, en-02, en-04, en-05, ok-1, ok-2, texte |
| `34F` | fr | « l'homme et l'animal » | man / homme ou animal | 1 | fr-02 |
| `41A7` | en | « furniture and household effects » | household effects | 2 | en-01, en-02 |
| `42B7412` | fr | « père et fille » | père | 1 | fr-02 |
| `42B742` | en | « mother and child , woman and child » | child / enfant (dans les deux coordinations) | 1 | en-03 |
| `42B742` | fr | « mère et enfant, femme et enfant » | child / enfant (dans les deux coordinations) | 1 | fr-02 |
| `42B7422` | fr | « mère et fille » | mère | 1 | fr-02 |
| `42F32` | fr | « ustensiles et instruments » | ustensiles | 1 | fr-05 |
| `43A3744` | en | « lions and tigers » | tiger / tigre | 5 | en-01, en-02, ok-1, ok-2, texte |
| `43A3744` | fr | « lions et tigres » | tiger / tigre | 2 | fr-01, fr-1 |
| `43C8` | en | « grounds, fields and accomodations for sports, games and physical performances » | grounds, fields, accommodations, et games ou performances (aucune des deux coordinations) | 2 | en-02, en-03 |
| `44B127` | en | « ruler and his subjects » | ruler | 1 | en-02 |
| `44B15` | fr | « la famille du souverain et sa cour » | famille du souverain | 1 | fr-02 |
| `44C` | fr | « le citoyen et ses droits » | citoyen | 1 | fr-02 |
| `44F6` | fr | « l'ancien gouvernement et ses partisans » | ancien gouvernement | 1 | fr-04 |
| `45C` | en | « equipment and supply » | supply | 1 | en-04 |
| `45C2` | en | « military clothing and other equipment » | military clothing | 1 | en-04 |
| `45E` | en | « communication and transport » | transport | 1 | en-02 |
| `45E` | fr | « communication et transport » | transport | 1 | fr-01 |
| `45M2` | fr | « soldats et civils » | civils (aucune scène de guerre) | 1 | fr-03 |
| `46C2712` | en | « discipline and punishment » | punishment | 1 | en-02 |
| `47D` | fr | « machines, parties de machines; instruments et appareils » | instruments | 1 | fr-01 |
| `47G6` | fr | « instruments et machines » | machines | 1 | fr-05 |
| `48A` | fr | « l'art et le public; styles et décorations » | art, public, décorations | 1 | fr-01 |
| `48C81` | en | « the stage and its equipment » | stage / équipement | 1 | en-04 |
| `48C81` | fr | « la scène et son installation » | stage / équipement | 1 | fr-05 |
| `49E` | fr | « science et technologie » | technologie | 4 | fr-01, fr-02, fr-03, fr-05 |
| `49L` | en | « writing and letters » | letters / lettres | 1 | en-02 |
| `49L` | fr | « écriture et lettres » | letters / lettres | 1 | fr-01 |
| `61A` | en | « historical events and situations » | historical events / événements historiques | 1 | en-03 |
| `61A` | fr | « événements et situations historiques » | historical events / événements historiques | 1 | fr-03 |
| `71E113` | en | « Moses and his people; the flight to Midian » | Moses | 1 | en-03 |
| `73F2131` | en | « Cornelius the Centurion and the angel » | Cornelius / Corneille | 2 | en-02, en-04 |
| `73F2131` | fr | « Corneille, le centurion et l'ange » | Cornelius / Corneille | 2 | fr-01, fr-03 |
| `92D221` | fr | « Eunomia, personnification de la loi et de l'ordre » | loi | 1 | fr-05 |
| `98A` | en | « events and situations from classical history » | situations from classical history | 2 | en-02, en-03 |

**Lecture des retraits (jugement à la main sur les textes des extraits, non une mesure).** 109 codes : un terme du libellé n'a pas de témoin dans le texte
(dont trois qu'un indexeur suivant la convention d'union d'Iconclass pourrait garder : `41A7` en en-01 et en-02, `49L` en en-02 ; c'est le coût de la décision Q-A).
**6 codes `34F` en (`man and animal` ; en-01, en-02, en-04, en-05, ok-2, texte) : le texte atteste un homme et un animal, mais les connaissances ne donnent pas le
type « man » à hermit, Saint Jerome, Saint George ni shepherd.** La limite est celle des connaissances, que l'union masquait (le code venait du seul animal) ; elle
n'est pas corrigée ici. 1 code `34F` fr (fr-02, « femme … licorne ») reste à juger : la licorne n'a pas le type « animal ».

**Les codes gardés qui changent** : la ligne d'index a changé. Sur `73D68`, seule la raison s'ajoute (la suffisante ne change pas) ; sur `34F` fr, `47D` fr, `43A425` fr et
`48B22` fr, les preuves, et pour certains documents les hypothèses et la qualification, suivent la suffisante renforcée. Les six lignes
`42B741` fr sont les codes qui reviennent sous A21 (ci-dessous).

| notation | document | raisons ajoutées à la ligne d'index | champs du code qui changent |
|---|---|---|---|
| `73D68` (en) | en-02 | `[coordination_non_analysee]` | compilation.raisons, raisons_non_etablissement |
| `73D68` (en) | en-03 | `[coordination_non_analysee]` | compilation.raisons, raisons_non_etablissement |
| `34F` (fr) | fr-01 | `[renforcee(coordination_de_classe)]` | compilation.raisons, hypotheses, qualification.connaissances_non_attestees, raisons_non_etablissement, satisfaction.preuves |
| `73D68` (fr) | fr-01 | `[coordination_non_analysee]` | compilation.raisons, raisons_non_etablissement |
| `43A425` (fr) | fr-02 | `[renforcee(coordination_de_classe),coordination_incomplete,divergence_des_langues]` | compilation.raisons, raisons_non_etablissement, satisfaction.preuves |
| `48B22` (fr) | fr-02 | `[renforcee(coordination_de_classe),coordination_incomplete]` | compilation.raisons, raisons_non_etablissement, satisfaction.preuves |
| `34F` (fr) | fr-03 | `[renforcee(coordination_de_classe)]` | compilation.raisons, hypotheses, qualification.connaissances_non_attestees, raisons_non_etablissement, satisfaction.preuves |
| `73D68` (fr) | fr-03 | `[coordination_non_analysee]` | compilation.raisons, raisons_non_etablissement |
| `34F` (fr) | fr-04 | `[renforcee(coordination_de_classe)]` | compilation.raisons, raisons_non_etablissement, satisfaction.preuves |
| `34F` (fr) | fr-05 | `[renforcee(coordination_de_classe)]` | compilation.raisons, raisons_non_etablissement, satisfaction.preuves |
| `43A425` (fr) | fr-05 | `[renforcee(coordination_de_classe),coordination_incomplete,divergence_des_langues]` | compilation.raisons, raisons_non_etablissement, satisfaction.preuves |
| `47D` (fr) | fr-05 | `[renforcee(coordination_de_classe),coordination_incomplete,divergence_des_langues]` | compilation.raisons, raisons_non_etablissement, satisfaction.preuves |
| `34F` (fr) | fr-1 | `[renforcee(coordination_de_classe)]` | compilation.raisons, hypotheses, qualification.connaissances_non_attestees, raisons_non_etablissement, satisfaction.preuves |
| `42B741` (fr) | fr-01 | `[coordination_portee_comitative]` | compilation.raisons, raisons_non_etablissement |
| `42B741` (fr) | fr-02 | `[coordination_portee_comitative]` | compilation.raisons, raisons_non_etablissement |
| `42B741` (fr) | fr-03 | `[coordination_portee_comitative]` | compilation.raisons, raisons_non_etablissement |
| `42B741` (fr) | fr-04 | `[coordination_portee_comitative]` | compilation.raisons, raisons_non_etablissement |
| `42B741` (fr) | fr-05 | `[coordination_portee_comitative]` | compilation.raisons, raisons_non_etablissement |
| `42B741` (fr) | fr-1 | `[coordination_portee_comitative]` | compilation.raisons, raisons_non_etablissement |

**A16 (juxtaposition de coordinations) : ce qui change par rapport à la première rédaction de cette étape.** Douze lignes d'index des extraits
diffèrent (`42B741` en, `42B742`, `43A425`, `43C8`, `48A`, `48B22`, `71E113` fr). Dans les sorties, **trois codes seulement** changent : retirés alors,
gardés maintenant (`provenance_lot_coord/contre_premiere_etape10.tsv`). Aucun autre code, aucun document, aucune raison ne diffère.

- `43A425` fr (fr-02, fr-05), « décoration et illumination des rues, places, etc. » : **mauvaise lecture**. La règle telle qu'elle est écrite (un seul
  coordinateur qui n'est pas devant le dernier terme) fait de `places` une alternative de tout le reste, alors que c'est un complément de
  l'illumination ; la preuve prend « jardin » puis « aile » pour une place (sens de WOLF). Exploratoire, `conditionnel`. À arbitrer.
- `48B22` fr (fr-02), « l'artiste et sa famille, ses parents, etc. » : « ses parents » est lu comme une alternative ; la preuve prend « femme » pour
  « parent ».

**A18 (comitatif) et A19 (lecture distribuée) : ce qui change par rapport à la rédaction avec A16.** **Aucun code** : les mêmes 122 codes sont retirés et les mêmes
13 changent ; dans les sorties et les manifestes, seul `versions.base` diffère. 59 lignes d'index des extraits diffèrent (33 `fr`, 26 `en`, toutes `classe`) : une
par A18 (`42B741` fr, dont les six retraits gardent leur cause : « enfant » n'a pas de témoin), les autres par A19 ; `31A254` (en et fr) perd
`divergence_des_langues`.

**A20 b) et A21 : ce qui change par rapport à la rédaction avec A18 et A19.** Dans les sorties, **six codes reviennent** (`42B741` fr :
`descriptions_ci` fr-01 à fr-05, `avec_fautes` fr-1) et rien d'autre ne change, hors `versions.base`
(`provenance_lot_coord/contre_troisieme_etape10.tsv`). Règle : A21, le libellé porte « avec » et une coordination, abstention
`coordination_portee_comitative`, union. **Défavorable** : ces six codes reposent sur la seule alternative « homme » de l'union ; « enfant »,
que toute lecture du libellé exige, n'a pas de témoin, et la troisième rédaction jugeait leur retrait conforme. 11 lignes d'index des extraits
diffèrent : `31A254` fr et `42B741` fr reçoivent l'abstention (A21) ; `32B382` en, `45C2` en, `46A23` fr, `46A6` fr, `71A` en et fr, `71A3212` fr et
`92I` en perdent un partage (A20 b) ; `31A254` en ne change que de raisons (C9).

**A22 : ce qui change par rapport à la rédaction avec A20 b) et A21.** **Aucun code, aucun document** : les mêmes 116 codes sont retirés et les mêmes 19
changent ; dans les sorties et les manifestes, seul `versions.base` diffère (`provenance_lot_coord/contre_quatrieme_etape10.tsv`, vide). Les classes sont
réécrites (cinquième rédaction, avec A22) et gelées avant la production. Neuf lignes d'index des extraits diffèrent de la rédaction précédente :
`31A254` fr perd l'abstention comitative (A22, D1 : aucune virgule ni point-virgule libre après « avec ») et reçoit la règle, puis `partage_non_distribue`
(D2) ; sa définition change aussi (194 au lieu de 193). `32B382` en, `45C2` en, `46A23` fr, `46A6` fr, `71A` en et fr, `71A3212` fr et `92I` en reçoivent
la seule raison `partage_non_distribue` (D2), sur un partage qu'A20 b) bloquait déjà. **Défavorable** : les six codes `42B741` fr restent établis par la
seule alternative « homme » (abstention maintenue : la virgule libre suit « avec ») ; `45C2` en reste retiré (« military clothing » sans témoin) et dit
maintenant le partage bloqué.

**Correctif d'A22 C2 : ce qui change par rapport à la rédaction avec A22.** La condition distribuée est posée sur le terme de chaque
alternative (preuve § 1) : elle ne l'était pas quand un mot du dépendant était repris dans le segment d'une alternative, ni quand le terme
portait lui-même le dépendant. Sur les extraits, **rien ne change** : `libelles_lus.pl`, `definitions_index.pl` et `requetes_index.pl` de la
base de la CI sont identiques, octet pour octet, à ceux de la rédaction précédente, et les sept références aussi
(`provenance_lot_coord/contre_cinquieme_etape10.tsv`, vide). Les classes sont réécrites (sixième rédaction, S9) et gelées avant la
production. Seuls changent la provenance (diff du lot, `requetes_iconclass.pl` résolu, contrôle des écarts, arbre de référence) et la tête
citée. Sur la base intégrale, cinq lignes diffèrent, toutes `partielle` : `11Q624` en, `31E113` en et fr, `33C89` en, `73C7454` fr.

**Arbre de référence du lot, pour le refaire** : `arbre_apres_lot_coord.json` (l'arbre de la neuvième étape, avec les quatre fichiers du lot) ; arbre résultant
`ce8cbca5749f517535497d0522bbb08d3da229cf`.

Le lot suivant partira de cet arbre « après » (`arbre_apres_lot_coord.json`).

**Neutralisation** (la seule) : ce que deux exécutions de la même version ne reproduisent pas. Les coûts mesurés (`couts_ms` de chaque ligne,
`couts_ms`, `duree_s` et `sha256_sortie` du manifeste, `chargement_ms` et `ms_par_document` du récapitulatif) et `versions.regles`
(l'empreinte SHA-256 des sources du noyau, dont `oedipamaas.pl` : elle change avec tout changement de ce fichier). Tout le reste (codes,
preuves, statuts, versions, ordre, erreurs) est comparé octet pour octet. La sortie d'erreur n'est pas comparée.
