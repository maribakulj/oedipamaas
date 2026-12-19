:- encoding(utf8).
/*  Campagne A, lot A5 : les MUTATIONS DE K (MK1 à MK11, SPEC_CAMPAGNE_A.md, § 5.1) : des tests métamorphiques sur le noyau.

    swipl -g main -t halt tests/plunit/campagne_a/ksa_mk.pl -- [--ksa1] [--generes] [--n N] [--graines g1,g2,…] [--familles f1,…] [--ops mk1,mk2,…] [--sortie F.jsonl]

    Pour chaque instance de base (les instances de KSA-2 sans interrupteur ni politique, puis N cas générés par famille et par graine, dans les deux modes) et chaque
    opérateur, on énumère les SITES où l'opérateur s'applique (calculés sur les MARQUES de K, jamais sur une sortie du noyau), on exécute l'instance de base et
    l'instance mutée par le noyau (le harnais d'A2), et on vérifie l'EFFET EXIGÉ du § 5.1. Un site est `conforme` ou `violation(Raisons)` ; un opérateur sans site est
    `sans_site`. Le score d'un opérateur est conformes / sites. Le compte des sites MORDANTS (l'observation du noyau change : statut, hypothèses, postulats, erreur) dit si
    l'opérateur n'est pas vide sur ce jeu.

    Observation d'une instance (le noyau, étapes `noyau`, `vue`, `sortie` du harnais) : erreur (terme de l'exception du noyau) ; statut ; pour chaque preuve, ses
    hypothèses (normalisées : nature, et fait seul pour une connaissance) et ses liens de nom (occurrence, clé, genre) ; les justifications documentaires (clés) ; les
    postulats (union de `qualification.postulats`) ; les substitutions certifiables et fausses (la vue).

    Effets vérifiés (écrits d'après le § 5.1 et les propriétés citées ; les attendus ne viennent pas d'une sortie) :
      MK1  promouvoir en `att` un alias non certain réfuté (F-2) : k_invalide(inv_k5(_, _)) ;
      MK2  une clôture attestée devient proposée : jamais plus fort, et, pour la langue du texte, tout appui de nom par la clé porte designation_supposee (EX-2).
           « Plus fort » : violation si le statut devient `etablie` alors qu'il ne l'était pas. Un passage vers etablie_sous_hypotheses depuis un statut moins élevé du
           tableau de NOYAU.md, § 4.4 (contradictoire, non_certifiee, ecartee, inconnue) est la lecture LITTÉRALE de « jamais plus fort » ; il est rapporté à part comme
           `ecart_spec` (la spécification de campagne est à préciser : une clôture que K ne certifie plus rend possible une conclusion CONDITIONNELLE : CI-02, § 2.5 le dit,
           « sans aucune clôture : etablie_sous_hypotheses par la clé ») ; il n'est ni compté conforme ni caché. De même etablie_sous_hypotheses -> etablie à au moins
           deux atomes nom (`plus_fort_f26`) : l'incomplétude F-26 (la première combinaison du parcours dépend de ce que K certifie ; § 2.2, note de F2-P1 : « le statut rendu par
           le premier parcours peut changer dans le sens plus fort ») ; MK9 et MK10 prévoient cette exception, MK2 non : spécification à préciser ;
      MK3  une clôture attestée devient postulée : mêmes statut, hypothèses, substitutions ; le postulat est dans qualification.postulats si et seulement si une preuve
           consulte la clôture (lien de nom R1 par la clé, ou clé d'une distinction documentaire) ;
      MK4  retirer une clôture : EX-2 (tout appui de nom par la clé, langue du texte, porte designation_supposee) ;
      MK5  ajouter un designe proposé à une clé : clôture attestée -> k_invalide(inv_x1(L, Cle, I)) (mode complet) ; clôture postulée -> K valide, et toute preuve à lien R1 par
           la clé porte l'hypothèse de connaissance du designe ajouté ; mode attestees_seules : K valide et EX-2 (INV-K4 étendu) ;
      MK6  ajouter un alias proposé en conflit direct isolé (F2-P1) : (i) toute substitution certifiable sous K' l'est sous K ; (iii) toute réfutation sous K' existe sous K ;
           K' valide ; ((ii) et (iv) : combinaison nulle et INC-5 par couple : jugés par O1, tests/mutations/mk_o1.py) ;
      MK7  ajouter une arête réfutée sur un chemin (conflit non isolé) : K' valide, noyau et référence d'accord ; les écarts de statut sont COMPTÉS (limite B5, F2-P2) ; la
           clause « jamais une violation de S-1 » demande l'oracle sémantique O2 (lot A4) : non évaluée ici ;
      MK8  permuter l'ordre des faits de K (inverse, rotation, tirage à graine) : aucun changement (erreur comprise) ;
      MK9  renommer les identifiants d'individus (ordre standard inversé, ordre conservé) : mêmes substitutions certifiables et fausses ; même statut, sauf un passage entre
           etablie et etablie_sous_hypotheses permis seulement à au moins deux atomes nom (F26-P2) ;
      MK10 échanger les identifiants de deux occurrences de noms : mêmes critères que MK9 ;
      MK11 passer de `complet` à `attestees_seules` : aucune hypothèse de connaissance dans aucune preuve ; EX-2 pour toute clé dont un designe non certain est visible en
           `complet` (INV-K4 étendu) ; (b2) n'est PAS affirmée (Q-A2).

    Graine : celle de la liste (17120001…) ; une graine de permutation et de choix variable par OEDIPAMAAS_KSA_MK_GRAINE (entier), reproductible.  */
:- module(ksa_mk, [main/0, ksa_mk_instance/2]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- use_module(library(json)).
:- use_module(library(random)).
:- use_module(library(time)).
:- use_module(ksa_k).
:- use_module(ksa_gen).
:- use_module(ksa_instances).
:- use_module(ksa_harnais).

:- dynamic graine_perm/1.

% =====================================================================================================================
% Les marques : classes d'alias, distinctions certaines
% =====================================================================================================================

fait_de(att(F, _), F).      fait_de(post(_, F, _), F).      fait_de(prop(F, _), F).      fait_de(cont(F, _), F).
certaine(att(_, _)).        certaine(post(_, _, _)).

alias_pairs(Ms, Cert, Pairs) :-
    findall(A-B, ( member(M, Ms), fait_de(M, alias(A, B)), ( Cert == oui -> certaine(M) ; true ) ), Pairs).

classe_alias(Ms, Cert, I, Classe) :-
    alias_pairs(Ms, Cert, Ps), fermer([I], [I], Ps, Classe0), sort(Classe0, Classe).
fermer([], Vus, _, Vus).
fermer([X|File], Vus0, Ps, Vus) :-
    findall(Y, ( ( member(X-Y, Ps) ; member(Y-X, Ps) ), \+ memberchk(Y, Vus0) ), Ys0), sort(Ys0, Ys),
    append(Vus0, Ys, Vus1), append(File, Ys, File1), fermer(File1, Vus1, Ps, Vus).

% distincts certain entre deux ensembles d'identifiants
distincts_certain(Ms, Xs, Ys) :-
    member(M, Ms), certaine(M), fait_de(M, distincts(A, B, _)),
    ( memberchk(A, Xs), memberchk(B, Ys) ; memberchk(B, Xs), memberchk(A, Ys) ), !.

% une arête d'alias non certaine (U, V) est réfutée : les classes d'alias certains de U et de V sont séparées par un distincts certain (F-2)
arete_refutee(Ms, M, U, V) :-
    member(M, Ms), \+ certaine(M), fait_de(M, alias(U, V)), U \== V,
    classe_alias(Ms, oui, U, CU), classe_alias(Ms, oui, V, CV),
    distincts_certain(Ms, CU, CV).

% conflit direct ISOLÉ (§ 2.2) : dans K privé de l'arête, la composante d'alias quelconques de U est sa classe d'alias certains, de même pour V
conflit_isole(Ms, M, U, V) :-
    arete_refutee(Ms, M, U, V),
    selectchk(M, Ms, Ms1),
    classe_alias(Ms1, oui, U, CU), classe_alias(Ms1, non, U, TU), CU == TU,
    classe_alias(Ms1, oui, V, CV), classe_alias(Ms1, non, V, TV), CV == TV.

% =====================================================================================================================
% L'observation d'une instance
% =====================================================================================================================

% ksa_mk_instance(+Inst, -Obs) : Obs = obs(Erreur, Statut, Preuves, Postulats, Certs, Fausses, Anomalies)
%   Erreur : none | Terme (de error(Terme, _) levée par le noyau) ; Preuves : [p(Hyps, Liens, ClesDoc)]
ksa_mk_instance(Inst, Obs) :-
    catch(call_with_time_limit(60, ksa_harnais:ksa_executer(Inst, Res)), time_limit_exceeded,
          Res = res{etapes: [noyau-exc(delai)], anomalies: [], bilan: erreur(delai, delai), id: delai, cas: delai, mode: delai}),
    get_dict(etapes, Res, Es), get_dict(anomalies, Res, Anoms),
    (   memberchk(noyau-exc(error(E, _)), Es) -> Erreur = E
    ;   memberchk(noyau-exc(E), Es) -> Erreur = autre(E)
    ;   Erreur = none ),
    (   memberchk(noyau-ok(noyau(Statut, _, _, _, Preuves0)), Es) -> true ; Statut = aucun, Preuves0 = [] ),
    findall(p(Hs, Ls, Cs), ( member(preuve(_, _, _, _, Js, Hs0), Preuves0), hyps_norm(Hs0, Hs), liens(Js, Ls), cles_doc(Js, Cs) ), Preuves),
    (   memberchk(sortie-ok(sortie(Codes, _, _)), Es)
    ->  findall(P, ( member(c(_, _, Ps, _, _), Codes), member(P, Ps) ), Po0), sort(Po0, Postulats)
    ;   Postulats = [] ),
    (   memberchk(vue-ok(vue(vue(Cert, _, _, Fausses0))), Es)
    ->  findall(S, member(cert(_, S, _), Cert), Cs1), sort(Cs1, Certs), sort(Fausses0, Fausses)
    ;   Certs = [], Fausses = [] ),
    Obs = obs(Erreur, Statut, Preuves, Postulats, Certs, Fausses, Anoms).

hyps_norm(Hs0, Hs) :- findall(N, ( member(H, Hs0), norm(H, N) ), Ns), sort(Ns, Hs).
norm(hyp(Nat, connaissance(F, _, _)), Nat-F) :- !.
norm(hyp(Nat, T), Nat-T).

liens(Js, Ls) :-
    findall(l(O, C, Genre), ( member(j(_, nom(_, _), appui(O, _, _, Lien)), Js), lien_cle(Lien, C, Genre) ), Ls0), sort(Ls0, Ls).
lien_cle(designation(C, _, _), C, r1).
lien_cle(designation_chaine(C, _), C, r2).
lien_cle(designation_par_cle(C), C, cle).

cles_doc(Js, Cs) :-
    findall(C, ( member(j(_, _, contrainte(documentaire(_, _, _, Ns1, Ns2))), Js), ( member(C, Ns1) ; member(C, Ns2) ) ), Cs0), sort(Cs0, Cs).

rang(etablie, 3) :- !.
rang(etablie_sous_hypotheses, 2) :- !.
rang(_, 1).

lie_prouvee(obs(_, _, Preuves, _, _, _, _), L) :- member(p(_, L, _), Preuves).

% EX-2 : toute preuve dont un lien de nom passe par la clé C (de la langue du texte) porte designation_supposee(O, C, _) pour cette occurrence
ex2(obs(_, _, Preuves, _, _, _, _), C, Violations) :-
    findall(viole(O, C, Genre), ( member(p(Hs, Ls, _), Preuves), member(l(O, C, Genre), Ls),
                                  \+ ( member(designation-designation_supposee(O1, C1, _), Hs), O1 == O, C1 == C ) ),
            Vs0), sort(Vs0, Violations).

% =====================================================================================================================
% Les opérateurs : les sites (marques mutées) et les effets
% =====================================================================================================================

% site(Op, Description, MarquesMutees, Cible) ; Cible : terme propre à l'opérateur, lu par l'effet
sites(mk1, Inst, site(Desc, Ms2, cible)) :-
    get_dict(marques, Inst, Ms),
    arete_refutee(Ms, M, U, V), ( M = prop(_, R) ; M = cont(_, R) ),
    nth1(I, Ms, M0), M0 == M,
    remplacer(Ms, I, att(alias(U, V), R), Ms2),
    format(atom(Desc), "promotion de ~w", [alias(U, V)]).
sites(mk2, Inst, site(Desc, Ms2, cle(L, C))) :-
    get_dict(marques, Inst, Ms),
    nth1(I, Ms, att(exhaustif(designe(L, C)), R)),
    remplacer(Ms, I, prop(exhaustif(designe(L, C)), R), Ms2),
    format(atom(Desc), "cloture ~w/~w attestee -> proposee", [L, C]).
sites(mk3, Inst, site(Desc, Ms2, cle(L, C, P))) :-
    get_dict(marques, Inst, Ms),
    nth1(I, Ms, att(exhaustif(designe(L, C)), R)),
    format(atom(P), "p_mk3_~w_~w", [L, C]),
    remplacer(Ms, I, post(P, exhaustif(designe(L, C)), R), Ms2),
    format(atom(Desc), "cloture ~w/~w attestee -> postulee ~w", [L, C, P]).
sites(mk4, Inst, site(Desc, Ms2, cle(L, C))) :-
    get_dict(marques, Inst, Ms),
    findall(L-C, ( member(M, Ms), fait_de(M, exhaustif(designe(L, C))) ), Ks0), sort(Ks0, Ks), member(L-C, Ks),
    exclude(est_cloture(L, C), Ms, Ms2),
    format(atom(Desc), "retrait de la cloture ~w/~w", [L, C]).
sites(mk5, Inst, site(Desc, Ms2, cle(L, C, Nature, I))) :-
    get_dict(marques, Inst, Ms),
    findall(L-C-N, ( member(M, Ms), certaine(M), fait_de(M, exhaustif(designe(L, C))), ( M = att(_, _) -> N = att ; N = post ) ), Ks0), sort(Ks0, Ks),
    member(L-C-Nature, Ks), I = i_mk5_nouveau,
    \+ ( member(M, Ms), fait_de(M, designe(L, C, I)) ),
    append(Ms, [prop(designe(L, C, I), r_mk5)], Ms2),
    format(atom(Desc), "designe propose ~w/~w/~w sous cloture ~w", [L, C, I, Nature]).
sites(mk6, Inst, site(Desc, Ms2, arete(U, V))) :-
    get_dict(marques, Inst, Ms),
    findall(X-Y, ( member(M, Ms), certaine(M), fait_de(M, distincts(X, Y, _)), X \== Y ), Ds0), sort(Ds0, Ds), member(U-V, Ds),
    \+ ( member(M, Ms), fait_de(M, alias(A, B)), ( A-B == U-V ; A-B == V-U ) ),
    Nouveau = prop(alias(U, V), r_mk6),
    append(Ms, [Nouveau], Ms2),
    conflit_isole(Ms2, Nouveau, U, V),
    format(atom(Desc), "alias propose ~w~~~w en conflit direct isole", [U, V]).
sites(mk7, Inst, site(Desc, Ms2, arete(U, V))) :-
    get_dict(marques, Inst, Ms),
    findall(X-Y, ( member(M, Ms), certaine(M), fait_de(M, distincts(X, Y, _)), X \== Y ), Ds0), sort(Ds0, Ds), member(U-V, Ds),
    \+ ( member(M, Ms), fait_de(M, alias(A, B)), ( A-B == U-V ; A-B == V-U ) ),
    Nouveau = prop(alias(U, V), r_mk7),
    append(Ms, [Nouveau], Ms2),
    arete_refutee(Ms2, Nouveau, U, V), \+ conflit_isole(Ms2, Nouveau, U, V),
    format(atom(Desc), "arete refutee ~w~~~w sur un chemin", [U, V]).
sites(mk8, Inst, site(Desc, Ms2, perm(Genre))) :-
    get_dict(marques, Inst, Ms), Ms = [_, _|_],
    member(Genre, [inverse, rotation, tirage]),
    permuter(Genre, Ms, Ms2), Ms2 \== Ms,
    format(atom(Desc), "permutation ~w", [Genre]).
sites(mk9, Inst, site(Desc, Ms2, renommage(Genre))) :-
    get_dict(marques, Inst, Ms),
    findall(I, ( member(M, Ms), fait_de(M, F), id_individu(F, I) ), Is0), sort(Is0, Is), Is = [_, _|_],
    member(Genre, [ordre_inverse, ordre_conserve]),
    renommage(Genre, Is, Table),
    maplist(renommer_marque(Table), Ms, Ms2),
    format(atom(Desc), "renommage des individus (~w)", [Genre]).
sites(mk10, Inst, site(Desc, Inst2, occurrences(A, B))) :-
    get_dict(graphe, Inst, G),
    findall(N, member(nom(N, _, _, _), G), Ns), Ns = [A, B|_],
    echanger_ids(G, A, B, G2), G2 \== G,
    put_dict(graphe, Inst, G2, Inst2),
    format(atom(Desc), "echange des occurrences ~w et ~w", [A, B]).
sites(mk11, Inst, site(Desc, Inst2, mode)) :-
    get_dict(mode, Inst, complet),
    put_dict(mode, Inst, attestees_seules, Inst2),
    Desc = 'complet -> attestees_seules'.

remplacer(Ms, I, Nv, Ms2) :- nth1(I, Ms, _, Reste), nth1(I, Ms2, Nv, Reste).

permuter(inverse, Ms, Ms2) :- reverse(Ms, Ms2).
permuter(rotation, [M|Ms], Ms2) :- append(Ms, [M], Ms2).
permuter(tirage, Ms, Ms2) :-
    ( graine_perm(G) -> true ; G = 1 ), length(Ms, N), numlist(1, N, Is),
    set_random(seed(G)), random_permutation(Is, P), findall(M, ( member(I, P), nth1(I, Ms, M) ), Ms2).

id_individu(designe(_, _, I), I).
id_individu(alias(I, _), I).    id_individu(alias(_, I), I).
id_individu(distincts(I, _, _), I).    id_individu(distincts(_, I, _), I).

% Table : [Ancien-Nouveau] ; ordre_inverse : le plus petit devient le plus grand ; ordre_conserve : le rang est conservé
renommage(Genre, Is, Table) :-
    length(Is, N), numlist(1, N, Rangs),
    (   Genre == ordre_inverse -> reverse(Rangs, Rs) ; Rs = Rangs ),
    findall(I-J, ( nth1(K, Is, I), nth1(K, Rs, R), format(atom(J), "j_~|~`0t~d~3+", [R]) ), Table).
renommer_marque(T, M, M2) :- M =.. [F|As], maplist(renommer_arg(T), As, Bs), M2 =.. [F|Bs].
renommer_arg(T, A, B) :- atom(A), memberchk(A-B0, T), !, B = B0.
renommer_arg(T, A, B) :- compound(A), !, A =.. [F|As], maplist(renommer_arg(T), As, Bs), B =.. [F|Bs].
renommer_arg(_, A, A).

est_cloture(L, C, M) :- fait_de(M, exhaustif(designe(L, C))).
echanger_arg(A, B, X, Y) :- ( X == A -> Y = B ; X == B -> Y = A ; Y = X ).

echanger_ids(G, A, B, G2) :- maplist(echanger_fait(A, B), G, G2).
echanger_fait(A, B, F, F2) :- F =.. [N|As], maplist(echanger_arg(A, B), As, Bs), F2 =.. [N|Bs].

% =====================================================================================================================
% Les effets
% =====================================================================================================================

% effet(+Op, +Site, +Base, +Mut, -Violations)
effet(mk1, _, _, obs(E, _, _, _, _, _, _), Vs) :-
    (   nonvar(E), E = k_invalide(inv_k5(_, _)) -> Vs = [] ; Vs = [attendu(k_invalide(inv_k5)), obtenu(E)] ).
effet(mk2, site(_, _, cle(L, C)), B, M, Vs) :-
    B = obs(_, SB, _, _, _, _, _), M = obs(EM, SM, _, _, _, _, _),
    findall(V, ( EM \== none, V = erreur(EM)
               ; rang(SM, RM), rang(SB, RB), RM > RB, ( SM == etablie, SB == etablie_sous_hypotheses, mk_deux_noms(oui) -> V = plus_fort_f26(SB, SM)
                                                    ; SM == etablie -> V = plus_fort(SB, SM) ; V = plus_fort_litteral(SB, SM) )
               ; ex2_langue(M, L, C, V) ), Vs).
effet(mk3, site(_, _, cle(L, C, P)), B, M, Vs) :-
    B = obs(_, SB, PB, PoB, CB, FB, _), M = obs(EM, SM, PM, PoM, CM, FM, _),
    findall(V, ( EM \== none, V = erreur(EM)
               ; SB \== SM, V = statut(SB, SM)
               ; hyps_de(PB, HB), hyps_de(PM, HM), HB \== HM, V = hypotheses_differentes
               ; CB \== CM, V = certifiables_differentes ; FB \== FM, V = fausses_differentes
               ; subtract(PoB, PoM, [X|_]), V = postulat_perdu(X)
               ; subtract(PoM, PoB, Extra), subtract(Extra, [P], [Y|_]), V = postulat_inattendu(Y)
               ; consulte(PM, L, C, M), \+ memberchk(P, PoM), V = postulat_non_liste(P)
               ; \+ consulte(PM, L, C, M), memberchk(P, PoM), V = postulat_liste_sans_usage(P) ),
          Vs).
effet(mk4, site(_, _, cle(L, C)), _, M, Vs) :-
    M = obs(EM, _, _, _, _, _, _),
    findall(V, ( EM \== none, V = erreur(EM) ; ex2_langue(M, L, C, V) ), Vs).
effet(mk5, site(_, _, cle(L, C, Nature, I)), B, M, Vs) :-
    B = obs(EB, _, _, _, _, _, _), M = obs(EM, _, PM, _, _, _, _),
    mk5_mode(ModeCtx),
    (   EB \== none -> Vs = [base_invalide(EB)]
    ;   ModeCtx == complet, Nature == att
    ->  ( EM == k_invalide(inv_x1(L, C, I)) -> Vs = [] ; Vs = [attendu(k_invalide(inv_x1(L, C, I))), obtenu(EM)] )
    ;   ModeCtx == complet
    ->  findall(V, ( EM \== none, V = erreur(EM)
                   ; hyp_connaissance_manquante(PM, L, C, I, V) ), Vs)
    ;   findall(V, ( EM \== none, V = erreur(EM) ; ex2_langue(M, L, C, V) ), Vs) ).
effet(mk6, _, B, M, Vs) :-
    B = obs(_, _, _, _, CB, FB, _), M = obs(EM, _, _, _, CM, FM, _),
    findall(V, ( EM \== none, V = erreur(EM)
               ; member(S, CM), \+ memberchk(S, CB), V = certifiable_nouvelle(S)
               ; member(S, FM), \+ memberchk(S, FB), V = refutation_nouvelle(S) ), Vs).
effet(mk7, _, _, M, Vs) :-
    M = obs(EM, _, _, _, _, _, An),
    findall(V, ( EM \== none, V = erreur(EM) ; member(A, An), V = constat_harnais(A) ), Vs).
effet(mk8, _, B, M, Vs) :-
    B = obs(EB, SB, PB, PoB, CB, FB, _), M = obs(EM, SM, PM, PoM, CM, FM, _),
    findall(V, ( EB \== EM, V = erreur(EB, EM) ; SB \== SM, V = statut(SB, SM) ; PB \== PM, V = preuves_differentes
               ; PoB \== PoM, V = postulats(PoB, PoM) ; CB \== CM, V = certifiables ; FB \== FM, V = fausses ), Vs).
effet(mk9, site(_, _, _), B, M, Vs) :- effet_renommage(B, M, Vs).
effet(mk10, site(_, _, _), B, M, Vs) :- effet_renommage(B, M, Vs).
effet(mk11, site(_, Inst2, _), _, M, Vs) :-
    M = obs(EM, _, PM, _, _, _, _), get_dict(marques, Inst2, Ms),
    findall(V, ( EM \== none, V = erreur(EM)
               ; member(p(Hs, _, _), PM), member(Nat-F, Hs), memberchk(Nat, [connaissance_non_attestee, connaissance_contestee]), V = hypothese_de_connaissance(F)
               ; findall(L-C, ( member(Mk, Ms), \+ certaine(Mk), fait_de(Mk, designe(L, C, _)) ), Cs0), sort(Cs0, Cs), member(L-C, Cs),
                 ex2_langue(M, L, C, V) ), Vs).

:- dynamic mk5_mode/1.

effet_renommage(B, M, Vs) :-
    B = obs(EB, SB, _, _, CB, FB, _), M = obs(EM, SM, _, _, CM, FM, _),
    (   EB \== none ; EM \== none
    ->  ( functor_erreur(EB, FB1), functor_erreur(EM, FM1), FB1 == FM1 -> Vs = [] ; Vs = [erreur(EB, EM)] )
    ;   findall(V, ( CB \== CM, V = certifiables_differentes ; FB \== FM, V = fausses_differentes
                   ; SB \== SM, \+ statut_permis(SB, SM), V = statut(SB, SM) ), Vs) ).
functor_erreur(none, none) :- !.
functor_erreur(T, F) :- compound(T), !, functor(T, F, _).
functor_erreur(T, T).
statut_permis(A, B) :- memberchk(A, [etablie, etablie_sous_hypotheses]), memberchk(B, [etablie, etablie_sous_hypotheses]), mk_deux_noms(oui).
:- dynamic mk_deux_noms_/1.
mk_deux_noms(R) :- mk_deux_noms_(R).

% EX-2 pour la clé C quand L est la langue du texte
ex2_langue(M, L, C, V) :- mk_lt(L), ex2(M, C, Vs), member(V0, Vs), V = ex2(V0).
:- dynamic mk_lt_/1.
mk_lt(L) :- mk_lt_(L).

hyps_de(Preuves, Hs) :- findall(H, ( member(p(Hs0, _, _), Preuves), member(H, Hs0) ), Hs1), sort(Hs1, Hs).

% une preuve consulte la clôture (L, C) : lien R1 par la clé C (L = langue du texte) ou clé d'une distinction documentaire
consulte(Preuves, L, C, _) :-
    mk_lt(L),
    member(p(_, Ls, Cs), Preuves), ( member(l(_, C, r1), Ls) ; memberchk(C, Cs) ), !.

% mk5 (clôture postulée) : tout lien R1 par la clé porte l'hypothèse de connaissance du designe ajouté
hyp_connaissance_manquante(Preuves, L, C, I, manquante(O, designe(L, C, I))) :-
    mk_lt(L),
    member(p(Hs, Ls, _), Preuves), member(l(O, C, r1), Ls),
    \+ memberchk(_-designe(L, C, I), Hs).

% =====================================================================================================================
% L'exécution
% =====================================================================================================================

% les contextes que lisent les effets : langue du texte, deux atomes nom ou plus, mode de l'instance
contexte(Inst) :-
    retractall(mk_lt_(_)), retractall(mk_deux_noms_(_)), retractall(mk5_mode(_)),
    get_dict(lt, Inst, LT), assertz(mk_lt_(LT)),
    get_dict(requete, Inst, requete(_, F)), compte_noms(F, N),
    ( N >= 2 -> assertz(mk_deux_noms_(oui)) ; true ),
    get_dict(mode, Inst, Mode), assertz(mk5_mode(Mode)).
compte_noms(F, N) :- findall(x, sous_terme_nom(F), L), length(L, N).
sous_terme_nom(F) :- sub_term(T, F), nonvar(T), T = nom(_, _).

ops([mk1, mk2, mk3, mk4, mk5, mk6, mk7, mk8, mk9, mk10, mk11]).

executer_op(Op, Base, ObsB, Res) :-
    get_dict(id, Base, Id),
    findall(Res1, ( sites(Op, Base, Site0), executer_site(Op, Base, ObsB, Id, Site0, Res1) ), Res).

executer_site(Op, Base, ObsB, Id, site(Desc, M2, Cible), r(Op, Id, Desc, Verdict, Mordant)) :-
    (   Op == mk10 -> Mut0 = M2                    % M2 est déjà l'instance (graphe échangé)
    ;   Op == mk11 -> Mut0 = M2
    ;   put_dict(marques, Base, M2, Mut0) ),
    format(atom(IdM), "~w@~w#~w", [Id, Op, Desc]),
    put_dict(id, Mut0, IdM, Mut),
    contexte(Mut),
    ksa_mk_instance(Mut, ObsM),
    (   Op == mk11 -> Site = site(Desc, Mut, Cible) ; Site = site(Desc, M2, Cible) ),
    (   catch(effet(Op, Site, ObsB, ObsM, Vs), Ex, Vs = [exception(Ex)]) -> true ; Vs = [effet_echoue] ),
    (   Vs == [] -> Verdict = conforme
    ;   forall(member(V, Vs), ( V = plus_fort_litteral(_, _) ; V = plus_fort_f26(_, _) )) -> Verdict = ecart_spec(Vs)
    ;   Verdict = violation(Vs) ),
    (   mordant(ObsB, ObsM) -> Mordant = oui ; Mordant = non ).

mordant(obs(E1, S1, P1, Po1, _, _, _), obs(E2, S2, P2, Po2, _, _, _)) :- ( E1 \== E2 ; S1 \== S2 ; P1 \== P2 ; Po1 \== Po2 ), !.

% les opérateurs qui supposent une base valide
base_requise(Op) :- Op \== mk8.

instances_de_base(Opts, Insts) :-
    findall(I, ( memberchk(ksa1, Opts), ksa_instances_ksa1(Is), member(I, Is), get_dict(inc, I, none), get_dict(politique, I, historique) ), I1),
    findall(I, ( memberchk(generes, Opts), memberchk(graines(Gs), Opts), memberchk(familles(Fs), Opts), memberchk(n(N), Opts),
                 member(F, Fs), member(G, Gs), N1 is N - 1, between(0, N1, Ix), member(M, [complet, attestees_seules]),
                 ksa_instance_generee(F, G, Ix, M, I) ), I2),
    append(I1, I2, Insts).

main :-
    current_prolog_flag(argv, Argv), options(Argv, Opts0),
    defauts(Opts0, Opts),
    ( getenv('OEDIPAMAAS_KSA_MK_GRAINE', GA), atom_number(GA, GP) -> true ; GP = 20261217 ),
    retractall(graine_perm(_)), assertz(graine_perm(GP)),
    ksa_instances:ksa_charger_cas,
    memberchk(ops(Ops), Opts),
    instances_de_base(Opts, Insts),
    (   memberchk(sortie(F), Opts) -> open(F, write, S, [encoding(utf8)]) ; S = user_output ),
    forall(member(Inst, Insts),
           (   contexte(Inst), ksa_mk_instance(Inst, ObsB),
               forall(( member(Op, Ops), ( base_requise(Op) -> ObsB = obs(none, _, _, _, _, _, _) ; true ) ),
                      (   executer_op(Op, Inst, ObsB, Rs),
                          forall(member(r(O, Id, D, V, Mo), Rs), ecrire(S, O, Id, D, V, Mo)) )) )),
    ( S == user_output -> true ; close(S) ),
    format(user_error, "graine de permutation : ~w~n", [GP]).

ecrire(S, Op, Id, Desc, Verdict, Mordant) :-
    (   Verdict == conforme -> V = "conforme", R = []
    ;   Verdict = violation(Vs) -> V = "violation", maplist([X, T]>>format(string(T), "~q", [X]), Vs, R)
    ;   Verdict = ecart_spec(Vs), V = "ecart_spec", maplist([X, T]>>format(string(T), "~q", [X]), Vs, R) ),
    json_write_dict(S, _{op: Op, instance: Id, site: Desc, verdict: V, mordant: Mordant, raisons: R}, [width(0)]), nl(S).

defauts(Opts0, Opts) :-
    ( memberchk(familles(_), Opts0) -> Opts1 = Opts0 ; ksa_familles(Fs), Opts1 = [familles(Fs)|Opts0] ),
    ( memberchk(graines(_), Opts1) -> Opts2 = Opts1 ; Opts2 = [graines([17120001])|Opts1] ),
    ( memberchk(n(_), Opts2) -> Opts3 = Opts2 ; Opts3 = [n(100)|Opts2] ),
    ( memberchk(ops(_), Opts3) -> Opts4 = Opts3 ; ops(Os), Opts4 = [ops(Os)|Opts3] ),
    (   ( memberchk(ksa1, Opts4) ; memberchk(generes, Opts4) ) -> Opts = Opts4 ; Opts = [ksa1, generes|Opts4] ).

options([], []).
options(['--ksa1'|T], [ksa1|O]) :- !, options(T, O).
options(['--generes'|T], [generes|O]) :- !, options(T, O).
options(['--n', A|T], [n(N)|O]) :- !, atom_number(A, N), integer(N), N > 0, options(T, O).
options(['--sortie', F|T], [sortie(F)|O]) :- !, options(T, O).
options(['--graines', A|T], [graines(Gs)|O]) :- !, atomic_list_concat(Ps, ',', A), maplist(atom_number, Ps, Gs), options(T, O).
options(['--familles', A|T], [familles(Fs)|O]) :- !, atomic_list_concat(Fs, ',', A), options(T, O).
options(['--ops', A|T], [ops(Os)|O]) :- !, atomic_list_concat(Os, ',', A), options(T, O).
options([X|_], _) :- domain_error(option_de_ksa_mk, X).
