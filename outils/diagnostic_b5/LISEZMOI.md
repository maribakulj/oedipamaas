# Outil de mesure QB5-2 : C_E, C_X, C_C par conclusion

Outil **hors production**, sans changement du noyau (décision du 20/12 : mesurer C_E et C_X sur le K réel de la campagne B avant toute
modification de B5, d'INC-6 ou de F-26 ; C_X et INC-6 par arête restent des instruments de diagnostic). Spécification :
`SPEC_CE.md`, § 6 (et §§ 2, 4). Étude : `docs/mesures/ETUDE_B5_F2L1_1912.md`. Langage : Prolog (`docs/ARCHITECTURE_LANGAGES.md`, § 5).

## Fichiers

| fichier | rôle |
|---|---|
| `critere_b5.pl` | le prototype de l'architecte formel (19/12), porté : C_E, C_X (borné à k ≤ 16), C_C. Définitions et verdicts inchangés ; relevés de K mémoïsés ; `critere_b5_ext/4` rend aussi les violations sous K et sous K⁻ ; `composante_contaminee/3` (colonne `inc6_composante_contaminee`) |
| `k_moins.pl` | K⁻ : module temporaire qui délègue l'interface de K et filtre `alias/2` des alias réfutés. Aucun module si K n'a pas d'alias réfuté |
| `diagnostic_b5.pl` | une conclusion : statut sous K et sous K⁻, preuves (toutes), vérificateur sous K et K⁻, critères ; colonnes TSV ; résumé |
| `diag_b5.pl` | la commande |
| `temoins.pl` | les dix témoins de l'étude (données seulement) |
| `tests/test_diagnostic_b5.pl` | plunit : témoins contre le prototype, K⁻, qualification, TSV, `inc6_composante_contaminee` (X1, X2), limites, KSA-3 ; lancé par la CI (`tests/test_outil_diagnostic_b5.py`) |

Hors de ce dossier, l'outil lit seulement `oedipamaas/socle/satisfaction.pl` et `verificateur.pl` (en lecture) et le harnais de la campagne A
(`tests/plunit/campagne_a/` : `ksa_k`, `ksa_gen`, `ksa_instances`, `ksa_export`, `ksa_harnais`). Il ne modifie aucun fichier de `oedipamaas/`.

## Usage

```
swipl -g main -t halt outils/diagnostic_b5/diag_b5.pl -- COMMANDE [options]
```

| commande | entrée |
|---|---|
| `temoins` | les dix témoins de l'étude, K construit en mémoire |
| `ksa [--ksa1] [--generes] [--n N] [--graines g,…] [--familles f,…] [--mode M]` | le K de la campagne A (KSA-3, mode `complet` par défaut) et son jeu : les 77 cas ciblés et/ou les cas générés (sans option : tout) |
| `instances FICHIER.jsonl [--mode M]` | un export de la campagne A (`ksa_cli.pl exporter`) : le K de chaque instance |
| `k DOSSIER_K --documents FICHIER` | un K compilé (`oedipamaas/k/construire.pl`, chargé par `connaissances_k:charger/1`) et des documents : `.jsonl` d'export de la campagne A (seuls la langue du texte, la langue de la requête, le graphe et la requête sont lus) ou `.pl` de termes `document(Id, LT, LQ, Graphe, Requete)` au format de `ksa_cas.pl` |

Options communes : `--sortie DIR` (défaut `/home/user/donnees/etudes/qb5_2/` ; un dossier du dépôt est refusé), `--nom NOM` (fichiers `NOM.tsv` et
`NOM.resume.txt`), `--limite S` (durée maximale du lot, défaut 3600 s), `--delai-critere S` (durée maximale du critère sur une preuve, défaut 20 s).
Code de sortie : 0 ; 1 une erreur imprévue sur une conclusion (ligne écrite) ; 2 une option ou une entrée invalide, ou un lot vide ; 3 limite de durée atteinte
(TSV partiel, dit au résumé).

Exemples :

```
swipl -g main -t halt outils/diagnostic_b5/diag_b5.pl -- temoins
swipl -g main -t halt outils/diagnostic_b5/diag_b5.pl -- ksa --nom ksa3_complet
swipl -g main -t halt outils/diagnostic_b5/diag_b5.pl -- k /home/user/donnees/k/campagne_b --documents /home/user/donnees/…/documents.jsonl
swipl -g run_tests -t halt outils/diagnostic_b5/tests/test_diagnostic_b5.pl
```

## Ce que l'outil mesure

**Conclusion** : le résultat de `satisfaction:satisfaire/5` sur un document (graphe) et une requête. Ce n'est pas un code de sortie
(`codage:coder/5` n'est pas rejoué) : les comptes par conclusion ne sont pas les comptes de codes de A5 (SPEC_CE.md, § 7). **Toutes** les preuves rendues sont examinées
(une qualification de code ne se tire pas de la première preuve, E2).

**K⁻** : K privé des alias réfutés (non certains, extrémités certainement distinctes aux alias certains près). Seule la lecture de `alias/2` change ; les
fondements, la version et le mode restent ceux de K. Les tables du noyau sont indexées par module : K⁻ n'en partage aucune avec K.

Une ligne par conclusion (colonnes de `diagnostic_b5:colonnes/1`) :

| colonne | sens |
|---|---|
| `statut_K`, `statut_Kmoins` | statut du noyau sous K, sous K⁻ (égal à K si K n'a aucun alias réfuté). `erreur(erreur_prevue)` : exception du noyau sur un cas qui l'annonce (famille f10) ; `erreur(erreur_imprevue)` : toute autre |
| `lot` | 1 : `etablie` (sans hypothèse) ; 2 : `etablie_sous_hypotheses` ; `-` sinon |
| `aretes_refutees` | les alias réfutés de K, tous |
| `nb_preuves`, `v_K`, `v_Kmoins` | les preuves rendues et leurs verdicts du vérificateur sous K et sous K⁻ (`mixte(…)` si elles diffèrent) |
| `C_E` | lot 1 : `depend` si **toutes** les preuves dépendent d'un alias réfuté (critère du prototype), `independant` si aucune, `mixte(…)` sinon. Lot 2 : `hors_lot1` (E3 : les garanties ne sont pas étendues) |
| `C_X` | lecture exacte d'INC-5 : `depend`, `independant`, `au-dela_borne` (k > 16), `delai_depasse`. Diagnostic |
| `C_C` | `contamine` (sur-approximation) ou `sain`. Diagnostic |
| `ce_verificateur`, `accord_ce` | C_E selon SPEC_CE.md, § 2 (acceptée sous K, rejetée sous K⁻ pour `incompatibilites` seule) ; accord avec le critère, preuve par preuve (lot 1) |
| `qualification` | lot 1 : la qualification du code de SPEC_CE.md, § 3, sur les preuves rendues : `aucun`, `independante_observee`, `depend(N)`, `autre_motif`, `incomplet(k,N)` |
| `INC6_arete` | `viole` si la combinaison citée viole INC-6 calculée sur les composantes d'alias sans les arêtes réfutées (INC-6 « par arête ») |
| `inc6_composante_contaminee` | lot 1 : `vrai` si une composante d'alias **quelconques** (K complet, arêtes réfutées comprises) employée pour la preuve contient deux identifiants certainement distincts (`faux` sinon ; `mixte(…)` si les preuves diffèrent) ; lot 2 : `hors_lot1`. Sur-approximation, diagnostic seulement (QB5-2, option (b) de l'escalade E-1) : aucune production, aucune qualification. Voit les formes X1 et X2 de la revue du 20/12 (voir Limites) |
| `temoins` | les témoins du critère (`inc5`, `inc6`, `inc5x`, `inc5c`) |
| `diag_lot2` | lot 2 : le prototype appliqué à ces preuves (`E=…,X=…,C=…`), pur diagnostic |
| `remarque`, `ms` | constats (K invalide, violation sous K, délai du critère, résultat incomplet) ; durée de la conclusion |

Le résumé (`NOM.resume.txt`, aussi sur la sortie standard) compte : statuts sous K et sous K⁻, les écarts, les lots, les alias réfutés, puis pour le lot 1 chaque colonne de
critère et l'accord critère / vérificateur, pour le lot 2 les verdicts sous K⁻, les erreurs, la durée.

## Limites

- « Conclusion » n'est pas « code » : l'outil ne compte pas les codes de la sortie et n'applique pas l'ordre des raisons d'exploitabilité.
- `INC6_arete` lit la combinaison citée ; le noyau n'est pas rejoué avec INC-6 par arête (une autre combinaison pourrait exister). C'est un instrument de diagnostic.
- La limite « chemin réfuté sans arête réfutée » n'est pas couverte par C_E (K = K⁻). **C_X et C_C ne la voient que pour INC-5** (forme `chemin_sans_arete`,
  requête à une variable) : **pour INC-6 (forme X1 de la revue du 20/12 : p ~ m ~ q avec `distincts(p, q)`, requête à deux variables distinctes, conclusion à
  vérité vide), ni C_E, ni C_X, ni C_C, ni `INC6_arete` ne la voient** (C_E `independant`, C_C `sain`, `INC6_arete` `ne_viole_pas`). Seule la colonne
  `inc6_composante_contaminee` (`vrai`) la signale ; de même pour X2 (un chemin réfuté resté dans K⁻ à côté d'une arête réfutée : la qualification de
  production y lit `independante_observee`). La colonne regarde les composantes des candidats de **tous** les appuis de nom (celles que lisent INC-5 et
  INC-6), non seulement celles des classes d'une contrainte `distincts` : sans cela X2, dont la requête n'a pas de `distincts`, ne serait pas vue. Elle
  sur-approxime : une composante contaminée ne fait pas toujours une preuve fausse (par exemple tout témoin dont une arête réfutée relie deux individus
  distincts est `vrai`).
- Le calcul du critère est celui du prototype (listes) : il n'est pas conçu pour un K à grand nombre d'alias ; le délai du critère rend l'échec visible
  (`delai_depasse`), jamais un repli. Le passage à l'échelle du K réel de la campagne B n'est pas mesuré ici (ce K n'existait pas à la date de l'outil).
- Les textes ne sont pas analysés : l'entrée est un graphe et une requête (ce que permet le harnais de la campagne A).
- La commande `k` (K compilé) n'a pas été exercée sur un K réel (aucun n'était disponible) ; le même code est exercé sur les K en mémoire de la campagne A.
