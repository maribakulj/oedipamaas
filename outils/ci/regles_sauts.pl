:- encoding(utf8).
/*  Ce qui lève chaque saut plunit : la source unique de outils/ci/tests_sautes.tsv (outils/ci/liste_tests_sautes.pl) et du
    contrôle « données exigées » de tests/plunit_sauts.pl (docs/TESTS_BASE_INTEGRALE.md).

    regle_saut(Fichier, Condition, Classe, Exigences) : Condition est un motif du but de la condition plunit (module retiré).
    Une règle par couple (fichier, condition), tirée de la définition de la condition dans le fichier de tests. Un saut sans règle
    n'est jamais ignoré : le générateur lève une erreur et le contrôle échoue.

    Classe :
      donnees            une base, une donnée, un outil ou une variable que l'environnement intégral doit fournir : en mode
                         « données exigées », le saut est un échec ;
      hors(Raison)       ce que l'environnement intégral ne lève pas par construction (graine facultative, drapeau d'acceptation,
                         chaîne sur EXTRAITS jouée par tests.yml, capacité du système, index facultatif, référence figée révolue) :
                         le saut est annoncé, sans échec.

    Exigences (toutes requises) :
      var(V)             la variable V est posée, non vide ;
      fichier(V)         V est posée et désigne un fichier ou un dossier existant ;
      base(F)            $OEDIPAMAAS_BASE/F existe ;        base(F1, F2) : l'un des deux ;
      chemin(P)          le chemin fixe P existe ;
      defaut(V, D, Rel)  le fichier Rel existe sous $V, ou sous D quand V n'est pas posée ;
      un_de(Es)          l'une au moins des exigences Es ;
      autre(Texte)       exigence non vérifiable ici (elle est dite, jamais supposée remplie) ;
      non_nomme(Texte)   comme autre/1, pour une donnée que outils/ n'a pas le droit de nommer : l'argument du but n'est pas
                         non plus recopié dans la liste.  */
:- module(regles_sauts, [regle_saut/4, exigences_manquantes/2, levee_en_texte/3]).
:- use_module(library(apply)).
:- use_module(library(lists)).

% --- jeux d'exigences communs ----------------------------------------------------------------------------------------
udpipe([fichier('OEDIPAMAAS_UDPIPE'), fichier('OEDIPAMAAS_MODELES')]).
% la base compilée telle que la demandent la plupart des fichiers (ressources, libellés lus et définitions)
base_std([base('iconclass.qlf'), base('wordnet.qlf'), base('ressources.qlf'),
          base('libelles_lus.qlf', 'libelles_lus.pl'), base('definitions_index.qlf', 'definitions_index.pl')]).
base_pl([base('iconclass.qlf'), base('wordnet.qlf'), base('ressources.qlf'), base('libelles_lus.pl'), base('definitions_index.pl')]).
base_index([base('iconclass.qlf'), base('wordnet.qlf'), base('ressources.qlf'), base('libelles_lus.qlf', 'libelles_lus.pl'),
            base('requetes_index.pl')]).
registre(defaut('OEDIPAMAAS_REGISTRE', '/home/user/donnees/registre_ressources/registre.jsonl', '')).
tsv_lot2([defaut('OEDIPAMAAS_RETENUS_LOT2',
                 '/home/user/donnees/etudes/compilation_A_1412/lot1_adjudication/motifs_masques/jugement/retenus_conditions.tsv', ''),
          autre('verdicts.tsv dans le même dossier')]).
chaine_ci([fichier('OEDIPAMAAS_CI_BASE'), fichier('OEDIPAMAAS_UDPIPE'), fichier('OEDIPAMAAS_MODELES')]).
commande_base([base('requetes_index.pl'), fichier('OEDIPAMAAS_UDPIPE'), fichier('OEDIPAMAAS_MODELES')]).
lecteur_base([var('OEDIPAMAAS_BASE'), fichier('OEDIPAMAAS_UDPIPE'), fichier('OEDIPAMAAS_MODELES')]).
% test_etiquettes : les quatre fichiers que son base_la/1 exige
etiquettes_base([base('iconclass.qlf'), base('wordnet.qlf'), base('ressources.qlf'), base('requetes_index.pl')]).
etiquettes_chaine([etiquettes_base, fichier('OEDIPAMAAS_UDPIPE'), fichier('OEDIPAMAAS_MODELES')]).

base_integrale_rp([base('noms_joints_index.pl'), base('definitions_index.pl'), base('requetes_index.pl'), base('wordnet.qlf')]).
base_dr(defaut('OEDIPAMAAS_BASE_DR', '/home/user/donnees/campagne_b_1912/lot_rp/bases/apres_dr5', 'requetes_index.pl')).
wordnet_prolog(defaut('OEDIPAMAAS_WN_PROLOG', '/home/user/donnees/prolog', 'wn_s.pl')).

% --- raisons « hors contrôle » ---------------------------------------------------------------------------------------
graine(hors('graine variable, tirée seulement si elle est donnée')).
extraits(hors('chaîne sur extraits : jouée par tests.yml (chaine-complete-sur-extraits), pas sur la base intégrale')).

% --- les règles ------------------------------------------------------------------------------------------------------
% Les premières viennent de la liste de la CI ; celles de la fin ne se rencontrent qu'avec une base ou des données (leurs groupes
% ou tests ne sont évalués qu'une fois le groupe qui les porte joué).
regle_saut(F, C, Classe, Es) :-
    r(F, C, Classe0, Es0),
    ( Classe0 = graine -> graine(Classe) ; Classe0 = extraits -> extraits(Classe) ; Classe = Classe0 ),
    maplist(developper, Es0, Ls),
    append(Ls, Es).

developper(J, Es) :- jeu(J, Es0), !, maplist(developper, Es0, Ls), append(Ls, Es).
developper(E, [E]).

jeu(udpipe, Es) :- udpipe(Es).
jeu(base_integrale_rp, Es) :- base_integrale_rp(Es).
jeu(base_dr, [E]) :- base_dr(E).
jeu(wordnet_prolog, [E]) :- wordnet_prolog(E).
jeu(base_std, Es) :- base_std(Es).
jeu(base_pl, Es) :- base_pl(Es).
jeu(base_index, Es) :- base_index(Es).
jeu(registre, [E]) :- registre(E).
jeu(tsv_lot2, Es) :- tsv_lot2(Es).
jeu(chaine_ci, Es) :- chaine_ci(Es).
jeu(commande_base, Es) :- commande_base(Es).
jeu(lecteur_base, Es) :- lecteur_base(Es).
jeu(etiquettes_base, Es) :- etiquettes_base(Es).
jeu(etiquettes_chaine, Es) :- etiquettes_chaine(Es).

r('test_analyse_corrigee_base.pl', configure, donnees, [base('wordnet.qlf'), base('libelles_lus.qlf')]).
r('test_analyse_corrigee_spec.pl', base_disponible, donnees, [base('wordnet.qlf'), base('iconclass.qlf'), base('libelles_lus.qlf', 'libelles_lus.pl')]).
r('test_autochargement_chaine_ci.pl', getenv('OEDIPAMAAS_GRAINE_AUTOCHARGEMENT', _), graine, [var('OEDIPAMAAS_GRAINE_AUTOCHARGEMENT')]).
r('test_autochargement_chaine_ci.pl', chaine_ou_saut, extraits, [var('OEDIPAMAAS_CI_CHAINE'), chaine_ci]).
r('test_autochargement_chaine_ci_rp.pl', chaine_ou_saut, extraits, [var('OEDIPAMAAS_CI_CHAINE'), chaine_ci]).
r('test_autochargement_imports_paresseux.pl', getenv('OEDIPAMAAS_GRAINE_AUTOCHARGEMENT', _), graine, [var('OEDIPAMAAS_GRAINE_AUTOCHARGEMENT')]).
r('test_autochargement_resolution.pl', getenv('OEDIPAMAAS_GRAINE_AUTOCHARGEMENT', _), graine, [var('OEDIPAMAAS_GRAINE_AUTOCHARGEMENT')]).
r('test_bout_en_bout.pl', configure, donnees, [lecteur_base]).
r('test_c24_parenthese_gabarit_spec.pl', base_donnee(_), donnees, [var('OEDIPAMAAS_BASE')]).
r('test_commande_04.pl', base_reelle(_), donnees, [base('requetes_index.pl')]).
r('test_commande_04.pl', k_d_essai_disponible, donnees,
  [un_de([chemin('/home/user/donnees/k/verticale_04_attestees'), chemin('/home/user/donnees/k/verticale_04_complet')])]).
r('test_compilation_fidelite.pl', base_disponible, donnees, [base_std]).
r('test_compilation_fidelite.pl', (base_disponible, index_ancien_disponible), donnees, [base_std, fichier('OEDIPAMAAS_INDEX_AVANT')]).
r('test_compilation_fidelite.pl', index_apres_disponible, donnees, [fichier('OEDIPAMAAS_INDEX_APRES')]).
r('test_conllu.pl', udpipe_configure, donnees, [udpipe]).
r('test_coord_classes_spec.pl', base_disponible, donnees,
  [base('iconclass.qlf'), base('wordnet.qlf'), base('ressources.qlf'), base('libelles_lus.qlf', 'libelles_lus.pl'),
   defaut('OEDIPAMAAS_BASE_AVANT', base, 'definitions_index.pl')]).
r('test_d0_titre.pl', acceptation_voulue, hors('test d\'acceptation d\'un lot, à sortie figée, lancé sur demande'),
  [var('OEDIPAMAAS_D0_ACCEPTATION'), chaine_ci]).
r('test_d0_titre.pl', chaine_ou_saut(_), donnees, [chaine_ci]).
r('test_d0b_dr_impl.pl', groupe_voulu(_), donnees, [chaine_ci]).
r('test_d0b_genres.pl', commande_ou_saut, donnees, [commande_base]).
r('test_d0b_genres.pl', lecteur_ou_saut, donnees, [lecteur_base]).
r('test_d1c_noms_joints_spec.pl', base_la, donnees, [base('iconclass.qlf')]).
r('test_d1c_noms_joints_spec.pl', getenv('OEDIPAMAAS_GRAINE_D1C', _), graine, [var('OEDIPAMAAS_GRAINE_D1C')]).
r('test_d1c_noms_joints_spec.pl', udpipe_la, donnees, [udpipe]).
r('test_d1c_noms_joints_spec_v2.pl', base_la, donnees, [base('iconclass.qlf'), base('wordnet.qlf')]).
r('test_d1c_noms_joints_spec_v2.pl', commande_possible, donnees,
  [base('noms_joints_index.pl'), base('requetes_index.pl'), base('iconclass.qlf'), udpipe]).
r('test_d1c_noms_joints_spec_v2.pl', graine_env(_), graine, [var('OEDIPAMAAS_GRAINE_D1C')]).
r('test_d1c_noms_joints_spec_v2.pl', udpipe_la, donnees, [udpipe]).
r('test_d_r_recit.pl', commande_ou_saut, donnees, [commande_base]).
r('test_d_r_recit.pl', lecteur_ou_saut, donnees, [lecteur_base]).
r('test_debut_de_texte.pl', condition_debut, donnees, [udpipe]).
r('test_defauts_ressource.pl', base_disponible, donnees, [base_std]).
r('test_defauts_ressource.pl', base_et_registre, donnees, [base_std, registre]).
r('test_defauts_ressource.pl', index_complet_disponible, donnees,
  [fichier('OEDIPAMAAS_INDEX_C14'), fichier('OEDIPAMAAS_INDEX_SANS_C14'), registre]).
r('test_defauts_ressource.pl', registre_reel(_), donnees, [registre]).
r('test_defauts_ressource_dev.pl', base_disponible_dev, donnees,
  [base('iconclass.qlf'), base('wordnet.qlf'), base('ressources.qlf'), base('defauts_ressource.pl')]).
r('test_designation_relationnelle_impl.pl', base_presente, donnees, [base('requetes_index.pl'), fichier('OEDIPAMAAS_UDPIPE')]).
r('test_designation_relationnelle_spec.pl', base_presente, donnees, [base_dr]).
r('test_designation_relationnelle_spec.pl', prerequis_commande, donnees, [base_dr, udpipe]).
r('test_designation_relationnelle_spec.pl', sources_presentes, donnees, [base_dr, wordnet_prolog, fichier('OEDIPAMAAS_WOLF')]).
r('test_discours.pl', base_la(_), donnees, [base('wordnet.qlf'), base('ressources.qlf')]).
r('test_discours.pl', chaine_ou_saut, donnees, [base('wordnet.qlf'), base('ressources.qlf'), udpipe]).
r('test_dr_oracle_tete_wordnet.pl', disponibles, donnees,
  [wordnet_prolog, defaut('OEDIPAMAAS_WOLF', '/home/user/donnees/ressources/omw/omw-1.4/fra/wn-data-fra.tab', '')]).
r('test_e2_passe_narratif.pl', groupe_voulu(_), donnees, [chaine_ci]).
r('test_etiquettes.pl', chaine_ou_saut, donnees, [etiquettes_chaine]).
r('test_etiquettes.pl', (chaine_ou_saut, base_ou_saut), donnees, [etiquettes_chaine]).
r('test_etiquettes.pl', base_ou_saut, donnees, [etiquettes_base]).
% la référence figée ne vaut que sur la base de son relevé (base_figee/1 de donnees_portee/sans_etiquettes.pl) : décision du
% 1/1 (docs/TESTS_BASE_INTEGRALE.md)
r('test_etiquettes.pl', reference_applicable,
  hors('référence relevée sous le protocole 1.9 et la base requetes 7212f150… (commit 856d3a11), révolus ; la garantie (sortie sans option identique à main) a été refaite hors test sur 40 notices, 4 307 codes, à la reprise de main avant la PR 195'),
  [etiquettes_chaine, autre('la base du relevé de la référence figée (versions.base égal à base_figee), index non périmé')]).
r('test_fcr_degre.pl', base_donnee, donnees,
  [base('iconclass.qlf'), base('wordnet.qlf'), base('ressources.qlf'), base('libelles_lus.pl'),
   base('defauts_ressource.pl', 'requetes_index.code.empreinte')]).
% la condition admet une seule des deux variables ; le test échoue alors : les deux sont exigées
r('test_fcr_degre.pl', index_donnes, donnees,
  [base('iconclass.qlf'), base('wordnet.qlf'), base('ressources.qlf'), base('libelles_lus.pl'),
   base('defauts_ressource.pl', 'requetes_index.code.empreinte'),
   fichier('OEDIPAMAAS_INDEX_AVANT_DEG'), fichier('OEDIPAMAAS_INDEX_APRES_DEG')]).
r('test_fcr_spec.pl', base_donnee, donnees, [var('OEDIPAMAAS_BASE')]).
r('test_fcr_spec.pl', definitions_donnees, donnees,
  [var('OEDIPAMAAS_BASE'), un_de([var('OEDIPAMAAS_DEFINITIONS_AVANT_FCR'), var('OEDIPAMAAS_DEFINITIONS_APRES_FCR')])]).
r('test_fcr_spec.pl', index_donnes, donnees,
  [var('OEDIPAMAAS_BASE'), un_de([var('OEDIPAMAAS_INDEX_AVANT_FCR'), var('OEDIPAMAAS_INDEX_APRES_FCR')])]).
r('test_garde_document.pl', getenv('OEDIPAMAAS_GRAINE_GARDE', _), graine, [var('OEDIPAMAAS_GRAINE_GARDE')]).
r('test_garde_parallele_chaine_ci.pl', chaine_ou_saut, extraits, [var('OEDIPAMAAS_CI_CHAINE'), chaine_ci]).
r('test_genre_oeuvre.pl', base_disponible, donnees,
  [base('iconclass.qlf'), base('wordnet.qlf'), base('ressources.qlf', 'ressources.pl'), base('libelles_lus.qlf', 'libelles_lus.pl'),
   base('defauts_ressource.pl', 'requetes_index.code.empreinte')]).
r('test_genre_oeuvre.pl', index_disponibles, donnees,
  [fichier('OEDIPAMAAS_GENRE_INDEX_AVANT'), fichier('OEDIPAMAAS_GENRE_INDEX_APRES')]).
r('test_heritage_noms.pl', apres_disponible, hors('index complet de l\'héritage, facultatif (docs/TESTS_BASE_INTEGRALE.md)'),
  [fichier('OEDIPAMAAS_INDEX_APRES')]).
r('test_heritage_noms.pl', base_disponible, donnees,
  [defaut('OEDIPAMAAS_HERITAGE_BASE', base, 'requetes_index.pl')]).
r('test_identite_categories_protocole_independant.pl', donnees_presentes, donnees,
  [defaut('OEDIPAMAAS_BASE_CHEMIN', '/home/user/donnees/chemin_2612/base', 'requetes_index.pl'), udpipe,
   autre('la révision de référence de la 1.9 (OEDIPAMAAS_REF_19) dans l\'historique git')]).
r('test_index_fraicheur.pl', base_reelle(_), donnees,
  [base('iconclass.qlf'), base('wordnet.qlf'), base('ressources.qlf'), base('libelles_lus.pl'), base('definitions_index.pl')]).
r('test_index_fraicheur.pl', (base_reelle(_), udpipe_configure), donnees, [base_pl, udpipe]).
r('test_inv_nec_base.pl', base_disponible, donnees, [base_std]).
r('test_inv_nec_chaine_ci.pl', chaine_voulue, extraits, [var('OEDIPAMAAS_CI_CHAINE')]).
r('test_k_iconclass.pl', graines_livrees_a_controler, donnees, [chemin('/home/user/donnees/k/iconclass_04/graines/graines.pl')]).
r('test_k_verticale.pl', unite_a_executer, donnees,
  [autre('K verticaux à jour (verticale_04_attestees et verticale_04_complet sous $OEDIPAMAAS_K_VERTICALE_DIR, défaut /home/user/donnees/k)')]).
r('test_lecture_independante.pl', condition_lecture, donnees, [udpipe]).
r('test_lot1_noms_chaine_ci.pl', chaine_voulue, extraits, [var('OEDIPAMAAS_CI_CHAINE')]).
r('test_lot1_recuperation_impl.pl', base_disponible, donnees, [base_std]).
r('test_lot1_recuperation_impl.pl', comparaison_disponible, donnees,
  [base_std, fichier('OEDIPAMAAS_INDEX_AVANT_LOT1'), base('requetes_index.pl')]).
r('test_lot1_recuperation_spec.pl', avant_disponible, donnees, [base_pl, fichier('OEDIPAMAAS_INDEX_AVANT_LOT1')]).
r('test_lot1_recuperation_spec.pl', base_disponible, donnees, [base_pl]).
r('test_lot1_recuperation_spec.pl', (base_disponible, deux_index_disponibles), donnees,
  [base_pl, fichier('OEDIPAMAAS_INDEX_AVANT_LOT1'), fichier('OEDIPAMAAS_INDEX_APRES_LOT1')]).
r('test_lot2_detecteurs_impl.pl', base_disponible, donnees, [base_index]).
r('test_lot2_detecteurs_impl.pl', comparaison_disponible, donnees, [fichier('OEDIPAMAAS_INDEX_AVANT_LOT2'), base('requetes_index.pl')]).
r('test_lot2_detecteurs_spec.pl', avant_disponible, donnees, [base_pl, fichier('OEDIPAMAAS_INDEX_AVANT_LOT2'), tsv_lot2]).
r('test_lot2_detecteurs_spec.pl', base_disponible, donnees, [base_pl]).
r('test_lot2_detecteurs_spec.pl', base_et_tsv, donnees, [base_pl, tsv_lot2]).
r('test_lot2_detecteurs_spec.pl', deux_index_disponibles, donnees,
  [base_pl, fichier('OEDIPAMAAS_INDEX_AVANT_LOT2'), fichier('OEDIPAMAAS_INDEX_APRES_LOT2'), tsv_lot2]).
r('test_lot3_detecteurs_impl.pl', base_disponible, donnees, [base_index]).
r('test_lot3_detecteurs_impl.pl', comparaison_disponible, donnees, [fichier('OEDIPAMAAS_INDEX_AVANT_LOT3'), base('requetes_index.pl')]).
r('test_lot3_detecteurs_spec.pl', base_donnee(_), donnees, [var('OEDIPAMAAS_BASE')]).
r('test_lot_parallele.pl', avec_base, donnees, [commande_base]).
r('test_meme_sens_independant.pl', meme_sens_base, donnees,
  [commande_base, fichier('OEDIPAMAAS_K_COMPLET_ESSAI'), fichier('OEDIPAMAAS_K_ATTESTEES_ESSAI')]).
r('test_meme_sens_independant.pl', meme_sens_reference, donnees,
  [commande_base, fichier('OEDIPAMAAS_K_COMPLET_ESSAI'), fichier('OEDIPAMAAS_K_ATTESTEES_ESSAI'),
   autre('le commit de référence de la 1.10 dans l\'historique git (clone complet)')]).
r('test_mesure_etapes.pl', configure, donnees,
  [base('iconclass.qlf'), base('wordnet.qlf'), base('ressources.qlf'), base('requetes_index.pl'), fichier('OEDIPAMAAS_K'), udpipe]).
r('test_necessaire_separee.pl', base_disponible, donnees, [base_std]).
r('test_necessaire_separee.pl', sondage_disponible, donnees, [base_std, fichier('OEDIPAMAAS_INDEX_AVANT_F5A'), base('requetes_index.pl')]).
r('test_noms_joints_impl.pl', base_la, donnees, [base('wordnet.qlf')]).
r('test_optim_conformite.pl', base_disponible, donnees, [base('requetes_index.pl')]).
r('test_option_coordination.pl', base_disponible, donnees,
  [base('iconclass.qlf'), base('wordnet.qlf'), base('ressources.qlf'), base('libelles_lus.pl')]).
r('test_option_coordination_chaine_ci.pl', chaine_voulue, extraits, [var('OEDIPAMAAS_CI_CHAINE')]).
r('test_ordre_designation_fcr.pl', base_ou_saut, donnees,
  [base('requetes_index.pl'), base('requetes_index.code.empreinte'), autre('index compilé avec la désignation relationnelle')]).
r('test_paires.pl', udpipe_configure, donnees, [udpipe]).
r('test_politique_temoin_independant.pl', base_chemin(_), donnees,
  [defaut('OEDIPAMAAS_BASE_CHEMIN', '/home/user/donnees/chemin_2612/base', 'requetes_index.pl')]).
r('test_portee_codes.pl', memes_donnees, donnees,
  [base('requetes_index.pl'), fichier('OEDIPAMAAS_K_PRODUCTION'), udpipe,
   autre('k.pl et requetes_index.pl aux sommes de référence du fichier de tests')]).
r('test_portee_codes.pl', prerequis, donnees, [base('requetes_index.pl'), fichier('OEDIPAMAAS_K_PRODUCTION'), udpipe]).
r('test_portee_codes.pl', prerequis_historique, donnees, [base('requetes_index.pl'), udpipe]).
r('test_portee_oeuvre_base.pl', base_la(_), donnees, [base('wordnet.qlf'), base('ressources.qlf')]).
r('test_preference_regressions.pl', capacite_s9, hors('capacité du système : rendre un fichier irremplaçable'), [autre('droits du système de fichiers')]).
r('test_protocole.pl', configure, donnees, [lecteur_base]).
r('test_protocole.pl', configure_base, donnees, [var('OEDIPAMAAS_BASE')]).
r('test_rangs_modes.pl', commande_possible, donnees,
  [defaut('OEDIPAMAAS_BASE_MODES', base, 'requetes_index.pl'), udpipe]).
r('test_rangs_spec.pl', donnees_reelles_presentes, donnees,
  [defaut('OEDIPAMAAS_DONNEES_RANGS', '/home/user/donnees/modes_2612/essai', 'k1/manifeste.pl'),
   defaut('OEDIPAMAAS_DONNEES_RANGS', '/home/user/donnees/modes_2612/essai', 'k2/manifeste.pl'),
   defaut('OEDIPAMAAS_DONNEES_RANGS', '/home/user/donnees/modes_2612/essai', 'commande1/s.jsonl'),
   defaut('OEDIPAMAAS_DONNEES_RANGS', '/home/user/donnees/modes_2612/essai', 'commande2/s.jsonl')]).
r('test_renforcement_base.pl', base_disponible, donnees, [base_std]).
r('test_renforcement_base.pl', outil_disponible, donnees, [base_std]).
r('test_renforcement_limites_spec.pl', outil_disponible, donnees, [base_std]).
r('test_rp_impl.pl', base_donnee, donnees, [var('OEDIPAMAAS_BASE')]).
r('test_rp_nombre_spec.pl', prerequis_acces, donnees, [base_integrale_rp, udpipe]).
r('test_rp_nombre_spec.pl', prerequis_commande, donnees, [base_integrale_rp, udpipe]).
r('test_rp_v3_spec.pl', base_donnee, donnees, [var('OEDIPAMAAS_BASE')]).
r('test_rp_v3_spec.pl', deux_bases, donnees,
  [var('OEDIPAMAAS_BASE'), defaut('OEDIPAMAAS_BASE_AVANT', '/home/user/donnees/campagne_b_1912/lot_rp/bases/avant', '')]).
r('test_signature_politique_impl.pl', index_present, donnees, [base('requetes_index.pl')]).
r('test_requete_fermee.pl', udpipe_present, donnees, [udpipe]).
r('test_requete_fermee_spec.pl', rfs_udpipe, donnees, [udpipe]).
r('test_requete_fermee_substitution.pl', rfss_udpipe, donnees, [udpipe]).
% le prototype narratif n'est nommé nulle part sous outils/ (test_separation_couches, groupe couche_n) : ni chemin ni argument ici
r('test_separation_couches.pl', exists_directory(_), donnees,
  [non_nomme('le prototype narratif, hors dépôt (docs/TESTS_BASE_INTEGRALE.md)')]).
r('test_sujets_acceptation.pl', figure_executable, donnees, [lecteur_base]).
r('test_sujets_impl.pl', exists_directory(_), donnees, [chemin('/home/user/donnees/iconclass-data')]).
r('test_sujets_impl.pl', exists_file(_), donnees,
  [chemin('/home/user/donnees/ressources/wikidata_iconclass_2012/MANIFESTE_v2_2026-12-20.json')]).
r('test_typage_adaptateur.pl', udpipe_disponible, donnees, [udpipe]).
r('test_usages.pl', configure, donnees, [lecteur_base]).
r('test_usages.pl', configure_base, donnees, [var('OEDIPAMAAS_BASE')]).
r('test_usages_spec.pl', configure_u, donnees, [lecteur_base]).
r('test_verificateur_p2.pl', donnees_reelles(_, _), donnees, [fichier('OEDIPAMAAS_APPELS_VERIF'), fichier('OEDIPAMAAS_K_COMPILE')]).
r('test_verificateur_p2_conformite.pl', reelles_reglees, donnees,
  [var('OEDIPAMAAS_P2_BASE'), var('OEDIPAMAAS_P2_K'), var('OEDIPAMAAS_P2_ENTREE')]).

r('test_autochargement_chaine_ci_rp.pl', getenv('OEDIPAMAAS_GRAINE_AUTOCHARGEMENT', _), graine, [var('OEDIPAMAAS_GRAINE_AUTOCHARGEMENT')]).
r('test_d0_titre.pl', getenv('OEDIPAMAAS_GRAINE_D0', _), graine, [var('OEDIPAMAAS_GRAINE_D0')]).
r('test_f27_decouplage.pl', main_disponible, donnees, [autre('le commit de référence de main dans l\'historique git (clone complet)')]).
r('test_garde_parallele_chaine_ci.pl', getenv('OEDIPAMAAS_GRAINE_GARDE', _), graine, [var('OEDIPAMAAS_GRAINE_GARDE')]).
r('test_k_echelle.pl', \+ getenv('OEDIPAMAAS_K_SAUTER_ECHELLE', _), donnees, [autre('retirer OEDIPAMAAS_K_SAUTER_ECHELLE')]).
r('test_k_iconclass.pl', \+ getenv('OEDIPAMAAS_K_SAUTER_ECHELLE', _), donnees, [autre('retirer OEDIPAMAAS_K_SAUTER_ECHELLE')]).
r('test_lot1_noms_chaine_ci.pl', brutus_present, extraits, [autre('la notation témoin dans la base de la CI')]).
r('test_lot1_recuperation_impl.pl', bornes_disponibles, donnees,
  [fichier('OEDIPAMAAS_INDEX_AVANT_LOT1'), defaut('OEDIPAMAAS_LOT1_BORNES', '.', 'LOT1_candidats_L11.tsv')]).
r('test_lot1_recuperation_impl.pl', synthese_disponible, hors('groupe synthétique réservé aux exécutions sans base'), [autre('OEDIPAMAAS_BASE absente')]).
r('test_lot3_detecteurs_impl.pl', liste_lot3(_), donnees, [fichier('OEDIPAMAAS_LISTE_LOT3')]).
r('test_mesure_etapes.pl', avec_code_d_origine, donnees, [fichier('OEDIPAMAAS_CODE_ORIGINE')]).
r('test_necessaire_separee.pl', en_ligne_swipl, hors('capacité du système : lancer un processus swipl'), [autre('swipl sur le PATH')]).
r('test_preference_classe.pl', cl_graine_par_defaut, hors('test de la graine par défaut, une autre graine est donnée'), [autre('graine par défaut')]).
r('test_preference_g1_spec.pl', g1_graine_par_defaut, hors('test de la graine par défaut, une autre graine est donnée'), [autre('graine par défaut')]).

% --- exigences non remplies dans l'environnement présent --------------------------------------------------------------
%! exigences_manquantes(+Exigences, -Manquantes:list(string)) : les exigences non remplies, en texte. Les exigences non
%  vérifiables (autre/1) n'y sont pas : le contrôle les cite quand rien de vérifiable ne manque.
exigences_manquantes(Es, Manquantes) :-
    convlist(manquante, Es, Ms),
    list_to_set(Ms, Manquantes).

manquante(autre(_), _) :- !, fail.
manquante(non_nomme(_), _) :- !, fail.
manquante(E, Texte) :-
    \+ remplie(E),
    texte_manquante(E, Texte).

remplie(var(V)) :- posee(V, _).
remplie(fichier(V)) :- posee(V, P), existe(P).
remplie(chemin(P)) :- existe(P).
remplie(base(F)) :- posee('OEDIPAMAAS_BASE', B), sous(B, F, P), existe(P).
remplie(base(F1, F2)) :- remplie(base(F1)) -> true ; remplie(base(F2)).
remplie(defaut(V, D, Rel)) :- dossier_effectif(V, D, Dossier), sous(Dossier, Rel, P), existe(P).
remplie(un_de(Es)) :- member(E, Es), remplie(E), !.

posee(V, Valeur) :- getenv(V, Valeur), Valeur \== ''.
existe(P) :- ( exists_file(P) -> true ; exists_directory(P) ).
sous(D, '', D) :- !.
sous(D, F, P) :- atomic_list_concat([D, F], '/', P).
% le défaut « base » : $OEDIPAMAAS_BASE
dossier_effectif(V, D, Dossier) :-
    (   posee(V, Dossier) -> true
    ;   D == base -> posee('OEDIPAMAAS_BASE', Dossier)
    ;   Dossier = D ).

texte_manquante(var(V), T) :- format(string(T), "~w non posée", [V]).
texte_manquante(fichier(V), T) :-
    ( posee(V, P) -> format(string(T), "~w désigne un chemin absent (~w)", [V, P]) ; format(string(T), "~w non posée", [V]) ).
texte_manquante(chemin(P), T) :- format(string(T), "~w absent", [P]).
texte_manquante(base(F), T) :- texte_base(F, T).
texte_manquante(base(F1, F2), T) :- format(atom(F), "~w ou ~w", [F1, F2]), texte_base(F, T).
texte_manquante(defaut(V, D, Rel), T) :-
    ( dossier_effectif(V, D, Dossier) -> true ; Dossier = D ),
    ( Rel == '' -> P = Dossier ; sous(Dossier, Rel, P) ),
    format(string(T), "~w (~w) absent", [V, P]).
texte_manquante(un_de(Es), T) :-
    maplist(texte_manquante, Es, Ts),
    atomics_to_string(Ts, " et ", T0),
    format(string(T), "aucune de ces données : ~s", [T0]).

texte_base(F, T) :-
    ( posee('OEDIPAMAAS_BASE', B) -> format(string(T), "~w dans OEDIPAMAAS_BASE (~w)", [F, B]) ; T = "OEDIPAMAAS_BASE non posée" ).

% --- texte de la colonne « levé par » du TSV (indépendant de l'environnement) -----------------------------------------
%! levee_en_texte(+Classe, +Exigences, -Texte)
levee_en_texte(Classe, Es, Texte) :-
    partition(est_base, Es, Bases, Autres0),
    list_to_set(Autres0, Autres),
    maplist(texte_levee, Autres, Ts0),
    (   Bases == [] -> Ts = Ts0
    ;   maplist(fichiers_base, Bases, Fs0), list_to_set(Fs0, Fs), atomics_to_string(Fs, ", ", LF),
        format(string(TB), "OEDIPAMAAS_BASE (~s)", [LF]), Ts = [TB|Ts0]
    ),
    atomics_to_string(Ts, " + ", T1),
    (   Classe = hors(Raison) -> format(string(Texte), "hors contrôle (~w) : ~s", [Raison, T1]) ; Texte = T1 ).

est_base(base(_)).
est_base(base(_, _)).
fichiers_base(base(F), F).
fichiers_base(base(F1, F2), F) :- format(atom(F), "~w|~w", [F1, F2]).

texte_levee(var(V), V).
texte_levee(fichier(V), V).
texte_levee(chemin(P), P).
texte_levee(defaut(V, base, Rel), T) :- !, format(string(T), "~w (défaut OEDIPAMAAS_BASE) avec ~w", [V, Rel]).
texte_levee(defaut(V, D, ''), T) :- !, format(string(T), "~w (défaut ~w)", [V, D]).
texte_levee(defaut(V, D, Rel), T) :- format(string(T), "~w (défaut ~w) avec ~w", [V, D, Rel]).
texte_levee(un_de(Es), T) :- maplist(texte_levee, Es, Ts), atomics_to_string(Ts, " ou ", T).
texte_levee(autre(T), T).
texte_levee(non_nomme(T), T).
