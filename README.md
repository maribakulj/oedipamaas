# oedipamaas

Moteur iconographique : lit des textes écrits sur des œuvres (cartels, notices, catalogues, textes savants,
descriptions visuelles), en français et en anglais, et en tire des codes [Iconclass](https://iconclass.org), chacun
avec sa preuve. Hors ligne, sans LLM, la précision d'abord.

**État** (25 novembre 2026) : en construction. Références : [CAHIER_DES_CHARGES.md](CAHIER_DES_CHARGES.md),
[docs/FONDEMENTS.md](docs/FONDEMENTS.md), [DECISIONS.md](DECISIONS.md), mesures dans [docs/mesures/](docs/mesures/).
Installation du moteur actuel : [docs/INSTALLATION.md](docs/INSTALLATION.md) ; commande publique (un moteur Prolog,
le protocole JSON/JSONL 1.0 de [docs/INTEGRATION_NOYAU.md](docs/INTEGRATION_NOYAU.md), § 3) :
`swipl oedipamaas/socle/commande.pl --base BASE --texte "…" --langue fr` (options : `--budget`, `--delai-ms`, `--diagnostic`,
`--raisonneur historique-t1t2` pour la baseline T1/T2, `--experience passe_narratif` (expérimentale, désactivée par défaut : [docs/INTEGRATION_NOYAU.md](docs/INTEGRATION_NOYAU.md), « L'expérience du lecteur »), `--aide`, `--version`). Le noyau y est la voie par défaut, non qualifiée
pour la production. Ce qui est historique (versions 0.2 et 1.0, dont [CONCEPTION.md](CONCEPTION.md)) est listé dans
[docs/HISTORIQUE.md](docs/HISTORIQUE.md) ; les commandes ci-dessous sont celles de la version 0.2, une baseline historique
figée : son extra s'appelle `historique-0-2` et sa commande `oedipamaas-historique-0-2` (au lieu de `oedipamaas`).

## Installation

Python ≥ 3.12 et [SWI-Prolog](https://www.swi-prolog.org) (≥ 9.1, pour le pont Janus).

```sh
pip install -e ".[historique-0-2]"
git clone https://github.com/iconclass/data iconclass-data
```

## Utilisation

```sh
# 1. Compiler la base depuis Iconclass (hiérarchie, noms, attributs des saints, références de source…)
oedipamaas-historique-0-2 base iconclass-data base/

# 2. (facultatif) Vecteurs de sens des libellés pour la recherche sémantique
oedipamaas-historique-0-2 vecteurs base/ --revision <commit du modèle>

# Wikidata (facultatif) : alias des notations, à passer à « oedipamaas-historique-0-2 base … --wikidata p1256.json »
python -c "from oedipamaas import wikidata; wikidata.telecharger('p1256.json')"

# 3. Coder un dossier de descriptions (un JSON par image) ; --poids : régression logistique apprise
oedipamaas-historique-0-2 coder base/ descriptions/ codes.jsonl --semantique paraphrase-multilingual-MiniLM-L12-v2

# 4. Voir les preuves d'un code
oedipamaas-historique-0-2 expliquer base/ descriptions/exemple.json 11H(JEROME) --semantique paraphrase-multilingual-MiniLM-L12-v2
```

Le format des descriptions et celui de `codes.jsonl` sont décrits dans [CONCEPTION.md](CONCEPTION.md) (§ 8 et § 12).

## Tests

```sh
pytest tests
```

Les tests construisent une petite base Iconclass et n'utilisent que des descriptions écrites pour eux.

## Sources et licences

Iconclass (CC0), Wikidata (CC0), modèles de phrases sous licence Apache-2.0 ou MIT, SWI-Prolog (BSD-2).

Le dépôt est sous licence MIT, **sauf `tests/donnees_ci/`** : ces petits extraits de ressources (Iconclass, WordNet 3.0, WOLF, DBnary,
AAT) servent à tester la chaîne complète dans la CI et gardent chacun leur licence propre (CC0, licence de Princeton, CeCILL-C,
CC BY-SA 4.0, ODC-By 1.0), dite dans `tests/donnees_ci/LICENCES.md` et dans le dossier de chacun. Les modèles d'UDPipe
(CC BY-NC-SA 4.0) ne sont pas dans le dépôt : la CI les télécharge depuis leur source officielle.
