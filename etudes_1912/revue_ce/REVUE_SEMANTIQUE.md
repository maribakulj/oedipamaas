# Revue sémantique ciblée : garde C_E en sortie (QB5-1 (a), décision du 20/12)

Rôle : auditeur sémantique. Date : 20/12. Arbre revu : `/home/user/wt-qa1` (non commité). Aucun fichier du dépôt n'a été modifié.

Ce qui a été lu : `SPEC_CE.md` et `AMENDEMENT_CAMPAGNE_A_V2.md` ; l'étude B5 (§ 1 à 3) ; `oedipamaas/socle/alias_refutes.pl` ; les diffs de
`sortie_noyau.pl`, `oedipamaas.pl` et des docs (`USAGES_SORTIE.md`, `NOYAU_0_4.md` § 6, `INTEGRATION_NOYAU.md`, LISEZMOI de KSA-4) ;
`outils/diagnostic_b5/LISEZMOI.md` ; les tests `test_garde_alias_refutes.pl` et `test_alias_refutes_unitaire.pl`. J'ai aussi lu
INC-5, INC-6, `certainement_distincts/4` et la signature de K dans `satisfaction.pl`, ainsi que l'entrée et la lecture des alias dans `verificateur.pl`.

## Contre-exemples exécutés (dans ce dossier)

| fichier | contenu |
|---|---|
| `ce_contre_exemples.pl` → `sortie_contre_exemples.txt` | Le chemin de production : enveloppe `oedipamaas:installer_verdicts`, `codage:coder/5`, puis `codes_vers_json/5` avec `reglage/5`, usage `normal`. Cas : X1 à X6 et le contrôle `inc6_direct`. |
| `oracles_x1_x2.py` → `sortie_oracles.txt` | X1, X2 et X4 sous O1 (statut sous K et sous K⁻, arêtes réfutées) et sous O2 (mondes admissibles, Π_tous). |
| `diag_x1.pl` → `sortie_diag_x1.txt` | L'outil QB5-2 (C_E, C_X, C_C, INC6_arete) sur X1 et sur CF-11. |
| `kmoins_reel.pl` → `sortie_kmoins_reel.txt` | Le K⁻ de l'implémentation sur le module de production `connaissances_k` (couche C, `complet`), comparé à une définition écrite à part (K construit dans `k_couche_c/`). |

Relancer : `cd /home/user/wt-qa1/tests/plunit && LC_ALL=C.UTF-8 swipl /home/user/brouillon/revue_ce/ce_contre_exemples.pl`, puis
`python3 -I /home/user/brouillon/revue_ce/oracles_x1_x2.py` et `cd /home/user/wt-qa1 && LC_ALL=C.UTF-8 swipl /home/user/brouillon/revue_ce/diag_x1.pl`.

Résultats (G6/Q6 : ABEL, CAIN, SETH ; G1/Q1 : DAVID, GOLIATH ; clôtures attestées) :

| cas | K | sortie du moteur | oracles |
|---|---|---|---|
| X1 | ABEL {a,p}, CAIN {a,q}, SETH {a} ; alias(p,m) et alias(m,q) proposés ; distincts(p,q) attesté. Aucune arête réfutée : K = K⁻. | `etabli`, `exploitable: true`, usage `certifie` | O1 : `etablie` sous K et sous K⁻. **O2 : 0 monde admissible (vérité vide)** |
| X2 | F2-L1 (arête réfutée (i,j)), plus un chemin x~m~n~y avec distincts(x,n). K ≠ K⁻. | V⁻ = accepte, donc « preuve indépendante observée » : `exploitable: true`, `certifie` | O1 : `etablie` / `etablie` ; O2 : 27 mondes, vraie |
| X3 | alias(p,q2) proposé, alias(q2,q) attesté, distincts(p,q) : réfuté aux alias certains près | « aucune des 1 preuves rendues… », R = `alias(i_p,i_q2)` réfuté par `distincts(i_p,i_q,src)` | — |
| X4 | Deux alias réfutés, a1 = (p,q) et a2 = (a,b) ; SETH clos sur {b} ; distincts(a,b) | V⁻ = accepte : exploitable. K − a1 seul : `non_certifie` | O1 : `etablie` / `etablie` ; O2 : 7 mondes, vraie |
| X5 | Alias réfuté écrit (q,p), distincts(p,q) | marqué, comme attendu | — |
| X6 | `inc6_direct` dont l'alias pertinent (z_p,z_q) se trie après 10 alias réfutés étrangers à la requête | marqué ; **R ne montre que les 10 étrangers, suivis de « (+1 autres) »** : l'alias en cause n'est pas visible | — |

## Q1. Le passage par le vérificateur sous K⁻ réalise-t-il fidèlement C_E ?

**1a. La réalisation est conforme.**
- Le vérificateur ne lit les alias que par `vis_alias/3` (`K:alias/2`).
- K⁻ délègue tout le reste. Il a la même version, les mêmes fondements et les mêmes prédicats définis. C'est vérifié sur les témoins, et sur le module de production `connaissances_k` (`sortie_kmoins_reel.txt` : la définition donne les mêmes alias réfutés que l'implémentation ; `alias/2` de K⁻ est celui de K moins ces alias ; `fondement/2` et `version/1` sont identiques).
- Les caches ne mélangent pas K et K⁻ :
  - le mémo du vérificateur ne porte que sur la validité du graphe ;
  - les tables de `satisfaction.pl` sont clés par module ;
  - le mémo de K⁻ dépend de la signature de K.
- La qualification est prudente par construction : tout V⁻ autre que `accepte` (rejet quel qu'en soit le motif, `non_verifie`, verdict absent) rend le code inexploitable. Un faux négatif ne peut donc venir que d'un K⁻ qui certifie encore.

**1b. La définition des alias réfutés est conforme.** Il s'agit des alias non certains dont les extrémités sont `certainement_distincts`, aux alias certains près. Deux cas exécutés le confirment : X3 (classe certaine) et X5 (alias écrit dans l'autre sens que le `distincts`). Les alias certains ne sont jamais réfutés.

**1c. Je n'ai trouvé aucun faux négatif hors de la limite déclarée.** Deux constats bornent cependant ce résultat.
- **X1 : à décider (escalade E-1).** X1 relève formellement de la limite déclarée par l'amendement (L-INC6, « non couverte : le chemin réfuté sans arête réfutée »). Mais il donne une conclusion à vérité vide (O2 : 0 monde), rendue `certifie`. Aucun instrument ne la voit : C_E, C_X et C_C rendent `independant` / `independant` / `sain`, et INC6_arete `ne_viole_pas` (`sortie_diag_x1.txt`). C_X et C_C ne portent que sur INC-5. La famille f8i ne génère pas cette forme : sa variante `chemin` a une arête réfutée. La forme n'a donc jamais été mesurée. Voir Q3 pour les textes qui la sous-estiment.
- **X4 : remarque.** INC-6 n'est pas monotone. Retirer a1 seul fait tomber la certification, retirer a1 et a2 la rétablit. Le choix d'un K⁻ global (tous les alias réfutés retirés ensemble) est le bon : K⁻ a les mêmes mondes admissibles que K, et O2 confirme que la conclusion est vraie et non vide. Un critère alias par alias marquerait X4 à tort.

## Q2. « Preuve indépendante observée » : un code exploitable est-il sûr ?

- **Pour les arêtes, c'est conforme.** Une preuve acceptée sous K⁻ ne peut employer aucun alias réfuté : `alias/2` est filtré, et un alias non certain cité dans une chaîne entraînerait une hypothèse, donc le lot 2.
- **Pour les chemins, c'est à corriger dans les textes (X2).** Une preuve acceptée sous K⁻ peut encore dépendre d'un chemin réfuté sans arête réfutée, qui reste dans K⁻. La garde dit alors « indépendante » et le code est `certifie`. La limite est déclarée, mais la documentation la restreint à tort à « aucun alias réfuté : K = K⁻ ».
- **Pour la granularité, c'est à décider (escalade E-2).** Le cas A2 est attesté par le test `deux_preuves_l_une_independante_exploitabilite_inchangee`. Le code est exploitable et rend deux preuves `accepte`. L'une (σ : x = e1, DAVID et GOLIATH) ne tient que par l'alias réfuté, et rien ne le signale : ni motif, ni relation, ni provenance. Si l'unité de la « conclusion » de la décision est la preuve (σ), et non le code, l'exigence E1 de visibilité n'est pas remplie pour cette preuve. Options :
  - (a) garder l'unité « code » et le dire dans `USAGES_SORTIE.md` ;
  - (b) ajouter un texte à la raison du code (« k des N preuves rendues dépendent d'alias réfutés : R »), sans champ nouveau ;
  - (c) ajouter une marque par preuve, ce qui est un changement de protocole et sort de ce lot.

## Q3. Les textes affirment-ils plus que ce qui est garanti ?

Le texte de la raison est conforme. Il dit « preuves rendues », « non observée » et « son absence n'est pas établie ». Il ne produit aucune preuve d'absence. Le lot 2 est déclaré comme un simple diagnostic, sans garantie étendue.

Constats, tous **à corriger** :
1. **`NOYAU_0_4.md` § 6 : « La limite INC-6 du 19/12 est désormais gardée en sortie ».** C'est faux pour la forme sans arête réfutée (X1, à vérité vide). Cette forme y est nommée seulement « la limite B5 ». Il faut écrire que seule la part de L-INC6 qui passe par une arête réfutée est gardée. Il faut aussi dire que le chemin réfuté sans arête réfutée touche INC-5 (B5) **et** INC-6, jusqu'à la vérité vide.
2. **`USAGES_SORTIE.md` : « (aucun alias réfuté : K = K⁻) ».** C'est trop étroit. X2 montre la même limite avec K ≠ K⁻, où la garde dit « indépendante ».
3. **`USAGES_SORTIE.md` : « Elle ne dit rien d'un code `etabli` dont le K porte des alias réfutés sans qu'une preuve en dépende ».** C'est inexact. En A2, une preuve rendue en dépend et rien n'est dit (cf. E-2).
4. **`outils/diagnostic_b5/LISEZMOI.md` : « La limite chemin réfuté sans arête réfutée… : C_X et C_C la voient ».** C'est faux pour INC-6 (X1). L'étude dit de même « chemin sans arête : non (sauf O2+X) » ; ce texte est publié, il est à signaler sans le réécrire.
5. **Visibilité de R (E1), X6.** R donne tous les alias réfutés de K, bornés à 10, et non les alias pertinents. Sur un K de plus de 10 alias réfutés, la relation en cause peut être invisible. Cela viole « les relations concernées et leur provenance doivent rester visibles ». La spécification permet ce repli (« à défaut de pouvoir le restreindre »), mais il est en tension avec E1, alors que la restriction est simple : elle est donnée au § 3 (composantes des candidats des preuves du code). Ce point est à corriger avant tout K à plus de 10 alias réfutés ; la couche C en a 3. Escalade E-3, pour préciser la spécification.
6. Corrections mineures :
   - la phrase d'entrée de `USAGES_SORTIE.md` décrit les trois formes comme une dépendance établie, ce qui ne vaut que pour la forme 1 ;
   - « pour chaque preuve acceptée sous K » doit devenir « …sans hypothèse, quand K a des alias réfutés ».

`INTEGRATION_NOYAU.md` est conforme.

## Q4. Les désignations non attestées (limite G-3)

**Conforme.** Aucune doc modifiée ne les présente comme prises en charge. Elles sont absentes de USAGES, de NOYAU et d'INTEGRATION ; le LISEZMOI de KSA-4 rappelle seulement l'ancien « hors de portée (Q1-6, G-3) ». Sur le fond, le lot 1 n'en dépend pas, pour deux raisons :
- une combinaison sans hypothèse exige des clôtures certaines à `designe` certains et des chaînes certaines ;
- INV-X1 interdit un `designe` non attesté sous un `exhaustif` attesté.

**Remarque :** une phrase pourrait dire que les garanties C_E supposent des désignations attestées, conformément à G-3.

## Les tests ont-ils été ajustés au code ?

Non, rien de tel constaté. Les attendus viennent de la spécification, de l'amendement et des oracles O1 et O2. Les tests passent : garde 78, unitaires 46, KSA-4 ciblés 13, f8i 50, oracle KSA-4 27 (pytest).

Deux remarques :
- La « définition » de A5 emploie le K⁻ de l'implémentation, donc n'en est pas indépendante. Ma comparaison sur `connaissances_k` ne montre aucun écart.
- f8i ne couvre pas la forme X1 (voir Q1c).

## Remarques mineures

- La raison donne « aucune des 1 preuves rendues » et « (+1 autres) » : accord grammatical.
- `verdict_valide(rejete([]))` est admis, et donne `incomplet` avec « 1 sur 1 preuves examinées », ce qui se contredit. Le vérificateur ne le produit jamais ; seul un appelant de `reglage/5` le peut.
- La vérification sous K⁻ double le coût de vérification des preuves acceptées, pour une garde dure inchangée (2 × délai + 5000 ms). Le taux de `delai_depasse` est à mesurer sur un K réel. Ce n'est pas silencieux.

## Synthèse

- **Aucun point bloquant dans le code.** Le code est conforme à SPEC_CE. Je n'ai trouvé aucun faux négatif hors de la limite déclarée.
- **À corriger avant fusion :** les textes 1 à 4 et le point 6 de Q3, plus le point 5 avant tout K à plus de 10 alias réfutés.
- **À décider, escalades :**
  - **E-1 (X1).** La limite « chemin réfuté sans arête réfutée » produit, par INC-6, des conclusions à vérité vide rendues `certifie`, qu'aucun diagnostic ne voit. Options :
    - (a) garder la limite et la documenter précisément ;
    - (b) ajouter à l'outil QB5-2 un diagnostic INC-6 « composante contaminée », sans changement de production ;
    - (c) étendre la garde de sortie par ce critère sur-approximé, ce qui demande une décision de la propriétaire, analogue à QB5-1 (c).
  - **E-2.** L'unité de la conclusion : code ou preuve (cas A2).
  - **E-3.** Le repli « tous les alias réfutés » de R, en tension avec E1.
