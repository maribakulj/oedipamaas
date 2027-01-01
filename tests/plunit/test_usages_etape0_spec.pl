:- encoding(utf8).
/*  Étape 0 de la V1 (24/12) : la règle de sortie. Tests écrits d'après la spécification seule, indépendamment de l'implémentation :
      - SPEC d'orchestration de l'étape 0, §§ A1 à A4 (dite « SPEC » ci-dessous) ;
      - docs/USAGES_SORTIE.md, §§ 1, 3 et 4 amendés (dits « US ») ;
      - docs/INTEGRATION_NOYAU.md, § 3, « un code n'est exploitable que s'il est établi, complet et de compilation compilee » (dite « IN »).
    Les valeurs attendues viennent de ces textes ; la fonction de référence usage_ref/6 est écrite d'après US § 3.

    Interfaces : sortie_noyau:usage_d_un_code/7 (+Statut, +Exploitable, +Complet, +ClasseDuCode, +SansAppuiLexical,
    +StatutDeCompilation, -Usage), sortie_noyau:usage_sans_appui_lexical/1, sortie_noyau:codes_vers_json/5,
    protocole:valider_sortie/2, protocole:version_protocole/1, protocole:lire_entree/3.

    Groupes :
      etape0_table       US § 3 : table de vérité complète, totalité (statut et statut de compilation inconnus) ;
      etape0_regle_2     SPEC A2 : la règle 2 exige `compilee` ; la règle 1 (certifie) est inchangée ;
      etape0_raisons     US § 3 : les raisons des règles 2 et 3 ; le compteur du manifeste (US § 4) ;
      etape0_traduction  SPEC A2, A3 : le statut de compilation lu dans l'index arrive bien à la règle ; rien d'autre ne change ;
      etape0_validateur  US § 4, SPEC A4 : la règle 1.6, les versions antérieures inchangées ; IN pour certifie ;
      etape0_generatif   les deux règles sur des cas tirés au hasard.
    Graine : OEDIPAMAAS_GRAINE_ETAPE0 (défaut 20261224) ; nombre de cas : OEDIPAMAAS_CAS_ETAPE0 (défaut 2000).  */
:- use_module(familles_d_essai, []).
:- use_module('../../oedipamaas/socle/protocole').
:- use_module('../../oedipamaas/socle/codage', []).
:- use_module('../../oedipamaas/socle/sortie_noyau').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(yall)).

% ------------------------------------------------------------------------------------------------------------------
% La référence, écrite d'après US § 3 (les règles dans l'ordre, la première qui vaut)

statuts_regle_2([etabli, conditionnel]).
statuts_regle_3([etabli, conditionnel, etablissable, candidat]).
statuts_nommes_en_regle_4([rejete_par_le_verificateur, incomplet, suffisante_ecartee, contradictoire, non_certifie,
                           suffisante_mal_formee]).
statuts_des_listes(Ss) :- statuts_regle_3(A), statuts_nommes_en_regle_4(B), append(A, B, Ss).
compilations([compilee, partielle, non_prise_en_charge]).
classes([mot_egal_type, direct, inclusion, null]).
booleens([true, false]).

% usage_ref(+Statut, +Exploitable, +Complet, +ClasseDuCode, +StatutDeCompilation, -Classe | domain_error)
% « L'application est totale » : un statut hors des listes ou un statut de compilation inconnu lève une erreur.
usage_ref(St, _, _, _, _, domain_error) :- statuts_des_listes(Ss), \+ memberchk(St, Ss), !.
usage_ref(_, _, _, _, Cs, domain_error) :- compilations(L), \+ memberchk(Cs, L), !.
usage_ref(_, true, _, _, _, certifie) :- !.
usage_ref(St, _, true, mot_egal_type, compilee, appui_lexical_direct) :- statuts_regle_2(S), memberchk(St, S), !.
% « le code a au moins une preuve acceptée » : US § 2, la classe du code est null si et seulement s'il n'en a aucune
usage_ref(St, _, _, Cl, _, exploratoire) :- statuts_regle_3(S), memberchk(St, S), Cl \== null, !.
usage_ref(_, _, _, _, _, hors_usage).

% les tuples de la table complète
tuple(St, Ex, Co, Cl, Sa, Cs) :-
    statuts_des_listes(Ss), member(St, Ss), booleens(B), member(Ex, B), member(Co, B), classes(Ks), member(Cl, Ks),
    member(Sa, B), compilations(Ls), member(Cs, Ls).

% observe(+..., -Classe | domain_error | echec | autre(E)) : ce que fait le code testé
observe(St, Ex, Co, Cl, Sa, Cs, Obs) :-
    (   catch(usage_d_un_code(St, Ex, Co, Cl, Sa, Cs, U), E, true)
    ->  (   nonvar(E)
        ->  ( E = error(domain_error(_, _), _) -> Obs = domain_error ; Obs = autre(E) )
        ;   atom_string(Obs, U.classe) )
    ;   Obs = echec ).

usage(St, Ex, Co, Cl, Sa, Cs, U) :- usage_d_un_code(St, Ex, Co, Cl, Sa, Cs, U), !.

mention_sans_appui("aucune preuve acceptée n'a d'appui lexical").
contient(Texte, Sous) :- once(sub_string(Texte, _, _, _, Sous)).

% ------------------------------------------------------------------------------------------------------------------
:- begin_tests(etape0_table).

% US § 3 : 10 statuts × exploitable × complet × 4 classes × sans-appui × 3 statuts de compilation = 960 cas
test(table_de_verite_complete) :-
    findall(t(St, Ex, Co, Cl, Sa, Cs)-att(Att)-obs(Obs),
            ( tuple(St, Ex, Co, Cl, Sa, Cs), usage_ref(St, Ex, Co, Cl, Cs, Att), observe(St, Ex, Co, Cl, Sa, Cs, Obs), Att \== Obs ),
            Ecarts),
    assertion(Ecarts == []),
    aggregate_all(count, tuple(_, _, _, _, _, _), N), assertion(N =:= 960).

test(la_forme_de_l_usage) :-                                   % US § 4 : quatre champs, nature « presentation »
    forall(tuple(St, Ex, Co, Cl, Sa, Cs),
           ( usage(St, Ex, Co, Cl, Sa, Cs, U),
             dict_pairs(U, _, Ps), pairs_keys(Ps, Ks0), msort(Ks0, Ks),
             assertion(Ks == [appui_lexical, classe, nature, raison]),
             assertion(U.nature == "presentation"),
             assertion(( string(U.raison), U.raison \== "" )),
             ( Cl == null -> assertion(U.appui_lexical == null) ; atom_string(Cl, ClS), assertion(U.appui_lexical == ClS) ) )).

% US § 3, totalité ; SPEC A3 : statut de compilation inconnu → domain_error, quel que soit le reste (certifie compris)
test(statut_de_compilation_inconnu,
     [forall(member(Cs, [inconnue, inconnu, compile, 'Compilee', non_compilee, partiel, '', null, "compilee"]))]) :-
    findall(t(St, Ex, Co, Cl, Sa)-Obs,
            ( statuts_des_listes(Ss), member(St, Ss), booleens(B), member(Ex, B), member(Co, B), classes(Ks), member(Cl, Ks),
              member(Sa, B), observe(St, Ex, Co, Cl, Sa, Cs, Obs), Obs \== domain_error ),
            Ecarts),
    assertion(Ecarts == []).

test(statut_de_compilation_non_instancie_n_est_pas_repli) :-  % limite : une variable n'est ni supposée « compilee », ni liée
    catch(( usage_d_un_code(conditionnel, false, true, mot_egal_type, false, Cs, U) -> R = usage(U) ; R = echec ), E, R = erreur(E)),
    assertion(R \= usage(_)), assertion(var(Cs)).

% statut absent des listes du § 3, code non exploitable
test(statut_absent_des_listes,
     [forall(member(St, [statut_inconnu, etabli_partiel, conditionnel_par_derivation, sans_suffisante, '', "etabli"]))]) :-
    findall(t(Co, Cl, Sa, Cs)-Obs,
            ( booleens(B), member(Co, B), classes(Ks), member(Cl, Ks), member(Sa, B), compilations(Ls), member(Cs, Ls),
              observe(St, false, Co, Cl, Sa, Cs, Obs), Obs \== domain_error ),
            Ecarts),
    assertion(Ecarts == []).

% limite : la règle 1 ne dispense pas de la totalité (« les listes des statuts du protocole sont fermées »)
test(statut_inconnu_et_exploitable, [forall(member(Cs, [compilee, partielle, non_prise_en_charge]))]) :-
    observe(statut_inconnu, true, true, mot_egal_type, false, Cs, Obs), assertion(Obs == domain_error).

:- end_tests(etape0_table).

% ------------------------------------------------------------------------------------------------------------------
:- begin_tests(etape0_regle_2).

test(compilee_donne_appui_lexical_direct, [forall(( member(St, [etabli, conditionnel]), member(Sa, [true, false]) ))]) :-
    observe(St, false, true, mot_egal_type, Sa, compilee, Obs), assertion(Obs == appui_lexical_direct).

test(non_compilee_donne_au_mieux_exploratoire,
     [forall(( member(St, [etabli, conditionnel]), member(Cs, [partielle, non_prise_en_charge]), member(Sa, [true, false]) ))]) :-
    observe(St, false, true, mot_egal_type, Sa, Cs, Obs), assertion(Obs == exploratoire).

test(non_compilee_sans_preuve_acceptee_est_hors_usage,       % limite : « exploratoire si règle 3, sinon hors_usage »
     [forall(( member(St, [etabli, conditionnel, etablissable, candidat]), member(Cs, [partielle, non_prise_en_charge]) ))]) :-
    observe(St, false, true, null, true, Cs, Obs), assertion(Obs == hors_usage).

test(certifie_est_inchange,                                   % US § 3, règle 1 : avant toute autre condition
     [forall(( statuts_des_listes(Ss), member(St, Ss), compilations(Ls), member(Cs, Ls) ))]) :-
    forall(( classes(Ks), member(Cl, Ks), booleens(B), member(Co, B), member(Sa, B) ),
           ( observe(St, true, Co, Cl, Sa, Cs, Obs), assertion(Obs == certifie) )).

test(jamais_certifie_sans_exploitabilite) :-
    forall(tuple(St, false, Co, Cl, Sa, Cs), ( observe(St, false, Co, Cl, Sa, Cs, Obs), assertion(Obs \== certifie) )).

:- end_tests(etape0_regle_2).

% ------------------------------------------------------------------------------------------------------------------
:- begin_tests(etape0_raisons).

test(la_raison_de_la_regle_2_dit_definition_compilee,
     [forall(( member(St, [etabli, conditionnel]), member(Sa, [true, false]) ))]) :-
    usage(St, false, true, mot_egal_type, Sa, compilee, U),
    assertion(contient(U.raison, "définition compilée")),
    assertion(\+ contient(U.raison, "partielle")), assertion(\+ contient(U.raison, "non_prise_en_charge")),
    mention_sans_appui(M), ( Sa == true -> assertion(contient(U.raison, M)) ; assertion(\+ contient(U.raison, "aucune preuve")) ).

test(code_retrograde_par_une_compilation_partielle,
     [forall(( member(St, [etabli, conditionnel]), member(Sa, [true, false]) ))]) :-
    usage(St, false, true, mot_egal_type, Sa, partielle, U),
    assertion(U.classe == "exploratoire"),
    assertion(contient(U.raison, "définition partielle")),
    assertion(\+ contient(U.raison, "non_prise_en_charge")),
    mention_sans_appui(M), ( Sa == true -> assertion(contient(U.raison, M)) ; assertion(\+ contient(U.raison, "aucune preuve")) ).

test(code_retrograde_par_une_compilation_non_prise_en_charge,
     [forall(( member(St, [etabli, conditionnel]), member(Sa, [true, false]) ))]) :-
    usage(St, false, true, mot_egal_type, Sa, non_prise_en_charge, U),
    assertion(U.classe == "exploratoire"),
    assertion(contient(U.raison, "compilation non_prise_en_charge")),
    assertion(\+ contient(U.raison, "compilation partielle")),
    mention_sans_appui(M), ( Sa == true -> assertion(contient(U.raison, M)) ; assertion(\+ contient(U.raison, "aucune preuve")) ).

test(une_requete_compilee_ne_dit_jamais_definition_partielle) :-       % négatif, toute la table
    forall(tuple(St, Ex, Co, Cl, Sa, compilee),
           ( usage(St, Ex, Co, Cl, Sa, compilee, U),
             assertion(\+ contient(U.raison, "définition partielle")),
             assertion(\+ contient(U.raison, "non_prise_en_charge")) )).

% US § 4 : le compteur du manifeste reste défini sur appui_lexical_direct
test(le_code_retrograde_n_est_pas_compte, [forall(member(Cs, [partielle, non_prise_en_charge]))]) :-
    usage(conditionnel, false, true, mot_egal_type, true, compilee, U1),
    assertion(usage_sans_appui_lexical(U1)),
    usage(conditionnel, false, true, mot_egal_type, true, Cs, U2),
    assertion(\+ usage_sans_appui_lexical(U2)),
    usage(conditionnel, false, true, mot_egal_type, false, compilee, U3),
    assertion(\+ usage_sans_appui_lexical(U3)).

:- end_tests(etape0_raisons).

% ------------------------------------------------------------------------------------------------------------------
% La traduction : codes synthétiques du noyau, index de requêtes d'essai, K d'essai vide

:- dynamic requetes_index:requete_compilee/8.
:- dynamic k_etape0:sens/4, k_etape0:exhaustif/1, k_etape0:inclus/2, k_etape0:fondement/2.
k_etape0:version(etape0_essai).

kc(kctx(k_etape0, "etape0-essai", "normal")).

% traduit(+Statut, +Hypotheses, +Compilation, -J) : un code à une preuve acceptée de classe mot_egal_type
traduit(St, Hs, CompSt, J) :-
    N = 'u_etape0',
    P = preuve(p0, [noyau(n), connaissances(c), graphe(g), langues(fr, fr)], r, [v(x)-e_1],
               [j(c, type(r, a), appui(e, e, p, chemin(a, [s1])))], Hs),
    variant_sha1(P, H),
    ( CompSt == compilee -> Raisons = [] ; Raisons = [detecteur_d_essai] ),
    Q = requete(N, type(v(x), a)),
    famille_d_essai(Q, Fam, Entree),
    setup_call_cleanup(
        ( assertz(requetes_index:requete_compilee(N, fr, classe, Q, aucune, CompSt, Raisons, Fam)),
          asserta(codage:familles_justifiees([Entree]), Ref) ),
        ( kc(KC),
          sortie_noyau:codes_vers_json(fr, reglage(300000, 30000, [], [H-"accepte"]),
                                       [code(N, St, [P], annexe(complet, etablie))], KC, sortie([J], _, _, _)) ),
        ( erase(Ref), retractall(requetes_index:requete_compilee(N, _, _, _, _, _, _, _)) )).
% la famille de la requête d'essai, telle que l'index la porte, et son approbation (protocole 1.9 : la signature exacte, dans sa langue)
famille_d_essai(Q, Fam, Entree) :-
    familles_d_essai:famille_de_l_index(classe, Q, Fam), familles_d_essai:entree_de_politique(classe, Q, fr, Entree).

hyp_essai([hyp(lecture_sens, x(1))]).

:- begin_tests(etape0_traduction).

test(conditionnel_compile, []) :-
    hyp_essai(Hs), traduit(conditionnel, Hs, compilee, J),
    assertion(J.usage.classe == "appui_lexical_direct"), assertion(J.compilation.statut == "compilee").

test(conditionnel_non_compile, [forall(member(Cs, [partielle, non_prise_en_charge]))]) :-
    hyp_essai(Hs), traduit(conditionnel, Hs, Cs, J), atom_string(Cs, CsS),
    assertion(J.compilation.statut == CsS), assertion(J.usage.classe == "exploratoire"),
    ( Cs == partielle -> M = "définition partielle" ; M = "compilation non_prise_en_charge" ),
    assertion(contient(J.usage.raison, M)).

% IN : un code établi sans hypothèse n'est exploitable (donc certifie) que si sa requête est compilée
test(etabli_compile_est_certifie) :-
    traduit(etabli, [], compilee, J),
    assertion(J.exploitabilite.exploitable == true), assertion(J.usage.classe == "certifie").

test(etabli_non_compile_n_est_ni_exploitable_ni_certifie, [forall(member(Cs, [partielle, non_prise_en_charge]))]) :-
    traduit(etabli, [], Cs, J),
    assertion(J.exploitabilite.exploitable == false), assertion(J.usage.classe == "exploratoire").

% SPEC A3 : aucun statut, preuve, hypothèse ni exploitabilité ne change ; le code n'est pas retiré
test(la_retrogradation_ne_change_que_la_presentation, [forall(member(Cs, [partielle, non_prise_en_charge]))]) :-
    hyp_essai(Hs), traduit(conditionnel, Hs, compilee, A), traduit(conditionnel, Hs, Cs, B),
    % =@= : les étiquettes anonymes des dicts sont des variables distinctes d'une sortie à l'autre
    assertion(A.notation == B.notation), assertion(A.satisfaction =@= B.satisfaction),
    assertion(A.hypotheses =@= B.hypotheses), assertion(A.exploitabilite.exploitable == B.exploitabilite.exploitable),
    assertion(A.complet == B.complet), assertion(A.usage.appui_lexical == B.usage.appui_lexical).

% SPEC A4 : ce que la commande traduit est accepté par le validateur de la version qu'elle écrit, 1.8 depuis les deux modes (un « etabli »
% est toujours compilé : IN, précision 2)
test(les_codes_traduits_forment_un_document_1_8_valide,
     [forall(member(t(St, H, Cs), [t(conditionnel, avec, compilee), t(conditionnel, avec, partielle),
                                   t(conditionnel, avec, non_prise_en_charge), t(etabli, sans, compilee)]))]) :-
    ( H == avec -> hyp_essai(Hs) ; Hs = [] ),
    traduit(St, Hs, Cs, J), document("1.8", [J], D), valider_sortie(D, Es), assertion(Es == []).

:- end_tests(etape0_traduction).

% ------------------------------------------------------------------------------------------------------------------
% Les documents, écrits à la main d'après IN § 3 (formes 1.1 à 1.6) et US § 4

fx_t1t2([ _{code: "modalite", disponible: false, detail: "non fournie"},
          _{code: "alternative", disponible: false, detail: "non fournie"},
          _{code: "portee", disponible: false, detail: "non fournie"},
          _{code: "ambigu", disponible: false, detail: "non fournie"} ]).

fx_preuve(Hs, Certifiee, AL,
          _{ referents: _{x: "e_1"}, belnap: "V", derivation: _{positive: true, negative: false},
             certification: _{positive: Certifiee, negative: false}, verificateur: "accepte", hypotheses: Hs,
             terme: "chose_decrite(e_1)", appui_lexical: AL }).

% code_fx(+Notation, +Usage (classe), +Compilation (chaîne), -Code) : un code de la 1.3 à la 1.6, cohérent avec sa classe d'usage
code_fx(N, Cl, CS, C) :-
    fx_t1t2(T),
    ( CS == "compilee" -> Rs = [], RP = [] ; Rs = ["detecteur"], RP = [_{code: "compilation_partielle", disponible: true, detail: _{raisons: ["detecteur"]}}] ),
    (   Cl == "certifie"
    ->  St = "etabli", Hs = [], Ex = true, FJ = true, Certif = true, AL = "mot_egal_type", RNE = []
    ;   Cl == "appui_lexical_direct"
    ->  St = "conditionnel", Hs = [_{nature: "lecture_sens", contenu: "sens_suppose(o,w,t)"}], Ex = false, FJ = false, Certif = false,
        AL = "mot_egal_type",
        append([_{code: "hypothese_requise", disponible: true, detail: _{hypotheses: ["lecture_sens"]}} | RP], T, RNE)
    ;   Cl == "exploratoire"
    ->  St = "etablissable", Hs = [], Ex = false, FJ = false, Certif = true, AL = "mot_egal_type",
        append(RP, T, RNE)
    ;   Cl == "hors_usage"
    ->  St = "candidat", Hs = [], Ex = false, FJ = false, Certif = true, AL = null,
        append(RP, T, RNE)
    ),
    fx_preuve(Hs, Certif, "mot_egal_type", P0),
    (   Cl == "hors_usage"                                    % aucune preuve acceptée : pas de certification positive
    ->  P = P0.put(_{verificateur: "non_verifie", certification: _{positive: false, negative: false}})
    ;   P = P0 ),
    C = _{ notation: N,
           satisfaction: _{statut: St, preuves: [P], necessaire: true, necessaire_etat: "calculee"},
           compilation: _{statut: CS, raisons: Rs},
           qualification: _{k: "k-04", famille_justifiee: FJ, connaissances_non_attestees: [], connaissances_contestees: [], postulats: []},
           exploitabilite: _{exploitable: Ex, raison: "raison d'essai"},
           hypotheses: Hs, complet: true, complet_diagnostic: true,
           raisons_non_etablissement: RNE,
           usage: _{classe: Cl, appui_lexical: AL, raison: "règle du § 3", nature: "presentation"} }.

% le code sans les champs de la 1.3
code_1_2(C0, C) :-
    del_dict(complet_diagnostic, C0, _, C1), get_dict(satisfaction, C1, S0), del_dict(necessaire_etat, S0, _, S),
    put_dict(satisfaction, C1, S, C).

% document(+Version, +Codes, -Document) : la forme de chaque version de 1.2 à 1.6
document(V, Codes0, D) :-
    V0 = _{ moteur: "1.1.0", noyau: "0.4", regles: "sha256:ab", base: "iconclass x", k: "k-04", analyseur: "udpipe 1.4",
            reglages: _{refonte: false, genre_par_defaut: "inconnu", surete: [], budget: 300000, delai_ms: 30000, garde_ms: 65000,
                        delai_doux: "noyau"},
            k_mode: _{mode: "attestees_seules", options: [], usage: "normal"}, langues: _{texte: "fr", requete: "fr"} },
    D0 = _{ protocole: V, document: "d1", raisonneur: "noyau-0.4", qualification: "noyau 0.4, non qualifié pour la production ; aucune famille justifiée",
            versions: V0, complet: true, codes: Codes0, ecartes: [], diagnostic: null,
            couts_ms: _{lecture: 1, compilation: 1, indexation: 1, raisonnement: 1, verification: 1},
            interruption: null, erreur: null, complet_diagnostic: true, interruption_diagnostique: null },
    forme(V, D0, D).

forme("1.2", D0, D) :- !,
    del_dict(complet_diagnostic, D0, _, D1), del_dict(interruption_diagnostique, D1, _, D2),
    maplist(code_1_2, D2.codes, Cs),
    D = D2.put(codes, Cs).
forme("1.3", D, D) :- !.
forme("1.4", D, D) :- !.
forme("1.7", D0, D) :- !,                                     % 1.7 : la 1.6 plus versions.k_rangs (les codes traduits portent déjà les rangs)
    forme("1.6", D0, D1), D = D1.put(versions/k_rangs, "absents").
forme("1.8", D0, D) :- !,                                     % 1.8 : la 1.7 plus versions.second_rang (pas de manifeste : « sans_objet »)
    forme("1.7", D0, D1), D = D1.put(versions/second_rang, "sans_objet").
forme(V, D0, D) :-                                            % 1.5 et 1.6 : la même forme
    memberchk(V, ["1.5", "1.6"]),
    Vs = D0.versions.put(marqueurs_recit, _{version: 1, empreinte: E}),
    string_chars(Zeros, ['0','0','0','0','0','0','0','0']), atomics_to_string(["sha256:", Zeros, Zeros, Zeros, Zeros, Zeros, Zeros, Zeros, Zeros], E),
    D = D0.put(versions, Vs).put(lecture, _{genre: "description", ancrage: "par_construction", strict: false, marqueurs_sans_portee: 0}).

un_document(V, Cl, CS, D) :- code_fx("25F23(LION)", Cl, CS, C), document(V, [C], D).

% le refus porte sur le code (le document témoin, identique à la compilation près, est accepté)
erreur_sur_le_code(Es) :- member(erreur(Ch, _), Es), format(atom(A), "~w", [Ch]), sub_atom(A, 0, _, _, 'codes/1/'), !.

:- begin_tests(etape0_validateur).

test(temoin_1_6_coherent_accepte,                             % positif
     [forall(member(Cl, ["certifie", "appui_lexical_direct", "exploratoire", "hors_usage"]))]) :-
    un_document("1.6", Cl, "compilee", D), valider_sortie(D, Es), assertion(Es == []).

test(document_1_6_des_quatre_usages_accepte) :-
    code_fx("1A", "certifie", "compilee", A), code_fx("2B", "appui_lexical_direct", "compilee", B),
    code_fx("3C", "exploratoire", "partielle", C), code_fx("4D", "hors_usage", "non_prise_en_charge", E),
    document("1.6", [A, B, C, E], D), valider_sortie(D, Es), assertion(Es == []).

test(document_1_6_sans_code_accepte) :-                       % limite
    document("1.6", [], D), valider_sortie(D, Es), assertion(Es == []).

test(appui_direct_non_compile_refuse_en_1_6, [forall(member(CS, ["partielle", "non_prise_en_charge"]))]) :-
    un_document("1.6", "appui_lexical_direct", CS, D), valider_sortie(D, Es),
    assertion(Es \== []), assertion(erreur_sur_le_code(Es)).

test(le_meme_document_accepte_avant_la_1_6,                   % US § 4 : versions antérieures inchangées
     [forall(( member(V, ["1.2", "1.3", "1.4", "1.5"]), member(CS, ["compilee", "partielle", "non_prise_en_charge"]) ))]) :-
    un_document(V, "appui_lexical_direct", CS, D), valider_sortie(D, Es), assertion(Es == []).

test(la_regle_vaut_pour_chaque_code_du_document) :-           % le code fautif est le deuxième
    code_fx("1A", "appui_lexical_direct", "compilee", A), code_fx("2B", "appui_lexical_direct", "partielle", B),
    document("1.6", [A, B], D), valider_sortie(D, Es),
    assertion(( member(erreur(Ch, _), Es), format(atom(At), "~w", [Ch]), sub_atom(At, 0, _, _, 'codes/2/') )),
    assertion(\+ erreur_sur_le_code(Es)).

test(non_compile_accepte_en_1_6_hors_appui_direct,
     [forall(( member(Cl, ["exploratoire", "hors_usage"]), member(CS, ["partielle", "non_prise_en_charge"]) ))]) :-
    un_document("1.6", Cl, CS, D), valider_sortie(D, Es), assertion(Es == []).

% IN : un code exploitable a la compilation « compilee » : un « certifie » non compilé est refusé
test(certifie_non_compile_refuse,
     [forall(( member(V, ["1.5", "1.6"]), member(CS, ["partielle", "non_prise_en_charge"]) ))]) :-
    un_document(V, "certifie", CS, D), valider_sortie(D, Es),
    assertion(Es \== []), assertion(erreur_sur_le_code(Es)).

test(statut_de_compilation_inconnu_refuse_en_1_6, [forall(member(CS, ["inconnue", "Compilee", "", null]))]) :-
    un_document("1.6", "appui_lexical_direct", "compilee", D0),
    [C0] = D0.codes, C = C0.put(compilation/statut, CS), D = D0.put(codes, [C]),
    valider_sortie(D, Es), assertion(Es \== []), assertion(erreur_sur_le_code(Es)).

test(la_commande_ecrit_la_1_10) :-                            % SPEC A4 ; la 1.10 (identité et catégories)
    version_protocole(V), assertion(V == "1.11").

test(entree_acceptee_de_1_0_a_1_6, [forall(member(V, ["1.0", "1.5", "1.6"]))]) :-
    lire_entree(_{protocole: V, id: "a", texte: "Un lion."}, R, inconnu), assertion(R = ok(_)).
test(entree_de_version_inconnue_refusee) :-
    lire_entree(_{protocole: "2.0", id: "a", texte: "Un lion."}, R, inconnu), assertion(R = erreur(protocole_inconnu, _, _)).

:- end_tests(etape0_validateur).

% ------------------------------------------------------------------------------------------------------------------
graine(G) :- ( getenv('OEDIPAMAAS_GRAINE_ETAPE0', A), atom_number(A, G) -> true ; G = 20261224 ).
nombre_de_cas(N) :- ( getenv('OEDIPAMAAS_CAS_ETAPE0', A), atom_number(A, N) -> true ; N = 2000 ).

un_de(L, X) :- random_member(X, L).

:- begin_tests(etape0_generatif).

% la règle : valeurs connues et inconnues mêlées, comparées à la référence
test(la_regle_suit_la_reference) :-
    graine(G), set_random(seed(G)), nombre_de_cas(N),
    statuts_des_listes(Ss), compilations(Ls),
    append(Ss, [statut_inconnu, conditionnel_par_derivation], Sts), append(Ls, [inconnue, compile], Css),
    forall(between(1, N, I),
           ( un_de(Sts, St), un_de([true, false], Ex0), un_de([true, false], Co), classes(Ks), un_de(Ks, Cl),
             un_de([true, false], Sa), un_de(Css, Cs),
             % la règle 1 avec un statut hors des listes est couverte par etape0_table ; ici, Exploitable faux pour eux
             ( memberchk(St, Ss) -> Ex = Ex0 ; Ex = false ),
             usage_ref(St, Ex, Co, Cl, Cs, Att), observe(St, Ex, Co, Cl, Sa, Cs, Obs),
             (   Att == Obs -> true
             ;   format(user_error, "graine ~w, cas ~w : ~q : attendu ~w, observé ~q~n", [G, I, t(St, Ex, Co, Cl, Sa, Cs), Att, Obs]),
                 fail ) )).

% le validateur : un code à la fois, toutes versions de 1.2 à 1.6. Refusé si et seulement si : certifie non compilé (toutes
% versions, IN) ou appui_lexical_direct non compilé en 1.6 (US § 4)
test(le_validateur_suit_la_regle_de_sa_version) :-
    graine(G), set_random(seed(G)), nombre_de_cas(N0), N is max(100, N0 // 5),
    forall(between(1, N, I),
           ( un_de(["1.2", "1.3", "1.4", "1.5", "1.6"], V),
             un_de(["certifie", "appui_lexical_direct", "exploratoire", "hors_usage"], Cl),
             un_de(["compilee", "partielle", "non_prise_en_charge"], CS),
             un_document(V, Cl, CS, D), valider_sortie(D, Es),
             (   CS \== "compilee", ( Cl == "certifie" -> true ; Cl == "appui_lexical_direct", V == "1.6" )
             ->  Att = refuse ; Att = accepte ),
             ( Es == [] -> Obs = accepte ; Obs = refuse ),
             (   Att == Obs -> true
             ;   format(user_error, "graine ~w, cas ~w : ~w ~w ~w : attendu ~w, erreurs ~q~n", [G, I, V, Cl, CS, Att, Es]), fail ) )).

:- end_tests(etape0_generatif).
