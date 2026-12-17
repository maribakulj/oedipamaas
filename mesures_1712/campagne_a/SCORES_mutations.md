# Campagne A, lot A5 : scores des mutants et des mutations de K (KSA-2)

Source : `SPEC_CAMPAGNE_A.md`, § 5 (score), § 7 ligne A5. Juges : les attendus figés d'A1 (`tests/plunit/donnees_campagne_a/ksa_cas.pl`) et l'oracle O1 ; aucun attendu n'a été écrit ni modifié. Tout vient de `tests/mutations/` et de `tests/plunit/campagne_a/ksa_juge.pl`, `ksa_mk.pl` (reproductible : voir la fin). Les nombres de ce fichier sont lus des fichiers de résultats (`resultats/`), non recopiés.

## Manifeste

- jeu : KSA-2 ; HEAD du dépôt (base du lot) : `2be3c828af86604f337c7a97c8596b38d581752e` (le lot A5 est un commit local par-dessus) ; SWI-Prolog : `SWI-Prolog version 11.0.3 for x86_64-linux` ; Python : `3.13.18`
- SHA-256 `tests/plunit/donnees_campagne_a/ksa_cas.pl` : `ec035818d097de8055a957a963c4e6df725f5066fbaccaae30dd197cd6a6084e`
- SHA-256 `tests/plunit/campagne_a/ksa_juge.pl` : `8ae023fa0737021b3ba72e693ea70216dc53c13fcdc3184a2496afc132d4a79b`
- SHA-256 `tests/plunit/campagne_a/ksa_mk.pl` : `764028af7812316699c7a12f45b44376c360a4a9baa22f7a6f587ea95f323bdb`
- SHA-256 `tests/mutations/mutants.py` : `2a14f7f13eee42a1803c5552c87e4427539a47cec9ae3eb533a81d568aac636d`
- SHA-256 `tests/mutations/juge_o1.py` : `f94144a196236dbd8f00dd43cf3575ec107adb1ce9f0ee0b4865657e666feb04`
- SHA-256 `tests/mutations/mk_o1.py` : `83fc00b3a6096a38741ec752f210714c27412df007565bf6a2d3346c89193018`
- SHA-256 `tests/oracle/oracle_noyau_04.py` : `e493a42f88514fe311e0805dee78dc99ff6d21e596e112c6ae3c4652c8bf4cf7`
- SHA-256 `/home/user/donnees/campagne_a/KSA-2/ksa1/instances.jsonl` : `ea7f9d3fc647e8e850fec9c06ee2cf4b4960f51f0fc485f236294588cdb0f0d6`
- SHA-256 `/home/user/donnees/campagne_a/KSA-2/mutants/resultats/attendus.jsonl` : `0b16fe7663a8574fbacdb2286651a728c34fd2c289250afb0b83ff4c69511f92`

## 0. L'original (la condition du jugement)

Le juge du noyau (harnais d'A2 + attendus d'A1) rend sur le noyau du dépôt : {'ok': 155, 'non_juge': 19} sur 174 instances de KSA-2 ; le juge d'O1 (adaptateur `juge_o1.py`) : {'ok': 155, 'non_juge': 19}. **Aucun écart sur l'original** : un mutant n'est jugé que contre un original conforme. Les instances `non_juge` sont dites, jamais ignorées : interrupteurs `inc(_)` (le noyau n'en a pas : jugés par O1), politiques à index absent, K à fondement absent/multiple (O1 ne les représente pas), `inc6_couple` (absent d'O1), instances sans attendu écrit par A1 (mode `attestees_seules` de certains cas F8, F9, F10).

Non jugées par le juge du noyau : aucun_attendu : 11, saute : 8.

## 1. Score du § 5 (mutants non équivalents tués, chacun par au moins un cas ciblé)

| famille | mutants | tués | survivants | en attente | non chargés | équivalents démontrés |
|---|---|---|---|---|---|---|
| MN | 17 | 17 | 0 | 0 | 0 | 0 |
| MO | 5 | 5 | 0 | 0 | 0 | 0 |
| MC | 5 | 0 | 0 | 0 | 0 | 0 |

**Score mesuré (MN + MO, § 5.2 et § 5.4) : 22 / 22 = 100.0 %.** Les mutants du constructeur (MC1 à MC5) sont « **en attente d'A6** » : ils dépendent de la couche C (`oedipamaas/k/configs/synthetique_a.pl`, lot A6, non fait) ; leurs copies sont écrites et se chargent, leur mesure sur les attendus `ksa_c_*` d'A1 reste à faire (non comptés dans le score ci-dessus).

Mutants supplémentaires (lectures plus fines, hors du tableau du § 5) : MN6a (tue), MN6b (tue). Aucun mutant n'est déclaré équivalent : aucune démonstration d'équivalence n'a été nécessaire ou possible (le seul survivant est non équivalent, § 3).

## 2. Le détail : quel cas ciblé tue quel mutant

`tué par` : les cas ciblés de KSA-2 dont l'instance, conforme à son attendu sur l'original, ne l'est plus sur le mutant (ils sont tous cités ; une même instance peut être un mode ou une variante du cas). `spec` : les tueurs que le § 5 annonce ; `✗` : annoncé mais non tueur ici (le cas ne sépare pas le mutant : écart de la spécification de campagne, pas du noyau) ; `hors KSA-2` : un test existant du noyau (`t2_20`), non rejoué ici. `MK` : violations des mutations de K (`ksa_mk.pl`, KSA-2) rejouées sur le mutant (voie supplémentaire, non comptée).

| mutant | description | statut | tué par | spec | MK |
|---|---|---|---|---|---|
| MN1 | INC-5 sans B5 : lies_inc5/3 ne regarde plus certainement_distincts/4 (alias quelconques seuls) | tué | cf_01, cf_02 | cf_01 ✓; cf_02 ✓ | 2 violations |
| MN2 | INC-6 retirée : inc6_violee/5 échoue toujours | tué | cf3_01, cf3_02, cf3_03, cf3_04 | cf3_01 ✓; cf3_04 ✓ | 0 violations |
| MN3 | INC-6 remplacée par INC-6^arête : composantes d'alias sans arête réfutée | tué | cf3_01 | cf3_01 ✓ | 0 violations |
| MN3b | INC-6 remplacée par INC-6^couple : violée seulement si tout couple de Comp(A) U Comp(B) est relié au sens de B5 (lies_inc5) | tué | cf3_01, cf3_02 | cf3_02 ✓ | 0 violations |
| MN4 | INC-5 étendue retirée (aux appuis de nom) : seule INC-5 sur les hypothèses designation_supposee reste | tué | cf26_01, cf26_03, cf26_05, cf26_06, cf_01, cf_02, cf_03, f4_08, f9_02 | t2_20 (hors KSA-2); cas F9 ✓ | 0 violations |
| MN5 | B4 retiré : la promotion d'un alias supposé n'est plus contrôlée contre INV-K5 (inv_k5_promu_violee/2 inopérant) | tué | cf_01, cf_02, cf_04, cf_05, f8_01, f8_02 | cf_04 ✓ | 9 violations |
| MN6 | une clôture non certaine comptée comme certaine : exhaustif visible proposé/contesté ET exhaustif absent comptés `certain` (exh_des_calcul/4) | tué | ca_01, ca_04, ca_05, ca_06, ca_07, cf26_01, cf26_03, cf26_04, cf26_05, cf26_06, ch_02, ch_03, ci_02, f1_01, f1_03, f1_05, f1_06, f2_05, f4_05, f4_06, f6_03, f9_02 | ca_01 ✓; ca_04 ✓; ca_05 ✓; ch_02 ✓; ch_03 ✓ | 215 violations |
| MN6a | MN6, lecture fine (a) : seule une clôture VISIBLE de fondement hypothèse (proposée, contestée) est comptée certaine | tué | ca_04, ca_05, f1_05, f1_06 | ca_04 ✓; ca_05 ✓ | 39 violations |
| MN6b | MN6, lecture fine (b) : seule l'ABSENCE de clôture est comptée certaine (la présence d'un individu clôt sa clé) | tué | ca_01, ca_04, ca_05, ca_06, ca_07, cf26_01, cf26_03, cf26_04, cf26_05, cf26_06, ch_02, ch_03, ci_02, f1_01, f1_03, f1_05, f1_06, f2_05, f4_05, f4_06, f6_03, f9_02 | ca_01 ✓; ch_02 ✓; ch_03 ✓ | 176 violations |
| MN7 | un postulat compté comme non certain (lecture P-1 (b)) : certain_fondement/1 ne reconnaît que attestee/1 | tué | ca_03, ca_06, cf26_05, cp_01, cp_02, f2_04, f4_03, f6_03, f7_01, f7_02, f8_02 | ca_03 ✓; cf26_05 ✓ | 169 violations |
| MN8 | B1 retiré : postulats_de_preuve/3 ne liste plus les postulats des faits des contraintes | tué | cp_01, f4_03, f7_02 | ca_03 ✗; cp_01 ✓ | 4 violations |
| MN9 | « par la clé » sans le test d'exhaustivité de LQ | tué | ci_02 | ci_02 ✓ | 0 violations |
| MN10 | G1 retirée : la politique est consultée aussi pour un atome nom (sous politique adverse) | tué | cf26_06 | cf26_06 ✓ | 0 violations |
| MN11 | une chaîne de désignation dont un designe non certain ne porte pas d'hypothèse de connaissance : faits_chaine_nom/7 omet les faits designe des extrémités | tué | ca_06, f6_03 | ca_06 ✓ | 3 violations |
| MN12 | distinction documentaire aux alias quelconques au lieu des alias certains (tous_distincts/4) | tué | f4_09 | cf_05 ✗; cf_06 ✗ | 0 violations |
| MN13 | contrôle INV-K5 retiré (controler_inv_k5/1 ne lève plus) | tué | ca_08, f10_01, f10_02 | ca_08 ✓ | 22 violations |
| MN14 | contrôle INV-X1 retiré (controler_inv_x1/1 ne lève plus) | tué | ca_07 | ca_07 ✓ | 114 violations |
| MN15 | parcours remplacé par le critère A (deux phases : la première combinaison sans hypothèse s'il en existe, sinon la première) | tué | cf26_01, cf26_03, cf26_05, cf26_06, f9_02 | cf26_01 ✓; cf26_03 ✓ | 0 violations |
| MN16 | designation_supposee omise sous clôture absente (R1 : Extra = none dans tous les cas) | tué | ca_01, ca_04, ca_05, ca_06, ca_07, ch_02, ch_03, f1_01, f1_03, f1_05, f1_06, f2_05, f4_06, f6_03 | ca_01 ✓; ch_02 ✓ | 220 violations |
| MC1 | une clôture postulée compilée avec attestee/1 (fondement_des/5) | non mesuré | | | |
| MC2 | une clôture compilée pour toute clé portée par des individus (présence => exhaustivité) | non mesuré | | | |
| MC3 | INV-X2 ignoré pour les désignations : la liste déclarée n'est plus comparée à Dom(L, Cle) | non mesuré | | | |
| MC4 | un alias proposé (ou contesté) compilé comme attesté : tout alias non rejeté est émis | non mesuré | | | |
| MC5 | jugement d'essai sans usage(tests) : le manifeste d'un K d'essai porte usage(normal) | non mesuré | | | |
| MO1 | B5 désactivé (INC-5 d'avant B5 : alias quelconques seuls) | tué | cf_01, cf_02 ; pytest A3 : 3 échecs (test_cf_01_02_b5_un_alias_refute_ne_relie_rien[cf_01_proposee], test_cf_01_02_b5_un_alias_refute_ne_relie_rien[cf_02_contestee], test_cf_01_b5_est_un_interrupteur_de_diagnostic) | différentiel sur F8 (hors KSA-2) |  |
| MO2 | INC-6 aux alias certains seulement (composantes d'alias certains) | tué | cf3_01, cf3_03 ; pytest A3 : 5 échecs (test_cf3_01_amnon_inc6_perd_une_certification_par_exces_de_prudence, test_cf3_03_amnon_sans_distincts_complet_plus_prudent_que_attestees_seules, test_le_comportement_par_defaut_ne_change_pas, test_f3_p1_inclusion_des_certifications_et_couverture…) | différentiel sur F3 (hors KSA-2); différentiel sur F8 (hors KSA-2) |  |
| MO3 | clôture proposée (ou contestée) comptée comme certaine (exh_designe_certain) | tué | ca_04, ca_05, f1_05, f1_06 ; pytest A3 : 2 échecs (test_ca_04_05_cloture_non_certaine_vaut_absence[ca_04_proposee], test_ca_04_05_cloture_non_certaine_vaut_absence[ca_05_contestee]) | différentiel sur F1 (hors KSA-2); différentiel sur F7 (hors KSA-2) |  |
| MO4 | postulats des contraintes omis (faits d'une distinction documentaire absents des faits de la solution) | tué | cp_01, f4_03, f7_02 ; pytest A3 : 2 échecs (test_cp_01_la_cloture_postulee_d_un_nom_hors_du_plus_petit_candidat_est_listee, test_aff_1_les_faits_distincts_et_alias_postules_d_une_contrainte_documentaire) | différentiel AFF-1 (hors KSA-2) |  |
| MO5 | recherche exhaustive qui s'arrête à la première combinaison valide | tué | cf26_01, cf26_05, f9_02 ; pytest A3 : 3 échecs (test_f26_p4_controle_positif_une_incompletude, test_f26_cloture_postulee_la_combinaison_nulle_cite_les_postulats, test_f26_couverture_du_generateur_du_motif) | contrôle F26-P4 (hors KSA-2) |  |

Tueurs annoncés par le § 5 qui ne séparent pas le mutant : MN8 / ca_03, MN12 / cf_05, MN12 / cf_06. MN12, MN8 est tué par d'autres cas (voir le tableau). 

## 3. Survivants (résultat, non échec masqué)

Aucun.

## 4. Mutations de K (MK1 à MK11, § 5.1)

Score attendu : 100 % des mutations de K conformes à leur effet exigé. Vérifiées sur le noyau (`ksa_mk.pl`) : chaque site est calculé sur les marques de K, jamais sur une sortie ; l'effet vient du § 5.1 (voir l'en-tête de `ksa_mk.pl` pour le détail et les lectures). `sites` : les mutations appliquées ; `mordants` : sites où l'observation du noyau (statut, hypothèses, liens, postulats, erreur) change (un opérateur sans site mordant ne prouve rien) ; `écarts spec` : voir ci-dessous.

| opérateur | KSA-2 : sites | mordants | conformes | écarts spec | violations | gén. 17120001 : sites | mordants | conf. | écarts | viol. | gén. 17120002 : sites | mordants | conf. | écarts | viol. | gén. 17120003 : sites | mordants | conf. | écarts | viol. |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| MK1 | 22 | 22 | 22 | 0 | 0 | 1622 | 1622 | 1622 | 0 | 0 | 1612 | 1612 | 1612 | 0 | 0 | 1624 | 1624 | 1624 | 0 | 0 |
| MK2 | 214 | 100 | 198 | 16 | 0 | 17416 | 8345 | 16821 | 595 | 0 | 17484 | 8310 | 16951 | 533 | 0 | 17217 | 8143 | 16619 | 598 | 0 |
| MK3 | 214 | 78 | 214 | 0 | 0 | 17416 | 7138 | 17416 | 0 | 0 | 17484 | 7033 | 17484 | 0 | 0 | 17217 | 6919 | 17217 | 0 | 0 |
| MK4 | 248 | 120 | 248 | 0 | 0 | 25718 | 12724 | 25718 | 0 | 0 | 25694 | 12739 | 25694 | 0 | 0 | 25379 | 12526 | 25379 | 0 | 0 |
| MK5 | 240 | 182 | 240 | 0 | 0 | 24318 | 17204 | 24318 | 0 | 0 | 24358 | 17242 | 24358 | 0 | 0 | 24071 | 16991 | 24071 | 0 | 0 |
| MK6 | 30 | 14 | 30 | 0 | 0 | 2074 | 762 | 2074 | 0 | 0 | 2156 | 836 | 2156 | 0 | 0 | 2126 | 776 | 2126 | 0 | 0 |
| MK7 | 5 | 2 | 5 | 0 | 0 | 282 | 0 | 282 | 0 | 0 | 292 | 0 | 292 | 0 | 0 | 274 | 0 | 274 | 0 | 0 |
| MK8 | 456 | 0 | 456 | 0 | 0 | 56122 | 0 | 56122 | 0 | 0 | 56082 | 0 | 56082 | 0 | 0 | 56008 | 0 | 56008 | 0 | 0 |
| MK9 | 252 | 12 | 252 | 0 | 0 | 30196 | 2310 | 30196 | 0 | 0 | 30196 | 2352 | 30196 | 0 | 0 | 29926 | 2250 | 29926 | 0 | 0 |
| MK10 | 74 | 38 | 74 | 0 | 0 | 8042 | 4552 | 8042 | 0 | 0 | 8018 | 4539 | 8018 | 0 | 0 | 8076 | 4530 | 8076 | 0 | 0 |
| MK11 | 80 | 16 | 80 | 0 | 0 | 9000 | 2312 | 9000 | 0 | 0 | 9000 | 2342 | 9000 | 0 | 0 | 9000 | 2304 | 9000 | 0 | 0 |

**Score MK (noyau, tous jeux) : 575593 conformes, 1742 écarts de spécification, 0 violations, sur 577335 sites (99.70 % conformes au sens strict ; 100.00 % si l'écart de spécification de MK2 est admis). Les écarts hors MK2 : 0.**

Clauses jugées par l'oracle O1 (`mk_o1.py`) : MK6 (ii) existence d'une combinaison sans hypothèse et (iv) INC-5 par couple ; MK4 : F26-P1 (aucune incomplétude sans clôture certaine de LT) : KSA-2 {('mk4_f26p1', 'conforme'): 153, ('mk6', 'conforme'): 30} ; générés {('mk4_f26p1', 'conforme'): 54000, ('mk6', 'conforme'): 6356}.

Mesures et limites :
- **MK2 : écarts de spécification, à décider** (non comptés conformes, non cachés). Le § 5.1 dit « jamais plus fort ». Lu littéralement, c'est faux dans deux cas que le contrat lui-même prévoit : (a) un passage vers `etablie_sous_hypotheses` depuis un statut moins élevé du tableau de NOYAU.md § 4.4 (`contradictoire` : la négation d'un nom exige une clôture certaine ; `inconnue` : CI-02, § 2.5, « sans aucune clôture : etablie_sous_hypotheses par la clé ») ; une clôture que K ne certifie plus rend possible une conclusion conditionnelle ; (b) `etablie_sous_hypotheses` -> `etablie` à au moins deux atomes nom : l'incomplétude F-26 (le parcours rend la première combinaison, qui dépend de ce que K certifie ; la note de F2-P1 le dit pour K', MK9 et MK10 prévoient l'exception, MK2 non). Aucun site ne fait passer un statut quelconque à `etablie` hors de ces deux mécanismes. Proposition : « jamais plus fort au sens de `etablie` (certification sans hypothèse), hors incomplétude F-26 ». C'est une décision de rédaction pour l'orchestrateur.
- **MK7 (arête réfutée sur un chemin)** : la clause « jamais une violation de S-1 » demande l'oracle sémantique O2 (lot A4), absent de cette base : **non évaluée**. Ce qui l'est : K' valide, noyau et référence d'accord (aucun constat du harnais). Le compte des sites est petit (les conflits non isolés sont rares dans les générateurs d'A2).
- **MK11** : (b2) n'est pas affirmée (Q-A2). Vérifié : aucune hypothèse de connaissance en `attestees_seules` ; EX-2 pour toute clé dont un `designe` non certain est visible en `complet` (INV-K4 étendu).
- **MK9, MK10** : le passage entre `etablie` et `etablie_sous_hypotheses` n'est toléré qu'à au moins deux atomes nom (F26-P2) ; l'exception n'a servi à aucun site (aucun passage de statut).
- **MK1, MK5, MK6** n'ont de sites que dans les familles qui les portent (F8, F10, F7) ; MK6 (i) et (iii) sont jugés sur le noyau, (ii) et (iv) sur O1.
- Les mutations de K rejouées sur chaque mutant du noyau (colonne `MK` du § 2) montrent que les effets ne sont pas vides : par exemple les mutants MN6, MN7, MN13, MN14, MN16 sont vus aussi par MK.

## 5. Reproduire

```
export LANG=C.UTF-8
# l'export d'A2 (instances) : swipl -g main -t halt tests/plunit/campagne_a/ksa_cli.pl -- exporter --sortie /home/user/donnees/campagne_a/KSA-2
python3 tests/mutations/appliquer.py            # écrit les copies modifiées, les diff et les empreintes sous mutants/<id>/
python3 tests/mutations/mesurer.py --indicatif-mc   # juge chaque mutant (arbres de travail temporaires) -> mutants/resultats/
python3 tests/mutations/mesurer_mk.py --graines 17120001,17120002   # MK1 à MK11 (noyau et O1)
python3 tests/mutations/scores.py               # ce fichier
# variables : OEDIPAMAAS_KSA_GRAINES (graines du générateur), OEDIPAMAAS_KSA_MK_GRAINE (permutations de MK8) : une graine variable est reproductible en la donnant
```

