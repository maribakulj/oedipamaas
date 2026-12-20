/*  Les correspondances (docs/CANAL_SUJETS.md, § 7 ; docs/CHANTIER_R.md, § 3, CR-LIENS) : un outil séparé, en aval. Il lit une sortie de
    figure (JSONL de la commande de figure) et une sortie de sujets du MÊME lot (mêmes `document`), et écrit, pour chaque code de
    figure et chaque désignation d'un même document, correspondance(IdFigure, IdSujet, Relation, Calcul).

      IdFigure   « <document>/fig/<n> » : n = rang (à partir de 1) du code dans `codes` de la sortie de figure ;
      IdSujet    l'identifiant de la désignation (« <document>/sujet/<n> ») ;
      Relation   meme_code           le code de figure est une notation désignée ;
                 code_plus_general   le code de figure est un ancêtre d'une notation désignée ;
                 code_plus_specifique  une notation désignée est un ancêtre du code de figure ;
                 sans_rapport_etabli aucune des trois (y compris une désignation non_resolu, qui n'a aucune notation) ;
      Calcul     la seule hiérarchie d'Iconclass : les préfixes de notation, clés comprises (A est ancêtre de B si A est un préfixe
                 propre de B : « 71C13 » de « 71C131 », « 25F23 » de « 25F23(LION) », « 11H » de « 11H(JEROME) » ; jamais l'inverse,
                 jamais un préfixe qui coupe une parenthèse : les notations sont des chaînes entières).
    Une désignation `ambigu` a plusieurs notations : chacune qui se rapporte au code donne sa correspondance (même IdFigure, même
    IdSujet, Calcul différent) ; si aucune ne s'y rapporte, une seule correspondance sans_rapport_etabli.

    Une correspondance RELIE ; elle ne change aucun statut et n'en porte aucun : ni le statut du code de figure, ni celui de la
    désignation n'y figurent (CR-LIENS). La sortie de figure ne lit jamais ce calcul ; les fichiers d'entrée ne sont pas modifiés.

    Sortie : une ligne JSONL par correspondance,
      {"canal":"correspondances","protocole_sujets":"1.0","document":D,"id_figure":..,"id_sujet":..,"relation":..,
       "calcul":{"methode":"prefixe_de_notation","notation_figure":F,"notation_sujet":N}}      (relation autre que sans_rapport)
       "calcul":{"methode":"prefixe_de_notation","notation_figure":F,"notations_sujet":[N...]}  (sans_rapport_etabli)
    plus SORTIE.manifeste.json (comptes par relation, empreintes des deux entrées).
    Pas de repli silencieux : un document présent d'un côté seulement, un document en double, une ligne de sujets non conforme au
    schéma fermé, une notation de figure illisible sont des erreurs ; une ligne de figure en erreur (`erreur` non nul) n'a aucun code. */
:- module(canal_sujets_correspondances, [calculer_correspondances/3, relation_de_notations/3, notation_ancetre/2]).
:- encoding(utf8).
:- use_module(library(json)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(commun).
:- use_module(schema_sujets).

% notation_ancetre(+A, +B) : A est un ancêtre strict de B (préfixe propre)
notation_ancetre(A, B) :- atom_length(A, LA), atom_length(B, LB), LA < LB, sub_atom(B, 0, LA, _, A).

% relation_de_notations(+CodeDeFigure, +NotationDesignee, -Relation) : sans_rapport_etabli si aucune
relation_de_notations(F, N, R) :-
    (   F == N -> R = meme_code
    ;   notation_ancetre(F, N) -> R = code_plus_general
    ;   notation_ancetre(N, F) -> R = code_plus_specifique
    ;   R = sans_rapport_etabli
    ).

calculer_correspondances(FichFigure, FichSujets, FichSortie) :-
    must_be(atom, FichFigure), must_be(atom, FichSujets), must_be(atom, FichSortie),
    lire_jsonl(FichFigure, LFig), lire_jsonl(FichSujets, LSuj),
    maplist(figure_du_document(FichFigure), LFig, Figs),
    maplist(sujets_du_document(FichSujets), LSuj, Suj),
    memes_documents(Figs, Suj),
    findall(Doc-Codes, member(fig(Doc, Codes), Figs), FigPs),
    atom_concat(FichSortie, '.partiel', Tmp),
    setup_call_cleanup(open(Tmp, write, O, [encoding(utf8)]),
                       foldl(ecrire_document(O, FigPs), Suj, [], Rels0),
                       close(O)),
    rename_file(Tmp, FichSortie),
    msort(Rels0, Rels1), clumped(Rels1, Rels),
    sha256_fichier(FichFigure, ShF), sha256_fichier(FichSujets, ShS), sha256_fichier(FichSortie, ShO),
    file_base_name(FichFigure, BF), file_base_name(FichSujets, BS), file_base_name(FichSortie, BO),
    findall(R-N, ( member(R, [meme_code, code_plus_general, code_plus_specifique, sans_rapport_etabli]),
                   ( memberchk(R-N0, Rels) -> N = N0 ; N = 0 ) ), Ps),
    Manifeste = obj([ canal-"correspondances", protocole_sujets-"1.0",
                      figure-obj([fichier-BF, sha256-ShF]), sujets-obj([fichier-BS, sha256-ShS]), sortie-obj([fichier-BO, sha256-ShO]),
                      relations-obj(Ps) ]),
    file_name_extension(Racine, _, FichSortie), atom_concat(Racine, '.manifeste.json', FM),
    ecrire_fichier_atomique(FM, [Out]>>( ecrire_json(Out, Manifeste), nl(Out) )).

% --- lecture ---------------------------------------------------------------------------------------------------------------------------
figure_du_document(F, ligne(N, V), fig(Doc, Codes)) :-
    (   is_dict(V), get_dict(document, V, Doc), ( string(Doc), Doc \== "" ; integer(Doc) ) -> true
    ;   throw(error(domain_error(ligne_de_figure, N), context(calculer_correspondances/3, F)))
    ),
    (   get_dict(codes, V, Cs), is_list(Cs) -> true
    ;   get_dict(erreur, V, Er), Er \== null -> Cs = []
    ;   throw(error(existence_error(codes, N), context(calculer_correspondances/3, F)))
    ),
    maplist(notation_du_code(F, N), Cs, Codes).

notation_du_code(F, N, C, Not) :-
    (   is_dict(C), get_dict(notation, C, S), string(S), S \== "" -> atom_string(Not, S)
    ;   throw(error(domain_error(code_de_figure, C), context(calculer_correspondances/3, F:N)))
    ).

sujets_du_document(F, ligne(N, V), suj(Doc, Ds)) :-
    valider_ligne(V, Es),
    (   Es == [] -> true ; throw(error(domain_error(ligne_de_sujets_conforme, N), context(calculer_correspondances/3, F-Es))) ),
    get_dict(document, V, Doc), get_dict(designations, V, L),
    maplist(designation_lue, L, Ds).

designation_lue(D, d(Id, Ns)) :-
    get_dict(id, D, Id), get_dict(notations, D, Ns0), maplist([S, A]>>atom_string(A, S), Ns0, Ns).

memes_documents(Figs, Suj) :-
    findall(D, member(fig(D, _), Figs), DF), findall(D, member(suj(D, _), Suj), DS),
    (   is_set(DF), is_set(DS) -> true
    ;   throw(error(domain_error(documents_distincts, DF-DS), context(calculer_correspondances/3, 'un document en double rend la jointure ambiguë')))
    ),
    sort(DF, SF), sort(DS, SS),
    (   SF == SS -> true
    ;   subtract(SF, SS, SansSujets), subtract(SS, SF, SansFigure),
        throw(error(domain_error(memes_documents, SansSujets-SansFigure), context(calculer_correspondances/3, 'la sortie de figure et la sortie de sujets ne sont pas du même lot')))
    ).

% --- calcul et écriture ----------------------------------------------------------------------------------------------------------------
ecrire_document(O, FigPs, suj(Doc, Ds), R0, R) :-
    memberchk(Doc-Codes, FigPs),
    findall(Rel-Ligne,
            ( nth1(RangF, Codes, F), format(string(IdF), "~w/fig/~d", [Doc, RangF]),
              member(d(IdS, Ns), Ds),
              correspondance(Doc, IdF, F, IdS, Ns, Rel, Ligne) ),
            Ls),
    forall(member(_-L, Ls), ( ecrire_json(O, L), nl(O) )),
    findall(Rel, member(Rel-_, Ls), Rels),
    append(R0, Rels, R).

correspondance(Doc, IdF, F, IdS, Ns, Rel, Ligne) :-
    findall(Rel0-N, ( member(N, Ns), relation_de_notations(F, N, Rel0), Rel0 \== sans_rapport_etabli ), Rs),
    (   Rs \== []
    ->  member(Rel-N, Rs),
        Calcul = obj([methode-"prefixe_de_notation", notation_figure-F, notation_sujet-N])
    ;   Rel = sans_rapport_etabli,
        Calcul = obj([methode-"prefixe_de_notation", notation_figure-F, notations_sujet-Ns])
    ),
    atom_string(Rel, RelS),
    Ligne = obj([ canal-"correspondances", protocole_sujets-"1.0", document-Doc, id_figure-IdF, id_sujet-IdS,
                  relation-RelS, calcul-Calcul ]).
