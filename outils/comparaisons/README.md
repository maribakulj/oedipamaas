# Lignes de base lexicales du banc comparatif (lot 1)

Protocole : `docs/mesures/BANC_COMPARATIF_CODAGE_LIBRE.md`, § 2.2 (L0), § 2.3 (L1a, L1b), § 2.7 (univers U-tout) ; format
commun des sorties : `FORMAT_SORTIE.md` (dossier de données du banc). Langage : Python, justifié au § 9.1 du protocole
(expérimentation et mesure, indépendance envers le moteur). **Aucun code du moteur n'est importé** ; seul le binaire
UDPipe 1 (programme externe, mêmes modèles et mêmes options de tokenisation et d'étiquetage que le moteur) est appelé.
Bibliothèque standard seulement ; aucune dépendance nouvelle.

## Lancer

    python3 lancer_lexicales.py [--iconclass DIR] [--textes FICHIER] [--sortie DIR] [--cache DIR]
                                [--udpipe BINAIRE] [--modeles DIR] [--temps-fige]

Défauts : données sous `/home/user/donnees/` ; sortie `banc_comparatif/lot1/` ; le binaire et les modèles peuvent aussi
se donner par `UDPIPE_BINAIRE` et `UDPIPE_MODELES`. `--temps-fige` écrit 0 dans les temps des `.textes.jsonl`
(contrôle d'identité à l'octet de deux exécutions).

Sorties : `L0.jsonl`, `L1a.jsonl`, `L1b.jsonl` et leurs `.textes.jsonl`, `univers_tout.txt`, `MANIFESTE.json`,
`rapport.md`, `cache_lemmes/` (lemmatisation des libellés et mots-clés Iconclass, avec empreinte du modèle, du binaire et
des chaînes). Deux exécutions donnent des fichiers identiques à l'octet, hors temps (`temps_cpu`, `temps_mur`),
`MANIFESTE.json` (durée) et `rapport.md`.

## Modules

| module | rôle |
|---|---|
| `lemmes.py` | appel d'UDPipe, cache disque, lemmes de contenu (NOUN, PROPN, ADJ, VERB ; minuscule ; mots vides figés) |
| `iconclass.py` | lecture de notations.txt, libellés, mots-clés ; univers U-tout ; parents et ancêtres |
| `l0_appui_lexical.py` | L0 : appui lexical direct, score = somme des IDF |
| `l1_bm25.py` | L1a et L1b : BM25 (k1 = 1,2 ; b = 0,75) ; 200 premières notations |
| `preparation.py` | documents, appuis et comptes par langue |
| `lancer_lexicales.py` | point d'entrée, écriture des sorties, manifeste, rapport |

## Lectures retenues là où la consigne laisse un choix

Chaque lecture est aussi citée dans l'en-tête du module concerné.

- Ancêtres : toutes les notations qui listent la notation dans leur champ `C` de notations.txt, en fermeture
  transitive (une notation peut avoir plusieurs parents).
- Mot-clé de plusieurs mots (L0) : lemme de son dernier NOUN/PROPN. Noyau du libellé : premier NOUN/PROPN du libellé
  (« de tête » lu comme « premier nom », sans analyse en dépendances).
- L0 : aucun libellé de repli anglais ; aucune coupure à 200 couples. L1 : repli anglais pour le libellé seulement.
- BM25 : requête = lemmes distincts du texte ; N et avgdl sur tout l'univers.
- Tri des fichiers : (langue, fiche, type_de_texte) en ordre lexicographique des chaînes, puis rang.
- Lemmes sans aucune lettre écartés (symboles mal étiquetés).

Tests : `python3 -m pytest -q outils/comparaisons/tests` (UDPipe requis pour le test de bout en bout).
