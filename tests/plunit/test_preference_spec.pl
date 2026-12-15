:- encoding(utf8).
/*  La politique de préférence entre preuves admissibles (NOYAU 0.4) : les tests T1 à T11 du plan de tests (§ 8 de
    docs/POLITIQUE_PREFERENCE.md), écrits d'après ce document seul (§ 4 l'interface, § 6 les garanties et propositions,
    § 7 les politiques, § 8 le plan, § 12 les arbitrages), par un autre agent que l'implémenteur.

    Les valeurs attendues viennent du document : les propositions 1 à 3 et 5 (statuts, projection, budget), le constat 1
    et le tableau du § 1.1 (kA/kB : 3 contre 2 hypothèses), la clé du § 7.2 (r(0, R), r(1, 0)), les conventions du § 7.5
    (sens sans rang, égalités), la proposition 6 (cumul), le contrat de cle_candidat/4 (§ 4.1) et les erreurs de T8.
    Aucune ne vient d'une sortie du moteur.

    Ce qui est couvert, par groupe plunit :
      pf_outils          les outils de ce fichier eux-mêmes (clé inversée, contrôle négatif du comparateur)
      pf_registre        politique/3, le défaut, un nom inconnu (options_invalides), preparer_politique/3 (§ 4.1, § 4.3, § 5)
      pf_cle_rang        la clé de rang_traduction_cumule, valeur par valeur (§ 7.2, § 7.3, § 7.5)
      pf_t1_baseline     T1 : historique (défaut ou explicite) est identique, terme pour terme, à satisfaction.pl de main (6c9eadb)
      pf_t2_t3           T2, T3 : mêmes statuts, mêmes substitutions certifiées et même classe, sous toute politique (rang,
                         clé inversée, clés hachées à graines fixées, clé constante) ; constante = historique exactement
                         (les T3 de ce groupe sont des RÉGRESSIONS sur les jeux cas72, gen, toy : ces politiques adverses varient
                         aussi sur les candidats d'atomes nom, ce qui peut changer la classe (proposition 2 bis de la note formelle) ;
                         la garantie sur la classe est testée dans test_preference_classe.pl : T3a, T3b, G3)
      pf_choix           T9 (le choix est le premier atteignable dans l'ordre (L, clé, H, Appui)), aucun candidat retiré,
                         L en clé primaire, T6 (le vérificateur accepte TOUTES les combinaisons compatibles)
      pf_t7_budget       T7 : proposition 5, la même suite d'appels comptés, sous budget(N) et sans échéance
      pf_t4_t5           T4, T5 : les métamorphiques (permutation des sens, transformation des rangs), kA/kB
      pf_rang            la politique de rang sur des scénarios minimaux (§ 7.3 à 7.6), le cumul local, la proposition 6
      pf_contrat         T8 : erreurs (clé non close, exception, index absent ou périmé), le contrat de cle_candidat/4
      pf_statique        T8 statique : un seul point d'appel, le rang lu seulement par preference.pl
      pf_preuve          rien dans preuve/6 ; le vérificateur exige toujours quatre versions
      pf_mesures         Δ|Hs|, Δ du vecteur des L, témoins changés : enregistrés sur la sortie d'erreur (une mesure, pas un échec)

    Ce que ce fichier ne couvre pas (il demande la commande, UDPipe, la base et le K Iconclass : à porter par
    tests/test_commande_noyau.py et tests/plunit/test_protocole.pl, hors du périmètre de ce fichier) : T1 sur les lignes de la
    commande (600 textes de vertical), T10 sur les sorties de la commande, T11 (versions.preference dans la ligne, le manifeste,
    valider_ligne), l'option --preference de la commande, preference(Nom) dans codage:coder/5.

    Les interfaces SUPPOSÉES (le document ne les écrit pas toutes ; chacune est isolée ici) :
      - le document : preference:politique/3, preference:preparer_politique/3, preference:cle_candidat/4, l'option
        preference(Nom) de satisfaire/5, satisfaire_lot/5 et solutions_classees/5, les erreurs options_invalides,
        politique_cle_non_close(Nom, _), index_perime(Maillons, Texte), l'index BASE/rangs_sens.pl (faits
        rang_sens/6, en-tête index_rangs/5) et son empreinte BASE/rangs_sens.code.empreinte (§ 4, § 5, § 7.7) ;
      - hérité de main (les noms lus en 6c9eadb) : satisfaction:retenus_conjoints/8 (avec Ds, les paires de classes distinctes, pour INC-6),
        candidats_d_atome/5 (rendant Ai-Cs, Cs = [(L-Hs)-(Appui-Atome), ...], § 4.2), inc6_violee/5, compatibles/5, compter/1, oublier_tables/0, preuves_interrompues/1 ;
      - les politiques de test (inverse, hachées, constante, clé non close, exception, qui échoue) sont ajoutées à
        preference:politique/3 et preference:cle_candidat/4 DANS CE FICHIER SEULEMENT (multifile), jamais en production ;
      - l'index de rangs est synthétique, construit ici, signé par empreinte_code:ecrire_empreinte_produit/6 ; son format
        est celui des produits de la base (un fichier module : rangs_sens, exportant rang_sens/6 et index_rangs/5) ;
      - la description rendue par preparer_politique/3 est lue comme un dict (ou une liste Cle=Valeur) : politique,
        version, index (§ 5).

    Génération : graine fixée et déclarée, OEDIPAMAAS_GRAINE_PREFERENCE (entier ; défaut 20261214) ; le nombre de mondes
    jouets et de cas tirés : OEDIPAMAAS_CAS_PREFERENCE (défaut 40). La graine change les cas tirés, les rangs synthétiques
    et les clés hachées. Elle est affichée au début ; un échec la rappelle.  */
:- use_module(donnees_noyau04/t_harnais).
:- use_module(donnees_noyau04/t_gen).
:- use_module('../../oedipamaas/socle/satisfaction').
:- use_module('../../oedipamaas/socle/satisfaction_reference').
:- use_module('../../oedipamaas/socle/verificateur').
:- use_module('../../oedipamaas/socle/requetes', []).
:- use_module('../../oedipamaas/socle/preference', []).
:- use_module('../../oedipamaas/socle/empreinte_code', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(random)).
:- use_module(library(aggregate)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(process)).
:- use_module(library(prolog_wrap)).
:- use_module(library(prolog_xref)).
:- use_module(library(prolog_source)).
:- use_module(library(solution_sequences)).
:- use_module(library(yall)).

:- prolog_load_context(directory, D), asserta(pf_dossier(D)).

:- dynamic pf_cas/6.            % pf_cas(Source, Id, K, G, Q, LQ) : les cas des différentiels
:- dynamic pf_rang/5.           % pf_rang(L, Cat, W, Noeud, Rang) : l'index synthétique (la vérité du test)
:- dynamic pf_absent/4.         % pf_absent(L, Cat, W, Noeud)      : un sens connu sans entrée dans l'index
:- dynamic pf_monde/6.          % pf_monde(I, Variante, K, G, Q, Correspondance)
:- dynamic pf_recette/2.        % pf_recette(I, Recette)
:- dynamic pf_pret/1.
:- dynamic pf_capt/1.
:- dynamic pf_actif/1.
:- dynamic pf_mes/4.            % pf_mes(Politique, Source, Cle, Compte)
:- dynamic pf_instr/0.

% =====================================================================================================================
% Les paramètres
% =====================================================================================================================

pf_graine(G) :- ( getenv('OEDIPAMAAS_GRAINE_PREFERENCE', A), atom_number(A, G0), integer(G0) -> G = G0 ; G = 20261214 ).
pf_nombre(N) :- ( getenv('OEDIPAMAAS_CAS_PREFERENCE', A), atom_number(A, N0), integer(N0), N0 > 0 -> N = N0 ; N = 40 ).
pf_racine(R) :- pf_dossier(D), file_directory_name(D, P), file_directory_name(P, R).

pf_hache_nom(t_hache_1, 1). pf_hache_nom(t_hache_2, 2). pf_hache_nom(t_hache_3, 3). pf_hache_nom(t_hache_4, 4).
pf_hache_nom(t_hache_5, 5). pf_hache_nom(t_hache_6, 6).

% =====================================================================================================================
% Les politiques de test (jamais en production) : le contrat de cle_candidat/4 (§ 4.1)
% =====================================================================================================================

:- multifile preference:politique/3.
:- multifile preference:cle_candidat/4.

preference:politique(t_inverse, 1, aucune).
preference:politique(t_hache_1, 1, aucune).
preference:politique(t_hache_2, 1, aucune).
preference:politique(t_hache_3, 1, aucune).
preference:politique(t_hache_4, 1, aucune).
preference:politique(t_hache_5, 1, aucune).
preference:politique(t_hache_6, 1, aucune).
preference:politique(t_constante, 1, aucune).
preference:politique(t_cle_non_close, 1, aucune).
preference:politique(t_exception, 1, aucune).
preference:politique(t_echoue, 1, aucune).

preference:cle_candidat(t_constante, _, _, c).
preference:cle_candidat(t_inverse, _, candidat(_, Ap, Hs, _), Cle) :- user:pf_inv(ha(Hs, Ap), Cle).
preference:cle_candidat(Nom, _, candidat(_, Ap, Hs, _), Cle) :-
    user:pf_hache_nom(Nom, N), user:pf_graine(G), term_hash(h(G, N, Hs, Ap), Cle).
preference:cle_candidat(t_cle_non_close, _, _, k(_)).
preference:cle_candidat(t_exception, _, _, _) :- throw(pf_exception_de_test).
preference:cle_candidat(t_echoue, _, _, _) :- fail.

% pf_inv(+T, -I) : un terme clos I dont l'ordre standard est l'inverse exact de celui de T (le départage « à l'envers ») :
% compare(O, A, B) et compare(O2, I(A), I(B)) donnent des ordres opposés. Les classes (nombre, chaîne, [], atome, composé)
% sont rangées dans l'ordre standard de CE SWI-Prolog (mesuré à l'exécution, pas supposé) ; les atomes et chaînes par
% leurs codes négatifs terminés par 0 (un préfixe est plus petit : il devient plus grand) ; les composés par arité, nom,
% arguments.
pf_classes_ordre(Ordre) :-
    msort([0-n, ""-s, []-z, a-a, f(x)-c], Tri), pairs_values(Tri, Ordre).
pf_classe(T, C) :-
    (   integer(T) -> C = n ; string(T) -> C = s ; T == [] -> C = z ; atom(T) -> C = a ; compound(T) -> C = c ).
pf_inv(T, k(NC, P)) :-
    pf_classe(T, C), pf_classes_ordre(Ordre), nth1(Idx, Ordre, C), !, NC is -Idx, pf_inv_charge(C, T, P).
pf_inv_charge(n, T, P) :- P is -T.
pf_inv_charge(s, T, P) :- string_codes(T, Cs), pf_codes_neg(Cs, P).
pf_inv_charge(z, _, 0).
pf_inv_charge(a, T, P) :- atom_codes(T, Cs), pf_codes_neg(Cs, P).
pf_inv_charge(c, T, c(NA, PN, PA)) :-
    compound_name_arguments(T, N, As), length(As, A), NA is -A, atom_codes(N, Cs), pf_codes_neg(Cs, PN),
    maplist(pf_inv, As, PA0), append(PA0, [0], PA).
pf_codes_neg(Cs, P) :- maplist([C, N]>>(N is -C), Cs, Ns), append(Ns, [0], P).

% =====================================================================================================================
% L'instrumentation : des enveloppes de satisfaction:retenus_conjoints/8 et satisfaction:compter/1 (aucun fichier modifié)
% =====================================================================================================================

pf_installer :-
    (   pf_instr -> true
    ;   wrap_predicate(satisfaction:retenus_conjoints(K, M, S, As, Hc, Es, Ds, Choix), pf_capture, W1,
                       ( W1, ( user:pf_actif(capture) -> user:pf_noter(K, M, S, As, Hc, Es, Ds, Choix) ; true ) )),
        wrap_predicate(satisfaction:compter(_), pf_compte, W2,
                       ( ( user:pf_actif(compte) -> flag(pf_compter, N0, N0 + 1) ; true ), W2 )),
        assertz(pf_instr)
    ).

% pf_noter : appelé dans le module M vivant, à la sortie de retenus_conjoints/8, pour une solution certifiable
pf_noter(K, M, S, As, Hc, Es, Ds, Choix) :-
    M:langues(LT, LQ), nb_getval(pf_pol, Pol),
    maplist(satisfaction:candidats_d_atome(K, M, S), As, Css),
    pf_ranger_tous(Pol, LT, LQ, Css, Mine),
    pf_atteignables(K, M, Hc, Es, Ds, Mine, 250, All, Trunc),
    (   All = [First|_] -> true ; First = aucun ),
    assertz(pf_capt(capt(Pol, LT, LQ, S, As, Hc, Choix, Css, Mine, First, All, Trunc))).

% toutes les combinaisons atteignables, dans l'ordre lexicographique des listes données : chaque préfixe compatible (INC-1 à
% INC-5, comme choix_conjoint/7), puis, sur la combinaison entière seulement, l'INC-6 (comme retenus_conjoints/8 : INC-6 n'est pas
% monotone, elle n'est pas contrôlée sur les préfixes) ; Ds : les paires de classes distinctes de la sélection
pf_atteignables(K, M, Hc, Es, Ds, Css, Max, All, Trunc) :-
    Max1 is Max + 1,
    findall(C, limit(Max1, pf_combo(K, M, Css, [], Hc, Es, Ds, C)), All0),
    (   length(All0, N), N > Max -> Trunc = oui, length(All, Max), append(All, _, All0) ; Trunc = non, All = All0 ).
% un candidat est (L-Hs)-(Ap-Ai2), Ai2 l'atome de la clé que l'appui soutient : la combinaison retient r(Ai2, Ap, Hs)
pf_combo(K, M, [], Acc, Hc, _, Ds, C) :- reverse(Acc, C), \+ satisfaction:inc6_violee(K, M, C, Hc, Ds).
pf_combo(K, M, [_-Cs|T], Acc, Hc, Es, Ds, C) :-
    member((_-Hs)-(Ap-Ai2), Cs), Acc1 = [r(Ai2, Ap, Hs)|Acc],
    satisfaction:compatibles(K, M, Acc1, Hc, Es),
    pf_combo(K, M, T, Acc1, Hc, Es, Ds, C).

% le rangement attendu par le document : (L, clé, H, Appui-Atome) ; la clé de rang vient de la TABLE de ce fichier (§ 7.2),
% celle des autres politiques de cle_candidat/4 ; historique : aucune clé ; la clé est calculée sur l'atome Ai2 de la clé
% (celui que l'appui soutient), non sur l'atome de la sélection (qui diffère pour nom(R, Ks))
pf_ranger_tous(Pol, LT, LQ, Css, Mine) :- maplist(pf_ranger_un(Pol, LT, LQ), Css, Mine).
pf_ranger_un(Pol, LT, LQ, Ai-Cs, Ai-Cs2) :-
    findall(k(L, Cle, Hs, Ap-Ai2), ( member((L-Hs)-(Ap-Ai2), Cs), pf_cle(Pol, LT, LQ, Ai2, Ap, Hs, L, Cle) ), Ks0),
    msort(Ks0, Ks), findall((L-Hs)-ApAi, member(k(L, _, Hs, ApAi), Ks), Cs2).
pf_cle(Pol, LT, LQ, Ai, Ap, Hs, L, Cle) :-
    (   Pol == historique -> Cle = h
    ;   Pol == rang_traduction_cumule -> pf_cle_rang(LT, Ai, Ap, Cle)
    ;   preference:cle_candidat(Pol, ctx(LT, LQ), candidat(Ai, Ap, Hs, L), Cle)
    ).

% § 7.2 : lexical (couverture ou chemin) : r(0, R) si l'index donne un rang, sinon r(1, 0) ; non lexical : r(0, 0)
pf_cle_rang(LT, Ai, appui(_, _, _, Lien), Cle) :-
    (   pf_lien_lexical(Lien, W, S0)
    ->  pf_cat(Ai, Cat), ( pf_rang(LT, Cat, W, S0, R) -> Cle = r(0, R) ; Cle = r(1, 0) )
    ;   Cle = r(0, 0)
    ).
pf_lien_lexical(couverture(W, S0, _), W, S0).
pf_lien_lexical(chemin(W, [S0|_]), W, S0).
pf_cat(type(_, _), n). pf_cat(genre(_), n). pf_cat(propriete(_, _), a). pf_cat(evenement(_, _), v). pf_cat(relation(_, _, _), r).

% =====================================================================================================================
% Les appels (statut, vue, budget) : les options, la politique courante, l'oubli des tables
% =====================================================================================================================

pf_opts(Pol, LQ, Extra, Opts) :-
    (   Pol == defaut -> O1 = [] ; O1 = [preference(Pol)] ),
    append([[langue_requete(LQ)], O1, Extra], Opts).

pf_run(Pol, K, G, Q, LQ, Extra, Res, Int) :-
    pf_opts(Pol, LQ, Extra, Opts), satisfaction:oublier_tables, nb_setval(pf_pol, Pol),
    satisfaction:satisfaire(K, G, Q, Opts, Res), satisfaction:preuves_interrompues(Int).
pf_run(Pol, K, G, Q, LQ, Res) :- pf_run(Pol, K, G, Q, LQ, [budget(inf)], Res, _).
pf_vue(Pol, K, G, Q, LQ, Vue) :-
    pf_opts(Pol, LQ, [], Opts), satisfaction:oublier_tables, nb_setval(pf_pol, Pol),
    satisfaction:solutions_classees(K, G, Q, Opts, Vue).

% le résultat comparable : pour etablie et etablie_sous_hypotheses, les preuves ne sont comparées que par leur
% projection (substitution, classe) ; les autres éléments ne dépendent pas de la politique et sont comparés tels quels
pf_sig(resultat(St, Els, Cpl), Int, sig(St, Cpl, ElsN, IntN)) :-
    (   memberchk(St, [etablie, etablie_sous_hypotheses]) -> pf_proj_preuves(Els, ElsN) ; ElsN = Els ),
    findall(Id-Sgs, ( member(Id-Ps, Int), pf_proj_preuves(Ps, Sgs) ), IntN).
pf_proj_preuves(Ps, Sgs) :-
    findall(Sg-Cl, ( member(preuve(_, _, _, Sg, _, Hs), Ps), ( Hs == [] -> Cl = vraie ; Cl = sous_hypotheses ) ), Sgs0),
    msort(Sgs0, Sgs).
pf_proj_vue(vue(Cert, C, N, F), proj(Cs, C, N, F)) :-
    findall(S-Sel-Cl, ( member(cert(Cl0, S, Sel), Cert), ( Cl0 == vraie -> Cl = vraie ; Cl = sous_hypotheses ) ), L),
    msort(L, Cs).
pf_preuves(resultat(_, Els, _), Ps) :- include([P]>>( P = preuve(_, _, _, _, _, _) ), Els, Ps).
pf_statut(resultat(St, _, _), St).

% les témoins d'une preuve : le sens S0 de chaque lien lexical, dans l'ordre des justifications
pf_temoins(preuve(_, _, _, _, Js, _), Ts) :-
    findall(S0, ( member(j(_, _, appui(_, _, _, Lien)), Js), pf_lien_lexical(Lien, _, S0) ), Ts).
pf_temoins_combo(Combo, Ts) :- findall(S0, ( member(r(_, appui(_, _, _, Lien), _), Combo), pf_lien_lexical(Lien, _, S0) ), Ts).

% la vérification de chaque preuve rendue
pf_pbs_verif(K, G, Q, LQ, Res, Pbs) :-
    pf_preuves(Res, Ps),
    findall(non_acceptee(V), ( member(P, Ps), verificateur:verifier(K, G, Q, LQ, P, V), V \== accepte ), Pbs).

% =====================================================================================================================
% Les données : les cas du harnais (72), les cas tirés, les mondes jouets, l'index synthétique
% =====================================================================================================================

pf_donnees :-
    (   pf_pret(donnees) -> true
    ;   pf_graine(G0), pf_nombre(N),
        format(user_error, "test_preference_spec : graine ~w (OEDIPAMAAS_GRAINE_PREFERENCE), ~w cas tirés (OEDIPAMAAS_CAS_PREFERENCE)~n", [G0, N]),
        pf_cas_harnais, pf_cas_tires(N), pf_mondes(N), pf_scenarios_donnees, pf_rangs_des_k,
        assertz(pf_pret(donnees))
    ).

pf_cas_harnais :-
    forall(cas_tranche_1(Id),
           ( t_harnais:preparer(Id, K, G, Q, _, LQ, _), assertz(pf_cas(cas72, Id, K, G, Q, LQ)) )).

pf_cas_tires(N) :-
    pf_graine(G0), S is G0 + 7, set_random(seed(S)),
    forall(between(1, N, I),
           (   k_faits_aleatoires(Faits), langues_aleatoires(LT, LQ), texte_aleatoire(LT, Fs, Es),
               requete_aleatoire(LQ, LT, Faits, Es, Q),
               atomic_list_concat([pf_k_gen, I], '_', K), atom_concat(gen_, I, Nom),
               reconstruire_k(K, Nom, complet, Faits), graphe_de(LT, Fs, G),
               assertz(pf_cas(gen, I, K, G, Q, LQ))
           )).

% les rangs synthétiques des vocabulaires des cas du harnais et des cas tirés : de 1 à 3, avec des égalités, et 1/8 d'absents
pf_rangs_des_k :-
    forall(( member(Src, [cas72, gen]), pf_cas(Src, _, K, _, _, _), K:sens(L, C, W, N) ), pf_assigner(L, C, W, N)).
pf_assigner(L, C, W, N) :-
    (   ( pf_rang(L, C, W, N, _) ; pf_absent(L, C, W, N) ) -> true
    ;   pf_graine(G0), term_hash(r(G0, L, C, W, N), H), X is H mod 8,
        (   X =:= 0 -> assertz(pf_absent(L, C, W, N))
        ;   R is 1 + X mod 3, assertz(pf_rang(L, C, W, N, R))
        )
    ).

% --- les mondes jouets (un mot de 2 à 4 sens par entité, 1 ou 2 entités, des arêtes sens -> cible au hasard) --------------
% Recette : rec(I, Mots, Aretes, Atomes), Mots = [mot(K, [s(Sens, Fond, Rang)])], Aretes = [e(Sens, Cible, Fond)],
% Atomes = [a(Var, Cible)]. Les sens sont des sources pures (aucun nœud intermédiaire : § 8.3, T4). Tous les rangs d'un
% mot sont deux à deux distincts (la condition de l'équivariance, T4).

pf_mondes(N) :-
    pf_graine(G0), S is G0 + 13, set_random(seed(S)),
    forall(between(1, N, I),
           (   pf_recette_alea(I, Rec), assertz(pf_recette(I, Rec)),
               pf_instancier(Rec, base),
               pf_variantes(Rec)
           )).

pf_recette_alea(I, rec(I, Mots, Aretes, Atomes)) :-
    random_between(1, 2, NE), numlist(1, NE, Ks),
    findall(mot(K, Ss), ( member(K, Ks), random_between(2, 4, NS), pf_sens_alea(I, K, NS, Ss) ), Mots),
    findall(T, ( member(J, [1, 2, 3]), format(atom(T), 'pfm~w_t~w', [I, J]) ), Ts),
    findall(e(S, T, Fo), ( member(mot(_, Ss), Mots), member(s(S, _, _), Ss), member(T, Ts), random(X), X < 0.45,
                           random(Y), ( Y < 0.65 -> Fo = att ; Fo = prop ) ), Aretes),
    random_between(1, 3, NA),
    findall(a(V, T), ( between(1, NA, _), ( NE =:= 2, random(Z), Z < 0.5 -> V = y ; V = x ), random_member(T, Ts) ), As0),
    sort(As0, Atomes).
pf_sens_alea(I, K, NS, Ss) :-
    numlist(1, NS, Is), random_permutation(Is, Rs),
    findall(s(S, Fo, R), ( nth1(J, Is, J), nth1(J, Rs, R), format(atom(S), 'pfm~w_s~w_~w', [I, K, J]),
                           random(X), ( X < 0.8 -> Fo = att ; Fo = prop ) ), Ss).

% pf_instancier(+Rec, +Variante) : crée K et le graphe de la variante, enregistre le monde et ses rangs.
% Variante : base | pi | f(Nom) | retrait(Sens).  Les noms de mots portent un suffixe qui sépare les entrées de l'index.
pf_instancier(rec(I, Mots, Aretes, Atomes), Variante) :-
    pf_suffixe(Variante, Suf), pf_permutation(Variante, Mots, Perm), pf_rang_fn(Variante, RangFn),
    findall(Mot-MotV, ( member(mot(Kn, _), Mots), pf_mot(I, Kn, Mot), atom_concat(Mot, Suf, MotV) ), MotsC),
    findall(F, ( member(mot(Kn, Ss), Mots), pf_mot(I, Kn, Mot), memberchk(Mot-MotV, MotsC),
                 member(s(S, Fo, _), Ss), memberchk(S-S1, Perm), pf_fait_sens(Fo, MotV, S1, F) ), FSens),
    findall(F, ( member(e(S, T, Fo), Aretes), memberchk(S-S1, Perm), ( Fo == att -> F = att(sous(S1, T)) ; F = prop(sous(S1, T)) ) ), FAr),
    append(FSens, FAr, Faits),
    pf_nom_variante(Variante, NomV), atomic_list_concat([pf_k_toy, I, NomV], '_', K),
    atom_concat(toy_, I, Nom), reconstruire_k(K, Nom, complet, Faits),
    findall(entite(E, MotV, P), ( member(mot(Kn, _), Mots), pf_mot(I, Kn, Mot), memberchk(Mot-MotV, MotsC),
                                  atom_concat(e, Kn, E), atom_concat(p_, Kn, P) ), Es),
    graphe_de(fr, Es, G),
    findall(type(v(V), T), member(a(V, T), Atomes), Ats),
    (   Ats = [A1] -> F1 = A1 ; F1 = et(Ats) ),
    Q = requete(q, F1),
    forall(( member(mot(Kn, Ss), Mots), pf_mot(I, Kn, Mot), memberchk(Mot-MotV, MotsC), member(s(S, _, R0), Ss), memberchk(S-S1, Perm) ),
           (   Variante = retrait(Sans), S == Sans -> true
           ;   call(RangFn, R0, R1), assertz(pf_rang(fr, n, MotV, S1, R1))
           )),
    findall(MotV-Mot, member(Mot-MotV, MotsC), CorrMots),
    findall(S1-S, member(S-S1, Perm), CorrSens),
    append(CorrMots, CorrSens, Corr),
    assertz(pf_monde(I, Variante, K, G, Q, Corr)),
    pf_id_variante(Variante, VId),
    assertz(pf_cas(toy, I-VId, K, G, Q, fr)).

pf_mot(I, K, Mot) :- format(atom(Mot), 'pfm~w_w~w', [I, K]).
pf_fait_sens(att, W, S, att(sens(fr, n, W, S))).
pf_fait_sens(prop, W, S, prop(sens(fr, n, W, S))).
pf_suffixe(base, '').
pf_suffixe(pi, '_p').
pf_suffixe(f(Nom), Suf) :- atom_concat('_f', Nom, Suf).
pf_suffixe(retrait(S), Suf) :- atom_concat('_r_', S, Suf).
pf_nom_variante(base, base). pf_nom_variante(pi, pi). pf_nom_variante(f(N), Nom) :- atom_concat(f_, N, Nom). pf_nom_variante(retrait(_), retrait).
pf_id_variante(base, base). pf_id_variante(pi, pi). pf_id_variante(f(N), f(N)). pf_id_variante(retrait(_), retrait).

% la permutation des sens d'un mot (variante pi) : les noms sont permutés au hasard dans chaque mot ; sinon l'identité
pf_permutation(pi, Mots, Perm) :- !,
    findall(Ps, ( member(mot(_, Ss), Mots), findall(S, member(s(S, _, _), Ss), Ns), random_permutation(Ns, Ms),
                  pairs_keys_values(Ps, Ns, Ms) ), Pss),
    append(Pss, Perm).
pf_permutation(_, Mots, Perm) :-
    findall(S-S, ( member(mot(_, Ss), Mots), member(s(S, _, _), Ss) ), Perm).
% la transformation des rangs : strictement croissante pour f(Nom)
pf_rang_fn(f(affine), [R0, R]>>( R is 3 * R0 + 2 )) :- !.
pf_rang_fn(f(carre), [R0, R]>>( R is R0 * R0 + 5 )) :- !.
pf_rang_fn(_, [R0, R0]>>true).

pf_variantes(Rec) :-
    Rec = rec(_, Mots, _, _),
    pf_instancier(Rec, pi), pf_instancier(Rec, f(affine)), pf_instancier(Rec, f(carre)),
    % le retrait de l'entrée du sens de rang 1 du premier mot
    Mots = [mot(_, Ss)|_], member(s(S1, _, 1), Ss), !,
    pf_instancier(Rec, retrait(S1)).

% --- les scénarios minimaux de la politique de rang (§ 7.3 à 7.6) : leurs mots, K, rangs ---------------------------------
% pf_scenario(Nom, LT, Mot, Faits, Formule, Rangs, TemoinsHistorique, TemoinsRang), Rangs = [Langue-Sens-Rang]
pf_scenario(depart, fr, pfs_depart,
            [att(sens(fr,n,pfs_depart,s1)), att(sens(fr,n,pfs_depart,s2)), att(sens(fr,n,pfs_depart,s3)),
             att(sous(s1,t1)), att(sous(s2,t1))],
            type(v(x), t1), [fr-s1-2, fr-s2-1], [s1], [s2]).
pf_scenario(sans_rang_apres_chemin, fr, pfs_apres,
            [att(sens(fr,n,pfs_apres,s1)), att(sens(fr,n,pfs_apres,s2)), att(sens(fr,n,pfs_apres,s3)), att(sens(fr,n,pfs_apres,s4)),
             att(sous(s1,t1)), att(sous(s2,t1)), att(sous(s3,t1))],
            type(v(x), t1), [fr-s2-5, fr-s3-9], [s1], [s2]).
pf_scenario(sans_rang_apres_couverture, fr, pfs_couv,
            [att(sens(fr,n,pfs_couv,s1)), att(sens(fr,n,pfs_couv,s2)), att(sens(fr,n,pfs_couv,s3)),
             att(sous(s1,t1)), att(sous(s2,t1)), att(sous(s3,t1))],
            type(v(x), t1), [fr-s2-5, fr-s3-9], [s1], [s2]).
pf_scenario(sans_rang_seul, fr, pfs_seul,
            [att(sens(fr,n,pfs_seul,s1)), att(sens(fr,n,pfs_seul,s2)), att(sous(s1,t1))],
            type(v(x), t1), [fr-s2-1], [s1], [s1]).
pf_scenario(le_cout_prime, fr, pfs_cout,
            [att(sens(fr,n,pfs_cout,s1)), att(sens(fr,n,pfs_cout,s2)), att(sens(fr,n,pfs_cout,s3)), att(sous(s1,t1)), prop(sous(s2,t1))],
            type(v(x), t1), [fr-s2-1], [s1], [s1]).
pf_scenario(egalite, fr, pfs_egal,
            [att(sens(fr,n,pfs_egal,s1)), att(sens(fr,n,pfs_egal,s2)), att(sens(fr,n,pfs_egal,s3)), att(sens(fr,n,pfs_egal,s4)),
             att(sous(s1,t1)), att(sous(s2,t1)), att(sous(s3,t1))],
            type(v(x), t1), [fr-s1-2, fr-s2-1, fr-s3-1], [s1], [s2]).
pf_scenario(egalite_totale, fr, pfs_egal2,
            [att(sens(fr,n,pfs_egal2,s1)), att(sens(fr,n,pfs_egal2,s2)), att(sous(s1,t1)), att(sous(s2,t1))],
            type(v(x), t1), [fr-s1-3, fr-s2-3], [s1], [s1]).
pf_scenario(aucun_rang, fr, pfs_aucun,
            [att(sens(fr,n,pfs_aucun,s1)), att(sens(fr,n,pfs_aucun,s2)), att(sous(s1,t1)), att(sous(s2,t1))],
            type(v(x), t1), [], [s1], [s1]).
pf_scenario(rang_numerique, fr, pfs_num,
            [att(sens(fr,n,pfs_num,s1)), att(sens(fr,n,pfs_num,s2)), att(sens(fr,n,pfs_num,s3)), att(sens(fr,n,pfs_num,s4)),
             att(sous(s1,t1)), att(sous(s2,t1)), att(sous(s3,t1))],
            type(v(x), t1), [fr-s1-10, fr-s2-9, fr-s3-2], [s1], [s3]).
pf_scenario(identifiants_a_l_envers, fr, pfs_env,
            [att(sens(fr,n,pfs_env,s1)), att(sens(fr,n,pfs_env,s2)), att(sens(fr,n,pfs_env,s3)), att(sens(fr,n,pfs_env,s4)),
             att(sous(s1,t1)), att(sous(s2,t1)), att(sous(s3,t1))],
            type(v(x), t1), [fr-s3-1, fr-s2-2, fr-s1-3], [s1], [s3]).
pf_scenario(retrait_du_rang_retenu, fr, pfs_retrait,        % « depart » dont l'entrée du sens de rang 1 (s2) est retirée
            [att(sens(fr,n,pfs_retrait,s1)), att(sens(fr,n,pfs_retrait,s2)), att(sens(fr,n,pfs_retrait,s3)),
             att(sous(s1,t1)), att(sous(s2,t1))],
            type(v(x), t1), [fr-s1-2], [s1], [s1]).
pf_scenario(texte_en, en, pfs_lang,
            [att(sens(fr,n,pfs_lang,s1)), att(sens(fr,n,pfs_lang,s2)), att(sens(fr,n,pfs_lang,s3)),
             att(sens(en,n,pfs_lang,s1)), att(sens(en,n,pfs_lang,s2)), att(sens(en,n,pfs_lang,s3)),
             att(sous(s1,t1)), att(sous(s2,t1))],
            type(v(x), t1), [fr-s1-1, fr-s2-2, en-s1-2, en-s2-1], [s1], [s2]).
pf_scenario(texte_fr, fr, pfs_lang,
            [att(sens(fr,n,pfs_lang,s1)), att(sens(fr,n,pfs_lang,s2)), att(sens(fr,n,pfs_lang,s3)),
             att(sens(en,n,pfs_lang,s1)), att(sens(en,n,pfs_lang,s2)), att(sens(en,n,pfs_lang,s3)),
             att(sous(s1,t1)), att(sous(s2,t1))],
            type(v(x), t1), [fr-s1-1, fr-s2-2, en-s1-2, en-s2-1], [s1], [s1]).

pf_scenarios_donnees :-
    forall(( pf_scenario(_, _, Mot, _, _, Rangs, _, _), member(L-S-R, Rangs) ),
           ( pf_rang(L, n, Mot, S, R) -> true ; assertz(pf_rang(L, n, Mot, S, R)) )),
    % la clé du § 7.2, valeur par valeur : un mot de plusieurs catégories et de deux langues
    forall(member(L-C-S-R, [fr-n-s1-3, fr-n-s2-1, fr-a-s1-2, fr-v-s1-5, fr-r-s1-7, en-n-s1-4]),
           assertz(pf_rang(L, C, pfs_cle, S, R))),
    % le contre-exemple kA/kB (§ 1.1) : le mot, ses rangs (s2 avant s1), puis le même sous la permutation s1 <-> s2
    forall(( member(Mot-Rs, [pfk_a21-[s2-1, s1-2], pfk_a12-[s1-1, s2-2], pfk_b12-[s1-1, s2-2], pfk_b21-[s2-1, s1-2],
                             pfk_a_egal-[s1-1, s2-1]]),
             member(S-R, Rs) ),
           assertz(pf_rang(fr, n, Mot, S, R))).

% le contre-exemple kA/kB (§ 1.1, constat 1) : Mot, et la variante (a = kA, b = kB : s1 et s2 échangés)
pf_faits_k(a, Mot, [att(sens(fr,n,Mot,s1)), att(sens(fr,n,Mot,s2)), att(sens(fr,n,Mot,s3)),
                     att(sous(s1,t1)), att(sous(s2,t1)), att(sous(s2,t2)), prop(sous(s1,t2))]).
pf_faits_k(b, Mot, [att(sens(fr,n,Mot,s1)), att(sens(fr,n,Mot,s2)), att(sens(fr,n,Mot,s3)),
                     att(sous(s2,t1)), att(sous(s1,t1)), att(sous(s1,t2)), prop(sous(s2,t2))]).
pf_cas_k(Var, Mot, K, G, Q) :-
    pf_faits_k(Var, Mot, Faits), atomic_list_concat([pf_k_ce, Var, Mot], '_', K),
    reconstruire_k(K, Var, complet, Faits),
    graphe_de(fr, [entite(e1, Mot, p_1)], G), Q = requete(q, et([type(v(x), t1), type(v(x), t2)])).

pf_monter_scenario(Nom, LT, Mot, Faits, Formule, K, G, Q) :-
    atomic_list_concat([pf_k_sc, Nom, LT], '_', K), reconstruire_k(K, Nom, complet, Faits),
    graphe_de(LT, [entite(e1, Mot, p_1)], G), Q = requete(q, Formule).

% =====================================================================================================================
% L'index synthétique, son empreinte, sa préparation (une fois par processus)
% =====================================================================================================================

pf_ecrire_index(Dir, Convention) :-
    directory_file_path(Dir, 'rangs_sens.pl', F),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]), pf_ecrire_index_(S, Convention), close(S)).
pf_ecrire_index_(S, Convention) :-
    format(S, ":- module(rangs_sens, [rang_sens/6, index_rangs/5]).~n:- encoding(utf8).~n", []),
    format(S, "index_rangs(definition(1), parametres([casse(exacte)]), ressources([]), convention_noeuds(~q), couverture([])).~n", [Convention]),
    forall(pf_rang(L, C, W, N, R),
           ( ( L == fr -> B = trad(pf) ; B = lemme ), format(S, "rang_sens(~q, ~q, ~q, ~q, ~q, ~q).~n", [L, C, W, N, R, B]) )).

% signe l'index par l'empreinte du code (comme les produits de la base) : les fichiers sources comptés sont ceux de la politique
pf_signer_index(Dir) :-
    empreinte_code:racine_du_depot(Racine), Rel = 'oedipamaas/socle/preference.pl',
    directory_file_path(Racine, Rel, F), empreinte_code:sha256_fichier(F, Sha),
    empreinte_code:ecrire_empreinte_produit(Dir, rangs_sens, Racine, [Rel-Sha], [], []).

pf_dossier_temp(Dir) :- tmp_file(pf_index, Dir), make_directory_path(Dir).

pf_index_pret :-
    (   pf_pret(index) -> true
    ;   pf_donnees, pf_dossier_temp(Dir), pf_ecrire_index(Dir, wn30_pos_offset), pf_signer_index(Dir),
        preference:preparer_politique(rang_traduction_cumule, Dir, Desc),
        assertz(pf_pret(desc(Desc))), assertz(pf_pret(index))
    ).

% =====================================================================================================================
% Comparaisons communes
% =====================================================================================================================

pf_pbs(Nom, Pbs) :- ( Pbs == [] -> true ; pf_graine(G), format(user_error, "graine ~w~n", [G]), signaler(Nom, Pbs), fail ).

% pour chaque cas des sources, les problèmes d'un prédicat ; une exception est un problème nommé
pf_sur_les_cas(Nom, Sources, Pred) :-
    findall(c(Src, Id, K, G, Q, LQ), ( member(Src, Sources), pf_cas(Src, Id, K, G, Q, LQ) ), Cas),
    Cas \== [],
    findall(Src-Id-Pb, ( member(c(Src, Id, K, G, Q, LQ), Cas),
                         avec_exceptions(call(Pred, c(Src, Id, K, G, Q, LQ), Pbs), Pbs), member(Pb, Pbs) ), Tous),
    pf_graine(Gr), ( Tous == [] -> true ; format(user_error, "graine ~w~n", [Gr]) ),
    signaler(Nom, Tous),
    Tous == [].

% T2 / T3 : un cas, une politique
pf_pbs_diff(Pol, c(Src, _, K, G, Q, LQ), Pbs) :-
    pf_run(historique, K, G, Q, LQ, [budget(inf)], R0, I0), pf_sig(R0, I0, Sig0),
    pf_run(Pol, K, G, Q, LQ, [budget(inf)], R1, I1), pf_sig(R1, I1, Sig1),
    pf_run(Pol, K, G, Q, LQ, [budget(inf)], R1b, _),
    pf_vue(historique, K, G, Q, LQ, V0), pf_proj_vue(V0, Pj0),
    pf_vue(Pol, K, G, Q, LQ, V1), pf_proj_vue(V1, Pj1),
    findall(P, ( Sig0 \== Sig1, P = statut_ou_projection(Sig0, Sig1) ), B1),
    findall(P, ( Pj0 \== Pj1, P = vue_ou_projection(Pj0, Pj1) ), B2),
    pf_pbs_verif(K, G, Q, LQ, R1, B3),
    findall(P, ( R1 \== R1b, P = non_deterministe ), B4),
    findall(P, ( Pol == t_constante, ( R0 \== R1 ; V0 \== V1 ), P = constante_differe_de_historique ), B5),
    pf_enregistrer_mesure(Pol, Src, R0, R1),
    append([B1, B2, B3, B4, B5], Pbs).

% les mesures (T2) : nombre de solutions, hausses et baisses de |Hs|, témoins changés, natures changées ; enregistrées,
% jamais des échecs (proposition 4 : ce ne sont pas des invariants)
pf_enregistrer_mesure(Pol, Src, R0, R1) :-
    pf_preuves(R0, Ps0), pf_preuves(R1, Ps1),
    forall(( member(P0, Ps0), P0 = preuve(_, _, _, S, _, H0), member(P1, Ps1), P1 = preuve(_, _, _, S2, _, H1), S == S2 ),
           (   pf_compter_mes(Pol, Src, solutions),
               length(H0, N0), length(H1, N1), Delta is N1 - N0,
               (   Delta > 0 -> pf_compter_mes(Pol, Src, hausse_hyps) ; Delta < 0 -> pf_compter_mes(Pol, Src, baisse_hyps) ; true ),
               pf_temoins(P0, T0), pf_temoins(P1, T1),
               ( T0 \== T1 -> pf_compter_mes(Pol, Src, temoin_change) ; true ),
               findall(N, member(hyp(N, _), H0), Na0), msort(Na0, Nat0), findall(N, member(hyp(N, _), H1), Na1), msort(Na1, Nat1),
               ( Nat0 \== Nat1 -> pf_compter_mes(Pol, Src, natures_changees) ; true )
           )).
pf_compter_mes(Pol, Src, Cle) :-
    (   retract(pf_mes(Pol, Src, Cle, N0)) -> N is N0 + 1 ; N = 1 ), assertz(pf_mes(Pol, Src, Cle, N)).

% =====================================================================================================================
% pf_outils : ce fichier teste ses propres outils
% =====================================================================================================================

pf_opposes(<, >). pf_opposes(>, <). pf_opposes(=, =).
pf_terme_alea(0, T) :- !, random_member(T, [a, b, 'B', ab, abc, '', 0, 1, -1, 2, [], "s", "ab", ""]).
pf_terme_alea(N, T) :-
    N1 is N - 1, random_between(0, 4, X),
    (   X =:= 0 -> pf_terme_alea(0, T)
    ;   X =:= 1 -> pf_terme_alea(N1, A), T = f(A)
    ;   X =:= 2 -> pf_terme_alea(N1, A), pf_terme_alea(N1, B), T = f(A, B)
    ;   X =:= 3 -> pf_terme_alea(N1, A), pf_terme_alea(N1, B), T = [A, B]
    ;   pf_terme_alea(N1, A), T = g(A)
    ).

:- begin_tests(pf_outils).

test(inverse_renverse_l_ordre_standard) :-
    pf_graine(G), set_random(seed(G)),
    findall(T, ( between(1, 60, _), pf_terme_alea(3, T) ), Ts),
    findall(A-B, ( member(A, Ts), member(B, Ts) ), Paires0), random_permutation(Paires0, Paires1), length(Paires, 600), append(Paires, _, Paires1),
    findall(A-B, ( member(A-B, Paires), compare(O, A, B), pf_inv(A, IA), pf_inv(B, IB), compare(O2, IA, IB), \+ pf_opposes(O, O2) ), Pb),
    assertion(Pb == []).
test(inverse_ordre_des_classes_et_des_prefixes) :-
    pf_inv(a, Ia), pf_inv(ab, Iab), assertion(Iab @< Ia),                  % a @< ab : l'inverse renverse
    pf_inv([], Il), pf_inv([x], Ix), assertion(Ix @< Il),                   % [] @< [x]
    pf_inv(1, I1), pf_inv(2, I2), assertion(I2 @< I1),
    pf_inv(f(a, b), If), pf_inv(f(a, c), Ig), assertion(Ig @< If),
    pf_inv(g(a), Ih), pf_inv(f(a, b), If2), assertion(If2 @< Ih).          % arité d'abord : g/1 @< f/2
test(inverse_est_clos_et_deterministe) :-
    pf_inv(ha([hyp(a, b)], appui(e1, e1, p_1, chemin(w, [s1, t1]))), I), assertion(ground(I)),
    pf_inv(ha([hyp(a, b)], appui(e1, e1, p_1, chemin(w, [s1, t1]))), I2), assertion(I == I2).
% le comparateur de projections a une sensibilité : une projection altérée est vue
test(controle_negatif_du_comparateur) :-
    Res = resultat(etablie, [preuve(q, [], figuration, [v(x)-e1], [], [])], complet),
    Res2 = resultat(etablie_sous_hypotheses, [preuve(q, [], figuration, [v(x)-e1], [], [hyp(lecture_sens, sens_suppose(e1, w, t))])], complet),
    pf_sig(Res, [], S1), pf_sig(Res2, [], S2), assertion(S1 \== S2),
    Res3 = resultat(etablie, [preuve(q, [], figuration, [v(x)-e2], [], [])], complet),
    pf_sig(Res3, [], S3), assertion(S1 \== S3),
    % deux preuves de témoins différents mais de même classe et même substitution : la projection les confond
    Res4 = resultat(etablie_sous_hypotheses, [preuve(q, [], figuration, [v(x)-e1], [j([1], a, appui(e1, e1, p_1, chemin(w, [s2, t])))], [hyp(lecture_sens, sens_suppose(e1, w, t))])], complet),
    pf_sig(Res2, [], S2b), pf_sig(Res4, [], S4), assertion(S2b == S4).
test(le_hachage_depend_de_la_graine_du_nom) :-
    C = candidat(type(e1, t), appui(e1, e1, p_1, chemin(w, [s1, t])), [], 0),
    preference:cle_candidat(t_hache_1, ctx(fr, fr), C, K1), preference:cle_candidat(t_hache_2, ctx(fr, fr), C, K2),
    preference:cle_candidat(t_hache_1, ctx(fr, fr), C, K1b),
    assertion(integer(K1)), assertion(K1 == K1b), assertion(K1 \== K2).

:- end_tests(pf_outils).

% =====================================================================================================================
% pf_registre : politique/3, le défaut, un nom inconnu, preparer_politique/3 (§ 4.1, § 4.3, § 5)
% =====================================================================================================================

% l'index est chargé quand le module rangs_sens a un fichier (le module peut exister, sans fichier, par une référence qualifiée)
pf_index_charge :- current_module(rangs_sens), module_property(rangs_sens, file(_)).
pf_champ(D, Cle, V) :- is_dict(D), !, get_dict(Cle, D, V).
pf_champ(L, Cle, V) :- is_list(L), ( member(Cle=V, L) ; member(Cle-V, L) ; member(T, L), compound(T), T =.. [Cle, V] ), !.
pf_texte(T, S) :- text_to_string(T, S0), S0 == S.

:- begin_tests(pf_registre).

% historique n'a ni index, ni données : il ne charge ni ne lit rien (§ 7.1). Ce test passe en premier, avant toute préparation
% de l'index : le module de l'index n'existe pas dans le processus
test(historique_ne_charge_aucun_index) :-
    pf_donnees, pf_cas_k(a, pfk_hist, K, G, Q),
    assertion(\+ pf_index_charge),
    pf_run(historique, K, G, Q, fr, resultat(St, _, _)), assertion(St == etablie_sous_hypotheses),
    pf_run(defaut, K, G, Q, fr, resultat(St2, _, _)), assertion(St2 == etablie_sous_hypotheses),
    assertion(\+ pf_index_charge),
    preference:preparer_politique(historique, '/chemin/qui/n/existe/pas', Desc), assertion(nonvar(Desc)),
    assertion(\+ pf_index_charge).
test(le_registre_du_document) :-
    assertion(preference:politique(historique, 1, aucune)),
    assertion(preference:politique(rang_traduction_cumule, 1, index(rangs_sens))).
test(description_de_historique) :-
    preference:preparer_politique(historique, '/chemin/qui/n/existe/pas', Desc),
    pf_champ(Desc, politique, P), pf_champ(Desc, version, V), pf_champ(Desc, index, I),
    assertion(pf_texte(P, "historique")), assertion(V == 1), assertion(I == null).
test(description_de_rang) :-
    pf_index_pret, pf_pret(desc(Desc)),
    pf_champ(Desc, politique, P), pf_champ(Desc, version, V), pf_champ(Desc, index, I),
    assertion(pf_texte(P, "rang_traduction_cumule")), assertion(V == 1), assertion(I \== null),
    assertion(pf_champ(I, fichier, _)), assertion(pf_champ(I, sha256, _)), assertion(pf_champ(I, definition, 1)),
    assertion(pf_champ(I, parametres, _)), assertion(pf_champ(I, ressources, _)).
test(le_defaut_est_historique) :-
    pf_donnees,
    findall(Id, ( member(Id, [c01_lionne_exhaustive, c05_lion_francais_complet, c04_lion_anglais_polyseme]),
                  pf_cas(cas72, Id, K, G, Q, LQ),
                  pf_run(defaut, K, G, Q, LQ, [budget(inf)], R0, I0), pf_run(historique, K, G, Q, LQ, [budget(inf)], R1, I1),
                  \+ ( R0 == R1, I0 == I1 ) ), Pbs),
    assertion(Pbs == []).
test(nom_de_politique_inconnu_satisfaire, [throws(error(options_invalides(_), _))]) :-
    pf_donnees, pf_cas_k(a, pfk_inconnu, K, G, Q),
    satisfaction:satisfaire(K, G, Q, [langue_requete(fr), preference(politique_qui_n_existe_pas)], _).
test(nom_de_politique_inconnu_lot, [throws(error(options_invalides(_), _))]) :-
    pf_donnees, pf_cas_k(a, pfk_inconnu, K, G, Q),
    satisfaction:satisfaire_lot(K, G, [Q], [langue_requete(fr), preference(politique_qui_n_existe_pas)], _).
test(nom_de_politique_inconnu_vue, [throws(error(options_invalides(_), _))]) :-
    pf_donnees, pf_cas_k(a, pfk_inconnu, K, G, Q),
    satisfaction:solutions_classees(K, G, Q, [langue_requete(fr), preference(politique_qui_n_existe_pas)], _).
test(nom_de_politique_pas_un_atome, [throws(error(options_invalides(_), _))]) :-
    pf_donnees, pf_cas_k(a, pfk_inconnu, K, G, Q),
    satisfaction:satisfaire(K, G, Q, [langue_requete(fr), preference(42)], _).
test(nom_de_politique_non_instancie, [throws(error(options_invalides(_), _))]) :-
    pf_donnees, pf_cas_k(a, pfk_inconnu, K, G, Q),
    satisfaction:satisfaire(K, G, Q, [langue_requete(fr), preference(_)], _).
test(nom_en_majuscules_n_est_pas_historique, [throws(error(options_invalides(_), _))]) :-
    pf_donnees, pf_cas_k(a, pfk_inconnu, K, G, Q),
    satisfaction:satisfaire(K, G, Q, [langue_requete(fr), preference('Historique')], _).
% pas de repli : un nom inconnu ne rend jamais un résultat
test(nom_inconnu_ne_rend_aucun_resultat) :-
    pf_donnees, pf_cas_k(a, pfk_inconnu, K, G, Q),
    catch(( satisfaction:satisfaire(K, G, Q, [langue_requete(fr), preference(inconnue)], R), Res = rendu(R) ), error(options_invalides(_), _), Res = erreur),
    assertion(Res == erreur).
% l'option est acceptée par les trois points d'entrée, pour les politiques enregistrées
test(l_option_est_acceptee_par_les_trois_entrees) :-
    pf_donnees, pf_cas_k(a, pfk_option, K, G, Q),
    forall(member(Pol, [historique, t_constante, t_inverse]),
           (   satisfaction:satisfaire(K, G, Q, [langue_requete(fr), preference(Pol)], resultat(S1, _, _)),
               satisfaction:satisfaire_lot(K, G, [Q], [langue_requete(fr), preference(Pol)], [q-resultat(S2, _, _)]),
               satisfaction:solutions_classees(K, G, Q, [langue_requete(fr), preference(Pol)], vue(C, _, _, _)),
               assertion(S1 == etablie_sous_hypotheses), assertion(S2 == etablie_sous_hypotheses), assertion(C = [_])
           )).
test(le_lot_rend_les_resultats_des_requetes_seules) :-
    pf_donnees, pf_cas_k(a, pfk_lot, K, G, Q),
    forall(member(Pol, [historique, t_inverse, t_hache_3]),
           (   pf_run(Pol, K, G, Q, fr, [budget(inf)], R1, _),
               satisfaction:oublier_tables,
               satisfaction:satisfaire_lot(K, G, [Q, Q], [langue_requete(fr), preference(Pol), budget(inf)], [q-RA, q-RB]),
               assertion(R1 == RA), assertion(R1 == RB)
           )).

:- end_tests(pf_registre).

% =====================================================================================================================
% pf_cle_rang : la clé de rang_traduction_cumule, valeur par valeur (§ 7.2, § 7.3, § 7.5)
% =====================================================================================================================

pf_c(Lien, Hs, L, candidat(type(e1, t1), appui(e1, e1, p_1, Lien), Hs, L)).
pf_cle_r(Ctx, C, K) :- preference:cle_candidat(rang_traduction_cumule, Ctx, C, K).

:- begin_tests(pf_cle_rang, [setup(pf_index_pret)]).

test(chemin_range) :- pf_c(chemin(pfs_cle, [s1, t1]), [], 0, C), pf_cle_r(ctx(fr, fr), C, K), assertion(K == r(0, 3)).
test(chemin_range_autre_sens) :- pf_c(chemin(pfs_cle, [s2, t1]), [], 0, C), pf_cle_r(ctx(fr, fr), C, K), assertion(K == r(0, 1)).
test(couverture_rangee_comme_un_chemin) :-
    pf_c(couverture(pfs_cle, s2, [[s2, t1], [s1, t1]]), [], 0, C), pf_cle_r(ctx(fr, fr), C, K), assertion(K == r(0, 1)).
test(sens_sans_entree_est_r_1_0) :- pf_c(chemin(pfs_cle, [s9, t1]), [], 0, C), pf_cle_r(ctx(fr, fr), C, K), assertion(K == r(1, 0)).
test(mot_sans_entree_est_r_1_0) :- pf_c(chemin(pfs_mot_inconnu, [s1, t1]), [], 0, C), pf_cle_r(ctx(fr, fr), C, K), assertion(K == r(1, 0)).
test(couverture_sans_entree_est_r_1_0) :-
    pf_c(couverture(pfs_cle, s9, [[s9, t1]]), [], 0, C), pf_cle_r(ctx(fr, fr), C, K), assertion(K == r(1, 0)).
test(langue_du_texte_pas_celle_de_la_requete) :-
    % le rang est celui de la langue du TEXTE (LT) : (en, n, pfs_cle, s1) = 4 ; (fr, ...) = 3
    pf_c(chemin(pfs_cle, [s1, t1]), [], 0, C),
    pf_cle_r(ctx(en, fr), C, K1), assertion(K1 == r(0, 4)),
    pf_cle_r(ctx(fr, en), C, K2), assertion(K2 == r(0, 3)).
test(langue_sans_entree_ne_donne_aucun_rang) :-
    pf_c(chemin(pfs_cle, [s2, t1]), [], 0, C), pf_cle_r(ctx(de, de), C, K), assertion(K == r(1, 0)).
test(categorie_de_l_atome) :-
    L = chemin(pfs_cle, [s1, t1]), Ap = appui(e1, e1, p_1, L),
    pf_cle_r(ctx(fr, fr), candidat(propriete(e1, t1), Ap, [], 0), Ka), assertion(Ka == r(0, 2)),
    pf_cle_r(ctx(fr, fr), candidat(evenement(e1, t1), Ap, [], 0), Kv), assertion(Kv == r(0, 5)),
    pf_cle_r(ctx(fr, fr), candidat(relation(e1, t1, e2), Ap, [], 0), Kr), assertion(Kr == r(0, 7)),
    pf_cle_r(ctx(fr, fr), candidat(genre(t1), Ap, [], 0), Kn), assertion(Kn == r(0, 3)).
test(lien_non_lexical_est_r_0_0) :-
    forall(member(Lien, [cle(c_x), alias(c_x, c_y), egal]),
           (   pf_cle_r(ctx(fr, fr), candidat(nom(e1, [c_x]), appui(e1, e1, p_1, Lien), [], 0), K), assertion(K == r(0, 0)) )).
test(la_cle_ne_depend_ni_des_hypotheses_ni_de_l) :-
    pf_c(chemin(pfs_cle, [s1, t1]), [], 0, C0),
    pf_c(chemin(pfs_cle, [s1, t1]), [hyp(lecture_sens, sens_suppose(e1, pfs_cle, t1)), hyp(connaissance_non_attestee, connaissance(sous(s1, t1), prov(essai), conditions(toutes, essai)))], 2, C1),
    pf_cle_r(ctx(fr, fr), C0, K0), pf_cle_r(ctx(fr, fr), C1, K1), assertion(K0 == K1).
test(totale_deterministe_close) :-
    forall(( member(S, [s1, s2, s9]), pf_c(chemin(pfs_cle, [S, t1]), [], 0, C) ),
           (   findall(K, pf_cle_r(ctx(fr, fr), C, K), Ks),
               assertion(Ks = [_]), Ks = [K1], assertion(ground(K1)),
               pf_cle_r(ctx(fr, fr), C, K2), assertion(K1 == K2) )).
% l'ordre standard des clés : un rang avant un autre, tout sens rangé avant un sens sans rang (§ 7.5)
test(l_ordre_des_cles_du_rang) :-
    assertion(r(0, 1) @< r(0, 2)), assertion(r(0, 2) @< r(0, 10)), assertion(r(0, 99999) @< r(1, 0)), assertion(r(0, 0) @< r(1, 0)).

:- end_tests(pf_cle_rang).

% =====================================================================================================================
% T1 : historique est identique, terme pour terme, à satisfaction.pl de main (6c9eadb)
% =====================================================================================================================

% le texte de main, rechargé sous un autre nom de module ; rien n'est écrit dans le dépôt
pf_main(satisfaction_main) :-
    (   current_module(satisfaction_main) -> true
    ;   pf_racine(Racine),
        process_create(path(git), ['-C', Racine, show, '6c9eadb:oedipamaas/socle/satisfaction.pl'],
                       [stdout(pipe(Out)), stderr(pipe(Err)), process(Pid)]),
        set_stream(Out, encoding(utf8)), read_string(Out, _, Texte0), close(Out), read_string(Err, _, Msg), close(Err),
        process_wait(Pid, Statut),
        (   Statut == exit(0) -> true ; throw(error(pf_git_show_impossible(Statut, Msg), _)) ),
        directory_file_path(Racine, 'oedipamaas/socle', Socle),
        pf_remplacer_une(Texte0, ":- module(satisfaction, [", ":- module(satisfaction_main, [", Texte1),
        format(string(Req), ":- use_module('~w/requetes').", [Socle]),
        pf_remplacer_une(Texte1, ":- use_module(requetes).", Req, Texte2),
        format(string(Ass), ":- use_module('~w/assertions', [valider/2]).", [Socle]),
        pf_remplacer_une(Texte2, ":- use_module(assertions, [valider/2]).", Ass, Texte3),
        pf_dossier_temp(Dir), directory_file_path(Dir, 'satisfaction_main.pl', Fichier),
        setup_call_cleanup(open(Fichier, write, S, [encoding(utf8)]), write(S, Texte3), close(S)),
        load_files(Fichier, [silent(true), imports([])])
    ).
pf_remplacer_une(Texte, Ancien, Nouveau, Resultat) :-
    sub_string(Texte, Av, _, Ap, Ancien), !,
    sub_string(Texte, 0, Av, _, Avant), sub_string(Texte, _, Ap, 0, Apres),
    string_concat(Avant, Nouveau, T1), string_concat(T1, Apres, Resultat).

pf_t1_cas(Pol, c(_, _, K, G, Q, LQ), Pbs) :-
    satisfaction_main:oublier_tables,
    satisfaction_main:satisfaire(K, G, Q, [langue_requete(LQ), budget(inf)], Rm), satisfaction_main:preuves_interrompues(Im),
    satisfaction_main:oublier_tables,
    satisfaction_main:solutions_classees(K, G, Q, [langue_requete(LQ)], Vm),
    pf_run(Pol, K, G, Q, LQ, [budget(inf)], R, I), pf_vue(Pol, K, G, Q, LQ, V),
    pf_statut(Rm, Sm), pf_statut(R, S),
    findall(P, ( ( Rm \== R, P = resultat_different(Sm, S) ; Im \== I, P = interrompues_differentes ; Vm \== V, P = vue_differente ) ), Pbs).
% les mêmes résultats sous un budget (T1 comprend les interruptions et les preuves avant interruption)
pf_t1_budget(c(_, _, K, G, Q, LQ), Pbs) :-
    findall(B-P, ( member(B, [1, 2, 3, 5, 8, 13, 30]),
                   satisfaction_main:oublier_tables,
                   satisfaction_main:satisfaire(K, G, Q, [langue_requete(LQ), budget(B)], Rm), satisfaction_main:preuves_interrompues(Im),
                   member(Pol, [defaut, historique]),
                   pf_run(Pol, K, G, Q, LQ, [budget(B)], R, I),
                   ( Rm \== R -> P = resultat_different(Pol) ; Im \== I -> P = interrompues_differentes(Pol) ) ), Pbs).
% la vue historique est celle de la référence, avec les hypothèses du témoin retenu (§ 3 : « le moteur doit la reproduire »)
pf_t1_reference(c(_, _, K, G, Q, LQ), Pbs) :-
    satisfaction_reference:vue_reference(K, G, Q, [langue_requete(LQ)], Vr), pf_vue(historique, K, G, Q, LQ, V),
    ( Vr == V -> Pbs = [] ; Pbs = [vue_differente_de_la_reference] ).

:- begin_tests(pf_t1_baseline, [setup(pf_main(_))]).

test(defaut_identique_a_main_72_cas) :- pf_donnees, pf_sur_les_cas(t1_defaut_72, [cas72], pf_t1_cas(defaut)).
test(historique_explicite_identique_a_main_72_cas) :- pf_donnees, pf_sur_les_cas(t1_historique_72, [cas72], pf_t1_cas(historique)).
test(defaut_identique_a_main_cas_tires) :- pf_donnees, pf_sur_les_cas(t1_defaut_gen, [gen], pf_t1_cas(defaut)).
test(historique_explicite_identique_a_main_cas_tires) :- pf_donnees, pf_sur_les_cas(t1_historique_gen, [gen], pf_t1_cas(historique)).
test(historique_identique_a_main_mondes_jouets) :- pf_donnees, pf_sur_les_cas(t1_historique_toy, [toy], pf_t1_cas(historique)).
test(historique_identique_a_main_sous_budget) :- pf_donnees, pf_sur_les_cas(t1_budget, [cas72, toy], pf_t1_budget).
test(lot_historique_identique_a_main) :-
    pf_donnees,
    findall(Id, ( pf_cas(cas72, Id, K, G, Q, LQ), Id @< c10,
                  satisfaction_main:oublier_tables, satisfaction_main:satisfaire_lot(K, G, [Q, Q], [langue_requete(LQ), budget(inf)], Rm),
                  pf_opts(historique, LQ, [budget(inf)], Opts), satisfaction:oublier_tables, satisfaction:satisfaire_lot(K, G, [Q, Q], Opts, R),
                  Rm \== R ), Pbs),
    assertion(Pbs == []).
test(la_vue_historique_est_celle_de_la_reference) :- pf_donnees, pf_sur_les_cas(t1_reference, [cas72, gen, toy], pf_t1_reference).
% le contrôle négatif : main et la copie diffèrent bien d'un moteur à politique inverse (le comparateur voit une différence)
test(sensibilite_t1_une_politique_inverse_differe_de_main) :-
    pf_donnees, pf_cas_k(a, pfk_t1_sens, K, G, Q),
    satisfaction_main:oublier_tables, satisfaction_main:satisfaire(K, G, Q, [langue_requete(fr), budget(inf)], Rm),
    pf_run(t_inverse, K, G, Q, fr, R), assertion(Rm \== R).

:- end_tests(pf_t1_baseline).

% =====================================================================================================================
% T2, T3 : mêmes statuts, mêmes substitutions certifiées et même classe, sous toute politique
% =====================================================================================================================
% Les T3 ci-dessous (clé inversée, clés hachées, clé constante) sont des assertions de RÉGRESSION sur les jeux cas72, gen et toy.
% Elles ne sont pas une conséquence de la proposition 2 de la note formelle (la classe ne dépend que de l'ordre des candidats des
% atomes nom, théorème 1) : t_inverse et t_hache_* varient AUSSI sur les candidats d'atomes nom, et une telle clé peut changer la
% classe (proposition 2 bis) ; ces jeux n'atteignent pas les cas où elle le fait (deux atomes nom couplés par INC-5 étendue ou
% INC-6). t_constante rend l'ordre historique par construction. Les politiques à clé lexicale ou de rôle seulement, les cas sensibles
% et la proposition 2 bis sont dans test_preference_classe.pl (T3a, T3b, G3).

pf_t3_hachees(Src) :-
    forall(member(Pol, [t_hache_1, t_hache_2, t_hache_3, t_hache_4, t_hache_5]),
           pf_sur_les_cas(t3_hachee(Pol, Src), [Src], pf_pbs_diff(Pol))).

:- begin_tests(pf_t2_t3, [setup(pf_index_pret)]).

test(rang_72_cas) :- pf_sur_les_cas(t2_rang_72, [cas72], pf_pbs_diff(rang_traduction_cumule)).
test(rang_cas_tires) :- pf_sur_les_cas(t2_rang_gen, [gen], pf_pbs_diff(rang_traduction_cumule)).
test(rang_mondes_jouets) :- pf_sur_les_cas(t2_rang_toy, [toy], pf_pbs_diff(rang_traduction_cumule)).
test(inverse_72_cas) :- pf_sur_les_cas(t3_inverse_72, [cas72], pf_pbs_diff(t_inverse)).
test(inverse_cas_tires) :- pf_sur_les_cas(t3_inverse_gen, [gen], pf_pbs_diff(t_inverse)).
test(inverse_mondes_jouets) :- pf_sur_les_cas(t3_inverse_toy, [toy], pf_pbs_diff(t_inverse)).
test(constante_72_cas) :- pf_sur_les_cas(t3_constante_72, [cas72], pf_pbs_diff(t_constante)).
test(constante_cas_tires) :- pf_sur_les_cas(t3_constante_gen, [gen], pf_pbs_diff(t_constante)).
test(constante_mondes_jouets) :- pf_sur_les_cas(t3_constante_toy, [toy], pf_pbs_diff(t_constante)).
test(hachees_72_cas) :- pf_t3_hachees(cas72).
test(hachees_cas_tires) :- pf_t3_hachees(gen).
test(hachees_mondes_jouets) :- pf_t3_hachees(toy).

% la sensibilité : sans elle, tout ce qui précède pourrait être vide. Sur un scénario, la politique de rang et la clé
% inversée changent le témoin ; la constante ne le change pas
test(la_politique_agit_sur_un_scenario) :-
    pf_scenario(depart, LT, Mot, Faits, Formule, _, _, _),
    pf_monter_scenario(depart, LT, Mot, Faits, Formule, K, G, Q),
    pf_run(historique, K, G, Q, fr, R0), pf_run(rang_traduction_cumule, K, G, Q, fr, R1),
    pf_run(t_inverse, K, G, Q, fr, R2), pf_run(t_constante, K, G, Q, fr, R3),
    pf_preuves(R0, [P0]), pf_preuves(R1, [P1]), pf_preuves(R2, [P2]), pf_preuves(R3, [P3]),
    pf_temoins(P0, T0), pf_temoins(P1, T1), pf_temoins(P2, T2), pf_temoins(P3, T3),
    assertion(T0 == [s1]), assertion(T1 == [s2]), assertion(T2 == [s2]), assertion(T3 == [s1]).
% le total d'hypothèses peut monter ou descendre (constat 1) : une mesure ; le cas kA le montre (3 sous historique, 2 sous
% la clé inversée)
test(le_total_d_hypotheses_n_est_pas_invariant) :-
    pf_donnees, pf_cas_k(a, pfk_a21, K, G, Q),
    pf_run(historique, K, G, Q, fr, R0), pf_run(rang_traduction_cumule, K, G, Q, fr, R1),
    pf_preuves(R0, [preuve(_, _, _, _, _, H0)]), pf_preuves(R1, [preuve(_, _, _, _, _, H1)]),
    length(H0, N0), length(H1, N1), assertion(N0 == 3), assertion(N1 == 2).

:- end_tests(pf_t2_t3).

% =====================================================================================================================
% T9, aucun candidat retiré, L en clé primaire, T6 : le choix, les candidats, le vérificateur
% =====================================================================================================================

% pf_captures_cas(+Pol, +K, +G, +Q, +LQ, -Captures) : les solutions certifiables, avec leurs candidats et leurs combinaisons
pf_captures_cas(Pol, K, G, Q, LQ, Cs) :-
    pf_installer, retractall(pf_capt(_)), assertz(pf_actif(capture)),
    setup_call_cleanup(true, pf_run(Pol, K, G, Q, LQ, [budget(inf)], _, _), retractall(pf_actif(capture))),
    findall(C, retract(pf_capt(C)), Cs0), sort(Cs0, Cs).

% T9 : le choix rendu est le premier atteignable dans l'ordre (L, clé, H, Appui) ; l'ordre rendu par le noyau est cet ordre ;
% L est la clé primaire
pf_t9_cas(Pol, c(_, _, K, G, Q, LQ), Pbs) :-
    pf_captures_cas(Pol, K, G, Q, LQ, Cs),
    findall(P, ( member(capt(_, _, _, S, _, _, Choix, Css, Mine, First, _, _), Cs),
                 (   Css \== Mine, P = ordre_du_noyau_different_de_l_ordre_du_document(Pol, S)
                 ;   Choix \== First, pf_temoins_combo(Choix, T1), pf_temoins_combo(First, T2), P = choix_different_du_premier_atteignable(Pol, S, T1, T2)
                 ;   member(_-Cands, Css), pf_l_pas_croissant(Cands), P = l_pas_en_cle_primaire(Pol, S)
                 ) ), Pbs).
pf_l_pas_croissant(Cs) :- findall(L, member((L-_)-_, Cs), Ls), msort(Ls, Sorted), Sorted \== Ls.
pf_t9(Pol, Sources) :- pf_donnees, pf_sur_les_cas(t9(Pol), Sources, pf_t9_cas(Pol)).

% aucun candidat retiré, aucun ajouté : la liste ordonnée par la politique est une permutation de la liste historique
pf_memes_candidats(A, B) :-
    maplist([Ai-Cs, Ai-Ms]>>msort(Cs, Ms), A, A1), maplist([Ai-Cs, Ai-Ms]>>msort(Cs, Ms), B, B1), A1 == B1.
pf_candidats_par_solution(Pol, K, G, Q, LQ, Ref) :-
    pf_captures_cas(Pol, K, G, Q, LQ, Cs), findall(S-As-Css, member(capt(_, _, _, S, As, _, _, Css, _, _, _, _), Cs), Ref0), sort(Ref0, Ref).
pf_permutation_cas(Pol, c(_, _, K, G, Q, LQ), Pbs) :-
    pf_candidats_par_solution(historique, K, G, Q, LQ, RefH),
    pf_candidats_par_solution(Pol, K, G, Q, LQ, RefP),
    findall(P, ( member(S-As-CssP, RefP),
                 (   memberchk(S-As-CssH, RefH) -> ( pf_memes_candidats(CssP, CssH) -> fail ; P = candidats_changes(Pol, S) )
                 ;   P = solution_absente_sous_historique(Pol, S) ) ), Pbs1),
    findall(P, ( member(S-As-_, RefH), \+ memberchk(S-As-_, RefP), P = solution_perdue(Pol, S) ), Pbs2),
    append(Pbs1, Pbs2, Pbs).

% T6 : la preuve d'une combinaison compatible : les appuis des atomes remplacés, les hypothèses de la réunion de Hc et de celles des appuis
pf_preuve_de_combinaison(preuve(Id, Vs, Rg, Sg, Js0, _), As, Hc, Combo, preuve(Id, Vs, Rg, Sg, Js, Hs)) :-
    pf_remplacer(Js0, Combo, Js1), sort(Js1, Js),
    findall(H, ( member(r(_, _, Hh), Combo), member(H, Hh) ), Ha), append(Hc, Ha, Hs0), sort(Hs0, Hs),
    length(As, NA), length(Combo, NC), NA == NC.
pf_remplacer([], _, []).
pf_remplacer([j(C, A, Ap)|T], Combo, [J|T2]) :-
    (   requetes:atome(A) -> Combo = [r(_, Ap2, _)|Combo1], J = j(C, A, Ap2), pf_remplacer(T, Combo1, T2)
    ;   J = j(C, A, Ap), pf_remplacer(T, Combo, T2)
    ).
pf_t6_cas(Pol, c(_, _, K, G, Q, LQ), Pbs) :-
    pf_installer, retractall(pf_capt(_)), assertz(pf_actif(capture)),
    setup_call_cleanup(true, pf_run(Pol, K, G, Q, LQ, [budget(inf)], R, _), retractall(pf_actif(capture))),
    findall(C, retract(pf_capt(C)), Cs0), sort(Cs0, Cs),
    pf_preuves(R, Ps),
    findall(P, ( member(P0, Ps), P0 = preuve(_, _, _, Sg, Js0, _), pf_atomes_de_justifications(Js0, As0),
                 member(capt(_, _, _, S, As, Hc, Choix, _, _, _, All, _), Cs), S == Sg, As == As0,
                 pf_prefixe(All, 60, Sous), member(Combo, Sous),
                 pf_preuve_de_combinaison(P0, As, Hc, Combo, Pc),
                 flag(pf_t6_verifiees, N0, N0 + 1), ( Combo \== Choix -> flag(pf_t6_non_rendues, M0, M0 + 1) ; true ),
                 verificateur:verifier(K, G, Q, LQ, Pc, V), V \== accepte,
                 pf_temoins_combo(Combo, Ts), P = rejet_d_une_combinaison_compatible(Pol, S, Ts, V) ), Pbs).
% les atomes d'une preuve, dans l'ordre des justifications (celui de la sélection)
pf_atomes_de_justifications(Js, As) :- findall(A, ( member(j(_, A, _), Js), requetes:atome(A) ), As).
pf_prefixe(L, N, P) :- length(L, M), ( M =< N -> P = L ; length(P, N), append(P, _, L) ).

:- begin_tests(pf_choix, [setup(pf_index_pret)]).

test(t9_choix_rang_72) :- pf_t9(rang_traduction_cumule, [cas72]).
test(t9_choix_rang_gen) :- pf_t9(rang_traduction_cumule, [gen]).
test(t9_choix_rang_toy) :- pf_t9(rang_traduction_cumule, [toy]).
test(t9_choix_inverse) :- pf_t9(t_inverse, [cas72, gen, toy]).
test(t9_choix_hachee) :- forall(member(Pol, [t_hache_1, t_hache_2, t_hache_5]), pf_t9(Pol, [cas72, gen, toy])).
test(t9_choix_constante) :- pf_t9(t_constante, [cas72, gen, toy]).
test(t9_choix_historique) :- pf_t9(historique, [cas72, gen, toy]).
% la sensibilité de T9 : il y a des solutions avec plusieurs candidats, et plusieurs combinaisons atteignables
test(t9_sensibilite_des_candidats_multiples_existent) :-
    pf_donnees,
    findall(Id, ( pf_cas(toy, Id, K, G, Q, LQ), pf_captures_cas(historique, K, G, Q, LQ, Cs),
                  member(capt(_, _, _, _, _, _, _, Css, _, _, All, _), Cs), All = [_, _|_], member(_-[_, _|_], Css) ), Ids),
    assertion(Ids \== []).

test(aucun_candidat_retire_ni_ajoute) :-
    pf_donnees,
    forall(member(Pol, [rang_traduction_cumule, t_inverse, t_hache_1, t_hache_4, t_constante]),
           pf_sur_les_cas(permutation(Pol), [cas72, gen, toy], pf_permutation_cas(Pol))).

% T6 : TOUTES les combinaisons compatibles, pas seulement celle qui est rendue, sont acceptées par le vérificateur
test(t6_toutes_les_combinaisons_72) :-
    pf_donnees, forall(member(Pol, [historique, rang_traduction_cumule, t_inverse]), pf_sur_les_cas(t6(Pol), [cas72], pf_t6_cas(Pol))).
test(t6_toutes_les_combinaisons_gen) :-
    pf_donnees, forall(member(Pol, [historique, rang_traduction_cumule]), pf_sur_les_cas(t6(Pol), [gen], pf_t6_cas(Pol))).
test(t6_toutes_les_combinaisons_toy) :-
    pf_donnees, forall(member(Pol, [historique, rang_traduction_cumule, t_inverse]), pf_sur_les_cas(t6(Pol), [toy], pf_t6_cas(Pol))).
% la sensibilité de T6 : des combinaisons NON rendues par le moteur sont bien construites et vérifiées (sinon T6 se réduirait au contrôle
% de la preuve rendue)
test(t6_sensibilite_des_combinaisons_non_rendues_sont_verifiees) :-
    pf_donnees, flag(pf_t6_verifiees, _, 0), flag(pf_t6_non_rendues, _, 0),
    pf_sur_les_cas(t6_sensibilite, [toy], pf_t6_cas(historique)),
    flag(pf_t6_verifiees, V, V), flag(pf_t6_non_rendues, A, A),
    assertion(V > 0), assertion(A > 0).
% contrôle négatif : deux témoins différents pour une même occurrence (INC-1) donnent une preuve rejetée
test(t6_sensibilite_le_verificateur_rejette_une_combinaison_incompatible) :-
    pf_donnees, pf_cas_k(a, pfk_t6, K, G, Q),
    pf_run(historique, K, G, Q, fr, resultat(_, [preuve(Id, Vs, Rg, Sg, Js, Hs)], _)),
    Js = [j(C1, A1, appui(O, E, P, chemin(W, [_, T1]))), j(C2, A2, appui(O, E, P, chemin(W, [_, T2])))],
    Js2 = [j(C1, A1, appui(O, E, P, chemin(W, [s1, T1]))), j(C2, A2, appui(O, E, P, chemin(W, [s2, T2])))],
    verificateur:verifier(K, G, Q, fr, preuve(Id, Vs, Rg, Sg, Js2, Hs), V), assertion(V \== accepte).
% sur kA, la combinaison NON rendue (s2, s2) est compatible et acceptée (§ 6.4 : « une preuve d'un autre témoin admissible est acceptée »)
test(t6_la_combinaison_non_rendue_de_kA_est_acceptee) :-
    pf_donnees, pf_cas_k(a, pfk_t6b, K, G, Q),
    pf_run(historique, K, G, Q, fr, resultat(_, [preuve(Id, Vs, Rg, Sg, Js, _)], _)),
    Js = [j(C1, A1, appui(O, E, P, chemin(W, [_, T1]))), j(C2, A2, appui(O, E, P, chemin(W, [_, T2])))],
    Js2 = [j(C1, A1, appui(O, E, P, chemin(W, [s2, T1]))), j(C2, A2, appui(O, E, P, chemin(W, [s2, T2])))],
    Hs2 = [hyp(lecture_sens, sens_suppose(e1, W, T1)), hyp(lecture_sens, sens_suppose(e1, W, T2))],
    verificateur:verifier(K, G, Q, fr, preuve(Id, Vs, Rg, Sg, Js2, Hs2), V), assertion(V == accepte).

:- end_tests(pf_choix).

% =====================================================================================================================
% T7 : le budget sans échéance (proposition 5) : la même suite d'appels comptés
% =====================================================================================================================

pf_nombre_appels(Pol, K, G, Q, LQ, Extra, Res, Int, N) :-
    pf_installer, flag(pf_compter, _, 0), assertz(pf_actif(compte)),
    setup_call_cleanup(true, pf_run(Pol, K, G, Q, LQ, Extra, Res, Int), retractall(pf_actif(compte))),
    flag(pf_compter, N, N).

pf_budgets(N, Bs) :-
    findall(B, ( member(B, [1, 2, 3, 4, 5, 6, 8, 10, 13, 16, 20, 25, 32, 40, 50, 64, 80, 100, 128, 200, 300, 500, 800, 1300, 2000]), B =< N ), Bs0),
    findall(B, ( member(D, [-2, -1, 0, 1]), B is N + D, B >= 1 ), Bs1),
    append(Bs0, Bs1, Bs2), sort(Bs2, Bs).

pf_t7_cas(Pol, c(_, _, K, G, Q, LQ), Pbs) :-
    pf_nombre_appels(historique, K, G, Q, LQ, [budget(inf)], _, _, N),
    pf_budgets(N, Bs),
    findall(B-P, ( member(B, Bs),
                   pf_nombre_appels(historique, K, G, Q, LQ, [budget(B)], R0, I0, N0), pf_sig(R0, I0, S0),
                   pf_nombre_appels(Pol, K, G, Q, LQ, [budget(B)], R1, I1, N1), pf_sig(R1, I1, S1),
                   (   N0 \== N1 -> P = appels_comptes_differents(Pol, N0, N1)
                   ;   S0 \== S1 -> P = statut_ou_projection_differents(Pol, S0, S1)
                   ) ), Pbs).

:- begin_tests(pf_t7_budget, [setup(pf_index_pret)]).

test(budget_rang_72) :- pf_donnees, pf_sur_les_cas(t7_rang_72, [cas72], pf_t7_cas(rang_traduction_cumule)).
test(budget_rang_gen) :- pf_donnees, pf_sur_les_cas(t7_rang_gen, [gen], pf_t7_cas(rang_traduction_cumule)).
test(budget_rang_toy) :- pf_donnees, pf_sur_les_cas(t7_rang_toy, [toy], pf_t7_cas(rang_traduction_cumule)).
test(budget_adverses_72) :-
    pf_donnees, forall(member(Pol, [t_inverse, t_hache_1, t_hache_3, t_constante]), pf_sur_les_cas(t7_adverse(Pol), [cas72], pf_t7_cas(Pol))).
test(budget_adverses_gen) :-
    pf_donnees, forall(member(Pol, [t_inverse, t_hache_2, t_hache_5, t_constante]), pf_sur_les_cas(t7_adverse(Pol), [gen], pf_t7_cas(Pol))).
test(budget_adverses_toy) :-
    pf_donnees, forall(member(Pol, [t_inverse, t_hache_2, t_hache_4, t_constante]), pf_sur_les_cas(t7_adverse(Pol), [toy], pf_t7_cas(Pol))).
% le compte est stable : deux appels identiques donnent le même nombre (le compteur ne dépend d'aucun état résiduel)
test(le_compte_est_stable) :-
    pf_donnees, pf_cas(cas72, c05_lion_francais_complet, K, G, Q, LQ),
    pf_nombre_appels(historique, K, G, Q, LQ, [budget(inf)], _, _, N1), pf_nombre_appels(historique, K, G, Q, LQ, [budget(inf)], _, _, N2),
    assertion(N1 == N2), assertion(N1 > 0).
% la sensibilité : un petit budget interrompt réellement (statut incomplet) et un budget suffisant non
test(le_budget_interrompt_et_suffit) :-
    pf_donnees, pf_cas_k(a, pfk_bud, K, G, Q),
    pf_nombre_appels(historique, K, G, Q, fr, [budget(inf)], _, _, N), assertion(N >= 2),
    pf_run(historique, K, G, Q, fr, [budget(1)], resultat(S1, _, C1), _), assertion(S1 == incomplet), assertion(C1 == incomplet),
    pf_run(historique, K, G, Q, fr, [budget(N)], resultat(S2, _, C2), _), assertion(S2 == etablie_sous_hypotheses), assertion(C2 == complet).

:- end_tests(pf_t7_budget).

% =====================================================================================================================
% T4, T5 : les métamorphiques
% =====================================================================================================================

% la forme normale d'une preuve, ramenée aux noms de la recette de base : (Sigma, Js, Hs) triés
% L'ordre des chemins d'une couverture (couverture(W, S0, Chemins)) est celui des identifiants des sens (§ 1.2, n° 1 : sens_calcul,
% sort/2 des nœuds) : il n'est pas l'objet de la politique ; la forme normale le trie. C'est la seule lecture de « la preuve de pi(K)
% est pi(la preuve de K) » (§ 8.3, T4) compatible avec le § 1.2.
pf_norm(Corr, preuve(_, _, _, Sg, Js, Hs), n(Sg, Js2, Hs2)) :-
    pf_ramener(Corr, Js, Js0), pf_trier_couvertures(Js0, Js1), msort(Js1, Js2),
    pf_ramener(Corr, Hs, Hs1), msort(Hs1, Hs2).
pf_trier_couvertures(T, T2) :-
    (   T = couverture(W, S0, Chs) -> msort(Chs, Chs2), T2 = couverture(W, S0, Chs2)
    ;   compound(T) -> compound_name_arguments(T, N, As), maplist(pf_trier_couvertures, As, As2), compound_name_arguments(T2, N, As2)
    ;   T2 = T
    ).
pf_ramener(Corr, T, T2) :-
    (   atom(T), memberchk(T-B, Corr) -> T2 = B
    ;   compound(T) -> compound_name_arguments(T, N, As), maplist(pf_ramener(Corr), As, As2), compound_name_arguments(T2, N, As2)
    ;   T2 = T
    ).
pf_normes(Corr, Res, Ns) :- pf_preuves(Res, Ps), maplist(pf_norm(Corr), Ps, Ns0), msort(Ns0, Ns).

:- begin_tests(pf_t4_t5, [setup(pf_index_pret)]).

% --- le contre-exemple kA/kB du constat 1 (§ 1.1) : un cas unitaire --------------------------------------------------------
test(historique_n_est_pas_equivariant_3_contre_2) :-
    pf_donnees, pf_cas_k(a, pfk_hist_a, KA, GA, QA), pf_cas_k(b, pfk_hist_b, KB, GB, QB),
    pf_run(historique, KA, GA, QA, fr, RA), pf_run(historique, KB, GB, QB, fr, RB),
    pf_statut(RA, SA), pf_statut(RB, SB),
    assertion(SA == etablie_sous_hypotheses), assertion(SB == etablie_sous_hypotheses),     % le statut ne change pas (§ 6.1)
    pf_preuves(RA, [PA]), pf_preuves(RB, [PB]),
    PA = preuve(_, _, _, _, _, HA), PB = preuve(_, _, _, _, _, HB),
    length(HA, NA), length(HB, NB), assertion(NA == 3), assertion(NB == 2),
    pf_temoins(PA, TA), pf_temoins(PB, TB), assertion(TA == [s1, s1]), assertion(TB == [s1, s1]),
    verificateur:verifier(KA, GA, QA, fr, PA, VA), verificateur:verifier(KB, GB, QB, fr, PB, VB), assertion(VA == accepte), assertion(VB == accepte).
test(inverse_fait_passer_kA_de_3_a_2_et_kB_de_2_a_3) :-
    pf_donnees, pf_cas_k(a, pfk_inv_a, KA, GA, QA), pf_cas_k(b, pfk_inv_b, KB, GB, QB),
    pf_run(t_inverse, KA, GA, QA, fr, RA), pf_run(t_inverse, KB, GB, QB, fr, RB),
    pf_preuves(RA, [PA]), pf_preuves(RB, [PB]),
    PA = preuve(_, _, _, _, _, HA), PB = preuve(_, _, _, _, _, HB),
    length(HA, NA), length(HB, NB), assertion(NA == 2), assertion(NB == 3),
    pf_temoins(PA, TA), assertion(TA == [s2, s2]),
    forall(member(Res-K-G-Q, [RA-KA-GA-QA, RB-KB-GB-QB]), ( pf_pbs_verif(K, G, Q, fr, Res, Pbs), assertion(Pbs == []) )).
test(rang_equivariant_sur_kA_kB) :-
    % rang(s2) < rang(s1) en kA ; transporté par pi (s1 <-> s2) en kB : rang(s1) < rang(s2)
    pf_donnees, pf_cas_k(a, pfk_a21, KA, GA, QA), pf_cas_k(b, pfk_b12, KB, GB, QB),
    pf_run(rang_traduction_cumule, KA, GA, QA, fr, RA), pf_run(rang_traduction_cumule, KB, GB, QB, fr, RB),
    pf_preuves(RA, [PA]), pf_preuves(RB, [PB]),
    pf_temoins(PA, TA), pf_temoins(PB, TB), assertion(TA == [s2, s2]), assertion(TB == [s1, s1]),
    PA = preuve(_, _, _, _, _, HA), PB = preuve(_, _, _, _, _, HB),
    length(HA, NA), length(HB, NB), assertion(NA == 2), assertion(NB == 2),
    pf_norm([], PA, NormA), pf_norm([pfk_b12-pfk_a21, s1-s2, s2-s1], PB, NormB), assertion(NormA == NormB).
% rang(s1) < rang(s2) en kA : (s1, s1), 3 hypothèses : le départage pur peut MONTER le total (constat 1, § 12 Q2)
test(rang_dans_l_autre_sens_garde_le_cout_historique_de_kA) :-
    pf_donnees, pf_cas_k(a, pfk_a12, KA, GA, QA), pf_run(rang_traduction_cumule, KA, GA, QA, fr, RA),
    pf_preuves(RA, [PA]), pf_temoins(PA, TA), assertion(TA == [s1, s1]), PA = preuve(_, _, _, _, _, HA), length(HA, NA), assertion(NA == 3).
test(egalite_de_rang_redonne_l_historique_sur_kA) :-
    pf_donnees, pf_cas_k(a, pfk_a_egal, KA, GA, QA),
    pf_run(historique, KA, GA, QA, fr, R0), pf_run(rang_traduction_cumule, KA, GA, QA, fr, R1), assertion(R0 == R1).
test(sans_rang_du_tout_redonne_l_historique_sur_kA) :-
    pf_donnees, pf_cas_k(a, pfk_a_aucun, KA, GA, QA),
    pf_run(historique, KA, GA, QA, fr, R0), pf_run(rang_traduction_cumule, KA, GA, QA, fr, R1), assertion(R0 == R1).
% L reste la clé primaire : aucun rang n'écarte s2 (le seul témoin de L = 1 pour le second atome) ; la clé inversée le retient
test(le_cout_par_candidat_reste_la_cle_primaire_sur_kA) :-
    pf_donnees, pf_cas_k(a, pfk_a12, KA, GA, QA),
    pf_run(rang_traduction_cumule, KA, GA, QA, fr, R), pf_preuves(R, [P]), pf_temoins(P, T), assertion(T == [s1, s1]),
    pf_run(t_inverse, KA, GA, QA, fr, R2), pf_preuves(R2, [P2]), pf_temoins(P2, T2), assertion(T2 == [s2, s2]).

% --- T4 : la permutation des identifiants de sens --------------------------------------------------------------------------
test(t4_statuts_invariants_sous_toute_politique) :-
    pf_donnees,
    findall(I-Pb, ( pf_monde(I, base, K0, G0, Q0, _), pf_monde(I, pi, K1, G1, Q1, _),
                    member(Pol, [historique, rang_traduction_cumule, t_inverse, t_hache_1, t_hache_3, t_constante]),
                    pf_run(Pol, K0, G0, Q0, fr, R0), pf_run(Pol, K1, G1, Q1, fr, R1),
                    pf_sig(R0, [], S0), pf_sig(R1, [], S1), S0 \== S1, Pb = statut_change(Pol, S0, S1) ), Pbs),
    pf_pbs(t4_statuts, Pbs).
test(t4_la_preuve_de_pi_K_est_pi_de_la_preuve_de_K_sous_le_rang) :-
    pf_donnees,
    findall(I-Pb, ( pf_monde(I, base, K0, G0, Q0, _), pf_monde(I, pi, K1, G1, Q1, Corr1),
                    pf_run(rang_traduction_cumule, K0, G0, Q0, fr, R0), pf_run(rang_traduction_cumule, K1, G1, Q1, fr, R1),
                    pf_normes([], R0, N0), pf_normes(Corr1, R1, N1), N0 \== N1,
                    Pb = preuves_differentes(N0, N1) ), Pbs),
    pf_pbs(t4_equivariance_rang, Pbs).
% la sensibilité : sous historique, l'invariance par permutation échoue quelque part (sinon la permutation ne fait rien)
test(t4_sensibilite_historique_n_est_pas_equivariant_sur_les_mondes) :-
    pf_donnees,
    findall(I, ( pf_monde(I, base, K0, G0, Q0, _), pf_monde(I, pi, K1, G1, Q1, Corr1),
                 pf_run(historique, K0, G0, Q0, fr, R0), pf_run(historique, K1, G1, Q1, fr, R1),
                 pf_normes([], R0, N0), pf_normes(Corr1, R1, N1), N0 \== N1 ), Is),
    assertion(Is \== []).

% --- T5 : la transformation des rangs --------------------------------------------------------------------------------------
test(t5_une_transformation_strictement_croissante_laisse_le_choix_inchange) :-
    pf_donnees,
    findall(I-Pb, ( pf_monde(I, base, K0, G0, Q0, _), member(F, [affine, carre]), pf_monde(I, f(F), K1, G1, Q1, Corr1),
                    pf_run(rang_traduction_cumule, K0, G0, Q0, fr, R0), pf_run(rang_traduction_cumule, K1, G1, Q1, fr, R1),
                    pf_normes([], R0, N0), pf_normes(Corr1, R1, N1), N0 \== N1, Pb = preuves_differentes(F, N0, N1) ), Pbs),
    pf_pbs(t5_croissante, Pbs).
test(t5_retirer_l_entree_d_un_sens_ne_change_que_les_choix_ou_il_etait_retenu_et_aucun_statut) :-
    pf_donnees,
    findall(I-Pb, ( pf_monde(I, base, K0, G0, Q0, _), pf_monde(I, retrait(Sans), K1, G1, Q1, Corr1),
                    pf_run(rang_traduction_cumule, K0, G0, Q0, fr, R0), pf_run(rang_traduction_cumule, K1, G1, Q1, fr, R1),
                    pf_sig(R0, [], S0), pf_sig(R1, [], S1),
                    (   S0 \== S1 -> Pb = statut_change(S0, S1)
                    ;   pf_pbs_verif(K1, G1, Q1, fr, R1, [V|_]) -> Pb = preuve_rejetee(V)
                    ;   pf_preuves(R0, Ps0), \+ ( member(P, Ps0), pf_temoins(P, Ts), memberchk(Sans, Ts) ),     % le sens n'était pas retenu
                        pf_normes([], R0, N0), pf_normes(Corr1, R1, N1), N0 \== N1, Pb = choix_change_sans_raison(Sans, N0, N1)
                    ) ), Pbs),
    pf_pbs(t5_retrait, Pbs).
% la sensibilité du retrait : il change le choix de « depart » (s2, de rang 1, retenu ; retiré : s1, de rang 2, l'emporte ; le statut est le même)
test(t5_retirer_l_entree_du_sens_retenu_deplace_le_choix_sur_un_scenario) :-
    forall(member(Nom, [depart, retrait_du_rang_retenu]),
           (   pf_scenario(Nom, LT, Mot, Faits, Formule, _, _, Att),
               pf_monter_scenario(Nom, LT, Mot, Faits, Formule, K, G, Q),
               pf_run(rang_traduction_cumule, K, G, Q, LT, resultat(St, [P], _)), pf_temoins(P, T),
               assertion(St == etablie_sous_hypotheses), assertion(T == Att) )).

:- end_tests(pf_t4_t5).

% =====================================================================================================================
% La politique de rang sur des scénarios minimaux (§ 7.3 à 7.6)
% =====================================================================================================================

pf_ctl_scenario(Nom, Pol, Pbs) :-
    pf_scenario(Nom, LT, Mot, Faits, Formule, _, Hist, Rang),
    pf_monter_scenario(Nom, LT, Mot, Faits, Formule, K, G, Q),
    pf_run(historique, K, G, Q, LT, [budget(inf)], R0, _), pf_run(Pol, K, G, Q, LT, [budget(inf)], R1, _),
    (   Pol == historique -> Att = Hist ; Att = Rang ),
    R1 = resultat(St1, _, Cpl1), R0 = resultat(St0, _, _),
    pf_preuves(R1, Ps),
    findall(P, ( St0 \== St1, P = statut_change(St0, St1) ), B1),
    findall(P, ( Cpl1 \== complet, P = pas_complet ), B2),
    findall(P, ( Ps = [Pr], pf_temoins(Pr, T), T \== Att, P = temoins(attendus(Att), obtenus(T)) ), B3),
    findall(P, ( Ps \= [_], P = pas_une_seule_preuve(Ps) ), B4),
    pf_pbs_verif(K, G, Q, LT, R1, B5),
    append([B1, B2, B3, B4, B5], Pbs).

% pf_independants : aucune incompatibilité entre les choix : toutes les combinaisons du produit sont atteignables
pf_independants(Css, All) :-
    findall(N, ( member(_-Cs, Css), length(Cs, N) ), Ns), foldl([X, A0, A]>>( A is A0 * X ), Ns, 1, Prod), length(All, Prod).
pf_vecteur_l(Combo, VL) :- findall(L, ( member(r(_, _, Hs), Combo), length(Hs, L) ), VL).
% le cumul (u, Σ) d'une combinaison : par occurrence dépendante du sens (un lien chemin), une fois ; u : sans rang, Σ : somme des rangs
pf_cumul_combo(LT, Combo, c(U, Sigma)) :-
    findall(O-t(W, S0, Cat), ( member(r(Ai, appui(O, _, _, chemin(W, [S0|_])), _), Combo), pf_cat(Ai, Cat) ), Ts0), sort(Ts0, Ts),
    findall(R, ( member(_-t(W, S0, Cat), Ts), pf_rang(LT, Cat, W, S0, R) ), Rs), sum_list(Rs, Sigma),
    aggregate_all(count, ( member(_-t(W, S0, Cat), Ts), \+ pf_rang(LT, Cat, W, S0, _) ), U).

:- begin_tests(pf_rang, [setup(pf_index_pret)]).

test(depart_a_cout_egal) :- pf_ctl_scenario(depart, rang_traduction_cumule, Pbs), pf_pbs(depart, Pbs).
test(sans_rang_apres_les_ranges_chemin) :- pf_ctl_scenario(sans_rang_apres_chemin, rang_traduction_cumule, Pbs), pf_pbs(sans_rang_chemin, Pbs).
test(sans_rang_apres_les_ranges_couverture) :- pf_ctl_scenario(sans_rang_apres_couverture, rang_traduction_cumule, Pbs), pf_pbs(sans_rang_couverture, Pbs).
test(sens_sans_rang_reste_retenu_quand_il_est_seul) :- pf_ctl_scenario(sans_rang_seul, rang_traduction_cumule, Pbs), pf_pbs(sans_rang_seul, Pbs).
test(le_cout_prime_sur_le_rang) :- pf_ctl_scenario(le_cout_prime, rang_traduction_cumule, Pbs), pf_pbs(le_cout_prime, Pbs).
test(egalite_de_rang_departagee_par_l_ordre_historique) :- pf_ctl_scenario(egalite, rang_traduction_cumule, Pbs), pf_pbs(egalite, Pbs).
test(egalite_totale_donne_l_historique) :- pf_ctl_scenario(egalite_totale, rang_traduction_cumule, Pbs), pf_pbs(egalite_totale, Pbs).
test(aucun_rang_donne_l_historique) :- pf_ctl_scenario(aucun_rang, rang_traduction_cumule, Pbs), pf_pbs(aucun_rang, Pbs).
test(le_rang_se_compare_comme_un_nombre) :- pf_ctl_scenario(rang_numerique, rang_traduction_cumule, Pbs), pf_pbs(rang_numerique, Pbs).
test(les_identifiants_a_l_envers_du_rang) :- pf_ctl_scenario(identifiants_a_l_envers, rang_traduction_cumule, Pbs), pf_pbs(identifiants, Pbs).
test(le_cas_en_anglais_rang_de_la_langue_du_texte) :- pf_ctl_scenario(texte_en, rang_traduction_cumule, Pbs), pf_pbs(texte_en, Pbs).
test(le_meme_k_en_francais_autre_rang) :- pf_ctl_scenario(texte_fr, rang_traduction_cumule, Pbs), pf_pbs(texte_fr, Pbs).
test(les_scenarios_sous_historique_donnent_les_temoins_historiques) :-
    forall(pf_scenario(Nom, _, _, _, _, _, _, _), ( pf_ctl_scenario(Nom, historique, Pbs), pf_pbs(historique(Nom), Pbs) )).
% un sens sans rang n'est jamais écarté : sous la politique, tous les scénarios ont encore leur preuve (aucun statut ne change)
test(aucun_scenario_ne_perd_sa_preuve) :-
    forall(pf_scenario(Nom, LT, Mot, Faits, Formule, _, _, _),
           (   pf_monter_scenario(Nom, LT, Mot, Faits, Formule, K, G, Q),
               pf_run(rang_traduction_cumule, K, G, Q, LT, resultat(St, Ps, _)),
               assertion(St == etablie_sous_hypotheses), assertion(Ps = [_]) )).

% --- le cumul local (§ 7.6, § 12 Q4) : la v1 est le minimum lexicographique atome par atome de (L, clé), pas le minimum
% de (u, Σ). Scénario « le_cout_prime » : s1 (sans rang, L = 1) est retenu devant s2 (de rang 1, L = 2) : le cumul retenu est
% (u = 1, Σ = 0), plus grand que celui de l'autre combinaison compatible (u = 0, Σ = 1) : la v1 ne minimise pas le cumul globalement
test(cumul_local_la_v1_ne_minimise_pas_le_cumul_globalement) :-
    pf_scenario(le_cout_prime, LT, Mot, Faits, Formule, _, _, _),
    pf_monter_scenario(le_cout_prime, LT, Mot, Faits, Formule, K, G, Q),
    pf_captures_cas(rang_traduction_cumule, K, G, Q, LT, Cs),
    Cs = [capt(_, _, _, _, _, _, Choix, _, _, _, All, non)|_],
    pf_cumul_combo(LT, Choix, CC), assertion(CC == c(1, 0)),
    findall(CA, ( member(Autre, All), Autre \== Choix, pf_cumul_combo(LT, Autre, CA) ), Autres),
    assertion(Autres == [c(0, 1)]), Autres = [A], assertion(CC @> A).
% et le même scénario sans différence de coût (« depart ») : le cumul retenu est le minimum
test(cumul_local_a_cout_egal_le_cumul_est_minimal) :-
    pf_scenario(depart, LT, Mot, Faits, Formule, _, _, _),
    pf_monter_scenario(depart, LT, Mot, Faits, Formule, K, G, Q),
    pf_captures_cas(rang_traduction_cumule, K, G, Q, LT, Cs),
    Cs = [capt(_, _, _, _, _, _, Choix, _, _, _, All, non)|_],
    pf_cumul_combo(LT, Choix, CC),
    forall(( member(Autre, All), pf_cumul_combo(LT, Autre, CA) ), assertion(\+ CA @< CC)).
% la proposition 6 : sans lien entre les atomes, le cumul retenu est minimal parmi les combinaisons de même vecteur de coûts
test(proposition_6_cumul_minimal_sans_interaction) :-
    pf_donnees,
    findall(Id-P, ( pf_cas(toy, Id, K, G, Q, LQ),
                    pf_captures_cas(rang_traduction_cumule, K, G, Q, LQ, Cs),
                    member(capt(_, LT, _, S, _, _, Choix, Css, _, _, All, Trunc), Cs), Trunc == non,
                    pf_independants(Css, All),
                    pf_cumul_combo(LT, Choix, CC), pf_vecteur_l(Choix, VL),
                    member(Autre, All), pf_vecteur_l(Autre, VL), pf_cumul_combo(LT, Autre, CA), CA @< CC,
                    pf_temoins_combo(Choix, T1), pf_temoins_combo(Autre, T2),
                    P = cumul_non_minimal(S, T1, T2, CC, CA) ), Pbs),
    pf_pbs(proposition_6, Pbs).
test(proposition_6_sensibilite_des_combinaisons_independantes_existent) :-
    pf_donnees,
    findall(Id, ( pf_cas(toy, Id, K, G, Q, LQ), pf_captures_cas(rang_traduction_cumule, K, G, Q, LQ, Cs),
                  member(capt(_, _, _, _, [_, _|_], _, _, Css, _, _, All, non), Cs), pf_independants(Css, All), All = [_, _|_] ), Ids),
    assertion(Ids \== []).

:- end_tests(pf_rang).

% =====================================================================================================================
% T8 : le contrat de cle_candidat/4 et les erreurs
% =====================================================================================================================

% le second argument de politique_cle_non_close est le candidat (§ 4.1) : candidat(Atome, Appui, Hyps, L), clos
pf_assertion_candidat(Cand) :-
    assertion(nonvar(Cand)), assertion(ground(Cand)),
    assertion(Cand = candidat(_, _, _, _)).

:- begin_tests(pf_contrat, [setup(pf_index_pret)]).

test(cle_non_close_leve_politique_cle_non_close) :-
    pf_donnees, pf_cas_k(a, pfk_non_close, K, G, Q),
    catch(( pf_run(t_cle_non_close, K, G, Q, fr, _), E = aucune ), error(Err, _), E = Err),
    assertion(E = politique_cle_non_close(t_cle_non_close, _)),
    E = politique_cle_non_close(_, Cand), pf_assertion_candidat(Cand).
test(cle_non_close_sans_repli_vue) :-
    pf_donnees, pf_cas_k(a, pfk_non_close, K, G, Q),
    catch(( pf_vue(t_cle_non_close, K, G, Q, fr, _), E = aucune ), error(Err, _), E = Err),
    assertion(E = politique_cle_non_close(t_cle_non_close, _)),
    E = politique_cle_non_close(_, Cand), pf_assertion_candidat(Cand).
test(une_exception_de_la_politique_remonte_telle_quelle) :-
    pf_donnees, pf_cas_k(a, pfk_exc, K, G, Q),
    catch(( pf_run(t_exception, K, G, Q, fr, _), E = aucune ), Ball, E = Ball),
    assertion(E == pf_exception_de_test).
test(une_exception_de_la_politique_remonte_telle_quelle_vue) :-
    pf_donnees, pf_cas_k(a, pfk_exc, K, G, Q),
    catch(( pf_vue(t_exception, K, G, Q, fr, _), E = aucune ), Ball, E = Ball),
    assertion(E == pf_exception_de_test).
test(une_exception_n_est_pas_remplacee_par_l_historique_dans_un_lot) :-
    pf_donnees, pf_cas_k(a, pfk_exc, K, G, Q),
    catch(( satisfaction:satisfaire_lot(K, G, [Q], [langue_requete(fr), preference(t_exception)], _), E = aucune ), Ball, E = Ball),
    assertion(E == pf_exception_de_test).
% § 6.4 (7), § 4.1 (4) et § 12.1 (§ 4.2) : une clé qui échoue est une erreur, sans repli ni retrait silencieux d'un candidat
test(une_politique_qui_echoue_est_une_erreur_sans_repli) :-
    pf_donnees, pf_cas_k(a, pfk_echec, K, G, Q),
    pf_run(historique, K, G, Q, fr, R0), pf_sig(R0, [], S0),
    catch(( pf_run(t_echoue, K, G, Q, fr, R1), pf_sig(R1, [], S1), E = rendu(S1) ), error(Err, _), E = erreur(Err)),
    assertion(E = erreur(_)),
    assertion(E \= rendu(S0)).
test(une_politique_qui_echoue_est_une_erreur_sans_repli_vue) :-
    pf_donnees, pf_cas_k(a, pfk_echec, K, G, Q),
    catch(( pf_vue(t_echoue, K, G, Q, fr, _), E = aucune ), error(Err, _), E = erreur(Err)),
    assertion(E = erreur(_)).
test(une_politique_qui_echoue_est_une_erreur_dans_un_lot) :-
    pf_donnees, pf_cas_k(a, pfk_echec, K, G, Q),
    catch(( satisfaction:satisfaire_lot(K, G, [Q], [langue_requete(fr), preference(t_echoue)], _), E = aucune ), error(Err, _), E = erreur(Err)),
    assertion(E = erreur(_)).
% le contrat sur les candidats réels : une clé close, exactement une, la même à chaque appel
test(cle_candidat_totale_et_deterministe_sur_les_candidats_reels) :-
    pf_donnees,
    findall(Pol-Id-Pb, ( member(Pol, [rang_traduction_cumule, t_inverse, t_hache_2, t_constante]),
                         member(Src, [cas72, toy]), pf_cas(Src, Id, K, G, Q, LQ),
                         pf_captures_cas(Pol, K, G, Q, LQ, Cs),
                         member(capt(_, LT, LQc, _, _, _, _, Css, _, _, _, _), Cs), member(_-Cands, Css), member((L-Hs)-(Ap-Ai), Cands),
                         C = candidat(Ai, Ap, Hs, L),
                         findall(Cle, preference:cle_candidat(Pol, ctx(LT, LQc), C, Cle), Cles),
                         (   Cles = [Cle1], ground(Cle1)
                         ->  preference:cle_candidat(Pol, ctx(LT, LQc), C, Cle2), Cle1 \== Cle2, Pb = non_deterministe
                         ;   Pb = pas_exactement_une_cle_close(Cles) ) ), Pbs),
    pf_pbs(contrat_cle, Pbs).
% la clé n'appelle ni K, ni satisfaction, ni appui/6, ni compter/1 : le nombre d'appels comptés est inchangé (proposition 5)
test(la_cle_n_appelle_pas_compter) :-
    pf_donnees, pf_cas_k(a, pfk_compte, K, G, Q),
    pf_nombre_appels(historique, K, G, Q, fr, [budget(inf)], _, _, N0),
    forall(member(Pol, [rang_traduction_cumule, t_inverse, t_hache_1, t_constante]),
           (   pf_nombre_appels(Pol, K, G, Q, fr, [budget(inf)], _, _, N), assertion(N == N0) )).

% --- l'index : absent, périmé, convention différente, historique sans index -------------------------------------------------
test(index_absent_sous_rang_donne_index_perime) :-
    pf_dossier_temp(Dir),
    catch(( preference:preparer_politique(rang_traduction_cumule, Dir, _), E = aucune ), error(Err, _), E = Err),
    assertion(E = index_perime(_, _)).
test(index_sans_empreinte_donne_index_perime) :-
    pf_donnees, pf_dossier_temp(Dir), pf_ecrire_index(Dir, wn30_pos_offset),
    catch(( preference:preparer_politique(rang_traduction_cumule, Dir, _), E = aucune ), error(Err, _), E = Err),
    assertion(E = index_perime(_, _)).
test(index_remplace_depuis_sa_production_donne_index_perime) :-
    pf_donnees, pf_dossier_temp(Dir), pf_ecrire_index(Dir, wn30_pos_offset), pf_signer_index(Dir),
    directory_file_path(Dir, 'rangs_sens.pl', F),
    setup_call_cleanup(open(F, append, S, [encoding(utf8)]), format(S, "rang_sens(fr, n, intrus, s1, 1, trad(x)).~n", []), close(S)),
    catch(( preference:preparer_politique(rang_traduction_cumule, Dir, _), E = aucune ), error(Err, _), E = Err),
    assertion(E = index_perime(_, _)).
test(convention_de_noeuds_differente_donne_une_erreur) :-
    pf_donnees, pf_dossier_temp(Dir), pf_ecrire_index(Dir, autre_convention), pf_signer_index(Dir),
    catch(( preference:preparer_politique(rang_traduction_cumule, Dir, _), E = aucune ), error(_, _), E = erreur),
    assertion(E == erreur).
test(index_valide_se_prepare_sans_erreur) :-
    pf_donnees, pf_dossier_temp(Dir), pf_ecrire_index(Dir, wn30_pos_offset), pf_signer_index(Dir),
    preference:preparer_politique(rang_traduction_cumule, Dir, Desc), assertion(nonvar(Desc)).
% sous historique, l'index n'est ni lu ni contrôlé : un dossier vide, ou un index de convention différente, n'est pas une erreur
test(index_absent_ou_perime_sous_historique_sans_erreur) :-
    pf_donnees, pf_dossier_temp(Dir), preference:preparer_politique(historique, Dir, D1), assertion(nonvar(D1)),
    pf_ecrire_index(Dir, autre_convention), preference:preparer_politique(historique, Dir, D2), assertion(nonvar(D2)).

:- end_tests(pf_contrat).

% =====================================================================================================================
% T8 statique : un seul point d'appel, le rang lu seulement par preference.pl
% =====================================================================================================================

pf_fichiers_source(Fs) :-
    pf_racine(R),
    findall(F, ( member(Sous, ['oedipamaas', 'outils']), directory_file_path(R, Sous, Dir), exists_directory(Dir),
                 directory_member(Dir, F, [recursive(true), extensions([pl])]) ), Fs0),
    sort(Fs0, Fs).
pf_contient(F, Texte) :- read_file_to_string(F, S, [encoding(utf8)]), sub_string(S, _, _, _, Texte), !.
pf_appels(F, Nom/Ar, Appels) :-
    catch(xref_clean(F), _, true),
    catch(xref_source(F, [silent(true)]), E, throw(error(pf_xref_impossible(F, E), _))),
    findall(Cible-Par, ( xref_called(F, Cible, Par), pf_sans_module(Cible, G1), functor(G1, Nom, Ar) ), Appels0), sort(Appels0, Appels).
pf_sans_module(_:G, G1) :- !, pf_sans_module(G, G1).
pf_sans_module(G, G).
% le nombre de sous-termes Nom/Ar du CORPS des clauses d'un fichier (les têtes, les commentaires, les exports exclus)
pf_occurrences(F, Nom/Ar, N) :-
    setup_call_cleanup(prolog_open_source(F, In), pf_lire_termes(In, Ts), prolog_close_source(In)),
    aggregate_all(count, ( member(T, Ts), pf_corps_de(T, B), sub_term(S, B), compound(S), functor(S, Nom, Ar) ), N).
pf_lire_termes(In, Ts) :-
    prolog_read_source_term(In, T, _, []),
    (   T == end_of_file -> Ts = [] ; Ts = [T|Ts1], pf_lire_termes(In, Ts1) ).
pf_corps_de((_ :- B), B) :- !.
pf_corps_de((:- B), B) :- !.
pf_corps_de(_, true).

% imports internes au dépôt (sous la racine) ; les bibliothèques système sont exclues
pf_imports_internes(R, Us, Internes) :-
    directory_file_path(R, 'oedipamaas', DO),
    include({DO}/[U]>>atom_concat(DO, _, U), Us, Internes).
% tout import interne autre que k/cles.pl et empreinte_code.pl (outil de signature de l'index, socle) est interdit
pf_imports_interdits(R, Internes, Pbs) :-
    directory_file_path(R, 'oedipamaas/k/cles.pl', Cles),
    directory_file_path(R, 'oedipamaas/socle/empreinte_code.pl', Emp),
    findall(U, ( member(U, Internes), U \== Cles, U \== Emp ), Pbs).

:- begin_tests(pf_statique).

test(cle_candidat_n_est_appelee_qu_en_un_point) :-
    pf_fichiers_source(Fs),
    include([F]>>pf_contient(F, cle_candidat), Fs, Candidats),
    findall(F-Par, ( member(F, Candidats), file_base_name(F, B), B \== 'preference.pl',
                     pf_appels(F, cle_candidat/4, As), member(_-Par, As) ), Appels),
    assertion(Appels = [_-_]), Appels = [F0-Par0|_],
    file_base_name(F0, Base), assertion(Base == 'satisfaction.pl'),
    functor(Par0, NomPar, ArPar), assertion(NomPar/ArPar == candidats_d_atome/5).
test(cle_candidat_n_apparait_que_dans_deux_fichiers) :-
    pf_fichiers_source(Fs), include([F]>>pf_contient(F, cle_candidat), Fs, Candidats),
    findall(B, ( member(F, Candidats), file_base_name(F, B) ), Bs0), sort(Bs0, Bs),
    assertion(subset(Bs, ['preference.pl', 'satisfaction.pl'])).
test(cle_candidat_est_un_seul_sous_terme_de_satisfaction) :-
    pf_racine(R), directory_file_path(R, 'oedipamaas/socle/satisfaction.pl', F),
    pf_occurrences(F, cle_candidat/4, N), assertion(N == 1).
test(le_rang_n_est_lu_que_par_preference) :-
    pf_fichiers_source(Fs),
    include([F]>>( pf_contient(F, rang_sens) ; pf_contient(F, rangs_sens) ), Fs, Candidats),
    findall(F-Nom, ( member(F, Candidats), file_base_name(F, B), B \== 'preference.pl',
                     member(Nom/Ar, [rang_sens/6, index_rangs/5]), pf_appels(F, Nom/Ar, [_|_]) ), Pbs),
    pf_pbs(rang_lu_ailleurs, Pbs).
test(le_rang_n_est_pas_lu_dans_le_noyau_ni_le_codage_ni_le_verificateur) :-
    pf_racine(R),
    forall(member(Rel, ['oedipamaas/socle/satisfaction.pl', 'oedipamaas/socle/codage.pl', 'oedipamaas/socle/verificateur.pl',
                        'oedipamaas/socle/satisfaction_reference.pl']),
           (   directory_file_path(R, Rel, F), pf_occurrences(F, rang_sens/6, N), assertion(N == 0) )).
% § 12.1 (T8, § 7.1) : les imports internes au dépôt sont exactement k/cles.pl (fonction pure de clés), plus l'index (non importé :
% il est chargé à l'exécution) ; ni satisfaction, ni un autre module de k/, ni un module qui lit des faits de K ou du graphe.
test(preference_n_importe_que_k_cles_et_ni_satisfaction_ni_un_autre_module_de_k) :-
    pf_racine(R), directory_file_path(R, 'oedipamaas/socle/preference.pl', F),
    catch(xref_clean(F), _, true), xref_source(F, [silent(true)]),
    findall(U, ( xref_uses_file(F, _, U), atom(U) ), Us0), sort(Us0, Us),
    pf_imports_internes(R, Us, Internes),
    directory_file_path(R, 'oedipamaas/k/cles.pl', Cles),
    include({R}/[U]>>( directory_file_path(R, 'oedipamaas/k', DK), atom_concat(DK, _, U) ), Internes, DansK),
    assertion(DansK == [Cles]),
    pf_imports_interdits(R, Internes, Pbs),
    pf_pbs(imports_interdits_de_preference, Pbs),
    findall(Cible, ( xref_called(F, Cible, _), Cible = M:_, memberchk(M, [satisfaction, satisfaction_reference, verificateur, codage]) ), Qualifies),
    assertion(Qualifies == []).
% négatifs : le contrôle lui-même rejette tout autre module de k/, satisfaction et les modules qui lisent K ou le graphe
test(le_controle_des_imports_rejette_un_autre_module_de_k) :-
    pf_racine(R),
    forall(member(Rel, ['oedipamaas/k/importer_dbnary.pl', 'oedipamaas/k/importer_wordnet.pl', 'oedipamaas/k/connaissances_commun.pl']),
           (   directory_file_path(R, Rel, U), directory_file_path(R, 'oedipamaas/k/cles.pl', Cles),
               pf_imports_interdits(R, [Cles, U], Pbs), assertion(Pbs \== []) )).
test(le_controle_des_imports_rejette_satisfaction_et_les_modules_de_lecture) :-
    pf_racine(R),
    forall(member(Rel, ['oedipamaas/socle/satisfaction.pl', 'oedipamaas/socle/satisfaction_reference.pl', 'oedipamaas/socle/verificateur.pl',
                        'oedipamaas/socle/codage.pl', 'oedipamaas/socle/requetes.pl', 'oedipamaas/socle/graphe.pl']),
           (   directory_file_path(R, Rel, U), pf_imports_interdits(R, [U], Pbs), assertion(Pbs \== []) )).
test(le_controle_des_imports_accepte_k_cles_seul) :-
    pf_racine(R), directory_file_path(R, 'oedipamaas/k/cles.pl', Cles),
    pf_imports_interdits(R, [Cles], Pbs), assertion(Pbs == []).
% ce fichier ajoute ses politiques de test en multifile ; aucun autre fichier ne doit avoir enregistré autre chose que les deux
% politiques de production (les politiques adverses ne sont enregistrées que dans les tests, § 8.2 T3)
test(le_registre_ne_contient_que_les_deux_politiques_de_production) :-
    findall(N, ( clause(preference:politique(N, _, _), true, Ref), clause_property(Ref, file(F)), file_base_name(F, B), B \== 'test_preference_spec.pl' ), Ns),
    msort(Ns, Tri), assertion(Tri == [historique, rang_traduction_cumule]).

:- end_tests(pf_statique).

% =====================================================================================================================
% Rien dans preuve/6 ; le vérificateur exige toujours quatre versions
% =====================================================================================================================

pf_sous_terme_atome(T, A) :- sub_term(S, T), S == A, !.

:- begin_tests(pf_preuve, [setup(pf_index_pret)]).

test(aucune_politique_dans_les_preuves) :-
    pf_donnees,
    findall(Src-Id-Pol, ( member(Src, [cas72, toy]), pf_cas(Src, Id, K, G, Q, LQ),
                          member(Pol, [historique, defaut, rang_traduction_cumule, t_inverse, t_hache_1, t_constante]),
                          pf_run(Pol, K, G, Q, LQ, [budget(inf)], R, _), pf_preuves(R, Prs),
                          member(P, Prs),
                          (   P = preuve(_, Vs, _, _, _, _), \+ Vs = [noyau(_), connaissances(_), graphe(_), langues(_, _)]
                          ;   member(Nom, [historique, rang_traduction_cumule, t_inverse, t_hache_1, t_constante]),
                              pf_sous_terme_atome(P, Nom) ) ), Pbs),
    pf_pbs(preuve_sans_politique, Pbs).
test(les_versions_d_une_preuve_sont_les_memes_sous_toute_politique) :-
    pf_donnees, pf_cas_k(a, pfk_vers, K, G, Q),
    pf_run(historique, K, G, Q, fr, R0), pf_preuves(R0, [preuve(_, V0, _, _, _, _)]),
    forall(member(Pol, [rang_traduction_cumule, t_inverse, t_hache_1]),
           (   pf_run(Pol, K, G, Q, fr, R1), pf_preuves(R1, [preuve(_, V1, _, _, _, _)]), assertion(V0 == V1) )).
% le vérificateur exige exactement quatre versions : ajouter la politique à la preuve la ferait rejeter (§ 5)
test(une_preuve_avec_une_politique_dans_les_versions_est_rejetee) :-
    pf_donnees, pf_cas_k(a, pfk_vers, K, G, Q),
    pf_run(historique, K, G, Q, fr, R0), pf_preuves(R0, [preuve(Id, Vs, Rg, Sg, Js, Hs)]),
    append(Vs, [preference(historique, 1)], Vs5),
    verificateur:verifier(K, G, Q, fr, preuve(Id, Vs, Rg, Sg, Js, Hs), V0), assertion(V0 == accepte),
    verificateur:verifier(K, G, Q, fr, preuve(Id, Vs5, Rg, Sg, Js, Hs), V5), assertion(V5 \== accepte).
% les hypothèses d'une preuve restent exactement celles qu'exigent ses appuis (V5) : une hypothèse retirée, ou une hypothèse en trop, est rejetée
test(le_verificateur_exige_les_hypotheses_des_appuis_cites) :-
    pf_donnees, pf_cas_k(a, pfk_vers, K, G, Q),
    pf_run(rang_traduction_cumule, K, G, Q, fr, R0), pf_preuves(R0, [preuve(Id, Vs, Rg, Sg, Js, Hs)]),
    Hs = [_|Hs1], verificateur:verifier(K, G, Q, fr, preuve(Id, Vs, Rg, Sg, Js, Hs1), V1), assertion(V1 \== accepte),
    Sup = hyp(lecture_sens, sens_suppose(e1, pfk_vers, pfk_sens_inexistant)),
    verificateur:verifier(K, G, Q, fr, preuve(Id, Vs, Rg, Sg, Js, [Sup|Hs]), V2), assertion(V2 \== accepte).

:- end_tests(pf_preuve).

% =====================================================================================================================
% Les mesures (T2 : Δ|Hs|, Δ du vecteur des L, Δ des natures) : enregistrées sur la sortie d'erreur, jamais un échec
% =====================================================================================================================

% Δ du vecteur des L et du total d'hypothèses, par solution certifiée, historique contre politique (les combinaisons rendues)
pf_mesure_vecteurs(Pol, Src) :-
    forall(pf_cas(Src, _, K, G, Q, LQ),
           (   pf_captures_cas(historique, K, G, Q, LQ, C0), pf_captures_cas(Pol, K, G, Q, LQ, C1),
               forall(( member(capt(_, _, _, S, _, _, Ch0, _, _, _, _, _), C0), member(capt(_, _, _, S, _, _, Ch1, _, _, _, _, _), C1) ),
                      (   pf_vecteur_l(Ch0, V0), pf_vecteur_l(Ch1, V1),
                          sum_list(V0, T0), sum_list(V1, T1),
                          ( V0 \== V1 -> pf_compter_mes(Pol, Src, vecteur_l_change) ; true ),
                          ( T1 > T0 -> pf_compter_mes(Pol, Src, somme_des_l_en_hausse) ; T1 < T0 -> pf_compter_mes(Pol, Src, somme_des_l_en_baisse) ; true ) )))).

:- begin_tests(pf_mesures, [setup(pf_index_pret)]).

test(mesures_enregistrees) :-
    forall(( member(Pol, [rang_traduction_cumule, t_inverse, t_hache_1]), member(Src, [cas72, gen, toy]) ), pf_mesure_vecteurs(Pol, Src)),
    format(user_error, "~nMESURES (preference) : politique source : cle-nombre de solutions certifiées concernées~n", []),
    forall(( member(Pol, [rang_traduction_cumule, t_inverse, t_hache_1, t_constante]), member(Src, [cas72, gen, toy]) ),
           (   findall(Cle-N, pf_mes(Pol, Src, Cle, N), Ms0), msort(Ms0, Ms), format(user_error, "  ~w ~w : ~w~n", [Pol, Src, Ms]) )).

:- end_tests(pf_mesures).
