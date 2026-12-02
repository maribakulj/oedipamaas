# Notice des fichiers de `outils/ressources/jugements/`

Ces fichiers sont des **jugements d'un annotateur-agent, un seul, le 28/11/2026**. Ce ne sont pas des validations. Le jugement (cote, classe, sens utile) est original ; seules les clés (lemme, expression, identifiant de synset) viennent de tiers. Source de ce classement : audit des licences du 29/11/2026 (`INVENTAIRE_29_11.md`, § 4.2, J1 à J4 ; `RAPPORT.md`), hors dépôt.

Le dépôt ne contient **aucune ressource tierce copiée** : ni WOLF, ni WoNeF, ni DBnary, ni AAT, ni liste d'autorités Joconde. Ce que l'audit a jugé non clairement redistribuable est remplacé par des cotes indexées, des identifiants et un script de reconstitution (`../reconstitution.py`).

| Fichier | Contenu | Source et licence des éléments repris | Redistribution |
|---|---|---|---|
| `alignements_cotes.tsv` | 629 cotes O / ~ / X, indexées par le **rang** de la fiche que produit `echantillon.py tirer` (graine 20261128) et par l'empreinte SHA-256 de « lemme\|catégorie\|synset » | **aucun contenu tiers** : ni lemme, ni synset, ni couple. Les couples jugés viennent de WOLF (CeCILL-C), de WoNeF (licence en litige), de DBnary (CC BY-SA 4.0) et de l'AAT (ODC-By 1.0) ; ils ne sont pas redistribués | les cotes sont le jugement de l'agent (licence du projet, non encore choisie) |
| `contexte.tsv` | 30 sens utiles en contexte (n, lemme, synsets WordNet 3.0, ressources patrimoniales, commentaire) | identifiants de synsets de **WordNet 3.0** (voir plus bas) ; lemmes et fragments de **notices de la base Joconde** (voir plus bas) ; mots isolés proposés par WOLF ou WoNeF cités en commentaire (« critique », « mode d'emploi ») ; **les 8 libellés de listes d'autorités Joconde et leurs libellés parents** cités en commentaire sont remplacés par `{{thNNN:concept}}` (liste Opentheso et concept) | identifiants et fragments : oui, avec les mentions ci-dessous. Listes : aucun libellé repris (licence en litige, voir plus bas) |
| `absents_wolf.tsv` | 40 lemmes absents de WOLF, avec catégorie et classe M / L / F / E | mots des **notices de la base Joconde** ; l'information « le lemme n'est pas dans WOLF » ; aucun contenu de WOLF | oui, avec les mentions ci-dessous |
| `joconde_expressions.tsv` | 159 expressions polylexicales candidates (160 candidats, une ligne de moins dans le fichier) et leur type T / N / C / A | expressions extraites **des notices** par motif « nom-adjectif », « nom-préposition-nom » (Stanza) ; les listes d'autorités ne servent pas à choisir les candidats | oui, avec les mentions ci-dessous |
| `empreintes_ressources.json` | SHA-256 des ressources sources, des fichiers intermédiaires de la mesure et des deux tableaux complets | empreintes seulement | oui |

## Mentions

**Notices de la base Joconde** (`contexte.tsv`, `absents_wolf.tsv`, `joconde_expressions.tsv`) : « notices de la base Joconde, ministère de la Culture, via POP, export du 24/11/2026, Licence ouverte 2.0 ». Licence ouverte / Open Licence version 2.0 (fiche data.gouv.fr « Collections des musées de France : base Joconde », mise à jour le 25/11/2026). L'attribution demandée par la licence : nom du concédant (ministère de la Culture) et date de dernière mise à jour. Les images et les droits de tiers sont hors licence et ne sont pas repris.

**WOLF** (`absents_wolf.tsv` : information « absent de WOLF » ; `contexte.tsv` : la forme isolée « critique » citée en commentaire) : WOLF (Wordnet Libre du Français), OMW 1.4, `fra` ; en-tête du fichier source : « # WOLF (Wordnet Libre du Français) fra http://alpage.inria.fr/~sagot/wolf-en.html CeCILL-C ». Licence **CeCILL-C**. Le dépôt ne contient aucune donnée de WOLF ; une version modifiée de WOLF resterait sous CeCILL-C, avec notice des modifications.

**WoNeF** (`contexte.tsv` : la forme isolée « mode d'emploi » citée en commentaire) : licence en litige (voir plus bas) ; une citation isolée, non une reprise de données.

**WordNet 3.0** (identifiants de synsets de `contexte.tsv`) : WordNet 3.0 Copyright 2006 by Princeton University. All rights reserved. Licence de Princeton : usage, copie, modification et distribution « for any purpose and without fee or royalty », sous réserve de conserver la notice et la non-garantie. Le texte intégral est dans `LICENSE` du paquet WordNet 3.0 ; il n'est pas copié ici. Le nom de Princeton n'est pas utilisé à des fins de publicité. Aucune glose n'est reprise.

## Ce qui n'est pas redistribué, et pourquoi

- **Couples (lemme, synset) de `alignements.tsv`** (fichier remplacé) : 254 couples proposés par WOLF (CeCILL-C), 271 par **WoNeF 0.1 (licence en litige : CC BY-SA 3.0 FR sur le site, CC-BY-SA sans version dans TALN 2013, LGPL-LR dans GWC 2014 ; demande aux auteurs en cours)**, 462 par DBnary (CC BY-SA 4.0) et 54 par l'AAT (ODC-By 1.0). Le fichier mélangeait ces couches ; il est remplacé par `alignements_cotes.tsv`.
- **Libellés des listes d'autorités Joconde** : les 16 listes (Opentheso, th284 à th306) déclarent, pour 13 d'entre elles, `dcterms:rights "CC-BY-SA"` (champ libre, sans version), alors que la page du ministère de la Culture annonce la Licence ouverte. La contradiction n'est pas tranchée ; une demande est en cours. Tant qu'elle dure, aucune liste ni partie de liste n'est redistribuée : seuls les identifiants sont gardés.

## Reconstituer les tableaux complets (en local)

```
python3 -I outils/ressources/reconstitution.py sources       # ressources locales contre empreintes_ressources.json
python3 -I outils/ressources/reconstitution.py alignements   # regénère lexiques, types et fiche depuis /home/user/donnees/ressources/,
                                                              # recompose les 629 jugements et vérifie leur empreinte
python3 -I outils/ressources/reconstitution.py contexte      # rétablit les 8 libellés depuis les listes locales et vérifie l'empreinte
python3 -I outils/ressources/reconstitution.py tout
```

Les tableaux complets sont écrits sous `/home/user/donnees/reconstitution_jugements/`, jamais dans le dépôt.
