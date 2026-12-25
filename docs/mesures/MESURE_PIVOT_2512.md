# Mesure du pivot « un sens vers un sens » (règle 0.2) : résultats du 25/12

Protocole : `docs/mesures/PROTOCOLE_PIVOT_2512.md`, version 1.1, figé avant l'implémentation (1.0) et avant la mesure
(1.1). Règle : `docs/PIVOT_SENS_A_SENS.md`. La mesure a été faite par le fil du banc, et non par le fil qui a implémenté la
règle. Le rapport complet est dans `/mnt/project-files/pivot_2512/mesure_2512/RESULTATS_MESURE_PIVOT_2512.md`, avec ses
données privées (sorties qui recopient des textes de notices), les sommes et la restauration testée.

**Conditions de la mesure :**
- le commit 1f1bf7fb, tête de la PR 129 ; le seul commit suivant ne change que ce protocole ;
- la base `base_ref_2412b`, variante A ;
- Lesk débranché ;
- les 400 textes de T-c5, en 3 fils, avec un délai de 30 s ;
- les jugements E11 pondérés, sans les 160 couples de diagnostic ;
- un bootstrap par document, de 10 000 tirages, graine 20261227.

## Verdict : C0, C1 et C2 tiennent, et la mesure est décidable

| | français | anglais |
|---|---|---|
| documents complets dans les deux états | 298 | 100 |
| codes de A / rang 1 / rang 2 / nouveaux | 67 051 / 27 363 / 39 688 / 0 | 5 449 / 5 449 / 0 / 0 |
| codes jugés au rang 1 / au rang 2 (documents distincts) | 535 (227) / 536 (223) | 814 / 0 |
| justes jugés au rang 1 / au rang 2 | 68 / 5 | 120 / 0 |
| couverture des jugements au rang 1 / au rang 2 | 1,96 % / 1,35 % | 14,9 % / sans objet |
| P(A) | 3,4 % | 8,6 % |
| **P(rang 1)** | **6,6 %** | 8,6 % |
| P(rang 2) | 1,1 % | sans objet |
| borne supérieure à 95 % de P(rang 2) − P(rang 1) | −0,037 | |
| R1, rappel relatif du rang 1 (borne inférieure à 95 %) | **0,81 (0,70)** | 1 |

- **C0.** Les codes anglais sont identiques, et aucun code n'est nouveau.
- **C1.** Le rang 2 est cinq à six fois moins juste que le rang 1.
- **C2.** Le rang 1 garde 81 % des codes justes jugés de A, avec 41 % des codes français.
- **Coût.** La commande est deux fois plus rapide (832 s contre 421 s de durée murale), et K passe de 385 à 326 Mo.
- **Sensibilité.** En réintégrant les 160 couples de diagnostic, P(rang 1) vaut 6,2 %, P(rang 2) 1,0 %, et R1 0,81. La
  conclusion ne change pas.
- **Quatre cases.** La précision de « compilée × mot égal » vaut 100 % sur les jugements utilisés. C'est un artefact :
  tous les faux de cette case faisaient partie des 160 couples exclus. Il ne faut pas citer ce chiffre.

## Décision

D'après le § 5 du protocole, on propose d'adopter la règle 0.2, **en gardant le rang 2**. L'activation dans la
configuration de production est **différée** jusqu'à ce que la sortie rende les codes de rang 2 (section suivante).

Pourquoi : activée seule, la règle ferait disparaître de la sortie les codes de rang 2, soit 39 688 codes français sur
67 051, dont 19 % du poids des codes justes jugés. Cela contredirait « qualifier sans retirer » (consigne de la
propriétaire du 17/12) et l'hypothèse du § 5 du protocole, qui justifie le seuil de rappel par le fait que le rang 2
reste rendu (revue indépendante, `/mnt/project-files/revues_2412/pr129/REVUE.md`, B1).

- **La règle est livrée sur option.** `config(regle_pivot_dbnary, pivot_sens_a_sens_0_2)` construit l'état B, et le
  défaut reste la règle 0.1.
- **Ce qui change dans K, une fois la règle activée.** On ne fait que déclasser des sens. Rien n'est ajouté au K de
  production ni effacé, et aucun sens n'est certifié.

## Ce que deviennent les codes de rang 2

**Avec la règle 0.2 seule, ils disparaîtraient de la sortie.** Un sens de rang 2 n'a pas de relation de lexicalisation, donc
le noyau ne le voit pas, et aucun code ne s'en déduit. Les codes justes jugés qui passent au rang 2 (19 % du poids des
justes) ne seraient plus rendus, pas plus que les codes faux qui y passent (environ 59 % du poids des faux jugés, 531 sur
998 en nombre). Les faits `alignement/10` de rang 2 restent dans
K, avec leur provenance.

**Pour les rendre visibles sans les mêler au rang 1,** il faut trois changements, proposés par le fil du banc dans
`/mnt/project-files/pivot_2512/PROPOSITION_SORTIE_DEUX_RANGS.md` :

1. **Dans K.** Un sens de rang 2 redevient une relation visible du noyau, avec son hypothèse ordinaire
   `connaissance_non_attestee`. K publie à côté un fait de qualification `rang_relation(R, 2)`, que seule la sortie lit.
   C'est une modification du constructeur (ce fil).
2. **Dans la sortie.** Un champ `usage.rang` vaut 2 quand chaque preuve acceptée d'un code cite une relation de rang 2.
   Une règle 5 dit qu'un code de rang 2 n'est jamais certifié ni `appui_lexical_direct`. Le protocole de sortie passe à
   la version 1.7. C'est une modification de `sortie_noyau.pl` et de `protocole.pl` (règle de certification) : revue
   Opus ciblée.
3. **Un contrôle d'invariance.** L'ensemble des codes de rang 1 marqués doit être égal à celui des codes du K B mesuré.

**Réserve à vérifier avant d'adopter ce dispositif.** Si le moteur n'énumère pas toutes les preuves d'un code, un code qui a
aussi une preuve de rang 1 peut n'être rendu qu'avec sa preuve de rang 2, et donc être mal rangé. Le contrôle
d'invariance le détecterait. Autre réserve : rendre le rang 2 visible ramène le coût de l'état A. Une autre voie serait
de faire deux passes, B puis A, et de prendre la différence, mais elle coûte aussi deux fois plus cher. Ce choix n'est
pas fait ici.

## Limites

- **Les jugements sont faits par modèle,** sur un autre état du moteur, avec une couverture de 1 à 2 % des codes
  français.
- **La mesure porte sur les propositions,** pas sur la sortie certifiée, qui vaut 0 en français dans les deux états.
- **Chaque état n'a été exécuté qu'une fois,** et la dérogation `index_perime` s'applique aux deux, puisqu'ils
  partagent la même base.
- **Des cas de diagnostic restent au rang 1** : 5 des 19 fiches L2, dont le synset est déterminé pour un sens.
- **64 sens restent comptés comme couverts sans déterminer leur synset** (spécification, précision 0.2.1).
- **Effets en aval non mesurés.** Sur un K B, les tables de contexte de B2-Lesk (`outils/sel/ressources_contexte.pl`) et
  l'attestation par accord (`outils/k/attester_accord.pl`) ignorent le rang 2 : leurs entrées changent. Les mesures de
  Lesk faites sur le K actuel ne valent pas pour un K B sans être refaites.
- **Le schéma est large.** `format_k.pl` admet le statut `rang_inferieur` et les termes `determination/2` pour tout
  alignement, WOLF compris. Aucune violation ne contrôle qu'un couple de rang 2 est sans relation : c'est garanti par le
  transformateur et par les tests, pas par le validateur.
