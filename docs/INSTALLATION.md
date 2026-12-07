# Installation de l'environnement de développement

Commandes exécutées et vérifiées le 23 novembre 2026 (Ubuntu 24.04, Python 3.13). Les sources, la base compilée et
les corpus vont dans `/home/user/donnees/`, hors du dépôt.

## Outils

SWI-Prolog ≥ 9.2 est nécessaire pour Janus : les paquets Ubuntu (9.0.4) sont trop anciens, on prend le PPA officiel.

```bash
add-apt-repository -y ppa:swi-prolog/stable
apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y swi-prolog-nox
pip install janus-swi pytest
pip install -e .
```

Version obtenue : SWI-Prolog 11.0.0.

## Sources

```bash
mkdir -p /home/user/donnees && cd /home/user/donnees
GIT_LFS_SKIP_SMUDGE=1 git clone --depth 1 https://github.com/iconclass/data iconclass-data
curl -sSfLO https://wordnetcode.princeton.edu/3.0/WNprolog-3.0.tar.gz
curl -sSfLO https://wordnetcode.princeton.edu/3.0/WordNet-3.0.tar.gz
tar xzf WNprolog-3.0.tar.gz && tar xzf WordNet-3.0.tar.gz
```

Commit d'Iconclass utilisé : `0595358b0e6e1635f254124ca37db49091102614`.

## Base compilée

```bash
B=/home/user/donnees/base && mkdir -p $B
python3 -m oedipamaas.socle.compiler_iconclass /home/user/donnees/iconclass-data $B
python3 -m oedipamaas.socle.compiler_wordnet /home/user/donnees/prolog /home/user/donnees/WordNet-3.0/dict $B
python3 -m oedipamaas.socle.compiler_ressources /home/user/donnees/ressources $B   # demande xlrd (compilation)
(cd $B && swipl -g "qcompile('iconclass.pl'), qcompile('wordnet.pl'), qcompile('ressources.pl')" -t halt)
python3 -m oedipamaas.socle.construire_base $B
```

## Tests

```bash
export ICONCLASS_DATA=/home/user/donnees/iconclass-data
export WORDNET_PROLOG=/home/user/donnees/prolog
export WORDNET_DICT=/home/user/donnees/WordNet-3.0/dict
python3 -m pytest -q
```

Sans ces variables, les tests qui demandent les données réelles sont sautés.

## Analyseur syntaxique (UDPipe 1)

Compilé depuis les sources (branche `stable`, version 1.4.0, commit `a0e72fc`) ; modèles UD 2.5 de LINDAT.

```bash
cd /home/user/donnees
GIT_LFS_SKIP_SMUDGE=1 git clone --depth 1 --branch stable https://github.com/ufal/udpipe udpipe-src
(cd udpipe-src/src && make -j8 exe)
mkdir -p udpipe-modeles && cd udpipe-modeles
B=https://lindat.mff.cuni.cz/repository/bitstream/handle/11234/1-3131
curl -sSfLO $B/french-gsd-ud-2.5-191206.udpipe
curl -sSfLO $B/english-ewt-ud-2.5-191206.udpipe
```

Empreintes : `french-gsd-ud-2.5-191206.udpipe` `3b10b4c8…bea30`, `english-ewt-ud-2.5-191206.udpipe`
`784bd0fa…d9957`. **Licence des modèles : CC BY-NC-SA 4.0 (non commerciale)** — voir `DECISIONS.md` (D7).

```bash
export OEDIPAMAAS_UDPIPE=/home/user/donnees/udpipe-src/src/udpipe
export OEDIPAMAAS_MODELES=/home/user/donnees/udpipe-modeles
```

## La commande de la V1 (Prolog seul)

```bash
export OEDIPAMAAS_UDPIPE=/home/user/donnees/udpipe-src/src/udpipe
export OEDIPAMAAS_MODELES=/home/user/donnees/udpipe-modeles
swipl oedipamaas/socle/commande.pl --base /home/user/donnees/base --texte "Saint Jérôme dans son étude." --langue fr
swipl oedipamaas/socle/commande.pl --base /home/user/donnees/base --entree documents.jsonl --sortie codes.jsonl
```

`documents.jsonl` : une ligne `{"id": …, "texte": …, "langue": "fr"|"en", "genre": …}` par document (protocole 1.1 :
`docs/INTEGRATION_NOYAU.md`, § 3). Par défaut la commande passe par le lecteur C7 et le noyau (`"raisonneur":
"noyau-0.4"`, non qualifié pour la production) ; `--raisonneur historique-t1t2` donne l'ancien chemin T1/T2, une baseline
historique (sa sortie d'origine est dans le champ `historique`). Autres options : `--budget N` (300 000 appuis par
requête par défaut), `--delai-ms N` (30 000 ms par défaut ; un document interrompu garde ce qu'il a calculé et dit
pourquoi, `interruption` ; la garde dure, 2 × délai + 5 000 ms, donne l'erreur `delai_depasse`),
`--k historique|DOSSIER` (le K du noyau : l'adaptateur du K historique par défaut, sans convention, ou le dossier d'un K
compilé), `--k-convention d30` (conventions de la comparaison avec 0.3, K historique seulement), `--k-essai` (accepte un K dont
le manifeste porte `usage(tests)`, refusé sinon : `k_d_essai_refuse`, code 2), `--diagnostic`, `--genre G`, `--stanza DOSSIER` (modèles de Stanza, avec `OEDIPAMAAS_ANALYSEUR=stanza` ; aucun chemin par
défaut), `--aide`, `--version` ; une option inconnue donne le message d'usage et le code 2. Les tests de bout en bout
demandent en plus `OEDIPAMAAS_BASE=/home/user/donnees/base`.

Au premier chargement, la commande écrit dans le dossier de la base `requetes_index.qlf` (le chargement tombe de 5 à 7 s à
moins d'une seconde) et son empreinte `requetes_index.qlf.empreinte` ; le .qlf est régénéré, avec la raison sur la sortie
d'erreur, s'il est absent, plus ancien que la source ou que la base, d'une autre version de SWI-Prolog, ou s'il ne correspond
plus à son empreinte (le sha1 des octets de la source est toujours recalculé et comparé : environ 0,5 s à chaque lancement, soit 0,8 s au total
pour le chargement au lieu de 0,34 s ; aucun contrôle par la taille ni la date). Il n'est
jamais utilisé périmé en silence ; un dossier en lecture seule fait charger la source, avec un avertissement.

### L'index des requêtes compilées : le produire, et ce que la commande en contrôle

`requetes_index.pl` (une requête compilée par notation et par langue : 81 394 faits) est le produit de `outils/requetes/compiler_tout.pl`,
et sa sortie dépend du code qui le compile (`requetes_iconclass.pl`, `definitions.pl`, `libelles_iconclass.pl`…). Il se produit, ou se
reconstruit après toute modification de ce code, dans le dossier de la base :

```bash
export LANG=C.UTF-8 LC_ALL=C.UTF-8
swipl outils/requetes/compiler_tout.pl $B          # 1 à 2 minutes (4 cœurs) ; $B/requetes_index.pl et $B/requetes_index.code.empreinte
swipl outils/requetes/compiler_tout.pl $B 2000     # les 2 000 premières notations seulement (une mesure de temps, un essai)
```

Entrées : la base (`ressources.qlf`, `libelles_lus`, `definitions_index`, produits avant ; `libelles_lus` et `definitions_index`
se refont quand `libelles_iconclass.pl` ou `definitions.pl` change : `outils/definitions/`, non contrôlé ici) et le code du dépôt. Pour
garder l'ancien index (une référence), ne pas écraser le dossier : construire un dossier de liens vers les fichiers de la base, avec
son propre `requetes_index.pl`.

`compiler_tout.pl` écrit, en plus de l'index, `requetes_index.code.empreinte` : le sha256 de l'index, le sha256 de chaque fichier
source du dépôt chargé par le programme de compilation (déterminé par `source_file/1` à la fin de l'exécution, restreint au dépôt, trié
par chemin relatif ; aucune liste n'est écrite à la main) et l'empreinte globale de cette liste. Ces fichiers comprennent le compilateur
(`requetes_iconclass.pl`, `definitions.pl`, `libelles_iconclass.pl`, `arbre.pl`, `raisonnement.pl`…) mais aussi `oedipamaas.pl`, qui charge
la base pour lui : toute modification d'un de ces fichiers rend l'index refusé tant qu'il n'est pas recompilé.

**Le contrôle.** Au chargement de l'index pour la commande et le codage (`oedipamaas:charger_noyau/3`, point d'entrée unique ;
`codage.pl` et `sortie_noyau.pl` ne chargent rien, ils lisent ce que ce point d'entrée a chargé), la commande compare cette empreinte au
code du dépôt qu'elle charge, fichier par fichier, avant de charger quoi que ce soit. Elle **refuse** l'index (code de sortie 2,
`index_perime` ; hors de la commande, l'exception `error(index_perime(Raison, Texte), _)`) :

- si un fichier de la liste a changé ou a disparu : le message nomme chaque fichier et la commande de reconstruction ;
- si l'index n'a pas d'empreinte de code (un index d'avant ce contrôle), si elle est illisible ou altérée, ou si `requetes_index.pl` n'est
  plus celui que l'empreinte décrit (l'index a été remplacé).

Pas de repli : un index refusé n'est jamais servi. **Dérogation**, pour une expérience seulement (par exemple rejouer une mesure sur un
ancien index) :

```bash
OEDIPAMAAS_INDEX_PERIME=accepter swipl oedipamaas/socle/commande.pl --base $B ...
```

L'index est alors servi, un avertissement est écrit sur la sortie d'erreur, et chaque résultat porte `versions.reglages.index_perime`
(une chaîne qui dit pourquoi, protocole 1.1 : champ facultatif, absent d'un résultat obtenu avec un index à jour, même si la variable est
posée). Toute autre valeur de la variable est une erreur. Le contrôle ne porte que sur la commande : les outils qui chargent l'index
directement (`outils/vertical/coder.pl`, `outils/graphes/coder_graphes.pl`, `outils/croise/croiser.pl`) ne le font pas. `versions.regles`
n'empreint pas le compilateur (la commande ne l'exécute pas) : l'index est identifié par `versions.base`, et son lien avec le code par ce
contrôle. Tests : `tests/plunit/test_index_fraicheur.pl`.

## Ressources de langue (D17)

Rapatriées dans `/home/user/donnees/ressources/` (hors dépôt). Les liens morphosémantiques sont compilés
(`compiler_ressources.py`, module `ressources`) ; les autres le seront à leur tour. Le moteur ne s'en sert qu'au fur et à
mesure de leur intégration, une à la fois, chacune avec sa mesure.

| Ressource | Source | Licence |
|---|---|---|
| Liens morphosémantiques de WordNet 3.0 | `https://wordnetcode.princeton.edu/standoff-files/morphosemantic-links.xls` | licence de WordNet 3.0 (Princeton) |
| VerbNet 3.3 | `https://verbs.colorado.edu/verb-index/vn/verbnet-3.3.tar.gz` | « distributed with permission of the author » (University of Colorado) ; à reconfirmer avant toute redistribution |
| FrameNet 1.7 | `https://raw.githubusercontent.com/nltk/nltk_data/gh-pages/packages/corpora/framenet_v17.zip` | Creative Commons Attribution 3.0 Unported |
| NomBank 1.0 | `https://raw.githubusercontent.com/nltk/nltk_data/gh-pages/packages/corpora/nombank.1.0.zip` | « distributed with permission » (NYU) ; les fichiers qui demandent une licence LDC (COMNOM, impression) ne sont pas inclus ; à reconfirmer avant toute redistribution |

```bash
R=/home/user/donnees/ressources && mkdir -p $R && cd $R
curl -sSLO https://wordnetcode.princeton.edu/standoff-files/morphosemantic-links.xls
curl -sSLO https://verbs.colorado.edu/verb-index/vn/verbnet-3.3.tar.gz
curl -sSLO https://raw.githubusercontent.com/nltk/nltk_data/gh-pages/packages/corpora/framenet_v17.zip
curl -sSLO https://raw.githubusercontent.com/nltk/nltk_data/gh-pages/packages/corpora/nombank.1.0.zip
```
