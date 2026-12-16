/*  Diagnostic X7.1 (version de développement) : les jetons de l'analyse syntaxique des textes dont on a besoin.

        swipl 01_jetons.pl ENTREE.json SORTIE.json

    ENTREE.json : [{langue, k, g, texte}] ; SORTIE.json : la même liste, avec « phrases » : [[{i, forme, lemme, cat, h, rel, d, f}, ...], ...].
    L'analyse est celle du codage : udpipe:analyser_lot/3 du moteur (commit 6c9eadb, worktree /home/user/oedipamaas-mesure-wt),
    mêmes modèles UDPipe (OEDIPAMAAS_UDPIPE, OEDIPAMAAS_MODELES). Le numéro de phrase est la position (à partir de 1) dans la liste ;
    l'identifiant de nœud e_S_I, v_S_I, q_S_I, r_S_I d'interpretation.pl (atomic_list_concat([e, S, I], '_', E)) désigne le jeton (S, I).
    h : tête (0 = racine), rel : relation de dépendance (interpretation.pl en a besoin pour les nœuds r_S_I). Ni le K, ni la base ne sont chargés. Aucune règle d'interprétation n'est refaite ici. */
:- initialization(main, main).
:- use_module('/home/user/oedipamaas-mesure-wt/oedipamaas/socle/udpipe').
:- use_module(library(json)).
:- use_module(library(lists)).

main :-
    current_prolog_flag(argv, [Entree, Sortie]),
    setup_call_cleanup(open(Entree, read, S, [encoding(utf8)]), json_read_dict(S, Items), close(S)),
    findall(L, ( member(I, Items), atom_string(L, I.langue) ), Ls0), sort(Ls0, Ls),
    findall(R, ( member(L, Ls), findall(I, ( member(I, Items), atom_string(L, I.langue) ), Is),
                 findall(T, ( member(I, Is), T = I.texte ), Ts),
                 udpipe:analyser_lot(Ts, L, Phs),
                 length(Ts, N), length(Phs, N),
                 nth1(K, Is, I), nth1(K, Phs, Ph), resultat(I, Ph, R) ), Rs),
    setup_call_cleanup(open(Sortie, write, S2, [encoding(utf8)]), json_write_dict(S2, Rs, [width(0)]), close(S2)).

resultat(I, Phrases, _{langue: I.langue, k: I.k, g: I.g, phrases: Pj}) :-
    findall(Mj, ( member(phrase(Ms), Phrases), findall(M, ( member(mot(Id, Fo, Le, C, _, H, R, D, F), Ms),
                                                            M = _{i: Id, forme: Fo, lemme: Le, cat: C, h: H, rel: R, d: D, f: F} ), Mj) ), Pj).
