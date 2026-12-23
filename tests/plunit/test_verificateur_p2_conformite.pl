/*  Vérification indépendante de la piste P2 (docs/mesures/OPTIMISATION_PISTES_2212.md, § 2.2 point 2 et § 4, P2).

    Spécification : le verdict (accepte, ou rejete(Motifs)) de toute preuve est celui du vérificateur de origin/main ; l'ensemble des
    faits rendus par fait_du_couple/6 aussi ; aucun mémo ne survit d'un appel de verifier/6 à l'autre ni ne mêle K, mode, faits promus
    ou nœuds.

    La référence : donnees_verificateur_p2_conformite/verificateur_origine.pl, la sortie telle quelle de
    « git show origin/main:oedipamaas/socle/verificateur.pl » (blob a76e8017, contrôlé par le premier test ; une copie, parce que la CI
    n'a pas l'historique). Elle est chargée dans le module verificateur_origine. Ni la copie figée ni les tests de l'implémenteur ne
    servent d'oracle ni ne sont chargés.

    Groupes : reference, aleatoire (K et preuves tirés au sort), predicats (fermetures et fait_du_couple/6 entremêlés dans un même
    appel), contre_modeles (K construits à la main, verdicts dérivés à la main de docs/NOYAU_0_4.md), memos, reelles (facultatif).

    Graines : les graines fixes 1..OEDIPAMAAS_P2_N (150 par défaut) ; OEDIPAMAAS_GRAINE=G ajoute les graines G..G+N-1. Un écart affiche
    la graine et la preuve.

    Différentiel sur des documents réels (les données sont hors dépôt ; sauté sans les trois variables) : OEDIPAMAAS_P2_BASE (base
    compilée), OEDIPAMAAS_P2_K (dossier d'un K compilé, ou « historique »), OEDIPAMAAS_P2_ENTREE (JSONL). La commande est lancée, chaque
    appel de verifier/6 est relevé puis rejoué avec les deux vérificateurs, tel quel puis altéré (un appel sur OEDIPAMAAS_P2_PAS, 10 par
    défaut, au plus OEDIPAMAAS_P2_ALTERES appels altérés ; OEDIPAMAAS_P2_NEG mots niés par appel altéré, 1 par défaut ; OEDIPAMAAS_P2_LIMITE et OEDIPAMAAS_P2_JOURNAL).

    Mutation : OEDIPAMAAS_P2_SOUS_TEST=FICHIER charge FICHIER (un mutant, module verificateur) à la place du vérificateur.  */
:- module(test_verificateur_p2_conformite, []).
:- encoding(utf8).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(sha)).
:- use_module(library(readutil)).
:- use_module(library(prolog_wrap)).
:- use_module(library(time)).
:- use_module(library(solution_sequences)).
:- use_module('../../oedipamaas/socle/satisfaction_reference').
:- use_module('../../oedipamaas/socle/alias_refutes').

:- dynamic ici/1.
:- prolog_load_context(directory, D), assertz(ici(D)).

% --- chargement des deux vérificateurs -------------------------------------------------------------------------------

socle(F) :- ici(D), atom_concat(D, '/../../oedipamaas/socle/', F0), absolute_file_name(F0, F1), atom_concat(F1, '/', F).

fichier_origine(F) :- ici(D), atom_concat(D, '/donnees_verificateur_p2_conformite/verificateur_origine.pl', F).

% le source est lu puis chargé comme s'il était dans oedipamaas/socle (ses use_module relatifs s'y résolvent)
charger_source(Fichier, NomVirtuel, Remplacements) :-
    read_file_to_string(Fichier, S0, [encoding(utf8)]),
    foldl([A-B, X0, X1]>>remplacer_une(X0, A, B, X1), Remplacements, S0, S),
    socle(Dir), atom_concat(Dir, NomVirtuel, Chemin),
    setup_call_cleanup(open_string(S, St), load_files(Chemin, [stream(St), silent(true)]), close(St)).
remplacer_une(S0, A, B, S) :-
    once(sub_string(S0, Av, L, _, A)), sub_string(S0, 0, Av, _, D), Ap is Av + L, sub_string(S0, Ap, _, 0, F),
    atomics_to_string([D, B, F], S).

charger_les_deux :-
    fichier_origine(FO),
    charger_source(FO, 'verificateur_origine_p2.pl', [":- module(verificateur," - ":- module(verificateur_origine,"]),
    (   getenv('OEDIPAMAAS_P2_SOUS_TEST', M), M \== ''
    ->  charger_source(M, 'verificateur_sous_test_p2.pl', [])
    ;   socle(Dir), atom_concat(Dir, 'verificateur.pl', F), load_files(F, [silent(true), imports([])])
    ).
:- initialization(charger_les_deux, now).

% --- la comparaison --------------------------------------------------------------------------------------------------

:- dynamic compte/2, motif/1, ecart/2, note/2.

reinitialiser :- retractall(compte(_, _)), retractall(motif(_)), retractall(ecart(_, _)), retractall(note(_, _)).

incr(Cle) :- ( retract(compte(Cle, N0)) -> true ; N0 = 0 ), N is N0 + 1, assertz(compte(Cle, N)).
total(Cle, N) :- ( compte(Cle, N) -> true ; N = 0 ).

issue(M, K, G, Q, LQ, P, I) :-
    copy_term(t(G, Q, LQ, P), t(G1, Q1, LQ1, P1)),
    (   catch(M:verifier(K, G1, Q1, LQ1, P1, V), E, true)
    ->  ( nonvar(E) -> I = erreur(E) ; I = V )
    ;   I = echec
    ).

% compare(+Source, +K, +G, +Q, +LQ, +P) : les deux vérificateurs, verdict et motifs identiques
compare_(Source, K, G, Q, LQ, P) :-
    issue_bornee(verificateur_origine, K, G, Q, LQ, P, Io),
    (   Io == delai -> incr(Source-non_comparee_delai)        % compté, jamais tenu pour identique
    ;   issue_bornee(verificateur, K, G, Q, LQ, P, In), compare_issues(Source, K, G, Q, LQ, P, Io, In) ).

% OEDIPAMAAS_P2_LIMITE=S (documents réels) : un appel de la référence de plus de S secondes n'est pas comparé, et il est compté
issue_bornee(M, K, G, Q, LQ, P, I) :-
    (   getenv('OEDIPAMAAS_P2_LIMITE', A), atom_number(A, S), M == verificateur_origine
    ->  catch(call_with_time_limit(S, issue(M, K, G, Q, LQ, P, I0)), time_limit_exceeded, I0 = delai),
        ( I0 = erreur(time_limit_exceeded) -> I = delai ; I = I0 )
    ;   issue(M, K, G, Q, LQ, P, I) ).

compare_issues(Source, K, G, Q, LQ, P, Io, In) :-
    (   Io == accepte -> incr(Source-acceptee)
    ;   Io = rejete(Rs) -> incr(Source-rejetee), forall(member(R, Rs), ( motif(R) -> true ; assertz(motif(R)) )),
                           ( Rs == [incompatibilites] -> incr(inc_seule) ; true )
    ;   incr(Source-autre) ),
    (   Io =@= In -> true
    ;   assertz(ecart(Source, e(K, G, Q, LQ, P, origine(Io), nouveau(In)))) ).

bilan(Titre) :-
    findall(S-N, compte(S, N), L0), msort(L0, L), findall(M, motif(M), Ms0), sort(Ms0, Ms),
    format(user_error, "~n~w : ~w~n  motifs de rejet rencontrés : ~w~n", [Titre, L, Ms]),
    findall(T, note(T, _), Ts0), sort(Ts0, Ts),
    forall(member(T, Ts), ( aggregate_all(count, note(T, _), N), format(user_error, "  ~w : ~d~n", [T, N]) )).

aucun_ecart :-
    findall(S-E, ecart(S, E), Es),
    (   Es == [] -> true
    ;   length(Es, N), format(user_error, "~n~d écart(s) ; les premiers :~n", [N]),
        forall(limit(3, member(S-E, Es)), ( format(user_error, "source ~w~n", [S]), print_term(E, [output(user_error)]), nl(user_error) )),
        fail
    ).

% --- les K -----------------------------------------------------------------------------------------------------------

interface_k([sens/4, concept/1, sous/2, inclus/2, exhaustif/1, fondement/2, perimetre/1, version/1, cle_de_nom/2,
             designe/3, alias/2, distincts/3, retenu/3, lexique_partiel/1, arete_liee/2]).

vider_k(M) :- forall(( interface_k(Is), member(N/A, Is) ), ( dynamic(M:N/A), functor(H, N, A), retractall(M:H) )).

% k_construire(+Module, +Version, +Faits) : Faits = Fondement-Fait, Fondement : att | post | prop | cont, ou lie(F) (un pas inclus
% que K:inclus(A, B) n'énumère pas A libre) ; lexique(L) : lexique partiel ; retenu_(L, C, W)
k_construire(M, V, Faits) :-
    vider_k(M),
    assertz(M:perimetre(essai)), assertz(M:version(V)),
    assertz((M:cle_de_nom(Nm, C) :- upcase_atom(Nm, C))),
    maplist(ajouter_fait(M), Faits).

ajouter_fait(M, lexique(L)) :- !, assertz(M:lexique_partiel(L)).
ajouter_fait(M, retenu_(L, C, W)) :- !, assertz(M:retenu(L, C, W)).
ajouter_fait(M, lie(Fo)-inclus(A, B)) :- !,
    (   clause(M:inclus(_, _), (nonvar(_), _)) -> true ; assertz((M:inclus(X, Y) :- nonvar(X), M:arete_liee(X, Y))) ),
    assertz(M:arete_liee(A, B)), assertz(M:sous(A, B)), noeuds_de(M, inclus(A, B)), fondement_de(Fo, inclus(A, B), Fd),
    assertz(M:fondement(inclus(A, B), Fd)).
ajouter_fait(M, Fo-F) :-
    fondement_de(Fo, F, Fd),
    (   F = inclus(A, B) -> assertz(M:inclus(A, B)), assertz(M:sous(A, B)) ; assertz(M:F) ),
    ( M:fondement(F, _) -> true ; assertz(M:fondement(F, Fd)) ),
    noeuds_de(M, F).

noeuds_de(M, F) :- forall(noeud_de(F, N), ( M:concept(N) -> true ; assertz(M:concept(N)) )).
noeud_de(sens(_, _, _, N), N).
noeud_de(inclus(A, B), N) :- ( N = A ; N = B ).
noeud_de(sous(A, B), N) :- ( N = A ; N = B ).

fondement_de(att, _, attestee(prov(essai))).
fondement_de(post, _, postulat(j_essai, prov(essai))).
fondement_de(prop, F, hypothese(connaissance_non_attestee, prov(essai), conditions(L, essai))) :- langue_fait(F, L).
fondement_de(cont, F, hypothese(connaissance_contestee, prov(essai, [j1, j2]), conditions(L, essai))) :- langue_fait(F, L).
langue_fait(sens(L, _, _, _), L) :- !.
langue_fait(exhaustif(sens(L, _, _)), L) :- !.
langue_fait(designe(L, _, _), L) :- !.
langue_fait(exhaustif(designe(L, _)), L) :- !.
langue_fait(_, toutes).

% le mode attestees_seules (NOYAU_0_4.md, point 10) : les seuls faits certains, les mots amputés retenus et sans exhaustif
attestees(Fs, Out) :-
    findall(L-C-W, ( member(Fo-sens(L, C, W, _), Fs), \+ sur(Fo) ), R0), sort(R0, R),
    findall(L-K, ( member(Fo-designe(L, K, _), Fs), \+ sur(Fo) ), D0), sort(D0, D),
    findall(X, ( member(X, Fs), garde(X, R, D) ), F1),
    findall(retenu_(L, C, W), member(L-C-W, R), F2), append(F1, F2, Out).
sur(att). sur(post).
garde(lexique(_), _, _) :- !.
garde(Fo-F, R, D) :-
    sur(Fo), \+ ( F = exhaustif(sens(L, C, W)), memberchk(L-C-W, R) ), \+ ( F = exhaustif(designe(L, K)), memberchk(L-K, D) ).

% --- les graphes et les preuves --------------------------------------------------------------------------------------

graphe(Fs, Negs, G) :-
    findall(Qs, ( member(F, Fs), assertion_id(F, A), qualifs(A, Negs, Qs) ), Qss), append(Qss, Qs1),
    findall(passage(P, 0, 1), ( member(F, Fs), assertion_id(F, _), arg(_, F, P), atom(P), sub_atom(P, 0, 2, _, p_) ), Ps0),
    sort(Ps0, Ps),
    append([[texte("x"), doc(fr, inconnu)], Fs, Qs1, Ps], G).
assertion_id(entite(A, _, _), A). assertion_id(nom(A, _, _, _), A).
qualifs(A, Negs, [polarite(A, Po), modalite(A, affirme), portee(A, represente), enonciateur(A, auteur)]) :-
    ( memberchk(A, Negs) -> Po = neg ; Po = pos ).

hachage(G, H) :- msort(G, Gs), variant_sha1(Gs, H).

versions_de(K, G, LQ, [noyau('noyau 0.4'), connaissances(V), graphe(H), langues(fr, LQ)]) :- K:version(V), hachage(G, H).

% recalcul(+K, +G, +LQ, +P, -P2) : P avec les versions de (K, G) et exactement les hypothèses que la référence (le vérificateur
% d'origine) demande à ses justifications : des preuves qui passent le contrôle des hypothèses et atteignent V7 et V6
recalcul(K, G, LQ, preuve(Id, _, Rg, S, Js, _), preuve(Id, Vs, Rg, S, Js, Hs)) :-
    versions_de(K, G, LQ, Vs),
    C = c(K, G, fr, LQ, []),
    findall(H, ( member(j(_, A, Ap), Js), verificateur_origine:atome(A),
                 catch(verificateur_origine:hyp_requise(C, S, A, Ap, H), _, fail) ), H1),
    findall(H, ( member(j(_, Co, contrainte(J)), Js),
                 catch(verificateur_origine:hyp_de_contrainte(C, S, Co, J, H), _, fail) ), H2),
    append(H1, H2, H0), sort(H0, Hs).

% les preuves du moteur de référence (un K invalide ou une erreur : aucune, notée)
preuves_ref(K, G, Q, LQ, Ps) :-
    (   catch(call_with_time_limit(20, preuves_reference(K, G, Q, [langue_requete(LQ)], Ps0)), E, true)
    ->  ( nonvar(E) -> assertz(note(reference_en_erreur, E)), Ps = [] ; Ps = Ps0 )
    ;   assertz(note(reference_en_echec, Q)), Ps = []
    ).

% --- les altérations ---------------------------------------------------------------------------------------------------

% alteration(+Noeuds, +K, +P, -Nom, -P2) : P2, la preuve P altérée
alteration(_, _, preuve(I, [N, V, H, L], R, S, J, Hs), Nom, preuve(I, Vs, R, S, J, Hs)) :-
    member(Nom-Vs, [ versions_graphe-[N, V, graphe(x), L], versions_k-[N, connaissances(autre), H, L],
                     langues-[N, V, H, langues(fr, fr)] ]).
alteration(_, _, preuve(I, V, R, S, J, Hs), hypothese_retiree, preuve(I, V, R, S, J, Hs2)) :- select(_, Hs, Hs2).
alteration(_, _, preuve(I, V, R, S, J, Hs), fait_promu_manquant, preuve(I, V, R, S, J, Hs2)) :-
    exclude([hyp(_, connaissance(_, _, _))]>>true, Hs, Hs2), Hs2 \== Hs.
alteration(Ns, K, preuve(I, V, R, S, J, Hs), fait_promu_ajoute, preuve(I, V, R, S, J, Hs2)) :-
    member(A, Ns), member(B, Ns), K:inclus(A, B), K:fondement(inclus(A, B), hypothese(N, P, Cd)),
    \+ memberchk(hyp(N, connaissance(inclus(A, B), P, Cd)), Hs),
    sort([hyp(N, connaissance(inclus(A, B), P, Cd))|Hs], Hs2).
alteration(Ns, _, preuve(I, V, R, S, J, Hs), fait_promu_etranger, preuve(I, V, R, S, J, Hs2)) :-
    random_member(A, Ns), random_member(B, Ns),
    sort([hyp(connaissance_non_attestee, connaissance(inclus(A, B), prov(essai), conditions(toutes, essai)))|Hs], Hs2).
alteration(_, _, preuve(I, V, R, S, J, Hs), nature_changee, preuve(I, V, R, S, J, Hs2)) :-
    select(hyp(N, Ct), Hs, Rest), member(N2, [lecture_sens, connaissance_non_attestee, connaissance_contestee]), N2 \== N,
    sort([hyp(N2, Ct)|Rest], Hs2).
alteration(Ns, _, preuve(I, V, R, S, J, Hs), faits_de_negation, preuve(I, V, R, S, J, Hs2)) :-
    select(hyp(N, negation_non_etablie(L, A, Fs)), Hs, Rest),
    (   select(_, Fs, Fs2)
    ;   random_member(X, Ns), random_member(Y, Ns), sort([inclus(X, Y)|Fs], Fs2), Fs2 \== Fs ),
    sort([hyp(N, negation_non_etablie(L, A, Fs2))|Rest], Hs2).
alteration(_, _, preuve(I, V, R, S, J, Hs), hypotheses_doublees, preuve(I, V, R, S, J, Hs2)) :- Hs = [H|_], Hs2 = [H|Hs].
alteration(_, _, preuve(I, V, R, S, J, Hs), sigma, preuve(I, V, R, S2, J, Hs)) :-
    select(X-E, S, Rest), member(E2, [e1, e2, e4]), E2 \== E, S2 = [X-E2|Rest].
alteration(_, _, preuve(I, V, R, S, J, Hs), regime, preuve(I, V, R2, S, J, Hs)) :- member(R2, [figuration, classement]), R2 \== R.
alteration(_, _, preuve(I, V, R, S, J, Hs), chemin_formule, preuve(I, V, R, S, J2, Hs)) :-
    select(j(C, A, Ap), J, J0), member(C2, [[], [1], [2], [1, 1]]), C2 \== C, J2 = [j(C2, A, Ap)|J0].
alteration(Ns, _, preuve(I, V, R, S, J, Hs), Nom, preuve(I, V, R, S, J2, Hs)) :-
    append(Av, [j(C, A, appui(As, E, P, Lien))|Ap], J), lien_altere(Ns, Lien, Nom, Lien2),
    append(Av, [j(C, A, appui(As, E, P, Lien2))|Ap], J2).

lien_altere(Ns, couverture(W, S0, Chs), Nom, couverture(W, S0, Chs2)) :-
    append(X, [Ch|Y], Chs), chemin_altere(Ns, Ch, Nom, Ch2), append(X, [Ch2|Y], Chs2).
lien_altere(_, couverture(W, S0, Chs), chemin_retire, couverture(W, S0, Chs2)) :- select(_, Chs, Chs2).
lien_altere(Ns, couverture(W, S0, Chs), temoin, couverture(W, S2, Chs)) :- member(S2, Ns), S2 \== S0.
lien_altere(_, couverture(W, _, [Ch|_]), couverture_en_chemin, chemin(W, Ch)).
lien_altere(_, chemin(W, Ch), chemin_en_couverture, couverture(W, S0, [Ch])) :- Ch = [S0|_].
lien_altere(Ns, chemin(W, Ch), Nom, chemin(W, Ch2)) :- chemin_altere(Ns, Ch, Nom, Ch2).
lien_altere(Ns, designation(C, I, Chs), Nom, designation(C, I, Chs2)) :-
    append(X, [Ch|Y], Chs), chemin_altere(Ns, Ch, Nom, Ch2), append(X, [Ch2|Y], Chs2).
lien_altere(_, designation(C, _, [Ch|_]), designation_en_chaine, designation_chaine(C, Ch)).
lien_altere(_, designation_chaine(C, _), designation_en_cle, designation_par_cle(C)).
lien_altere(Ns, designation_chaine(C, Ch), Nom, designation_chaine(C, Ch2)) :- chemin_altere(Ns, Ch, Nom, Ch2).
lien_altere(_, designation_par_cle(C), cle_en_chaine, designation_chaine(C, [i1])).

chemin_altere(_, Ch, pas_retire, Ch2) :- Ch = [_, _|_], select(_, Ch, Ch2).
chemin_altere(_, Ch, pas_inverse, Ch2) :- Ch = [_, _|_], reverse(Ch, Ch2).
chemin_altere(Ns, Ch, pas_ajoute, Ch2) :- random_member(N, Ns), append(X, Y, Ch), Y \== [], append(X, [N|Y], Ch2).
chemin_altere(Ns, Ch, pas_prolonge, Ch2) :- member(N, Ns), append(Ch, [N], Ch2).

% au plus N altérations, tirées au sort
alterations(Ns, K, P, N, L) :-
    findall(Nom-P2, ( alteration(Ns, K, P, Nom, P2), P2 \== P ), L0),
    random_permutation(L0, L1), length(L1, Len), M is min(N, Len), length(L, M), append(L, _, L1).

% --- le générateur ---------------------------------------------------------------------------------------------------

mot_fr(chien). mot_fr(canide). mot_fr(animal). mot_fr(meuble).
mot_en(dog). mot_en(beast). mot_en(thing).

chance(P) :- random(X), X < P.
tirer_fondement(F) :- random(X), ( X < 0.55 -> F = att ; X < 0.6 -> F = post ; X < 0.9 -> F = prop ; F = cont ).
certain_surtout(F) :- ( chance(0.8) -> F = att ; tirer_fondement(F) ).

% Style : compile (nœuds atomes, tous les pas énumérables), mixte (des pas non énumérables A libre), entier (K historique : nœuds
% entiers, inclus/2 demande un premier argument entier)
generer_k(Style, Noeuds, Faits) :-
    random_between(4, 7, NbN), numlist(1, NbN, Is),
    ( Style == entier -> maplist([I, N]>>(N is 100000 + I), Is, Noeuds) ; maplist([I, N]>>atom_concat(n, I, N), Is, Noeuds) ),
    random_permutation(Noeuds, Perm), random_between(3, NbN, Lc), length(Chaine, Lc), append(Chaine, _, Perm),
    findall(A-B, ( append(_, [A, B|_], Chaine), chance(0.85) ), E1),
    findall(A-B, ( member(A, Chaine), member(B, Chaine), A \== B, chance(0.08) ), E2),       % raccourcis et retours (cycles)
    ( chance(0.4), last(Chaine, Z), Chaine = [Y|_], Y \== Z -> E3 = [Z-Y] ; E3 = [] ),
    ( chance(0.1) -> random_member(U, Chaine), E4 = [U-U] ; E4 = [] ),
    append([E1, E2, E3, E4], E0), sort(E0, Es),
    findall(Fait, ( member(A-B, Es), fait_pas(Style, A, B, Fait) ), FPas0),
    ( FPas0 = [Fd-inclus(X, Y)|_], chance(0.2) -> FPas = [Fd-inclus(X, Y)|FPas0] ; FPas = FPas0 ),  % un pas énuméré deux fois
    findall(F, ( member(W, [chien, canide, animal, meuble]), faits_sens(fr, W, Chaine, Noeuds, F) ), FFr0), append(FFr0, FFr),
    findall(F, ( member(W, [dog, beast, thing]), faits_sens(en, W, Chaine, Noeuds, F) ), FEn0), append(FEn0, FEn),
    faits_noms(FNoms),
    findall(lexique(L), ( member(L, [fr, en]), chance(0.08) ), Lex),
    append([FPas, FFr, FEn, FNoms, Lex], Faits).

fait_pas(Style, A, B, Fait) :-
    tirer_fondement(Fo),
    (   Style == mixte, chance(0.3) -> Fait = lie(Fo)-inclus(A, B)
    ;   chance(0.12) -> Fait = Fo-sous(A, B)
    ;   Fait = Fo-inclus(A, B) ).

faits_sens(L, W, Chaine, Noeuds, Fs) :-
    ( chance(0.06) -> Ss = [] ; chance(0.75) -> noeud_tire(W, Chaine, Noeuds, S), Ss = [S]
    ; noeud_tire(W, Chaine, Noeuds, S1), noeud_tire(W, Chaine, Noeuds, S2), sort([S1, S2], Ss) ),
    findall(Fo-sens(L, n, W, S), ( member(S, Ss), certain_surtout(Fo) ), F1),
    (   Ss == [] -> Fs = F1
    ;   chance(0.75) -> Fs = [att-exhaustif(sens(L, n, W))|F1]
    ;   chance(0.3) -> Fs = [prop-exhaustif(sens(L, n, W))|F1]
    ;   Fs = F1 ).
% la chaîne va du plus étroit au plus large : les mots du texte « chien, canide » et « dog » prennent le bas, les autres le haut
bas(chien). bas(canide). bas(dog).
noeud_tire(W, Chaine, Noeuds, N) :-
    length(Chaine, L), M is (L + 1) // 2, length(Bas, M), append(Bas, Haut0, Chaine),
    ( Haut0 == [] -> Haut = Chaine ; Haut = Haut0 ),
    ( chance(0.1) -> random_member(N, Noeuds) ; chance(0.15) -> random_member(N, Chaine)
    ; bas(W) -> random_member(N, Bas) ; random_member(N, Haut) ).

% des individus i1, i2 (et i3) pour JEAN, des alias (certains ou non), des distinctions (alias réfutés possibles)
faits_noms(Fs) :-
    certain_surtout(F1), certain_surtout(F2), tirer_fondement(Fa), tirer_fondement(Fb),
    ( sur(F1) -> P1 = 0.6 ; P1 = 0.05 ), ( sur(F2) -> P2 = 0.6 ; P2 = 0.05 ),
    findall(F, ( F = F1-designe(fr, 'JEAN', i1)
               ; chance(0.8), F = F2-designe(en, 'JEAN', i2)
               ; chance(0.2), F = att-designe(en, 'JEAN', i3)
               ; chance(P1), F = att-exhaustif(designe(fr, 'JEAN'))
               ; chance(P2), F = att-exhaustif(designe(en, 'JEAN'))
               ; chance(0.6), F = Fa-alias(i1, i2)
               ; chance(0.3), F = Fb-alias(i2, i3)
               ; chance(0.25), F = att-distincts(i1, i3, src_essai)
               ; chance(0.2), F = att-distincts(i1, i2, src_essai), \+ sur(Fa)
               ; chance(0.3), F = att-designe(fr, 'PAUL', i3)
               ), Fs).

generer_graphe(G, G2s) :-
    findall(W, mot_fr(W), Ws),
    random_member(W1, [chien, chien, chien, canide, canide, animal, meuble]),
    random_member(W2, [animal, animal, meuble, meuble, canide, chien]), random_member(W3, Ws), random_member(W4, Ws),
    E0 = [entite(e1, W1, p_1), entite(e2, W2, p_2)],
    ( chance(0.35) -> E1 = [entite(e3, W3, p_3)], Ng1 = [e3] ; E1 = [], Ng1 = [] ),
    ( chance(0.3) -> E2 = [entite(e4, W4, p_4)|D], ( chance(0.5) -> D = [distinct(e1, e4)] ; D = [] ) ; E2 = [] ),
    ( chance(0.5) -> E3 = [nom(a1, e1, 'Jean', p_1)] ; E3 = [] ),
    ( chance(0.15) -> E4 = [entite(e5, W1, p_5), nom(a5, e5, 'Jean', p_5)], Ng2 = [a5] ; E4 = [], Ng2 = [] ),
    ( chance(0.7) -> Ng0 = [e2] ; Ng0 = [] ),
    append([E0, E1, E2, E3, E4], Ass), append([Ng0, Ng1, Ng2], Negs),
    graphe(Ass, Negs, G),
    % des variantes du graphe où une négation est ajoutée (une entité niée d'un autre mot)
    findall(G2, ( member(Wn, Ws), append(Ass, [entite(e9, Wn, p_9)], Ass2), graphe(Ass2, [e9|Negs], G2) ), G2s).

generer_requete(Noeuds, Q) :-
    tirer_type(Noeuds, T1), tirer_type(Noeuds, T2),
    random_between(1, 10, C),
    (   C =< 4 -> F = type(v(x), T1)
    ;   C =:= 5 -> F = et([type(v(x), T1), type(v(y), T2), distincts(v(x), v(y))])
    ;   C =:= 6 -> F = ou([type(v(x), T1), type(v(x), T2)])
    ;   C =:= 7 -> F = genre(T1)
    ;   C =:= 8 -> F = et([type(v(x), T1), nom(v(x), ['JEAN'])])
    ;   C =:= 9 -> F = nom(v(x), ['JEAN'])
    ;   F = et([type(v(x), T1), type(v(x), T2), meme(v(x), v(x))]) ),
    Q = requete(q, F).
tirer_type(Noeuds, T) :- ( chance(0.2) -> random_member(T, Noeuds) ; findall(W, mot_en(W), Ws), random_member(T, Ws) ).

graines(Gs) :-
    ( getenv('OEDIPAMAAS_P2_N', A), atom_number(A, N) -> true ; N = 150 ),
    numlist(1, N, Fixes),
    (   getenv('OEDIPAMAAS_GRAINE', B), atom_number(B, G0)
    ->  G1 is G0 + N - 1, numlist(G0, G1, Var), append(Fixes, Var, Gs),
        format(user_error, "graines variables : OEDIPAMAAS_GRAINE=~d~n", [G0])
    ;   Gs = Fixes ).

style_de(Graine, St) :- R is Graine mod 8, ( R =:= 0 -> St = entier ; R =:= 1 -> St = mixte ; St = compile ).

un_cas(Graine) :-
    set_random(seed(Graine)),
    style_de(Graine, Style),
    generer_k(Style, Noeuds, Faits),
    atomic_list_concat([gen_p2_, Graine, '_c'], Kc), atomic_list_concat([gen_p2_, Graine, '_a'], Ka),
    atomic_list_concat([gen_p2_, Graine, '_t'], Kt),
    k_construire(Kc, gen(Graine, complet), Faits),
    attestees(Faits, FaitsA), k_construire(Ka, gen(Graine, attestees), FaitsA),
    % le même K, fondements retirés au sort vers ou depuis le certain (même version : seul le contenu change)
    maplist(changer_fondement, Faits, FaitsT), k_construire(Kt, gen(Graine, complet), FaitsT),
    generer_graphe(G, G2s0), random_permutation(G2s0, G2p), G2p = [Ga, Gb|_],
    findall(Q, ( between(1, 3, _), generer_requete(Noeuds, Q) ), Qs0), sort(Qs0, Qs),
    ( chance(0.15) -> LQ = fr ; LQ = en ),
    forall(member(Q, Qs), un_cas_requete(Noeuds, [Kc, Ka, Kt], G, [Ga, Gb], Q, LQ)),
    maplist(k_oublier, [Kc, Ka, Kt]).

k_oublier(K) :- oublier_k_moins(K), vider_k(K).

changer_fondement(Fo-F, Fo2-F) :- F \= designe(_, _, _), F \= alias(_, _), F \= distincts(_, _, _), Fo \= lie(_), chance(0.25), !,
    ( sur(Fo) -> Fo2 = prop ; Fo2 = att ).
changer_fondement(X, X).

un_cas_requete(Noeuds, [Kc, Ka, Kt], G, G2s, Q, LQ) :-
    findall(K-Ps, ( member(K, [Kc, Ka]), preuves_ref(K, G, Q, LQ, Ps0), prendre(6, Ps0, Ps) ), L),
    findall(K-P, ( member(K-Ps, L), member(P, Ps) ), KPs),
    % des preuves de base même quand la référence n'en rend pas (graphe nié) : celles des graphes sans négation
    (   member(neg_retiree, [neg_retiree]), G0 = G, sans_negation(G0, Gpos), Gpos \== G,
        preuves_ref(Kc, Gpos, Q, LQ, Pp0), prendre(4, Pp0, Pp), Pp \== []
    ->  findall(Kc-P2, ( member(P, Pp), recalcul(Kc, G, LQ, P, P2) ), KPn) ; KPn = [] ),
    forall(member(K-P, KPs), une_preuve(origine_reference, Noeuds, [Kc, Ka, Kt], K, G, G2s, Q, LQ, P)),
    forall(( member(K-P, KPn), \+ memberchk(K-P, KPs) ), une_preuve(positive_recalculee, Noeuds, [Kc, Ka, Kt], K, G, G2s, Q, LQ, P)).

sans_negation(G, Gp) :- maplist(positive, G, Gp).
positive(polarite(A, neg), polarite(A, pos)) :- !.
positive(X, X).

prendre(N, L, L2) :- length(L, Len), M is min(N, Len), length(L2, M), append(L2, _, L).

une_preuve(Source, Noeuds, Ks, K, G, G2s, Q, LQ, P) :-
    Ks = [Kc, _, _],
    incr(preuves_de_base),
    compare_(Source, K, G, Q, LQ, P),
    P = preuve(_, _, _, _, _, Hs),
    ( memberchk(hyp(_, negation_non_etablie(_, _, _)), Hs) -> incr(base_avec_negation_non_etablie) ; true ),
    ( memberchk(hyp(_, connaissance(inclus(_, _), _, _)), Hs) -> incr(base_avec_inclus_promu) ; true ),
    % altérations de la preuve
    alterations(Noeuds, Kc, P, 30, Al),
    forall(member(Nom-P2, Al), ( incr(alteration-Nom), compare_(alteree, K, G, Q, LQ, P2) )),
    % deux altérations à la suite
    forall(( member(_-P1, Al), chance(0.15), alterations(Noeuds, Kc, P1, 1, [_-P3]) ),
           compare_(alteree_deux_fois, K, G, Q, LQ, P3)),
    % les autres K (mode, fondements changés), K⁻ : la preuve telle quelle puis versions et hypothèses recalculées
    (   k_sans_alias_refutes(K, Km) -> Km1 = [Km], incr(k_moins) ; Km1 = [] ),
    subtract(Ks, [K], Autres0), append(Autres0, Km1, Autres),
    forall(member(K2, Autres),
           ( compare_(autre_k, K2, G, Q, LQ, P),
             ( recalcul(K2, G, LQ, P, P4) -> compare_(autre_k_recalcule, K2, G, Q, LQ, P4) ; true ) )),
    % négations ajoutées au graphe : empreinte seule, puis hypothèses recalculées (V7 et INC-4 exercés)
    forall(member(G2, G2s),
           ( recalcul(K, G2, LQ, P, P5) ->
                 compare_(graphe_nie_recalcule, K, G2, Q, LQ, P5),
                 versions_de(K, G2, LQ, Vs), P = preuve(I, _, Rg, S, J, Hs0), compare_(graphe_nie, K, G2, Q, LQ, preuve(I, Vs, Rg, S, J, Hs0)),
                 P5 = preuve(_, _, _, _, _, Hs5), append(Hs0, Hs5, H56), sort(H56, H6),
                 compare_(graphe_nie_union, K, G2, Q, LQ, preuve(I, Vs, Rg, S, J, H6))
           ;   true )),
    % langue de la requête changée
    compare_(autre_langue, K, G, Q, es, P).

:- begin_tests(reference).

test(la_reference_est_origin_main) :-
    fichier_origine(F), read_file_to_string(F, S, [encoding(octet)]), string_length(S, N),
    format(string(E), "blob ~d\0~s", [N, S]), sha_hash(E, H, [encoding(octet)]), hex_bytes(Hex, H),
    assertion(Hex == a76e8017faf393fd68a5d00b8d7adf966d367d54).

test(deux_modules_distincts) :-
    assertion(predicate_property(verificateur:verifier(_, _, _, _, _, _), defined)),
    assertion(predicate_property(verificateur_origine:verifier(_, _, _, _, _, _), defined)),
    assertion(\+ predicate_property(verificateur_origine:fermeture(_, _, _, _), defined)).

:- end_tests(reference).

:- begin_tests(aleatoire).

test(verdicts_identiques) :-
    reinitialiser,
    graines(Gs),
    forall(member(G, Gs),
           ( catch(un_cas(G), E, ( format(user_error, "graine ~d : ~q~n", [G, E]), throw(E) )) -> true
           ; format(user_error, "graine ~d en échec~n", [G]), fail )),
    bilan(aleatoire),
    aucun_ecart,
    % couverture (d'après la seule référence) : le générateur doit exercer les deux verdicts, les négations et INC-4. Les seuils
    % sont ceux des 150 graines par défaut : avec moins (OEDIPAMAAS_P2_N), ils ne sont pas contrôlés, et c'est dit
    length(Gs, NG),
    (   NG >= 150 -> couverture
    ;   format(user_error, "couverture non contrôlée : ~d graines (< 150)~n", [NG]) ).

couverture :-
    total(origine_reference-acceptee, A), assertion(A > 100),
    total(alteree-rejetee, R), assertion(R > 1000),
    total(alteree-acceptee, AA), assertion(AA > 50),
    total(base_avec_negation_non_etablie, NNE), assertion(NNE > 20),
    total(base_avec_inclus_promu, IP), assertion(IP > 20),
    total(inc_seule, IS), assertion(IS > 5),
    forall(member(M, [versions, chemins, sigma, liens, fondements, hypotheses, pas_d_appui_negatif, incompatibilites]),
           assertion(motif(M))).

:- end_tests(aleatoire).

% --- les prédicats, entremêlés dans un même appel ----------------------------------------------------------------------

purger :-
    ( predicate_property(verificateur:vider_memo_recherche, defined) -> verificateur:vider_memo_recherche ; true ).
memo_du_module(verificateur:H) :-
    predicate_property(verificateur:H, dynamic), \+ predicate_property(verificateur:H, imported_from(_)),
    H \= graphe_memo(_, _), predicate_property(verificateur:H, number_of_clauses(N)), N > 0.

solutions(M, atteint(C, Mode, N, S), L) :- findall(x, M:atteint_inclus(C, Mode, N, S), L).
solutions(M, faits(C, FN, FS, N, S), L) :- findall(F, M:fait_du_couple(C, FN, FS, N, S, F), L0), sort(L0, L).

cas_predicats(Graine) :-
    set_random(seed(Graine)), style_de(Graine, Style), generer_k(Style, Noeuds, Faits),
    atomic_list_concat([gen_p2_pred_, Graine], K), k_construire(K, gen(Graine, pred), Faits),
    findall(I, ( member(_-I, Faits), I = inclus(_, _) ), Pas),
    findall(Ex, ( between(1, 3, _), include([_]>>chance(0.5), Pas, Ex0), sort(Ex0, Ex) ), Exs0),
    Exs = [[]|Exs0],
    purger,                               % une seule fois : tout ce qui suit est « un même appel » (même K, mémos gardés)
    forall(between(1, 150, _),
           ( random_member(Ex, Exs), random_member(Mode, [tout, certain]), random_member(N, Noeuds), random_member(S, Noeuds),
             C = c(K, [], fr, en, Ex),
             ( chance(0.5) -> Req = atteint(C, Mode, N, S)
             ; ( chance(0.5) -> FN = [N-f(N)], FS = [S-g(S)] ; FN = [], FS = [] ), Req = faits(C, FN, FS, N, S) ),
             solutions(verificateur_origine, Req, Lo), solutions(verificateur, Req, Ln),
             incr(requete_directe), ( Lo \== [] -> incr(requete_directe_non_vide) ; true ),
             ( Lo == Ln -> true ; assertz(ecart(predicats, e(Graine, Req, origine(Lo), nouveau(Ln)))) ) )),
    purger, vider_k(K).

:- begin_tests(predicats).

test(fermetures_et_faits_du_couple_identiques) :-
    reinitialiser, graines(Gs),
    forall(member(G, Gs), cas_predicats(G)),
    bilan(predicats),
    aucun_ecart,
    total(requete_directe_non_vide, N), assertion(N > 1000).

% des pas dont les extrémités ne sont pas closes (hors du contrat de K, mais la référence les traite)
test(pas_non_clos) :-
    K = p2_non_clos, vider_k(K), assertz(K:perimetre(essai)), assertz(K:version(v)),
    assertz(K:inclus(a, b)), assertz(K:inclus(b, _)),
    assertz((K:fondement(inclus(_, _), hypothese(connaissance_non_attestee, p, conditions(toutes, essai))))),
    C = c(K, [], fr, en, []),
    forall(member(N-S, [a-b, a-z, b-a, z-a]),
           ( solutions(verificateur_origine, faits(C, [], [], N, S), Lo), purger,
             solutions(verificateur, faits(C, [], [], N, S), Ln), purger,
             assertion(Lo =@= Ln) )),
    vider_k(K).

:- end_tests(predicats).

% --- les contre-modèles -----------------------------------------------------------------------------------------------

/*  Le cas de base : « chien » (texte), « dog » au même nœud, « beast » au-dessus ; « pas d'animal ». Le pas chien → animal est
    proposé (hypothèse). Sens et exhaustifs attestés.  */
base_partage([ att-sens(fr, n, chien, n_chien), att-exhaustif(sens(fr, n, chien)),
               att-sens(en, n, dog, n_chien), att-exhaustif(sens(en, n, dog)),
               att-sens(en, n, beast, n_bete), att-exhaustif(sens(en, n, beast)),
               att-sens(fr, n, animal, n_animal), att-exhaustif(sens(fr, n, animal)) ]).

k_cm(Nom, Pas) :- base_partage(B), append(B, Pas, Fs), k_construire(Nom, cm, Fs).

g_cm(G) :- graphe([entite(e1, chien, p_1), entite(e2, animal, p_2)], [e2], G).

h_pas(A, B, hyp(connaissance_non_attestee, connaissance(inclus(A, B), prov(essai), conditions(toutes, essai)))).
h_neg(L, T, Faits, hyp(connaissance_non_attestee, negation_non_etablie(L, type(e1, T), Faits))).

preuve_cm(K, G, T, Chemin, Hs0, requete(q, type(v(x), T)),
          preuve(q, Vs, figuration, [v(x)-e1],
                 [j([], type(v(x), T), appui(e1, e1, p_1, couverture(chien, n_chien, [Chemin])))], Hs)) :-
    versions_de(K, G, en, Vs), sort(Hs0, Hs).

% le verdict attendu est dérivé à la main ; la référence doit le rendre, et le vérificateur sous test aussi
attendu(K, G, Q, P, V) :-
    issue(verificateur_origine, K, G, Q, en, P, Vo), issue(verificateur, K, G, Q, en, P, Vn),
    assertion(Vo == V), assertion(Vn == V).

:- begin_tests(contre_modeles).

% clé sans les faits promus : INC-4 relit la fermeture certaine de n_chien, calculée sans promotion par V5 et V7
test(faits_promus_negatif) :-
    K = cm_promus, k_cm(K, [prop-inclus(n_chien, n_animal), att-inclus(n_animal, n_bete)]), g_cm(G),
    h_pas(n_chien, n_animal, H1), h_neg(fr, chien, [inclus(n_chien, n_animal)], H2),
    preuve_cm(K, G, beast, [n_chien, n_animal, n_bete], [H1, H2], Q, P),
    attendu(K, G, Q, P, rejete([incompatibilites])).

% positif et limite : sans « pas d'animal », la même preuve est acceptée
test(faits_promus_positif) :-
    K = cm_promus_pos, k_cm(K, [prop-inclus(n_chien, n_animal), att-inclus(n_animal, n_bete)]),
    graphe([entite(e1, chien, p_1)], [], G), h_pas(n_chien, n_animal, H1),
    preuve_cm(K, G, beast, [n_chien, n_animal, n_bete], [H1], Q, P),
    attendu(K, G, Q, P, accepte).

% clé sans le mode : la fermeture « certain » de n_chien, calculée d'abord, ne doit pas servir de fermeture « tout »
test(mode_positif) :-
    K = cm_mode, k_cm(K, [prop-inclus(n_chien, n_animal)]), g_cm(G),
    h_neg(fr, chien, [inclus(n_chien, n_animal)], H1), h_neg(en, dog, [inclus(n_chien, n_animal)], H2),
    preuve_cm(K, G, dog, [n_chien], [H1, H2], Q, P),
    attendu(K, G, Q, P, accepte).

test(mode_negatif) :-
    K = cm_mode_neg, k_cm(K, [prop-inclus(n_chien, n_animal)]), g_cm(G),
    preuve_cm(K, G, dog, [n_chien], [], Q, P),
    attendu(K, G, Q, P, rejete([hypotheses])).

% clé sans le nœud : la fermeture de n_bete (atome de la requête) précède celle de n_chien (prémisse du texte)
test(noeud_positif) :-
    K = cm_noeud, k_cm(K, [att-inclus(n_chien, n_bete), prop-inclus(n_chien, n_animal)]), g_cm(G),
    h_neg(fr, chien, [inclus(n_chien, n_animal)], H1),
    preuve_cm(K, G, beast, [n_chien, n_bete], [H1], Q, P),
    attendu(K, G, Q, P, accepte).

% cycle : chien ⊂ x (proposé), x ⊂ chien (attesté), x ⊂ animal (attesté) : la fermeture termine et le fait est le pas proposé
test(cycle_positif) :-
    K = cm_cycle, k_cm(K, [prop-inclus(n_chien, n_x), att-inclus(n_x, n_chien), att-inclus(n_x, n_animal),
                           att-inclus(n_animal, n_animal)]), g_cm(G),
    h_neg(fr, chien, [inclus(n_chien, n_x)], H1), h_neg(en, dog, [inclus(n_chien, n_x)], H2),
    preuve_cm(K, G, dog, [n_chien], [H1, H2], Q, P),
    attendu(K, G, Q, P, accepte).

test(cycle_certain_negatif) :-
    K = cm_cycle_c, k_cm(K, [att-inclus(n_chien, n_x), att-inclus(n_x, n_chien), att-inclus(n_x, n_animal)]), g_cm(G),
    preuve_cm(K, G, dog, [n_chien], [], Q, P),
    attendu(K, G, Q, P, rejete([pas_d_appui_negatif, incompatibilites])).

% mémo non vidé : le même module de K, contenu changé entre deux appels (même version)
test(k_change_entre_deux_appels) :-
    K = cm_change, k_cm(K, [prop-inclus(n_chien, n_animal)]), g_cm(G),
    h_neg(fr, chien, [inclus(n_chien, n_animal)], H1), h_neg(en, dog, [inclus(n_chien, n_animal)], H2),
    preuve_cm(K, G, dog, [n_chien], [H1, H2], Q, P),
    attendu(K, G, Q, P, accepte),
    k_cm(K, [att-inclus(n_chien, n_animal)]),
    attendu(K, G, Q, P, rejete([hypotheses, pas_d_appui_negatif, incompatibilites])),
    preuve_cm(K, G, dog, [n_chien], [], _, P0),
    attendu(K, G, Q, P0, rejete([pas_d_appui_negatif, incompatibilites])),
    k_cm(K, [prop-inclus(n_chien, n_animal)]),
    attendu(K, G, Q, P, accepte),
    attendu(K, G, Q, P0, rejete([hypotheses])),
    k_cm(K, []),
    attendu(K, G, Q, P0, accepte).

% mémo des pas non vidé : le chemin proposé change d'un appel à l'autre (chien → x → animal, puis chien → animal)
test(pas_changes_entre_deux_appels) :-
    K = cm_pas, k_cm(K, [prop-inclus(n_chien, n_x), prop-inclus(n_x, n_animal)]), g_cm(G),
    Fa = [inclus(n_chien, n_x), inclus(n_x, n_animal)], h_neg(fr, chien, Fa, H1), h_neg(en, dog, Fa, H2),
    preuve_cm(K, G, dog, [n_chien], [H1, H2], Q, P),
    attendu(K, G, Q, P, accepte),
    k_cm(K, [prop-inclus(n_chien, n_animal)]),
    h_neg(fr, chien, [inclus(n_chien, n_animal)], H3), h_neg(en, dog, [inclus(n_chien, n_animal)], H4),
    preuve_cm(K, G, dog, [n_chien], [H3, H4], _, P2),
    attendu(K, G, Q, P2, accepte),
    attendu(K, G, Q, P, rejete([hypotheses])).

% deux K différents enchaînés, dans les deux ordres
test(deux_k_enchaines) :-
    k_cm(cm_k1, [prop-inclus(n_chien, n_animal)]), k_cm(cm_k2, [att-inclus(n_chien, n_animal)]), k_cm(cm_k3, []), g_cm(G),
    h_neg(fr, chien, [inclus(n_chien, n_animal)], H1), h_neg(en, dog, [inclus(n_chien, n_animal)], H2),
    preuve_cm(cm_k1, G, dog, [n_chien], [H1, H2], Q, P1), preuve_cm(cm_k2, G, dog, [n_chien], [], Q, P2),
    preuve_cm(cm_k3, G, dog, [n_chien], [], Q, P3),
    forall(member(Ordre, [[1, 2, 3], [3, 2, 1], [2, 1, 3], [1, 3, 2]]),
           forall(member(I, Ordre), cas_k(I, G, Q, [P1, P2, P3]))).
cas_k(1, G, Q, [P, _, _]) :- attendu(cm_k1, G, Q, P, accepte).
cas_k(2, G, Q, [_, P, _]) :- attendu(cm_k2, G, Q, P, rejete([pas_d_appui_negatif, incompatibilites])).
cas_k(3, G, Q, [_, _, P]) :- attendu(cm_k3, G, Q, P, accepte).

% faits promus différents, même K, appels enchaînés dans les deux sens
test(faits_promus_enchaines) :-
    K = cm_promus_seq, k_cm(K, [prop-inclus(n_chien, n_animal), att-inclus(n_animal, n_bete)]), g_cm(G),
    h_pas(n_chien, n_animal, H1), h_neg(fr, chien, [inclus(n_chien, n_animal)], H2), h_neg(en, dog, [inclus(n_chien, n_animal)], H3),
    preuve_cm(K, G, beast, [n_chien, n_animal, n_bete], [H1, H2], Qb, Pb),
    preuve_cm(K, G, dog, [n_chien], [H2, H3], Qd, Pd),
    attendu(K, G, Qd, Pd, accepte), attendu(K, G, Qb, Pb, rejete([incompatibilites])),
    attendu(K, G, Qd, Pd, accepte), attendu(K, G, Qb, Pb, rejete([incompatibilites])).

% un pas que K:inclus(A, B) n'énumère pas A libre (forme du K historique) n'est pas un des faits rendus : la référence ne demande
% alors aucune hypothèse de négation ; l'énumérer par A lié (le prototype verif2) changerait le verdict
test(pas_non_enumerable_positif) :-
    K = cm_lie, k_cm(K, [lie(prop)-inclus(n_chien, n_animal)]), g_cm(G),
    preuve_cm(K, G, dog, [n_chien], [], Q, P),
    attendu(K, G, Q, P, accepte),
    h_neg(fr, chien, [inclus(n_chien, n_animal)], H1), h_neg(en, dog, [inclus(n_chien, n_animal)], H2),
    preuve_cm(K, G, dog, [n_chien], [H1, H2], _, P2),
    attendu(K, G, Q, P2, rejete([hypotheses])),
    C = c(K, [], fr, en, []),
    solutions(verificateur_origine, faits(C, [], [], n_chien, n_animal), Lo), purger,
    solutions(verificateur, faits(C, [], [], n_chien, n_animal), Ln), purger,
    assertion(Lo == []), assertion(Ln == []).

% limite : le pas proposé n'est pas sur un chemin de N à S (au-delà de S) : il n'est pas un des faits rendus
test(pas_au_dela_limite) :-
    K = cm_dela, k_cm(K, [prop-inclus(n_chien, n_animal), prop-inclus(n_animal, n_bete), prop-inclus(n_chien, n_z)]), g_cm(G),
    h_neg(fr, chien, [inclus(n_chien, n_animal)], H1), h_neg(en, dog, [inclus(n_chien, n_animal)], H2),
    preuve_cm(K, G, dog, [n_chien], [H1, H2], Q, P),
    attendu(K, G, Q, P, accepte).

:- end_tests(contre_modeles).

% --- aucun mémo ne survit -----------------------------------------------------------------------------------------------

:- begin_tests(memos).

sans_memo :- findall(H-N, ( memo_du_module(M:H0), functor(H0, H, _), predicate_property(M:H0, number_of_clauses(N)) ), L),
    assertion(L == []).

memo_cas(K, G, Q, P) :-
    k_cm(K, [prop-inclus(n_chien, n_animal), att-inclus(n_animal, n_bete)]), g_cm(G),
    h_pas(n_chien, n_animal, H1), h_neg(fr, chien, [inclus(n_chien, n_animal)], H2),
    preuve_cm(K, G, beast, [n_chien, n_animal, n_bete], [H1, H2], Q, P).

test(vides_apres_acceptation_et_rejet) :-
    K = memo_k, memo_cas(K, G, Q, P),
    verificateur:verifier(K, G, Q, en, P, _), sans_memo,
    verificateur:verifier(K, G, Q, en, pas_une_preuve, _), sans_memo,
    ( verificateur:verifier(K, G, Q, en, P, accepte) -> true ; true ), sans_memo.

% limite : une interruption (budget d'inférences) au milieu d'un appel ne laisse rien, et l'appel suivant, sur un K changé, juge
% comme la référence
test(vides_apres_interruption) :-
    K = memo_int, memo_cas(K, G, Q, P), verificateur:vider_memo_graphes,
    h_neg(fr, chien, [inclus(n_chien, n_animal)], H1), h_neg(en, dog, [inclus(n_chien, n_animal)], H2),
    preuve_cm(K, G, dog, [n_chien], [H1, H2], Qd, Pd),
    issue(verificateur, K, G, Qd, en, Pd, V0), assertion(V0 == accepte),
    reinitialiser,
    forall(between(1, 200, I),
           ( Lim is I * 15,
             k_cm(K, [prop-inclus(n_chien, n_animal), att-inclus(n_animal, n_bete)]),
             catch(call_with_inference_limit(verificateur:verifier(K, G, Q, en, P, _), Lim, R), _, true),
             ( R == inference_limit_exceeded -> incr(interrompus) ; true ),
             sans_memo,
             ( I mod 4 =:= 0
             ->  k_cm(K, [att-inclus(n_chien, n_animal)]),
                 issue(verificateur_origine, K, G, Qd, en, Pd, Vo), issue(verificateur, K, G, Qd, en, Pd, Vn),
                 assertion(Vo == Vn)
             ;   true ) )),
    total(interrompus, N), assertion(N > 20).

% limite : deux fils d'exécution, deux K, en même temps
test(deux_fils) :-
    memo_cas(memo_f1, G, Q, P1),
    k_cm(memo_f2, [prop-inclus(n_chien, n_animal), att-inclus(n_animal, n_bete)]),
    preuve_cm(memo_f2, G, beast, [n_chien, n_animal, n_bete], [], _, P2),
    issue(verificateur_origine, memo_f1, G, Q, en, P1, V1), issue(verificateur_origine, memo_f2, G, Q, en, P2, V2),
    thread_create(boucle(memo_f1, G, Q, P1, V1), T1, []), thread_create(boucle(memo_f2, G, Q, P2, V2), T2, []),
    thread_join(T1, S1), thread_join(T2, S2),
    assertion(S1 == true), assertion(S2 == true).

boucle(K, G, Q, P, V) :- forall(between(1, 300, _), ( verificateur:verifier(K, G, Q, en, P, V0), V0 == V )).

:- end_tests(memos).

% --- les documents réels (facultatif) ------------------------------------------------------------------------------------

reelles_reglees :- forall(member(V, ['OEDIPAMAAS_P2_BASE', 'OEDIPAMAAS_P2_K', 'OEDIPAMAAS_P2_ENTREE']), ( getenv(V, X), X \== '' )).

:- dynamic appel/5.

relever(K, G, Q, LQ, P, Appel) :-
    variant_sha1(K-G-Q-LQ-P, H),
    ( appel_vu(H) -> true ; assertz(appel_vu(H)), assertz(appel(K, G, Q, LQ, P)) ),
    call(Appel).
:- dynamic appel_vu/1.

lancer_commande :-
    getenv('OEDIPAMAAS_P2_BASE', Base), getenv('OEDIPAMAAS_P2_K', Kd), getenv('OEDIPAMAAS_P2_ENTREE', E),
    socle(Dir), atom_concat(Dir, 'oedipamaas.pl', F), use_module(F, []),
    tmp_file_stream(text, Sortie, St), close(St), delete_file(Sortie),
    retractall(appel(_, _, _, _, _)), retractall(appel_vu(_)),
    wrap_predicate(verificateur:verifier(K, G, Q, LQ, P, _), p2_releve, W,
                   test_verificateur_p2_conformite:relever(K, G, Q, LQ, P, W)),
    format(atom(Delai), "~d", [600000]),
    call_cleanup(oedipamaas:main(['--base', Base, '--k', Kd, '--entree', E, '--sortie', Sortie, '--delai-ms', Delai]),
                 unwrap_predicate(verificateur:verifier/6, p2_releve)),
    ( exists_file(Sortie) -> delete_file(Sortie) ; true ).

rejouer(Pas) :-
    findall(a(K, G, Q, LQ, P), appel(K, G, Q, LQ, P), L), length(L, Len),
    format(user_error, "~n~d appels distincts de verifier/6 relevés~n", [Len]),
    % d'abord tous les appels tels quels, puis les altérations (plus coûteuses : la référence sans mémo)
    forall(nth1(I, L, a(K, G, Q, LQ, P)),
           ( compare_(reelle, K, G, Q, LQ, P), ( I mod 100 =:= 0 -> journal(tels_quels(I, Len)) ; true ) )),
    journal(tels_quels(fin, Len)),
    findall(I-A, ( nth1(I, L, A), I mod Pas =:= 0 ), Choisis0),
    ( getenv('OEDIPAMAAS_P2_ALTERES', NA), atom_number(NA, Max) -> true ; Max = 1000000 ),
    random_permutation(Choisis0, Choisis1), prendre(Max, Choisis1, Choisis), length(Choisis, NC),
    forall(nth1(J, Choisis, _-a(K, G, Q, LQ, P)),
           ( alterer_reelle(K, G, Q, LQ, P), ( J mod 10 =:= 0 -> journal(alteres(J, NC)) ; true ) )),
    journal(alteres(fin, NC)).

% OEDIPAMAAS_P2_JOURNAL=FICHIER : l'avancement et les écarts, écrits au fur et à mesure (un rejeu long peut être arrêté)
journal(Etape) :-
    (   getenv('OEDIPAMAAS_P2_JOURNAL', F), F \== ''
    ->  findall(S-N, compte(S, N), L0), msort(L0, L), findall(M, motif(M), Ms0), sort(Ms0, Ms),
        aggregate_all(count, ecart(_, _), NE), statistics(cputime, T),
        setup_call_cleanup(open(F, append, St, [encoding(utf8)]),
                           ( format(St, "etape(~q, cpu(~1f), ecarts(~d), ~q, motifs(~q)).~n", [Etape, T, NE, L, Ms]),
                             forall(limit(5, ecart(S2, E2)), format(St, "ecart(~q, ~q).~n", [S2, E2])) ),
                           close(St))
    ;   true ).

% altérations d'une preuve réelle : la preuve, ses hypothèses, le graphe (négation du mot d'un appui, hypothèses recalculées), K⁻
alterer_reelle(K, G, Q, LQ, P) :-
    P = preuve(_, _, _, _, Js, Hs),
    findall(N, ( member(j(_, _, appui(_, _, _, L)), Js), noeud_du_lien(L, N) ), Ns0), sort(Ns0, Ns1),
    ( Ns1 == [] -> Ns = [x] ; Ns = Ns1 ),
    findall(Nom-P2, limit(400, ( alteration(Ns, K, P, Nom, P2), P2 \== P )), L0),
    random_permutation(L0, L1), prendre(8, L1, Al),
    forall(member(Nom-P2, Al), ( incr(alteration-Nom), compare_(reelle_alteree, K, G, Q, LQ, P2) )),
    ( k_sans_alias_refutes(K, Km) -> compare_(reelle_k_moins, Km, G, Q, LQ, P) ; true ),
    findall(E-W, ( member(j(_, A, appui(E, E, _, _)), Js), A = type(_, _), member(entite(E, W, _), G), W \== nom_propre ), Mots0),
    sort(Mots0, Mots), ( getenv('OEDIPAMAAS_P2_NEG', NA), atom_number(NA, NN) -> true ; NN = 1 ), prendre(NN, Mots, Mots2),
    forall(member(_-W, Mots2),
           ( ajouter_negation(G, W, G2), recalcul_reel(K, G2, LQ, P, P3)
           ->  compare_(reelle_nie_recalculee, K, G2, Q, LQ, P3),
               versions_reelles(K, G2, P, Vs), P = preuve(Id, _, Rg, S, J, _), compare_(reelle_niee, K, G2, Q, LQ, preuve(Id, Vs, Rg, S, J, Hs))
           ;   true )).

noeud_du_lien(couverture(_, _, Chs), N) :- member(Ch, Chs), member(N, Ch).
noeud_du_lien(chemin(_, Ch), N) :- member(N, Ch).

ajouter_negation(G, W, G2) :-
    memberchk(doc(_, _), G),
    append(G, [entite(e_p2_neg, W, p_p2_neg), polarite(e_p2_neg, neg), modalite(e_p2_neg, affirme),
               portee(e_p2_neg, represente), enonciateur(e_p2_neg, auteur), passage(p_p2_neg, 0, 1)], G2).

versions_reelles(K, G, preuve(_, [N, _, _, L], _, _, _, _), [N, connaissances(V), graphe(H), L]) :- K:version(V), hachage(G, H).
recalcul_reel(K, G, LQ, P, preuve(Id, Vs, Rg, S, Js, Hs)) :-
    P = preuve(Id, _, Rg, S, Js, _), versions_reelles(K, G, P, Vs),
    memberchk(doc(LT, _), G), C = c(K, G, LT, LQ, []),
    findall(H, ( member(j(_, A, Ap), Js), verificateur_origine:atome(A),
                 catch(verificateur_origine:hyp_requise(C, S, A, Ap, H), _, fail) ), H1),
    findall(H, ( member(j(_, Co, contrainte(J)), Js),
                 catch(verificateur_origine:hyp_de_contrainte(C, S, Co, J, H), _, fail) ), H2),
    append(H1, H2, H0), sort(H0, Hs).

:- begin_tests(reelles, [condition(test_verificateur_p2_conformite:reelles_reglees)]).

test(documents_reels) :-
    reinitialiser, set_random(seed(2312)),
    lancer_commande,
    ( getenv('OEDIPAMAAS_P2_PAS', A), atom_number(A, Pas) -> true ; Pas = 10 ),
    rejouer(Pas),
    bilan(reelles),
    aucun_ecart,
    total(reelle-acceptee, N), assertion(N > 0).

:- end_tests(reelles).
