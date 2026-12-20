# KSA-3 : format d'export des instances (lot A2, spécification § 4.3)

Source : `SPEC_CAMPAGNE_A.md` (§ 4.3, § 2.0) ; aligné sur le format provisoire de l'en-tête de `tests/oracle/oracle_monde_t2.py` (branche du lot A4),
dont seules les 120 premières lignes ont été lues. Code : `tests/plunit/campagne_a/ksa_export.pl`. Version du format : `KSA-export-1`.

## Fichiers

Un fichier JSONL (une ligne, un objet) ; clés dans un ordre fixe, entiers et chaînes seulement, tout caractère non ASCII écrit `\uXXXX` : le fichier est
identique d'une machine à l'autre. L'unité est l'**instance** : un cas, un mode (`complet` ou `attestees_seules`), et, pour un cas ciblé, la
variante de K, de graphe, d'interrupteur d'INC-6 ou de politique que les conditions de ses attendus nomment (les attendus ne sont lus que pour
énumérer ces conditions). Les deux oracles et le harnais lisent le même fichier ; son SHA-256 est dans `manifeste.json`.

    ksa1/instances.jsonl                  les 77 cas ciblés (174 instances en KSA-3 : couche I inchangée)
    generes/<famille>_<graine>.jsonl      les cas générés, dans les deux modes
    couverture.json, manifeste.json       couverture par famille et par graine ; versions, graines, empreintes, SHA-256

Commande : `swipl -g main -t halt tests/plunit/campagne_a/ksa_cli.pl -- exporter --sortie /home/user/donnees/campagne_a/KSA-2 [--n N]`
(une sortie dans le dépôt est refusée).

## L'objet

| champ | contenu |
|---|---|
| `format`, `jeu` | `"KSA-export-1"`, `"KSA-3"` |
| `instance`, `id` | identifiant unique de l'instance (`cf_01@complet`, `cf3_01@complet@inc=sans_inc6`, `g_f8_17120001_00012@complet`) ; identifiant du cas |
| `source`, `famille` | `{"genre":"ksa1"}` ou `{"genre":"genere","graine":…,"indice":…}` ; `"f1"` à `"f10"` |
| `k`, `graphe_nom`, `requete_nom` | noms du fichier de cas (`null` pour un cas généré) |
| `mode`, `LT`, `LQ` | comme O2 |
| `politique`, `inc` | politique de préférence (`"historique"` par défaut) ; interrupteur d'INC-6 pour O1 : `null`, `"sans_inc6"`, `"inc6_arete"`, `"inc6_couple"` |
| `erreur_prevue` | `true` si le cas annonce une erreur (K invalide) parmi ses attendus |
| `faits` | **toutes** les marques de K (tous modes), avec provenance : `{"marque":"att"\|"prop"\|"cont"\|"post","fait":{"type","args"},"ref","id"?,"fondement":{…}}` ; `sans_fondement` (`fondement:null`), `multi_fondement` (`marques`, `fondements`), `conflit_declare` (`u`,`v`,`type`) |
| `vue` | les faits d'**individus** visibles dans ce mode, un élément par fondement : `{"type":"designe"\|"alias"\|"distincts"\|"exhaustif","args":[…],"fondement":{…}}` (`exhaustif` : `[L, Cle]`) |
| `vue_lexicale` | les autres faits visibles (`sens`, `exhaustif_sens`, `sous`, `inclus` : cas F7 et F9) |
| `fondement` | `{"genre":"attestee","prov"}` · `{"genre":"postulat","id","prov"}` · `{"genre":"hypothese","nature":"connaissance_non_attestee"\|"connaissance_contestee","prov","conditions":{"langue","perimetre":"essai"}}` ; `prov` = `{"source":"essai_campagne_a","relecteur":"fixture_campagne_a","ref"}` (+ `"jugements":[{"ref","n"}…]` pour un fait contesté) |
| `cles` | `cle_de_nom` de chaque forme de nom du graphe **et** de la requête, calculée par le module de K, c'est-à-dire par `oedipamaas/k/cle_noyau.pl` (`"Pâris"` et `"Paris"` donnent `"PARIS"`) |
| `graphe` | éléments dans l'ordre du cas : `{"t":"entite","id","type","porteur"}`, `{"t":"nom","id","entite","nom","porteur","enonciateur","conteste"}`, `{"t":"neg","cible"}`, `{"t":"distinct","a","b"}`, `{"t":"mod"\|"por"\|"enon","cible","valeur"}` |
| `requete_id`, `requete` | `{"op":"nom","x","cles"}`, `{"op":"type","x","type"}`, `{"op":"distincts"\|"meme","x","y"}`, `{"op":"et"\|"ou","args":[…]}` |
| `conflits_declares`, `meta` | métadonnée `conflit_declare/3` des cas ciblés ; `meta` : termes de génération (`variante(…)`) écrits en texte canonique |

Les fondements de la vue sont ceux que `K:fondement/2` rend (même terme, avec provenance) : un test compare la vue relue à la vue recalculée.

## Écarts avec le format provisoire d'O2 (à lire par le lot A4, qui n'est pas modifié ici)

1. `id` n'identifie pas une instance (un cas a plusieurs instances) : la clé unique est `instance`.
2. `entite` porte aussi `type` et `porteur` ; `nom.conteste` vaut `true` quand une modalité `mod(Id, M)` autre que `affirme` vise le nom, et `enonciateur` vient de `enon/2`.
3. Éléments de graphe en plus : `mod`, `por`, `enon` (les cas KSA-2 n'emploient que `entite`, `nom`, `neg`, `distinct`).
4. `vue` ne contient que les quatre types d'individus d'O2 ; `sens`, `sous`, `exhaustif_sens`, `inclus` sont dans `vue_lexicale` (qu'O2 ignore ; ces cas ont un atome `type` : `hors_fragment`).
5. Le fondement d'un élément de `vue` porte des champs de plus (`prov`, `nature`, `conditions`) ; `genre` et `id` sont ceux d'O2. Pour un K invalide (F10), un fait
   `sans_fondement` a `"fondement":null` et un fait `multi_fondement` apparaît une fois par fondement : O2 doit lever son erreur nommée (entrée invalide), non les lire.
6. `faits` : O2 annonce « faits (marqués, tous) + mode » sans fixer la forme d'une marque ; celle de ce document est ci-dessus. O2 doit lire `vue`, déjà calculée par le K de la campagne.
7. L'atome de requête `type(x, T)` est exporté `{"op":"type","x","type"}` (O2 : `hors_fragment`).
8. Le champ `cles` mêle formes du graphe et clés de la requête (une forme → sa clé ; les clés de requête sont idempotentes).
9. Champs absents : `resultats_noyau` (le lot A7 l'ajoute aux fichiers de mesure, jamais à ces fichiers). Champs en plus : `format`, `jeu`, `instance`, `source`, `famille`, `k`,
   `graphe_nom`, `requete_nom`, `politique`, `inc`, `erreur_prevue`, `requete_id`, `conflits_declares`, `meta`.

## Aller-retour et empreintes

`ksa_export:ksa_aller_retour/2` écrit une instance, la relit (`library(json)`), reconstruit l'instance (marques, graphe, requête, options) et compare : l'écriture de l'instance
reconstruite est identique, chaque fondement relu est celui que le module de K donne, la vue relue (individus et lexique) est celle que `ksa_k:ksa_vue/4` recalcule. Les cas générés
sont des fonctions pures de (famille, graine, indice) (générateur pseudo-aléatoire propre, `splitmix64`) : `manifeste.json` donne, par famille et par graine, l'empreinte (SHA-256) de la suite
des cas, et le SHA-256 de chaque fichier.
