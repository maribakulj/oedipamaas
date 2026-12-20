:- encoding(utf8).
/*  Campagne A, lot A2 : les générateurs des familles F1 à F10 (SPEC_CAMPAGNE_A.md, § 3.1), couche I.

    Un cas généré est une fonction PURE de (famille, graine, indice) : le générateur n'a aucune autre source d'aléa que son propre
    générateur pseudo-aléatoire (splitmix64, écrit ici : il ne dépend ni de la version de SWI-Prolog ni de GMP) ; la même graine
    donne les mêmes cas, donc les mêmes empreintes (ksa_empreinte_cas/2). Aucun cas généré n'est conservé dans le dépôt.

        ksa_gen_cas(+Famille, +Graine, +Indice, -Cas)
            Cas = gcas(Id, Famille, Marques, LT, LQ, Graphe, Requete, Meta)
            Marques : le K de la couche I (marques de ksa_k.pl) ; Graphe et Requete : le format de ksa_cas.pl ; Meta : [variante(V)].
        ksa_effectif(?Famille, ?N)         1000 cas par graine pour F1 à F9, 300 pour F10 (§ 3.1)
        ksa_graines(-Graines)              les trois graines de KSA-2

    Les bornes du fragment d'O2 (§ 3.1) : au plus 6 identifiants d'individus, 3 entités, 4 clés, 2 langues, 3 atomes de requête
    (contrôlées par ksa_struct:ksa_bornes/6). Tout K généré hors de F10 est VALIDE dans les deux modes (INV-K1, INV-K5, INV-X1) ;
    F10 est invalide par construction. Le générateur ne lit jamais le noyau : la couverture (le mécanisme visé se produit)
    se mesure sur la STRUCTURE du cas (ksa_struct.pl), jamais d'après une sortie du noyau (§ 3.1, dernier alinéa).

    Les familles (modèles ; les tirages sont indépendants, chaque variante a ≥ 5 % des cas) :
      f1  un nom, un individu : clôture de (LT, clé) absente / attestée / postulée / proposée / contestée ; LT = LQ ou non
      f2  alias certains, chaînes de longueur 1 à 3, noms multilingues (attestés, postulés) ; clôtures variées
      f3  alias proposés ou contestés (au moins un pas non certain), sans aucune distinction : aucun conflit ; graphe positif ou à nom nié
      f4  distinctions certaines (attestées, postulées), « aux alias certains près », requêtes meme / distincts / nom
      f5  homonymes (deux individus d'une même clé, formes à diacritiques de même clé), clos / non clos, une ou deux entités distinguées
      f6  désignations ambiguës : designe proposé ou contesté (sous clôture postulée, proposée ou absente) ; homographes interlangues
      f7  clôtures attestées, postulées, mixtes ; postulat faux dans un monde ; INV-K4 en attestees_seules ; distinction documentaire
      f8  conflits alias non certain / distinction certaine : direct isolé, direct par un pas certain, sur chemin, symétrique ; INC-5,
          INC-6, B4, D26 ; le cas SAUL (un seul individu clos, deux entités)
      f9  le motif F-26 : deux atomes nom sur une variable, un candidat qui échappe (« par la clé »), clôtures attestées ou postulées,
          occurrences permutées
      f10 K invalides : INV-K5, INV-X1, fondement absent, fondement multiple, les deux préconditions
      f8i (KSA-4, amendement du 20/12, § 3.1) : le déblocage d'INC-6 par un alias réfuté : deux clés closes qui partagent i_a, des individus propres à chacune,
          un conflit (U, V) entre individus propres (direct isolé, direct par un pas certain, sur chemin) ou aucun (témoin), un chemin réfuté sans arête réfutée (X1) ou
          à côté d'une arête réfutée (X2) (revue du 20/12), une seconde entité distinguée nommée
          par une clé close sur {i_a} ou {i_a, i_r} ; requête à deux variables (motif Q6) ou à une variable (motif CF-01) ; ne touche pas f1 à f10  */
:- module(ksa_gen, [ ksa_gen_cas/4, ksa_familles/1, ksa_familles_ksa4/1, ksa_jeu_de_familles/2, ksa_graines/1, ksa_effectif/2,
                     ksa_empreinte_cas/2, ksa_id_de_cas/4, ksa_famille_code/2 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- use_module(library(sha)).
:- use_module(ksa_k).

% KSA-3 : les dix familles de la spécification de la campagne A (version 1) ; leurs cas, à graine et indice égaux, ne changent pas.
ksa_familles([f1, f2, f3, f4, f5, f6, f7, f8, f9, f10]).
% KSA-4 (amendement du 20/12, § 3.1, § 3.3) : KSA-3 + la famille F8i (déblocage d'INC-6), mêmes graines. KSA-3 n'est ni régénéré ni réécrit :
% `ksa_familles/1` reste la liste de KSA-3 (le défaut de l'export) ; F8i s'ajoute par ksa_familles_ksa4/1.
ksa_familles_ksa4([f1, f2, f3, f4, f5, f6, f7, f8, f9, f10, f8i]).
% le jeu qu'une liste de familles décrit : KSA-4 si elle contient f8i, KSA-3 sinon
ksa_jeu_de_familles(Fs, Jeu) :- ( memberchk(f8i, Fs) -> Jeu = 'KSA-4' ; Jeu = 'KSA-3' ).
ksa_graines([17120001, 17120002, 17120003]).
ksa_effectif(f8i, 1000) :- !.
ksa_effectif(F, 300) :- F == f10, !.
ksa_effectif(F, 1000) :- ksa_familles(Fs), memberchk(F, Fs), F \== f10.

% le code d'une famille (qui entre dans la graine) : le rang dans KSA-3 (f1 à f10 : inchangé), 11 pour f8i
ksa_famille_code(f8i, 11) :- !.
ksa_famille_code(F, N) :- ksa_familles(Fs), nth1(N, Fs, F), !.

ksa_id_de_cas(F, Graine, I, Id) :-
    format(atom(Id), "g_~w_~d_~|~`0t~d~5+", [F, Graine, I]).

% =====================================================================================================================
% Le générateur pseudo-aléatoire : splitmix64, état global du processus (réinitialisé à chaque cas)
% =====================================================================================================================

m64(0xFFFFFFFFFFFFFFFF).

sm_suivant(S0, S, Z) :-
    m64(M),
    S is (S0 + 0x9E3779B97F4A7C15) /\ M,
    Z1 is ((S xor (S >> 30)) * 0xBF58476D1CE4E5B9) /\ M,
    Z2 is ((Z1 xor (Z1 >> 27)) * 0x94D049BB133111EB) /\ M,
    Z is Z2 xor (Z2 >> 31).

semer(Graine, FamCode, Indice) :-
    m64(M),
    S0 is (Graine * 1000003 + FamCode * 10000019 + Indice * 7919 + 12345) /\ M,
    sm_suivant(S0, S1, _), sm_suivant(S1, S2, _),
    nb_setval(ksa_rng, S2), nb_setval(ksa_nref, 0), nb_setval(ksa_npost, 0), nb_setval(ksa_npor, 0).

% rnd(+N, -X) : X dans [0, N)
rnd(N, X) :- must_be(positive_integer, N), nb_getval(ksa_rng, S0), sm_suivant(S0, S, Z), nb_setval(ksa_rng, S), X is Z mod N.
choix(L, X) :- length(L, N), rnd(N, I), nth0(I, L, X).
% un tirage pondéré : [Poids-Valeur, …]
pondere(L, X) :- aggregate_all(sum(P), member(P-_, L), T), rnd(T, R), pondere_(L, R, X).
pondere_([P-V|Ps], R, X) :- ( R < P -> X = V ; R1 is R - P, pondere_(Ps, R1, X) ).
% oui avec une probabilité de P pour cent
pct(P) :- rnd(100, X), X < P.
% une permutation (Fisher-Yates)
permuter([], []) :- !.
permuter(L, [X|Xs]) :- length(L, N), rnd(N, I), nth0(I, L, X, R), permuter(R, Xs).

ref(R) :- nb_getval(ksa_nref, N0), N is N0 + 1, nb_setval(ksa_nref, N), atom_concat(r, N, R).
idpost(P) :- nb_getval(ksa_npost, N0), N is N0 + 1, nb_setval(ksa_npost, N), atom_concat(p_ksa_, N, P).
porteur(P) :- nb_getval(ksa_npor, N0), N is N0 + 1, nb_setval(ksa_npor, N), atom_concat(p_, N, P).

% mk(+Type, +Fait, -Marque)
mk(att, F, att(F, R)) :- ref(R).
mk(prop, F, prop(F, R)) :- ref(R).
mk(cont, F, cont(F, R)) :- ref(R).
mk(post, F, post(P, F, R)) :- idpost(P), ref(R).

% une clôture d'état Etat pour (L, Cle) : absente | attestee | postulee | proposee | contestee
cloture(absente, _, _, []) :- !.
cloture(Etat, L, C, [M]) :- etat_type(Etat, T), mk(T, exhaustif(designe(L, C)), M).
etat_type(attestee, att). etat_type(postulee, post). etat_type(proposee, prop). etat_type(contestee, cont).

% =====================================================================================================================
% Les données : noms (français, anglais), formes à diacritiques
% =====================================================================================================================

% paires (forme française, forme anglaise) : noms multilingues ; la clé est celle du K réel (cle_noyau)
paires([p(david, david), p(jerome, hieronymus), p(guillaume, william), p(jean, john), p(pierre, peter),
        p(etienne, stephen), p(jacques, james), p(marie, mary), p(louis, lewis), p(henri, henry)]).
% formes à diacritiques : (forme avec accents, forme sans accent), de même cle_de_nom
diacritiques([d('Pâris', 'Paris'), d('Élie', 'Elie'), d('Zoé', 'Zoe'), d('Hélène', 'Helene')]).
jetons([ambre, basile, cyrille, denis, eloi, fulbert, gaspard, hugues]).

cle(Nom, Cle) :- ksa_k:ksa_cle_de_nom(Nom, Cle).

% n paires distinctes
des_paires(N, Ps) :- paires(P0), permuter(P0, P1), length(Ps, N), append(Ps, _, P1).
nom_de_langue(fr, p(F, _), F).
nom_de_langue(en, p(_, E), E).

% les langues du cas : même langue (50 %) ou deux langues distinctes
langues(LT, LQ) :-
    pondere([25-l(en, en), 25-l(fr, fr), 25-l(fr, en), 25-l(en, fr)], l(LT, LQ)).

% les identifiants d'individus
ind(1, i_a). ind(2, i_b). ind(3, i_c). ind(4, i_d). ind(5, i_e). ind(6, i_f).

% =====================================================================================================================
% Le graphe et la requête
% =====================================================================================================================

% un graphe d'entités : [E1-[Nom, …], E2-[…]] avec des occurrences n1, n2, … en ordre ; Distincts : [E-E']
graphe_de(Entites, Distincts, Marqueurs, G) :-
    findall(Fs, ( nth1(K, Entites, Noms), entite_graphe(K, Noms, Fs) ), Fss0),
    append(Fss0, G0), renumeroter_occurrences(G0, G1),
    findall(distinct(A, B), member(A-B, Distincts), Ds),
    append([G1, Ds, Marqueurs], G).
entite_graphe(K, Noms, [entite(E, homme, P)|Ns]) :-
    atom_concat(e, K, E), porteur(P),
    findall(nom(occ(Nom), E, Nom, Pn), ( member(Nom, Noms), porteur(Pn) ), Ns).
% les occurrences n1, n2, … dans l'ordre du graphe
renumeroter_occurrences(G0, G) :- renum(G0, 1, G).
renum([], _, []).
renum([nom(occ(_), E, Nom, P)|T], N, [nom(Id, E, Nom, P)|T1]) :- !, atom_concat(n, N, Id), N1 is N + 1, renum(T, N1, T1).
renum([X|T], N, [X|T1]) :- renum(T, N, T1).

req(F, requete(q, F)).

% =====================================================================================================================
% L'entrée : un cas
% =====================================================================================================================


% (les clauses de gen/7 sont séparées par les prédicats auxiliaires de leur famille)
:- discontiguous gen/7.

ksa_gen_cas(Fam, Graine, Indice, gcas(Id, Fam, Marques, LT, LQ, Graphe, Requete, [variante(V)])) :-
    must_be(integer, Graine), must_be(nonneg, Indice),
    ksa_famille_code(Fam, Code),
    semer(Graine, Code, Indice),
    ksa_id_de_cas(Fam, Graine, Indice, Id),
    once(gen(Fam, Marques0, LT, LQ, Graphe, Requete, V)),
    Marques = Marques0.

% ksa_empreinte_cas(+Cas, -Hex) : SHA-256 de l'écriture canonique du cas
ksa_empreinte_cas(Cas, Hex) :-
    format(atom(A), "~k", [Cas]),
    sha_hash(A, H, [algorithm(sha256), encoding(utf8)]), hash_atom(H, Hex).

% =====================================================================================================================
% F1 : individus simples
% =====================================================================================================================

gen(f1, Marques, LT, LQ, Graphe, Requete, V) :-
    langues(LT, LQ),
    des_paires(2, [P1, P2]),
    nom_de_langue(LT, P1, NomT), cle(NomT, CT),
    (   LT == LQ -> CQ = CT ; nom_de_langue(LQ, P1, NomQ), cle(NomQ, CQ) ),
    mk(att, designe(LT, CT, i_a), D1),
    (   LT == LQ -> Ds2 = [] ; mk(att, designe(LQ, CQ, i_a), D2), Ds2 = [D2] ),
    (   pct(25) -> nom_de_langue(LT, P2, N2), cle(N2, C2), mk(att, designe(LT, C2, i_b), Dx), Ds3 = [Dx] ; Ds3 = [] ),
    choix([absente, attestee, postulee, proposee, contestee], S1),
    cloture(S1, LT, CT, Cl1),
    (   LT == LQ -> S2 = aucune, Cl2 = []
    ;   choix([absente, attestee, postulee, proposee, contestee], S2), cloture(S2, LQ, CQ, Cl2) ),
    (   pct(10) -> nom_de_langue(LQ, P2, NomInc), cle(NomInc, CQreq) ; CQreq = CQ ),
    append([[D1], Ds2, Ds3, Cl1, Cl2], Marques),
    graphe_de([[NomT]], [], [], Graphe),
    req(nom(v(x), [CQreq]), Requete),
    ( CQreq == CQ -> Inc = connue ; Inc = inconnue ),
    V = v(S1, S2, Inc).

% =====================================================================================================================
% F2 : alias certains (chaînes de longueur 1 à 3)
% =====================================================================================================================

% une chaîne d'identifiants entre i_a et la cible, de longueur L ; les identifiants intermédiaires viennent de [i_c, i_d]
chaine_ids(1, Cible, [i_a, Cible]).
chaine_ids(2, Cible, [i_a, i_c, Cible]).
chaine_ids(3, Cible, [i_a, i_c, i_d, Cible]).

% les alias d'une chaîne de noeuds, chacun d'un type tiré dans Types (pondéré), orientation aléatoire
alias_chaine(Ids, Types, Marques) :-
    findall(M, ( append(_, [X, Y|_], Ids),
                 pondere(Types, T),
                 (   pct(50) -> F = alias(X, Y) ; F = alias(Y, X) ),
                 mk(T, F, M) ), Marques).

gen(f2, Marques, LT, LQ, Graphe, Requete, V) :-
    pondere([50-l(fr, en), 50-l(en, fr)], l(LT, LQ)),
    des_paires(2, [P1, P2]),
    nom_de_langue(LT, P1, NomT), cle(NomT, CT),
    nom_de_langue(LQ, P1, NomQ), cle(NomQ, CQ),
    choix([1, 2, 3], L),
    chaine_ids(L, i_b, Ids),
    mk(att, designe(LT, CT, i_a), D1), mk(att, designe(LQ, CQ, i_b), D2),
    alias_chaine(Ids, [75-att, 25-post], As),
    choix([attestee, postulee, absente], S1), cloture(S1, LT, CT, Cl1),
    (   pct(25) -> cloture(attestee, LQ, CQ, Cl2) ; Cl2 = [] ),
    (   pct(20) -> nom_de_langue(LT, P2, N2), cle(N2, C2), mk(att, designe(LT, C2, i_f), Dx), Ds3 = [Dx] ; Ds3 = [] ),
    append([[D1, D2], As, Ds3, Cl1, Cl2], Marques),
    graphe_de([[NomT]], [], [], Graphe),
    req(nom(v(x), [CQ]), Requete),
    V = v(L, S1).

% =====================================================================================================================
% F3 : alias incertains, sans conflit
% =====================================================================================================================

gen(f3, Marques, LT, LQ, Graphe, Requete, V) :-
    pondere([70-positif, 30-nie], Var),
    (   Var == positif -> gen_f3_positif(Marques, LT, LQ, Graphe, Requete, V0)
    ;   gen_f3_nie(Marques, LT, LQ, Graphe, Requete, V0)
    ),
    V = v(Var, V0).

gen_f3_positif(Marques, LT, LQ, Graphe, Requete, L-Types) :-
    pondere([50-l(fr, en), 50-l(en, fr)], l(LT, LQ)),
    des_paires(1, [P1]),
    nom_de_langue(LT, P1, NomT), cle(NomT, CT),
    nom_de_langue(LQ, P1, NomQ), cle(NomQ, CQ),
    choix([1, 2, 3], L),
    chaine_ids(L, i_b, Ids),
    mk(att, designe(LT, CT, i_a), D1), mk(att, designe(LQ, CQ, i_b), D2),
    alias_chaine(Ids, [35-att, 35-prop, 30-cont], As0),
    (   forall(member(A, As0), ksa_k:ksa_certaine(A))        % au moins un pas non certain
    ->  As0 = [Premier|Reste], Premier =.. [_, F, _], mk(prop, F, M1), As = [M1|Reste]
    ;   As = As0 ),
    maplist([A, T]>>( functor(A, T, _) ), As, Types),
    cloture(attestee, LT, CT, Cl1),
    (   pct(50) -> cloture(attestee, LQ, CQ, Cl2) ; Cl2 = [] ),
    append([[D1, D2], As, Cl1, Cl2], Marques),
    graphe_de([[NomT]], [], [], Graphe),
    req(nom(v(x), [CQ]), Requete).

% le graphe nie un nom : n1 (clé CT) positif, n2 (clé CU) nié ; un alias non certain entre i_a (CT) et i_b (CU) ; requête nom(x, [CT, CW])
gen_f3_nie(Marques, LT, LQ, Graphe, Requete, nie-Types) :-
    choix([en, fr], LT), LQ = LT,
    des_paires(3, [P1, P2, P3]),
    nom_de_langue(LT, P1, N1), nom_de_langue(LT, P2, N2), nom_de_langue(LT, P3, N3),
    cle(N1, C1), cle(N2, C2), cle(N3, C3),
    pondere([50-prop, 50-cont], T),
    mk(att, designe(LT, C1, i_a), D1), mk(att, designe(LT, C2, i_b), D2), mk(att, designe(LT, C3, i_c), D3),
    mk(T, alias(i_a, i_b), Al),
    cloture(attestee, LT, C1, X1), cloture(attestee, LT, C2, X2), cloture(attestee, LT, C3, X3),
    append([[D1, D2, D3, Al], X1, X2, X3], Marques),
    Types = [T],
    graphe_de([[N1, N2]], [], [neg(n2)], Graphe),
    req(nom(v(x), [C1, C3]), Requete).

% =====================================================================================================================
% F4 : distinctions certaines
% =====================================================================================================================

gen(f4, Marques, L, L, Graphe, Requete, V) :-
    choix([en, fr], L),
    des_paires(2, [P1, P2]),
    nom_de_langue(L, P1, N1), nom_de_langue(L, P2, N2), cle(N1, C1), cle(N2, C2),
    mk(att, designe(L, C1, i_a), D1), mk(att, designe(L, C2, i_b), D2),
    pondere([60-attestee, 20-postulee, 20-absente], S1), cloture(S1, L, C1, X1),
    pondere([60-attestee, 20-postulee, 20-absente], S2), cloture(S2, L, C2, X2),
    pondere([30-pres, 70-direct], Alias),
    (   Alias == pres
    ->  mk(att, alias(i_a, i_c), A0), Extra = [A0], Fin = i_c
    ;   Extra = [], Fin = i_a ),
    pondere([60-att, 15-post, 25-prop], TD),
    mk(TD, distincts(Fin, i_b, bible), Dis),
    append([[D1, D2|Extra], [Dis], X1, X2], Marques),
    graphe_de([[N1], [N2]], [], [], Graphe),
    choix([distincts, meme, nom], Q),
    (   Q == distincts -> F = et([nom(v(x), [C1]), nom(v(y), [C2]), distincts(v(x), v(y))])
    ;   Q == meme -> F = et([nom(v(x), [C1]), nom(v(y), [C2]), meme(v(x), v(y))])
    ;   F = nom(v(x), [C1]) ),
    req(F, Requete),
    V = v(Q, Alias, TD, S1, S2).

% =====================================================================================================================
% F5 : homonymes
% =====================================================================================================================

gen(f5, Marques, L, L, Graphe, Requete, V) :-
    choix([en, fr], L),
    pondere([35-une_entite, 30-deux_entites, 35-un_seul_individu], Var),
    (   pct(50)
    ->  diacritiques(Ds), choix(Ds, d(Acc, Plain)), choix([Acc, Plain], Forme), cle(Plain, C)
    ;   des_paires(1, [P]), nom_de_langue(L, P, Forme), cle(Forme, C) ),
    mk(att, designe(L, C, i_a), D1),
    (   Var == un_seul_individu -> Ds2 = [] ; mk(att, designe(L, C, i_b), D2), Ds2 = [D2] ),
    pondere([50-attestee, 30-absente, 20-postulee], S), cloture(S, L, C, Cl),
    (   pct(25) -> des_paires(1, [P3]), nom_de_langue(L, P3, N3), cle(N3, C3),
                   ( C3 == C -> Dx = [] ; mk(att, designe(L, C3, i_c), Dy), Dx = [Dy] )
    ;   Dx = [] ),
    append([[D1], Ds2, Dx, Cl], Marques),
    (   Var == une_entite
    ->  graphe_de([[Forme]], [], [], Graphe), req(nom(v(x), [C]), Requete)
    ;   graphe_de([[Forme], [Forme]], [e1-e2], [], Graphe),
        req(et([nom(v(x), [C]), nom(v(y), [C]), distincts(v(x), v(y))]), Requete) ),
    V = v(Var, S).

% =====================================================================================================================
% F6 : désignations ambiguës
% =====================================================================================================================

gen(f6, Marques, LT, LQ, Graphe, Requete, V) :-
    pondere([25-propose_post, 10-propose_sans, 10-propose_prop, 10-conteste_post, 45-homographe], Var),
    (   Var == homographe -> gen_f6_homographe(Marques, LT, LQ, Graphe, Requete, V0)
    ;   gen_f6_propose(Var, Marques, LT, LQ, Graphe, Requete, V0)
    ),
    V = v(Var, V0).

gen_f6_propose(Var, Marques, fr, en, Graphe, Requete, Alias) :-
    des_paires(1, [P]),
    nom_de_langue(fr, P, NomT), nom_de_langue(en, P, NomQ), cle(NomT, CT), cle(NomQ, CQ),
    mk(att, designe(fr, CT, i_a), D1), mk(att, designe(en, CQ, i_a), D2),
    (   Var = conteste_post -> T = cont ; T = prop ),
    mk(T, designe(fr, CT, i_b), D3),
    (   memberchk(Var, [propose_post, conteste_post]) -> Cl = [post]
    ;   Var == propose_prop -> Cl = [prop]
    ;   Cl = [] ),
    (   Cl = [CT0] -> cloture_t(CT0, fr, CT, X) ; X = [] ),
    (   pct(50) -> mk(att, alias(i_a, i_b), A), Alias = alias_certain, Al = [A] ; Alias = sans_alias, Al = [] ),
    append([[D1, D2, D3], Al, X], Marques),
    graphe_de([[NomT]], [], [], Graphe),
    req(nom(v(x), [CQ]), Requete).
cloture_t(post, L, C, X) :- cloture(postulee, L, C, X).
cloture_t(prop, L, C, X) :- cloture(proposee, L, C, X).

gen_f6_homographe(Marques, fr, en, Graphe, Requete, Cl-Alias) :-
    des_paires(1, [P]),
    nom_de_langue(fr, P, Nom), cle(Nom, C),
    mk(att, designe(fr, C, i_a), D1), mk(att, designe(en, C, i_b), D2),
    pondere([25-aucune, 25-fr, 25-en, 25-les_deux], Cl),
    (   memberchk(Cl, [fr, les_deux]) -> cloture(attestee, fr, C, X1) ; X1 = [] ),
    (   memberchk(Cl, [en, les_deux]) -> cloture(attestee, en, C, X2) ; X2 = [] ),
    (   pct(20) -> mk(att, alias(i_a, i_b), A), Alias = alias_certain, Al = [A] ; Alias = sans_alias, Al = [] ),
    append([[D1, D2], Al, X1, X2], Marques),
    graphe_de([[Nom]], [], [], Graphe),
    req(nom(v(x), [C]), Requete).

% =====================================================================================================================
% F7 : clôtures attestées et postulées
% =====================================================================================================================

gen(f7, Marques, LT, LQ, Graphe, Requete, V) :-
    pondere([20-attestee, 20-postulee, 20-mixte, 15-cache, 15-k4, 10-documentaire], V),
    gen_f7(V, Marques, LT, LQ, Graphe, Requete).

gen_f7(attestee, Marques, L, L, Graphe, Requete) :-
    choix([en, fr], L), des_paires(1, [P]), nom_de_langue(L, P, N), cle(N, C),
    mk(att, designe(L, C, i_a), D), cloture(attestee, L, C, X),
    append([[D], X], Marques),
    graphe_de([[N]], [], [], Graphe), req(nom(v(x), [C]), Requete).
gen_f7(postulee, Marques, L, L, Graphe, Requete) :-
    choix([en, fr], L), des_paires(1, [P]), nom_de_langue(L, P, N), cle(N, C),
    mk(att, designe(L, C, i_a), D), cloture(postulee, L, C, X),
    append([[D], X], Marques),
    graphe_de([[N]], [], [], Graphe), req(nom(v(x), [C]), Requete).
% deux clés, l'une close par attestation, l'autre par postulat ; deux entités distinguées par un distincts attesté
gen_f7(mixte, Marques, L, L, Graphe, Requete) :-
    choix([en, fr], L), des_paires(2, [P1, P2]),
    nom_de_langue(L, P1, N1), nom_de_langue(L, P2, N2), cle(N1, C1), cle(N2, C2),
    mk(att, designe(L, C1, i_a), D1), mk(att, designe(L, C2, i_b), D2),
    (   pct(50) -> E1 = attestee, E2 = postulee ; E1 = postulee, E2 = attestee ),
    cloture(E1, L, C1, X1), cloture(E2, L, C2, X2),
    mk(att, distincts(i_a, i_b, bible), Dis),
    append([[D1, D2, Dis], X1, X2], Marques),
    graphe_de([[N1], [N2]], [], [], Graphe),
    req(et([nom(v(x), [C1]), nom(v(y), [C2]), distincts(v(x), v(y))]), Requete).
% f7_01 : la clôture postulée de LT, un individu caché possible ; LT et LQ distinctes
gen_f7(cache, Marques, fr, en, Graphe, Requete) :-
    des_paires(1, [P]), nom_de_langue(fr, P, NT), nom_de_langue(en, P, NQ), cle(NT, CT), cle(NQ, CQ),
    mk(att, designe(fr, CT, i_a), D1), mk(att, designe(en, CQ, i_a), D2), cloture(postulee, fr, CT, X),
    append([[D1, D2], X], Marques),
    graphe_de([[NT]], [], [], Graphe), req(nom(v(x), [CQ]), Requete).
% ca_06 : un designe proposé sous clôture postulée (INV-K4 : en attestees_seules la clôture disparaît)
gen_f7(k4, Marques, L, L, Graphe, Requete) :-
    choix([en, fr], L), des_paires(1, [P]), nom_de_langue(L, P, N), cle(N, C),
    mk(att, designe(L, C, i_a), D1),
    pondere([60-prop, 40-cont], T), mk(T, designe(L, C, i_b), D2),
    cloture(postulee, L, C, X),
    append([[D1, D2], X], Marques),
    graphe_de([[N]], [], [], Graphe), req(nom(v(x), [C]), Requete).
% f7_02 : deux clôtures postulées et un distincts attesté : une distinction documentaire sur postulats
gen_f7(documentaire, Marques, L, L, Graphe, Requete) :-
    choix([en, fr], L), des_paires(2, [P1, P2]),
    nom_de_langue(L, P1, N1), nom_de_langue(L, P2, N2), cle(N1, C1), cle(N2, C2),
    mk(att, designe(L, C1, i_a), D1), mk(att, designe(L, C2, i_b), D2),
    cloture(postulee, L, C1, X1), cloture(postulee, L, C2, X2),
    mk(att, distincts(i_a, i_b, bible), Dis),
    append([[D1, D2, Dis], X1, X2], Marques),
    graphe_de([[N1], [N2]], [], [], Graphe),
    pondere([50-distincts, 50-meme], Q),
    ( Q == distincts -> Op = distincts(v(x), v(y)) ; Op = meme(v(x), v(y)) ),
    req(et([nom(v(x), [C1]), nom(v(y), [C2]), Op]), Requete).

% =====================================================================================================================
% F8 : conflits entre un alias non certain et une distinction certaine
% =====================================================================================================================

gen(f8, Marques, L, L, Graphe, Requete, V) :-
    L = en,
    pondere([30-direct, 15-direct_par_pas_certain, 25-chemin, 10-saul, 10-symetrique, 10-sans_conflit], Forme),
    des_paires(2, [P1, P2]),
    nom_de_langue(L, P1, N1), nom_de_langue(L, P2, N2), cle(N1, C1), cle(N2, C2),
    pondere([85-att, 15-post], TC),                          % le type des clôtures et de la distinction
    pondere([60-prop, 40-cont], TA),                         % le type de l'alias non certain
    gen_f8_k(Forme, L, C1, C2, TC, TA, Marques, Dessin),
    gen_f8_q(Dessin, N1, N2, C1, C2, Graphe, Requete, Q),
    V = v(Forme, Q).

% Dessin : dessin(x, y) : les deux individus des clés (pour la requête) ; saul : une seule clé
gen_f8_k(saul, L, C1, _, TC, TA, Marques, saul(C1)) :- !,
    mk(TC, designe(L, C1, i_a), D1), cloture_tc(TC, L, C1, X1),
    mk(TC, distincts(i_a, i_b, src), Dis), mk(TA, alias(i_a, i_b), Al),
    append([[D1, Dis, Al], X1], Marques).
gen_f8_k(Forme, L, C1, C2, TC, TA, Marques, deux) :-
    mk(TC, designe(L, C1, i_a), D1), mk(TC, designe(L, C2, i_b), D2),
    cloture_tc(TC, L, C1, X1), cloture_tc(TC, L, C2, X2),
    gen_f8_arete(Forme, TC, TA, Aretes),
    append([[D1, D2], X1, X2, Aretes], Marques).
cloture_tc(att, L, C, X) :- cloture(attestee, L, C, X).
cloture_tc(post, L, C, X) :- cloture(postulee, L, C, X).

gen_f8_arete(direct, TC, TA, [Dis, Al]) :-
    mk(TC, distincts(i_a, i_b, src), Dis),
    (   pct(50) -> F = alias(i_a, i_b) ; F = alias(i_b, i_a) ), mk(TA, F, Al).
gen_f8_arete(direct_par_pas_certain, TC, TA, [Dis, Al, Ac]) :-
    mk(TC, distincts(i_a, i_b, src), Dis),
    mk(TA, alias(i_a, i_c), Al), mk(att, alias(i_c, i_b), Ac).
gen_f8_arete(chemin, TC, TA, [A1, A2, Dis, A3]) :-
    % i_a ~ i_c  (non certain), i_d ~ i_b (non certain), distincts(i_c, i_d), alias non certain (i_c, i_d) : l'arête réfutée
    mk(TA, alias(i_a, i_c), A1), mk(TA, alias(i_d, i_b), A2),
    mk(TC, distincts(i_c, i_d, src), Dis), mk(TA, alias(i_c, i_d), A3).
gen_f8_arete(symetrique, TC, _, [Dis, Al]) :-
    mk(prop, distincts(i_a, i_b, src), Dis), mk(TC, alias(i_a, i_b), Al0),
    Al = Al0.
gen_f8_arete(sans_conflit, _, TA, [Al]) :- mk(TA, alias(i_a, i_b), Al).

gen_f8_q(saul(C), N1, _, _, _, Graphe, Requete, inc6) :- !,
    graphe_de([[N1], [N1]], [e1-e2], [], Graphe),
    req(et([nom(v(x), [C]), nom(v(y), [C]), distincts(v(x), v(y))]), Requete).
gen_f8_q(deux, N1, N2, C1, C2, Graphe, Requete, Q) :-
    pondere([20-inc5, 25-inc6, 15-meme, 15-distincts, 15-b4, 10-neutre], Q),
    gen_f8_q_(Q, N1, N2, C1, C2, Graphe, Requete).
gen_f8_q_(inc5, N1, N2, C1, C2, G, R) :-
    graphe_de([[N1, N2]], [], [], G), req(et([nom(v(x), [C1]), nom(v(x), [C2])]), R).
gen_f8_q_(inc6, N1, N2, C1, C2, G, R) :-
    graphe_de([[N1], [N2]], [e1-e2], [], G), req(et([nom(v(x), [C1]), nom(v(y), [C2]), distincts(v(x), v(y))]), R).
gen_f8_q_(meme, N1, N2, C1, C2, G, R) :-
    graphe_de([[N1], [N2]], [], [], G), req(et([nom(v(x), [C1]), nom(v(y), [C2]), meme(v(x), v(y))]), R).
gen_f8_q_(distincts, N1, N2, C1, C2, G, R) :-
    graphe_de([[N1], [N2]], [], [], G), req(et([nom(v(x), [C1]), nom(v(y), [C2]), distincts(v(x), v(y))]), R).
gen_f8_q_(b4, N1, _, _, C2, G, R) :-
    graphe_de([[N1]], [], [], G), req(nom(v(x), [C2]), R).
gen_f8_q_(neutre, N1, _, C1, _, G, R) :-
    graphe_de([[N1]], [], [], G), req(nom(v(x), [C1]), R).

% =====================================================================================================================
% F8i (KSA-4) : le déblocage d'INC-6 par un alias réfuté (AMENDEMENT_CAMPAGNE_A_V2.md, § 2.5 et § 3.1)
% =====================================================================================================================
% Le modèle de CF-07 à CF-09 : ABEL (clos sur {i_a, i_p}) et CAIN (clos sur {i_a, i_q}) partagent i_a et ont chacune un individu propre ; une seconde
% entité distinguée est nommée par SETH, close sur {i_a} seul ou sur {i_a, i_r}. Les variantes (chacune au moins 5 % des cas) :
%   direct                   alias non certain (p, q) et distincts certain (p, q) : conflit direct isolé (CF-07)
%   direct_par_pas_certain   alias non certain (p, t), alias certain (t, q), distincts certain (p, q) : conflit direct par un pas certain
%   chemin                   alias non certains (p, m), (m, n), (n, q) et distincts certain (m, n) : l'arête réfutée est au milieu (CF-09)
%   non_vide                 CF-07 avec i_r dans les clôtures d'ABEL et de CAIN et alias non certain (i_a, i_r) : mondes non vides (CF-08)
%   sans_conflit             alias non certain (p, q), aucune distinction : le témoin (aucun conflit)
%   chemin_sans_arete        X1 (revue du 20/12) : alias non certains (p, m), (m, q) et distincts certain (p, q) : le chemin est réfuté sans arête réfutée, K = K⁻
%   chemin_parallele         X2 (revue du 20/12, F2-L1 plus chemin parallèle) : la variante chemin, plus alias non certains (p, u), (u, q) et distincts certain (p, q) :
%                            le chemin parallèle reste dans K⁻ à côté de l'arête réfutée (m, n) ; la seconde entité est close sur {i_a} seul (six individus au plus)
% La requête : à deux variables (motif Q6 : nom(x, ABEL), nom(x, CAIN), nom(y, SETH), distincts(x, y), texte distinct(e1, e2)) ou à une variable
% (motif CF-01 : nom(x, ABEL), nom(x, CAIN)). La métadonnée conflit_declare(U, V, direct | chemin) est écrite, comme pour les cas ciblés de F8.
% Le générateur ne lit jamais le noyau ; il ne produit aucun attendu.

gen(f8i, Marques, en, en, Graphe, Requete, V) :-
    pondere([15-direct, 12-direct_par_pas_certain, 13-chemin, 12-non_vide, 12-sans_conflit, 18-chemin_sans_arete, 18-chemin_parallele], Forme),
    pondere([70-deux_variables, 30-une_variable], Motif),
    des_paires(3, [P1, P2, P3]),
    nom_de_langue(en, P1, N1), nom_de_langue(en, P2, N2), nom_de_langue(en, P3, N3),
    cle(N1, C1), cle(N2, C2), cle(N3, C3),
    pondere([85-att, 15-post], TC),                          % le type des clôtures et de la distinction
    pondere([60-prop, 40-cont], TA),                         % le type des alias non certains
    ( Forme == non_vide -> R1 = [i_r] ; R1 = [] ),
    (   Forme == non_vide -> Seth = [i_a, i_r]
    ;   Forme == chemin_parallele -> Seth = [i_a]                % six individus au plus (borne d'O2) : ni i_r
    ;   pct(30) -> Seth = [i_a, i_r]
    ;   Seth = [i_a] ),
    Dom1 = [i_a, i_p|R1], Dom2 = [i_a, i_q|R1],
    cloture_f8i(TC, C1, Dom1, X1), cloture_f8i(TC, C2, Dom2, X2), cloture_f8i(TC, C3, Seth, X3),
    gen_f8i_aretes(Forme, TC, TA, Aretes, Declares),
    append([X1, X2, X3, Aretes, Declares], Marques),
    graphe_de([[N1, N2], [N3]], [e1-e2], [], Graphe),
    (   Motif == deux_variables
    ->  req(et([nom(v(x), [C1]), nom(v(x), [C2]), nom(v(y), [C3]), distincts(v(x), v(y))]), Requete)
    ;   req(et([nom(v(x), [C1]), nom(v(x), [C2])]), Requete) ),
    V = v(Forme, Motif).

% la clôture d'une clé : les designe de ses individus, puis l'exhaustif, du type TC
cloture_f8i(TC, C, Dom, Ms) :-
    findall(M, ( member(I, Dom), mk(TC, designe(en, C, I), M) ), Ds),
    cloture_tc(TC, en, C, X),
    append(Ds, X, Ms).

gen_f8i_aretes(direct, TC, TA, [Dis, Al], [conflit_declare(i_p, i_q, direct)]) :-
    mk(TC, distincts(i_p, i_q, src), Dis), mk(TA, alias(i_p, i_q), Al).
gen_f8i_aretes(non_vide, TC, TA, [Dis, Al, Ar], [conflit_declare(i_p, i_q, direct)]) :-
    mk(TC, distincts(i_p, i_q, src), Dis), mk(TA, alias(i_p, i_q), Al), mk(TA, alias(i_a, i_r), Ar).
gen_f8i_aretes(direct_par_pas_certain, TC, TA, [Dis, Al, Ac], [conflit_declare(i_p, i_t, direct)]) :-
    mk(TC, distincts(i_p, i_q, src), Dis), mk(TA, alias(i_p, i_t), Al), mk(att, alias(i_t, i_q), Ac).
gen_f8i_aretes(chemin, TC, TA, [A1, A2, A3, Dis], [conflit_declare(i_m, i_n, chemin)]) :-
    mk(TA, alias(i_p, i_m), A1), mk(TA, alias(i_m, i_n), A2), mk(TA, alias(i_n, i_q), A3), mk(TC, distincts(i_m, i_n, src), Dis).
gen_f8i_aretes(sans_conflit, _, TA, [Al], []) :-
    mk(TA, alias(i_p, i_q), Al).
% X1 (revue du 20/12) : p ~ m ~ q et distincts(p, q) : aucune arête d'alias n'est réfutée (aucun alias n'a ses deux extrémités séparées), K = K⁻ ; le chemin,
% lui, relie deux individus certainement distincts. Aucun conflit déclaré (conflit_declare/3 ne parle que des arêtes réfutées).
gen_f8i_aretes(chemin_sans_arete, TC, TA, [A1, A2, Dis], []) :-
    mk(TA, alias(i_p, i_m), A1), mk(TA, alias(i_m, i_q), A2), mk(TC, distincts(i_p, i_q, src), Dis).
% X2 (revue du 20/12, F2-L1 plus chemin parallèle) : le chemin de CF-09 (arête réfutée (m, n) au milieu) et, à côté, un chemin réfuté sans arête réfutée
% p ~ u ~ q avec distincts(p, q) : K⁻ perd (m, n) et garde le second chemin.
gen_f8i_aretes(chemin_parallele, TC, TA, [A1, A2, A3, Dis, B1, B2, Dis2], [conflit_declare(i_m, i_n, chemin)]) :-
    mk(TA, alias(i_p, i_m), A1), mk(TA, alias(i_m, i_n), A2), mk(TA, alias(i_n, i_q), A3), mk(TC, distincts(i_m, i_n, src), Dis),
    mk(TA, alias(i_p, i_u), B1), mk(TA, alias(i_u, i_q), B2), mk(TC, distincts(i_p, i_q, src2), Dis2).

% =====================================================================================================================
% F9 : le motif F-26
% =====================================================================================================================

gen(f9, Marques, en, en, Graphe, Requete, V) :-
    jetons(J0), permuter(J0, J1), length(Js, 4), append(Js, _, J1),
    Js = [TA, TB, TC, TD], maplist(cle, Js, [KA, KB, KC, KD]),
    % les individus : B et C partagent un individu avec 70 % de chances
    (   pct(70) -> IA = i_a, IB = i_b, IC = i_b
    ;   choix([i_a, i_b, i_c], IA), choix([i_a, i_b, i_c], IB), choix([i_a, i_b, i_c], IC) ),
    mk(att, designe(en, KA, IA), DA), mk(att, designe(en, KB, IB), DB), mk(att, designe(en, KC, IC), DC),
    % l'échappatoire : la clé de D n'a aucun candidat (« par la clé »), ou une clôture vide, ou un individu sans clôture
    pondere([55-rien, 20-cloture_vide, 25-designe], Esc),
    (   Esc == rien -> XD = []
    ;   Esc == cloture_vide -> cloture(attestee, en, KD, XD)
    ;   mk(att, designe(en, KD, i_c), Dd), XD = [Dd] ),
    % les clôtures de A, B, C : aucune (15 %), ou attestée / postulée / aucune pour chacune
    (   pct(15) -> Sans = oui ; Sans = non ),
    cloture_f9(Sans, KA, XA), cloture_f9(Sans, KB, XB), cloture_f9(Sans, KC, XC),
    mk(att, sens(en, n, w, sa), S1), mk(att, sens(en, n, w, sb), S2), mk(att, exhaustif(sens(en, n, w)), S3),
    mk(att, sous(sa, t1), S4), mk(att, sous(sb, t1), S5),
    append([[DA, DB, DC], XD, XA, XB, XC, [S1, S2, S3, S4, S5]], Marques),
    % le graphe : une entité de type w ; les occurrences n1..n4 sont les jetons dans un ordre tiré (renommage)
    pondere([80-quatre, 20-deux], Forme),
    (   Forme == quatre
    ->  permuter([TA, TB, TC, TD], Noms), Q = et([type(v(x), t1), nom(v(x), [KA, KB]), nom(v(x), [KC, KD])])
    ;   permuter([TB, TC], Noms), Q = et([type(v(x), t1), nom(v(x), [KB]), nom(v(x), [KC])]) ),
    graphe_f9(Noms, Graphe), req(Q, Requete),
    V = v(Forme, Esc, Sans).

cloture_f9(oui, _, []) :- !.
cloture_f9(non, K, X) :- pondere([55-attestee, 25-postulee, 20-absente], S), cloture(S, en, K, X).

graphe_f9(Noms, G) :-
    porteur(P1),
    findall(nom(Id, e1, Nom, P), ( nth1(K, Noms, Nom), atom_concat(n, K, Id), porteur(P) ), Ns),
    G = [entite(e1, w, P1)|Ns].

% =====================================================================================================================
% F10 : K invalides
% =====================================================================================================================

gen(f10, Marques, en, en, Graphe, Requete, V) :-
    pondere([30-k5, 25-x1, 15-absent, 15-multiple, 15-les_deux], V),
    gen_f10(V, Marques),
    Graphe = [entite(e1, homme, p_1), nom(n1, e1, david, p_2)],
    Requete = requete(q, nom(v(x), ['DAVID'])).

gen_f10(k5, Marques) :-
    pondere([50-un, 50-deux], Long),
    (   Long == un -> mk(att, alias(i_a, i_b), A), Ids = [A]
    ;   mk(att, alias(i_a, i_c), A1), mk(att, alias(i_c, i_b), A2), Ids = [A1, A2] ),
    pondere([70-att, 30-post], TD), mk(TD, distincts(i_a, i_b, s), Dis),
    mk(att, designe(en, 'DAVID', i_a), D),
    append([[D], Ids, [Dis]], Marques).
gen_f10(x1, Marques) :-
    mk(att, designe(en, 'DAVID', i_d), D1),
    pondere([60-prop, 40-cont], T), mk(T, designe(en, 'DAVID', i_e), D2),
    mk(att, exhaustif(designe(en, 'DAVID')), X),
    Marques = [D1, D2, X].
% le fait fautif est consulté par la requête (le noyau ne contrôle INV-K1 qu'à l'emploi d'un fait) : un designe ou la clôture de DAVID
gen_f10(absent, Marques) :-
    mk(att, designe(en, 'DAVID', i_d), D1),
    pondere([60-designe, 40-exhaustif], Quoi),
    (   Quoi == designe -> Marques = [D1, sans_fondement(designe(en, 'DAVID', i_e))]
    ;   Marques = [D1, sans_fondement(exhaustif(designe(en, 'DAVID')))] ).
gen_f10(multiple, Marques) :-
    mk(att, designe(en, 'DAVID', i_d), D1),
    pondere([60-designe, 40-exhaustif], Quoi),
    (   Quoi == designe
    ->  F = designe(en, 'DAVID', i_e)
    ;   F = exhaustif(designe(en, 'DAVID')) ),
    mk(att, F, A), mk(prop, F, B),
    Marques = [D1, multi_fondement(F, [A, B])].
gen_f10(les_deux, Marques) :-
    % deux fautes en un seul K : INV-K5 (i_a, i_b, i_c) et INV-X1 (i_d, i_e) ; le témoin d'INV-K5 passe le premier
    gen_f10(k5, M1), gen_f10(x1, M2), append(M1, M2, Marques).
