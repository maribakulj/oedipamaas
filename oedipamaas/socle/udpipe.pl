/*  L'analyseur syntaxique externe (cahier des charges, § 6.1) : UDPipe 1, binaire hors ligne, lancé par Prolog.

    analyser(+Texte, +Langue, -Phrases) : segmente, étiquette et analyse Texte (une chaîne) avec le modèle de la langue
    (fr, en), puis lit le CoNLL-U (conllu:conllu_phrases/2). Les positions des mots sont en caractères dans Texte.
    configuration(-Config) : le binaire, les modèles et leur empreinte, pour les versions de la sortie.

    Emplacements (dans l'ordre) : les drapeaux Prolog oedipamaas_udpipe et oedipamaas_modeles, sinon les variables
    d'environnement OEDIPAMAAS_UDPIPE (chemin du binaire) et OEDIPAMAAS_MODELES (dossier des modèles), sinon
    « udpipe » dans le PATH et le dossier courant. Le modèle de chaque langue est déclaré par modele/2.

    Le texte passe par un fichier temporaire (pas par un tube : un long texte bloquerait l'écriture tant que la sortie
    n'est pas lue).
*/
:- module(udpipe, [ analyser/3,        % +Texte, +Langue, -Phrases
                    analyser_lot/3,    % +Textes, +Langue, -ListeDePhrases (un seul appel pour tout le lot)
                    analyser_lot/4,    % +Textes, +Langue, +Options, -ListeDePhrases ; syntaxe(false) : sans arbre
                    configuration/1    % -Config
                  ]).
:- encoding(utf8).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(crypto)).
:- use_module(library(dicts)).
:- use_module(conllu).

% modèles UD 2.5 (UDPipe 1, LINDAT 11234/1-3131) ; licence CC BY-NC-SA 4.0 : voir DECISIONS.md (D7)
modele(fr, 'french-gsd-ud-2.5-191206.udpipe').
modele(en, 'english-ewt-ud-2.5-191206.udpipe').

reglage(Drapeau, Env, Defaut, Valeur) :-
    (   current_prolog_flag(Drapeau, V0) -> Valeur = V0
    ;   getenv(Env, V1) -> Valeur = V1
    ;   Valeur = Defaut
    ).

binaire(B) :-
    reglage(oedipamaas_udpipe, 'OEDIPAMAAS_UDPIPE', udpipe, B0),
    (   B0 == udpipe -> absolute_file_name(path(udpipe), B, [access(execute)]) ; B = B0 ).

chemin_modele(Langue, Chemin) :-
    (   modele(Langue, Nom) -> true ; domain_error(langue, Langue) ),
    reglage(oedipamaas_modeles, 'OEDIPAMAAS_MODELES', '.', Dossier),
    directory_file_path(Dossier, Nom, Chemin),
    (   exists_file(Chemin) -> true ; existence_error(modele_udpipe, Chemin) ).

analyser(Texte, Langue, Phrases) :- analyser(Texte, Langue, [], Phrases).

% syntaxe(false) : segmentation, catégories et lemmes seulement (têtes à 0, relations « _ ») ; pour les compilateurs
% qui n'ont besoin que des lemmes (sujets.pl)
% l'analyseur (D20) : UDPipe 1 par défaut ; Stanza avec OEDIPAMAAS_ANALYSEUR=stanza (par stanza_textes.py, même
% frontière CoNLL-U). Les compilateurs qui ne demandent que les lemmes (syntaxe(false)) restent sur UDPipe 1.
analyser(Texte, Langue, Options, Phrases) :-
    \+ memberchk(syntaxe(false), Options), getenv('OEDIPAMAAS_ANALYSEUR', stanza), !,
    module_property(udpipe, file(Ici)), file_directory_name(Ici, Dir),
    directory_file_path(Dir, 'stanza_textes.py', Script),
    setup_call_cleanup(
        ( tmp_file_stream(text, Entree, S0), tmp_file(conllu, Sortie) ),
        ( set_stream(S0, encoding(utf8)), write(S0, Texte), close(S0),
          process_create(path(python3), [Script, Langue, Entree, Sortie], [stderr(null), process(Pid)]),
          process_wait(Pid, Statut),
          (   Statut == exit(0) -> read_file_to_string(Sortie, Txt, [encoding(utf8)])
          ;   throw(error(stanza(Statut), _))
          ) ),
        ( delete_file(Entree), ( exists_file(Sortie) -> delete_file(Sortie) ; true ) )),
    conllu_phrases(Txt, Phrases).
% --immediate : UDPipe lit son entrée paragraphe par paragraphe (un paragraphe finit à une ligne vide) et segmente chacun
% à part. Sans elle, le segmenteur (un réseau récurrent sur les caractères) lit toute l'entrée d'un bloc : la lecture d'un
% texte d'un lot dépendait alors des textes voisins (« bras. » lu comme un seul mot, « Redouté » lu comme le verbe
% redouter), donc de la composition du lot. C'était la cause des 12 textes sur 600 lus autrement entre deux exécutions
% du même état (docs/REPRODUCTIBILITE_LECTURE.md). Les positions (TokenRange) restent comptées depuis le début de
% l'entrée ; un texte seul, qui n'a jamais de ligne vide (analyser_lot/4 les retire), est lu comme avant.
analyser(Texte, Langue, Options, Phrases) :-
    ( memberchk(syntaxe(false), Options) -> Parse = [] ; Parse = ['--parse'] ),
    binaire(B),
    chemin_modele(Langue, M),
    setup_call_cleanup(
        tmp_file_stream(text, Fichier, S0),
        ( set_stream(S0, encoding(utf8)), write(S0, Texte), close(S0),
          append([['--immediate', '--tokenize', '--tokenizer=ranges', '--tag'], Parse, [M, Fichier]], Args),
          process_create(B, Args,
                         [stdout(pipe(Out)), stderr(null), process(Pid)]),
          set_stream(Out, encoding(utf8)),
          read_string(Out, _, Sortie), close(Out),
          process_wait(Pid, Statut) ),
        delete_file(Fichier)),
    (   Statut == exit(0) -> true ; throw(error(udpipe(Statut), _)) ),
    conllu_phrases(Sortie, Phrases).

% analyser_lot(+Textes, +Langue, -Ls) : un seul appel d'UDPipe (le modèle est chargé une fois) ; les textes sont
% joints par une ligne vide (fin de paragraphe, donc de phrase ; avec --immediate, chaque texte est segmenté à part :
% la lecture d'un texte ne dépend pas du lot, tests/plunit/test_lecture_independante.pl) ; une ligne vide à l'intérieur d'un texte devient
% « espace + saut de ligne » (même longueur : les positions ne bougent pas) ; chaque phrase revient à son texte, ses
% positions ramenées au début du texte
analyser_lot(Textes, Langue, Ls) :- analyser_lot(Textes, Langue, [], Ls).
analyser_lot(Textes, Langue, Options, Ls) :-
    maplist(sans_ligne_vide, Textes, Textes1),
    lire_lot(Textes1, Langue, Options, Ls0),
    (   getenv('OEDIPAMAAS_ANALYSEUR', stanza), \+ memberchk(syntaxe(false), Options) -> Ls = Ls0
    ;   relire_debuts(Textes1, Langue, Options, Ls0, Ls)
    ).

lire_lot(Textes1, Langue, Options, Ls) :-
    atomic_list_concat(Textes1, '\n\n', Tout0), atom_string(Tout0, Tout),
    debuts(Textes1, 0, Debuts),
    analyser(Tout, Langue, Options, Phrases),
    maplist(phrases_du_texte(Phrases), Debuts, Textes1, Ls).

/*  Le début d'un texte lu seul (UDPipe 1, docs/REPRODUCTIBILITE_LECTURE.md, § 8). Avec --immediate, le segmenteur repart
    d'un état vide à chaque paragraphe ; au tout premier caractère, il coupe une abréviation (« St. Adrian » lu « St »
    « . » « Adrian » ; « L. Junius Brutus » lu « L » « . », puis une autre phrase) et colle un guillemet ouvrant au mot qui le suit (« 'Anna selbdritt' » lu « 'Anna »), ce qu'il ne
    fait pas au milieu d'un texte. Un texte dont la première phrase commence ainsi (debut_defectueux/1) est relu une
    seconde fois, précédé de « . » (une phrase d'un seul point, puis une espace) : le segmenteur aborde alors le texte
    comme une suite. La relecture est retenue si et seulement si ce point forme à lui seul la première phrase (sinon la
    première lecture reste, et c'est la règle, pas un repli) ; ses positions sont ramenées de 2 caractères. La décision
    et la relecture ne dépendent que du texte : la lecture d'un texte ne dépend toujours pas du lot. L'étiquetage et
    l'analyse se font phrase par phrase : la phrase du point ne change rien aux autres. Stanza n'est pas concerné.  */
relire_debuts(Textes, Langue, Options, Ls0, Ls) :-
    findall(I-T, ( nth1(I, Textes, T), nth1(I, Ls0, Ps), debut_defectueux(Ps) ), IT),
    (   IT == [] -> Ls = Ls0
    ;   pairs_values(IT, Ts), maplist(precede, Ts, Ts1),
        lire_lot(Ts1, Langue, Options, Rs),
        pairs_keys(IT, Is), pairs_keys_values(IR, Is, Rs),
        numlist_de(Ls0, 1, Ls0N),
        maplist(retenir(IR), Ls0N, Ls)
    ).

numlist_de([], _, []).
numlist_de([X|Xs], I, [I-X|Ys]) :- I1 is I + 1, numlist_de(Xs, I1, Ys).

precede(T, T1) :- string_concat(". ", T, T1).

retenir(IR, I-Ps0, Ps) :-
    (   memberchk(I-[phrase([mot(1, '.', _, _, _, _, _, 0, 1)])|Rs], IR)
    ->  maplist(phrase_decalee, Rs, Ps)
    ;   Ps = Ps0
    ).

phrase_decalee(phrase(Ms0), phrase(Ms)) :- maplist(decaler(2), Ms0, Ms).

debut_defectueux([phrase([mot(_, F1, _, _, _, _, _, _, E1), mot(_, '.', _, _, _, _, _, E1, E2)|Reste])|Phrases]) :-
    (   Reste = [mot(_, _, _, _, _, _, _, D3, _)|_] -> true
    ;   Phrases = [phrase([mot(_, _, _, _, _, _, _, D3, _)|_])|_]      % « L. Junius Brutus » : « L » « . » est même une phrase à part
    ),
    D3 > E2, atom(F1), atom_codes(F1, [C|Cs]), code_type(C, upper(_)), C < 128,
    length(Cs, N), N =< 2, forall(member(X, Cs), ( code_type(X, lower(_)), X < 128 )), !.
debut_defectueux([phrase([mot(_, F1, _, _, _, _, _, 0, _)|_])|_]) :-
    atom(F1), atom_length(F1, N), N > 1, sub_atom(F1, 0, 1, _, Q), memberchk(Q, ['\'', '‘', '"', '“']).

sans_ligne_vide(T0, T) :-
    split_string(T0, "", "", [S0]),
    re_vide(S0, T).

re_vide(S0, S) :-
    (   sub_string(S0, B, 2, A, "\n\n")
    ->  sub_string(S0, 0, B, _, Av), sub_string(S0, _, A, 0, Ap),
        string_concat(Av, " \n", X), string_concat(X, Ap, S1), re_vide(S1, S)
    ;   S = S0
    ).

debuts([], _, []).
debuts([T|Ts], D, [D|Ds]) :- string_length(T, L), D1 is D + L + 2, debuts(Ts, D1, Ds).

phrases_du_texte(Phrases, D0, Texte, Ps) :-
    string_length(Texte, L), Fin is D0 + L,
    findall(phrase(Ms),
            ( member(phrase(Ms0), Phrases), Ms0 = [mot(_, _, _, _, _, _, _, D1, _)|_], D1 >= D0, D1 < Fin,
              maplist(decaler(D0), Ms0, Ms) ),
            Ps).

decaler(D0, mot(I, Fo, L, C, Tr, H, R, D, F), mot(I, Fo, L, C, Tr, H, R, D1, F1)) :-
    (   D >= 0 -> D1 is D - D0, F1 is F - D0 ; D1 = D, F1 = F ).

configuration(_{binaire: B, modeles: Ms}) :-
    binaire(B),
    findall(L-_{fichier: Nom, sha256: H},
            ( modele(L, Nom), chemin_modele(L, C), sha256_fichier(C, H) ), Ps),
    dict_pairs(Ms, modeles, Ps).

sha256_fichier(C, H) :-
    setup_call_cleanup(open(C, read, S, [type(binary)]), read_string(S, _, Octets), close(S)),
    crypto_data_hash(Octets, H, [algorithm(sha256), encoding(octet)]).
