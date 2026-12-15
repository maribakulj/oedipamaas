/* feuilles.pl : feuilles d'annotation du pilote du banc de compilation (48 unités).

   Script déterministe. Il ne fait aucune annotation. Il sélectionne le pilote (une unité par cellule
   strate_tirage x langue, clé sha256 minimale), assemble les fiches à partir d'iconclass.pl, et écrit les feuilles
   A et B, la clé pilote (orchestrateur seul), le manifeste et les sommes de contrôle.

   Commande :
     swipl -q -g feuilles:main -t halt outils/banc_compilation/feuilles.pl -- \
         --echantillon=F --iconclass=F --sortie=DIR

   Mode lots (partition de développement, sans les 48 unités du pilote) :
     swipl -q -g feuilles:main -t halt outils/banc_compilation/feuilles.pl -- \
         --mode=lots --echantillon=F --iconclass=F --pilote=F --sortie=DIR

   Sans --mode, ou avec --mode=pilote, le comportement est celui du pilote.
*/

:- module(feuilles, [main/0]).
:- encoding(utf8).
:- use_module(library(http/json)).
:- use_module(library(crypto)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(filesex)).
:- use_module(library(main), [argv_options/3]).

:- dynamic anomalie/2.          % anomalie(Genre, Detail)

graine_pilote('20261217').
nb_attendu(48).
seuil_fratrie(100).
texte_notes("non disponibles dans la base").

/* ------------------------------------------------------------------------------------------------------------- */
/* Programme principal                                                                                            */

main :-
    current_prolog_flag(argv, Argv0),
    (   Argv0 = [P|R], \+ sub_atom(P, 0, _, _, '--') -> Argv = R ; Argv = Argv0 ),
    argv_options(Argv, _, Opts),
    (   memberchk(mode(M), Opts) -> true ; M = pilote ),
    (   M == pilote -> main_pilote(Opts)
    ;   M == lots -> main_lots(Opts)
    ;   throw(error(domain_error(mode, M), context(main/0, 'mode inconnu')))
    ).

main_pilote(Opts) :-
    obligatoire(Opts, echantillon, Ech),
    obligatoire(Opts, iconclass, Ic),
    obligatoire(Opts, sortie, Sortie),
    retractall(anomalie(_, _)),
    use_module(Ic, []),
    lire_tsv(Ech, Lignes),
    length(Lignes, NLignes),
    include(quota_strate, Lignes, Strate),
    length(Strate, NStrate),
    doublons(Strate),
    cellules(Strate, Cellules),
    length(Cellules, NCell),
    nb_attendu(NA),
    (   NCell =:= NA -> true
    ;   format(atom(D0), '~d cellules, attendu ~d', [NCell, NA]), anomalie_add(nombre_cellules, D0)
    ),
    findall(U, ( member(S-L, Cellules), choisir(Strate, S, L, U) ), Unites),
    length(Unites, NU),
    (   NU =:= NA -> true
    ;   format(atom(D1), '~d unites, attendu ~d', [NU, NA]), anomalie_add(nombre_unites, D1)
    ),
    maplist(fiche, Unites, Fiches),
    tailles_fratries(Fiches, Tailles),
    (   Tailles == [] -> MaxSoeurs = 0 ; max_list(Tailles, MaxSoeurs) ),
    seuil_fratrie(Seuil),
    forall(( member(json(Ps), Fiches), memberchk(soeurs=So, Ps), length(So, K), K > Seuil,
             memberchk(notation=N, Ps) ),
           ( format(atom(D2), '~w (~d soeurs)', [N, K]), anomalie_add(fratrie_grande, D2) )),
    ordonner('A', Fiches, FA),
    ordonner('B', Fiches, FB),
    preparer(Sortie),
    chemin(Sortie, 'feuille_A.json', CAj),
    chemin(Sortie, 'feuille_B.json', CBj),
    chemin(Sortie, 'feuille_A.md', CAm),
    chemin(Sortie, 'feuille_B.md', CBm),
    chemin(Sortie, 'cle_pilote.tsv', CCle),
    chemin(Sortie, 'MANIFESTE.json', CMan),
    chemin(Sortie, 'SHA256SUMS.txt', CSums),
    ecrire_json_liste(CAj, FA),
    ecrire_json_liste(CBj, FB),
    ecrire_md(CAm, FA),
    ecrire_md(CBm, FB),
    ecrire_cle(CCle, Unites),
    source_file(feuilles:main, Script),
    current_prolog_flag(os_argv, Os), atomic_list_concat(Os, ' ', Commande),
    info_fichier(Ech, InfoEch),
    info_fichier(Ic, InfoIc),
    info_fichier(Script, InfoScript),
    Sorties = ['feuille_A.json', 'feuille_B.json', 'feuille_A.md', 'feuille_B.md', 'cle_pilote.tsv'],
    maplist(info_sortie(Sortie), Sorties, InfoSorties),
    findall(Genre, anomalie(Genre, _), Genres0), sort(Genres0, Genres),
    findall(Genre=C, ( member(Genre, Genres), aggregate_all(count, anomalie(Genre, _), C) ), Comptes),
    findall(json([genre=Genre, detail=D]), anomalie(Genre, D), Anos),
    length(Anos, NAnos),
    Effectifs = json([lignes_echantillon=NLignes, lignes_quota_strate=NStrate, cellules=NCell,
                      unites=NU, unites_attendu=NA, fiches=NU, soeurs_max=MaxSoeurs,
                      anomalies_total=NAnos, anomalies_par_genre=json(Comptes)]),
    Manifeste = json([commande=Commande,
                      entrees=[InfoEch, InfoIc],
                      script=InfoScript,
                      sorties=InfoSorties,
                      effectifs=Effectifs,
                      anomalies=Anos]),
    ecrire_json_objet(CMan, Manifeste),
    ecrire_sums(CSums, ['feuille_A.json', 'feuille_B.json', 'feuille_A.md', 'feuille_B.md',
                        'cle_pilote.tsv', 'MANIFESTE.json'], Sortie),
    format('unites : ~d (attendu ~d)~n', [NU, NA]),
    format('cellules strate x langue : ~d~n', [NCell]),
    format('anomalies : ~d~n', [NAnos]),
    forall(member(Genre=C, Comptes), format('  ~w : ~d~n', [Genre, C])).

obligatoire(Opts, Cle, V) :-
    T =.. [Cle, V0],
    (   memberchk(T, Opts) -> V = V0
    ;   throw(error(existence_error(option, Cle), context(main/0, 'option manquante')))
    ).

preparer(Dir) :-
    (   exists_directory(Dir) -> true ; make_directory_path(Dir) ).

chemin(Dir, Nom, Chemin) :-
    atomic_list_concat([Dir, '/', Nom], Chemin).

anomalie_add(Genre, Detail) :-
    (   anomalie(Genre, Detail) -> true ; assertz(anomalie(Genre, Detail)) ).

/* ------------------------------------------------------------------------------------------------------------- */
/* Lecture de l'échantillon                                                                                       */

lire_tsv(Fichier, Lignes) :-
    read_file_to_string(Fichier, Texte, [encoding(utf8)]),
    split_string(Texte, "\n", "\r", Lignes0),
    exclude(==(""), Lignes0, Lignes1),
    Lignes1 = [Entete|Corps],
    split_string(Entete, "\t", "", Champs0),
    maplist(atom_string, Champs, Champs0),
    length(Champs, NC),
    maplist(ligne_tsv(NC, Champs), Corps, Lignes).

ligne_tsv(NC, Champs, Texte, Ligne) :-
    split_string(Texte, "\t", "", Vals0),
    (   length(Vals0, NC) -> true
    ;   throw(error(domain_error(nombre_de_champs, Texte), context(lire_tsv/2, _)))
    ),
    maplist(atom_string, Vals, Vals0),
    pairs_keys_values(Ligne, Champs, Vals).

get(K, Ligne, V) :- memberchk(K-V, Ligne).

quota_strate(Ligne) :- memberchk(quota-strate, Ligne).

doublons(Strate) :-
    findall(N-L, ( member(R, Strate), get(notation, R, N), get(langue, R, L) ), NL0),
    msort(NL0, NL),
    clumped(NL, Cl),
    forall(( member((N-L)-C, Cl), C > 1 ),
           ( format(atom(D), '~w ~w (~d lignes)', [N, L, C]), anomalie_add(doublon_echantillon, D) )).

/* ------------------------------------------------------------------------------------------------------------- */
/* Sélection du pilote                                                                                            */

cellules(Strate, Cellules) :-
    findall(S-L, ( member(R, Strate), get(strate_tirage, R, S), get(langue, R, L) ), C0),
    sort(C0, Cellules).

cle_pilote(N, L, K) :-
    graine_pilote(G),
    atomics_to_string([G, '-', N, '-', L], Texte),
    crypto_data_hash(Texte, K, [algorithm(sha256)]).

choisir(Strate, S, L, unite(N, L, S)) :-
    findall(K-N0, ( member(R, Strate), get(strate_tirage, R, S), get(langue, R, L),
                    get(notation, R, N0), cle_pilote(N0, L, K) ),
            Ks0),
    keysort(Ks0, [_-N|_]).

/* ------------------------------------------------------------------------------------------------------------- */
/* Identifiants et ordre des feuilles                                                                             */

id_unite(N, L, Id) :-
    atomics_to_string(['pilote-', N, '-', L], Texte),
    crypto_data_hash(Texte, H, [algorithm(sha256)]),
    sub_atom(H, 0, 8, _, Id0),
    atom_string(Id0, Id).

id_fiche(json(Ps), Id) :- memberchk(id=Id, Ps).

ordonner(Pref, Fiches, Ordre) :-
    findall(K-F, ( member(F, Fiches), id_fiche(F, Id),
                   atomics_to_string([Pref, '-', Id], Texte),
                   crypto_data_hash(Texte, K, [algorithm(sha256)]) ),
            Paires),
    keysort(Paires, Triees),
    pairs_values(Triees, Ordre).

/* ------------------------------------------------------------------------------------------------------------- */
/* Contenu des fiches                                                                                             */

autre_langue(en, fr).
autre_langue(fr, en).

% libelle_lang(+N, +L, -T) : libellé dans la langue L, texte ou null. Premier libellé dans l'ordre du fichier.
libelle_lang(N, L, T) :-
    findall(X, iconclass:libelle(N, L, X), Xs0),
    list_to_set(Xs0, Xs),
    (   Xs = [X1|Autres]
    ->  atom_string(X1, T),
        (   Autres == []
        ->  true
        ;   format(atom(D), '~w ~w', [N, L]), anomalie_add(libelle_multiple, D)
        )
    ;   T = null,
        format(atom(D), '~w ~w', [N, L]), anomalie_add(libelle_absent, D)
    ).

% relation(+N, -Obj) : {notation, en, fr}
relation(N, json([notation=NS, en=En, fr=Fr])) :-
    atom_string(N, NS),
    libelle_lang(N, en, En),
    libelle_lang(N, fr, Fr).

% uniques(+Paires R-S triées, -Uniques) : une paire par S, la première (plus petit rang)
uniques(Paires, Uniques) :- uniques_(Paires, [], Uniques).
uniques_([], _, []).
uniques_([_-S|T], Vus, Us) :- memberchk(S, Vus), !, uniques_(T, Vus, Us).
uniques_([R-S|T], Vus, [R-S|Us]) :- uniques_(T, [S|Vus], Us).

rang_relation(_-S, Obj) :- relation(S, Obj).

parents(N, Ps) :-
    findall(P, iconclass:enfant(P, N, _), P0),
    sort(P0, Ps).

soeurs(N, Parents, So) :-
    findall(R-S, ( member(P, Parents), iconclass:enfant(P, S, R), S \== N ), Pr0),
    sort(Pr0, Pr1),
    uniques(Pr1, Pr),
    maplist(rang_relation, Pr, So).

enfants(N, En) :-
    findall(R-C, iconclass:enfant(N, C, R), Pr0),
    sort(Pr0, Pr1),
    uniques(Pr1, Pr),
    maplist(rang_relation, Pr, En).

mots(N, L, Ms) :-
    findall(M, iconclass:mot_cle(N, L, M), M0),
    list_to_set(M0, M1),
    maplist(atom_string, M1, Ms).

tailles_fratries(Fiches, Tailles) :-
    findall(K, ( member(json(Ps), Fiches), memberchk(soeurs=So, Ps), length(So, K) ), Tailles).

fiche(unite(N, L, _), F) :-
    id_unite(N, L, Id),
    fiche_corps(N, L, Id, F).

% fiche_corps(+N, +L, +Id, -json(Ps)) : contenu d'une fiche, commun aux modes pilote et lots
fiche_corps(N, L, Id, json(Ps)) :-
    atom_string(N, NS),
    autre_langue(L, A),
    libelle_lang(N, L, T),
    libelle_lang(N, A, TA),
    parents(N, Parents),
    maplist(relation, Parents, Pa),
    soeurs(N, Parents, So),
    enfants(N, En),
    mots(N, en, ME),
    mots(N, fr, MF),
    texte_notes(Notes),
    Ps = [id=Id, notation=NS, langue=L, libelle=T, libelle_autre_langue=TA,
          parent=Pa, soeurs=So, enfants=En,
          mots_cles=json([en=ME, fr=MF]), notes=Notes].

/* ------------------------------------------------------------------------------------------------------------- */
/* Mode lots : partition de développement                                                                         */

taille_lot(100).
nb_pilote_attendu(48).

main_lots(Opts) :-
    obligatoire(Opts, echantillon, Ech),
    obligatoire(Opts, iconclass, Ic),
    obligatoire(Opts, pilote, Cle),
    obligatoire(Opts, sortie, Sortie),
    retractall(anomalie(_, _)),
    use_module(Ic, []),
    lire_tsv(Ech, Lignes),
    length(Lignes, NLignes),
    dedoublonner(Lignes, Uniques),
    length(Uniques, NDedup),
    % clé pilote : 48 unités, identifiants recalculés
    lire_tsv(Cle, LignesP),
    findall(N-L-Id, ( member(R, LignesP), get(id, R, Id0), get(notation, R, N), get(langue, R, L),
                      atom_string(Id0, Id) ), Pilote),
    length(Pilote, NP),
    nb_pilote_attendu(NPA),
    (   NP =:= NPA -> true
    ;   throw(error(domain_error(nombre_pilote, NP), context(main_lots/1, 'clé pilote inattendue')))
    ),
    forall(member(N-L-Id, Pilote),
           ( id_unite(N, L, Id) -> true
           ; throw(error(domain_error(id_pilote, N-L-Id), context(main_lots/1, 'identifiant pilote différent')))
           )),
    findall(N-L, member(N-L-_, Pilote), PPaires),
    partition(hors_pilote(PPaires), Uniques, Dev, Retirees),
    length(Retirees, NR),
    (   NR =:= NPA -> true
    ;   throw(error(domain_error(retirees_pilote, NR), context(main_lots/1, 'unités du pilote non trouvées')))
    ),
    length(Dev, NDev),
    (   NDev =:= NDedup - NPA -> true
    ;   throw(error(domain_error(unites_developpement, NDev), context(main_lots/1, _)))
    ),
    % collisions d'identifiants : entre unités de développement et avec le pilote
    findall(Id, ( member(u(N, L, _, _), Dev), id_dev(N, L, Id) ), IdsD),
    findall(Id, member(_-_-Id, Pilote), IdsP),
    append(IdsD, IdsP, IdsT),
    msort(IdsT, IdsS),
    clumped(IdsS, ClIds),
    aggregate_all(count, ( member(_-C, ClIds), C > 1 ), NColl),
    (   NColl =:= 0 -> true
    ;   throw(error(domain_error(collision_identifiant, NColl), context(main_lots/1, _)))
    ),
    % ordre des lots : sha256("lot-" + id), découpage en blocs de taille_lot, le dernier prend le reste
    findall(K-u(N, L, S, Q, Id),
            ( member(u(N, L, S, Q), Dev), id_dev(N, L, Id),
              atomics_to_string(['lot-', Id], T), crypto_data_hash(T, K, [algorithm(sha256)]) ),
            P2),
    keysort(P2, P3),
    pairs_values(P3, Ordre),
    taille_lot(TL),
    decouper(Ordre, TL, Lots),
    length(Lots, NLots),
    % fiches : une seule fois par unité
    findall(Id-F, ( member(u(N, L, _, _, Id), Ordre), fiche_corps(N, L, Id, F) ), Carte),
    seuil_fratrie(Seuil),
    findall(K1, ( member(_-json(Ps), Carte), memberchk(soeurs=So, Ps), length(So, K1) ), Tailles),
    (   Tailles == [] -> MaxSoeurs = 0 ; max_list(Tailles, MaxSoeurs) ),
    forall(( member(_-json(Ps), Carte), memberchk(soeurs=So, Ps), length(So, K2), K2 > Seuil,
             memberchk(notation=N, Ps) ),
           ( format(atom(D2), '~w (~d soeurs)', [N, K2]), anomalie_add(fratrie_grande, D2) )),
    % écriture refusée si le dossier cible contient déjà des fichiers
    (   exists_directory(Sortie), directory_files(Sortie, Fs0), exclude(pointe, Fs0, Fs), Fs \== []
    ->  throw(error(existence_error(dossier_vide, Sortie), context(main_lots/1, 'dossier cible non vide')))
    ;   true
    ),
    preparer(Sortie),
    findall(Info, ( nth1(I, Lots, Us), ecrire_lot(Sortie, I, Us, Carte, Info) ), InfosLots),
    % clé des lots
    findall(Id-(N-L-NN-S-Q),
            ( nth1(I, Lots, Us), format(atom(NN), '~`0t~d~2|', [I]), member(u(N, L, S, Q, Id), Us) ),
            CleP0),
    keysort(CleP0, CleP),
    chemin(Sortie, 'cle_lots.tsv', CCle),
    ecrire_cle_lots(CCle, CleP),
    % manifeste et sommes
    source_file(feuilles:main, Script),
    current_prolog_flag(os_argv, Os), atomic_list_concat(Os, ' ', Commande),
    info_fichier(Ech, InfoEch),
    info_fichier(Ic, InfoIc),
    info_fichier(Cle, InfoCle),
    info_fichier(Script, InfoScript),
    info_sortie(Sortie, 'cle_lots.tsv', InfoCleS),
    findall(Genre, anomalie(Genre, _), Genres0), sort(Genres0, Genres),
    findall(Genre=C3, ( member(Genre, Genres), aggregate_all(count, anomalie(Genre, _), C3) ), Comptes),
    findall(json([genre=Genre, detail=D]), anomalie(Genre, D), Anos),
    length(Anos, NAnos),
    Effectifs = json([lignes_echantillon=NLignes, unites_dedoublonnees=NDedup,
                      retirees_pilote=NR, unites_developpement=NDev,
                      lots=NLots, taille_lot=TL,
                      soeurs_max=MaxSoeurs, collisions_identifiant=NColl,
                      anomalies_total=NAnos, anomalies_par_genre=json(Comptes)]),
    Manifeste = json([commande=Commande,
                      entrees=[InfoEch, InfoIc, InfoCle],
                      script=InfoScript,
                      sorties=[InfoCleS],
                      effectifs=Effectifs,
                      lots=InfosLots,
                      anomalies=Anos]),
    chemin(Sortie, 'MANIFESTE.json', CMan),
    ecrire_json_objet(CMan, Manifeste),
    findall(Nom, ( nth1(I, Lots, _), format(atom(NN), '~`0t~d~2|', [I]),
                   member(Nom0, ['feuille_1.json', 'feuille_2.json', 'feuille_1.md', 'feuille_2.md']),
                   atomic_list_concat(['lot_', NN, '/', Nom0], Nom) ), NomsLots),
    append(NomsLots, ['cle_lots.tsv', 'MANIFESTE.json'], Noms),
    chemin(Sortie, 'SHA256SUMS.txt', CSums),
    ecrire_sums(CSums, Noms, Sortie),
    format('mode lots~n'),
    format('lignes echantillon : ~d ; unites dedoublonnees : ~d ; retirees pilote : ~d~n', [NLignes, NDedup, NR]),
    format('unites de developpement : ~d ; lots : ~d (taille ~d)~n', [NDev, NLots, TL]),
    format('anomalies : ~d~n', [NAnos]),
    forall(member(Genre=C4, Comptes), format('  ~w : ~d~n', [Genre, C4])).

pointe('.').
pointe('..').

hors_pilote(PPaires, u(N, L, _, _)) :- \+ memberchk(N-L, PPaires).

id_dev(N, L, Id) :-
    atomics_to_string(['dev-', N, '-', L], Texte),
    crypto_data_hash(Texte, H, [algorithm(sha256)]),
    sub_atom(H, 0, 8, _, Id0),
    atom_string(Id0, Id).

% dedoublonner(+Lignes, -Uniques) : u(N, L, S, Q) par (notation, langue), ordre du fichier conservé ; anomalie si
% doublon, erreur si les doublons diffèrent sur strate_tirage ou quota.
dedoublonner(Lignes, Uniques) :-
    findall((N-L)-(S-Q),
            ( member(R, Lignes), get(notation, R, N), get(langue, R, L),
              get(strate_tirage, R, S), get(quota, R, Q) ),
            P0),
    keysort(P0, P1),
    group_pairs_by_key(P1, G),
    forall(( member((N-L)-Vs, G), length(Vs, C), C > 1 ),
           ( format(atom(D), '~w ~w (~d lignes)', [N, L, C]), anomalie_add(doublon_echantillon, D) )),
    forall(member(_-Vs, G),
           ( sort(Vs, [_]) -> true
           ; throw(error(domain_error(doublon_incoherent, Vs), context(dedoublonner/2, _)))
           )),
    findall(u(N, L, S, Q), member((N-L)-[S-Q|_], G), Uniques).

% decouper(+Liste, +Taille, -Blocs) : blocs de Taille ; le dernier bloc prend le reste
decouper([], _, []) :- !.
decouper(Liste, T, [Bloc|Reste]) :-
    length(Liste, N),
    (   N > T
    ->  length(Bloc, T), append(Bloc, Suite, Liste), decouper(Suite, T, Reste)
    ;   Bloc = Liste, Reste = []
    ).

% ecrire_lot(+Dir, +I, +Unites, +Carte, -Info) : feuilles 1 et 2 du lot I
ecrire_lot(Dir, I, Us, Carte, json([lot=NN, unites=NU, feuilles=Hs])) :-
    format(atom(NN), '~`0t~d~2|', [I]),
    atomic_list_concat(['lot_', NN], Nom),
    chemin(Dir, Nom, DirLot),
    preparer(DirLot),
    findall(F, ( member(u(_, _, _, _, Id), Us), memberchk(Id-F, Carte) ), Fiches),
    ordonner('1', Fiches, F1),
    ordonner('2', Fiches, F2),
    chemin(DirLot, 'feuille_1.json', C1j),
    chemin(DirLot, 'feuille_2.json', C2j),
    chemin(DirLot, 'feuille_1.md', C1m),
    chemin(DirLot, 'feuille_2.md', C2m),
    ecrire_json_liste(C1j, F1),
    ecrire_json_liste(C2j, F2),
    ecrire_md(C1m, F1),
    ecrire_md(C2m, F2),
    length(Us, NU),
    maplist(info_lot(DirLot), ['feuille_1.json', 'feuille_2.json', 'feuille_1.md', 'feuille_2.md'], Hs).

info_lot(Dir, Nom, json([fichier=Nom, sha256=H])) :-
    chemin(Dir, Nom, Chem),
    crypto_file_hash(Chem, H, [algorithm(sha256), encoding(octet)]).

ecrire_cle_lots(Fichier, CleP) :-
    open(Fichier, write, St, [encoding(utf8)]),
    format(St, "id\tnotation\tlangue\tlot\tstrate_tirage\tquota~n", []),
    forall(member(Id-(N-L-NN-S-Q), CleP), format(St, "~w\t~w\t~w\t~w\t~w\t~w~n", [Id, N, L, NN, S, Q])),
    close(St).

/* ------------------------------------------------------------------------------------------------------------- */
/* Écritures                                                                                                      */

ecrire_json_liste(Fichier, Fiches) :-
    open(Fichier, write, St, [encoding(utf8)]),
    json_write(St, Fiches, [width(0)]),
    nl(St),
    close(St).

ecrire_json_objet(Fichier, Obj) :-
    open(Fichier, write, St, [encoding(utf8)]),
    json_write(St, Obj, [width(0)]),
    nl(St),
    close(St).

ecrire_cle(Fichier, Unites) :-
    findall(Id-(N-L-S), ( member(unite(N, L, S), Unites), id_unite(N, L, Id) ), P0),
    keysort(P0, P1),
    open(Fichier, write, St, [encoding(utf8)]),
    format(St, "id\tnotation\tlangue\tstrate_tirage~n", []),
    forall(member(Id-(N-L-S), P1), format(St, "~w\t~w\t~w\t~w~n", [Id, N, L, S])),
    close(St).

ecrire_md(Fichier, Fiches) :-
    open(Fichier, write, St, [encoding(utf8)]),
    forall(member(json(Ps), Fiches), fiche_md(St, Ps)),
    close(St).

fiche_md(St, Ps) :-
    memberchk(id=Id, Ps), memberchk(notation=N, Ps), memberchk(langue=L, Ps),
    memberchk(libelle=T, Ps), memberchk(libelle_autre_langue=TA, Ps),
    memberchk(parent=Pa, Ps), memberchk(soeurs=So, Ps), memberchk(enfants=En, Ps),
    memberchk(mots_cles=json(MK), Ps), memberchk(en=ME, MK), memberchk(fr=MF, MK),
    memberchk(notes=Notes, Ps),
    autre_langue(L, A),
    format(St, "### ~w — ~w (~w)~n~n", [Id, N, L]),
    txt(T, Tt), format(St, "- **Libellé (~w)** : ~w~n", [L, Tt]),
    txt(TA, Tta), format(St, "- **Libellé (~w)** : ~w~n", [A, Tta]),
    bloc_md(St, 'Parent(s)', Pa, rendu_rel),
    bloc_md(St, 'Sœurs', So, rendu_rel),
    bloc_md(St, 'Enfants', En, rendu_rel),
    bloc_md(St, 'Mots-clés (en)', ME, rendu_mot),
    bloc_md(St, 'Mots-clés (fr)', MF, rendu_mot),
    format(St, "- **Notes** : ~w~n~n", [Notes]).

txt(null, "absent") :- !.
txt(X, X).

bloc_md(St, Titre, Items, Rendu) :-
    (   Items == []
    ->  format(St, "- **~w** : aucun~n", [Titre])
    ;   format(St, "- **~w** :~n", [Titre]),
        forall(member(I, Items), ( call(Rendu, I, Txt), format(St, "  - ~w~n", [Txt]) ))
    ).

rendu_rel(json(Q), Txt) :-
    memberchk(notation=N, Q), memberchk(en=E, Q), memberchk(fr=F, Q),
    txt(E, Et), txt(F, Ft),
    format(atom(Txt), '~w — en : ~w ; fr : ~w', [N, Et, Ft]).

rendu_mot(M, M).

ecrire_sums(Fichier, Noms, Dir) :-
    open(Fichier, write, St, [encoding(utf8)]),
    forall(member(Nom, Noms),
           ( chemin(Dir, Nom, Chem), crypto_file_hash(Chem, H, [algorithm(sha256), encoding(octet)]),
             format(St, "~w  ~w~n", [H, Nom]) )),
    close(St).

/* ------------------------------------------------------------------------------------------------------------- */
/* Empreintes                                                                                                     */

info_fichier(Chemin, json([chemin=Chemin, octets=Taille, sha256=H])) :-
    size_file(Chemin, Taille),
    crypto_file_hash(Chemin, H, [algorithm(sha256), encoding(octet)]).

info_sortie(Dir, Nom, json([fichier=Nom, sha256=H])) :-
    chemin(Dir, Nom, Chem),
    crypto_file_hash(Chem, H, [algorithm(sha256), encoding(octet)]).
