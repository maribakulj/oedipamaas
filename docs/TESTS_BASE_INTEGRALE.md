# Tests plunit sur base intégrale : données, variables, lancement

Cinq fichiers de `tests/plunit/` demandent, en plus d'une base intégrale, des données d'acceptation figées, hors du dépôt
(un sixième, INV-NEC, ne demande que la base). Sans `OEDIPAMAAS_BASE`, leurs groupes sur base sont sautés, comme en CI.
Avec une base, une donnée absente fait échouer un test qui la nomme. Seul l'héritage a un repli : sans
`OEDIPAMAAS_HERITAGE_BASE`, il prend `OEDIPAMAAS_BASE`, et la refuse (test en échec) si elle n'est pas d'avant E-H.

## Variables

`outils/ci/env_base_integrale.sh` les fait pointer vers `/home/user/donnees/tests_base_integrale/`
(`OEDIPAMAAS_DONNEES_TESTS` pour un autre dossier).

| Variable | Donnée | Test |
|---|---|---|
| `OEDIPAMAAS_C24_INDEX_AVANT` | `requetes_index.pl` d'avant C24 (19/12, sha256 `65c7b649…`) | C24 |
| `OEDIPAMAAS_C24_CANDIDATS` | liste figée reconstruite (`422be3c8…`) | C24 |
| `OEDIPAMAAS_INDEX_AVANT_LOT3`, `…_APRES_LOT3` | index des codes `227b0e48` (`13647723…`) et `d883734b` (`8cde07e3…`) | lot 3 |
| `OEDIPAMAAS_MESURE_LOT3` | `lot3_mesures/prepositions_lieu/` de l'étude | lot 3 |
| `OEDIPAMAAS_HERITAGE_BASE` | base d'avant E-H, libellés lus par UDPipe, avec les listes de noms de R-P (`base_rp_avant_eh` ; `base_ref_2712b`, sans R-P, est refusée depuis la PR #132) | héritage |
| `OEDIPAMAAS_HERITAGE_AVANT_STANZA` | index Stanza sans E-H (`de956bc9…`) | héritage, 73A237 |
| `OEDIPAMAAS_BASE_REF_1912` | base des références 1.4 (`donnees_1912/base` complétée) | D0-b A1, D-r R3 |
| `OEDIPAMAAS_K_PRODUCTION`, `OEDIPAMAAS_K` | K de production, passe 1 (`k_production_2612`) | portée par les codes, mesure des étapes, lot parallèle |
| `OEDIPAMAAS_REGISTRE` | registre des défauts 1.1.0 (`registre_ressources_110`) | C14 |
| `OEDIPAMAAS_BASE_CHEMIN` | la base contrôlée (`OEDIPAMAAS_BASE`), comme sur main | témoin indépendant de la politique |
| `OEDIPAMAAS_WOLF`, `OEDIPAMAAS_WN_PROLOG` | WOLF (`donnees_1912`) et WordNet Prolog (`conservation_integration_2412`) | désignation relationnelle |
| `OEDIPAMAAS_CI_BASE`, `OEDIPAMAAS_BASE_DR` | la base contrôlée (`OEDIPAMAAS_BASE`, posée avant) | D0, D0-b, E-2 ; désignation relationnelle |

INV-NEC (`test_inv_nec_base.pl`) ne demande que la base.

**Base de référence en vigueur :** `/mnt/project-files/base_ref_0101/base` (commit `1e6b8181`, recette dans `RECETTE.md`) ; la
copier avant usage, un chargement sur place y réécrit des fichiers. `LANG=C.UTF-8` est requis : sans lui, les accents sont mal lus
(registre des défauts refusé, `registre_corrompu`).

**DEG et genre** (un index « avant » et un index « après », construits de la même façon sur la même base) :

| Variable | Donnée | Test |
|---|---|---|
| `OEDIPAMAAS_INDEX_AVANT_DEG`, `…_INDEX_APRES_DEG` | `requetes_index.pl` sans et avec DEG ; une seule des deux : échec | `test_fcr_degre` (`deg_index`) |
| `OEDIPAMAAS_GENRE_INDEX_AVANT`, `…_GENRE_INDEX_APRES` | `requetes_index.pl` avant et après SPEC_GENRE | `test_genre_oeuvre` (`genre_index`) |
| `OEDIPAMAAS_GENRE_OPTION` | `1` si ces deux index sont construits avec `--coordination-classes` (facultatif) | idem |

Candidats, à confirmer (listés, non essayés) : `revues_0101/pr185_degre/pr185_degre.tar.xz` (`index/{main,deg,genre,ci}`) et
`genre_oeuvre_3112/implementation/genre_implementation_0101.tar.xz` (`index_apres/`).

**Lot 3 : acceptation figée d'un lot clos.** Neuf tests de `lot3_index_complet` lisent l'index d'après archivé
(`comptes_*` (3), `differentiel_ensemble_notation_langue_role`, `differentiel_index_apres_contre_la_liste`,
`invariants_sur_toutes_les_lignes`, `les_deux_lignes_du_paragraphe_3_…`, `aucune_compilee_avec_raison_du_lot`,
`oracle_ici_egale_l_index_d_apres`). Ils vérifient la donnée du code `d883734b`, **pas le code courant**, et ne peuvent pas
détecter une régression de celui-ci : c'est voulu. Le code courant est jugé par les groupes synthétiques, les lignes
réelles et `differentiel_moteur_sur_les_lignes_d_avant`. La garde « index d'après périmé » admet cet index à sa seule somme
sha256 ; tout autre fichier plus ancien que le code reste refusé.

## Liste des sauts de la CI et mode « données exigées »

`outils/ci/tests_sautes.tsv` (fichier, groupe ou test, condition, ce qui la lève) se régénère du journal du job `tests` de
`main`, et de lui seul ; le même journal donne le même fichier :

```bash
gh api repos/<dépôt>/actions/jobs/<ID>/logs > job_tests.log
swipl outils/ci/liste_tests_sautes.pl job_tests.log
```

Ce qui lève chaque saut est écrit dans `outils/ci/regles_sauts.pl` : un saut nouveau sans règle fait échouer la
génération.

Avec `OEDIPAMAAS_EXIGER_DONNEES=1` (et `OEDIPAMAAS_BASE`, obligatoire ; `0` ou variable absente : rien ne change),
`tests/plunit_sauts.pl` fait de chaque saut à lever, ou sans règle, un échec écrit aussitôt (`ERROR: PLUNIT-ECHEC-SAUT <fichier>
<groupe> : condition … ; donnée manquante : …`), et `swipl` sort en échec. Restent hors contrôle, annoncés par
`PLUNIT-SAUT-HORS-CONTROLE` : les graines variables facultatives, l'acceptation D0 à sortie figée
(`OEDIPAMAAS_D0_ACCEPTATION=1`), les chaînes sur extraits (`*_chaine_ci`, jouées par `tests.yml`), l'index complet de l'héritage
(facultatif, ci-dessous), les tests liés à la graine par défaut, le groupe synthétique réservé aux exécutions sans base et ceux
qui demandent une capacité du système (`regr_s9`, lancement de `swipl`).

**Référence figée de `test_etiquettes`** (`etiquettes_sortie_figee`) : elle ne se joue que sur la base de son relevé, `base_ref_0101`.
Elle a été relevée le 1/1/2027 sous le protocole 1.10 par le commit `0caec6c4`, qui ne connaît pas l'option
(`/mnt/project-files/etiquettes_reference_0101/`). Quand la base de référence ou la sortie change, elle se relève de même, sur un
code sans l'option ; à défaut, le saut est un échec en mode « données exigées ».

**Données du banc et du vérificateur, archivées (originales)** sous `/mnt/project-files/tests_base_integrale/donnees_banc_0101/`
(mode d'emploi dans `LISEZMOI.md`) : `OEDIPAMAAS_P2_BASE`, `…_P2_K`, `…_K_COMPILE`, `…_P2_ENTREE`, `…_APPELS_VERIF`
(`verificateur_p2_101.tar.xz` ; sur le code actuel, prendre la base en vigueur pour `P2_BASE`) et `OEDIPAMAAS_DONNEES_RANGS`
(`rangs_essai_131_141.tar.xz`, dossier `essai/` : les K de `test_rangs_spec` ; `modes_2612/cout_modes.tar.xz` n'en contient que des
liens). Seul `OEDIPAMAAS_CODE_ORIGINE` se reconstruit : `git archive 6aabd9f4` (non essayé).

**Autres données.**
- FCR : paire v0.8.1. « Après » : `index_apres/stanza/` de l'archive
  `/mnt/project-files/fidelite_complements_3012/implementation_v81/fcr_implementation_v81.tar.xz`
  (`OEDIPAMAAS_INDEX_APRES_FCR`, `…_DEFINITIONS_APRES_FCR`) ; « avant » : `/mnt/project-files/base_ref_3012s/base`
  (`…_INDEX_AVANT_FCR`, `…_DEFINITIONS_AVANT_FCR`). `base_ref_3112t`, indiquée auparavant, porte déjà la raison FCR : avec elle,
  les deux comparaisons échouent (1/1).
- `test_meme_sens_independant` : `OEDIPAMAAS_K_COMPLET_ESSAI` et `…_K_ATTESTEES_ESSAI`, les K `k_att_0101/complet` et
  `k_att_0101/attestees_seules` de `/mnt/project-files/chemin_2612/expressions_figees_0101/travail.tar.xz`.
- `test_verificateur_p2_conformite`, groupe `reelles` : le lancer avec `-g 'set_test_options([output(always)]),run_tests(reelles)'` ;
  sans cette option, la capture de la sortie par plunit refuse `set_stream/2`.
- `OEDIPAMAAS_BASE_AVANT` sert à deux tests, avec deux sens. `test_coord_classes_spec` : la base courante (son défaut).
  `test_rp_v3_spec` : la base d'avant R-P, dont le dossier d'origine (`lot_rp/bases/avant`) est introuvable ; substitut possible,
  à confirmer : `base_ref_2412b` ou `base_ref_2512`. Ne pas la poser pour les deux à la fois.
- Sur la branche `donnees/banc-graphes` (présence vérifiée) : `OEDIPAMAAS_LISTE_LOT3`
  (`lot3_mesures/prepositions_lieu/lignes_compilee_lieu_instrument.tsv`), `OEDIPAMAAS_RETENUS_LOT2` (`retenus_conditions.tsv`),
  `OEDIPAMAAS_LOT1_BORNES` (`triage_1512/`, dont `LOT1_candidats_L11.tsv`) ; et `etudes_2012/chantier_r/n_prototype/`
  (sous `/home/user/donnees/ressources/`). Cet état archivé contient trois scripts (`n_controle/*.py`) : le test de `test_separation_couches`
  qui exige « aucun code » y échoue, sur `main` comme ailleurs.

**Données perdues** (chantier A, PR 38 à 58) : `OEDIPAMAAS_INDEX_AVANT`, `…_INDEX_APRES` (celui du chantier A ; l'héritage reconstruit le sien, ci-dessous), `…_INDEX_AVANT_LOT1`,
`…_INDEX_APRES_LOT1`, `…_INDEX_AVANT_LOT2`, `…_INDEX_APRES_LOT2`, `…_INDEX_AVANT_F5A`, `…_INDEX_SANS_C14`, `verdicts.tsv` du lot 2.
Les K verticaux NOYAU 0.4 (`test_k_verticale`, `test_commande_04`) sont perdus aussi : l'AAT `explicit.zip` d'origine (sha
`8330c9f3…`) n'est plus servi, pas de reconstruction à l'identique. `OEDIPAMAAS_INDEX_C14` reste sans archive. Les tests
correspondants restent sautés et visibles (des échecs nommés en mode « données exigées ») : ils ne sont jamais comptés réussis.
Enfin `libelles_lus.qlf`, qu'une base de référence ne porte pas (`test_analyse_corrigee_base`), n'est pas archivé.

Deux données ont un chemin fixe, sans variable ; elles se restaurent à la main :

```bash
mkdir -p /home/user/donnees/k/iconclass_04/graines /home/user/donnees/ressources
cp /mnt/project-files/pivot_022_2612/graines/graines.pl /home/user/donnees/k/iconclass_04/graines/
cp -r /mnt/project-files/canal_sujets_lots_2212/wikidata_iconclass_2012 /home/user/donnees/ressources/
```

## Archives et restauration

- `/mnt/project-files/tests_base_integrale/tri_3112/` : index reconstruits et liste C24 (`donnees_tri_3112.tar.xz`,
  `SHA256SUMS` ; provenance dans `TRI.md`, décisions dans `DECISIONS_TRI.md`) ;
- `/mnt/project-files/donnees_1912/base/` et `/mnt/project-files/campagne_b_rp/base_dr_e7e1e44d/apres/`, avec le lexique des noms joints
  de `/mnt/project-files/tests_base_integrale/heritage_rp/` (provenance dans son `LISEZMOI.md`) ;
- la mesure du lot 3 : branche `origin/donnees/banc-graphes`.

Depuis la racine du dépôt, `BI` étant la base intégrale contrôlée :

```bash
D=/home/user/donnees/tests_base_integrale ; A=/mnt/project-files/tests_base_integrale/tri_3112
(cd $A && sha256sum -c SHA256SUMS)
mkdir -p $D/tri_3112 $D/lot3_mesure $D/base_rp_avant_eh $D/base_ref_d0b
tar -xJf $A/donnees_tri_3112.tar.xz -C $D/tri_3112
git archive origin/donnees/banc-graphes campagnes/etudes/compilation_A_1412/lot3_mesures/prepositions_lieu \
  | tar -x -C $D/lot3_mesure --strip-components=5
(cd $D/lot3_mesure && sha256sum -c --quiet SHA256SUMS.txt)
cp -L /mnt/project-files/campagne_b_rp/base_dr_e7e1e44d/apres/* $D/base_rp_avant_eh/
cp /mnt/project-files/tests_base_integrale/heritage_rp/noms_joints_index.pl $D/base_rp_avant_eh/
cp /mnt/project-files/donnees_1912/base/* $D/base_ref_d0b/
for f in "$BI"/*; do [ -e $D/base_ref_d0b/${f##*/} ] || cp "$f" $D/base_ref_d0b/; done   # iconclass, wordnet, etc.
mkdir -p $D/k_production_p1
cat /mnt/project-files/k_production_2612/passe1.tar.xz.part* | tar -xJf - -C $D/k_production_p1
tar -xJf /mnt/project-files/registre_ressources_110/registre_ressources_1_1_0.tar.xz -C $D
mkdir -p $D/wolf $D/wnprolog
cp /mnt/project-files/donnees_1912/ressources/omw/omw-1.4/fra/wn-data-fra.tab $D/wolf/
tar -xJf /mnt/project-files/conservation_integration_2412/sources_publiques.tar.xz -C $D/wnprolog prolog
```

## Lancement

`OEDIPAMAAS_UDPIPE` et `OEDIPAMAAS_MODELES` posées comme d'ordinaire ; `OEDIPAMAAS_INDEX_PERIME=accepter` seulement si la
base intégrale est d'un code antérieur. Pour le contrôle avant fusion, ajouter `export OEDIPAMAAS_EXIGER_DONNEES=1` et
jouer les fichiers de `outils/ci/tests_sautes.tsv` au lieu des sept ci-dessous.

```bash
export LANG=C.UTF-8 OEDIPAMAAS_BASE=$BI ; . outils/ci/env_base_integrale.sh
cd tests/plunit
for f in designation_relationnelle_spec c24_parenthese_gabarit_spec lot3_detecteurs_spec heritage_noms d0b_genres d_r_recit inv_nec_base; do
  swipl -g "use_module('../plunit_sauts.pl')" -g installer_plunit_sauts -g run_tests -t halt test_$f.pl || echo "ECHEC $f"
done
```

**Aucun échec attendu.** `heritage_noms_invariant_stanza:aucune_ligne_ne_gagne_compilee_73A237_en` était annoncé ici en
échec ; l'annonce est retirée depuis DEG (FCR v0.9) : le comparatif de cette ligne n'est plus tenu pour représenté par son
seul lemme, la ligne est `partielle` et l'invariant « aucune ligne ne gagne `compilee` » tient. Tout échec est un résultat.

Héritage, code de retour : une donnée d'acceptation absente ou refusée fait échouer le test nommé
`heritage_noms_donnees:donnees_d_acceptation_presentes_et_chargees` et `swipl` sort avec le code 1 (et non le code 2
de l'ancienne erreur de setup ; écart accepté par l'orchestrateur). Le message affiche l'erreur du chargement : une
régression du code qui le ferait échouer apparaît sous ce même test.

## Index complet de l'héritage (facultatif, environ 7 minutes)

Le groupe `heritage_noms_index_complet` compare l'index d'avant à un index construit **par le code testé** : ce n'est pas une
donnée figée, il se refait à chaque contrôle. Sans `OEDIPAMAAS_INDEX_APRES`, le groupe est sauté et le dit.

```bash
cp -r $D/base_rp_avant_eh /tmp/eh_apres ; rm /tmp/eh_apres/requetes_index.*
swipl outils/base/reconstruire_chaine.pl /tmp/eh_apres --depuis=requetes_index --udpipe --base-ci
export OEDIPAMAAS_INDEX_APRES=/tmp/eh_apres/requetes_index.pl
```

La reconstruction sort ici avec le code 2 (`chaine_non_acceptee`) : les libellés lus restent ceux d'origine, ce qui est
voulu ; `requetes_index.pl` doit avoir été écrit (81 394 lignes compilées).
