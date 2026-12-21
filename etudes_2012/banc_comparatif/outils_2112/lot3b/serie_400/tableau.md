# Performances computationnelles (§ 4.8)

Machine : #{charge_au_depart:0.16,coeurs:4,conteneur_partage_possible:false,date:"2026-12-20T22:03:55Z",machine_chargee:false,memoire_kb:16473128,noyau:"Linux 6.18.44-fc-v3140",processeur:"Intel(R) Xeon(R) Processor @ 2.30GHz",swipl:"SWI-Prolog version 11.0.3 for x86_64-linux"}

Répétitions : 1 ; documents par répétition : 400 ; interrompus : [10]

## Temps par document (s ; médiane des répétitions)

| | médiane | p95 | max |
|---|---|---|---|
| CPU | 3.4730953466666667 | 12.091103346666666 | 30.478121346666665 |
| mur | 3.4804893 | 12.097289300000002 | 30.5206053 |

## Débit

```
_50683432{de_bout_en_bout_textes_par_heure_et_par_coeur:_50843400{max:610.6153123532174,mediane:610.6153123532174,min:610.6153123532174,valeurs:[610.6153123532174]},definition:"en regime : textes lus / somme des CPU par document (analyseur compris), sans le chargement ; de bout en bout : textes lus / CPU (utilisateur + système, chronométré) du processus entier, chargement de K et de la base compris",en_regime_textes_par_heure_et_par_coeur:_50843196{max:824.8810063380387,mediane:824.8810063380387,min:824.8810063380387,valeurs:[824.8810063380387]}}
```

## Mémoire

```
_50843448{au_repos_apres_chargement_ko:_50843728{max:2512328,mediane:2512328,min:2512328,valeurs:[2512328]},pic_rss_ko_par_processus:_50843562{raison:"GNU time absent : voir pic_selon_la_mesure_ko (VmHWM, /proc/self/status)",statut:non_mesure},pic_selon_la_mesure_ko:_50843878{max:3946388,mediane:3946388,min:3946388,valeurs:[3946388]}}
```

## Coût par étape

```
_50521666{mediane_par_document_s:mediane{analyseur_externe:_50682036{max:0.016566666666666667,mediane:0.016566666666666667,min:0.016566666666666667,valeurs:[0.016566666666666667]},analyseur_prolog:_50682098{max:0.00039868,mediane:0.00039868,min:0.00039868,valeurs:[0.00039868]},ecriture:_50681540{max:0.0440925,mediane:0.0440925,min:0.0440925,valeurs:[0.0440925]},hors_etapes:_50681788{max:0.0010865,mediane:0.0010865,min:0.0010865,valeurs:[0.0010865]},indexation:_50681726{max:1.0420265,mediane:1.0420265,min:1.0420265,valeurs:[1.0420265]},lecteur:_50681974{max:0.0012055,mediane:0.0012055,min:0.0012055,valeurs:[0.0012055]},noyau:_50681912{max:3.0700745,mediane:3.0700745,min:3.0700745,valeurs:[3.0700745]},raisonnement:_50681664{max:1.578418,mediane:1.578418,min:1.578418,valeurs:[1.578418]},selection:_50681850{max:0.383084,mediane:0.383084,min:0.383084,valeurs:[0.383084]},verification:_50681602{max:0.22555350000000002,mediane:0.22555350000000002,min:0.22555350000000002,valeurs:[0.22555350000000002]}},note:"analyseur_externe : CPU des processus enfants (1/100 s) ; la preference est dans le noyau (raisonnement), docs/MESURE_ETAPES.md § 3 ; part_du_cpu : etapes principales seules",part_du_cpu:part{analyseur_externe:0.0038566908019503896,analyseur_prolog:9.225988544407165e-05,hors_etapes:0.0002661228282541775,lecteur:0.0002947286910159956,noyau:0.8930515762546609,selection:0.10243862153867435},somme_s:somme{analyseur_externe:_50682800{max:6.564333333333354,mediane:6.564333333333354,min:6.564333333333354,valeurs:[6.564333333333354]},analyseur_prolog:_50682862{max:0.1570322000000006,mediane:0.1570322000000006,min:0.1570322000000006,valeurs:[0.1570322000000006]},ecriture:_50682304{max:19.48230199999998,mediane:19.48230199999998,min:19.48230199999998,valeurs:[19.48230199999998]},hors_etapes:_50682552{max:0.4529580000000001,mediane:0.4529580000000001,min:0.4529580000000001,valeurs:[0.4529580000000001]},indexation:_50682490{max:421.69271099999986,mediane:421.69271099999986,min:421.69271099999986,valeurs:[421.69271099999986]},lecteur:_50682738{max:0.5016469999999998,mediane:0.5016469999999998,min:0.5016469999999998,valeurs:[0.5016469999999998]},noyau:_50682676{max:1520.0306510000005,mediane:1520.0306510000005,min:1520.0306510000005,valeurs:[1520.0306510000005]},raisonnement:_50682428{max:868.5441939999994,mediane:868.5441939999994,min:868.5441939999994,valeurs:[868.5441939999994]},selection:_50682614{max:174.35705700000008,mediane:174.35705700000008,min:174.35705700000008,valeurs:[174.35705700000008]},verification:_50682366{max:186.70775599999993,mediane:186.70775599999993,min:186.70775599999993,valeurs:[186.70775599999993]}},sous_etapes_comprises_dans:_50521738{ecriture:selection,indexation:noyau,raisonnement:noyau,verification:noyau}}
```

## Compilation initiale

```
_50843946{raison:"aucune commande de construction donnee (--construction-base, --construction-k) : le cout du chargement est dans memoire et dans les enregistrements chargement_k et chargement",statut:non_mesure}
```

## Parallélisation

```
_50844108{raison:"bloc parallele non demande",statut:non_mesure}
```

## qlf contre sources

```
_50844154{raison:"bloc qlf non demande",statut:non_mesure}
```

## Indexation et caches

```
_50844198{raison:"bloc des variantes non demande",statut:non_mesure}
```

## Rendement et coût

```
_51004206{annotations_exploitables_par_heure_cpu:_51004070{max:0.0,mediane:0.0,min:0.0,valeurs:[0.0]},annotations_justifiees_par_heure_cpu:_51004022{max:157958.3674752241,mediane:157958.3674752241,min:157958.3674752241,valeurs:[157958.3674752241]},cout_par_millier_exploitables:_51004174{raison:"aucun tarif donne (--tarif, --date-tarif)",statut:non_mesure},cout_par_millier_justes_estimees:_51004174{raison:"aucun tarif donne (--tarif, --date-tarif)",statut:non_mesure},definition:"justifiee : code conclu, de statut etabli ou conditionnel (preuve verifiee) ; les etabli seuls sont comptes dans les documents (champ etablis) ; exploitable : exploitabilite.exploitable ; CPU : celui du document, analyseur compris, sans le chargement ; cout d'un millier = tarif x heures CPU par annotation x 1000 ; justes estimees = exploitables x precision",exploitables_par_classe_d_usage:classe{},parametres:_51004332{precision:null,tarif:null}}
```
