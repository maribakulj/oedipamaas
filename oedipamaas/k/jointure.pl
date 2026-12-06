:- encoding(utf8).
/*  Les jointures par fichiers intermédiaires triés et fusion triée (docs/SPECIFICATION_K.md, § 6.3 : « on ne charge pas
    le graphe »). Un intermédiaire est un fichier de lignes `CLE TAB TERME`, la clé étant un IRI (sans tabulation ni
    fin de ligne) et le terme une ligne de Prolog écrite avec quotation. Le tri est celui de `sort` en LC_ALL=C : l'ordre
    des octets UTF-8, qui est l'ordre des points de code ; la fusion compare les clés dans le même ordre.

    Chaque intermédiaire trié a son empreinte et son nombre de lignes (index/4 du manifeste).  */
:- module(k_jointure, [ ouvrir_intermediaire/3,      % +Fichier, -Flux, +Options
                        ecrire_intermediaire/3,      % +Flux, +Cle, +Terme
                        trier_intermediaire/2,       % +Entree, +Sortie  (sort externe, LC_ALL=C)
                        joindre/4,                   % +FichierA, +FichierB, +Schemas, :Pred(Cle, TermesA, TermesB)
                        nombre_de_lignes/2
                      ]).
:- use_module(library(process)).
:- use_module(library(lists)).
:- use_module(library(readutil)).
:- use_module(format_k).
:- use_module(lire_k).

:- meta_predicate joindre(+, +, +, 3).

ouvrir_intermediaire(Fichier, Flux, _) :- open(Fichier, write, Flux, [encoding(utf8)]).

ecrire_intermediaire(Flux, Cle, Terme) :-
    (   ( sub_atom(Cle, _, _, _, '\t') ; sub_atom(Cle, _, _, _, '\n') )
    ->  throw(error(k_lecture('INV-R3', cle_intermediaire(Cle), 'tabulation ou fin de ligne dans une clé'), _))
    ;   true
    ),
    format(Flux, '~w\t', [Cle]),
    terme_canonique(Terme, A), format(Flux, '~w.~n', [A]).

trier_intermediaire(Entree, Sortie) :-
    process_create(path(sort), ['-S', '256M', '-o', Sortie, Entree],
                   [environment(['LC_ALL'='C']), stderr(pipe(E)), process(Pid)]),
    read_string(E, _, Msg), close(E),
    process_wait(Pid, Statut),
    (   Statut == exit(0) -> true
    ;   throw(error(k_lecture('INV-R3', tri(Entree), sort(Statut, Msg)), _))
    ),
    delete_file(Entree).               % l'intermédiaire brut n'a plus d'objet : seul le fichier trié a son empreinte

nombre_de_lignes(Fichier, N) :-
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), compter_lignes(S, 0, N), close(S)).
compter_lignes(S, N0, N) :-
    read_string(S, "\n", "", Sep, _),
    (   Sep == -1 -> N = N0 ; N1 is N0 + 1, compter_lignes(S, N1, N) ).

% --- la fusion --------------------------------------------------------------------------------------------------------
%  Schemas = SchemaA-SchemaB (noms de schéma, ici toujours `interm`)
joindre(FA, FB, SA-SB, Pred) :-
    setup_call_cleanup(( open(FA, read, A, [encoding(utf8)]), open(FB, read, B, [encoding(utf8)]) ),
                       ( prochain(A, LA), prochain(B, LB), fusion(A, B, LA, LB, SA, SB, Pred) ),
                       ( close(A), close(B) )).

% prochain(+Flux, -Ligne) : ligne(Cle, TexteTerme) | fin
prochain(S, L) :-
    read_string(S, "\n", "", Sep, Str),
    (   Sep == -1 -> ( Str == "" -> L = fin ; throw(error(k_lecture('INV-R3', intermediaire, 'ligne sans fin'), _)) )
    ;   (   sub_string(Str, Av, 1, Ap, "\t")
        ->  sub_string(Str, 0, Av, _, K0), sub_string(Str, _, Ap, 0, T), atom_string(K, K0), L = ligne(K, T)
        ;   throw(error(k_lecture('INV-R3', intermediaire, ligne_sans_tabulation(Str)), _))
        )
    ).

groupe(S, ligne(K, T), Ts, Suivant) :-
    prochain(S, L1),
    (   L1 = ligne(K, T1) -> groupe(S, ligne(K, T1), Ts0, Suivant), Ts = [T|Ts0]
    ;   Ts = [T], Suivant = L1
    ).

fusion(_, _, fin, _, _, _, _) :- !.
fusion(_, _, _, fin, _, _, _) :- !.
fusion(A, B, LA, LB, SA, SB, Pred) :-
    LA = ligne(KA, _), LB = ligne(KB, _),
    compare(O, KA, KB),
    (   O = (<) -> groupe(A, LA, _, NA), fusion(A, B, NA, LB, SA, SB, Pred)
    ;   O = (>) -> groupe(B, LB, _, NB), fusion(A, B, LA, NB, SA, SB, Pred)
    ;   groupe(A, LA, TsA, NA), groupe(B, LB, TsB, NB),
        termes(TsA, SA, XA), termes(TsB, SB, XB),
        call(Pred, KA, XA, XB),
        fusion(A, B, NA, NB, SA, SB, Pred)
    ).

termes(Textes, Schema, Termes) :-
    findall(T, ( member(Tx, Textes), lire_termes_texte(Tx, intermediaire, Schema, [T]) ), Termes).
