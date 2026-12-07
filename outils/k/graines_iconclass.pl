:- encoding(utf8).
/*  Les graines du périmètre « Iconclass » de K (P1) : les lemmes (langue, catégorie, lemme) des libellés et des définitions de TOUTES les
    notations Iconclass de la base (docs/INSTALLATION.md). Définition reprise de l'étude de périmètre
    (/home/user/donnees/k/etude_perimetre_fr/ETUDE.md, § 2.2 ; graines_iconclass.pl de l'étude), sans autre règle :

        swipl outils/k/graines_iconclass.pl --base /home/user/donnees/base --sortie /home/user/donnees/k/iconclass_04/graines

    Sources, lues en flux (read_term, un terme à la fois), jamais chargées :
      libelles_lus.pl       partie(Notation, Langue, N, Genre, Texte, Facultatifs, [phrase([mot(I, Forme, Lemme, UPOS, ...)])]) : les lemmes UDPipe
                            des libellés, avec leur catégorie (NOUN -> n, VERB -> v, ADJ -> a ; AUX, PROPN, ADV, ... : hors compte) ;
      definitions_index.pl  definition(Notation, Langue, def(Type, Parties, ...)) : les mots d'une définition sont les mot(Lemme) et les nom([Mots])
                            (têtes en capitales, mises en minuscules) de Parties ; sens(Notation, Langue, Mot, Synsets, Drapeaux) : le mot d'une
                            définition avec les synsets de WordNet qu'il atteint (le premier chiffre de l'identifiant donne la catégorie : 1 n,
                            2 v, 3 a, 4 adverbe ; une liste vide : catégorie inconnue, notée `?`).
    Les adverbes (catégorie `r`) sont écartés : la catégorie `r` du noyau est la relation, non l'adverbe (importer_wordnet.pl). Seules les langues
    fr et en sont gardées ; les autres sont comptées. Une graine est indifférente à sa catégorie à l'extraction (un lemme graine retient tous ses sens).

    Sorties, dans le dossier de sortie (toutes déterministes : le même contenu donne les mêmes octets) :
      graines.pl         des termes `graine(Langue, Categorie, Lemme).`, un par ligne, triés et sans doublon (Categorie : n, v, a ou ?) ;
      decomptes.tsv      le nombre de lemmes distincts par origine (libelle, def_mot, def_nom, def_sens), langue et catégorie, et les totaux ;
      graines.pl.sha256  l'empreinte sha256 de graines.pl (celle que la configuration déclare : config(empreinte_declaree, d(Chemin, Sha))).
    Les sources et leurs empreintes sont dites au début de decomptes.tsv. Un ensemble attendu vide, un terme de source mal formé, ou une langue
    absente est une erreur levée (aucun repli).  */
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(readutil)).
:- use_module(library(crypto)).
:- use_module(library(filesex)).
:- use_module(library(error)).

:- initialization(main, main).

:- dynamic occ/4, hors_langue/2.     % occ(Origine, Langue, Categorie, Lemme) ; hors_langue(Origine, Langue)

main :-
    current_prolog_flag(argv, Argv),
    (   append(_, ['--base', Base|_], Argv), append(_, ['--sortie', Sortie|_], Argv), atom(Base), atom(Sortie)
    ->  true
    ;   format(user_error, 'usage : swipl graines_iconclass.pl --base BASE --sortie DOSSIER~n', []), halt(2)
    ),
    (   catch(graines(Base, Sortie), E, ( print_message(error, E), fail )) -> halt(0) ; halt(1) ).

%!  graines(+Base, +Sortie)
graines(Base, Sortie) :-
    retractall(occ(_, _, _, _)), retractall(hors_langue(_, _)),
    directory_file_path(Base, 'libelles_lus.pl', FL), directory_file_path(Base, 'definitions_index.pl', FD),
    forall(member(F, [FL, FD]), ( exists_file(F) -> true ; existence_error(file, F) )),
    lire(FL, libelles), lire(FD, definitions),
    make_directory_path(Sortie),
    ecrire_graines(Sortie, Sha, NG),
    ecrire_decomptes(Sortie, FL, FD, Sha, NG),
    format('graines : ~D, sha256 ~w~n', [NG, Sha]).

lire(Fichier, Mode) :-
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), boucle(S, Mode), close(S)).
boucle(S, Mode) :-
    read_term(S, T, [syntax_errors(error)]),
    (   T == end_of_file -> true
    ;   traiter(Mode, T), boucle(S, Mode)
    ).

% --- les libellés ---------------------------------------------------------------------------------------------------------
traiter(libelles, partie(_, L, _, _, _, _, Phrases)) :- !,
    forall(( member(phrase(Ms), Phrases), member(mot(_, _, Lem, Upos, _, _, _, _, _), Ms), cat_upos(Upos, C), atom(Lem) ),
           noter(libelle, L, C, Lem)).
% --- les définitions ------------------------------------------------------------------------------------------------------
traiter(definitions, definition(_, L, def(_, Parties, _, _, _))) :- !,
    forall(( sous_terme(mot(W), Parties), atomic(W) ), noter(def_mot, L, ?, W)),
    forall(( sous_terme(nom(Ws), Parties), member(W, Ws), atomic(W) ), ( downcase_atom(W, W1), noter(def_nom, L, ?, W1) )).
traiter(definitions, sens(_, L, W, Syns, _)) :- !,
    must_be(list, Syns),
    (   Syns == [] -> noter(def_sens, L, ?, W)
    ;   forall(( member(Id, Syns), cat_wn(Id, C) ), noter(def_sens, L, C, W)) ).
traiter(_, _).

cat_upos('NOUN', n). cat_upos('VERB', v). cat_upos('ADJ', a).
cat_wn(Id, C) :-
    integer(Id), P is Id // 100000000,
    (   P =:= 1 -> C = n ; P =:= 2 -> C = v ; P =:= 3 -> C = a ; P =:= 4 -> fail ; domain_error(categorie_de_synset, Id) ).

% une occurrence : les langues autres que fr et en sont comptées, jamais gardées ; une occurrence déjà vue n'est pas redite
noter(Or, L, C, W0) :-
    (   memberchk(L, [fr, en])
    ->  atomic_list_concat([W0], W),                % le lemme est un atome (un nombre, une chaîne : son texte)
        ( occ(Or, L, C, W) -> true ; assertz(occ(Or, L, C, W)) )
    ;   ( hors_langue(Or, L) -> true ; assertz(hors_langue(Or, L)) )
    ).

% les sous-termes mot(W) / nom(Ws) d'une liste de parties de définition (sans descendre dans mot/1 et nom/1 eux-mêmes)
sous_terme(T, X) :- nonvar(X), X = T.
sous_terme(T, X) :- is_list(X), !, member(Y, X), sous_terme(T, Y).
sous_terme(T, X) :- compound(X), \+ X = mot(_), \+ X = nom(_), X =.. [_|As], member(Y, As), sous_terme(T, Y).

% --- les sorties ----------------------------------------------------------------------------------------------------------
ecrire_graines(Sortie, Sha, NG) :-
    findall(graine(L, C, W), occ(_, L, C, W), G0), sort(G0, Gs),
    length(Gs, NG),
    (   NG > 0 -> true ; existence_error(graines, aucune) ),
    forall(member(L, [fr, en]), ( memberchk(graine(L, _, _), Gs) -> true ; existence_error(graines_de_la_langue, L) )),
    directory_file_path(Sortie, 'graines.pl', F), atom_concat(F, '.tmp', Tmp),
    setup_call_cleanup(open(Tmp, write, O, [encoding(utf8)]),
                       forall(member(G, Gs), format(O, '~q.~n', [G])),
                       close(O)),
    rename_file(Tmp, F),
    empreinte(F, Sha),
    atom_concat(F, '.sha256', FS),
    setup_call_cleanup(open(FS, write, OS, [encoding(utf8)]), format(OS, '~w~n', [Sha]), close(OS)).

ecrire_decomptes(Sortie, FL, FD, Sha, NG) :-
    directory_file_path(Sortie, 'decomptes.tsv', F),
    empreinte(FL, HL), empreinte(FD, HD),
    findall(Or-L-C, occ(Or, L, C, _), Ks0), sort(Ks0, Ks),
    setup_call_cleanup(open(F, write, O, [encoding(utf8)]),
        (   format(O, '# source\tlibelles_lus.pl\t~w~n# source\tdefinitions_index.pl\t~w~n', [HL, HD]),
            format(O, '# graines.pl\t~w\t~d graines (langue, categorie, lemme)~n', [Sha, NG]),
            format(O, 'origine\tlangue\tcategorie\tlemmes_distincts~n', []),
            forall(member(Or-L-C, Ks),
                   ( aggregate_all(count, occ(Or, L, C, _), N), format(O, '~w\t~w\t~w\t~d~n', [Or, L, C, N]) )),
            forall(member(L, [fr, en]),
                   ( findall(W, occ(_, L, _, W), Ws0), sort(Ws0, Ws), length(Ws, N), format(O, 'lemmes_toutes_origines\t~w\t*\t~d~n', [L, N]) )),
            findall(Or-L, hors_langue(Or, L), Hs0), sort(Hs0, Hs),
            forall(member(Or-L, Hs), format(O, 'hors_fr_en\t~w\t~w\t(langue ecartee)~n', [L, Or]))
        ),
        close(O)).

empreinte(Chemin, Hex) :-
    setup_call_cleanup(open(Chemin, read, S, [type(binary)]),
                       ( crypto_context_new(C0, [algorithm(sha256), encoding(octet)]), hacher(S, C0, C), crypto_context_hash(C, Hex) ),
                       close(S)).
hacher(S, C0, C) :-
    read_pending_codes(S, Cs, []),
    (   Cs == [] -> ( at_end_of_stream(S) -> C = C0 ; hacher(S, C0, C) )
    ;   crypto_data_context(Cs, C0, C1), hacher(S, C1, C)
    ).
