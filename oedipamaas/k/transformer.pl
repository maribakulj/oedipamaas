:- encoding(utf8).
/*  K2, transformer (docs/SPECIFICATION_K.md, § 1, § 4). Cette opération ne raisonne pas : elle calcule des clés,
    propose des alignements par pivot, et vote. Elle n'efface jamais une forme d'origine, ne fusionne aucune entrée et ne
    donne jamais un statut autre que `proposee`.

    transformer(+Cfg, +Termes, -Resultat)
      Termes     : les termes des importeurs (ressource/6, entree/6, concept/5, relation/6, ...)
      Resultat   : les termes de la transformation :
        - les entrées, avec l'attribut `forme_suspecte` quand la forme d'origine contient un caractère de contrôle (INV-N3) ;
        - cle(Ress, Version, IdOrigine, CleRecherche, CleVote), une par entrée (§ 4) ;
        - alignement/10 : par identité du décalage OMW (WOLF) et par pivot de la traduction anglaise (DBnary) ;
        - relation(_, lexicalisation, [e(R,V,Id), Concept], alignement_automatique(Regle), ressource_externe, Prov), une
          par alignement, de statut `proposee` tant qu'aucun jugement ne la qualifie ;
        - vote/6 : un par couple (clé de vote, concept), recalculable à partir des entrées et des alignements.

    La règle du pivot de DBnary (version 0.1) : une traduction anglaise d'une entrée nominale française désigne le concept
    WordNet dont l'un des lemmes a la même clé de recherche que sa forme écrite (les traits de soulignement des
    lemmes WordNet étant des espaces). C'est une méthode automatique : `proposee`.  */
:- module(transformer, [ transformer/3, regle_pivot_dbnary/1, regle_wolf/1, cle_de_l_entree/2 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(assoc)).
:- use_module(library(ordsets)).
:- use_module(cles).
:- use_module(commun_k).
:- use_module(flux).

regle_pivot_dbnary('pivot_traduction_anglaise_0_1').
regle_wolf('identite_du_decalage_omw_0_1').

transformer(Cfg, Termes, Resultat) :-
    cfg_valeur(Cfg, pivot, Pivot),                     % wordnet30
    include([T]>>( T = entree(_, _, _, _, _, _) ), Termes, Entrees0),
    maplist(marquer_suspecte, Entrees0, Entrees),
    findall(cle(R, V, I, K, K), ( member(E, Entrees), E = entree(R, V, I, _, _, _), cle_de_l_entree(E, K) ), Cles),
    length(Cles, NC), compter(transformer_cles, NC),
    findall(S, ( member(entree(_, _, _, _, _, A), Entrees), memberchk(forme_suspecte-_, A), S = x ), Susp), length(Susp, NSusp),
    compter(transformer_formes_suspectes, NSusp),
    findall(ressource(Id, V, L, Fam, So, D), member(ressource(Id, V, L, Fam, So, D), Termes), Ress),
    versions_du_pivot(Ress, Termes, Pivot, VPivot),
    alignements_wolf(Entrees, Pivot, VPivot, AlW),
    alignements_dbnary(Entrees, Pivot, VPivot, AlD),
    append(AlW, AlD, Als),
    length(Als, NA), compter(transformer_alignements, NA),
    exiger_non_vide('INV-E1', 'alignements', NA),
    findall(R, ( member(A, Als), relation_d_alignement(A, Entrees, R) ), Rels0),
    sort(Rels0, Rels),
    votes(Als, Entrees, Ress, Cles, Votes),
    length(Votes, NV), compter(transformer_votes, NV),
    exiger_non_vide('INV-E1', 'votes', NV),
    append([Entrees, Cles, Als, Rels, Votes], Resultat).

% la version du pivot : celle de sa déclaration ; un pivot non déclaré n'est pas une erreur de la transformation (INV-R1, sur la
% référence au pivot, le dira : le validateur) : l'alignement cite alors la version de ses concepts, ou la chaîne vide
ressource_version(Ress, Id, V) :-
    (   memberchk(ressource(Id, V0, _, _, _, _), Ress) -> V = V0
    ;   V = ''
    ).

marquer_suspecte(entree(R, V, I, F, P, A), entree(R, V, I, F, P, A1)) :-
    (   forme_suspecte(F, controle(Cs)), \+ memberchk(forme_suspecte-_, A)
    ->  maplist([C, X]>>format(atom(X), 'U+~|~`0t~16r~4+', [C]), Cs, Xs),
        append(A, [forme_suspecte-Xs], A1)
    ;   A1 = A
    ).

versions_du_pivot(Ress, Termes, Pivot, V) :-
    (   memberchk(ressource(Pivot, V0, _, _, _, _), Ress) -> V = V0
    ;   member(concept(_, Pivot, V1, _, _), Termes) -> V = V1
    ;   V = ''
    ).

% --- WOLF : l'identité du décalage OMW -------------------------------------------------------------------------------
alignements_wolf(Entrees, Pivot, VPivot, Als) :-
    regle_wolf(Regle),
    findall(al(Id, wolf, V, I, Pivot, VPivot, C, alignement_automatique(Regle), proposee, []),
            ( member(entree(wolf, V, I, _, _, A), Entrees), memberchk(concept-C, A),
              id_alignement(wolf, V, I, C, Id) ),
            Als0),
    maplist([al(A, B, C, D, E, F, G, H, I, J), alignement(A, B, C, D, E, F, G, H, I, J)]>>true, Als0, Als).

id_alignement(R, V, I, C, Id) :-
    format(atom(T), '~w|~w|~w|~w', [R, V, I, C]),
    crypto_hash(T, H), id_court(H, Cc), atom_concat('aln:', Cc, Id).
crypto_hash(T, H) :- use_module(library(crypto)), crypto_data_hash(T, H, [algorithm(sha256), encoding(utf8)]).

% --- DBnary : le pivot de la traduction anglaise ------------------------------------------------------------------------
alignements_dbnary(Entrees, Pivot, VPivot, Als) :-
    regle_pivot_dbnary(Regle),
    % l'index des lemmes WordNet : clé de recherche du lemme (traits de soulignement -> espaces) -> concepts
    findall(K-C, ( member(entree(wordnet30, _, _, Lemme, _, A), Entrees), memberchk(concept-C, A),
                   atomic_list_concat(Mots, '_', Lemme), atomic_list_concat(Mots, ' ', L2), cle_recherche(L2, K) ), Ps0),
    sort(Ps0, Ps),
    list_to_assoc_multi(Ps, Index),
    % les traductions de chaque entrée nominale
    findall(E-Tr, ( member(entree(dbnary_fr, _, Tr, F, _, A), Entrees), memberchk(traduction_de-E, A), memberchk(langue-en, A),
                    atom(F) ), TrPaires),
    findall(E, ( member(entree(dbnary_fr, _, E, _, _, A), Entrees), memberchk(langue-fr, A), memberchk(categorie-noun, A) ), Es0),
    sort(Es0, Es),
    findall(al(Id, dbnary_fr, V, E, Pivot, VPivot, C, alignement_automatique(Regle), proposee, Via),
            ( member(E, Es),
              once(member(entree(dbnary_fr, V, E, _, _, _), Entrees)),
              findall(C-Tr, ( member(E-Tr, TrPaires), member(entree(dbnary_fr, _, Tr, Ft, _, _), Entrees),
                              cle_recherche(Ft, K), get_assoc(K, Index, Cs), member(C, Cs) ), CTs0),
              sort(CTs0, CTs), pairs_keys(CTs, Cs1), sort(Cs1, Cs2), member(C, Cs2),
              findall(Tr, member(C-Tr, CTs), Via0), sort(Via0, Via),
              id_alignement(dbnary_fr, V, E, C, Id) ),
            Als0),
    maplist([al(A, B, C, D, E, F, G, H, I, J), alignement(A, B, C, D, E, F, G, H, I, J)]>>true, Als0, Als).

list_to_assoc_multi(Ps, Assoc) :-
    group_pairs_by_key(Ps, Gs), list_to_assoc(Gs, Assoc).

% --- les relations de lexicalisation ---------------------------------------------------------------------------------
relation_d_alignement(alignement(_, R, V, I, _, _, C, M, _, _), Entrees, Rel) :-
    member(entree(R, V, I, _, Prov, _), Entrees), !,
    Args = [e(R, V, I), C],
    id_relation(lexicalisation, Args, M, ressource_externe, Id),
    Rel = relation(Id, lexicalisation, Args, M, ressource_externe, Prov).

% --- les votes ---------------------------------------------------------------------------------------------------------
% un vote par couple (clé de vote, concept) : toutes les entrées alignées qui donnent ce couple, et toutes leurs
% familles ; deux versions d'une même ressource forment une seule famille (par la `famille` de la ressource)
votes(Als, _Entrees, Ress, Cles, Votes) :-
    findall((K-C)-e(R, V, I),
            ( member(alignement(_, R, V, I, _, _, C, _, _, _), Als), member(cle(R, V, I, _, K), Cles) ), Ps0),
    keysort(Ps0, Ps),
    group_pairs_by_key(Ps, Gs),
    findall(vote(Id, K, C, Es, Fs, proposee),
            ( member((K-C)-Es0, Gs), sort(Es0, Es),
              findall(F, ( member(e(R, V, _), Es), famille(Ress, R, V, F) ), Fs0), sort(Fs0, Fs),
              empreinte_vote(K, C, Id) ),
            Votes),
    true.

famille(Ress, R, _, F) :- ( memberchk(ressource(R, _, _, F0, _, _), Ress) -> F = F0 ; F = inconnue ).

empreinte_vote(K, C, Id) :-
    format(atom(T), '~w|~w', [K, C]), crypto_hash(T, H), id_court(H, Cc), atom_concat('vote:', Cc, Id).
