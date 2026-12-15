# Références de la commande en flux (tests/test_chaine_ci_flux.py, propriété (b))

Sorties de la **version de référence** (commit `c5f8ca7`, avant le passage de la commande au flux) de la commande publique
(`oedipamaas/socle/commande.pl`, réglages par défaut) sur les extraits redistribuables de la CI :

| fichier | entrée | contenu |
|---|---|---|
| `sortie_reference_descriptions_ci.jsonl.gz` | `tests/donnees_ci/textes/descriptions.jsonl` (10 documents, fr et en) | la sortie JSONL |
| `sortie_reference_avec_fautes.jsonl.gz` | `tests/donnees_flux/entree_avec_fautes.jsonl` (6 documents dont 3 erreurs d'entrée et une ligne vide) | la sortie JSONL |
| `sortie_reference_texte.jsonl.gz` | `--texte "A hermit prays beside a sleeping lion." --langue en` | la ligne de la sortie standard |
| `manifeste_reference_*.json`, `recapitulatif_reference_*.json` | les mêmes lots | le manifeste du lot et le récapitulatif de la sortie standard |

**Production** : `produire_attendu.py` (voir son en-tête), lancé dans une extraction de `c5f8ca7` avec la base de la CI construite
par `outils/ci/construire_base_ci.sh`. Ce sont des références : elles ne se régénèrent jamais d'après la sortie du moteur à tester.

**Neutralisation** (la seule) : ce que deux exécutions de la même version ne reproduisent pas. Les coûts mesurés (`couts_ms` de chaque ligne,
`couts_ms`, `duree_s` et `sha256_sortie` du manifeste, `chargement_ms` et `ms_par_document` du récapitulatif) et `versions.regles`
(l'empreinte SHA-256 des sources du noyau, dont `oedipamaas.pl` : elle change avec tout changement de ce fichier). Tout le reste (codes,
preuves, statuts, versions, ordre, erreurs) est comparé octet pour octet. La sortie d'erreur n'est pas comparée.
