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
                 jamais un préfixe qui coupe une parenthèse, jamais à lettre doublée (« 11H » et « 11HH(BARBARA) » sont frères) :
                 § 7 bis).
    Une désignation `ambigu` a plusieurs notations : chacune qui se rapporte au code donne sa correspondance (même IdFigure, même
    IdSujet, Calcul différent) ; si aucune ne s'y rapporte, une seule correspondance sans_rapport_etabli.

    Une correspondance RELIE ; elle ne change aucun statut et n'en porte aucun : ni le statut du code de figure, ni celui de la
    désignation n'y figurent (CR-LIENS). La sortie de figure ne lit jamais ce calcul ; les fichiers d'entrée ne sont pas modifiés.

    Sortie : une ligne JSONL par correspondance,
      {"canal":"correspondances","protocole_sujets":"1.0","document":D,"id_figure":..,"id_sujet":..,"relation":..,
       "calcul":{"methode":"prefixe_de_notation","notation_figure":F,"notation_sujet":N}}      (relation autre que sans_rapport)
       "calcul":{"methode":"prefixe_de_notation","notation_figure":F,"notations_sujet":[N...]}  (sans_rapport_etabli)
    plus SORTIE.manifeste.json (le chemin de SORTIE plus « .manifeste.json » ; comptes par relation, empreintes des deux entrées).
    Un document présent d'un côté seulement ne donne rien (jointure sur `document`) : il est listé au manifeste et signalé sur la sortie
    d'erreur. Pas de repli silencieux : un document en double, une ligne de sujets non conforme au
    schéma fermé, une notation de figure illisible sont des erreurs ; une ligne de figure en erreur (`erreur` non nul) n'a aucun code.
    § 7 ter : deux lots sans aucun document commun sont une erreur (D7, rien n'est écrit) ; les figures en erreur et les figures sans code sont
    comptées au manifeste (figures_en_erreur, figures_sans_code) ; aucune sortie n'est une entrée (D8). */
:- module(canal_sujets_correspondances, [calculer_correspondances/3, relation_de_notations/3, notation_ancetre/2]).
:- encoding(utf8).
:- use_module(library(json)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(library(aggregate)).
:- use_module(commun).
:- use_module(schema_sujets).

% notation_ancetre(+A, +B) : A est un ancêtre strict de B (§ 7 bis : préfixe propre, avec deux restrictions).
%   - lettre doublée : si A finit par une lettre et que B continue par la même lettre, A n'est pas un ancêtre
%     (« 11H » et « 11HH(BARBARA) » sont frères ; ancêtres : « 11H » de « 11H(JEROME) » ou « 71C13 » de « 71C131 ») ;
%   - une clé entre parenthèses ne préfixe pas une autre clé : A doit avoir ses parenthèses fermées
%     (« 11H(JEROME) » n'est pas un ancêtre de « 11H(JEROME OF PRAGUE) », qui ne le continue d'ailleurs pas : la parenthèse est fermée) ;
%   - § 7 ter, D10 : une notation suivie d'une seconde clé descend de la première (« 25F23(LION) » est un ancêtre de « 25F23(LION)(+12) » :
%     A a ses parenthèses fermées et B continue par « ( »).
notation_ancetre(A, B) :-
    atom_length(A, LA), atom_length(B, LB), LA < LB, sub_atom(B, 0, LA, _, A),
    parentheses_fermees(A),
    \+ lettre_doublee(A, B, LA).

lettre_doublee(A, B, LA) :-
    sub_atom(A, _, 1, 0, C), char_type(C, alpha),
    sub_atom(B, LA, 1, _, C).

parentheses_fermees(A) :-
    atom_chars(A, Cs),
    foldl([C, N0, N]>>( C == '(' -> N is N0 + 1 ; C == ')' -> N is N0 - 1, N >= 0 ; N = N0 ), Cs, 0, 0).

% relation_de_notations(+CodeDeFigure, +NotationDesignee, -Relation) : sans_rapport_etabli si aucune
relation_de_notations(F, N, R) :-
    (   F == N -> R = meme_code
    ;   notation_ancetre(F, N) -> R = code_plus_general
    ;   notation_ancetre(N, F) -> R = code_plus_specifique
    ;   R = sans_rapport_etabli
    ).

calculer_correspondances(FichFigure, FichSujets, FichSortie) :-
    must_be(atom, FichFigure), must_be(atom, FichSujets), must_be(atom, FichSortie),
    % D8 : aucune sortie n'est une entrée ; les empreintes des entrées sont calculées avant toute écriture
    sorties_de_commande(FichSortie, Sorties),
    refuser_sorties_sur_entrees([FichFigure, FichSujets], Sorties),
    lire_jsonl(FichFigure, LFig), lire_jsonl(FichSujets, LSuj),
    sha256_fichier(FichFigure, ShF), sha256_fichier(FichSujets, ShS),
    maplist(figure_du_document(FichFigure), LFig, Figs),
    maplist(sujets_du_document(FichSujets), LSuj, Suj),
    documents_sans_pendant(Figs, Suj, SansSujets, SansFigure),
    lot_commun(Figs, Suj),
    comptes_des_figures(Figs, NErreur, NSansCode),
    forall(( member(D, SansSujets), Cote = "sans sortie de sujets" ; member(D, SansFigure), Cote = "sans sortie de figure" ),
           format(user_error, "correspondances : le document ~w est ~s : aucune correspondance~n", [D, Cote])),
    findall(Doc-Codes, member(fig(Doc, Codes, _), Figs), FigPs),
    ecrire_fichier_atomique(FichSortie, ecrire_documents_de_correspondances(FigPs, Suj, Rels0)),     % D16 : aucun .partiel après un échec
    msort(Rels0, Rels1), clumped(Rels1, Rels),
    sha256_fichier(FichSortie, ShO),
    file_base_name(FichFigure, BF), file_base_name(FichSujets, BS), file_base_name(FichSortie, BO),
    findall(R-N, ( member(R, [meme_code, code_plus_general, code_plus_specifique, sans_rapport_etabli]),
                   ( memberchk(R-N0, Rels) -> N = N0 ; N = 0 ) ), Ps),
    Manifeste = obj([ canal-"correspondances", protocole_sujets-"1.0",
                      figure-obj([fichier-BF, sha256-ShF]), sujets-obj([fichier-BS, sha256-ShS]), sortie-obj([fichier-BO, sha256-ShO]),
                      relations-obj(Ps),
                      documents_sans_sujets-SansSujets, documents_sans_figure-SansFigure,
                      figures_en_erreur-NErreur, figures_sans_code-NSansCode ]),
    atom_concat(FichSortie, '.manifeste.json', FM),
    ecrire_fichier_atomique(FM, {Manifeste}/[Out]>>( ecrire_json(Out, Manifeste), nl(Out) )).

ecrire_documents_de_correspondances(FigPs, Suj, Rels, O) :- foldl(ecrire_document(O, FigPs), Suj, [], Rels).

% --- lecture ---------------------------------------------------------------------------------------------------------------------------
% fig(Document, Codes, Etat) : Etat = erreur (le champ `erreur` n'est pas nul), sans_code (aucune erreur, aucun code) ou avec_codes
figure_du_document(F, ligne(N, V), fig(Doc, Codes, Etat)) :-
    (   is_dict(V), get_dict(document, V, Doc), ( string(Doc), Doc \== "" ; integer(Doc) ) -> true
    ;   throw(error(domain_error(ligne_de_figure, N), context(calculer_correspondances/3, F)))
    ),
    (   get_dict(erreur, V, Er0), Er0 \== null -> Erreur = true ; Erreur = false ),
    (   get_dict(codes, V, Cs), is_list(Cs) -> true
    ;   get_dict(erreur, V, Er), Er \== null -> Cs = []
    ;   throw(error(existence_error(codes, N), context(calculer_correspondances/3, F)))
    ),
    maplist(notation_du_code(F, N), Cs, Codes),
    (   Erreur == true -> Etat = erreur ; Codes == [] -> Etat = sans_code ; Etat = avec_codes ).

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

% documents_sans_pendant(+Figs, +Suj, -SansSujets, -SansFigure) : les documents présents d'un côté seulement ne donnent aucune correspondance
% (jointure sur `document`) ; ils sont comptés et listés au manifeste, jamais écartés sans trace. Un document en double est une erreur.
documents_sans_pendant(Figs, Suj, SansSujets, SansFigure) :-
    findall(D, member(fig(D, _, _), Figs), DF), findall(D, member(suj(D, _), Suj), DS),
    (   is_set(DF), is_set(DS) -> true
    ;   throw(error(domain_error(documents_distincts, DF-DS), context(calculer_correspondances/3, 'un document en double rend la jointure ambiguë')))
    ),
    subtract(DF, DS, SansSujets), subtract(DS, DF, SansFigure).

% D7 : deux lots sans aucun document commun ne se rapportent pas l'un à l'autre : erreur (code 2), rien n'est écrit.
lot_commun(Figs, Suj) :-
    (   member(fig(D, _, _), Figs), member(suj(D, _), Suj) -> true
    ;   throw(error(domain_error(lot_commun, sans_document_commun),
                    context(calculer_correspondances/3, 'la sortie de figure et la sortie de sujets n''ont aucun document en commun : ce ne sont pas le même lot')))
    ).

% D7 : les figures en erreur et celles sans code (toutes les lignes de la sortie de figure) sont comptées au manifeste
comptes_des_figures(Figs, NErreur, NSansCode) :-
    aggregate_all(count, member(fig(_, _, erreur), Figs), NErreur),
    aggregate_all(count, member(fig(_, _, sans_code), Figs), NSansCode).

% --- calcul et écriture ----------------------------------------------------------------------------------------------------------------
ecrire_document(O, FigPs, suj(Doc, Ds), R0, R) :-
    memberchk(Doc-Codes, FigPs), !,
    findall(Rel-Ligne,
            ( nth1(RangF, Codes, F), format(string(IdF), "~w/fig/~d", [Doc, RangF]),
              member(d(IdS, Ns), Ds),
              correspondance(Doc, IdF, F, IdS, Ns, Rel, Ligne) ),
            Ls),
    forall(member(_-L, Ls), ( ecrire_json(O, L), nl(O) )),
    findall(Rel, member(Rel-_, Ls), Rels),
    append(R0, Rels, R).
ecrire_document(_, _, suj(_, _), R, R).             % document sans sortie de figure : rien (compté au manifeste)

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
