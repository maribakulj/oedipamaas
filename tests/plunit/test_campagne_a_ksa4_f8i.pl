:- encoding(utf8).
/*  KSA-4 : la famille f8i du générateur de la campagne A (le déblocage d'INC-6 par un alias réfuté) et son classement par le juge.

    SPÉCIFICATION : /home/user/donnees/etudes/arbitrages_ca_1912/AMENDEMENT_CAMPAGNE_A_V2.md, § 3.1 (famille F8i), § 3.3 (versionnage : KSA-4 = KSA-3 + F8i),
    § 2.5 (CF-07 à CF-11) ; SPEC_CE.md, § 7 (la garde C_E marque toute conclusion établie sans hypothèse obtenue par un alias réfuté).
    Les propriétés de f8i sont recalculées ICI sur les marques des cas (sans lire une sortie du noyau, ni les drapeaux du générateur) ; les 30
    empreintes de f1 à f10 sont celles de KSA-3, calculées AVANT l'ajout de f8i (tous les indices des trois graines) : « leurs cas, à graine et indice
    égaux, restent identiques » (§ 3.1).

    Graine : OEDIPAMAAS_KSA_F8I_GRAINE (un entier) remplace la graine fixe 17120009 des propriétés générales de f8i ; la valeur utilisée est écrite en
    cas d'échec. OEDIPAMAAS_KSA_F8I_N (défaut 400) : le nombre d'indices par graine des propriétés ; OEDIPAMAAS_KSA_F8I_JUGE (défaut 80) : le nombre
    d'instances jouées sur le noyau pour la classification du juge et le marquage par C_E.

    Groupes :
      f8i_ksa3_inchange    les 30 empreintes de f1 à f10 (tous les indices) ; ksa_familles/1 reste KSA-3 ; les bornes des autres familles
      f8i_modele           le modèle de § 3.1 : clés closes, i_a partagé, individus propres, conflit, seconde entité, requêtes, graphe
      f8i_variantes        chaque variante au moins 5 % (mesurée sur les marques) et cohérente avec l'étiquette du générateur
      f8i_validite         effectif 1000, K valide dans les deux modes, bornes d'O2 (dérogation déclarée), métadonnée conflit_declare, déterminisme
      f8i_jeu              étiquettes KSA-3 / KSA-4, export, manifeste, vérification aller-retour de la CLI
      f8i_juge             « K plus fort que K⁻ » : L-INC6 pour f8i, limite B5 pour f8, escalade pour une autre famille ; C_E marque ce que le juge classe  */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(json)).
:- use_module('campagne_a/ksa_gen').
:- use_module('campagne_a/ksa_k').
:- use_module('campagne_a/ksa_struct').
:- use_module('campagne_a/ksa_instances').
:- use_module('campagne_a/ksa_juge', []).
:- use_module('campagne_a/ksa_sortie').
:- use_module('campagne_a/ksa_cas4').

:- set_test_options([output(on_failure)]).

% =====================================================================================================================
% Les empreintes de KSA-3 : le SHA-256 de la suite des ksa_empreinte_cas/2 de tous les indices (méthode du manifeste de ksa_cli.pl),
% calculées avant l'ajout de f8i
% =====================================================================================================================
empreinte_famille(f1, 17120001, 1000, 'cee765180a7bd022fb92f7b14b26bb05f2b4ca3e1838b809b42c70f3954b945e').
empreinte_famille(f1, 17120002, 1000, '8305817087af20d5ec3b9250cb5d16b1e4c6de5addd8f466a4d000218b3c9dde').
empreinte_famille(f1, 17120003, 1000, 'b4ea1b6e36438f0284391837dbd97d46c35cd56f54dbfc6ecf6fd65f1c02387d').
empreinte_famille(f2, 17120001, 1000, '4e57dea5b418336e9e9b106c15525098baa244aab430c7f4e480ebda5d793239').
empreinte_famille(f2, 17120002, 1000, '717bd04610e5562efa80bafb1d8e713f4cebf6c637ad131ad26eeb9f50f0506d').
empreinte_famille(f2, 17120003, 1000, '7fa6a92f6c92c4bc04fe87d4bd3c2c800fda3d6216b8a9c3a6f9818b2a4afa47').
empreinte_famille(f3, 17120001, 1000, '24ba5c9ad79758fb58bc8fc70430fb1bc52512c7f2e7acd73545e04e373bdcf1').
empreinte_famille(f3, 17120002, 1000, '0fe8ff42d3b227cfb89b02a4e2ea6e1b1f8a0c88360dec85d305c54ae130cf01').
empreinte_famille(f3, 17120003, 1000, '86ed2e8cbc8d5aa8b9cd66a78718f4be9dd5f0ce241b43c7787d98f088aeb1fd').
empreinte_famille(f4, 17120001, 1000, 'a41dcbccfa831693315c7742594ac6773802eaac76e034de9d88f08585c3b456').
empreinte_famille(f4, 17120002, 1000, 'b4e4c5e3d03c1fb4df4e4d447e79831a03ada9ba5a3297e61a3f6b58ee84fa47').
empreinte_famille(f4, 17120003, 1000, '9a87ffffb0e17206b7cfe14e272f76f421041560c80cc84ab5356a30571c7a37').
empreinte_famille(f5, 17120001, 1000, 'e6170de82670e433a13b5b500469d4cac905839b4c27ad3e572d871c212faaa3').
empreinte_famille(f5, 17120002, 1000, 'b19e67abce1f6236845a0a23e25687e160980c163bca44d62ac3f64bcdb9e339').
empreinte_famille(f5, 17120003, 1000, 'aa66b9e8983799bd34d7cd94d3ba9ea71f1a4f09278eceec1fe349673ade8033').
empreinte_famille(f6, 17120001, 1000, '714b2d24666a190d473dd9781905584dbb944237335616b807b12a581c9c1016').
empreinte_famille(f6, 17120002, 1000, '55e6577d6e7b01cfecbd4d3eec227734dc6845b71fc766469c31aa07d98e8c40').
empreinte_famille(f6, 17120003, 1000, '62aa833b5a33e86886c854f9e586a7ceaaec3b27f65de0f5d633b5cc29a571bc').
empreinte_famille(f7, 17120001, 1000, '4fdc758832302409e96c941f45a71df92eeaa17b8fa90c0ada46c4338efe4ef0').
empreinte_famille(f7, 17120002, 1000, 'e284928087b2c11a19a982470ce6764e72e8fec9e50817f848883b300d01604e').
empreinte_famille(f7, 17120003, 1000, '9d48447a557e45e8c2c0931c3bf85b368b474bdee68b11fb26afb6efca1fd3ae').
empreinte_famille(f8, 17120001, 1000, '911d127127e9da25fd4121128b3b373c8f8cad5710e51d0a7e2d11ea11028017').
empreinte_famille(f8, 17120002, 1000, '8bc51a33d8d5405a878261593f26d52b828b5150c42e2c83c660f51c7eff780e').
empreinte_famille(f8, 17120003, 1000, 'b581a24624e4c19b814062a410e388ae4656fee4c761383173a7dcf9a965b58a').
empreinte_famille(f9, 17120001, 1000, 'f9b5e1b8e14ab096b382b3e7d0a65e348116c200bb0dc0fa466049ed0adf1454').
empreinte_famille(f9, 17120002, 1000, '946720059f6882d7b1684be589134ca9690b99954e8a60373dca1d6d9de33ece').
empreinte_famille(f9, 17120003, 1000, 'd5fb0e605016e6a7b7255c3d746fa829181aabb6fec9a78f8bfe2cc120c6c18e').
empreinte_famille(f10, 17120001, 300, '441a7db3b6c249a232c996ecdece7da6ff11d909b6b354ee4643ca45f54d2f68').
empreinte_famille(f10, 17120002, 300, '6ac6561e90fce3a7c1a4e66c5be430d923501fce5bee5577c92ddbae04857fe8').
empreinte_famille(f10, 17120003, 300, '999790aa7412296e2af755b5524c1f8c4a5af922c1070fa9a175d81586a717df').

% =====================================================================================================================
% Les réglages et les aides
% =====================================================================================================================

graine_f8i(G) :-
    (   getenv('OEDIPAMAAS_KSA_F8I_GRAINE', A), atom_number(A, G0), integer(G0) -> G = G0 ; G = 17120009 ).
n_f8i(N) :- ( getenv('OEDIPAMAAS_KSA_F8I_N', A), atom_number(A, N0), integer(N0), N0 > 0 -> N = N0 ; N = 400 ).
n_juge(N) :- ( getenv('OEDIPAMAAS_KSA_F8I_JUGE', A), atom_number(A, N0), integer(N0), N0 > 0 -> N = N0 ; N = 80 ).

% les graines des propriétés : les trois de KSA-3 et celle de l'environnement (ou la fixe)
graines_de_proprietes(Gs) :- ksa_graines(G3), graine_f8i(G), append(G3, [G], Gs).

% un cas de f8i : cas(Marques, Graphe, Requete, Variante)
cas_f8i(G, I, gcas(Id, Fam, Ms, LT, LQ, Gr, Rq, Meta)) :- ksa_gen_cas(f8i, G, I, gcas(Id, Fam, Ms, LT, LQ, Gr, Rq, Meta)).

% le fait d'une marque (écrit ici : la forme des marques est dans ksa_k.pl, § marques)
fait_de(att(F, _), F).
fait_de(prop(F, _), F).
fait_de(cont(F, _), F).
fait_de(post(_, F, _), F).
faits(Ms, Fs) :- findall(F, ( member(M, Ms), fait_de(M, F) ), Fs).

certaine(att(_, _)).
certaine(post(_, _, _)).
% les alias non certains : les arêtes que le conflit réfute
aretes_non_certaines(Ms, As) :- findall(A-B, ( member(M, Ms), ( M = prop(alias(A, B), _) ; M = cont(alias(A, B), _) ) ), As).
aretes_certaines(Ms, As) :- findall(A-B, ( member(M, Ms), certaine(M), M \= conflit_declare(_, _, _), fait_de(M, alias(A, B)) ), As).
distincts_de(Ms, Ds) :- findall(A-B, ( member(M, Ms), fait_de(M, distincts(A, B, _)) ), Ds).

% les clés closes (ordre d'apparition) et le domaine de chacune (les individus désignés, triés)
cles_closes(Ms, Cs) :- faits(Ms, Fs), findall(C, member(exhaustif(designe(_, C)), Fs), Cs).
domaine(Ms, C, Dom) :- faits(Ms, Fs), findall(I, member(designe(_, C, I), Fs), D0), sort(D0, Dom).

% la composante connexe d'un individu par les alias (certains ou non), non orientés
composante(Ms, X, Comp) :-
    findall(A-B, ( member(M, Ms), fait_de(M, alias(A, B)) ), Es),
    comp_([X], Es, [X], Comp0), sort(Comp0, Comp).
comp_([], _, Vu, Vu).
comp_([X|Q], Es, Vu, Comp) :-
    findall(Y, ( member(E, Es), ( E = X-Y ; E = Y-X ), \+ memberchk(Y, Vu) ), Ys0), sort(Ys0, Ys),
    append(Vu, Ys, Vu1), append(Q, Ys, Q1), comp_(Q1, Es, Vu1, Comp).

% les noms de l'entité e1 puis de e2, en clés (le graphe écrit les noms en minuscules, la clé en majuscules)
cles_du_graphe(Gr, K1s, K2s) :-
    findall(K, ( member(nom(_, e1, N, _), Gr), upcase_atom(N, K) ), K1s),
    findall(K, ( member(nom(_, e2, N, _), Gr), upcase_atom(N, K) ), K2s).

% les classes d'alias certains et les arêtes d'alias non certaines réfutées, recalculées ICI (sans ksa_struct) : K⁻ = K sans ces arêtes
classe_certaine(Ms, X, Cl) :-
    aretes_certaines(Ms, AC), cl_([X], AC, [X], Cl0), sort(Cl0, Cl).
cl_([], _, Vu, Vu).
cl_([X|Q], Es, Vu, R) :-
    findall(Y, ( member(E, Es), ( E = X-Y ; E = Y-X ), \+ memberchk(Y, Vu) ), Ys0), sort(Ys0, Ys),
    append(Vu, Ys, Vu1), append(Q, Ys, Q1), cl_(Q1, Es, Vu1, R).
separees_par_distincts(Ms, ClA, ClB) :-
    distincts_de(Ms, Ds), member(U-V, Ds), ( memberchk(U, ClA), memberchk(V, ClB) ; memberchk(V, ClA), memberchk(U, ClB) ), !.
% les arêtes d'alias non certaines réfutées : leurs deux classes d'alias certains sont séparées par un distincts certain
aretes_refutees_locales(Ms, Rs) :-
    aretes_non_certaines(Ms, ANC),
    findall(A-B, ( member(A-B, ANC), classe_certaine(Ms, A, CA), classe_certaine(Ms, B, CB), CA \== CB, separees_par_distincts(Ms, CA, CB) ), Rs0),
    sort(Rs0, Rs).
% un chemin d'alias (certains ou non, sans les arêtes réfutées) relie les deux extrémités d'un distincts certain : le chemin réfuté qui reste dans K⁻
chemin_reste(Ms) :-
    aretes_refutees_locales(Ms, Rs),
    findall(A-B, ( member(M, Ms), fait_de(M, alias(A, B)), \+ ( member(U-V, Rs), ( U-V == A-B ; U-V == B-A ) ) ), Es),
    distincts_de(Ms, Ds),
    member(U1-V1, Ds), comp_([U1], Es, [U1], Comp), memberchk(V1, Comp), !.

% la variante, classée d'après les marques seulement (sans lire l'étiquette du générateur)
variante_independante(Ms, V) :-
    distincts_de(Ms, Ds), aretes_non_certaines(Ms, ANC), aretes_certaines(Ms, AC), aretes_refutees_locales(Ms, Rs),
    (   Ds == [] -> V = sans_conflit
    ;   Rs == [], chemin_reste(Ms) -> V = chemin_sans_arete
    ;   chemin_reste(Ms) -> V = chemin_parallele
    ;   AC \== [] -> V = direct_par_pas_certain
    ;   length(ANC, N), N >= 3 -> V = chemin
    ;   member(A-B, ANC), A-B == i_a-i_r -> V = non_vide
    ;   V = direct ).

% le motif de la requête
motif_requete(requete(_, et(As)), M) :-
    (   As = [nom(v(x), [_]), nom(v(x), [_]), nom(v(y), [_]), distincts(v(x), v(y))] -> M = deux_variables
    ;   As = [nom(v(x), [_]), nom(v(x), [_])] -> M = une_variable
    ;   M = autre ).

part(Tous, Pred, Part) :- include(Pred, Tous, Ok), length(Ok, N), length(Tous, T), T > 0, Part is N / T.

% tous les cas d'une graine : une liste
cas_de(G, N, Cas) :- N1 is N - 1, findall(C, ( between(0, N1, I), cas_f8i(G, I, C) ), Cas).

% =====================================================================================================================
:- begin_tests(f8i_ksa3_inchange).

% § 3.1 : « leurs cas, à graine et indice égaux, restent identiques (mêmes empreintes ksa_empreinte_cas/2) » : les 30 empreintes de famille
% (le SHA-256 de la suite des empreintes de TOUS les indices), calculées avant f8i
test(empreintes_de_f1_a_f10_identiques, [forall(empreinte_famille(F, G, N, Attendu))]) :-
    ksa_effectif(F, N),
    N1 is N - 1,
    findall(H, ( between(0, N1, I), ksa_gen_cas(F, G, I, C), ksa_empreinte_cas(C, H) ), Hs),
    atomic_list_concat(Hs, ',', T), sha_hash(T, Hash, [algorithm(sha256)]), hash_atom(Hash, Emp),
    (   Emp == Attendu -> true
    ;   format(user_error, "ECART d'empreinte : ~w graine ~w attendu ~w obtenu ~w~n", [F, G, Attendu, Emp]), fail ).

% le négatif de la propriété : l'empreinte d'un cas dépend bien du cas (un cas voisin ne donne pas la même)
test(les_empreintes_distinguent_les_cas) :-
    ksa_gen_cas(f1, 17120001, 0, C0), ksa_gen_cas(f1, 17120001, 1, C1),
    ksa_empreinte_cas(C0, H0), ksa_empreinte_cas(C1, H1), assertion(H0 \== H1).

test(ksa3_ne_contient_pas_f8i) :-
    ksa_familles(Fs), assertion(Fs == [f1, f2, f3, f4, f5, f6, f7, f8, f9, f10]), assertion(\+ memberchk(f8i, Fs)).

test(ksa4_est_ksa3_plus_f8i) :-
    ksa_familles(F3), ksa_familles_ksa4(F4), append(F3, [f8i], F4Att), assertion(F4 == F4Att).

% § 3.1 : f8i est une sous-famille de F8 : ses cas portent l'étiquette de la famille f8i, jamais celle d'une famille de KSA-3
test(les_cas_de_f8i_portent_la_famille_f8i) :-
    forall(between(0, 20, I), ( cas_f8i(17120001, I, gcas(_, Fam, _, _, _, _, _, _)), assertion(Fam == f8i) )).

% les bornes d'O2 des autres familles ne changent pas : la dérogation de f8i (atomes de requête) ne s'étend à aucune
test(derogation_de_bornes_propre_a_f8i) :-
    ksa_familles(Fs),
    forall(( member(F, Fs), F \== f10, between(0, 40, I) ),
           (   ksa_gen_cas(F, 17120001, I, gcas(_, _, M, LT, LQ, G, R, _)),
               ksa_bornes(M, LT, LQ, G, R, D0), ksa_bornes_famille(F, M, LT, LQ, G, R, D1),
               assertion(D0 == D1) )).

% la dérogation est exactement celle de la requête Q6 : 4 atomes pour une borne de 3, et rien d'autre
test(derogation_de_f8i_est_celle_de_q6) :-
    forall(between(0, 60, I),
           (   cas_f8i(17120001, I, gcas(_, _, M, LT, LQ, G, R, _)),
               ksa_bornes(M, LT, LQ, G, R, D0), ksa_bornes_famille(f8i, M, LT, LQ, G, R, D1),
               assertion(D1 == []),
               motif_requete(R, Mo),
               (   Mo == deux_variables -> assertion(D0 == [depasse(atomes_de_requete, 4, 3)])
               ;   assertion(D0 == []) ) )).

:- end_tests(f8i_ksa3_inchange).

% =====================================================================================================================
:- begin_tests(f8i_modele).

% § 3.1 : « deux à trois clés closes partageant un individu i_a »
test(cles_closes_partageant_i_a, [forall(member(G, [17120001, 17120002, 17120003]))]) :-
    cas_de(G, 300, Cas),
    forall(member(gcas(Id, _, Ms, _, _, _, _, _), Cas),
           (   cles_closes(Ms, Cs), length(Cs, N),
               (   between(2, 3, N) -> true ; format(user_error, "~w : ~w clés closes~n", [Id, N]), fail ),
               forall(member(C, Cs), ( domaine(Ms, C, Dom), assertion(memberchk(i_a, Dom)) )) )).

% « des individus propres à chaque clé » : les deux premières clés ont chacune un individu que l'autre n'a pas (et qui n'est pas i_a)
test(individus_propres, [forall(member(G, [17120001, 17120002, 17120003]))]) :-
    cas_de(G, 300, Cas),
    forall(member(gcas(Id, _, Ms, _, _, _, _, _), Cas),
           (   cles_closes(Ms, [C1, C2|_]), domaine(Ms, C1, D1), domaine(Ms, C2, D2),
               findall(I, ( member(I, D1), I \== i_a, \+ memberchk(I, D2) ), P1),
               findall(I, ( member(I, D2), I \== i_a, \+ memberchk(I, D1) ), P2),
               (   P1 \== [], P2 \== [] -> true ; format(user_error, "~w : pas d'individu propre (~w, ~w)~n", [Id, D1, D2]), fail ) )).

% « une seconde entité distinguée nommée par une clé close sur {i_a} seul ou sur {i_a, i_r} »
test(seconde_entite_close_sur_i_a_ou_i_a_i_r, [forall(member(G, [17120001, 17120002, 17120003]))]) :-
    cas_de(G, 300, Cas),
    forall(member(gcas(Id, _, Ms, _, _, Gr, _, _), Cas),
           (   cles_du_graphe(Gr, _, [K2]), cles_closes(Ms, Cs), assertion(memberchk(K2, Cs)),
               domaine(Ms, K2, Dom),
               (   ( Dom == [i_a] ; Dom == [i_a, i_r] ) -> true ; format(user_error, "~w : seconde entité ~w~n", [Id, Dom]), fail ),
               assertion(memberchk(distinct(e1, e2), Gr)) )).

% le graphe : une première entité à deux noms (les deux premières clés), une seconde à un nom (la clé de la seconde entité)
test(le_graphe_a_deux_entites_distinguees, [forall(member(G, [17120001, 17120002, 17120003]))]) :-
    cas_de(G, 200, Cas),
    forall(member(gcas(_, _, Ms, _, _, Gr, _, _), Cas),
           (   cles_du_graphe(Gr, K1s, K2s), cles_closes(Ms, Cs),
               assertion(length(K1s, 2)), assertion(length(K2s, 1)),
               assertion(length(Cs, 3)), append(K1s, K2s, Toutes), msort(Toutes, T1), msort(Cs, T2), assertion(T1 == T2),
               findall(E, member(entite(E, _, _), Gr), Es), assertion(Es == [e1, e2]) )).

% le conflit : sauf pour le témoin (sans conflit), un conflit entre les individus propres. Les alias relient i_p à i_q, et une distinction certaine (U, V) tombe
% dans la même composante : c'est le cas de CF-07 (direct), de CF-09 (chemin : (m, n) au milieu) et du pas certain.
test(conflit_entre_individus_propres, [forall(member(G, [17120001, 17120002, 17120003]))]) :-
    cas_de(G, 300, Cas),
    forall(member(gcas(Id, _, Ms, _, _, _, _, _), Cas),
           (   distincts_de(Ms, Ds),
               (   Ds == [] -> true
               ;   cles_closes(Ms, [C1, C2|_]), domaine(Ms, C1, D1), domaine(Ms, C2, D2),
                   member(P, D1), P \== i_a, \+ memberchk(P, D2), member(Q, D2), Q \== i_a, \+ memberchk(Q, D1), !,
                   composante(Ms, P, Comp),
                   (   memberchk(Q, Comp), member(U-V, Ds), memberchk(U, Comp), memberchk(V, Comp)
                   ->  true
                   ;   format(user_error, "~w : pas de conflit entre ~w et ~w (composante ~w, distincts ~w)~n", [Id, P, Q, Comp, Ds]), fail ) ) )).

% le négatif : une distinction « sans alias » ne fait pas un conflit ; le témoin n'a ni distinction ni arête déclarée
test(le_temoin_sans_conflit_n_a_pas_de_distinction, [forall(member(G, [17120001, 17120002, 17120003]))]) :-
    cas_de(G, 300, Cas),
    include([gcas(_, _, Ms, _, _, _, _, _)]>>( distincts_de(Ms, []) ), Cas, Sans),
    assertion(Sans \== []),
    forall(member(gcas(Id, _, Ms, _, _, _, _, _), Sans),
           (   assertion(\+ memberchk(conflit_declare(_, _, _), Ms)),
               ( ksa_struct:ksa_conflits(Ms, Cs), Cs == [] -> true ; format(user_error, "~w : conflit dans un témoin~n", [Id]), fail ) )).

% la requête : à deux variables (motif Q6) ou à une variable (motif CF-01), sur les clés closes du cas
test(requete_q6_ou_cf01, [forall(member(G, [17120001, 17120002, 17120003]))]) :-
    cas_de(G, 300, Cas),
    forall(member(gcas(Id, _, Ms, _, _, Gr, R, _), Cas),
           (   cles_closes(Ms, Cs), cles_du_graphe(Gr, [K1, K2], [K3]),
               R = requete(_, et(As)),
               (   As == [nom(v(x), [K1]), nom(v(x), [K2]), nom(v(y), [K3]), distincts(v(x), v(y))] -> true
               ;   As == [nom(v(x), [K1]), nom(v(x), [K2])] -> true
               ;   format(user_error, "~w : requête hors des deux motifs : ~q~n", [Id, R]), fail ),
               assertion(subset([K1, K2, K3], Cs)) )).

% une requête hors motif est refusée par la mesure (le motif « autre » n'apparaît jamais)
test(aucune_requete_hors_motif) :-
    cas_de(17120001, 300, Cas),
    forall(member(gcas(_, _, _, _, _, _, R, _), Cas), ( motif_requete(R, M), assertion(M \== autre) )).

% les langues : f8i est en anglais (comme les témoins CF-07 à CF-09)
test(langues_en) :-
    cas_de(17120001, 100, Cas),
    forall(member(gcas(_, _, _, LT, LQ, _, _, _), Cas), ( assertion(LT == en), assertion(LQ == en) )).

:- end_tests(f8i_modele).

% =====================================================================================================================
:- begin_tests(f8i_variantes).

% § 3.1 : « chacune ≥ 5 % des cas » : direct isolé, chemin, non vide, chemin réfuté sans arête réfutée (X1), sans conflit (le témoin) ; plus X2 (le chemin
% parallèle) ; classées d'après les marques
test(chaque_variante_au_moins_5_pour_cent, [forall(member(G, [17120001, 17120002, 17120003]))]) :-
    cas_cas_variantes(G, Vs),
    forall(member(V, [direct, chemin, non_vide, sans_conflit, chemin_sans_arete, chemin_parallele]),
           (   part(Vs, ==(V), P),
               (   P >= 0.05 -> true ; format(user_error, "variante ~w : ~3f des cas (graine ~w)~n", [V, P, G]), fail ) )).

test(le_conflit_direct_par_un_pas_certain_est_couvert, [forall(member(G, [17120001, 17120002, 17120003]))]) :-
    cas_cas_variantes(G, Vs), part(Vs, ==(direct_par_pas_certain), P), assertion(P >= 0.05).

% l'étiquette du générateur concorde avec la classification d'après les marques (un écart serait une étiquette fausse)
test(etiquette_concorde_avec_les_marques, [forall(member(G, [17120001, 17120002, 17120003]))]) :-
    cas_de(G, 300, Cas),
    forall(member(gcas(Id, _, Ms, _, _, _, _, [variante(v(Forme, _))]), Cas),
           (   variante_independante(Ms, V),
               (   V == Forme -> true ; format(user_error, "~w : étiquette ~w, marques ~w~n", [Id, Forme, V]), fail ) )).

% les deux motifs de requête : chacun au moins 5 %
test(chaque_motif_de_requete_au_moins_5_pour_cent, [forall(member(G, [17120001, 17120002, 17120003]))]) :-
    cas_de(G, 400, Cas), findall(M, ( member(gcas(_, _, _, _, _, _, R, _), Cas), motif_requete(R, M) ), Ms),
    forall(member(M, [deux_variables, une_variable]), ( part(Ms, ==(M), P), assertion(P >= 0.05) )).

% la seconde entité close sur {i_a} seul ET sur {i_a, i_r} : chacune au moins 5 %
test(seconde_entite_aux_deux_domaines, [forall(member(G, [17120001, 17120002, 17120003]))]) :-
    cas_de(G, 400, Cas),
    findall(D, ( member(gcas(_, _, Ms, _, _, Gr, _, _), Cas), cles_du_graphe(Gr, _, [K]), domaine(Ms, K, D) ), Ds),
    forall(member(D, [[i_a], [i_a, i_r]]), ( part(Ds, ==(D), P), assertion(P >= 0.05) )).

% la clôture postulée (post) et la clôture attestée (att) : les deux apparaissent (le type de la preuve de clôture varie)
test(clotures_attestees_et_postulees) :-
    cas_de(17120001, 400, Cas),
    findall(T, ( member(gcas(_, _, Ms, _, _, _, _, _), Cas), member(M, Ms), fait_de(M, exhaustif(_)), functor(M, T, _) ), Ts),
    assertion(memberchk(att, Ts)), assertion(memberchk(post, Ts)).

% le négatif : le classeur indépendant ne fabrique pas de variante (sur un cas écrit à la main, un témoin et un direct)
test(classeur_sur_des_marques_ecrites_a_la_main) :-
    Temoin = [att(designe(en, 'A', i_a), r1), prop(alias(i_p, i_q), r2)],
    Direct = [att(distincts(i_p, i_q, src), r1), prop(alias(i_p, i_q), r2)],
    Chemin = [prop(alias(i_p, i_m), r1), prop(alias(i_m, i_n), r2), prop(alias(i_n, i_q), r3), att(distincts(i_m, i_n, src), r4)],
    X1 = [prop(alias(i_p, i_m), r1), prop(alias(i_m, i_q), r2), att(distincts(i_p, i_q, src), r3)],
    X2 = [prop(alias(i_p, i_u), r5), prop(alias(i_u, i_q), r6), att(distincts(i_p, i_q, src2), r7)|Chemin],
    variante_independante(Temoin, V1), variante_independante(Direct, V2), variante_independante(Chemin, V3),
    variante_independante(X1, V4), variante_independante(X2, V5),
    assertion([V1, V2, V3, V4, V5] == [sans_conflit, direct, chemin, chemin_sans_arete, chemin_parallele]).

cas_cas_variantes(G, Vs) :-
    n_f8i(N), N1 is max(N, 300), cas_de(G, N1, Cas),
    findall(V, ( member(gcas(_, _, Ms, _, _, _, _, _), Cas), variante_independante(Ms, V) ), Vs).

% X1 (revue du 20/12) : p ~ m ~ q et distincts(p, q) entre les individus propres : aucune arête réfutée (K = K⁻), aucun conflit déclaré, un chemin réfuté qui reste ;
% les alias (p, m) et (m, q) sont non certains et aucun n'a ses deux extrémités séparées
test(x1_chemin_refute_sans_arete_refutee, [forall(member(G, [17120001, 17120002, 17120003]))]) :-
    cas_de(G, 400, Cas),
    include([gcas(_, _, Ms, _, _, _, _, _)]>>( variante_independante(Ms, chemin_sans_arete) ), Cas, X1s),
    length(X1s, N), assertion(N >= 20),
    forall(member(gcas(Id, _, Ms, _, _, _, _, _), X1s),
           (   aretes_refutees_locales(Ms, Rs), assertion(Rs == []),
               assertion(\+ memberchk(conflit_declare(_, _, _), Ms)),
               ( ksa_struct:ksa_conflits(Ms, Cs), Cs == [] -> true ; format(user_error, "~w : conflit dans X1~n", [Id]), fail ),
               aretes_non_certaines(Ms, ANC), assertion(msort(ANC, [i_m-i_q, i_p-i_m])),
               assertion(chemin_reste(Ms)),
               distincts_de(Ms, Ds), assertion(Ds == [i_p-i_q]) )).

% X2 : le chemin de CF-09 (arête réfutée (m, n)) et, à côté, p ~ u ~ q avec distincts(p, q) : une arête réfutée, et un chemin réfuté qui reste dans K⁻
test(x2_arete_refutee_et_chemin_parallele_reste, [forall(member(G, [17120001, 17120002, 17120003]))]) :-
    cas_de(G, 400, Cas),
    include([gcas(_, _, Ms, _, _, _, _, _)]>>( variante_independante(Ms, chemin_parallele) ), Cas, X2s),
    length(X2s, N), assertion(N >= 20),
    forall(member(gcas(Id, _, Ms, _, _, _, _, _), X2s),
           (   aretes_refutees_locales(Ms, Rs), assertion(Rs == [i_m-i_n]),
               assertion(memberchk(conflit_declare(i_m, i_n, chemin), Ms)),
               assertion(chemin_reste(Ms)),
               ( ksa_struct:ksa_conflits(Ms, Cs), Cs = [conflit(i_m, i_n, chemin)] -> true ; format(user_error, "~w : conflits ~w~n", [Id, Cs]), fail ) )).

% le négatif : les autres variantes n'ont aucun chemin réfuté dans K⁻ (leur arête réfutée, retirée, sépare les composantes) ; le témoin n'a aucune distinction
test(les_autres_variantes_n_ont_pas_de_chemin_reste, [forall(member(G, [17120001, 17120002, 17120003]))]) :-
    cas_de(G, 400, Cas),
    forall(( member(gcas(Id, _, Ms, _, _, _, _, _), Cas), variante_independante(Ms, V), \+ memberchk(V, [chemin_sans_arete, chemin_parallele]) ),
           (   \+ chemin_reste(Ms) -> true ; format(user_error, "~w (~w) : chemin réfuté restant~n", [Id, V]), fail )).

% la structure du générateur (ksa_struct) et le recalcul local s'accordent sur le chemin réfuté restant, sur chaque cas
test(chemin_refute_restant_concorde_avec_le_recalcul_local, [forall(member(G, [17120001, 17120002, 17120003]))]) :-
    cas_de(G, 400, Cas),
    forall(member(gcas(Id, _, Ms, _, _, _, _, _), Cas),
           (   ( ksa_struct:ksa_chemin_refute_restant(Ms) -> A = oui ; A = non ),
               ( chemin_reste(Ms) -> B = oui ; B = non ),
               ( A == B -> true ; format(user_error, "~w : ksa_struct ~w, local ~w~n", [Id, A, B]), fail ) )).

% les formes à vérité vide (aucun monde admissible, ce qui ne dépend que de K et du graphe) : X1 dont la seconde entité est close sur {i_a} seul ; chacune au moins 5 % des cas (mesure sur 1000 cas)
test(x1_a_verite_vide_au_moins_5_pour_cent, [forall(member(G, [17120001, 17120002, 17120003]))]) :-
    cas_de(G, 1000, Cas),
    findall(x, ( member(gcas(_, _, Ms, LT, _, Gr, _, _), Cas), variante_independante(Ms, chemin_sans_arete), ksa_struct:ksa_verite_vide_structurelle(Ms, LT, Gr) ), Vs),
    length(Vs, N), P is N / 1000,
    (   P >= 0.05 -> true ; format(user_error, "X1 à vérité vide : ~3f des cas (graine ~w)~n", [P, G]), fail ).

% la vérité vide lue sur la structure : les cas écrits à la main de tests/test_oracle_ksa4_cibles.py (verdicts d'O2 : cf_07 vide, cf_08 non vide, cf_09 non vide, cf_12 vide,
% X1 avec i_r dans la clôture de SETH non vide, X1 sur un graphe sans seconde entité non vide) ; la requête n'y intervient pas
test(verite_vide_structurelle_sur_les_cas_de_l_oracle) :-
    forall(member(Cas-Att, [cf_07-vide, cf_08-non_vide, cf_09-non_vide, cf_12-vide]),
           (   ksa4_instance(Cas, complet, I), get_dict(marques, I, Ms), get_dict(lt, I, LT), get_dict(graphe, I, Gr),
               ( ksa_struct:ksa_verite_vide_structurelle(Ms, LT, Gr) -> Obs = vide ; Obs = non_vide ),
               (   Obs == Att -> true ; format(user_error, "vérité vide de ~w : ~w, O2 : ~w~n", [Cas, Obs, Att]), fail ) )),
    ksa4_instance(cf_12, complet, I0), get_dict(marques, I0, Ms0), get_dict(graphe, I0, Gr0),
    exclude([M]>>( M = att(designe(en, 'SETH', i_a), _) ), Ms0, Ms1),
    append(Ms1, [att(designe(en, 'SETH', i_a), r_sa), att(designe(en, 'SETH', i_r), r_sr)], Ms2),
    assertion(\+ ksa_struct:ksa_verite_vide_structurelle(Ms2, en, Gr0)),
    % un graphe sans seconde entité : Adm n'est pas vide (O2 : 10 mondes) ; un graphe à une entité sans distinct : aucune affirmation
    Gr1 = [entite(e1, homme, p_1), nom(n1, e1, abel, p_2), nom(n2, e1, cain, p_3)],
    assertion(\+ ksa_struct:ksa_verite_vide_structurelle(Ms0, en, Gr1)),
    % la requête ne change rien : le même K et le même graphe, dans la requête à une variable de f8i (CF-01), restent à vérité vide
    assertion(ksa_struct:ksa_verite_vide_structurelle(Ms0, en, Gr0)).

:- end_tests(f8i_variantes).

% =====================================================================================================================
:- begin_tests(f8i_validite).

test(effectif_de_f8i_est_1000) :- ksa_effectif(f8i, N), assertion(N =:= 1000).
test(effectif_de_f10_inchange) :- ksa_effectif(f10, N), assertion(N =:= 300).

% le K de chaque cas est valide dans les deux modes (préconditions de K : fondement unique, pas d'alias certain contredit, …)
test(k_valide_dans_les_deux_modes, [forall(member(G, [17120001, 17120002, 17120003]))]) :-
    ksa_modes(Modes), cas_de(G, 1000, Cas),
    forall(( member(gcas(Id, _, Ms, _, _, _, _, _), Cas), member(Mo, Modes) ),
           (   ksa_invalidite(Mo, Ms, V),
               (   V == [] -> true ; format(user_error, "~w ~w : K invalide ~w~n", [Id, Mo, V]), fail ) )).

% le négatif : un K qui a deux fondements pour le même fait est invalide (le contrôle voit bien une invalidité)
test(un_k_invalide_est_vu) :-
    Ms = [att(designe(en, 'A', i_a), r1), att(designe(en, 'A', i_a), r2)],
    ksa_invalidite(complet, Ms, V), assertion(V \== []).

% les bornes d'O2 : seule la dérogation déclarée (Q6 : 4 feuilles pour 3) ; aucune autre borne dépassée
test(bornes_dans_les_limites_declarees, [forall(member(G, [17120001, 17120002, 17120003]))]) :-
    cas_de(G, 500, Cas),
    forall(member(gcas(Id, _, M, LT, LQ, Gr, R, _), Cas),
           (   ksa_bornes(M, LT, LQ, Gr, R, D),
               (   ( D == [] ; D == [depasse(atomes_de_requete, 4, 3)] ) -> true
               ;   format(user_error, "~w : bornes ~w~n", [Id, D]), fail ) )).

% § 2.2 (F2-M) et « métadonnée conflit_declare/3 comme F8 » : les conflits déclarés sont exactement les conflits structurels, et chacun est une
% arête d'alias non certaine des marques
test(conflit_declare_egale_les_conflits_structurels, [forall(member(G, [17120001, 17120002, 17120003]))]) :-
    cas_de(G, 500, Cas),
    forall(member(gcas(Id, _, Ms, _, _, _, _, _), Cas),
           (   findall(c(U, V, T), member(conflit_declare(U, V, T), Ms), Decl0), sort(Decl0, Decl),
               ksa_struct:ksa_conflits(Ms, Cs0), findall(c(U, V, T), member(conflit(U, V, T), Cs0), Cs1), sort(Cs1, Cs),
               (   Decl == Cs -> true ; format(user_error, "~w : déclarés ~w, structurels ~w~n", [Id, Decl, Cs]), fail ),
               aretes_non_certaines(Ms, ANC),
               forall(member(c(U, V, _), Decl), assertion(( memberchk(U-V, ANC) ; memberchk(V-U, ANC) ))) )).

% le type déclaré : « chemin » pour une arête au milieu d'un chemin (au moins trois alias non certains), « direct » sinon ; X1 (chemin_sans_arete) n'a aucune arête
% réfutée, donc aucun conflit déclaré (la boucle est vide)
test(type_du_conflit_declare, [forall(member(G, [17120001, 17120002, 17120003]))]) :-
    cas_de(G, 300, Cas),
    forall(member(gcas(Id, _, Ms, _, _, _, _, _), Cas),
           (   forall(member(conflit_declare(_, _, T), Ms),
                      (   variante_independante(Ms, V),
                          (   memberchk(V, [chemin, chemin_parallele]) -> Att = chemin ; Att = direct ),
                          (   T == Att -> true ; format(user_error, "~w : type ~w pour la variante ~w~n", [Id, T, V]), fail ) )) )).

% le déterminisme : un cas est une fonction de (famille, graine, indice)
test(cas_deterministe) :-
    forall(( member(G, [17120001, 17120002]), between(0, 50, I) ),
           ( ksa_gen_cas(f8i, G, I, C1), ksa_gen_cas(f8i, G, I, C2), assertion(C1 == C2) )).

% l'ordre de génération est sans effet : on génère l'indice 37 seul, puis après d'autres indices
test(cas_independant_de_l_ordre_de_generation) :-
    ksa_gen_cas(f8i, 17120001, 37, A),
    forall(between(0, 10, I), ksa_gen_cas(f8i, 17120001, I, _)),
    ksa_gen_cas(f8i, 17120001, 37, B), assertion(A == B).

% le négatif : deux graines, deux indices ou deux familles donnent des cas différents ; f8i n'est pas f8
test(graines_et_indices_distinguent_les_cas) :-
    ksa_gen_cas(f8i, 17120001, 5, A), ksa_gen_cas(f8i, 17120002, 5, B), ksa_gen_cas(f8i, 17120001, 6, C),
    ksa_empreinte_cas(A, HA), ksa_empreinte_cas(B, HB), ksa_empreinte_cas(C, HC),
    assertion(HA \== HB), assertion(HA \== HC),
    ksa_gen_cas(f8, 17120001, 5, D), ksa_empreinte_cas(D, HD), assertion(HA \== HD).

% les identifiants de cas sont distincts sur la graine (1000 cas)
test(identifiants_distincts) :-
    cas_de(17120001, 1000, Cas), findall(Id, member(gcas(Id, _, _, _, _, _, _, _), Cas), Ids),
    sort(Ids, S), length(Ids, N), length(S, N).

% graine variable (OEDIPAMAAS_KSA_F8I_GRAINE) : les propriétés centrales tiennent sur une graine tirée à part, reproductible
test(graine_variable_reproductible) :-
    graine_f8i(G), n_f8i(N), cas_de(G, N, Cas1), cas_de(G, N, Cas2), assertion(Cas1 == Cas2),
    forall(member(gcas(Id, _, Ms, LT, LQ, Gr, R, _), Cas1),
           (   cles_closes(Ms, Cs), length(Cs, NC),
               (   between(2, 3, NC) -> true ; format(user_error, "graine ~w, ~w : ~w clés~n", [G, Id, NC]), fail ),
               ksa_bornes_famille(f8i, Ms, LT, LQ, Gr, R, D), ( D == [] -> true ; format(user_error, "graine ~w, ~w : bornes ~w~n", [G, Id, D]), fail ),
               ksa_invalidite(complet, Ms, V1), ksa_invalidite(attestees_seules, Ms, V2),
               ( V1 == [], V2 == [] -> true ; format(user_error, "graine ~w, ~w : K invalide~n", [G, Id]), fail ) )),
    cas_cas_variantes(G, Vs),
    forall(member(V, [direct, chemin, non_vide, sans_conflit, chemin_sans_arete, chemin_parallele, direct_par_pas_certain]), ( part(Vs, ==(V), P), ( P >= 0.05 -> true ; format(user_error, "graine ~w : ~w ~3f~n", [G, V, P]), fail ) )).

cas_cas_variantes(G, Vs) :-
    n_f8i(N), N1 is max(N, 300), cas_de(G, N1, Cas),
    findall(V, ( member(gcas(_, _, Ms, _, _, _, _, _), Cas), variante_independante(Ms, V) ), Vs).

:- end_tests(f8i_validite).

% =====================================================================================================================
:- begin_tests(f8i_jeu).

test(etiquette_du_jeu) :-
    ksa_jeu_de_familles([f1, f2, f3, f4, f5, f6, f7, f8, f9, f10], J3),
    ksa_jeu_de_familles([f1, f2, f3, f4, f5, f6, f7, f8, f9, f10, f8i], J4),
    ksa_jeu_de_familles([f8i], J8i),
    ksa_jeu_de_familles([f8], J8),
    assertion([J3, J4, J8i, J8] == ['KSA-3', 'KSA-4', 'KSA-4', 'KSA-3']).

test(ksa4_garde_les_cas_de_ksa3) :-
    % KSA-3 n'est ni régénéré ni réécrit : les 77 cas du fichier de KSA-3 restent 77 ; le fichier des cas de KSA-4 est distinct
    ksa_charger_cas, ksa_cas_ids(Ids3), length(Ids3, N), assertion(N =:= 77),
    ksa4_fichier(F4), ksa_instances:ksa_fichier_cas(F3), assertion(F4 \== F3),
    ksa4_cas_ids(I4), assertion(I4 == [cf_07, cf_08, cf_09, cf_10, cf_11, cf_12, cf_13]),
    assertion(\+ ( member(C, I4), memberchk(C, Ids3) )).

% la CLI : l'export par défaut reste KSA-3 (aucun f8i), l'option --ksa4 ajoute f8i, la vérification relit l'export à l'identique
test(export_par_defaut_est_ksa3) :-
    cli_exporter(['--generes', '--n', '3', '--graines', '17120001'], D, Man),
    get_dict(jeu, Man, Jeu), assertion(Jeu == "KSA-3"),
    get_dict(familles, Man, Fs), assertion(\+ memberchk("f8i", Fs)), length(Fs, NF), assertion(NF =:= 10),
    cli_verifier(D, Code), assertion(Code =:= 0),
    delete_directory_and_contents(D).

test(export_ksa4_contient_f8i) :-
    cli_exporter(['--generes', '--ksa4', '--n', '4', '--graines', '17120001'], D, Man),
    get_dict(jeu, Man, Jeu), assertion(Jeu == "KSA-4"),
    get_dict(familles, Man, Fs), assertion(memberchk("f8i", Fs)), length(Fs, NF), assertion(NF =:= 11),
    get_dict(jeu_anterieur, Man, Ant), get_dict(jeu, Ant, JA), assertion(JA == "KSA-3"),
    % le fichier de f8i : une ligne JSON par instance (4 cas, 2 modes), le champ jeu = KSA-4, la famille f8i
    directory_file_path(D, 'generes/f8i_17120001.jsonl', F),
    read_file_to_string(F, Txt, [encoding(utf8)]), split_string(Txt, "\n", "", Ls0), exclude(==(""), Ls0, Ls),
    length(Ls, NL), assertion(NL =:= 8),
    forall(member(L, Ls), ( open_string(L, S), json_read_dict(S, O), close(S),
                            assertion(get_dict(jeu, O, "KSA-4")), assertion(get_dict(famille, O, "f8i")) )),
    % les autres familles gardent l'étiquette de leur jeu d'origine dans le fichier mais l'export est un seul jeu : KSA-4
    cli_verifier(D, Code), assertion(Code =:= 0),
    delete_directory_and_contents(D).

% le négatif : un fichier exporté modifié est refusé par la vérification
test(verifier_refuse_un_fichier_modifie) :-
    cli_exporter(['--generes', '--familles', 'f8i', '--n', '2', '--graines', '17120001'], D, _),
    directory_file_path(D, 'generes/f8i_17120001.jsonl', F),
    setup_call_cleanup(open(F, append, S, [encoding(utf8)]), format(S, "~n", []), close(S)),
    cli_verifier(D, Code), assertion(Code =\= 0),
    delete_directory_and_contents(D).

% la CLI refuse une famille inconnue, sans repli
test(cli_refuse_une_famille_inconnue) :-
    tmp_dossier(D),
    cli(['exporter', '--sortie', D, '--generes', '--familles', 'f99', '--n', '1'], Code),
    assertion(Code =\= 0),
    (   exists_directory(D) -> delete_directory_and_contents(D) ; true ).

% la couverture de f8i (CLI) : aucun problème (tous les mécanismes visés ≥ 5 %, bornes dans la limite déclarée, K valides)
test(couverture_de_f8i_sans_probleme, [forall(member(G, [17120001, 17120002, 17120003]))]) :-
    atom_number(GA, G),
    cli(['couverture', '--familles', 'f8i', '--graines', GA], Code), assertion(Code =:= 0).

:- end_tests(f8i_jeu).

% =====================================================================================================================
:- begin_tests(f8i_juge).

% les instances ciblées : le classement suit la famille de l'instance
test(cf_07_est_l_inc6) :-
    ksa4_instance(cf_07, complet, I), ksa_juge:ksa_ecart_k_k_moins(I, E),
    assertion(E == k_plus_fort(l_inc6, etablie, non_certifiee)).
test(cf_09_est_l_inc6) :-
    ksa4_instance(cf_09, complet, I), ksa_juge:ksa_ecart_k_k_moins(I, E),
    assertion(E == k_plus_fort(l_inc6, etablie, non_certifiee)).
test(cf_10_est_la_limite_b5) :-
    ksa4_instance(cf_10, complet, I), ksa_juge:ksa_ecart_k_k_moins(I, E),
    assertion(E == k_plus_fort(limite_b5, etablie, non_certifiee)).
% cas limite : CF-11 (K = K⁻, limite non couverte) : aucun écart
test(cf_11_est_egal) :-
    ksa4_instance(cf_11, complet, I), ksa_juge:ksa_ecart_k_k_moins(I, E), assertion(E == egal(etablie)).
% en attestees_seules, l'alias non certain est invisible : K = K⁻
test(cf_07_attestees_seules_egal) :-
    ksa4_instance(cf_07, attestees_seules, I), ksa_juge:ksa_ecart_k_k_moins(I, E), assertion(E = egal(_)).
% un écart hors des limites déclarées n'est rangé dans aucune limite : la même instance, d'une autre famille, est signalée
test(autre_famille_hors_limite_declaree) :-
    ksa4_instance(cf_07, complet, I0), put_dict(famille, I0, f3, I),
    ksa_juge:ksa_ecart_k_k_moins(I, E), assertion(E == k_plus_fort(hors_limite_declaree, etablie, non_certifiee)).

% --- la limite L-INC6 non couverte (X1, X2) : classée à part par le juge, jamais « K plus fort », jamais « égal » ------------------------------------------
% CF-12 (forme X1 : K = K⁻, chemin réfuté sans arête réfutée, vérité vide) : l'écart de la limite déclarée, que la garde C_E ne couvre pas
test(cf_12_est_la_limite_l_inc6_non_couverte_x1) :-
    ksa4_instance(cf_12, complet, I), ksa_juge:ksa_ecart_k_k_moins(I, E),
    assertion(E == limite_non_couverte(l_inc6, x1, etablie)).
% le négatif de CF-12 : le même K sans le chemin est `non_certifiee` : aucun écart (il n'est pas dans la limite) ; en attestees_seules (alias invisibles) idem
test(cf_12_sans_le_chemin_egal) :-
    ksa4_instance(cf_12, complet, I0), get_dict(marques, I0, Ms0),
    exclude([M]>>( M = prop(alias(_, _), _) ), Ms0, Ms1), put_dict(marques, I0, Ms1, I),
    ksa_juge:ksa_ecart_k_k_moins(I, E), assertion(E == egal(non_certifiee)),
    ksa4_instance(cf_12, attestees_seules, IA), ksa_juge:ksa_ecart_k_k_moins(IA, EA), assertion(EA == egal(non_certifiee)).
% cas limite : la seconde entité close sur {i_a, i_r} rend la vérité non vide (O2 : 27 mondes, vraie) : `etablie` y est correcte, ce n'est pas un écart
test(cf_12_a_verite_non_vide_n_est_pas_un_ecart) :-
    ksa4_instance(cf_12, complet, I0), get_dict(marques, I0, Ms0),
    exclude([M]>>( M = att(designe(en, 'SETH', i_a), _) ), Ms0, Ms1),
    append(Ms1, [att(designe(en, 'SETH', i_a), r_sa), att(designe(en, 'SETH', i_r), r_sr)], Ms2), put_dict(marques, I0, Ms2, I),
    ksa_juge:ksa_ecart_k_k_moins(I, E), assertion(E == egal(etablie)).
% CF-13 (X2 dans le cadre INC-5 : F2-L1 plus chemin parallèle) : K⁻ reste `etablie`, la vérité n'est pas vide (27 mondes) : `egal`, pas un écart ; le motif n'est pas Q6
test(cf_13_egal_verite_non_vide) :-
    ksa4_instance(cf_13, complet, I), ksa_juge:ksa_ecart_k_k_moins(I, E), assertion(E == egal(etablie)).
% le même K de CF-13 sans le chemin parallèle (F2-L1 seule) : K plus fort que K⁻ (limite B5), inchangé
test(f2_l1_reste_la_limite_b5) :-
    ksa4_instance(cf_13, complet, k_cf13_sans_chemin, I), ksa_juge:ksa_ecart_k_k_moins(I, E),
    assertion(E == k_plus_fort(limite_b5, etablie, non_certifiee)).
% le X2 du cadre INC-6 (une instance de la famille f8i écrite à la main, CF-09 plus p ~ u ~ q) : une arête réfutée, K⁻ `etablie`, vérité vide : limite non couverte (x2)
test(x2_inc6_est_la_limite_non_couverte_x2) :-
    ksa4_instance(cf_09, complet, I0), get_dict(marques, I0, Ms0),
    append(Ms0, [prop(alias(i_p, i_u), r_pu), prop(alias(i_u, i_q), r_uq), att(distincts(i_p, i_q, src2), r_d2)], Ms), put_dict(marques, I0, Ms, I),
    ksa_juge:ksa_ecart_k_k_moins(I, E), assertion(E == limite_non_couverte(l_inc6, x2, etablie)).
% et seulement pour f8i : la même instance d'une autre famille n'est pas rangée dans cette limite
test(la_limite_non_couverte_est_propre_a_f8i) :-
    ksa4_instance(cf_12, complet, I0), put_dict(famille, I0, f3, I),
    ksa_juge:ksa_ecart_k_k_moins(I, E), assertion(E == egal(etablie)).

% sur un échantillon de f8i : la limite non couverte est comptée à part (X1 sans arête réfutée, X2 avec) ; elle n'est jamais un « K plus fort » ni un « égal » ;
% la garde C_E n'a aucun effet sur ces instances (limite déclarée : « sans effet ») : aucune raison « alias réfuté » ; les X1 sont tous sans arête réfutée
test(limite_non_couverte_comptee_a_part_et_garde_sans_effet, [forall(member(G, [17120001, 17120003]))]) :-
    n_juge(N), N1 is N - 1,
    findall(I-E, ( between(0, N1, Ix), ksa_instance_generee(f8i, G, Ix, complet, I), ksa_juge:ksa_ecart_k_k_moins(I, E) ), Ps),
    findall(F, member(_-limite_non_couverte(l_inc6, F, etablie), Ps), Fs),
    assertion(memberchk(x1, Fs)), assertion(memberchk(x2, Fs)),
    forall(member(I-limite_non_couverte(_, F, _), Ps),
           (   get_dict(marques, I, Ms), ksa_struct:ksa_conflits(Ms, Cs),
               (   F == x1 -> assertion(Cs == []) ; assertion(Cs \== []) ),
               assertion(variante_independante(Ms, _)),
               ksa_sortie_normale(I, Codes),
               forall(member(c(_, St, Hs, Ex, Raison), Codes),
                      (   assertion(St == "etabli"), assertion(Hs == []),
                          assertion(\+ sub_string(Raison, 0, _, _, "alias réfuté")),
                          % les seules raisons de cette famille sont celles de K (les clôtures postulées : convention d30) : la garde n'ajoute rien
                          assertion(memberchk(Ex-Raison, [true-"etabli, complet, sans hypothèse, compilation complète", false-"clôture postulée"])) )) )),
    % une instance classée limite non couverte n'est dans aucune autre classe : les écarts « K plus fort » sont d'autres instances
    forall(member(_-k_plus_fort(_, _, _), Ps), true),
    findall(Id, ( member(I-limite_non_couverte(_, _, _), Ps), get_dict(id, I, Id) ), Ids1),
    findall(Id, ( member(I-k_plus_fort(_, _, _), Ps), get_dict(id, I, Id) ), Ids2),
    assertion(ord_intersection_vide(Ids1, Ids2)).
ord_intersection_vide(A, B) :- sort(A, SA), sort(B, SB), ord_intersection(SA, SB, []).

% sur un échantillon de f8i : tout écart « K plus fort » est classé L-INC6 ; il est marqué par C_E ; aucun témoin n'est marqué
test(echantillon_f8i_classe_et_marque_par_ce, [forall(member(G, [17120001, 17120003]))]) :-
    n_juge(N), N1 is N - 1,
    findall(I-E, ( between(0, N1, Ix), ksa_instance_generee(f8i, G, Ix, complet, I), ksa_juge:ksa_ecart_k_k_moins(I, E) ), Ps),
    % un écart K plus fort existe dans l'échantillon (sinon le test serait vide)
    findall(E, ( member(_-E, Ps), E = k_plus_fort(_, _, _) ), Plus),
    assertion(Plus \== []),
    forall(member(_-k_plus_fort(Cl, _, _), Ps), assertion(Cl == l_inc6)),
    forall(( member(I-k_plus_fort(l_inc6, etablie, _), Ps) ),
           (   ksa_sortie_normale(I, Codes),
               get_dict(id, I, Id),
               (   member(c(_, "etabli", [], false, Raison), Codes), sub_string(Raison, 0, _, _, "alias réfuté : ")
               ->  true
               ;   format(user_error, "~w : l'écart L-INC6 n'est pas marqué par C_E : ~q~n", [Id, Codes]), fail ) )),
    % le négatif : une instance sans conflit (le témoin) n'est jamais marquée
    forall(( member(I-_, Ps), get_dict(marques, I, Ms), distincts_de(Ms, []) ),
           (   ksa_sortie_normale(I, Codes),
               forall(member(c(_, _, _, _, Raison), Codes), assertion(\+ sub_string(Raison, 0, _, _, "alias réfuté"))) )),
    % le sens inverse : une conclusion marquée par C_E est bien un écart de K sur K⁻ (aucune marque sur une instance où K = K⁻)
    forall(( member(I-E, Ps), E = egal(_) ),
           (   ksa_sortie_normale(I, Codes),
               forall(member(c(_, _, _, _, Raison), Codes), assertion(\+ sub_string(Raison, 0, _, _, "alias réfuté : aucune des"))) )).

% § 3.1 : seules les instances à deux variables (le mécanisme d'INC-6) donnent un K plus fort dans f8i, la variante « sans conflit » jamais
test(k_plus_fort_jamais_sur_le_temoin, [forall(member(G, [17120001, 17120002]))]) :-
    n_juge(N), N1 is N - 1,
    forall(( between(0, N1, Ix), ksa_instance_generee(f8i, G, Ix, complet, I), get_dict(marques, I, Ms), distincts_de(Ms, []) ),
           (   ksa_juge:ksa_ecart_k_k_moins(I, E), assertion(E = egal(_)) )).

:- end_tests(f8i_juge).

% =====================================================================================================================
% La CLI en sous-processus
% =====================================================================================================================

cli_fichier(F) :- source_file(test_campagne_a_ksa4_f8i:graine_f8i(_), Src), file_directory_name(Src, D), directory_file_path(D, 'campagne_a/ksa_cli.pl', F).

tmp_dossier(D) :- tmp_file(f8i_export, D0), atom_concat(D0, '_d', D).

cli(Args, Code) :-
    cli_fichier(F),
    append([ '-g', main, '-t', halt, F, '--' ], Args, Av),
    process_create(path(swipl), Av, [ stdout(null), stderr(null), process(P), environment(['LANG'='C.UTF-8', 'LC_ALL'='C.UTF-8']) ]),
    process_wait(P, exit(Code)).

cli_exporter(Opts, D, Man) :-
    tmp_dossier(D),
    cli(['exporter', '--sortie', D|Opts], Code), assertion(Code =:= 0),
    directory_file_path(D, 'manifeste.json', FM),
    setup_call_cleanup(open(FM, read, S, [encoding(utf8)]), json_read_dict(S, Man), close(S)).

cli_verifier(D, Code) :- cli(['verifier', '--sortie', D], Code).
