:- encoding(utf8).
/*  La couche Iconclass de l'attestation par accord (docs/ATTESTATION_ACCORD.md, § 3.4) : les équivalences de traduction que
    donnent les libellés français et anglais d'une même notation. Tout ce qui est propre à Iconclass est ici, et seulement ici :
    l'emplacement des fichiers (txt/<langue>/txt_<langue>_*.txt, lignes « notation|texte »), le séparateur de contexte « ~ »,
    les notations à clé entre parenthèses.

    Le principe général qu'on applique est celui de oedipamaas/k/accord.pl : deux textes rédigés comme traductions l'un de
    l'autre, réduits chacun à un seul terme, donnent une équivalence de traduction originale. Un libellé n'est un seul terme que
    s'il n'a ni coordination (« et », « ou », « and », « or »), ni ponctuation d'énumération ou d'incise (, ; : parenthèses,
    crochets), ni points de suspension : sinon il n'est pas une équivalence de mots, et il ne témoigne de rien.

    Ce que l'on écarte, et pourquoi :
      - le contexte après « ~ » : il situe la notation dans l'arbre, il ne fait pas partie du terme (on garde la tête) ;
      - les notations à parenthèse (clés, noms : 25F23(LION), 11H(JEROME)) : leur libellé est un fragment ou un nom, lu ailleurs ;
      - un libellé absent dans l'une des deux langues.

    libelles_bilingues(+DossierTxt, -Paires, -Fichiers)
      Paires : libelle_bilingue(Notation, TermeFr, TermeEn), triées ; Fichiers : les fichiers lus (pour le manifeste).  */
:- module(temoins_iconclass, [ libelles_bilingues/3, terme_unique/2 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(assoc)).
:- use_module(library(pairs)).
:- use_module(library(readutil)).
:- use_module('../../oedipamaas/k/cles', [cle_recherche/2]).

:- dynamic lib_/3.

libelles_bilingues(Dossier, Paires, Fichiers) :-
    retractall(lib_(_, _, _)),
    forall(member(L, [fr, en]), lire_langue(Dossier, L)),
    findall(F, ( member(L, [fr, en]), fichiers_langue(Dossier, L, Fs), member(F, Fs) ), Fichiers0), sort(Fichiers0, Fichiers),
    findall(libelle_bilingue(N, TF, TE),
            ( lib_(fr, N, LF), \+ sub_atom(N, _, _, _, '('), lib_(en, N, LE),
              terme_unique(LF, TF), terme_unique(LE, TE) ),
            Ps0),
    sort(Ps0, Paires),
    retractall(lib_(_, _, _)).

fichiers_langue(Dossier, L, Fs) :-
    format(atom(Motif), '~w/~w/txt_~w_*.txt', [Dossier, L, L]),
    expand_file_name(Motif, Fs0),
    exclude([F]>>sub_atom(F, _, _, 0, '_keys.txt'), Fs0, Fs1), sort(Fs1, Fs).

lire_langue(Dossier, L) :-
    fichiers_langue(Dossier, L, Fs),
    (   Fs == [] -> throw(error(existence_error(fichiers_iconclass, Dossier-L), _)) ; true ),
    forall(member(F, Fs), ( read_file_to_string(F, Txt, [encoding(utf8)]),      % les fichiers d'Iconclass n'ont pas toujours de fin
                            split_string(Txt, "\n", "\r", Ls),                       % de ligne finale : lecture entière, pas lire_lignes/3
                            forall(member(S, Ls), ligne(L, S)) )).

ligne(L, S) :-
    (   sub_string(S, B, 1, _, "|")
    ->  sub_string(S, 0, B, _, N0), B1 is B + 1, sub_string(S, B1, _, 0, T0),
        atom_string(N, N0), atom_string(T, T0), assertz(lib_(L, N, T))
    ;   true
    ).

%!  terme_unique(+Libelle, -Cle)
%   La tête du libellé (avant « ~ »), si elle est un seul terme ; sa clé de recherche (cles.pl). Toute marque de liste ou de
%   coordination écarte le libellé : un terme douteux n'est pas un témoin.
terme_unique(Libelle, Cle) :-
    (   sub_atom(Libelle, B, _, _, ' ~') -> sub_atom(Libelle, 0, B, _, Tete0) ; Tete0 = Libelle ),
    normalize_space(atom(Tete), Tete0),
    Tete \== '',
    % ponctuation de liste, coordination (&, /, et/ou) et suffixe de rubrique (« X - HH - Y », tiret espacé) : jamais un terme unique
    \+ ( member(Marque, [',', ';', ':', '(', ')', '[', ']', '...', '…', '~', '&', '/', ' - ', ' – ', ' — ']), sub_atom(Tete, _, _, _, Marque) ),
    atomic_list_concat(Mots, ' ', Tete),
    \+ ( member(M, Mots), member(M, [et, ou, and, or, 'Et', 'Ou', 'And', 'Or']) ),
    cle_recherche(Tete, Cle).
