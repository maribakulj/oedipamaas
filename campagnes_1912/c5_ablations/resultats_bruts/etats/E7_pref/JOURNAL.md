# A-pref sur E7 : journal (campagne c5 du 19/12 ; spécification : docs/mesures/CAMPAGNE_C5_1912.md, § 3)

Rôle : python-engineer (Sonnet). Aucun commit, aucun push. Code de l'état : `/home/user/wt/E7` (853b607, propre avant et après : `git status` vide). `etats/E0…E7` non modifiés
(aucun fichier plus récent que ce dossier). Seule trace hors de `etats/` : `git fetch origin claude/b-prototypes-o123` et un worktree détaché `/home/user/wt/PR50` (A-lex), dont le code n'est pas modifié.

## Justification du langage (ARCHITECTURE_LANGAGES.md, § 5), écrite avant l'implémentation
Le rang d'un sens se lit avec les fonctions du moteur (clés de K, index) : `scripts/rangs_des_appuis.pl` (Prolog). La jointure des JSONL, les comptes et le contrôle de l'invariant sont de
l'outillage d'expérimentation de la campagne, hors du moteur, dans le même registre que `etats/scripts_communs/*.py` : `scripts/filtre_a_pref.py`, `scripts/controle_invariant.py`.

## Commandes, durées, codes
1. Index : `swipl --stack-limit=3g outils/preference/construire_rangs.pl etats/E7_pref/base` (cwd `/home/user/wt/E7`, `ulimit -v 7300000`, `lancer_rangs.sh`, nohup). **170 s, code 0** (`logs/rangs.*`).
   392 001 faits (fr 185 060, en 206 941) ; mesure du 14/12 (§ 13.4) : 391 999 (fr 185 058) : +2, dump DBnary différent. sha256 `rangs_sens.pl` : 15944d9e… `base/` : liens vers les mêmes cibles que `E7/base` + copies des trois produits de la chaîne et leurs empreintes (`E7/base` intacte).
2. Rejeu de la phase B, 4 morceaux reprenables comme `coder_etat_morceaux.sh` de E7 : `lancer_rejeu.sh pref` (`OEDIPAMAAS_DELAI=300`, `--stack-limit=3g`, `ulimit -v 7300000`, mêmes textes `etats/textes/textes.json`, K `E7/k`),
   script `scripts/rejeu_phase_b_pref.pl`, sorties dans ce dossier. **4490 s, code 0** (en 194 s, fr positif 1122 s, fr négatif 1344 s, fr indéterminé 1826 s). Les ids de clés des morceaux sont fusionnés par `fusionner_morceaux.py` (inchangé).
3. **Rejeu supplémentaire, décision de mise en œuvre** : `lancer_rejeu.sh historique` -> `rejeu_historique/` (script `rejeu_phase_b_historique.pl`, **4097 s, code 0**), même base, mêmes réglages, sans politique. Raisons : (a) le champ `ps` de E7 est trié (`sort/2` dans `code_compact/5`) : l'ordre des preuves du noyau, dont dépend « la première preuve », n'y est pas ;
   (b) il sépare l'effet de la politique de celui du délai de 300 s (écart d'ensemble, § invariant).
4. Adaptations des scripts de rejeu (`scripts/rejeu_phase_b_*.pl`, générés par `/home/user/scratch/python-engineer_ablations_e7/faire_scripts_rejeu.py` depuis `E7/scripts/rejeu_phase_b.pl`, échec si une cible n'est pas trouvée exactement une fois ; `diff` des deux : trois blocs) :
   **B1** (les deux) : champ `ordre` ajouté à chaque code (preuves dans l'ordre du noyau, substitution σ, appuis lexicaux résolus langue/catégorie/mot/type/lien/S0) ; `n` et `ps` inchangés. **B2** (pref seulement) : `preference:controler_registre`, `preference:preparer_politique(rang_traduction_cumule, Base, _)` (contrôle de l'empreinte de l'index, aucun repli), option `preference(rang_traduction_cumule)` à `codage:coder/5` (comme la commande), description de l'index dans `passe_rejeu.json`.
5. Normalisation : `normaliser_couples.py` (de `scripts_communs`, inchangé) sur `E7_pref` et `E7_pref/rejeu_historique` -> `couples.jsonl`, `textes_exclus.json`, `resume.json`.
6. Invariant : `scripts/controle_invariant.py` -> `invariant_vs_E7.json`, `invariant_historique_vs_E7.json`, `invariant_pref_vs_historique_rejeu.json`.
7. Rangs : `filtre_a_pref.py appuis` (8 358 appuis distincts) puis `swipl scripts/rangs_des_appuis.pl base appuis_a_ranger.jsonl appuis_rangs.jsonl` (1,7 s, code 0), puis `filtre_a_pref.py filtre ../E7 rejeu_historique . appuis_rangs.jsonl filtre_a_pref.jsonl` (+ `filtre_a_pref.comptes.json`).
8. Tests : `python3 -m pytest -q tests/test_filtre_a_pref.py` : 3 passés (petit cas construit à la main ; couverture exacte des 75 945 couples de E7, sans doublon).

## Contrôle de l'invariant (écarts consignés, non corrigés)
- **Pref contre rejeu historique** (même base, même moment) : mêmes 75 706 couples, **0 statut différent**, 0 écart d'ensemble ; `nombre_hypotheses` diffère pour 24 couples (la politique change le témoin retenu) ; `nombre_preuves`, `exploitable`, `classe_d_usage`, `s1_b2` : 0 différence.
- **Les deux rejeux contre E7** : 75 706 couples sur 75 945 ; **239 couples (0,315 %) de E7 absents des deux rejeux**, tous du texte **fr positif 156**, interrompu par le délai de mur de 300 s dans les deux rejeux, pas dans E7 (E5 l'excluait aussi ; le JOURNAL des états notait que E6 ne l'excluait plus « sans qu'on puisse départager le code de la charge »). 0 écart hors de ce texte ; 0 statut différent sur les communs.
  Écart dû au délai, non à la politique (le rejeu historique le reproduit). Sous le seuil de 1 % de l'escalade. Ces 239 couples ont `a_pref_* = null`, raison `non_conclu_dans_ce_rejeu`.

## Définitions de l'indicateur (en-tête de `scripts/filtre_a_pref.py`) et points à confirmer par l'orchestrateur
- « première preuve » = première preuve rendue par le noyau (ordre de `ordre`). Appui lexical = lien chemin ou couverture (couverture rangée comme un chemin, § 7.2) ; les liens non lexicaux ne comptent pas. Un appui sans rang n'est jamais de rang 1 (valeur `false`, raison `appui_sans_rang`).
- **Une première preuve sans aucun appui lexical donne `null`** (vacuité non tranchée : 160 couples fr, 72 en). À confirmer.
- Champs : `a_pref_historique`, `a_pref_rang`, `raison_*`, `meme_premiere_preuve`, `historique` / `rang_traduction_cumule` (σ, appuis avec leur rang, nombres sans rang et de rang > 1), `s1_b2`, `conclu_sous_*`.
