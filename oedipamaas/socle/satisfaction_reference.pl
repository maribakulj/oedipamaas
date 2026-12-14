/*  Le moteur de référence du noyau (docs/NOYAU.md, version 0.3, § 4 et 7 ; docs/NOYAU_0_4.md, § 3 et 4, tranche 1) :
    la sémantique écrite le plus simplement possible. Il énumère toutes les substitutions partielles des variables de
    la formule, garde celles dont chaque variable liée est ancrée (un atome de la formule qui la contient a, sous
    elles, un appui de l'un ou l'autre signe), calcule la valeur de Belnap de toute la formule sous chacune, et, à
    part, toutes les solutions certifiables (sélection et substitution de ses variables). Sans ordre, sans index, sans
    budget. Lent par construction : il ne sert que d'oracle au moteur optimisé (satisfaction.pl), qui doit en
    reproduire la vue et le statut exactement. Il ne réutilise aucun prédicat du moteur optimisé ni du vérificateur.

    NOYAU 0.4, tranche 1 : deux langues (LT, la langue du texte, lue dans doc/2 ; LQ, celle de la requête, option
    obligatoire langue_requete(LQ)), les primitives K:sens/4, K:concept/1, K:sous/2, K:inclus/2, K:exhaustif/1 et
    K:fondement/2, les chemins canoniques, la couverture (R1) et le sens supposé (R2), les négations certaines,
    possibles par lecture et possibles par connaissance (§ 3.3), les incompatibilités INC-1 à INC-4, et la preuve 0.4
    (§ 4).
    Tranche 2 (§ 6, individus et noms propres) : nom(X, Ks) est un atome d'identité (K:designe/3, K:alias/2 et K:distincts/3 sur des
    identifiants d'individus, K:exhaustif(designe(L, Cle))) ; liens designation/3, designation_chaine/2 et designation_par_cle/1 ;
    hypothèses designation_supposee/3 et negation_autre_designation/1 (nature designation) ; la distinction documentaire certaine,
    seule à réfuter meme ; INC-5 et INC-6. Les lectures retenues pour ce que le § 6 laisse ouvert sont écrites à leur place.
    Corrections de l'orchestrateur après l'audit de sûreté (NOYAU_0_4.md, points 7 à 9) : INC-4 recalcule le classement des
    négations non établies selon le § 3.3 et couvre les prémisses des contraintes ; un mot retenu (K:retenu/3, vide si K ne la
    définit pas) a un repli mot(L, W) qui n'est pas exhaustif (sens_inventorie, négation au mieux possible par lecture). Point 13 :
    le repli d'un mot sans sens/4, dans une langue L que K déclare K:lexique_partiel(L) (vide si K ne la définit pas), est traité
    comme celui d'un mot retenu.

    vue_reference(+K, +Graphe, +Requete, +Options, -Vue)    vue(Certifiables, Contradictoires, NonCertifiees, Fausses)
        Certifiables : liste de cert(Classe, Sigma, Selection), Classe = vraie | sous_hypotheses([hyp(Nature, Contenu), …])
    statut_reference(+K, +Graphe, +Requete, +Options, -Statut)
    preuves_reference(+K, +Graphe, +Requete, +Options, -Preuves)    une preuve 0.4 par solution certifiable, dans l ordre standard de preuve/6
    satisfaire_reference(+K, +Graphe, +Requete, +Options, -resultat(Statut, Preuves, complet))
    Options : [langue_requete(LQ)], obligatoire ; toute autre option est une erreur options_invalides(...).
    vue_reference/4 et statut_reference/4 (l'appel de 0.3, sans options) lèvent options_invalides : jamais de langue
    de requête devinée.
*/
:- module(satisfaction_reference, [ vue_reference/5, statut_reference/5, preuves_reference/5, satisfaire_reference/5,
                                    vue_reference/4, statut_reference/4 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(error)).

vue_reference(_, _, _, _) :-
    throw(error(options_invalides(langue_requete_obligatoire),
                context(vue_reference/4, 'NOYAU 0.4 : appeler vue_reference/5 avec l option langue_requete(LQ)'))).
statut_reference(_, _, _, _) :-
    throw(error(options_invalides(langue_requete_obligatoire),
                context(statut_reference/4, 'NOYAU 0.4 : appeler statut_reference/5 avec l option langue_requete(LQ)'))).

statut_reference(K, G, Q, Opts, St) :-
    vue_reference(K, G, Q, Opts, vue(Cert, Cs, NCs, Fs)),
    (   memberchk(cert(vraie, _, _), Cert) -> St = etablie
    ;   Cert \== [] -> St = etablie_sous_hypotheses
    ;   Cs \== [] -> St = contradictoire
    ;   NCs \== [] -> St = non_certifiee
    ;   Fs \== [] -> St = ecartee
    ;   St = inconnue
    ).

satisfaire_reference(K, G, Q, Opts, resultat(St, Ps, complet)) :-
    statut_reference(K, G, Q, Opts, St),
    preuves_reference(K, G, Q, Opts, Ps0),
    (   St == etablie -> include([P]>>( P = preuve(_, _, _, _, _, []) ), Ps0, Ps)
    ;   St == etablie_sous_hypotheses -> Ps = Ps0
    ;   Ps = []
    ).

% le contexte : ctx(K, Graphe, LT, LQ, FaitsTenusPourCertains) ; le dernier argument ne sert qu'à INC-4
contexte(K, G, Opts, ctx(K, G, LT, LQ, [])) :-
    must_be(list, Opts),
    (   memberchk(langue_requete(LQ), Opts) -> must_be(atom, LQ)
    ;   throw(error(options_invalides(langue_requete_absente), _))
    ),
    forall(member(O, Opts), (   O = langue_requete(_) -> true
                            ;   throw(error(options_invalides(option_inconnue(O)), _)) )),
    findall(L, member(doc(L, _), G), Ls),
    (   Ls = [LT] -> true ; throw(error(options_invalides(doc_2_absent_ou_multiple(Ls)), _)) ).

vue_reference(K, G, Q, Opts, Vue) :- vue_et_preuves(K, G, Q, Opts, Vue, _).
preuves_reference(K, G, Q, Opts, Ps) :- vue_et_preuves(K, G, Q, Opts, _, Ps).

vue_et_preuves(K, G, requete(Id, F), Opts, vue(Cert, Cmin, NCmin, Fmin), Preuves) :-
    contexte(K, G, Opts, C),
    vars_formule(F, Vs),
    findall(cert(Cl, S, Sel)-Pr,
            ( selection(F, [], Sel0), sort(Sel0, Sel), vars_atomes(Sel, VsS), totale(G, F, VsS, S0), sort(S0, S),
              certifiable(C, Sel, S, Cl, Co, Jc), preuve(C, Id, F, S, Sel, Cl, Co, Jc, Pr) ), Cp0),
    sort(Cp0, Cp), pairs_keys_values(Cp, Cert, Preuves0),
    sort(Preuves0, Preuves),                                  % NOYAU 0.4, point 11 : l'ordre standard des termes preuve/6
    findall(S-V, ( partielle(G, F, Vs, S0), sort(S0, S), ancree(C, F, S), valeur(C, F, S, V) ), SVs),
    findall(S, member(S-(1-1), SVs), Cs), minimales(Cs, Cmin),
    findall(S, ( member(S-(1-0), SVs), \+ ( member(cert(_, S2, _), Cert), inclus(S2, S) ) ), NCs), minimales(NCs, NCmin),
    findall(S, member(S-(0-1), SVs), Fs), minimales(Fs, Fmin).

% --- Formules, sélections, variables ---------------------------------------------------------------------------------

atome(type(_, _)). atome(nom(_, _)). atome(propriete(_, _)). atome(evenement(_, _)). atome(role(_, _, _)).
atome(relation(_, _, _)). atome(genre(_)).
contrainte(meme(_, _)). contrainte(distincts(_, _)). contrainte(nombre(_, _)).

feuilles(et(Fs), Ls) :- !, maplist(feuilles, Fs, Lss), append(Lss, Ls).
feuilles(ou(Fs), Ls) :- !, maplist(feuilles, Fs, Lss), append(Lss, Ls).
feuilles(L, [L]).

selection(et(Fs), C, Sel) :- !, selections_et(Fs, C, 1, Sel).
selection(ou(Fs), C, Sel) :- !, nth1(I, Fs, F), append(C, [I], C1), selection(F, C1, Sel).
selection(A, C, [C-A]).
selections_et([], _, _, []).
selections_et([F|Fs], C, I, Sel) :-
    append(C, [I], C1), selection(F, C1, S1), I1 is I + 1, selections_et(Fs, C, I1, S2), append(S1, S2, Sel).

sous_terme(v(N), v(N)) :- !.
sous_terme(T, V) :- compound(T), T =.. [_|As], member(A, As), sous_terme(A, V).
vars_formule(F, Vs) :- findall(V, ( feuilles(F, Ls), member(L, Ls), sous_terme(L, V) ), Vs0), sort(Vs0, Vs).
vars_atomes(Sel, Vs) :- findall(V, ( member(_-A, Sel), atome(A), sous_terme(A, V) ), Vs0), sort(Vs0, Vs).

evenementielle(F, V) :- feuilles(F, Ls), member(A, Ls), ( A = evenement(V0, _) ; A = role(V0, _, _) ), V0 == V, !.
domaine(G, F, V, X) :-
    (   evenementielle(F, V) -> setof(E, P^Pa^member(evenement(E, P, Pa), G), Es), member(X, Es)
    ;   setof(R, representant_de(G, R), Rs), member(X, Rs)
    ).
totale(_, _, [], []).
totale(G, F, [V|Vs], [V-X|S]) :- domaine(G, F, V, X), totale(G, F, Vs, S).
partielle(_, _, [], []).
partielle(G, F, [_|Vs], S) :- partielle(G, F, Vs, S).
partielle(G, F, [V|Vs], [V-X|S]) :- domaine(G, F, V, X), partielle(G, F, Vs, S).

val(S, V, X) :- memberchk(V-X, S).
lies(A, S) :- forall(sous_terme(A, V), memberchk(V-_, S)).
inclus(A, B) :- forall(member(X, A), memberchk(X, B)).
minimales(Ss0, Ms) :- sort(Ss0, Ss), findall(S, ( member(S, Ss), \+ ( member(T, Ss), T \== S, inclus(T, S) ) ), Ms).

% chaque variable liée est ancrée par un atome de la formule, entièrement lié, qui a un appui sous S
ancree(C, F, S) :-
    feuilles(F, Ls),
    forall(member(V-_, S), ( member(A, Ls), atome(A), sous_terme(A, V), lies(A, S),
                             once(( member(Sg, [pos, neg]), appui(C, S, A, Sg) )) )).   % une négation possible n'ancre rien

% --- Les classes de coréférence ----------------------------------------------------------------------------------

composante(_, [], C, C).
composante(G, [X|Xs], Vus, C) :-
    findall(Y, ( ( member(coref(X, Y), G) ; member(coref(Y, X), G) ), \+ memberchk(Y, Vus) ), Ys0), sort(Ys0, Ys),
    append(Vus, Ys, Vus1), append(Xs, Ys, Xs1), composante(G, Xs1, Vus1, C).
representant_de(G, R) :- member(entite(R, _, _), G), composante(G, [R], [R], C), min_member(R, C).
dans_la_classe(G, E, R) :- composante(G, [R], [R], C), memberchk(E, C).

% --- Les états, d'après le § 1 de 0.3 ------------------------------------------------------------------------------

qualifie(G, A, Pol, Ctx, Q) :-
    memberchk(polarite(A, Pol), G), memberchk(modalite(A, affirme), G), memberchk(portee(A, Ctx), G),
    memberchk(enonciateur(A, Q), G), \+ ( member(alternative(_, As), G), memberchk(A, As) ).
present(G, E) :- qualifie(G, E, pos, represente, _), !.
present_auteur(G, E) :- qualifie(G, E, pos, represente, auteur), !.
% rien n'est dit d'une entité niée que son type (§ 1)
seule_le_type(G, E) :-
    \+ member(nom(_, E, _, _), G), \+ member(propriete(_, E, _, _), G), \+ member(relation(_, E, _, _, _), G),
    \+ member(relation(_, _, _, E, _), G), \+ member(role(_, _, E), G), \+ member(nombre(E, _), G),
    \+ member(distinct(E, _), G), \+ member(distinct(_, E), G).
% selon le mode : tout énonciateur (la valeur de Belnap), ou l'auteur seulement (la certification)
qual(G, any, A, Pol, Ctx) :- qualifie(G, A, Pol, Ctx, _).
qual(G, auteur, A, Pol, Ctx) :- qualifie(G, A, Pol, Ctx, auteur).
pres(G, any, E) :- present(G, E).
pres(G, auteur, E) :- present_auteur(G, E).

% --- K, d'après NOYAU 0.4, § 1 et 3.1 -------------------------------------------------------------------------------

% K:fondement/2 a exactement une solution pour un fait visible ; sinon une erreur, jamais un repli
fond(K, Fait, F) :-
    findall(F0, K:fondement(Fait, F0), Fs),
    (   Fs = [F1] -> F = F1
    ;   Fs == [] -> throw(error(fondement_absent(Fait), _))
    ;   throw(error(fondement_multiple(Fait), _))
    ).
fondement_certain(attestee(_)).
fondement_certain(postulat(_, _)).
certain(ctx(_, _, _, _, Extra), Fait) :- memberchk(Fait, Extra), !.
certain(ctx(K, _, _, _, _), Fait) :- fond(K, Fait, F), fondement_certain(F).
non_certain(C, Fait) :- \+ certain(C, Fait).
nature_du_fait(K, Fait, Nat) :- fond(K, Fait, hypothese(Nat, _, _)).

% Sens(L, Cat, W) : les sens de K, sinon le mot lui-même, dans sa langue (D20)
sens_k(ctx(K, _, _, _, _), L, Cat, W, Ss) :-
    findall(N, K:sens(L, Cat, W, N), Ns), sort(Ns, S1),
    (   S1 == [] -> Ss = [mot(L, W)] ; Ss = S1 ).
repli(ctx(K, _, _, _, _), L, Cat, W) :- \+ K:sens(L, Cat, W, _).
% K:retenu(L, Cat, W) : des sens de W existent dans les ressources mais ne sont pas visibles dans ce mode (NOYAU 0.4, point 9) ;
% un K qui ne définit pas retenu/3 (mode `complet`, adaptateur historique) vaut retenu/3 vide
retenu_k(K, L, Cat, W) :- predicate_property(K:retenu(_, _, _), defined), K:retenu(L, Cat, W).
% K:lexique_partiel(L) : dans la langue L, un mot sans sens/4 peut avoir des sens hors du périmètre de K (NOYAU 0.4, point 13) ; un K qui ne définit pas
% lexique_partiel/1 vaut lexique_partiel vide
lexique_partiel_k(K, L) :- predicate_property(K:lexique_partiel(_), defined), K:lexique_partiel(L).
% le repli mot(L, W) d'un mot sans sens/4 n'est pas un inventaire exhaustif : le mot est retenu (point 9), ou sa langue est un lexique partiel (point 13)
repli_ouvert(K, L, Cat, W) :- ( retenu_k(K, L, Cat, W) -> true ; lexique_partiel_k(K, L) ).
% Noeuds(L, Cat, T) : T lui-même si c'est un nœud de K (ou, en interne, noeud(N)), sinon ses sens
noeuds_k(C, L, Cat, T, Ns) :-
    C = ctx(K, _, _, _, _),
    (   T = noeud(N) -> Ns = [N]
    ;   K:concept(T) -> Ns = [T]
    ;   sens_k(C, L, Cat, T, Ns)
    ).
% l'inventaire des nœuds d'un type est certainement complet : un nœud, un repli (sauf celui d'un mot retenu : des sens
% ont été retirés ; ou d'un mot d'une langue à lexique partiel : des sens peuvent être hors du périmètre de K ; l'inventaire n'est pas complet),
% ou un exhaustif certain
exhaustif_certain(C, L, Cat, T) :-
    C = ctx(K, _, _, _, _),
    (   T = noeud(_) -> true
    ;   K:concept(T) -> true
    ;   repli(C, L, Cat, T) -> \+ repli_ouvert(K, L, Cat, T)
    ;   K:exhaustif(sens(L, Cat, T)), certain(C, exhaustif(sens(L, Cat, T)))
    ).

% un pas (A, B) se nomme inclus(A, B) si K:inclus(A, B), sinon sous(A, B)
nom_pas(K, A, B, F) :- K:sous(A, B), ( K:inclus(A, B) -> F = inclus(A, B) ; F = sous(A, B) ).

% l'accessibilité par sous : un nœud de Ns est atteint depuis S0 (réflexif) ; un chemin simple existe si et seulement si
% un chemin existe, le calcul ne les énumère pas (§ 3.1)
atteint_sous(K, S0, Ns) :- fermeture_sous(K, [S0], [S0], Atteints), member(N, Ns), memberchk(N, Atteints), !.
fermeture_sous(K, Front, Vus, Atteints) :-
    findall(Y, ( member(X, Front), K:sous(X, Y), \+ memberchk(Y, Vus) ), Ys0), sort(Ys0, Ys),
    (   Ys == [] -> Atteints = Vus ; append(Vus, Ys, Vus1), fermeture_sous(K, Ys, Vus1, Atteints) ).
% les faits d'un chemin : les pas, sens(LT, …, S0) et sens(LQ, …, Sn) quand ce sont des faits de K
faits_chemin(C, Cat, W, T, Ch, Fs) :-
    C = ctx(K, _, LT, LQ, _), Ch = [S0|_], last(Ch, Sn),
    findall(F, fait_chemin(K, LT, LQ, Cat, W, T, Ch, S0, Sn, F), Fs0), sort(Fs0, Fs).
fait_chemin(K, LT, _, Cat, W, _, _, S0, _, sens(LT, Cat, W, S0)) :- K:sens(LT, Cat, W, S0).
fait_chemin(K, _, LQ, Cat, _, T, _, _, Sn, sens(LQ, Cat, T, Sn)) :- T \= noeud(_), K:sens(LQ, Cat, T, Sn).
fait_chemin(K, _, _, _, _, _, Ch, _, _, F) :- append(_, [A, B|_], Ch), nom_pas(K, A, B, F).
% le chemin canonique : le plus petit (faits non certains, longueur, ordre standard de la liste) des chemins simples de
% sous, de S0 jusqu'à un nœud de Ns. Une recherche de Dijkstra le trouve (§ 3.1), sans énumérer les chemins : l'ordre est
% préservé par prolongement, et un chemin qui revient sur un nœud est battu par le chemin sans la boucle. L'étiquette
% d'un chemin est k(NC, Len, Ch) : NC compte ses pas non certains. Pour un nœud d'arrivée n, le plus petit chemin de S0 à n
% selon cette étiquette est aussi le plus petit selon l'ordre complet, car les faits sens(LT, …, S0) et sens(LQ, …, n) ne
% dépendent que des extrémités ; le plus petit d'entre eux selon l'ordre complet est le chemin canonique.
chemin_canonique(C, Cat, W, T, Ns, S0, P) :-
    dijkstra(C, [k(0, 1, [S0])], [], Fixes),
    findall(k(NC, Len, P0), ( member(N, Ns), member(N-k(_, _, P0), Fixes), faits_chemin(C, Cat, W, T, P0, Fs),
                              include(non_certain(C), Fs, NCs), length(NCs, NC), length(P0, Len) ), L),
    L \== [], msort(L, [k(_, _, P)|_]).
% dijkstra(C, File, Fixes0, Fixes) : File, les étiquettes à examiner, triées ; Fixes, les couples Noeud-Etiquette
% définitifs (la plus petite étiquette qui atteint le nœud)
dijkstra(_, [], Fixes, Fixes).
dijkstra(C, [Et|File], Fixes0, Fixes) :-
    Et = k(NC, Len, Ch), last(Ch, X),
    (   memberchk(X-_, Fixes0)
    ->  dijkstra(C, File, Fixes0, Fixes)
    ;   C = ctx(K, _, _, _, _),
        findall(k(NC1, Len1, Ch1),
                ( nom_pas(K, X, Y, F), \+ memberchk(Y-_, Fixes0), Y \== X,
                  ( non_certain(C, F) -> NC1 is NC + 1 ; NC1 = NC ),
                  Len1 is Len + 1, append(Ch, [Y], Ch1) ), Prolongements),
        append(File, Prolongements, File1), msort(File1, File2),
        dijkstra(C, File2, [X-Et|Fixes0], Fixes)
    ).

% l'inclusion : des pas inclus certains (Mode = certain) ou tous (Mode = tout) ; réflexive
atteint_inclus(C, Mode, N, S) :- fermeture_inclus(C, Mode, [N], [N], Ns), memberchk(S, Ns).
fermeture_inclus(C, Mode, Front, Vus, Ns) :-
    findall(Y, ( member(X, Front), pas_inclus(C, Mode, X, Y), \+ memberchk(Y, Vus) ), Ys0), sort(Ys0, Ys),
    (   Ys == [] -> Ns = Vus ; append(Vus, Ys, Vus1), fermeture_inclus(C, Mode, Ys, Vus1, Ns) ).
pas_inclus(C, certain, X, Y) :- C = ctx(K, _, _, _, _), K:inclus(X, Y), certain(C, inclus(X, Y)).
pas_inclus(C, tout, X, Y) :- C = ctx(K, _, _, _, _), K:inclus(X, Y).

% --- Les liens positifs, d'après NOYAU 0.4, § 3.1 et 3.2 ------------------------------------------------------------

% un sens au moins du mot atteint le type (la valeur de Belnap compte tout lien positif)
positif(C, Cat, W, T) :-
    C = ctx(K, _, LT, LQ, _), sens_k(C, LT, Cat, W, Ss), noeuds_k(C, LQ, Cat, T, Ns),
    member(S0, Ss), atteint_sous(K, S0, Ns).

% liens_lex(C, Cat, W, T, O, Liens) : les liens lien(Lien, Hypotheses, S0) d'un appui d'occurrence O, de mot W, vers T
liens_lex(C, Cat, W, T, O, Liens) :-
    C = ctx(K, _, LT, LQ, _), sens_k(C, LT, Cat, W, Ss), noeuds_k(C, LQ, Cat, T, Ns),
    findall(S-P, ( member(S, Ss), chemin_canonique(C, Cat, W, T, Ns, S, P) ), SPs),
    (   length(Ss, N), length(SPs, N)
    ->  pairs_values(SPs, Chs),                                                        % R1 : la couverture
        findall(F, ( member(P, Chs), faits_chemin(C, Cat, W, T, P, Fs), member(F, Fs) ), Fs0), sort(Fs0, Fs1),
        hyps_faits(C, Fs1, Hk),
        (   repli(C, LT, Cat, W)
        ->  ( repli_ouvert(K, LT, Cat, W) -> He = [hyp(inventaire_non_exhaustif, sens_inventorie(O, W))] ; He = [] )
        ;   I = sens(LT, Cat, W),
            (   K:exhaustif(I) -> ( certain(C, exhaustif(I)) -> He = [] ; hyps_faits(C, [exhaustif(I)], He) )
            ;   He = [hyp(inventaire_non_exhaustif, sens_inventorie(O, W))]
            )
        ),
        append(Hk, He, Hs0), sort(Hs0, Hs),
        findall(lien(couverture(W, S0, Chs), Hs, S0), member(S0, Ss), Liens)
    ;   findall(lien(chemin(W, P), Hs, S0),                                            % R2 : la lecture supposée
                ( member(S0-P, SPs), faits_chemin(C, Cat, W, T, P, Fs), hyps_faits(C, Fs, Hk),
                  sort([hyp(lecture_sens, sens_suppose(O, W, T))|Hk], Hs) ), Liens)
    ).

hyps_faits(C, Fs, Hs) :- C = ctx(K, _, _, _, _), findall(H, ( member(F, Fs), conn_hyp(C, K, F, H) ), Hs0), sort(Hs0, Hs).
conn_hyp(C, K, F, hyp(Nat, connaissance(F, Prov, Cond))) :- non_certain(C, F), fond(K, F, hypothese(Nat, Prov, Cond)).

% --- Les négations, d'après NOYAU 0.4, § 3.3 -----------------------------------------------------------------------

% touche(C, AtomeFerme, Cat, Type, IdN, MotN, Enonciateur) : l'assertion niée IdN, de mot MotN, touche l'atome fermé
% (§ 1.1 de 0.3 : ce que nie une assertion niée) ; Cat et Type sont ceux de l'atome
touche(C, type(R, T), n, T, E, W2, Q) :-
    C = ctx(_, G, _, _, _),
    member(entite(E, W2, _), G), W2 \== nom_propre, qualifie(G, E, neg, represente, Q), seule_le_type(G, E),
    composante(G, [E], [E], Cl), ( member(E2, Cl), present(G, E2) -> memberchk(R, Cl) ; Cl == [E] ).
touche(C, propriete(R, P), a, P, A, W2, Q) :-
    C = ctx(_, G, _, _, _),
    member(propriete(A, E, W2, _), G), dans_la_classe(G, E, R), qualifie(G, A, neg, represente, Q), present(G, E).
touche(C, evenement(V, P), v, P, N, W2, Q) :-
    C = ctx(_, G, _, _, _),
    member(evenement(V, _, _), G), qualifie(G, V, pos, represente, _),
    member(evenement(N, W2, _), G), N \== V, qualifie(G, N, neg, represente, Q),
    forall(member(role(N, Ro, E), G),
           ( present(G, E), member(role(V, Ro, E2), G), composante(G, [E], [E], Cl), memberchk(E2, Cl) )).
touche(C, relation(R1, Re, R2), r, Re, A, W2, Q) :-
    C = ctx(_, G, _, _, _),
    member(relation(A, E1, W2, E2, _), G), dans_la_classe(G, E1, R1), dans_la_classe(G, E2, R2),
    qualifie(G, A, neg, represente, Q), present(G, E1), present(G, E2).
touche(C, genre(T), n, T, E, W2, Q) :-
    C = ctx(_, G, _, _, _),
    member(entite(E, W2, _), G), W2 \== nom_propre, qualifie(G, E, neg, oeuvre, Q), seule_le_type(G, E).

% statut_neg(C, L, Cat, T, W2, Statut) : T (atome lu dans L) et W2 (mot de l'assertion niée, langue LT) ;
% Statut = certaine | lecture | connaissance(Faits)
statut_neg(C, L, Cat, T, W2, Stat) :-
    C = ctx(K, _, LT, _, _),
    noeuds_k(C, L, Cat, T, Ns), sens_k(C, LT, Cat, W2, Ws),
    findall(sens(L, Cat, T, N), ( T \= noeud(_), member(N, Ns), K:sens(L, Cat, T, N) ), FsN),
    findall(sens(LT, Cat, W2, S), ( member(S, Ws), K:sens(LT, Cat, W2, S) ), FsS),
    (   exhaustif_certain(C, L, Cat, T), exhaustif_certain(C, LT, Cat, W2),
        forall(member(F, FsN), certain(C, F)), forall(member(F, FsS), certain(C, F)),
        forall(( member(N, Ns), member(S, Ws) ), atteint_inclus(C, certain, N, S))
    ->  Stat = certaine
    ;   member(N, Ns), member(S, Ws), atteint_inclus(C, certain, N, S),
        forall(( member(F, FsN), F = sens(_, _, _, N) ), certain(C, F)),
        forall(( member(F, FsS), F = sens(_, _, _, S) ), certain(C, F))
    ->  Stat = lecture
    ;   findall(F, ( member(N, Ns), member(S, Ws), atteint_inclus(C, tout, N, S),
                     fait_sur_couple(C, FsN, FsS, N, S, F), non_certain(C, F) ), Fs0),
        Fs0 \== [], sort(Fs0, Faits), Stat = connaissance(Faits)
    ).
fait_sur_couple(_, FsN, _, N, _, F) :- member(F, FsN), F = sens(_, _, _, N).
fait_sur_couple(_, _, FsS, _, S, F) :- member(F, FsS), F = sens(_, _, _, S).
fait_sur_couple(C, _, _, N, S, F) :-
    C = ctx(K, _, _, _, _), K:inclus(A, B), atteint_inclus(C, tout, N, A), atteint_inclus(C, tout, B, S), F = inclus(A, B).

% neg_q(C, L, S, A, Statut, Q) : une négation de l'atome A (lu dans L) sous S ; une liste de noms n'est niée que si
% chacun l'est (D24) : seulement certaine
neg_q(C, _, S, nom(X, Ks), certaine, _) :- !,                       % § 6 : la négation d'un nom (D24 : chaque clé de Ks)
    val(S, X, R), Ks = [_|_], forall(member(Ki, Ks), nom_nie_certain(C, R, Ki)).
neg_q(C, _, S, nom_cite(X, _, Nom), certaine, _) :- !,                 % § 6 : la prémisse d'un nom, niée par la même forme d'origine
    val(S, X, R), noms_nies(C, R, Ns), memberchk(n(_, Nom, _), Ns).
neg_q(C, L, S, A, Stat, Q) :-
    instancie(A, S, Ag), touche(C, Ag, Cat, T, _, W2, Q), statut_neg(C, L, Cat, T, W2, Stat).
% les hypothèses des négations seulement possibles qui touchent l'atome fermé Ag, lu dans L
hyps_neg(C, _, nom(R, Ks), Hs) :- !,                                    % § 6 : une négation de nom seulement possible
    (   Ks \== [], forall(member(Ki, Ks), nom_nie_certain(C, R, Ki)) -> Hs = []
    ;   noms_nies(C, R, Ns), member(n(_, _, Cp), Ns), nom_touche(C, Cp, Ks)
    ->  Hs = [hyp(designation, negation_autre_designation(nom(R, Ks)))]
    ;   Hs = [] ).
hyps_neg(C, _, nom_cite(R, Cl, Nom), Hs) :- !,                           % § 6 : la prémisse, de même clé seulement
    noms_nies(C, R, Ns),
    (   memberchk(n(_, Nom, _), Ns) -> Hs = []
    ;   memberchk(n(_, _, Cl), Ns) -> Hs = [hyp(designation, negation_autre_designation(nom(R, [Cl])))]
    ;   Hs = [] ).
hyps_neg(C, L, Ag, Hs) :-
    findall(H, ( touche(C, Ag, Cat, T, _, W2, _), statut_neg(C, L, Cat, T, W2, Stat), Stat \== certaine,
                 hyp_de_statut(C, L, Ag, Stat, H) ), Hs0), sort(Hs0, Hs).
hyp_de_statut(_, L, Ag, lecture, hyp(lecture_sens, negation_autre_sens(L, Ag))).
hyp_de_statut(C, L, Ag, connaissance(Fs), hyp(Nat, negation_non_etablie(L, Ag, Fs))) :-
    C = ctx(K, _, _, _, _),
    (   member(F, Fs), nature_du_fait(K, F, connaissance_contestee) -> Nat = connaissance_contestee
    ;   Nat = connaissance_non_attestee ).

% appui(C, S, A, Signe) : un appui de ce signe existe pour l'atome A (lu dans LQ) entièrement lié sous S ; pos, ou
% neg (une négation certaine)
appui(C, S, A, pos) :-
    base(C, S, A, any, b(_, _, _, _, _, _, _, Lex)),
    (   Lex = lex(Cat, W, T) -> positif(C, Cat, W, T)
    ;   Lex = nom(Cl, Ks) -> liens_nom(C, _, Cl, Ks, [_|_])
    ;   true ).
appui(C, S, A, neg) :- C = ctx(_, _, _, LQ, _), neg_q(C, LQ, S, A, certaine, _).

% base(C, S, A, Mode, b(Assertion, Entite, Passage, Occurrence, B, Es, Vs, Lex)) : les appuis de la forme de A ;
% B : l'assertion reformée avec son propre mot ; Es, Vs : les entités et événements que l'appui cite ; Lex : le lien
% lexical qu'il demande
base(C, S, type(X, T), Mo, b(E, E, P, E, type(X, W), [E], [], lex(n, W, T))) :-
    C = ctx(_, G, _, _, _),
    val(S, X, R), member(entite(E, W, P), G), W \== nom_propre, dans_la_classe(G, E, R), qual(G, Mo, E, pos, represente).
base(C, S, nom(X, Ks), Mo, b(A, E, P, A, nom_cite(X, Cl, Nom), [E], [], nom(Cl, Ks))) :-
    C = ctx(K, G, _, _, _),
    val(S, X, R), member(nom(A, E, Nom, P), G), dans_la_classe(G, E, R), qual(G, Mo, A, pos, represente),
    pres(G, Mo, E), K:cle_de_nom(Nom, Cl).
base(C, S, propriete(X, Pr), Mo, b(A, E, P, A, propriete(X, W), [E], [], lex(a, W, Pr))) :-
    C = ctx(_, G, _, _, _),
    val(S, X, R), member(propriete(A, E, W, P), G), dans_la_classe(G, E, R), qual(G, Mo, A, pos, represente),
    pres(G, Mo, E).
base(C, S, evenement(X, Pr), Mo, b(V, V, P, V, evenement(X, W), [], [], lex(v, W, Pr))) :-
    C = ctx(_, G, _, _, _),
    val(S, X, V), member(evenement(V, W, P), G), qual(G, Mo, V, pos, represente).
base(C, S, role(X, Ro, Y), Mo, b(role(V, Ro, E), E, P, role(V, Ro, E), role(X, Ro, Y), [E], [V], role)) :-
    C = ctx(_, G, _, _, _),
    val(S, X, V), val(S, Y, R), member(role(V, Ro, E), G), dans_la_classe(G, E, R), member(evenement(V, _, P), G),
    qual(G, Mo, V, pos, represente), pres(G, Mo, E).
base(C, S, relation(X, Re, Y), Mo, b(A, E1, P, A, relation(X, W, Y), [E1, E2], [], lex(r, W, Re))) :-
    C = ctx(_, G, _, _, _),
    val(S, X, R1), val(S, Y, R2), member(relation(A, E1, W, E2, P), G), dans_la_classe(G, E1, R1),
    dans_la_classe(G, E2, R2), qual(G, Mo, A, pos, represente), pres(G, Mo, E1), pres(G, Mo, E2).
base(C, _, genre(T), Mo, b(E, E, P, E, genre(W), [], [], lex(n, W, T))) :-
    C = ctx(_, G, _, _, _),
    member(entite(E, W, P), G), W \== nom_propre, qual(G, Mo, E, pos, oeuvre).

% --- Les individus et les noms propres, d'après NOYAU 0.4, § 6 (tranche 2) -----------------------------------------------

% les primitives de K de la tranche 2 ; un K qui ne définit pas une primitive vaut une primitive vide (aucun individu : « sans
% individus dans K, toutes les conclusions par nom deviennent conditionnelles », E8)
designe_k(K, L, Cle, I) :- predicate_property(K:designe(_, _, _), defined), K:designe(L, Cle, I).
alias_k(K, A, B) :- predicate_property(K:alias(_, _), defined), K:alias(A, B).
distincts_k(K, A, B, Src) :- predicate_property(K:distincts(_, _, _), defined), K:distincts(A, B, Src).

% Dom(L, Cle) = les individus que désigne Cle dans L ; Cibles(L, Ks) = ceux que désigne l'une des clés de Ks
dom_k(C, L, Cle, Is) :- C = ctx(K, _, _, _, _), findall(I, designe_k(K, L, Cle, I), Is0), sort(Is0, Is).
cibles_k(C, L, Ks, Js) :-
    C = ctx(K, _, _, _, _), findall(J, ( member(Kq, Ks), designe_k(K, L, Kq, J) ), Js0), sort(Js0, Js).
% la désignation de Cle dans L est certainement exhaustive (K:exhaustif(designe(L, Cle)) de fondement certain) ; « close » : en
% plus, non vide
des_exhaustive(C, L, Cle) :- C = ctx(K, _, _, _, _), K:exhaustif(designe(L, Cle)), certain(C, exhaustif(designe(L, Cle))).
des_close(C, L, Cle) :- des_exhaustive(C, L, Cle), dom_k(C, L, Cle, [_|_]).

% un pas d'alias de A à B (les deux sens) ; son fait se nomme alias(A, B) si K:alias(A, B), sinon alias(B, A) (comme § 1.1 pour inclus)
pas_alias(K, A, B, alias(A, B)) :- alias_k(K, A, B).
pas_alias(K, A, B, alias(B, A)) :- alias_k(K, B, A), \+ alias_k(K, A, B).
% les individus atteints depuis A (compris) par des pas d'alias : certains seulement (Mode = certain) ou tous (Mode = tout)
atteints_alias(C, Mode, A, Vs) :- fermeture_alias(C, Mode, [A], [A], Vs).
fermeture_alias(C, Mode, Front, Vus, Vs) :-
    C = ctx(K, _, _, _, _),
    findall(Y, ( member(X, Front), pas_alias(K, X, Y, F), ( Mode == tout -> true ; certain(C, F) ), \+ memberchk(Y, Vus) ), Ys0),
    sort(Ys0, Ys),
    (   Ys == [] -> Vs = Vus ; append(Vus, Ys, Vus1), fermeture_alias(C, Mode, Ys, Vus1, Vs) ).
reliees(C, Mode, I, J) :- atteints_alias(C, Mode, I, Vs), memberchk(J, Vs).

% le fait qui nomme l'arrivée J d'une chaîne : designe(LQ, Kq, J) pour une clé Kq de Ks, de préférence certain, puis la plus petite
fait_arrivee(C, Ks, J, designe(LQ, Kq, J)) :-
    C = ctx(K, _, _, LQ, _),
    findall(N-Kq0, ( member(Kq0, Ks), designe_k(K, LQ, Kq0, J), ( certain(C, designe(LQ, Kq0, J)) -> N = 0 ; N = 1 ) ), L),
    msort(L, [_-Kq|_]).
% les faits d'une chaîne Ch = [I, …, J] pour la clé Cle : designe(LT, Cle, I), ses pas d'alias, et le fait d'arrivée
faits_chaine(C, Cle, Ks, Ch, Fs) :-
    C = ctx(K, _, LT, _, _), Ch = [I|_], last(Ch, J),
    findall(F, (   F = designe(LT, Cle, I)
               ;   append(_, [A, B|_], Ch), pas_alias(K, A, B, F)
               ;   fait_arrivee(C, Ks, J, F) ), Fs0),
    sort(Fs0, Fs).
% la chaîne canonique de I vers l'un des individus de Cibles (Dijkstra, comme chemin_canonique/7) : le plus petit
% (nombre de faits non certains, longueur, ordre standard de la liste)
chaine_canonique(C, Cle, Ks, I, Ch) :-
    C = ctx(_, _, _, LQ, _), cibles_k(C, LQ, Ks, Js),
    dijkstra_alias(C, [k(0, 1, [I])], [], Fixes),
    findall(k(NC, Len, P0), ( member(J, Js), member(J-k(_, _, P0), Fixes), faits_chaine(C, Cle, Ks, P0, Fs),
                              include(non_certain(C), Fs, NCs), length(NCs, NC), length(P0, Len) ), L),
    L \== [], msort(L, [k(_, _, Ch)|_]).
dijkstra_alias(_, [], Fixes, Fixes).
dijkstra_alias(C, [Et|File], Fixes0, Fixes) :-
    Et = k(NC, Len, Ch), last(Ch, X),
    (   memberchk(X-_, Fixes0)
    ->  dijkstra_alias(C, File, Fixes0, Fixes)
    ;   C = ctx(K, _, _, _, _),
        findall(k(NC1, Len1, Ch1),
                ( pas_alias(K, X, Y, F), \+ memberchk(Y-_, Fixes0), Y \== X,
                  ( non_certain(C, F) -> NC1 is NC + 1 ; NC1 = NC ),
                  Len1 is Len + 1, append(Ch, [Y], Ch1) ), Prolongements),
        append(File, Prolongements, File1), msort(File1, File2),
        dijkstra_alias(C, File2, [X-Et|Fixes0], Fixes)
    ).

% liens_nom(C, O, Cle, Ks, Liens) : les liens lien(Lien, Hypotheses, Retenus) de l'appui d'un nom (assertion O, clé Cle) vers nom(X, Ks)
%   R1  Dom(LT, Cle) non vide et chaque individu a une chaîne : designation(Cle, I0, Chaines), un I0 par lien (le plus petit gagne)
%   R2  sinon, une chaîne : designation_chaine(Cle, Chaine), une par individu qui en a une
%   par la clé : Cle ∈ Ks, et ni Dom(LT, Cle) ni Dom(LQ, Cle) ne sont certainement exhaustifs non vides : designation_par_cle(Cle)
% Retenus : les individus de départ des chaînes citées (INC-5, INC-6) ; aucun pour la clé.
liens_nom(C, O, Cle, Ks, Liens) :-
    C = ctx(_, _, LT, LQ, _),
    dom_k(C, LT, Cle, Dom),
    findall(I-Ch, ( member(I, Dom), chaine_canonique(C, Cle, Ks, I, Ch) ), ICs),
    Sup = hyp(designation, designation_supposee(O, Cle, Ks)),
    (   Dom \== [], length(Dom, N), length(ICs, N)
    ->  pairs_values(ICs, Chs), faits_des_chaines(C, Cle, Ks, Chs, Fs), hyps_faits(C, Fs, Hk),
        (   des_exhaustive(C, LT, Cle) -> Hs0 = Hk ; Hs0 = [Sup|Hk] ),
        sort(Hs0, Hs), pairs_keys(ICs, Ret),
        findall(lien(designation(Cle, I0, Chs), Hs, Ret), member(I0, Dom), L1)
    ;   findall(lien(designation_chaine(Cle, Ch), Hs, [I]),
                ( member(I-Ch, ICs), faits_chaine(C, Cle, Ks, Ch, Fs), hyps_faits(C, Fs, Hk), sort([Sup|Hk], Hs) ), L1)
    ),
    (   memberchk(Cle, Ks), \+ des_close(C, LT, Cle), \+ des_close(C, LQ, Cle)
    ->  L2 = [lien(designation_par_cle(Cle), [Sup], [])] ; L2 = [] ),
    append(L1, L2, Liens).
faits_des_chaines(C, Cle, Ks, Chs, Fs) :-
    findall(F, ( member(Ch, Chs), faits_chaine(C, Cle, Ks, Ch, Fx), member(F, Fx) ), Fs0), sort(Fs0, Fs).

% les assertions niées de nom de la classe R (admissibles comme porteur : présent) : n(Id, Nom, Cle)
noms_nies(C, R, Ns) :-
    C = ctx(K, G, _, _, _),
    findall(n(A, Nom, Cl), ( member(nom(A, E, Nom, _), G), dans_la_classe(G, E, R), qualifie(G, A, neg, represente, _),
                             present(G, E), K:cle_de_nom(Nom, Cl) ), Ns0),
    sort(Ns0, Ns).
% la négation certaine d'un nom (§ 6), pour une clé Ki de Ks : une assertion niée de la classe, de clé Cp, telle que Dom(LT, Cp) et
% Dom(LQ, Ki) soient certainement exhaustifs, non vides, de faits designe certains, et que chaque couple soit certainement alias
nom_nie_certain(C, R, Ki) :-
    noms_nies(C, R, Ns), member(n(_, _, Cp), Ns), nie_cle_certain(C, Cp, Ki), !.
nie_cle_certain(C, Cp, Ki) :-
    C = ctx(_, _, LT, LQ, _),
    des_close(C, LT, Cp), des_close(C, LQ, Ki), dom_k(C, LT, Cp, D1), dom_k(C, LQ, Ki, D2),
    forall(member(I, D1), certain(C, designe(LT, Cp, I))), forall(member(J, D2), certain(C, designe(LQ, Ki, J))),
    forall(( member(I, D1), member(J, D2) ), reliees(C, certain, I, J)).
% une négation de clé Cp touche nom(R, Ks) : Cp ∈ Ks, ou un couple (I, J) est relié par des alias quelconques
nom_touche(_, Cp, Ks) :- memberchk(Cp, Ks), !.
nom_touche(C, Cp, Ks) :-
    C = ctx(_, _, LT, LQ, _), dom_k(C, LT, Cp, D1), cibles_k(C, LQ, Ks, D2), member(I, D1), member(J, D2), reliees(C, tout, I, J), !.

% INC-5 : deux designation_supposee d'occurrences d'une même classe dont les candidats retenus n'ont aucun individu relié
% INC-6 : deux classes tenues pour distinctes (documentaire, ou distinction supposée) dont les désignations supposées ne
%         retiennent qu'un même individu (tous les retenus des deux classes sont reliés, et il y en a de chaque côté)
supposees(S, Co, Ds) :-
    findall(d(R, Ret),
            ( member(cand(_, nomocc(O, Cle, Ks, Ret), prem(nom(X, _), _, _, _), Hx), Co),
              memberchk(hyp(designation, designation_supposee(O, Cle, Ks)), Hx), val(S, X, R) ), Ds).
inc5(C, S, Co) :-
    supposees(S, Co, Ds),
    \+ ( select(d(R, R1), Ds, Ds1), member(d(R, R2), Ds1), R1 \== [], R2 \== [],
         \+ ( member(I, R1), member(J, R2), reliees(C, tout, I, J) ) ).
inc6(C, S, Co, Jc) :-
    supposees(S, Co, Ds),
    \+ ( member(_-j(distincts(X, Y), J, _), Jc), ( J = documentaire(_, _, _) ; J = hypothese ),
         val(S, X, A), val(S, Y, B), A \== B,
         findall(I, ( member(d(A, Ri), Ds), member(I, Ri) ), IA), IA \== [],
         findall(I, ( member(d(B, Ri), Ds), member(I, Ri) ), IB), IB \== [],
         append(IA, IB, Is), \+ ( member(I, Is), member(J2, Is), \+ reliees(C, tout, I, J2) ) ).

% --- Les contraintes, d'après le § 4.1 de 0.3 ; la distinction documentaire de la tranche 2 (§ 6) -----------------------

% v (vraie, certifiable) | h (sous hypothèse) | p (vraie, non certifiable) | b (contradictoire) | f | i
contrainte_val(C, S, meme(X, Y), V) :-
    val(S, X, A), val(S, Y, B),
    (   distinctes(C, A, B, D), D \== supposee -> Contre = oui
    ;   A == B, classe_contradictoire(C, A) -> Contre = oui
    ;   Contre = non
    ),
    (   A == B -> (   Contre == oui -> V = b
                  ;   distinction_possible(C, A) -> V = h          % une distinction seulement possible : vrai sous hypothèse (§ 6)
                  ;   V = v )
    ;   Contre == oui -> V = f
    ;   V = i
    ).
contrainte_val(C, S, distincts(X, Y), V) :-
    C = ctx(_, G, _, _, _),
    val(S, X, A), val(S, Y, B),
    (   A == B -> V = i
    ;   member(distinct(E1, E2), G), ( dans_la_classe(G, E1, A), dans_la_classe(G, E2, B) ; dans_la_classe(G, E1, B),
        dans_la_classe(G, E2, A) ), present_auteur(G, E1), present_auteur(G, E2), \+ existence_niee(C, E1),
        \+ existence_niee(C, E2) -> V = v
    ;   distinctes(C, A, B, documentaire) -> V = v
    ;   distinctes(C, A, B, supposee) -> V = h
    ;   distinctes(C, A, B, etablie) -> V = p
    ;   V = i
    ).
contrainte_val(C, S, nombre(X, N), V) :-
    C = ctx(_, G, _, _, _),
    val(S, X, R),
    findall(Q-E, ( member(nombre(E, N), G), dans_la_classe(G, E, R), qualifie(G, E, pos, represente, Q) ), Pour),
    ( member(nombre(E, Mb), G), Mb \== N, dans_la_classe(G, E, R), present(G, E) -> Contre = oui ; Contre = non ),
    (   Pour == [] -> ( Contre == oui -> V = f ; V = i )
    ;   Contre == oui -> V = b
    ;   member(auteur-E, Pour), \+ existence_niee(C, E) -> V = v
    ;   V = p
    ).

distinctes(C, A, B, etablie) :-
    C = ctx(_, G, _, _, _),
    member(distinct(E1, E2), G), ( dans_la_classe(G, E1, A), dans_la_classe(G, E2, B) ; dans_la_classe(G, E1, B),
    dans_la_classe(G, E2, A) ), present_auteur(G, E1), present_auteur(G, E2), !.
distinctes(C, A, B, documentaire) :- A \== B, documentaire_valide(C, A, B, _, _, _), !.
% la distinction supposée (§ 6) : aucune clé commune et aucun candidat relié entre les noms que portent les deux classes
distinctes(C, A, B, supposee) :-
    noms(C, A, N1), N1 \== [], noms(C, B, N2), N2 \== [],
    portes(C, A, P1), portes(C, B, P2), \+ ( member(C1, P1), member(C2, P2), cles_liees(C, C1, C2) ).

% La distinction documentaire certaine entre deux classes (§ 6) : les noms admissibles de chacune ont une désignation
% certainement exhaustive (non vide, ses faits designe certains) ; chaque couple de candidats est certainement distinct (un fait
% K:distincts certain, aux alias certains près) ; D26 vaut sur les candidats. Le témoin (I1, I2, Src) est le premier couple de
% candidats, dans l'ordre standard, avec la plus petite source.
documentaire_valide(C, A, B, I1, I2, Src) :-
    C = ctx(_, _, LT, _, _),
    noms_surs(C, A, N1), N1 \== [], noms_surs(C, B, N2), N2 \== [],
    forall(member(N, N1), nom_clos(C, LT, N)), forall(member(N, N2), nom_clos(C, LT, N)),
    candidats_des(C, LT, N1, Ca), candidats_des(C, LT, N2, Cb),
    forall(( member(I, Ca), member(J, Cb) ), distincts_certains(C, I, J, _)),
    \+ candidats_portes_lies(C, A, B),
    findall(I-J-S, ( member(I, Ca), member(J, Cb), distincts_certains(C, I, J, S) ), Ds), msort(Ds, [I1-I2-Src|_]).
% une classe dite une et deux par K (§ 6 : « (1,1) dans une classe ») : deux de ses noms admissibles, de désignations
% certainement exhaustives, dont chaque couple de candidats est certainement distinct
classe_contradictoire(C, A) :-
    C = ctx(_, _, LT, _, _),
    noms_surs(C, A, Ns), member(N1, Ns), member(N2, Ns), N1 @< N2, nom_clos(C, LT, N1), nom_clos(C, LT, N2),
    dom_k(C, LT, N1, D1), dom_k(C, LT, N2, D2),
    forall(( member(I, D1), member(J, D2) ), distincts_certains(C, I, J, _)), !.
% une distinction seulement possible dans une classe : deux de ses noms admissibles ont des candidats que K dit distincts, aux
% alias quelconques près, sans que ce soit une distinction certaine (le cas certain est testé avant)
distinction_possible(C, A) :-
    C = ctx(_, _, LT, _, _),
    noms_surs(C, A, Ns), member(N1, Ns), member(N2, Ns), N1 @< N2,
    dom_k(C, LT, N1, D1), dom_k(C, LT, N2, D2), member(I, D1), member(J, D2), distincts_vus(C, I, J), !.
nom_clos(C, L, Cle) :- des_close(C, L, Cle), dom_k(C, L, Cle, Is), forall(member(I, Is), certain(C, designe(L, Cle, I))).
candidats_des(C, L, Cles, Is) :- findall(I, ( member(Cle, Cles), dom_k(C, L, Cle, Ds), member(I, Ds) ), Is0), sort(Is0, Is).
% deux individus sont certainement distincts : un fait distincts certain entre des individus certainement alias de chacun
distincts_certains(C, I, J, Src) :-
    C = ctx(K, _, _, _, _),
    atteints_alias(C, certain, I, AI), atteints_alias(C, certain, J, AJ), member(I1, AI), member(J1, AJ),
    (   distincts_k(K, I1, J1, Src), certain(C, distincts(I1, J1, Src))
    ;   distincts_k(K, J1, I1, Src), certain(C, distincts(J1, I1, Src)) ).
% un fait distincts visible (de n'importe quel fondement) entre des individus reliés, par des alias quelconques, à I et à J
distincts_vus(C, I, J) :-
    C = ctx(K, _, _, _, _),
    atteints_alias(C, tout, I, AI), atteints_alias(C, tout, J, AJ), member(I1, AI), member(J1, AJ),
    ( distincts_k(K, I1, J1, _) ; distincts_k(K, J1, I1, _) ), !.
% D26 : aucun nom porté par l'une n'a un candidat relié (alias quelconques) à un candidat d'un nom porté par l'autre
candidats_portes_lies(C, A, B) :-
    C = ctx(_, _, LT, _, _),
    portes(C, A, P1), portes(C, B, P2), candidats_des(C, LT, P1, D1), candidats_des(C, LT, P2, D2),
    member(I, D1), member(J, D2), reliees(C, tout, I, J), !.
% deux clés sont liées : égales, ou des candidats reliés par des alias quelconques (la translation de « à alias près » de 0.3)
cles_liees(_, A, B) :- A == B, !.
cles_liees(C, A, B) :-
    C = ctx(_, _, LT, _, _), dom_k(C, LT, A, D1), dom_k(C, LT, B, D2), member(I, D1), member(J, D2), reliees(C, tout, I, J), !.
% les noms d'une classe sur lesquels une distinction documentaire peut reposer : de l'auteur, d'un porteur présent selon
% l'auteur, et qu'aucune assertion niée de la classe ne contredit
noms_surs(C, R, Ns) :-
    C = ctx(K, G, _, _, _),
    findall(Cl, ( member(nom(A, E, Nom, _), G), dans_la_classe(G, E, R), qualifie(G, A, pos, represente, auteur),
                  present_auteur(G, E), \+ existence_niee(C, E), K:cle_de_nom(Nom, Cl), \+ cle_niee(C, R, Cl) ), Ns0),
    sort(Ns0, Ns).
noms(C, R, Ns) :-
    C = ctx(K, G, _, _, _),
    findall(Cl, ( member(nom(A, E, Nom, _), G), dans_la_classe(G, E, R), qualifie(G, A, pos, represente, _),
                  present(G, E), K:cle_de_nom(Nom, Cl), \+ cle_niee(C, R, Cl) ), Ns0), sort(Ns0, Ns).
portes(C, R, Ns) :-
    C = ctx(K, G, _, _, _),
    findall(Cl, ( member(nom(A, E, Nom, _), G), dans_la_classe(G, E, R), memberchk(polarite(A, pos), G),
                  K:cle_de_nom(Nom, Cl) ), Ns0), sort(Ns0, Ns).
cle_niee(C, R, Cl) :-
    C = ctx(K, G, _, _, _),
    member(nom(A, E, Nom, _), G), dans_la_classe(G, E, R), qualifie(G, A, neg, represente, _), present(G, E),
    K:cle_de_nom(Nom, C2), cles_liees(C, Cl, C2), !.

% --- La valeur de Belnap, d'après le § 4.2 de 0.3 ------------------------------------------------------------------

valeur(C, et(Fs), S, P-N) :- !,
    valeurs(Fs, C, S, Vs), pairs_keys_values(Vs, Ps, Ns),
    ( memberchk(0, Ps) -> P = 0 ; P = 1 ), ( memberchk(1, Ns) -> N = 1 ; N = 0 ).
valeur(C, ou(Fs), S, P-N) :- !,
    valeurs(Fs, C, S, Vs), pairs_keys_values(Vs, Ps, Ns),
    ( memberchk(1, Ps) -> P = 1 ; P = 0 ), ( memberchk(0, Ns) -> N = 0 ; N = 1 ).
valeur(C, Co, S, V) :- contrainte(Co), !,
    ( lies(Co, S), contrainte_val(C, S, Co, X) -> paire(X, V) ; V = 0-0 ).
valeur(C, A, S, P-N) :-
    (   lies(A, S)
    ->  ( once(appui(C, S, A, pos)) -> P = 1 ; P = 0 ), ( once(appui(C, S, A, neg)) -> N = 1 ; N = 0 )
    ;   P = 0, N = 0
    ).

paire(v, 1-0). paire(h, 1-0). paire(p, 1-0). paire(b, 1-1). paire(f, 0-1). paire(i, 0-0).

valeurs([], _, _, []).
valeurs([F|Fs], C, S, [V|Vs]) :- valeur(C, F, S, V), valeurs(Fs, C, S, Vs).

% --- La certification, d'après le § 4.3 de 0.3 et NOYAU 0.4, § 3.2 --------------------------------------------------

existence_niee(C, E) :-
    C = ctx(_, G, LT, _, _),
    member(entite(E, W, _), G), W \== nom_propre, representant_de(G, R), dans_la_classe(G, E, R),
    neg_q(C, LT, [v('$p')-R], type(v('$p'), W), certaine, _), !.
evenement_nie(C, V) :-
    C = ctx(_, G, LT, _, _),
    member(evenement(V, W, _), G), neg_q(C, LT, [v('$e')-V], evenement(v('$e'), W), certaine, _), !.
% les prémisses d'un appui de l'auteur : l'atome, l'assertion reformée avec son propre mot, l'existence de chaque entité
% qu'elle cite, l'événement d'un rôle : aucune n'est niée de façon certaine
premisses_non_niees(C, S, A, B, Es, Vs) :-
    C = ctx(_, _, LT, LQ, _),
    \+ neg_q(C, LQ, S, A, certaine, _), \+ neg_q(C, LT, S, B, certaine, _),
    forall(member(E, Es), \+ existence_niee(C, E)),
    forall(member(V, Vs), \+ evenement_nie(C, V)).
% les hypothèses des négations seulement possibles : l'atome, l'assertion reformée, l'existence d'une entité citée,
% l'événement d'un rôle
hyps_negs(C, S, A, B, Es, Vs, Hs) :-
    C = ctx(_, G, LT, LQ, _),
    instancie(A, S, Ag), hyps_neg(C, LQ, Ag, H1),
    instancie(B, S, Bg), hyps_neg(C, LT, Bg, H2),
    existence_possible(C, Es, H3),
    findall(H, ( member(V, Vs), member(evenement(V, W, _), G), hyps_neg(C, LT, evenement(V, W), Hx), member(H, Hx) ), H4),
    append([H1, H2, H3, H4], H0), sort(H0, Hs).
existence_possible(C, Es, Hs) :-
    C = ctx(_, G, LT, _, _),
    findall(H, ( member(E, Es), member(entite(E, W, _), G), W \== nom_propre, representant_de(G, R),
                 dans_la_classe(G, E, R), hyps_neg(C, LT, type(R, W), Hx), member(H, Hx) ), Hs0), sort(Hs0, Hs).

instancie(v(N), S, X) :- !, memberchk(v(N)-X, S).
instancie(T, S, Ti) :- compound(T), !, T =.. [F|As], instancies(As, S, Bs), Ti =.. [F|Bs].
instancie(T, _, T).
instancies([], _, []).
instancies([A|As], S, [B|Bs]) :- instancie(A, S, B), instancies(As, S, Bs).

% les candidats d'un atome : les couples (appui, S0), rangés par nombre d'hypothèses, puis dans l'ordre standard de
% (Hypothèses, Appui) ; (Nombre-Hypotheses)-cand(Appui, Occurrence, Premisses, Hypotheses)
candidats_atome(C, S, A, Cs) :-
    findall((L-Hs)-cand(Appui, Occ, prem(A, B, Es, Vs), Hs),
            ( base(C, S, A, auteur, b(Ass, Ent, Pass, O, B, Es, Vs, Lex)),
              lien_de(C, Lex, O, B, Lien, HsL, Occ),
              Appui = appui(Ass, Ent, Pass, Lien),
              premisses_non_niees(C, S, A, B, Es, Vs),
              hyps_negs(C, S, A, B, Es, Vs, HsN), append(HsL, HsN, Hs0), sort(Hs0, Hs), length(Hs, L) ), Cs0),
    Cs0 \== [], msort(Cs0, Cs).
lien_de(C, lex(Cat, W, T), O, B, Lien, Hs, occ(O, Cat, W, S0, B)) :-
    liens_lex(C, Cat, W, T, O, Liens), member(lien(Lien, Hs, S0), Liens).
lien_de(C, nom(Cl, Ks), O, _, Lien, Hs, nomocc(O, Cl, Ks, Ret)) :-
    liens_nom(C, O, Cl, Ks, Liens), member(lien(Lien, Hs, Ret), Liens).
lien_de(_, role, _, _, egal, [], nolex).

% les combinaisons de candidats, dans l'ordre lexicographique des atomes ; la première qui satisfait les
% incompatibilités INC-1 à INC-4 (hypothèses des contraintes comprises)
choisir_candidats(C, S, Css, Jc, Hc, Co, Hs) :-
    findall(Co0, combinaison(Css, Co0), Cos),
    member(Co, Cos),
    findall(H, ( member(cand(_, _, _, Hx), Co), member(H, Hx) ), Hs1), append(Hc, Hs1, Hs2), sort(Hs2, Hs),
    compatibles(C, S, Co, Jc, Hs), !.
combinaison([], []).
combinaison([Cs|Css], [Cd|Co]) :- member(_-Cd, Cs), combinaison(Css, Co).

% --- Les incompatibilités, d'après NOYAU 0.4, § 2 --------------------------------------------------------------------

compatibles(C, S, Co, Jc, Hs) :-
    inc1(Co), inc2(C, S, Co), inc3(C, Hs), inc4(C, S, Co, Jc, Hs), inc5(C, S, Co), inc6(C, S, Co, Jc).
occurrences(Co, Os) :- findall(Oc, ( member(cand(_, Oc, _, _), Co), Oc = occ(_, _, _, _, _) ), Os).
% INC-1 : une occurrence, un sens témoin
inc1(Co) :- occurrences(Co, Os), forall(( member(occ(O, _, _, S1, _), Os), member(occ(O, _, _, S2, _), Os) ), S1 == S2).
% INC-2 : l'assertion de chaque occurrence, prise au sens témoin, n'est pas niée de façon certaine
inc2(C, S, Co) :-
    C = ctx(_, _, LT, _, _), occurrences(Co, Os),
    forall(member(occ(_, _, _, S0, B), Os), ( au_sens(B, S0, Bs), \+ neg_q(C, LT, S, Bs, certaine, _) )).
au_sens(type(X, _), N, type(X, noeud(N))).
au_sens(propriete(X, _), N, propriete(X, noeud(N))).
au_sens(evenement(X, _), N, evenement(X, noeud(N))).
au_sens(relation(X, _, Y), N, relation(X, noeud(N), Y)).
au_sens(genre(_), N, genre(noeud(N))).
% INC-3 : deux négations d'autre sens que touche une même assertion niée dont l'inventaire est certainement complet et
% dont chaque sens inclut tous les nœuds de l'un des deux types
inc3(C, Hs) :-
    C = ctx(_, _, LT, _, _),
    findall(L-A, member(hyp(lecture_sens, negation_autre_sens(L, A)), Hs), Ps0), sort(Ps0, Ps),
    \+ ( member(L1-A1, Ps), member(L2-A2, Ps), L1-A1 @< L2-A2,
         touche(C, A1, Cat, T1, Id, W2, _), touche(C, A2, Cat, T2, Id, W2, _),
         statut_neg(C, L1, Cat, T1, W2, lecture), statut_neg(C, L2, Cat, T2, W2, lecture),
         exhaustif_certain(C, LT, Cat, W2),
         sens_k(C, LT, Cat, W2, Ws), noeuds_k(C, L1, Cat, T1, N1), noeuds_k(C, L2, Cat, T2, N2),
         forall(member(Sw, Ws), ( inclut_tous(C, N1, Sw) ; inclut_tous(C, N2, Sw) )) ).
inclut_tous(C, Ns, S) :- forall(member(N, Ns), atteint_inclus(C, tout, N, S)).
% INC-4 (NOYAU 0.4, point 7 : lecture B ; point 8) : en tenant pour certains les faits des hypothèses de connaissance de la
% preuve, (a) aucune prémisse citée ne devient niée de façon certaine : l'atome, l'assertion reformée, l'existence des
% entités et l'événement des rôles des appuis, et l'existence des entités que citent les justifications des contraintes
% (etablie(distinct(E1, E2)), nombre(E)) ; (b) aucune négation_non_etablie de la preuve ne devient certaine ni possible
% par lecture (§ 3.3 : des pas inclus certains et des faits de sens certains)
inc4(C, S, Co, Jc, Hs) :-
    C = ctx(K, G, LT, LQ, Ex),
    findall(F, member(hyp(_, connaissance(F, _, _)), Hs), Fs0), append(Ex, Fs0, Fs1), sort(Fs1, Fs),
    C2 = ctx(K, G, LT, LQ, Fs),
    forall(member(cand(_, _, prem(A, B, Es, Vs), _), Co), premisses_non_niees(C2, S, A, B, Es, Vs)),
    forall(( member(_-j(_, J, _), Jc), entites_justifiees(J, Ej), member(E, Ej) ), \+ existence_niee(C2, E)),
    forall(member(hyp(_, negation_non_etablie(L, Ag, Faits)), Hs),
           \+ ( touche(C, Ag, Cat, T, _, W2, _), statut_neg(C, L, Cat, T, W2, connaissance(Faits)),
                statut_neg(C2, L, Cat, T, W2, St2), memberchk(St2, [certaine, lecture]) )).
% les entités dont l'existence est une prémisse citée d'une justification de contrainte
entites_justifiees(etablie(distinct(E1, E2)), [E1, E2]).
entites_justifiees(nombre(E), [E]).

% --- La certification d'une sélection ----------------------------------------------------------------------------------

certifiable(C, Sel, S, Cl, Co, Jc) :-
    findall(A, ( member(_-A, Sel), atome(A) ), As),
    maplist(candidats_atome(C, S), As, Css),
    findall(P-Ct, ( member(P-Ct, Sel), contrainte(Ct) ), PCs),
    forall(member(_-Ct, PCs), ( lies(Ct, S), contrainte_val(C, S, Ct, X), memberchk(X, [v, h]) )),
    findall(P-j(Ct, J, Hx), ( member(P-Ct, PCs), justif_contrainte(C, S, Ct, J, Hx) ), Jc),
    findall(H, ( member(_-j(_, _, Hx), Jc), member(H, Hx) ), Hc0), sort(Hc0, Hc),
    choisir_candidats(C, S, Css, Jc, Hc, Co, Hs),
    ( Hs == [] -> Cl = vraie ; Cl = sous_hypotheses(Hs) ).

% la justification d'une contrainte certifiable et ses hypothèses : celles de l'existence des entités qu'elle cite
% (une négation seulement possible), ou la distinction supposée
justif_contrainte(C, S, meme(X, Y), egalite, Hs) :-
    val(S, X, A),                                    % une distinction seulement possible dans la classe : vrai sous hypothèse (§ 6)
    (   distinction_possible(C, A) -> Hs = [hyp(designation, negation_autre_designation(meme(X, Y)))] ; Hs = [] ).
justif_contrainte(C, S, distincts(X, Y), J, Hs) :-
    C = ctx(_, G, _, _, _), val(S, X, A), val(S, Y, B),
    findall((L-H)-(E1-E2), ( member(distinct(F1, F2), G),
                             ( dans_la_classe(G, F1, A), dans_la_classe(G, F2, B), E1 = F1, E2 = F2
                             ; dans_la_classe(G, F1, B), dans_la_classe(G, F2, A), E1 = F2, E2 = F1 ),
                             present_auteur(G, E1), present_auteur(G, E2), \+ existence_niee(C, E1),
                             \+ existence_niee(C, E2), existence_possible(C, [E1, E2], H), length(H, L) ), Ps),
    (   Ps \== [] -> msort(Ps, [(_-Hs)-(E1-E2)|_]), J = etablie(distinct(E1, E2))
    ;   findall(C1-C2-Src, documentaire_valide(C, A, B, C1, C2, Src), Ds), Ds \== []
    ->  msort(Ds, [C1-C2-Src|_]), J = documentaire(C1, C2, Src), Hs = []
    ;   noms(C, A, N1), noms(C, B, N2), J = hypothese, Hs = [hyp(identite, distinction_supposee(X, Y, N1, N2))]
    ).
justif_contrainte(C, S, nombre(X, N), nombre(E), Hs) :-
    C = ctx(_, G, _, _, _), val(S, X, R),
    findall((L-H)-Ee, ( member(nombre(Ee, N), G), dans_la_classe(G, Ee, R), present_auteur(G, Ee),
                        \+ existence_niee(C, Ee), existence_possible(C, [Ee], H), length(H, L) ), Ps),
    Ps \== [], msort(Ps, [(_-Hs)-E|_]).

% --- La preuve 0.4 (§ 4) ------------------------------------------------------------------------------------------------

preuve(C, Id, F, S, Sel, Cl, Co, Jc, preuve(Id, Vers, Rg, S, Js, Hs)) :-
    C = ctx(K, G, LT, LQ, _), K:version(Vk), msort(G, Gs), variant_sha1(Gs, H),
    Vers = [noyau('noyau 0.4'), connaissances(Vk), graphe(H), langues(LT, LQ)],
    feuilles(F, Ls), findall(A, ( member(A, Ls), atome(A) ), As),
    (   forall(member(A, As), A = genre(_)) -> Rg = classement ; Rg = figuration ),
    justifications(Sel, Co, Jc, Js),
    (   Cl = sous_hypotheses(Hs) -> true ; Hs = [] ).
justifications([], _, _, []).
justifications([P-A|Sel], Co, Jc, [j(P, A, Ap)|Js]) :- atome(A), !,
    Co = [cand(Ap, _, _, _)|Co1], justifications(Sel, Co1, Jc, Js).
justifications([P-Ct|Sel], Co, Jc, [j(P, Ct, contrainte(J))|Js]) :-
    memberchk(P-j(_, J, _), Jc), justifications(Sel, Co, Jc, Js).
