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

INV-NEC (`test_inv_nec_base.pl`) ne demande que la base.

**Lot 3 : acceptation figée d'un lot clos.** Neuf tests de `lot3_index_complet` lisent l'index d'après archivé
(`comptes_*` (3), `differentiel_ensemble_notation_langue_role`, `differentiel_index_apres_contre_la_liste`,
`invariants_sur_toutes_les_lignes`, `les_deux_lignes_du_paragraphe_3_…`, `aucune_compilee_avec_raison_du_lot`,
`oracle_ici_egale_l_index_d_apres`). Ils vérifient la donnée du code `d883734b`, **pas le code courant**, et ne peuvent pas
détecter une régression de celui-ci : c'est voulu. Le code courant est jugé par les groupes synthétiques, les lignes
réelles et `differentiel_moteur_sur_les_lignes_d_avant`. La garde « index d'après périmé » admet cet index à sa seule somme
sha256 ; tout autre fichier plus ancien que le code reste refusé.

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
```

## Lancement

`OEDIPAMAAS_UDPIPE`, `OEDIPAMAAS_MODELES` et `OEDIPAMAAS_WOLF` posées comme d'ordinaire ; `OEDIPAMAAS_INDEX_PERIME=accepter` seulement si la
base intégrale est d'un code antérieur.

```bash
export OEDIPAMAAS_BASE=$BI ; . outils/ci/env_base_integrale.sh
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
