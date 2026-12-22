# Revue ciblée de D17 (commit 81cdfd00, branche `p4-personnage`)

Rôle : auditeur sémantique (revue ciblée d'une modification critique). Base : origin/main ea216ab4. Table de mesure :
`/home/user/donnees/sujets/table_2012_v4`. Versions comparées : `avant/` (81cdfd00^) et `apres/` (81cdfd00), extraites
par `git archive` dans ce dossier. Rien n'a été modifié dans le worktree.

## Verdict

**Non bloquant pour la sûreté et la conformité du code.** Une réserve sur les tests (point 4) : trois clauses écrites
de D17 ne sont tenues par aucun test (trois mutants survivent aux deux suites). À compléter avant la fusion, par un
autre agent que l'implémenteur ; cela ne demande aucun changement du code.

## 1. Soustraction, § 5, D1 à D16 : conforme

Argument : avant D17, conflit ssi « la désignation de la forme (étapes 2 à 4) existe et est incompatible » ; après,
conflit ssi « cette désignation est incompatible OU un segment-personnage l'est ». La condition d'avant implique celle
d'après, l'union d'après contient celle d'avant, et le statut ne change que dans `concilier` (référence lue, forme
non vide, référence non nue). Donc aucune montée, aucune notation, provenance ou fondement retirés.

Contrôle exécuté (`generer.py`, `sonde_termes.pl`, `comparer.pl`) : 23 848 déclarations (graine 20261223 ; noms de
saints, « Saint » + nom, libellés de personnages, libellés courts, libellés commençant par un nom de personnage,
14 compléments dont la casse de titre, les compléments empilés et « de Rubens », 492 références de la table, langues
fr, en et aucune, sortes titre, titre_texte et sujet). Résultat (`comparaison.txt`) : 1 997 changées, 1 124
`declare` → `ambigu` ; **0 montée, 0 notation retirée, 0 provenance retirée, 0 fondement retiré, 0 changement sans
référence, 0 `ambigu` perdu.**

- D13 hors confrontation : inchangé (0 changement sans référence ; « Helena by Rossetti » reste `non_resolu`).
- D3 : la référence nue (`sujet`, « Genesis 22 ») reste `declare`.
- D9 et D12 : le fondement à trois éléments `[nom_seul, prefixe_de_titre, reference(R)]`, nouveau, passe le
  validateur de la commande (`lot/sortie.jsonl`, code 0).
- D1 : le personnage n'entre que dans un `ambigu` de conflit, comme D12 l'admet déjà.
- Les notations ajoutées le sont seulement dans un `ambigu` (l'union de D4 ; de même la désignation compatible de
  `prefixe_de_titre` quand un segment-personnage est incompatible). C'est ce que le texte de D17 demande.
- Les suites passent : impl 245, acceptation 257 (le « +9 » compte des sous-tests ; le fichier d'acceptation n'est pas
  modifié). Journaux : `tests_impl.log`, `tests_acc.log`.

## 2. Les 1 071 descentes : légitimes ; la règle crée cependant des faux conflits qui lui sont propres

- `verifier_1071.py` : chacune des 1 071 descentes de la charge de l'implémenteur a **exactement** le statut et les
  notations du titre sans complément. Elles alignent sur D4/D12 et n'ajoutent rien d'autre. Mais cette charge
  (saint × référence tirée au hasard) ne contient aucun cas où le complément fait partie de l'épisode. Elle ne peut
  donc pas révéler de faux conflit.
- **Faux conflits hérités de D4/D12 (non imputables à D17)** : homonymes (« Simeon at Shechem (Gn 34) », où
  11H(SIMEON) est le Siméon du Nouveau Testament) ; saint protagoniste de l'épisode (« Saint Peter in Prison
  (Ac 12) »). Ces titres ont maintenant le statut du nom nu, déjà `ambigu` par D12. La bonne notation reste dans
  l'union.
- **Faux conflits propres à D17** (le titre sans l'ajout donne `declare`, avec l'ajout `ambigu` ; avant D17 :
  `declare`). Fichiers `cas_lieu.txt`, `cas_faux_conflit.txt`, `lieu.*.txt`, `faux.*.txt` :
  - « Saint Paul à Rome (Ac 27-28) », « Saint Paul in Rome (Ac 27-28) », « St Paul in Rome (Ac 27-28) », « Saint
    Paul in Prison (Ac 21) » : `declare` → `ambigu`. Le lieu fait partie de l'épisode (« Paul à Rome » est le libellé
    73F22374, sous 73F2237), alors que D17 le traite comme un complément neutre. C'est le cas « Saint John at Patmos »
    que posait la question.
  - « Paul In Rome By Rubens (Ac 27-28) », « Paul in Rome By Rubens », « Paul In Prison By Rubens (Ac 21) »,
    « Paul In Rome de Rubens » : un segment plus long (« paul in rome ») désigne une notation compatible. Mais la
    casse de titre (R3) ou la particule « de » font lire « In Rome By Rubens » comme un complément, et le
    segment-personnage « paul » crée le conflit. Dans la charge large : 3 cas « By Rubens » et 3 cas « de Rubens »
    (`paires.pl`), 0 avant D17.
  - Ces descentes vont dans le sens prudent et la bonne notation reste dans l'union. Le coût est du rappel de
    `declare`, pas de la validité. Elles ne sont pas documentées au § 10, qui dit seulement « ne peut que faire
    descendre » : **à ajouter au § 10.** Fréquence réelle inconnue : la règle n'est exercée par aucune entrée réelle
    (0 ligne).

## 3. Recommandation entre O0 et O1 à O3 : O0

- **O0 (recommandée).** D17 est correcte et prudente. Les montées restantes (compléments empilés, « by rubens »,
  « , study », « , 1860 ») donnent un `declare` fondé sur une référence explicite. C'est en général la bonne réponse :
  l'écart est une incohérence avec la sévérité de D4 sur le nom nu, non un faux positif. Aucune entrée réelle n'exerce
  encore la règle. Élargir sans mesure réelle multiplierait les faux conflits propres à D17 (§ 2).
- **O1** (suite de compléments reconnus) : reste soustractive si elle est limitée à la confrontation. Elle étend aussi
  le faux conflit « lieu de l'épisode » (« Saint Paul at Rome by Rubens »). À ne prendre qu'après une mesure sur des
  titres réels qui réunissent référence et complément.
- **O2** (récursion pour toutes les désignations) change l'étape 4 hors confrontation : des montées deviennent
  possibles (`non_resolu` → `designe_sous_hypothese`). Elle touche D4 et le § 4. **Décision à formuler, non à
  prendre** ; je la déconseille.
- **O3** (tout préfixe coupé reconnu comme personnage crée le conflit) redéfinit « forme non désignante » dans D4.
  « Saint Paul in prison (Ac 21) », aujourd'hui `declare` et juste, deviendrait `ambigu`, comme « Saint John the
  Baptist Preaching (Mt 3) ». **Décision à formuler (D4)** ; elle multiplie les faux conflits du § 2.
- **Option O4, à formuler (resserrement)** : un segment-personnage ne compte pas quand un segment plus long qui le
  contient désigne une notation compatible (« le plus long segment désignant l'emporte »). O4 corrigerait « Paul In
  Rome By Rubens (Ac 27-28) », mais pas « Saint Paul à Rome ». Elle ferait remonter certains statuts par rapport à
  D17, sans les faire remonter par rapport à l'état d'avant. C'est un choix de l'orchestrateur, et rien ne presse.

## 4. Tests : ils découlent de la spécification, mais trois clauses écrites ne sont pas tenues

Les 6 tests ajoutés suivent le texte de D17 et ne sont pas ajustés au code. Ils vérifient l'égalité avec « Helena
(Gn 22) » sur les trois sortes et les quatre variantes (statut, notations, provenance), D2 (préfixe de saint, alias),
la validation par la commande, l'invariance hors référence, le contre-exemple non-personnage, et la branche
compatible (Barnabas, notation descendante). Aucun test existant n'est modifié.

Mutants exécutés (`mut_m1`, `mut_m2`, `mut_m3`, journaux `mut_*.log`) : **tous survivent** aux suites impl et
acceptation (le seul échec, `x0_la_commande_de_figure_est_intacte`, tient à l'absence de dépôt git dans la copie).
Effets observables (`cas_mutants.txt`) :

- M1 : les segments sont confrontés même quand la forme entière est désignée. « Paul à Rome (Ac 27-28) » passe de
  `declare` à `ambigu`, contre la phrase « une forme entière désignée n'est pas découpée ».
- M2 : l'union ne garde que les désignations incompatibles. 73F22374 disparaît de « Paul In Rome By Rubens
  (Ac 27-28) », contre « l'union garde … toutes les désignations confrontées ».
- M3 : il faut que toutes les désignations soient incompatibles. « Paul In Rome By Rubens (Ac 27-28) » redevient
  `declare`, contre « une seule désignation incompatible suffit ».

Tests à ajouter (spécifiés d'après le texte de D17, sur un banc construit ou la table v4) : (a) une forme entière
désignée et compatible garde `declare` ; (b) un `prefixe_de_titre` compatible plus un segment-personnage incompatible
donnent `ambigu` sur l'union de toutes les désignations, avec un fondement à trois éléments validé par la commande ;
(c) une propriété différentielle « aucune montée » sur une charge construite.

## Fichiers

Tous sous `/home/user/brouillons/revue_d17/` : `sonde.pl`, `sonde_termes.pl`, `comparer.pl`, `classer.pl`,
`paires.pl`, `echantillon.pl`, `generer.py`, `chercher_deux_coupes.py`, `verifier_1071.py` ; cas : `cas_*.txt` ;
résultats : `comparaison.txt`, `classes.txt`, `cibles.*.txt`, `deux.*.txt`, `faux.*.txt`, `lieu.*.txt`, `charge.*.pl`,
`lot/` ; mutants : `mut_m1`, `mut_m2`, `mut_m3` et `mut_*.log`.
