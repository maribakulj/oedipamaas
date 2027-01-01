# oedipamaas

Moteur iconographique : lit des textes écrits sur des œuvres (cartels, notices, catalogues, textes savants,
descriptions visuelles), en français et en anglais, et en tire des codes [Iconclass](https://iconclass.org), chacun
avec sa preuve. Hors ligne, sans LLM, la précision d'abord.

**État** (26 décembre 2026) : en construction. Le moteur est le noyau 0.4, **non qualifié pour la production** : aucune
famille de constructions n'est justifiée, si bien qu'aucun code n'est certifié. Les codes rendus sont des propositions
avec leurs preuves et leurs hypothèses, pas des annotations validées. Références : [CAHIER_DES_CHARGES.md](CAHIER_DES_CHARGES.md),
[docs/FONDEMENTS.md](docs/FONDEMENTS.md), [docs/REGISTRE_DECISIONS.md](docs/REGISTRE_DECISIONS.md), mesures dans
[docs/mesures/](docs/mesures/). Ce qui est historique est listé dans [docs/HISTORIQUE.md](docs/HISTORIQUE.md).

## Prise en main du moteur actuel

Le moteur est un programme Prolog autonome. Il lui faut :
- SWI-Prolog 11, UDPipe 1 et ses modèles français et anglais (`OEDIPAMAAS_UDPIPE`, `OEDIPAMAAS_MODELES`) ;
- une **base compilée** (Iconclass, WordNet, libellés lus, définitions, requêtes) : [docs/INSTALLATION.md](docs/INSTALLATION.md),
  « Base compilée » et « La chaîne de la base » ;
- un **K**, la base de connaissances lexicales du noyau, compilé par `oedipamaas/k/construire.pl`.

Toutes les commandes se lancent depuis la racine du dépôt, avec une locale UTF-8 (par exemple `export LANG=C.UTF-8`).
Sans elle, SWI-Prolog s'arrête sur un argument accentué (« current locale cannot represent argv »).

### Le bon K

Sans l'option `--k`, la commande emploie le **K historique** (WordNet et WOLF par un adaptateur, sans convention). Ce
n'est pas le K de production. Celui-ci se construit depuis `oedipamaas/k/configs/iconclass_04.pl` (passe 1), et
`iconclass_04_marque.pl` pour le mode exploratoire (passe 2). On copie la configuration avec son fichier
`jugements_complet.pl`. On y remplace chaque chemin de `/home/user/donnees` par celui des ressources locales :
`chemins_ressource`, `empreinte_declaree`, `graines_fichier`, `wordnet_fichier`, `wordnet_autres_fichiers`,
`wolf_fichier`, `dbnary_dossier` et `aat_zip`. Les ressources doivent être celles que déclare la configuration, aux
empreintes déclarées, sinon le K est refusé (INV-R2). **Limite : les graines.** La configuration déclare un fichier de
graines précis (`graines.pl`, empreinte `483720be…`, 61 598 graines), tiré d'une base du 07/12. Ce fichier n'est pas dans
le dépôt. `outils/k/graines_iconclass.pl` lancé sur une base actuelle en donne un autre (65 460 graines), que la
validation refuse. Le K de production ne se reconstruit donc qu'avec ce fichier archivé, conservé dans les archives du
projet. Sans lui, il n'est pas reconstructible depuis une base actuelle. Pour l'AAT, la configuration du dépôt déclare `explicit.zip`, que le Getty ne sert plus. Le K de production a été
construit avec une extraction du Getty du 17/12 (`explicit_getty202612.zip`), elle aussi archivée par le projet. Le
`k.pl` inscrit l'empreinte de la configuration lue. Changer un chemin change donc ses octets : seules les configurations
archivées avec le K de production le redonnent à l'identique. Puis :

```sh
swipl --stack-limit=3g oedipamaas/k/construire.pl --reserver-pile --config CONFIGS/iconclass_04.pl --sortie K1
```

Le dossier `K1` contient `k.pl` et `manifeste.pl`. Comptez une douzaine de minutes. La
règle employée (`pivot_sens_a_sens_0_2_2`) et la raison des deux passes sont dans
[docs/PIVOT_SENS_A_SENS.md](docs/PIVOT_SENS_A_SENS.md), § 4.

### Un texte

```sh
swipl oedipamaas/socle/commande.pl --base BASE --k K1 --genre description --langue fr \
      --texte "Saint Jérôme lit dans son étude."
```

La ligne JSON de sortie va sur la sortie standard.

### Un lot : le mode opérationnel

```sh
swipl oedipamaas/socle/commande.pl --base BASE --k K1 --entree documents.jsonl --sortie S1.jsonl
```

`documents.jsonl` contient un document JSON par ligne, par exemple `{"id": "d1", "texte": "…", "langue": "fr", "genre": "notice"}`.
La commande écrit `S1.jsonl` et `S1.manifeste.json`. C'est le **mode opérationnel**, le mode par défaut : la passe 1 seule.

### Le mode exploratoire : deux passes et une fusion

```sh
swipl oedipamaas/socle/commande.pl --base BASE --k K2 --entree documents.jsonl --sortie S2.jsonl
swipl outils/sortie/fusion_rangs.pl --passe1 S1.jsonl --k1 K1 --passe2 S2.jsonl --k2 K2 --sortie F.jsonl --rapport R.json
```

`K2` est le K construit depuis `iconclass_04_marque.pl`. La fusion range en **second rang** les codes que seule la passe 2
trouve. Un code de second rang n'est jamais certifié ni classé `appui_lexical_direct`. Ce mode coûte environ quatre fois
le mode opérationnel. Le détail est dans [docs/USAGES_SORTIE.md](docs/USAGES_SORTIE.md), § 3 bis.

### Lire la sortie (protocole 1.8)

Chaque ligne est un document. Ses champs principaux sont décrits dans [docs/INTEGRATION_NOYAU.md](docs/INTEGRATION_NOYAU.md), § 3 :
- `erreur`, `complet` et `interruption` : un document peut être interrompu par le délai (30 s par défaut) ; il
  garde alors ce qu'il a calculé. Au-delà de la garde dure (2 × délai + 5 000 ms), il est en erreur `delai_depasse`,
  sans aucun code ;
- `codes[]` : `notation`, `exploitabilite` (exploitable ou non, et pourquoi), `hypotheses`, `raisons_non_etablissement`,
  `compilation.statut` (la définition du libellé est-elle compilée en entier ?), `satisfaction.preuves[]` (le terme de
  preuve, l'avis du vérificateur) ;
- `codes[].usage` : `classe` (`certifie`, `appui_lexical_direct`, `exploratoire` ou `hors_usage`), `appui_lexical`,
  `raison` et `rang` (1 ou 2). Quand `raison` dit « par défaut », aucune preuve acceptée n'a de lien lexical : c'est
  une preuve par nom propre, par alias ou par égalité. L'inverse n'est pas garanti : d'autres codes sans lien lexical
  ne portent pas cette mention ;
- `lecture` : le genre effectif, l'ancrage et le mode strict ;
- `versions` : le moteur, la base, le K, les règles, les réglages et `second_rang`.

**`versions.second_rang`** dit ce qui a été calculé :
- `"non_calcule"` : le mode opérationnel. Le second rang n'a pas été cherché. Cela ne veut pas dire qu'aucun code de
  second rang n'existe ;
- `"calcule"` : un document fusionné qui a reçu son second rang ;
- `"interrompu"` : un document fusionné resté sans second rang, parce qu'une passe a été interrompue ou est en erreur ;
- `"passage_unique"` : une passe 2 seule, avant la fusion. Ce n'est pas un mode d'usage ;
- `"sans_objet"` : le K historique, ou un K compilé à une autre règle de pivot (0.1, où tous les sens sont visibles).

### Le genre du document

Le genre (`titre`, `cartel`, `notice`, `description`, `savant`, `inconnu`) décide de ce qui compte comme figuré.
- En `description`, tout ce que le texte pose est lu comme figuré dans l'image.
- En `cartel`, `notice` et `savant`, une assertion n'appuie un code que si le texte la rattache à l'image.
- **Genre absent.** Un document sans genre prend le genre donné par `--genre`, sinon `inconnu`. Hors mode strict,
  `inconnu` est lu **comme une description**. Avec `--strict`, il est lu comme un genre non descriptif : l'ancrage est
  requis. La ligne de sortie le dit dans `lecture` (`genre`, `ancrage`, `strict`). `--strict` ne change que le genre
  `inconnu`. Il évite de prendre pour figuré ce qu'un texte non descriptif mentionne seulement, mais il retire beaucoup
  de codes justes. Dans la mesure du 20/12 sur de vraies notices, l'ancrage requis retirait environ 80 % de tous les
  codes sans changer la précision, alors d'environ 3 % ([docs/CHANTIER_R.md](docs/CHANTIER_R.md)). Une identification
  affirmée sans rattachement explicite à l'image est perdue. Pour un import de collection, déclarez le genre de chaque
  document. Le genre vaut pour tout le document.
- `titre` : le texte est le titre de l'œuvre. Il est rendu dans `declarations`, jamais lu comme une description.

Les autres options sont listées par `swipl oedipamaas/socle/commande.pl --aide`. Elles comprennent `--budget`,
`--delai-ms`, `--diagnostic`, `--strict`, `--preference`, `--figuration` et `--experience` (ces deux dernières sont
expérimentales et désactivées par défaut), ainsi que `--raisonneur historique-t1t2` pour la baseline T1/T2.

## Tests

```sh
python3 -m pytest -q
```

Sans données réelles, les tests qui en demandent sont sautés. Leurs variables sont décrites dans
[docs/INSTALLATION.md](docs/INSTALLATION.md), « Tests ». La CI construit de petites bases à partir des extraits de
`tests/donnees_ci/`.

## Historique : la version 0.2 (baseline figée, ne décrit plus le moteur)

Les commandes ci-dessous sont celles de la **version 0.2**, une baseline historique figée et gardée pour comparaison
(BM25, règles de noms, vecteurs de phrases facultatifs). Elles ne lancent pas le moteur actuel. Elles demandent Python
≥ 3.12 et SWI-Prolog ≥ 9.1 (pour le pont Janus). Leur extra s'appelle
`historique-0-2` et leur commande `oedipamaas-historique-0-2`. Le format des descriptions et des codes
de cette lignée est décrit dans [CONCEPTION.md](CONCEPTION.md), § 13, un document historique (il décrit la version 1.0).

```sh
pip install -e ".[historique-0-2]"
git clone https://github.com/iconclass/data iconclass-data
oedipamaas-historique-0-2 base iconclass-data base/
oedipamaas-historique-0-2 vecteurs base/ --revision <commit du modèle>
oedipamaas-historique-0-2 coder base/ descriptions/ codes.jsonl --semantique paraphrase-multilingual-MiniLM-L12-v2
oedipamaas-historique-0-2 expliquer base/ descriptions/exemple.json '11H(JEROME)' --semantique paraphrase-multilingual-MiniLM-L12-v2
```

## Sources et licences

Iconclass (CC0), WordNet 3.0 (licence de Princeton), WOLF (CeCILL-C), DBnary (CC BY-SA 4.0), AAT (selon la distribution : ODC-By 1.0 pour les téléchargements LOD comme `explicit.zip` et l'extrait de la CI ; CC0 pour l'API et le point SPARQL `data.getty.edu/vocab`, d'où viennent les K de production depuis le 17/12 ; dans les deux cas, attribution : « Contains information from the Art & Architecture Thesaurus (AAT), Getty », avec la date de consultation ; voir [docs/LICENCE_AAT.md](docs/LICENCE_AAT.md)), Wikidata (CC0), SWI-Prolog (BSD-2). Les liens morphosémantiques de WordNet (Princeton), compilés dans
la base, ont une licence non vérifiée : ils ne sont pas redistribués ([docs/INSTALLATION.md](docs/INSTALLATION.md)). Les modèles d'UDPipe, nécessaires
au moteur, sont sous CC BY-NC-SA 4.0, une licence non commerciale. Pour la baseline 0.2, des modèles de phrases sous licence Apache-2.0 ou MIT.

Le dépôt est sous licence MIT, **sauf `tests/donnees_ci/`** : ces petits extraits de ressources (Iconclass, WordNet 3.0, WOLF, DBnary,
AAT) servent à tester la chaîne complète dans la CI et gardent chacun leur licence propre (CC0, licence de Princeton, CeCILL-C,
CC BY-SA 4.0, ODC-By 1.0), dite dans `tests/donnees_ci/LICENCES.md` et dans le dossier de chacun. Les modèles d'UDPipe
(CC BY-NC-SA 4.0) ne sont pas dans le dépôt : la CI les télécharge depuis leur source officielle.

**Code tiers** : `oedipamaas/socle/json_fixe.pl` reprend une partie de `library(json)` de SWI-Prolog 11.0.3, sous licence BSD-2
(Copyright (c) University of Amsterdam et al.) ; la notice complète est en tête de ce fichier et doit accompagner toute
distribution, y compris compilée.
