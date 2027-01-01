/*  La désignation relationnelle : sa place dans la chaîne et ce qu'elle n'a pas le droit de changer (sans base ni UDPipe, plus un groupe avec
    la base intégrale).

    SPÉCIFICATION. docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md, § 17.5 : corriger_designation_relationnelle reste la dernière étape d'ensemble,
    après le lot 3, la coordination, puis FCR ; FCR juge la suffisante sans la branche, comme sur main : la branche ne peut ni représenter un mot,
    ni rendre une ligne compilee ; le contrôle des raisons (R3) porte sur la liste finale ; l'ordre est le même dans compiler_tout.pl et dans
    compiler_avec_voisins/3. § 2 : la compilation ajoute la branche à l'atome nom/2 d'une notation au nom relationnel. § 2 et § 6 (D-R1) : la
    branche est relationnelle(P, R, X, Atomes), dans une disjonction avec nom/2.
    Contrat de la tâche (demande du fil d'intégration) :
      P1  l'étape ne change jamais ni le statut, ni les raisons, ni la nécessaire, ni la famille : seule la suffisante peut gagner une branche ; en
          particulier une ligne rendue partielle par FCR ou par un examen impossible (detecteur_en_erreur, detecteur_en_echec) ne redevient jamais
          compilee ;
      P2  elle vient après la coordination et après FCR, et avant le contrôle final des raisons, dans outils/requetes/compiler_tout.pl ET dans
          requetes_iconclass:compiler_avec_voisins/3 ;
      P3  FCR et la coordination (ni aucune autre étape d'ensemble) ne voient jamais de relationnelle/4 ;
      P4  la branche n'échappe pas au contrôle de fidélité : une ligne à branche porte le verdict que FCR a rendu sur la même ligne sans branche.
    Les attendus viennent de cette spécification, jamais des sorties du code testé. Le code n'est lu que pour ses noms, ses signatures et la forme
    de la branche. La spécification ne dit pas si une ligne non_prise_en_charge ou invalide peut recevoir une branche : aucun test ne le fixe.

    MÉTHODE (celle de test_ordre_coordination_fcr.pl). compiler_tout.pl (dans un processus à part) et compiler_avec_voisins/3 sont EXÉCUTÉS ;
    seules leurs entrées, qui demandent une base, sont remplacées (library(prolog_wrap)) : la compilation d'une ligne, les étapes qui lisent la
    base, ajouter_branches/4 (le producteur de la branche : il lit le nom des notations) et FCR. L'étape
    corriger_designation_relationnelle/2, l'application de la coordination, le contrôle R3 et l'écriture de l'index sont ceux du code testé.
    La doublure de FCR modélise le risque : elle trouve un reste dans une suffisante SANS branche, et n'en trouve aucun dans une suffisante à
    branche (la branche « représente » le mot). Une chaîne qui montrerait la branche à FCR laisserait donc la ligne compilee.
    L'ordre est lu à l'EXÉCUTION (chaque étape note la liste qu'elle reçoit et celle qu'elle rend), et non dans le texte du source : un appel
    qualifié ou non est vu de la même façon.

    Les notations factices disent leur profil : r.S.C.F.B.K : S = c (compilee), p (partielle), n (non_prise_en_charge) ; C = a (pas de
    coordination), r (renforce), q (rend partielle, suffisante inchangée), b (renforce et rend partielle) ; F = f (FCR trouve un reste), g (aucun
    reste), v (détecteur de FCR en erreur), e (détecteur de FCR en échec) ; B = b (nom relationnel : branche), s (sans) ; K : un numéro.

    GÉNÉRATEURS. Graine fixée 20261231 et graine variable OEDIPAMAAS_GRAINE (défaut : l'horloge), écrite sur la sortie d'erreur.

    GROUPE AVEC BASE (ordre_designation_base). OEDIPAMAAS_BASE : une base intégrale construite avec le code de la désignation
    (designation_relationnelle.pl dans requetes_index.code.empreinte). Sinon : SAUTÉ, avec un message. Toutes les lignes à branche de l'index sont
    jugées par le vrai FCR sur la suffisante sans branche ; la chaîne compiler_avec_voisins/3 est jouée avec et sans l'étape sur un tirage de
    OEDIPAMAAS_DESIGNATION_ECHANTILLON lignes (défaut 24 ; « tout » : toutes).  */
:- encoding(utf8).
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module('../../oedipamaas/socle/requetes_iconclass', []).
:- use_module('../../oedipamaas/socle/fidelite', []).
:- use_module('../../oedipamaas/socle/renforcement', []).
:- use_module('../../oedipamaas/socle/coordination_classes', []).
:- use_module('../../oedipamaas/socle/designation_relationnelle', []).
:- use_module('../../oedipamaas/socle/empreinte_code', []).
:- use_module('../../oedipamaas/socle/definitions', []).
:- use_module('../../oedipamaas/socle/arbre', []).
:- use_module('../../oedipamaas/socle/requetes', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(random)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(prolog_wrap)).

:- dynamic od_dossier/1, od_trace/3, od_sans_branche/0, od_soeurs/1.
:- prolog_load_context(directory, D), asserta(od_dossier(D)).

% ================================================================================================================================
% Les formules, la branche, les profils
% ================================================================================================================================

f_union(ou([nom(v(x), [rose]), type(v(y), lily)])).
f_renforcee(et([nom(v(x), [rose]), type(v(y), lily)])).

% la branche d'un atome nom (§ 2, D-R1) : relationnelle(P, r(Nombre, Tete, Tetes, Ks), X, [type(P, Tete), D, nom(X, KsX)]), la variable du
% possesseur fraîche pour chaque branche (P-1, N4)
branche(V, Ks, X, relationnelle(v(V), r(pluriel, sons, [son], Ks), v(X),
                                [type(v(V), sons), relation(v(V), of, v(X)), nom(v(X), ['X'])])).

poser_branches(F0, F) :- poser_branches(F0, F, 1, _).
poser_branches(et(Fs0), et(Fs), I0, I) :- !, poser_liste(Fs0, Fs, I0, I).
poser_branches(ou(Fs0), ou(Fs), I0, I) :- !, poser_liste(Fs0, Fs, I0, I).
poser_branches(nom(v(V), Ks), ou([nom(v(V), Ks), B]), I0, I) :- !, atom_concat(dr_x, I0, X), I is I0 + 1, branche(V, Ks, X, B).
poser_branches(F, F, I, I).
poser_liste([], [], I, I).
poser_liste([F0|Fs0], [F|Fs], I0, I) :- poser_branches(F0, F, I0, I1), poser_liste(Fs0, Fs, I1, I).

% la suffisante sans ses branches : l'inverse de ce que le § 2 ajoute
sans_branches(requete(Id, F0), requete(Id, F)) :- !, sans_branches_f(F0, F).
sans_branches(S, S).
sans_branches_f(ou([nom(V, Ks)|Bs]), nom(V, Ks)) :- Bs \== [], maplist(est_une_branche, Bs), !.
sans_branches_f(et(Fs0), et(Fs)) :- !, maplist(sans_branches_f, Fs0, Fs).
sans_branches_f(ou(Fs0), ou(Fs)) :- !, maplist(sans_branches_f, Fs0, Fs).
sans_branches_f(F, F).
est_une_branche(B) :- nonvar(B), B = relationnelle(_, _, _, _).

a_une_branche(T) :- sub_term(S, T), nonvar(S), S = relationnelle(_, _, _, _), !.

profil(N, S, C, F, B) :- atomic_list_concat([r, S, C, F, B, _], '.', N).
statut_de(c, compilee).
statut_de(p, partielle).
statut_de(n, non_prise_en_charge).
raisons_initiales(c, []).
raisons_initiales(p, [adjectif_perdu(vieux)]).
raisons_initiales(n, [pas_de_lecture]).

coordination_de(a, aucune).
coordination_de(r, appliquer(renforcee(F), [])) :- f_renforcee(F).
coordination_de(q, appliquer(inchangee, [portee_coordination_ambigue])).
coordination_de(b, appliquer(renforcee(F), [coordination_incomplete])) :- f_renforcee(F).

ligne_union(N, L, compilation(N, L, classe, Q, Q, St, Rs, classe-union)) :-
    profil(N, S, _, _, _), statut_de(S, St), raisons_initiales(S, Rs),
    ( S == n -> Q = aucune ; f_union(F), Q = requete(N, F) ).

% la ligne finale attendue d'après la spécification : lot 3 (rien ici), coordination, FCR sur la suffisante sans branche, PUIS la branche (§ 17.5).
% La famille n'est pas fixée ici (la coordination la recalcule) : que la désignation ne la change pas est vérifié sur la trace de l'étape
attendu(Option, N, L, compilation(N, L, classe, Suff, Nec, St, Rs, famille_libre)) :-
    profil(N, S, C0, F, B),
    ligne_union(N, L, compilation(N, L, _, _, Nec, _, R0, _)),
    (   S == n
    ->  Suff = aucune, St = non_prise_en_charge, Rs = R0
    ;   ( Option == avec -> C = C0 ; C = a ),
        ( memberchk(C, [r, b]) -> f_renforcee(Fo), Note = [renforcee(coordination_de_classe)] ; f_union(Fo), Note = [] ),
        ( C == a -> Ra = [] ; coordination_de(C, appliquer(_, Ra)) ),
        statut_de(S, St0), ( Ra == [] -> St1 = St0 ; St1 = partielle ),
        verdict(F, Fo, Fcr),
        ( Fcr == [] -> St = St1 ; St = partielle ),
        append([R0, Note, Ra, Fcr], Rs),
        ( B == b -> poser_branches(Fo, Fb) ; Fb = Fo ),
        Suff = requete(N, Fb)
    ).

% ce que FCR (la doublure) dit d'une suffisante sans branche
verdict(f, Fo, [complement_non_represente([vu(Fo)])]).
verdict(g, _, []).
verdict(v, _, [detecteur_en_erreur(fcr, error(erreur_de_detecteur, context(_, _)))]).
verdict(e, _, [detecteur_en_echec(fcr)]).

% ================================================================================================================================
% Les doublures (les entrées qui demandent une base) et la trace des étapes
% ================================================================================================================================

doublure_compiler_sans_coordination(N, L, C, K) :-
    ligne_union(N, L, C), profil(N, S, Co, _, _),
    ( coordination_classes:coordination_classes_active, S \== n -> coordination_de(Co, K) ; K = aucune ).

% compiler/3 (sur lequel version_union/3 lit les marques de la coordination) : la ligne sur l'union, puis les marques
doublure_compiler(N, L, compilation(N, L, T, Q, Ne, St, Rs, Fa)) :-
    ligne_union(N, L, compilation(N, L, T, Q, Ne, St, Rs0, Fa)), profil(N, S, Co, _, _),
    (   coordination_classes:coordination_classes_active, S \== n, Co \== a
    ->  coordination_de(Co, appliquer(Su, Ra)),
        ( Su == inchangee -> Note = [] ; Note = [renforcee(coordination_de_classe)] ),
        append([Rs0, Note, Ra], Rs)
    ;   Rs = Rs0
    ).

doublure_ajouter_branches(N, F0, F) :-
    (   \+ od_sans_branche, profil(N, _, _, _, b) -> poser_branches(F0, F) ; F = F0 ).

% FCR (docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md, § 13.1) : une compilee avec un reste devient partielle, une partielle reçoit la raison à la
% fin, les autres ne changent pas. La doublure ne trouve aucun reste dans une suffisante à branche (voir l'en-tête)
doublure_fcr(Cs0, Cs) :- maplist(fcr_ligne, Cs0, Cs).
fcr_ligne(compilation(N, L, T, S, Ne, St0, Rs0, Fa), compilation(N, L, T, S, Ne, St, Rs, Fa)) :-
    (   memberchk(St0, [compilee, partielle]), S = requete(_, F), profil(N, _, _, Issue, _),
        \+ ( Issue == f, a_une_branche(F) ),
        verdict(Issue, F, Raisons), Raisons \== []
    ->  St = partielle, append(Rs0, Raisons, Rs)
    ;   St = St0, Rs = Rs0
    ).

od_noter(Etape, Entree, Sortie) :-
    assertz(od_trace(Etape, Entree, Sortie)),
    (   current_prolog_flag(od_fichier_trace, F)
    ->  setup_call_cleanup(open(F, append, O, [encoding(utf8)]),
                           ( write_canonical(O, trace(Etape, Entree, Sortie)), format(O, ".~n", []) ), close(O))
    ;   true
    ).

installer_les_doublures :-
    wrap_predicate(oedipamaas:charger_base(_), od, _, true),
    wrap_predicate(requetes_iconclass:controler_morphologie, od, _, true),
    wrap_predicate(requetes_iconclass:compiler(N1, L1, C1), od, _, user:doublure_compiler(N1, L1, C1)),
    wrap_predicate(requetes_iconclass:compiler_sans_coordination(N2, L2, C2, K2), od, _,
                   user:doublure_compiler_sans_coordination(N2, L2, C2, K2)),
    wrap_predicate(arbre:parent(_, P3), od, _, ( user:od_soeurs(_) -> P3 = od_racine ; fail )),
    wrap_predicate(arbre:enfants(_, Es4), od, _, ( user:od_soeurs(Es4) -> true ; Es4 = [] )),
    wrap_predicate(arbre:ancetre(_, _), od, _, fail),
    wrap_predicate(fidelite:registre_absent_declare, od, _, true),
    wrap_predicate(fidelite:atomes_sans_position(_, SP), od, _, SP = []),
    wrap_predicate(fidelite:atomes_sans_preposition(_, SQ), od, _, SQ = []),
    wrap_predicate(empreinte_code:controler_coordination_du_produit(_, _), od, _, true),
    wrap_predicate(empreinte_code:ecrire_empreinte_du_programme(_, _, _, _), od, _, true),
    % les étapes d'ensemble : chacune note ce qu'elle reçoit et ce qu'elle rend
    wrap_predicate(fidelite:corriger_voisinage(A0, A), od, _, ( A = A0, user:od_noter(voisinage, A0, A) )),
    wrap_predicate(fidelite:corriger_voisinage(B0, _, B), od, _, ( B = B0, user:od_noter(voisinage, B0, B) )),
    wrap_predicate(fidelite:corriger_lot2(C0, C), od, _, ( C = C0, user:od_noter(lot2, C0, C) )),
    wrap_predicate(fidelite:corriger_lot3(D0, D), od, _, ( D = D0, user:od_noter(lot3, D0, D) )),
    wrap_predicate(requetes_iconclass:corriger_coordination(E0, _, E), od, W5, ( W5, user:od_noter(coordination, E0, E) )),
    wrap_predicate(fidelite:corriger_complements(G0, G), od, _, ( user:doublure_fcr(G0, G), user:od_noter(fcr, G0, G) )),
    wrap_predicate(designation_relationnelle:ajouter_branches(N6, _, H0, H), od, _, user:doublure_ajouter_branches(N6, H0, H)),
    wrap_predicate(designation_relationnelle:corriger_designation_relationnelle(I0, I), od, W7,
                   ( W7, user:od_noter(designation, I0, I) )),
    wrap_predicate(renforcement:controler_compilations(J), od, W8, ( user:od_noter(controle, J, J), W8 )).

retirer_les_doublures :-
    forall(member(P, [ oedipamaas:charger_base/1, requetes_iconclass:controler_morphologie/0, requetes_iconclass:compiler/3,
                       requetes_iconclass:compiler_sans_coordination/4, arbre:parent/2, arbre:enfants/2, arbre:ancetre/2,
                       fidelite:registre_absent_declare/0, fidelite:atomes_sans_position/2, fidelite:atomes_sans_preposition/2,
                       empreinte_code:controler_coordination_du_produit/2, empreinte_code:ecrire_empreinte_du_programme/4,
                       fidelite:corriger_voisinage/2, fidelite:corriger_voisinage/3, fidelite:corriger_lot2/2, fidelite:corriger_lot3/2,
                       requetes_iconclass:corriger_coordination/3, fidelite:corriger_complements/2,
                       designation_relationnelle:ajouter_branches/4, designation_relationnelle:corriger_designation_relationnelle/2,
                       renforcement:controler_compilations/1 ]),
           ignore(unwrap_predicate(P, od))).

% ================================================================================================================================
% L'ordre, lu dans la trace (P2, P3)
% ================================================================================================================================

% violations_d_ordre(+Trace, +Coordination, -Vs) : Trace = liste de trace(Etape, Entree, Sortie) dans l'ordre des retours ; Coordination = avec |
% sans (compiler_tout.pl n'appelle corriger_coordination/3 que sous l'option)
violations_d_ordre(Trace, Coordination, Vs) :- findall(V, violation(Trace, Coordination, V), Vs).

etapes(Trace, E, Is) :- findall(I, nth1(I, Trace, trace(E, _, _)), Is).

violation(T, _, nombre_d_appels(E, N)) :- member(E, [fcr, designation, controle]), etapes(T, E, Is), length(Is, N), N =\= 1.
violation(T, avec, coordination_absente) :- etapes(T, coordination, []).
violation(T, _, apres_la_designation(E)) :-
    etapes(T, designation, [ID]), member(E, [voisinage, lot2, lot3, coordination, fcr]), etapes(T, E, Is), member(I, Is), I > ID.
violation(T, _, controle_avant_la_designation) :- etapes(T, designation, [ID]), etapes(T, controle, [IC]), IC < ID.
violation(T, _, la_designation_ne_recoit_pas_la_sortie_de_fcr) :-
    memberchk(trace(designation, E, _), T), memberchk(trace(fcr, _, S), T), \+ E =@= S.
violation(T, _, le_controle_ne_recoit_pas_la_liste_finale) :-
    memberchk(trace(controle, C, _), T), memberchk(trace(designation, _, S), T), \+ C =@= S.
violation(T, _, la_designation_change_autre_chose_que_la_suffisante(N-L)) :-           % P1, sur la liste réelle de la chaîne
    memberchk(trace(designation, E, S), T), ligne_changee(E, S, N-L).
violation(T, _, branche_vue_par(E)) :-
    member(trace(E, Entree, _), T), E \== controle, a_une_branche(Entree).

ligne_changee(E, S, N-L) :-
    (   \+ same_length(E, S) -> N-L = longueur-differente
    ;   nth1(I, E, compilation(N, L, T, Su, Ne, St, Rs, Fa)), nth1(I, S, C),
        \+ ( C = compilation(N1, L1, T1, Su1, Ne1, St1, Rs1, Fa1), sans_branches(Su1, Su2),
             compilation(N1, L1, T1, Su2, Ne1, St1, Rs1, Fa1) =@= compilation(N, L, T, Su, Ne, St, Rs, Fa) )
    ).

% ================================================================================================================================
% Les deux chemins
% ================================================================================================================================

racine(R) :- od_dossier(D), atom_concat(D, '/../..', R0), absolute_file_name(R0, R).

avec_dossier(D, But) :-
    tmp_file(od, D), make_directory(D),
    setup_call_cleanup(true, once(But), delete_directory_and_contents(D)).

ecrire_fichier(D, Nom, Termes) :-
    directory_file_path(D, Nom, F),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
        ( format(S, ":- encoding(utf8).~n", []), forall(member(T, Termes), ( write_canonical(S, T), format(S, ".~n", []) )) ),
        close(S)).

lire_termes(F, Ts) :- setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_flux(S, Ts), close(S)).
lire_flux(S, Ts) :-
    read_term(S, T, []),
    (   T == end_of_file -> Ts = [] ; T = (:- _) -> lire_flux(S, Ts) ; Ts = [T|R], lire_flux(S, R) ).

% compiler_tout(+Option, +Branches, +Lignes, -r(Code, Erreur, Ecrites, Trace)) : le programme réel, précédé des doublures de ce fichier.
% Lignes = liste de N-L ; Option = avec | sans (--coordination-classes) ; Branches = avec | sans (le producteur de la branche) ; Ecrites : les
% lignes de requetes_index.pl, en compilation/8 (absent si le fichier n'est pas écrit)
compiler_tout(Option, Branches, Lignes, r(Code, Err, Ecrites, Trace)) :-
    avec_dossier(D, (
        findall(partie(N, L, 1, propre, essai, [], []), member(N-L, Lignes), Ps),
        ecrire_fichier(D, 'libelles_lus.pl', [(:- module(libelles_lus, [partie/7]))|Ps]),
        ecrire_fichier(D, 'ressources.pl', []), ecrire_fichier(D, 'definitions_index.pl', []),
        directory_file_path(D, 'ressources.pl', Res), qcompile(Res),
        od_dossier(Dt), directory_file_path(Dt, 'test_ordre_designation_fcr.pl', Ici),
        directory_file_path(D, 'trace.pl', FTrace),
        ( Branches == sans -> Sans = [(:- assertz(od_sans_branche))] ; Sans = [] ),
        ecrire_fichier(D, 'doublures.pl',
                       [ (:- create_prolog_flag(od_fichier_trace, FTrace, [type(atom)])), (:- ensure_loaded(Ici)),
                         (:- installer_les_doublures) | Sans ]),
        directory_file_path(D, 'doublures.pl', Doublures),
        directory_file_path(D, 'erreur.txt', FErr),
        ( Option == avec -> Opts = ['--sans-registre', '--coordination-classes'] ; Opts = ['--sans-registre'] ),
        racine(Racine), directory_file_path(Racine, 'outils/requetes/compiler_tout.pl', Prog),
        setup_call_cleanup(
            open(FErr, write, SE, [encoding(utf8)]),
            ( process_create(path(swipl), [Doublures, Prog, '--', D|Opts],
                             [stdin(null), stdout(null), stderr(stream(SE)), process(P), environment(['LANG'='C.UTF-8'])]),
              process_wait(P, Statut, []) ),
            close(SE)),
        ( Statut = exit(Code) -> true ; Code = Statut ),
        read_file_to_string(FErr, Err, [encoding(utf8)]),
        directory_file_path(D, 'requetes_index.pl', Index),
        (   exists_file(Index)
        ->  lire_termes(Index, Ts),
            findall(compilation(N, L, T, S, Ne, St, Rs, Fa), member(requete_compilee(N, L, T, S, Ne, St, Rs, Fa), Ts), Ecrites)
        ;   Ecrites = absent ),
        ( exists_file(FTrace) -> lire_termes(FTrace, Trace) ; Trace = [] ) )),
    ( Code == 0 -> true ; format(user_error, "~s~n", [Err]) ),
    assertion(Code == 0), assertion(Ecrites \== absent).

% avec_voisins(+Option, +Branches, +Lignes, -Resultats) : compiler_avec_voisins/3 sur chaque ligne ; les sœurs sont toutes les notations du lot.
% Resultats = liste de r(Compilation, Trace)
avec_voisins(Option, Branches, Lignes, Resultats) :-
    setup_call_cleanup(poser(Option, Branches, Lignes), maplist(une_ligne_avec_voisins, Lignes, Resultats), oter(Lignes)).
une_ligne_avec_voisins(N-L, r(C, Trace)) :-
    retractall(od_trace(_, _, _)),
    requetes_iconclass:compiler_avec_voisins(N, L, C),
    findall(trace(E, I, S), od_trace(E, I, S), Trace).

poser(Option, Branches, Lignes) :-
    ( Option == avec -> coordination_classes:activer_coordination_classes ; set_prolog_flag(oedipamaas_coordination_classes, false) ),
    ( Branches == sans -> assertz(od_sans_branche) ; true ),
    pairs_keys(Lignes, Ns0), sort(Ns0, Ns), assertz(od_soeurs(Ns)),
    forall(member(N-L, Lignes), assertz(libelles_lus:partie(N, L, 1, propre, essai, [], []))),
    installer_les_doublures.
oter(Lignes) :-
    retirer_les_doublures,
    forall(member(N-L, Lignes), retractall(libelles_lus:partie(N, L, _, _, _, _, _))),
    retractall(od_trace(_, _, _)), retractall(od_soeurs(_)), retractall(od_sans_branche),
    set_prolog_flag(oedipamaas_coordination_classes, false),
    retractall(renforcement:regle_de_renforcement(coordination_de_classe, _, _)).

% les écarts entre les lignes rendues ou écrites et les attendus de la spécification (les quatre champs que P1 nomme, et la suffisante)
% Au plus trois écarts sont rendus : un exemple minimal suffit à lire l'échec
ecarts(Option, Lignes, Obtenues, Ecarts) :-
    findall(N-L-attendu(A)-obtenu(Os),
            (   member(N-L, Lignes), attendu(Option, N, L, A),
                findall(C, ( member(C0, Obtenues), C0 = compilation(N, L, T, S, Ne, St, Rs, _),
                             C = compilation(N, L, T, S, Ne, St, Rs, famille_libre) ), Os),
                \+ ( Os = [O], O =@= A ) ),
            Tous),
    length(Tous, K), K1 is min(3, K), length(Ecarts, K1), append(Ecarts, _, Tous).

% P4 et P1, en relation : les lignes avec le producteur de branche, et les mêmes sans lui
memes_verdicts(Avec, Sans) :-
    assertion(Avec \== []), assertion(a_une_branche(Avec)), assertion(\+ a_une_branche(Sans)),
    findall(S0, ( member(compilation(N, L, T, S, Ne, St, Rs, Fa), Avec), sans_branches(S, S1),
                  S0 = compilation(N, L, T, S1, Ne, St, Rs, Fa) ), Depouillees),
    msort_compilations(Depouillees, A), msort_compilations(Sans, B),
    assertion(A =@= B).
msort_compilations(Cs, T) :-
    map_list_to_pairs([C, K]>>( C = compilation(N, L, _, _, _, _, _, _), K = N-L ), Cs, Ps), keysort(Ps, Qs), pairs_values(Qs, T).

tous_les_profils(Lignes) :-
    findall(N-en, ( member(S, [c, p, n]), member(C, [a, r, q, b]), member(F, [f, g, v, e]), member(B, [b, s]),
                    atomic_list_concat([r, S, C, F, B, '1'], '.', N) ), Lignes).

lignes_au_hasard(Graine, Lignes) :-
    set_random(seed(Graine)),
    random_between(8, 32, Nb), numlist(1, Nb, Ks),
    maplist([K, N-L]>>( random_member(S, [c, c, c, p, n]), random_member(C, [a, a, r, q, b]), random_member(F, [f, f, g, v, e]),
                        random_member(B, [b, b, s]), atomic_list_concat([r, S, C, F, B, K], '.', N), random_member(L, [en, fr]) ),
            Ks, Lignes0),
    % au moins une ligne à branche où FCR trouve un reste : le tirage n'est jamais sans objet
    Lignes = ['r.c.r.f.b.0'-en|Lignes0].

graine_variable(G) :-
    (   getenv('OEDIPAMAAS_GRAINE', T), atom_number(T, G0), integer(G0) -> G = G0
    ;   get_time(Now), G is truncate(Now * 1000) mod 1000000000 ).
graines(Gs) :- graine_variable(G), Gs = [20261231, G].

% ================================================================================================================================
% P1 : l'étape seule
% ================================================================================================================================

avec_producteur(But) :-
    setup_call_cleanup(
        wrap_predicate(designation_relationnelle:ajouter_branches(N, _, F0, F), od_p1, _, user:doublure_ajouter_branches(N, F0, F)),
        once(But),
        unwrap_predicate(designation_relationnelle:ajouter_branches/4, od_p1)).

% P1 sur des compilations : tout est gardé sauf la suffisante, qui ne change que par des branches
verifier_p1(Cs0, Cs) :-
    avec_producteur(designation_relationnelle:corriger_designation_relationnelle(Cs0, Cs)),
    assertion(same_length(Cs0, Cs)),
    maplist(verifier_p1_ligne, Cs0, Cs).
verifier_p1_ligne(compilation(N, L, T, S0, Ne, St, Rs, Fa), C) :-
    assertion(C = compilation(_, _, _, _, _, _, _, _)),
    C = compilation(N1, L1, T1, S1, Ne1, St1, Rs1, Fa1),
    assertion(N1-L1-T1 == N-L-T),
    assertion(St1 == St),
    assertion(Rs1 =@= Rs),
    assertion(Ne1 =@= Ne),
    assertion(Fa1 =@= Fa),
    sans_branches(S1, S2),
    assertion(S2 =@= S0).

raison_au_hasard(R) :-
    random_member(R, [ complement_non_represente([rose]), detecteur_en_erreur(fcr, error(erreur, context(_, _))), detecteur_en_echec(fcr),
                       adjectif_perdu(vieux), renforcee(coordination_de_classe), portee_coordination_ambigue, exception(_),
                       defaut_de_ressource(x) ]).
formule_au_hasard(P, F) :-
    (   P > 0, maybe(0.5)
    ->  random_member(Op, [et, ou]), random_between(2, 3, K), length(Fs, K), P1 is P - 1,
        maplist(formule_au_hasard(P1), Fs), F =.. [Op, Fs]
    ;   random_member(F, [nom(v(x), [rose]), nom(v(y), ['X\'S SONS', rose]), type(v(x), rose), type(v(y), lily)])
    ).
compilation_au_hasard(K, compilation(N, L, classe, S, Ne, St, Rs, classe-union)) :-
    random_member(B, [b, b, s]), atomic_list_concat([r, c, a, g, B, K], '.', N), random_member(L, [en, fr]),
    random_member(St, [compilee, partielle, non_prise_en_charge, invalide]),
    random_between(0, 3, Nr), length(Rs, Nr), maplist(raison_au_hasard, Rs),
    ( maybe(0.15) -> S = aucune ; formule_au_hasard(2, F1), S = requete(N, F1) ),
    ( maybe(0.15) -> Ne = aucune ; formule_au_hasard(1, F2), Ne = requete(N, F2) ).

:- begin_tests(ordre_designation_etape).

% positif : la branche est ajoutée à la suffisante (§ 2), le reste est intact ; la nécessaire, qui porte le même atome nom, ne la gagne pas
test(la_suffisante_gagne_la_branche_et_rien_d_autre) :-
    f_union(F), C0 = compilation('r.c.a.g.b.1', en, classe, requete(a, F), requete(a, F), compilee, [], classe-union),
    verifier_p1([C0], [C]), C = compilation(_, _, _, requete(_, S), _, _, _, _),
    assertion(a_une_branche(S)).
% positif (le cas du contrat) : une ligne dégradée en partielle par FCR ou par un examen impossible gagne la branche et reste partielle
test(une_ligne_degradee_reste_partielle,
     [forall(member(Rs, [[complement_non_represente([rose])], [detecteur_en_erreur(fcr, error(erreur, context(_, _)))],
                         [detecteur_en_echec(fcr)], [detecteur_en_erreur(c15, resource)]]))]) :-
    f_union(F), C0 = compilation('r.c.a.g.b.1', fr, classe, requete(a, F), requete(a, F), partielle, Rs, classe-union),
    verifier_p1([C0], [C]), C = compilation(_, _, _, requete(_, S), _, St, Rs1, _),
    assertion(a_une_branche(S)), assertion(St == partielle), assertion(Rs1 =@= Rs).
% négatif : une notation sans nom relationnel ne change en rien
test(sans_nom_relationnel_rien_ne_change) :-
    f_union(F), C0 = compilation('r.c.a.g.s.1', en, classe, requete(a, F), requete(a, F), compilee, [x], classe-union),
    verifier_p1([C0], [C]), assertion(C =@= C0).
% limites : liste vide ; suffisante absente ; suffisante sans atome nom ; lignes hors champ (la spécification ne dit pas si elles gagnent une branche)
test(liste_vide) :- verifier_p1([], Cs), assertion(Cs == []).
test(limites_sans_requete_ou_sans_nom) :-
    Cs0 = [ compilation('r.n.a.g.b.1', en, classe, aucune, aucune, non_prise_en_charge, [pas_de_lecture], classe-aucune),
            compilation('r.c.a.g.b.2', en, classe, requete(a, type(v(x), rose)), aucune, compilee, [], classe-union),
            compilation('r.c.a.g.b.3', en, inconnu, aucune, aucune, invalide, [echec], aucune) ],
    verifier_p1(Cs0, Cs), assertion(Cs =@= Cs0).
test(limites_lignes_hors_champ_gardent_statut_raisons_necessaire,
     [forall(member(St, [non_prise_en_charge, invalide]))]) :-
    f_union(F),
    verifier_p1([compilation('r.c.a.g.b.1', en, classe, requete(a, F), requete(a, F), St, [detecteur_en_echec(fcr)], classe-union)], _).
test(propriete_a_graines, [forall((graines(Gs), member(G, Gs)))]) :-
    format(user_error, "graine (désignation, étape seule) : ~w~n", [G]),
    set_random(seed(G)),
    forall(between(1, 100, _),
           ( random_between(0, 8, Nb), numlist(1, Nb, Ks0) -> maplist(compilation_au_hasard, Ks0, Cs0), verifier_p1(Cs0, _)
           ; verifier_p1([], _) )).

:- end_tests(ordre_designation_etape).

% ================================================================================================================================
% Témoins : la doublure de FCR et le détecteur d'ordre voient le défaut cherché (sans eux, des listes vides ne prouveraient rien)
% ================================================================================================================================

:- begin_tests(ordre_designation_temoins).

test(la_doublure_de_fcr_distingue_la_suffisante_a_branche) :-
    f_union(F), poser_branches(F, Fb),
    C = compilation('r.c.a.f.b.1', en, classe, requete(a, F), aucune, compilee, [], x),
    Cb = compilation('r.c.a.f.b.1', en, classe, requete(a, Fb), aucune, compilee, [], x),
    doublure_fcr([C], [compilation(_, _, _, _, _, St1, _, _)]), assertion(St1 == partielle),
    doublure_fcr([Cb], [compilation(_, _, _, _, _, St2, _, _)]), assertion(St2 == compilee).
test(la_forme_de_la_branche_des_doublures_est_bien_formee) :-
    f_union(F), poser_branches(F, Fb), requetes:bien_formee(requete(a, Fb), Es), assertion(Es == []).
test(l_ordre_attendu_ne_donne_aucune_violation) :-
    trace_modele(T), violations_d_ordre(T, avec, Vs), assertion(Vs == []).
test(les_desordres_sont_vus, [forall(desordre(Nom, T, Attendue))]) :-
    violations_d_ordre(T, avec, Vs),
    ( memberchk(Attendue, Vs) -> true ; format(user_error, "~w : ~q~n", [Nom, Vs]) ),
    assertion(memberchk(Attendue, Vs)).

:- end_tests(ordre_designation_temoins).

% une trace d'ordre correct, et des traces fautives
trace_modele([ trace(voisinage, [a], [a]), trace(lot2, [a], [a]), trace(lot3, [a], [a]), trace(coordination, [a], [b]),
               trace(fcr, [b], [c]), trace(designation, [c], [d(relationnelle(p, r, x, []))]),
               trace(controle, [d(relationnelle(p, r, x, []))], [d(relationnelle(p, r, x, []))]) ]).
desordre(avant_fcr, T, apres_la_designation(fcr)) :-
    T = [trace(coordination, [a], [b]), trace(designation, [b], [c]), trace(fcr, [c], [d]), trace(controle, [d], [d])].
desordre(avant_coordination, T, apres_la_designation(coordination)) :-
    T = [trace(designation, [a], [b]), trace(coordination, [b], [c]), trace(fcr, [c], [d]), trace(controle, [d], [d])].
desordre(omise, T, nombre_d_appels(designation, 0)) :-
    T = [trace(coordination, [a], [b]), trace(fcr, [b], [c]), trace(controle, [c], [c])].
desordre(mauvaise_liste_controlee, T, le_controle_ne_recoit_pas_la_liste_finale) :-
    T = [trace(coordination, [a], [b]), trace(fcr, [b], [c]), trace(designation, [c], [d]), trace(controle, [c], [c])].
desordre(controle_avant, T, controle_avant_la_designation) :-
    T = [trace(coordination, [a], [b]), trace(fcr, [b], [c]), trace(controle, [c], [c]), trace(designation, [c], [d])].
desordre(branche_vue, T, branche_vue_par(fcr)) :-
    T = [trace(coordination, [a], [b]), trace(fcr, [relationnelle(p, r, x, [])], [c]), trace(designation, [c], [d]), trace(controle, [d], [d])].

% ================================================================================================================================
% compiler_tout.pl : P1 à P4
% ================================================================================================================================

verifier_compiler_tout(Option, Lignes) :-
    compiler_tout(Option, avec, Lignes, r(_, _, Ecrites, Trace)),
    violations_d_ordre(Trace, Option, Vs), assertion(Vs == []),                        % P2, P3
    ecarts(Option, Lignes, Ecrites, Ec), assertion(Ec == []),                          % P1, P4
    memberchk(trace(controle, Controlee, _), Trace),                                   % P2 : la liste contrôlée est la liste écrite
    msort_compilations(Controlee, A), msort_compilations(Ecrites, B), assertion(A =@= B).

:- begin_tests(ordre_designation_compiler_tout).

% positif : une ligne à branche que la coordination renforce et où FCR trouve un reste ; non renforcée aussi
test(la_branche_vient_apres_la_coordination_et_fcr) :-
    verifier_compiler_tout(avec, ['r.c.r.f.b.1'-en, 'r.c.a.f.b.2'-fr]).
% négatif : sans nom relationnel, aucune branche ; FCR juge comme sur main
test(sans_nom_relationnel_aucune_branche) :-
    verifier_compiler_tout(avec, ['r.c.r.f.s.1'-en, 'r.c.a.g.s.2'-fr]).
% limite : lignes dégradées par FCR, par un examen impossible (erreur, échec) ou par la coordination ; hors champ
test(les_lignes_degradees_ne_redeviennent_pas_compilees) :-
    verifier_compiler_tout(avec, ['r.c.a.v.b.1'-en, 'r.c.a.e.b.2'-fr, 'r.p.r.v.b.3'-en, 'r.c.q.g.b.4'-fr, 'r.c.b.f.b.5'-en,
                                  'r.n.r.f.b.6'-fr]).
test(table_complete_des_profils) :- tous_les_profils(L), verifier_compiler_tout(avec, L).
test(sans_l_option_de_coordination) :- tous_les_profils(L), verifier_compiler_tout(sans, L).
% P4 et P1 en relation : les mêmes lignes, avec et sans producteur de branche, ont mêmes statut, raisons, nécessaire et famille
test(meme_verdict_avec_et_sans_branche, [forall(member(Option, [avec, sans]))]) :-
    tous_les_profils(L),
    compiler_tout(Option, avec, L, r(_, _, A, _)), compiler_tout(Option, sans, L, r(_, _, S, _)),
    memes_verdicts(A, S).
test(propriete_a_graines, [forall((graines(Gs), member(G, Gs)))]) :-
    format(user_error, "graine (désignation, compiler_tout) : ~w~n", [G]),
    lignes_au_hasard(G, L), verifier_compiler_tout(avec, L), verifier_compiler_tout(sans, L).

:- end_tests(ordre_designation_compiler_tout).

% ================================================================================================================================
% compiler_avec_voisins/3 : P1 à P4
% ================================================================================================================================

verifier_avec_voisins(Option, Lignes) :-
    avec_voisins(Option, avec, Lignes, Rs),
    findall(N-L-V, ( nth1(I, Lignes, N-L), nth1(I, Rs, r(_, T)), violations_d_ordre(T, avec, V), V \== [] ), Vs),
    % corriger_coordination/3 est appelé par compiler_avec_voisins/3 avec ou sans l'option : l'ordre est exigé dans les deux cas
    assertion(Vs == []),                                                               % P2, P3
    findall(C, member(r(C, _), Rs), Cs), ecarts(Option, Lignes, Cs, Ec), assertion(Ec == []),     % P1, P4
    findall(N-L, ( nth1(I, Lignes, N-L), nth1(I, Rs, r(C, T)), memberchk(trace(controle, Ctl, _), T), \+ memberchk(C, Ctl) ), Hors),
    assertion(Hors == []).                                                             % P2 : la ligne rendue est dans la liste contrôlée

:- begin_tests(ordre_designation_avec_voisins).

test(la_branche_vient_apres_la_coordination_et_fcr) :-
    verifier_avec_voisins(avec, ['r.c.r.f.b.1'-en, 'r.c.a.f.b.2'-fr]).
test(sans_nom_relationnel_aucune_branche) :-
    verifier_avec_voisins(avec, ['r.c.r.f.s.1'-en, 'r.c.a.g.s.2'-fr]).
test(les_lignes_degradees_ne_redeviennent_pas_compilees) :-
    verifier_avec_voisins(avec, ['r.c.a.v.b.1'-en, 'r.c.a.e.b.2'-fr, 'r.p.r.v.b.3'-en, 'r.c.q.g.b.4'-fr, 'r.c.b.f.b.5'-en,
                                 'r.n.r.f.b.6'-fr]).
test(table_complete_des_profils) :- tous_les_profils(L), verifier_avec_voisins(avec, L).
test(sans_l_option_de_coordination) :- tous_les_profils(L), verifier_avec_voisins(sans, L).
test(meme_verdict_avec_et_sans_branche, [forall(member(Option, [avec, sans]))]) :-
    tous_les_profils(L),
    avec_voisins(Option, avec, L, RA), findall(C, member(r(C, _), RA), A),
    avec_voisins(Option, sans, L, RS), findall(C, member(r(C, _), RS), S),
    memes_verdicts(A, S).
test(propriete_a_graines, [forall((graines(Gs), member(G, Gs)))]) :-
    format(user_error, "graine (désignation, compiler_avec_voisins) : ~w~n", [G]),
    lignes_au_hasard(G, L), verifier_avec_voisins(avec, L), verifier_avec_voisins(sans, L).

:- end_tests(ordre_designation_avec_voisins).

% ================================================================================================================================
% La base intégrale : toutes les lignes à branche, face à la même ligne sans branche (P1, P3, P4)
% ================================================================================================================================

:- dynamic od_base/1, od_base_chargee/0.

base_de_la_designation(Base) :-
    getenv('OEDIPAMAAS_BASE', Base), Base \== '',
    directory_file_path(Base, 'requetes_index.pl', I), exists_file(I),
    directory_file_path(Base, 'requetes_index.code.empreinte', E), exists_file(E),
    read_file_to_string(E, Texte, [encoding(utf8)]), sub_string(Texte, _, _, _, "designation_relationnelle.pl"), !.
base_ou_saut :-
    (   base_de_la_designation(_) -> true
    ;   format(user_error, "test_ordre_designation_fcr : ordre_designation_base SAUTÉ (OEDIPAMAAS_BASE absente, ou base sans la désignation relationnelle)~n", []),
        fail ).

charger_la_base :-
    od_base_chargee, !.
charger_la_base :-
    base_de_la_designation(Base),
    % les groupes sans base ont posé et retiré des parties factices : la base est chargée après eux, en dernier
    oedipamaas:charger_base(Base),
    forall(member(F, ['/ressources.qlf', '/libelles_lus', '/definitions_index', '/requetes_index']),
           ( atom_concat(Base, F, Ch), load_files(Ch, []) )),
    directory_file_path(Base, 'requetes_index.code.empreinte', E),
    setup_call_cleanup(open(E, read, S, [encoding(utf8)]), read_term(S, code_produit(_, _, _, _, _, _, Ps), []), close(S)),
    ( memberchk(coordination_classes, Ps) -> coordination_classes:activer_coordination_classes ; true ),
    fidelite:charger_registre_de_la_base(Base),
    assertz(od_base(Base)), assertz(od_base_chargee).

lignes_a_branche(Ls) :-
    findall(compilation(N, L, T, S, Ne, St, Rs, Fa),
            ( requetes_index:requete_compilee(N, L, T, S, Ne, St, Rs, Fa), a_une_branche(S) ), Ls).

raison_de_fcr(complement_non_represente(_)).
raison_de_fcr(detecteur_en_erreur(fcr, _)).
raison_de_fcr(detecteur_en_echec(fcr)).

% le vrai FCR sur la ligne sans branche (statut compilee, sans raison : son verdict seul)
verdict_reel(compilation(N, L, T, S, Ne, _, _, Fa), Raisons) :-
    sans_branches(S, S0),
    fidelite:corriger_complements([compilation(N, L, T, S0, Ne, compilee, [], Fa)], [compilation(_, _, _, _, _, _, Raisons, _)]).

echantillon(Toutes, Graine, Tirees) :-
    ( getenv('OEDIPAMAAS_DESIGNATION_ECHANTILLON', V) -> true ; V = '24' ),
    (   V == tout -> Tirees = Toutes
    ;   atom_number(V, K), integer(K), K > 0, set_random(seed(Graine)), random_permutation(Toutes, P), length(P, Lg), K1 is min(K, Lg),
        length(Tirees, K1), append(Tirees, _, P) ).

% compiler_avec_voisins/3, l'étape réelle puis remplacée par l'identité
avec_et_sans_etape(N, L, Avec, Sans) :-
    requetes_iconclass:compiler_avec_voisins(N, L, Avec),
    setup_call_cleanup(
        wrap_predicate(designation_relationnelle:corriger_designation_relationnelle(I, O), od_base, _, O = I),
        requetes_iconclass:compiler_avec_voisins(N, L, Sans),
        unwrap_predicate(designation_relationnelle:corriger_designation_relationnelle/2, od_base)).

ecarts_de_la_chaine(Lignes, Ecarts) :-
    findall(N-L-avec(A)-sans(S),
            ( member(compilation(N, L, _, _, _, _, _, _), Lignes),
              avec_et_sans_etape(N, L, A, S),
              A = compilation(_, _, T, Su, Ne, St, Rs, Fa), sans_branches(Su, Su0),
              \+ ( compilation(N, L, T, Su0, Ne, St, Rs, Fa) =@= S, \+ a_une_branche(S) ) ),
            Ecarts).

:- begin_tests(ordre_designation_base, [condition(base_ou_saut)]).

% P1, P3 : dans l'index, la branche n'est que dans la suffisante ; la base en a (sinon les tests suivants ne prouveraient rien)
test(la_branche_n_est_que_dans_la_suffisante, [setup(charger_la_base)]) :-
    lignes_a_branche(Ls), length(Ls, Nb), format(user_error, "base : ~d lignes à branche~n", [Nb]), assertion(Nb > 0),
    findall(N-L, ( member(compilation(N, L, _, _, Ne, _, _, _), Ls), a_une_branche(Ne) ), DansNec), assertion(DansNec == []),
    findall(N-L, ( member(compilation(N, L, _, S, _, _, _, _), Ls), sans_branches(S, S0), a_une_branche(S0) ), Restes), assertion(Restes == []).
% P4 : chaque ligne à branche de l'index porte le verdict que le vrai FCR rend sur sa suffisante sans branche, et un reste la rend partielle
test(chaque_ligne_a_branche_porte_le_verdict_de_fcr_sans_branche, [setup(charger_la_base)]) :-
    lignes_a_branche(Ls), assertion(Ls \== []),
    findall(N-L-St-index(Ecrit)-fcr(Verdict),
            ( member(C, Ls), C = compilation(N, L, _, _, _, St, Rs, _),
              include(raison_de_fcr, Rs, Ecrit), verdict_reel(C, Verdict),
              \+ ( Ecrit =@= Verdict, ( Verdict == [] -> true ; St == partielle ) ) ),
            Ecarts),
    aggregate_all(count, ( member(C, Ls), verdict_reel(C, V), V \== [] ), NV),
    format(user_error, "base : ~d lignes à branche où FCR trouve un reste~n", [NV]),
    assertion(Ecarts == []).
% P1, P4 : la chaîne avec et sans l'étape (graine fixée, puis graine variable)
test(la_chaine_avec_et_sans_l_etape, [setup(charger_la_base), forall((graines(Gs), member(G, Gs)))]) :-
    format(user_error, "graine (désignation, base) : ~w~n", [G]),
    lignes_a_branche(Ls), echantillon(Ls, G, Tirees), assertion(Tirees \== []),
    ecarts_de_la_chaine(Tirees, Ecarts),
    length(Tirees, Nt), format(user_error, "base : ~d lignes comparées avec et sans l'étape~n", [Nt]),
    assertion(Ecarts == []).

:- end_tests(ordre_designation_base).
