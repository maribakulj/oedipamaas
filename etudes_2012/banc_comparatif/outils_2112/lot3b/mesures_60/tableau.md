# Performances computationnelles (§ 4.8)

Machine : #{charge_au_depart:0.28,coeurs:4,conteneur_partage_possible:false,date:"2026-12-20T22:54:57Z",machine_chargee:false,memoire_kb:16473128,noyau:"Linux 6.18.44-fc-v3140",processeur:"Intel(R) Xeon(R) Processor @ 2.30GHz",swipl:"SWI-Prolog version 11.0.3 for x86_64-linux"}

Répétitions : 3 ; documents par répétition : 60 ; interrompus : [2,2,2]

## Temps par document (s ; médiane des répétitions)

| | médiane | p95 | max |
|---|---|---|---|
| CPU | 1.3671349 | 11.9050048 | 14.116898533333334 |
| mur | 1.3894332 | 11.940074033333334 | 14.138770033333333 |

## Débit

```
_77738{de_bout_en_bout_textes_par_heure_et_par_coeur:_77920{max:569.8938818289008,mediane:566.7490913828624,min:563.4851882736789,valeurs:[566.7490913828624,563.4851882736789,569.8938818289008]},definition:"en regime : textes lus / somme des CPU par document (analyseur compris), sans le chargement ; de bout en bout : textes lus / CPU (utilisateur + système, chronométré) du processus entier, chargement de K et de la base compris",en_regime_textes_par_heure_et_par_coeur:_77852{max:1085.468195379677,mediane:1082.7307406401064,min:1080.2254445402416,valeurs:[1080.2254445402416,1082.7307406401064,1085.468195379677]}}
```

## Mémoire

```
_77954{au_repos_apres_chargement_ko:_78024{max:2512432,mediane:2512360,min:2512104,valeurs:[2512360,2512432,2512104]},pic_rss_ko_par_processus:_77970{raison:"GNU time absent : voir pic_selon_la_mesure_ko (VmHWM, /proc/self/status)",statut:non_mesure},pic_selon_la_mesure_ko:_78062{max:2970344,mediane:2970180,min:2969932,valeurs:[2970180,2970344,2969932]}}
```

## Coût par étape

```
_76012{mediane_par_document_s:mediane{analyseur_externe:_76696{max:0.042666666666666665,mediane:0.04066666666666666,min:0.04033333333333333,valeurs:[0.042666666666666665,0.04033333333333333,0.04066666666666666]},analyseur_prolog:_76770{max:0.0008613666666666667,mediane:0.0008393666666666667,min:0.0008017333333333334,valeurs:[0.0008017333333333334,0.0008613666666666667,0.0008393666666666667]},ecriture:_76104{max:0.0134065,mediane:0.0132735,min:0.013101,valeurs:[0.013101,0.0132735,0.0134065]},hors_etapes:_76400{max:0.000888,mediane:0.0008395,min:0.000829,valeurs:[0.000829,0.0008395,0.000888]},indexation:_76326{max:0.5694725,mediane:0.5450005,min:0.442618,valeurs:[0.5694725,0.442618,0.5450005]},lecteur:_76622{max:0.0011235,mediane:0.0011020000000000001,min:0.001102,valeurs:[0.0011020000000000001,0.001102,0.0011235]},noyau:_76548{max:1.224882,mediane:1.207911,min:1.2020825,valeurs:[1.207911,1.224882,1.2020825]},raisonnement:_76252{max:0.5592619999999999,mediane:0.5570735,min:0.5533144999999999,valeurs:[0.5533144999999999,0.5592619999999999,0.5570735]},selection:_76474{max:0.1510505,mediane:0.140689,min:0.1406695,valeurs:[0.140689,0.1406695,0.1510505]},verification:_76178{max:0.0788465,mediane:0.076956,min:0.076265,valeurs:[0.0788465,0.076265,0.076956]}},note:"analyseur_externe : CPU des processus enfants (1/100 s) ; la preference est dans le noyau (raisonnement), docs/MESURE_ETAPES.md § 3 ; part_du_cpu : etapes principales seules",part_du_cpu:part{analyseur_externe:0.014571383148950985,analyseur_prolog:0.0002647709290496761,hors_etapes:0.0002646321045155176,lecteur:0.0003374318979457185,noyau:0.8880080115230151,selection:0.09655377039652285},somme_s:somme{analyseur_externe:_77480{max:2.9506666666666694,mediane:2.805999999999999,min:2.7973333333333326,valeurs:[2.9506666666666694,2.805999999999999,2.7973333333333326]},analyseur_prolog:_77554{max:0.05620793333333332,mediane:0.05098673333333334,min:0.049311733333333295,valeurs:[0.049311733333333295,0.05620793333333332,0.05098673333333334]},ecriture:_76888{max:2.1019919999999988,mediane:2.0971360000000003,min:2.0919739999999996,valeurs:[2.0971360000000003,2.1019919999999988,2.0919739999999996]},hors_etapes:_77184{max:0.05400399999999999,mediane:0.05096,min:0.05036400000000001,valeurs:[0.05036400000000001,0.05096,0.05400399999999999]},indexation:_77110{max:43.02867300000001,mediane:41.98678499999998,min:40.40340799999999,valeurs:[43.02867300000001,40.40340799999999,41.98678499999998]},lecteur:_77406{max:0.065413,mediane:0.06497899999999998,min:0.06478899999999999,valeurs:[0.06497899999999998,0.06478899999999999,0.065413]},noyau:_77332{max:171.706543,mediane:171.00301700000006,min:170.79836799999998,valeurs:[171.706543,171.00301700000006,170.79836799999998]},raisonnement:_77036{max:109.27537399999999,mediane:107.394619,min:107.24509500000002,valeurs:[107.24509500000002,109.27537399999999,107.394619]},selection:_77258{max:18.864756000000003,mediane:18.593284999999995,min:18.471119999999996,valeurs:[18.471119999999996,18.864756000000003,18.593284999999995]},verification:_76962{max:17.083356000000002,mediane:17.082399000000002,min:17.000978,valeurs:[17.083356000000002,17.000978,17.082399000000002]}},sous_etapes_comprises_dans:_76084{ecriture:selection,indexation:noyau,raisonnement:noyau,verification:noyau}}
```

## Compilation initiale

```
_78084{raison:"aucune commande de construction donnee (--construction-base, --construction-k) : le cout du chargement est dans memoire et dans les enregistrements chargement_k et chargement",statut:non_mesure}
```

## Parallélisation

```
par_nombre_de_processus{1:_80654{debit_textes_par_heure:_80686{max:641.322549613425,mediane:617.0987786586674,min:613.3366650386743,valeurs:[613.3366650386743,617.0987786586674,641.322549613425]},documents:60,efficacite:1.0,identite_des_sorties:_80840{details:["lignes paralleles : 60 ; lignes de la serie : 60 ; lignes paralleles absentes de la serie : 1","lignes paralleles : 60 ; lignes de la serie : 60 ; lignes paralleles absentes de la serie : 1"],statut:differentes},mur_en_regime_s:_80766{max:286.97436,mediane:281.834631,min:270.825055,valeurs:[286.97436,281.834631,270.825055]},mur_s:_80920{max:352.172,mediane:350.025,min:336.804,valeurs:[352.172,350.025,336.804]},processus:1},2:_80268{debit_textes_par_heure:_80300{max:944.6050370188964,mediane:902.6930342187527,min:878.9706277315233,valeurs:[944.6050370188964,878.9706277315233,902.6930342187527]},documents:60,efficacite:0.7314007622741178,identite_des_sorties:_80454{details:["lignes paralleles : 60 ; lignes de la serie : 60 ; lignes paralleles absentes de la serie : 1","lignes paralleles : 60 ; lignes de la serie : 60 ; lignes paralleles absentes de la serie : 2","lignes paralleles : 60 ; lignes de la serie : 60 ; lignes paralleles absentes de la serie : 1"],statut:differentes},mur_en_regime_s:_80380{max:171.846482,mediane:165.980446,min:161.33331,valeurs:[161.33331,171.846482,165.980446]},mur_s:_80568{max:245.742,mediane:239.284,min:228.667,valeurs:[228.667,245.742,239.284]},processus:2},4:_79882{debit_textes_par_heure:_79914{max:1163.5423400129282,mediane:1112.822705704762,min:1097.6502154646719,valeurs:[1097.6502154646719,1112.822705704762,1163.5423400129282]},documents:60,efficacite:0.4508284346809135,identite_des_sorties:_80068{details:["lignes paralleles : 60 ; lignes de la serie : 60 ; lignes paralleles absentes de la serie : 1","lignes paralleles : 60 ; lignes de la serie : 60 ; lignes paralleles absentes de la serie : 1","lignes paralleles : 60 ; lignes de la serie : 60 ; lignes paralleles absentes de la serie : 1"],statut:differentes},mur_en_regime_s:_79994{max:115.114812,mediane:113.196246,min:105.435729,valeurs:[115.114812,113.196246,105.435729]},mur_s:_80182{max:196.784,mediane:194.101,min:185.64,valeurs:[196.784,194.101,185.64]},processus:4}}
```

## qlf contre sources

```
_431258{avec_qlf:_431326{chargement_cpu_s:_431162{max:13.085454,mediane:12.624262,min:11.275587,valeurs:[12.624262,13.085454,11.275587]},chargement_mur_s:_431072{max:16.646417,mediane:16.116546,min:14.288652,valeurs:[16.116546,16.646417,14.288652]}},note:"sans qlf = requetes_index.qlf absent : la commande le regenere puis le charge (compilation + chargement) ; le chargement direct des sources n'existe pas dans la commande ; une seule mesure",sans_qlf_regenere:_431338{chargement_cpu_s:15.838357,chargement_mur_s:19.478234}}
```

## Indexation et caches

```
_431372{raison:"bloc des variantes non demande",statut:non_mesure}
```

## Rendement et coût

```
_503344{annotations_exploitables_par_heure_cpu:_503154{max:0.0,mediane:0.0,min:0.0,valeurs:[0.0,0.0,0.0]},annotations_justifiees_par_heure_cpu:_503064{max:156213.84529024418,mediane:155819.88779522362,min:155459.34113064478,valeurs:[155459.34113064478,155819.88779522362,156213.84529024418]},cout_par_millier_exploitables:_503312{raison:"aucun tarif donne (--tarif, --date-tarif)",statut:non_mesure},cout_par_millier_justes_estimees:_503312{raison:"aucun tarif donne (--tarif, --date-tarif)",statut:non_mesure},definition:"justifiee : code conclu, de statut etabli ou conditionnel (preuve verifiee) ; les etabli seuls sont comptes dans les documents (champ etablis) ; exploitable : exploitabilite.exploitable ; CPU : celui du document, analyseur compris, sans le chargement ; cout d'un millier = tarif x heures CPU par annotation x 1000 ; justes estimees = exploitables x precision",exploitables_par_classe_d_usage:classe{},parametres:_503470{precision:null,tarif:null}}
```
