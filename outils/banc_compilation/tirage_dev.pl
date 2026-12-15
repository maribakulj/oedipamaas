:- encoding(utf8).
/*  Tirage de l'échantillon de développement du banc de compilation (vague 0) et programme principal de la vague.
    Spécification : SPEC_V0.md § 5 et § 6 (dossier d'étude compilation_A_1412/banc), PROTOCOLE_BANC.md § 3 et 6.

    Ce module est le SEUL à lire le statut de compilation, comme strate secondaire (il lit l'index donné en paramètre).
    Le détecteur de strates (strates.pl) et la partition (partition.pl) ne le lisent pas.

    PRÉDICATS TESTABLES SANS LA BASE
        raison_propre_primaire(+Raisons, -R)
            R : la première raison de la liste qui n'est ni divergence_des_langues ni collision_de_soeurs(_) (les raisons de
            voisinage, docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md § 6.3), avec ses arguments ; `aucune` s'il n'y en a
            pas (liste vide, ou voisinage seul).
        raisons_voisinage(+Raisons, -Voisinage)
            La sous-liste des raisons de voisinage, dans l'ordre.
        tirer(+Unites, +Quotas, +Graine, -Echantillon)
        tirer(+Unites, +Quotas, +Graine, -Echantillon, -Details)
            Unites : liste de unite(Notation, Langue, StrateTirage, Statut, RaisonPrimaire, RaisonsVoisinage) de la
            partition de DÉVELOPPEMENT (l'appelant filtre : la partition scellée n'est jamais tirée). RaisonPrimaire est
            le résultat de raison_propre_primaire/2 (un terme, ou `aucune`), RaisonsVoisinage la liste de raisons_voisinage/2.
            Quotas : quotas(Compilee, NonCompilee, F11), soit quotas(20, 10, 30) à la spécification ; une liste de paires
            compilee-20, non_compilee-10, f11-30 est aussi acceptée.
            Echantillon : la sous-liste des Unites tirées (les mêmes termes unite/6), triée par (strate de tirage, langue,
            h de tirage). Deterministic : mêmes entrées, même sortie.
            Details = details(Etiquettes, Cellules, F11) :
                Etiquettes : liste de etiquette(Notation, Langue, Quota), Quota = strate ou f11, dans l'ordre de l'échantillon ;
                Cellules   : liste de cellule(Strate, Langue, NCompilee, NNon, TiresCompilee, TiresNon, ManqueCompilee, ManqueNon) ;
                F11        : liste de f11(Langue, Pool, DejaTires, Ajoutes, Manque), pour en puis fr.
    Méthode (spécification § 5) : dans chaque cellule (strate de tirage x langue) de la partition de développement,
        - 20 unités `compilee` ;
        - 10 unités non `compilee`, réparties au prorata de la raison propre primaire (nom de la raison, `aucune` comptant
          comme une classe : voisinage seul) par la méthode du plus fort reste (parts entières, restes décroissants, égalité
          à l'ordre des noms) ; une classe ne donne jamais plus d'unités qu'elle n'en a ;
        - s'il y a moins d'unités que le quota, on les prend toutes et le manque est publié ;
        - tri dans la classe par h(graine_tirage, Notation-Langue) (partition:h/3), égalités par Notation-Langue.
    Quota croisé F-11 : par langue, 30 unités parmi les lignes `partielle` dont toutes les raisons sont de voisinage (raison
    propre primaire `aucune`), toutes strates confondues ; les unités déjà tirées par
    les quotas de strate comptent ; le complément est tiré dans le reste du lot, par le même tri.
    La strate S0 (résiduel) est une cellule comme les autres.

    PROGRAMME PRINCIPAL (vague 0 complète) :
        swipl -q -g tirage_dev:main -t halt outils/banc_compilation/tirage_dev.pl -- \
              --base=DOSSIER --index=FICHIER [--sortie=DOSSIER] [--note=TEXTE]
        DOSSIER contient iconclass.pl et libelles_lus.pl ; FICHIER est l'index des compilations (celui du code de main).
        --sortie : /home/user/donnees/banc_compilation par défaut. Voir LISEZMOI.md.  */
:- module(tirage_dev, [raison_propre_primaire/2, raisons_voisinage/2, tirer/4, tirer/5, main/0]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(assoc)).
:- use_module(library(readutil)).
:- use_module(library(crypto)).
:- use_module(library(filesex)).
:- use_module(library(process)).
:- use_module(library(main), [argv_options/3]).
:- use_module(library(solution_sequences)).
:- use_module(strates, []).
:- use_module(partition, []).

graine_tirage(20261216).

/* ------------------------------------------------------------------------------------------------------------- */
/* Raisons                                                                                                         */

nom_raison(R, Nom) :- ( compound(R) -> functor(R, Nom, _) ; Nom = R ).

est_voisinage(R) :- nom_raison(R, N), memberchk(N, [divergence_des_langues, collision_de_soeurs]).

raison_propre_primaire(Raisons, R) :-
    must_be(list, Raisons),
    (   member(R0, Raisons), \+ est_voisinage(R0) -> R = R0 ; R = aucune ).

raisons_voisinage(Raisons, Vs) :-
    must_be(list, Raisons),
    include(est_voisinage, Raisons, Vs).

/* ------------------------------------------------------------------------------------------------------------- */
/* Tirage                                                                                                          */

normaliser_quotas(quotas(C, N, F), C, N, F) :- !, maplist(must_be(nonneg), [C, N, F]).
normaliser_quotas(L, C, N, F) :-
    is_list(L), !,
    cle_quota(L, [compilee], C), cle_quota(L, [non_compilee, noncompilee, non_compilees], N),
    cle_quota(L, [f11, 'F11', 'f-11'], F).
normaliser_quotas(Q, _, _, _) :- throw(error(domain_error(quotas, Q), context(tirer/5, 'attendu : quotas(C, N, F11)'))).

cle_quota(L, Cles, V) :-
    (   member(K, Cles), ( memberchk(K-V0, L) ; memberchk(K=V0, L) ; T =.. [K, V0], memberchk(T, L) )
    ->  must_be(nonneg, V0), V = V0
    ;   throw(error(existence_error(quota, Cles), context(tirer/5, 'quota absent')))
    ).

tirer(Unites, Quotas, Graine, Ech) :- tirer(Unites, Quotas, Graine, Ech, _).

tirer(Unites, Quotas, Graine, Ech, details(Etiquettes, Cellules, F11)) :-
    must_be(list, Unites),
    normaliser_quotas(Quotas, QC, QN, QF),
    maplist(controler_unite, Unites),
    controler_doublons(Unites),
    maplist(avec_cle(Graine), Unites, Cles),                         % cle(H, N, L, Unite)
    cellules_de(Cles, Cellules0),
    maplist(tirer_cellule(QC, QN), Cellules0, Resultats),
    pairs_keys_values(Resultats, Cellules, Tires0),
    append(Tires0, Tires1),
    tirer_f11(Cles, Tires1, QF, F11, Ajouts),
    append(Tires1, Ajouts, Tout0),
    sort_cles(Tout0, Tout),
    findall(Unite, member(cle(_, _, _, Unite), Tout), Ech),
    findall(etiquette(N, L, Q),
            ( member(K, Tout), K = cle(_, N, L, _), ( memberchk(K, Ajouts) -> Q = f11 ; Q = strate ) ), Etiquettes).

controler_unite(U) :-
    (   U = unite(N, L, S, St, RP, RV) -> true
    ;   throw(error(type_error(unite, U), context(tirer/5, 'attendu : unite/6')))
    ),
    must_be(atom, N), must_be(oneof([en, fr]), L), must_be(atom, S), must_be(atom, St),
    must_be(nonvar, RP), must_be(list, RV).

controler_doublons(Unites) :-
    findall(N-L, member(unite(N, L, _, _, _, _), Unites), Ks), msort(Ks, Ms), sort(Ks, Ss),
    (   length(Ms, A), length(Ss, A) -> true
    ;   throw(error(domain_error(unites_distinctes, Unites), context(tirer/5, 'une unité apparaît deux fois')))
    ).

avec_cle(Graine, Unite, cle(H, N, L, Unite)) :-
    Unite = unite(N, L, _, _, _, _),
    format(atom(T), '~w-~w', [N, L]),
    partition:h(Graine, T, H).

%  tri par (H, N, L)
sort_cles(Cles, Tries) :-
    findall(k(S, L, H, N)-K, ( member(K, Cles), K = cle(H, N, L, unite(_, _, S0, _, _, _)), indice_strate(S0, S) ), Ps0),
    sort(1, @=<, Ps0, Ps), pairs_values(Ps, Tries).

indice_strate('S0', 0) :- !.
indice_strate(S, I) :- atom_concat('S', A, S), atom_number(A, I), !.
indice_strate(S, S).

cellules_de(Cles, Cellules) :-
    findall(S-L, member(cle(_, _, L, unite(_, _, S, _, _, _)), Cles), Ks0), sort(Ks0, Ks1),
    findall(I-(S-L), ( member(S-L, Ks1), indice_strate(S, I) ), Ps0), sort(1, @=<, Ps0, Ps),
    pairs_values(Ps, Ks),
    findall(cellule(S, L, Cs), ( member(S-L, Ks),
                                 findall(K, ( member(K, Cles), K = cle(_, _, L, unite(_, _, S, _, _, _)) ), Cs0),
                                 sort_cles(Cs0, Cs) ), Cellules).

%  tirer_cellule(+QC, +QN, +Cellule, -Resultat) : Resultat = cellule(...)-Tires
tirer_cellule(QC, QN, cellule(S, L, Cs), Cellule-Tires) :-
    partition(est_compilee, Cs, Comp, Non),
    length(Comp, NC), length(Non, NN),
    prendre(QC, Comp, TiresC),
    classes(Non, Classes),
    allouer(QN, Classes, Parts),
    findall(K, ( member(classe(Nom, Ks), Classes), memberchk(Nom-Q, Parts), prendre(Q, Ks, Pris), member(K, Pris) ), TiresN0),
    sort_cles(TiresN0, TiresN),
    append(TiresC, TiresN, Tires),
    length(TiresC, TC), length(TiresN, TN),
    MC is QC - TC, MN is QN - TN,
    Cellule = cellule(S, L, NC, NN, TC, TN, MC, MN).

est_compilee(cle(_, _, _, unite(_, _, _, compilee, _, _))).

prendre(Q, L, Pris) :- length(L, Len), K is min(Q, Len), length(Pris, K), append(Pris, _, L).

%  classes(+Cles, -Classes) : Classes = [classe(NomRaison, ClesTriees)], triées par nom.
classes(Cles, Classes) :-
    findall(Nom-K, ( member(K, Cles), K = cle(_, _, _, unite(_, _, _, _, RP, _)), nom_raison(RP, Nom) ), Ps0),
    keysort(Ps0, Ps), group_pairs_by_key(Ps, Gs),
    findall(classe(Nom, Ks), ( member(Nom-Ks0, Gs), sort_cles(Ks0, Ks) ), Classes).

%  allouer(+Q, +Classes, -Parts) : plus fort reste. Si Q >= total, tout est pris.
allouer(Q, Classes, Parts) :-
    findall(Nom-N, ( member(classe(Nom, Ks), Classes), length(Ks, N) ), Ns),
    pairs_values(Ns, Vs), sum_list(Vs, T),
    (   T =< Q -> Parts = Ns
    ;   findall(R-Nom-B, ( member(Nom-N, Ns), B is (Q * N) // T, R is (Q * N) mod T ), Bs),
        findall(B, member(_-_-B, Bs), Base), sum_list(Base, SB), Reste is Q - SB,
        findall(NR-Nom, ( member(R-Nom-_, Bs), NR is -R ), Rs1), sort(0, @=<, Rs1, Rs),
        prendre(Reste, Rs, Hauts), pairs_values(Hauts, NomsPlus),
        findall(Nom-P, ( member(_-Nom-B, Bs), ( memberchk(Nom, NomsPlus) -> P is B + 1 ; P = B ) ), Parts)
    ).

%  F-11 : par langue, 30 unités à voisinage seul parmi les `partielle`.
tirer_f11(Cles, Tires, QF, F11, Ajouts) :-
    findall(f11(L, Pool, Deja, Aj, Manque)-Pris,
            (   member(L, [en, fr]),
                findall(K, ( member(K, Cles), K = cle(_, _, L, unite(_, _, _, partielle, aucune, _)) ), Pool0),
                sort_cles(Pool0, PoolT),
                include([K]>>memberchk(K, Tires), PoolT, DejaL),
                exclude([K]>>memberchk(K, Tires), PoolT, Reste),
                length(PoolT, Pool), length(DejaL, Deja),
                Besoin is max(0, QF - Deja),
                prendre(Besoin, Reste, Pris), length(Pris, Aj),
                Manque is max(0, QF - Deja - Aj)
            ), Rs),
    pairs_keys_values(Rs, F11, Ps), append(Ps, Ajouts).

/* ------------------------------------------------------------------------------------------------------------- */
/* Programme principal                                                                                             */

main :-
    current_prolog_flag(argv, Argv0),
    (   Argv0 = [P|R], \+ sub_atom(P, 0, _, _, '--') -> Argv = R ; Argv = Argv0 ),     % le premier élément peut être le nom du programme
    argv_options(Argv, _, Opts),
    obligatoire(Opts, base, Base),
    obligatoire(Opts, index, Index),
    (   memberchk(sortie(Sortie0), Opts) -> Sortie = Sortie0 ; Sortie = '/home/user/donnees/banc_compilation' ),
    (   memberchk(note(Note), Opts) -> true ; Note = '' ),
    vague0(Base, Index, Sortie, Note).

obligatoire(Opts, Cle, V) :-
    T =.. [Cle, V0],
    (   memberchk(T, Opts) -> V = V0
    ;   throw(error(existence_error(option, Cle), context(main/0, 'option --BASE/--INDEX obligatoire (voir LISEZMOI.md)')))
    ).

vague0(Base, Index, Sortie, Note) :-
    must_be(atom, Base), must_be(atom, Index), must_be(atom, Sortie),
    forall(member(F, [Index]), ( exists_file(F) -> true ; throw(error(existence_error(file, F), _)) )),
    log("chargement de la base (~w)", [Base]),
    strates:charger_donnees(Base),
    population(Unites, Exclus, SansLecture),
    length(Unites, NPop0), log("population : ~d unités", [NPop0]),
    calculer(Unites, Records),
    groupes_partitions(Records, Groupes),
    controler_partition(Records),
    log("lecture de l'index (~w)", [Index]),
    lire_index(Index, Lignes, StatIndex),
    unites_de_tirage(Records, Lignes, UnitesTirage, SansLigne),
    graine_tirage(GT),
    tirer(UnitesTirage, quotas(20, 10, 30), GT, Ech, Details),
    atomic_list_concat([Sortie, '/strates'], DirS), atomic_list_concat([Sortie, '/partition'], DirP),
    atomic_list_concat([Sortie, '/developpement'], DirD),
    forall(member(D, [DirS, DirP, DirD]), make_directory_path(D)),
    atomic_list_concat([DirS, '/strates.tsv'], FS),
    atomic_list_concat([DirP, '/groupes.tsv'], FP),
    atomic_list_concat([DirD, '/echantillon.tsv'], FE),
    atomic_list_concat([DirD, '/MANIFESTE.json'], FM),
    ecrire_strates(FS, Records),
    ecrire_groupes(FP, Groupes),
    ecrire_echantillon(FE, Ech, Details, Records, Lignes),
    manifeste(FM, Base, Index, Note, Unites, Exclus, SansLecture, Records, Groupes, StatIndex, Lignes, SansLigne, UnitesTirage, Ech, Details),
    ecrire_sommes(Sortie, ['strates/strates.tsv', 'partition/groupes.tsv', 'developpement/echantillon.tsv',
                           'developpement/MANIFESTE.json']),
    log("terminé : ~w", [Sortie]).

log(Fmt, Args) :- format(user_error, Fmt, Args), nl(user_error).

/* ---------- population ---------- */

%  population(-Unites, -Exclus, -SansLecture) : Unites = [N-L] triées ; Exclus = [Motif-L-Compte] ; SansLecture : les unités
%  qui ont un libellé mais aucune lecture dans libelles_lus.pl. Elles sont EXCLUES et publiées (motif sans_lecture, avec la
%  liste au manifeste) : la lecture est une entrée du détecteur, et la compilation n'a pas pu les traiter non plus.
population(Unites, Exclus, SansLecture) :-
    findall(N-L, strates:libelle_brut(N, L, _), Ps0), sort(Ps0, Ps),
    (   Ps == [] -> throw(error(existence_error(population, vide), context(population/3, 'aucun libellé en/fr dans la base'))) ; true ),
    findall(N-L, ( member(N-L, Ps), \+ strates:exclusion(N, _), once(strates:lecture(N, L, _)) ), Unites),
    findall(N-L, ( member(N-L, Ps), \+ strates:exclusion(N, _), \+ strates:lecture(N, L, _) ), SansLecture),
    findall(M-L, ( member(N-L, Ps), strates:exclusion(N, M) ), Ex0),
    findall(sans_lecture-L, member(_-L, SansLecture), Ex1),
    append(Ex0, Ex1, Ex2), msort(Ex2, Ex3), clumped(Ex3, Cl),
    findall(M-L-C, member((M-L)-C, Cl), Exclus).

/* ---------- strates, partition ---------- */

%  Records : liste de u(N, L, StrateTirage, Strates, Famille, Groupe, Partition).
calculer(Unites, Records) :-
    partition:graine_partition(GP),
    findall(N, member(N-_, Unites), Ns0), sort(Ns0, Ns),
    findall(N-(G-P), ( member(N, Ns), partition:groupe(N, G), partition:partition_groupe(GP, G, P) ), Gs),
    list_to_assoc(Gs, GA),
    length(Unites, NU0), log("détection des strates (~d unités)", [NU0]),
    findall(u(N, L, T, S, F, G, P),
            ( member(N-L, Unites),
              strates:strates_libelle(N, L, S, T), strates:famille(N, F), get_assoc(N, GA, G-P) ), Records).

groupes_partitions(Records, Groupes) :-
    findall(G-(P-N-L), member(u(N, L, _, _, _, G, P), Records), Ps0), msort(Ps0, Ps), group_pairs_by_key(Ps, Gs),
    findall(g(G, P, NN, NU),
            ( member(G-Ms, Gs), findall(P0, member(P0-_-_, Ms), P0s), sort(P0s, [P]),
              findall(N, member(_-N-_, Ms), Ns0), sort(Ns0, Ns), length(Ns, NN), length(Ms, NU) ), Groupes).

%  Contrôle : un groupe sur une seule partition ; les deux langues d'une notation ensemble ; et, indépendamment de groupe/2,
%  tous les enfants d'un même parent (notations de la population) sur la même partition.
controler_partition(Records) :-
    findall(G-P, member(u(_, _, _, _, _, G, P), Records), GP0), sort(GP0, GP),
    pairs_keys(GP, Gk), sort(Gk, Gu),
    (   length(GP, A), length(Gu, A) -> true
    ;   throw(error(domain_error(groupe_sur_une_partition, GP), context(controler_partition/1, 'un groupe est sur deux partitions')))
    ),
    findall(N-P, member(u(N, _, _, _, _, _, P), Records), NP0), sort(NP0, NP), pairs_keys(NP, Nk), sort(Nk, Nu),
    (   length(NP, B), length(Nu, B) -> true
    ;   throw(error(domain_error(langues_ensemble, NP), context(controler_partition/1, 'deux langues sur deux partitions')))
    ),
    findall(N-P, member(u(N, _, _, _, _, _, P), Records), NP1), sort(NP1, NP2), list_to_assoc(NP2, PA),
    findall(Pa-P, ( strates:parent(N, Pa), get_assoc(N, PA, P) ), Ep0), sort(Ep0, Ep), pairs_keys(Ep, Pak), sort(Pak, Pau),
    (   length(Ep, C), length(Pau, C) -> true
    ;   throw(error(domain_error(fratrie_sur_une_partition, Ep), context(controler_partition/1, 'une fratrie est sur deux partitions')))
    ),
    length(Pau, NPar), length(GP, NG),
    log("contrôle de partition : ~d groupes, ~d parents, aucune fratrie répartie", [NG, NPar]).

/* ---------- index (statut) ---------- */

%  lire_index(+Fichier, -Lignes, -Stat) : Lignes = assoc (N-L) -> ligne(Statut, Raisons) ; Stat = index(Lues, Doublons).
lire_index(Fichier, Assoc, index(Lues, Doublons)) :-
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), lire_lignes(S, [], Ls), close(S)),
    length(Ls, Lues),
    msort(Ls, Ms),
    findall(K, ( append(_, [K-V1, K-V2|_], Ms), V1 \== V2 ), Contra),
    (   Contra == [] -> true
    ;   sort(Contra, Cs), throw(error(domain_error(index_sans_doublon_contradictoire, Cs), context(lire_index/3, 'deux lignes différentes pour une unité')))
    ),
    sort(Ls, Us), length(Us, NU), Doublons is Lues - NU,
    list_to_assoc(Us, Assoc).

lire_lignes(S, Acc, Ls) :-
    read_term(S, T, []),
    (   T == end_of_file -> reverse(Acc, Ls)
    ;   T = requete_compilee(N, L, _, _, _, St, Rs, _) -> lire_lignes(S, [(N-L)-ligne(St, Rs)|Acc], Ls)
    ;   T = (:- _) -> lire_lignes(S, Acc, Ls)
    ;   throw(error(domain_error(index_requete_compilee_8, T), context(lire_index/3, 'terme inattendu dans l''index')))
    ).

%  unites_de_tirage(+Records, +Lignes, -Unites, -SansLigne) : unités de la partition de développement avec leur ligne d'index.
%  Les unités sans ligne (gabarits mis à part, déjà exclus de la population) sont comptées, non tirées.
unites_de_tirage(Records, Lignes, Unites, SansLigne) :-
    findall(U-Sans,
            (   member(u(N, L, S, _, _, _, developpement), Records),
                (   get_assoc(N-L, Lignes, ligne(St, Rs))
                ->  raison_propre_primaire(Rs, RP), raisons_voisinage(Rs, RV), U = unite(N, L, S, St, RP, RV), Sans = non
                ;   U = aucune, Sans = oui(N-L)
                )
            ), Ps),
    findall(U, ( member(U-non, Ps) ), Unites),
    findall(X, member(_-oui(X), Ps), SansLigne).

/* ---------- écriture ---------- */

champ(X, A) :-
    format(atom(A), '~w', [X]),
    (   ( sub_atom(A, _, _, _, '\t') ; sub_atom(A, _, _, _, '\n') )
    ->  throw(error(domain_error(champ_tsv, A), context(champ/2, 'tabulation ou saut de ligne dans un champ')))
    ;   true
    ).

ligne_tsv(S, Champs) :-
    maplist(champ, Champs, As), atomic_list_concat(As, '\t', L), format(S, '~w~n', [L]).

ecrire_fichier(F, Corps) :-
    setup_call_cleanup(open(F, write, S, [encoding(utf8), newline(posix)]), call(Corps, S), close(S)).

ecrire_strates(F, Records) :-
    ecrire_fichier(F, [S]>>( ligne_tsv(S, [notation, langue, strate_tirage, strates, famille]),
                             forall(member(u(N, L, T, Ss, Fa, _, _), Records),
                                    ( atomic_list_concat(Ss, ',', SL0), ( Ss == [] -> SL = '-' ; SL = SL0 ),
                                      ligne_tsv(S, [N, L, T, SL, Fa]) )) )).

ecrire_groupes(F, Groupes) :-
    ecrire_fichier(F, [S]>>( ligne_tsv(S, [groupe, partition, notations, unites]),
                             forall(member(g(G, P, NN, NU), Groupes), ligne_tsv(S, [G, P, NN, NU])) )).

%  echantillon.tsv : notation, langue, strate_tirage, strates, famille, partition, statut, raison_propre_primaire,
%  raisons_voisinage (noms, séparés par « , »), quota (strate ou F11).
ecrire_echantillon(F, Ech, details(Et, _, _), Records, Lignes) :-
    findall(u(N, L)-R, ( member(R, Records), R = u(N, L, _, _, _, _, _) ), Rs), list_to_assoc(Rs, RA),
    ecrire_fichier(F, [S]>>( ligne_tsv(S, [notation, langue, strate_tirage, strates, famille, partition, statut,
                                           raison_propre_primaire, raisons_voisinage, quota]),
                             forall(( nth1(I, Ech, unite(N, L, T, St, RP, RV)), nth1(I, Et, etiquette(N, L, Q0)) ),
                                    (   get_assoc(u(N, L), RA, u(_, _, _, Ss, Fa, _, P)),
                                        get_assoc(N-L, Lignes, ligne(St, _)),
                                        atomic_list_concat(Ss, ',', SL0), ( Ss == [] -> SL = '-' ; SL = SL0 ),
                                        nom_raison(RP, NRP),
                                        findall(NV, ( member(V, RV), nom_raison(V, NV) ), NVs),
                                        ( NVs == [] -> VL = '-' ; atomic_list_concat(NVs, ',', VL) ),
                                        ( Q0 == f11 -> Q = 'F11' ; Q = strate ),
                                        ligne_tsv(S, [N, L, T, SL, Fa, P, St, NRP, VL, Q])
                                    )) )).

ecrire_sommes(Sortie, Fichiers) :-
    atomic_list_concat([Sortie, '/SHA256SUMS.txt'], F),
    ecrire_fichier(F, [S]>>( forall(member(R, Fichiers),
                                    ( atomic_list_concat([Sortie, '/', R], P), sha256_fichier(P, H),
                                      format(S, '~w  ~w~n', [H, R]) )) )).

sha256_fichier(F, H) :- crypto_file_hash(F, H, [algorithm(sha256), encoding(octet)]).

/* ---------- manifeste ---------- */

manifeste(F, Base, Index, Note, Unites, Exclus, SansLecture, Records, Groupes, index(Lues, Dbl), Lignes, SansLigne, UnitesTirage, Ech,
          details(_, Cellules, F11)) :-
    code_dir(Code),
    atomic_list_concat([Base, '/iconclass.pl'], Ic), atomic_list_concat([Base, '/libelles_lus.pl'], Ll),
    maplist(sha256_fichier, [Ic, Ll, Index], [HIc, HLl, HIx]),
    findall(Nom-H, ( member(Nom, ['strates.pl', 'partition.pl', 'tirage_dev.pl']),
                     atomic_list_concat([Code, '/', Nom], P), sha256_fichier(P, H) ), Hs),
    commit_code(Code, Commit, Modifie),
    current_prolog_flag(version_data, swi(Ma, Mi, Pa, _)), format(atom(Version), '~w.~w.~w', [Ma, Mi, Pa]),
    current_prolog_flag(os_argv, Os), atomic_list_concat(Os, ' ', Commande),
    partition:graine_partition(GP), graine_tirage(GT),
    findall(L, member(_-L, Unites), P0), msort(P0, P1), clumped(P1, PopL),
    length(Unites, NPop),
    effectifs_strates(Records, EffS),
    findall(P, member(u(_, _, _, _, _, _, P), Records), Parts), msort(Parts, Ps), clumped(Ps, PartsC),
    length(Groupes, NG), findall(G, member(g(G, developpement, _, _), Groupes), GD), length(GD, NGD),
    aggregate_all(count, member(u(_, _, _, _, _, _, developpement), Records), NUD),
    length(SansLigne, NSL),
    aggregate_all(count, ( member(u(N0, L0, _, _, _, _, _), Records), \+ get_assoc(N0-L0, Lignes, _) ), NPSL), length(UnitesTirage, NUT), length(Ech, NEch),
    findall(S, ( member(u(_, _, S, _, _, _, _), Records) ), Ts0), sort(Ts0, Ts),
    ordre_strates_complet(Tous),
    findall(S, ( member(S, Tous), \+ memberchk(S, Ts) ), JamaisTirage),
    findall(obj([strate-S, langue-L, strate_de_tirage-Np, dont_developpement-Nd, part_developpement-raw(Pc),
                 portent_la_strate-Nm]),
            ( member(S-L-Np-Nd-Nm, EffS), pourcent(Nd, Np, Pc) ), JEff),
    alertes(NPop, EffS, NUD, Alertes),
    findall(obj([strate-S, langue-L, compilee_disponibles-NC, non_compilee_disponibles-NN, compilee_tires-TC,
                 non_compilee_tires-TN, manque_compilee-MC, manque_non_compilee-MN]),
            member(cellule(S, L, NC, NN, TC, TN, MC, MN), Cellules), JCel),
    findall(obj([langue-L, pool_voisinage_seul-Pool, deja_tires_par_strate-Dj, ajoutes_f11-Aj, manque-Mq]),
            member(f11(L, Pool, Dj, Aj, Mq), F11), JF11),
    findall(obj([motif-M, langue-L, unites-C]), member(M-L-C, Exclus), JEx),
    findall(L, member(unite(_, L, _, _, _, _), Ech), TL0), msort(TL0, TL1), clumped(TL1, TL),
    pourcent(NUD, NPop, PcD),
    aggregate_all(count, ( member(cellule(_, _, _, _, _, _, MC1, _), Cellules), MC1 > 0 ), NCmq),
    aggregate_all(count, ( member(cellule(_, _, _, _, _, _, _, MN1), Cellules), MN1 > 0 ), NNmq),
    findall(obj([langue-L, unites-C]), member(L-C, PopL), JPop),
    findall(NL, ( member(N-L, SansLecture), format(atom(NL), '~w-~w', [N, L]) ), JSL),
    findall(obj([langue-L, tires-C]), member(L-C, TL), JTir),
    findall(obj([partition-Pn, unites-V]), member(Pn-V, PartsC), JPartObj),
    Racine = obj([
        specification-'SPEC_V0 (banc de compilation, vague 0)',
        commande-Commande,
        swi_prolog-Version,
        commit_code-Commit,
        code_modifie_depuis_le_commit-Modifie,
        graines-obj([partition-GP, tirage-GT]),
        entrees-obj([iconclass_pl-obj([chemin-Ic, sha256-HIc]), libelles_lus_pl-obj([chemin-Ll, sha256-HLl]),
                     index_requetes-obj([chemin-Index, sha256-HIx])]),
        note_entrees-Note,
        code-obj(Hs),
        population-obj([total-NPop, par_langue-JPop, exclus-JEx, unites_sans_lecture-JSL]),
        partition-obj([groupes-NG, groupes_developpement-NGD, unites_developpement-NUD, part_unites_developpement-raw(PcD),
                       unites_par_partition-JPartObj,
                       controle-'groupe sur une seule partition ; deux langues ensemble ; fratrie sur une seule partition : verifie sur les donnees, aucun ecart']),
        alertes-Alertes,
        strates_par_langue-JEff,
        strates_sans_unite_de_tirage-JamaisTirage,
        index-obj([lignes_lues-Lues, doublons_identiques-Dbl, unites_du_developpement_sans_ligne-NSL,
                   unites_de_la_population_sans_ligne-NPSL]),
        tirage-obj([unites_en_developpement_avec_ligne-NUT, tires-NEch, tires_par_langue-JTir,
                    cellules-JCel, cellules_avec_manque_compilee-NCmq, cellules_avec_manque_non_compilee-NNmq, f11-JF11])
    ]),
    ecrire_fichier(F, [S]>>( json_ecrire(S, Racine, 0), nl(S) )).

ordre_strates_complet(['S0'|L]) :- strates:ordre_strates(L).

%  alertes : S0 au-delà de 30 % de la population, part du développement hors de [20 % ; 30 %] (à remonter à l'orchestrateur).
alertes(NPop, EffS, NUD, Alertes) :-
    aggregate_all(sum(N), member('S0'-_-N-_-_, EffS), N0),
    findall(A, ( NPop > 0, ( 100 * N0 > 30 * NPop -> A = 's0_au_dela_de_30_pour_cent' ; fail ) ), A1),
    findall(A, ( NPop > 0, ( ( 100 * NUD < 20 * NPop ; 100 * NUD > 30 * NPop ) -> A = 'developpement_hors_de_20_30_pour_cent' ; fail ) ), A2),
    append(A1, A2, Alertes).

pourcent(_, 0, '0.0000') :- !.
pourcent(A, B, T) :- X is 100.0 * A / B, format(atom(T), '~4f', [X]).

%  effectifs_strates(+Records, -Eff) : Eff = [S-L-Np-Nd-Nm] pour toutes les strates (S0 à S23) et les deux langues, y compris
%  les cellules vides : Np unités de strate de tirage S, Nd dont en développement, Nm unités qui portent S (une unité porte
%  plusieurs strates).
effectifs_strates(Records, Eff) :-
    ordre_strates_complet(Tous),
    findall(S-L-Np-Nd-Nm,
            ( member(S, Tous), member(L, [en, fr]),
              aggregate_all(count, member(u(_, L, S, _, _, _, _), Records), Np),
              aggregate_all(count, member(u(_, L, S, _, _, _, developpement), Records), Nd),
              (   S == 'S0' -> Nm = Np
              ;   aggregate_all(count, ( member(u(_, L, _, Ss, _, _, _), Records), memberchk(S, Ss) ), Nm)
              ) ), Eff).

code_dir(Dir) :-
    source_file(tirage_dev:main, File), file_directory_name(File, Dir).

commit_code(Dir, Commit, Modifie) :-
    (   catch(git(Dir, ['rev-parse', 'HEAD'], C0), E, ( message_to_codes_(E, M), C0 = inconnu(M) ))
    ->  Commit = C0
    ;   Commit = 'inconnu (git rev-parse a échoué)'
    ),
    (   catch(git(Dir, ['status', '--porcelain', '--', '.'], St), _, fail)
    ->  ( St == '' -> Modifie = false ; Modifie = true )
    ;   Modifie = inconnu
    ).

message_to_codes_(E, M) :- term_to_atom(E, M).

git(Dir, Args, Sortie) :-
    process_create(path(git), ['-C', Dir|Args], [stdout(pipe(O)), stderr(null), process(Pid)]),
    read_string(O, _, S0), close(O),
    process_wait(Pid, exit(0)),
    split_string(S0, "", "\n ", [S1]), atom_string(Sortie, S1).

/* ---------- JSON minimal et déterministe ---------- */

json_ecrire(S, obj(Ps), Ind) :- !,
    (   Ps == [] -> format(S, '{}', [])
    ;   format(S, '{~n', []), Ind1 is Ind + 2,
        json_membres(S, Ps, Ind1), nl(S), indent(S, Ind), format(S, '}', [])
    ).
json_ecrire(S, L, Ind) :- is_list(L), !,
    (   L == [] -> format(S, '[]', [])
    ;   atomic_liste(L) -> format(S, '[', []), json_elements_plats(S, L), format(S, ']', [])
    ;   format(S, '[~n', []), Ind1 is Ind + 2, json_elements(S, L, Ind1), nl(S), indent(S, Ind), format(S, ']', [])
    ).
json_ecrire(S, raw(T), _) :- !, format(S, '~w', [T]).
json_ecrire(S, true, _) :- !, format(S, 'true', []).
json_ecrire(S, false, _) :- !, format(S, 'false', []).
json_ecrire(S, N, _) :- integer(N), !, format(S, '~d', [N]).
json_ecrire(S, A, _) :- ( atom(A) ; string(A) ), !, json_chaine(S, A).
json_ecrire(_, X, _) :- throw(error(type_error(json, X), context(json_ecrire/3, _))).

atomic_liste(L) :- forall(member(X, L), ( atom(X) ; string(X) ; integer(X) )).
json_elements_plats(S, [X]) :- !, json_ecrire(S, X, 0).
json_elements_plats(S, [X|Xs]) :- json_ecrire(S, X, 0), format(S, ', ', []), json_elements_plats(S, Xs).
json_elements(S, [X], Ind) :- !, indent(S, Ind), json_ecrire(S, X, Ind).
json_elements(S, [X|Xs], Ind) :- indent(S, Ind), json_ecrire(S, X, Ind), format(S, ',~n', []), json_elements(S, Xs, Ind).
json_membres(S, [K-V], Ind) :- !, indent(S, Ind), json_chaine(S, K), format(S, ': ', []), json_ecrire(S, V, Ind).
json_membres(S, [K-V|Ps], Ind) :- indent(S, Ind), json_chaine(S, K), format(S, ': ', []), json_ecrire(S, V, Ind),
    format(S, ',~n', []), json_membres(S, Ps, Ind).
indent(S, N) :- forall(between(1, N, _), put_char(S, ' ')).

json_chaine(S, A) :-
    text_codes_(A, Cs), put_char(S, '"'), forall(member(C, Cs), json_code(S, C)), put_char(S, '"').
text_codes_(A, Cs) :- text_to_string(A, Str), string_codes(Str, Cs).
json_code(S, 0'") :- !, write(S, '\\"').
json_code(S, 0'\\) :- !, write(S, '\\\\').
json_code(S, 0'\n) :- !, write(S, '\\n').
json_code(S, 0'\t) :- !, write(S, '\\t').
json_code(S, C) :- C < 32, !, format(S, '\\u~|~`0t~16r~4+', [C]).
json_code(S, C) :- put_char(S, C) -> true ; true.
