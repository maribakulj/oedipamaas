# Tests plunit sur base intégrale : données, variables, lancement

Six fichiers de `tests/plunit/` demandent, en plus d'une base intégrale, des données d'acceptation figées, hors du dépôt.
Sans `OEDIPAMAAS_BASE`, leurs groupes sur base sont sautés, comme en CI. Avec une base, une donnée absente fait échouer
un test qui nomme la variable : aucun repli sur la base courante.

## Variables

`outils/ci/env_base_integrale.sh` les fait pointer vers `/home/user/donnees/tests_base_integrale/`
(`OEDIPAMAAS_DONNEES_TESTS` pour un autre dossier).

| Variable | Donnée | Test |
|---|---|---|
| `OEDIPAMAAS_C24_INDEX_AVANT` | `requetes_index.pl` d'avant C24 (19/12, sha256 `65c7b649…`) | C24 |
| `OEDIPAMAAS_C24_CANDIDATS` | liste figée reconstruite (`422be3c8…`) | C24 |
| `OEDIPAMAAS_INDEX_AVANT_LOT3`, `…_APRES_LOT3` | index des codes `227b0e48` (`13647723…`) et `d883734b` (`8cde07e3…`) | lot 3 |
| `OEDIPAMAAS_MESURE_LOT3` | `lot3_mesures/prepositions_lieu/` de l'étude | lot 3 |
| `OEDIPAMAAS_HERITAGE_BASE` | base d'avant E-H, libellés lus par UDPipe (`base_ref_2712b`) | héritage |
| `OEDIPAMAAS_HERITAGE_AVANT_STANZA` | index Stanza sans E-H (`de956bc9…`) | héritage, 73A237 |
| `OEDIPAMAAS_BASE_REF_1912` | base des références 1.4 (`donnees_1912/base` complétée) | D0-b A1, D-r R3 |

INV-NEC (`test_inv_nec_base.pl`) ne demande que la base.

## Archives et restauration

- `/mnt/project-files/tests_base_integrale/tri_3112/` : index reconstruits et liste C24 (`donnees_tri_3112.tar.xz`,
  `SHA256SUMS` ; provenance dans `TRI.md`, décisions dans `DECISIONS_TRI.md`) ;
- `/mnt/project-files/donnees_1912/base/` et `/mnt/project-files/base_ref_2712b/base/` ;
- la mesure du lot 3 : branche `origin/donnees/banc-graphes`.

Depuis la racine du dépôt, `BI` étant la base intégrale contrôlée :

```bash
D=/home/user/donnees/tests_base_integrale ; A=/mnt/project-files/tests_base_integrale/tri_3112
(cd $A && sha256sum -c SHA256SUMS)
mkdir -p $D/tri_3112 $D/lot3_mesure $D/base_ref_2712b $D/base_ref_d0b
tar -xJf $A/donnees_tri_3112.tar.xz -C $D/tri_3112
git archive origin/donnees/banc-graphes campagnes/etudes/compilation_A_1412/lot3_mesures/prepositions_lieu \
  | tar -x -C $D/lot3_mesure --strip-components=5
(cd $D/lot3_mesure && sha256sum -c --quiet SHA256SUMS.txt)
cp /mnt/project-files/base_ref_2712b/base/* $D/base_ref_2712b/
cp /mnt/project-files/donnees_1912/base/* $D/base_ref_d0b/
for f in "$BI"/*; do [ -e $D/base_ref_d0b/${f##*/} ] || cp "$f" $D/base_ref_d0b/; done   # iconclass, wordnet, etc.
```

## Lancement

`OEDIPAMAAS_UDPIPE` et `OEDIPAMAAS_MODELES` posées comme d'ordinaire ; `OEDIPAMAAS_INDEX_PERIME=accepter` seulement si la
base intégrale est d'un code antérieur.

```bash
. outils/ci/env_base_integrale.sh ; export OEDIPAMAAS_BASE=$BI
cd tests/plunit
for f in c24_parenthese_gabarit_spec lot3_detecteurs_spec heritage_noms d0b_genres d_r_recit inv_nec_base; do
  swipl -g "use_module('../plunit_sauts.pl')" -g installer_plunit_sauts -g run_tests -t halt test_$f.pl || echo "ECHEC $f"
done
```

**Un échec attendu** : `heritage_noms_invariant_stanza:aucune_ligne_ne_gagne_compilee_73A237_en` (invariant « aucune ligne
ne gagne `compilee` » de l'héritage des noms, en défaut sous la lecture Stanza). Tout autre échec est un résultat.

## Index complet de l'héritage (facultatif, environ 7 minutes)

Le groupe `heritage_noms_index_complet` compare l'index d'avant à un index construit **par le code testé** : ce n'est pas une
donnée figée, il se refait à chaque contrôle. Sans `OEDIPAMAAS_INDEX_APRES`, le groupe est sauté et le dit.

```bash
cp -r $D/base_ref_2712b /tmp/eh_apres ; rm /tmp/eh_apres/requetes_index.*
swipl outils/base/reconstruire_chaine.pl /tmp/eh_apres --depuis=requetes_index --udpipe --base-ci
export OEDIPAMAAS_INDEX_APRES=/tmp/eh_apres/requetes_index.pl
```

La reconstruction sort ici avec le code 2 (`chaine_non_acceptee`) : les libellés lus restent ceux d'origine, ce qui est
voulu ; `requetes_index.pl` doit avoir été écrit (81 394 lignes compilées).
