# Jeu indépendant de sélection contextuelle des sens (SEL) : préparation du 19/12/2026

> **Rien n'a été annoté.** Le jeu principal n'est pas tiré. Le pilote est préparé en partie : **il n'est pas tiré**, faute des candidats de K (outil Prolog à écrire, spécifié).
> Ce jeu n'est **pas** le jeu indépendant de qualification du moteur (non ouvert). Rôle : `researcher` (Sonnet 5.5). Aucun LLM n'a servi à annoter.

## Contenu

| chemin | rôle | archivable (hors branche de code, hors textes tiers) |
|---|---|---|
| `PROTOCOLE_SEL.md` | protocole préinscrit, version 0.1, **à figer** (unités, strates, étiquettes A/P/N/I + M, sens admissibles multiples, métriques, tailles, accord, B0 à B4, analyse, choix ouverts) | oui |
| `SPEC_OUTIL_CANDIDATS_K.md` | spécification de l'outil Prolog d'extraction des candidats de K (non écrit, à la demande de la consigne) | oui |
| `MANIFESTE.json` | sources, licences lues, dates, empreintes, comptes par langue et source | oui |
| `scripts/` | tous les scripts (Python 3, `python3 -I`) ; justification du langage dans chaque en-tête | oui |
| `brut/` | téléchargements **tels quels** : un dossier par source, avec `MANIFESTE.json` (`aic_20261219`, `cleveland_20261219`, `joconde_20261219`), et deux tentatives abandonnées avec leur note | **non** (textes tiers) ; les `MANIFESTE.json` seuls oui |
| `corpus_extrait/` | notices éligibles par source (≥ 15 mots), `rapport_extraction.json` | **non** (textes tiers) ; le rapport oui |
| `reservoir/` | `reservoir.jsonl` (8 000 textes) ; `reservoir_ids.tsv` (identifiants, source, genre, catégorie, empreintes, licence par texte) ; `MANIFESTE_RESERVOIR.json` ; `rapport_recouvrement.json` ; `exclus_du_pool.tsv` ; `rapport_quasi_doublons.json` | `reservoir.jsonl` **non** ; les autres oui |
| `exclusion/collecte_20261219/` | liste d'exclusion : `empreintes_bancs.tsv` (160 898 empreintes de textes normalisés des développements accessibles, avec leur premier fichier), `identifiants_notices.tsv` (vide : aucun identifiant externe cité), `rapport_collecte.json` ; `chaines_normalisees.tsv` contient les textes de développement eux-mêmes | `chaines_normalisees.tsv` **non** ; les autres oui (25 Mo pour les empreintes) |
| `pilote/etape1_textes/` | 60 textes du pilote (30 par langue, **hors du jeu**), 1 939 occurrences candidates, 1 387 triplets à interroger dans K, `pilote_textes_ids.tsv`, `MANIFESTE.json` (empreintes d'UDPipe et des modèles) | `textes_pilote.jsonl` **non** ; le reste oui |
| `SHA256SUMS` | somme de contrôle de chaque fichier de ce dossier (sauf `joconde.csv`, dont l'empreinte est au manifeste) | oui |

## Chiffres

- **Réservoir** : 8 000 textes, **4 000 par langue** (en : 2 000 AIC + 2 000 Cleveland ; fr : 4 000 Joconde). Éligibles avant tirage : AIC 13 843, Cleveland 15 681, Joconde 208 214 (sur 1 074 350 notices lues). Rejeu du tirage : mêmes octets.
- **Licences lues au téléchargement** : AIC, champ `description` **CC BY 4.0**, le reste CC0 (texte de `info.license_text` dans chaque réponse) — **ce n'est pas du CC0 pour le champ qu'on emploie** ; Cleveland **CC0** (`share_license_status`, 42 634 notices) ; Joconde **Licence Ouverte v2.0** au niveau du jeu data.gouv.fr (`lov2`), avec la **réserve de droit d'auteur de POP** sur les textes (protocole, § 2.2).
- **Exclusion** : 160 898 chaînes de développement comparées ; sur 20 000 textes du pool : 498 exclus par la tranche de tirage Joconde (5 %), **2 par recouvrement de 5-grammes** (extraits de notices réelles présents dans les données de développement), 0 par empreinte exacte, 0 par identifiant ; 338 recouvrements partiels non exclus. L'essai par injection (`scripts/essai_exclusion.py`) réussit.
- **Quasi-doublons internes du réservoir** : 729 textes dans 1 909 paires à 50 % d'inclusion (à retirer au tirage du jeu).

## Ce qui reste à décider (propriétaire ; rien n'est tranché)

SEL.Q1 (qui annote ; hypothèse de travail : agents + arbitre, humains 25 % cible, 15 % plancher), Q2 (borne neuronale ; hyp. : non), Q3 (restriction ; hyp. : jamais), **Q4 (textes et détenteur de la liste d'exclusion)**, Q6 (licences des tables dérivées ; hyp. : jeu et feuilles internes),
Q7 (usage des corpus ; hyp. : oui avec partition), Q8 (vocabulaire ; hyp. : pas de « plausible »), Q10 (ordre et budget). Q5 (b) est demandée (19/12) ; Q9 réglée de fait (à confirmer). Points locaux L1 à L11 au § 11 du protocole, dont L1 (plafond de candidats, 30) : **à rouvrir après le pilote**.

## Ce qui bloque ou demande une décision de l'orchestrateur (escalade)

1. **Disjonction avec les bancs de qualification non vérifiable.** Je n'ai pas ouvert leurs références ; les sources du réservoir sont celles que le projet emploie pour ses textes réels (banc scellé de 150 textes « réels »). Pour AIC et Cleveland, **aucun** identifiant de développement n'est connu : les corpus de cartels d'origine (`cartels/`, 998 + 15 123 notices) et `joconde/entree.jsonl`, `tirage3.jsonl`, `joconde_textes.jsonl` n'existent plus. L'orchestrateur doit faire tourner `collecter_bancs.py` sur les textes de qualification (sans me les montrer) puis `tirer_reservoir.py COLLECTE1,COLLECTE2` (protocole, § 3.5).
2. **Licence de Joconde** : réserve de POP sur le droit d'auteur des descriptions ; `data.culture.gouv.fr` redirige vers `culture.data.gouv.fr`, **injoignable depuis la session** ; la licence est lue sur l'API de data.gouv.fr (lue par l'outil de lecture de pages, non par mon propre téléchargement) et le fichier a été pris sur l'URL de ressource que `outils/moisson/joconde.py` emploie déjà. À confirmer.
3. **Candidats de K : outil Prolog à écrire**, `SPEC_OUTIL_CANDIDATS_K.md` (code de `connaissances_k.pl` inchangé entre 853b607 et la tête). Pic de mémoire de 6,6 Go pour charger K, une exécution à la fois ; durée non mesurée. Sans lui, pas de pilote, pas de classes d'ambiguïté, pas de tirage du jeu.
4. **Genre confondu avec la langue** et deux genres absents (descriptions visuelles, textes savants) : les trois sources ne les fournissent pas.
5. **Définitions DBnary non alignées** : K ne relie une acception DBnary à un synset que pour les sens ouverts issus de DBnary ; pour les autres, les feuilles montrent les définitions de toutes les acceptions des entrées qui ont voté (protocole, § 5.2).

## Reproduire

    python3 -I scripts/telecharger_api.py aic brut/aic_20261219 ; python3 -I scripts/telecharger_api.py cleveland brut/cleveland_20261219   # dossiers neufs
    curl --fail -C - -o brut/joconde_20261219/joconde.csv https://ministere-culture.s3.sbg.io.cloud.ovh.net/POP/joconde.csv                      # puis scripts/ecrire_manifestes_brut.py
    python3 -I scripts/extraire_corpus.py brut/aic_20261219 brut/cleveland_20261219 brut/joconde_20261219/joconde.csv corpus_extrait
    python3 -I scripts/collecter_bancs.py exclusion/collecte_20261219 RACINE:ETIQUETTE …     # racines : extraction de la branche de données (git archive), sources_1412, textes c5, cah_p1_c5
    python3 -I scripts/tirer_reservoir.py corpus_extrait exclusion/collecte_20261219[,AUTRE_COLLECTE] reservoir
    python3 -I scripts/quasi_doublons_reservoir.py reservoir/reservoir.jsonl reservoir/rapport_quasi_doublons.json
    python3 -I scripts/pilote_textes.py reservoir/reservoir.jsonl pilote/etape1_textes [N]
    # (outil Prolog des candidats : à écrire)  puis :
    python3 -I scripts/pilote_tirer.py pilote/etape1_textes DOSSIER_CANDIDATS /home/user/donnees/campagnes_1912/c5_ablations/etats/E7/k pilote/etape3_tirage

Les scripts de `scripts/` sont en Python parce qu'ils moissonnent et analysent des ressources externes ou préparent des données hors du moteur (`docs/ARCHITECTURE_LANGAGES.md`, § 5) ; ils n'exécutent jamais le contenu des données (lecture comme chaînes, `json.loads`, `csv`, `tarfile` sans extraction) et se lancent en mode isolé.

## Écarts à la consigne

- Les ressources sont sous `sel_jeu/brut/…` (un dossier neuf par source, avec manifeste), non sous `/home/user/donnees/ressources/` : le périmètre d'écriture de la tâche l'imposait.
- Une extraction de la branche `origin/donnees/banc-graphes` (`git archive`, 321 Mo) est dans le brouillon `/home/user/scratch/researcher_sel/branche/`, hors dépôt ; elle peut être supprimée.
- Étiquette d'occurrence **X** (analyse erronée) ajoutée au protocole (L7) : elle ne figure pas dans l'énoncé (A/P/N/I + M).
- Le plafond de 30 candidats (L1) est une hypothèse de travail, non une décision.
