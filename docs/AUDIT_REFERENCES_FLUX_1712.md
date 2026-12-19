# Relevé a posteriori des écarts de `test_chaine_ci_flux.py` (F-5 (a), lots 1 et 2), 17/12

Demandé par la propriétaire le 17/12, après la fusion de la PR #54 (F-5 (a)). Les références de la commande en flux
(`tests/donnees_flux/`) ont été refaites trois fois : par F-5 (a) (`2a2ac60`), par le lot 1 (`6d3530c`) et par le lot 2 (`5042e3f`).
Ce relevé dit, pour chaque écart, ce qui a changé dans les références et de quelle nature est le changement.

Méthode : différence profonde, champ par champ, entre les fichiers de référence avant et après chaque commit (les sorties JSONL
décompressées, les manifestes) ; les codes sont appariés par notation. Les libellés des codes touchés par F-5 (a) sont lus dans
la base de la CI. Aucune sortie du moteur n'a été produite pour ce relevé.

## 1. Les cinq échecs de la CI de F-5 (a)

Exécution sur `370529a` (avant `2a2ac60`), job `chaine-complete-sur-extraits` ; les jobs de compatibilité ont échoué sur les mêmes tests.

| test | lot | ce qui diffère |
|---|---|---|
| `test_b_la_sortie_est_identique_a_la_reference_octet_pour_octet[avec_fautes]` | 6 lignes | `versions.base` des 6 lignes |
| `test_b_la_sortie_est_identique_a_la_reference_octet_pour_octet[descriptions_ci]` | 10 lignes | `versions.base` des 10 lignes ; 7 codes (ci-dessous) |
| `test_b_le_manifeste_et_le_recapitulatif_sont_ceux_de_la_reference[avec_fautes]` | manifeste | `versions.base` |
| `test_b_le_manifeste_et_le_recapitulatif_sont_ceux_de_la_reference[descriptions_ci]` | manifeste | `versions.base` |
| `test_b_le_mode_texte_est_celui_de_la_reference` | 1 ligne | `versions.base` |

Aucun autre champ ne diffère, dans aucun des cinq fichiers.

## 2. Classement des différences

**Champs nouveaux du protocole 1.3 : aucun.** Les tests comparent la projection 1.3 vers 1.2 de la sortie à une référence 1.2.
Ni la projection (`tests/projection_1_3_vers_1_2.py`) ni la normalisation de `test_chaine_ci_flux.py` n'ont été modifiées par F-5 (a)
ou les lots 1 et 2 : seuls deux docstrings de ce fichier changent, pour citer la provenance. Aucune projection de compatibilité
n'a donc été modifiée.

**Métadonnée de version : `versions.base`, partout.** Seule l'empreinte de l'index des requêtes change
(`requetes sha256:c1a557…` vers `dd6c06…`) ; Iconclass et WordNet ne changent pas. F-5 (a) recompile la condition nécessaire,
donc l'index change. C'est le seul écart de quatre des cinq tests.

**Changement sémantique : 7 codes dans `descriptions_ci`** (4 notations), et seulement trois champs par code.

| ligne | code | libellé (en) | `satisfaction.necessaire` | note ajoutée aux raisons de compilation |
|---|---|---|---|---|
| 2 | 11I3 | the twelve apostles (as a group), *usually* with books or scrolls | true -> null | `limite_necessaire(necessaire_vide)` |
| 2 | 11I4 | evangelists, *usually* with books or scrolls | true -> null | `limite_necessaire(necessaire_vide)` |
| 7, 10 | 13B46 | making things *or* persons invisible | true -> null | `limite_necessaire(alternative_de_portee_incertaine)`, `limite_necessaire(necessaire_vide)` |
| 7, 9, 10 | 41A76 | furniture to lie on *or* in | true -> null | les deux mêmes notes |

La note s'ajoute aussi au détail de `compilation_partielle` dans `raisons_non_etablissement`. Les champs suivants ne changent pas,
pour aucun code : le statut, la qualification, les hypothèses, les preuves, l'exploitabilité, le statut de compilation.

Chacun des 7 vidages relève d'une règle de F-5 (a) (`docs/NECESSAIRE_SEPAREE.md`) : un marqueur facultatif (« usually ») pour 11I3
et 11I4, une alternative (« or ») pour 13B46 et 41A76. En protocole 1.3, ces codes portent `necessaire_etat: "absente"`, distinct
d'un calcul interrompu (F-27).

## 3. Lots 1 et 2 (même relevé)

- **Lot 1 (`6d3530c`, L11s).** `versions.base` partout. 5 codes dans `descriptions_ci` (41C12 aux lignes 7, 9 et 10 ; 46B411 aux
  lignes 7 et 10) : la compilation passe de `partielle` à `compilee`, avec la raison `recuperee(l11_verbe_seul)` au lieu de
  `evenement_sans_participant(v_1_1)`, et l'entrée `compilation_partielle` disparaît de `raisons_non_etablissement`. Le statut
  (`conditionnel`), les hypothèses, la satisfaction et la qualification ne changent pas. C'est un changement sémantique voulu par le
  lot (récupération d'une compilation), pas une métadonnée.
- **Lot 2 (`5042e3f`, C15 à C19).** `versions.base` partout. Un code (47F, ligne 2) : la compilation passe de `compilee` à
  `partielle` avec la raison `repere_temporel_perdu(after)`, et une entrée `compilation_partielle` s'ajoute. Statut inchangé
  (`conditionnel`). Changement sémantique voulu par C18 : il retire une compilation infidèle.

Ces écarts sont ceux que les messages des commits annoncent, ni plus ni moins.

## 4. Sur la manière dont les références ont été refaites

Les références ne sont pas produites par la branche testée. Elles viennent de la version de référence sans flux, à laquelle on
ajoute le seul diff du lot. Les classes d'écart ont été figées avant la production, et une revue indépendante a refait la production.
La référence garde donc son rôle pour la propriété (b) : tout écart qui ne vient pas du lot déclaré (le flux, la projection, un autre
champ) fait toujours échouer le test.

Mais ce diff est précisément le changement testé. Pour les codes listés plus haut, la référence reprend donc le comportement du
lot ; elle ne peut pas le juger. La conformité de ces changements ne repose pas sur les références. Elle repose sur ce relevé, sur les
règles du lot et sur ses propres tests. Pour F-5 (a), les 7 vidages sont conformes aux règles (section 2).

## 5. État de la CI

Sur `2a2ac60` (tête de la PR #54) : tests, chaîne complète et compatibilité SWI-Prolog (stable et devel) verts. Main (`95a908b`,
après les lots 1 et 2) a exactement l'arbre de `5042e3f`, tête de la PR #56, sur laquelle tests, chaîne complète et compatibilité
(stable et devel) sont verts. Les jobs de compatibilité ne tournent pas sur les poussées vers main ; l'identité des arbres les couvre.
