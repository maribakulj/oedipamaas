:- encoding(utf8).
/*  K1, le lecteur de WOLF (WordNet Libre du Français, dans OMW 1.4 : fra/wn-data-fra.tab), en flux.

    Format lu (docs de OMW) : une ligne d'en-tête `# nom TAB langue TAB url TAB licence`, puis `offset-pos TAB type TAB lemme`.
    Les lignes sont séparées par LF ; un champ ne contient ni tabulation ni LF (une ligne à trois champs exactement :
    toute autre arité est une erreur de lecture, INV-R3, au lieu d'être ignorée). Les lignes hors du sous-arbre
    demandé sont comptées (wolf_lignes_hors_selection) et rapportées, jamais perdues en silence.

    Sortie : entree(wolf, V, 'offset-pos/forme', forme, prov(F, ligne(N), id), [categorie-n, type-'fra:lemma', concept-C])
    L'identité d'une entrée (§ 2.2) est le synset suivi de la forme d'origine exacte : « Chose » et « chose » sont
    deux entrées.  */
:- module(importer_wolf, [ importer_wolf/3 ]).        % +Cfg, +ConceptsSelectionnes, -Termes
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(assoc)).
:- use_module(flux).
:- use_module(commun_k).

importer_wolf(Cfg, Concepts, Termes) :-
    cfg_typee(Cfg, wolf_fichier, atom, Fichier),
    cfg_typee(Cfg, wolf_version, atom, Version),
    findall(Cle-C, ( member(C, Concepts), atom_concat('wn30:', Cle, C) ), Paires),
    list_to_assoc(Paires, Sel),
    id_fichier(wolf, Fichier, IdF),
    nb_setval(wolf_termes, []),
    lire_lignes(fichier(Fichier), [encodage(utf8)], ligne_wolf(Sel, Version, IdF, Fichier)),
    nb_getval(wolf_termes, T0), reverse(T0, Termes),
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
        ;   T = entree(wolf, Version, Id, Forme, prov(IdF, ligne(N), Id), [categorie-n, langue-fr, type-'fra:lemma', concept-Concept])
        ),
        nb_getval(wolf_termes, Acc), nb_setval(wolf_termes, [T|Acc])
    ;   compter(wolf_lignes_hors_selection)
    ).
