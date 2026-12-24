:- encoding(utf8).
/*  La ressource calculée sur de petites notations construites à la main (docs/ETAPE2_SENS_LIBELLES.md, § 4.2 à § 4.4, § 4.6,
    § 4.7 qui l'emporte, § 5.3, § 5.4, § 6.2, § 7.1, § 7.2). La base synthétique est dans aide_typage_base.pl (familles 91 à
    98, décrites en tête, et les options qui en font varier les libellés). La table des sortes est la table réelle ; la
    configuration est config_defaut.pl (clôture K1 des noms anglais, fondements hypothétiques).

    Attendus (spécification). Depuis le § 4.7, aucune paire de sortes n'exclut : C-cls et C-sœurs ne retirent aucune valeur ;
    ce qu'elles retireraient, les indices comptés comme des axiomes, est compté au rapport (evitees_par_indices).
      91   « birds: crane » (crane : animal, plante, artefact, nourriture, personne) : les cinq sens restent ; la clé française
           « grue » reçoit les cinq (C-trad, T2), son sens étranger et ⊥ tombent ;
      92   un ancêtre porte « changing » (un sens verb.change) : suspension consignée ; 93, témoin : « sitting » ne suspend pas ;
      94   coordination « and » : abstention, rien à compter ;
      95   têtes « or » : rien n'est retiré ; la personne, disjointe de toutes les têtes, est comptée ;
      96   une tête sans sens (inventaire ouvert) : rien, même au diagnostic ;
      97, 961, 962   sœurs : rien n'est retiré ; 98 : deux sœurs incompatibles ne font aucune contradiction. */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(readutil)).
:- use_module(library(random)).
:- use_module(library(aggregate)).
:- use_module(library(terms)).
:- use_module(library(pairs)).
:- use_module('aide_typage').
:- use_module('aide_typage_base').
:- use_module('../../oedipamaas/typage/ressource', []).
:- use_module('../../oedipamaas/typage/cas', []).
:- use_module('../../oedipamaas/typage/adaptateur_iconclass', []).

:- dynamic defaut_/2.
defaut(R) :- defaut(R, _).
defaut(R, S) :- defaut_(R, S), !.
defaut(R, S) :- installer_base([]), lire_config_defaut(C), calculer(C, R, S), assertz(defaut_(R, S)).

% une base avec options, sous la configuration par défaut
ressource_avec(Opts, R) :- ressource_avec(Opts, R, _).
ressource_avec(Opts, R, S) :- installer_base(Opts), lire_config_defaut(C), calculer(C, R, S).

% ---- le diagnostic « indice compté » (§ 4.7 ; § 6.2, « Rapport ») : e(P, V, Paires) par exclusion évitée
evitees(S, D) :- memberchk(evitees_par_indices-D, S).
evite(R, D, N, L, Mot, V) :- point(R, N, L, Mot, P), member(e(P, V, Paires), D), Paires \== [].
% aucune exclusion par les sortes dans la ressource : ni contrainte de classement, ni paire ou classement cité
sans_exclusion_de_sorte(R) :-
    exclusions(R, Es),
    forall(member(exclusion(P, V, C, Cles), Es),
           ( assertion(\+ par_les_sortes(P, V, C)),
             forall(member(K, Cles),
                    assertion(( K \= paire_disjointe(_, _), K \= classement(_, _, _, _) ))) )).
par_les_sortes(_, _, cls(_)).
par_les_sortes(_, _, ac(_, Supports)) :- member(cls(_), Supports).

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
    forall(( member(exclusion(_, _, _, Cles), Es), member(K, Cles) ), assertion(memberchk(premisse(K, _), Pr))),
    % INV-Δ7 (§ 4.7) : deux occurrences d'une même notation dans une même langue ne sont jamais réunies
    forall(( member(point(P, N, L, _, _, _), Ps), member(point(Q, N, L, _, _, _), Ps), P @< Q ),
           assertion(\+ reunis(Ms, P, Q))).

reunis(Ms, P, Q) :- atteint(Ms, [P], [P], Q).
atteint(_, [X|_], _, Q) :- X == Q, !.
atteint(Ms, [X|Pile], Vus, Q) :-
    findall(Y, ( ( member(meme_point(X, Y, _), Ms) ; member(meme_point(Y, X, _), Ms) ), \+ memberchk(Y, Vus) ), Ys0),
    sort(Ys0, Ys), append(Ys, Pile, Pile1), append(Ys, Vus, Vus1),
    atteint(Ms, Pile1, Vus1, Q).

exclue(P, V, Es) :- member(exclusion(P, V, _, _), Es), !.
meme(P, Q, Ms) :- ( Q = P ; member(meme_point(P, Q, _), Ms) ; member(meme_point(Q, P, _), Ms) ).

fondement_de(R, K, F) :- premisses(R, Pr), memberchk(premisse(K, F), Pr).

% la configuration par défaut, avec des fondements remplacés : Cle-Fondement (p_cls, p_pref, p_trad, paires, cloture)
config_modifiee(Remplacements, C) :- once(config_modifiee_(Remplacements, C)).
config_modifiee_(Remplacements, C) :-
    module_property(aide_typage_base, file(Aide)), file_directory_name(Aide, Dir),
    atom_concat(Dir, '/../../oedipamaas/typage/config_defaut.pl', F),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_termes_config(S, Ts), close(S)),
    maplist(remplacer(Remplacements), Ts, Ts2),
    dossier_temporaire(D), directory_file_path(D, 'config.pl', G),
    ecrire_fichier(G, Ts2),
    typage_adaptateur_iconclass:lire_config(G, C).
lire_termes_config(S, Ts) :- read_term(S, T, []), ( T == end_of_file -> Ts = [] ; Ts = [T|R], lire_termes_config(S, R) ).
remplacer(Rs, fondement(K, _), fondement(K, F)) :- memberchk(K-F, Rs), !.
remplacer(Rs, cloture(L, Cat, _), cloture(L, Cat, F)) :- memberchk(cloture-F, Rs), !.
remplacer(_, T, T).

% ======================================================================================================================
:- begin_tests(typage_adaptateur).

% contrôle de la base synthétique : les clés sont dans la population (sinon les négatifs passeraient à vide)
test(base_prise_en_compte) :-
    defaut(R),
    forall(member(N, ['91A(CRANE)', '92A(CRANE)', '93A(CRANE)', '94A(CRANE)', '95A(CRANE)', '96A(CRANE)', '97A(LION)',
                      '97A(LAUREL)', '961A(LAUREL)', '962A(ZORG)', '962A(LAUREL)', '98A(LION)', '98A(ROSE)']),
           assertion(once(point(R, N, en, _, _)))),
    assertion(point(R, '91A(CRANE)', fr, grue, _)).

% § 6.2 : la version de la ressource est 3 ; la borne des cas est 64 (§ 4.6)
test(version_borne_des_cas) :-
    defaut(R), version_(R, V), assertion(V = v(3, empreintes(_), borne_cas(64))).

% § 4.7, positif : aucune paire ne retire de valeur ; ce qu'elle retirerait est compté comme indice
test(sortes_n_excluent_pas_mais_sont_comptees) :-
    defaut(R, S), tous_les_sens(T),
    assertion(restant(R, '91A(CRANE)', en, crane, T, inchange)),
    assertion(exclus(R, '91A(CRANE)', en, crane, [])),
    assertion(restant(R, '91A(CRANE)', en, bird, [110000001], fixe)),
    evitees(S, D),
    forall(member(V, [110000011, 110000012, 110000013, 110000014]),
           assertion(evite(R, D, '91A(CRANE)', en, crane, V))),
    % le sens animal, compatible avec l'en-tête, n'est pas compté
    assertion(\+ evite(R, D, '91A(CRANE)', en, crane, 110000010)).

test(aucune_exclusion_de_sorte) :-
    defaut(R), sans_exclusion_de_sorte(R), contradictions(R, K), assertion(K == []).

% § 4.6 puis § 4.7, négatif : les paires animal/artefact et animal/nourriture n'excluent pas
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

% témoin : un verbe sans sens verb.change ne suspend pas (les indices y sont comptés, rien n'y est retiré)
test(un_verbe_sans_changement_ne_suspend_pas) :-
    defaut(R, S), tous_les_sens(T), suspensions(R, Su), evitees(S, D),
    assertion(restant(R, '93A(CRANE)', en, crane, T)),
    assertion(\+ member(suspension(p('93A(CRANE)', _, _), _, _), Su)),
    forall(member(V, [110000011, 110000012, 110000013, 110000014]),
           assertion(evite(R, D, '93A(CRANE)', en, crane, V))).

% § 4.6 : coordination, abstention de C-cls et de C-sœurs : rien n'est retiré, et rien n'est à compter
test(coordination_abstention) :-
    defaut(R, S), tous_les_sens(T), evitees(S, D),
    assertion(restant(R, '94A(CRANE)', en, crane, T)),
    assertion(exclus(R, '94A(CRANE)', en, crane, [])),
    assertion(exclus(R, '94A(CRANE)', en, bird, [])),
    assertion(exclus(R, '94A(CRANE)', en, tree, [])),
    assertion(\+ ( member(e(p(N, _, _), _, _), D), sub_atom(N, 0, _, _, '94A') )).

% § 4.3 et § 4.7 : têtes disjonctives ; rien n'est retiré ; la personne, disjointe de toutes les têtes, est comptée ; les
% sens compatibles avec l'une des têtes (animal avec « birds », plante avec « trees ») ne le sont pas
test(tetes_disjonctives) :-
    defaut(R, S), tous_les_sens(T), evitees(S, D),
    assertion(restant(R, '95A(CRANE)', en, crane, T)),
    assertion(exclus(R, '95A(CRANE)', en, crane, [])),
    assertion(evite(R, D, '95A(CRANE)', en, crane, 110000014)),
    assertion(\+ evite(R, D, '95A(CRANE)', en, crane, 110000010)),
    assertion(\+ evite(R, D, '95A(CRANE)', en, crane, 110000011)).

% § 4.3 : une tête d'inventaire ouvert supporte tout : rien, même en comptant les indices
test(tete_sans_sens_aucune_exclusion) :-
    defaut(R, S), tous_les_sens(T), evitees(S, D),
    assertion(restant(R, '96A(CRANE)', en, crane, T)),
    assertion(\+ ( member(e(p(N, _, _), _, _), D), sub_atom(N, 0, _, _, '96A') )).

% § 4.4 et § 4.7 : les sœurs n'excluent plus ; ce qu'elles retireraient par l'en-tête partagé est compté
test(soeurs_n_excluent_pas) :-
    defaut(R, S), evitees(S, D),
    assertion(restant(R, '97A(LAUREL)', en, figure, [110000030, 110000031], inchange)),
    assertion(restant(R, '97A(LAUREL)', en, laurel, [110000050, 110000051], inchange)),
    assertion(restant(R, '97A(LION)', en, lion, [110000040], fixe)),
    % LION (animal) ferme l'en-tête sur l'animal : la plante de l'en-tête et celle de LAUREL seraient retirées
    assertion(( member(N1, ['97A', '97A(LION)', '97A(LAUREL)']), evite(R, D, N1, en, figure, 110000031) )),
    assertion(evite(R, D, '97A(LAUREL)', en, laurel, 110000050)).

test(sans_la_soeur_rien) :-
    defaut(R),
    assertion(restant(R, '961A(LAUREL)', en, figure, [110000030, 110000031])),
    assertion(restant(R, '961A(LAUREL)', en, laurel, [110000050, 110000051])).

test(soeur_ouverte_ne_restreint_pas) :-
    defaut(R),
    assertion(restant(R, '962A(LAUREL)', en, figure, [110000030, 110000031])),
    assertion(restant(R, '962A(LAUREL)', en, laurel, [110000050, 110000051])),
    assertion(restant(R, '962A(ZORG)', en, zorg, [bot])).

% § 4.7 : deux sœurs incompatibles (§ 4.6 : contradiction) ne font plus ni contradiction ni retrait ; compté
test(soeurs_incompatibles_sans_contradiction) :-
    defaut(R, S), evitees(S, D), contradictions(R, Ks),
    assertion(Ks == []),
    assertion(restant(R, '98A(LION)', en, lion, [110000040], fixe)),
    assertion(restant(R, '98A(ROSE)', en, rose, [110000060], fixe)),
    forall(member(N, ['98A(LION)', '98A(ROSE)']),
           assertion(restant(R, N, en, figure, [110000030, 110000031], inchange))),
    forall(member(V, [110000030, 110000031]),
           assertion(( member(N1, ['98A', '98A(LION)', '98A(ROSE)']), evite(R, D, N1, en, figure, V) ))).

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
    % T2 sur le domaine anglais, que les sortes ne réduisent plus : les cinq sens ; le sens étranger et ⊥ tombent
    tous_les_sens(T),
    assertion(restant(R, '91A(CRANE)', fr, grue, T)),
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

% § 10, § 4.7 : les prémisses de l'adaptateur et la clôture K1 sont des hypothèses ; aucune exclusion certaine
test(fondements_hypothetiques) :-
    defaut(R), exclusions(R, Es), assertion(Es \== []),
    forall(member(exclusion(_, _, _, Cles), Es),
           assertion(( member(K, Cles), fondement_de(R, K, hypothese(_, _, _)) ))),
    premisses(R, Pr),
    assertion(memberchk(premisse(appariement(_, _, _), _), Pr)),
    assertion(memberchk(premisse(prefixe_herite(_, _), _), Pr)),
    forall(( member(premisse(K, F), Pr), ( K = prefixe_herite(_, _) ; K = appariement(_, _, _) ) ),
           assertion(F = hypothese(connaissance_non_attestee, _, _))),
    forall(member(premisse(exhaustif(_), F), Pr), assertion(F = hypothese(inventaire_non_atteste, _, _))).

% § 4.7 : P_pref et P_trad ont chacun leur fondement : changer celui de P_trad ne change pas celui de P_pref
test(fondements_separes) :-
    installer_base([]), config_modifiee([p_trad-postulat(essai_trad, prov(essai, p_trad))], C), calculer(C, R),
    premisses(R, Pr),
    assertion(memberchk(premisse(appariement(_, _, _), postulat(essai_trad, _)), Pr)),
    forall(member(premisse(appariement(_, _, _), F), Pr), assertion(F = postulat(essai_trad, _))),
    forall(member(premisse(prefixe_herite(_, _), F), Pr), assertion(F = hypothese(_, _, _))).

% § 4.7 : aucune exclusion ne cite une paire de sortes ni un classement ; les seules exclusions sont des transferts
test(exclusions_par_transfert_seulement) :-
    defaut(R), exclusions(R, Es), assertion(Es \== []),
    forall(member(exclusion(_, _, C, _), Es), assertion(( C = trad(_) ; C = ac(_, [trad(_)]) ))),
    sans_exclusion_de_sorte(R).

% § 5.2 : un point de la ressource donne ses cas ; la clé à cinq sens en a cinq
test(cas_depuis_la_ressource) :-
    defaut(R), installer_base([]),
    dossier_temporaire(D),
    directory_file_path(D, 'typage_libelles.pl', F),
    typage_ressource:ecrire_ressource(F, R),
    point(R, '91A(CRANE)', en, crane, P),
    consult_dans_un_module(F),
    typage_cas:cas_de_requete(essai_ressource, [atome_point([], P)], requete(q, type(v(x), crane)), 64, Cas),
    assertion(Cas = cas([_, _, _, _, _], [])).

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

% ======================================================================================================================
%   § 4.7 : P_pref ne s'applique qu'à la forme stricte (le libellé du parent recopié, « : », la clé, sans autre ajout).

j(F, Le, C, Rel, w(F, Le, C, Rel)).
deux_points(W) :- j(':', ':', 'PUNCT', punct, W).

% variante(Langue, Nom, Texte, Jetons) : un libellé de la clé 91A(CRANE) qui n'est pas la recopie stricte de « <parent> » suivi
% de « : » et de la clé
variante(L, Nom, Jetons) :-
    mots_de(L, P, LeP, K), article(L, Art), adjectif(L, Adj),
    majuscule_initiale(P, Maj), atom_concat(P, x, Trop),
    deux_points(DP), Cle = w(K, K, 'NOUN', appos), Tete = w(P, LeP, 'NOUN', root),
    member(Nom-Jetons,
           [ majuscule-[w(Maj, LeP, 'NOUN', root), DP, Cle],
             autre_forme-[w(LeP, LeP, 'NOUN', root), DP, Cle],
             lettre_en_trop-[w(Trop, LeP, 'NOUN', root), DP, Cle],
             mot_avant_le_prefixe-[w(Art, Art, 'DET', det), Tete, DP, Cle],
             mot_apres_le_prefixe-[Tete, w(Adj, Adj, 'ADJ', amod), DP, Cle],
             ajout_apres_la_cle-[Tete, DP, Cle, w(',', ',', 'PUNCT', punct), w(vol, vol, 'NOUN', conj)],
             separateur-[Tete, w(';', ';', 'PUNCT', punct), Cle] ]).

mots_de(en, birds, bird, crane).
mots_de(fr, oiseaux, oiseau, grue).
article(en, the). article(fr, les).
adjectif(en, marine). adjectif(fr, marins).
majuscule_initiale(A, B) :- sub_atom(A, 0, 1, R, I), sub_atom(A, 1, R, 0, Q), upcase_atom(I, U), atom_concat(U, Q, B).

texte_variante(L, Nom, Texte, Jetons) :-
    variante(L, Nom, Jetons),
    texte_des_jetons(L, Jetons, Texte).
% « birds: crane » en anglais, « oiseaux : grue » en français ; la virgule collée au mot précédent
texte_des_jetons(L, Js, T) :-
    findall(F, member(w(F, _, _, _), Js), Fs),
    atomic_list_concat(Fs, ' ', T0),
    ( L == en -> atomic_list_concat(Ps, ' : ', T0), atomic_list_concat(Ps, ': ', T1) ; T1 = T0 ),
    atomic_list_concat(Qs, ' ,', T1), atomic_list_concat(Qs, ',', T).

% les identifications entre la clé 91A(CRANE) et l'en-tête 91A, dans une langue
identifications(R, L, Ms) :-
    memes(R, All),
    findall(A-B, ( member(meme_point(A, B, _), All),
                   ( A = p('91A(CRANE)', L, _), B = p('91A', L, _) ; A = p('91A', L, _), B = p('91A(CRANE)', L, _) ) ), Ms).

:- begin_tests(typage_forme_stricte).

% positif : la recopie stricte identifie les points, dans les deux langues, et l'en-tête français de P reçoit le domaine
test(forme_stricte_identifie) :-
    defaut(R),
    identifications(R, en, En), identifications(R, fr, Fr),
    assertion(En \== []), assertion(Fr \== []),
    assertion(restant(R, '91A', fr, oiseau, [110000001], fixe)).

% négatif : toute autre recopie du libellé français donne des points distincts ; l'en-tête de P garde ⊥ ; l'anglais, strict,
% reste identifié
test(recopie_non_stricte_en_francais, [forall(texte_variante(fr, Nom, Texte, Jetons))]) :-
    ressource_avec([libelle_enfant('91A(CRANE)', fr, Texte, Jetons)], R),
    identifications(R, fr, Fr), identifications(R, en, En),
    assertion(Nom-Texte-Fr == Nom-Texte-[]),
    assertion(En \== []),
    % quand la clé suit encore « : » (seul le préfixe est altéré), le point d'en-tête de la clé existe : le négatif n'est pas
    % à vide ; sinon le côté français peut ne pas être lu (abstention). Le point de P, s'il existe, ne reçoit rien.
    (   memberchk(Nom, [ajout_apres_la_cle, separateur]) -> true ; assertion(once(point(R, '91A(CRANE)', fr, oiseau, _))) ),
    forall(restant(R, '91A', fr, oiseau, V), assertion(V == [110000001, bot])),
    invariants(R).

test(recopie_non_stricte_en_anglais, [forall(texte_variante(en, Nom, Texte, Jetons))]) :-
    ressource_avec([libelle_enfant('91A(CRANE)', en, Texte, Jetons)], R),
    identifications(R, en, En),
    assertion(Nom-Texte-En == Nom-Texte-[]).

% cas limite : « sans autre ajout » : une partie « ~ » après la clé suffit, dans la langue qui la porte
test(partie_apres_la_cle, [forall(member(L-Mot, [fr-vol, en-flight]))]) :-
    ressource_avec([partie_sup('91A(CRANE)', L, 2, Mot, [w(Mot, Mot, 'NOUN', root)])], R),
    identifications(R, L, Ms),
    assertion(L-Ms == L-[]).

% génératif : meme_point si et seulement si la recopie est stricte (graine fixée ou OEDIPAMAAS_GRAINE_TYPAGE)
test(identifie_ssi_stricte) :-
    graine(G), set_random(seed(G)), nombre_de_cas(30, N),
    forall(between(1, N, I),
           ( random_member(L, [en, fr]),
             (   random(X), X < 0.3
             ->  Nom = stricte, Opts = []
             ;   findall(Nm-T-Js, texte_variante(L, Nm, T, Js), Vs), random_member(Nom-T-Js, Vs),
                 Opts = [libelle_enfant('91A(CRANE)', L, T, Js)] ),
             % la famille 93 reste : une clé anglaise non stricte peut sortir de la population, qui ne doit pas être vide
             ressource_avec([seules(['91', '93'])|Opts], R),
             identifications(R, L, Ms),
             (   Nom == stricte, Ms \== [] -> true
             ;   Nom \== stricte, Ms == [] -> true
             ;   format(user_error, "graine ~w tirage ~w : ~w ~w : identifications ~q~n", [G, I, L, Nom, Ms]), fail ) )).

:- end_tests(typage_forme_stricte).

% ======================================================================================================================
%   § 4.7 : le graphe d'appariement contient tous les mots pleins du libellé, dans toutes ses parties ; une arête n'est
%   vitale que dans ce graphe complet. La clé 91A(CRANE) : bird / oiseau, crane / grue (derrick, 110000099 : second sens de
%   « grue » en français).

mot_du_point(R, P, W) :- points(R, Ps), memberchk(point(P, _, _, _, _, W), Ps).
appariees(R, N, Paires) :-
    appariements(R, As),
    findall(E-F, ( member(appariement(N, Pe, Pf, _), As), mot_du_point(R, Pe, E), mot_du_point(R, Pf, F) ), L0),
    sort(L0, Paires).

% Pour qu'une partie ou une parenthèse entre dans le graphe d'une clé sans rompre la forme stricte (§ 4.7), elle est mise
% dans le libellé du PARENT 91A, que la clé 91A(CRANE) recopie caractère par caractère.
entete_de(en, birds, bird, crane, ': ').
entete_de(fr, oiseaux, oiseau, grue, ' : ').

nom_seul(W, [w(W, W, 'NOUN', root)]).
cle_apres(Avant, K, Js) :- append(Avant, [w(':', ':', 'PUNCT', punct), w(K, K, 'NOUN', appos)], Js).

% « birds ~ x ~ y » et « birds ~ x ~ y: crane » (parties « ~ ») ; Mots non vide
entete_a_parties(L, Mots, [libelle_exact('91A', L, T1, [p(1, propre, H, [Tete], [])|P1]),
                           libelle_exact('91A(CRANE)', L, T2, [p(1, propre, H, [Tete], [])|P2])]) :-
    entete_de(L, H, Lem, K, Sep), Tete = w(H, Lem, 'NOUN', root),
    atomic_list_concat([H|Mots], ' ~ ', T1), atomic_list_concat([T1, Sep, K], T2),
    findall(p(R, gabarit, W, Js, []), ( nth1(I, Mots, W), R is I + 1, nom_seul(W, Js) ), P1),
    append(Avant, [p(Rd, gabarit, Dernier, Jd, [])], P1),
    atomic_list_concat([Dernier, Sep, K], Nd), cle_apres(Jd, K, Jk),
    append(Avant, [p(Rd, gabarit, Nd, Jk, [])], P2).

% « birds (x) » et « birds (x): crane »
entete_a_parenthese(L, Contenu, [libelle_exact('91A', L, T1, [p(1, propre, H, [Tete], [facultatif(CS)])]),
                                 libelle_exact('91A(CRANE)', L, T2, [p(1, propre, Net, Js, [facultatif(CS)])])]) :-
    entete_de(L, H, Lem, K, Sep), Tete = w(H, Lem, 'NOUN', root), atom_string(Contenu, CS),
    format(atom(T1), "~w (~w)", [H, Contenu]), atomic_list_concat([T1, Sep, K], T2), atomic_list_concat([H, Sep, K], Net),
    cle_apres([Tete], K, Js).

% aucune exclusion par transfert sur la clé « grue » quand l'arête crane-grue n'est pas vitale dans le graphe complet
rien_sur_grue(R) :-
    appariees(R, '91A(CRANE)', Ps), assertion(\+ memberchk(crane-grue, Ps)),
    forall(point(R, '91A(CRANE)', fr, grue, _), assertion(exclus(R, '91A(CRANE)', fr, grue, []))).

:- begin_tests(typage_graphe_complet).

% positif : sans autre partie, les deux arêtes sont forcées
test(sans_partie_deux_aretes_vitales) :-
    defaut(R), appariees(R, '91A(CRANE)', Ps),
    assertion(Ps == [bird-oiseau, crane-grue]).

% négatif : un mot anglais d'une seconde partie (derrick, qui partage un sens avec « grue ») casse l'arête crane-grue ;
% plus aucun transfert sur « grue »
test(seconde_partie_anglaise_casse_l_arete) :-
    once(entete_a_parties(en, [derrick], O)),
    ressource_avec(O, R),
    assertion(( points(R, Pts), memberchk(point(_, '91A(CRANE)', en, r2_1_1, n, derrick), Pts) )),
    appariees(R, '91A(CRANE)', Ps),
    assertion(Ps == [bird-oiseau]),
    assertion(restant(R, '91A(CRANE)', fr, grue, [110000010, 110000099, bot])),
    rien_sur_grue(R),
    invariants(R).

% négatif, l'autre côté : un mot français d'une seconde partie (« chevalement », un sens de crane) casse la même arête
test(seconde_partie_francaise_casse_l_arete) :-
    once(entete_a_parties(fr, [chevalement], O)),
    ressource_avec([wolf_fr(110000010, chevalement)|O], R),
    assertion(( points(R, Pts), memberchk(point(_, '91A(CRANE)', fr, r2_1_1, n, chevalement), Pts) )),
    rien_sur_grue(R),
    appariees(R, '91A(CRANE)', Ps),
    assertion(Ps == [bird-oiseau]),
    invariants(R).

% la troisième partie compte comme la deuxième
test(troisieme_partie_compte) :-
    once(entete_a_parties(fr, [vol, chevalement], O)),
    ressource_avec([wolf_fr(110000010, chevalement)|O], R),
    assertion(( points(R, Pts), memberchk(point(_, '91A(CRANE)', fr, r3_1_1, n, chevalement), Pts) )),
    appariees(R, '91A(CRANE)', Ps),
    assertion(Ps == [bird-oiseau]).

% cas limite : un mot d'une seconde partie sans sens commun ne casse rien
test(seconde_partie_sans_sens_commun) :-
    once(entete_a_parties(fr, [arbre], O)),
    ressource_avec(O, R),
    assertion(( points(R, Pts), memberchk(point(_, '91A(CRANE)', fr, r2_1_1, n, arbre), Pts) )),
    appariees(R, '91A(CRANE)', Ps),
    assertion(Ps == [bird-oiseau, crane-grue]),
    tous_les_sens(T),
    assertion(restant(R, '91A(CRANE)', fr, grue, T)).

% négatif : sur le libellé de la clé elle-même (recopie non stricte, ou côté dont la clé n'est plus lue), l'arête que casse
% le mot ajouté ne fonde aucune exclusion (la résource peut s'abstenir de ce côté)
test(partie_sur_la_cle, [forall(member(Cas, [en_partie, fr_partie]))]) :-
    cas_sur_la_cle(Cas, Opts),
    ressource_avec([seules(['91', '93'])|Opts], R),
    rien_sur_grue(R),
    invariants(R).

test(parenthese_sur_la_cle, [condition(udpipe_disponible), forall(member(Cas, [en_parenthese, fr_parenthese]))]) :-
    cas_sur_la_cle(Cas, Opts),
    ressource_avec([seules(['91', '93'])|Opts], R),
    rien_sur_grue(R),
    invariants(R).

% § 4.7, arbitrages de la deuxième série : « clé à plusieurs parties (…), parenthèse sur la clé : la notation n'est pas lue
% (abstention de population). Aucun point, aucune exclusion ». La paire bird / oiseau, forcée ailleurs, n'est pas lue non plus.
test(partie_sur_la_cle_dans_le_graphe, [forall(member(Cas, [en_partie, fr_partie]))]) :-
    cas_sur_la_cle(Cas, Opts),
    ressource_avec([seules(['91', '93'])|Opts], R),
    notation_non_lue(R, '91A(CRANE)'),
    invariants(R).

cas_sur_la_cle(en_partie, [partie_sup('91A(CRANE)', en, 2, derrick, [w(derrick, derrick, 'NOUN', root)])]).
cas_sur_la_cle(fr_partie, [wolf_fr(110000010, chevalement),
                           partie_sup('91A(CRANE)', fr, 2, chevalement, [w(chevalement, chevalement, 'NOUN', root)])]).
cas_sur_la_cle(en_parenthese, [parentheses('91A(CRANE)', en, derrick)]).
cas_sur_la_cle(fr_parenthese, [wolf_fr(110000010, chevalement), parentheses('91A(CRANE)', fr, 'un chevalement')]).

% « parenthèses comprises » (§ 4.7, § 6.2) : analysées par UDPipe 1 ; sauté sans UDPipe
udpipe_disponible :-
    getenv('OEDIPAMAAS_UDPIPE', U), U \== '', access_file(U, execute), getenv('OEDIPAMAAS_MODELES', _).

test(parenthese_anglaise_casse_l_arete, [condition(udpipe_disponible)]) :-
    once(entete_a_parenthese(en, derrick, O)),
    ressource_avec(O, R),
    assertion(( points(R, Pts), memberchk(point(_, '91A(CRANE)', en, m1_1_1_1, n, derrick), Pts) )),
    appariees(R, '91A(CRANE)', Ps),
    assertion(Ps == [bird-oiseau]),
    rien_sur_grue(R).

test(parenthese_francaise_casse_l_arete, [condition(udpipe_disponible)]) :-
    once(entete_a_parenthese(fr, 'un chevalement', O)),
    ressource_avec([wolf_fr(110000010, chevalement)|O], R),
    assertion(( points(R, Pts), memberchk(point(_, '91A(CRANE)', fr, _, n, chevalement), Pts) )),
    appariees(R, '91A(CRANE)', Ps),
    assertion(Ps == [bird-oiseau]),
    rien_sur_grue(R).

% génératif : des mots d'autres parties, aux sens tirés au hasard ; le graphe et ses arêtes vitales égalent la définition
% (§ 4.2) calculée par énumération de tous les couplages
reservoir([110000001-'noun.animal'-animal, 110000010-'noun.animal'-animal, 110000099-'noun.artifact'-artefact,
           110000020-'noun.plant'-plante]).

couplage(Aretes, C) :- couplage_(Aretes, [], C).
couplage_([], C, C).
couplage_([U-V|R], Acc, C) :-
    ( \+ memberchk(U-_, Acc), \+ memberchk(_-V, Acc), couplage_(R, [U-V|Acc], C) ; couplage_(R, Acc, C) ).
taille_max(Aretes, N) :- aggregate_all(max(L), ( couplage(Aretes, C), length(C, L) ), N).
vitales_attendues(Aretes, V) :-
    taille_max(Aretes, N),
    findall(E, ( member(E, Aretes), selectchk(E, Aretes, Autres), taille_max(Autres, M), M < N ), V0),
    sort(V0, V).

mot_tire(L, W, Sens, Opts) :-
    reservoir(Res),
    include([_]>>(random(X), X < 0.35), Res, Choix),
    findall(S, member(S-_-_, Choix), Sens),
    (   L == en -> findall(sens_en(S, W, Lf, So), member(S-Lf-So, Choix), Opts)
    ;   findall(wolf_fr(S, W), member(S, Sens), Opts) ).

test(graphe_complet_egale_la_definition) :-
    graine(G), set_random(seed(G)), nombre_de_cas(60, N),
    flag(typ_brise, _, 0), flag(typ_garde, _, 0),
    forall(between(1, N, I),
           ( random_between(0, 2, NE), random_between(0, 2, NF),
             findall(W, ( between(1, NE, K), atom_concat(xen, K, W) ), XE),
             findall(W, ( between(1, NF, K), atom_concat(yfr, K, W) ), XF),
             maplist([W, W-S-O]>>mot_tire(en, W, S, O), XE, TE),
             maplist([W, W-S-O]>>mot_tire(fr, W, S, O), XF, TF),
             ( XE == [] -> PE = [] ; once(entete_a_parties(en, XE, PE)) ),
             ( XF == [] -> PF = [] ; once(entete_a_parties(fr, XF, PF)) ),
             findall(O, ( member(_-_-Os, TE), member(O, Os) ; member(_-_-Os, TF), member(O, Os) ), Sens),
             append([[seules(['91', '93'])], PE, PF, Sens], Opts),
             ressource_avec(Opts, R),
             findall(W-S, ( member(W-S, [bird-[110000001], crane-[110000010, 110000011, 110000012, 110000013, 110000014]])
                          ; member(W-S-_, TE) ), En),
             findall(W-S, ( member(W-S, [oiseau-[110000001], grue-[110000010, 110000099]]) ; member(W-S-_, TF) ), Fr),
             findall(E-F, ( member(E-Se, En), member(F-Sf, Fr), once(( member(S, Se), memberchk(S, Sf) )) ), Ar0),
             sort(Ar0, Aretes),
             vitales_attendues(Aretes, Att),
             appariees(R, '91A(CRANE)', Obt),
             ( memberchk(crane-grue, Att) -> flag(typ_garde, A, A + 1) ; flag(typ_brise, B, B + 1) ),
             (   Att == Obt -> true
             ;   format(user_error, "graine ~w tirage ~w : aretes ~w ; vitales attendues ~w, obtenues ~w~n",
                        [G, I, Aretes, Att, Obt]), fail ),
             appariements(R, As),
             forall(member(appariement('91A(CRANE)', _, _, vitale(Gr)), As),
                    ( findall(E-F, ( member(Pe-Pf, Gr), mot_du_point(R, Pe, E), mot_du_point(R, Pf, F) ), Gr0),
                      sort(Gr0, Graphe),
                      (   Graphe == Aretes -> true
                      ;   format(user_error, "graine ~w tirage ~w : graphe attendu ~w, obtenu ~w~n", [G, I, Aretes, Graphe]),
                          fail ) )) )),
    % le générateur exerce les deux cas : l'arête crane-grue gardée et cassée
    flag(typ_brise, NB, NB), flag(typ_garde, NG, NG),
    assertion(NB > 0), assertion(NG > 0).

:- end_tests(typage_graphe_complet).

% ======================================================================================================================
%   § 4.7, § 6.2 : une exclusion par C-trad cite les liens dont elle dépend, avec leur statut ; elle n'est certaine que si tous
%   sont attestés, en plus des autres prémisses. Attestation : le fichier provenance_lexicale.pl (docs/ATTESTATION_ACCORD.md).

concept_wn(S, C) :- O is S - 100000000, format(atom(C), 'wn30:~|~`0t~d~8+-n', [O]).

% lien(Cle, Synset, Statut) : une assertion du fichier d'attestation, avec deux témoins
assertion_de(lien(Cle, S, Statut), assertion(fr, Cle, C, Statut, wiktionnaire-wolf, Temoins)) :-
    concept_wn(S, C),
    Temoins = [ temoin(fr, Cle, C, wiktionnaire, derivee, preuve(essai, mono(Cle))),
                temoin(fr, Cle, C, wolf, automatique, wolf(essai)) ].

attestation(Liens, Att) :-
    dossier_temporaire(D), directory_file_path(D, 'provenance_lexicale.pl', F),
    % une assertion validée sans rapport avec les libellés : le fichier en a toujours au moins une
    maplist(assertion_de, [lien(temoin, 110000080, validee_independamment)|Liens], Ts),
    append([version(accord_0_1)|Ts], [divergence(wiktionnaire, essai, ['wn30:10000099-n'])], Termes),
    ecrire_fichier(F, Termes),
    typage_adaptateur_iconclass:lire_attestation(F, Att).

% toutes les autres prémisses certaines : l'adaptateur en postulat, la clôture en attestée
config_certaine(C) :-
    config_modifiee([ p_cls-postulat(essai_cls, prov(essai, p_cls)), p_pref-postulat(essai_pref, prov(essai, p_pref)),
                      p_trad-postulat(essai_trad, prov(essai, p_trad)), paires-postulat(essai_paires, prov(essai, paires)),
                      cloture-attestee(prov(essai, cloture)) ], C).

calculer_attestee(Opts, Liens, Config, R) :-
    installer_base(Opts),
    attestation(Liens, Att),
    put_dict(attestation, Config, Att, C2),
    calculer(C2, R).

% l'exclusion d'une valeur d'un point français, et ses prémisses avec leur fondement
exclusion_de(R, N, Mot, V, Cert) :-
    point(R, N, fr, Mot, P), exclusions(R, Es),
    memberchk(exclusion(P, V, trad(_), Cles), Es),
    findall(K-F, ( member(K, Cles), fondement_de(R, K, F) ), Cert),
    length(Cles, Nc), length(Cert, Nc).
certaine(Cert) :- forall(member(_-F, Cert), F \= hypothese(_, _, _)).

statut_du_cas(R, Cert, Statut) :-
    point(R, '91A(CRANE)', fr, grue, P),
    typage_cas:agreger([[P-110000010]-etablie], Cert, [], Statut).

:- begin_tests(typage_liens_trad).

% positif : l'exclusion de « derrick » cite l'appariement et les deux liens qui créent l'arête ; sans fichier d'attestation,
% le lien français est une hypothèse, le lien anglais garde le fondement de K (précision de l'orchestrateur, § 4.7)
test(liens_cites_et_statut_par_defaut) :-
    defaut(R), exclusion_de(R, '91A(CRANE)', grue, 110000099, Cert),
    assertion(memberchk(appariement('91A(CRANE)', _, _)-hypothese(_, _, _), Cert)),
    assertion(memberchk(sens(en, crane, 110000010)-attestee(_), Cert)),
    assertion(memberchk(sens(fr, grue, 110000010)-hypothese(lien_non_atteste, _, []), Cert)),
    assertion(\+ certaine(Cert)).

% négatif : ne sont pas cités le sens de « grue » que « crane » n'a pas, ni le lien d'une arête que l'exclusion n'utilise pas
test(liens_etrangers_non_cites) :-
    defaut(R), exclusion_de(R, '91A(CRANE)', grue, 110000099, Cert),
    assertion(\+ memberchk(sens(fr, grue, 110000099)-_, Cert)),
    assertion(\+ memberchk(sens(fr, oiseau, _)-_, Cert)),
    assertion(\+ memberchk(sens(en, bird, _)-_, Cert)).

test(toute_exclusion_trad_cite_des_liens_des_deux_langues) :-
    defaut(R), exclusions(R, Es), assertion(Es \== []),
    forall(member(exclusion(_, _, trad(_), Cles), Es),
           ( assertion(memberchk(sens(fr, _, _), Cles)), assertion(memberchk(sens(en, _, _), Cles)) )).

% cas limite : deux synsets communs : les deux liens français et les deux liens anglais sont cités (§ 6.2, « tous les synsets
% communs »)
test(tous_les_synsets_communs) :-
    ressource_avec([wolf_fr(110000012, grue)], R), exclusion_de(R, '91A(CRANE)', grue, 110000099, Cert),
    forall(member(S, [110000010, 110000012]),
           ( assertion(memberchk(sens(fr, grue, S)-_, Cert)), assertion(memberchk(sens(en, crane, S)-_, Cert)) )).

% positif : tous les liens cités attestés et les autres prémisses certaines : l'exclusion est certaine, le cas « etabli »
test(liens_attestes_exclusion_certaine) :-
    config_certaine(C),
    calculer_attestee([], [lien(grue, 110000010, validee_independamment)], C, R),
    exclusion_de(R, '91A(CRANE)', grue, 110000099, Cert),
    assertion(memberchk(sens(fr, grue, 110000010)-atteste(_, [_, _]), Cert)),
    assertion(certaine(Cert)),
    statut_du_cas(R, Cert, St),
    assertion(St == etabli).

% négatif : un lien en hypothèse, tout le reste certain : l'exclusion n'est pas certaine, le cas est conditionnel et l'hypothèse
% citée (§ 5.3)
test(lien_en_hypothese_exclusion_non_certaine) :-
    config_certaine(C), installer_base([]), calculer(C, R),
    exclusion_de(R, '91A(CRANE)', grue, 110000099, Cert),
    assertion(\+ certaine(Cert)),
    assertion(forall(( member(K-hypothese(_, _, _), Cert) ), K = sens(fr, grue, 110000010))),
    statut_du_cas(R, Cert, St),
    assertion(St = conditionnel(_, _)),
    assertion(( St = conditionnel(_, Hs),
                sub_term(hyp(lien_non_atteste, connaissance(sens(fr, grue, 110000010), _, _)), Hs) )).

% négatif : « en plus des autres prémisses » : liens attestés, mais fondements par défaut : pas certaine
test(liens_attestes_autres_premisses_hypothetiques) :-
    lire_config_defaut(C),
    calculer_attestee([], [lien(grue, 110000010, validee_independamment)], C, R),
    exclusion_de(R, '91A(CRANE)', grue, 110000099, Cert),
    assertion(memberchk(sens(fr, grue, 110000010)-atteste(_, _), Cert)),
    assertion(\+ certaine(Cert)).

% cas limite : deux liens sur la même arête, un seul attesté : pas certaine ; les deux : certaine
test(un_des_deux_liens_attestes) :-
    config_certaine(C),
    calculer_attestee([wolf_fr(110000012, grue)], [lien(grue, 110000010, validee_independamment)], C, R),
    exclusion_de(R, '91A(CRANE)', grue, 110000099, Cert),
    assertion(memberchk(sens(fr, grue, 110000010)-atteste(_, _), Cert)),
    assertion(memberchk(sens(fr, grue, 110000012)-hypothese(lien_non_atteste, _, []), Cert)),
    assertion(\+ certaine(Cert)),
    statut_du_cas(R, Cert, St),
    assertion(St = conditionnel(_, _)).

test(les_deux_liens_attestes) :-
    config_certaine(C),
    calculer_attestee([wolf_fr(110000012, grue)],
                      [lien(grue, 110000010, validee_independamment), lien(grue, 110000012, validee_independamment)], C, R),
    exclusion_de(R, '91A(CRANE)', grue, 110000099, Cert),
    assertion(certaine(Cert)).

% cas limite : seules les assertions validee_independamment attestent ; une autre clé ou un autre concept n'atteste pas ce lien
test(attestation_qui_ne_vaut_pas, [forall(member(Lien, [ lien(grue, 110000010, temoins_dependants),
                                                         lien(grue, 110000010, temoin_unique),
                                                         lien(oiseau, 110000010, validee_independamment),
                                                         lien(grue, 110000012, validee_independamment) ]))]) :-
    config_certaine(C),
    calculer_attestee([], [Lien], C, R),
    exclusion_de(R, '91A(CRANE)', grue, 110000099, Cert),
    assertion(Lien-Cert = Lien-_),
    assertion(memberchk(sens(fr, grue, 110000010)-hypothese(lien_non_atteste, _, []), Cert)),
    assertion(\+ certaine(Cert)).

% § 6.2 : « atteste(Regle, Temoins) si le fichier d'attestation donne l'assertion validee_independamment ; sinon
% hypothese(lien_non_atteste, …) » ; arbitrages de la deuxième série : « fichier d'attestation sans assertion validée : il est
% lu ; tous les liens restent en hypothèse. Ce n'est pas une erreur ».
test(fichier_sans_assertion_validee) :-
    config_certaine(C),
    dossier_temporaire(D), directory_file_path(D, 'provenance_lexicale.pl', F),
    assertion_de(lien(grue, 110000010, temoins_dependants), A),
    ecrire_fichier(F, [version(accord_0_1), A]),
    installer_base([]),
    typage_adaptateur_iconclass:lire_attestation(F, Att),
    put_dict(attestation, C, Att, C2), calculer(C2, R),
    exclusion_de(R, '91A(CRANE)', grue, 110000099, Cert),
    assertion(memberchk(sens(fr, grue, 110000010)-hypothese(lien_non_atteste, _, []), Cert)).

% § 4.7 : « fichier d'attestation vide (aucune assertion) : lu par le calcul et par le vérificateur ; tous les liens restent en
% hypothèse » ; toutes les autres prémisses sont ici certaines, et le résultat est celui d'un calcul sans fichier
test(fichier_vide, [forall(member(Nom-Termes, [zero_octet-[], version_seule-[version(accord_0_1)]]))]) :-
    config_certaine(C),
    dossier_temporaire(D), directory_file_path(D, 'provenance_lexicale.pl', F),
    ecrire_fichier(F, Termes),
    installer_base([]),
    typage_adaptateur_iconclass:lire_attestation(F, Att),
    put_dict(attestation, C, Att, C2), calculer(C2, R),
    premisses(R, Pr),
    findall(K-Fd, ( member(premisse(K, Fd), Pr), K = sens(fr, _, _) ), Liens),
    assertion(Liens \== []),
    forall(member(K-Fd, Liens), assertion(Nom-K-Fd = Nom-K-hypothese(lien_non_atteste, _, []))),
    exclusion_de(R, '91A(CRANE)', grue, 110000099, Cert),
    assertion(\+ certaine(Cert)),
    calculer(C, R0),
    exclusions(R, Es), exclusions(R0, Es0), premisses(R0, Pr0),
    assertion(Es == Es0), assertion(Pr == Pr0),
    invariants(R).

% § 6.2 : le fichier d'attestation est lu, jamais consulté
test(attestation_jamais_consultee) :-
    dossier_temporaire(D), directory_file_path(D, 'provenance_lexicale.pl', F),
    setup_call_cleanup(open(F, write, S), format(S, ":- assertz(user:typage_intrus_attestation).~n", []), close(S)),
    catch(ignore(typage_adaptateur_iconclass:lire_attestation(F, _)), error(_, _), true),
    assertion(\+ catch(user:typage_intrus_attestation, _, fail)).

% génératif : une exclusion est certaine si et seulement si tous ses liens français cités sont attestés (les autres prémisses
% étant certaines) (graine fixée ou OEDIPAMAAS_GRAINE_TYPAGE)
test(certaine_ssi_tous_les_liens_attestes) :-
    graine(G), set_random(seed(G)), nombre_de_cas(30, N), config_certaine(C),
    flag(typ_certaines, _, 0), flag(typ_non_certaines, _, 0),
    forall(between(1, N, I),
           ( sous_ensemble([110000011, 110000012, 110000013, 110000014], Plus),
             Communs = [110000010|Plus],
             ( random(X), X < 0.4 -> Attestes = Communs ; sous_ensemble(Communs, Attestes) ),
             findall(wolf_fr(S, grue), member(S, Plus), Opts),
             findall(lien(grue, S, validee_independamment), member(S, Attestes), Liens),
             calculer_attestee([seules(['91'])|Opts], Liens, C, R),
             exclusion_de(R, '91A(CRANE)', grue, 110000099, Cert),
             forall(member(S, Communs), assertion(memberchk(sens(fr, grue, S)-_, Cert))),
             ( subtract(Communs, Attestes, []) -> Att = oui ; Att = non ),
             ( certaine(Cert) -> Obt = oui, flag(typ_certaines, A, A + 1) ; Obt = non, flag(typ_non_certaines, B, B + 1) ),
             (   Att == Obt -> true
             ;   format(user_error, "graine ~w tirage ~w : communs ~w attestes ~w : certaine ~w~n",
                        [G, I, Communs, Attestes, Obt]), fail ) )),
    flag(typ_certaines, NA, NA), flag(typ_non_certaines, NB, NB),
    assertion(NA > 0), assertion(NB > 0).

:- end_tests(typage_liens_trad).

% ======================================================================================================================
%   § 4.6, § 4.7, § 6.2 : la suspension vaut pour le point et pour tout point que C-trad lui identifie dans l'autre langue ;
%   elle reste consignée, avec les verbes de l'autre langue.

suspendu(R, N, L, Mot, Verbes) :- point(R, N, L, Mot, P), suspensions(R, S), memberchk(suspension(P, _, Verbes), S).

ancetre_dieux_changer([w(dieux, dieu, 'NOUN', nsubj), w(changer, changer, 'VERB', root)]).

:- begin_tests(typage_suspension_referent).

% positif : le verbe de changement est anglais : les points français appariés sont suspendus aussi
test(verbe_anglais_suspend_le_francais) :-
    ressource_avec([francais('92')], R),
    assertion(appariees(R, '92A(CRANE)', [bird-oiseau, crane-grue])),
    forall(member(L-M, [en-crane, en-bird, fr-grue, fr-oiseau]),
           assertion(( suspendu(R, '92A(CRANE)', L, M, Vs),
                       memberchk(verbe_de_changement('92', en, change, 200000002), Vs) ))),
    sans_exclusion_de_sorte(R).

% négatif : sans verbe de changement, rien n'est consigné, dans aucune langue
test(sans_verbe_rien_de_consigne) :-
    ressource_avec([francais('93')], R),
    suspensions(R, S),
    assertion(\+ ( member(suspension(p(N, _, _), _, _), S), sub_atom(N, 0, _, _, '93') )).

% positif, l'autre sens : le verbe est français (« changer », sens verb.change par WOLF) : l'anglais apparié est suspendu
test(verbe_francais_suspend_l_anglais) :-
    ancetre_dieux_changer(A),
    ressource_avec([ancetre_fr('91', A), wolf_fr(200000002, changer), wolf_fr(110000070, dieu)], R),
    forall(member(L-M, [fr-grue, fr-oiseau, en-crane, en-bird]),
           assertion(( suspendu(R, '91A(CRANE)', L, M, Vs),
                       memberchk(verbe_de_changement('91', fr, changer, 200000002), Vs) ))).

% négatif : le même libellé français, le verbe sans sens verb.change dans K : aucune suspension
test(verbe_francais_sans_sens_de_changement) :-
    ancetre_dieux_changer(A),
    ressource_avec([ancetre_fr('91', A), wolf_fr(110000070, dieu)], R),
    suspensions(R, S),
    assertion(\+ member(suspension(p('91A(CRANE)', _, _), _, _), S)).

% cas limite : des points français que C-trad n'identifie à rien ne sont pas atteints
test(sans_appariement_pas_de_propagation) :-
    ressource_avec([francais('92'), entete_fr('92', arbre), cle_fr('92', 'CRANE', rosier), wolf_fr(110000060, rosier)], R),
    assertion(appariees(R, '92A(CRANE)', [])),
    assertion(suspendu(R, '92A(CRANE)', en, crane, _)),
    suspensions(R, S),
    assertion(\+ member(suspension(p('92A(CRANE)', fr, _), _, _), S)).

% « ou dans ses parenthèses » (§ 6.2) : un verbe de changement entre parenthèses d'un libellé ancêtre suspend ; sauté sans
% UDPipe
test(verbe_entre_parentheses, [condition(plunit_typage_graphe_complet:udpipe_disponible)]) :-
    Ancetre = libelle_exact('93', en, 'gods sitting (the man is changing)',
                            [p(1, propre, 'gods sitting', [w(gods, god, 'NOUN', nsubj), w(sitting, sit, 'VERB', root)],
                               [facultatif("the man is changing")])]),
    ressource_avec([francais('93'), Ancetre], R),
    forall(member(L-M, [en-crane, fr-grue]),
           assertion(( suspendu(R, '93A(CRANE)', L, M, Vs),
                       memberchk(verbe_de_changement('93', en, change, 200000002), Vs) ))).

:- end_tests(typage_suspension_referent).

% ======================================================================================================================
%   § 4.7, propriété générale : pour des sens de sortes tirées au hasard, C-cls et C-sœurs n'excluent rien ; ce que les indices
%   retireraient, compté au rapport, est le point fixe de la compatibilité (§ 4.3, § 4.4 ; une composante sans solution est
%   fermée, § 4.6).

sortes_du_tirage([personne-'noun.person', animal-'noun.animal', plante-'noun.plant', artefact-'noun.artifact',
                  nourriture-'noun.food', substance-'noun.substance', objet_naturel-'noun.object', lieu-'noun.location',
                  acte-'noun.act', communication-'noun.communication']).

% Exclues : les sortes que le tirage n'emploie pas. L'en-tête ne tire ni « personne » (l'adaptateur écarte de sa population
% les gabarits de personnes, dont les clés sont des noms propres, § 4.5) ni « communication » ni « acte » (classifieurs
% qui peuvent être lus comme relationnels : P_cls ne s'y applique pas, § 4.3) : ces abstentions fausseraient le compte
tirer_sens(Base, Mot, Exclues, Sens, Opts) :-
    random_between(1, 3, N), sortes_du_tirage(Ss0),
    findall(Nom-Lx, ( member(Nom-Lx, Ss0), \+ memberchk(Nom, Exclues) ), Ss),
    findall(sens_en(S, Mot, L, So), ( between(1, N, I), S is Base + I, random_member(So-L, Ss) ), Opts),
    findall(S-So, member(sens_en(S, _, _, So), Opts), Sens).

% les paires de la table des sortes, lues comme données
paires_de_la_table(Ps) :-
    k_sortes:fichier_table_wordnet(F),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_termes_config(S, Ts), close(S)),
    findall(A-B, member(paire_declaree(A, B, _), Ts), Ps).
disjointes(Ps, A, B) :- memberchk(A-B, Ps) -> true ; memberchk(B-A, Ps).
compatible(Ps, _-A, _-B) :- \+ disjointes(Ps, A, B).

% étoile : un en-tête H, des clés Mot-Sens ; les valeurs retirées, en Mot-Synset
retraits_attendus(Ps, Mh, H, Cles, Retraits) :-
    findall(V, ( member(V, H), forall(member(_-K, Cles), once(( member(W, K), compatible(Ps, V, W) ))) ), H1),
    (   H1 == []
    ->  findall(M-S, ( member(M-K, [Mh-H|Cles]), member(S-_, K) ), R0)
    ;   findall(Mh-S, ( member(S-So, H), \+ memberchk(S-So, H1) ), RH),
        findall(M-S, ( member(M-K, Cles), member(S-So, K), \+ ( member(V, H1), compatible(Ps, V, S-So) ) ), RK),
        append(RH, RK, R0) ),
    sort(R0, Retraits).

:- begin_tests(typage_sortes_sans_exclusion).

test(aucune_exclusion_et_indices_comptes) :-
    graine(G), set_random(seed(G)), nombre_de_cas(60, N), paires_de_la_table(Ps),
    flag(typ_vides, _, 0), flag(typ_comptes, _, 0), flag(typ_rien, _, 0),
    forall(between(1, N, I),
           ( tirer_sens(120000000, tete, [personne, communication, acte], H, OH),
             random_between(1, 3, NK),
             findall(Cle-Mot, ( between(1, NK, K), atom_concat('CLE', K, Cle), atom_concat(cle, K, Mot) ), Cles),
             findall(Mot-S-O, ( member(_-Mot, Cles), atom_concat(cle, KA, Mot), atom_number(KA, K),
                                Base is 120000000 + 100 * K, tirer_sens(Base, Mot, [], S, O) ), Tir0),
             maplist([M-S-O, M-S, O]>>true, Tir0, KS, OKs), append([OH|OKs], Os),
             ressource_avec([seules(['99']), famille_gen('99', tete, Cles)|Os], R, Stats),
             exclusions(R, Es), contradictions(R, Cs),
             (   Es == [], Cs == [] -> true
             ;   format(user_error, "graine ~w tirage ~w : en-tete ~w cles ~w : exclusions ~q~n", [G, I, H, KS, Es]), fail ),
             % les domaines sont entiers
             forall(member(Mot-S, [tete-H|KS]),
                    ( findall(X, member(X-_, S), Xs0), sort(Xs0, Xs),
                      forall(( point(R, Not, en, Mot, _) ), ( restant(R, Not, en, Mot, V), assertion(V == Xs) )) )),
             retraits_attendus(Ps, tete, H, KS, Att),
             evitees(Stats, D),
             findall(M-V, ( member(e(P, V, _), D), mot_du_point(R, P, M) ), Obt0), sort(Obt0, Obt),
             (   Att == Obt -> true
             ;   format(user_error, "graine ~w tirage ~w : en-tete ~w cles ~w : indices attendus ~w obtenus ~w~n",
                        [G, I, H, KS, Att, Obt]), fail ),
             (   Att == [] -> flag(typ_rien, C0, C0 + 1)
             ;   member(tete-_, Att), findall(x, member(tete-_, Att), Xt), length(H, LH), length(Xt, LH)
             ->  flag(typ_vides, C1, C1 + 1)
             ;   flag(typ_comptes, C2, C2 + 1) ) )),
    flag(typ_vides, NV, NV), flag(typ_comptes, NC, NC), flag(typ_rien, NR, NR),
    assertion(NV > 0), assertion(NC > 0), assertion(NR > 0).

:- end_tests(typage_sortes_sans_exclusion).

% ======================================================================================================================
%   § 4.7, arbitrages de la deuxième série : « clé à plusieurs parties (« crane ~ derrick », parenthèse sur la clé) : la
%   notation n'est pas lue (abstention de population, § 4.2, non-application). Aucun point, aucune exclusion. »

% aucun point de N, dans aucune langue ; aucune exclusion, identification ni appariement qui le vise
notation_non_lue(R, N) :-
    points(R, Ps), assertion(\+ member(point(_, N, _, _, _, _), Ps)),
    exclusions(R, Es), assertion(\+ member(exclusion(p(N, _, _), _, _, _), Es)),
    memes(R, Ms),
    assertion(\+ ( member(meme_point(A, B, _), Ms), ( A = p(N, _, _) ; B = p(N, _, _) ) )),
    appariements(R, As), assertion(\+ member(appariement(N, _, _, _), As)).

% le compte de la population : la notation est écartée (avec une raison), non retenue
ecartee_de_la_population(N) :-
    typage_adaptateur_iconclass:population_gabarits(Retenus, Ecartes),
    assertion(\+ member(g(N, _, _, _), Retenus)),
    assertion(memberchk(N-_, Ecartes)).

:- begin_tests(typage_cle_a_plusieurs_parties).

% positif (témoin) : la clé à une partie est lue, dans les deux langues
test(cle_a_une_partie_lue) :-
    installer_base([]),
    typage_adaptateur_iconclass:population_gabarits(Retenus, _),
    assertion(memberchk(g('91A(CRANE)', _, _, _), Retenus)),
    defaut(R),
    assertion(once(point(R, '91A(CRANE)', en, crane, _))),
    assertion(once(point(R, '91A(CRANE)', fr, grue, _))).

% négatif : « crane ~ derrick » : écartée de la population, aucun point
test(cle_anglaise_a_deux_parties) :-
    plunit_typage_graphe_complet:cas_sur_la_cle(en_partie, O),
    ressource_avec([seules(['91', '93'])|O], R),
    notation_non_lue(R, '91A(CRANE)'),
    ecartee_de_la_population('91A(CRANE)'),
    % les autres notations restent lues
    assertion(once(point(R, '93A(CRANE)', en, crane, _))).

% cas limite : la seconde partie est un mot sans sens dans K : la clé a deux parties quand même
test(seconde_partie_sans_sens) :-
    ressource_avec([seules(['91', '93']), partie_sup('91A(CRANE)', en, 2, zorg, [w(zorg, zorg, 'NOUN', root)])], R),
    notation_non_lue(R, '91A(CRANE)').

% la parenthèse sur la clé ; sans UDPipe, sauté
test(parenthese_sur_la_cle_abstention,
     [condition(plunit_typage_graphe_complet:udpipe_disponible), forall(member(Cas, [en_parenthese, fr_parenthese]))]) :-
    plunit_typage_graphe_complet:cas_sur_la_cle(Cas, Opts),
    ressource_avec([seules(['91', '93'])|Opts], R),
    notation_non_lue(R, '91A(CRANE)'),
    invariants(R).

% génératif : la notation a des points si et seulement si sa clé n'a qu'une partie (graine fixée ou OEDIPAMAAS_GRAINE_TYPAGE)
test(lue_ssi_une_seule_partie) :-
    graine(G), set_random(seed(G)), nombre_de_cas(30, N),
    flag(typ_lues, _, 0), flag(typ_non_lues, _, 0),
    forall(between(1, N, I),
           ( random_between(0, 2, NE), random_between(0, 2, NF),
             findall(partie_sup('91A(CRANE)', en, Rg, W, [w(W, W, 'NOUN', root)]),
                     ( between(1, NE, K), Rg is K + 1, atom_concat(xen, K, W) ), PE),
             findall(partie_sup('91A(CRANE)', fr, Rg, W, [w(W, W, 'NOUN', root)]),
                     ( between(1, NF, K), Rg is K + 1, atom_concat(yfr, K, W) ), PF),
             append([[seules(['91', '93'])], PE, PF], Opts),
             ressource_avec(Opts, R),
             points(R, Ps),
             ( member(point(_, '91A(CRANE)', _, _, _, _), Ps) -> Lue = oui ; Lue = non ),
             ( NE + NF =:= 0 -> Att = oui, flag(typ_lues, A, A + 1) ; Att = non, flag(typ_non_lues, B, B + 1) ),
             (   Att == Lue -> true
             ;   format(user_error, "graine ~w tirage ~w : parties en plus en ~w fr ~w : lue ~w~n", [G, I, NE, NF, Lue]),
                 fail ) )),
    flag(typ_lues, NA, NA), flag(typ_non_lues, NB, NB),
    assertion(NA > 0), assertion(NB > 0).

:- end_tests(typage_cle_a_plusieurs_parties).

% ======================================================================================================================
%   § 4.7, arbitrages de la deuxième série : « clé sans sens dans K (« Andrew's cross ») : ses mots pleins sont des sommets du
%   graphe d'appariement, comme les autres. Une arête n'est vitale que dans ce graphe. Ce choix retire des exclusions ; il n'en
%   ajoute aucune. » La famille 99 : en-tête « bird » (« oiseaux » en français), une clé de plusieurs mots que K ne connaît pas
%   comme un tout ; la clé française est « grue » (110000010 : crane ; 110000099 : derrick).
%   § 4.7, « Sommet sans point » : « un mot plein qu'aucun atome n'emploie (mot d'une clé sans sens dans K, NUM, mot d'un second
%   libellé) est un sommet du graphe d'appariement, pas un point. Il peut seulement rendre une arête non vitale ; il ne reçoit ni
%   n'entraîne aucune exclusion. » La concurrence de ces mots s'observe donc sur les arêtes entre points.

cle_composee(Mots, [seules(['99', '93']), famille_gen('99', bird, [Cle-Texte]), francais('99'), cle_fr('99', Cle, grue),
                    libelle_enfant(N, en, LN, Jetons)]) :-
    atomic_list_concat(Mots, ' ', Texte), upcase_atom(Texte, Cle),
    format(atom(N), "99A(~w)", [Cle]), atom_concat('bird: ', Texte, LN),
    append(Avant, [Dernier], Mots),
    findall(w(W, W, 'NOUN', compound), member(W, Avant), Js0),
    append([w(bird, bird, 'NOUN', root), w(':', ':', 'PUNCT', punct)|Js0], [w(Dernier, Dernier, 'NOUN', appos)], Jetons).

% la notation de la clé composée dans la ressource
notation_99(R, N) :- points(R, Ps), member(point(_, N, _, _, _, _), Ps), sub_atom(N, 0, _, _, '99A('), !.

rien_sur_grue_de(R, N) :-
    assertion(once(point(R, N, fr, grue, _))),
    forall(point(R, N, fr, grue, _), assertion(exclus(R, N, fr, grue, []))).

% aucun de ces mots n'a de point dans la notation N (donc ni exclusion reçue, ni exclusion entraînée)
sans_point(R, N, L, Mots) :-
    forall(member(M, Mots), assertion(\+ point(R, N, L, M, _))).

% « <en-tête> : <clé> » dans les deux langues, sur la famille 99. L'en-tête a des mots de plus (des points) ; la clé a un mot
% (un point) ou plusieurs, que K ne connaît pas comme un tout (des sommets sans point). N : la notation de la clé
deux_libelles(EnPlus, EnCle, FrPlus, FrCle, N, [seules(['99', '93']), famille_gen('99', bird, [Cle-KE]), francais('99'),
                                                cle_fr('99', Cle, KF)|Libelles]) :-
    atomic_list_concat(EnCle, ' ', KE), upcase_atom(KE, Cle), atomic_list_concat(FrCle, ' ', KF),
    format(atom(N), "99A(~w)", [Cle]),
    libelles_mots(en, N, bird, bird, ': ', EnPlus, EnCle, LE),
    libelles_mots(fr, N, oiseaux, oiseau, ' : ', FrPlus, FrCle, LF),
    append(LE, LF, Libelles).

libelles_mots(L, N, H, Lem, Sep, Plus, [C|Cs], [libelle_exact('99A', L, T1, [p(1, propre, T1, Js1, [])]),
                                              libelle_exact(N, L, T2, [p(1, propre, T2, Js2, [])])]) :-
    atomic_list_concat([H|Plus], ' ', T1), atomic_list_concat([C|Cs], ' ', K), atomic_list_concat([T1, Sep, K], T2),
    findall(w(W, W, 'NOUN', appos), member(W, Plus), Js0), Js1 = [w(H, Lem, 'NOUN', root)|Js0],
    findall(w(W, W, 'NOUN', nmod), member(W, Cs), JsC),
    append(Js1, [w(':', ':', 'PUNCT', punct), w(C, C, 'NOUN', appos)|JsC], Js2).

:- begin_tests(typage_cle_sans_sens).

% positif : les mots d'une clé sans sens comme tout sont des sommets, non des points : « derrick » partage un sens avec « grue »,
% mais il ne transfère rien et ne reçoit rien
test(mots_sommets_et_arete) :-
    once(cle_composee([zorg, derrick], O)),
    ressource_avec(O, R),
    assertion(notation_99(R, _)), notation_99(R, N),
    sans_point(R, N, en, [zorg, derrick]),
    appariees(R, N, Ps),
    assertion(Ps == [bird-oiseau]),
    rien_sur_grue_de(R, N),
    invariants(R).

% négatif : un second mot de la clé partage un sens avec « grue » : crane-grue n'est plus vitale ; rien sur « grue »
test(mot_de_la_cle_casse_l_arete) :-
    once(cle_composee([crane, derrick], O)),
    ressource_avec(O, R),
    assertion(notation_99(R, _)), notation_99(R, N),
    sans_point(R, N, en, [crane, derrick]),
    appariees(R, N, Ps),
    assertion(Ps == [bird-oiseau]),
    rien_sur_grue_de(R, N),
    invariants(R).

% cas limite : un mot sans aucun sens est un sommet isolé : il ne change rien. Les mots de la clé composée ne transfèrent rien ;
% et une clé française composée de mots sans sens ne casse pas l'arête crane-grue entre points
test(mot_isole_ne_change_rien) :-
    once(cle_composee([crane, zorg], O)),
    ressource_avec(O, R),
    assertion(notation_99(R, _)), notation_99(R, N),
    sans_point(R, N, en, [crane, zorg]),
    appariees(R, N, Ps),
    assertion(Ps == [bird-oiseau]),
    rien_sur_grue_de(R, N),
    once(deux_libelles([], [crane], [grue], [zorg, gloub], N2, O2)),
    ressource_avec(O2, R2),
    sans_point(R2, N2, fr, [zorg, gloub]),
    appariees(R2, N2, Ps2),
    assertion(Ps2 == [bird-oiseau, crane-grue]),
    assertion(( point(R2, N2, fr, grue, _), exclus(R2, N2, fr, grue, Vs), Vs == [110000099, bot] )),
    invariants(R2).

% côté français : les mots d'une clé composée n'ont pas de point et n'excluent rien ; leur concurrence s'observe sur l'arête
% bird-oiseau de l'en-tête : « grue oiseau » la casse, « grue chevalement » la garde
test(cle_francaise_sans_sens,
     [forall(member(Cle-Sens-Attendu, [ chevalement-[]-[bird-oiseau],
                                        chevalement-[wolf_fr(110000010, chevalement)]-[bird-oiseau],
                                        oiseau-[]-[] ]))]) :-
    atom_concat('oiseaux : grue ', Cle, T),
    Js = [w(oiseaux, oiseau, 'NOUN', root), w(':', ':', 'PUNCT', punct), w(grue, grue, 'NOUN', appos), w(Cle, Cle, 'NOUN', nmod)],
    ressource_avec([libelle_enfant('91A(CRANE)', fr, T, Js)|Sens], R),
    assertion(\+ point(R, '91A(CRANE)', fr, grue, _)),
    assertion(\+ point(R, '91A(CRANE)', fr, chevalement, _)),
    assertion(once(point(R, '91A(CRANE)', en, crane, _))),
    appariees(R, '91A(CRANE)', Ps),
    assertion(Cle-Ps == Cle-Attendu),
    invariants(R).

% génératif : les mots de la clé composée (dont « crane ») n'ont pas de point. Seule l'arête bird-oiseau joint deux points ; elle
% est appariée si et seulement si elle est vitale dans le graphe de tous les mots (et dans celui des points, où elle est seule) ;
% « grue » ne reçoit rien (graine fixée ou OEDIPAMAAS_GRAINE_TYPAGE)
test(cle_composee_egale_la_definition) :-
    graine(G), set_random(seed(G)), nombre_de_cas(40, N),
    flag(typ_brise, _, 0), flag(typ_garde, _, 0),
    forall(between(1, N, I),
           ( random_between(1, 2, NE),
             findall(W, ( between(1, NE, K), atom_concat(xen, K, W) ), XE),
             maplist([W, W-S-O]>>(plunit_typage_graphe_complet:mot_tire(en, W, S, O)), XE, TE),
             findall(O, ( member(_-_-Os, TE), member(O, Os) ), Sens),
             once(cle_composee([crane|XE], Opts0)), append(Opts0, Sens, Opts),
             ressource_avec(Opts, R),
             assertion(notation_99(R, _)), notation_99(R, Nt),
             sans_point(R, Nt, en, [crane|XE]),
             findall(W-S, ( member(W-S, [bird-[110000001], crane-[110000010, 110000011, 110000012, 110000013, 110000014]])
                          ; member(W-S-_, TE) ), En),
             findall(E-F, ( member(E-Se, En), member(F-Sf, [oiseau-[110000001], grue-[110000010, 110000099]]),
                            once(( member(S, Se), memberchk(S, Sf) )) ), Ar0),
             sort(Ar0, Aretes), plunit_typage_graphe_complet:vitales_attendues(Aretes, Vit),
             ( memberchk(bird-oiseau, Vit) -> Att = [bird-oiseau], flag(typ_garde, A, A + 1)
             ;   Att = [], flag(typ_brise, B, B + 1) ),
             appariees(R, Nt, Obt),
             (   Att == Obt -> true
             ;   format(user_error, "graine ~w tirage ~w : aretes ~w ; attendues ~w, obtenues ~w~n", [G, I, Aretes, Att, Obt]),
                 fail ),
             findall(V, ( point(R, Nt, fr, grue, _), exclus(R, Nt, fr, grue, Vs), member(V, Vs) ), Ex),
             (   Ex == [] -> true
             ;   format(user_error, "graine ~w tirage ~w : exclusion sur grue ~w~n", [G, I, Ex]), fail ) )),
    flag(typ_brise, NB, NB), flag(typ_garde, NG, NG),
    assertion(NB > 0), assertion(NG > 0).

:- end_tests(typage_cle_sans_sens).

% ======================================================================================================================
%   § 4.7, « Sommet sans point » : « Une arête n'est vitale que si elle l'est dans le graphe complet et dans le graphe des seuls
%   points. » En-tête « bird … » / « oiseaux grue » (des points) ; la clé française composée donne les sommets sans point.
%   Arêtes entre points : bird-oiseau, crane-grue, et derrick-grue quand l'en-tête anglais porte « derrick ».

% cas(Nom, MotsAnglaisDeLEnTete, CleFrancaise, SensDeWolf, crane-grue apparié ?)
cas_vitalite(complet_seulement, [derrick], [zorg, chevalet], [wolf_fr(110000099, chevalet)], non).
cas_vitalite(points_seulement,  [],        [zorg, chevalement], [wolf_fr(110000010, chevalement)], non).
cas_vitalite(les_deux,          [],        [zorg, chevalet], [wolf_fr(110000099, chevalet)], oui).
cas_vitalite(ni_l_un_ni_l_autre, [derrick], [zorg, gloub], [], non).

:- begin_tests(typage_double_vitalite).

test(vitale_dans_les_deux_graphes, [forall(cas_vitalite(Nom, EnPlus, FrCle, Sens, Attendu))]) :-
    once(plunit_typage_cle_sans_sens:deux_libelles(EnPlus, [crane], [grue], FrCle, N, O0)),
    append(Sens, O0, O),
    ressource_avec(O, R),
    assertion(once(point(R, N, en, crane, _))),
    assertion(once(point(R, N, fr, grue, _))),
    forall(member(M, FrCle), assertion(\+ point(R, N, fr, M, _))),
    appariees(R, N, Ps),
    ( memberchk(crane-grue, Ps) -> Obtenu = oui ; Obtenu = non ),
    assertion(Nom-Obtenu-Ps = Nom-Attendu-_),
    assertion(\+ memberchk(derrick-grue, Ps)),
    exclus(R, N, fr, grue, Vs),
    ( Attendu == oui -> assertion(Nom-Vs == Nom-[110000099, bot]) ; assertion(Nom-Vs == Nom-[]) ),
    invariants(R).

% génératif : un côté a la clé composée (son mot principal passe à l'en-tête) ; les mots d'en-tête en plus sont des points, ceux
% de la clé composée des sommets sans point, tous aux sens tirés au hasard. Appariées : les arêtes entre points vitales à la
% fois dans le graphe complet et dans celui des seuls points, calculées par énumération (graine fixée ou
% OEDIPAMAAS_GRAINE_TYPAGE)
test(double_vitalite_egale_la_definition) :-
    graine(G), set_random(seed(G)), nombre_de_cas(80, N),
    flag(typ_complet_seul, _, 0), flag(typ_points_seul, _, 0), flag(typ_apparie, _, 0),
    forall(between(1, N, I),
           ( random_member(Cote, [en, fr]),
             mots_tires(en, xen, 0, 2, XE, TE, OE), mots_tires(fr, yfr, 0, 2, XF, TF, OF),
             (   Cote == en -> mots_tires(en, wen, 1, 2, W, TW, OW) ; mots_tires(fr, wfr, 1, 2, W, TW, OW) ),
             (   Cote == en
             ->  once(plunit_typage_cle_sans_sens:deux_libelles([crane|XE], [zorg|W], XF, [grue], Nt, O0)),
                 PEn = [bird, crane|XE], PFr = [oiseau, grue|XF]
             ;   once(plunit_typage_cle_sans_sens:deux_libelles(XE, [crane], [grue|XF], [zorg|W], Nt, O0)),
                 PEn = [bird, crane|XE], PFr = [oiseau, grue|XF] ),
             append([OE, OF, OW, O0], Opts),
             ressource_avec(Opts, R),
             Fixes = [bird-[110000001], crane-[110000010, 110000011, 110000012, 110000013, 110000014]],
             findall(M-S, member(M-S-_, TE), XEn), findall(M-S, member(M-S-_, TF), XFr),
             findall(M-S, member(M-S-_, TW), WS),
             ( Cote == en -> append([Fixes, XEn, WS], En), append([oiseau-[110000001], grue-[110000010, 110000099]], XFr, Fr)
             ;   append(Fixes, XEn, En), append([[oiseau-[110000001], grue-[110000010, 110000099]], XFr, WS], Fr) ),
             findall(E-F, ( member(E-Se, En), member(F-Sf, Fr), once(( member(S, Se), memberchk(S, Sf) )) ), Ar0),
             sort(Ar0, Aretes),
             findall(E-F, ( member(E-F, Aretes), memberchk(E, PEn), memberchk(F, PFr) ), APoints),
             plunit_typage_graphe_complet:vitales_attendues(Aretes, VComplet),
             plunit_typage_graphe_complet:vitales_attendues(APoints, VPoints),
             ord_intersection(VComplet, VPoints, Att),
             appariees(R, Nt, Obt),
             (   Att == Obt -> true
             ;   format(user_error, "graine ~w tirage ~w (~w) : aretes ~w ; entre points ~w ; attendues ~w, obtenues ~w~n",
                        [G, I, Cote, Aretes, APoints, Att, Obt]), fail ),
             forall(member(M-_, WS), assertion(\+ point(R, Nt, Cote, M, _))),
             assertion(\+ point(R, Nt, Cote, zorg, _)),
             % toute exclusion par C-trad vient d'un point apparié (elle peut viser l'en-tête du parent, identifié par P_pref)
             exclusions(R, Es), appariements(R, As),
             forall(member(exclusion(_, _, trad(Q), _), Es),
                    assertion(once(( member(appariement(_, A, B, _), As), ( A == Q ; B == Q ) )))),
             ( member(Z, APoints), memberchk(Z, VComplet), \+ memberchk(Z, VPoints) -> flag(typ_complet_seul, C1, C1 + 1) ; true ),
             ( member(Y, VPoints), \+ memberchk(Y, VComplet) -> flag(typ_points_seul, C2, C2 + 1) ; true ),
             ( Att == [] -> true ; flag(typ_apparie, C3, C3 + 1) ) )),
    flag(typ_complet_seul, NC, NC), flag(typ_points_seul, NP, NP), flag(typ_apparie, NA, NA),
    assertion(NC > 0), assertion(NP > 0), assertion(NA > 0).

% Min à Max mots Prefixe1, Prefixe2 ; T : Mot-Sens-Options ; O : les options de la base
mots_tires(L, Prefixe, Min, Max, Mots, T, O) :-
    random_between(Min, Max, N),
    findall(W, ( between(1, N, K), atom_concat(Prefixe, K, W) ), Mots),
    maplist({L}/[W, W-S-Os]>>(plunit_typage_graphe_complet:mot_tire(L, W, S, Os)), Mots, T),
    findall(Opt, ( member(_-_-Os, T), member(Opt, Os) ), O).

:- end_tests(typage_double_vitalite).

% ======================================================================================================================
%   § 4.7, arbitrages de la deuxième série : « plusieurs libellés dans une langue (25G3(ORANGE-TREE) en français) : tous sont
%   lus ; P_pref ne s'applique que si chacun a la forme stricte ; une arête n'est vitale que si elle l'est pour chacun. »
%   La clé 91A(CRANE), dont le premier libellé français est « oiseaux : grue » ; un second libellé est ajouté.

% un libellé de plus, d'une seule partie
second(L, T, Js, libelle_second('91A(CRANE)', L, T, [p(1, propre, T, Js, [])])).

second_cle(Mots, Option) :-      % « oiseaux : <mots> », de forme stricte
    atomic_list_concat(Mots, ' ', Cle), atom_concat('oiseaux : ', Cle, T),
    Mots = [M|Ms],
    findall(w(W, W, 'NOUN', nmod), member(W, Ms), Js),
    second(fr, T, [w(oiseaux, oiseau, 'NOUN', root), w(':', ':', 'PUNCT', punct), w(M, M, 'NOUN', appos)|Js], Option).

mots_fr(R, Ms) :- points(R, Ps), findall(M, member(point(_, '91A(CRANE)', fr, _, _, M), Ps), Ms0), sort(Ms0, Ms).

% « <en-tête> : grue » : la même clé sous un autre en-tête (forme non stricte)
second_entete(E, Option) :-
    atom_concat(E, ' : grue', T),
    second(fr, T, [w(E, E, 'NOUN', root), w(':', ':', 'PUNCT', punct), w(grue, grue, 'NOUN', appos)], Option).

% § 4.7 : « plusieurs libellés dont les clés diffèrent : abstention pour le point de clé de cette langue (aucun point, aucune
% exclusion) » ; les mots d'un second libellé ne sont pas des points (« Sommet sans point »)
cle_fr_abstenue(R, Mots) :-
    forall(member(M, [grue|Mots]), assertion(\+ point(R, '91A(CRANE)', fr, M, _))),
    assertion(once(point(R, '91A(CRANE)', en, crane, _))).

% la même ressource, l'un ou l'autre libellé étant le premier
inverse(libelle_second(N, L, T, [p(1, propre, T, Js, [])]),
        [ libelle_enfant(N, L, T, Js), libelle_second(N, L, 'oiseaux : grue', [p(1, propre, 'oiseaux : grue', J1, [])]) ]) :-
    J1 = [w(oiseaux, oiseau, 'NOUN', root), w(':', ':', 'PUNCT', punct), w(grue, grue, 'NOUN', appos)].

% le transfert sur chaque point « grue » : derrick tombe
transfert_sur_grue(R) :-
    assertion(once(point(R, '91A(CRANE)', fr, grue, _))),
    exclusions(R, Es),
    forall(point(R, '91A(CRANE)', fr, grue, P), assertion(memberchk(exclusion(P, 110000099, _, _), Es))).

:- begin_tests(typage_libelles_multiples).

% positif : deux libellés de forme stricte (deux clés différentes après le même en-tête recopié) : tous deux lus, P_pref vaut pour
% l'en-tête ; le point de clé français est abstenu
test(tous_stricts_identifient) :-
    once(second_cle([heron], O)),
    ressource_avec([O], R),
    cle_fr_abstenue(R, [heron]),
    mots_fr(R, Ms), assertion(memberchk(oiseau, Ms)),
    identifications(R, fr, Fr), assertion(Fr \== []),
    identifications(R, en, En), assertion(En \== []),
    invariants(R).

% négatif : un second libellé qui n'a pas la forme stricte : aucune identification en français, quel que soit l'ordre des deux ;
% l'anglais reste identifié
test(un_libelle_non_strict, [forall(( texte_variante(fr, Nom, T, Js), member(Ordre, [apres, avant]) ))]) :-
    (   Ordre == apres
    ->  second(fr, T, Js, Second), Opts = [Second]
    ;   % la variante est le premier libellé, la recopie stricte le second
        once(second_cle([grue], Strict)),
        Opts = [libelle_enfant('91A(CRANE)', fr, T, Js), Strict] ),
    ressource_avec(Opts, R),
    identifications(R, fr, Fr), identifications(R, en, En),
    assertion(Nom-Ordre-Fr == Nom-Ordre-[]),
    assertion(En \== []),
    invariants(R).

test(un_libelle_anglais_non_strict, [forall(member(Nom, [mot_avant_le_prefixe, mot_apres_le_prefixe]))]) :-
    once(texte_variante(en, Nom, T, Js)),
    second(en, T, Js, Second),
    ressource_avec([Second], R),
    identifications(R, en, En),
    assertion(Nom-En == Nom-[]).

% positif : la même clé sous deux en-têtes : l'arête crane-grue est vitale pour chacun des deux libellés, le transfert vaut
test(arete_vitale_pour_chacun) :-
    once(second_entete(volatiles, O)),
    ressource_avec([O], R),
    transfert_sur_grue(R),
    invariants(R).

% négatif : vitale pour le premier, non pour le second (« chevalement » a le sens de crane) : rien. Même clé : l'arête est cassée
% par un sommet du second libellé (témoin : sans ce sens, le transfert vaut). Clés différentes : le point de clé est abstenu
test(arete_non_vitale_pour_le_second, [forall(member(Cas, [meme_cle, cles_differentes]))]) :-
    (   Cas == meme_cle -> once(second_entete(chevalement, O)) ; once(second_cle([grue, chevalement], O)) ),
    ressource_avec([wolf_fr(110000010, chevalement), O], R),
    (   Cas == meme_cle
    ->  assertion(once(point(R, '91A(CRANE)', fr, grue, _))), rien_sur_grue(R),
        ressource_avec([O], R0), transfert_sur_grue(R0)
    ;   cle_fr_abstenue(R, [chevalement]) ),
    appariees(R, '91A(CRANE)', Ps), assertion(\+ memberchk(crane-grue, Ps)),
    invariants(R).

test(arete_non_vitale_pour_le_premier) :-
    once(second_cle([grue], Strict)),
    Js = [w(oiseaux, oiseau, 'NOUN', root), w(':', ':', 'PUNCT', punct), w(grue, grue, 'NOUN', appos),
          w(chevalement, chevalement, 'NOUN', nmod)],
    ressource_avec([wolf_fr(110000010, chevalement),
                    libelle_enfant('91A(CRANE)', fr, 'oiseaux : grue chevalement', Js), Strict], R),
    cle_fr_abstenue(R, [chevalement]),
    rien_sur_grue(R),
    invariants(R).

% cas limite : le second libellé ne porte pas le mot « grue » : l'arête n'est pas vitale pour lui, donc pas « pour chacun »
test(mot_absent_d_un_libelle) :-
    once(second_cle([rosier], O)),
    ressource_avec([wolf_fr(110000060, rosier), O], R),
    cle_fr_abstenue(R, [rosier]),
    rien_sur_grue(R),
    invariants(R).

% la forme de 25G3(ORANGE-TREE) : un second libellé « <clé> - GG - … ». Quelle que soit la lecture (tous lus, ou clé à
% plusieurs parties non lue), P_pref ne vaut pas en français et « chevalement » (sens de crane) interdit tout transfert
test(second_libelle_a_la_25g3) :-
    T = 'oiseaux : grue - GG - chevalement',
    Js1 = [w(oiseaux, oiseau, 'NOUN', root), w(':', ':', 'PUNCT', punct), w(grue, grue, 'NOUN', appos)],
    O = libelle_second('91A(CRANE)', fr, T,
                       [ p(1, propre, 'oiseaux : grue', Js1, []),
                         p(2, gabarit, 'GG', [w('GG', 'GG', 'NOUN', root)], []),
                         p(3, gabarit, chevalement, [w(chevalement, chevalement, 'NOUN', root)], []) ]),
    ressource_avec([seules(['91', '93']), wolf_fr(110000010, chevalement), O], R),
    identifications(R, fr, Fr), assertion(Fr == []),
    rien_sur_grue(R),
    invariants(R).

% § 4.7 et § 7.2 : la même ressource quel que soit l'ordre : permuter les faits, et échanger le premier et le second libellé. Avec
% des clés différentes, le point de clé est abstenu
test(ordre_des_libelles_sans_effet,
     [forall(member(Cas, [cles_differentes(heron), cles_differentes(chevalement), meme_cle(volatiles)]))]) :-
    graine(G),
    (   Cas = cles_differentes(Mot) -> once(second_cle([Mot], O)) ; Cas = meme_cle(E), once(second_entete(E, O)) ),
    once(inverse(O, Inverse)),
    findall(B-R, ( member(Libelles, [[O], Inverse]), between(0, 9, I), Gi is G + I,
                   ressource_avec([permute(Gi), wolf_fr(110000010, chevalement)|Libelles], R),
                   plunit_typage_adaptateur_proprietes:octets(R, B) ), BRs),
    assertion(length(BRs, 20)),
    pairs_keys(BRs, Bs), sort(Bs, Distincts), length(Distincts, Nd),
    assertion(Cas-Nd == Cas-1),
    (   Cas = cles_differentes(M) -> forall(member(_-R1, BRs), cle_fr_abstenue(R1, [M])) ; true ).

% génératif : P_pref en français si et seulement si tous les libellés sont stricts ; le transfert sur « grue » si et seulement si
% l'arête crane-grue est vitale pour chacun (graine fixée ou OEDIPAMAAS_GRAINE_TYPAGE)
test(multiples_egale_la_regle) :-
    graine(G), set_random(seed(G)), nombre_de_cas(40, N),
    flag(typ_oui, _, 0), flag(typ_non, _, 0),
    forall(between(1, N, I),
           ( random_member(Genre, [grue, grue_neutre, grue_rival, cles_differentes, sans_grue, non_strict]),
             (   Genre == grue -> once(second_cle([grue], O)), St = oui, Vit = oui
             ;   Genre == grue_neutre -> once(second_entete(volatiles, O)), St = non, Vit = oui
             ;   Genre == grue_rival -> once(second_entete(chevalement, O)), St = non, Vit = non
             ;   Genre == cles_differentes -> once(second_cle([grue, heron], O)), St = oui, Vit = non
             ;   Genre == sans_grue -> once(second_cle([heron], O)), St = oui, Vit = non
             ;   once(texte_variante(fr, autre_forme, T, Js)), second(fr, T, Js, O), St = non, Vit = indifferent ),
             ressource_avec([wolf_fr(110000010, chevalement), O], R),
             identifications(R, fr, Fr), ( Fr == [] -> ObtSt = non ; ObtSt = oui ),
             findall(x, ( exclusions(R, Es), point(R, '91A(CRANE)', fr, grue, P),
                          member(exclusion(P, 110000099, _, _), Es) ), Xs),
             ( Xs == [] -> ObtVit = non ; ObtVit = oui ),
             ( Vit == oui -> flag(typ_oui, A, A + 1) ; flag(typ_non, B, B + 1) ),
             (   ObtSt == St, ( Vit == indifferent -> true ; ObtVit == Vit ) -> true
             ;   format(user_error, "graine ~w tirage ~w : ~w : strict ~w/~w, transfert ~w/~w~n",
                        [G, I, Genre, St, ObtSt, Vit, ObtVit]), fail ) )),
    flag(typ_oui, NA, NA), flag(typ_non, NB, NB),
    assertion(NA > 0), assertion(NB > 0).

:- end_tests(typage_libelles_multiples).

% ======================================================================================================================
%   § 4.7, arbitrages de la deuxième série : « mots pleins : catégories NOUN, PROPN, VERB, ADJ, NUM, hors « other » /
%   « autre ». » Le mot d'essai est dans l'en-tête de 91A (« birds X »), que la clé 91A(CRANE) recopie ; « derrick » a un sens
%   nominal partagé avec « grue » : sommet nominal, il casse crane-grue.

entete_avec(L, Mot, Cat, O) :- entete_avec(L, Mot, Mot, Cat, O).
% Lemme : celui de l'analyse, quand il diffère de la forme (« sitting », lemme « sit »)
entete_avec(L, Mot, LeMot, Cat, [libelle_exact('91A', L, T1, [p(1, propre, T1, Js1, [])]),
                                 libelle_exact('91A(CRANE)', L, T2, [p(1, propre, T2, Js2, [])])]) :-
    entete_de(L, H, Lem, K, Sep),
    atomic_list_concat([H, Mot], ' ', T1), atomic_list_concat([T1, Sep, K], T2),
    Js1 = [w(H, Lem, 'NOUN', root), w(Mot, LeMot, Cat, appos)],
    cle_apres(Js1, K, Js2).

% les catégories pleines dont un mot est un point ; NUM est plein (un sommet) mais n'est pas un point (§ 4.7, « Sommet sans point »)
categorie_point(C) :- member(C, ['NOUN', 'PROPN', 'VERB', 'ADJ']).
categorie_vide(C) :- member(C, ['DET', 'ADP', 'PRON', 'AUX', 'ADV', 'CCONJ', 'SCONJ', 'PART', 'INTJ', 'SYM', 'PUNCT', 'X']).

a_un_point(R, L, Mot) :- points(R, Ps), memberchk(point(_, '91A(CRANE)', L, _, _, Mot), Ps).

:- begin_tests(typage_mots_pleins).

% positif : un mot d'une catégorie pleine est un sommet (un point), même sans aucun sens
test(categorie_pleine_est_un_point, [forall(categorie_point(C))]) :-
    once(entete_avec(en, zorg, C, O)),
    ressource_avec(O, R),
    assertion(a_un_point(R, en, crane)),
    findall(C, a_un_point(R, en, zorg), Pts), assertion(Pts == [C]).

% NUM : un sommet, pas un point ; il ne reçoit ni n'entraîne d'exclusion. Sans sens (« zorg »), il ne change rien. Avec un sens
% partagé avec « grue » (« derrick »), la spécification ne dit pas sa catégorie c(u) : il peut casser crane-grue ou non, mais il
% n'ajoute rien à ce que « crane » transfère
test(num_n_est_pas_un_point, [forall(member(Mot, [zorg, derrick]))]) :-
    once(entete_avec(en, Mot, 'NUM', O)),
    ressource_avec(O, R),
    assertion(a_un_point(R, en, crane)),
    assertion(\+ a_un_point(R, en, Mot)),
    appariees(R, '91A(CRANE)', Ps),
    (   Mot == zorg -> Admis = [[bird-oiseau, crane-grue]] ; Admis = [[bird-oiseau, crane-grue], [bird-oiseau]] ),
    assertion(memberchk(Ps, Admis)),
    assertion(once(point(R, '91A(CRANE)', fr, grue, _))),
    exclus(R, '91A(CRANE)', fr, grue, Vs),
    ( memberchk(crane-grue, Ps) -> assertion(Vs == [110000099, bot]) ; assertion(Vs == []) ),
    invariants(R).

% négatif : une autre catégorie n'est pas un sommet, et ne casse rien, même avec un sens partagé
test(categorie_non_pleine_n_est_pas_un_point, [forall(categorie_vide(C))]) :-
    once(entete_avec(en, derrick, C, O)),
    ressource_avec(O, R),
    assertion(a_un_point(R, en, crane)),
    findall(C, a_un_point(R, en, derrick), Pts), assertion(Pts == []),
    appariees(R, '91A(CRANE)', Ps),
    assertion(C-Ps == C-[bird-oiseau, crane-grue]).

% témoin du négatif : le même mot en NOUN casse l'arête
test(le_meme_mot_nom_casse_l_arete) :-
    once(entete_avec(en, derrick, 'NOUN', O)),
    ressource_avec(O, R),
    appariees(R, '91A(CRANE)', Ps),
    assertion(Ps == [bird-oiseau]).

% un adjectif et un verbe portent des arêtes (C-trad vaut pour toute catégorie, § 4.5)
test(adjectifs_apparies) :-
    once(entete_avec(en, marine, 'ADJ', OE)), once(entete_avec(fr, marin, 'ADJ', OF)),
    append([[adj(300000002, marine), wolf_fr(300000002, marin)], OE, OF], O),
    ressource_avec(O, R),
    appariees(R, '91A(CRANE)', Ps),
    assertion(Ps == [bird-oiseau, crane-grue, marine-marin]).

test(verbes_apparies) :-
    once(entete_avec(en, sitting, sit, 'VERB', OE)), once(entete_avec(fr, percher, 'VERB', OF)),
    append([[wolf_fr(200000003, percher)], OE, OF], O),
    ressource_avec(O, R),
    appariees(R, '91A(CRANE)', Ps),
    assertion(Ps == [bird-oiseau, crane-grue, sit-percher]).

% cas limite : « other » / « autre » sont exclus, adjectif ou nom, même avec un sens commun
test(autre_adjectif_n_est_pas_un_sommet) :-
    once(entete_avec(en, other, 'ADJ', OE)), once(entete_avec(fr, autre, 'ADJ', OF)),
    append([[adj(300000001, other), wolf_fr(300000001, autre)], OE, OF], O),
    ressource_avec(O, R),
    assertion(\+ a_un_point(R, en, other)),
    assertion(\+ a_un_point(R, fr, autre)),
    appariees(R, '91A(CRANE)', Ps),
    assertion(Ps == [bird-oiseau, crane-grue]).

test(autre_nom_n_est_pas_un_sommet) :-
    once(entete_avec(en, other, 'NOUN', OE)),
    ressource_avec([sens_en(110000099, other, 'noun.artifact', artefact)|OE], R),
    assertion(\+ a_un_point(R, en, other)),
    appariees(R, '91A(CRANE)', Ps),
    assertion(Ps == [bird-oiseau, crane-grue]).

% génératif : plusieurs mots de catégories tirées au hasard : sont des points exactement ceux des catégories pleines hors NUM (graine
% fixée ou OEDIPAMAAS_GRAINE_TYPAGE)
test(points_egale_les_mots_pleins) :-
    graine(G), set_random(seed(G)), nombre_de_cas(30, N),
    findall(C, ( categorie_point(C) ; C = 'NUM' ; categorie_vide(C) ), Cats),
    forall(between(1, N, I),
           ( random_between(1, 4, NM),
             findall(W-C, ( between(1, NM, K), atom_concat(zorg, K, W), random_member(C, Cats) ), WCs),
             pairs_keys(WCs, Ws),
             atomic_list_concat([birds|Ws], ' ', T1), atomic_list_concat([T1, ': ', crane], T2),
             findall(w(W, W, C, appos), member(W-C, WCs), Js0),
             Js1 = [w(birds, bird, 'NOUN', root)|Js0], cle_apres(Js1, crane, Js2),
             ressource_avec([ libelle_exact('91A', en, T1, [p(1, propre, T1, Js1, [])]),
                              libelle_exact('91A(CRANE)', en, T2, [p(1, propre, T2, Js2, [])]) ], R),
             findall(W, ( member(W-C, WCs), categorie_point(C) ), Att0), sort([bird, crane|Att0], Att),
             points(R, Ps), findall(M, member(point(_, '91A(CRANE)', en, _, _, M), Ps), Ms0), sort(Ms0, Obt),
             (   Att == Obt -> true
             ;   format(user_error, "graine ~w tirage ~w : ~w : points attendus ~w obtenus ~w~n", [G, I, WCs, Att, Obt]),
                 fail ) )).

:- end_tests(typage_mots_pleins).
