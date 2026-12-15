# Références de la commande en flux (tests/test_chaine_ci_flux.py, propriété (b))

Sorties de la **version de référence** (commit `c5f8ca7`, avant le passage de la commande au flux, **fusionné avec `c6745e4`**, main,
sans le flux : voir « Provenance ») de la commande publique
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

**Neutralisation** (la seule) : ce que deux exécutions de la même version ne reproduisent pas. Les coûts mesurés (`couts_ms` de chaque ligne,
`couts_ms`, `duree_s` et `sha256_sortie` du manifeste, `chargement_ms` et `ms_par_document` du récapitulatif) et `versions.regles`
(l'empreinte SHA-256 des sources du noyau, dont `oedipamaas.pl` : elle change avec tout changement de ce fichier). Tout le reste (codes,
preuves, statuts, versions, ordre, erreurs) est comparé octet pour octet. La sortie d'erreur n'est pas comparée.
