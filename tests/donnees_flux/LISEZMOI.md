# Références de la commande en flux (tests/test_chaine_ci_flux.py, propriété (b))

Sorties de la **version de référence** (commit `c5f8ca7`, avant le passage de la commande au flux, **fusionné avec `c6745e4`**, main,
sans le flux, **puis augmenté du seul changement de F-5 (a)** : voir « Provenance ») de la commande publique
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

**Neutralisation** (la seule) : ce que deux exécutions de la même version ne reproduisent pas. Les coûts mesurés (`couts_ms` de chaque ligne,
`couts_ms`, `duree_s` et `sha256_sortie` du manifeste, `chargement_ms` et `ms_par_document` du récapitulatif) et `versions.regles`
(l'empreinte SHA-256 des sources du noyau, dont `oedipamaas.pl` : elle change avec tout changement de ce fichier). Tout le reste (codes,
preuves, statuts, versions, ordre, erreurs) est comparé octet pour octet. La sortie d'erreur n'est pas comparée.
