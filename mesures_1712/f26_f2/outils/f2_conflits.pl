/*  Mesure F-2 (docs/REGISTRE_DECISIONS.md, F-2 ; docs/BILAN_NOYAU_0_4.md, F-0, F-2, F-3 ; docs/NOYAU_0_4.md, § 6, B5) : la fréquence, dans un K,
    des conflits « un alias non certain contredit un `distincts` certain ».

    OUTIL DE MESURE, HORS DU MOTEUR : ne modifie ni K ni ses invariants. Il lit un K chargé (module de K, interface 0.4 : K:alias/2,
    K:distincts/3, K:designe/3, K:fondement/2) et rapporte, sans rien changer :
      - les faits : individus, alias certains et non certains, distincts certains et non certains, désignations ;
      - le CONFLIT, au sens de B5 (lies_inc5/3) : deux individus I et J dans une même composante d'alias quelconques, dont les classes
        d'alias certains sont séparées par un distincts certain (certainement_distincts/4). Un tel couple n'est PAS relié par INC-5 (B5),
        mais l'est par INC-6 (alias quelconques) : c'est l'excès de prudence de F-3 ;
      - les couples d'individus et de clés (langue, clé) concernés, les composantes touchées, un plus court chemin d'alias pour chaque
        paire de classes en conflit (avec la certitude de chaque pas), et le nombre de conflits directs (un pas non certain relie
        déjà deux classes séparées) contre ceux qui passent par un chemin.
    Les définitions de certitude sont celles du moteur : satisfaction:certain_fondement/1 (attestee, postulat).

    Usage :  swipl f2_conflits.pl DEPOT K_DIR SORTIE.json        (K compilé : choisir_k, comme les outils de mesure)
             swipl f2_conflits.pl DEPOT --module NOM SORTIE.json  (un K déjà en mémoire : contrôles positifs, avec le harnais de test)  */
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(assoc)).
:- use_module(library(pairs)).
:- use_module(library(json)).
:- use_module(library(yall)).
:- initialization(main, main).

main :-
    current_prolog_flag(argv, Argv),
    (   Argv = [Depot, '--module-harnais', Nom, Sortie] -> pour_harnais(Depot, Nom, Sortie)
    ;   Argv = [Depot, KDir, Sortie] -> pour_k(Depot, KDir, Sortie)
    ;   throw(error(usage_incorrect(Argv), _))
    ).

charger_noyau(Depot) :-
    atom_concat(Depot, '/oedipamaas/socle', Socle), asserta(user:file_search_path(socle, Socle)),
    atom_concat(Depot, '/outils/noyau/choix_k', Choix), use_module(Choix),
    use_module(socle(oedipamaas)), use_module(socle(satisfaction)).

pour_k(Depot, KDir, Sortie) :-
    charger_noyau(Depot),
    choix_k:options_k(['--k', KDir], Opts, Rest), ( Rest == [] -> true ; throw(error(usage_incorrect(Rest), _)) ),
    choix_k:valider_et_choisir_k(Opts, KInfo), choix_k:k_module(KInfo, K), choix_k:k_mode_json(KInfo, Km),
    rapport(K, R0), R = R0.put(k, Km),
    ecrire(Sortie, R).

% un K de test construit par le harnais (tests/plunit/donnees_noyau04/t_harnais.pl), pour les contrôles positifs
pour_harnais(Depot, Nom, Sortie) :-
    charger_noyau(Depot),
    atom_concat(Depot, '/tests/plunit/donnees_noyau04/t_harnais', H), use_module(H),
    cas_controle(Nom, Faits),
    t_harnais:reconstruire_k(Nom, Nom, complet, Faits),
    rapport(Nom, R), ecrire(Sortie, R.put(k, _{module: Nom, harnais: true})).

ecrire(Sortie, R) :-
    setup_call_cleanup(open(Sortie, write, S, [encoding(utf8)]), json_write_dict(S, R, [width(100)]), close(S)),
    format("~q~n", [R.resume]).

% ----------------------------------------------------------------------------------------------------------------------------------
% les faits d'un K (certitude du moteur : fondement attestee ou postulat)

k_defini(K, N/A) :- functor(H, N, A), predicate_property(K:H, defined).

certitude(K, Fait, C) :-
    findall(F, K:fondement(Fait, F), Fs),
    (   Fs = [F0] -> ( satisfaction:certain_fondement(F0) -> C = c ; C = nc )
    ;   Fs == [] -> throw(error(fondement_absent(Fait), _))
    ;   throw(error(fondement_multiple(Fait), _))
    ).

% un pas d'alias non orienté {A, B} : certain s'il existe un fait certain parmi alias(A,B) et alias(B,A) (nom_pas_alias/4 du moteur)
faits_alias(K, Pas) :-
    (   k_defini(K, alias/2) -> true ; Pas = [] ),
    (   var(Pas)
    ->  findall(A-B, ( K:alias(A0, B0), A0 \== B0, ( A0 @< B0 -> A = A0, B = B0 ; A = B0, B = A0 ) ), Ps0), sort(Ps0, Ps),
        findall(p(A, B, C),
                ( member(A-B, Ps),
                  findall(Ci, ( member(F, [alias(A, B), alias(B, A)]), call(K:F), certitude(K, F, Ci) ), Cs),
                  ( memberchk(c, Cs) -> C = c ; C = nc ) ),
                Pas)
    ;   true
    ).

faits_distincts(K, Ds) :-
    (   k_defini(K, distincts/3)
    ->  findall(A-B-C, ( K:distincts(A0, B0, S), A0 \== B0, ( A0 @< B0 -> A = A0, B = B0 ; A = B0, B = A0 ),
                         certitude(K, distincts(A0, B0, S), C) ), Ds0), sort(Ds0, Ds)
    ;   Ds = []
    ).

faits_designe(K, Des) :-
    (   k_defini(K, designe/3) -> findall(L-C-I, K:designe(L, C, I), Des0), sort(Des0, Des) ; Des = [] ).

% ----------------------------------------------------------------------------------------------------------------------------------
% union-find fonctionnel sur des assoc : Rep(N) = le plus petit nœud de la composante

composantes(Noeuds, Aretes, Rep) :-
    list_to_assoc([], A0),
    foldl([N, X0, X]>>put_assoc(N, X0, N, X), Noeuds, A0, UF0),
    foldl(unir, Aretes, UF0, UF),
    findall(N-R, ( member(N, Noeuds), racine(UF, N, R) ), Ps), list_to_assoc(Ps, Rep).
racine(UF, N, R) :- get_assoc(N, UF, P), ( P == N -> R = N ; racine(UF, P, R) ).
unir(A-B, UF0, UF) :-
    racine(UF0, A, Ra), racine(UF0, B, Rb),
    (   Ra == Rb -> UF = UF0 ; ( Ra @< Rb -> put_assoc(Rb, UF0, Ra, UF) ; put_assoc(Ra, UF0, Rb, UF) ) ).

% ----------------------------------------------------------------------------------------------------------------------------------
rapport(K, R) :-
    faits_alias(K, Pas), faits_distincts(K, Ds), faits_designe(K, Des),
    findall(A, ( member(p(A, _, _), Pas) ; member(p(_, A, _), Pas) ; member(A-_-_, Ds) ; member(_-A-_, Ds) ; member(_-_-A, Des) ), Ns0),
    sort(Ns0, Noeuds),
    include([p(_, _, C)]>>( C == c ), Pas, PasC), include([p(_, _, C)]>>( C == nc ), Pas, PasNC),
    include([_-_-C]>>( C == c ), Ds, DsC), include([_-_-C]>>( C == nc ), Ds, DsNC),
    findall(A-B, member(p(A, B, c), PasC), AretesC),
    findall(A-B, member(p(A, B, _), Pas), AretesTout),
    composantes(Noeuds, AretesC, Cls),                  % classes d'alias certains
    composantes(Noeuds, AretesTout, Comp),              % composantes d'alias quelconques
    % couples de classes séparées par un distincts certain
    findall(Ca-Cb, ( member(A-B-c, Ds), get_assoc(A, Cls, Ra), get_assoc(B, Cls, Rb), Ra \== Rb, ( Ra @< Rb -> Ca = Ra, Cb = Rb ; Ca = Rb, Cb = Ra ) ), Sep0),
    sort(Sep0, Sep),
    % INV-K5 : un distincts certain entre deux individus d'une même classe d'alias certains (K invalide ; la précondition du moteur le refuse)
    findall(A-B, ( member(A-B-c, Ds), get_assoc(A, Cls, R1), get_assoc(B, Cls, R2), R1 == R2 ), Inv5),
    % les membres de chaque classe, de chaque composante
    findall(R-N, ( member(N, Noeuds), get_assoc(N, Cls, R) ), CM0), keysort(CM0, CM1), group_pairs_by_key(CM1, Classes),
    findall(R-N, ( member(N, Noeuds), get_assoc(N, Comp, R) ), PM0), keysort(PM0, PM1), group_pairs_by_key(PM1, Composantes),
    % LE CONFLIT : deux classes d'une même composante d'alias quelconques, séparées par un distincts certain
    findall(Ca-Cb, ( member(Ca-Cb, Sep), get_assoc(Ca, Comp, Xa), get_assoc(Cb, Comp, Xb), Xa == Xb ), Conflits),
    findall(Ca-Cb-Rc, ( member(Ca-Cb, Conflits), get_assoc(Ca, Comp, Rc) ), ConfRc),
    findall(Rc, member(_-_-Rc, ConfRc), Rcs0), sort(Rcs0, ComposantesTouchees),
    % les couples d'individus (I, J) concernés = produit des membres des deux classes
    findall(NA-NB, ( member(Ca-Cb, Conflits), memberchk(Ca-MA, Classes), memberchk(Cb-MB, Classes), length(MA, NA), length(MB, NB) ), Tailles),
    foldl([NA-NB, S0, S]>>( S is S0 + NA * NB ), Tailles, 0, CouplesIndividus),
    % les couples de clés (langue, clé) concernés : les clés de chaque classe, deux à deux
    findall(Cle1-Cle2, ( member(Ca-Cb, Conflits), memberchk(Ca-MA, Classes), memberchk(Cb-MB, Classes),
                         member(I, MA), member(L1-C1-I, Des), Cle1 = L1:C1,
                         member(J, MB), member(L2-C2-J, Des), Cle2 = L2:C2,
                         Cle1 \== Cle2 ), CC0),
    findall(P, ( member(X-Y, CC0), ( X @< Y -> P = X-Y ; P = Y-X ) ), CC1), sort(CC1, CouplesCles),
    % conflits directs : un pas NON certain relie déjà deux classes séparées par un distincts certain
    findall(A-B, ( member(p(A, B, nc), Pas), get_assoc(A, Cls, Ra), get_assoc(B, Cls, Rb), Ra \== Rb,
                   ( Ra @< Rb -> Pa = Ra-Rb ; Pa = Rb-Ra ), memberchk(Pa, Sep) ), Directs),
    % un plus court chemin d'alias (tous pas confondus) pour chaque paire de classes en conflit
    findall(Ex, ( member(Ca-Cb, Conflits), memberchk(Ca-MA, Classes), memberchk(Cb-MB, Classes),
                  chemin_court(Pas, MA, MB, Chemin), Chemin = [_|_],
                  exemple(K, Ds, Des, Ca, Cb, MA, MB, Chemin, Ex) ), Exemples0),
    sort(Exemples0, Exemples),
    include([E]>>( get_dict(longueur, E, Lg), Lg =:= 1 ), Exemples, ParUnPas),
    length(Noeuds, NNoeuds), length(Pas, NPas), length(PasC, NPasC), length(PasNC, NPasNC), length(Ds, NDs), length(DsC, NDsC),
    length(DsNC, NDsNC), length(Des, NDes), length(Composantes, NComp), length(Classes, NClasses),
    include([_-Ms]>>( Ms = [_, _|_] ), Composantes, CompNonTriv), length(CompNonTriv, NCompNonTriv),
    findall(Rc, ( member(Rc-Ms, Composantes), Ms = [_, _|_], member(p(A, B, nc), Pas), get_assoc(A, Comp, Rc), get_assoc(B, Comp, Rc) ), RcNC0),
    sort(RcNC0, RcNC), length(RcNC, NCompAvecNC),
    length(Conflits, NConfl), length(ComposantesTouchees, NTouchees), length(CouplesCles, NCC), length(Directs, NDirects),
    length(Inv5, NInv5), length(ParUnPas, NUnPas),
    aggregate_all(count, ( k_defini(K, exhaustif/1), K:exhaustif(designe(_, _)) ), NExh),
    (   k_defini(K, individu/3) -> aggregate_all(count, K:individu(_, _, _), NIndiv) ; NIndiv = 0 ),
    recompte_moteur(K, Noeuds, NMoteur),
    ( NMoteur =:= CouplesIndividus -> Concordant = true ; Concordant = false ),
    Resume = _{recompte_par_les_definitions_du_moteur: NMoteur, concordant_avec_le_moteur: Concordant, individus: NNoeuds, alias_certains: NPasC, alias_non_certains: NPasNC, distincts_certains: NDsC, distincts_non_certains: NDsNC,
               designations: NDes, conflits_paires_de_classes: NConfl, conflits_couples_d_individus: CouplesIndividus,
               conflits_couples_de_cles: NCC, composantes_touchees: NTouchees, conflits_directs_par_un_pas_non_certain: NDirects,
               conflits_par_un_seul_pas: NUnPas, violations_inv_k5: NInv5},
    findall(S, ( member(X-Y, CouplesCles), format(string(S), "~q ~~ ~q", [X, Y]) ), CouplesClesS),
    findall(S, ( member(X-Y, Sep), format(string(S), "~q ~~ ~q", [X, Y]) ), SepS),
    findall(S, ( member(X-Y, Inv5), format(string(S), "~q ~~ ~q", [X, Y]) ), Inv5S),
    R = _{resume: Resume,
          faits: _{individus_dans_alias_distincts_designe: NNoeuds, alias: NPas, alias_certains: NPasC, alias_non_certains: NPasNC,
                   distincts: NDs, distincts_certains: NDsC, distincts_non_certains: NDsNC, designe: NDes, exhaustif_designe: NExh,
                   individu_termes: NIndiv, classes_d_alias_certains: NClasses, composantes_d_alias_quelconques: NComp,
                   composantes_non_triviales: NCompNonTriv, composantes_avec_un_alias_non_certain: NCompAvecNC,
                   paires_de_classes_separees_par_un_distincts_certain: SepS, violations_inv_k5: Inv5S},
          conflits: _{paires_de_classes_en_conflit: NConfl, couples_d_individus: CouplesIndividus, couples_de_cles: NCC,
                      composantes_touchees: NTouchees, conflits_directs: NDirects, conflits_par_un_seul_pas: NUnPas,
                      couples_de_cles_liste: CouplesClesS},
          exemples: Exemples}.

% le contrôle croisé : les couples d'individus I @< J que le MOTEUR dit reliés par des alias quelconques (alias_mem/5, mode tout) ET
% certainement distincts aux alias certains près (certainement_distincts/4) : la définition même de B5 (lies_inc5/3, négation comprise).
% Quadratique : au plus 4 000 individus, sinon l'outil le dit (aucun repli silencieux).
recompte_moteur(K, Noeuds, N) :-
    length(Noeuds, Nn),
    (   Nn > 4000 -> throw(error(trop_d_individus_pour_le_recompte(Nn), _)) ; true ),
    satisfaction:ouvrir_session(K),
    aggregate_all(count, ( member(I, Noeuds), member(J, Noeuds), I @< J, satisfaction:alias_mem(K, tout, [], I, J),
                           satisfaction:certainement_distincts(K, I, J, _) ), N).

% le plus court chemin (BFS sur tous les pas d'alias) d'un membre de MA à un membre de MB : liste de pas A-B-C(ertitude)
chemin_court(Pas, MA, MB, Chemin) :-
    findall(A-(B-C), ( member(p(X, Y, C), Pas), ( A = X, B = Y ; A = Y, B = X ) ), Arcs0), keysort(Arcs0, Arcs),
    bfs(Arcs, MA, MB, Chemin).
bfs(Arcs, Sources, Cibles, Chemin) :-
    findall(S-[], member(S, Sources), File0),
    list_to_assoc([], V00), foldl([S, V0, V]>>put_assoc(S, V0, true, V), Sources, V00, Vus),
    bfs_(File0, Arcs, Cibles, Vus, Chemin0), reverse(Chemin0, Chemin).
bfs_([N-Ch|_], _, Cibles, _, Ch) :- memberchk(N, Cibles), Ch \== [], !.
bfs_([N-Ch|File], Arcs, Cibles, Vus0, Chemin) :-
    findall(B-[N-B-C|Ch], ( member(N0-(B-C), Arcs), N0 == N, \+ get_assoc(B, Vus0, _) ), Succ0),
    foldl([B-Ch1, V0-F0, V-F]>>( get_assoc(B, V0, _) -> V = V0, F = F0 ; put_assoc(B, V0, true, V), append(F0, [B-Ch1], F) ), Succ0, Vus0-[], Vus-Nouveaux),
    append(File, Nouveaux, File1),
    bfs_(File1, Arcs, Cibles, Vus, Chemin).

exemple(_K, _Ds, Des, Ca, Cb, MA, MB, Chemin, _{classe_a: Ca, classe_b: Cb, membres_a: MA, membres_b: MB, chemin: Pas, longueur: Lg,
                                               pas_non_certains: NNC, cles_a: ClesA, cles_b: ClesB}) :-
    length(Chemin, Lg),
    findall(S, ( member(X-Y-C, Chemin), format(string(S), "~q - ~q (~w)", [X, Y, C]) ), Pas),
    aggregate_all(count, member(_-_-nc, Chemin), NNC),
    findall(S, ( member(I, MA), member(L-Cl-I, Des), format(string(S), "~q:~q", [L, Cl]) ), ClesA),
    findall(S, ( member(I, MB), member(L-Cl-I, Des), format(string(S), "~q:~q", [L, Cl]) ), ClesB).

% ----------------------------------------------------------------------------------------------------------------------------------
% les cas de contrôle (harnais de test) : faits de K à la manière de tests/plunit/donnees_noyau04 (att = attesté, prop = proposé)

% DAVID / GOLIATH : le contre-exemple de B5. alias(i_david, i_goliath) proposé ; distincts(i_david, i_goliath) attesté.
cas_controle(kc_direct, [att(designe(en, 'DAVID', i_david)), att(designe(en, 'GOLIATH', i_goliath)),
                         prop(alias(i_david, i_goliath)), att(distincts(i_david, i_goliath, essai))]).
% un conflit par chemin : i1 - i2 - i3, deux pas proposés, distincts(i1, i3) attesté (aucun pas ne contredit seul)
cas_controle(kc_chemin, [att(designe(en, 'AAA', i1)), att(designe(en, 'BBB', i2)), att(designe(en, 'CCC', i3)),
                         prop(alias(i1, i2)), prop(alias(i2, i3)), att(distincts(i1, i3, essai))]).
% aucun conflit : un alias proposé entre deux individus que rien ne sépare ; un distincts attesté ailleurs
cas_controle(kc_aucun, [att(designe(en, 'AAA', i1)), att(designe(en, 'BBB', i2)), att(designe(en, 'CCC', i3)),
                        prop(alias(i1, i2)), att(distincts(i1, i3, essai))]).
% un alias CERTAIN et un distincts certain entre classes distinctes, dans deux composantes séparées : aucun conflit
cas_controle(kc_certain, [att(designe(en, 'AAA', i1)), att(designe(en, 'BBB', i2)), att(designe(en, 'CCC', i3)), att(designe(en, 'DDD', i4)),
                          att(alias(i1, i2)), att(distincts(i1, i3, essai)), prop(alias(i3, i4))]).
