# Campagne A, lot A5 : mutations (SPEC_CAMPAGNE_A.md, § 5, § 7 ligne A5)

Aucun mutant n'est dans le dépôt : `mutants.py` ne contient que des remplacements de texte ; les copies modifiées, les diff et les empreintes sont écrits sous
`/home/user/donnees/campagne_a/KSA-1/mutants/<id>/`. Le tableau des scores est `/home/user/donnees/campagne_a/KSA-1/mutants/SCORES.md`.

| fichier | rôle |
|---|---|
| `mutants.py` | MN1 à MN16 et MN3b (noyau), MC1 à MC5 (constructeur, en attente de la couche C : lot A6), MO1 à MO5 (oracle O1), et deux lectures fines (MN6a, MN6b) |
| `appliquer.py` | écrit les copies, `diff.patch`, `SHA256SUMS`, `mutant.json` ; un remplacement qui ne s'applique pas exactement une fois est une erreur |
| `mesurer.py` | juge chaque mutant dans un arbre de travail temporaire (copie du dépôt) : noyau par `tests/plunit/campagne_a/ksa_juge.pl` (attendus figés d'A1), O1 par `juge_o1.py` et `tests/test_oracle_campagne_a3.py` ; un mutant est tué s'il fait échouer une instance qui réussissait sur l'original |
| `juge_o1.py` | juge d'O1 sur les instances exportées par A2 et les attendus d'A1 (les attendus ne sont jamais modifiés) |
| `mesurer_mk.py`, `mk_o1.py`, `../plunit/campagne_a/ksa_mk.pl` | mutations de K (MK1 à MK11) : sites, effets exigés, noyau et O1 ; graine fixe et `OEDIPAMAAS_KSA_GRAINES`, `OEDIPAMAAS_KSA_MK_GRAINE` |
| `cas_proposes.pl` | cas ciblés PROPOSÉS pour les mutants survivants (non ajoutés à `ksa_cas.pl` ; sans attendu écrit d'après une sortie) |
| `scores.py` | écrit `SCORES.md` d'après les fichiers de résultats |

Reproduire : voir la fin de `SCORES.md`. Test rapide dans la CI (sans `/home/user/donnees`) : `tests/test_mutations_campagne_a.py`.
