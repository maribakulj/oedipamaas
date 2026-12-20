/*  L'entrée du canal des sujets (docs/CANAL_SUJETS.md, § 2) : les lignes JSONL de la commande de figure, dont le canal lit seulement
    `id`, `langue`, et les déclarations : le champ `titre` ; le champ `texte` quand le genre effectif est `titre` (F-37) ; le champ
    `sujet`. Tout autre champ est ignoré (il peut être de n'importe quel type : le canal ne le lit pas).

    lire_entree_sujets(+Fichier, -Documents) : Documents = [doc(Id, Langue, Declarations)] dans l'ordre du fichier ;
    lire_entree_sujets(+Fichier, -Documents, -TexteIgnore) : de plus, TexteIgnore = le nombre de documents dont le champ `texte` (non vide)
      n'est pas une déclaration faute de champ `genre` (§ 7 ter, D11 : la lecture prudente est comptée, jamais silencieuse) ;
      Id : chaîne ou entier tels qu'écrits ; Langue : fr | en | aucune ; Declarations : [decl(Sorte, Chaine)], Sorte ∈ titre,
      titre_texte, sujet, dans cet ordre, les chaînes SANS espaces de bord (« \t\r\n »), comme la commande de figure les rend :
        titre        le champ `titre`
        titre_texte  le champ `texte` quand le genre est `titre` (§ 2, F-37), sauf s'il est identique au champ `titre` (même chaîne :
                     une seule déclaration)
        sujet        le champ `sujet`
      Une chaîne vide (après retrait des espaces de bord) ou null vaut absence. Le genre effectif est le champ `genre` du document :
      la commande de figure retombe sur son réglage --genre, que le canal n'a pas ; sans champ `genre`, `texte` n'est donc pas une
      déclaration (lecture prudente ; ces documents sont comptés : lire_entree_sujets/3).
    Une ligne fautive (JSON illisible, id absent, nul, vide ou d'un autre type que chaîne ou entier, langue ou genre inconnus, titre,
    texte ou sujet d'un autre type que chaîne) lève error(entree_sujets(Ligne, Code, Champ), Message) : aucune sortie n'est écrite
    (le schéma de sortie est fermé et n'a pas de ligne d'erreur ; pas de repli silencieux). Codes : ligne_illisible, id_manquant,
    id_invalide, champ_invalide. */
:- module(canal_sujets_entree, [lire_entree_sujets/2, lire_entree_sujets/3, declarations_du_document/3]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(commun).

lire_entree_sujets(F, Docs) :- lire_entree_sujets(F, Docs, _).

lire_entree_sujets(F, Docs, TexteIgnore) :-
    catch(lire_jsonl(F, Lignes), error(syntax_error(ligne_json(N)), _),
          throw(error(entree_sujets(N, ligne_illisible, ''), "la ligne n'est pas du JSON"))),
    maplist(document_de_ligne, Lignes, Docs, Ignores),
    sum_list(Ignores, TexteIgnore).

document_de_ligne(ligne(N, V), doc(Id, Langue, Decls), Ignore) :-
    (   is_dict(V) -> true ; throw(error(entree_sujets(N, ligne_illisible, ''), "un objet JSON est attendu")) ),
    (   get_dict(id, V, Id0), Id0 \== null -> true ; throw(error(entree_sujets(N, id_manquant, id), "id absent ou nul")) ),
    (   ( string(Id0), split_string(Id0, "", " \t\r\n", [S]), S \== "" ; integer(Id0) ) -> Id = Id0
    ;   throw(error(entree_sujets(N, id_invalide, id), "id : chaîne non vide ou entier"))
    ),
    langue(N, V, Langue),
    genre(N, V, Genre),
    texte_facultatif(N, V, titre, Titre),
    texte_facultatif(N, V, texte, Texte),
    texte_facultatif(N, V, sujet, Sujet),
    declarations_du_document(decl_champs(Titre, Texte, Genre, Sujet), _, Decls),
    (   Genre == aucun, Texte \== absent -> Ignore = 1 ; Ignore = 0 ).

langue(N, V, L) :-
    (   get_dict(langue, V, X), X \== null
    ->  (   string(X), memberchk(X, ["fr", "en"]) -> atom_string(L, X)
        ;   throw(error(entree_sujets(N, champ_invalide, langue), "langue : fr ou en"))
        )
    ;   L = aucune
    ).

genre(N, V, G) :-
    (   get_dict(genre, V, X), X \== null
    ->  (   string(X), memberchk(X, ["titre", "cartel", "notice", "description", "savant", "inconnu"]) -> atom_string(G, X)
        ;   throw(error(entree_sujets(N, champ_invalide, genre), "genre inconnu"))
        )
    ;   G = aucun
    ).

texte_facultatif(N, V, K, T) :-
    (   get_dict(K, V, X), X \== null
    ->  (   string(X) -> split_string(X, "", " \t\r\n", [T0]), ( T0 == "" -> T = absent ; T = T0 )
        ;   throw(error(entree_sujets(N, champ_invalide, K), "chaîne attendue"))
        )
    ;   T = absent
    ).

% declarations_du_document(+decl_champs(Titre, Texte, Genre, Sujet), -_, -Declarations)
declarations_du_document(decl_champs(Titre, Texte, Genre, Sujet), _, Decls) :-
    (   Titre \== absent -> D1 = [decl(titre, Titre)] ; D1 = [] ),
    (   Genre == titre, Texte \== absent, Texte \== Titre -> D2 = [decl(titre_texte, Texte)] ; D2 = [] ),
    (   Sujet \== absent -> D3 = [decl(sujet, Sujet)] ; D3 = [] ),
    append([D1, D2, D3], Decls).
