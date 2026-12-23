/*  La piste P2 (accélération du vérificateur, docs/mesures/OPTIMISATION_PISTES_2212.md, § 3 et § 4) ne change aucun verdict.

    1. Différentiel : le vérificateur courant contre la copie figée de celui d'avant (donnees_verificateur_p2/verificateur_ancien.pl),
       sur les preuves du moteur de référence et sur des preuves altérées (pas manquant, inclusion inversée, fait promu absent,
       autre mode, K⁻, négation ajoutée au graphe, K privé ou retourné d'une inclusion) : verdict et motifs identiques.
    2. Les prédicats changés, comparés directement sur des K tirés au sort (graine fixe), dont des K dont inclus/2 n'énumère rien
       quand son premier argument est libre (la forme du K historique).
    3. Les mémos : vides après chaque appel ; rien ne passe d'un contenu de K à l'autre ; la clé est complète (K, mode, faits
       promus, nœud). Chaque cas est aussi joué contre un vérificateur mutant, privé d'un élément, qui doit s'y tromper.
    4. Les suites de la revue : un appel imbriqué ne détruit pas le trie de l'englobant ; un pas cyclique donne les faits et le
       verdict d'avant ; aucun trie ne reste, appel interrompu compris ; le mode libre ou inconnu est refusé.

    Différentiel sur des documents réels (facultatif, les données sont hors dépôt) : OEDIPAMAAS_APPELS_VERIF = un dossier de
    fichiers *.appels (termes appel(K, Graphe, Requete, Langue, Preuve) écrits par fast_write/2) et OEDIPAMAAS_K_COMPILE = le K
    compilé qu'ils nomment. Sans elles, le groupe est sauté. Réglages : OEDIPAMAAS_PAS_ALTERATIONS (un appel sur N est altéré, 10
    par défaut), OEDIPAMAAS_NEGATIONS (graphes niés par appel altéré, 0 par défaut : l'ancien vérificateur y prend des dizaines de
    minutes par document). */
:- use_module('../../oedipamaas/socle/satisfaction_reference').
:- use_module('../../oedipamaas/socle/verificateur', []).
:- use_module('donnees_verificateur_p2/verificateur_ancien', []).
:- use_module('../../oedipamaas/socle/alias_refutes').
:- use_module('donnees_noyau04/verif_harnais').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(fastrw)).
:- encoding(utf8).

:- dynamic ici/1.
:- prolog_load_context(directory, D), assertz(ici(D)).

% --- la comparaison --------------------------------------------------------------------------------------------------

issue(M, K, G, Q, LQ, P, I) :-
    copy_term(t(K, G, Q, LQ, P), t(K1, G1, Q1, LQ1, P1)),
    (   catch(M:verifier(K1, G1, Q1, LQ1, P1, V), E, true)
    ->  ( nonvar(E) -> I = erreur(E) ; I = V )
    ;   I = echec
    ).

% compare(+Appel, +Origine, +Acc0, -Acc) : Acc = acc(Acceptees, Rejetees, Ecarts)
compare_appel(K, G, Q, LQ, P, Origine, acc(A0, R0, E0), acc(A, R, E)) :-
    must_be(atom, K), must_be(list, G), must_be(nonvar, Q), must_be(atom, LQ),   % un appel incomplet ne se compare pas
    issue(verificateur_ancien, K, G, Q, LQ, P, Va),
    issue(verificateur, K, G, Q, LQ, P, Vn),
    ( Va == accepte -> A is A0+1, R = R0 ; A = A0, R is R0+1 ),
    ( Va =@= Vn -> E = E0 ; E = [ecart(Origine, Va, Vn)|E0] ).

memos_vides :-
    \+ verificateur:fermeture_memo(_, _, _, _, _), \+ verificateur:pas_memo(_, _).

bilan(Titre, acc(A, R, E)) :-
    length(E, NE), format(user_error, "~n% P2 ~w : ~d acceptees, ~d rejetees, ~d ecarts~n", [Titre, A, R, NE]),
    ( E == [] -> true ; reverse(E, [E1|_]), format(user_error, "% premier ecart : ~q~n", [E1]) ).

% --- les altérations d'une preuve ------------------------------------------------------------------------------------

alteree(P, retirer_hypothese, preuve(I, V, R, S, J, Hs2)) :- P = preuve(I, V, R, S, J, Hs), select(_, Hs, Hs2).
alteree(P, fait_promu_absent, preuve(I, V, R, S, J, Hs2)) :-
    P = preuve(I, V, R, S, J, Hs), V = [_, _, _, langues(_, _)],
    sort([hyp(connaissance_non_attestee, connaissance(inclus(absent_a, absent_b), prov(essai), conditions(toutes, essai)))|Hs], Hs2).
alteree(P, pas_manquant, P2) :- sur_une_chaine(P, retirer_un, P2).
alteree(P, inclusion_inversee, P2) :- sur_une_chaine(P, inverser, P2).
alteree(P, appui_retire, preuve(I, V, R, S, J2, Hs)) :- P = preuve(I, V, R, S, J, Hs), select(_, J, J2), J2 \== [].
alteree(P, sigma, preuve(I, V, R, S2, J, Hs)) :-
    P = preuve(I, V, R, S, J, Hs), select(Var-X, S, Reste), atom_concat(X, '_autre', Y), S2 = [Var-Y|Reste].
alteree(P, langues, preuve(I, [N, C, G, langues(L, Q2)], R, S, J, Hs)) :- P = preuve(I, [N, C, G, langues(L, Q)], R, S, J, Hs),
    autre_langue(Q, Q2).
alteree(P, version_k, preuve(I, [N, connaissances(autre), G, L], R, S, J, Hs)) :- P = preuve(I, [N, _, G, L], R, S, J, Hs).
autre_langue(en, fr). autre_langue(fr, en).

% une chaîne du lien d'un appui, altérée : chemin, couverture, désignation
sur_une_chaine(preuve(I, V, R, S, J, Hs), Op, preuve(I, V, R, S, J2, Hs)) :-
    select_nth(N, J, j(C, A, appui(As, E, Pr, L)), Reste),
    lien_altere(L, Op, L2),
    nth1(N, J2, j(C, A, appui(As, E, Pr, L2)), Reste).
select_nth(N, L, X, Reste) :- nth1(N, L, X, Reste).
lien_altere(chemin(W, Ch), Op, chemin(W, Ch2)) :- chaine_alteree(Op, Ch, Ch2).
lien_altere(couverture(W, S0, Chs), Op, couverture(W, S0, Chs2)) :-
    nth1(N, Chs, Ch, Reste), chaine_alteree(Op, Ch, Ch2), nth1(N, Chs2, Ch2, Reste).
lien_altere(designation(Cl, I0, Chs), Op, designation(Cl, I0, Chs2)) :-
    nth1(N, Chs, Ch, Reste), chaine_alteree(Op, Ch, Ch2), nth1(N, Chs2, Ch2, Reste).
lien_altere(designation_chaine(Cl, Ch), Op, designation_chaine(Cl, Ch2)) :- chaine_alteree(Op, Ch, Ch2).
chaine_alteree(retirer_un, Ch, Ch2) :- Ch = [_, _|_], length(Ch, Len), I is max(1, Len // 2) + 1, nth1(I, Ch, _, Ch2).
chaine_alteree(inverser, Ch, Ch2) :- Ch = [_, _|_], reverse(Ch, Ch2), Ch2 \== Ch.

% toutes les altérations d'une preuve, comparées
compare_alterees(K, G, Q, LQ, P, Origine, Acc0, Acc) :-
    findall(Nom-P2, ( alteree(P, Nom, P2) ), As0), sort(As0, As),
    foldl(compare_alteree(K, G, Q, LQ, Origine), As, Acc0, Acc).
compare_alteree(K, G, Q, LQ, Origine, Nom-P, A0, A) :- compare_appel(K, G, Q, LQ, P, Origine/Nom, A0, A).
% les négations d'une liste, toutes sous le même K
compare_niees(K, Q, LQ, Origine, Ns, A0, A) :- foldl(compare_niee(K, Q, LQ, Origine), Ns, A0, A).
compare_niee(K, Q, LQ, Origine, Gn-Pn, A0, A) :- compare_appel(K, Gn, Q, LQ, Pn, Origine/negation, A0, A).

% --- les K et les graphes altérés ------------------------------------------------------------------------------------

interface(sens/4). interface(concept/1). interface(sous/2). interface(inclus/2). interface(exhaustif/1). interface(fondement/2).
interface(perimetre/1). interface(version/1). interface(cle_de_nom/2). interface(alias/2). interface(designe/3).
interface(distincts/3). interface(retenu/3). interface(lexique_partiel/1).

% copie(+K, +Nom, -K2) : les clauses de K dans un module à part (à altérer)
copie(K, Nom, M) :-
    M = Nom,
    forall(interface(F/A), ( dynamic(M:F/A), functor(H, F, A), retractall(M:H) )),
    forall(( interface(F/A), functor(H, F, A), predicate_property(K:H, defined) ),
           forall(clause(K:H, B), assertz(M:(H :- B)))).

k_altere(K, X, Y, retourne(M)) :- copie(K, k_p2_retourne, M), retract(M:(inclus(X, Y) :- true)), retract(M:(sous(X, Y) :- true)),
    retract(M:(fondement(inclus(X, Y), Fd) :- true)), assertz(M:inclus(Y, X)), assertz(M:sous(Y, X)),
    assertz(M:fondement(inclus(Y, X), Fd)).
k_altere(K, X, Y, sans(M)) :- copie(K, k_p2_sans, M), retract(M:(inclus(X, Y) :- true)), retract(M:(sous(X, Y) :- true)).
% le même pas, proposé et non plus attesté : le fait promu manque à la preuve
k_altere(K, X, Y, propose(M)) :- copie(K, k_p2_propose, M), retract(M:(fondement(inclus(X, Y), _) :- true)),
    assertz(M:fondement(inclus(X, Y), hypothese(connaissance_non_attestee, prov(essai), conditions(toutes, essai)))).

% le graphe avec la négation d'un mot d'une entité (l'empreinte de la preuve recalculée)
graphe_nie(G, preuve(I, [N, C, graphe(_), L], R, S, J, Hs), Gn, preuve(I, [N, C, graphe(H), L], R, S, J, Hs)) :-
    member(entite(_, W, _), G), W \== nom_propre,
    append(G, [entite(e_nie, W, p_nie), polarite(e_nie, neg), modalite(e_nie, affirme), portee(e_nie, represente),
               enonciateur(e_nie, auteur), passage(p_nie, 0, 1)], Gn),
    msort(Gn, Gs), variant_sha1(Gs, H).

% --- les cas de NOYAU 0.4 --------------------------------------------------------------------------------------------

preuves_du_cas(Id, Mode, K, G, Q, LQ, Ps) :-
    cas(Id, 1, _, Kn, Mode, LT, LQ, Fs, Q, _, _), k_du_cas(Kn, Mode, K), graphe_du_cas(LT, Fs, G),
    preuves_reference(K, G, Q, [langue_requete(LQ)], Ps).

un_cas(Id, Acc0, Acc) :-
    preuves_du_cas(Id, Mode, K, G, Q, LQ, Ps),
    foldl(une_preuve(Id, Mode, K, G, Q, LQ), Ps, Acc0, Acc).

une_preuve(Id, Mode, K, G, Q, LQ, P, A0, A) :-
    compare_appel(K, G, Q, LQ, P, Id/origine, A0, A1),
    compare_alterees(K, G, Q, LQ, P, Id, A1, A2),
    % un autre mode
    cas(Id, 1, _, Kn, Mode, _, _, _, _, _, _),
    ( Mode == complet -> Autre = attestees_seules ; Autre = complet ),
    k_nomme(Kn, Autre, K2), compare_appel(K2, G, Q, LQ, P, Id/autre_mode, A2, A3),
    k_du_cas(Kn, Mode, K3),
    % la négation ajoutée
    findall(Gn-Pn, graphe_nie(G, P, Gn, Pn), Ns),
    compare_niees(K3, Q, LQ, Id, Ns, A3, A4),
    % le K altéré : chaque pas inclus retiré, retourné, proposé
    findall(X-Y, clause(K3:inclus(X, Y), true), Pas),
    foldl(k_alteres(K3, G, Q, LQ, P, Ns, Id), Pas, A4, A).

k_alteres(K, G, Q, LQ, P, Ns, Id, X-Y, A0, A) :-
    foldl(k_alterees(K, X-Y, G, Q, LQ, P, Ns, Id), [retourne, sans, propose], A0, A).
k_alterees(K, X-Y, G, Q, LQ, P, Ns, Id, Nom, A0, A) :-
    Alt =.. [Nom, M], once(k_altere(K, X, Y, Alt)),
    compare_appel(M, G, Q, LQ, P, Id/alt(Nom, X, Y), A0, A1),
    compare_niees(M, Q, LQ, Id/alt(Nom, X, Y), Ns, A1, A).

% --- K⁻ : des alias réfutés (cas des désignations) -----------------------------------------------------------------------

clos(L, C, Is, Fs) :- findall(att(designe(L, C, I)), member(I, Is), F1), append(F1, [att(exhaustif(designe(L, C)))], Fs).
faits_alias(p2_refute, Fs) :-
    clos(en, 'ABEL', [i_a, i_p], A), clos(en, 'CAIN', [i_a, i_q], B), clos(en, 'SETH', [i_a], C),
    append([A, B, C, [prop(alias(i_p, i_q)), att(distincts(i_p, i_q, src))]], Fs).
faits_alias(p2_deux, Fs) :-
    clos(en, 'ABEL', [i_a, i_p, i_r], A), clos(en, 'CAIN', [i_a, i_q, i_s], B), clos(en, 'SETH', [i_a], C),
    append([A, B, C, [prop(alias(i_p, i_q)), att(distincts(i_p, i_q, src)), prop(alias(i_r, i_s)), att(distincts(i_r, i_s, src2))]], Fs).
graphe_alias([entite(e1, homme, p_1), nom(n1, e1, abel, p_2), nom(n2, e1, cain, p_3), entite(e2, homme, p_4),
              nom(n3, e2, seth, p_5), distinct(e1, e2)]).
requetes_alias(requete(q, et([nom(v(x), ['ABEL']), nom(v(x), ['CAIN']), nom(v(y), ['SETH']), distincts(v(x), v(y))]))).
requetes_alias(requete(q, et([nom(v(x), ['ABEL']), nom(v(x), ['CAIN'])]))).
requetes_alias(requete(q, nom(v(x), ['ABEL', 'CAIN']))).

% un K de désignations et d'alias : att(F) | prop(F)
k_alias(Nom, K) :-
    atom_concat(k_, Nom, K), faits_alias(Nom, Fs),
    forall(interface(F/A), ( dynamic(K:F/A), functor(H, F, A), retractall(K:H) )),
    forall(member(X, Fs), ( fait_alias(X, Fait, Fd), assertz(K:Fait), assertz(K:fondement(Fait, Fd)) )),
    assertz(K:perimetre(essai)), assertz(K:version(essai_alias(Nom))), assertz((K:cle_de_nom(Nm, C) :- upcase_atom(Nm, C))).
fait_alias(att(F), F, attestee(prov(essai))).
fait_alias(prop(F), F, hypothese(connaissance_non_attestee, prov(essai), conditions(L, essai))) :-
    ( F = designe(L, _, _) -> true ; F = exhaustif(designe(L, _)) -> true ; L = toutes ).

un_k_alias(Nom, Acc0, Acc) :-
    k_alias(Nom, K), k_sans_alias_refutes(K, Km), graphe_alias(G0), graphe_du_cas(en, G0, G),
    findall(Q-P, ( requetes_alias(Q), preuves_reference(K, G, Q, [langue_requete(en)], Ps), member(P, Ps) ), QPs),
    QPs \== [],
    foldl(une_preuve_alias(K, Km, G), QPs, Acc0, Acc),
    oublier_k_moins(K).
une_preuve_alias(K, Km, G, Q-P, A0, A) :-
    compare_appel(K, G, Q, en, P, K/origine, A0, A1), compare_appel(Km, G, Q, en, P, Km/k_moins, A1, A2),
    compare_alterees(K, G, Q, en, P, K, A2, A3), compare_alterees(Km, G, Q, en, P, Km, A3, A4),
    findall(Gn-Pn, graphe_nie(G, P, Gn, Pn), Ns), compare_niees(Km, Q, en, Km, Ns, A4, A).

% --- des K tirés au sort ---------------------------------------------------------------------------------------------

noeuds_alea([10, 11, 12, 13, 14, 15, 16]).
mots_alea([w1, w2, w3, w4, w5]).

fond_alea(Fait, Fd) :-
    random_between(1, 10, X),
    ( X =< 6 -> Fd = attestee(prov(essai))
    ; X =< 8 -> langue_alea(Fait, L), Fd = hypothese(connaissance_non_attestee, prov(essai), conditions(L, essai))
    ; langue_alea(Fait, L), Fd = hypothese(connaissance_contestee, prov(essai, [j_essai_1, j_essai_2]), conditions(L, essai)) ).
langue_alea(sens(L, _, _, _), L) :- !.
langue_alea(exhaustif(sens(L, _, _)), L) :- !.
langue_alea(_, toutes).

% k_alea(+Graine, +Module, -Pas) : un K (cycles d'inclusion compris) ; Pas : ses inclus
k_alea(Graine, M, Pas) :-
    set_random(seed(Graine)),
    forall(interface(F/A), ( dynamic(M:F/A), functor(H, F, A), retractall(M:H) )),
    noeuds_alea(Ns), mots_alea(Ws),
    findall(X-Y, ( member(X, Ns), member(Y, Ns), X \== Y, random_between(1, 100, R), R =< 16 ), Pas),
    forall(member(X-Y, Pas), ( fait_alea(M, inclus(X, Y)), assertz(M:sous(X, Y)) )),
    forall(member(W, Ws),
           ( random_between(1, 3, N), random_subset_n(Ns, N, Ss), forall(member(S, Ss), fait_alea(M, sens(en, n, W, S))),
             ( random_between(1, 10, E), E =< 7 -> fait_alea(M, exhaustif(sens(en, n, W))) ; true ) )),
    assertz(M:perimetre(essai)), assertz(M:version(alea(Graine))), assertz((M:cle_de_nom(Nm, C) :- upcase_atom(Nm, C))).
fait_alea(M, F) :- assertz(M:F), fond_alea(F, Fd), assertz(M:fondement(F, Fd)).
random_subset_n(L, N, S) :- random_permutation(L, P), length(S0, N), append(S0, _, P), sort(S0, S).

% la forme du K historique : inclus/2 n'énumère rien si son premier argument est libre
garde(M, G) :-
    dynamic(G:pas_de_k/2), retractall(G:pas_de_k(_, _)),
    copie(M, G, G), findall(X-Y, clause(G:inclus(X, Y), true), Pas), retractall(G:inclus(_, _)),
    forall(member(X-Y, Pas), assertz(G:pas_de_k(X, Y))), assertz((G:inclus(A, B) :- integer(A), G:pas_de_k(A, B))).

% les prédicats internes, comparés sur un K : fermetures (les deux modes, avec et sans faits promus), faits d'un couple, statut
compare_interne(K, Pas, Diffs) :-
    noeuds_alea(Ns), mots_alea(Ws),
    findall(inclus(X, Y), ( member(X-Y, Pas), \+ K:fondement(inclus(X, Y), attestee(_)) ), Faibles),
    sous_liste(Faibles, Promus0), sort(Promus0, Promus),
    verificateur:vider_memo_recherche,
    findall(diff(D),
            (   member(Ex, [[], Promus, []]), C = c(K, [], en, en, Ex), member(N, Ns), member(S, Ns),
                (   member(Mode, [certain, tout]),
                    ( verificateur:atteint_inclus(C, Mode, N, S) -> Vn = oui ; Vn = non ),
                    ( verificateur_ancien:atteint_inclus(C, Mode, N, S) -> Va = oui ; Va = non ),
                    Vn \== Va, D = atteint(Ex, Mode, N, S, Va, Vn)
                ;   findall(F, verificateur:fait_du_couple(C, [], [], N, S, F), F0n), sort(F0n, Fn),
                    findall(F, verificateur_ancien:fait_du_couple(C, [], [], N, S, F), F0a), sort(F0a, Fa),
                    Fn \== Fa, D = couple(Ex, N, S, Fa, Fn)
                )
            ;   member(Ex, [[], Promus]), C = c(K, [], en, en, Ex), member(T, Ws), member(W2, Ws),
                ( verificateur:statut(C, en, n, T, W2, Sn) -> true ; Sn = echec ),
                ( verificateur_ancien:statut(C, en, n, T, W2, Sa) -> true ; Sa = echec ),
                Sn \== Sa, D = statut(Ex, T, W2, Sa, Sn)
            ),
            Diffs),
    verificateur:vider_memo_recherche.
sous_liste([], []).
sous_liste([X|Xs], S) :- random_between(0, 1, R), ( R =:= 1 -> S = [X|S1] ; S = S1 ), sous_liste(Xs, S1).

% des documents tirés au sort : des preuves de la référence, puis altérées, puis une négation ajoutée
document_alea(Graine, Acc0, Acc) :-
    k_alea(Graine, k_p2_alea, _), garde(k_p2_alea, k_p2_garde),
    mots_alea(Ws),
    random_member(W1, Ws), random_member(W2, Ws), random_member(W3, Ws), random_member(T, Ws), random_between(0, 1, Neg),
    Fs0 = [entite(e1, W1, p_1), entite(e2, W2, p_2), entite(e3, W3, p_3)],
    ( Neg =:= 1 -> append(Fs0, [neg(e3)], Fs) ; Fs = Fs0 ),
    graphe_du_cas(en, Fs, G), Q = requete(q, type(v(x), T)),
    ( preuves_reference(k_p2_alea, G, Q, [langue_requete(en)], Ps) -> true ; Ps = [] ),
    % sans preuve de la référence, des preuves forgées : un chemin court d'un sens de l'entité à un sens du type
    findall(P, preuve_forgee(k_p2_alea, G, W1, T, P), Forgees0),
    ( length(Forgees, 3), append(Forgees, _, Forgees0) -> true ; Forgees = Forgees0 ),
    append(Ps, Forgees, Toutes),
    foldl(une_preuve_alea(G, Q), Toutes, Acc0, Acc).
une_preuve_alea(G, Q, P, A0, A) :-
    compare_appel(k_p2_alea, G, Q, en, P, alea/origine, A0, A1),
    compare_alterees(k_p2_alea, G, Q, en, P, alea, A1, A2),
    compare_appel(k_p2_garde, G, Q, en, P, alea/garde, A2, A3),
    findall(Gn-Pn, graphe_nie(G, P, Gn, Pn), Ns),
    compare_niees(k_p2_alea, Q, en, alea, Ns, A3, A4),
    compare_niees(k_p2_garde, Q, en, alea/garde, Ns, A4, A).

% une preuve forgée (chemin d'au plus un pas), avec les hypothèses de connaissance de ses faits non certains
preuve_forgee(K, G, W1, T, preuve(q, [noyau('noyau 0.4'), connaissances(V), graphe(H), langues(en, en)], figuration,
                                   [v(x)-e1], [j([], type(v(x), T), appui(e1, e1, p_1, chemin(W1, Ch)))], Hs)) :-
    K:version(V), msort(G, Gs), variant_sha1(Gs, H),
    K:sens(en, n, W1, S0), K:sens(en, n, T, Sn),
    ( S0 == Sn -> Ch = [S0] ; K:sous(S0, Sn) -> Ch = [S0, Sn] ; K:sous(S0, M), K:sous(M, Sn), M \== S0, M \== Sn -> Ch = [S0, M, Sn] ),
    findall(F, ( member(F, [sens(en, n, W1, S0), sens(en, n, T, Sn)]) ; append(_, [A, B|_], Ch), F = inclus(A, B) ), Fs),
    findall(hyp(N, connaissance(F, Pr, Cd)), ( member(F, Fs), K:fondement(F, hypothese(N, Pr, Cd)) ), Hs1),
    sort([hyp(lecture_sens, sens_suppose(e1, W1, T))|Hs1], Hs).

% --- les mémos -------------------------------------------------------------------------------------------------------

% un vérificateur mutant : la source courante, un texte remplacé (chaque remplacement doit s'appliquer)
mutant(Nom, Remplacements) :-
    atom_concat(verificateur_mutant_, Nom, M),
    (   current_module(M), predicate_property(M:verifier(_, _, _, _, _, _), defined) -> true
    ;   source_file(verificateur:verifier(_, _, _, _, _, _), F),
        read_file_to_string(F, S0, [encoding(utf8)]),
        format(string(Module), ":- module(~w, ", [M]),
        absolute_file_name('../../oedipamaas/socle/assertions.pl', Ass, [relative_to(F), access(none)]),
        file_directory_name(F, Dir), directory_file_path(Dir, 'assertions.pl', Assertions), ignore(Ass = Assertions),
        format(string(Use), ":- use_module('~w', [valider/2]).", [Assertions]),
        foldl(remplacer, [":- module(verificateur, "-Module, ":- use_module(assertions, [valider/2])."-Use|Remplacements], S0, S),
        setup_call_cleanup(open_string(S, In), load_files(M, [stream(In), imports([]), silent(true)]), close(In))
    ).
remplacer(De-Vers, S0, S) :-
    atomic_list_concat(Parts, De, S0), length(Parts, N),
    ( N >= 2 -> atomic_list_concat(Parts, Vers, S1), atom_string(S1, S) ; throw(error(mutant_sans_objet(De), _)) ).

mutant_sans_mode :- mutant(sans_mode, ["fermeture_memo(N, Mode, Promus, K, Vus0)"-"fermeture_memo(N, _, Promus, K, Vus0)"]).
mutant_sans_promus :- mutant(sans_promus, ["fermeture_memo(N, Mode, Promus, K, Vus0)"-"fermeture_memo(N, Mode, _, K, Vus0)"]).
mutant_sans_k :- mutant(sans_k, ["fermeture_memo(N, Mode, Promus, K, Vus0)"-"fermeture_memo(N, Mode, Promus, _, Vus0)"]).
mutant_sans_vidage :-
    mutant(sans_vidage, ["setup_call_cleanup(vider_memo_recherche, verifier_(K, G, Q, LQ, P, Verdict), vider_memo_recherche)"-
                         "verifier_(K, G, Q, LQ, P, Verdict)"]).
% les pas demandés à K avec A lié : faux pour un K dont inclus/2 n'énumère rien à A libre
mutant_pas_directs :-
    mutant(pas_directs, ["pas_depuis(Etat, Depuis, A, B)"-"Etat \\== aucun, member(A, Depuis), K:inclus(A, B)"]).

% k_cle(+Nom, +Faits) : un K de faits att(F) | prop(F)
k_cle(Nom, Faits, M) :- k_de_faits(Nom, complet, Faits, M).

% le cas des faits promus : « dragon » nié, « wyvern » ⊂ « dragon » seulement proposé, et la preuve (« beast ») passe par ce pas, qu'elle
% promeut. Elle n'est rejetée que par INC-4, parce que la négation du porteur devient certaine sous la promotion ; la fermeture certaine SANS promotion est calculée avant, dans le
% même appel (pas_d_appui_negatif) : une clé sans les faits promus la resservirait et la preuve serait acceptée.
cas_promu(K, Gn, Q, Pn) :-
    k_cle(p2_promu, [att(sens(en, n, wyvern, c_w)), att(exhaustif(sens(en, n, wyvern))),
                     att(sens(en, n, dragon, c_d)), att(exhaustif(sens(en, n, dragon))),
                     att(sens(en, n, beast, c_b)), att(exhaustif(sens(en, n, beast))),
                     prop(inclus(c_w, c_d)), att(inclus(c_d, c_b))], K),
    Q = requete(q, type(v(x), beast)),
    graphe_du_cas(en, [entite(e1, wyvern, p_1)], G), graphe_du_cas(en, [entite(e1, wyvern, p_1), entite(e2, dragon, p_2), neg(e2)], Gn),
    preuves_reference(K, G, Q, [langue_requete(en)], [preuve(I, [N, C, graphe(_), L], R, S, J, Hs)]),
    msort(Gn, Gs), variant_sha1(Gs, H),
    sort([hyp(connaissance_non_attestee, negation_non_etablie(en, type(e1, wyvern), [inclus(c_w, c_d)]))|Hs], Hs2),
    Pn = preuve(I, [N, C, graphe(H), L], R, S, J, Hs2).

:- begin_tests(verificateur_p2_differentiel).

test(cas_noyau04_et_alterations, [true(Ec-Ca == []-oui)]) :-
    findall(Id, ( cas(Id, 1, _, _, _, _, _, _, _, _, _), once(( preuves_du_cas(Id, _, _, _, _, _, Ps), Ps \== [] )) ), Ids0),
    sort(Ids0, Ids), length(Ids, NCas),
    foldl(un_cas, Ids, acc(0, 0, []), Acc), bilan(cas_noyau04(NCas), Acc),
    Acc = acc(A, R, Ec),
    ( NCas >= 39, A >= 1500, R >= 1500 -> Ca = oui ; Ca = non(NCas, A, R) ),
    assertion(memos_vides).

test(k_moins_des_alias_refutes, [true(Ec-Ca == []-oui)]) :-
    foldl(un_k_alias, [p2_refute, p2_deux], acc(0, 0, []), Acc), bilan(k_moins, Acc), Acc = acc(A, R, Ec),
    ( A >= 10, R >= 100 -> Ca = oui ; Ca = non(A, R) ).

test(documents_alea, [true(Ec-Ca == []-oui)]) :-
    numlist(1, 150, Gs), foldl(document_alea, Gs, acc(0, 0, []), Acc), bilan(documents_alea, Acc), Acc = acc(A, R, Ec),
    ( A >= 500, R >= 3000 -> Ca = oui ; Ca = non(A, R) ).

test(predicats_internes_k_alea, [true(Ds-Couverts == []-oui)]) :-
    numlist(1001, 1060, Gs),
    findall(G-Diffs, ( member(G, Gs), k_alea(G, k_p2_alea, Pas), compare_interne(k_p2_alea, Pas, Diffs), Diffs \== [] ), Ds),
    % la comparaison n'est pas vide : des couples ont des pas, et des pas non certains
    ( member(G0, Gs), k_alea(G0, k_p2_alea, _), C = c(k_p2_alea, [], en, en, []), verificateur:vider_memo_recherche,
      noeuds_alea(Ns), member(N, Ns), member(S, Ns), verificateur:fait_du_couple(C, [], [], N, S, inclus(A, B)),
      \+ k_p2_alea:fondement(inclus(A, B), attestee(_))
    -> Couverts = oui ; Couverts = non ),
    verificateur:vider_memo_recherche.

test(predicats_internes_k_sans_enumeration, [true(Ds-Sans == []-oui)]) :-
    numlist(2001, 2040, Gs),
    findall(G-Diffs, ( member(G, Gs), k_alea(G, k_p2_alea, Pas), garde(k_p2_alea, k_p2_garde),
                       compare_interne(k_p2_garde, Pas, Diffs), Diffs \== [] ), Ds),
    % le K gardé a bien cette forme : des pas avec A lié, aucun avec A libre
    ( \+ k_p2_garde:inclus(_, _), once(( k_p2_garde:pas_de_k(X, _), k_p2_garde:inclus(X, _) )) -> Sans = oui ; Sans = non ).

% un K dont les pas ne sont pas clos (aucun K réel) : la liste est parcourue, les faits rendus restent les mêmes
test(pas_non_clos, [true(Fn == Fa)]) :-
    k_cle(p2_non_clos, [att(inclus(a, b)), att(inclus(b, c))], K), assertz(K:inclus(z(_), b)),
    C = c(K, [], en, en, []),
    verificateur:vider_memo_recherche,
    findall(F, verificateur:fait_du_couple(C, [], [], a, c, F), F0n), msort(F0n, Fn),
    findall(F, verificateur_ancien:fait_du_couple(C, [], [], a, c, F), F0a), msort(F0a, Fa),
    verificateur:vider_memo_recherche, Fa \== [].

% verifier/6 reste déterministe, verdict accepte ou rejet
test(verifier_deterministe, [true(D1-D2 == true-true)]) :-
    cas_promu(K, Gn, Q, Pn),
    setup_call_cleanup(true, verificateur:verifier(K, Gn, Q, en, Pn, _), D1 = true), ( D1 == true -> true ; D1 = false ),
    graphe_du_cas(en, [entite(e1, wyvern, p_1)], G), preuves_reference(K, G, Q, [langue_requete(en)], [P|_]),
    setup_call_cleanup(true, verificateur:verifier(K, G, Q, en, P, accepte), D2 = true), ( D2 == true -> true ; D2 = false ).

% un K qui énumère deux fois le même pas (deux clauses) : les faits rendus restent les mêmes
test(pas_en_double, [true(Fn-Fa == [inclus(a, b), inclus(b, c)]-[inclus(a, b), inclus(b, c)])]) :-
    k_cle(p2_double, [att(inclus(a, b)), att(inclus(b, c))], K), assertz(K:inclus(a, b)),
    C = c(K, [], en, en, []),
    verificateur:vider_memo_recherche,
    findall(F, verificateur:fait_du_couple(C, [], [], a, c, F), F0n), sort(F0n, Fn),
    findall(F, verificateur_ancien:fait_du_couple(C, [], [], a, c, F), F0a), sort(F0a, Fa),
    verificateur:vider_memo_recherche.

% une exception de ressource est relancée, comme avant, et rien ne reste en mémoire
test(ressource_relancee_memos_vides, [true(Vn-Va == erreur(error(resource_error(essai), x))-erreur(error(resource_error(essai), x)))]) :-
    cas_promu(K, Gn, Q, Pn), retractall(K:inclus(_, _)),
    assertz((K:inclus(_, _) :- throw(error(resource_error(essai), x)))),
    issue(verificateur, K, Gn, Q, en, Pn, Vn), issue(verificateur_ancien, K, Gn, Q, en, Pn, Va),
    assertion(memos_vides).

:- end_tests(verificateur_p2_differentiel).

:- begin_tests(verificateur_p2_memos).

test(faits_promus_rejet_par_inc4, [true(Vn-Va == rejete([incompatibilites])-rejete([incompatibilites]))]) :-
    cas_promu(K, Gn, Q, Pn),
    issue(verificateur, K, Gn, Q, en, Pn, Vn), issue(verificateur_ancien, K, Gn, Q, en, Pn, Va), assertion(memos_vides).
% le même cas contre la clé sans les faits promus : il est discriminant
test(cle_sans_faits_promus_se_trompe, [true(V == accepte)]) :-
    mutant_sans_promus, cas_promu(K, Gn, Q, Pn), issue(verificateur_mutant_sans_promus, K, Gn, Q, en, Pn, V).

% la fermeture certaine et la fermeture entière d'un même nœud, puis la promotion, puis son retrait : quatre réponses justes
ordre_des_demandes(M, Rs) :-
    k_cle(p2_mode, [prop(inclus(a, b))], K), C = c(K, [], en, en, []), CP = c(K, [], en, en, [inclus(a, b)]),
    M:vider_memo_recherche,
    findall(R, ( member(Cx-Mode, [C-tout, C-certain, CP-certain, C-certain]), ( M:atteint_inclus(Cx, Mode, a, b) -> R = oui ; R = non ) ), Rs),
    M:vider_memo_recherche.
test(cle_mode_et_promus, [true(Rs == [oui, non, oui, non])]) :- ordre_des_demandes(verificateur, Rs).
test(cle_sans_mode_se_trompe, [true(Rs == [oui, oui, oui, oui])]) :- mutant_sans_mode, ordre_des_demandes(verificateur_mutant_sans_mode, Rs).
test(cle_sans_promus_se_trompe, [true(Rs == [oui, non, non, non])]) :-
    mutant_sans_promus, ordre_des_demandes(verificateur_mutant_sans_promus, Rs).

deux_k(M, Rs) :-
    k_cle(p2_k_oui, [att(inclus(a, b))], K1), k_cle(p2_k_non, [att(inclus(a, c))], K2),
    M:vider_memo_recherche,
    findall(R, ( member(K, [K1, K2, K1]), ( M:atteint_inclus(c(K, [], en, en, []), certain, a, b) -> R = oui ; R = non ) ), Rs),
    findall(K-F, ( member(K, [K1, K2]), member(S, [b, c]), M:fait_du_couple(c(K, [], en, en, []), [], [], a, S, F) ), KFs),
    M:vider_memo_recherche,
    assertion(KFs == [K1-inclus(a, b), K2-inclus(a, c)]).
test(cle_k, [true(Rs == [oui, non, oui])]) :- deux_k(verificateur, Rs).
test(cle_sans_k_se_trompe, [true(Rs == [oui, oui, oui]), setup(mutant_sans_k)]) :-
    k_cle(p2_k_oui, [att(inclus(a, b))], K1), k_cle(p2_k_non, [att(inclus(a, c))], K2),
    M = verificateur_mutant_sans_k, M:vider_memo_recherche,
    findall(R, ( member(K, [K1, K2, K1]), ( M:atteint_inclus(c(K, [], en, en, []), certain, a, b) -> R = oui ; R = non ) ), Rs),
    M:vider_memo_recherche.

% deux documents de suite, le même K (même module, même version) dont le contenu change entre eux
contenu_change(M, V1, V2) :-
    Faits = [att(sens(en, n, lioness, c_lionne)), att(exhaustif(sens(en, n, lioness))), att(inclus(c_lionne, c_felin)),
             att(sens(en, n, beast, c_felin)), att(exhaustif(sens(en, n, beast)))],
    k_cle(p2_contenu, Faits, K), Q = requete(q, type(v(x), lioness)),
    graphe_du_cas(en, [entite(e1, lioness, p_1)], G),
    graphe_du_cas(en, [entite(e1, lioness, p_1), entite(e2, beast, p_2), neg(e2)], Gn),
    preuves_reference(K, G, Q, [langue_requete(en)], [preuve(I, [N, C, graphe(_), L], R, S, J, Hs)]),
    msort(Gn, Gs), variant_sha1(Gs, H), Pn = preuve(I, [N, C, graphe(H), L], R, S, J, Hs),
    issue(M, K, Gn, Q, en, Pn, V1),
    retract(K:inclus(c_lionne, c_felin)), retract(K:sous(c_lionne, c_felin)),
    issue(M, K, Gn, Q, en, Pn, V2).
% au premier appel la négation de « beast » est certaine (rejet) ; au second, le pas retiré, elle ne l'est plus
test(k_modifie_entre_deux_appels, [true(t(V1, V2) =@= t(A1, A2))]) :-
    contenu_change(verificateur, V1, V2), contenu_change(verificateur_ancien, A1, A2),
    assertion(A1 = rejete(_)), assertion(A1 \== A2), assertion(memos_vides).
test(sans_vidage_se_trompe, [true(V2 =@= V1)]) :- mutant_sans_vidage, contenu_change(verificateur_mutant_sans_vidage, V1, V2).

pas_sans_enumeration(M, Fs) :-
    k_cle(p2_garde_a, [prop(inclus(10, 11)), prop(inclus(11, 12))], K0), garde(K0, k_p2_garde_b),
    M:vider_memo_recherche,
    findall(F, M:fait_du_couple(c(k_p2_garde_b, [], en, en, []), [], [], 10, 12, F), Fs0), msort(Fs0, Fs),
    M:vider_memo_recherche.
test(k_sans_enumeration_aucun_pas, [true(Fs-Fa == []-[])]) :-
    pas_sans_enumeration(verificateur, Fs), findall(F, verificateur_ancien:fait_du_couple(c(k_p2_garde_b, [], en, en, []), [], [], 10, 12, F), Fa).
test(pas_directs_se_trompe, [true(Fs == [inclus(10, 11), inclus(11, 12)])]) :-
    mutant_pas_directs, pas_sans_enumeration(verificateur_mutant_pas_directs, Fs).

:- end_tests(verificateur_p2_memos).

% --- les suites de la revue : appels imbriqués, pas cycliques, mode ------------------------------------------------------

% les tries vivants (un trie détruit reste un blob, mais n'est plus un trie)
tries_vivants(Ts) :- findall(T, ( current_blob(T, trie), is_trie(T) ), Ts0), sort(Ts0, Ts).
rien_ne_reste(Avant) :-
    assertion(memos_vides), assertion(verificateur:niveau_courant(0)),
    tries_vivants(Apres), subtract(Apres, Avant, Restants), assertion(Restants == []).

faits_du_couple(M, K, N, S, Fs) :-
    findall(F, M:fait_du_couple(c(K, [], en, en, []), [], [], N, S, F), Fs0), msort(Fs0, Fs).

% un appel complet imbriqué (un niveau au plus) : il range ses propres pas pendant que l'englobant lit les siens. Chaque appel imbriqué
% note son verdict, le nombre de tries englobants et s'ils ont survécu
:- dynamic en_imbrication/0, imbrique/2.
imbriquer(K, G, Q, P) :-
    (   en_imbrication -> true
    ;   findall(T, ( verificateur:pas_memo(_, trie(T)), is_trie(T) ), Ts),
        setup_call_cleanup(assertz(en_imbrication), issue(verificateur, K, G, Q, en, P, V), retractall(en_imbrication)),
        ( forall(member(T, Ts), is_trie(T)) -> S = intacts ; S = detruits ),
        length(Ts, N),
        assertz(imbrique(V, N-S))
    ).
% le K du cas des faits promus, dont chaque lecture de inclus/2 à A lié lance d'abord une vérification complète
k_imbrique(Gn, Q, Pn, M) :-
    cas_promu(K, Gn, Q, Pn), copie(K, p2_imbrique, M),
    findall(A-B, M:inclus(A, B), Pas), retractall(M:inclus(_, _)),
    dynamic(M:pas/2), retractall(M:pas(_, _)), forall(member(A-B, Pas), assertz(M:pas(A, B))),
    assertz((M:inclus(X, Y) :- ( nonvar(X) -> user:imbriquer(p2_imbrique, Gn, Q, Pn) ; true ), M:pas(X, Y))).

% un pas cyclique énuméré à A libre seulement, ou un nœud cyclique dans la fermeture d'un nœud
pas_cyclique(liste_seule, _, K) :- assertz((K:inclus(A, B) :- var(A), A = f(A), B = zzz)).
pas_cyclique(dans_la_fermeture, N, K) :- assertz((K:inclus(X, Y) :- X = N, Y = f(Y))).

:- begin_tests(verificateur_p2_suites).

% un K dont inclus/2, appelé avec A lié, appelle verifier/6 (la forme de l'essai de la revue) : les faits rendus sont ceux d'avant
test(imbrique_pendant_fait_du_couple, [true(Fn-Fa == [inclus(a, b), inclus(b, c)]-[inclus(a, b), inclus(b, c)])]) :-
    k_cle(p2_imbrique_court, [], K),
    assertz((K:inclus(A, B) :- var(A), !, member(A-B, [a-b, b-c]))),
    assertz((K:inclus(A, B) :- verificateur:verifier(p2_imbrique_court, [pas_un_graphe], q, en, p, _), member(A-B, [a-b, b-c]))),
    tries_vivants(Avant),
    verificateur:vider_memo_recherche,
    faits_du_couple(verificateur, K, a, c, Fn),
    verificateur:vider_memo_recherche,
    faits_du_couple(verificateur_ancien, K, a, c, Fa),
    rien_ne_reste(Avant).

% un appel complet imbriqué dans un appel complet, sur le même K : verdicts identiques à ceux d'avant, le trie englobant intact
test(imbrique_dans_verifier, [true(t(V, Vs) =@= t(Va, [Va]))]) :-
    retractall(user:imbrique(_, _)), retractall(user:en_imbrication),
    k_imbrique(Gn, Q, Pn, K),
    tries_vivants(Avant),
    issue(verificateur, K, Gn, Q, en, Pn, V),
    rien_ne_reste(Avant),
    findall(Vi, user:imbrique(Vi, _), Vis), sort(Vis, Vs),
    findall(E, user:imbrique(_, E), Es),
    assertion(\+ memberchk(_-detruits, Es)),              % aucun trie englobant détruit
    assertion(memberchk(1-intacts, Es)),                  % et des appels ont bien été faits sous un trie englobant
    setup_call_cleanup(assertz(user:en_imbrication), issue(verificateur_ancien, K, Gn, Q, en, Pn, Va), retractall(user:en_imbrication)),
    assertion(Va = rejete(_)).

test(pas_cyclique_memes_faits, [forall(member(Forme, [liste_seule, dans_la_fermeture])), true(Fn == Fa)]) :-
    atom_concat(p2_cyclique_, Forme, Nom),
    k_cle(Nom, [att(inclus(a, b)), att(inclus(b, c))], K), pas_cyclique(Forme, c, K),
    tries_vivants(Avant),
    verificateur:vider_memo_recherche,
    faits_du_couple(verificateur, K, a, c, Fn), faits_du_couple(verificateur, K, a, c, Fn2),      % deux demandes de suite
    assertion(Fn == Fn2),
    assertion(\+ verificateur:pas_memo(_, _)),
    verificateur:vider_memo_recherche,
    faits_du_couple(verificateur_ancien, K, a, c, Fa),
    assertion(Fa \== []),
    rien_ne_reste(Avant).

test(pas_cyclique_meme_verdict, [forall(member(Forme, [liste_seule, dans_la_fermeture])), true(Vn =@= Va)]) :-
    cas_promu(K, Gn, Q, Pn), pas_cyclique(Forme, c_d, K),
    tries_vivants(Avant),
    issue(verificateur, K, Gn, Q, en, Pn, Vn),
    rien_ne_reste(Avant),
    issue(verificateur_ancien, K, Gn, Q, en, Pn, Va),
    assertion(Va = rejete(_)).

% aucun trie ne reste, où que l'appel soit interrompu : des limites d'inférences réparties sur toute sa durée
test(interruption_aucun_trie, [true(Interrompus-Finis == oui-oui)]) :-
    cas_promu(K, Gn, Q, Pn),
    tries_vivants(Avant),
    findall(R, ( between(1, 800, I), Limite is I*25,
                 call_with_inference_limit(verificateur:verifier(K, Gn, Q, en, Pn, _), Limite, R0),
                 ( R0 == inference_limit_exceeded -> R = interrompu ; R = fini ),
                 rien_ne_reste(Avant) ), Rs),
    ( memberchk(interrompu, Rs) -> Interrompus = oui ; Interrompus = non ),
    ( memberchk(fini, Rs) -> Finis = oui ; Finis = non ),
    aggregate_all(count, member(interrompu, Rs), NI),
    format(user_error, "~n% P2 interruptions : ~d appels interrompus sur 800~n", [NI]).

% le mode est lié et vaut certain ou tout
test(mode_libre_refuse, [error(instantiation_error)]) :-
    k_cle(p2_mode_libre, [att(inclus(a, b))], K), verificateur:atteint_inclus(c(K, [], en, en, []), _, a, b).
test(mode_inconnu_refuse, [error(type_error(_, autre))]) :-
    k_cle(p2_mode_libre, [att(inclus(a, b))], K), verificateur:atteint_inclus(c(K, [], en, en, []), autre, a, b).

:- end_tests(verificateur_p2_suites).

% --- des documents réels (facultatif) --------------------------------------------------------------------------------

donnees_reelles(Dir, K) :- getenv('OEDIPAMAAS_APPELS_VERIF', Dir), getenv('OEDIPAMAAS_K_COMPILE', K).

lire_appels(F, As) :- setup_call_cleanup(open(F, read, S, [type(binary)]), lire_(S, As), close(S)).
lire_(S, L) :- fast_read(S, T), ( T == end_of_file -> L = [] ; L = [T|R], lire_(S, R) ).

% sur chaque appel : la preuve telle quelle ; sur un appel sur Pas : les altérations et la négation ajoutée
% un K dérivé d'un K compilé, par délégation (sans le copier) : le pas inclus(X, Y) y est retiré, retourné, ou seulement proposé
derive(K, Nom, X-Y, M) :-
    atom_concat(k_p2_derive_, Nom, M),
    forall(interface(F/A), ( dynamic(M:F/A), functor(H, F, A), retractall(M:H) )),
    forall(( interface(F/A), functor(H, F, A), predicate_property(K:H, defined), \+ surcharge(Nom, F/A) ), assertz(M:(H :- K:H))),
    surcharger(Nom, M, K, X, Y).
surcharge(sans, inclus/2). surcharge(sans, sous/2). surcharge(retourne, inclus/2). surcharge(retourne, sous/2).
surcharge(retourne, fondement/2). surcharge(propose, fondement/2).
surcharger(sans, M, K, X, Y) :- hors(M, K, inclus, X, Y), hors(M, K, sous, X, Y).
surcharger(retourne, M, K, X, Y) :-
    hors(M, K, inclus, X, Y), hors(M, K, sous, X, Y), assertz(M:inclus(Y, X)), assertz(M:sous(Y, X)),
    assertz((M:fondement(F, Fd) :- F == inclus(Y, X) -> K:fondement(inclus(X, Y), Fd) ; K:fondement(F, Fd))).
surcharger(propose, M, K, X, Y) :-
    K:perimetre(Per),
    assertz((M:fondement(F, Fd) :- F == inclus(X, Y)
              -> Fd = hypothese(connaissance_non_attestee, prov(essai), conditions(toutes, Per)) ; K:fondement(F, Fd))).
hors(M, K, P, X, Y) :- H =.. [P, A, B], assertz((M:H :- K:H, A-B \== X-Y)).

% le premier pas inclus d'un chemin cité par la preuve, s'il y en a un
pas_cite(K, preuve(_, _, _, _, Js, _), X-Y) :-
    member(j(_, _, appui(_, _, _, L)), Js), ( L = chemin(_, Ch) ; L = couverture(_, _, Chs), member(Ch, Chs) ),
    append(_, [X, Y|_], Ch), K:inclus(X, Y), !.

% sur chaque appel : la preuve telle quelle ; sur un appel sur Pas : les altérations de la preuve, du K, et la négation ajoutée (au plus
% NbNeg graphes niés par appel : l'ancien vérificateur y est très lent sur un grand K)
un_fichier(Pas, NbNeg, F, Acc0, Acc) :-
    lire_appels(F, Appels), Appels \== [],
    file_base_name(F, Nom),
    foldl(un_appel(Pas, NbNeg, Nom), Appels, 0-Acc0, _-Acc),
    Acc = acc(A, R, E), length(E, NE), format(user_error, "% ~w : cumul ~d acceptees, ~d rejetees, ~d ecarts~n", [Nom, A, R, NE]).
un_appel(Pas, NbNeg, Nom, appel(K, G, Q, LQ, P), N0-A0, N-A) :-
    N is N0+1,
    compare_appel(K, G, Q, LQ, P, Nom/N0/origine, A0, A1),
    (   N0 mod Pas =:= 0
    ->  compare_alterees(K, G, Q, LQ, P, Nom/N0, A1, A2),
        findall(Alt-Pair, ( pas_cite(K, P, Pair), member(Alt, [sans, retourne, propose]) ), Alts),
        foldl(compare_derive(K, G, Q, LQ, P, Nom/N0), Alts, A2, A3),
        findall(Gn-Pn, graphe_nie(G, P, Gn, Pn), Ns0), premiers(NbNeg, Ns0, Ns),
        compare_niees(K, Q, LQ, Nom/N0, Ns, A3, A)
    ;   A = A1 ).
compare_derive(K, G, Q, LQ, P, Origine, Alt-Pair, A0, A) :-
    derive(K, Alt, Pair, M), compare_appel(M, G, Q, LQ, P, Origine/Alt, A0, A).
premiers(N, L, P) :- length(L, Len), M is min(N, Len), length(P, M), append(P, _, L).

:- begin_tests(verificateur_p2_documents_reels, [condition(donnees_reelles(_, _))]).

test(appels_captures, [true(Ec-Ca == []-oui)]) :-
    donnees_reelles(Dir, Dk), ici(Ici), directory_file_path(Ici, '../../oedipamaas/k/connaissances_k.pl', Fk), use_module(Fk, []),
    connaissances_k:charger(Dk),
    atom_concat(Dir, '/*.appels', Motif), expand_file_name(Motif, Fichiers), Fichiers \== [],
    ( getenv('OEDIPAMAAS_PAS_ALTERATIONS', Pa) -> atom_number(Pa, Pas) ; Pas = 10 ), must_be(positive_integer, Pas),
    ( getenv('OEDIPAMAAS_NEGATIONS', Ng) -> atom_number(Ng, NbNeg) ; NbNeg = 0 ), must_be(nonneg, NbNeg),
    foldl(un_fichier(Pas, NbNeg), Fichiers, acc(0, 0, []), Acc), bilan(documents_reels, Acc), Acc = acc(A, R, Ec),
    ( A > 0, R > 0 -> Ca = oui ; Ca = non(A, R) ),
    assertion(memos_vides).

:- end_tests(verificateur_p2_documents_reels).
