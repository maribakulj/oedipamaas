:- encoding(utf8).
/*  K1, le lecteur de WordNet 3.0 (dict/data.noun, et en option data.verb, data.adj), en flux.

    Format lu : une ligne par synset, `offset lex_filenum ss_type w_cnt (mot lex_id)* p_cnt (symbole offset pos
    source/cible)* | glose`. Les lignes de licence (qui commencent par une espace) sont comptées. Une ligne qui ne suit
    pas le format est une erreur de lecture (INV-R3) : le lecteur ne devine rien.

    L'extraction est un sous-arbre : tous les synsets nominaux des lemmes-graines (`wordnet_graines`) et leurs
    ancêtres jusqu'à la racine, par l'hyperonymie (@) et l'instance (@i). Deux passages sur le flux : le premier
    retient le seul graphe des décalages (entiers) et marque les graines, le second émet les entrées. Les deux doivent
    donner la même empreinte.

    EXTENSION D'ÉCHELLE (K « complet » ; déclarée dans la configuration, sans elle rien ne change) :
      - `config(wordnet_extraction, tout)` : tous les synsets nominaux du fichier sont l'extrait (aucune graine, aucune
        fermeture, un seul passage). Chaque terme a la même sémantique que dans le sous-arbre ; seul l'ensemble change ;
      - `config(wordnet_autres_fichiers, [f(v, Fichier), f(a, Fichier)])` : les verbes et les adjectifs (avec leurs satellites,
        `s`, rangés sous `-a` comme le font OMW et WOLF), TOUS leurs synsets. Mêmes termes
        (`concept`, `entree` avec `categorie-v|a`, lexicalisation lue d'une ressource éditoriale). Les ADVERBES ne sont pas
        lus : la catégorie `r` du noyau est la relation (`relation(_, _, W, _, _)`, les prépositions et les locutions), non
        l'adverbe, et leur donner les sens des adverbes de WordNet changerait ce que le noyau tire des mots de relation. L'hyperonymie (@) d'un
        verbe est une relation `hyperonymie` lue ; la règle de passage vers l'inclusion ne vaut que pour l'hyperonymie
        NOMINALE (son domaine, compiler.pl) : aucune inclusion verbale n'en sort. Le marqueur syntaxique d'un adjectif, `(a)`,
        `(p)` ou `(ip)`, n'est pas une partie du lemme (wninput(5WN)) : il est retiré du lemme, jamais de l'identifiant ; les
        cadres verbaux (`+ f_num w_num`) qui suivent les pointeurs d'un verbe sont lus et ignorés.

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

% wn_terme/1 et wn_ouvert/1 : l'accumulation des termes lus, dans l'ordre du flux (assertz : une accumulation par nb_setval recopie
% toute la liste à chaque ligne, ce qui est quadratique sur WordNet entier)
:- dynamic parent/3, graine/1, deja/1, wn_terme/1, wn_concept/1, wn_ouvert/1.

importer_wordnet(Cfg, Termes, Concepts) :-
    cfg_typee(Cfg, wordnet_fichier, atom, Fichier),
    cfg_typee(Cfg, wordnet_version, atom, Version),
    cfg_option(Cfg, wordnet_extraction, graines, Ext),
    must_be(oneof([graines, tout]), Ext),
    cfg_option(Cfg, wordnet_autres_fichiers, [], Autres), valider_autres(Autres),
    retractall(parent(_, _, _)), retractall(graine(_)), retractall(wn_terme(_)), retractall(wn_concept(_)),
    id_fichier(wordnet30, Fichier, IdF),
    (   Ext == graines
    ->  cfg_typee(Cfg, wordnet_graines, list(atom), Graines),
        nb_setval(wn_pas, 1),
        lire_lignes(fichier(Fichier), [encodage(utf8)], passe1(Graines, Fichier)),
        fichiers_lus(L1), memberchk(fichier_lu(Fichier, H1, _), L1),
        aggregate_all(count, graine(_), NG), compter(wordnet_graines_trouvees, NG),
        exiger_non_vide('INV-E1', 'wordnet_graines_trouvees', NG),
        cloture(Selection),
        length(Selection, NS), compter(wordnet_synsets_retenus, NS),
        exiger_non_vide('INV-E1', 'wordnet_synsets', NS),
        list_to_ord_set(Selection, Sel),
        lire_lignes(fichier(Fichier), [encodage(utf8)], passe2(Sel, Version, IdF, Fichier, n)),
        fichiers_lus(L2), memberchk(fichier_lu(Fichier, H2, _), L2),
        (   H1 == H2 -> true ; erreur_lecture('INV-R2', Fichier, 'les deux passages n ont pas lu les memes octets') ),
        findall(Id, ( member(O, Sel), id_wn_n(O, Id) ), ConceptsN)
    ;   % tout le fichier nominal : un seul passage, tous les synsets sont l'extrait
        lire_lignes(fichier(Fichier), [encodage(utf8)], passe2(tout, Version, IdF, Fichier, n)),
        findall(C, wn_concept(C), Cs0), sort(Cs0, ConceptsN),
        length(ConceptsN, NS), compter(wordnet_synsets_retenus, NS),
        exiger_non_vide('INV-E1', 'wordnet_synsets', NS)
    ),
    retractall(wn_concept(_)),
    forall(member(f(Pos, F), Autres), importer_autre(Pos, F, Version)),
    findall(C, wn_concept(C), Sup0), sort(Sup0, Sup),
    append(ConceptsN, Sup, Concepts),
    findall(T, wn_terme(T), Termes),
    retractall(parent(_, _, _)), retractall(graine(_)), retractall(wn_terme(_)), retractall(wn_concept(_)).

valider_autres(Autres) :-
    must_be(list, Autres),
    forall(member(X, Autres),
           (   X = f(Pos, F), memberchk(Pos, [v, a]), atom(F) -> true
           ;   erreur_config(wordnet_autres_fichiers, entree_mal_formee(X)) )),
    findall(P, member(f(P, _), Autres), Ps), sort(Ps, Psu), length(Ps, N), length(Psu, N1),
    (   N == N1 -> true ; erreur_config(wordnet_autres_fichiers, categorie_en_double) ).

% une catégorie hors des noms : tous ses synsets, un seul passage
importer_autre(Pos, Fichier, Version) :-
    id_fichier(wordnet30, Fichier, IdF),
    lire_lignes(fichier(Fichier), [encodage(utf8)], passe2(tout, Version, IdF, Fichier, Pos)),
    aggregate_all(count, ( wn_concept(C), sub_atom(C, _, 1, 0, Pos) ), N),
    compter(wordnet_synsets_autres_categories, N),
    exiger_non_vide('INV-E1', wordnet_synsets_autres_categories, N).

id_wn_n(O, Id) :- id_wn_pos(O, n, Id).
id_wn_pos(O, Pos, Id) :- format(atom(O8), '~|~`0t~d~8+', [O]), id_wn(O8, Pos, Id).

% --- l'analyse d'une ligne -----------------------------------------------------------------------------------------
%  synset(Offset, Mots, Parents, Glose)  ; Mots : [Mot-LexId], Parents : [Sym-Offset]
analyser(Pos, Fichier, N, Ligne, Synset) :-
    (   sub_string(Ligne, Av, 3, Ap, " | ")
    ->  sub_string(Ligne, 0, Av, _, Tete), sub_string(Ligne, _, Ap, 0, Glose0), atom_string(Glose, Glose0)
    ;   erreur_lecture('INV-R3', Fichier, ligne(N, 'séparateur de glose absent'))
    ),
    split_string(Tete, " ", "", Jetons),
    (   catch(jetons(Pos, Jetons, Offset, Mots, Ptrs), _, fail) -> true
    ;   erreur_lecture('INV-R3', Fichier, ligne(N, 'arité ou format inattendu'))
    ),
    Synset = synset(Offset, Mots, Ptrs, Glose).

% ss_type admis par catégorie : les satellites d'adjectif (s) sont des adjectifs (a)
type_ss(n, ["n"]).
type_ss(v, ["v"]).
type_ss(a, ["a", "s"]).

jetons(Pos, [Off, _Lex, Type, WCnt|R0], Offset, Mots, Ptrs) :-
    type_ss(Pos, Types), memberchk(Type, Types),
    atom_string(OffA, Off), atom_length(OffA, 8), atom_number(OffA, Offset),
    atom_concat('0x', WCnt, Hex), atom_number(Hex, NW), NW >= 1,
    mots(Pos, NW, R0, R1, Mots),
    R1 = [PCnt|R2], number_string(NP, PCnt),
    pointeurs(Pos, NP, R2, R3, Ptrs),
    cadres(Pos, R3).
mots(_, 0, R, R, []) :- !.
mots(Pos, N, [M0, Lex|R0], R, [M-LexN|Ms]) :-
    M0 \== "", atom_concat('0x', Lex, H), atom_number(H, LexN),
    sans_marqueur(Pos, M0, M), M \== "",
    N1 is N - 1, mots(Pos, N1, R0, R, Ms).

% le marqueur syntaxique d'un adjectif n'est pas une partie du lemme
sans_marqueur(a, M0, M) :-
    member(Suf, ["(ip)", "(a)", "(p)"]), string_concat(M, Suf, M0), !.
sans_marqueur(_, M, M).

pointeurs(_, 0, R, R, []) :- !.
pointeurs(Pos, N, [Sym, Off, PosP, _ST|R0], R, Ps) :-
    number_string(O, Off), atom_string(Pa, PosP),
    N1 is N - 1, pointeurs(Pos, N1, R0, R, Ps1),
    (   hyperonymie_de(Pos, Sym), Pa == Pos -> atom_string(S, Sym), Ps = [S-O|Ps1] ; Ps = Ps1 ).

% les pointeurs que l'on garde : l'hyperonymie (@) et l'instance (@i) des noms, l'hyperonymie (@) des verbes
hyperonymie_de(n, Sym) :- memberchk(Sym, ["@", "@i"]).
hyperonymie_de(v, "@").

% les cadres des verbes : `f_cnt` puis f_cnt triplets `+ f_num w_num`
cadres(v, [FCnt|R]) :- !, number_string(NF, FCnt), NF >= 0, length(R, L), L =:= 3 * NF.
cadres(_, []).

% --- le premier passage ---------------------------------------------------------------------------------------------
passe1(_, _, _N, Ligne) :-
    sub_string(Ligne, 0, 1, _, " "), !, compter(wordnet_lignes_de_licence).
passe1(Graines, Fichier, N, Ligne) :-
    analyser(n, Fichier, N, Ligne, synset(O, Mots, Ptrs, _)),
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
%  Sel : la liste ordonnée des décalages retenus, ou `tout` (aucune sélection : le fichier entier)
passe2(_, _, _, _, _, _, Ligne) :- sub_string(Ligne, 0, 1, _, " "), !.
passe2(Sel, Version, IdF, Fichier, Pos, N, Ligne) :-
    analyser(Pos, Fichier, N, Ligne, synset(O, Mots, Ptrs, Glose)),
    (   Sel == tout -> compter(wordnet_synsets_lus) ; true ),
    (   ( Sel == tout ; ord_memberchk(O, Sel) )
    ->  id_wn_pos(O, Pos, Concept),
        findall(MA, ( member(M-_, Mots), atom_string(MA, M) ), Lemmes),
        P = prov(IdF, ligne(N), Concept),
        T0 = concept(Concept, wordnet30, Version, P, [categorie-Pos, glose-Glose, lemmes-Lemmes]),
        findall(entree(wordnet30, Version, Ide, MA, prov(IdF, ligne(N), Ide), [concept-Concept, categorie-Pos, langue-en, lex_id-Lex]),
                ( member(M-Lex, Mots), atom_string(MA, M), atomic_list_concat([Concept, '/', MA], Ide) ), Es),
        findall(R, ( member(S-PO, Ptrs), relation_wn(S, Pos, Concept, PO, P, R) ), Rs),
        % la lexicalisation d'un lemme WordNet vers son synset : une lecture d'une ressource éditoriale (attestée sans jugement)
        findall(relation(RId, lexicalisation, [e(wordnet30, Version, Ide), Concept], lecture, ressource_externe, prov(IdF, ligne(N), Ide)),
                ( member(entree(_, _, Ide, _, _, _), Es),
                  id_relation(lexicalisation, [e(wordnet30, Version, Ide), Concept], lecture, ressource_externe, RId) ),
                Ls),
        append([[T0], Es, Rs, Ls], Nouveaux),
        assertz(wn_concept(Concept)),
        forall(member(T, Nouveaux), assertz(wn_terme(T)))
    ;   true
    ).

relation_wn(Sym, Pos, Enfant, PO, P, relation(Id, Espece, [Enfant, Parent], lecture, ressource_externe, P)) :-
    id_wn_pos(PO, Pos, Parent),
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
    findall(C-t, member(C, Concepts), Cps), sort(Cps, Cps1), list_to_assoc(Cps1, Sel),
    findall(K-t, member(K, Cles), Ps), list_to_assoc(Ps, Index),
    id_fichier(wordnet30, Fichier, IdF),
    retractall(wn_ouvert(_)),
    lire_lignes(fichier(Fichier), [encodage(utf8)], passe_ouverte(Sel, Index, IdF, Fichier)),
    fichiers_lus(L), memberchk(fichier_lu(Fichier, _, _), L),
    findall(T, wn_ouvert(T), Termes), retractall(wn_ouvert(_)),
    length(Termes, N), compter(wordnet_sens_ouverts, N).

passe_ouverte(_, _, _, _, _, Ligne) :- sub_string(Ligne, 0, 1, _, " "), !.
passe_ouverte(Sel, Index, IdF, Fichier, N, Ligne) :-
    analyser(n, Fichier, N, Ligne, synset(O, Mots, _, _)),
    id_wn_n(O, Concept),
    (   get_assoc(Concept, Sel, _) -> true
    ;   forall(( member(M-_, Mots), atom_string(MA, M), atomic_list_concat(Ps, '_', MA), atomic_list_concat(Ps, ' ', MA2),
                 cle_recherche(MA2, Cle), get_assoc(Cle, Index, _) ),
               assertz(wn_ouvert(sens_ouvert_k(wordnet30, Cle, MA, en, Concept, prov(IdF, ligne(N), Concept)))))
    ).
