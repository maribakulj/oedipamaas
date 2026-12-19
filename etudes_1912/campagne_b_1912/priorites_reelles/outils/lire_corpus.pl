/*  Lecture des noms par le moteur sur un corpus (campagne B, priorités réelles, 19/12/2026).
    Adaptation de diagnostic_noms/scripts/lire_noms.pl (même chemin que la commande : udpipe:analyser_lot puis
    interpretation:interpreter/6, genre inconnu) ; ce fichier est une COPIE adaptée, l'original n'est pas modifié.
    Différences avec l'original, déclarées :
      (1) l'entrée est un TSV  ID<TAB>LANGUE<TAB>TEXTE  dont le texte est ÉCHAPPÉ (\\ \n \t \r) : les textes du corpus
          ont un saut de ligne entre titre et description, qu'un TSV brut ne peut pas porter ; le texte lu est exactement le texte du corpus ;
      (2) lecture par lots de --lot textes (défaut 1 : chaque texte est analysé SEUL). Le défaut est 1 parce que la segmentation d'UDPipe dépend
          du contexte : mesuré sur 80 textes, lot=20 et lot=1 donnent des noms différents (« Henri IV. PALAIS DU LOUVRE » fusionné ou non) ;
          seul lot=1 rend le résultat indépendant de la composition des lots. Si un lot (> 1) échoue, chaque texte du lot est repris seul et la
          ligne de statut porte « repli_unitaire » (le repli est donc visible, jamais silencieux) ;
      (3) un texte dont la lecture échoue ne fait pas tomber le processus : il reçoit un statut d'échec avec le message ;
      (4) une 4e colonne FINTITRE (longueur du titre en tête du texte) est passée à interpreter/6 comme le fait la commande
          (oedipamaas.pl, texte_et_titre/3 : texte = titre + '. ' + description) ; l'appelant (lire_corpus.py) construit le texte ainsi ;
      (5) les noms bruts sont écrits ÉCHAPPÉS (\\ \n \t \r) ; la sortie ajoute les bornes du passage (début, fin, positions de caractères dans le texte) et un fichier de statuts.
    ENTREE : ID<TAB>LANGUE<TAB>TEXTE_ECHAPPE<TAB>FINTITRE
    Usage : swipl lire_corpus.pl BASE --entree=ENTREE.tsv --noms=NOMS.tsv --statuts=STATUTS.tsv [--lot=1]
    NOMS.tsv   : id, langue, tete_de_l_entite, nom_brut, cle_moteur (normaliser_nom/2), assertion, debut, fin
    STATUTS.tsv: id, langue, statut (ok | repli_unitaire | echec_analyse | echec_lecteur), n_faits_nom, message
    (OEDIPAMAAS_DEPOT : racine du dépôt, par défaut /home/user/oedipamaas)                                               */
:- initialization(lecture_depart, main).
lecture_depart :- current_prolog_flag(argv, A), lecture_principale(A).
:- ( getenv('OEDIPAMAAS_DEPOT', R) -> true ; R = '/home/user/oedipamaas' ),
   atom_concat(R, '/oedipamaas/socle', S), asserta(user:file_search_path(socle, S)).
:- use_module(socle(oedipamaas)).
:- use_module(socle(udpipe)).
:- use_module(socle(interpretation)).
:- use_module(socle(noms_propres)).
:- use_module(library(main)).
:- use_module(library(readutil)).
:- use_module(library(error)).
:- use_module(library(lists)).

lecture_principale(Argv) :-
    argv_options(Argv, [Base0|_], Opts),
    absolute_file_name(Base0, Base, [file_type(directory), access(read)]),
    oedipamaas:charger_base(Base),
    memberchk(entree(F), Opts), memberchk(noms(FN), Opts), memberchk(statuts(FS), Opts),
    ( memberchk(lot(L0), Opts) -> L = L0 ; L = 1 ),
    read_file_to_string(F, Str, [encoding(utf8)]), split_string(Str, "\n", "", Ls0), exclude(==(""), Ls0, Ls),
    maplist(ligne, Ls, Items),
    open(FN, write, ON, [encoding(utf8)]), open(FS, write, OS, [encoding(utf8)]),
    par_lots(Items, L, ON, OS),
    close(ON), close(OS).

ligne(L, t(Id, Lg, Texte, FT)) :-
    split_string(L, "\t", "", [Id0, Lg0, Tx0, FT0]), number_string(FT, FT0),
    atom_string(Id, Id0), atom_string(Lg, Lg0), must_be(oneof([fr, en]), Lg),
    string_chars(Tx0, Cs), decode(Cs, Ds), string_chars(Tx1, Ds), atom_string(Texte, Tx1).

decode([], []).
decode(['\\', 'n'|R], ['\n'|D]) :- !, decode(R, D).
decode(['\\', 't'|R], ['\t'|D]) :- !, decode(R, D).
decode(['\\', 'r'|R], ['\r'|D]) :- !, decode(R, D).
decode(['\\', '\\'|R], ['\\'|D]) :- !, decode(R, D).
decode([C|R], [C|D]) :- decode(R, D).

par_lots([], _, _, _) :- !.
par_lots(Items, L, ON, OS) :-
    Items = [t(_, Lg, _, _)|_],
    prefixe_meme_langue(Items, Lg, L, Lot, Reste),
    traiter_lot(Lot, Lg, ON, OS),
    par_lots(Reste, L, ON, OS).

prefixe_meme_langue(Items, Lg, L, Lot, Reste) :-
    (   length(Lot0, L), append(Lot0, R0, Items), forall(member(t(_, G, _, _), Lot0), G == Lg)
    ->  Lot = Lot0, Reste = R0
    ;   Items = [X|Xs], X = t(_, Lg, _, _)
    ->  Lot = [X], Reste = Xs
    ).

traiter_lot(Lot, Lg, ON, OS) :-
    findall(T, member(t(_, _, T, _), Lot), Textes),
    (   catch(udpipe:analyser_lot(Textes, Lg, Ls), _, fail), length(Ls, NL), length(Lot, NL)
    ->  forall(nth1(I, Lot, t(Id, _, Tx, FT)), ( nth1(I, Ls, Ph), lire(Id, Lg, Tx, FT, Ph, ok, ON, OS) ))
    ;   forall(member(t(Id, _, Tx, FT), Lot), un_seul(Id, Lg, Tx, FT, ON, OS))   % repli visible : statut repli_unitaire
    ).

un_seul(Id, Lg, Tx, FT, ON, OS) :-
    (   catch(udpipe:analyser_lot([Tx], Lg, [Ph]), E, true)
    ->  (   var(E) -> lire(Id, Lg, Tx, FT, Ph, repli_unitaire, ON, OS)
        ;   statut(OS, Id, Lg, echec_analyse, 0, E) )
    ;   statut(OS, Id, Lg, echec_analyse, 0, 'analyser_lot a échoué')
    ).

lire(Id, Lg, Texte, FT, Phrases, StatutOk, ON, OS) :-
    (   catch(interpretation:interpreter(Texte, Lg, inconnu, FT, Phrases, Fs), E, true)
    ->  (   var(E)
        ->  findall(N, ( member(nom(A, Ent, Nom, P), Fs),
                         ( memberchk(entite(Ent, Tete, _), Fs) -> true ; Tete = '-' ),
                         ( memberchk(passage(P, D, Fi), Fs) -> true ; D = -1, Fi = -1 ),
                         noms_propres:normaliser_nom(Nom, K),
                         N = l(A, Tete, Nom, K, D, Fi) ), Ns),
            forall(member(l(A, Tete, Nom, K, D, Fi), Ns),
                   ( echapper(Nom, NomE), echapper(K, KE), format(ON, "~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w~n", [Id, Lg, Tete, NomE, KE, A, D, Fi]) )),
            length(Ns, Nb), statut(OS, Id, Lg, StatutOk, Nb, '')
        ;   statut(OS, Id, Lg, echec_lecteur, 0, E) )
    ;   statut(OS, Id, Lg, echec_lecteur, 0, 'interpreter a échoué')
    ).

statut(OS, Id, Lg, St, Nb, Msg) :-
    (   atomic(Msg) -> M = Msg ; term_to_atom(Msg, M) ),
    atomic_list_concat(Parts, '\n', M), atomic_list_concat(Parts, ' ', M1), atomic_list_concat(P2, '\t', M1), atomic_list_concat(P2, ' ', M2),
    format(OS, "~w\t~w\t~w\t~w\t~w~n", [Id, Lg, St, Nb, M2]),
    flush_output(OS).

echapper(A, E) :-
    atom_chars(A, Cs), maplist(ech, Cs, Ls), append(Ls, Es), atom_chars(E, Es).
ech('\\', ['\\', '\\']) :- !.
ech('\n', ['\\', n]) :- !.
ech('\t', ['\\', t]) :- !.
ech('\r', ['\\', r]) :- !.
ech(C, [C]).
