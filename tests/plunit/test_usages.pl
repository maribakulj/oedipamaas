/*  Les usages de la sortie et le protocole 1.2 (docs/USAGES_SORTIE.md ; oedipamaas/socle/sortie_noyau.pl, protocole.pl,
    oedipamaas.pl). Les attendus viennent de la spécification, jamais de la sortie du moteur :
      1. la classe lexicale d'un appui, d'une preuve, d'un code (§ 2) : mot_egal_type, direct, inclusion ; le lien chemin/couverture,
         la chaîne unique d'une couverture (domain_error sinon), les liens non lexicaux ignorés, la pire classe d'une preuve, la
         meilleure d'un code (preuves acceptées seulement), la preuve sans appui lexical (mot_egal_type), LT \== LQ (jamais mot_egal_type) ;
      2. les quatre règles de l'usage (§ 3), leur ordre, la totalité (un statut hors des listes : domain_error) ;
      3. le validateur 1.2 (§ 4) : schéma fermé, règles de cohérence, 1.0 et 1.1 toujours valides, usages_filtres ;
      4. l'option d'entrée `usages` (champ_invalide, options.usages) et le filtre de la commande (usages_filtres, ordre conservé) ;
      5. l'invariant (§ 1) : la sortie 1.2 privée des champs ajoutés est celle du 1.1 ; aucun usage ne rend un code exploitable ;
      6. de bout en bout (base, UDPipe : sautés sinon) : la commande écrit la 1.2, chaque ligne est conforme, le filtre dit ce qu'il omet.  */
:- use_module('../../oedipamaas/socle/protocole').
:- use_module('../../oedipamaas/socle/oedipamaas').
:- use_module('../../oedipamaas/socle/sortie_noyau').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(json)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- encoding(utf8).

% --- les preuves du noyau, écrites à la main (preuve(Id, Versions, Rang, Sigma, Jugements, Hypotheses)) -------------------------------

preuve_a(Js, LT, LQ, preuve(p, [noyau(n), connaissances(c), graphe(g), langues(LT, LQ)], r, [v(x)-e_1], Js, [])).
% un jugement lexical : atome A, mot W, lien (chemin ou couverture)
jl(A, Lien, j(c, A, appui(e_1, e_1, p_1, Lien))).

% --- 1. la classe lexicale ------------------------------------------------------------------------------------------------------

:- begin_tests(classe_lexicale).

classe(Js, LT, LQ, C) :- preuve_a(Js, LT, LQ, P), classe_d_une_preuve(P, C).

test(un_noeud_mot_egal_au_type_meme_langue) :-
    jl(type(x, lion), chemin(lion, [s1]), J), classe([J], fr, fr, C), assertion(C == mot_egal_type).
test(un_noeud_mot_different_du_type_est_direct) :-
    jl(type(x, felin), chemin(lion, [s1]), J), classe([J], fr, fr, C), assertion(C == direct).
test(homographie_entre_langues_n_est_jamais_une_identite) :-      % décision du 06/12 : LT \== LQ exclut mot_egal_type
    jl(type(x, lion), chemin(lion, [s1]), J), classe([J], en, fr, C), assertion(C == direct).
test(deux_noeuds_ou_plus_sont_une_inclusion) :-
    jl(type(x, lion), chemin(lion, [s1, s2]), J), classe([J], fr, fr, C), assertion(C == inclusion),
    jl(type(x, lion), chemin(lion, [s1, s2, s3]), J3), classe([J3], fr, fr, C3), assertion(C3 == inclusion).
test(un_mot_egal_au_type_avec_inclusion_reste_une_inclusion) :-
    jl(type(x, lion), chemin(lion, [s1, s2]), J), classe([J], fr, fr, C), assertion(C == inclusion).
test(la_couverture_prend_la_chaine_dont_la_tete_est_le_sens_temoin) :-
    jl(type(x, lion), couverture(lion, s2, [[s1, s9], [s2], [s3, s9]]), J), classe([J], fr, fr, C),
    assertion(C == mot_egal_type),                                % la chaîne de s2 n'a qu'un nœud
    jl(type(x, lion), couverture(lion, s1, [[s1, s9], [s2]]), J1), classe([J1], fr, fr, C1),
    assertion(C1 == inclusion).
test(couverture_sans_chaine_de_tete_s0_est_une_erreur, [throws(error(domain_error(couverture_sans_chaine_unique, _), _))]) :-
    jl(type(x, lion), couverture(lion, s5, [[s1], [s2]]), J), classe([J], fr, fr, _).
test(couverture_a_deux_chaines_de_meme_tete_est_une_erreur, [throws(error(domain_error(couverture_sans_chaine_unique, _), _))]) :-
    jl(type(x, lion), couverture(lion, s1, [[s1], [s1, s2]]), J), classe([J], fr, fr, _).
test(le_type_est_celui_de_chaque_forme_d_atome) :-
    forall(( member(A, [type(x, lion), genre(lion), propriete(x, lion), evenement(v, lion), relation(x, lion, y)]) ),
           ( jl(A, chemin(lion, [s1]), J), classe([J], fr, fr, C), assertion(C == mot_egal_type) )),
    forall(( member(A, [type(x, a), genre(a), propriete(x, a), evenement(v, a), relation(x, a, y)]) ),
           ( jl(A, chemin(lion, [s1]), J), classe([J], fr, fr, C), assertion(C == direct) )).
test(un_atome_lexical_inconnu_est_une_erreur, [throws(error(domain_error(atome_d_un_appui_lexical, _), _))]) :-
    jl(nom(x, y), chemin(lion, [s1]), J), classe([J], fr, fr, _).
test(les_liens_non_lexicaux_n_entrent_pas_dans_la_classe) :-
    forall(member(L, [cle(k), alias(a, b), egal, negation(a, b, c, d, e, f), contrainte(x)]),
           ( jl(type(x, lion), L, J), classe([J], fr, fr, C), assertion(C == mot_egal_type) )),
    % un lien non lexical à côté d'un appui lexical direct : la classe est celle de l'appui lexical
    jl(type(x, felin), chemin(lion, [s1]), Jd), jl(type(y, lion), egal, Jn), classe([Jd, Jn], fr, fr, C2), assertion(C2 == direct).
test(un_jugement_de_contrainte_n_est_pas_un_appui) :-
    classe([j(c, contrainte_x, contrainte(hypothese))], fr, fr, C), assertion(C == mot_egal_type).
test(la_preuve_est_la_pire_de_ses_appuis) :-
    jl(type(x, lion), chemin(lion, [s1]), Ja), jl(type(y, felin), chemin(chat, [s1]), Jb), jl(type(z, lion), chemin(lion, [s1, s2]), Jc),
    classe([Ja], fr, fr, C1), assertion(C1 == mot_egal_type),
    classe([Ja, Jb], fr, fr, C2), assertion(C2 == direct),
    classe([Ja, Jb, Jc], fr, fr, C3), assertion(C3 == inclusion),
    classe([Jc, Ja], fr, fr, C4), assertion(C4 == inclusion).
test(une_preuve_sans_appui_lexical_est_mot_egal_type) :-          % comme dans l'étude : la règle b2 vaut sur une liste vide
    classe([], fr, fr, C), assertion(C == mot_egal_type).
test(les_versions_de_la_preuve_sans_langues_sont_une_erreur, [throws(error(domain_error(versions_de_la_preuve, _), _))]) :-
    classe_d_une_preuve(preuve(p, [noyau(n)], r, [], [], []), _).
test(la_chaine_vide_est_une_erreur, [throws(error(domain_error(chaine_d_un_appui_lexical, _), _))]) :-
    jl(type(x, lion), chemin(lion, []), J), classe([J], fr, fr, _).

test(la_classe_du_code_est_la_meilleure_des_preuves_acceptees) :-
    classe_d_un_code([inclusion, direct], C1), assertion(C1 == direct),
    classe_d_un_code([inclusion, mot_egal_type, direct], C2), assertion(C2 == mot_egal_type),
    classe_d_un_code([inclusion], C3), assertion(C3 == inclusion).
test(un_code_sans_preuve_acceptee_n_a_pas_de_classe) :-
    classe_d_un_code([], C), assertion(C == null).

:- end_tests(classe_lexicale).

% --- 2. l'usage d'un code -------------------------------------------------------------------------------------------------------------

:- begin_tests(usage_d_un_code).

usage(St, Ex, Co, Cl, U) :- usage_d_un_code(St, Ex, Co, Cl, false, compilee, U).       % étape 0 de la V1 (24/12) : requête compilée

test(regle_1_certifie_si_exploitable) :-
    usage(etabli, true, true, mot_egal_type, U), assertion(U.classe == "certifie"),
    usage(etabli, true, true, inclusion, U2), assertion(U2.classe == "certifie").       % avant la règle 2 : l'ordre
test(regle_2_appui_lexical_direct) :-
    forall(member(St, [etabli, conditionnel]),
           ( usage(St, false, true, mot_egal_type, U), assertion(U.classe == "appui_lexical_direct"),
             assertion(U.appui_lexical == "mot_egal_type") )).
test(regle_2_dit_quand_aucune_preuve_acceptee_n_a_d_appui_lexical) :-         % amendement du 14/12
    forall(member(St, [etabli, conditionnel]),
           ( usage_d_un_code(St, false, true, mot_egal_type, true, compilee, U), assertion(U.classe == "appui_lexical_direct"),
             assertion(sub_string(U.raison, 0, _, _, "règle 2 : ")),
             assertion(sub_string(U.raison, _, _, _, "aucune preuve acceptée n'a d'appui lexical")),
             assertion(usage_sans_appui_lexical(U)),
             usage_d_un_code(St, false, true, mot_egal_type, false, compilee, U2), assertion(\+ sub_string(U2.raison, _, _, _, "aucune preuve")),
             assertion(\+ usage_sans_appui_lexical(U2)) )).
test(la_mention_sans_appui_lexical_ne_touche_que_la_raison_de_la_regle_2) :-
    forall(( member(St, [etabli, conditionnel, etablissable, candidat, incomplet]), member(Ex, [true, false]), member(Co, [true, false]),
             member(Cl, [null, mot_egal_type, direct, inclusion]) ),
           ( usage_d_un_code(St, Ex, Co, Cl, false, compilee, U0), usage_d_un_code(St, Ex, Co, Cl, true, compilee, U1),
             U0.classe == U1.classe, U0.appui_lexical == U1.appui_lexical,
             (   U1.classe == "appui_lexical_direct" -> assertion(U0.raison \== U1.raison)
             ;   assertion(U0.raison == U1.raison), assertion(\+ usage_sans_appui_lexical(U1)) ) )).
test(le_drapeau_sans_appui_lexical_est_un_booleen, [throws(error(type_error(boolean, oui), _))]) :-
    usage_d_un_code(etabli, false, true, mot_egal_type, oui, _).
test(regle_2_demande_un_code_complet) :-
    usage(conditionnel, false, false, mot_egal_type, U), assertion(U.classe == "exploratoire").
test(regle_2_demande_la_classe_mot_egal_type) :-
    forall(member(Cl, [direct, inclusion]),
           ( usage(conditionnel, false, true, Cl, U), assertion(U.classe == "exploratoire"),
             atom_string(Cl, ClS), assertion(U.appui_lexical == ClS) )).
test(regle_2_demande_le_statut_etabli_ou_conditionnel) :-
    forall(member(St, [etablissable, candidat]),
           ( usage(St, false, true, mot_egal_type, U), assertion(U.classe == "exploratoire") )).
test(regle_3_exploratoire_pour_les_quatre_statuts_avec_preuve_acceptee) :-
    forall(( member(St, [etabli, conditionnel, etablissable, candidat]), member(Cl, [direct, inclusion]) ),
           ( usage(St, false, true, Cl, U), assertion(U.classe == "exploratoire") )).
test(regle_4_sans_preuve_acceptee) :-
    forall(member(St, [etabli, conditionnel, etablissable, candidat]),
           ( usage(St, false, true, null, U), assertion(U.classe == "hors_usage"), assertion(U.appui_lexical == null) )).
test(regle_4_les_statuts_hors_usage) :-
    forall(( member(St, [rejete_par_le_verificateur, incomplet, suffisante_ecartee, contradictoire, non_certifie, suffisante_mal_formee]),
             member(Cl, [null, mot_egal_type, direct, inclusion]), member(Co, [true, false]) ),
           ( usage(St, false, Co, Cl, U), assertion(U.classe == "hors_usage") )).
test(la_nature_est_toujours_presentation_et_la_raison_est_dite) :-
    forall(( member(St, [etabli, conditionnel, etablissable, candidat, incomplet, contradictoire]), member(Ex, [true, false]),
             member(Cl, [null, mot_egal_type, direct, inclusion]) ),
           ( usage(St, Ex, true, Cl, U), assertion(U.nature == "presentation"),
             assertion(( string(U.raison), U.raison \== "" )),
             % les classes sont celles de la liste fermée ; « plausible » n'existe pas
             assertion(memberchk(U.classe, ["certifie", "appui_lexical_direct", "exploratoire", "hors_usage"])) )).
test(un_statut_hors_des_listes_est_une_erreur) :-
    forall(member(St, [sans_suffisante, conditionnel_par_derivation, inconnu_du_protocole]),
           catch(( usage(St, false, true, mot_egal_type, _), assertion(fail) ), error(domain_error(statut_des_usages, S), _), assertion(S == St))).
test(une_classe_inconnue_est_une_erreur, [throws(error(domain_error(classe_d_appui_lexical, _), _))]) :-
    usage(etabli, false, true, bizarre, _).
test(l_usage_ne_depend_que_des_entrees_il_ne_rend_jamais_exploitable) :-
    % Exploitable est une entrée : le prédicat ne la produit pas ; certifie n'est rendu que si elle est vraie
    forall(( member(St, [etabli, conditionnel, etablissable, candidat, incomplet, rejete_par_le_verificateur]),
             member(Cl, [null, mot_egal_type, direct, inclusion]), member(Co, [true, false]) ),
           ( usage(St, false, Co, Cl, U), assertion(U.classe \== "certifie") )).

:- end_tests(usage_d_un_code).

% --- 3. le validateur 1.2 -----------------------------------------------------------------------------------------------------------

% un document 1.2 écrit à la main : un code établi exploitable (certifie), un conditionnel complet à appui mot_egal_type
% (appui_lexical_direct), un conditionnel complet à appui direct (exploratoire)
preuve_12(Pos, Hs, Lex, _{referents: _{x: "e_1"}, belnap: "V", derivation: _{positive: true, negative: false},
                          certification: _{positive: Pos, negative: false}, verificateur: "accepte", hypotheses: Hs,
                          terme: "chose_decrite(e_1)", appui_lexical: Lex}).
hyp(_{nature: "lecture_sens", contenu: "sens_suppose(o,w,t)"}).
q12(_{k: "k-04", famille_justifiee: true, connaissances_non_attestees: [], connaissances_contestees: [], postulats: []}).
raisons_t1t2_12([ _{code: "modalite", disponible: false, detail: "non fournie par le noyau"},
               _{code: "alternative", disponible: false, detail: "non fournie par le noyau"},
               _{code: "portee", disponible: false, detail: "non fournie par le noyau"},
               _{code: "ambigu", disponible: false, detail: "non fournie par le noyau"} ]).
usage_12(Cl, Lex, _{classe: Cl, appui_lexical: Lex, raison: "règle", nature: "presentation"}).

code_etabli_12(_{notation: "25F23(LION)", satisfaction: _{statut: "etabli", necessaire: true, preuves: [P]},
                 compilation: _{statut: "compilee", raisons: []}, qualification: Q, exploitabilite: _{exploitable: true, raison: "établi"},
                 hypotheses: [], complet: true, raisons_non_etablissement: [], usage: U}) :-
    preuve_12(true, [], "mot_egal_type", P), q12(Q), usage_12("certifie", "mot_egal_type", U).
code_conditionnel_12(N, Lex, Cl, _{notation: N, satisfaction: _{statut: "conditionnel", necessaire: null, preuves: [P]},
                                   compilation: _{statut: "compilee", raisons: []}, qualification: Q,
                                   exploitabilite: _{exploitable: false, raison: "conditionnel"}, hypotheses: [H], complet: true,
                                   raisons_non_etablissement: [R|T], usage: U}) :-
    hyp(H), preuve_12(false, [H], Lex, P), q12(Q0), Q = Q0.put(famille_justifiee, false), usage_12(Cl, Lex, U),
    R = _{code: "hypothese_requise", disponible: true, detail: _{hypotheses: ["lecture_sens : sens_suppose(o,w,t)"]}},
    raisons_t1t2_12(T).

doc_12(_{protocole: "1.2", document: "d1", raisonneur: "noyau-0.4",
         qualification: "noyau 0.4, non qualifié pour la production ; une famille justifiée",
         versions: _{moteur: "1.2.0", noyau: "0.4", regles: "sha256:ab", base: "iconclass x ; wordnet 3.0", k: "k-04", analyseur: "udpipe 1.4",
                     reglages: _{refonte: false, genre_par_defaut: "inconnu", surete: [], budget: 300000, delai_ms: 30000, garde_ms: 65000,
                                 delai_doux: "noyau"},
                     k_mode: _{mode: "attestees_seules", options: [], usage: "normal"}, langues: _{texte: "fr", requete: "fr"}},
         complet: true, interruption: null, codes: [C1, C2, C3], ecartes: [], diagnostic: null,
         couts_ms: _{lecture: 12, compilation: 3, indexation: 4, raisonnement: 50, verification: 7}, erreur: null}) :-
    code_etabli_12(C1), code_conditionnel_12("41A711", "mot_egal_type", "appui_lexical_direct", C2),
    code_conditionnel_12("41A712", "direct", "exploratoire", C3).

valide(D, Es) :- protocole:valider_sortie(D, Es).
nomme(Es, A) :- member(erreur(C, _), Es), C == A, !.
maj([K], V, D0, D) :- !, ( is_dict(D0) -> put_dict(K, D0, V, D) ; set_nth(K, D0, V, D) ).
maj([K|Ks], V, D0, D) :- get_in(K, D0, X0), maj(Ks, V, X0, X), ( is_dict(D0) -> put_dict(K, D0, X, D) ; set_nth(K, D0, X, D) ).
sup([K], D0, D) :- !, del_dict(K, D0, _, D).
sup([K|Ks], D0, D) :- get_in(K, D0, X0), sup(Ks, X0, X), ( is_dict(D0) -> put_dict(K, D0, X, D) ; set_nth(K, D0, X, D) ).
get_in(K, D, X) :- ( is_dict(D) -> get_dict(K, D, X) ; nth0(K, D, X) ).
set_nth(I, L0, X, L) :- length(P, I), append(P, [_|S], L0), append(P, [X|S], L).

% le document 1.2 privé des champs que la 1.2 ajoute : un document 1.1
en_1_1(D0, D) :-
    maj([protocole], "1.1", D0, D1),
    foldl([I, Da, Db]>>( sup([codes, I, usage], Da, Dc), sup([codes, I, satisfaction, preuves, 0, appui_lexical], Dc, Db) ),
          [0, 1, 2], D1, D).

:- begin_tests(protocole_1_2).

test(le_document_conforme_est_accepte) :- doc_12(D), valide(D, Es), assertion(Es == []).
% la commande écrit la 1.9 (politique et témoins) ; la 1.2 reste une version connue du validateur (le document 1.2 ci-dessous reste conforme)
test(la_version_ecrite_est_la_1_11_et_la_1_2_reste_connue) :- version_protocole(V), assertion(V == "1.11"),
    versions_protocole(Vs), assertion(Vs == ["1.0", "1.1", "1.2", "1.3", "1.4", "1.5", "1.6", "1.7", "1.8", "1.9", "1.10", "1.11"]).
test(une_version_inconnue_est_refusee) :-
    doc_12(D0), maj([protocole], "2.0", D0, D), valide(D, Es), assertion(nomme(Es, protocole)).

% le schéma est fermé : usage et appui_lexical sont obligatoires en 1.2 et interdits en 1.0 et 1.1
test(usage_est_obligatoire_en_1_2) :-
    doc_12(D0), sup([codes, 1, usage], D0, D), valide(D, Es), assertion(nomme(Es, 'codes/2/usage')).
test(appui_lexical_de_preuve_est_obligatoire_en_1_2) :-
    doc_12(D0), sup([codes, 1, satisfaction, preuves, 0, appui_lexical], D0, D), valide(D, Es),
    assertion(nomme(Es, 'codes/2/satisfaction/preuves/1/appui_lexical')).
test(usage_est_hors_de_la_forme_en_1_1_et_1_0) :-
    forall(member(V, ["1.1", "1.0"]),
           ( doc_12(D0), maj([protocole], V, D0, D), valide(D, Es), assertion(nomme(Es, 'codes/1/usage')) )).
test(un_champ_de_plus_dans_usage_est_refuse) :-
    doc_12(D0), maj([codes, 1, usage, extra], 1, D0, D), valide(D, Es), assertion(nomme(Es, 'codes/2/usage/extra')).
test(la_nature_de_l_usage_est_presentation) :-
    doc_12(D0), maj([codes, 1, usage, nature], "verite", D0, D), valide(D, Es), assertion(nomme(Es, 'codes/2/usage/nature')).
test(la_classe_d_usage_hors_vocabulaire_est_refusee) :-
    forall(member(Cl, ["plausible", "autre", ""]),
           ( doc_12(D0), maj([codes, 1, usage, classe], Cl, D0, D), valide(D, Es), assertion(nomme(Es, 'codes/2/usage/classe')) )).
test(l_appui_lexical_hors_vocabulaire_est_refuse) :-
    doc_12(D0), maj([codes, 1, usage, appui_lexical], "autre", D0, D), valide(D, Es), assertion(nomme(Es, 'codes/2/usage/appui_lexical')),
    maj([codes, 1, satisfaction, preuves, 0, appui_lexical], "autre", D0, D1), valide(D1, Es1),
    assertion(nomme(Es1, 'codes/2/satisfaction/preuves/1/appui_lexical')).
test(la_raison_est_un_texte_non_vide) :-
    doc_12(D0), maj([codes, 1, usage, raison], "", D0, D), valide(D, Es), assertion(nomme(Es, 'codes/2/usage/raison')).

% les règles de cohérence (§ 4)
test(certifie_exige_exploitable) :-
    doc_12(D0), usage_12("certifie", "mot_egal_type", U), maj([codes, 1, usage], U, D0, D), valide(D, Es),
    assertion(nomme(Es, 'codes/2/usage/classe')).
test(exploitable_exige_certifie) :-
    doc_12(D0), usage_12("exploratoire", "mot_egal_type", U), maj([codes, 0, usage], U, D0, D), valide(D, Es),
    assertion(nomme(Es, 'codes/1/usage/classe')).
test(appui_lexical_direct_exige_etabli_ou_conditionnel) :-
    doc_12(D0), maj([codes, 1, satisfaction, statut], "candidat", D0, D), valide(D, Es),
    assertion(nomme(Es, 'codes/2/usage/classe')).
test(appui_lexical_direct_exige_un_code_complet) :-
    doc_12(D0), maj([codes, 1, complet], false, D0, D), valide(D, Es), assertion(nomme(Es, 'codes/2/usage/classe')).
test(appui_lexical_direct_exige_la_classe_mot_egal_type) :-
    doc_12(D0), usage_12("appui_lexical_direct", "direct", U), maj([codes, 2, usage], U, D0, D), valide(D, Es),
    assertion(nomme(Es, 'codes/3/usage/classe')).
test(la_classe_du_code_est_la_meilleure_des_preuves_acceptees) :-
    doc_12(D0),
    maj([codes, 2, usage, appui_lexical], "inclusion", D0, D1), valide(D1, Es1), assertion(nomme(Es1, 'codes/3/usage/appui_lexical')),
    maj([codes, 2, usage, appui_lexical], null, D0, D2), valide(D2, Es2), assertion(nomme(Es2, 'codes/3/usage/appui_lexical')),
    % deux preuves : une inclusion acceptée et une mot_egal_type rejetée : la classe du code est inclusion
    doc_12(D3), get_in(codes, D3, Cs), nth0(2, Cs, C), P0 = C.satisfaction.preuves, P0 = [P],
    Pa = P.put(appui_lexical, "inclusion"), Pb = P.put(_{appui_lexical: "mot_egal_type", verificateur: "rejete"}),
    maj([codes, 2, satisfaction, preuves], [Pa, Pb], D3, D4),
    maj([codes, 2, usage, appui_lexical], "inclusion", D4, D5), maj([codes, 2, usage, classe], "exploratoire", D5, D6),
    maj([codes, 2, satisfaction, statut], "rejete_par_le_verificateur", D6, D7),
    maj([codes, 2, usage, classe], "hors_usage", D7, D8),
    valide(D8, Es8), \+ nomme(Es8, 'codes/3/usage/appui_lexical').
test(un_code_sans_preuve_acceptee_a_un_appui_lexical_nul) :-
    doc_12(D0), maj([codes, 2, satisfaction, preuves, 0, verificateur], "rejete", D0, D1),
    valide(D1, Es1), assertion(nomme(Es1, 'codes/3/usage/appui_lexical')),
    maj([codes, 2, usage, appui_lexical], null, D1, D2), valide(D2, Es2), \+ nomme(Es2, 'codes/3/usage/appui_lexical').

% usages_filtres
test(usages_filtres_conforme) :-
    doc_12(D0), maj([codes], [], D0, D1),
    maj([usages_filtres], _{retenus: ["certifie", "exploratoire"], omis: _{appui_lexical_direct: 0, hors_usage: 3}}, D1, D),
    valide(D, Es), assertion(Es == []).
test(usages_filtres_est_hors_de_la_forme_en_1_1) :-
    doc_12(D0), en_1_1(D0, D1),
    maj([usages_filtres], _{retenus: ["certifie"], omis: _{}}, D1, D), valide(D, Es), assertion(nomme(Es, usages_filtres)).
test(usages_filtres_un_code_ecrit_hors_des_classes_retenues_est_refuse) :-
    doc_12(D0),
    maj([usages_filtres], _{retenus: ["certifie"], omis: _{appui_lexical_direct: 0, exploratoire: 0, hors_usage: 0}}, D0, D),
    valide(D, Es), assertion(nomme(Es, 'codes/2/usage/classe')).
test(usages_filtres_omis_a_exactement_les_classes_non_retenues) :-
    doc_12(D0), maj([codes], [], D0, D1),
    maj([usages_filtres], _{retenus: ["certifie"], omis: _{appui_lexical_direct: 0, exploratoire: 0}}, D1, D2),    % hors_usage manque
    valide(D2, Es2), assertion(nomme(Es2, 'usages_filtres/omis/hors_usage')),
    maj([usages_filtres], _{retenus: ["certifie"], omis: _{appui_lexical_direct: 0, exploratoire: 0, hors_usage: 0, certifie: 1}}, D1, D3),
    valide(D3, Es3), assertion(nomme(Es3, 'usages_filtres/omis/certifie')),
    maj([usages_filtres], _{retenus: ["certifie"], omis: _{appui_lexical_direct: -1, exploratoire: 0, hors_usage: 0}}, D1, D4),
    valide(D4, Es4), assertion(nomme(Es4, 'usages_filtres/omis/appui_lexical_direct')),
    maj([usages_filtres], _{retenus: ["certifie"], omis: _{appui_lexical_direct: 0, exploratoire: 0, hors_usage: 0, plausible: 2}}, D1, D5),
    valide(D5, Es5), assertion(nomme(Es5, 'usages_filtres/omis/plausible')).
test(usages_filtres_retenus_non_vide_sans_doublon_du_vocabulaire) :-
    doc_12(D0), maj([codes], [], D0, D1),
    maj([usages_filtres], _{retenus: [], omis: _{}}, D1, D2), valide(D2, Es2), assertion(nomme(Es2, 'usages_filtres/retenus')),
    maj([usages_filtres], _{retenus: ["certifie", "certifie"], omis: _{appui_lexical_direct: 0, exploratoire: 0, hors_usage: 0}}, D1, D3),
    valide(D3, Es3), assertion(nomme(Es3, 'usages_filtres/retenus/2')),
    maj([usages_filtres], _{retenus: ["plausible"], omis: _{certifie: 0, appui_lexical_direct: 0, exploratoire: 0, hors_usage: 0}}, D1, D4),
    valide(D4, Es4), assertion(nomme(Es4, 'usages_filtres/retenus/1')).
test(usages_filtres_a_deux_champs_exactement) :-
    doc_12(D0), maj([codes], [], D0, D1),
    maj([usages_filtres], _{retenus: ["certifie", "appui_lexical_direct", "exploratoire", "hors_usage"], omis: _{}, extra: 1}, D1, D),
    valide(D, Es), assertion(nomme(Es, 'usages_filtres/extra')),
    maj([usages_filtres], _{omis: _{}}, D1, D2), valide(D2, Es2), assertion(nomme(Es2, 'usages_filtres/retenus')).

% 1.0 et 1.1 restent valides, chacun avec sa forme : un document 1.2 privé des champs ajoutés est un document 1.1 valide
test(un_document_1_2_prive_des_champs_ajoutes_est_un_document_1_1_valide) :-
    doc_12(D0), en_1_1(D0, D), valide(D, Es), assertion(Es == []).

% le manifeste 1.2 (amendement du 14/12) : codes_appui_lexical_direct_sans_appui_lexical et codes_omis_par_usage toujours présents
manifeste_12(_{protocole: "1.2", raisonneur: "noyau-0.4",
               versions: _{moteur: "1.2.0", noyau: "0.4", regles: "sha256:ab", base: "iconclass x ; wordnet 3.0", k: "k-04", analyseur: "udpipe 1.4",
                           reglages: _{refonte: false, genre_par_defaut: "inconnu", surete: [], budget: 300000, delai_ms: 30000, garde_ms: 65000,
                                       delai_doux: "noyau"},
                           k_mode: _{mode: "attestees_seules", options: [], usage: "normal"}, langues: _{texte: ["fr"], requete: ["fr"]}},
               entree: "e.jsonl", documents: 2, erreurs: 0, incomplets: 0, lignes_vides: 0, codes: _{etabli: 1, conditionnel: 2},
               duree_s: 1.5, couts_ms: _{chargement: 1.0, lecture: null, compilation: null, indexation: null, raisonnement: null, verification: null},
               sha256_sortie: "ab", codes_appui_lexical_direct_sans_appui_lexical: 0, codes_omis_par_usage: _{}}).
valide_manifeste(D, Es) :- protocole:valider_manifeste(D, Es).

test(le_manifeste_1_2_conforme_est_accepte) :-
    manifeste_12(M), valide_manifeste(M, Es), assertion(Es == []),
    M1 = M.put(codes_omis_par_usage, _{hors_usage: 3, exploratoire: 0}), valide_manifeste(M1, Es1), assertion(Es1 == []).
test(codes_omis_par_usage_est_obligatoire_en_1_2) :-
    manifeste_12(M), del_dict(codes_omis_par_usage, M, _, M1),
    valide_manifeste(M1, Es), assertion(Es \== []),
    assertion(( member(erreur(Ch, "champ obligatoire absent"), Es), sub_atom(Ch, _, _, 0, codes_omis_par_usage) )).
test(le_compte_sans_appui_lexical_est_obligatoire_en_1_2) :-
    manifeste_12(M), del_dict(codes_appui_lexical_direct_sans_appui_lexical, M, _, M1),
    valide_manifeste(M1, Es), assertion(Es \== []),
    assertion(( member(erreur(Ch, "champ obligatoire absent"), Es), sub_atom(Ch, _, _, 0, codes_appui_lexical_direct_sans_appui_lexical) )).
test(le_compte_sans_appui_lexical_est_un_entier_positif_ou_nul) :-
    manifeste_12(M), forall(member(V, [-1, "3", 1.5, null]),
                            ( valide_manifeste(M.put(codes_appui_lexical_direct_sans_appui_lexical, V), Es), assertion(Es \== []) )).
test(les_omis_du_lot_sont_des_entiers_par_classe_connue) :-
    manifeste_12(M),
    forall(member(O, [_{plausible: 1}, _{hors_usage: -1}, _{hors_usage: "2"}, [], null]),
           ( valide_manifeste(M.put(codes_omis_par_usage, O), Es), assertion(Es \== []) )).
test(les_champs_du_manifeste_1_2_sont_hors_de_la_forme_en_1_1_et_1_0) :-
    manifeste_12(M0), M = M0.put(codes_omis_par_usage, _{hors_usage: 3}),   % les deux champs dans un manifeste 1.1 ou 1.0 : refusés
    forall(member(V, ["1.1", "1.0"]),
           ( valide_manifeste(M.put(protocole, V), Es), assertion(Es \== []) )),
    % un manifeste 1.1 sans ces champs reste valide
    M11a = M0.put(protocole, "1.1"), del_dict(codes_appui_lexical_direct_sans_appui_lexical, M11a, _, M11b),
    del_dict(codes_omis_par_usage, M11b, _, M11),
    valide_manifeste(M11, Es11), assertion(Es11 == []).

:- end_tests(protocole_1_2).

% --- 4. l'option d'entrée `usages` et le filtre ---------------------------------------------------------------------------------------

entree(Opts, R) :- lire_entree(_{id: "a", texte: "Un lion.", options: Opts}, R, inconnu).

omis_egal(D, Ps) :- dict_pairs(D, _, Ps0), msort(Ps0, A), msort(Ps, B), A == B.

:- begin_tests(option_usages).

test(par_defaut_l_option_est_absente) :-
    lire_entree(_{id: "a", texte: "Un lion."}, ok(D), inconnu), assertion(\+ get_dict(usages, D.options, _)).
test(une_liste_de_classes_est_acceptee_et_retenue_dans_l_ordre_fixe) :-         % amendement du 14/12 : l'ordre fixe, quel que soit celui de l'entrée
    entree(_{usages: ["hors_usage", "certifie"]}, ok(D)), assertion(D.options.usages == [certifie, hors_usage]),
    entree(_{usages: ["exploratoire", "hors_usage", "appui_lexical_direct", "certifie"]}, ok(D2)),
    assertion(D2.options.usages == [certifie, appui_lexical_direct, exploratoire, hors_usage]).
test(une_classe_repetee_est_champ_invalide_sans_dedoublonnage) :-                % amendement du 14/12
    forall(member(U, [["certifie", "certifie"], ["hors_usage", "certifie", "hors_usage"],
                      ["certifie", "appui_lexical_direct", "exploratoire", "hors_usage", "certifie"]]),
           ( entree(_{usages: U}, R), assertion(R = erreur(champ_invalide, 'options.usages', _)) )).
test(les_quatre_classes_sont_acceptees) :-
    entree(_{usages: ["certifie", "appui_lexical_direct", "exploratoire", "hors_usage"]}, ok(D)),
    assertion(D.options.usages == [certifie, appui_lexical_direct, exploratoire, hors_usage]).
test(une_classe_inconnue_est_champ_invalide) :-
    forall(member(U, [["plausible"], ["certifie", "autre"], [1], [null]]),
           ( entree(_{usages: U}, R), assertion(R = erreur(champ_invalide, 'options.usages', _)) )).
test(une_liste_vide_ou_un_non_liste_est_champ_invalide) :-
    forall(member(U, [[], "certifie", 3, _{a: 1}]),
           ( entree(_{usages: U}, R), assertion(R = erreur(champ_invalide, 'options.usages', _)) )).
test(l_option_est_connue_des_autres_options) :-
    entree(_{usages: ["certifie"], diagnostic: true, budget: 5}, ok(D)), assertion(D.options.diagnostic == true).
test(une_option_inconnue_reste_refusee) :-
    entree(_{zzz: 1}, R), assertion(R = erreur(champ_invalide, 'options.zzz', _)).
test(les_versions_1_0_a_1_10_sont_admises_en_entree) :-     % la 1.10 s'ajoute
    forall(member(V, ["1.0", "1.1", "1.2", "1.3", "1.4", "1.5", "1.6", "1.7", "1.8", "1.9", "1.10"]), ( lire_entree(_{id: "a", texte: "Un lion.", protocole: V}, R, inconnu), assertion(R = ok(_)) )),
    lire_entree(_{id: "a", texte: "Un lion.", protocole: "2.0"}, R3, inconnu), assertion(R3 = erreur(protocole_inconnu, _, _)).

% le filtre de la commande : un code par classe, l'ordre conservé, le compte des omis
codes_de_classes(Cls, Codes) :- findall(_{notation: N, usage: _{classe: Cl}}, ( nth1(I, Cls, Cl), format(string(N), "n~d", [I]) ), Codes).

test(sans_l_option_tous_les_codes_sont_ecrits_et_aucun_champ_n_est_ajoute) :-
    codes_de_classes(["certifie", "hors_usage", "exploratoire"], Cs),
    oedipamaas:usages_du_document(_{options: _{}}, Cs, Ecrits, F), assertion(Ecrits =@= Cs), assertion(F =@= _{}).
test(le_filtre_retient_dans_l_ordre_et_compte_les_omis) :-
    codes_de_classes(["hors_usage", "certifie", "exploratoire", "hors_usage", "appui_lexical_direct", "exploratoire"], Cs),
    oedipamaas:usages_du_document(_{options: _{usages: [certifie, exploratoire]}}, Cs, Ecrits, F),
    findall(N, ( member(C, Ecrits), N = C.notation ), Ns), assertion(Ns == ["n2", "n3", "n6"]),
    assertion(F.usages_filtres.retenus == ["certifie", "exploratoire"]),
    assertion(omis_egal(F.usages_filtres.omis, [appui_lexical_direct-1, hors_usage-2])),
    % la somme des omis est le nombre de codes non écrits
    length(Cs, Nt), length(Ecrits, Ne), dict_pairs(F.usages_filtres.omis, _, Ps), pairs_values(Ps, Vs), sum_list(Vs, S),
    assertion(S =:= Nt - Ne).
test(les_quatre_classes_ne_retirent_rien_mais_le_document_le_dit) :-
    codes_de_classes(["hors_usage", "certifie"], Cs),
    oedipamaas:usages_du_document(_{options: _{usages: [certifie, appui_lexical_direct, exploratoire, hors_usage]}}, Cs, Ecrits, F),
    assertion(Ecrits =@= Cs), assertion(omis_egal(F.usages_filtres.omis, [])).
test(sans_code_les_omis_valent_zero) :-
    oedipamaas:usages_du_document(_{options: _{usages: [certifie]}}, [], Ecrits, F),
    assertion(Ecrits == []), assertion(omis_egal(F.usages_filtres.omis, [appui_lexical_direct-0, exploratoire-0, hors_usage-0])).
test(le_manifeste_somme_les_omis_une_cle_par_classe_non_retenue_dans_un_document_au_moins) :-
    L1 = _{usages_filtres: _{retenus: ["certifie", "exploratoire"], omis: _{appui_lexical_direct: 1, hors_usage: 2}}},
    L2 = _{usages_filtres: _{retenus: ["certifie", "appui_lexical_direct", "exploratoire"], omis: _{hors_usage: 0}}},
    L3 = _{erreur: _{code: "champ_invalide"}, codes: null},
    L4 = _{usages_filtres: _{retenus: ["certifie", "appui_lexical_direct", "exploratoire", "hors_usage"], omis: _{}}},
    oedipamaas:omis_du_lot([L1, L2, L3, L4], D), assertion(omis_egal(D.codes_omis_par_usage, [appui_lexical_direct-1, hors_usage-2])),
    oedipamaas:omis_du_lot([L2, L4], D2), assertion(omis_egal(D2.codes_omis_par_usage, [hors_usage-0])).
test(un_lot_sans_option_a_codes_omis_par_usage_vide_et_toujours_present) :-
    oedipamaas:omis_du_lot([_{codes: []}, _{erreur: _{code: "x"}, codes: null}], D), assertion(get_dict(codes_omis_par_usage, D, _)),
    assertion(omis_egal(D.codes_omis_par_usage, [])),
    oedipamaas:omis_du_lot([], D0), assertion(omis_egal(D0.codes_omis_par_usage, [])).
test(une_classe_inconnue_d_un_code_est_une_erreur_jamais_un_repli,
     [throws(error(domain_error(usage_du_code, _), _))]) :-
    oedipamaas:usages_du_document(_{options: _{usages: [certifie]}}, [_{notation: "n", usage: _{classe: "plausible"}}], _, _).

:- end_tests(option_usages).

% --- 5. la traduction du noyau : l'invariant et l'usage d'un code réel ------------------------------------------------------------------

configure_base :- getenv('OEDIPAMAAS_BASE', _).
base(B) :- ( getenv('OEDIPAMAAS_BASE', B) -> true ; B = '/nonexistent' ).

preparer_noyau :-
    base(B), oedipamaas:charger_noyau(B),
    oedipamaas:choisir_k(_{}, _),
    once(requetes_index:requete_compilee(N, fr, _, _, _, compilee, _, _)),
    retractall(notation_d_essai(_)), assertz(notation_d_essai(N)).
:- dynamic notation_d_essai/1.

vers(Terme, J) :-
    kctx_de(adaptateur_historique, "normal", KC),
    sortie_noyau:codes_vers_json(fr, reglage(300000, 30000, []), [Terme], KC, sortie([J], _, _, _)).
vers(Terme, Verdicts, J) :-
    kctx_de(adaptateur_historique, "normal", KC),
    sortie_noyau:codes_vers_json(fr, reglage(300000, 30000, [], Verdicts), [Terme], KC, sortie([J], _, _, _)).

versions_preuve([noyau(n), connaissances(c), graphe(g), langues(fr, fr)]).
preuve_t(Id, Js, Hs, preuve(Id, Vs, r, [v(x)-Id], Js, Hs)) :- versions_preuve(Vs).
lien_chemin(Type, Mot, Ch, j(c, type(x, Type), appui(e, e, p, chemin(Mot, Ch)))).

:- begin_tests(traduction_des_usages, [condition(configure_base), setup(preparer_noyau)]).

% l'invariant (§ 1) : la sortie 1.2 privée des champs ajoutés est celle du 1.1 (un_code_1_1/8 : le code du 1.1, inchangé)
test(la_sortie_1_2_privee_des_champs_ajoutes_est_la_sortie_1_1) :-
    notation_d_essai(N), kctx_de(adaptateur_historique, "normal", KC), KC = kctx(K, Kv, Us),
    lien_chemin(lion, lion, [s1], L1), lien_chemin(felin, lion, [s1, s2], L2),
    preuve_t(p1, [L1], [], P1), preuve_t(p2, [L1, L2], [hyp(lecture_sens, sens_suppose(o, w, t))], P2),
    findall(code(N, St, Det, annexe(Co, Ne)),
            member(St-Co-Ne-Det,
                   [ conditionnel-complet-etablie_sous_hypotheses-[P2], etabli-complet-etablie-[P1],
                     rejete_par_le_verificateur-complet-etablie-[P1, P2], etablissable-complet-etablie-[P1], candidat-incomplet-inconnue-[P2],
                     contradictoire-complet-etablie-[], non_certifie-complet-etablie-[], suffisante_ecartee-complet-etablie-[],
                     incomplet-incomplet-interrompue(incomplet)-[], suffisante_mal_formee-incomplet-interrompue(incomplet)-[x] ]),    % F-27 : l'annexe d'une nécessaire interrompue
            Codes),
    forall(( member(Code, Codes), Code = code(_, St0, _, _), \+ memberchk(St0, [suffisante_ecartee, suffisante_mal_formee, contradictoire,
                                                                          non_certifie, incomplet]) ),
           ( Regl = r(300000, 30000, [], [], []),        % r(Budget, Delai, EnRetard, Verdicts, VerdictsMoins) : reglage_complet/2
             sortie_noyau:un_code_1_1(fr, Regl, true, K, Kv, Us, Code, J0),
             sortie_noyau:un_code(fr, Regl, true, K, Kv, Us, Code, J),
             % privée de usage et des appui_lexical (et, en 1.7, des rang) des preuves, la sortie est exactement J0
             del_dict(usage, J, _, J1),
             get_dict(satisfaction, J1, Sat), get_dict(preuves, Sat, PJs),
             findall(PJ0, ( member(PJ, PJs), del_dict(appui_lexical, PJ, _, PJ1), del_dict(rang, PJ1, _, PJ0) ), PJs0),
             J2 = J1.put(satisfaction, Sat.put(preuves, PJs0)),
             assertion(J2 =@= J0) )).

test(un_code_conditionnel_a_appui_mot_egal_type_est_appui_lexical_direct_sans_cesser_d_etre_conditionnel) :-
    notation_d_essai(N), lien_chemin(lion, lion, [s1], L), preuve_t(p1, [L], [hyp(lecture_sens, sens_suppose(o, w, t))], P),
    T = code(N, conditionnel, [P], annexe(complet, etablie_sous_hypotheses)), variant_sha1(P, H),
    vers(T, [H-"accepte"], J),
    assertion(J.usage.classe == "appui_lexical_direct"), assertion(J.usage.appui_lexical == "mot_egal_type"),
    assertion(J.usage.nature == "presentation"),
    assertion(J.satisfaction.statut == "conditionnel"), assertion(J.exploitabilite.exploitable == false),
    assertion(J.hypotheses \== []), Sat = J.satisfaction, Sat.preuves = [P1],
    get_dict(appui_lexical, P1, LexP), assertion(LexP == "mot_egal_type").
test(sans_verdict_accepte_le_code_n_a_pas_de_classe_lexicale) :-
    notation_d_essai(N), lien_chemin(lion, lion, [s1], L), preuve_t(p1, [L], [hyp(lecture_sens, sens_suppose(o, w, t))], P),
    T = code(N, conditionnel, [P], annexe(complet, etablie_sous_hypotheses)),
    vers(T, [], J),
    assertion(J.usage.classe == "hors_usage"), assertion(J.usage.appui_lexical == null),
    Sat = J.satisfaction, Sat.preuves = [P1],
    get_dict(verificateur, P1, Vd), assertion(Vd == "non_verifie"),
    get_dict(appui_lexical, P1, LexP), assertion(LexP == "mot_egal_type").
test(un_appui_par_inclusion_est_exploratoire) :-
    notation_d_essai(N), lien_chemin(felin, lion, [s1, s2], L), preuve_t(p1, [L], [hyp(lecture_sens, sens_suppose(o, w, t))], P),
    T = code(N, conditionnel, [P], annexe(complet, etablie_sous_hypotheses)), variant_sha1(P, H),
    vers(T, [H-"accepte"], J), assertion(J.usage.classe == "exploratoire"), assertion(J.usage.appui_lexical == "inclusion").
% amendement du 14/12 : la raison d'un appui_lexical_direct dit quand aucune preuve acceptée n'a d'appui lexical (une preuve par la seule clé)
lien_cle(j(c, type(x, lion), appui(e, e, p, cle(lion)))).
test(une_preuve_par_la_seule_cle_est_dite_sans_appui_lexical_dans_la_raison) :-
    notation_d_essai(N), lien_cle(L), preuve_t(p1, [L], [hyp(lecture_sens, sens_suppose(o, w, t))], P),
    T = code(N, conditionnel, [P], annexe(complet, etablie_sous_hypotheses)), variant_sha1(P, H),
    vers(T, [H-"accepte"], J),
    assertion(J.usage.classe == "appui_lexical_direct"), assertion(J.usage.appui_lexical == "mot_egal_type"),
    assertion(sub_string(J.usage.raison, _, _, _, "aucune preuve acceptée n'a d'appui lexical")),
    assertion(usage_sans_appui_lexical(J.usage)).
test(une_preuve_lexicale_acceptee_suffit_a_ne_pas_le_dire) :-
    notation_d_essai(N), lien_cle(Lc), lien_chemin(lion, lion, [s1], Ll),
    preuve_t(p1, [Lc], [hyp(lecture_sens, sens_suppose(o, w, t))], P1), preuve_t(p2, [Ll], [hyp(lecture_sens, sens_suppose(o, w, t))], P2),
    T = code(N, conditionnel, [P1, P2], annexe(complet, etablie_sous_hypotheses)), variant_sha1(P1, H1), variant_sha1(P2, H2),
    vers(T, [H1-"accepte", H2-"accepte"], J),
    assertion(J.usage.classe == "appui_lexical_direct"),
    assertion(\+ sub_string(J.usage.raison, _, _, _, "aucune preuve acceptée")), assertion(\+ usage_sans_appui_lexical(J.usage)).
test(une_preuve_sans_appui_lexical_non_acceptee_ne_compte_pas) :-         % seules les preuves acceptées entrent dans la mention
    notation_d_essai(N), lien_cle(Lc), lien_chemin(lion, lion, [s1], Ll),
    preuve_t(p1, [Lc], [hyp(lecture_sens, sens_suppose(o, w, t))], P1), preuve_t(p2, [Ll], [hyp(lecture_sens, sens_suppose(o, w, t))], P2),
    T = code(N, conditionnel, [P1, P2], annexe(complet, etablie_sous_hypotheses)), variant_sha1(P1, H1), variant_sha1(P2, H2),
    vers(T, [H1-"rejete", H2-"accepte"], J),
    assertion(\+ usage_sans_appui_lexical(J.usage)),
    vers(T, [H1-"accepte", H2-"rejete"], J2),
    assertion(usage_sans_appui_lexical(J2.usage)).
test(un_code_conditionnel_incomplet_n_est_pas_appui_lexical_direct) :-
    notation_d_essai(N), lien_chemin(lion, lion, [s1], L), preuve_t(p1, [L], [hyp(lecture_sens, sens_suppose(o, w, t))], P),
    T = code(N, conditionnel, [P], annexe(incomplet, interrompue(incomplet))), variant_sha1(P, H),     % F-27 : l'annexe d'une nécessaire interrompue
    vers(T, [H-"accepte"], J),
    assertion(J.usage.classe == "exploratoire"),                       % conditionnel, preuve acceptée : règle 3 (le code n'est pas complet)
    assertion(J.complet == false).
test(un_code_rejete_est_hors_usage) :-
    notation_d_essai(N), lien_chemin(lion, lion, [s1], L), preuve_t(p1, [L], [], P),
    T = code(N, rejete_par_le_verificateur, [P], annexe(complet, etablie)), variant_sha1(P, H),
    vers(T, [H-"rejete"], J), assertion(J.usage.classe == "hors_usage"), assertion(J.satisfaction.statut == "rejete_par_le_verificateur").
test(la_meilleure_preuve_acceptee_donne_la_classe_du_code) :-
    notation_d_essai(N), lien_chemin(lion, lion, [s1], L1), lien_chemin(felin, lion, [s1, s2], L2),
    preuve_t(p1, [L1], [hyp(lecture_sens, sens_suppose(o, w, t))], Pa), preuve_t(p2, [L2], [hyp(lecture_sens, sens_suppose(o, w, t))], Pb),
    T = code(N, conditionnel, [Pa, Pb], annexe(complet, etablie_sous_hypotheses)), variant_sha1(Pa, Ha), variant_sha1(Pb, Hb),
    vers(T, [Ha-"rejete", Hb-"accepte"], J),                              % la mot_egal_type est rejetée : la classe est celle de l'autre
    assertion(J.usage.appui_lexical == "inclusion").
test(un_code_etabli_exploitable_est_certifie_et_l_usage_ne_change_rien_a_l_exploitabilite) :-
    notation_d_essai(N), lien_chemin(felin, lion, [s1, s2], L), preuve_t(p1, [L], [], P), variant_sha1(P, H),
    T = code(N, etabli, [P], annexe(complet, etablie)), vers(T, [H-"accepte"], J),
    ( J.exploitabilite.exploitable == true -> assertion(J.usage.classe == "certifie")
    ; assertion(J.usage.classe \== "certifie") ).
test(la_preuve_d_un_diagnostic_porte_aussi_son_appui_lexical) :-
    notation_d_essai(N), lien_chemin(lion, lion, [s1], L), preuve_t(p1, [L], [hyp(lecture_sens, sens_suppose(o, w, t))], P),
    sortie_noyau:preuves_avant_interruption_json([], [pi(N, [P])], [E]),
    E.preuves = [PJ], assertion(PJ.appui_lexical == "mot_egal_type").

:- end_tests(traduction_des_usages).

% --- 6. de bout en bout : la commande ---------------------------------------------------------------------------------------------------

racine(R) :- dossier_des_tests(D), directory_file_path(D, '../..', R0), absolute_file_name(R0, R, [file_type(directory)]).
:- prolog_load_context(directory, D), asserta(dossier_des_tests(D)).

commande(Args, Exit, Out, Err) :-
    racine(R), directory_file_path(R, 'oedipamaas/socle/commande.pl', Cmd),
    setup_call_cleanup(
        process_create(path(swipl), [Cmd|Args],
                       [stdout(pipe(O)), stderr(pipe(E)), process(Pid), cwd(R), environment(['LANG'='C.UTF-8'])]),
        ( read_string(O, _, Out), read_string(E, _, Err), process_wait(Pid, S) ),
        ( close(O), close(E) )),
    ( S = exit(Exit) -> true ; Exit = S ).

configure :- getenv('OEDIPAMAAS_BASE', _), getenv('OEDIPAMAAS_UDPIPE', _), getenv('OEDIPAMAAS_MODELES', _).

lire_lignes(F, Ls) :- setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_toutes(S, Ls), close(S)).
lire_toutes(S, Ls) :-
    read_line_to_string(S, L),
    ( L == end_of_file -> Ls = [] ; L == "" -> lire_toutes(S, Ls) ; Ls = [L|R], lire_toutes(S, R) ).

:- dynamic lot/1.

texte_lot("Un lion couché près d'une table.").
entrees_lot([ _{id: "tous", texte: T, langue: "fr"},
              _{id: "retenu", texte: T, langue: "fr", options: _{usages: ["certifie", "exploratoire"]}},
              _{id: "quatre", texte: T, langue: "fr", options: _{usages: ["certifie", "appui_lexical_direct", "exploratoire", "hors_usage"]}},
              _{id: "inconnue", texte: T, langue: "fr", options: _{usages: ["plausible"]}},
              _{id: "vide", texte: T, langue: "fr", options: _{usages: []}},
              _{id: "repete", texte: T, langue: "fr", options: _{usages: ["certifie", "certifie"]}},
              _{id: "hors", texte: T, langue: "fr", options: _{usages: ["hors_usage"]}} ]) :- texte_lot(T).

preparer_lot :-
    retractall(lot(_)),
    entrees_lot(Es), tmp_file(usages, Tmp), atom_concat(Tmp, '.entree.jsonl', E), atom_concat(Tmp, '.sortie.jsonl', S),
    setup_call_cleanup(open(E, write, O, [encoding(utf8)]), forall(member(X, Es), ( json_write_dict(O, X, [width(0)]), nl(O) )), close(O)),
    base(B), commande(['--base', B, '--entree', E, '--sortie', S], Exit, _, Err),
    (   Exit == 0 -> true ; format(user_error, "la commande a rendu ~w :~n~w~n", [Exit, Err]) ),
    lire_lignes(S, Ls), findall(D, ( member(L, Ls), atom_json_dict(L, D, []) ), Ds),
    atom_concat(Tmp, '.sortie.manifeste.json', M),
    setup_call_cleanup(open(M, read, SM, [encoding(utf8)]), json_read_dict(SM, Man), close(SM)),
    assertz(lot(_{exit: Exit, lignes: Ds, manifeste: Man})).

ligne(Id, D) :- lot(R), member(D, R.lignes), D.document == Id, !.

:- begin_tests(commande_usages, [condition(configure), setup(preparer_lot)]).

test(la_commande_ecrit_la_1_10_et_chaque_ligne_est_conforme) :-          % la commande écrit la 1.9 (la 1.2 ajoutait les usages, la 1.7 le rang, la 1.8 le mode, la 1.9 les témoins)
    lot(R), assertion(R.exit == 0), length(R.lignes, N), assertion(N == 7),
    forall(member(D, R.lignes), ( assertion(D.protocole == "1.11"), protocole:valider_sortie(D, Es), assertion(Es == []) )).
test(par_defaut_tous_les_codes_sont_ecrits_avec_leur_usage) :-
    ligne("tous", D), assertion(D.erreur == null), assertion(\+ get_dict(usages_filtres, D, _)),
    assertion(D.codes \== []),
    forall(member(C, D.codes),
           ( assertion(memberchk(C.usage.classe, ["certifie", "appui_lexical_direct", "exploratoire", "hors_usage"])),
             assertion(C.usage.nature == "presentation"),
             ( C.usage.classe == "certifie" -> assertion(C.exploitabilite.exploitable == true) ; assertion(C.exploitabilite.exploitable == false) ),
             % la règle 2 : relue dans le code lui-même
             ( C.usage.classe == "appui_lexical_direct"
             -> assertion(memberchk(C.satisfaction.statut, ["etabli", "conditionnel"])), assertion(C.complet == true),
                assertion(C.usage.appui_lexical == "mot_egal_type")
             ; true ) )).
test(le_filtre_conserve_l_ordre_et_dit_ce_qu_il_omet) :-
    ligne("tous", Tous), ligne("retenu", Ret), assertion(Ret.erreur == null),
    Filtre = Ret.usages_filtres, assertion(Filtre.retenus == ["certifie", "exploratoire"]),
    findall(N, ( member(C, Tous.codes), memberchk(C.usage.classe, ["certifie", "exploratoire"]), N = C.notation ), Attendus),
    findall(N, ( member(C, Ret.codes), N = C.notation ), Ecrits), assertion(Ecrits == Attendus),
    length(Tous.codes, Nt), length(Ecrits, Ne), dict_pairs(Filtre.omis, _, Ps), pairs_keys(Ps, Ks), msort(Ks, KsS),
    assertion(KsS == [appui_lexical_direct, hors_usage]), pairs_values(Ps, Vs), sum_list(Vs, S), assertion(S =:= Nt - Ne),
    % les codes écrits sont identiques à ceux de la sortie sans filtre
    forall(member(C, Ret.codes), ( member(C0, Tous.codes), C0.notation == C.notation, !, assertion(C0 =@= C) )).
test(les_quatre_classes_ne_retirent_aucun_code) :-
    ligne("tous", Tous), ligne("quatre", Q), assertion(Q.codes =@= Tous.codes), assertion(omis_egal(Q.usages_filtres.omis, [])).
test(une_classe_inconnue_ou_une_liste_vide_est_champ_invalide) :-
    forall(member(Id, ["inconnue", "vide", "repete"]),
           ( ligne(Id, D), assertion(D.erreur.code == "champ_invalide"), assertion(D.erreur.champ == "options.usages") )).
test(une_ligne_en_erreur_n_a_pas_de_codes_et_ne_porte_pas_usages_filtres) :-       % amendement du 14/12
    forall(member(Id, ["inconnue", "vide", "repete"]),
           ( ligne(Id, D), assertion(D.codes == null), assertion(\+ get_dict(usages_filtres, D, _)) )).
test(le_manifeste_est_conforme_et_garde_les_comptes_des_codes_ecrits) :-
    lot(R), M = R.manifeste, protocole:valider_manifeste(M, Es), assertion(Es == []), assertion(M.protocole == "1.11"),
    findall(S, ( member(D, R.lignes), is_list(D.codes), member(C, D.codes), S = C.satisfaction.statut ), Ss0),
    msort(Ss0, Ss), clumped(Ss, Ps0), findall(A-N, ( member(S-N, Ps0), atom_string(A, S) ), Ps),
    dict_pairs(M.codes, _, Qs), msort(Qs, QsS), msort(Ps, PsS), assertion(QsS == PsS).
test(le_manifeste_somme_les_omis_des_documents_du_lot) :-
    lot(R), M = R.manifeste, assertion(get_dict(codes_omis_par_usage, M, _)),
    findall(O, ( member(D, R.lignes), get_dict(usages_filtres, D, F), O = F.omis ), Os),
    assertion(Os \== []),
    forall(member(A, [certifie, appui_lexical_direct, exploratoire, hors_usage]),
           ( findall(V, ( member(O, Os), get_dict(A, O, V) ), Vs), sum_list(Vs, S),
             (   Vs == [] -> assertion(\+ get_dict(A, M.codes_omis_par_usage, _))
             ;   get_dict(A, M.codes_omis_par_usage, Ma), assertion(Ma == S) ) )),
    % la somme des omis du lot est le nombre de codes que les documents filtrés n'ont pas écrits
    ligne("tous", Tous), length(Tous.codes, Nt),
    findall(Ne, ( member(Id, ["retenu", "hors"]), ligne(Id, D), length(D.codes, Ne) ), Nes), sum_list(Nes, SommeEcrits),
    dict_pairs(M.codes_omis_par_usage, _, Ps), pairs_values(Ps, Vs2), sum_list(Vs2, SommeOmis),
    assertion(SommeEcrits + SommeOmis =:= 2 * Nt).
test(le_manifeste_compte_les_codes_appui_lexical_direct_sans_appui_lexical) :-
    lot(R), M = R.manifeste, get_dict(codes_appui_lexical_direct_sans_appui_lexical, M, N), assertion(integer(N)),
    findall(x, ( member(D, R.lignes), is_list(D.codes), member(C, D.codes), usage_sans_appui_lexical(C.usage) ), Xs),
    length(Xs, N2), assertion(N == N2).

:- end_tests(commande_usages).
