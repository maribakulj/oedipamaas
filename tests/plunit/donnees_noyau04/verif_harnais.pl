/*  Le harnais des tests du vérificateur et de la référence de NOYAU 0.4 (tranche 1) : il construit les K des cas
    (tests/plunit/donnees_noyau04/cas_0_4.pl, § HARNAIS), les graphes, et rend les cas. Données et constructeurs
    seulement ; aucun test. Écrit d'après docs/NOYAU_0_4.md et l'en-tête de cas_0_4.pl, sans lire le moteur optimisé. */
:- module(verif_harnais, [ k_du_cas/3, graphe_du_cas/3, cas/11, k_nomme/3, k_de_faits/4, k_sans_lexique_partiel/3, mutation/4, version_k/2 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).

:- prolog_load_context(directory, D), atom_concat(D, '/cas_0_4.pl', F), load_files(cas_0_4:F, [silent(true), encoding(utf8)]).

cas(Id, Tr, Gar, K, Mode, LT, LQ, Faits, Req, Att, Pq) :- cas_0_4:cas04(Id, Tr, Gar, K, Mode, LT, LQ, Faits, Req, Att, Pq).
mutation(Id, Cas, Alt, Ctl) :- cas_0_4:mutation04(Id, Cas, Alt, Ctl).

% les faits d'un K nommé (une base, ou une variante)
faits_de(Nom, Fs) :- cas_0_4:k04(Nom, Fs), !.
faits_de(Nom, Fs) :- cas_0_4:k04_variante(Nom, Base, Retirer, Ajouter), !,
    faits_de(Base, Fs0), exclude(dans_la_liste(Retirer), Fs0, Fs1), append(Fs1, Ajouter, Fs).

% k_du_cas(+Cas, +Nom, -Module) : le module de K du cas, dans le mode du cas
k_du_cas(Nom, Mode, Mod) :- k_nomme(Nom, Mode, Mod).
k_nomme(Nom, Mode, Mod) :-
    faits_de(Nom, Fs00), separer_lexique(Fs00, Ls, Fs0), mode_filtre(Mode, Fs0, Fs),
    atomic_list_concat([k04v, Nom, Mode], '_', Mod),
    construire(Mod, Nom, Mode, Fs), retenus_du_mode(Mode, Fs0, Mod), lexiques_du_k(Ls, Mod).

% k_de_faits(+Nom, +Mode, +Faits, -Module) : un K construit directement de faits att(F) | prop(F) | cont(F) | post(I, F)
% (et lexique_partiel(L), qui n'est pas un fait de connaissance)
k_de_faits(Nom, Mode, Fs00, Mod) :-
    separer_lexique(Fs00, Ls, Fs0), mode_filtre(Mode, Fs0, Fs), atomic_list_concat([k04v, Nom, Mode], '_', Mod),
    construire(Mod, Nom, Mode, Fs), retenus_du_mode(Mode, Fs0, Mod), lexiques_du_k(Ls, Mod).

% k_sans_lexique_partiel(+Nom, +Mode, -Module) : le même K (mêmes faits, même version essai_0_4(Nom, Mode)), sans ses entrées
% lexique_partiel(L) : seul K:lexique_partiel/1 diffère (point 13 : le vérificateur le recalcule)
k_sans_lexique_partiel(Nom, Mode, Mod) :-
    faits_de(Nom, Fs00), separer_lexique(Fs00, _, Fs0), mode_filtre(Mode, Fs0, Fs),
    atomic_list_concat([k04v_sans_lexique, Nom, Mode], '_', Mod),
    construire(Mod, Nom, Mode, Fs), retenus_du_mode(Mode, Fs0, Mod), lexiques_du_k([], Mod).

% une entrée lexique_partiel(L) d'une liste de faits (cas_0_4.pl, en-tête, point 1) déclare K:lexique_partiel(L), quel que soit le mode
separer_lexique([], [], []).
separer_lexique([E|Es], Ls, Fs) :-
    (   E = lexique_partiel(L) -> Ls = [L|Ls1], Fs = Fs1 ; Ls = Ls1, Fs = [E|Fs1] ),
    separer_lexique(Es, Ls1, Fs1).
lexiques_du_k(Ls, Mod) :- forall(member(L, Ls), assertz(Mod:lexique_partiel(L))).

% K:retenu(L, Cat, Mot) : vide en complet ; en attestees_seules, chaque (L, Cat, Mot) dont un fait sens non certain est retiré
retenus_du_mode(attestees_seules, Fs0, Mod) :- !,
    findall(L-Cat-W, ( member(X, Fs0), \+ certain_w(X), fait_de(X, sens(L, Cat, W, _), _) ), Rs0), sort(Rs0, Rs),
    forall(member(L-Cat-W, Rs), assertz(Mod:retenu(L, Cat, W))).
retenus_du_mode(_, _, _).

fait_de(att(F), F, attestee(prov(essai))).
fait_de(post(I, F), F, postulat(I, prov(essai))).
fait_de(prop(F), F, hypothese(connaissance_non_attestee, prov(essai), conditions(L, essai))) :- langue_du_fait(F, L).
fait_de(cont(F), F, hypothese(connaissance_contestee, prov(essai, [j_essai_1, j_essai_2]), conditions(L, essai))) :-
    langue_du_fait(F, L).
langue_du_fait(sens(L, _, _, _), L) :- !.
langue_du_fait(exhaustif(sens(L, _, _)), L) :- !.
langue_du_fait(designe(L, _, _), L) :- !.
langue_du_fait(exhaustif(designe(L, _)), L) :- !.
langue_du_fait(_, toutes).
certain_w(att(_)). certain_w(post(_, _)).

% attestees_seules : seuls les faits certains (docs/NOYAU_0_4.md, point 10, § 1.4) ; un (L, Cat, W) dont un fait sens
% non certain est retiré (mot retenu) GARDE ses sens certains (att, post) et perd tout exhaustif ; un inclus retiré retire son sous
mode_filtre(complet, Fs, Fs) :- !.
% INV-K4 étendu aux désignations (docs/NOYAU_0_4.md, § 6, arbitrage de la tranche 2, point E) : une clé (L, Cle) dont un designe(L, Cle, I)
% non certain est retiré garde ses designe certains et n'a aucun exhaustif(designe(L, Cle)) visible, même certain
mode_filtre(attestees_seules, Fs0, Fs) :-
    findall(L-Cat-W, ( member(X, Fs0), \+ certain_w(X), fait_de(X, sens(L, Cat, W, _), _) ), Rs0), sort(Rs0, Rs),
    findall(L-Cle, ( member(X, Fs0), \+ certain_w(X), fait_de(X, designe(L, Cle, _), _) ), As0), sort(As0, As),
    include(garde_en_attestees_seules(Rs, As), Fs0, Fs).
% (sans lambda : une variable globale d'un lambda change de sens selon que library(yall) est chargée avant ce fichier ou non)
dans_la_liste(Liste, X) :- memberchk(X, Liste).
garde_en_attestees_seules(Rs, As, X) :-
    certain_w(X), \+ ( fait_de(X, F, _), ( exhaustif_retenu(F, Rs) ; exhaustif_amputee(F, As) ) ).
exhaustif_retenu(exhaustif(sens(L, Cat, W)), Rs) :- memberchk(L-Cat-W, Rs).
exhaustif_amputee(exhaustif(designe(L, Cle)), As) :- memberchk(L-Cle, As).

construire(Mod, Nom, Mode, Fs) :-
    ( current_module(Mod) -> abolish_module_k(Mod) ; true ),
    forall(member(P/A, [sens/4, concept/1, sous/2, inclus/2, exhaustif/1, fondement/2, perimetre/1, version/1,
                        cle_de_nom/2, alias/2, distincts_documentes/3, retenu/3, lexique_partiel/1]),
           dynamic(Mod:P/A)),
    findall(Fait-Fd, ( member(X, Fs), fait_de(X, Fait, Fd) ), FFs),
    forall(member(Fait-Fd, FFs), visibles(Mod, Fait, Fd)),
    findall(N, ( member(Fait-_, FFs), noeud_du_fait(Fait, N) ), Ns0), sort(Ns0, Ns),
    forall(member(N, Ns), assertz(Mod:concept(N))),
    assertz(Mod:perimetre(essai)),
    assertz(Mod:version(essai_0_4(Nom, Mode))),
    assertz((Mod:cle_de_nom(Nm, C) :- upcase_atom(Nm, C))).
abolish_module_k(Mod) :-
    forall(member(P/A, [sens/4, concept/1, sous/2, inclus/2, exhaustif/1, fondement/2, perimetre/1, version/1,
                        cle_de_nom/2, alias/2, distincts_documentes/3, retenu/3, lexique_partiel/1]),
           ( functor(H, P, A), retractall(Mod:H) )).
visibles(Mod, Fait, Fd) :-
    (   Fait = inclus(A, B) -> assertz(Mod:inclus(A, B)), assertz(Mod:sous(A, B))
    ;   Fait = sous(A, B) -> assertz(Mod:sous(A, B))
    ;   Fait = sens(L, C, W, N) -> assertz(Mod:sens(L, C, W, N))
    ;   Fait = exhaustif(I) -> assertz(Mod:exhaustif(I))
    ),
    assertz(Mod:fondement(Fait, Fd)).
noeud_du_fait(sens(_, _, _, N), N).
noeud_du_fait(inclus(A, _), A). noeud_du_fait(inclus(_, B), B).
noeud_du_fait(sous(A, _), A). noeud_du_fait(sous(_, B), B).

version_k(Mod, V) :- Mod:version(V).

% --- Le graphe --------------------------------------------------------------------------------------------------------

graphe_du_cas(LT, Fs0, G) :-
    exclude(marqueur, Fs0, Fs1), include(marqueur, Fs0, Ms),
    findall(A, ( member(F, Fs1), identifiant(F, A) ), As),
    findall(Q, ( member(A, As), qualificatif(A, Ms, Q) ), Qs),
    findall(passage(P, 0, 1), ( member(F, Fs1), identifiant(F, _), arg(_, F, P), atom(P), sub_atom(P, 0, 2, _, p_) ), Ps0),
    sort(Ps0, Ps), append([[texte("x"), doc(LT, inconnu)], Fs1, Qs, Ps], G).
marqueur(neg(_)). marqueur(mod(_, _)). marqueur(por(_, _)). marqueur(enon(_, _)).
identifiant(entite(A, _, _), A). identifiant(nom(A, _, _, _), A). identifiant(propriete(A, _, _, _), A).
identifiant(evenement(A, _, _), A). identifiant(relation(A, _, _, _, _), A).
qualificatif(A, Ms, polarite(A, Po)) :- ( memberchk(neg(A), Ms) -> Po = neg ; Po = pos ).
qualificatif(A, Ms, modalite(A, M)) :- ( memberchk(mod(A, M), Ms) -> true ; M = affirme ).
qualificatif(A, Ms, portee(A, P)) :- ( memberchk(por(A, P), Ms) -> true ; P = represente ).
qualificatif(A, Ms, enonciateur(A, Q)) :- ( memberchk(enon(A, Q), Ms) -> true ; Q = auteur ).
