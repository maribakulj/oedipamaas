/*  La lecture des références (docs/CANAL_SUJETS.md, § 4 règle 4 et § 5) : « Gn 22 », « Genèse 22,1-19 », « Mt 5:3-12 »,
    « Ov., Mét. X », « Ovid, Metamorphoses X 104 ».

    analyser_reference(+Texte, -Ref) : Texte est une chaîne (la casse et les points sont sans effet) qui est TOUT entière une référence ;
    Ref = ref(Cle, Chapitre, Versets, Canonique) :
      Cle         le livre (références_declarees.pl) ;
      Chapitre    un atome : « 22 », ou « 9-12 » (une étendue de chapitres) ; pour Ovide, le numéro du livre (« 10 » pour X) ;
      Versets     un atome : « 1-19 », « 5 », ou '' (aucun) ; pour Ovide, le vers ou l'étendue de vers ;
      Canonique   la chaîne canonique « genesis 22:1-19 ».
    Échoue si Texte n'est pas, en entier, une référence connue (aucune sous-chaîne libre : « Gn 22 et le sacrifice » n'est pas une
    référence). Pas de repli : un livre inconnu n'est pas deviné.

    references_de_parenthese(+Contenu, -Refs) : le contenu d'une parenthèse est une ou plusieurs références séparées par « ; » ;
    réussit seulement si TOUTES se lisent (Refs non vide) ; sinon la parenthèse n'est pas une parenthèse de référence.
    references_lisibles(+Contenu, -Refs) : les seules parties qui se lisent (pour l'association des libellés d'Iconclass).

    Exemples, contre-exemples (ils sont aussi dans tests/plunit/test_sujets_impl.pl) :
      « Gn 22 »            -> ref(genesis, '22', '', 'genesis 22')       « Genèse 22, 1-19 » -> ref(genesis, '22', '1-19', ...)
      « Ov., Mét. X »      -> ref(ovide_metamorphoses, '10', '', ...)    « Metamorphoses X 104 » seul : pas de référence (auteur absent)
      « Gn »               : échec (pas de chapitre)                      « Gn 22 et 23 » : échec (pas une référence)
      « Jo. 3 »            : échec (abréviation ambiguë, absente de la table) */
:- module(canal_sujets_references,
          [ analyser_reference/2, references_de_parenthese/2, references_lisibles/2, nom_livre_biblique/2, clef_reference/2 ]).
:- encoding(utf8).
:- use_module(library(pcre)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(references_declarees).

% nom_livre_biblique(?Nom, ?Cle) : tous les noms (minuscules) de la table
nom_livre_biblique(Nom, Cle) :- references_declarees:livre_biblique(Cle, _, Noms), member(N, Noms), atom_string(N, Nom).

preparer(Texte, S) :-
    string_lower(Texte, L0),
    re_replace("[–—‑]"/g, "-", L0, L1),
    re_replace("\\."/g, " ", L1, L2),
    normalize_space(string(S), L2).

analyser_reference(Texte, Ref) :-
    text_to_string(Texte, T0), preparer(T0, S),
    S \== "",
    findall(R, ( reference_biblique_(S, R) ; reference_classique(S, R) ), Rs),
    Rs = [Ref].        % exactement une lecture

reference_biblique_(S, R) :- sub_string(S, _, 1, _, D), char_type_chiffre(D), !, reference_biblique(S, R).   % une référence biblique a un chiffre
reference_biblique(S, ref(Cle, Chap, Vers, Canon)) :-
    nom_livre_biblique(Nom, Cle),
    string_concat(Nom, Reste, S),
    sub_string(Reste, 0, 1, _, " "),
    locus_biblique(Reste, Chap, Vers),
    canonique(Cle, Chap, Vers, Canon).

locus_biblique(Reste, Chap, Vers) :-
    (   re_matchsub("^\\s+(?<c>\\d+-\\d+)$"/i, Reste, D, [])
    ->  atom_string(Chap, D.c), Vers = ''
    ;   re_matchsub("^\\s+(?<c>\\d+)(?:\\s*[,:]\\s*(?<v>\\d+[a-c]?(?:\\s*-\\s*\\d+[a-c]?)?))?$"/i, Reste, D, [])
    ->  atom_string(Chap, D.c),
        (   get_dict(v, D, V0), V0 \== "" -> re_replace("\\s+"/g, "", V0, V1), atom_string(Vers, V1) ; Vers = '' )
    ).

reference_classique(S, ref(Cle, Livre, Vers, Canon)) :-
    references_declarees:oeuvre_classique(Cle, Auteurs, Oeuvres, Max),
    alternatives(Auteurs, RA), alternatives(Oeuvres, RO),
    format(string(Re), "^(?:~s)[ ,]+(?:~s)[ ,]*\\s(?<l>[ivx]+|\\d+)(?:[ ,:]+(?<v>\\d+(?:-\\d+)?))?$", [RA, RO]),
    re_matchsub(Re/i, S, D, []),
    livre_numero(D.l, N), N >= 1, N =< Max,
    atom_number(Livre, N),
    (   get_dict(v, D, V0), V0 \== "" -> atom_string(Vers, V0) ; Vers = '' ),
    canonique(Cle, Livre, Vers, Canon).

alternatives(Noms, Re) :-
    maplist([N, S]>>( atom_string(N, S0), re_replace("\\s"/g, "\\\\s", S0, S) ), Noms, Ss),
    atomic_list_concat(Ss, '|', A), atom_string(A, Re).

livre_numero(S, N) :-
    (   number_string(N0, S), integer(N0) -> N = N0
    ;   string_chars(S, Cs), maplist([C, V]>>( C = i -> V = 1 ; C = v -> V = 5 ; C = x -> V = 10 ), Cs, Vs), romain(Vs, N)
    ).
% romain(+Valeurs, -N) : lecture soustractive (IV = 4, IX = 9, XIV = 14) ; les formes mal écrites (IIX, VX) échouent
romain(Vs, N) :- romain_(Vs, 0, N), N > 0, ecriture_romaine(N, Vs).
romain_([], N, N).
romain_([A, B|T], Acc, N) :- A < B, !, Acc1 is Acc + B - A, romain_(T, Acc1, N).
romain_([A|T], Acc, N) :- Acc1 is Acc + A, romain_(T, Acc1, N).
% la forme canonique de N : on refuse tout ce qui s'écrit autrement (IIII, VX)
ecriture_romaine(N, Vs) :- ecrire_romain(N, Vs0), Vs0 == Vs.
ecrire_romain(0, []) :- !.
ecrire_romain(N, Vs) :-
    member(V-W, [10-[10], 9-[1,10], 5-[5], 4-[1,5], 1-[1]]), N >= V, !,
    N1 is N - V, ecrire_romain(N1, Reste), append(W, Reste, Vs).

canonique(Cle, Chap, Vers, Canon) :-
    (   Vers == '' -> format(string(Canon), "~w ~w", [Cle, Chap])
    ;   references_declarees:oeuvre_classique(Cle, _, _, _) -> format(string(Canon), "~w ~w ~w", [Cle, Chap, Vers])
    ;   format(string(Canon), "~w ~w:~w", [Cle, Chap, Vers])
    ).

% clef_reference(+Ref, -Cle-Chapitre-Versets)
clef_reference(ref(Cle, Chap, Vers, _), Cle-Chap-Vers).

references_de_parenthese(Contenu, Refs) :-
    split_string(Contenu, ";", " ", Parts),
    Parts \== [],
    maplist(analyser_reference, Parts, Refs).

references_lisibles(Contenu, Refs) :-
    split_string(Contenu, ";", " ", Parts),
    findall(R, ( member(P, Parts), analyser_reference(P, R) ), Refs).

char_type_chiffre(D) :- string_code(1, D, C), C >= 0'0, C =< 0'9.
