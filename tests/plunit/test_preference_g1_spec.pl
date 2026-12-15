:- encoding(utf8).
/*  La garantie G1 (F-26 (b), décision de la propriétaire du 15/12) : le noyau ne demande aucune clé à la politique de préférence
    pour un candidat d'atome nom(_, _). Tests écrits d'après la spécification du contrat de la garantie (docs/POLITIQUE_PREFERENCE.md,
    § 4.1, § 4.2, § 6.1, § 6.1 bis, § 12.2, § 13.3) et non d'après le code :

      - pour un atome nom(R, Ks), preference:cle_candidat/4 n'est JAMAIS appelée, et les candidats sont rangés dans l'ordre
        historique, c'est-à-dire msort des candidats ;
      - pour tout autre atome, le comportement actuel : L (clé primaire), puis la clé de la politique, puis l'ordre historique ;
        les erreurs politique_cle_absente, politique_cle_non_close, politique_cle_non_deterministe et politique_exception
        restent levées comme avant ;
      - conséquences : (1) pour toute politique, la classe des certifications et les statuts en calcul complet sont ceux de
        `historique` (propositions 2 et 3 du § 6.1, garanties par construction) ; (2) une politique dont la clé lève une exception,
        échoue, rend une clé non close ou plusieurs clés, UNIQUEMENT sur des candidats nom, ne provoque aucune erreur ; (3) les
        erreurs sur les atomes non nom sont inchangées ; (4) `historique` est inchangé.

    Valeurs attendues (aucune ne vient d'une sortie du moteur) :
      - un atome nom : rangement = msort (ordre historique) ; une politique ignorée sur les noms rend EXACTEMENT le résultat de
        `historique` quand sa clé est constante ailleurs (§ 4.2 : « une politique constante redonne exactement l'ordre historique ») ;
      - ce_incompletude (§ 6.1 bis, proposition 2 bis) : sous historique, etablie_sous_hypotheses ; ce_renommage : l'échange des
        identifiants n1 et n2 donne etablie ; sous G1 une politique « préfère n2 » (ou n1) ne peut plus changer ni l'un ni l'autre ;
      - les erreurs : § 13.3 (politique_cle_absente, politique_cle_non_deterministe, politique_cle_non_close, politique_exception) et
        § 4.1, point 5 (une exception remonte telle quelle) ; budget_epuise et temps_depasse levés par une politique deviennent
        politique_exception(Nom, E) (§ 13.3).

    Groupes :
      g1_ignore_nom     (métamorphiques) des politiques adverses à clé de nom (ordre inverse de l'identifiant, deux hachages, « préfère n1 »,
                        « préfère n2 ») rendent exactement le résultat, la vue et le lot de `historique` sur les 72 cas du harnais, les cas
                        tirés, les mondes jouets et le générateur sensible (au moins deux atomes nom couplés : motif du § 6.1 bis) ;
                        ce_incompletude et ce_renommage ; le rangement d'un atome nom est msort ; la couverture du générateur
      g1_toute_politique des politiques qui varient aussi sur les atomes non nom (hachage de tout, clé lexicale, clé de rôle) rendent
                        statut, classe, projection {(σ, classe)}, Cmin, NCmin, Fmin de `historique` ; la clé lexicale agit toujours
                        (contrôle : le résultat exact change sur ce_incompletude)
      g1_sans_erreur    une politique qui lève, échoue, rend une clé non close ou plusieurs clés sur les seuls noms : aucune erreur
                        (satisfaire, solutions_classees, satisfaire_lot) ; instrumentation : zéro appel de cle_candidat sur un atome nom
      g1_erreurs_hors_nom les quatre erreurs restent levées sur les atomes non nom (et la politique est toujours consultée pour eux)
      g1_historique     `historique` inchangé : défaut = explicite, aucune clé demandée, accord avec la référence sur les contre-exemples

    Les politiques de test sont enregistrées à l'exécution (assertz, retirées en fin de groupe), jamais en production.

    Portée des tests (revue du 15/12, C5) : les tests sur les sources cas72 (72 cas du harnais), gen (cas tirés) et toy (mondes
    jouets) sont des RÉGRESSIONS, non des épreuves de G1 : ils passent aussi contre un noyau sans G1, car aucun candidat de nom
    n'y atteint la politique (c'est le cas de cles_de_nom_72_cas, cles_de_nom_cas_tires, cles_de_nom_mondes_jouets, des
    defauts_sur_les_noms_* sur ces trois sources, et de zero_appel_sur_un_atome_nom_72_cas et _cas_tires). Seuls le générateur
    sensible (deux atomes nom couplés) et les contre-exemples discriminent G1 : sans G1, 21 des 48 tests de ce fichier échouent.

    Génération : graine OEDIPAMAAS_GRAINE_G1 (entier ; défaut 20261216). Nombre de cas tirés et de mondes jouets :
    OEDIPAMAAS_CAS_G1 (défaut 30) ; nombre de cas du générateur sensible : OEDIPAMAAS_CAS_SENSIBLES_G1 (défaut 150). La graine est
    affichée ; un échec la rappelle. Les contrôles de couverture (le générateur atteint des cas sensibles) ne valent que pour la graine
    par défaut : sous une autre graine, la couverture est mesurée (sortie d'erreur), pas exigée.  */
:- use_module(donnees_noyau04/t_harnais).
:- use_module(donnees_noyau04/t_gen).
:- use_module('../../oedipamaas/socle/satisfaction').
:- use_module('../../oedipamaas/socle/satisfaction_reference').
:- use_module('../../oedipamaas/socle/verificateur').
:- use_module('../../oedipamaas/socle/requetes', []).
:- use_module('../../oedipamaas/socle/preference', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(random)).
:- use_module(library(yall)).
:- use_module(library(prolog_wrap)).

:- dynamic g1_cas/6.            % g1_cas(Source, Id, K, G, Q, LQ)
:- dynamic g1_pret/1.
:- dynamic g1_ref_c/3.          % g1_ref_c(Source, Id, Calc) : le calcul de historique, mémoïsé
:- dynamic g1_instr/0.
:- dynamic g1_actif/1.
:- dynamic g1_appel/2.          % g1_appel(Politique, nom | autre) : les appels de preference:cle_candidat/4
:- dynamic g1_capt/3.           % g1_capt(Politique, Ai, Cs) : les candidats rangés d'un atome, vus par candidats_d_atome/5
:- dynamic g1_mes/2.

% =====================================================================================================================
% Les paramètres
% =====================================================================================================================

g1_graine(G) :- ( getenv('OEDIPAMAAS_GRAINE_G1', A), atom_number(A, G0), integer(G0) -> G = G0 ; G = 20261216 ).
g1_graine_par_defaut :- g1_graine(G), G =:= 20261216.
g1_nombre(N) :- ( getenv('OEDIPAMAAS_CAS_G1', A), atom_number(A, N0), integer(N0), N0 > 0 -> N = N0 ; N = 30 ).
g1_nombre_sensibles(N) :- ( getenv('OEDIPAMAAS_CAS_SENSIBLES_G1', A), atom_number(A, N0), integer(N0), N0 > 0 -> N = N0 ; N = 150 ).

:- initialization(( g1_graine(G), g1_nombre(N), g1_nombre_sensibles(M),
                    format(user_error, "% test_preference_g1_spec : graine ~w (OEDIPAMAAS_GRAINE_G1), ~w cas tirés et mondes (OEDIPAMAAS_CAS_G1), ~w cas sensibles (OEDIPAMAAS_CAS_SENSIBLES_G1)~n", [G, N, M]) )).

% =====================================================================================================================
% Les politiques de test (enregistrées à l'exécution, retirées en fin de groupe ; jamais en production)
%   à clé de nom (0 ailleurs) : g1_nom_inv (l'identifiant d'occurrence à l'envers), g1_nom_hache_a, g1_nom_hache_b, g1_prefere_n1,
%                               g1_prefere_n2  -- adverses : sous main elles changent le rangement des noms, donc la classe
%   à erreur sur les noms seuls (0 ailleurs) : g1_nom_exc (exception), g1_nom_echoue (échoue), g1_nom_non_close, g1_nom_multi (deux
%                               clés), g1_nom_budget et g1_nom_temps (budget_epuise, temps_depasse levés par la politique)
%   à erreur hors noms seuls (0 sur les noms) : g1_hors_exc, g1_hors_echoue, g1_hors_non_close, g1_hors_multi, g1_hors_budget,
%                               g1_hors_temps
%   g1_partout_exc : lève sur tout candidat
%   qui varient aussi hors nom : g1_tout_hache_a/b/c (hachage de chaque candidat), g1_lex_sb (la clé lexicale préfère le sens sb),
%                               g1_role (hachage des seuls rôles)
%   g1_compteur : clé 0 partout (l'instrumentation compte les appels)
% =====================================================================================================================

g1_pol_nom([g1_nom_inv, g1_nom_hache_a, g1_nom_hache_b, g1_prefere_n1, g1_prefere_n2]).
g1_pol_nom_erreur([g1_nom_exc, g1_nom_echoue, g1_nom_non_close, g1_nom_multi, g1_nom_budget, g1_nom_temps]).
g1_pol_hors_erreur([g1_hors_exc, g1_hors_echoue, g1_hors_non_close, g1_hors_multi, g1_hors_budget, g1_hors_temps]).
g1_pol_toutes([g1_tout_hache_a, g1_tout_hache_b, g1_tout_hache_c, g1_lex_sb, g1_role]).
g1_pol_divers([g1_partout_exc, g1_compteur]).

g1_toutes_les_politiques(Ps) :-
    g1_pol_nom(A), g1_pol_nom_erreur(B), g1_pol_hors_erreur(C), g1_pol_toutes(D), g1_pol_divers(E),
    append([A, B, C, D, E], Ps).

g1_nom(nom(_, _)).
g1_lexical(couverture(_, S0, _), S0).
g1_lexical(chemin(_, [S0|_]), S0).
g1_graine_pol(G) :- ( nb_current(g1_graine_pol, G0) -> G = G0 ; G = 0 ).
g1_neg(X, Y) :- Y is -X.

g1_cle(g1_nom_inv, At, appui(O, _, _, _), C) :- ( g1_nom(At) -> atom_codes(O, Cs), maplist(g1_neg, Cs, Ns), C = k(Ns) ; C = 0 ).
g1_cle(g1_nom_hache_a, At, appui(O, _, _, Lien), C) :- ( g1_nom(At) -> g1_graine_pol(G), term_hash(G-a-O-Lien, C) ; C = 0 ).
g1_cle(g1_nom_hache_b, At, appui(O, _, _, _), C) :- ( g1_nom(At) -> g1_graine_pol(G), term_hash(G-b-O-At, C0), C is -C0 ; C = 0 ).
g1_cle(g1_prefere_n1, At, appui(O, _, _, _), C) :- ( g1_nom(At) -> ( O == n1 -> C = 0 ; C = 1 ) ; C = 0 ).
g1_cle(g1_prefere_n2, At, appui(O, _, _, _), C) :- ( g1_nom(At) -> ( O == n2 -> C = 0 ; C = 1 ) ; C = 0 ).
g1_cle(g1_nom_exc, At, _, C) :- ( g1_nom(At) -> throw(g1_exception_de_test) ; C = 0 ).
g1_cle(g1_nom_echoue, At, _, C) :- ( g1_nom(At) -> fail ; C = 0 ).
g1_cle(g1_nom_non_close, At, _, C) :- ( g1_nom(At) -> C = k(_) ; C = 0 ).
g1_cle(g1_nom_multi, At, _, C) :- ( g1_nom(At) -> ( C = 0 ; C = 1 ) ; C = 0 ).
g1_cle(g1_nom_budget, At, _, C) :- ( g1_nom(At) -> throw(budget_epuise) ; C = 0 ).
g1_cle(g1_nom_temps, At, _, C) :- ( g1_nom(At) -> throw(temps_depasse) ; C = 0 ).
g1_cle(g1_hors_exc, At, _, C) :- ( g1_nom(At) -> C = 0 ; throw(g1_exception_de_test) ).
g1_cle(g1_hors_echoue, At, _, C) :- ( g1_nom(At) -> C = 0 ; fail ).
g1_cle(g1_hors_non_close, At, _, C) :- ( g1_nom(At) -> C = 0 ; C = k(_) ).
g1_cle(g1_hors_multi, At, _, C) :- ( g1_nom(At) -> C = 0 ; ( C = 0 ; C = 1 ) ).
g1_cle(g1_hors_budget, At, _, C) :- ( g1_nom(At) -> C = 0 ; throw(budget_epuise) ).
g1_cle(g1_hors_temps, At, _, C) :- ( g1_nom(At) -> C = 0 ; throw(temps_depasse) ).
g1_cle(g1_partout_exc, _, _, _) :- throw(g1_exception_de_test).
g1_cle(g1_tout_hache_a, At, Ap, C) :- g1_graine_pol(G), term_hash(G-a-At-Ap, C).
g1_cle(g1_tout_hache_b, At, Ap, C) :- g1_graine_pol(G), term_hash(G-b-Ap-At, C0), C is -C0.
g1_cle(g1_tout_hache_c, _, Ap, C) :- g1_graine_pol(G), term_hash(G-c-Ap, C).
g1_cle(g1_lex_sb, _, appui(_, _, _, Lien), C) :- ( g1_lexical(Lien, S0) -> ( S0 == sb -> C = 0 ; C = 1 ) ; C = 0 ).
g1_cle(g1_role, At, Ap, C) :- ( At = role(_, _, _) -> g1_graine_pol(G), term_hash(G-r-Ap, C) ; C = 0 ).
g1_cle(g1_compteur, _, _, 0).

g1_enregistrer :-
    g1_retirer, g1_toutes_les_politiques(Ps),
    forall(member(P, Ps),
           (   assertz(preference:politique(P, 1, aucune)),
               assertz(( preference:cle_candidat(P, _, candidat(At, Ap, _, _), C) :- user:g1_cle(P, At, Ap, C) ))
           )).
g1_retirer :-
    g1_toutes_les_politiques(Ps),
    forall(member(P, Ps), ( retractall(preference:politique(P, _, _)), retractall(preference:cle_candidat(P, _, _, _)) )).

% =====================================================================================================================
% L'instrumentation : une enveloppe de preference:cle_candidat/4 (les appels, par sorte d'atome) et de
% satisfaction:retenus_conjoints/8 (les candidats rangés vus par candidats_d_atome/5) ; aucun fichier modifié
% =====================================================================================================================

g1_installer :-
    (   g1_instr -> true
    ;   wrap_predicate(preference:cle_candidat(P, _Ctx, Cand, _Cle), g1_appels, W1,
                       ( user:g1_noter_appel(P, Cand), W1 )),
        wrap_predicate(satisfaction:retenus_conjoints(K, M, S, As, _Hc, _Es, _Ds, _Choix), g1_rangs, W2,
                       ( W2, user:g1_noter_rangs(K, M, S, As) )),
        assertz(g1_instr)
    ).
g1_noter_appel(P, Cand) :-
    (   g1_actif(appels)
    ->  (   Cand = candidat(At, _, _, _) -> ( g1_nom(At) -> Genre = nom ; Genre = autre ) ; Genre = inconnu ),
        assertz(g1_appel(P, Genre))
    ;   true
    ).
g1_noter_rangs(K, M, S, As) :-
    (   g1_actif(rangs), nb_current(g1_pol_courante, Pol)
    ->  forall(( member(A, As), satisfaction:candidats_d_atome(K, M, S, A, Ai-Cs) ), assertz(g1_capt(Pol, Ai, Cs)))
    ;   true
    ).
% les modifications de l'état passent par des prédicats de user : un assertz écrit dans le corps d'un test irait dans le module du groupe
g1_vider_appels :- retractall(g1_appel(_, _)).
g1_activer(X) :- assertz(g1_actif(X)).
g1_desactiver(X) :- retractall(g1_actif(X)).
g1_appels_de(Pol, Genre, N) :- aggregate_all(count, g1_appel(Pol, Genre), N).

% =====================================================================================================================
% Les appels, les comparaisons
% =====================================================================================================================

g1_run(Pol, K, G, Q, LQ, Res) :-
    satisfaction:oublier_tables, nb_setval(g1_pol_courante, Pol),
    satisfaction:satisfaire(K, G, Q, [langue_requete(LQ), preference(Pol), budget(inf)], Res).
g1_vue(Pol, K, G, Q, LQ, Vue) :-
    satisfaction:oublier_tables, nb_setval(g1_pol_courante, Pol),
    satisfaction:solutions_classees(K, G, Q, [langue_requete(LQ), preference(Pol)], Vue).
g1_lot(Pol, K, G, Q, LQ, Rs) :-
    satisfaction:oublier_tables, nb_setval(g1_pol_courante, Pol),
    satisfaction:satisfaire_lot(K, G, [Q], [langue_requete(LQ), preference(Pol)], Rs).

% un essai : ok(X), erreur(E) ou echec
g1_essai(Goal, X, Out) :- catch(( call(Goal) -> Out = ok(X) ; Out = echec ), E, Out = erreur(E)).

% le calcul d'une politique sur un cas : calc(Résultat, Vue, Lot), chacun ok(_), erreur(_) ou echec
g1_calculer(Pol, K, G, Q, LQ, calc(R, V, L)) :-
    g1_essai(g1_run(Pol, K, G, Q, LQ, X1), X1, R),
    g1_essai(g1_vue(Pol, K, G, Q, LQ, X2), X2, V),
    g1_essai(g1_lot(Pol, K, G, Q, LQ, X3), X3, L).

% idem, sans le lot (la comparaison de classe ne lit que le résultat et la vue)
g1_calculer_rv(Pol, K, G, Q, LQ, calc(R, V, ignore)) :-
    g1_essai(g1_run(Pol, K, G, Q, LQ, X1), X1, R),
    g1_essai(g1_vue(Pol, K, G, Q, LQ, X2), X2, V).

g1_ref(Src, Id, Calc) :-
    (   g1_ref_c(Src, Id, C0) -> Calc = C0
    ;   g1_cas(Src, Id, K, G, Q, LQ), g1_calculer(historique, K, G, Q, LQ, C0), assertz(g1_ref_c(Src, Id, C0)), Calc = C0
    ).

g1_classe(Hs, Cl) :- ( Hs == [] -> Cl = vraie ; Cl = sous_hypotheses ).
g1_preuves(resultat(_, Els, _), Ps) :- include([P]>>( P = preuve(_, _, _, _, _, _) ), Els, Ps).
g1_proj_preuves(Ps, Sgs) :-
    findall(Sg-Cl, ( member(preuve(_, _, _, Sg, _, Hs), Ps), g1_classe(Hs, Cl) ), Sgs0), msort(Sgs0, Sgs).
% la signature d'un résultat : le statut, la complétude, la projection {(σ, classe)} des preuves
g1_sig(resultat(St, Els, Cpl), sig(St, Cpl, ElsN)) :-
    (   memberchk(St, [etablie, etablie_sous_hypotheses]) -> g1_preuves(resultat(St, Els, Cpl), Ps), g1_proj_preuves(Ps, ElsN) ; ElsN = Els ).
% la projection de la vue : {(σ, sélection, classe)}, et Cmin, NCmin, Fmin tels quels
g1_proj_vue(vue(Cert, C, N, F), proj(Cs, C, N, F)) :-
    findall(S-Sel-Cl, ( member(cert(Cl0, S, Sel), Cert), ( Cl0 == vraie -> Cl = vraie ; Cl = sous_hypotheses ) ), L), msort(L, Cs).

% une forme courte d'un calcul, pour les messages
g1_court(ok(resultat(St, _, Cpl)), ok(St, Cpl)) :- !.
g1_court(ok(vue(Cert, _, _, _)), ok(vue(N))) :- !, length(Cert, N).
g1_court(X, X).

% toutes les preuves rendues sont acceptées par le vérificateur
g1_pbs_verif(Pol, K, G, Q, LQ, ok(Res), Pbs) :-
    Res = resultat(_, _, _), !,
    g1_preuves(Res, Ps),
    findall(non_acceptee(Pol, V), ( member(P, Ps), verificateur:verifier(K, G, Q, LQ, P, V), V \== accepte ), Pbs).
g1_pbs_verif(_, _, _, _, _, _, []).

% l'égalité EXACTE avec historique : résultat, vue, lot (les preuves, les témoins, les hypothèses compris) ; aucune erreur
g1_pbs_exact(Pol, Src, Id, Pbs) :-
    g1_cas(Src, Id, K, G, Q, LQ), g1_ref(Src, Id, calc(R0, V0, L0)),
    g1_calculer(Pol, K, G, Q, LQ, calc(R, V, L)),
    findall(P, ( member(Nom-X0-X, [resultat-R0-R, vue-V0-V, lot-L0-L]),
                 (   X0 = erreur(_) -> P = historique_en_erreur(Nom, X0)
                 ;   X = erreur(E) -> P = erreur(Pol, Nom, E)
                 ;   X0 =@= X -> fail
                 ;   g1_court(X0, C0), g1_court(X, C), P = ecart(Pol, Nom, historique(C0), politique(C)) ) ), Pbs1),
    g1_pbs_verif(Pol, K, G, Q, LQ, R, Pbs2),
    append(Pbs1, Pbs2, Pbs3), findall(Src-Id-P, member(P, Pbs3), Pbs).

% l'égalité de la CLASSE : statut, projection {(σ, classe)}, Cmin, NCmin, Fmin (propositions 2 et 3), pas les témoins
g1_pbs_classe(Pol, Src, Id, Pbs) :-
    g1_cas(Src, Id, K, G, Q, LQ), g1_ref(Src, Id, calc(R0, V0, _)),
    g1_calculer_rv(Pol, K, G, Q, LQ, calc(R, V, _)),
    findall(P, ( (   R0 = ok(X0), R = ok(X) -> g1_sig(X0, S0), g1_sig(X, S1), S0 \== S1, P = statut_ou_projection(Pol, S0, S1)
                 ;   V0 = ok(Y0), V = ok(Y), g1_proj_vue(Y0, P0), g1_proj_vue(Y, P1), P0 \== P1, P = vue_ou_projection(Pol, P0, P1)
                 ;   R0 = ok(_), R \= ok(_), P = pas_de_resultat(Pol, R)
                 ;   V0 = ok(_), V \= ok(_), P = pas_de_vue(Pol, V)
                 ;   R0 \= ok(_), P = historique_sans_resultat(R0) ) ), Pbs1),
    g1_pbs_verif(Pol, K, G, Q, LQ, R, Pbs2),
    append(Pbs1, Pbs2, Pbs3), findall(Src-Id-P, member(P, Pbs3), Pbs).

g1_pbs(Nom, Pbs) :-
    (   Pbs == [] -> true
    ;   g1_graine(G), format(user_error, "graine ~w (OEDIPAMAAS_GRAINE_G1)~n", [G]), t_harnais:signaler(Nom, Pbs), fail ).

% sur les cas des sources : les écarts exacts avec historique de chaque politique
g1_sur_les_cas(Nom, Mode, Sources, Pols) :-
    findall(Src-Id, ( member(Src, Sources), g1_cas(Src, Id, _, _, _, _) ), Cas), Cas \== [],
    findall(Pb, ( member(Src-Id, Cas), nb_setval(g1_graine_pol, 424242), member(Pol, Pols),
                  (   Mode == exact -> g1_pbs_exact(Pol, Src, Id, Pbs) ; g1_pbs_classe(Pol, Src, Id, Pbs) ),
                  member(Pb, Pbs) ), Tous),
    g1_pbs(Nom, Tous).

% =====================================================================================================================
% Les données : les cas du harnais (72), les cas tirés, les mondes jouets
% =====================================================================================================================

g1_donnees :-
    (   g1_pret(donnees) -> true
    ;   g1_nombre(N), g1_graine(G0),
        forall(cas_tranche_1(Id), ( t_harnais:preparer(Id, K, G, Q, _, LQ, _), assertz(g1_cas(cas72, Id, K, G, Q, LQ)) )),
        S1 is G0 + 7, set_random(seed(S1)),
        forall(between(1, N, I),
               (   k_faits_aleatoires(Faits), langues_aleatoires(LT, LQ), texte_aleatoire(LT, Fs, Es),
                   requete_aleatoire(LQ, LT, Faits, Es, Q),
                   atomic_list_concat([g1_k_gen, I], '_', K), atom_concat(g1_gen_, I, Nom),
                   reconstruire_k(K, Nom, complet, Faits), graphe_de(LT, Fs, G),
                   assertz(g1_cas(gen, I, K, G, Q, LQ))
               )),
        S2 is G0 + 13, set_random(seed(S2)),
        forall(between(1, N, I), g1_monde(I)),
        assertz(g1_pret(donnees))
    ).

% les mondes jouets : un mot de 2 à 4 sens par entité, 1 ou 2 entités, des arêtes sens -> cible au hasard
g1_monde(I) :-
    random_between(1, 2, NE), numlist(1, NE, Ks),
    findall(K-Ss, ( member(K, Ks), random_between(2, 4, NS), g1_sens_alea(I, K, NS, Ss) ), Mots),
    findall(T, ( member(J, [1, 2, 3]), format(atom(T), 'clm~w_t~w', [I, J]) ), Ts),
    findall(S-T-Fo, ( member(_-Ss, Mots), member(S-_, Ss), member(T, Ts), random(X), X < 0.45, random(Y), ( Y < 0.65 -> Fo = att ; Fo = prop ) ), Aretes),
    random_between(1, 3, NA),
    findall(V-T, ( between(1, NA, _), ( NE =:= 2, random(Z), Z < 0.5 -> V = y ; V = x ), random_member(T, Ts) ), As0), sort(As0, Atomes),
    findall(F, ( member(K-Ss, Mots), g1_mot(I, K, W), member(S-Fo, Ss), g1_fait_sens(Fo, W, S, F) ), FSens),
    findall(F, ( member(S-T-Fo, Aretes), ( Fo == att -> F = att(sous(S, T)) ; F = prop(sous(S, T)) ) ), FAr),
    append(FSens, FAr, Faits),
    atomic_list_concat([g1_k_toy, I], '_', K), atom_concat(toy_, I, Nom), reconstruire_k(K, Nom, complet, Faits),
    findall(entite(E, W, P), ( member(Kn, Ks), g1_mot(I, Kn, W), atom_concat(e, Kn, E), atom_concat(p_, Kn, P) ), Es),
    graphe_de(fr, Es, G),
    findall(type(v(V), T), member(V-T, Atomes), Ats),
    (   Ats = [A1] -> F1 = A1 ; F1 = et(Ats) ),
    assertz(g1_cas(toy, I, K, G, requete(q, F1), fr)).
g1_sens_alea(I, K, NS, Ss) :-
    findall(S-Fo, ( between(1, NS, J), format(atom(S), 'clm~w_s~w_~w', [I, K, J]), random(X), ( X < 0.8 -> Fo = att ; Fo = prop ) ), Ss).
g1_mot(I, K, Mot) :- format(atom(Mot), 'clm~w_w~w', [I, K]).
g1_fait_sens(att, W, S, att(sens(fr, n, W, S))).
g1_fait_sens(prop, W, S, prop(sens(fr, n, W, S))).

% =====================================================================================================================
% Le générateur qui atteint les cas sensibles : un mot w de deux ou trois sens, quatre clés AAA à DDD (des individus i1 à i3,
% des exhaustivités tirées), deux à quatre occurrences de noms sur e1 dont les identifiants n1 à n4 sont permutés, des requêtes
% à deux ou trois atomes nom (clés recoupées : INC-5 étendue), éventuellement un second porteur distinct (INC-6), un type, un
% événement avec un rôle ; les clés sans individu connu donnent un candidat designation_par_cle. Trois modes : « motif » (le motif
% du contre-exemple ce_incompletude, au hasard), « gabarit » et « libre » (plus de négations, d'entités niées, de classes).
% =====================================================================================================================

g1_tirer(Ps, X) :- random(R), g1_tirer_(Ps, R, X).
g1_tirer_([P-X|_], R, X) :- R < P, !.
g1_tirer_([P-_|Ps], R, X) :- R1 is R - P, g1_tirer_(Ps, R1, X).

g1_fo(att, F, att(F)).
g1_fo(prop, F, prop(F)).
g1_ajouter(none, _, Fs, Fs) :- !.
g1_ajouter(M, F, Fs, [E|Fs]) :- g1_fo(M, F, E).

g1_k_sens(Sw, Exw, F1) :-
    foldl(g1_sens_f(Exw), Sw, [], F0), g1_ajouter(Exw, exhaustif(sens(en, n, w)), F0, F1).
g1_sens_f(Exw, S, A0, A) :- ( Exw == att -> M = att ; g1_tirer([0.85-att, 0.15-prop], M) ), g1_ajouter(M, sens(en, n, w, S), A0, A).
g1_sous_fait(Pa, Pp, S-T, A0, A) :- Pn is 1 - Pa - Pp, g1_tirer([Pa-att, Pp-prop, Pn-none], M), g1_ajouter(M, sous(S, T), A0, A).
g1_designe_f(Ex, C, I, B0, B) :- ( Ex == att -> M = att ; g1_tirer([0.85-att, 0.15-prop], M) ), g1_ajouter(M, designe(en, C, I), B0, B).
g1_inclus_f(S2, S, A0, A) :- g1_tirer([0.25-att, 0.25-prop, 0.5-none], M), g1_ajouter(M, inclus(S, S2), A0, A).

% les individus d'une clé : Ex l'exhaustivité (att | prop | none), NI individus (modes gabarit et libre)
g1_cle_k(Mode, C, A0, A) :-
    (   Mode == gabarit
    ->  g1_tirer([0.8-att, 0.05-prop, 0.15-none], Ex), g1_tirer([0.15-0, 0.75-1, 0.1-2], NI)
    ;   g1_tirer([0.65-att, 0.1-prop, 0.25-none], Ex), g1_tirer([0.2-0, 0.55-1, 0.25-2], NI)
    ),
    g1_nb_ind(NI, Is),
    foldl(g1_designe_f(Ex, C), Is, A0, A1),
    (   Is == [], Ex == att -> A = A1 ; g1_ajouter(Ex, exhaustif(designe(en, C)), A1, A) ).
g1_nb_ind(NI, Is) :- random_permutation([i1, i2, i3], Is0), length(Is, NI), append(Is, _, Is0).

% le MOTIF du contre-exemple ce_incompletude, tiré avec des perturbations : quatre clés [Ka, Kb, Kc, Kd] (permutées) ; Ka désigne Ia, Kb
% et (le plus souvent) Kc désignent Ib, Kd ne désigne (le plus souvent) rien et n'est pas close (candidat designation_par_cle) ; deux atomes
% nom sur le même porteur dont les clés se recoupent (INC-5 étendue) ; un second porteur distinct (INC-6) ; les identifiants des quatre noms
% (n1 à n4) sont permutés : l'ordre des occurrences décide du premier candidat
g1_k_motif(Fs, Sw, Roles) :-
    g1_tirer([0.75-[sa, sb], 0.25-[sa, sb, sc]], Sw),
    foldl(g1_sens_motif, Sw, [att(exhaustif(sens(en, n, w)))], F1),
    foldl(g1_sous_t1_motif, Sw, F1, F2),
    random_permutation(['AAA', 'BBB', 'CCC', 'DDD'], Roles), Roles = [Ka, Kb, Kc, Kd],
    random_permutation([i1, i2, i3], [Ia, Ib, Ic]),
    g1_tirer([0.7-Ib, 0.15-Ia, 0.15-Ic], Ic2),
    g1_tirer([0.7-none, 0.3-Ic], Id),
    g1_cle_motif(Ka, [Ia], F2, F3), g1_cle_motif(Kb, [Ib], F3, F4), g1_cle_motif(Kc, [Ic2], F4, F5),
    (   Id == none -> g1_tirer([0.8-none, 0.2-att], Exd), g1_ajouter(Exd, exhaustif(designe(en, Kd)), F5, F6) ; g1_cle_motif(Kd, [Id], F5, F6) ),
    g1_tirer([0.12-prop, 0.88-none], A12), g1_ajouter(A12, alias(Ia, Ib), F6, Fs).
g1_sens_motif(S, A0, [att(sens(en, n, w, S))|A0]).
g1_sous_t1_motif(S, A0, A) :- g1_tirer([0.9-att, 0.1-prop], M), g1_ajouter(M, sous(S, t1), A0, A).
g1_cle_motif(C, [I], A0, A) :-
    g1_tirer([0.9-att, 0.1-none], Ex), g1_designe_f(Ex, C, I, A0, A1), g1_ajouter(Ex, exhaustif(designe(en, C)), A1, A).

g1_k_alea(Mode, Fs, Sw, W2) :-
    g1_tirer([0.6-[sa, sb], 0.4-[sa, sb, sc]], Sw), g1_tirer([0.6-att, 0.2-prop, 0.2-none], Exw),
    g1_k_sens(Sw, Exw, F2),
    findall(S-T, ( member(S, Sw), member(T, [t1, t2]) ), STs),
    foldl(g1_sous_fait(0.45, 0.25), STs, F2, F3a),
    g1_tirer([0.35-oui, 0.65-non], W2),
    (   W2 == oui
    ->  F3 = [att(sens(en, n, w2, s2)), att(exhaustif(sens(en, n, w2)))|F3b],
        foldl(g1_inclus_f(s2), [t1|Sw], F3a, F3b)
    ;   F3 = F3a
    ),
    g1_tirer([0.7-att, 0.3-prop], Mv), g1_ajouter(Mv, sens(en, v, tenir, st), F3, F4a), g1_ajouter(att, exhaustif(sens(en, v, tenir)), F4a, F4b),
    g1_tirer([0.6-att, 0.4-prop], Mt), g1_ajouter(Mt, sous(st, tv), F4b, F4c),
    foldl(g1_cle_k(Mode), ['AAA', 'BBB', 'CCC', 'DDD'], F4c, F5),
    g1_tirer([0.3-att, 0.25-prop, 0.45-none], A12), g1_ajouter(A12, alias(i1, i2), F5, F6),
    g1_tirer([0.3-att, 0.25-prop, 0.45-none], A23), g1_ajouter(A23, alias(i2, i3), F6, F7),
    (   \+ ( A12 == att, A23 == att ), maybe(0.3) -> F8 = [att(distincts(i1, i3, essai))|F7] ; F8 = F7 ),
    (   A12 == none, maybe(0.2) -> Fs = [att(distincts(i1, i2, essai))|F8] ; Fs = F8 ).
g1_formes([aaa, bbb, ccc, ddd]).
g1_cles_alea(Mode, Ks) :-
    (   Mode == gabarit -> g1_tirer([0.25-1, 0.75-2], N) ; Mode == motif -> random_member(N, [1, 2, 2]) ; random_between(1, 2, N) ),
    random_permutation(['AAA', 'BBB', 'CCC', 'DDD'], P), length(Ks0, N), append(Ks0, _, P), msort(Ks0, Ks).

g1_graphe_requete(Mode, W2, GF, F) :-
    g1_formes(Fo),
    (   Mode == gabarit -> random_between(3, 4, NN), random_permutation(Fo, FoP)
    ;   random_between(2, 4, NN), FoP = []
    ),
    findall(nom(Id, e1, X, P), ( between(1, NN, J), ( FoP == [] -> random_member(X, Fo) ; nth1(J, FoP, X) ),
                                 atom_concat(n, J, Id), atom_concat(p_n, J, P) ), Ns),
    (   maybe(0.08) -> random_member(Xz, Fo), Nz = [nom(nz, e1, Xz, p_nz), neg(nz)] ; Nz = [] ),
    (   W2 == oui, maybe(0.7) -> E3 = [entite(e3, w2, p_e3), neg(e3)] ; E3 = [] ),
    (   maybe(0.3)
    ->  random_member(Xy, Fo), Y = [entite(e2, w, p_e2), nom(ny, e2, Xy, p_ny)],
        ( maybe(0.5) -> Yd = [distinct(e1, e2)] ; Yd = [] ),
        g1_cles_alea(Mode, Ksy), Ay = [nom(v(y), Ksy), distincts(v(x), v(y))],
        ( maybe(0.3) -> Ay2 = [type(v(y), t1)] ; Ay2 = [] )
    ;   Y = [], Yd = [], Ay = [], Ay2 = []
    ),
    (   maybe(0.3) -> Ev = [evenement(v1, tenir, p_v1), role(v1, agent, e1)], Aev = [evenement(v(e), tv), role(v(e), agent, v(x))]
    ;   Ev = [], Aev = []
    ),
    append([[entite(e1, w, p_e1)], Ns, Nz, E3, Y, Yd, Ev], GF),
    g1_cles_alea(Mode, K1), g1_cles_alea(Mode, K2),
    ( Ay == [], maybe(0.25) -> g1_cles_alea(Mode, K3), A3 = [nom(v(x), K3)] ; A3 = [] ),
    ( maybe(0.7) -> T1 = [type(v(x), t1)] ; T1 = [] ),
    ( maybe(0.5) -> T2 = [type(v(x), t2)] ; T2 = [] ),
    append([[nom(v(x), K1), nom(v(x), K2)], A3, T1, T2, Ay, Ay2, Aev], As0),
    random_permutation(As0, As), F = et(As).

g1_graphe_motif(Roles, GF, F) :-
    Roles = [Ka, Kb, Kc, Kd],
    random_permutation([Ka, Kb, Kc, Kd], Ordre),
    findall(nom(Id, e1, X, P), ( nth1(J, Ordre, Kj), downcase_atom(Kj, X), atom_concat(n, J, Id), atom_concat(p_n, J, P) ), Ns),
    (   maybe(0.25) -> random_member(Xk, Roles), downcase_atom(Xk, Xy), Y = [entite(e2, w, p_e2), nom(ny, e2, Xy, p_ny), distinct(e1, e2)],
        g1_cles_alea(motif, Ksy), Ay = [nom(v(y), Ksy), distincts(v(x), v(y))]
    ;   Y = [], Ay = []
    ),
    g1_tirer([0.8-[[Ka, Kb], [Kc, Kd]], 0.2-aleatoire], Cles),
    (   Cles == aleatoire -> g1_cles_alea(motif, K1), g1_cles_alea(motif, K2) ; Cles = [K1a, K2a], msort(K1a, K1), msort(K2a, K2) ),
    ( maybe(0.7) -> T1 = [type(v(x), t1)] ; T1 = [] ),
    append([[entite(e1, w, p_e1)], Ns, Y], GF),
    append([[nom(v(x), K1), nom(v(x), K2)], T1, Ay], As0), random_permutation(As0, As), F = et(As).

% un cas sensible tiré : le mode dépend de l'indice (60 % motif, 20 % gabarit, 20 % libre)
g1_mode(I, Mode) :- R is I mod 20, ( R < 12 -> Mode = motif ; R < 16 -> Mode = gabarit ; Mode = libre ).

g1_cas_sensible(I, K, G, Q, Sw) :-
    g1_graine(G0), Sd is G0 * 100003 + I, set_random(seed(Sd)), nb_setval(g1_graine_pol, Sd),
    g1_mode(I, Mode),
    (   Mode == motif -> g1_k_motif(Fs, Sw, Roles), g1_graphe_motif(Roles, GF, F)
    ;   g1_k_alea(Mode, Fs, Sw, W2), g1_graphe_requete(Mode, W2, GF, F)
    ),
    atom_concat(g1_kgen_, I, K), reconstruire_k(K, K, complet, Fs), graphe_de(en, GF, G), Q = requete(q, F).

% =====================================================================================================================
% Les contre-exemples ce_incompletude et ce_renommage (§ 6.1 bis)
% =====================================================================================================================
% K : w a deux sens sa et sb, exhaustifs, tous deux sous t1 ; AAA désigne i1, BBB et CCC désignent i2, tous clos ; DDD ne désigne rien
g1_k_incompletude(Faits) :-
    Faits = [att(sens(en, n, w, sa)), att(sens(en, n, w, sb)), att(exhaustif(sens(en, n, w))),
             att(sous(sa, t1)), att(sous(sb, t1)),
             att(designe(en, 'AAA', i1)), att(exhaustif(designe(en, 'AAA'))),
             att(designe(en, 'BBB', i2)), att(exhaustif(designe(en, 'BBB'))),
             att(designe(en, 'CCC', i2)), att(exhaustif(designe(en, 'CCC')))].
g1_requete_incompletude(requete(q, et([type(v(x), t1), nom(v(x), ['AAA', 'BBB']), nom(v(x), ['CCC', 'DDD'])]))).

% le graphe de ce_incompletude : e1 de mot w, avec les noms n1 aaa, n2 bbb, n3 ccc et n4 ddd
g1_scenario_incompletude(K, G, Q) :-
    K = g1_kce, g1_k_incompletude(Fs), reconstruire_k(K, K, complet, Fs),
    graphe_de(en, [entite(e1, w, p_1), nom(n1, e1, aaa, p_2), nom(n2, e1, bbb, p_3), nom(n3, e1, ccc, p_4), nom(n4, e1, ddd, p_5)], G),
    g1_requete_incompletude(Q).
% le même document, les identifiants n1 et n2 échangés (ce_renommage)
g1_scenario_renommage(K, G, Q) :-
    K = g1_kce, g1_k_incompletude(Fs), reconstruire_k(K, K, complet, Fs),
    graphe_de(en, [entite(e1, w, p_1), nom(n2, e1, aaa, p_2), nom(n1, e1, bbb, p_3), nom(n3, e1, ccc, p_4), nom(n4, e1, ddd, p_5)], G),
    g1_requete_incompletude(Q).

% la requête de deux atomes nom seuls (aucun atome non nom), sur le graphe de ce_incompletude
g1_requete_noms_seuls(requete(q, et([nom(v(x), ['AAA', 'BBB']), nom(v(x), ['CCC', 'DDD'])]))).
% la requête d'un atome type seul (aucun atome nom)
g1_requete_type_seul(requete(q, type(v(x), t1))).

g1_scenario_noms_seuls(K, G, Q) :- g1_scenario_incompletude(K, G, _), g1_requete_noms_seuls(Q).
g1_scenario_type_seul(K, G, Q) :- g1_scenario_incompletude(K, G, _), g1_requete_type_seul(Q).

% les contre-exemples ce_incompletude et ce_renommage (§ 6.1 bis), la requête de noms seuls et celle d'un type seul
g1_donnees_ce :-
    (   g1_pret(ce) -> true
    ;   g1_scenario_incompletude(K1, G1, Q1), assertz(g1_cas(ce, incompletude, K1, G1, Q1, en)),
        g1_scenario_renommage(K2, G2, Q2), assertz(g1_cas(ce, renommage, K2, G2, Q2, en)),
        g1_scenario_noms_seuls(K3, G3, Q3), assertz(g1_cas(ce, noms_seuls, K3, G3, Q3, en)),
        g1_scenario_type_seul(K4, G4, Q4), assertz(g1_cas(ce, type_seul, K4, G4, Q4, en)),
        % reconstruire_k : un module K par scénario (les scénarios 1 à 4 ont le même K et les mêmes faits)
        assertz(g1_pret(ce))
    ).
% le générateur sensible : les cas d'indice 1 à N (regénérés à l'identique à graine égale)
g1_donnees_sensibles :-
    (   g1_pret(sensibles) -> true
    ;   g1_nombre_sensibles(N),
        forall(between(1, N, I), ( g1_cas_sensible(I, K, G, Q, _), assertz(g1_cas(sens, I, K, G, Q, en)) )),
        assertz(g1_pret(sensibles))
    ).
g1_tout :- g1_donnees, g1_donnees_ce, g1_donnees_sensibles, g1_installer.

% les langages des atomes de la formule d'une requête
g1_atomes_nom(requete(_, F), N) :- findall(A, ( sub_term(A, F), A = nom(_, _) ), As), length(As, N).


% =====================================================================================================================
% g1_ignore_nom : des politiques à clé de nom ne changent RIEN (le rangement d'un atome nom est l'ordre historique)
% =====================================================================================================================

% la capture des candidats rangés : pour chaque atome de la sélection d'une solution certifiable, Ai-Cs tel que rendu par
% candidats_d_atome/5 sous la politique courante
g1_capter(Pol, Src, Id) :-
    g1_cas(Src, Id, K, G, Q, LQ),
    retractall(g1_capt(Pol, _, _)), assertz(g1_actif(rangs)),
    nb_setval(g1_graine_pol, 424242),
    setup_call_cleanup(true, catch(( g1_run(Pol, K, G, Q, LQ, _) -> true ; true ), _, true), retractall(g1_actif(rangs))).

:- begin_tests(g1_ignore_nom, [setup((g1_enregistrer, g1_tout)), cleanup(g1_retirer)]).

% --- métamorphique : mêmes résultat, vue et lot qu'historique, exactement -----------------------------------------------
test(cles_de_nom_72_cas) :- g1_pol_nom(Ps), g1_sur_les_cas(g1_72, exact, [cas72], Ps).
test(cles_de_nom_cas_tires) :- g1_pol_nom(Ps), g1_sur_les_cas(g1_gen, exact, [gen], Ps).
test(cles_de_nom_mondes_jouets) :- g1_pol_nom(Ps), g1_sur_les_cas(g1_toy, exact, [toy], Ps).
test(cles_de_nom_generateur_sensible_deux_noms_couples) :- g1_pol_nom(Ps), g1_sur_les_cas(g1_sens, exact, [sens], Ps).
test(cles_de_nom_contre_exemples) :- g1_pol_nom(Ps), g1_sur_les_cas(g1_ce, exact, [ce], Ps).

% --- ce_incompletude (§ 6.1 bis, proposition 2 bis) : sous historique, etablie_sous_hypotheses ; la politique « préfère n2 » n'y change
% plus rien (sous main : etablie) ---------------------------------------------------------------------------------------
test(ce_incompletude_statut_etablie_sous_hypotheses_pour_toute_cle_de_nom) :-
    g1_cas(ce, incompletude, K, G, Q, LQ),
    forall(( g1_pol_nom(Ps), member(Pol, [historique|Ps]) ),
           (   g1_run(Pol, K, G, Q, LQ, resultat(St, Els, _)),
               assertion(St == etablie_sous_hypotheses),
               include([P]>>( P = preuve(_, _, _, _, _, _) ), Els, [preuve(_, _, _, _, _, Hs)]),
               assertion(Hs \== []) )).
% la vue : la certification est sous hypothèses sous toute clé de nom (sous main, « préfère n2 » rend vraie)
test(ce_incompletude_la_vue_reste_sous_hypotheses) :-
    g1_cas(ce, incompletude, K, G, Q, LQ),
    forall(( g1_pol_nom(Ps), member(Pol, [historique|Ps]) ),
           (   g1_vue(Pol, K, G, Q, LQ, vue([cert(Cl, _, _)], _, _, _)), assertion(Cl \== vraie) )).
test(ce_incompletude_prefere_n2_exactement_historique) :-
    g1_cas(ce, incompletude, K, G, Q, LQ),
    g1_run(historique, K, G, Q, LQ, R0), g1_run(g1_prefere_n2, K, G, Q, LQ, R1), assertion(R0 =@= R1).
% --- ce_renommage : l'échange des identifiants n1 et n2 donne etablie ; aucune clé de nom n'y change rien ---------------------
test(ce_renommage_statut_etablie_pour_toute_cle_de_nom) :-
    g1_cas(ce, renommage, K, G, Q, LQ),
    forall(( g1_pol_nom(Ps), member(Pol, [historique|Ps]) ),
           (   g1_run(Pol, K, G, Q, LQ, resultat(St, Els, _)),
               assertion(St == etablie),
               include([P]>>( P = preuve(_, _, _, _, _, _) ), Els, [preuve(_, _, _, _, _, Hs)]),
               assertion(Hs == []) )).
% contrôle négatif : c'est bien l'ordre des identifiants (historique) qui décide, pas la politique : sous la même politique, le statut
% des deux documents diffère
test(controle_l_ordre_des_identifiants_decide_encore) :-
    g1_cas(ce, incompletude, K1, G1, Q1, LQ), g1_cas(ce, renommage, K2, G2, Q2, _),
    forall(member(Pol, [g1_prefere_n1, g1_prefere_n2, g1_nom_inv]),
           (   g1_run(Pol, K1, G1, Q1, LQ, resultat(S1, _, _)), g1_run(Pol, K2, G2, Q2, LQ, resultat(S2, _, _)),
               assertion(S1 == etablie_sous_hypotheses), assertion(S2 == etablie) )).

% --- le rangement d'un atome nom est msort des candidats (l'ordre historique), sous toute politique -------------------------
test(rangement_d_un_atome_nom_est_msort) :-
    g1_pol_nom(Ps), g1_cas(ce, incompletude, _, _, _, _),
    forall(member(Pol, Ps),
           (   g1_capter(Pol, ce, incompletude),
               findall(Ai-Cs, g1_capt(Pol, Ai, Cs), Capt),
               findall(Ai, ( member(Ai-_, Capt), g1_nom(Ai) ), Noms),
               assertion(Noms \== []),
               forall(( member(Ai-Cs, Capt), g1_nom(Ai) ), ( msort(Cs, Tri), assertion(Cs == Tri) )) )).
test(rangement_des_atomes_nom_identique_sous_historique_et_sous_la_politique) :-
    g1_pol_nom(Ps), Src = ce,
    forall(( member(Pol, Ps), member(Id, [incompletude, renommage]) ),
           (   g1_capter(historique, Src, Id), findall(Ai-Cs, ( g1_capt(historique, Ai, Cs), g1_nom(Ai) ), C0),
               g1_capter(Pol, Src, Id), findall(Ai-Cs, ( g1_capt(Pol, Ai, Cs), g1_nom(Ai) ), C1),
               assertion(C0 \== []), assertion(C0 =@= C1) )).
% sur le générateur sensible : les listes de candidats des atomes nom sont triées (msort) sous chaque politique adverse
test(rangement_des_atomes_nom_msort_sur_le_generateur_sensible) :-
    g1_pol_nom(Ps), findall(Id, g1_cas(sens, Id, _, _, _, _), Ids),
    findall(Pol-Id-Ai, ( member(Pol, Ps), member(Id, Ids), nb_setval(g1_graine_pol, 424242), g1_capter(Pol, sens, Id),
                         g1_capt(Pol, Ai, Cs), g1_nom(Ai), msort(Cs, Tri), Cs \== Tri ), Pbs),
    g1_pbs(g1_msort_sens, Pbs),
    aggregate_all(count, ( member(Id, Ids), g1_capter(g1_nom_inv, sens, Id), g1_capt(g1_nom_inv, Ai, _), g1_nom(Ai) ), NNoms),
    format(user_error, "MESURE (preference_g1) atomes nom rangés observés : ~w~n", [NNoms]),
    (   g1_graine_par_defaut -> assertion(NNoms >= 1) ; true ).

% --- la couverture : le générateur atteint des cas à au moins deux atomes nom ; l'incomplétude de historique y est observée -----
test(le_generateur_sensible_a_des_cas_a_deux_noms_et_des_incompletudes, [condition(g1_graine_par_defaut)]) :-
    findall(Id, ( g1_cas(sens, Id, _, _, Q, _), g1_atomes_nom(Q, N), N >= 2 ), Ids2),
    assertion(Ids2 \== []),
    findall(Id, ( member(Id, Ids2), g1_ref(sens, Id, calc(ok(resultat(etablie_sous_hypotheses, _, _)), _, _)) ), IdsSH),
    length(Ids2, N2), length(IdsSH, NSH),
    format(user_error, "MESURE (preference_g1) cas à >= 2 atomes nom : ~w ; dont historique etablie_sous_hypotheses : ~w~n", [N2, NSH]),
    assertion(IdsSH \== []).

:- end_tests(g1_ignore_nom).

% =====================================================================================================================
% g1_toute_politique : même classe, mêmes statuts qu'historique pour toute politique (propositions 2 et 3, par construction)
% =====================================================================================================================

:- begin_tests(g1_toute_politique, [setup((g1_enregistrer, g1_tout)), cleanup(g1_retirer)]).

test(classe_et_statuts_72_cas) :- g1_pol_nom(A), g1_pol_toutes(B), append(A, B, Ps), g1_sur_les_cas(g1c_72, classe, [cas72], Ps).
test(classe_et_statuts_cas_tires) :- g1_pol_nom(A), g1_pol_toutes(B), append(A, B, Ps), g1_sur_les_cas(g1c_gen, classe, [gen], Ps).
test(classe_et_statuts_mondes_jouets) :- g1_pol_nom(A), g1_pol_toutes(B), append(A, B, Ps), g1_sur_les_cas(g1c_toy, classe, [toy], Ps).
test(classe_et_statuts_generateur_sensible) :- g1_pol_nom(A), g1_pol_toutes(B), append(A, B, Ps), g1_sur_les_cas(g1c_sens, classe, [sens], Ps).
test(classe_et_statuts_contre_exemples) :- g1_pol_nom(A), g1_pol_toutes(B), append(A, B, Ps), g1_sur_les_cas(g1c_ce, classe, [ce], Ps).
% une graine de politique variable (reproductible) : les hachages changent, la classe non
test(classe_et_statuts_hachages_a_graine_variable) :-
    g1_graine(G0), findall(Id, ( g1_cas(sens, Id, _, _, _, _), Id mod 3 =:= 0 ), Ids),
    findall(Pb, ( member(Pol, [g1_tout_hache_a, g1_tout_hache_b, g1_nom_hache_a]), member(D, [1, 2]), member(Id, Ids),
                  Sd is G0 + D * 7919, nb_setval(g1_graine_pol, Sd), g1_pbs_classe(Pol, sens, Id, Pbs), member(Pb, Pbs) ), Tous),
    g1_pbs(g1c_graines, Tous).

% contrôle de sensibilité : une politique à clé lexicale agit toujours (la clé n'est ignorée que pour les noms) : sur ce_incompletude le
% témoin lexical est sb (la clé préfère sb) alors que sous historique il est sa ; la classe, elle, est inchangée
g1_temoin_lexical(Res, S0) :-
    g1_preuves(Res, [preuve(_, _, _, _, Js, _)|_]),
    member(j(_, At, appui(_, _, _, Lien)), Js), requetes:atome(At), g1_lexical(Lien, S0), !.
test(controle_la_cle_lexicale_agit_toujours) :-
    g1_cas(ce, incompletude, K, G, Q, LQ),
    g1_run(historique, K, G, Q, LQ, R0), g1_run(g1_lex_sb, K, G, Q, LQ, R1),
    g1_temoin_lexical(R0, S0), g1_temoin_lexical(R1, S1),
    assertion(S0 == sa), assertion(S1 == sb),
    assertion(R0 \=@= R1),
    g1_sig(R0, Sg0), g1_sig(R1, Sg1), assertion(Sg0 == Sg1).
% contrôle négatif du comparateur de classe : il voit un écart quand on lui en donne un (statut différent)
test(controle_le_comparateur_voit_un_ecart) :-
    g1_cas(ce, incompletude, K, G, Q, LQ), g1_cas(ce, renommage, K2, G2, Q2, _),
    g1_run(historique, K, G, Q, LQ, R0), g1_run(historique, K2, G2, Q2, LQ, R1),
    g1_sig(R0, S0), g1_sig(R1, S1), assertion(S0 \== S1).

:- end_tests(g1_toute_politique).

% =====================================================================================================================
% g1_sans_erreur : une politique en défaut sur les seuls candidats nom ne provoque aucune erreur ; la politique n'est jamais appelée
% =====================================================================================================================

:- begin_tests(g1_sans_erreur, [setup((g1_enregistrer, g1_tout)), cleanup(g1_retirer)]).

test(defauts_sur_les_noms_72_cas) :- g1_pol_nom_erreur(Ps), g1_sur_les_cas(g1e_72, exact, [cas72], Ps).
test(defauts_sur_les_noms_cas_tires) :- g1_pol_nom_erreur(Ps), g1_sur_les_cas(g1e_gen, exact, [gen], Ps).
test(defauts_sur_les_noms_mondes_jouets) :- g1_pol_nom_erreur(Ps), g1_sur_les_cas(g1e_toy, exact, [toy], Ps).
test(defauts_sur_les_noms_generateur_sensible) :- g1_pol_nom_erreur(Ps), g1_sur_les_cas(g1e_sens, exact, [sens], Ps).
test(defauts_sur_les_noms_contre_exemples) :- g1_pol_nom_erreur(Ps), g1_sur_les_cas(g1e_ce, exact, [ce], Ps).

% chaque défaut, un par un, sur ce_incompletude : aucune erreur, par satisfaire, solutions_classees, satisfaire_lot ; mêmes résultats
test(chaque_defaut_sur_ce_incompletude_ni_erreur_ni_ecart) :-
    g1_cas(ce, incompletude, K, G, Q, LQ), g1_ref(ce, incompletude, calc(R0, V0, L0)),
    forall(( g1_pol_nom_erreur(Ps), member(Pol, Ps) ),
           (   g1_calculer(Pol, K, G, Q, LQ, calc(R, V, L)),
               assertion(R = ok(_)), assertion(V = ok(_)), assertion(L = ok(_)),
               assertion(R =@= R0), assertion(V =@= V0), assertion(L =@= L0) )).
% cas limite : des noms seuls (aucun atome non nom) : même une politique qui lève sur tout candidat n'est jamais appelée
test(politique_qui_leve_partout_sur_une_requete_de_noms_seuls) :-
    g1_cas(ce, noms_seuls, K, G, Q, LQ), g1_ref(ce, noms_seuls, calc(R0, V0, L0)),
    g1_calculer(g1_partout_exc, K, G, Q, LQ, calc(R, V, L)),
    assertion(R = ok(_)), assertion(V = ok(_)), assertion(L = ok(_)),
    assertion(R =@= R0), assertion(V =@= V0), assertion(L =@= L0),
    R0 = ok(resultat(St, _, _)), assertion(memberchk(St, [etablie, etablie_sous_hypotheses])).

% --- l'instrumentation : zéro appel de cle_candidat sur un atome nom -----------------------------------------------------------
g1_compter_appels(Pol, Sources, Nom, Autre, Inconnu) :-
    g1_vider_appels, g1_activer(appels), nb_setval(g1_graine_pol, 424242),
    setup_call_cleanup(true,
        forall(( member(Src, Sources), g1_cas(Src, _, K, G, Q, LQ) ),
               ( catch(g1_run(Pol, K, G, Q, LQ, _), _, true), catch(g1_vue(Pol, K, G, Q, LQ, _), _, true) )),
        g1_desactiver(appels)),
    g1_appels_de(Pol, nom, Nom), g1_appels_de(Pol, autre, Autre), g1_appels_de(Pol, inconnu, Inconnu).

test(zero_appel_sur_un_atome_nom_ce_incompletude) :-
    g1_compter_appels(g1_compteur, [ce], Nom, Autre, Inconnu),
    assertion(Nom == 0), assertion(Inconnu == 0),
    % positif : la politique est toujours consultée pour l'atome type de la requête
    assertion(Autre > 0).
test(zero_appel_sur_un_atome_nom_72_cas) :-
    g1_compter_appels(g1_compteur, [cas72], Nom, _, Inconnu), assertion(Nom == 0), assertion(Inconnu == 0).
test(zero_appel_sur_un_atome_nom_cas_tires) :-
    g1_compter_appels(g1_compteur, [gen], Nom, _, Inconnu), assertion(Nom == 0), assertion(Inconnu == 0).
test(zero_appel_sur_un_atome_nom_generateur_sensible) :-
    g1_compter_appels(g1_compteur, [sens], Nom, Autre, Inconnu),
    assertion(Nom == 0), assertion(Inconnu == 0),
    format(user_error, "MESURE (preference_g1) générateur sensible : appels cle_candidat sur atome nom ~w, sur autre atome ~w~n", [Nom, Autre]).
test(zero_appel_sur_un_atome_nom_requete_de_noms_seuls) :-
    g1_compter_appels(g1_compteur, [ce], _, _, _),
    g1_cas(ce, noms_seuls, K, G, Q, LQ),
    g1_vider_appels, g1_activer(appels),
    setup_call_cleanup(true, ( g1_run(g1_compteur, K, G, Q, LQ, _), g1_vue(g1_compteur, K, G, Q, LQ, _) ), g1_desactiver(appels)),
    g1_appels_de(g1_compteur, nom, Nom), g1_appels_de(g1_compteur, autre, Autre),
    assertion(Nom == 0), assertion(Autre == 0).
% le contrôle de l'instrumentation : elle voit un appel quand il y en a un (un atome type)
test(controle_l_instrumentation_voit_les_appels_sur_un_atome_non_nom) :-
    g1_cas(ce, type_seul, K, G, Q, LQ),
    g1_vider_appels, g1_activer(appels),
    setup_call_cleanup(true, g1_run(g1_compteur, K, G, Q, LQ, _), g1_desactiver(appels)),
    g1_appels_de(g1_compteur, autre, Autre), g1_appels_de(g1_compteur, nom, Nom),
    assertion(Autre > 0), assertion(Nom == 0).

:- end_tests(g1_sans_erreur).

% =====================================================================================================================
% g1_erreurs_hors_nom : les erreurs restent levées pour les candidats non nom (§ 4.1, § 13.3)
% =====================================================================================================================

% le terme formel de l'erreur levée par un appel (une exception brute remonte telle quelle : § 4.1, point 5)
g1_erreur(Mode, Pol, K, G, Q, LQ, E) :-
    catch(( call(Mode, Pol, K, G, Q, LQ, _), E = aucune ), Ball, ( Ball = error(F, _) -> E = F ; E = Ball )).
g1_lot1(Pol, K, G, Q, LQ, R) :- g1_lot(Pol, K, G, Q, LQ, R).

g1_attendu(g1_hors_echoue, Pol, politique_cle_absente(Pol, _)).
g1_attendu(g1_hors_non_close, Pol, politique_cle_non_close(Pol, _)).
g1_attendu(g1_hors_multi, Pol, politique_cle_non_deterministe(Pol, _)).
g1_attendu(g1_hors_budget, Pol, politique_exception(Pol, budget_epuise)).
g1_attendu(g1_hors_temps, Pol, politique_exception(Pol, temps_depasse)).
g1_attendu(g1_hors_exc, _, g1_exception_de_test).

g1_candidat_non_nom(politique_cle_absente(_, C)) :- !, g1_candidat_non_nom_(C).
g1_candidat_non_nom(politique_cle_non_close(_, C)) :- !, g1_candidat_non_nom_(C).
g1_candidat_non_nom(politique_cle_non_deterministe(_, C)) :- !, g1_candidat_non_nom_(C).
g1_candidat_non_nom(_).
g1_candidat_non_nom_(C) :- assertion(C = candidat(_, _, _, _)), C = candidat(At, _, _, _), assertion(\+ g1_nom(At)), assertion(ground(C)).

:- begin_tests(g1_erreurs_hors_nom, [setup((g1_enregistrer, g1_tout)), cleanup(g1_retirer)]).

% positif : la requête de ce_incompletude a un atome type : chaque défaut sur les non-nom est levé, par les trois entrées
test(chaque_defaut_hors_nom_est_leve_satisfaire) :-
    g1_cas(ce, incompletude, K, G, Q, LQ),
    forall(( g1_pol_hors_erreur(Ps), member(Pol, Ps) ),
           (   g1_erreur(g1_run, Pol, K, G, Q, LQ, E), g1_attendu(Pol, Pol, Att), assertion(E = Att), g1_candidat_non_nom(E) )).
test(chaque_defaut_hors_nom_est_leve_solutions_classees) :-
    g1_cas(ce, incompletude, K, G, Q, LQ),
    forall(( g1_pol_hors_erreur(Ps), member(Pol, Ps) ),
           (   g1_erreur(g1_vue, Pol, K, G, Q, LQ, E), g1_attendu(Pol, Pol, Att), assertion(E = Att), g1_candidat_non_nom(E) )).
test(chaque_defaut_hors_nom_est_leve_satisfaire_lot) :-
    g1_cas(ce, incompletude, K, G, Q, LQ),
    forall(( g1_pol_hors_erreur(Ps), member(Pol, Ps) ),
           (   g1_erreur(g1_lot1, Pol, K, G, Q, LQ, E), g1_attendu(Pol, Pol, Att), assertion(E = Att), g1_candidat_non_nom(E) )).
% cas limite : un atome type seul (aucun nom)
test(chaque_defaut_hors_nom_requete_de_type_seul) :-
    g1_cas(ce, type_seul, K, G, Q, LQ),
    forall(( g1_pol_hors_erreur(Ps), member(Pol, Ps) ),
           (   g1_erreur(g1_run, Pol, K, G, Q, LQ, E), g1_attendu(Pol, Pol, Att), assertion(E = Att), g1_candidat_non_nom(E) )).
% une politique qui lève sur tout candidat : l'exception brute remonte (elle vient d'un candidat non nom), jamais un repli sur historique
test(politique_qui_leve_partout_leve_sur_les_atomes_non_nom) :-
    g1_cas(ce, incompletude, K, G, Q, LQ),
    g1_erreur(g1_run, g1_partout_exc, K, G, Q, LQ, E1), assertion(E1 == g1_exception_de_test),
    g1_erreur(g1_vue, g1_partout_exc, K, G, Q, LQ, E2), assertion(E2 == g1_exception_de_test).
% négatif : le même défaut, mais sur les noms seuls, sur la même requête : aucune erreur (et le défaut hors nom : erreur) -- la frontière
test(la_frontiere_nom_non_nom_sur_une_meme_requete) :-
    g1_cas(ce, incompletude, K, G, Q, LQ),
    forall(( member(Pn-Ph, [g1_nom_exc-g1_hors_exc, g1_nom_echoue-g1_hors_echoue, g1_nom_non_close-g1_hors_non_close,
                            g1_nom_multi-g1_hors_multi, g1_nom_budget-g1_hors_budget, g1_nom_temps-g1_hors_temps]) ),
           (   g1_erreur(g1_run, Pn, K, G, Q, LQ, En), assertion(En == aucune),
               g1_erreur(g1_run, Ph, K, G, Q, LQ, Eh), assertion(Eh \== aucune) )).
% cas limite : une requête de noms seuls : même un défaut hors nom ne lève rien (aucun candidat non nom n'est rangé)
test(defaut_hors_nom_sur_des_noms_seuls_ne_leve_rien) :-
    g1_cas(ce, noms_seuls, K, G, Q, LQ),
    forall(( g1_pol_hors_erreur(Ps), member(Pol, Ps) ),
           (   g1_erreur(g1_run, Pol, K, G, Q, LQ, E), assertion(E == aucune) )).
% sur les cas du harnais, des défauts hors nom : sous main comme sous G1, toute exception ou erreur du même domaine ; ici on exige
% seulement que la politique soit consultée dès qu'un candidat non nom existe : au moins un cas du harnais lève (contrôle de couverture)
test(couverture_les_defauts_hors_nom_levent_sur_des_cas_reels) :-
    findall(Id, ( g1_cas(cas72, Id, K, G, Q, LQ), g1_erreur(g1_run, g1_hors_non_close, K, G, Q, LQ, E), E = politique_cle_non_close(_, _) ), Ids),
    length(Ids, N), format(user_error, "MESURE (preference_g1) cas du harnais où la clé non close hors nom est levée : ~w / 72~n", [N]),
    assertion(N >= 1).

:- end_tests(g1_erreurs_hors_nom).

% =====================================================================================================================
% g1_historique : `historique` est inchangé (propriété 4)
% =====================================================================================================================

:- begin_tests(g1_historique, [setup((g1_enregistrer, g1_tout)), cleanup(g1_retirer)]).

% sans l'option preference, la politique est historique (§ 4.3) : mêmes résultats, exactement
test(defaut_egal_historique_explicite) :-
    findall(Src-Id-P,
            ( member(Src, [cas72, gen, toy, ce, sens]), g1_cas(Src, Id, K, G, Q, LQ),
              satisfaction:oublier_tables,
              catch(satisfaction:satisfaire(K, G, Q, [langue_requete(LQ), budget(inf)], R1), E1, R1 = erreur(E1)),
              g1_ref(Src, Id, calc(R0x, _, _)),
              (   R0x = ok(R0), R0 =@= R1 -> fail ; P = ecart_defaut_historique ) ),
            Pbs),
    g1_pbs(g1h_defaut, Pbs).
% historique ne demande jamais de clé : aucun appel de cle_candidat, sur aucun atome
test(historique_n_appelle_jamais_cle_candidat) :-
    g1_vider_appels, g1_activer(appels),
    setup_call_cleanup(true,
        forall(( member(Src, [cas72, gen, ce, sens]), g1_cas(Src, _, K, G, Q, LQ) ),
               ( g1_run(historique, K, G, Q, LQ, _), g1_vue(historique, K, G, Q, LQ, _) )),
        g1_desactiver(appels)),
    aggregate_all(count, g1_appel(_, _), N), assertion(N == 0).
% déterministe : deux calculs identiques
test(historique_est_deterministe_sur_les_contre_exemples) :-
    forall(( member(Id, [incompletude, renommage]), g1_cas(ce, Id, K, G, Q, LQ) ),
           (   g1_run(historique, K, G, Q, LQ, R1), g1_run(historique, K, G, Q, LQ, R2), assertion(R1 =@= R2) )).
% accord avec la référence : historique est le critère de la référence (§ 6.1 bis : « elles s'accordent avec lui »), sur les deux
% contre-exemples ; et la classe de ce_incompletude est sous hypothèses
test(historique_s_accorde_avec_la_reference_sur_les_contre_exemples) :-
    forall(( member(Id, [incompletude, renommage]), g1_cas(ce, Id, K, G, Q, LQ) ),
           (   g1_vue(historique, K, G, Q, LQ, V0),
               satisfaction:oublier_tables, satisfaction_reference:vue_reference(K, G, Q, [langue_requete(LQ)], Vr),
               assertion(Vr == V0) )).
% contrôle négatif : la politique historique rend, sur ce_incompletude, le statut documenté (la valeur de la spécification)
test(historique_ce_incompletude_et_ce_renommage_statuts_documentes) :-
    g1_ref(ce, incompletude, calc(ok(resultat(S1, _, _)), _, _)), assertion(S1 == etablie_sous_hypotheses),
    g1_ref(ce, renommage, calc(ok(resultat(S2, _, _)), _, _)), assertion(S2 == etablie).

:- end_tests(g1_historique).
