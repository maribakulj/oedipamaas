# Références de la commande en flux (tests/test_chaine_ci_flux.py, propriété (b))

Sorties de la **version de référence** (commit `c5f8ca7`, avant le passage de la commande au flux, **fusionné avec `c6745e4`**, main,
sans le flux, **puis augmenté du seul changement de F-5 (a), puis du seul changement du lot 1 (L11s), puis du seul changement du lot 2 (C15 à C19)** : voir « Provenance ») de la commande publique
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

**Neutralisation** (la seule) : ce que deux exécutions de la même version ne reproduisent pas. Les coûts mesurés (`couts_ms` de chaque ligne,
`couts_ms`, `duree_s` et `sha256_sortie` du manifeste, `chargement_ms` et `ms_par_document` du récapitulatif) et `versions.regles`
(l'empreinte SHA-256 des sources du noyau, dont `oedipamaas.pl` : elle change avec tout changement de ce fichier). Tout le reste (codes,
preuves, statuts, versions, ordre, erreurs) est comparé octet pour octet. La sortie d'erreur n'est pas comparée.
