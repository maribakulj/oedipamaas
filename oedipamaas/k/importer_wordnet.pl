:- encoding(utf8).
/*  K1, le lecteur de WordNet 3.0 (dict/data.noun), en flux.

    Format lu : une ligne par synset, `offset lex_filenum ss_type w_cnt (mot lex_id)* p_cnt (symbole offset pos
    source/cible)* | glose`. Les lignes de licence (qui commencent par une espace) sont comptées. Une ligne qui ne suit
    pas le format est une erreur de lecture (INV-R3) : le lecteur ne devine rien.

    L'extraction est un sous-arbre : tous les synsets nominaux des lemmes-graines (`wordnet_graines`) et leurs
    ancêtres jusqu'à la racine, par l'hyperonymie (@) et l'instance (@i). Deux passages sur le flux : le premier
    retient le seul graphe des décalages (entiers) et marque les graines, le second émet les entrées. Les deux doivent
    donner la même empreinte.

    Sorties (termes de K) :
      concept(wn30:OFFSET-n, wordnet30, V, prov, [categorie-n, glose-G, lemmes-[...]])
      entree(wordnet30, V, 'wn30:OFFSET-n/lemme', lemme, prov, [concept-..., categorie-n, lex_id-N])
      relation(Id, hyperonymie | instance, [Enfant, Parent], lecture, ressource_externe, prov)  */
:- module(importer_wordnet, [ importer_wordnet/3, sens_ouverts_wordnet/4 ]).    % +Cfg, -Termes, -ConceptsSelectionnes
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(assoc)).
:- use_module(library(error)).
:- use_module(flux).
:- use_module(commun_k).
:- use_module(cles).

:- dynamic parent/3, graine/1, deja/1.

importer_wordnet(Cfg, Termes, Concepts) :-
    cfg_typee(Cfg, wordnet_fichier, atom, Fichier),
    cfg_typee(Cfg, wordnet_version, atom, Version),
    cfg_typee(Cfg, wordnet_graines, list(atom), Graines),
    retractall(parent(_, _, _)), retractall(graine(_)),
    nb_setval(wn_pas, 1),
    lire_lignes(fichier(Fichier), [encodage(utf8)], passe1(Graines, Fichier)),
    fichiers_lus(L1), memberchk(fichier_lu(Fichier, H1, _), L1),
    aggregate_all(count, graine(_), NG), compter(wordnet_graines_trouvees, NG),
    exiger_non_vide('INV-E1', 'wordnet_graines_trouvees', NG),
    cloture(Selection),
    length(Selection, NS), compter(wordnet_synsets_retenus, NS),
    exiger_non_vide('INV-E1', 'wordnet_synsets', NS),
    list_to_ord_set(Selection, Sel),
    id_fichier(wordnet30, Fichier, IdF),
    nb_setval(wn_termes, []),
    lire_lignes(fichier(Fichier), [encodage(utf8)], passe2(Sel, Version, IdF, Fichier)),
    fichiers_lus(L2), memberchk(fichier_lu(Fichier, H2, _), L2),
    (   H1 == H2 -> true ; erreur_lecture('INV-R2', Fichier, 'les deux passages n ont pas lu les memes octets') ),
    nb_getval(wn_termes, Ts0), reverse(Ts0, Termes),
    findall(Id, ( member(O, Sel), id_wn_n(O, Id) ), Concepts),
    retractall(parent(_, _, _)), retractall(graine(_)).

id_wn_n(O, Id) :- format(atom(O8), '~|~`0t~d~8+', [O]), id_wn(O8, n, Id).

% --- l'analyse d'une ligne -----------------------------------------------------------------------------------------
%  synset(Offset, Mots, Parents, Glose)  ; Mots : [Mot-LexId], Parents : [Sym-Offset]
analyser(Fichier, N, Ligne, Synset) :-
    (   sub_string(Ligne, Av, 3, Ap, " | ")
    ->  sub_string(Ligne, 0, Av, _, Tete), sub_string(Ligne, _, Ap, 0, Glose0), atom_string(Glose, Glose0)
    ;   erreur_lecture('INV-R3', Fichier, ligne(N, 'séparateur de glose absent'))
    ),
    split_string(Tete, " ", "", Jetons),
    (   catch(jetons(Jetons, Offset, Mots, Ptrs), _, fail) -> true
    ;   erreur_lecture('INV-R3', Fichier, ligne(N, 'arité ou format inattendu'))
    ),
    Synset = synset(Offset, Mots, Ptrs, Glose).

jetons([Off, _Lex, "n", WCnt|R0], Offset, Mots, Ptrs) :-
    atom_string(OffA, Off), atom_length(OffA, 8), atom_number(OffA, Offset),
    atom_concat('0x', WCnt, Hex), atom_number(Hex, NW), NW >= 1,
    mots(NW, R0, R1, Mots),
    R1 = [PCnt|R2], number_string(NP, PCnt),
    pointeurs(NP, R2, R3, Ptrs),
    R3 == [].
mots(0, R, R, []) :- !.
mots(N, [M, Lex|R0], R, [M-LexN|Ms]) :-
    M \== "", atom_concat('0x', Lex, H), atom_number(H, LexN),
    N1 is N - 1, mots(N1, R0, R, Ms).
pointeurs(0, R, R, []) :- !.
pointeurs(N, [Sym, Off, Pos, _ST|R0], R, Ps) :-
    number_string(O, Off), atom_string(Pa, Pos),
    N1 is N - 1, pointeurs(N1, R0, R, Ps1),
    (   memberchk(Sym, ["@", "@i"]), Pa == n -> atom_string(S, Sym), Ps = [S-O|Ps1] ; Ps = Ps1 ).

% --- le premier passage ---------------------------------------------------------------------------------------------
passe1(_, _, _N, Ligne) :-
    sub_string(Ligne, 0, 1, _, " "), !, compter(wordnet_lignes_de_licence).
passe1(Graines, Fichier, N, Ligne) :-
    analyser(Fichier, N, Ligne, synset(O, Mots, Ptrs, _)),
    compter(wordnet_synsets_lus),
    forall(member(S-P, Ptrs), assertz(parent(O, S, P))),
    (   member(M-_, Mots), atom_string(MA, M), memberchk(MA, Graines) -> assertz(graine(O)) ; true ).

cloture(Selection) :-
    findall(O, graine(O), G0), sort(G0, G),
    cloture_(G, G, S0), sort(S0, Selection).
cloture_([], Vus, Vus).
cloture_([O|Reste], Vus, S) :-
    findall(P, ( parent(O, _, P), \+ memberchk(P, Vus) ), Ps0), sort(Ps0, Ps),
    append(Vus, Ps, Vus1), append(Reste, Ps, Reste1),
    cloture_(Reste1, Vus1, S).

% --- le second passage ------------------------------------------------------------------------------------------------
passe2(_, _, _, _, _, Ligne) :- sub_string(Ligne, 0, 1, _, " "), !.
passe2(Sel, Version, IdF, Fichier, N, Ligne) :-
    analyser(Fichier, N, Ligne, synset(O, Mots, Ptrs, Glose)),
    (   ord_memberchk(O, Sel)
    ->  id_wn_n(O, Concept),
        findall(MA, ( member(M-_, Mots), atom_string(MA, M) ), Lemmes),
        P = prov(IdF, ligne(N), Concept),
        T0 = concept(Concept, wordnet30, Version, P, [categorie-n, glose-Glose, lemmes-Lemmes]),
        findall(entree(wordnet30, Version, Ide, MA, prov(IdF, ligne(N), Ide), [concept-Concept, categorie-n, langue-en, lex_id-Lex]),
                ( member(M-Lex, Mots), atom_string(MA, M), atomic_list_concat([Concept, '/', MA], Ide) ), Es),
        findall(R, ( member(S-PO, Ptrs), relation_wn(S, Concept, PO, P, R) ), Rs),
        % la lexicalisation d'un lemme WordNet vers son synset : une lecture d'une ressource éditoriale (attestée sans jugement)
        findall(relation(RId, lexicalisation, [e(wordnet30, Version, Ide), Concept], lecture, ressource_externe, prov(IdF, ligne(N), Ide)),
                ( member(entree(_, _, Ide, _, _, _), Es),
                  id_relation(lexicalisation, [e(wordnet30, Version, Ide), Concept], lecture, ressource_externe, RId) ),
                Ls),
        append([[T0], Es, Rs, Ls], Nouveaux),
        nb_getval(wn_termes, Acc), reverse(Nouveaux, Rev), append(Rev, Acc, Acc1), nb_setval(wn_termes, Acc1)
    ;   true
    ).

relation_wn(Sym, Enfant, PO, P, relation(Id, Espece, [Enfant, Parent], lecture, ressource_externe, P)) :-
    id_wn_n(PO, Parent),
    ( Sym == '@' -> Espece = hyperonymie ; Espece = instance ),
    id_relation(Espece, [Enfant, Parent], lecture, ressource_externe, Id).

% --- l'inventaire sur la ressource lue en entier (SPECIFICATION_K.md, § 7.1, règle 2) -------------------------------------------
%!  sens_ouverts_wordnet(+Cfg, +Cles, +Concepts, -Termes)
%   Un passage de plus sur le flux : tout synset nominal HORS de l'extrait dont un lemme a l'une des clés données (Cles : une
%   liste ordonnée de clés de recherche) est un sens ouvert, non attesté :
%       sens_ouvert_k(wordnet30, Cle, Lemme, en, 'wn30:OFFSET-n', prov(F, ligne(N), 'wn30:OFFSET-n'))
%   La mémoire reste bornée : seul l'index des clés de l'extrait est gardé.
sens_ouverts_wordnet(Cfg, Cles, Concepts, Termes) :-
    cfg_typee(Cfg, wordnet_fichier, atom, Fichier),
    list_to_ord_set(Concepts, Sel),
    findall(K-t, member(K, Cles), Ps), list_to_assoc(Ps, Index),
    id_fichier(wordnet30, Fichier, IdF),
    nb_setval(wn_ouverts, []),
    lire_lignes(fichier(Fichier), [encodage(utf8)], passe_ouverte(Sel, Index, IdF, Fichier)),
    fichiers_lus(L), memberchk(fichier_lu(Fichier, _, _), L),
    nb_getval(wn_ouverts, T0), reverse(T0, Termes),
    length(Termes, N), compter(wordnet_sens_ouverts, N).

passe_ouverte(_, _, _, _, _, Ligne) :- sub_string(Ligne, 0, 1, _, " "), !.
passe_ouverte(Sel, Index, IdF, Fichier, N, Ligne) :-
    analyser(Fichier, N, Ligne, synset(O, Mots, _, _)),
    id_wn_n(O, Concept),
    (   ord_memberchk(Concept, Sel) -> true
    ;   forall(( member(M-_, Mots), atom_string(MA, M), atomic_list_concat(Ps, '_', MA), atomic_list_concat(Ps, ' ', MA2),
                 cle_recherche(MA2, Cle), get_assoc(Cle, Index, _) ),
               (   T = sens_ouvert_k(wordnet30, Cle, MA, en, Concept, prov(IdF, ligne(N), Concept)),
                   nb_getval(wn_ouverts, Acc), nb_setval(wn_ouverts, [T|Acc]) ))
    ).
