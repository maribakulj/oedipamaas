# Mesure v2 de la précision du codage libre (données du 19/12)

Spécification : `docs/mesures/PROTOCOLE_C5_SUIVANTE_RAPPEL.md` §§ 4 à 9. Entrées (lecture seule) : `/home/user/donnees/campagnes_1912/c5_ablations/`. Rien n'est écrit hors de ce dossier.
Python 3.13 + numpy (requis ; arrêt explicite s'il manque). Graine publiée : **20261219**.

## Reproduction (commandes exactes)

```
cd /home/user/donnees/campagnes_2012/c5_suivante/mesure_v2
python3 -B scripts/simuler_couverture.py --sortie couverture.json            # validation de couverture, 10^4 répétitions par scénario (de l'ordre de 10 min, 4 processus ; code 1 si aucune méthode ne satisfait le critère)
python3 -B scripts/mesurer_v2.py --sortie .                                   # résultats (environ 30 s ; lit couverture.json : méthode retenue et statuts)
python3 -B scripts/allouer_echantillon.py --sortie allocation.json            # plan de la campagne suivante (ne tire rien ; quelques minutes, 4 processus ; lit resultats_v2.json pour les taux observés ; écrit aussi allocation.md)
sha256sum -c SHA256SUMS
python3 -B -m pytest -q -p no:cacheprovider tests                             # tests : fumée, Korn-Graubard / Wilson / R_f, intervalle garanti, allocation, corrections (§ 4, 5, 9)
```
Deux exécutions de `mesurer_v2.py` donnent le même `resultats_v2.json` à l'octet (vérifié sur cette machine).

## Interface de `mesurer_v2.py` (figée)

Arguments : `--sortie DIR` (obligatoire) ; `--campagne DIR` (défaut : le dossier de la campagne du 19/12) ; `--tirages-beta N` (défaut 100000) ; `--tirages-bootstrap N` (10000) ;
`--graine N` (20261219) ; `--couverture FICHIER` (défaut `SORTIE/couverture.json` ; sa validation est recopiée dans `validation_estimateur`, et lue AVANT le calcul : elle fixe la méthode principale et les statuts) ;
`--methode-principale {auto,aucune,clopper_pearson_bonferroni,korn_graubard,wilson_n_eff,beta_jeffreys}` (défaut `auto` : la méthode que retient `couverture.json`, aucune si la validation n'en retient pas ; forcer un nom ne change pas son statut) ;
`--ablation NOM=REP_ABLATION:REP_REFERENCE` (répétable ; contrôle 6 : les `couples.jsonl` normalisés des deux répertoires doivent être égaux octet pour octet).
Sortie : `DIR/resultats_v2.json` (clés triées).
Codes de sortie : 0 tout va bien (même si aucune méthode d'intervalle n'est validée : voir `validation_estimateur`) ; 1 donnée manquante ou incohérente (message `DONNÉE MANQUANTE OU INCOHÉRENTE : ...`, aucun repli) ; 2 un contrôle du § 8 a échoué (stderr : `CONTRÔLE n ÉCHEC : ...`,
`resultats_v2.json` est écrit avec `"publiable": false`). La validation de couverture n'a pas de code de sortie propre : un échec est recopié dans `validation_estimateur` et signalé sur stderr (`AVERTISSEMENT § 5`).
`simuler_couverture.py` : `--campagne`, `--sortie` (défaut `couverture.json`), `--repetitions` (10000), `--tirages` (10000 Beta par répétition), `--graine`, `--processus` (4) ; code 1 si aucune méthode de précision ne satisfait le critère (couverture >= 93 % partout et estimation ponctuelle toujours dans l'intervalle).
Sa sortie : `methodes.{clopper_pearson_bonferroni,clopper_pearson_litteral,beta_jeffreys,korn_graubard,wilson_n_eff}` (couverture minimale et scénario, `critere_de_couverture` propre à la méthode (95 % pour les deux Clopper-Pearson, 93 % pour les autres), `candidate`, estimation ponctuelle hors de l'intervalle au pire, largeur moyenne, scénarios en échec), `methode_retenue` (null si aucune ; la forme littérale n'est jamais candidate), `scenarios` (16, avec par méthode couverture, parts sous/au-dessus, largeur, et `couverture_justes_totaux_clopper_pearson_bonferroni`), `scenarios_indecidables` (8 scénarios hors protocole avec des indécidables inégaux entre S1 et S2 ; les deux Clopper-Pearson seulement),
`rappel_Rf` (35 scénarios, méthodes `composantes_alpha_0.05`, `composantes_alpha_0.025`, `kg_direct`, `methode_retenue`). Le bootstrap par texte n'est pas simulé (populations synthétiques sans texte). `couverture_v1_beta_4000rep.json` : première validation (Beta seul, 4 000 répétitions), gardée.

## Clés de `resultats_v2.json`

- `version`, `specification`, `campagne`, `graine`, `tirages_beta`, `tirages_bootstrap`, `publiable` (bool : les six contrôles), `entrees_sha256`, `validation_estimateur` (`statut`, `methode_retenue`, `methode_principale_employee`, `methodes.<m>.{couverture_minimale,scenario_du_minimum,ponctuelle_hors_intervalle_max,largeur_moyenne_sur_les_scenarios,critere_atteint_partout}`, `statuts`, `rappel_Rf`, `critere_atteint_partout`, ...), `estimateur`, `limites`.
- `ensemble_commun` (§ 4) : `textes_total`, `textes_dans_C` (C : états E0 à E7), `textes_hors_C`, `hors_C_par_etat` (par état E0..E7 et E7_pref ; un texte de E7_pref porte `hors_des_lectures_filtrees`), `couples_tires_hors_de_C`,
  `textes_dans_C_et_rejeu_filtre` (C ∩ textes complets du rejeu filtré E7_pref : le domaine des lectures filtrées), `textes_de_C_perdus_par_le_rejeu_filtre` (textes de C que le rejeu filtré perd), `couples_tires_hors_de_C_et_du_rejeu_filtre`, `lectures_filtrees`.
- `par_perimetre.{C|comparable_1412}.{fr|en}.{etats.E0..E7 | E7_par_S.{S1,S2} | filtres_de_E7.<filtre>[.par_S.{S1,S2}]}` (§ 5, § 6). Filtres : `A-c`, `A-pref` (rang de traduction cumulé), `A-pref_historique`, `A-lex` (null = non retenu),
  `A-lex_vacuites` (A-lex lu avec les vacuités ; fr seulement), `A-cert`, `A-renf`. `C` est l'ensemble commun (§ 4) ; `comparable_1412` est le périmètre du v1 (comparaison seulement). Chaque domaine porte :
  `volume_couples`, `textes`, `vide`, `echantillon.{juste,fausse,indecidable,textes_tires}`, `estimation.{justes,fausses,indecidables,jugees,precision,justes_par_texte,couples_par_texte,volume_estime_HT,ecart_volume_estime_vs_exact}`,
  `intervalle_principal` : le bloc de la méthode retenue par la validation, avec `methode_retenue` ; **`{methode_retenue: null, precision: null, statut}` quand aucune méthode ne satisfait le critère** (n'arrive plus : l'intervalle garanti est retenu).
  Les quatre candidates sont toujours publiées, chacune `{methode, statut, precision, justes_par_texte, largeur_precision, estimation_ponctuelle_dans_l_intervalle}` : **`intervalle_clopper_pearson_bonferroni`** (garanti ; + `H`, `strates_sans_couple_tire`, `volume_strates_sans_couple_tire`, `part_du_volume_sans_couple_tire`, `strates_recensees`, `etendu_pour_inclure_l_estimation_ponctuelle`, `precision_litterale` (forme Σ W_h L_h, Σ W_h U_h à la lettre de la décision d'orchestration), `niveau_par_strate_litteral`, `niveau_par_strate_justes`), `intervalle_korn_graubard` (+ `taille_effective.{n, H, df, n_eff, x_eff, effet_de_plan, n_eff_avant_df_et_plafond, variance_HT,
  n_eff_par_defaut, raison_n_eff_par_defaut (p_estime_nul | p_estime_un | variance_estimee_nulle), plafonne_a_n, df_plancher_applique}` et `taille_effective_justes_par_texte`), `intervalle_wilson_n_eff`, `intervalle_beta_non_valide` (l'ancien : + `mediane_a_posteriori` ; statut « non validé (couverture 42,6 % ; 42,5 % à 4 000 répétitions) »).
  `intervalle_secondaire_bootstrap.{precision,justes_par_texte,largeur_precision,degenere,tirages_valides,moyenne_replicats_precision,note}`,
  `volume_dans_strates_sans_echantillon` (couples du domaine dans des strates où aucun couple du domaine n'est tiré : non estimés) ; les filtres portent aussi `nulls_comptes_non_retenus`.
- `strates_clopper_pearson.<cellule>` : `N`, `n_tires`, `poids`, `juste`, `fausse`, `indecidable`, `clopper_pearson_95`, `borne_haute_zero_juste` (1 − 0,025^(1/n) si 0 juste). `clopper_pearson_par_S_bruts` : effectifs bruts non pondérés par S1/S2 de E7.
- `rappel_filtres_R_f.{fr|en}.<filtre>` (§ 6) : `volume_gardes`, `volume_ecartes`, `echantillon_gardes`, `echantillon_ecartes`, `J_garde`, `J_ecarte`, `R_f`, `intervalle_principal.{methode,statut,J_garde,J_ecarte,R_f,borne_basse_R_f_publiee,J_ecarte_maximal_plausible,estimation_ponctuelle_dans_l_intervalle,taille_effective_garde,taille_effective_ecarte,notes}`
  (Korn-Graubard par composante + encadrement monotone ; validé par simulation) et `intervalle_beta_non_valide.{J_garde,J_ecarte,R_f,borne_basse_R_f_publiee,J_ecarte_maximal_plausible,statut}` (l'ancien),
  `nulls_du_filtre_comptes_ecartes`, `taille_echantillon_ecartes_pour_R_ge_0_75.{critere_conservateur_J_garde_borne_basse (borne basse Korn-Graubard de J_garde),critere_conservateur_J_garde_borne_basse_beta_non_valide (ancien calcul),critere_J_garde_au_point}.{n,part_des_ecartes,j_ecarte_max_a_n,j_ecarte_toleré,verifie_minimal}`.
- `transitions.{fr|en}.<Ek->Ek+1 | E0->E7>` (§ 7, sur C) : `effectifs_exacts.{retires,ajoutes,gardes,S,Sprime,gardes_avec_statut_change,gardes_avec_nombre_d_hypotheses_change}`, `ensembles.{retires,gardes,ajoutes}` (un domaine chacun),
  `identite_comptable` (J, N des deux états et écarts), `precision.{P_S,P_Sprime,P_abst,P_ajout,delta_P,part_abstention,part_ajout}.{valeur,intervalle_principal,intervalle_bootstrap,intervalle_garanti}` (`intervalle_principal` : quantiles de tirages Beta joints, **non validés** ; `intervalle_garanti` : borne conservatrice par arithmétique d'intervalles sur les intervalles garantis de 4 domaines au plus, simultanée, valide par construction, non simulée ; voir `statut_intervalles_principaux`), `somme_des_parts_moins_delta_P`,
  `variation_justes_par_texte` (+ `intervalle_garanti`), `concentration_par_texte`. `remplacements`, `correction_effective_de_K` (statut `non_calculee`, avec ce qui manque).
- `ventilations.domaines.{fr|en}.<E0|E7|A-c|A-pref|A-lex|A-lex_vacuites|T:Ek->Ek+1:ajoutés|T:...:retirés>.cellules.<famille=X | nature=N_nom | famille=X|nature=N_nom | famille2=XY>` (§ 9) :
  même objet que ci-dessus (les trois intervalles) plus `couples_juges` (J + F tirés), `couples_indecidables` (comptés à part), `effectif_insuffisant` (< 20 couples jugés) et `commentaire_comparatif_autorise`. Natures : 1 nom propre, 2 appui lexical direct, 3 traduction, 4 relation de K, 5 postulat ; 0 : aucune preuve lue.
- `comparaison_v1` (v1 contre v2 sur le périmètre du 14/12), `m1_note`, `controles.{1..6}.{ok,message,...}`.

## Règles notables

- **Estimateur** : Horvitz-Thompson par strate (cellule de tirage, poids N_h/n_h) ; précision = J^/(J^ + F^) ; justes par texte = J^ / textes (une seule définition, M-1) ; indécidables comptés à part.
- **Intervalle principal de précision : Clopper-Pearson simultané (Bonferroni), garanti par construction** (décision de l'orchestration « intervalle-garanti » ; fonctions `cp_queue`, `intervalle_garanti_precision`, `intervalle_garanti_justes` de `mesurer_v2.py`).
  Aucune méthode asymptotique ne peut couvrir quand une strate de 72 % du volume n'a que 20 tirés : défaut du plan, corrigé par `allouer_echantillon.py`. Pour chaque strate du domaine (cellule de pondération ; H = strates où le domaine a un couple dans la population, celles où rien n'est tiré ayant les bornes [0 ; 1]),
  Clopper-Pearson exact ; bornes de la précision = Σ W_h L_h et Σ W_h U_h (W_h = poids de volume). **Extension aux indécidables** (la spécification est muette) : un Clopper-Pearson sur la part de couples jugés par strate (2H intervalles simultanés à 1 − 0,05/(2H)) et l'extremum de Σ M_h p_h / Σ M_h sur la boîte
  (`_extremum_rapport`), pour que la garantie porte sur J/(J+F) ; la forme littérale reste publiée (`precision_litterale`). Justes par texte : Clopper-Pearson simultané de la proportion de justes parmi les couples du domaine (niveau 1 − 0,05/H), divisé par le nombre de textes. Estimation ponctuelle hors de l'intervalle : étendu et déclaré (n'arrive pas ici).
  Transitions : arithmétique d'intervalles sur les précisions de domaines (retirés + gardés ; gardés + ajoutés ; gardés ; tous), niveau 1 − 0,05/k pour k domaines distincts. Couverture simulée sur les 16 scénarios : voir `RESULTATS_V2.md` § 0.
  Les trois autres méthodes restent publiées : Korn-Graubard et Wilson (approchés, non validés), Beta (non validé), bootstrap par texte (secondaire).
- **Intervalles approchés** (le Beta de Jeffreys du § 5 échoue la couverture, 42,6 % au pire pour 93 % requis, et son estimation ponctuelle sort de l'intervalle). Trois candidates approchées, évaluées (sans succès) par `simuler_couverture.py` :
  *Korn-Graubard* : Clopper-Pearson à taille effective n_eff = p̂(1-p̂)/V̂ (V̂ : variance de Horvitz-Thompson stratifiée, linéarisation du rapport, correction de population finie ; chaque cellule de pondération est une strate à tirage simple),
  corrigée des degrés de liberté (n_eff × (t_{n-1}/t_{df})², df = n - H, n = couples jugés tirés du domaine, H = strates où le domaine a un couple jugé, df plancher 1 déclaré), plafonnée à n ; p̂ = 0, p̂ = 1 ou V̂ = 0 : n_eff = n, **déclaré** (`n_eff_par_defaut`) ;
  *Wilson* à la même n_eff ; *Beta* (ancien : tirages Beta(J_h + 1/2, F_h + 1/2) par strate combinés avec les poids w_h(J_h + F_h), borne basse 0 si aucun juste observé).
  **Aucune ne satisfait le critère de couverture (>= 93 % partout, estimation ponctuelle dans l'intervalle)** : Korn-Graubard 62,5 % au pire (fr, homogène, S2 à 2 %), Wilson 60,5 %, Beta 42,6 % (`couverture.json`, `RESULTATS_V2.md` § 0).
  Règle de choix : la méthode retenue est celle qui satisfait son critère partout, la plus étroite si plusieurs (seules les quatre candidates concourent) ; si aucune, aucun choix (`methode_retenue: null`). Le Clopper-Pearson simultané (couverture minimale 99,99 %) est retenu.
- **Justes par texte** : l'intervalle est celui de q = J^/volume exact (Korn-Graubard sur le total de Horvitz-Thompson), multiplié par volume / textes.
- **R_f** (§ 6) : Korn-Graubard de J_garde et J_ecarte séparément (q = J^/volume, niveau 95 % chacun), puis R_lo = Jg_lo/(Jg_lo + Je_hi), R_hi = Jg_hi/(Jg_hi + Je_lo) ; **validé** (35 scénarios, couverture minimale 96,9 %), mais large. Le Korn-Graubard direct sur R_f échoue (25,6 %).
- **Lecture des preuves** (§ 9) : voir l'en-tête de `scripts/mesurer_v2.py` (règle, limites : ressource et rang de traduction absents des preuves compactes).
- **Ensemble commun C** (§ 4) : textes non interrompus dans les **états** E0 à E7. Les lectures filtrées de E7 (filtres A-c, A-pref, A-pref_historique, A-lex, A-lex_vacuites, A-cert, A-renf, et R_f) se lisent sur C ∩ textes complets du rejeu filtré E7_pref ; les textes de C perdus par ce rejeu sont listés. Les couples tirés hors du domaine contribuent 0 à l'estimation (domaine d'estimation, sans biais). C vide pour une langue : arrêt « DONNÉE MANQUANTE OU INCOHÉRENTE » (code 1).
- **Couples jugés** (seuil de 20 du § 9 et ailleurs) = justes + fausses (J + F) ; les indécidables sont comptés à part et publiés (`couples_indecidables`).
- **Strate recensée** (n_h = N_h, y compris N_h = 1) : acceptée, variance nulle, intervalle exact ; le refus « moins de deux couples » ne vaut que pour une strate échantillonnée (n_h < N_h).
- **Estimation de Horvitz-Thompson supérieure au volume d'un sous-domaine** : pas une erreur ; l'estimation publiée reste le HT non tronqué (avec une `note` dans `estimation`), l'intervalle garanti est calculé, Korn-Graubard et Wilson de « justes par texte » sont déclarés non définis (`justes_par_texte_defini` faux, `justes_par_texte_note`) ; la composante de R_f correspondante n'a pas d'intervalle (note).
- **Fichier absent** : message « DONNÉE MANQUANTE OU INCOHÉRENTE : fichier absent : ... », code 1, sans trace d'exception.

## Plan de la campagne suivante : `scripts/allouer_echantillon.py` (ne tire rien)

`--campagne DIR` (effectifs N_h du 19/12 : `echantillon/tirage.json`, lecture seule), `--effectifs FICHIER` (remplace les effectifs : `{"effectifs": {"fr": {strate: N_h}, "en": {...}}, "deja_juges": {strate: n}}`), `--resultats FICHIER` (taux observés du 19/12 : `strates_clopper_pearson` de `resultats_v2.json`),
`--sortie allocation.json` (+ `allocation.md`, `--table`), `--objectif-fr`, `--objectif-en` (demi-largeur de l'intervalle garanti, en proportion ; défaut 0,03), `--plancher` (15), `--plancher-transition` (30), `--critere-kg` (0,93), `--repetitions` (4 000, recherche), `--repetitions-finales` (10 000), `--processus`, `--graine`.
Contraintes : (a) P(0 juste | 2 %) <= 5 % dans toute strate de plus de 5 % du volume ; (b) couverture simulée de Korn-Graubard >= 93 % dans tous les scénarios ; (c) espérance de la demi-largeur du garanti <= objectif dans les hypothèses de taux (0,5 ; 2 ; 10 %, homogènes ou réalistes, et observés du 19/12). Code 1 si un critère n'est pas atteint à lambda maximal (rien n'est ajusté).
Sortie `allocation.json` : `langues.<fr|en>.{strates[{strate, N_h, part_du_volume, deja_juges_19_12, n_h, charge, contrainte_determinante, p_zero_juste_taux_2_pour_cent, ...}], echantillon_total, charge_totale, deja_juges_19_12_total, lambda, controles, simulation_finale, historique_de_la_mise_a_l_echelle, etape_1, charge_c_seule_par_hypothese_forme_litterale, sensibilite_a_l_objectif_etape_1}`, `echantillon_total.{fr,en,total}` (somme des n_h : échantillon total, déjà jugés compris), `charge_totale.{fr,en,total}` (somme des charges), `atteint`.
`n_h` est l'échantillon TOTAL de la strate ; `charge` = max(0, n_h − déjà jugés) = couples **à juger** (les couples déjà jugés le 19/12 comptent dans l'échantillon de leur strate, § 5). Les tables et `allocation.md` disent « couples à juger » pour la charge nette. `etape_1`, `charge_c_seule_par_hypothese_forme_litterale`, `sensibilite_a_l_objectif_etape_1` et `historique_de_la_mise_a_l_echelle` publient `echantillon_total` et `charge`.

## Fichiers

`resultats_v2.json`, `RESULTATS_V2.md`, `couverture.json`, `couverture_v1_beta_4000rep.json` (première validation, Beta seul, gardée), `allocation.json`, `allocation.md`, `SHA256SUMS`, `scripts/mesurer_v2.py`, `scripts/simuler_couverture.py`, `scripts/allouer_echantillon.py`,
`tests/test_fumee_mesurer_v2.py`, `tests/test_intervalle_kg.py`, `tests/test_intervalle_garanti.py`, `tests/test_allouer_echantillon.py`, `tests/test_corrections.py`.
