:- encoding(utf8).
/*  La classe du résultat (vraie / sous hypothèses) sous les politiques de préférence : les tests de la garantie G3, écrits
    d'après la note de l'étude formelle (« Classe du résultat et politique de préférence après la fusion de main », § 1 à § 4.1 :
    théorème 1, corollaires 1 et 2, proposition 2 bis, contre-exemples ce_incompletude et ce_renommage, garantie G3) et non
    d'après le code.

    Le résultat de la note : la classe d'une solution certifiable ne dépend que de l'ordre des candidats des atomes nom(_, _)
    (théorème 1). Une politique dont la clé est constante sur ces candidats rend donc la classe de `historique`, en calcul
    complet (budget(inf), sans échéance), et le même statut, la même projection {(σ, classe)}, les mêmes Cmin, NCmin, Fmin
    (corollaire 1 et 2, proposition 3). Une politique dont la clé varie sur les candidats d'atomes nom peut changer la classe
    (proposition 2 bis), sans jamais produire une preuve fausse (§ 3.4) : le vérificateur accepte toutes les preuves rendues.
    Option retenue : « restreindre », par la garantie G3 (les tests seuls) : chaque politique de production a une clé constante
    sur les candidats d'atomes nom, et un contrôle statique dit que celle de rang_traduction_cumule ne dépend que de lien_lexical/3.

    Groupes :
      cl_t3a    T3a (assertions) : des politiques adverses dont la clé ne varie QUE sur les candidats lexicaux (deux politiques), ou
                seulement sur les rôles, et rang_traduction_cumule, rendent statut, projection {(σ, classe)}, Cmin, NCmin, Fmin
                identiques à historique, sur les cas du harnais (72), les cas tirés, les mondes jouets et un générateur qui atteint
                les cas sensibles (deux atomes nom couplés par INC-5 étendue ou INC-6, candidat designation_par_cle) ; toute preuve
                rendue est acceptée par verificateur:verifier/6. Contrôles de sensibilité (F-26 (b) ; docs/POLITIQUE_PREFERENCE.md § 12.3) : sous le noyau
                réel (G1), une politique à clé de nom ne change plus rien (jumeaux _sous_g1) ; la sensibilité (proposition 2 bis) reste
                démontrée contre un noyau SANS G1 reconstitué en mémoire dans le test seulement (tests _sans_g1, cl_sans_g1/1).
      cl_t3b    T3b (documentation de la proposition 2 bis) : ce_incompletude (historique : etablie_sous_hypotheses ;
                rang_traduction_cumule : même classe ; « préfère n2 » : etablie sous le noyau sans G1 reconstitué en mémoire, comme
                historique sous le noyau réel) et ce_renommage (l'échange des identifiants n1 et n2
                change le statut de historique) ; toutes les preuves sont acceptées.
      cl_g3     G3 : la clé des politiques de production est constante sur des candidats d'atomes nom (générés, puis réels, tirés du
                moteur) ; contrôle statique : la clé de rang_traduction_cumule ne dépend que de lien_lexical/3 ; contrôles négatifs
                (un lien lexical sur un nom, des clauses mutantes).

    Les tests T3 existants de test_preference_spec.pl (t_inverse, t_hache_*, t_constante) restent des assertions de régression sur
    leurs jeux ; ils ne sont pas une conséquence de la proposition 2 (ces politiques varient aussi sur les atomes nom).

    Les politiques de test sont enregistrées à l'exécution (assertz, retirées en fin de groupe), jamais en production.

    Génération : graine OEDIPAMAAS_GRAINE_CLASSE (entier ; défaut 20261215). Nombre de cas tirés et de mondes jouets :
    OEDIPAMAAS_CAS_CLASSE (défaut 30) ; nombre de cas du générateur sensible : OEDIPAMAAS_CAS_SENSIBLES (défaut 150). La graine est
    affichée ; un échec la rappelle. Les contrôles de couverture (le générateur atteint des cas sensibles) ne valent que pour la
    graine par défaut : sous une autre graine, la couverture est mesurée (sortie d'erreur), pas exigée.  */
:- use_module(donnees_noyau04/t_harnais).
:- use_module(donnees_noyau04/t_gen).
:- use_module('../../oedipamaas/socle/satisfaction').
:- use_module('../../oedipamaas/socle/satisfaction_reference').
:- use_module('../../oedipamaas/socle/verificateur').
:- use_module('../../oedipamaas/socle/requetes', []).
:- use_module('../../oedipamaas/socle/preference', []).
:- use_module('../../oedipamaas/socle/empreinte_code', []).
:- use_module('../../oedipamaas/k/cles', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(random)).
:- use_module(library(yall)).
:- use_module(library(filesex)).
:- use_module(library(error)).
:- use_module(library(aggregate)).

:- dynamic cl_cas/6.            % cl_cas(Source, Id, K, G, Q, LQ)
:- dynamic cl_pret/1.
:- dynamic cl_gen_pb/3.         % cl_gen_pb(Source, Id, Probleme) : les écarts du générateur sensible
:- dynamic cl_gen_mes/2.        % cl_gen_mes(Cle, N) : les mesures du générateur
:- dynamic cl_index_courant/1.
:- dynamic cl_index_dossier/2.

% =====================================================================================================================
% Les paramètres
% =====================================================================================================================

cl_graine(G) :- ( getenv('OEDIPAMAAS_GRAINE_CLASSE', A), atom_number(A, G0), integer(G0) -> G = G0 ; G = 20261215 ).
cl_graine_par_defaut :- cl_graine(G), G =:= 20261215.
cl_nombre(N) :- ( getenv('OEDIPAMAAS_CAS_CLASSE', A), atom_number(A, N0), integer(N0), N0 > 0 -> N = N0 ; N = 30 ).
cl_nombre_sensibles(N) :- ( getenv('OEDIPAMAAS_CAS_SENSIBLES', A), atom_number(A, N0), integer(N0), N0 > 0 -> N = N0 ; N = 150 ).

:- initialization(( cl_graine(G), cl_nombre(N), cl_nombre_sensibles(M),
                    format(user_error, "% test_preference_classe : graine ~w (OEDIPAMAAS_GRAINE_CLASSE), ~w cas tirés et mondes (OEDIPAMAAS_CAS_CLASSE), ~w cas sensibles (OEDIPAMAAS_CAS_SENSIBLES)~n", [G, N, M]) )).

% =====================================================================================================================
% Les politiques de test (enregistrées à l'exécution, retirées en fin de groupe ; jamais en production)
%   t_cl_lex_a, t_cl_lex_b : clé hachée sur les seuls candidats lexicaux (couverture, chemin), 0 ailleurs
%   t_cl_role              : clé hachée sur les seuls candidats d'atomes role, 0 ailleurs
%   t_cl_nom_a, t_cl_nom_b : clé hachée sur les seuls candidats d'atomes nom (TÉMOINS : elles peuvent changer la classe)
%   t_cl_nom_inv           : clé = l'identifiant d'occurrence à l'envers, sur les seuls candidats d'atomes nom (TÉMOIN)
%   t_cl_prefere_n1/_n2    : « préfère l'occurrence n1 (n2) » : la clé varie sur les candidats d'atomes nom (TÉMOINS)
% =====================================================================================================================

cl_pol_neutres([t_cl_lex_a, t_cl_lex_b, t_cl_role]).
cl_pol_temoins([t_cl_nom_a, t_cl_nom_b, t_cl_nom_inv, t_cl_prefere_n1, t_cl_prefere_n2]).

cl_lexical(couverture(_, S0, _), S0).
cl_lexical(chemin(_, [S0|_]), S0).

cl_graine_pol(G) :- ( nb_current(cl_graine_pol, G0) -> G = G0 ; G = 0 ).

cl_cle(t_cl_lex_a, _, appui(_, _, _, Lien), C) :- ( cl_lexical(Lien, S0) -> cl_graine_pol(G), term_hash(G-a-S0, C) ; C = 0 ).
cl_cle(t_cl_lex_b, _, appui(O, _, _, Lien), C) :- ( cl_lexical(Lien, _) -> cl_graine_pol(G), term_hash(G-b-O-Lien, C) ; C = 0 ).
cl_cle(t_cl_role, At, Ap, C) :- ( At = role(_, _, _) -> cl_graine_pol(G), term_hash(G-r-Ap, C) ; C = 0 ).
cl_cle(t_cl_nom_a, At, appui(O, _, _, Lien), C) :- ( At = nom(_, _) -> cl_graine_pol(G), term_hash(G-c-O-Lien, C) ; C = 0 ).
cl_cle(t_cl_nom_b, At, appui(O, _, _, _), C) :- ( At = nom(_, Ks) -> cl_graine_pol(G), term_hash(G-d-O-Ks, C0), C is -C0 ; C = 0 ).
cl_cle(t_cl_nom_inv, At, appui(O, _, _, _), C) :- ( At = nom(_, _) -> atom_codes(O, Cs), maplist([X, Y]>>( Y is -X ), Cs, Ns), C = k(Ns) ; C = 0 ).
cl_cle(t_cl_prefere_n1, _, appui(O, _, _, _), C) :- ( O == n1 -> C = 0 ; C = 1 ).
cl_cle(t_cl_prefere_n2, _, appui(O, _, _, _), C) :- ( O == n2 -> C = 0 ; C = 1 ).

cl_toutes(Ps) :- cl_pol_neutres(Ns), cl_pol_temoins(Ts), append(Ns, Ts, Ps0), sort(Ps0, Ps).
cl_enregistrer :-
    cl_retirer,
    forall(( cl_toutes(Ps), member(P, Ps) ),
           (   assertz(preference:politique(P, 1, aucune)),
               assertz(( preference:cle_candidat(P, _, candidat(At, Ap, _, _), C) :- user:cl_cle(P, At, Ap, C) ))
           )).
cl_retirer :-
    forall(( cl_toutes(Ps), member(P, Ps) ),
           (   retractall(preference:politique(P, _, _)), retractall(preference:cle_candidat(P, _, _, _)) )).

% =====================================================================================================================
% Les appels et les comparaisons
% =====================================================================================================================

cl_run(Pol, K, G, Q, LQ, Res) :-
    satisfaction:oublier_tables,
    satisfaction:satisfaire(K, G, Q, [langue_requete(LQ), preference(Pol), budget(inf)], Res).
cl_vue(Pol, K, G, Q, LQ, Vue) :-
    satisfaction:oublier_tables,
    satisfaction:solutions_classees(K, G, Q, [langue_requete(LQ), preference(Pol)], Vue).

cl_classe(Hs, Cl) :- ( Hs == [] -> Cl = vraie ; Cl = sous_hypotheses ).
cl_proj_preuves(Ps, Sgs) :-
    findall(Sg-Cl, ( member(preuve(_, _, _, Sg, _, Hs), Ps), cl_classe(Hs, Cl) ), Sgs0), msort(Sgs0, Sgs).
cl_preuves(resultat(_, Els, _), Ps) :- include([P]>>( P = preuve(_, _, _, _, _, _) ), Els, Ps).
% la signature d'un résultat : le statut, la complétude, la projection {(σ, classe)} des preuves (les preuves elles-mêmes, témoins
% compris, ne sont pas comparées : elles peuvent changer) pour etablie et etablie_sous_hypotheses, les éléments tels quels sinon
cl_sig(resultat(St, Els, Cpl), sig(St, Cpl, ElsN)) :-
    (   memberchk(St, [etablie, etablie_sous_hypotheses]) -> cl_proj_preuves(Els, ElsN) ; ElsN = Els ).
% la projection de la vue : {(σ, sélection, classe)}, et Cmin, NCmin, Fmin tels quels
cl_proj_vue(vue(Cert, C, N, F), proj(Cs, C, N, F)) :-
    findall(S-Sel-Cl, ( member(cert(Cl0, S, Sel), Cert), ( Cl0 == vraie -> Cl = vraie ; Cl = sous_hypotheses ) ), L), msort(L, Cs).

% les preuves rendues, toutes acceptées par le vérificateur
cl_pbs_verif(K, G, Q, LQ, Res, Pbs) :-
    cl_preuves(Res, Ps),
    findall(non_acceptee(V), ( member(P, Ps), verificateur:verifier(K, G, Q, LQ, P, V), V \== accepte ), Pbs).

% la référence d'un cas : le statut, la projection des preuves, la projection de la vue sous historique
cl_ref(K, G, Q, LQ, ref(S0, P0)) :-
    cl_run(historique, K, G, Q, LQ, R0), cl_sig(R0, S0),
    cl_vue(historique, K, G, Q, LQ, V0), cl_proj_vue(V0, P0).
% un cas, une politique contre la référence : les écarts (une liste vide : identiques) ; toute preuve rendue est acceptée
cl_pbs_contre(Pol, ref(S0, P0), K, G, Q, LQ, Pbs) :-
    cl_run(Pol, K, G, Q, LQ, R1), cl_sig(R1, S1),
    cl_vue(Pol, K, G, Q, LQ, V1), cl_proj_vue(V1, P1),
    findall(P, ( S0 \== S1, P = statut_ou_projection(Pol, S0, S1) ), B1),
    findall(P, ( P0 \== P1, P = vue_ou_projection(Pol, P0, P1) ), B2),
    cl_pbs_verif(K, G, Q, LQ, R1, B3),
    append([B1, B2, B3], Pbs).
cl_pbs_ecart(Pol, K, G, Q, LQ, Pbs) :- cl_ref(K, G, Q, LQ, Ref), cl_pbs_contre(Pol, Ref, K, G, Q, LQ, Pbs).

cl_pbs(Nom, Pbs) :-
    (   Pbs == [] -> true
    ;   cl_graine(G), format(user_error, "graine ~w (OEDIPAMAAS_GRAINE_CLASSE)~n", [G]), t_harnais:signaler(Nom, Pbs), fail ).

% pour chaque cas des sources et chaque politique : les écarts ; une exception est un problème nommé
cl_sur_les_cas(Nom, Sources, Pols) :-
    findall(c(Src, Id, K, G, Q, LQ), ( member(Src, Sources), cl_cas(Src, Id, K, G, Q, LQ) ), Cas),
    Cas \== [],
    findall(Src-Id-Pb, ( member(c(Src, Id, K, G, Q, LQ), Cas), nb_setval(cl_graine_pol, 424242),
                         catch(cl_ref(K, G, Q, LQ, Ref), E0, Ref = erreur(E0)),
                         member(Pol, Pols),
                         (   Ref = erreur(E1) -> Pbs = [exception(Pol, E1)]
                         ;   catch(cl_pbs_contre(Pol, Ref, K, G, Q, LQ, Pbs), E, Pbs = [exception(Pol, E)]) ),
                         member(Pb, Pbs) ), Tous),
    cl_pbs(Nom, Tous).

% =====================================================================================================================
% L'index synthétique de rang (sens : rangs) : écrit, signé, préparé par preparer_politique/3 (une base minimale temporaire)
% =====================================================================================================================

cl_rangs(sb_sa, [sb-1, sa-2]).                 % sb avant sa ; sc sans rang
cl_rangs(egalite, [sa-1, sb-1, sc-2]).         % des égalités
cl_rangs(sc_sa, [sc-1, sa-2]).                 % sb sans rang

cl_index(Variante) :-
    (   cl_index_courant(Variante) -> true
    ;   cl_rangs(Variante, Rs), tmp_file(cl_index, Dir), make_directory_path(Dir),
        directory_file_path(Dir, 'rangs_sens.pl', F),
        setup_call_cleanup(open(F, write, S, [encoding(utf8)]), cl_ecrire_index(S, Rs), close(S)),
        empreinte_code:racine_du_depot(Racine), Rel = 'oedipamaas/socle/preference.pl',
        directory_file_path(Racine, Rel, Src), empreinte_code:sha256_fichier(Src, Sha),
        empreinte_code:ecrire_empreinte_produit(Dir, rangs_sens, Racine, [Rel-Sha], [], []),
        preference:preparer_politique(rang_traduction_cumule, Dir, _),
        retractall(cl_index_courant(_)), assertz(cl_index_courant(Variante))
    ).
cl_ecrire_index(S, Rs) :-
    format(S, ":- module(rangs_sens, [rang_sens/6, index_rangs/5]).~n:- encoding(utf8).~n", []),
    format(S, "index_rangs(definition(1), parametres([casse(exacte)]), ressources([]), convention_noeuds(wn30_pos_offset), couverture([])).~n", []),
    forall(member(Sens-R, Rs), format(S, "rang_sens(~q, ~q, ~q, ~q, ~q, ~q).~n", [en, n, w, Sens, R, lemme])).

% =====================================================================================================================
% Les données : les cas du harnais (72), les cas tirés, les mondes jouets
% =====================================================================================================================

cl_donnees :-
    (   cl_pret(donnees) -> true
    ;   cl_nombre(N), cl_graine(G0),
        forall(cas_tranche_1(Id), ( t_harnais:preparer(Id, K, G, Q, _, LQ, _), assertz(cl_cas(cas72, Id, K, G, Q, LQ)) )),
        S1 is G0 + 7, set_random(seed(S1)),
        forall(between(1, N, I),
               (   k_faits_aleatoires(Faits), langues_aleatoires(LT, LQ), texte_aleatoire(LT, Fs, Es),
                   requete_aleatoire(LQ, LT, Faits, Es, Q),
                   atomic_list_concat([cl_k_gen, I], '_', K), atom_concat(cl_gen_, I, Nom),
                   reconstruire_k(K, Nom, complet, Faits), graphe_de(LT, Fs, G),
                   assertz(cl_cas(gen, I, K, G, Q, LQ))
               )),
        S2 is G0 + 13, set_random(seed(S2)),
        forall(between(1, N, I), cl_monde(I)),
        assertz(cl_pret(donnees))
    ).

% les mondes jouets : un mot de 2 à 4 sens par entité, 1 ou 2 entités, des arêtes sens -> cible au hasard
cl_monde(I) :-
    random_between(1, 2, NE), numlist(1, NE, Ks),
    findall(K-Ss, ( member(K, Ks), random_between(2, 4, NS), cl_sens_alea(I, K, NS, Ss) ), Mots),
    findall(T, ( member(J, [1, 2, 3]), format(atom(T), 'clm~w_t~w', [I, J]) ), Ts),
    findall(S-T-Fo, ( member(_-Ss, Mots), member(S-_, Ss), member(T, Ts), random(X), X < 0.45, random(Y), ( Y < 0.65 -> Fo = att ; Fo = prop ) ), Aretes),
    random_between(1, 3, NA),
    findall(V-T, ( between(1, NA, _), ( NE =:= 2, random(Z), Z < 0.5 -> V = y ; V = x ), random_member(T, Ts) ), As0), sort(As0, Atomes),
    findall(F, ( member(K-Ss, Mots), cl_mot(I, K, W), member(S-Fo, Ss), cl_fait_sens(Fo, W, S, F) ), FSens),
    findall(F, ( member(S-T-Fo, Aretes), ( Fo == att -> F = att(sous(S, T)) ; F = prop(sous(S, T)) ) ), FAr),
    append(FSens, FAr, Faits),
    atomic_list_concat([cl_k_toy, I], '_', K), atom_concat(toy_, I, Nom), reconstruire_k(K, Nom, complet, Faits),
    findall(entite(E, W, P), ( member(Kn, Ks), cl_mot(I, Kn, W), atom_concat(e, Kn, E), atom_concat(p_, Kn, P) ), Es),
    graphe_de(fr, Es, G),
    findall(type(v(V), T), member(V-T, Atomes), Ats),
    (   Ats = [A1] -> F1 = A1 ; F1 = et(Ats) ),
    assertz(cl_cas(toy, I, K, G, requete(q, F1), fr)).
cl_sens_alea(I, K, NS, Ss) :-
    findall(S-Fo, ( between(1, NS, J), format(atom(S), 'clm~w_s~w_~w', [I, K, J]), random(X), ( X < 0.8 -> Fo = att ; Fo = prop ) ), Ss).
cl_mot(I, K, Mot) :- format(atom(Mot), 'clm~w_w~w', [I, K]).
cl_fait_sens(att, W, S, att(sens(fr, n, W, S))).
cl_fait_sens(prop, W, S, prop(sens(fr, n, W, S))).

% =====================================================================================================================
% Le générateur qui atteint les cas sensibles : un mot w de deux ou trois sens, quatre clés AAA à DDD (des individus i1 à i3,
% des exhaustivités tirées), deux à quatre occurrences de noms sur e1 dont les identifiants n1 à n4 sont permutés, des requêtes
% à deux ou trois atomes nom (clés recoupées : INC-5 étendue), éventuellement un second porteur distinct (INC-6), un type, un
% événement avec un rôle ; les clés sans individu connu donnent un candidat designation_par_cle. Trois modes : « motif » (le motif
% du contre-exemple ce_incompletude, au hasard), « gabarit » et « libre » (plus de négations, d'entités niées, de classes).
% =====================================================================================================================

cl_tirer(Ps, X) :- random(R), cl_tirer_(Ps, R, X).
cl_tirer_([P-X|_], R, X) :- R < P, !.
cl_tirer_([P-_|Ps], R, X) :- R1 is R - P, cl_tirer_(Ps, R1, X).

cl_fo(att, F, att(F)).
cl_fo(prop, F, prop(F)).
cl_ajouter(none, _, Fs, Fs) :- !.
cl_ajouter(M, F, Fs, [E|Fs]) :- cl_fo(M, F, E).

cl_k_sens(Sw, Exw, F1) :-
    foldl(cl_sens_f(Exw), Sw, [], F0), cl_ajouter(Exw, exhaustif(sens(en, n, w)), F0, F1).
cl_sens_f(Exw, S, A0, A) :- ( Exw == att -> M = att ; cl_tirer([0.85-att, 0.15-prop], M) ), cl_ajouter(M, sens(en, n, w, S), A0, A).
cl_sous_fait(Pa, Pp, S-T, A0, A) :- Pn is 1 - Pa - Pp, cl_tirer([Pa-att, Pp-prop, Pn-none], M), cl_ajouter(M, sous(S, T), A0, A).
cl_designe_f(Ex, C, I, B0, B) :- ( Ex == att -> M = att ; cl_tirer([0.85-att, 0.15-prop], M) ), cl_ajouter(M, designe(en, C, I), B0, B).
cl_inclus_f(S2, S, A0, A) :- cl_tirer([0.25-att, 0.25-prop, 0.5-none], M), cl_ajouter(M, inclus(S, S2), A0, A).

% les individus d'une clé : Ex l'exhaustivité (att | prop | none), NI individus (modes gabarit et libre)
cl_cle_k(Mode, C, A0, A) :-
    (   Mode == gabarit
    ->  cl_tirer([0.8-att, 0.05-prop, 0.15-none], Ex), cl_tirer([0.15-0, 0.75-1, 0.1-2], NI)
    ;   cl_tirer([0.65-att, 0.1-prop, 0.25-none], Ex), cl_tirer([0.2-0, 0.55-1, 0.25-2], NI)
    ),
    cl_nb_ind(NI, Is),
    foldl(cl_designe_f(Ex, C), Is, A0, A1),
    (   Is == [], Ex == att -> A = A1 ; cl_ajouter(Ex, exhaustif(designe(en, C)), A1, A) ).
cl_nb_ind(NI, Is) :- random_permutation([i1, i2, i3], Is0), length(Is, NI), append(Is, _, Is0).

% le MOTIF du contre-exemple ce_incompletude, tiré avec des perturbations : quatre clés [Ka, Kb, Kc, Kd] (permutées) ; Ka désigne Ia, Kb
% et (le plus souvent) Kc désignent Ib, Kd ne désigne (le plus souvent) rien et n'est pas close (candidat designation_par_cle) ; deux atomes
% nom sur le même porteur dont les clés se recoupent (INC-5 étendue) ; un second porteur distinct (INC-6) ; les identifiants des quatre noms
% (n1 à n4) sont permutés : l'ordre des occurrences décide du premier candidat
cl_k_motif(Fs, Sw, Roles) :-
    cl_tirer([0.75-[sa, sb], 0.25-[sa, sb, sc]], Sw),
    foldl(cl_sens_motif, Sw, [att(exhaustif(sens(en, n, w)))], F1),
    foldl(cl_sous_t1_motif, Sw, F1, F2),
    random_permutation(['AAA', 'BBB', 'CCC', 'DDD'], Roles), Roles = [Ka, Kb, Kc, Kd],
    random_permutation([i1, i2, i3], [Ia, Ib, Ic]),
    cl_tirer([0.7-Ib, 0.15-Ia, 0.15-Ic], Ic2),
    cl_tirer([0.7-none, 0.3-Ic], Id),
    cl_cle_motif(Ka, [Ia], F2, F3), cl_cle_motif(Kb, [Ib], F3, F4), cl_cle_motif(Kc, [Ic2], F4, F5),
    (   Id == none -> cl_tirer([0.8-none, 0.2-att], Exd), cl_ajouter(Exd, exhaustif(designe(en, Kd)), F5, F6) ; cl_cle_motif(Kd, [Id], F5, F6) ),
    cl_tirer([0.12-prop, 0.88-none], A12), cl_ajouter(A12, alias(Ia, Ib), F6, Fs).
cl_sens_motif(S, A0, [att(sens(en, n, w, S))|A0]).
cl_sous_t1_motif(S, A0, A) :- cl_tirer([0.9-att, 0.1-prop], M), cl_ajouter(M, sous(S, t1), A0, A).
cl_cle_motif(C, [I], A0, A) :-
    cl_tirer([0.9-att, 0.1-none], Ex), cl_designe_f(Ex, C, I, A0, A1), cl_ajouter(Ex, exhaustif(designe(en, C)), A1, A).

cl_k_alea(Mode, Fs, Sw, W2) :-
    cl_tirer([0.6-[sa, sb], 0.4-[sa, sb, sc]], Sw), cl_tirer([0.6-att, 0.2-prop, 0.2-none], Exw),
    cl_k_sens(Sw, Exw, F2),
    findall(S-T, ( member(S, Sw), member(T, [t1, t2]) ), STs),
    foldl(cl_sous_fait(0.45, 0.25), STs, F2, F3a),
    cl_tirer([0.35-oui, 0.65-non], W2),
    (   W2 == oui
    ->  F3 = [att(sens(en, n, w2, s2)), att(exhaustif(sens(en, n, w2)))|F3b],
        foldl(cl_inclus_f(s2), [t1|Sw], F3a, F3b)
    ;   F3 = F3a
    ),
    cl_tirer([0.7-att, 0.3-prop], Mv), cl_ajouter(Mv, sens(en, v, tenir, st), F3, F4a), cl_ajouter(att, exhaustif(sens(en, v, tenir)), F4a, F4b),
    cl_tirer([0.6-att, 0.4-prop], Mt), cl_ajouter(Mt, sous(st, tv), F4b, F4c),
    foldl(cl_cle_k(Mode), ['AAA', 'BBB', 'CCC', 'DDD'], F4c, F5),
    cl_tirer([0.3-att, 0.25-prop, 0.45-none], A12), cl_ajouter(A12, alias(i1, i2), F5, F6),
    cl_tirer([0.3-att, 0.25-prop, 0.45-none], A23), cl_ajouter(A23, alias(i2, i3), F6, F7),
    (   \+ ( A12 == att, A23 == att ), maybe(0.3) -> F8 = [att(distincts(i1, i3, essai))|F7] ; F8 = F7 ),
    (   A12 == none, maybe(0.2) -> Fs = [att(distincts(i1, i2, essai))|F8] ; Fs = F8 ).
cl_formes([aaa, bbb, ccc, ddd]).
cl_cles_alea(Mode, Ks) :-
    (   Mode == gabarit -> cl_tirer([0.25-1, 0.75-2], N) ; Mode == motif -> random_member(N, [1, 2, 2]) ; random_between(1, 2, N) ),
    random_permutation(['AAA', 'BBB', 'CCC', 'DDD'], P), length(Ks0, N), append(Ks0, _, P), msort(Ks0, Ks).

cl_graphe_requete(Mode, W2, GF, F) :-
    cl_formes(Fo),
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
        cl_cles_alea(Mode, Ksy), Ay = [nom(v(y), Ksy), distincts(v(x), v(y))],
        ( maybe(0.3) -> Ay2 = [type(v(y), t1)] ; Ay2 = [] )
    ;   Y = [], Yd = [], Ay = [], Ay2 = []
    ),
    (   maybe(0.3) -> Ev = [evenement(v1, tenir, p_v1), role(v1, agent, e1)], Aev = [evenement(v(e), tv), role(v(e), agent, v(x))]
    ;   Ev = [], Aev = []
    ),
    append([[entite(e1, w, p_e1)], Ns, Nz, E3, Y, Yd, Ev], GF),
    cl_cles_alea(Mode, K1), cl_cles_alea(Mode, K2),
    ( Ay == [], maybe(0.25) -> cl_cles_alea(Mode, K3), A3 = [nom(v(x), K3)] ; A3 = [] ),
    ( maybe(0.7) -> T1 = [type(v(x), t1)] ; T1 = [] ),
    ( maybe(0.5) -> T2 = [type(v(x), t2)] ; T2 = [] ),
    append([[nom(v(x), K1), nom(v(x), K2)], A3, T1, T2, Ay, Ay2, Aev], As0),
    random_permutation(As0, As), F = et(As).

cl_graphe_motif(Roles, GF, F) :-
    Roles = [Ka, Kb, Kc, Kd],
    random_permutation([Ka, Kb, Kc, Kd], Ordre),
    findall(nom(Id, e1, X, P), ( nth1(J, Ordre, Kj), downcase_atom(Kj, X), atom_concat(n, J, Id), atom_concat(p_n, J, P) ), Ns),
    (   maybe(0.25) -> random_member(Xk, Roles), downcase_atom(Xk, Xy), Y = [entite(e2, w, p_e2), nom(ny, e2, Xy, p_ny), distinct(e1, e2)],
        cl_cles_alea(motif, Ksy), Ay = [nom(v(y), Ksy), distincts(v(x), v(y))]
    ;   Y = [], Ay = []
    ),
    cl_tirer([0.8-[[Ka, Kb], [Kc, Kd]], 0.2-aleatoire], Cles),
    (   Cles == aleatoire -> cl_cles_alea(motif, K1), cl_cles_alea(motif, K2) ; Cles = [K1a, K2a], msort(K1a, K1), msort(K2a, K2) ),
    ( maybe(0.7) -> T1 = [type(v(x), t1)] ; T1 = [] ),
    append([[entite(e1, w, p_e1)], Ns, Y], GF),
    append([[nom(v(x), K1), nom(v(x), K2)], T1, Ay], As0), random_permutation(As0, As), F = et(As).

% un cas sensible tiré : le mode dépend de l'indice (60 % motif, 20 % gabarit, 20 % libre)
cl_mode(I, Mode) :- R is I mod 20, ( R < 12 -> Mode = motif ; R < 16 -> Mode = gabarit ; Mode = libre ).

cl_cas_sensible(I, K, G, Q, Sw) :-
    cl_graine(G0), Sd is G0 * 100003 + I, set_random(seed(Sd)), nb_setval(cl_graine_pol, Sd),
    cl_mode(I, Mode),
    (   Mode == motif -> cl_k_motif(Fs, Sw, Roles), cl_graphe_motif(Roles, GF, F)
    ;   cl_k_alea(Mode, Fs, Sw, W2), cl_graphe_requete(Mode, W2, GF, F)
    ),
    atom_concat(cl_kgen_, I, K), reconstruire_k(K, K, complet, Fs), graphe_de(en, GF, G), Q = requete(q, F).

% les politiques du générateur sensible : les neutres, rang_traduction_cumule, et le témoin nom_a
cl_pol_generateur([rang_traduction_cumule, t_cl_lex_a, t_cl_lex_b, t_cl_role]).

% un cas sensible : les écarts des politiques neutres contre historique, et les mesures (le témoin de nom)
cl_un_cas_sensible(I) :-
    cl_cas_sensible(I, K, G, Q, _), LQ = en,
    cl_pol_generateur(Pols),
    catch(cl_ref(K, G, Q, LQ, Ref), E0, Ref = erreur(E0)),
    (   Ref = erreur(E1) -> assertz(cl_gen_pb(sens, I, exception(historique, E1)))
    ;   forall(member(Pol, Pols),
               (   catch(cl_pbs_contre(Pol, Ref, K, G, Q, LQ, Pbs), E, Pbs = [exception(Pol, E)]),
                   forall(member(Pb, Pbs), assertz(cl_gen_pb(sens, I, Pb))) ))
    ),
    % les témoins : des politiques dont la clé varie sur les candidats d'atomes nom (sous le noyau réel, donc sous G1)
    (   Ref = ref(S0, P0) -> cl_temoins_du_cas(reel, I, K, G, Q, LQ, S0, P0) ; true ),
    cl_compter_gen(cas).

% les témoins de nom d'un cas, sous le noyau réel (Mode = reel : G1, les clés et les étiquettes d'origine) ou sous le noyau SANS G1
% reconstitué en mémoire (Mode = sans_g1 : les clés et les étiquettes sont enveloppées de sans_g1(_), pour ne pas se mêler à celles du noyau réel)
cl_etiq(reel, X, X).
cl_etiq(sans_g1, X, sans_g1(X)).
cl_temoins_du_cas(Mode, I, K, G, Q, LQ, S0, P0) :-
    cl_etiq(Mode, temoin_verif, Tv), cl_etiq(Mode, temoin_exception, Te),
    cl_etiq(Mode, temoin_change_la_classe_ou_le_statut, Cch), cl_etiq(Mode, historique_incomplet_observe, Cinc),
    cl_etiq(Mode, temoin_degrade, Cdeg),
    forall(member(Pol, [t_cl_nom_a, t_cl_nom_inv]),
           catch(( cl_run(Pol, K, G, Q, LQ, R1), cl_sig(R1, S1), cl_vue(Pol, K, G, Q, LQ, V1), cl_proj_vue(V1, P1),
                   cl_pbs_verif(K, G, Q, LQ, R1, Pbv),
                   forall(member(Pb, Pbv), assertz(cl_gen_pb(Tv, I, Pb))),
                   (   ( S0 \== S1 ; P0 \== P1 ) -> cl_compter_gen(Cch) ; true ),
                   (   S0 = sig(etablie_sous_hypotheses, _, _), S1 = sig(etablie, _, _) -> cl_compter_gen(Cinc) ; true ),
                   (   S0 = sig(etablie, _, _), S1 = sig(etablie_sous_hypotheses, _, _) -> cl_compter_gen(Cdeg) ; true ) ),
                 E2, assertz(cl_gen_pb(Te, I, E2)))).
cl_compter_gen(Cle) :- ( retract(cl_gen_mes(Cle, N0)) -> N is N0 + 1 ; N = 1 ), assertz(cl_gen_mes(Cle, N)).
cl_mes_gen(Cle, N) :- ( cl_gen_mes(Cle, N0) -> N = N0 ; N = 0 ).

% le générateur, une fois par processus : trois index de rang (variantes) ; les cas d'indice I ont l'index (I mod 3)
cl_generateur :-
    (   cl_pret(generateur) -> true
    ;   cl_nombre_sensibles(N),
        forall(member(R-V, [0-sb_sa, 1-egalite, 2-sc_sa]),
               (   cl_index(V),
                   forall(( between(1, N, I), I mod 3 =:= R ), cl_un_cas_sensible(I)) )),
        assertz(cl_pret(generateur)),
        forall(member(Cle, [cas, temoin_change_la_classe_ou_le_statut, historique_incomplet_observe, temoin_degrade]),
               ( cl_mes_gen(Cle, V), format(user_error, "MESURE (preference_classe) générateur sensible : ~w = ~w~n", [Cle, V]) ))
    ).

% ---------------------------------------------------------------------------------------------------------------------
% Le noyau SANS G1, reconstitué en mémoire, dans les tests seulement (décision F-26 (b) du 15/12 ; docs/POLITIQUE_PREFERENCE.md, § 4.1
% point 6, § 6.1, § 12.3). Depuis G1, candidats_d_atome/5 ne consulte jamais la politique pour un atome nom : une politique à clé de nom ne
% peut plus changer la classe, et la proposition 2 bis (la sensibilité de la classe à l'ordre des candidats de nom, qui JUSTIFIE G1) ne se
% voit plus sous le noyau réel. Pour la garder démontrée, comme les contrôles « remplacés en mémoire » du § 6.1, le test remplace la
% clause de satisfaction:candidats_d_atome/5 par celle d'avant G1 (la branche `Ai = nom(_, _) -> msort(Cs0, Cs)` retirée), puis la restaure.
% Aucun fichier du dépôt n'est modifié. La reconstitution échoue bruyamment (exception) si la forme de la clause n'est plus celle attendue.
% ---------------------------------------------------------------------------------------------------------------------

:- dynamic cl_g1_sauvegarde/2.      % cl_g1_sauvegarde(Tete, Corps) : la clause d'origine, tant que le noyau est remplacé

% retire, du corps, l'unique branche G1 `X = nom(_, _) -> msort(_, _) ;` d'une alternative (C -> T ; E) ; exactement une occurrence
cl_sans_branche_g1(Corps0, Corps) :-
    aggregate_all(count, cl_sans_sans_copie(Corps0), 1),      % exactement une occurrence (le comptage ne lie rien)
    cl_sans_branche_g1_(Corps0, Corps), !.
cl_sans_branche_g1(_, _) :-
    throw(error(forme_inattendue(candidats_d_atome/5), context(cl_sans_branche_g1/2, 'la branche G1 (Ai = nom(_, _) -> msort) est absente, ou présente plusieurs fois'))).
cl_sans_sans_copie(Corps0) :- cl_sans_branche_g1_(Corps0, _).
cl_sans_branche_g1_((Si -> Alors ; Sinon0), (Si -> Alors ; Sinon)) :- nonvar(Sinon0), !, cl_enleve_g1(Sinon0, Sinon).
cl_sans_branche_g1_((A, B0), (A, B)) :- !, cl_sans_branche_g1_(B0, B).
cl_sans_branche_g1_((A ; B0), (A ; B)) :- !, cl_sans_branche_g1_(B0, B).
cl_enleve_g1((X = nom(_, _) -> msort(_, _) ; Reste), Reste) :- var(X), !.
cl_enleve_g1(Corps0, Corps) :- cl_sans_branche_g1_(Corps0, Corps).

cl_poser_sans_g1 :-
    (   cl_g1_sauvegarde(_, _) -> throw(error(permission_error(poser, sans_g1, deja_pose), _)) ; true ),
    Tete = candidats_d_atome(_, _, _, _, _),
    findall(Tete-Corps0, clause(satisfaction:Tete, Corps0), Clauses),
    (   Clauses = [Tete1-Corps1] -> true ; throw(error(forme_inattendue(candidats_d_atome/5), context(cl_poser_sans_g1/0, 'une clause attendue'))) ),
    cl_sans_branche_g1(Corps1, Corps2),
    (   Corps1 =@= Corps2 -> throw(error(forme_inattendue(candidats_d_atome/5), context(cl_poser_sans_g1/0, 'le corps n''a pas changé'))) ; true ),
    assertz(cl_g1_sauvegarde(Tete1, Corps1)),
    abolish(satisfaction:candidats_d_atome/5),
    assertz(satisfaction:(Tete1 :- Corps2)).
cl_restaurer_g1 :-
    (   retract(cl_g1_sauvegarde(Tete, Corps))
    ->  abolish(satisfaction:candidats_d_atome/5),
        assertz(satisfaction:(Tete :- Corps)),
        compile_predicates([satisfaction:candidats_d_atome/5])    % de nouveau statique, comme au chargement
    ;   true
    ).
% exécute un but une fois sous le noyau sans G1, puis restaure le noyau (même si le but échoue ou lève une exception)
cl_sans_g1(But) :- setup_call_cleanup(cl_poser_sans_g1, once(But), cl_restaurer_g1).

% les témoins de nom sur le même générateur, sous le noyau sans G1 : mêmes cas (mêmes graines, mêmes index), mesures étiquetées sans_g1(_)
cl_generateur_sans_g1 :-
    (   cl_pret(generateur_sans_g1) -> true
    ;   cl_nombre_sensibles(N),
        cl_sans_g1(( forall(member(R-V, [0-sb_sa, 1-egalite, 2-sc_sa]),
                            (   cl_index(V),
                                forall(( between(1, N, I), I mod 3 =:= R ), cl_un_cas_sensible_sans_g1(I)) )) )),
        assertz(cl_pret(generateur_sans_g1)),
        forall(member(Cle, [cas, temoin_change_la_classe_ou_le_statut, historique_incomplet_observe, temoin_degrade]),
               ( cl_mes_gen(sans_g1(Cle), V), format(user_error, "MESURE (preference_classe) générateur sensible sans G1 : ~w = ~w~n", [Cle, V]) ))
    ).
cl_un_cas_sensible_sans_g1(I) :-
    cl_cas_sensible(I, K, G, Q, _), LQ = en,
    catch(cl_ref(K, G, Q, LQ, Ref), E0, Ref = erreur(E0)),
    (   Ref = erreur(E1) -> assertz(cl_gen_pb(sens, I, exception_sans_g1(E1)))
    ;   Ref = ref(S0, P0) -> cl_temoins_du_cas(sans_g1, I, K, G, Q, LQ, S0, P0)
    ),
    cl_compter_gen(sans_g1(cas)).

% =====================================================================================================================
% T3a : les politiques adverses dont la clé ne varie que sur les candidats lexicaux (ou les rôles) ne changent ni le statut, ni la
% classe, ni Cmin, NCmin, Fmin (corollaire 2 ; proposition 3)
% =====================================================================================================================

:- begin_tests(cl_t3a, [setup((cl_enregistrer, cl_donnees)), cleanup(cl_retirer)]).

test(lexicales_et_roles_72_cas) :- cl_pol_neutres(Ps), cl_sur_les_cas(t3a_72, [cas72], Ps).
test(lexicales_et_roles_cas_tires) :- cl_pol_neutres(Ps), cl_sur_les_cas(t3a_gen, [gen], Ps).
test(lexicales_et_roles_mondes_jouets) :- cl_pol_neutres(Ps), cl_sur_les_cas(t3a_toy, [toy], Ps).
% le générateur des cas sensibles : les neutres et rang_traduction_cumule (index de rang à trois variantes)
test(neutres_et_rang_sur_le_generateur_des_cas_sensibles) :-
    cl_generateur, findall(I-Pb, cl_gen_pb(sens, I, Pb), Pbs), cl_pbs(t3a_sensibles, Pbs).
% les preuves rendues par le témoin (clé de nom) sont aussi toutes acceptées : un changement de classe n'est jamais une preuve fausse
test(le_temoin_de_nom_rend_des_preuves_acceptees) :-
    cl_generateur, findall(I-Pb, ( cl_gen_pb(temoin_verif, I, Pb) ; cl_gen_pb(temoin_exception, I, Pb) ), Pbs), cl_pbs(t3a_temoin_preuves, Pbs).

% la sensibilité (proposition 2 bis, qui JUSTIFIE G1 ; F-26 (b), § 12.3) : sans elle, tout ce qui précède pourrait être vide. Sous le noyau réel,
% G1 interdit à la politique de consulter un atome nom : les témoins ne peuvent plus changer la classe (les jumeaux _sous_g1). La sensibilité
% reste démontrée contre un noyau SANS G1 reconstitué en mémoire dans le test seulement (cl_sans_g1/1) : sur le même générateur, une politique
% dont la clé varie sur les candidats d'atomes nom change la classe ou le statut de certains cas, le comparateur le voit, et l'incomplétude de
% historique (sous hypothèses alors qu'une combinaison sans hypothèse existe) est observée : le témoin rend etablie, preuve acceptée
test(le_generateur_atteint_des_cas_sensibles_sans_g1, [condition(cl_graine_par_defaut)]) :-
    cl_generateur_sans_g1,
    cl_mes_gen(sans_g1(temoin_change_la_classe_ou_le_statut), N), cl_mes_gen(sans_g1(historique_incomplet_observe), M),
    assertion(N >= 1), assertion(M >= 1).
% les preuves du témoin de nom sont aussi toutes acceptées sous le noyau sans G1 : un changement de classe n'est jamais une preuve fausse
test(le_temoin_de_nom_sans_g1_rend_des_preuves_acceptees) :-
    cl_generateur_sans_g1,
    findall(I-Pb, ( cl_gen_pb(sans_g1(temoin_verif), I, Pb) ; cl_gen_pb(sans_g1(temoin_exception), I, Pb) ; cl_gen_pb(sens, I, Pb), Pb = exception_sans_g1(_) ), Pbs),
    cl_pbs(t3a_temoin_preuves_sans_g1, Pbs).
% le jumeau sous le noyau réel (G1) : sur le même générateur, aucun témoin de nom ne change ni la classe, ni le statut, et l'incomplétude de
% historique n'est plus observée (et le témoin ne dégrade rien)
test(le_generateur_sous_g1_les_temoins_de_nom_ne_changent_ni_la_classe_ni_le_statut) :-
    cl_generateur,
    cl_mes_gen(cas, Cas), cl_mes_gen(temoin_change_la_classe_ou_le_statut, N),
    cl_mes_gen(historique_incomplet_observe, M), cl_mes_gen(temoin_degrade, D),
    assertion(Cas >= 1), assertion(N == 0), assertion(M == 0), assertion(D == 0).
test(le_comparateur_voit_un_ecart_de_classe_sous_une_cle_de_nom_sans_g1) :-
    pf_scenario_incompletude(K, G, Q),
    cl_sans_g1(cl_pbs_ecart(t_cl_prefere_n2, K, G, Q, en, Pbs)),
    assertion(Pbs \== []), assertion(\+ memberchk(non_acceptee(_), Pbs)).
% le jumeau sous G1 : la politique « préfère n2 » (clé de nom) ne change rien, le comparateur ne voit aucun écart
test(le_comparateur_ne_voit_aucun_ecart_sous_une_cle_de_nom_sous_g1) :-
    pf_scenario_incompletude(K, G, Q),
    cl_pbs_ecart(t_cl_prefere_n2, K, G, Q, en, Pbs),
    assertion(Pbs == []).
% la reconstitution agit puis est restaurée : sous elle la clause n'a plus la branche G1, après elle la clause d'origine est rétablie, statique
test(la_reconstitution_sans_g1_agit_puis_est_restauree) :-
    Tete = candidats_d_atome(_, _, _, _, _),
    clause(satisfaction:Tete, Avant),
    cl_sans_g1(( clause(satisfaction:Tete, Pendant), assertion(Pendant \=@= Avant) )),
    clause(satisfaction:Tete, Apres),
    assertion(Apres =@= Avant),
    assertion(\+ predicate_property(satisfaction:Tete, dynamic)),
    assertion(\+ cl_g1_sauvegarde(_, _)).

:- end_tests(cl_t3a).

% =====================================================================================================================
% T3b : la proposition 2 bis (documentation) : ce_incompletude et ce_renommage
% =====================================================================================================================

% K : w a deux sens sa et sb, exhaustifs, tous deux sous t1 ; AAA désigne i1, BBB et CCC désignent i2, tous clos ; DDD ne désigne rien
cl_k_incompletude(Faits) :-
    Faits = [att(sens(en, n, w, sa)), att(sens(en, n, w, sb)), att(exhaustif(sens(en, n, w))),
             att(sous(sa, t1)), att(sous(sb, t1)),
             att(designe(en, 'AAA', i1)), att(exhaustif(designe(en, 'AAA'))),
             att(designe(en, 'BBB', i2)), att(exhaustif(designe(en, 'BBB'))),
             att(designe(en, 'CCC', i2)), att(exhaustif(designe(en, 'CCC')))].
cl_requete_incompletude(requete(q, et([type(v(x), t1), nom(v(x), ['AAA', 'BBB']), nom(v(x), ['CCC', 'DDD'])]))).

% le graphe de ce_incompletude : e1 de mot w, avec les noms n1 aaa, n2 bbb, n3 ccc et n4 ddd
pf_scenario_incompletude(K, G, Q) :-
    K = cl_kce, cl_k_incompletude(Fs), reconstruire_k(K, K, complet, Fs),
    graphe_de(en, [entite(e1, w, p_1), nom(n1, e1, aaa, p_2), nom(n2, e1, bbb, p_3), nom(n3, e1, ccc, p_4), nom(n4, e1, ddd, p_5)], G),
    cl_requete_incompletude(Q).
% le même document, les identifiants n1 et n2 échangés (ce_renommage)
cl_scenario_renommage(K, G, Q) :-
    K = cl_kce, cl_k_incompletude(Fs), reconstruire_k(K, K, complet, Fs),
    graphe_de(en, [entite(e1, w, p_1), nom(n2, e1, aaa, p_2), nom(n1, e1, bbb, p_3), nom(n3, e1, ccc, p_4), nom(n4, e1, ddd, p_5)], G),
    cl_requete_incompletude(Q).

% les appuis d'une preuve : l'occurrence et le lien de chaque atome, dans l'ordre des justifications
cl_appuis(preuve(_, _, _, _, Js, _), Os, Liens) :-
    findall(O-L, ( member(j(_, At, appui(O, _, _, L)), Js), requetes:atome(At) ), Ps), pairs_keys_values(Ps, Os, Liens).
cl_temoin_lexical(Liens, S0) :- member(L, Liens), cl_lexical(L, S0), !.

cl_un_resultat(Pol, K, G, Q, LQ, St, Pr, Hs, Os, Liens) :-
    cl_run(Pol, K, G, Q, LQ, resultat(St, Els, _)),
    include([P]>>( P = preuve(_, _, _, _, _, _) ), Els, [Pr]),
    Pr = preuve(_, _, _, _, _, Hs), cl_appuis(Pr, Os, Liens),
    verificateur:verifier(K, G, Q, LQ, Pr, V), assertion(V == accepte).

:- begin_tests(cl_t3b, [setup((cl_enregistrer, cl_index(sb_sa))), cleanup(cl_retirer)]).

% la proposition 2 bis : sous historique, le parcours rend la première combinaison, et pas une combinaison sans hypothèse quand il en existe une
test(incompletude_historique_etablie_sous_hypotheses) :-
    pf_scenario_incompletude(K, G, Q),
    cl_un_resultat(historique, K, G, Q, en, St, _, Hs, Os, Liens),
    assertion(St == etablie_sous_hypotheses),
    assertion(Hs == [hyp(designation, designation_supposee(n4, 'DDD', ['DDD']))]),
    assertion(Os == [e1, n1, n4]),
    assertion(Liens = [couverture(w, sa, _), designation('AAA', i1, _), designation_par_cle('DDD')]).
% rang_traduction_cumule (sb avant sa) change le témoin lexical, pas la classe (corollaire 1)
test(incompletude_rang_traduction_cumule_meme_classe_que_historique) :-
    pf_scenario_incompletude(K, G, Q),
    cl_un_resultat(rang_traduction_cumule, K, G, Q, en, St, _, Hs, Os, Liens),
    assertion(St == etablie_sous_hypotheses),
    assertion(Hs == [hyp(designation, designation_supposee(n4, 'DDD', ['DDD']))]),
    assertion(Os == [e1, n1, n4]),
    cl_temoin_lexical(Liens, S0), assertion(S0 == sb).
% une politique de test « préfère n2 » (clé variable sur un atome nom), sous le noyau SANS G1 reconstitué en mémoire (F-26, § 12.3) : etablie,
% aucune hypothèse, preuve acceptée : la proposition 2 bis, que G1 rend invisible sous le noyau réel
test(incompletude_politique_prefere_n2_etablie_sans_g1) :-
    pf_scenario_incompletude(K, G, Q),
    cl_sans_g1(cl_un_resultat(t_cl_prefere_n2, K, G, Q, en, St, _, Hs, Os, Liens)),
    assertion(St == etablie), assertion(Hs == []), assertion(Os == [e1, n2, n2]),
    cl_temoin_lexical(Liens, S0), assertion(S0 == sa).
% le jumeau sous le noyau réel (G1) : la même politique ne change ni le statut, ni les hypothèses, ni les appuis de historique
test(incompletude_politique_prefere_n2_sous_g1_comme_historique) :-
    pf_scenario_incompletude(K, G, Q),
    cl_un_resultat(t_cl_prefere_n2, K, G, Q, en, St, _, Hs, Os, Liens),
    assertion(St == etablie_sous_hypotheses),
    assertion(Hs == [hyp(designation, designation_supposee(n4, 'DDD', ['DDD']))]),
    assertion(Os == [e1, n1, n4]),
    assertion(Liens = [couverture(w, sa, _), designation('AAA', i1, _), designation_par_cle('DDD')]).
% la même vue, historique et rang : la classe est la même ; la vue de historique est celle de la référence (pas de divergence du moteur)
test(incompletude_les_vues_historique_et_rang_ont_la_meme_classe_et_historique_est_la_reference) :-
    pf_scenario_incompletude(K, G, Q),
    cl_vue(historique, K, G, Q, en, V0), cl_vue(rang_traduction_cumule, K, G, Q, en, V1),
    cl_proj_vue(V0, P0), cl_proj_vue(V1, P1), assertion(P0 == P1),
    satisfaction:oublier_tables, satisfaction_reference:vue_reference(K, G, Q, [langue_requete(en)], Vr),
    assertion(Vr == V0),
    V0 = vue([cert(Cl, _, _)], _, _, _), assertion(Cl = sous_hypotheses(_)).
% le contrôle, sous le noyau SANS G1 reconstitué en mémoire (F-26, § 12.3) : la politique de nom change bien la vue (une certification sans
% hypothèse), la classe n'est pas invariante sous elle
test(incompletude_la_politique_de_nom_change_la_classe_sans_g1) :-
    pf_scenario_incompletude(K, G, Q),
    cl_sans_g1(cl_vue(t_cl_prefere_n2, K, G, Q, en, V2)), V2 = vue([cert(Cl, _, _)], _, _, _), assertion(Cl == vraie).
% le jumeau sous le noyau réel (G1) : la politique de nom ne change ni la classe, ni la vue : sous hypothèses, comme historique
test(incompletude_la_politique_de_nom_ne_change_pas_la_classe_sous_g1) :-
    pf_scenario_incompletude(K, G, Q),
    cl_vue(historique, K, G, Q, en, V0), cl_vue(t_cl_prefere_n2, K, G, Q, en, V2),
    cl_proj_vue(V0, P0), cl_proj_vue(V2, P2), assertion(P2 == P0),
    V2 = vue([cert(Cl, _, _)], _, _, _), assertion(Cl = sous_hypotheses(_)).
% ce_renommage : le même document, les identifiants n1 et n2 échangés : le statut de historique devient etablie
test(renommage_historique_etablie) :-
    cl_scenario_renommage(K, G, Q),
    cl_un_resultat(historique, K, G, Q, en, St, _, Hs, Os, _),
    assertion(St == etablie), assertion(Hs == []), assertion(Os == [e1, n1, n1]).
test(renommage_rang_traduction_cumule_etablie) :-
    cl_scenario_renommage(K, G, Q),
    cl_un_resultat(rang_traduction_cumule, K, G, Q, en, St, _, Hs, _, Liens),
    assertion(St == etablie), assertion(Hs == []), cl_temoin_lexical(Liens, S0), assertion(S0 == sb).
test(renommage_politique_prefere_n1_etablie) :-
    cl_scenario_renommage(K, G, Q),
    cl_un_resultat(t_cl_prefere_n1, K, G, Q, en, St, _, Hs, Os, _),
    assertion(St == etablie), assertion(Hs == []), assertion(Os == [e1, n1, n1]).
% la dépendance : sous historique, le statut dépend des identifiants des occurrences de noms (et non des seules hypothèses)
test(renommage_le_statut_de_historique_depend_des_identifiants) :-
    pf_scenario_incompletude(K1, G1, Q1), cl_run(historique, K1, G1, Q1, en, R1),
    cl_scenario_renommage(K2, G2, Q2), cl_run(historique, K2, G2, Q2, en, R2),
    R1 = resultat(S1, _, _), R2 = resultat(S2, _, _),
    assertion(S1 == etablie_sous_hypotheses), assertion(S2 == etablie), assertion(S1 \== S2).
% rang_traduction_cumule garde, lui, la classe de historique dans les deux graphes (corollaire 1)
test(renommage_rang_traduction_cumule_suit_historique_dans_les_deux_graphes) :-
    forall(member(Sc, [pf_scenario_incompletude, cl_scenario_renommage]),
           (   call(Sc, K, G, Q),
               cl_vue(historique, K, G, Q, en, V0), cl_vue(rang_traduction_cumule, K, G, Q, en, V1),
               cl_proj_vue(V0, P0), cl_proj_vue(V1, P1), assertion(P0 == P1) )).

:- end_tests(cl_t3b).


% =====================================================================================================================
% G3 : la clé des politiques de production est constante sur les candidats d'atomes nom
% =====================================================================================================================

% des candidats d'atomes nom générés : tous les liens de nom (designation/3, designation_chaine/2, designation_par_cle/1), des
% occurrences, des clés et des individus variés, avec ou sans hypothèse ; candidat(Atome, Appui, Hs, L)
cl_candidat_nom(candidat(nom(R, [Kq]), appui(O, E, P, Lien), Hs, L)) :-
    random_member(R, [e1, e2, v(x), v(y)]), random_member(Kq, ['AAA', 'BBB', 'CCC', 'DDD', 'Eau', 'a b']),
    random_member(O, [n1, n2, n3, n4, nz, e1, e2]), random_member(E, [e1, e2, e3]), random_member(P, [p_1, p_n2, p_n3, p_nz]),
    random_member(I, [i1, i2, i3, i4, par_cle]),
    random_member(Ch, [[i1], [i2, i3], [], [i1, i2, i3]]),
    random_member(Lien, [designation(Kq, I, [Ch]), designation(Kq, I, [Ch, [i2]]), designation_chaine(Kq, Ch), designation_par_cle(Kq)]),
    random_member(Hs, [[], [hyp(designation, designation_supposee(O, Kq, [Kq]))],
                       [hyp(designation, designation_supposee(O, Kq, [Kq])), hyp(designation, negation_autre_designation(nom(R, [Kq])))],
                       [hyp(connaissance, alias(i1, i2))]]),
    length(Hs, L).

cl_production(Ps) :- preference:politiques_de_production(L), findall(N, member(N-_-_, L), Ps).

% les clés de Pol sur des candidats : la liste triée sans doublon des clés rendues (exactement une par candidat, sinon une erreur)
cl_cles_sur(Pol, LT-LQ, Cs, Cles) :-
    findall(Cle, ( member(C, Cs), cl_une_cle(Pol, LT, LQ, C, Cle) ), Ks), sort(Ks, Cles).
cl_une_cle(Pol, LT, LQ, candidat(At, Ap, Hs, L), Cle) :-
    findall(C, preference:cle_candidat(Pol, ctx(LT, LQ), candidat(At, Ap, Hs, L), C), Cles),
    (   Cles = [Cle] -> true ; throw(error(cl_cle_pas_unique(Pol, Cles), _)) ).

% les candidats RÉELS du moteur pour un cas : les candidats de chaque atome de chaque sélection certifiable, sous historique ;
% cand(LT, LQ, Ai2, Ap, Hs, L)
cl_candidats_reels(K, G, Q, LQ, Cands) :-
    Q = requete(_, F), Opts = [langue_requete(LQ), preference(historique)],
    satisfaction:avec_session(K, Opts, user:in_temporary_module(M, satisfaction:charger(M, G), user:cl_cands_du_cas(K, M, F, Opts, Cands))).
cl_cands_du_cas(K, M, F, Opts, Cands) :-
    satisfaction:poser_langues(M, Opts), satisfaction:poser_preference(M, Opts), M:langues(LT, LQ),
    satisfaction:vue(K, M, F, [budget(inf)], vue(Cert, _, _, _)),
    findall(cand(LT, LQ, Ai2, Ap, Hs, L),
            ( member(cert(_, S, Sel), Cert), member(_-A, Sel), requetes:atome(A),
              satisfaction:candidats_d_atome(K, M, S, A, _-Cs), member((L-Hs)-(Ap-Ai2), Cs) ),
            Cands0),
    sort(Cands0, Cands).

cl_lien_de_nom(designation(_, _, _)).
cl_lien_de_nom(designation_chaine(_, _)).
cl_lien_de_nom(designation_par_cle(_)).

% les liens par sorte d'atome : un atome nom n'a que des liens de nom ; aucun autre atome n'en a
cl_pb_lien(Src, Id, cand(_, _, Ai2, appui(_, _, _, Lien), _, _), Pb) :-
    (   Ai2 = nom(_, _) -> \+ cl_lien_de_nom(Lien), Pb = lien_non_nom_sur_un_atome_nom(Src, Id, Ai2, Lien)
    ;   cl_lien_de_nom(Lien), Pb = lien_de_nom_sur_un_autre_atome(Src, Id, Ai2, Lien)
    ).

% les cas de G3 : les cas du harnais, les cas tirés, les mondes jouets, et des cas sensibles (indices à part du générateur)
cl_cas_g3(Cas) :-
    findall(c(Src, Id, K, G, Q, LQ), ( member(Src, [cas72, gen, toy]), cl_cas(Src, Id, K, G, Q, LQ) ), Cas0),
    findall(c(sens, I, K, G, Q, en), ( between(1001, 1060, I), cl_cas_sensible(I, K, G, Q, _) ), Cas1),
    append(Cas0, Cas1, Cas).

% --- le contrôle statique : la clé de rang_traduction_cumule ne dépend que de lien_lexical/3 -------------------------------------------
% La clause est lue (clause/2), non exécutée. Elle doit avoir la forme : les variables de l'occurrence (appui sauf le lien), des hypothèses
% et de L ne sont lues nulle part ; le lien n'est lu que par la condition lien_lexical(Lien, _, _) d'un (Si -> Alors ; Sinon) ; Sinon vaut
% Cle = r(0, 0) ; l'atome n'est lu que dans Alors ; aucun autre prédicat que ceux de la liste n'est appelé.

cl_est_ite(G) :- nonvar(G), G = (_ -> _ ; _).
cl_occ(V, T, N) :- aggregate_all(count, ( sub_term(S, T), S == V ), N).
cl_conj(G, Gs) :- ( nonvar(G), G = (A, B) -> cl_conj(A, G1), cl_conj(B, G2), append(G1, G2, Gs) ; Gs = [G] ).
cl_buts(G, Bs) :-
    (   var(G) -> Bs = [G]
    ;   G = (A, B) -> cl_buts(A, B1), cl_buts(B, B2), append(B1, B2, Bs)
    ;   ( G = (A -> B) ; G = (A ; B) ; G = (A *-> B) ) -> cl_buts(A, B1), cl_buts(B, B2), append(B1, B2, Bs)
    ;   G = (\+ A) -> cl_buts(A, Bs)
    ;   Bs = [G]
    ).
cl_appels_permis([contexte_langues/2, index_prepare_ou_erreur/1, lien_lexical/3, categorie_de_l_atome/2, rang_du_sens/5, (=)/2]).

% cl_statique(+Clause, -Pbs) : Clause = (Tete :- Corps) de cle_candidat/4 ; Pbs = les raisons pour lesquelles la clé pourrait lire autre chose que le lien
cl_statique((Tete :- Corps), Pbs) :-
    Tete = cle_candidat(_, _, candidat(Atome, appui(A1, A2, A3, Lien), Hs, L), Cle),
    findall(lu(Nom), ( member(Nom-V, [occurrence-A1, entite-A2, position-A3, hypotheses-Hs, nombre_d_hypotheses-L]),
                       \+ ( var(V), cl_occ(V, Tete-Corps, 1) ) ), Pb1),
    cl_conj(Corps, Gs),
    include(cl_est_ite, Gs, Ites),
    (   Ites = [Ite], Ite = (Si -> _ ; Sinon)
    ->  cl_conj(Si, Gsi),
        findall(P, ( \+ ( Gsi = [lien_lexical(L2, _, _)], L2 == Lien ), P = condition_pas_lien_lexical ), Pb2),
        findall(P, ( \+ Sinon == (Cle = r(0, 0)), P = sinon_pas_r_0_0 ), Pb3),
        exclude(==(Ite), Gs, Autres),
        findall(P, ( member(X, [Atome, Lien, Cle]), cl_occ(X, Autres, N), N > 0, P = lu_hors_de_la_branche_lexicale ), Pb4a),
        findall(P, ( cl_occ(Atome, Si-Sinon, N2), N2 > 0, P = atome_lu_hors_de_la_branche_alors ), Pb4b),
        cl_occ(Lien, Corps, NL), findall(P, ( NL =\= 1, P = lien_lu_ailleurs_que_par_la_condition ), Pb4c),
        append([Pb2, Pb3, Pb4a, Pb4b, Pb4c], Pb234)
    ;   Pb234 = [forme_inattendue(si_alors_sinon)]
    ),
    cl_buts(Corps, Bs), cl_appels_permis(Permis),
    findall(appel_non_permis(PI), ( member(B, Bs), callable(B), \+ B = (_ = _), functor(B, N, A), PI = N/A, \+ memberchk(PI, Permis) ), Pb5),
    findall(P, ( member(B, Bs), nonvar(B), B = (_ = _), \+ ( B = (X = r(_, _)) ; B = (_ = r(_, _)) ), P = egalite_inattendue ), Pb5b),
    append([Pb1, Pb234, Pb5, Pb5b], Pbs).

cl_clause_de_rang(Clause) :-
    findall((cle_candidat(rang_traduction_cumule, A, B, C) :- Corps),
            clause(preference:cle_candidat(rang_traduction_cumule, A, B, C), Corps), [(Tete :- Corps0)]),
    cl_sans_module(Corps0, Corps1), Clause = (Tete :- Corps1).
cl_sans_module(G, G1) :- ( nonvar(G), G = _:G0 -> cl_sans_module(G0, G1) ; G1 = G ).

% une clause de modèle (le texte de la clause de production, sans le détail) et ses mutations
cl_modele("cle_candidat(rang_traduction_cumule, Ctx, candidat(Atome, appui(_, _, _, Lien), _, _), Cle) :-
              contexte_langues(Ctx, LT), index_prepare_ou_erreur(rang_traduction_cumule),
              (   lien_lexical(Lien, W, S0)
              ->  categorie_de_l_atome(Atome, Cat), ( rang_du_sens(LT, Cat, W, S0, R) -> Cle = r(0, R) ; Cle = r(1, 0) )
              ;   Cle = r(0, 0) )").
cl_mutant(sinon_non_constant, "cle_candidat(rang_traduction_cumule, Ctx, candidat(Atome, appui(_, _, _, Lien), _, _), Cle) :-
              contexte_langues(Ctx, LT), index_prepare_ou_erreur(rang_traduction_cumule),
              (   lien_lexical(Lien, W, S0)
              ->  categorie_de_l_atome(Atome, Cat), ( rang_du_sens(LT, Cat, W, S0, R) -> Cle = r(0, R) ; Cle = r(1, 0) )
              ;   Cle = r(1, 0) )").
cl_mutant(lit_l_occurrence, "cle_candidat(rang_traduction_cumule, Ctx, candidat(Atome, appui(O, _, _, Lien), _, _), Cle) :-
              contexte_langues(Ctx, LT), index_prepare_ou_erreur(rang_traduction_cumule),
              (   lien_lexical(Lien, W, S0)
              ->  categorie_de_l_atome(Atome, Cat), ( rang_du_sens(LT, Cat, W, S0, R) -> Cle = r(0, R) ; Cle = r(1, 0) )
              ;   Cle = r(0, 0), O = O )").
cl_mutant(lit_les_hypotheses, "cle_candidat(rang_traduction_cumule, Ctx, candidat(Atome, appui(_, _, _, Lien), Hs, _), Cle) :-
              contexte_langues(Ctx, LT), index_prepare_ou_erreur(rang_traduction_cumule),
              (   lien_lexical(Lien, W, S0)
              ->  categorie_de_l_atome(Atome, Cat), ( rang_du_sens(LT, Cat, W, S0, R) -> Cle = r(0, R) ; Cle = r(1, 0) )
              ;   Hs = [], Cle = r(0, 0) )").
cl_mutant(lit_l_atome_hors_de_la_branche, "cle_candidat(rang_traduction_cumule, Ctx, candidat(Atome, appui(_, _, _, Lien), _, _), Cle) :-
              contexte_langues(Ctx, LT), index_prepare_ou_erreur(rang_traduction_cumule),
              (   lien_lexical(Lien, W, S0)
              ->  categorie_de_l_atome(Atome, Cat), ( rang_du_sens(LT, Cat, W, S0, R) -> Cle = r(0, R) ; Cle = r(1, 0) )
              ;   categorie_de_l_atome(Atome, _), Cle = r(0, 0) )").
cl_mutant(lit_le_lien_autrement, "cle_candidat(rang_traduction_cumule, Ctx, candidat(Atome, appui(_, _, _, Lien), _, _), Cle) :-
              contexte_langues(Ctx, LT), index_prepare_ou_erreur(rang_traduction_cumule),
              (   lien_lexical(Lien, W, S0)
              ->  categorie_de_l_atome(Atome, Cat), ( rang_du_sens(LT, Cat, W, S0, R) -> Cle = r(0, R) ; Cle = r(1, 0) )
              ;   Lien = designation_par_cle(_), Cle = r(0, 0) )").
cl_mutant(appelle_un_autre_predicat, "cle_candidat(rang_traduction_cumule, Ctx, candidat(Atome, appui(_, _, _, Lien), _, _), Cle) :-
              contexte_langues(Ctx, LT), index_prepare_ou_erreur(rang_traduction_cumule), lire_la_disponibilite(Cle),
              (   lien_lexical(Lien, W, S0)
              ->  categorie_de_l_atome(Atome, Cat), ( rang_du_sens(LT, Cat, W, S0, R) -> Cle = r(0, R) ; Cle = r(1, 0) )
              ;   Cle = r(0, 0) )").
cl_mutant(condition_plus_large, "cle_candidat(rang_traduction_cumule, Ctx, candidat(Atome, appui(_, _, _, Lien), _, _), Cle) :-
              contexte_langues(Ctx, LT), index_prepare_ou_erreur(rang_traduction_cumule),
              (   lien_lexical(Lien, W, S0) ; Lien = designation_par_cle(_), W = w, S0 = sa
              ->  categorie_de_l_atome(Atome, Cat), ( rang_du_sens(LT, Cat, W, S0, R) -> Cle = r(0, R) ; Cle = r(1, 0) )
              ;   Cle = r(0, 0) )").

cl_clause_du_texte(Texte, Clause) :- term_string(Clause, Texte).


:- begin_tests(cl_g3, [setup((cl_enregistrer, cl_index(sb_sa), cl_donnees)), cleanup(cl_retirer)]).

test(les_politiques_de_production_sont_les_deux_attendues) :-
    cl_production(Ps), msort(Ps, Tri), assertion(Tri == [historique, rang_traduction_cumule]).
% la clé de chaque politique de production est constante sur des candidats d'atomes nom générés ; rang_traduction_cumule : r(0, 0) (§ 7.2 :
% un lien non lexical a pour clé r(0, 0)) ; historique : sa clé constante
test(cle_constante_sur_des_candidats_de_nom_generes) :-
    cl_graine(G0), S is G0 + 31, set_random(seed(S)),
    findall(C, ( between(1, 400, _), cl_candidat_nom(C) ), Cs),
    cl_production(Ps), Ps \== [],
    forall(member(Pol, Ps),
           (   cl_cles_sur(Pol, en-en, Cs, Cles),
               (   Pol == rang_traduction_cumule -> assertion(Cles == [r(0, 0)]) ; assertion(Cles = [_]) ) )).
% sous toutes les langues du contexte (la clé lexicale dépend de la langue du texte, jamais celle d'un nom)
test(cle_constante_sur_des_candidats_de_nom_sous_toute_langue) :-
    cl_graine(G0), S is G0 + 37, set_random(seed(S)),
    findall(C, ( between(1, 120, _), cl_candidat_nom(C) ), Cs),
    forall(member(LT-LQ, [en-en, fr-en, fr-fr, en-fr]),
           (   cl_cles_sur(rang_traduction_cumule, LT-LQ, Cs, Cles), assertion(Cles == [r(0, 0)]) )).
% le contrôle négatif : des candidats lexicaux (couverture) ont, eux, des clés qui varient (rangs de l'index sb 1, sa 2, sc sans rang) ; le
% contrôle de constance voit donc une clé qui n'est pas r(0, 0) dès qu'un candidat lexical est mêlé aux candidats de nom
test(controle_negatif_des_candidats_lexicaux_ont_une_cle_qui_varie) :-
    Lex = [candidat(type(v(x), t1), appui(e1, e1, p_1, couverture(w, sb, [])), [], 0),
           candidat(type(v(x), t1), appui(e1, e1, p_1, couverture(w, sa, [])), [], 0),
           candidat(type(v(x), t1), appui(e1, e1, p_1, couverture(w, sc, [])), [], 0)],
    cl_cles_sur(rang_traduction_cumule, en-en, Lex, Cles), assertion(Cles == [r(0, 1), r(0, 2), r(1, 0)]),
    cl_graine(G0), S is G0 + 41, set_random(seed(S)),
    findall(C, ( between(1, 20, _), cl_candidat_nom(C) ), Ns), append(Ns, Lex, Mixte),
    cl_cles_sur(rang_traduction_cumule, en-en, Mixte, Cles2), assertion(Cles2 \== [r(0, 0)]), assertion(length(Cles2, 4)),
    % un lien de nom sur un atome lexical reste r(0, 0) : la clé ne dépend que du lien
    Nom = candidat(type(v(x), t1), appui(e1, e1, p_1, designation_par_cle('AAA')), [], 0),
    cl_cles_sur(rang_traduction_cumule, en-en, [Nom], Cles3), assertion(Cles3 == [r(0, 0)]).
% les candidats RÉELS du moteur : tout atome nom n'a que des liens de nom, aucun autre atome n'en a ; la clé de production est constante
% sur les candidats de nom
test(cle_constante_sur_les_candidats_reels_du_moteur_et_liens_par_sorte_d_atome) :-
    cl_cas_g3(Cas), cl_production(Ps),
    findall(Src-Id-Pb, ( member(c(Src, Id, K, G, Q, LQ), Cas),
                         catch(cl_candidats_reels(K, G, Q, LQ, Cands), E, ( Cands = [], Pb0 = exception(E) ) ),
                         (   nonvar(Pb0) -> Pb = Pb0
                         ;   member(C, Cands), cl_pb_lien(Src, Id, C, Pb) ) ), PbsL),
    cl_pbs(g3_liens_par_sorte_d_atome, PbsL),
    findall(c(LT, LQ, nom(R, Ks), Ap, Hs, L),
            ( member(c(_, _, K, G, Q, LQ), Cas), catch(cl_candidats_reels(K, G, Q, LQ, Cands), _, fail),
              member(cand(LT, LQ, nom(R, Ks), Ap, Hs, L), Cands) ), Noms),
    length(Noms, N), cl_nb_cas(Cas, NC),
    format(user_error, "MESURE (preference_classe) G3 : ~w candidats d'atomes nom réels contrôlés, sur ~w cas~n", [N, NC]),
    assertion(N >= 20),
    forall(member(Pol, Ps),
           (   findall(Cle, ( member(c(LT, LQ, At, Ap, Hs, L), Noms), cl_une_cle(Pol, LT, LQ, candidat(At, Ap, Hs, L), Cle) ), Cles0),
               sort(Cles0, Cles),
               (   Pol == rang_traduction_cumule -> assertion(Cles == [r(0, 0)]) ; assertion(Cles = [_]) ) )).
cl_nb_cas(Cas, N) :- length(Cas, N).
% le contrôle négatif du contrôle de liens : un candidat réel dont on remplace le lien de nom par un lien lexical est signalé
test(controle_negatif_le_controle_de_liens_voit_un_lien_lexical_sur_un_nom) :-
    C1 = cand(en, en, nom(e1, ['AAA']), appui(n1, e1, p_1, couverture(w, sa, [])), [], 0),
    cl_pb_lien(s, 1, C1, Pb1), assertion(Pb1 = lien_non_nom_sur_un_atome_nom(_, _, _, _)),
    C2 = cand(en, en, type(e1, t1), appui(e1, e1, p_1, designation_par_cle('AAA')), [], 0),
    cl_pb_lien(s, 1, C2, Pb2), assertion(Pb2 = lien_de_nom_sur_un_autre_atome(_, _, _, _)),
    C3 = cand(en, en, nom(e1, ['AAA']), appui(n1, e1, p_1, designation_par_cle('AAA')), [], 0),
    assertion(\+ cl_pb_lien(s, 1, C3, _)).

test(statique_la_cle_de_rang_ne_depend_que_de_lien_lexical, [true(Pbs == [])]) :-
    cl_clause_de_rang(Clause), cl_statique(Clause, Pbs).
test(statique_le_modele_est_accepte_et_les_mutations_sont_vues) :-
    cl_modele(T0), cl_clause_du_texte(T0, C0), cl_statique(C0, P0), assertion(P0 == []),
    forall(cl_mutant(Nom, T), ( cl_clause_du_texte(T, C), cl_statique(C, Pbs), ( Pbs \== [] -> true ; format(user_error, "mutation non vue : ~w~n", [Nom]), fail ) )).
% lien_lexical/3 : exactement deux clauses (couverture/3, chemin/2) sans corps ; aucun lien de nom n'est lexical
test(statique_lien_lexical_est_couverture_et_chemin_seulement) :-
    findall(N/A, ( clause(preference:lien_lexical(L, _, _), Corps), assertion(Corps == true), functor(L, N, A) ), Fs),
    assertion(Fs == [couverture/3, chemin/2]),
    forall(member(Lien, [designation('AAA', i1, [[i1]]), designation_chaine('AAA', [i1]), designation_par_cle('AAA'), egal]),
           assertion(\+ preference:lien_lexical(Lien, _, _))).

:- end_tests(cl_g3).
