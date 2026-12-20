# Précision du codage libre, données du 19/12 : mesure v2

Programme : `scripts/mesurer_v2.py` (spécification : `docs/mesures/PROTOCOLE_C5_SUIVANTE_RAPPEL.md` §§ 4 à 9, projet 0.2). Données : `campagnes_1912/c5_ablations/`
(lecture seule, les résultats du 19/12 restent intacts). Détail complet : `resultats_v2.json`. Graine publiée 20261219 ; 10^5 tirages Beta (ancien intervalle), 10^4 réplicats de bootstrap ; couverture : 10^4 répétitions par scénario.
Aucun jugement nouveau : les étiquettes sont celles de `reference.json`.

## 0. Méthode principale : intervalle simultané de Clopper-Pearson, garanti par construction

**Décision de l'orchestration et pourquoi.** Les trois intervalles précédents (Korn-Graubard, Wilson à n_eff, Beta de Jeffreys) échouent la validation de couverture. Ce n'est pas un défaut de l'estimateur : **aucune méthode asymptotique ne peut couvrir quand une
strate de 72 % du volume n'a que 20 couples tirés.** Avec un taux vrai de 2 %, cette strate n'a aucun juste dans 2 tirages sur 3, et aucune estimation de variance ne voit ce qui n'est pas tiré (la variance estimée est nulle exactement là où l'incertitude est la plus grande).
**C'est un défaut du plan d'échantillonnage** (§ 8, qui le corrige pour la campagne suivante). Pour les données du 19/12, on publie donc un intervalle dont la couverture ne dépend d'aucune approximation :

- **Méthode principale** (`intervalle_principal`, `methode_retenue = clopper_pearson_bonferroni`) : pour chaque strate h du domaine (cellule de pondération), intervalle de Clopper-Pearson **exact** ; H strates (celles où le domaine a au moins un couple dans la population ;
  celles où rien n'est tiré ont les bornes [0 ; 1], comptées dans H et déclarées : `strates_sans_couple_tire`) ; niveau simultané 1 − 0,05 par la borne de Bonferroni ; borne basse de la précision = Σ W_h L_h, borne haute = Σ W_h U_h, W_h = poids de volume de la strate
  (volume exact du domaine dans la strate : la population est connue). **Couverture ≥ 95 % garantie pour tout taux vrai**, sous l'hypothèse d'un tirage simple sans remise dans chaque cellule (le Clopper-Pearson binomial est conservateur pour le tirage sans remise).
  Une strate entièrement tirée n'a aucune incertitude. Les justes par texte et les filtres sont traités par la même construction (justes du domaine : Clopper-Pearson simultané de la proportion de justes parmi les couples du domaine, divisé par le nombre de textes).
- **Extension aux indécidables (point où la spécification d'orchestration est muette).** La précision est J/(J+F) ; les indécidables (fr E7 : 4 sur 164 couples tirés ; en E7 : 2 sur 99) sont comptés à part. Avec des poids de volume W_h, Σ W_h L_h garantirait la moyenne des taux de strate pondérée par le volume, pas J/(J+F), dès que
  la part d'indécidables diffère entre strates. L'intervalle publié ajoute donc, par strate, un Clopper-Pearson sur la part de couples jugés (2H intervalles simultanés au lieu de H) et prend l'extremum de Σ M_h p_h / Σ M_h sur la boîte des intervalles : sans indécidable il se réduit à la
  construction demandée, un peu élargie. **La forme littérale (Σ W_h L_h, Σ W_h U_h, niveau 1 − α/H par strate) est publiée à côté** (`precision_litterale`) ; elle est validée par la même simulation, mais ne couvre J/(J+F) que sous l'hypothèse « indécidables répartis comme les jugés ».
  La décision de retenir l'une ou l'autre est à confirmer par l'orchestration ; l'écart de largeur va de 3,8 à 6,2 points (états E0 et E7, fr et en).
- **Estimation ponctuelle** : inchangée (Horvitz-Thompson). Elle est dans l'intervalle pour les 508 domaines à précision définie, sans avoir eu besoin de l'étendre (`etendu_pour_inclure_l_estimation_ponctuelle` : faux partout ; si l'estimation sortait de l'intervalle, il serait étendu et le fait déclaré).

**Validation par simulation** (`couverture.json`, 16 scénarios du protocole § 5, **10 000 répétitions** par scénario, taux vrais de S2 de 0 ; 0,5 ; 2 ; 10 %, homogènes ou réalistes ; critère de 95 % pour la méthode garantie, 93 % pour les autres, et estimation ponctuelle toujours dans l'intervalle) :

| méthode | couverture minimale (scénario) | scénarios en échec | estimation ponctuelle hors de l'intervalle, au pire | largeur moyenne |
|---|---|---|---|---|
| **Clopper-Pearson simultané (Bonferroni), garanti** (principale) | 99,99 % (fr, homogène, S2 à 2 %) | 0 (dont 0 par la couverture) | 0,0 % | 34,5 pt |
| Clopper-Pearson, forme littérale (Σ W L ; non candidate) | 99,94 % (en, homogène, S2 à 2 %) | 0 (dont 0 par la couverture) | 0,0 % | 30,9 pt |
| Korn-Graubard (n_eff) : approché, non validé | 62,5 % (fr, homogène, S2 à 2 %) | 4 (dont 4 par la couverture) | 0,0 % | 10,2 pt |
| Wilson à n_eff : approché, non validé | 60,5 % (fr, homogène, S2 à 2 %) | 7 (dont 7 par la couverture) | 0,0 % | 9,5 pt |
| Beta de Jeffreys (§ 5, projet 0.1) : non validé | 42,6 % (fr, réaliste, S2 à 0 %) | 12 (dont 7 par la couverture) | 99,6 % | 12,1 pt |

- **Clopper-Pearson simultané : couverture minimale 99,99 %** (fr, homogène, S2 à 2 %), estimation ponctuelle toujours dans l'intervalle, aux 16 scénarios ; couverture de l'intervalle des justes totaux : au moins 99,94 %. **Très conservateur** : la couverture simulée est de 99,99 % ou plus dans tous les scénarios ; la largeur moyenne est de 34,5 points de précision.
  Largeur publiée telle quelle : c'est le résultat. En dehors du protocole (8 scénarios avec des indécidables inégaux entre S1 et S2, `scenarios_indecidables`), la couverture minimale est de 99,98 % ; la forme littérale couvre aussi dans ces scénarios (ils ne sont pas adverses), le seul argument pour l'extension est donc la garantie formelle.
- **Korn-Graubard et Wilson à n_eff : intervalles approchés, non validés** (publiés ; couverture minimale 62,5 % et 60,5 %, en français homogène à 2 % : la vérité est au-dessus de la borne haute dans 36,6 % des répétitions, parce qu'une strate sans juste observé n'apporte aucune variance).
  Ils couvrent à 99 % ou plus quand le taux de S2 vaut 0 ou 0,5 % (n_eff = n), mais sont trop bas à 2 % et à 10 % en français ; ne pas les citer comme intervalles à 95 %.
- **Beta de Jeffreys (§ 5 du projet 0.1) : non validé** (couverture minimale 42,6 % à 10 000 répétitions, 42,5 % à 4 000 répétitions dans `couverture_v1_beta_4000rep.json`, gardée ; estimation ponctuelle hors de l'intervalle dans jusqu'à 99,6 % des répétitions). Il est gardé comme résultat défavorable.
- **Bootstrap par texte** : intervalle secondaire, dégénéré là où une strate n'a aucun juste ; non simulé.

**La leçon sur le plan** (fr E0, strate « commun S2 sans filtre » : 51 195 couples, 72 % du volume, 20 tirés, aucun juste) : avec une telle strate, la seule information fiable est la borne de Clopper-Pearson de la strate (borne haute 16,8 % pour 20 tirés à 95 % ; 28,8 % au niveau simultané de la strate, H = 11),
pondérée par 72 % : elle fournit à elle seule ~ 20 points de borne haute sur la précision. Un échantillon plus riche dans les grandes strates est le seul remède, et la largeur ne baisse que comme 1/√n : § 8.
Ce qui est validé par simulation : l'intervalle garanti de la précision (cette section) et l'intervalle de **R_f** par composantes (§ 3, Korn-Graubard par composantes : couverture minimale 96,9 %, non garanti mais validé). Les grandeurs de transition ont une borne conservatrice par arithmétique d'intervalles (§ 4, valide par construction, non simulée).

## 1. Précision, justes par texte (ensemble commun C : fr 295 textes, en 100)

C (§ 4) est défini sur les **états** E0 à E7 : il exclut cinq textes français interrompus dans E0 à E5 (fr indéterminé 42, 70, 200 ; négatif 126 ; positif 156, ce dernier terminé en E6 et E7). 21 couples tirés sur 334 sont hors de C.
Les lectures filtrées de E7 (§ 2, § 3) se lisent sur C ∩ textes complets du rejeu filtré E7_pref ; ce rejeu interrompt les mêmes cinq textes (le 156 y est aussi interrompu), tous déjà hors de C : aucun texte de C n'est perdu par le rejeu (`ensemble_commun.textes_de_C_perdus_par_le_rejeu_filtre` : liste vide ; 295 textes fr et 100 en dans C et dans le rejeu filtré), et les domaines des filtres sont les mêmes qu'avant la correction (§ 9).
**Intervalle principal : Clopper-Pearson simultané (garanti, § 0), en gras.** Korn-Graubard : approché, non validé ; Beta : non validé ; bootstrap par texte : secondaire. L'estimation ponctuelle (Horvitz-Thompson) n'a pas changé.

| | état | précision | **garanti (principal)** | Korn-Graubard (approché) | Beta (non validé) | bootstrap par texte | garanti, forme littérale | justes par texte [garanti] | couples par texte |
|---|---|---|---|---|---|---|---|---|---|
| fr | E0 | 1,34 % | **[0,34 ; 33,01]** | [0,21 ; 4,31] | [1,38 ; 10,80] | [0,83 ; 1,89] | [0,60 ; 29,51] | 3,19 [1,29 ; 69,87] | 237,8 |
| fr | E7 | 1,39 % | **[0,35 ; 33,15]** | [0,20 ; 4,66] | [1,43 ; 10,80] | [0,87 ; 1,94] | [0,60 ; 29,62] | 3,31 [1,31 ; 70,28] | 238,3 |
| en | E0 | 7,91 % | **[1,63 ; 37,16]** | [2,98 ; 16,34] | [5,23 ; 17,00] | [3,88 ; 12,88] | [2,18 ; 31,63] | 4,09 [1,18 ; 16,58] | 53,4 |
| en | E7 | 8,14 % | **[1,59 ; 38,40]** | [3,56 ; 15,47] | [5,49 ; 17,10] | [4,15 ; 13,05] | [2,14 ; 32,78] | 4,27 [1,19 ; 17,42] | 54,1 |

Lecture : l'intervalle garanti est **large** (fr E0 : de 0,34 % à 33,01 % de précision ; en E0 : de 1,63 % à 37,16 %) : avec 20 couples dans une strate de 72 % du volume, les données du 19/12 ne permettent pas de dire mieux. La borne basse est proche de 0 en fr
(aucun juste n'est tiré dans la plus grande strate) ; les approchés (Korn-Graubard, Wilson) sont plus étroits mais ne couvrent pas (§ 0).
L'estimation ponctuelle est dans l'intervalle garanti pour les 508 domaines à précision définie (états, filtres, ventilations, transitions) sans extension ; elle est hors de l'intervalle Beta pour 49 d'entre eux (dont fr E0, fr E7, fr A-lex).
Strates et volume sans couple tiré pour le domaine : champs `strates_sans_couple_tire`, `part_du_volume_sans_couple_tire` (fr E0 : 0 strate non tirée sur 11 ; filtres : au plus 0,11 % du volume du domaine dans une strate non tirée).
Korn-Graubard : n_eff est plafonné à n (l'effet de plan estimé est inférieur à 1) pour fr E0 (n = 180), fr E7 (160), en E0 (77) et en E7 (97) ; n_eff = n par défaut est **déclaré** (`taille_effective.n_eff_par_defaut`, `raison_n_eff_par_defaut`) dans 180 domaines.

**Effet de grappe et de strate.** Les intervalles divergent fortement en français : la strate « commun S2, sans filtre » compte 51 195 couples pour 20 tirés, tous faux (Clopper-Pearson : borne haute 16,8 %). Le bootstrap par texte ne peut produire aucun juste dans une strate qui n'en a pas (I-1) ;
Beta rend cette incertitude mais il est biaisé vers le haut ; Korn-Graubard ne la voit pas et est trop bas (§ 0) ; l'intervalle garanti la voit, sans hypothèse, au prix de la largeur. Brut par S : fr E7 S2, 0 juste sur 75 tirés, borne haute de Clopper-Pearson **4,80 %** (non pondérée, non simultanée).
La garantie est de nature plan de sondage (population finie, tirage simple dans la cellule) : la dépendance entre couples d'un même texte n'y entre pas ; elle intervient dans le bootstrap par texte, publié en secondaire.

**v1 contre v2 (périmètre comparable au 14/12, fr 292 textes).** La précision est identique à la décimale près (fr E0 1,39 %, E7 1,45 % ; en 7,91 % et 8,14 %) : l'estimateur ponctuel est le même.
Le bootstrap redonne les intervalles du v1 (fr E0 [0,86 ; 1,97] contre [0,85 ; 1,99]). Ce qui change : l'intervalle principal (I-1) et les justes par texte (M-1, § 5 ci-dessous).

## 2. Filtres de lecture de E7 (C ; rien n'est retiré de K)

Intervalle principal de précision : **garanti (Clopper-Pearson simultané)** en gras ; KG = Korn-Graubard (approché, non validé), Beta (non validé). Justes par texte : estimation puis intervalle garanti.

| filtre | fr : précision ; **garanti** ; KG ; Beta ; bootstrap ; couples/texte ; justes/texte [garanti] | en : précision ; **garanti** ; KG ; Beta ; bootstrap ; couples/texte ; justes/texte [garanti] |
|---|---|---|
| A-c (vue c) | 46,8 % ; **[17,2 ; 78,9]** ; KG [30,8 ; 63,4] ; Beta [32,4 ; 61,6] ; bootstrap [30,4 ; 62,7] ; 7,6 ; 3,31 [1,41 ; 5,51] | 38,9 % ; **[15,4 ; 67,5]** ; KG [23,5 ; 56,1] ; Beta [24,7 ; 54,7] ; bootstrap [25,5 ; 51,5] ; 5,6 ; 2,17 [1,00 ; 3,61] |
| A-pref (rang) | 4,7 % ; **[1,5 ; 40,5]** ; KG [1,1 ; 12,7] ; Beta [3,8 ; 17,5] ; bootstrap [2,8 ; 7,0] ; 58,8 ; 2,76 [1,26 ; 20,60] | 26,7 % ; **[7,0 ; 59,9]** ; KG [12,5 ; 45,6] ; Beta [15,5 ; 44,8] ; bootstrap [14,1 ; 40,5] ; 15,1 ; 4,03 [1,32 ; 8,42] |
| A-pref (historique) | 1,4 % ; **[0,0 ; 45,9]** ; KG [0,0 ; 12,2] ; Beta [1,2 ; 19,6] ; bootstrap [0,1 ; 3,3] ; 41,9 ; 0,52 [0,05 ; 17,29] | 23,5 % ; **[3,2 ; 61,0]** ; KG [7,6 ; 48,0] ; Beta [10,6 ; 45,5] ; bootstrap [7,9 ; 40,3] ; 10,8 ; 2,80 [0,50 ; 6,11] |
| A-lex (null = non retenu) | 0,9 % ; **[0,1 ; 36,2]** ; KG [0,0 ; 7,4] ; Beta [0,9 ; 11,8] ; bootstrap [0,3 ; 1,6] ; 10,3 ; 0,09 [0,02 ; 3,32] | non défini en anglais |
| A-lex lu avec les vacuités | 2,0 % ; **[0,2 ; 38,4]** ; KG [0,2 ; 7,9] ; Beta [1,8 ; 12,6] ; bootstrap [0,9 ; 3,2] ; 10,8 ; 0,21 [0,04 ; 3,70] | non défini en anglais |

A-c garde tous les justes estimés du français (3,31 contre 3,31) : le v1 écrivait 3,6 contre 3,4 (M-1). En S2 français aucun filtre ne produit de juste (0 sur 25 à 75 tirés selon le filtre ; bootstrap dégénéré, marqué `degenere`). A-cert est vide (aucun couple gardé).
Les filtres du français qui gardent peu de couples (A-lex, A-lex avec vacuités, A-pref historique : 5 à 7 strates, une strate non tirée de volume négligeable) ont une borne basse proche de 0 et une borne haute de 36 à 46 % : l'échantillon (36 à 80 couples jugés) ne permet pas mieux.

## 3. Proportion de justes conservés par un filtre (§ 6)

R_f = J_garde / (J_garde + J_ecarte), estimée sur C. **Intervalle (décision de l'orchestration, remplace Beta)** : Korn-Graubard de J_garde et de J_ecarte **séparément** (sur q = J^/volume du domaine, chaque composante au niveau bilatéral de 95 %),
puis encadrement monotone R_lo = Jg_lo / (Jg_lo + Je_hi), R_hi = Jg_hi / (Jg_hi + Je_lo). R_f croît avec J_garde et décroît avec J_ecarte : l'estimation ponctuelle est donc toujours dans l'intervalle ; la borne de l'union donne au moins 90 %, la simulation bien plus.
**Validé par simulation** (`couverture.json`, `rappel_Rf` : 35 scénarios ; filtres A-c et A-pref en fr et en, A-lex en fr ; strates S1 à 45 %, S2 et écartés à 0 ; 0,5 ; 2 ; 10 %, ou taux homogène ; 10 000 répétitions par scénario) : couverture minimale
**96,9 %** (fr A-c, réaliste, 10 %), estimation ponctuelle toujours dans l'intervalle.
Variantes comparées : même méthode avec composantes à 97,5 % (couverture minimale 98,7 %, largeur moyenne 82,3 points ; plus large, donc non retenue par la règle) ; Korn-Graubard direct sur le rapport R_f : **couverture minimale 25,6 %** (15 scénarios en échec) :
sans juste écarté tiré, sa variance est nulle et n_eff = n, ce qui annonce R_f proche de 1 alors que la strate des écartés est énorme (c'est précisément le cas du § 6). Largeur moyenne de la méthode retenue : 78,0 points de R_f :
**l'intervalle est valide mais peu informatif** (il est large parce que ce qu'on sait de J_ecarte l'est).
Non simulés : A-pref historique, A-lex avec vacuités, A-cert, A-renf (même méthode appliquée, sans simulation propre). Les répétitions sans aucun juste tiré dans le domaine (R_f non estimable) sont exclues de la couverture (jusqu'à 74 % des répétitions en anglais à 0,5 % homogène ; champ `part_non_estimable`).
« J_ecarte maximal » = borne haute de J_ecarte (Clopper-Pearson à taille effective, en nombre de codes) ; entre parenthèses, l'ancienne borne Beta. n = taille minimale d'un tirage simple d'écartés, avec 0 juste observé,
pour démontrer R_f >= 0,75 (borne exacte hypergéométrique unilatérale à 97,5 %, J_garde pris à sa borne basse **de Korn-Graubard** ; entier minimal, vérifié ; aucun arrondi optimiste) ; « ancien » : n avec la borne basse Beta de J_garde
(`critere_conservateur_J_garde_borne_basse_beta_non_valide`).

| langue | filtre | J_garde | J_ecarte (estimé ; observé) | R_f ; [Korn-Graubard par composantes] | R_f [Beta, non validé] | J_ecarte maximal (ancien Beta) | n requis (part des écartés) |
|---|---|---|---|---|---|---|---|
| fr | A-c (vue c) | 976 | 0 ; 0 sur 75 tirés | 1,00 [0,16 ; 1,00] | [0,12 ; 0,90] | 3 266 (6 586) | 1 178 (1,7 %) ; ancien 1 100 |
| fr | A-pref (rang) | 815 | 162 ; 13 sur 93 tirés | 0,83 [0,07 ; 1,00] | [0,14 ; 0,91] | 2 375 (6 247) | 2 964 (5,6 %) ; ancien 895 |
| fr | A-pref (historique) | 153 | 823 ; 23 sur 127 tirés | 0,16 [0,00 ; 0,95] | [0,03 ; 0,60] | 3 091 (7 336) | 56 498 (97,5 %) ; ancien 4 763 |
| fr | A-lex (null = non retenu) | 27 | 949 ; 22 sur 102 tirés | 0,03 [0,00 ; 0,78] | [0,01 ; 0,19] | 4 067 (7 459) | 65 574 (97,5 %) ; ancien 20 747 |
| fr | A-lex lu avec les vacuités | 63 | 914 ; 18 sur 84 tirés | 0,06 [0,00 ; 0,88] | [0,01 ; 0,22] | 4 520 (7 487) | 56 486 (84,2 %) ; ancien 11 300 |
| en | A-c (vue c) | 217 | 210 ; 3 sur 38 tirés | 0,51 [0,14 ; 0,94] | [0,23 ; 0,72] | 796 (669) | 389 (8,0 %) ; ancien 365 |
| en | A-pref (rang) | 402 | 25 ; 8 sur 58 tirés | 0,94 [0,40 ; 1,00] | [0,48 ; 0,96] | 288 (416) | 221 (5,7 %) ; ancien 179 |
| en | A-pref (historique) | 280 | 147 ; 15 sur 76 tirés | 0,66 [0,16 ; 0,96] | [0,29 ; 0,78] | 447 (541) | 516 (11,9 %) ; ancien 363 |

Lecture : A-c français, aucun juste écarté sur 75 tirés : R_f = 1,00 et son intervalle est **[0,16 ; 1,00]** (le premier jet donnait 1,00 pour [0,12 ; 0,90], estimation hors de l'intervalle). La perte n'est bornée qu'à 3 266 codes au plus (0,16 de R_f en borne basse) ;
démontrer R_f >= 0,75 demande environ 1 178 écartés tirés (1,7 %), atteignable. Pour A-lex, A-lex avec vacuités, A-pref historique et A-cert, le calcul demande plus de 56 000 écartés (presque tous) : hors de portée, on publie la borne obtenue (§ 6).
Pour A-lex la borne basse de J_garde vaut 0,05 (J_garde estimé : 27) : la taille requise passe de 20 747 (borne Beta) à 65 574. Les null d'A-pref (160 fr, 72 en dans C) sont comptés écartés ; A-lex est lu aussi avec les vacuités.

## 4. Attribution par transition sur C (§ 7)

Seules E0 → E1, E1 → E2 et E5 → E6 changent des couples ; E2→E5 et E6→E7 : aucun couple, aucun statut. Détail, intervalles et identités : `transitions` dans le JSON.

| transition | effet | précision des ajoutés / retirés | ΔP (part abstention + part ajout) | Δ justes par texte |
|---|---|---|---|---|
| fr E0 → E1 | +161 ajoutés (noms propres) | ajoutés 22 % (4 sur 18) | +0,048 pt (0,000 + 0,048) | +0,12 [0,04 ; 0,24] |
| fr E1 → E2 | −12 retirés | retirés 0 sur 3 | +0,0002 pt (tout par abstention) | 0 |
| fr E5 → E6 | −153 retirés (151 du texte indéterminé 104), +140 ajoutés (137 du positif 68) | 0 juste sur 46 retirés ; 0 sur 11 ajoutés | ≈ 0 (+0,003 pt abstention, −0,003 pt ajout) | 0 |
| en E0 → E1 | +72 ajoutés | ajoutés 25 % (5 sur 20) | +0,23 pt (tout par ajout) | +0,18 [0,07 ; 0,33] |

**Bornes garanties conservatrices** (`intervalle_garanti`, par la même construction : P_S, P_S', P_abst, P_ajout sont les précisions de quatre domaines au plus, chacune au niveau simultané 1 − 0,05/k ; ΔP et les parts de Shapley en sont des combinaisons linéaires, bornées par arithmétique d'intervalles ;
deux domaines identiques sont une seule variable, d'où ΔP = 0 exactement quand rien n'est retiré ni ajouté). Valides par construction, non simulées, **très larges** : fr E0 → E1 : ΔP dans [-35,3 ; 35,7] points (valeur +0,05), en E0 → E1 : [-38,5 ; 39,7] ; elles ne démontrent aucun effet, et ne le pourraient pas avec ces effectifs ;
elles sont exactes (ΔP = 0, intervalle [0 ; 0]) pour 4 transitions fr et 6 transitions en où aucun couple n'est retiré ni ajouté. Variation des justes par texte (justes des ajoutés et des retirés, chacun à 2,5 %) : fr E0 → E7 [-0,10 ; 0,51], fr E5 → E6 [-0,09 ; 0,20], fr E0 → E1 [0,03 ; 0,28]. Les intervalles `intervalle_principal` (quantiles de tirages Beta joints) restent **non validés**.

Dans C, E5 → E6 compte 140 ajoutés et non 379 : 239 couples du texte positif 156 sont hors de C (interrompu de E0 à E5) ; ce gain n'est pas départagé entre code et délai. Remplacements (même texte, même famille à deux caractères) :
aucun observé (E5 → E6 : 2 couples texte x famille candidats, 0 observé dans l'échantillon).
**Correction effective de K : non calculée** (`correction_effective_de_K`) : les preuves compactes ne donnent pas d'identifiant d'élément de K pour les appuis non lexicaux, et la différence de K demande le chargeur de K du moteur.

## 5. Écarts avec le v1 expliqués

- **I-1** : l'intervalle du v1 (bootstrap) est dégénéré ou trop étroit dans les strates sans juste ; v2 publie un intervalle **garanti** (Clopper-Pearson simultané, § 0), trois intervalles non garantis (Korn-Graubard, Wilson à n_eff : approchés ; Beta : non validé), le Clopper-Pearson par strate (`strates_clopper_pearson`) et garde le bootstrap en secondaire, marqué `degenere`. R_f a un intervalle validé (§ 3).
- **I-2** : les null d'A-pref et A-lex sont comptés dans `nulls_comptes_non_retenus` ; A-lex a ses deux lectures. Les 239 null du texte 156 (interrompu dans le rejeu A-pref, mais aussi de E0 à E5) sont hors de C et hors des lectures filtrées.
- **M-1** : le v1 publiait deux définitions des justes par texte. Une seule est gardée : J^ (Horvitz-Thompson) / textes. L'ancienne, précision x volume exact / textes, valait 3,32 contre 3,22 (fr E0 comparable) parce que le volume estimé par les poids (67 597) n'est que 97,2 % du volume exact (69 541) : le rapport
  V / N^ gonflait les justes de 3 %. La somme des estimations par texte égale désormais l'estimation d'ensemble (écart max 4,5e-13).
- **Périmètre** : C (295 textes fr) remplace le « comparable » du 14/12 (292) pour les comparaisons entre états ; le périmètre du 14/12 est gardé (`par_perimetre.comparable_1412`) pour le tableau v1/v2 (`comparaison_v1`).

## 6. Contrôles du § 8 (tous passés sur les données du 19/12)

1 : somme des N_h = 76 110 = union des `couples.jsonl` ; comptes de la population = ceux de chaque état, texte par texte (8 états). 2 : somme par texte = ensemble, 160 domaines. 3 : identité comptable et somme exacte des parts de Shapley (écart 0), 16 transitions.
4 : moyenne des réplicats bootstrap à moins d'une demi-largeur, 120 domaines (pire rapport 0,16). 5 : 334 couples dans leur strate reconstruite ; 19 strates ; aucun jugement hors tirage. 6 : **non applicable** (pas d'état E8, E9) ; la fonction est vérifiée sur E6/E7 (égaux octet pour octet) et E0/E7 (échec détecté).

## 7. Non fait

Correction effective de K (§ 7) ; ressource nommée et rang de l'appui de traduction (§ 9, catégorie 3 lue sur la présence d'un fait de sens hypothétique) ; ventilation par genre (sans objet : un seul genre) ; second passage à 3 600 s (§ 4) ; tirage stratifié par nature d'appui des écartés (§ 6) ; intervalle de précision étroit : seul l'intervalle garanti est validé, et il est large (§ 0) ; simulation de couverture des bornes des grandeurs de transition (§ 4 : valides par construction, non simulées) ; simulation du bootstrap par texte (les populations synthétiques n'ont pas de textes) ; simulation de R_f pour A-pref historique, A-lex avec vacuités, A-cert, A-renf ; variance du tirage en deux phases (les cellules de pondération sont traitées comme des strates à tirage simple).

## 8. Plan de la campagne suivante : allocation de l'échantillon (`scripts/allouer_echantillon.py`, `allocation.json`, `allocation.md`)

**Rien n'est tiré.** Le script calcule, à partir des effectifs de strate du 19/12 et d'hypothèses de taux déclarées (0,5 % ; 2 % ; 10 %, homogènes ou réalistes (S1 à 45 %), et les taux observés du 19/12), l'allocation minimale n_h telle que :
(a) P(0 juste observé | taux 2 %) ≤ 5 % dans toute strate de plus de 5 % du volume (hypergéométrique exact) ; (b) la couverture simulée de Korn-Graubard ≥ 93 % dans tous les scénarios (10 000 répétitions) ; (c) l'espérance de la demi-largeur de l'intervalle garanti ≤ 3 points
(objectif en paramètre ; la décision de l'orchestration donne 3 points pour le français, la même valeur est employée pour l'anglais, à confirmer). Planchers : 15 couples par strate, 30 par strate de transition (§ 5 du protocole), ou toute la strate si elle est plus petite.
Méthode : planchers, minimum de (a), glouton sur (c) (espérance exacte de la demi-largeur par loi hypergéométrique), puis mise à l'échelle λ au pas de 2 % jusqu'à ce que (b) et (c) tiennent sur le garanti publié. Minimale à la précision de cette procédure, non au sens d'un optimum exact.

### anglais (objectif 3 points, λ = 1,21)

| strate | N_h | part du volume | déjà jugés (19/12) | n_h (échantillon total) | charge (couples à juger) | contrainte déterminante |
|---|---|---|---|---|---|---|
| en|commun|S1|11111111|pr0 | 33 | 0,61 % | 15 | 33 | 18 | strate entière |
| en|commun|S1|11111111|pr1 | 455 | 8,41 % | 26 | 430 | 404 | (c) glouton x échelle 1,21 (simulation : (b) et (c) sur le garanti publié) |
| en|commun|S2|11111111|pr0 | 3803 | 70,26 % | 23 | 1298 | 1275 | (c) glouton x échelle 1,21 (simulation : (b) et (c) sur le garanti publié) |
| en|commun|S2|11111111|pr1 | 1050 | 19,40 % | 15 | 540 | 525 | (c) glouton x échelle 1,21 (simulation : (b) et (c) sur le garanti publié) |
| en|gagne|S1|01111111 | 72 | 1,33 % | 20 | 72 | 52 | strate entière |
| **total en** | 5413 | 100 % | 99 | 2373 | **2274** | |

### français (objectif 3 points, λ = 1,164)

| strate | N_h | part du volume | déjà jugés (19/12) | n_h (échantillon total) | charge (couples à juger) | contrainte déterminante |
|---|---|---|---|---|---|---|
| fr|commun|S1|11111111|pr0lx0 | 299 | 0,42 % | 15 | 87 | 72 | (c) glouton x échelle 1,164 (simulation : (b) et (c) sur le garanti publié) |
| fr|commun|S1|11111111|pr0lx1 | 31 | 0,04 % | 15 | 18 | 3 | plancher x échelle 1,164 (simulation : (b) et (c) sur le garanti publié) |
| fr|commun|S1|11111111|pr1lx0 | 1654 | 2,34 % | 25 | 276 | 251 | (c) glouton x échelle 1,164 (simulation : (b) et (c) sur le garanti publié) |
| fr|commun|S1|11111111|pr1lx1 | 104 | 0,15 % | 15 | 40 | 25 | (c) glouton x échelle 1,164 (simulation : (b) et (c) sur le garanti publié) |
| fr|commun|S2|11111111|pr0lx0 | 51195 | 72,41 % | 20 | 1994 | 1974 | (c) glouton x échelle 1,164 (simulation : (b) et (c) sur le garanti publié) |
| fr|commun|S2|11111111|pr0lx1 | 1145 | 1,62 % | 15 | 154 | 139 | (c) glouton x échelle 1,164 (simulation : (b) et (c) sur le garanti publié) |
| fr|commun|S2|11111111|pr1lx0 | 13830 | 19,56 % | 15 | 822 | 807 | (c) glouton x échelle 1,164 (simulation : (b) et (c) sur le garanti publié) |
| fr|commun|S2|11111111|pr1lx1 | 1734 | 2,45 % | 15 | 207 | 192 | (c) glouton x échelle 1,164 (simulation : (b) et (c) sur le garanti publié) |
| fr|gagne|S1|00000011 | 17 | 0,02 % | 2 | 17 | 15 | strate entière |
| fr|gagne|S1|01111111 | 161 | 0,23 % | 18 | 54 | 36 | (c) glouton x échelle 1,164 (simulation : (b) et (c) sur le garanti publié) |
| fr|gagne|S2|00000011 | 362 | 0,51 % | 30 | 75 | 45 | (c) glouton x échelle 1,164 (simulation : (b) et (c) sur le garanti publié) |
| fr|perdu|S1|11111100 | 24 | 0,03 % | 20 | 24 | 4 | strate entière |
| fr|perdu|S2|11000000 | 12 | 0,02 % | 3 | 12 | 9 | strate entière |
| fr|perdu|S2|11111100 | 129 | 0,18 % | 27 | 38 | 11 | (c) glouton x échelle 1,164 (simulation : (b) et (c) sur le garanti publié) |
| **total fr** | 70697 | 100 % | 235 | 3818 | **3583** | |

`n_h` est l'échantillon **total** de la strate (couples déjà jugés le 19/12 compris) ; `charge` = max(0, n_h − déjà jugés) = **couples à juger** (§ 5 du protocole : « les couples déjà jugés le 19/12 comptent dans l'échantillon de leur strate »). Les deux totaux sont publiés.

Échantillon total (n_h) : **fr 3 818, en 2 373, soit 6 191 couples**. Charge nette, **couples à juger** : **fr 3 583, en 2 274, soit 5 857 couples** (contre 235 et 99 déjà jugés le 19/12).
Tous les critères atteints dans la simulation finale : oui. Contrôles : (a) oui/oui ; (b) couverture minimale simulée de Korn-Graubard 94,8 % (fr), 98,4 % (en) ; (c) demi-largeur maximale de l'espérance du garanti 2,97 points (fr), 2,99 points (en).

**Charge nette selon l'objectif de demi-largeur** (mêmes procédures, mêmes graine et critères, fr et en au même objectif ; sorties de `allouer_echantillon.py --objectif-fr X --objectif-en X`, tous critères atteints) :

| objectif | fr : échantillon total ; couples à juger | en : échantillon total ; couples à juger | total : échantillon ; à juger |
|---|---|---|---|
| 2 points | 8 200 ; **7 965** | 3 181 ; **3 082** | 11 381 ; **11 047** |
| 3 points | 3 818 ; **3 583** | 2 373 ; **2 274** | 6 191 ; **5 857** |
| 5 points | 1 433 ; **1 198** | 1 070 ; **971** | 2 503 ; **2 169** |

**Ce qui coûte.** La contrainte qui détermine l'allocation est (c), à 3 points, dans l'hypothèse la plus large (réaliste à 10 %) ; (a) et (b) sont satisfaites avant la mise à l'échelle : la demi-largeur garantie ne baisse que comme 1/√n. Échantillon total de l'étape (c) seule (forme littérale du garanti, une hypothèse à la fois ; entre parenthèses, couples à juger) :
- en : homogène 0,5 % 458 (à juger 359) ; homogène 2 % 562 (à juger 463) ; homogène 10 % 1 722 (à juger 1 623) ; observés du 19/12 831 (à juger 732) ; réaliste 0,5 % 555 (à juger 456) ; réaliste 2 % 849 (à juger 750) ; réaliste 10 % 1 978 (à juger 1 879)
- fr : homogène 0,5 % 601 (à juger 366) ; homogène 2 % 914 (à juger 679) ; homogène 10 % 2 949 (à juger 2 714) ; observés du 19/12 604 (à juger 369) ; réaliste 0,5 % 691 (à juger 456) ; réaliste 2 % 1 106 (à juger 871) ; réaliste 10 % 3 283 (à juger 3 048)
Sensibilité à l'objectif de demi-largeur (étape 1, toutes hypothèses ; échantillon total, entre parenthèses couples à juger) : en : 2 points : 2 801 (2 702), 3 points : 1 978 (1 879), 5 points : 883 (784), 10 points : 458 (359) ; fr : 2 points : 7 108 (6 873), 3 points : 3 283 (3 048), 5 points : 1 256 (1 021), 10 points : 530 (305).
**Limites.** (c) vaut pour le domaine « langue entière » ; un filtre ou un état de lecture ne porte qu'une fraction des couples tirés et sera plus large (A-lex, A-pref historique restent hors de portée à ces effectifs). Les effectifs sont ceux du 19/12 : ceux de la campagne suivante les changeront (`--effectifs`).
L'allocation suppose des cellules de pondération à tirage simple sans remise ; la procédure de tirage (une ou deux phases) reste à fixer.

## 9. Corrections de la délégation « corrections-mesure-v2 » (20/12) : effet sur les chiffres du 19/12

Sept corrections décidées par l'orchestration, après les tests écrits d'après la spécification (`tests_spec/`, 6 échecs sur 184). Résultat sur les données du 19/12 : **aucune estimation ponctuelle, aucun intervalle, aucun effectif `n_h` de l'allocation n'a changé** (la charge est désormais nette des couples déjà jugés, § 8) ; seuls changent le décompte « couples jugés » de 40 cellules de ventilation sur 388, et des champs ou des textes ajoutés. Comparaison champ par champ de `resultats_v2.json` avant et après : aucun écart d'estimation ni d'intervalle.

1. **Charge** : `n_h` (échantillon total de la strate) et `charge` = max(0, n_h − déjà jugés) (couples à juger) sont tous deux publiés, avec leurs totaux (`echantillon_total`, `charge_totale`) ; voir § 8. Les `n_h` n'ont pas changé (même graine, même simulation : `simulation_finale` identique).
2. **Estimation de Horvitz-Thompson supérieure au volume d'un sous-domaine** : n'arrête plus la mesure. Estimation ponctuelle publiée = HT non tronqué, avec une note ; intervalle garanti calculé ; Korn-Graubard et Wilson de « justes par texte » déclarés non définis (`justes_par_texte_defini` faux, `justes_par_texte_note`) ; pour R_f, la composante n'a pas d'intervalle (note). Sur les données du 19/12 le cas ne se présente dans aucun domaine (la mesure n'a jamais été arrêtée par lui) : aucun chiffre ne change.
3. **Strate recensée** (n_h = N_h, N = 1 compris) : variance nulle, acceptée ; le refus « moins de deux couples » ne vaut que pour une strate échantillonnée (n_h < N_h). Aucun effet sur le 19/12 (aucune strate recensée à moins de deux couples tirés n'y figurait).
4. **C vide pour une langue** : arrêt « DONNÉE MANQUANTE OU INCOHÉRENTE : ensemble commun C vide pour la langue ... », code 1 (avant : exception brute). C n'est vide en aucune langue le 19/12 (295 textes fr, 100 en).
5. **Fichier absent** : même message, code 1 (avant : `FileNotFoundError` brute à l'empreinte des preuves).
6. **« Couples jugés » = J + F** (seuil de 20 du § 9) ; les indécidables sont comptés à part (`couples_indecidables`). Avant, `couples_juges` comptait aussi les indécidables. Effet : **`couples_juges` change dans 40 cellules sur 388** (l'indécidable n'y est plus compté) ; **une seule cellule change de statut** : fr, `T:E5->E6:retirés`, `nature=2_appui_lexical_direct`, 20 → 19 couples jugés (1 indécidable), donc `effectif_insuffisant` passe de faux à vrai et le commentaire comparatif n'y est plus autorisé. Le seuil de publication des familles à deux caractères suit la même règle : aucun changement d'ensemble de cellules publiées.
7. **C** est défini sur les états E0 à E7 seulement ; les lectures filtrées se lisent sur C ∩ textes complets du rejeu filtré, les textes de C perdus par le rejeu sont listés (`ensemble_commun.textes_de_C_perdus_par_le_rejeu_filtre`). Le texte 156 est interrompu de E0 à E5 **et** dans le rejeu E7_pref : il est hors de C par les états (E0 à E5) ; il n'y a donc aucun texte de C perdu par le rejeu, et les domaines des états et des filtres sont inchangés (295 fr, 100 en).
