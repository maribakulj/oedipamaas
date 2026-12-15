/*  Tire d'un registre des défauts de la ressource Iconclass (registre.jsonl) le fichier de faits que lit la correction C14 de la
    compilation (fidelite:corriger_defauts/2 ; docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md, § 8).
        swipl outils/requetes/defauts_ressource.pl REGISTRE.jsonl BASE [--version=V]
    Écrit BASE/defauts_ressource.pl (module defauts_ressource) :
        version_registre(Version, Sha256DuJsonl)           la version du registre et le sha256 des octets de REGISTRE.jsonl
        defaut_ressource(Notation, Langue, Id, Categorie)  une ligne (notation, langue) dont le libellé est un défaut établi
        defaut_ecarte(Id, Notation, Langue, Motif)         une entrée retenue par sa catégorie mais écartée pour sa nature (voir plus bas)
        bilan_registre(bilan(Entrees, Retenus, ExclusParCategorie, EcartesParMotif))
    Version : l'option --version, sinon le fichier VERSION à côté de REGISTRE.jsonl ; ni l'un ni l'autre : erreur.

    Ce qui est retenu (défauts ÉTABLIS, localisés à la ligne notation × langue) :
      - la catégorie est erreur_confirmee, erreur_de_langue ou erreur_de_traduction. Les anomalie_suspectee, ambiguite_du_referentiel
        et divergence_semantique ne sont pas des défauts établis : exclues, et comptées par catégorie ;
      - la langue est l'une des `langues` de l'entrée (code de l'énumération du schéma, en minuscules) ; pour cette langue, le texte original
        défectueux (textes_originaux de rôle « concerne », de la langue et de la notation de l'entrée) est le LIBELLÉ (fichier d'un dossier
        txt/), pas un mot clé (dossier kw/). Si l'entrée a des textes txt/ et kw/ dans la même langue, seuls les txt/ comptent. Une clé écrite
        deux fois avec deux textes différents (doublon contradictoire) est RETENUE : le chargeur fusionne les deux libellés (libelles_lus.pl)
        et le libellé lu est contaminé. Sont écartées et listées (defaut_ecarte/4), sans être devinées :
          doublon_identique       la clé est écrite deux fois avec le même texte : le libellé n'est pas fautif ;
          mot_cle_seulement       le seul texte défectueux est un mot clé ;
          texte_absent            aucun texte défectueux de cette langue ;
          fichier_inconnu         un fichier qui n'est ni un libellé (txt/) ni un mot clé (kw/).
    Pas de repli silencieux : une ligne illisible (ou suivie d'octets après l'objet JSON), une entrée mal formée, une langue hors de
    l'énumération du schéma, un identifiant en double, un ensemble de défauts retenus vide lèvent une erreur. La sortie est
    déterministe (triée, sans date).  */
:- initialization(main, main).
:- prolog_load_context(directory, D), atom_concat(D, '/../../oedipamaas/socle', S), asserta(user:file_search_path(socle, S)).
:- use_module(socle(empreinte_code), [sha256_fichier/2]).
:- use_module(library(json)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(error)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(option)).
:- use_module(library(yall)).

langues_du_schema([cz, de, en, es, fi, fr, hu, it, jp, nl, pl, pt, zh]).      % l'énumération de schema.json
categories_etablies([erreur_confirmee, erreur_de_langue, erreur_de_traduction]).
categories([erreur_confirmee, anomalie_suspectee, erreur_de_langue, divergence_semantique, erreur_de_traduction, ambiguite_du_referentiel]).

main :-
    current_prolog_flag(argv, Argv),
    partition([A]>>sub_atom(A, 0, _, _, '--'), Argv, Flags, Pos),
    (   Pos = [Registre, Base] -> true
    ;   throw(error(domain_error(arguments, Argv),
                    context(main/0, 'usage : defauts_ressource.pl REGISTRE.jsonl BASE [--version=V]')))
    ),
    (   Flags = [] -> Version0 = depuis_fichier
    ;   Flags = [F], atom_concat('--version=', V0, F), V0 \== '' -> Version0 = V0
    ;   throw(error(domain_error(options, Flags), context(main/0, 'seule l''option --version=V est connue')))
    ),
    must_be(atom, Registre), must_be(atom, Base),
    (   exists_file(Registre) -> true ; existence_error(file, Registre) ),
    (   exists_directory(Base) -> true ; existence_error(directory, Base) ),
    version_du_registre(Version0, Registre, Version),
    lire_registre(Registre, Entrees),
    sha256_fichier(Registre, Sha),
    classer(Entrees, Retenus, Exclus, Ecartes),
    (   Retenus == [] -> throw(error(existence_error(defauts_retenus, Registre),
                                     context(main/0, 'le registre ne donne aucun défaut établi : refus de produire un fichier vide'))) ; true ),
    directory_file_path(Base, 'defauts_ressource.pl', Sortie),
    ecrire(Sortie, Version, Sha, Entrees, Retenus, Exclus, Ecartes),
    length(Entrees, NE), length(Retenus, NR), length(Ecartes, NEc),
    format(user_error, "registre ~w (sha256 ~w) : ~d entrées, ~d défauts établis, ~d écartés, exclus par catégorie ~w~n",
           [Version, Sha, NE, NR, NEc, Exclus]),
    format(user_error, "écrit : ~w~n", [Sortie]).

version_du_registre(depuis_fichier, Registre, Version) :- !,
    file_directory_name(Registre, D), directory_file_path(D, 'VERSION', F),
    (   exists_file(F) -> true
    ;   throw(error(existence_error(file, F), context(main/0, 'la version du registre : fichier VERSION à côté du registre, ou --version=V')))
    ),
    read_file_to_string(F, S, []), split_string(S, "", " \n\r\t", [Texte]),
    (   re_version(Texte) -> atom_string(Version, Texte) ; domain_error(version_semver, Texte) ).
version_du_registre(V, _, V) :- ( re_version(V) -> true ; domain_error(version_semver, V) ).

re_version(T) :- atomic(T), split_string(T, ".", "", Ps), length(Ps, 3), forall(member(P, Ps), ( P \== "", number_string(_, P), \+ sub_string(P, _, _, _, "-") )).

% lire_registre(+Fichier, -Entrees) : une entrée JSON par ligne, ordre du fichier ; toute ligne illisible est une erreur
lire_registre(F, Entrees) :-
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_lignes(S, 1, Entrees), close(S)),
    (   Entrees == [] -> throw(error(existence_error(entrees, F), context(lire_registre/2, 'registre vide'))) ; true ),
    maplist(valider, Entrees),
    findall(Id, ( member(E, Entrees), Id = E.id ), Ids),
    msort(Ids, Tri), sort(Ids, Uniques),
    (   length(Tri, L), length(Uniques, L) -> true
    ;   throw(error(domain_error(identifiants_uniques, Ids), context(lire_registre/2, 'identifiant en double'))) ).

lire_lignes(S, N, Es) :-
    read_line_to_string(S, L),
    (   L == end_of_file -> Es = []
    ;   split_string(L, "", " \t\r", [T]),
        (   T == "" -> N1 is N + 1, lire_lignes(S, N1, Es)
        ;   catch(( open_string(T, SL), json_read_dict(SL, E, []), reste_vide(SL), close(SL) ), Err,
                  throw(error(syntax_error(ligne_json(N)), context(lire_registre/2, Err)))),
            Es = [E|Es1], N1 is N + 1, lire_lignes(S, N1, Es1)
        )
    ).

% après l'objet JSON d'une ligne : rien d'autre que des blancs
reste_vide(S) :-
    read_string(S, _, Reste),
    (   split_string(Reste, "", " \t\r\n", [""]) -> true
    ;   throw(error(syntax_error(octets_apres_l_objet_json), context(reste_vide/1, Reste))) ).

valider(E) :-
    is_dict(E),
    forall(member(K, [id, notation, langues, categorie, textes_originaux]),
           ( get_dict(K, E, _) -> true ; throw(error(existence_error(champ, K), context(valider/1, E))) )),
    must_be(string, E.id), must_be(string, E.notation), must_be(list(string), E.langues),
    ( E.langues \== [] -> true ; domain_error(langues_non_vide, E.id) ),
    langues_du_schema(Ls),
    forall(member(LS, E.langues), ( atom_string(La, LS), ( memberchk(La, Ls) -> true ; domain_error(langue_du_schema, LS) ) )),
    must_be(list(dict), E.textes_originaux),
    atom_string(Cat, E.categorie), categories(Cs), must_be(oneof(Cs), Cat),
    forall(member(T, E.textes_originaux),
           ( forall(member(K, [langue, notation, texte, fichier, ligne, role]),
                    ( get_dict(K, T, _) -> true ; throw(error(existence_error(champ, K), context(valider/1, E.id))) )),
             must_be(string, T.langue), atom_string(LT, T.langue),
             ( memberchk(LT, Ls) -> true ; domain_error(langue_du_schema, T.langue) ),
             must_be(string, T.notation), must_be(string, T.texte), must_be(string, T.fichier),
             must_be(string, T.role) )).

% classer(+Entrees, -Retenus, -Exclus, -Ecartes)
%   Retenus  [Notation-Langue-Id-Categorie] triés
%   Exclus   [Categorie-Nombre] : les entrées dont la catégorie n'établit pas un défaut
%   Ecartes  [Id-Notation-Langue-Motif] triés
classer(Entrees, Retenus, Exclus, Ecartes) :-
    categories_etablies(Etablies),
    findall(Cat, ( member(E, Entrees), atom_string(Cat, E.categorie), \+ memberchk(Cat, Etablies) ), Cs0),
    msort(Cs0, Cs1), clumped(Cs1, Exclus),
    findall(Res, ( member(E, Entrees), atom_string(Cat, E.categorie), memberchk(Cat, Etablies),
                   member(LS, E.langues), atom_string(L, LS),
                   decider(E, L, Cat, Res) ),
            Resultats),
    findall(N-L-I-C, member(retenu(N, L, I, C), Resultats), Rs0), sort(Rs0, Retenus),
    findall(I-N-L-M, member(ecarte(I, N, L, M), Resultats), Es0), sort(Es0, Ecartes).

decider(E, L, Cat, Res) :-
    atom_string(N, E.notation), atom_string(Id, E.id),
    decision(E, L, D),
    (   D == retenu -> Res = retenu(N, L, Id, Cat) ; D = ecarte(Motif), Res = ecarte(Id, N, L, Motif) ).

% decision(+Entree, +Langue, -Retenu | ecarte(Motif)) : lit les textes défectueux de cette langue et de cette notation
decision(E, L, D) :-
    atom_string(L, LS),
    findall(T, ( member(T, E.textes_originaux), T.role == "concerne", T.langue == LS, T.notation == E.notation ), Ts0),
    % les textes de libellé priment : un mot clé de la même langue ne rend pas l'entrée indécidable
    include([T]>>nature_fichier(T, libelle), Ts0, Libelles),
    (   Ts0 == [] -> D = ecarte(texte_absent)
    ;   Libelles \== [] ->
        findall(Tx, ( member(T, Libelles), Tx = T.texte ), Txs0), sort(Txs0, Txs),
        (   Libelles = [_, _|_], Txs = [_] -> D = ecarte(doublon_identique)
        ;   D = retenu
        )
    ;   forall(member(T, Ts0), nature_fichier(T, mot_cle)) -> D = ecarte(mot_cle_seulement)
    ;   D = ecarte(fichier_inconnu)
    ).

nature_fichier(T, N) :-
    (   sub_string(T.fichier, _, _, _, "/txt/") -> N = libelle
    ;   sub_string(T.fichier, _, _, _, "/kw/") -> N = mot_cle
    ;   N = inconnu
    ).

ecrire(Sortie, Version, Sha, Entrees, Retenus, Exclus, Ecartes) :-
    length(Entrees, NE), length(Retenus, NR),
    atom_concat(Sortie, '.tmp', Tmp),
    setup_call_cleanup(open(Tmp, write, S, [encoding(utf8)]),
        ( format(S, "/*  Défauts établis de la ressource Iconclass, tirés du registre par outils/requetes/defauts_ressource.pl.~n", []),
          format(S, "    Fichier produit : ne pas le modifier ; les données originales de la ressource ne sont pas touchées.  */~n", []),
          format(S, ":- module(defauts_ressource, [version_registre/2, defaut_ressource/4, defaut_ecarte/4, bilan_registre/1]).~n", []),
          format(S, ":- encoding(utf8).~n", []),
          % dynamiques : un prédicat exporté sans clause (aucune entrée écartée) se charge sans message et échoue
          format(S, ":- dynamic defaut_ressource/4, defaut_ecarte/4.~n~n", []),
          format(S, "version_registre(~q, ~q).~n~n", [Version, Sha]),
          forall(member(N-L-I-C, Retenus), format(S, "defaut_ressource(~q, ~q, ~q, ~q).~n", [N, L, I, C])),
          format(S, "~n", []),
          forall(member(I-N-L-M, Ecartes), format(S, "defaut_ecarte(~q, ~q, ~q, ~q).~n", [I, N, L, M])),
          findall(M, member(_-_-_-M, Ecartes), Ms0), msort(Ms0, Ms1), clumped(Ms1, EcM),
          format(S, "~nbilan_registre(bilan(~q, ~q, ~q, ~q)).~n", [NE, NR, Exclus, EcM])),
        close(S)),
    rename_file(Tmp, Sortie).
