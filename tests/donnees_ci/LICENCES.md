# Licences des extraits de `tests/donnees_ci/`

Le dépôt est sous licence MIT (`LICENSE` à sa racine). **Ce dossier n'est pas sous MIT** : chaque extrait garde la licence
de la ressource dont il est tiré, dite dans le `LICENCES.md` de son dossier. Un extrait est une copie modifiée (un sous-ensemble)
de la ressource ; il n'a de valeur que pour tester la chaîne, jamais pour juger des connaissances.

| Dossier | Ressource | Licence | Ce qu'elle demande |
|---|---|---|---|
| `iconclass/` | Iconclass (`iconclass/data`, commit `0595358b0e6e1635f254124ca37db49091102614`) | CC0 1.0 | rien ; la source est citée |
| `wordnet/` | WordNet 3.0, Princeton University | licence de Princeton (`wordnet/LICENSE`) | la notice et la non-garantie sur toutes les copies : jointes, et gardées dans l'en-tête de `wordnet/dict/data.*` |
| `wolf/` | WOLF, Wordnet Libre du Français (OMW 1.4, `fra`) | CeCILL-C (`wolf/LICENSE`) | la licence jointe ; une version modifiée reste sous CeCILL-C, avec la notice des modifications (`wolf/LICENCES.md`) |
| `dbnary/` | DBnary, extraction du Wiktionnaire français | CC BY-SA 4.0 | l'attribution et le partage à l'identique : l'extrait reste sous CC BY-SA 4.0 |
| `aat/` | Art & Architecture Thesaurus (AAT), Getty | ODC-By 1.0 | l'attribution (chaque concept porte son triplet `dcterms:license`) |
| `textes/` | dix descriptions écrites pour ce jeu | CC0 1.0 | rien |

`MANIFESTE.json` donne les empreintes SHA-256 des sources lues et de chaque extrait, et les paramètres de l'extraction.
`outils/ci/extraire_donnees_ci.py` les reproduit à l'octet près à partir des ressources intégrales.

## Ce qui n'est PAS ici, et ne doit pas y venir

- WoNeF (licence en litige : site, TALN 2013 et GWC 2014 disent trois choses différentes) ;
- les listes d'autorités de Joconde (Licence ouverte ou CC-BY-SA : en litige) ;
- le fichier des liens morphosémantiques de WordNet (`morphosemantic-links.xls`, Princeton) : sa licence n'est pas vérifiée ;
  la base de la CI est compilée sans ces liens (`compiler_ressources.py --sans-morphosemantique`) ;
- les modèles d'UDPipe (CC BY-NC-SA 4.0, non commerciale) : la CI les télécharge depuis LINDAT, avec contrôle d'empreinte
  (`.github/workflows/tests.yml`), et ne les stocke dans aucun dépôt ;
- les notices de la base Joconde (Licence ouverte 2.0) : aucune n'est utilisée ici, les textes sont écrits pour le jeu ;
- tout texte, toute référence et tout jeu des bancs ou de la qualification indépendante.

`tests/test_donnees_ci.py` contrôle ces règles (taille, licences jointes, absence des ressources ci-dessus).
