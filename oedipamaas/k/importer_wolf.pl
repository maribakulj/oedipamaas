:- encoding(utf8).
/*  K1, le lecteur de WOLF (WordNet Libre du Français, dans OMW 1.4 : fra/wn-data-fra.tab), en flux.

    Format lu (docs de OMW) : une ligne d'en-tête `# nom TAB langue TAB url TAB licence`, puis `offset-pos TAB type TAB lemme`.
    Les lignes sont séparées par LF ; un champ ne contient ni tabulation ni LF (une ligne à trois champs exactement :
    toute autre arité est une erreur de lecture, INV-R3, au lieu d'être ignorée). Les lignes hors du sous-arbre
    demandé sont comptées (wolf_lignes_hors_selection) et rapportées, jamais perdues en silence.

    Sortie : entree(wolf, V, 'offset-pos/forme', forme, prov(F, ligne(N), id), [categorie-n, type-'fra:lemma', concept-C])
    L'identité d'une entrée (§ 2.2) est le synset suivi de la forme d'origine exacte : « Chose » et « chose » sont
    deux entrées.

    `config(sens_ouverts_categories, [n, v, a])` (défaut : [n], le comportement de la verticale) : les sens ouverts (sens_ouverts_wolf/4) se
    cherchent dans les lignes de ces catégories (le suffixe du synset). graines_wolf/3 : les synsets que visent les formes dont la clé est une graine.  */
:- module(importer_wolf, [ importer_wolf/3, sens_ouverts_wolf/4, graines_wolf/3 ]).        % +Cfg, +ConceptsSelectionnes, -Termes
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(assoc)).
:- use_module(library(error)).
:- use_module(flux).
:- use_module(commun_k).
:- use_module(cles).

% l'accumulation dans l'ordre du flux : assertz, non nb_setval (qui recopie toute la liste à chaque ligne : quadratique)
:- dynamic wolf_terme/1, wolf_ouvert/1.

importer_wolf(Cfg, Concepts, Termes) :-
    cfg_typee(Cfg, wolf_fichier, atom, Fichier),
    cfg_typee(Cfg, wolf_version, atom, Version),
    findall(Cle-C, ( member(C, Concepts), atom_concat('wn30:', Cle, C) ), Paires),
    list_to_assoc(Paires, Sel),
    id_fichier(wolf, Fichier, IdF),
    retractall(wolf_terme(_)),
    lire_lignes(fichier(Fichier), [encodage(utf8)], ligne_wolf(Sel, Version, IdF, Fichier)),
    findall(T, wolf_terme(T), Termes), retractall(wolf_terme(_)),
    length(Termes, N), exiger_non_vide('INV-E1', 'wolf_entrees', N).

ligne_wolf(_, _, _, Fichier, 1, Ligne) :- !,
    (   sub_string(Ligne, 0, 1, _, "#") -> compter(wolf_lignes_entete)
    ;   erreur_lecture('INV-R3', Fichier, ligne(1, 'en-tête attendu'))
    ).
ligne_wolf(Sel, Version, IdF, Fichier, N, Ligne) :-
    compter(wolf_lignes_lues),
    split_string(Ligne, "\t", "", Champs),
    (   Champs = [Syn, Type, Lemme] -> true
    ;   length(Champs, K), erreur_lecture('INV-R3', Fichier, ligne(N, arite(K, attendu(3))))
    ),
    (   Type == "fra:lemma" -> true
    ;   atom_string(TA, Type), erreur_lecture('INV-R3', Fichier, ligne(N, type_inattendu(TA)))
    ),
    atom_string(SynA, Syn),
    (   get_assoc(SynA, Sel, Concept)
    ->  atom_string(Forme, Lemme),
        format(atom(Id), '~w/~w', [SynA, Forme]),
        (   forme_blanche(Forme)
        ->  % INV-E2 : jamais une entrée vide ; la violation porte la ligne lue
            violation_e2(prov(IdF, ligne(N), Id), forme_vide_ou_blanche, T), compter(wolf_formes_vides)
        ;   sub_atom(SynA, _, 1, 0, Cat),            % la catégorie est celle du synset (n, et v, a, r quand WordNet les a lus)
            T = entree(wolf, Version, Id, Forme, prov(IdF, ligne(N), Id), [categorie-Cat, langue-fr, type-'fra:lemma', concept-Concept])
        ),
        assertz(wolf_terme(T))
    ;   compter(wolf_lignes_hors_selection)
    ).

% --- l'inventaire sur la ressource lue en entier (SPECIFICATION_K.md, § 7.1, règle 2) -------------------------------------------
%!  sens_ouverts_wolf(+Cfg, +Cles, +Concepts, -Termes)
%   Un passage de plus sur le flux : toute ligne nominale de WOLF HORS de l'extrait dont la forme a l'une des clés données
%   (Cles : une liste ordonnée de clés de recherche) est un sens ouvert, non attesté. C'est le cas de « félin » en 00901476-n, hors
%   de l'extrait. Seul l'index des clés est gardé en mémoire.
%       sens_ouvert_k(wolf, Cle, Forme, fr, 'wn30:SYNSET-n', prov(F, ligne(N), 'SYNSET-n/forme'))
sens_ouverts_wolf(Cfg, Cles, Concepts, Termes) :-
    cfg_typee(Cfg, wolf_fichier, atom, Fichier),
    cfg_option(Cfg, sens_ouverts_categories, [n], Cats), must_be(list(oneof([n, v, a])), Cats),
    nb_setval(wolf_ouvert_categories, Cats),
    findall(Cle-C, ( member(C, Concepts), atom_concat('wn30:', Cle, C) ), Paires), list_to_assoc(Paires, Sel),
    findall(K-t, member(K, Cles), Ps), list_to_assoc(Ps, Index),
    id_fichier(wolf, Fichier, IdF),
    retractall(wolf_ouvert(_)),
    lire_lignes(fichier(Fichier), [encodage(utf8)], ligne_ouverte(Sel, Index, IdF, Fichier)),
    findall(T, wolf_ouvert(T), Termes), retractall(wolf_ouvert(_)),
    length(Termes, N), compter(wolf_sens_ouverts, N).

ligne_ouverte(_, _, _, _, 1, _) :- !.
ligne_ouverte(Sel, Index, IdF, Fichier, N, Ligne) :-
    split_string(Ligne, "\t", "", Champs),
    (   Champs = [Syn, _, Lemme] -> true ; length(Champs, K), erreur_lecture('INV-R3', Fichier, ligne(N, arite(K, attendu(3)))) ),
    atom_string(SynA, Syn),
    (   get_assoc(SynA, Sel, _) -> true
    ;   nb_getval(wolf_ouvert_categories, Cats),
        sub_atom(SynA, _, 2, 0, Suffixe), atom_concat('-', Cat, Suffixe), memberchk(Cat, Cats),   % la catégorie nominale par défaut (K:sens(n, ...))
        atom_string(Forme, Lemme), \+ forme_blanche(Forme),
        cle_recherche(Forme, Cle), get_assoc(Cle, Index, _)
    ->  atom_concat('wn30:', SynA, Concept), format(atom(Id), '~w/~w', [SynA, Forme]),
        T = sens_ouvert_k(wolf, Cle, Forme, fr, Concept, prov(IdF, ligne(N), Id)),
        assertz(wolf_ouvert(T))
    ;   true
    ).

% --- la lecture des graines (perimetre_graines.pl) ------------------------------------------------------------------------------
%!  graines_wolf(+Cfg, +ClesFr, -Concepts)
%   Un passage sur le fichier, sans rien émettre de K : les concepts `wn30:SYNSET` (tous suffixes) dont une forme non blanche a l'une des clés
%   de ClesFr (une liste ordonnée de clés de recherche). Seul l'index des clés est gardé en mémoire.
:- dynamic wolf_graine/1.
graines_wolf(Cfg, Cles, Concepts) :-
    cfg_typee(Cfg, wolf_fichier, atom, Fichier),
    findall(K-t, member(K, Cles), Ps), list_to_assoc(Ps, Index),
    retractall(wolf_graine(_)),
    lire_lignes(fichier(Fichier), [encodage(utf8)], ligne_graine(Index, Fichier)),
    findall(C, wolf_graine(C), C0), sort(C0, Concepts), retractall(wolf_graine(_)).

ligne_graine(_, _, 1, _) :- !.
ligne_graine(Index, Fichier, N, Ligne) :-
    split_string(Ligne, "\t", "", Champs),
    (   Champs = [Syn, _, Lemme] -> true ; length(Champs, K), erreur_lecture('INV-R3', Fichier, ligne(N, arite(K, attendu(3)))) ),
    atom_string(Forme, Lemme),
    (   \+ forme_blanche(Forme), cle_recherche(Forme, Cle), get_assoc(Cle, Index, _)
    ->  atom_string(SynA, Syn), atom_concat('wn30:', SynA, Concept),
        ( wolf_graine(Concept) -> true ; assertz(wolf_graine(Concept)) )
    ;   true
    ).
