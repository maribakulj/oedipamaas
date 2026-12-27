/*  P3 v0.3 : le compilateur des libellés, sur des faits écrits à la main (ce que le lecteur d'un libellé produit), sans
    base Iconclass. Attendus écrits d'après la spécification seule : SPEC_P3_v03.md § 4.3 (le jumeau), § 4.4 (les
    jumeaux sont invisibles pour les détecteurs), § 4.5 (couvert/2), § 5.4 (corollaire I-L1'), § 5.7 (T6), § 6.4
    (H1 à H5), § 9.1 (I-L1' (L-a)), § 9.2 (I-D1') ; SPEC_P3_v02.md § 8 (condition/4, lien/3).

    Hypothèses d'interface, à confirmer (la spécification nomme ces prédicats sans fixer leur forme) :
      - les jumeaux figurent dans les conditions rendues par graphe_requete/4 (§ 4.4 cite graphe_requete/5) ;
      - les corrections sur l'ensemble (C9) reçoivent la suffisante avec ses jumeaux et ne les lisent pas (§ 4.4).
    Une implémentation qui ajoute les jumeaux plus loin doit faire revoir ces tests par le testeur, non les affaiblir.

    Lancer :  cd tests/plunit && LANG=C.UTF-8 swipl -g run_tests -t halt test_p3v3_compilateur.pl  */
:- use_module(p3v3_commun).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- if(\+ faux).
:- use_module('../../oedipamaas/socle/fidelite', []).
% C8 lit l'arbre Iconclass : une base factice vide (aucun parent), comme dans test_defauts_ressource.pl ; C8 n'ajoute rien
:- dynamic iconclass:enfant/3, iconclass:n/1, iconclass:libelle/3, iconclass:mot_cle/3.
:- endif.

% =================================================================================================================
% § 6.4, H1 et H2 : l'héritage de la personne
% =================================================================================================================

:- begin_tests(p3v3_heritage).

% H1 : la personne ajoutée en v(personne) (cas H3) reste non liée, même si le complément relie tout le reste
test(h1_personne_ajoutee_non_liee, [true(Rs == [personne_heritee_non_liee])]) :-
    Cs0 = [type(v(a), ville), evenement(v(e), parler), role(v(e), agent, v(b)), type(v(b), homme),
           complement(v(e), 'à', v(a))],
    append(Cs0, [nom(v(personne), ['CYRUS'])], Cs1),
    liens_apres_heritage(Cs0, Cs1, Rs).
% H2 : la personne en nom(X, [K]) (cas H1), l'alternative rendue connexe par le complément : aucune raison
h2(Cs0, Cs1) :-
    Cs0 = [nom(v(b), ['CYRUS']), evenement(v(e), parler), role(v(e), agent, v(b)), type(v(a), ville),
           complement(v(e), 'à', v(a))],
    Cs1 = [nom(v(b), ['CYR', 'CYRUS']), evenement(v(e), parler), role(v(e), agent, v(b)), type(v(a), ville),
           complement(v(e), 'à', v(a))].
test(h2_complement_relie, [true(Rs == [])]) :- h2(Cs0, Cs1), liens_apres_heritage(Cs0, Cs1, Rs).
% négatif : sans le complément, la raison reste
test(h2_sans_complement, [true(Rs == [personne_heritee_non_liee])]) :-
    h2(A0, A1), exclude([C]>>( C = complement(_, _, _) ), A0, Cs0),
    exclude([C]>>( C = complement(_, _, _) ), A1, Cs1), liens_apres_heritage(Cs0, Cs1, Rs).
% limite : rien n'est hérité (Cs0 == Cs1) : aucune raison
test(h2_sans_heritage, [true(Rs == [])]) :- h2(Cs0, _), liens_apres_heritage(Cs0, Cs0, Rs).

:- end_tests(p3v3_heritage).

% =================================================================================================================
% La requête d'un libellé : condition/4, connexité, jumeaux, raisons
% =================================================================================================================

% « Dieu parle à Cyrus » : v1 parler, agent e1 ; complement(v1, à, e2)
libelle(Extra, Fs) :-
    append([entite(e1, dieu, p_1), entite(e2, ville, p_1), evenement(v1, parler, p_1), role(v1, agent, e1),
            complement(v1, 'à', e2)], Extra, L), graphe(L, Fs).

req(Fs, Cs, Rs) :- graphe_requete(Fs, Cs0, Rs), msort(Cs0, Cs).

jumeaux(Fs, Cs, J) :-
    findall(role(v(V), R, v(E)), ( member(role(v(V), R, v(E)), Cs), \+ memberchk(role(V, R, E), Fs) ), J0),
    msort(J0, J).

sans_ajouts(Fs, Cs, Cs1) :-
    jumeaux(Fs, Cs, J), exclude([C]>>( C = complement(_, _, _) ), Cs, Cs0), subtract(Cs0, J, Cs1).

sans_p3(Fs, Fs0) :-
    exclude([F]>>( F = complement(_, _, _) ; F = choix(_, _, _) ; F = fait_en(_, _) ; F = exclu(_, _) ), Fs, Fs0).

:- begin_tests(p3v3_libelle).

test(condition_complement) :-
    libelle([], Fs), req(Fs, Cs, _), assertion(memberchk(complement(v(v1), 'à', v(e2)), Cs)).
% v0.2 § 8 : un complément dont le participant n'est pas une entité de la portée n'est pas traduit : ici, la connexité
test(connexe_par_le_complement, [true(NL == [])]) :-
    libelle([], Fs), req(Fs, _, Rs), findall(X, member(non_lie(X), Rs), NL).
test(non_lie_sans_complement, [true(NL \== [])]) :-
    libelle([], Fs0), sans_p3(Fs0, Fs), req(Fs, _, Rs), findall(X, member(non_lie(X), Rs), NL).

% H3 : rôle décidé -> jumeau, à côté du complément (D-R3 (a))
test(h3_decide_sans_choix) :-
    decide(v1, 'à', e2, destinataire, D), libelle([D], Fs), req(Fs, Cs, Rs), jumeaux(Fs, Cs, J),
    assertion(J == [role(v(v1), destinataire, v(e2))]),
    assertion(memberchk(complement(v(v1), 'à', v(e2)), Cs)),
    assertion(\+ memberchk(role_non_decide(_), Rs)).
test(h3_decide_par_exclusion) :-
    lam(1, v1, 'à', e2, [destination, lieu], L), exclure(1, lieu, X), libelle([X|L], Fs), req(Fs, Cs, Rs),
    jumeaux(Fs, Cs, J), assertion(J == [role(v(v1), destination, v(e2))]),
    assertion(\+ memberchk(role_non_decide(_), Rs)).
% H3 : non décidé -> aucun atome de rôle, la raison, et la suffisante de la v0.2
test(h3_non_decide, [forall(member(Vals, [[destinataire, lieu], [destinataire, bot], [bot]]))]) :-
    lam(1, v1, 'à', e2, Vals, L), libelle(L, Fs), req(Fs, Cs, Rs), jumeaux(Fs, Cs, J), assertion(J == []),
    s(1, S), assertion(memberchk(role_non_decide(S), Rs)),
    exclude([F]>>( F = choix(_, _, _) ; F = fait_en(_, _) ), Fs, Fs2), req(Fs2, Cs2, _), assertion(Cs == Cs2).

% H4 : les détecteurs ne voient pas les jumeaux : un événement qui n'a qu'un complément (et son jumeau) reste sans
% participant
sans_participant(Extra, Vs) :-
    graphe([entite(e2, ville, p_1), evenement(v1, parler, p_1), complement(v1, 'à', e2)|Extra], Fs),
    req(Fs, _, Rs), findall(V, member(evenement_sans_participant(V), Rs), Vs).
test(h4_evenement_sans_participant, [true(A-B == [v1]-[v1])]) :-
    decide(v1, 'à', e2, destinataire, D), sans_participant([], A), sans_participant([D], B).

% H5 : couvert/2 ignore le nom de rôle de role/3 et la préposition de complement/3
test(h5_nom_de_role, [forall(member(R, [instrument, destinataire, destination, source, sujet]))]) :-
    assertion(\+ couvert([role(v(e), R, v(x))], R)).
test(h5_preposition, [forall(member(L, [derriere, to, 'à']))]) :-
    assertion(\+ couvert([complement(v(e), L, v(x))], L)).
% limite : le même mot porté par un autre atome reste couvert ; la préposition d'une relation (inchangée)
test(h5_couvert_par_un_type, [true]) :-
    assertion(couvert([role(v(e), instrument, v(x)), type(v(x), instrument)], instrument)).
test(h5_relation_inchangee, [true]) :- assertion(couvert([relation(v(x), of, v(y))], of)).
test(h5_evenement_inchange, [true]) :- assertion(couvert([evenement(v(e), parler)], parler)).

% I-L1' par l'inclusion : la nouvelle suffisante implique l'ancienne (§ 5.4, corollaire)
test(il1_inclusion, [true(V == oui)]) :-
    decide(v1, 'à', e2, destinataire, D), libelle([D], Fs), req(Fs, Cs, _), sans_ajouts(Fs, Cs, Cs0),
    once(inclus(requete(n, et(Cs)), requete(a, et(Cs0)), V)).

% I-L1' (L-a), I-D1' (D1) et T6 sur des libellés tirés au hasard (graine fixe et OEDIPAMAAS_GRAINE_P3)
test(generatif, [forall(graine_c(Gr)), true(Fautifs == [])]) :-
    set_random(seed(Gr)), numlist(1, 300, Is),
    findall(I-E, ( member(I, Is), libelle_tire(Fs), controle_libelle(Fs, E), E \== ok ), Fautifs0),
    ( Fautifs0 = [I1-E1|_] -> format(user_error, "~ngraine ~w, cas ~d : ~q~n", [Gr, I1, E1]) ; true ),
    Fautifs = Fautifs0.

:- end_tests(p3v3_libelle).

graine_c(20261227).
graine_c(G) :- ( getenv('OEDIPAMAAS_GRAINE_P3', A), atom_number(A, G), integer(G) -> true ; G = 1 ).

hasard(P) :- X is random_float, X < P.

libelle_tire(Fs) :-
    Ents = [entite(e1, homme, p_1), entite(e2, ville, p_1), entite(e3, roi, p_1), entite(e4, arbre, p_1)],
    random_between(1, 2, NV), numlist(1, NV, Ks),
    maplist(ev_tire, Ks, Ls), append(Ls, EvFs),
    findall(C, member(C, EvFs), _),
    include([F]>>( F = complement(_, _, _) ), EvFs, Cs0), sort(Cs0, Comps),
    exclude([F]>>( F = complement(_, _, _) ), EvFs, Autres),
    lectures_tirees(Comps, 1, Lam),
    append([Ents, Autres, Comps, Lam], L), graphe(L, Fs).
ev_tire(K, [evenement(V, P, p_1)|R]) :-
    atomic_concat(v, K, V), random_member(P, [parler, donner, marcher]),
    ( hasard(0.6) -> R1 = [role(V, agent, e1)] ; R1 = [] ),
    random_member(NC, [0, 1, 1, 2]), length(Cs, NC),
    maplist({V}/[C]>>( random_member(Pr, ['à', vers, avec]), random_member(E, [e2, e3, e4]), C = complement(V, Pr, E) ), Cs),
    append(R1, Cs, R).
lectures_tirees([], _, []).
lectures_tirees([complement(V, L, E)|Cs], N, T) :-
    X is random_float,
    (   X < 0.25 -> Ti = [], N1 = N
    ;   X < 0.45 -> random_member(R, [destinataire, lieu, destination]),
        Ti = [fait_en([], role_de_complement(V, L, E, R))], N1 = N
    ;   random_member(Vals, [[destinataire, lieu], [destination, bot], [lieu], [instrument, accompagnement]]),
        lam(N, V, L, E, Vals, T0),
        ( Vals = [R1, _], R1 \== bot, hasard(0.4) -> exclure(N, R1, X1), Ti = [X1|T0] ; Ti = T0 ),
        N1 is N + 1
    ),
    lectures_tirees(Cs, N1, T1), append(Ti, T1, T).

% les faits décidés (§ 2.2) et les sites non décidés, calculés par énumération
decides_attendus(Fs, D) :-
    findall(role(v(V), R, v(E)), ( member(fait_en(C, role_de_complement(V, _, E, R)), Fs), decide_dans(Fs, C, R) ), D0),
    sort(D0, D).
decide_dans(_, [], _) :- !.
decide_dans(Fs, [S=role(R)], R) :- dom(Fs, S, [role(R)]).
dom(Fs, S, D) :- memberchk(choix(S, _, Vs), Fs), exclude({Fs, S}/[V]>>memberchk(exclu([S=V], _), Fs), Vs, D).

controle_libelle(Fs, E) :-
    req(Fs, Cs, Rs), sans_p3(Fs, Fs0), req(Fs0, Cs0, _), sans_ajouts(Fs, Cs, CsR), msort(CsR, CsS),
    exclude([F]>>( F = choix(_, _, _) ; F = fait_en(_, _) ; F = exclu(_, _) ), Fs, Fs2), req(Fs2, _, Rs2),
    jumeaux(Fs, Cs, J0), sort(J0, J), decides_attendus(Fs, D),
    findall(S, ( member(choix(S, _, _), Fs), \+ ( member(fait_en(C, role_de_complement(_, _, _, R)), Fs),
                                                 C = [S=_], decide_dans(Fs, C, R) ) ), ND0), sort(ND0, ND),
    findall(S, member(role_non_decide(S), Rs), RND0), sort(RND0, RND),
    exclude([R]>>( R = role_non_decide(_) ), Rs, Autres),
    exclude([R]>>( R = role_non_decide(_) ), Rs2, Autres2),
    (   CsS \== Cs0 -> E = l_a(CsS, Cs0)
    ;   J \== D -> E = jumeaux(J, D)
    ;   RND \== ND -> E = role_non_decide(RND, ND)
    ;   Autres \== Autres2 -> E = raisons(Autres, Autres2)
    ;   E = ok ).

% =================================================================================================================
% § 4.4 : C9 (divergence des deux langues) ne lit pas les jumeaux
% =================================================================================================================

:- begin_tests(p3v3_c9, [condition(\+ faux)]).

raisons_c9(Fr, En, R) :-
    Cs = [compilation('11D3112', fr, scene, requete('11D3112', Fr), aucune, compilee, [], f),
          compilation('11D3112', en, scene, requete('11D3112', En), aucune, compilee, [], f)],
    fidelite:corriger_voisinage(Cs, Cs1),
    findall(L-Rs, member(compilation(_, L, _, _, _, _, Rs, _), Cs1), R).

% le français n'a jamais de rôle décidé (§ 4.1) : son jumeau anglais ne doit pas créer une divergence
test(jumeau_sans_divergence, [true(R == [fr-[], en-[]])]) :-
    raisons_c9(et([type(v(x), homme), evenement(v(e), apporter), complement(v(e), 'à', v(x))]),
               et([type(v(x), homme), evenement(v(e), bring), complement(v(e), to, v(x)), role(v(e), destination, v(x))]),
               R).
% témoin positif : C9 reste actif sur une vraie divergence (un rôle de G0 sans complément, d'un seul côté)
test(divergence_reelle_gardee) :-
    raisons_c9(et([type(v(x), homme), evenement(v(e), apporter)]),
               et([type(v(x), homme), evenement(v(e), bring), role(v(e), agent, v(x))]), R),
    assertion(member(en-[divergence_des_langues|_], R)).

:- end_tests(p3v3_c9).
