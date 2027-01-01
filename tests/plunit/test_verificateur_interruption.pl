/*  Le vérificateur interrompu ne laisse rien (oedipamaas/socle/verificateur.pl : commentaires de verifier/6 et de
    vider_memo_recherche/0 ; propriété d'interruption_aucun_trie, test_verificateur_p2.pl).

    Propriété : après tout appel de verifier/6 interrompu par call_with_inference_limit/3, à n'importe quelle limite, ou par une
    exception levée au cours de l'appel, il ne reste ni mémo de recherche (pas_memo/2, fermeture_memo/5) ni trie créé par
    l'appel ; et l'appel complet suivant rend le même verdict qu'un appel sans interruption préalable.

    1. Balayage au pas de 1, de la limite 1 à l'achèvement : preuve acceptée, preuve rejetée, appel imbriqué.
    2. Exception (ordinaire, puis de ressource) levée à la n-ième consultation de K, pour tout n.
    3. K tirés au sort (graine fixe 20261224 ; OEDIPAMAAS_GRAINE_INTERRUPTION en ajoute une), limites tirées au sort, dont
       la moitié vers la fin de l'appel.
    4. Niveau du vidage refait dans le gestionnaire : un appel imbriqué (niveau 2) est interrompu par une limite d'inférences posée
       dans K, et l'appel englobant continue. Il rend le verdict du même cas sans interruption, son trie reste intact et l'appel
       interne ne laisse rien. Balayage au pas de 1 de la limite interne (preuve acceptée, preuve rejetée), puis K tirés au sort.

    Les verdicts attendus viennent de la spécification : une preuve du moteur de référence est acceptée ; le cas des faits
    promus est rejeté par INC-4 (incompatibilites) ; une hypothèse nécessaire retirée donne hypotheses (V5).

    Le ramasse-miettes automatique des atomes est suspendu pendant les balayages et appelé seulement après les comptes : un trie
    orphelin ne disparaît pas avant d'être compté. */
:- use_module('../../oedipamaas/socle/satisfaction_reference').
:- use_module('../../oedipamaas/socle/verificateur', []).
:- use_module('donnees_noyau04/verif_harnais').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(process)).
:- encoding(utf8).

:- dynamic ce_fichier/1.
:- prolog_load_context(source, F), assertz(ce_fichier(F)).

% --- ce qui reste après un appel -------------------------------------------------------------------------------------

tries_vivants(Ts) :-
    (   current_predicate(system:current_trie/1) -> findall(T, system:current_trie(T), Ts0)
    ;   findall(T, ( current_blob(T, trie), is_trie(T) ), Ts0) ),
    sort(Ts0, Ts).

% residu(+Avant, -R) : aucun, ou residu(Pas, Fermetures, Tries, Niveau)
residu(Avant, R) :-
    aggregate_all(count, verificateur:pas_memo(_, _), P),
    aggregate_all(count, verificateur:fermeture_memo(_, _, _, _, _), F),
    tries_vivants(Apres), subtract(Apres, Avant, Restants), length(Restants, T),
    verificateur:niveau_courant(N),
    ( P-F-T-N == 0-0-0-0 -> R = aucun ; R = residu(pas_memo(P), fermetures(F), tries(T), niveau(N)) ).

% remise au propre après un résidu constaté et noté : la limite suivante est jugée pour elle-même
nettoyer(Avant) :-
    b_setval(verificateur_niveau, 0), verificateur:vider_memo_recherche,
    tries_vivants(Apres), subtract(Apres, Avant, Restants), maplist(trie_destroy, Restants).

sans_agc(Ancien) :- current_prolog_flag(agc_margin, Ancien), set_prolog_flag(agc_margin, 0).
avec_agc(Ancien) :- set_prolog_flag(agc_margin, Ancien).

% --- les cas : cas(K, G, Q, Preuve, VerdictAttendu) ------------------------------------------------------------------

version_alteree(G, G2) :- msort(G, Gs), variant_sha1(Gs, G2).

% acceptée : « wyvern » demandé comme « beast », « stone » nié ; « beast » ⊂ « stone » est seulement proposé, la négation n'est
% donc pas certaine (hypothèse negation_non_etablie) et les pas de K sont rangés dans un trie
cas_accepte(c(K, G, Q, P, accepte)) :-
    k_de_faits(int_acc, complet,
               [att(sens(en, n, wyvern, c_w)), att(exhaustif(sens(en, n, wyvern))),
                att(sens(en, n, beast, c_b)), att(exhaustif(sens(en, n, beast))),
                att(sens(en, n, stone, c_s)), att(exhaustif(sens(en, n, stone))),
                att(inclus(c_w, c_b)), prop(inclus(c_b, c_s))], K),
    Q = requete(q, type(v(x), beast)),
    graphe_du_cas(en, [entite(e1, wyvern, p_1), entite(e2, stone, p_2), neg(e2)], G),
    once(preuves_reference(K, G, Q, [langue_requete(en)], [P|_])).

% rejetée : le cas des faits promus de test_verificateur_p2.pl (INC-4)
cas_rejete(c(K, Gn, Q, Pn, rejete([incompatibilites]))) :-
    k_de_faits(int_rej, complet,
               [att(sens(en, n, wyvern, c_w)), att(exhaustif(sens(en, n, wyvern))),
                att(sens(en, n, dragon, c_d)), att(exhaustif(sens(en, n, dragon))),
                att(sens(en, n, beast, c_b)), att(exhaustif(sens(en, n, beast))),
                prop(inclus(c_w, c_d)), att(inclus(c_d, c_b))], K),
    Q = requete(q, type(v(x), beast)),
    graphe_du_cas(en, [entite(e1, wyvern, p_1)], G),
    graphe_du_cas(en, [entite(e1, wyvern, p_1), entite(e2, dragon, p_2), neg(e2)], Gn),
    once(preuves_reference(K, G, Q, [langue_requete(en)], [preuve(I, [N, C, graphe(_), L], R, S, J, Hs)|_])),
    version_alteree(Gn, H),
    sort([hyp(connaissance_non_attestee, negation_non_etablie(en, type(e1, wyvern), [inclus(c_w, c_d)]))|Hs], Hs2),
    Pn = preuve(I, [N, C, graphe(H), L], R, S, J, Hs2).

% le plus petit cas accepté avec trie (un seul pas, proposé) : sert à l'appel imbriqué, dont le balayage coûte deux vérifications
cas_mini(c(K, G, Q, P, accepte)) :-
    k_de_faits(int_mini, complet,
               [att(sens(en, n, wyvern, c_w)), att(exhaustif(sens(en, n, wyvern))),
                att(sens(en, n, stone, c_s)), att(exhaustif(sens(en, n, stone))), prop(inclus(c_w, c_s))], K),
    Q = requete(q, type(v(x), wyvern)),
    graphe_du_cas(en, [entite(e1, wyvern, p_1), entite(e2, stone, p_2), neg(e2)], G),
    once(preuves_reference(K, G, Q, [langue_requete(en)], [P|_])).

% imbriqué : le K du petit cas dont inclus/2, au premier appel à A lié fait alors que l'appel englobant tient un trie,
% vérifie une autre preuve (la même) au niveau 2. Une seule fois par appel englobant. Rien n'attrape l'exception.
interface(sens/4). interface(concept/1). interface(sous/2). interface(inclus/2). interface(exhaustif/1).
interface(fondement/2). interface(perimetre/1). interface(version/1). interface(cle_de_nom/2). interface(alias/2).
interface(designe/3). interface(distincts/3). interface(retenu/3). interface(lexique_partiel/1).

% delegue(+K, +M, +Avant) : M délègue à K, chaque consultation passant d'abord par Avant
delegue(K, M, Avant) :-
    forall(interface(F/A), ( dynamic(M:F/A), functor(H, F, A), retractall(M:H) )),
    forall(( interface(F/A), functor(H, F, A), predicate_property(K:H, defined) ),
           assertz(M:(H :- call(Avant, H), K:H))).

cas_imbrique(c(M, G, Q, P, accepte)) :-
    cas_mini(c(K, G, Q, P, accepte)), M = int_imbrique,
    delegue(K, M, user:peut_etre_imbriquer(c(M, G, Q, P, accepte))),
    nb_setval(int_imbrication, libre), nb_setval(int_verdict_interne, aucun).

peut_etre_imbriquer(c(M, G, Q, P, _), inclus(A, _)) :-
    nonvar(A), nb_getval(int_imbrication, libre),
    verificateur:niveau_courant(1), verificateur:pas_memo(1-_, trie(_)), !,
    nb_setval(int_imbrication, faite),
    verificateur:verifier(M, G, Q, en, P, V),
    nb_setval(int_verdict_interne, V).
peut_etre_imbriquer(_, _).

rearmer :- nb_setval(int_imbrication, libre).

verdict(c(K, G, Q, P, _), V) :- rearmer, verificateur:verifier(K, G, Q, en, P, V).

% --- la limite posée dans K, autour d'un appel imbriqué : l'englobant continue --------------------------------------

% L'appel de verifier/6 au niveau 2 est fait sous la limite int_limite, depuis inclus/2 à A lié, pendant que l'englobant
% (niveau 1) tient un trie. Ce qui est vu est noté dans int_obs/1 et jugé hors du vérificateur, qui rattrape les erreurs de K.
:- dynamic int_obs/1.

peut_etre_limiter(c(M, G, Q, P), inclus(A, _)) :-
    nonvar(A), nb_getval(int_imbrication, libre),
    verificateur:niveau_courant(1), tries_englobants(Ts), Ts \== [], !,
    nb_setval(int_imbrication, faite), nb_getval(int_limite, L), tries_vivants(Avant), fermetures(Fermetures),
    catch(( call_with_inference_limit(verificateur:verifier(M, G, Q, en, P, V), L, R) -> true ; R = echec ),
          E, R = exception(E)),
    include(encore_tenu, Ts, Ts2), length(Ts, NT), length(Ts2, NT2),
    verificateur:niveau_courant(Niveau),
    aggregate_all(count, ( verificateur:pas_memo(N-_, _), N >= 2 ), Pas),
    fermetures(Fermetures2), subtract(Fermetures2, Fermetures, Neuves), length(Neuves, Ferm),
    tries_vivants(Apres), subtract(Apres, Avant, Neufs), length(Neufs, Tries),
    assertz(int_obs(obs(R-V, englobant(NT, NT2), niveau(Niveau), reste(Pas, Ferm, Tries)))).
peut_etre_limiter(_, _).

tries_englobants(Ts) :- findall(T, ( verificateur:pas_memo(1-_, trie(T)), is_trie(T) ), Ts).
encore_tenu(T) :- is_trie(T), verificateur:pas_memo(1-_, trie(T)), !.
% les fermetures de l'englobant peuvent rester si l'interne est interrompu avant son premier vidage : seules les neuves comptent
fermetures(Rs) :- findall(R, clause(verificateur:fermeture_memo(_, _, _, _, _), _, R), Rs).

% cas_interne(+Base, +Module, -Cas) : le cas Base, dont K délègue en appelant le même cas sous limite
cas_interne(c(K, G, Q, P, Attendu), M, c(M, G, Q, P, Attendu)) :-
    delegue(K, M, user:peut_etre_limiter(c(M, G, Q, P))),
    nb_setval(int_imbrication, faite), nb_setval(int_limite, 0).

% le coût d'un appel seul (sans appel imbriqué), chargements et mémo des graphes faits
cout_interne(c(K, G, Q, P, _), Cout) :-
    nb_setval(int_imbrication, faite),
    verificateur:verifier(K, G, Q, en, P, _), verificateur:verifier(K, G, Q, en, P, _),
    statistics(inferences, I0), verificateur:verifier(K, G, Q, en, P, _), statistics(inferences, I1), Cout is I1-I0.

% une_limite_interne(+Cas, +Avant, +L, -Issue, -Violations, ?Suite) : l'englobant sans limite, l'interne sous la limite L
une_limite_interne(c(K, G, Q, P, Attendu), Avant, L, Issue, Vs, Vs0) :-
    rearmer, retractall(int_obs(_)), nb_setval(int_limite, L), verificateur:vider_memo_graphes,
    catch(( verificateur:verifier(K, G, Q, en, P, V) -> true ; V = echec ), E, V = exception(E)),
    residu(Avant, Res),
    ( Res == aucun -> true ; nettoyer(Avant) ),
    noter(V =@= Attendu, v(L, verdict_englobant, V), Vs, Vs1),
    noter(Res == aucun, v(L, apres_appel, Res), Vs1, Vs2),
    (   int_obs(obs(Issue-VI, Englobant, Niveau, Reste))
    ->  noter(( Englobant = englobant(NT, NT), NT >= 1 ), v(L, trie_englobant, Englobant), Vs2, Vs3),
        noter(Niveau == niveau(1), v(L, niveau_apres_interne, Niveau), Vs3, Vs4),
        noter(Reste == reste(0, 0, 0), v(L, reste_de_l_interne, Reste), Vs4, Vs5),
        noter(( Issue == inference_limit_exceeded ; memberchk(Issue, [true, !]), VI =@= Attendu ),
              v(L, issue_interne, Issue-VI), Vs5, Vs0)
    ;   Issue = non_appele, Vs2 = [v(L, interne_non_appele, V)|Vs0]
    ).

balayer_interne(L, M, Cas, Avant, Cout, Fin, Vs, Vs0) :-
    ( L > 4*Cout+1000 -> throw(error(balayage_sans_fin(L, Cout), _)) ; true ),
    une_limite_interne(Cas, Avant, L, Issue, Vs, Vs1),
    ( (L//M) mod 200 =:= 0 -> garbage_collect_atoms ; true ),
    (   Issue == inference_limit_exceeded
    ->  L1 is L+M, balayer_interne(L1, M, Cas, Avant, Cout, Fin, Vs1, Vs0)
    ;   Fin = L,
        noter(2*L >= Cout, v(L, achevement_premature, cout(Cout)), Vs1, Vs0)
    ).

% des limites internes tirées au sort, comme limites_alea/3
limites_internes_alea(CasBase, Module, Nb, Vs) :-
    cas_interne(CasBase, Module, Cas), cout_interne(Cas, Cout), tries_vivants(Avant),
    Max is Cout+200, Bas is max(1, Cout-100),
    findall(L, ( between(1, Nb, _), ( random_between(1, Max, L) ; random_between(Bas, Max, L) ) ), Ls),
    foldl({Cas, Avant}/[L, V0, V1]>>une_limite_interne(Cas, Avant, L, _, V0, V1), Ls, Vs, []).

% --- le balayage au pas de 1 -----------------------------------------------------------------------------------------

% Chaque balayage est réparti entre quatre processus (les tries vivants sont communs aux fils d'un processus : des fils ne pourraient
% pas les compter) : le processus I prend les limites I+1, I+5, I+9, … jusqu'à son premier appel achevé.
tranches(4).

% balayer(+Constr, -NbLimites, -Violations) : Constr construit le cas ; toutes les limites de 1 à NbLimites
balayer(Constr, N, Vs) :-
    tranches(M), Max is M-1, numlist(0, Max, Is),
    maplist(lancer(Constr, M), Is, Fils),
    maplist(recueillir, Fils, Resultats),                          % un processus en échec fait échouer le test
    maplist([r(Fin, _), Fin]>>true, Resultats, Fins), maplist([r(_, V), V]>>true, Resultats, Vss),
    min_list(Fins, Min), max_list(Fins, N),
    % chaque tranche s'achève au même coût : sans quoi des limites de la fin auraient été sautées
    ( N - Min < M -> Ecart = [] ; Ecart = [v(N, tranches_inegales, Fins)] ),
    append(Vss, Vs0), sort(1, @=<, Vs0, Vs1), append(Vs1, Ecart, Vs).

lancer(Constr, M, I, Pid-Flux) :-
    ce_fichier(F), current_prolog_flag(executable, Swipl),
    format(atom(But), "tranche(~q, ~d, ~d)", [Constr, I, M]),
    process_create(Swipl, ['-f', none, '-g', But, '-t', halt, F], [stdout(pipe(Flux)), process(Pid)]),
    set_stream(Flux, encoding(utf8)).
recueillir(Pid-Flux, R) :-
    call_cleanup(read_term(Flux, R, []), close(Flux)),
    process_wait(Pid, Statut),
    assertion(Statut == exit(0)), assertion(R = r(_, _)).

% tranche(+Constr, +I, +M) : le travail d'un processus ; écrit r(LimiteDAchevement, Violations)
% interne(Base) : la limite porte sur l'appel imbriqué fait dans K, non sur l'appel englobant
tranche(interne(Base), I, M) :- !,
    sans_agc(_), call(Base, Cas0), cas_interne(Cas0, int_limite, Cas),
    cout_interne(Cas, Cout), tries_vivants(Avant), L is I+1,
    balayer_interne(L, M, Cas, Avant, Cout, Fin, Vs, []),
    format("~q.~n", [r(Fin, Vs)]).
tranche(Constr, I, M) :-
    sans_agc(_), call(Constr, Cas),
    verdict(Cas, _), verdict(Cas, _),                              % chargements et index paresseux faits avant de compter
    verificateur:vider_memo_graphes,
    statistics(inferences, I0), verdict(Cas, _), statistics(inferences, I1), Cout is I1-I0,
    tries_vivants(Avant), L is I+1,
    balayer(L, M, Cas, Avant, Cout, Fin, Vs, []),
    format("~q.~n", [r(Fin, Vs)]).

balayer(L, M, Cas, Avant, Cout, Fin, Vs, Vs0) :-
    Cas = c(K, G, Q, P, Attendu),
    ( L > 4*Cout+1000 -> throw(error(balayage_sans_fin(L, Cout), _)) ; true ),
    rearmer, verificateur:vider_memo_graphes,                      % chaque limite part du même état : mêmes points d'arrêt
    catch(( call_with_inference_limit(verificateur:verifier(K, G, Q, en, P, V), L, R) -> true ; R = echec ),
          E, R = exception(E)),
    residu(Avant, Res1),
    noter(Res1 == aucun, v(L, apres_interruption, Res1-R), Vs, Vs1),
    ( Res1 == aucun -> true ; nettoyer(Avant) ),
    (   catch(verdict(Cas, V2), E2, V2 = exception(E2)) -> true ; V2 = echec ),     % mémo des graphes laissé tel quel
    noter(V2 =@= Attendu, v(L, verdict_suivant, V2), Vs1, Vs2),
    residu(Avant, Res2),
    noter(Res2 == aucun, v(L, apres_appel_complet, Res2), Vs2, Vs3),
    ( Res2 == aucun -> true ; nettoyer(Avant) ),
    % les tries détruits restent des atomes : ramassés ici, après les comptes, pour que current_trie/1 reste rapide
    ( (L//M) mod 200 =:= 0 -> garbage_collect_atoms ; true ),
    (   R == inference_limit_exceeded
    ->  L1 is L+M, balayer(L1, M, Cas, Avant, Cout, Fin, Vs3, Vs0)
    ;   Fin = L,
        noter(( memberchk(R, [true, !]), V =@= Attendu ), v(L, achevement, R-V), Vs3, Vs4),
        % un achèvement bien avant le coût d'un appel complet serait une interruption avalée
        noter(2*L >= Cout, v(L, achevement_premature, cout(Cout)), Vs4, Vs0)
    ).

noter(Cond, V, Vs, Suite) :- ( call(Cond) -> Vs = Suite ; Vs = [V|Suite] ).

resume(Titre, N, Vs) :-
    length(Vs, NV), format(user_error, "~n% interruption, ~w : limites 1 a ~d, ~d violations~n", [Titre, N, NV]),
    ( Vs = [V|_] -> format(user_error, "% premiere violation : ~q~n", [V]) ; true ).
premieres(Vs, P) :- length(Vs, N), M is min(N, 3), length(P, M), append(P, _, Vs).

% --- les exceptions levées à la n-ième consultation de K -------------------------------------------------------------

compter(E, _) :-
    nb_getval(int_compte, C0), C is C0+1, nb_setval(int_compte, C),
    ( nb_getval(int_cible, C) -> throw(E) ; true ).

% balayer_exceptions(+Cas, +Exception, -NbPoints, -Violations) : un point par consultation de K, jusqu'à ce qu'aucune ne lève
balayer_exceptions(c(K, G, Q, P, Attendu), E, N, Vs) :-
    delegue(K, int_panne, user:compter(E)),
    nb_setval(int_compte, 0), nb_setval(int_cible, 0),
    tries_vivants(Avant),
    points(1, c(int_panne, G, Q, P, Attendu), Avant, N, Vs, []).

points(I, Cas, Avant, N, Vs, Vs0) :-
    Cas = c(K, G, Q, P, Attendu),
    ( I > 100000 -> throw(error(balayage_sans_fin(I), _)) ; true ),
    verificateur:vider_memo_graphes,
    nb_setval(int_compte, 0), nb_setval(int_cible, I),
    catch(( verificateur:verifier(K, G, Q, en, P, V) -> R = verdict(V) ; R = echec ), Ex, R = leve(Ex)),
    nb_getval(int_compte, C),
    residu(Avant, Res1),
    noter(Res1 == aucun, v(I, apres_exception, Res1-R), Vs, Vs1),
    ( Res1 == aucun -> true ; nettoyer(Avant) ),
    nb_setval(int_cible, 0),
    (   catch(verdict(Cas, V2), E2, V2 = exception(E2)) -> true ; V2 = echec ),
    noter(V2 =@= Attendu, v(I, verdict_suivant, V2), Vs1, Vs2),
    residu(Avant, Res2),
    noter(Res2 == aucun, v(I, apres_appel_complet, Res2), Vs2, Vs3),
    ( Res2 == aucun -> true ; nettoyer(Avant) ),
    (   C >= I
    ->  I1 is I+1, points(I1, Cas, Avant, N, Vs3, Vs0)
    ;   N is I-1, noter(R == verdict(Attendu), v(I, sans_exception, R), Vs3, Vs0)
    ).

% --- des K tirés au sort ---------------------------------------------------------------------------------------------

% graine(-G) : la graine fixe, puis celle de l'environnement
graine(20261224).
graine(G) :- getenv('OEDIPAMAAS_GRAINE_INTERRUPTION', A), atom_number(A, G), integer(G).

% un chemin « wyvern » … « stone » de 2 à 5 pas, « beast » un nœud intermédiaire, des pas proposés après « beast » (au moins un),
% et des pas attestés hors du chemin
cas_alea(I, c(K, G, Q, P, accepte), c(K, G, Q, Faux, rejete([hypotheses]))) :-
    random_between(1, 2, Avant), random_between(1, 3, Apres), random_between(0, 4, Hors),
    atom_concat(int_alea_, I, Nom),
    numlist(1, Avant, As), numlist(1, Apres, Bs),
    maplist([J, N]>>atom_concat(a, J, N), As, NAs), maplist([J, N]>>atom_concat(b, J, N), Bs, NBs),
    append([c_w|NAs], [c_b], Bas), append([c_b|NBs], [c_s], Haut),
    findall(att(inclus(X, Y)), append(_, [X, Y|_], Bas), F1),
    findall(inclus(X, Y), append(_, [X, Y|_], Haut), Hs0),
    random_between(1, Apres, IProp),
    findall(F, ( nth1(J, Hs0, H), ( J =:= IProp -> F = prop(H) ; random_member(Nat, [att, prop]), F =.. [Nat, H] ) ), F2),
    findall(att(inclus(N, c_h)), ( between(1, Hors, J), random_member(N, [c_w, c_b, c_s]), J > 0 ), F30), sort(F30, F3),
    append([[att(sens(en, n, wyvern, c_w)), att(exhaustif(sens(en, n, wyvern))),
             att(sens(en, n, beast, c_b)), att(exhaustif(sens(en, n, beast))),
             att(sens(en, n, stone, c_s)), att(exhaustif(sens(en, n, stone)))], F1, F2, F3], Faits),
    k_de_faits(Nom, complet, Faits, K),
    Q = requete(q, type(v(x), beast)),
    graphe_du_cas(en, [entite(e1, wyvern, p_1), entite(e2, stone, p_2), neg(e2)], G),
    once(preuves_reference(K, G, Q, [langue_requete(en)], [P|_])),
    P = preuve(Id, Vs, Rg, S, Js, Hyps),
    once(select(hyp(_, negation_non_etablie(_, _, _)), Hyps, Reste)),
    Faux = preuve(Id, Vs, Rg, S, Js, Reste).

% des limites tirées au sort : Nb sur toute la durée de l'appel, Nb parmi ses 100 dernières inférences (les vidages de sortie)
limites_alea(Cas, Nb, Vs) :-
    verdict(Cas, _), verificateur:vider_memo_graphes,
    statistics(inferences, I0), verdict(Cas, _), statistics(inferences, I1), Cout is I1-I0,
    tries_vivants(Avant), Max is Cout+200,
    Fin is max(1, Cout-100),
    findall(L, ( between(1, Nb, _), ( random_between(1, Max, L) ; random_between(Fin, Max, L) ) ), Ls),
    foldl(une_limite(Cas, Avant), Ls, Vs, []).

une_limite(Cas, Avant, L, Vs, Vs0) :-
    Cas = c(K, G, Q, P, Attendu),
    verificateur:vider_memo_graphes,
    ( call_with_inference_limit(verificateur:verifier(K, G, Q, en, P, V), L, R) -> true ; R = echec ),
    residu(Avant, Res1),
    noter(Res1 == aucun, v(L, apres_interruption, Res1-R), Vs, Vs1),
    ( Res1 == aucun -> true ; nettoyer(Avant) ),
    noter(( R == inference_limit_exceeded ; V =@= Attendu ), v(L, achevement, R-V), Vs1, Vs2),
    verdict(Cas, V2),
    noter(V2 =@= Attendu, v(L, verdict_suivant, V2), Vs2, Vs3),
    residu(Avant, Res2),
    noter(Res2 == aucun, v(L, apres_appel_complet, Res2), Vs3, Vs0),
    ( Res2 == aucun -> true ; nettoyer(Avant) ).

% --- les tests -------------------------------------------------------------------------------------------------------

:- begin_tests(verificateur_interruption, [setup(sans_agc(A)), cleanup(avec_agc(A))]).

% le témoin : un reste posé à la main est vu (sans quoi les tests suivants ne prouveraient rien)
test(temoin_un_reste_est_vu, [true(R0-R == aucun-residu(pas_memo(1), fermetures(0), tries(1), niveau(0)))]) :-
    tries_vivants(Avant), residu(Avant, R0),
    trie_new(T), assertz(verificateur:pas_memo(1-temoin, trie(T))),
    residu(Avant, R), nettoyer(Avant).

% les cas sont bien ceux annoncés, et ils rangent des pas dans un trie (le balayage porte sur quelque chose)
test(cas_avec_trie, [forall(member(Constr, [cas_accepte, cas_rejete, cas_mini])), true(V-Vu == Attendu-oui)]) :-
    call(Constr, Cas), Cas = c(_, _, _, _, Attendu),
    nb_setval(int_trie_vu, non),
    setup_call_cleanup(
        wrap_predicate(verificateur:vider_memo_recherche, int_temoin, W,
                       ( ( verificateur:pas_memo(_, trie(_)) -> nb_setval(int_trie_vu, oui) ; true ), W )),
        verdict(Cas, V),
        unwrap_predicate(verificateur:vider_memo_recherche, int_temoin)),
    nb_getval(int_trie_vu, Vu).

test(limite_preuve_acceptee, [true(NV-Pr == 0-[])]) :-
    balayer(cas_accepte, N, Vs), resume(acceptee, N, Vs), length(Vs, NV), premieres(Vs, Pr).

test(limite_preuve_rejetee, [true(NV-Pr == 0-[])]) :-
    balayer(cas_rejete, N, Vs), resume(rejetee, N, Vs), length(Vs, NV), premieres(Vs, Pr).

test(limite_appel_imbrique, [true(NV-Pr-Vi == 0-[]-accepte)]) :-
    cas_imbrique(Cas), verdict(Cas, accepte), nb_getval(int_verdict_interne, Vi),
    balayer(cas_imbrique, N, Vs), resume(imbrique, N, Vs), length(Vs, NV), premieres(Vs, Pr).

test(exception_dans_k,
     [forall(( member(Constr, [cas_accepte, cas_rejete, cas_imbrique]),
               member(E, [error(panne_essai, x), error(resource_error(essai), x)]) )),
      true(NV-Pr == 0-[])]) :-
    call(Constr, Cas), balayer_exceptions(Cas, E, N, Vs),
    assertion(N > 0),
    format(user_error, "~n% exception ~w, ~w : ~d points de levee~n", [E, Constr, N]),
    length(Vs, NV), premieres(Vs, Pr).

test(limites_k_alea, [forall(graine(Graine)), true(NV-Pr == 0-[])]) :-
    set_random(seed(Graine)),
    findall(Vs1, ( between(1, 8, I), format(atom(J), "~d_~d", [Graine, I]),
                   cas_alea(J, CasA, CasR), member(Cas, [CasA, CasR]), limites_alea(Cas, 30, Vs1) ), Vss),
    assertion(length(Vss, 16)),
    append(Vss, Vs), length(Vs, NV), premieres(Vs, Pr),
    format(user_error, "~n% graine ~d : 16 cas, 960 limites, ~d violations~n", [Graine, NV]).

% le niveau du vidage refait dans le gestionnaire : accepté (cas_mini) et rejeté par INC-4 (cas_rejete), les verdicts restent
% ceux du cas sans interruption, à toute limite interne, de 1 au premier achèvement de l'appel interne
test(limite_dans_k_englobant_continue, [forall(member(Base, [cas_mini, cas_rejete])), true(NV-Pr == 0-[])]) :-
    balayer(interne(Base), N, Vs), assertion(N > 1),
    resume(interne(Base), N, Vs), length(Vs, NV), premieres(Vs, Pr).

test(limite_dans_k_alea, [forall(graine(Graine)), true(NV-Pr == 0-[])]) :-
    set_random(seed(Graine)),
    findall(Vs1, ( between(1, 4, I), format(atom(J), "lim_~d_~d", [Graine, I]),
                   cas_alea(J, CasA, CasR), member(S-Cas, [a-CasA, r-CasR]),
                   atomic_list_concat([int_interne, Graine, I, S], '_', M),
                   limites_internes_alea(Cas, M, 30, Vs1) ), Vss),
    assertion(length(Vss, 8)),
    append(Vss, Vs), length(Vs, NV), premieres(Vs, Pr),
    format(user_error, "~n% graine ~d, limite dans K : 8 cas, 480 limites, ~d violations~n", [Graine, NV]).

:- end_tests(verificateur_interruption).
