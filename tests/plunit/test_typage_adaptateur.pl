:- encoding(utf8).
/*  La ressource calculée sur de petites notations construites à la main (docs/ETAPE2_SENS_LIBELLES.md, § 4.2 à § 4.4, § 4.6,
    § 5.4, § 6.2, § 7.1, § 7.2). La base synthétique est dans aide_typage_base.pl (familles 91 à 98, décrites en tête). La table
    des sortes est la table réelle ; la configuration est config_defaut.pl (clôture K1 des noms anglais, fondements hypothétiques).

    Attendus (spécification) :
      91   « birds: crane » (crane : animal, plante, artefact, nourriture, personne) sous un en-tête animal : la plante et la
           personne tombent (axiomes animal/plante et personne/animal, § 4.6) ; l'artefact et la nourriture restent (indices) ;
           la clé française « grue » reçoit ce domaine (T2), son sens étranger et ⊥ tombent ;
      92   un ancêtre porte « changing » (un sens verb.change) : axiomes suspendus, rien n'est exclu, et la suspension est
           consignée (§ 4.6) ; 93, témoin : « sitting » ne suspend pas ;
      94   coordination « and » : abstention (§ 4.6) ;
      95   têtes « or » : n'est exclu qu'un sens disjoint de toutes les têtes (§ 4.3) ;
      96   une tête sans sens (inventaire ouvert) : rien n'est exclu (§ 4.6, clôture exigée) ;
      97, 961, 962   sœurs : LION (animal) ferme l'en-tête « figures » sur l'animal, qui exclut la plante de LAUREL (§ 4.4) ;
           sans LION (961), ou avec une sœur à inventaire ouvert (962), rien n'est exclu ;
      98   sœurs animal seul et plante seule sous « figures » : composante contradictoire (§ 4.6, § 5.4). */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(readutil)).
:- use_module('aide_typage').
:- use_module('aide_typage_base').
:- use_module('../../oedipamaas/typage/ressource', []).
:- use_module('../../oedipamaas/typage/cas', []).

:- dynamic defaut_/1.
defaut(R) :- defaut_(R), !.
defaut(R) :- installer_base([]), lire_config_defaut(C), calculer(C, R), assertz(defaut_(R)).

% ---- lecture (ressource/11 : Version, Points, DomainesInitiaux, Exclusions, Domaines, MemePoints, Appariements, Temoins,
%      Premisses, Contradictions, Suspensions)

version_(ressource(V, _, _, _, _, _, _, _, _, _, _), V).
points(ressource(_, P, _, _, _, _, _, _, _, _, _), P).
initiaux(ressource(_, _, I, _, _, _, _, _, _, _, _), I).
exclusions(ressource(_, _, _, E, _, _, _, _, _, _, _), E).
domaines(ressource(_, _, _, _, D, _, _, _, _, _, _), D).
memes(ressource(_, _, _, _, _, M, _, _, _, _, _), M).
appariements(ressource(_, _, _, _, _, _, A, _, _, _, _), A).
temoins(ressource(_, _, _, _, _, _, _, T, _, _, _), T).
premisses(ressource(_, _, _, _, _, _, _, _, P, _, _), P).
contradictions(ressource(_, _, _, _, _, _, _, _, _, C, _), C).
suspensions(ressource(_, _, _, _, _, _, _, _, _, _, S), S).

point(R, N, L, Mot, P) :-
    points(R, Ps),
    ( ground(N-L-Mot) -> memberchk(point(P, N, L, _, _, Mot), Ps) ; member(point(P, N, L, _, _, Mot), Ps) ).
restant(R, N, L, Mot, V, Etat) :- point(R, N, L, Mot, P), domaines(R, Ds), memberchk(domaine(P, V0, Etat), Ds), sort(V0, V).
restant(R, N, L, Mot, V) :- restant(R, N, L, Mot, V, _).
exclus(R, N, L, Mot, Vs) :-
    point(R, N, L, Mot, P), exclusions(R, Es), findall(V, member(exclusion(P, V, _, _), Es), Vs0), sort(Vs0, Vs).

notation_en(N, A) :- member(N-A, ['91A(CRANE)'-crane, '93A(CRANE)'-crane]).
tous_les_sens([110000010, 110000011, 110000012, 110000013, 110000014]).

% ---- les invariants du § 7.1 sur la ressource
invariants(R) :-
    points(R, Ps), initiaux(R, Is), exclusions(R, Es), domaines(R, Ds), temoins(R, Ts), memes(R, Ms), premisses(R, Pr),
    contradictions(R, Ks),
    assertion(Ps \== []),
    forall(member(point(P, _, _, _, _, _), Ps),
           ( assertion(memberchk(domaine_initial(P, _, _), Is)), assertion(memberchk(domaine(P, _, _), Ds)) )),
    forall(member(domaine(P, Rest, Etat), Ds),
           ( memberchk(domaine_initial(P, Init, _), Is),
             % INV-Δ2
             forall(( member(V, Init), \+ memberchk(V, Rest) ), assertion(exclue(P, V, Es))),
             forall(member(exclusion(P, V, _, _), Es), assertion(\+ memberchk(V, Rest))),
             % INV-Δ3
             (   Etat == vide -> assertion(( Rest == [], Ks \== [] ))
             ;   assertion(Rest \== []),
                 assertion(( member(temoin(_, Aff), Ts), member(Q-W, Aff), meme(P, Q, Ms), memberchk(W, Rest) )) ) )),
    % INV-Δ4 : aucune exclusion de compatibilité sur ⊥
    forall(member(exclusion(_, bot, C, _), Es), assertion(( C = trad(_) ; C = ac(_, [trad(_)]) ; C = ac(_, [sans_temoin]) ))),
    % § 6.2 : chaque prémisse citée est dans premisse/2
    forall(( member(exclusion(_, _, _, Cles), Es), member(K, Cles) ), assertion(memberchk(premisse(K, _), Pr))).

exclue(P, V, Es) :- member(exclusion(P, V, _, _), Es), !.
meme(P, Q, Ms) :- ( Q = P ; member(meme_point(P, Q, _), Ms) ; member(meme_point(Q, P, _), Ms) ).

fondement_de(R, K, F) :- premisses(R, Pr), memberchk(premisse(K, F), Pr).

% ======================================================================================================================
:- begin_tests(typage_adaptateur).

% contrôle de la base synthétique : les clés sont dans la population (sinon les négatifs passeraient à vide)
test(base_prise_en_compte) :-
    defaut(R),
    forall(member(N, ['91A(CRANE)', '92A(CRANE)', '93A(CRANE)', '94A(CRANE)', '95A(CRANE)', '96A(CRANE)', '97A(LION)',
                      '97A(LAUREL)', '961A(LAUREL)', '962A(ZORG)', '962A(LAUREL)', '98A(LION)', '98A(ROSE)']),
           assertion(once(point(R, N, en, _, _)))),
    assertion(point(R, '91A(CRANE)', fr, grue, _)).

test(version_borne_des_cas) :-
    defaut(R), version_(R, V), assertion(V = v(_, empreintes(_), borne_cas(64))).

% § 4.3 et § 4.6, positif
test(axiomes_excluent) :-
    defaut(R),
    assertion(exclus(R, '91A(CRANE)', en, crane, [110000011, 110000014])),
    assertion(restant(R, '91A(CRANE)', en, crane, [110000010, 110000012, 110000013])),
    assertion(restant(R, '91A(CRANE)', en, bird, [110000001], fixe)).

% § 4.6, négatif : les indices animal/artefact et animal/nourriture n'excluent pas
test(indices_n_excluent_pas) :-
    defaut(R), restant(R, '91A(CRANE)', en, crane, V),
    assertion(( memberchk(110000012, V), memberchk(110000013, V) )).

% § 4.6, limite : sans la clôture de configuration, aucun inventaire n'est clos : aucune exclusion nulle part
test(sans_cloture_aucune_exclusion) :-
    installer_base([]), config_sans_cloture(C), calculer(C, R),
    assertion(exclusions(R, [])),
    assertion(( restant(R, '91A(CRANE)', en, crane, V), memberchk(bot, V), subset([110000011, 110000014], V) )),
    assertion(contradictions(R, [])),
    invariants(R).

% § 4.6 : suspension par changement d'état (le verbe « changing » a un sens verb.change, qui n'est pas son premier)
test(suspension_par_un_ancetre) :-
    defaut(R), tous_les_sens(T),
    assertion(restant(R, '92A(CRANE)', en, crane, T)),
    assertion(exclus(R, '92A(CRANE)', en, crane, [])).

test(suspension_consignee) :-
    defaut(R), point(R, '92A(CRANE)', en, crane, P), suspensions(R, S),
    assertion(( memberchk(suspension(P, _, Verbes), S), Verbes \== [] )),
    % rien n'est suspendu ailleurs
    forall(member(suspension(Q, _, _), S), assertion(( Q = p(N, _, _), sub_atom(N, 0, _, _, '92') ))).

% témoin : un verbe sans sens verb.change ne suspend pas
test(un_verbe_sans_changement_ne_suspend_pas) :-
    defaut(R),
    assertion(exclus(R, '93A(CRANE)', en, crane, [110000011, 110000014])).

test(coordination_abstention) :-
    defaut(R), tous_les_sens(T),
    assertion(restant(R, '94A(CRANE)', en, crane, T)),
    assertion(exclus(R, '94A(CRANE)', en, crane, [])),
    assertion(exclus(R, '94A(CRANE)', en, bird, [])),
    assertion(exclus(R, '94A(CRANE)', en, tree, [])).

test(tetes_disjonctives) :-
    defaut(R),
    assertion(exclus(R, '95A(CRANE)', en, crane, [110000014])),
    assertion(( point(R, '95A(CRANE)', en, crane, P), exclusions(R, Es), memberchk(exclusion(P, 110000014, cls([_, _]), _), Es) )).

test(tete_sans_sens_aucune_exclusion) :-
    defaut(R), tous_les_sens(T),
    assertion(restant(R, '96A(CRANE)', en, crane, T)).

% § 4.4 : les sœurs agissent par l'en-tête partagé
test(soeurs_par_l_en_tete) :-
    defaut(R),
    assertion(restant(R, '97A(LAUREL)', en, figure, [110000030], fixe)),
    assertion(restant(R, '97A(LAUREL)', en, laurel, [110000051], fixe)),
    assertion(restant(R, '97A(LION)', en, lion, [110000040], fixe)).

test(sans_la_soeur_rien) :-
    defaut(R),
    assertion(restant(R, '961A(LAUREL)', en, figure, [110000030, 110000031])),
    assertion(restant(R, '961A(LAUREL)', en, laurel, [110000050, 110000051])).

test(soeur_ouverte_ne_restreint_pas) :-
    defaut(R),
    assertion(restant(R, '962A(LAUREL)', en, figure, [110000030, 110000031])),
    assertion(restant(R, '962A(LAUREL)', en, laurel, [110000050, 110000051])),
    assertion(restant(R, '962A(ZORG)', en, zorg, [bot])).

test(composante_contradictoire) :-
    defaut(R),
    forall(member(N-M, ['98A(LION)'-lion, '98A(LION)'-figure, '98A(ROSE)'-rose, '98A(ROSE)'-figure]),
           assertion(restant(R, N, en, M, [], vide))),
    assertion(( contradictions(R, Ks), memberchk(contradiction(comp(_), _, _), Ks) )).

% P_pref : l'en-tête hérité est la même occurrence (meme_point), avec sa raison
test(en_tete_herite_meme_point) :-
    defaut(R), memes(R, Ms),
    point(R, '91A(CRANE)', en, bird, P), point(R, '91A', en, bird, P0),
    assertion(memberchk(meme_point(P, P0, prefixe_herite('91A')), Ms)).

% § 4.2 : l'appariement forcé et le transfert (T2)
test(appariement_et_transfert) :-
    defaut(R),
    point(R, '91A(CRANE)', en, crane, Pen), point(R, '91A(CRANE)', fr, grue, Pfr),
    appariements(R, As),
    assertion(memberchk(appariement('91A(CRANE)', Pen, Pfr, vitale(_)), As)),
    assertion(restant(R, '91A(CRANE)', fr, grue, [110000010, 110000012, 110000013])),
    exclusions(R, Es),
    assertion(memberchk(exclusion(Pfr, 110000099, trad(Pen), _), Es)),
    assertion(memberchk(exclusion(Pfr, bot, trad(Pen), _), Es)).

% T1 : le français (inventaires ouverts) n'exclut aucun sens anglais
test(sans_francais_memes_domaines_anglais) :-
    defaut(R), installer_base([sans_francais]), lire_config_defaut(C), calculer(C, R2),
    findall(N-M-V, ( points(R, Ps), member(point(_, N, en, _, _, M), Ps), restant(R, N, en, M, V) ), L1),
    findall(N-M-V, ( points(R2, Ps2), member(point(_, N, en, _, _, M), Ps2), restant(R2, N, en, M, V) ), L2),
    sort(L1, S1), sort(L2, S2), assertion(S1 == S2), assertion(S1 \== []).

test(invariants_de_la_ressource) :-
    defaut(R), invariants(R).

% § 10, § 4.6 : les prémisses de l'adaptateur, les paires et la clôture K1 sont des hypothèses ; aucune exclusion certaine
test(fondements_hypothetiques) :-
    defaut(R), exclusions(R, Es), assertion(Es \== []),
    forall(member(exclusion(_, _, _, Cles), Es),
           assertion(( member(K, Cles), fondement_de(R, K, hypothese(_, _, _)) ))),
    premisses(R, Pr),
    forall(( member(premisse(K, F), Pr),
             ( K = paire_disjointe(_, _) ; K = classement(_, _, _, _) ; K = prefixe_herite(_, _) ; K = appariement(_, _, _) ) ),
           assertion(F = hypothese(connaissance_non_attestee, _, _))),
    forall(member(premisse(exhaustif(_), F), Pr), assertion(F = hypothese(inventaire_non_atteste, _, _))).

% § 4.3 « la preuve cite » : l'exclusion d'un sens de clé cite la paire, les deux appartenances et la clôture du contredisant
test(premisses_d_une_exclusion) :-
    defaut(R), point(R, '91A(CRANE)', en, crane, P), exclusions(R, Es),
    memberchk(exclusion(P, 110000011, cls(_), Cles), Es),
    assertion(memberchk(paire_disjointe(_, _), Cles)),
    assertion(memberchk(exhaustif(sens(en, n, bird)), Cles)),
    assertion(memberchk(classement('91A(CRANE)', _, _, _), Cles)).

% INV-Δ1 et § 5.2 : un point de la ressource réduit donne ses cas ; la clé à trois sens n'est pas fixée
test(cas_depuis_la_ressource) :-
    defaut(R), installer_base([]),
    dossier_temporaire(D),
    directory_file_path(D, 'typage_libelles.pl', F),
    typage_ressource:ecrire_ressource(F, R),
    point(R, '91A(CRANE)', en, crane, P),
    consult_dans_un_module(F),
    typage_cas:cas_de_requete(essai_ressource, [atome_point([], P)], requete(q, type(v(x), crane)), 64, Cas),
    assertion(Cas = cas([_, _, _], [])).

consult_dans_un_module(F) :-
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire(S, Ts), close(S)),
    forall(( member(T, Ts), T \= (:- _) ), assertz(essai_ressource:T)).
lire(S, Ts) :- read_term(S, T, []), ( T == end_of_file -> Ts = [] ; Ts = [T|Re], lire(S, Re) ).

:- end_tests(typage_adaptateur).

% ======================================================================================================================
:- begin_tests(typage_adaptateur_proprietes).

octets(R, Bytes) :-
    dossier_temporaire(D), directory_file_path(D, 'typage_libelles.pl', F),
    typage_ressource:ecrire_ressource(F, R),
    read_file_to_string(F, Bytes, [encoding(octet)]).

test(deux_calculs_memes_octets) :-
    installer_base([]), lire_config_defaut(C), calculer(C, R1), calculer(C, R2),
    octets(R1, B1), octets(R2, B2), assertion(B1 == B2).

% permutation de l'ordre des faits de K, des notations, des sœurs
test(permutation_meme_ressource) :-
    graine(G), defaut(R0), octets(R0, B0), lire_config_defaut(C),
    forall(between(0, 5, I),
           ( G1 is G + I, installer_base([permute(G1)]), calculer(C, R), octets(R, B),
             (   B == B0 -> true
             ;   format(user_error, "graine ~w : ressource differente sous permutation~n", [G1]), fail ) )).

% renommer les notations de la famille 91 de façon cohérente donne une ressource isomorphe
test(renommage_de_notations) :-
    defaut(R1), lire_config_defaut(C), installer_base([renomme('91'-'81')]), calculer(C, R2),
    forall(member(Fam-L, ['A'-en, 'A(CRANE)'-en, 'A(CRANE)'-fr]),
           ( atom_concat('91', Fam, N1), atom_concat('81', Fam, N2),
             findall(M-V-E, ( point(R1, N1, L, M, _), restant(R1, N1, L, M, V, E) ), A0),
             findall(M-V-E, ( point(R2, N2, L, M, _), restant(R2, N2, L, M, V, E) ), B0),
             sort(A0, A), sort(B0, B), assertion(A \== []), assertion(A == B),
             forall(member(M-_-_, A),
                    ( exclus(R1, N1, L, M, X1), exclus(R2, N2, L, M, X2), assertion(X1 == X2) )) )).

% antitonie (§ 7.2) : retirer la clôture n'ajoute aucune exclusion et ne réduit aucun domaine
test(antitonie_retrait_de_cloture) :-
    defaut(R1), installer_base([]), config_sans_cloture(C), calculer(C, R2),
    exclusions(R1, E1), exclusions(R2, E2),
    assertion(( forall(member(exclusion(P, V, _, _), E2), memberchk(exclusion(P, V, _, _), E1)) )),
    points(R1, Ps),
    forall(member(point(P, N, L, _, _, M), Ps),
           ( restant(R1, N, L, M, V1), restant(R2, N, L, M, V2),
             forall(member(X, V1), assertion(( memberchk(X, V2) ; X == bot ; memberchk(bot, V2) ))) )).

% antitonie (§ 7.2) : sans la sœur LION (une contrainte de moins), aucun domaine ne rétrécit ; avec elle, aucun ne grandit
test(antitonie_une_soeur_de_moins) :-
    defaut(R1), lire_config_defaut(C), installer_base([sans_cle('97'-'LION')]), calculer(C, R2),
    findall(N-L-M-V, ( points(R2, Ps), member(point(_, N, L, _, _, M), Ps), restant(R2, N, L, M, V) ), A),
    assertion(member('97A(LAUREL)'-en-figure-_, A)),
    forall(member(N-L-M-V2, A), ( restant(R1, N, L, M, V1), assertion(subset(V1, V2)) )),
    assertion(restant(R2, '97A(LAUREL)', en, figure, [110000030, 110000031])).

:- end_tests(typage_adaptateur_proprietes).
