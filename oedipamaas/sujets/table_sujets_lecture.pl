/*  Le chargement de la table des sujets (table_sujets.pl + table_sujets.manifeste.json, docs/CANAL_SUJETS.md, § 3).

    charger_table(+Dossier) : lit les deux fichiers, vérifie que l'empreinte du manifeste est celle du fichier lu (une table dont le
    manifeste ne la décrit pas est refusée : erreur), puis indexe chaque libellé par sa forme normalisée (normalisation_declaree.pl,
    appliquée aux libellés de la table comme à la déclaration). Une table vide (aucun libellé) est acceptée si elle est cohérente avec
    son manifeste : toute déclaration y est alors non_resolu (X0 rejoue le canal sur une table vide). Un fichier absent, un terme
    inattendu, un manifeste incomplet ou incohérent sont des erreurs.

    Après le chargement :
      entree_de_forme(?Forme, ?Entree)       Entree = e(Source, Id, Langue, Libelle, Notation) : Source : iconclass | wikidata ;
                                             Id : la notation (L1) ou le QID (L2) ; Langue : fr | en ; Libelle : la chaîne d'origine
      cle_de_personnage(?FormePliee, ?Notation, ?Cle)   la clé d'une notation 11H(CLE) / 11HH(CLE) : FormePliee = la clé normalisée (§ 4)
                                             puis pliée (minuscules, accents ôtés : normalisation_declaree:plier_accents/2) ; Cle : la
                                             clé telle qu'écrite par Iconclass. Une clé n'a pas de langue : la provenance d'une égalité
                                             avec elle porte la langue de la déclaration (§ 7 ter, D2), jamais « mul »
      variante_de_forme(?Forme, ?Entree)     Entree = e(iconclass_variante, Ligne, Langue, Forme0, Notation) : les variantes de nom de la
                                             ressource déclarée L1v (§ 7 ter, D18), indexées à part : elles ne sont ni des libellés (entree_de_forme/2)
                                             ni des clés de personnage
      reference_de_notation(?Cle, ?Chap, ?Vers, ?Notation, ?Langue, ?Libelle)
      notation_personnage(?Notation)
      info_table(-Info)                      Info = info(ShaTable, EmpreinteExclusions, NbL1, NbL2)
    Le manifeste exigé : type « table_sujets », table.sha256, exclusions.empreinte (64 hexadécimaux) ; si comptes.libelles_l1 et
    comptes.libelles_l2 y sont, ils doivent égaler les comptes du fichier. Une table qui porte des variantes L1v (D18) doit les déclarer au
    manifeste (comptes.variantes_l1v, égal au compte du fichier, et sources.variantes_l1v.sha256) ; l'inverse vaut aussi.
    Chargement refusé (SPEC_CORRECTION_L1V v0.5, § 3 quater) : dès l'appel, les variantes d'une table antérieure sont retirées, et
    après un échec ou une erreur aucune variante de la table refusée ne reste. Les autres faits ne sont pas concernés par cette règle :
    une erreur détectée avant la lecture de la table (fichier, manifeste, empreinte) laisse ceux de la table antérieure ; une erreur
    détectée ensuite laisse ceux de la table refusée, sans info_table/1. */
:- module(canal_sujets_table,
          [ charger_table/1, entree_de_forme/2, variante_de_forme/2, cle_de_personnage/3, reference_de_notation/6, notation_personnage/1, info_table/1,
            notation_est_personnage/1 ]).
:- encoding(utf8).
:- use_module(library(json)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(library(pcre)).
:- use_module(commun).
:- use_module(normalisation_declaree).

:- dynamic variante_/2, entree_/2, cle_perso_/3, ref_not_/6, perso_/1, info_/4.

notation_est_personnage(N) :- atom(N), re_match("^11HH?\\([^()]+\\)$", N), \+ sub_atom(N, _, _, _, '(...)').

entree_de_forme(F, E) :- entree_(F, E).
variante_de_forme(F, E) :- variante_(F, E).
cle_de_personnage(F, N, Cle) :- cle_perso_(F, N, Cle).
reference_de_notation(C, Ch, V, N, L, Lib) :- ref_not_(C, Ch, V, N, L, Lib).
notation_personnage(N) :- perso_(N).
info_table(info(S, X, A, B)) :- info_(S, X, A, B), !.

% aucune variante antérieure ni refusée ne reste active (§ 3 quater) ; l'erreur du chargement est relancée telle quelle
charger_table(Dossier) :-
    retirer_variantes,
    (   catch(lire_table(Dossier), E, ( retirer_variantes, throw(E) )) -> true
    ;   retirer_variantes, fail
    ).

retirer_variantes :- retractall(variante_(_, _)).

lire_table(Dossier) :-
    must_be(atom, Dossier),
    (   exists_directory(Dossier) -> true ; existence_error(directory, Dossier) ),
    directory_file_path(Dossier, 'table_sujets.pl', FT),
    directory_file_path(Dossier, 'table_sujets.manifeste.json', FM),
    (   exists_file(FT) -> true ; existence_error(file, FT) ),
    (   exists_file(FM) -> true ; existence_error(file, FM) ),
    lire_manifeste(FM, M),
    sha256_fichier(FT, Sha),
    get_dict(table, M, TM), get_dict(sha256, TM, ShaM),
    (   ShaM == Sha -> true
    ;   throw(error(domain_error(table_conforme_au_manifeste, FT),
                    context(charger_table/1, "l'empreinte du fichier ne vaut pas celle du manifeste")))
    ),
    retractall(entree_(_, _)), retractall(cle_perso_(_, _, _)), retractall(ref_not_(_, _, _, _, _, _)),
    retractall(perso_(_)), retractall(info_(_, _, _, _)),
    setup_call_cleanup(open(FT, read, S, [encoding(utf8)]), lire_faits(S, FT, 0, NL1, 0, NL2), close(S)),
    verifier_comptes(M, NL1, NL2),
    verifier_variantes(M),
    string_concat_exclusions(M, Emp),
    assertz(info_(Sha, Emp, NL1, NL2)).

lire_manifeste(FM, M) :-
    setup_call_cleanup(open(FM, read, S, [encoding(utf8)]), catch(json_read_dict(S, M0, []), E, throw(error(syntax_error(manifeste_json), context(charger_table/1, E)))), close(S)),
    (   is_dict(M0), get_dict(type, M0, "table_sujets"), get_dict(table, M0, T), is_dict(T), get_dict(sha256, T, Sh), hexa64(Sh),
        get_dict(exclusions, M0, X), is_dict(X), get_dict(empreinte, X, Ex), hexa64(Ex)
    ->  M = M0
    ;   throw(error(domain_error(manifeste_de_table, FM), context(charger_table/1, 'type, table.sha256 et exclusions.empreinte sont exigés')))
    ).

hexa64(S) :- string(S), re_match("^[0-9a-f]{64}$", S).

string_concat_exclusions(M, Emp) :- Emp = M.exclusions.empreinte.

verifier_comptes(M, NL1, NL2) :-
    (   get_dict(comptes, M, C), is_dict(C)
    ->  (   get_dict(libelles_l1, C, N1), N1 \== NL1 -> throw(error(domain_error(comptes_conformes_au_manifeste, libelles_l1), context(charger_table/1, N1-NL1))) ; true ),
        (   get_dict(libelles_l2, C, N2), N2 \== NL2 -> throw(error(domain_error(comptes_conformes_au_manifeste, libelles_l2), context(charger_table/1, N2-NL2))) ; true )
    ;   true
    ).

% D18 : des variantes dans le fichier si et seulement si le manifeste les déclare (avec l'empreinte de la ressource), au même compte
verifier_variantes(M) :-
    findall(x, variante_(_, _), Xs), length(Xs, NIndexees),
    (   get_dict(sources, M, S), is_dict(S), get_dict(variantes_l1v, S, V)
    ->  (   is_dict(V), get_dict(sha256, V, H), hexa64(H), get_dict(comptes, M, C), is_dict(C), get_dict(variantes_l1v, C, N), N == NIndexees
        ->  true
        ;   throw(error(domain_error(variantes_conformes_au_manifeste, NIndexees),
                        context(charger_table/1, 'sources.variantes_l1v.sha256 et comptes.variantes_l1v sont exigés')))
        )
    ;   NIndexees == 0 -> true
    ;   throw(error(domain_error(variantes_declarees_au_manifeste, NIndexees),
                    context(charger_table/1, 'la table porte des variantes L1v que son manifeste ne déclare pas')))
    ).

lire_faits(S, F, A1, N1, A2, N2) :-
    catch(read_term(S, T, [double_quotes(string)]), E, throw(error(syntax_error(table_sujets), context(charger_table/1, F-E)))),
    (   T == end_of_file -> N1 = A1, N2 = A2
    ;   fait(T, F, A1, B1, A2, B2), lire_faits(S, F, B1, N1, B2, N2)
    ).

fait(table_sujets_format('1'), _, A1, A1, A2, A2) :- !.
fait(libelle(La, Lib, N), _, A1, B1, A2, A2) :-
    atom(La), string(Lib), atom(N), !,
    B1 is A1 + 1,
    indexer(iconclass, N, La, Lib, N).
fait(libelle_wikidata(Q, La, T, Lib, N), _, A1, A1, A2, B2) :-
    atom(Q), atom(La), memberchk(T, [label, alias]), string(Lib), atom(N), !,
    B2 is A2 + 1,
    indexer(wikidata, Q, La, Lib, N).
fait(variante_iconclass(Ligne, La, Forme0, N), _, A1, A1, A2, A2) :-
    integer(Ligne), Ligne > 0, memberchk(La, [fr, en]), string(Forme0), atom(N),
    normaliser(Forme0, norm(Forme, _, _, _)), Forme \== "", !,
    assertz(variante_(Forme, e(iconclass_variante, Ligne, La, Forme0, N))).
fait(personnage(N, Cle), _, A1, A1, A2, A2) :-
    atom(N), string(Cle), notation_est_personnage(N), !,
    assertz(perso_(N)),
    normaliser(Cle, norm(Forme, _, _, _)),
    (   Forme == "" -> true ; plier_accents(Forme, Plie), assertz(cle_perso_(Plie, N, Cle)) ).
fait(reference_notation(C, Ch, V, N, La, Lib), _, A1, A1, A2, A2) :-
    atom(C), atom(Ch), atom(V), atom(N), atom(La), string(Lib), !,
    assertz(ref_not_(C, Ch, V, N, La, Lib)).
fait(T, F, _, _, _, _) :-
    throw(error(domain_error(fait_de_table, T), context(charger_table/1, F))).

indexer(Source, Id, La, Lib, N) :-
    normaliser(Lib, norm(Forme, _, _, _)),
    (   Forme == "" -> true ; assertz(entree_(Forme, e(Source, Id, La, Lib, N))) ).
