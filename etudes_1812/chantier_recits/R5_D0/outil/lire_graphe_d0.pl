/*  VARIANTE D0 (X0-titre, amendement A5) de lire_graphe.pl (r3-1, sha256 ada2789d…) : le chemin du noyau sous F-37 (commit e0935dc,
    oedipamaas.pl, calcul_noyau_/7) ne lit que oedipamaas:texte_de_figure/2, avec le genre oedipamaas:genre_de_lecture/3 (genre par
    défaut de la commande : inconnu), une fin de titre 0, et n'appelle plus dit_par_le_titre/3. Ce fichier répète ce chemin-là ; un
    document sans texte de figure est écrit avec erreur_graphe "sans_description" et sans graphe. Il exige texte_de_figure/2 (aucun repli
    sur texte_et_titre/3 : sur un code antérieur à D0, il échoue). Le reste est inchangé.

    Lecteur de graphe en lecture seule (chantier R, phase R3, outil de mesure : à côté de executer.py).

    Pourquoi ce fichier existe. La commande publique (oedipamaas/socle/commande.pl, protocole 1.3) n'écrit PAS le graphe d'assertions
    que le lecteur donne au noyau : la sortie ne porte que, par preuve, l'empreinte du graphe (« graphe(H) » dans le terme de preuve)
    et les justifications qu'elle a utilisées. Aucune option documentée de la commande (--diagnostic, options.usages, ...) ne le donne
    (docs/INTEGRATION_NOYAU.md, § 3 ; usage de commande.pl). Les mesures T1 (portée « represente ») et T3 (modalité « titre »)
    ont besoin du graphe : ce programme le relit, SANS rien modifier du moteur.

    Ce qu'il fait : il charge le module oedipamaas du dépôt (lecture seule : aucun fichier du dépôt n'est écrit) et la base de
    ressources (oedipamaas:charger_ressources/1, la même fonction que la commande), puis, pour chaque ligne d'entrée, répète
    EXACTEMENT les appels du chemin du noyau (oedipamaas.pl : lire_entree, analyse_de_langue/3 par analyser_lot, puis
    calcul_noyau_/7 jusqu'à assertions:valider/2) :
        protocole:lire_entree/3  ->  oedipamaas:texte_et_titre/3  ->  udpipe:analyser_lot/3 (une fois par langue, pour le lot)
        ->  interpretation:interpreter/6  ->  oedipamaas:dit_par_le_titre/3  ->  assertions:valider/2.
    Il n'appelle ni codage.pl ni le noyau : pas de chargement de l'index des requêtes.
    Le graphe lu est celui que la commande donne à codage:coder/5. La preuve : son empreinte, satisfaction:empreinte/2 (celle de
    satisfaction:charger/2), doit être celle que les termes de preuve de la sortie de la commande portent (graphe(H)) ; mesurer.py
    le contrôle pour chaque document qui a au moins une preuve.

    Usage : swipl lire_graphe.pl DEPOT BASE ENTREE.jsonl SORTIE.jsonl
      (ENTREE.jsonl : le fichier envoyé à la commande ; REFONTE (M1) est lu dans l'environnement, comme par la commande)
    Sortie : une ligne JSON par ligne d'entrée non vide, dans l'ordre :
      {"id", "erreur_entree" : null | {"code","champ","message"}, "erreur_graphe" : null | chaîne, "langue", "genre", "fin_titre",
       "empreinte" : sha1 | null, "graphe" : [ {"f": foncteur, "a": [arguments]} ]}
    Un argument atomique est écrit tel quel (chaîne ou nombre) ; un argument composé (liste, terme) l'est par ~q en chaîne.  */
:- initialization(lancer, main).
:- use_module(library(json)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).

lancer :-
    current_prolog_flag(argv, Argv),
    (   Argv = [Depot, Base, Entree, Sortie] -> true
    ;   format(user_error, "usage : swipl lire_graphe.pl DEPOT BASE ENTREE.jsonl SORTIE.jsonl~n", []), halt(2) ),
    directory_file_path(Depot, 'oedipamaas/socle', Socle),
    forall(member(M, [oedipamaas, protocole, udpipe, interpretation, assertions, satisfaction]),
           ( directory_file_path(Socle, M, F), use_module(F) )),
    (   current_predicate(oedipamaas:texte_de_figure/2) -> true
    ;   format(user_error, "lire_graphe_d0 : le code n'a pas texte_de_figure/2 (antérieur à D0)~n", []), halt(2) ),
    oedipamaas:charger_ressources(Base),
    setup_call_cleanup(open(Entree, read, In, [encoding(utf8)]), lire_lignes(In, Items), close(In)),
    findall(L, ( member(item(_, ok(D)), Items), get_dict(langue, D, L) ), Ls0), sort(Ls0, Langues),
    findall(A, ( member(L, Langues), analyses(Items, L, As), member(A, As) ), Analyses0),
    list_to_assoc(Analyses0, Analyses),
    setup_call_cleanup(open(Sortie, write, Out, [encoding(utf8)]),
                       forall(member(I, Items), ecrire(Out, Analyses, I)),
                       close(Out)).

lire_lignes(In, Items) :- lire_lignes(In, 1, Items).
lire_lignes(In, N, Items) :-
    read_line_to_string(In, L),
    (   L == end_of_file -> Items = []
    ;   split_string(L, "", " \t\r", [""]) -> N1 is N + 1, lire_lignes(In, N1, Items)
    ;   Items = [item(N, R)|T],
        (   catch(atom_json_dict(L, D, []), error(syntax_error(_), _), fail)
        ->  protocole:lire_entree(D, R0, inconnu),
            (   R0 = erreur(C, Ch, Msg) -> R = erreur(C, Ch, Msg) ; R = R0 )
        ;   R = erreur(ligne_illisible, '', "JSON invalide")
        ),
        N1 is N + 1, lire_lignes(In, N1, T)
    ).

% l'analyse de chaque langue, une fois pour tout le lot (comme oedipamaas:analyse_de_langue/3)
analyses(Items, L, As) :-
    findall(N-T, ( member(item(N, ok(D)), Items), get_dict(langue, D, L), oedipamaas:texte_de_figure(D, T) ), Paires),
    pairs_keys_values(Paires, Ns, Ts),
    (   catch(udpipe:analyser_lot(Ts, L, Ps), Err, ( term_string(Err, Msg), Ps = erreur(Msg) ))
    ->  true
    ;   Ps = erreur("l'analyseur a échoué")
    ),
    (   Ps = erreur(Msg1) -> findall(N-erreur(Msg1), member(N, Ns), As)
    ;   findall(N-analyse(P), ( nth1(I, Ns, N), nth1(I, Ps, P) ), As)
    ).

ecrire(Out, _, item(_, erreur(C, Ch, Msg))) :- !,
    atom_string(C, CS), ( Ch == '' -> ChJ = null ; atom_string(Ch, ChJ) ),
    json_write_dict(Out, _{id: null, erreur_entree: _{code: CS, champ: ChJ, message: Msg}, erreur_graphe: null,
                           langue: null, genre: null, fin_titre: null, empreinte: null, graphe: null}, [width(0)]), nl(Out).
ecrire(Out, _, item(_, ok(D))) :-
    \+ oedipamaas:texte_de_figure(D, _), !,
    atom_string(D.langue, LS), atom_string(D.genre, GS),
    json_write_dict(Out, _{id: D.id, erreur_entree: null, erreur_graphe: "sans_description", langue: LS, genre: GS, fin_titre: 0,
                           empreinte: null, graphe: null}, [width(0)]), nl(Out).
ecrire(Out, Analyses, item(N, ok(D))) :-
    get_assoc(N, Analyses, A),
    atom_string(D.langue, LS), atom_string(D.genre, GS),
    Fin = 0,
    oedipamaas:texte_de_figure(D, Texte),
    oedipamaas:genre_de_lecture(_{genre: inconnu}, D.genre, G),
    (   A = erreur(Msg) -> Eg = Msg, Fs = null, H = null
    ;   A = analyse(Phrases),
        (   catch(( interpretation:interpreter(Texte, D.langue, G, Fin, Phrases, Fs1),
                    assertions:valider(Fs1, Err) ), E, ( term_string(E, EM), Err = exception(EM) ))
        ->  (   Err == [] -> Fs = Fs1, Eg = null, satisfaction:empreinte(Fs, H)
            ;   Fs = Fs1, term_string(Err, Eg), H = null      % graphe invalide : la commande donne alors assertions_invalides
            )
        ;   Fs = null, Eg = "le lecteur a échoué", H = null
        )
    ),
    (   is_list(Fs) -> maplist(fait_json, Fs, Js) ; Js = null ),
    json_write_dict(Out, _{id: D.id, erreur_entree: null, erreur_graphe: Eg, langue: LS, genre: GS, fin_titre: Fin,
                           empreinte: H, graphe: Js}, [width(0)]), nl(Out).

fait_json(F, _{f: N, a: As}) :- F =.. [N|Args], maplist(arg_json, Args, As).
arg_json(A, J) :- atom(A), !, atom_string(A, J).
arg_json(A, J) :- ( string(A) ; number(A) ), !, J = A.
arg_json(A, J) :- format(string(J), "~q", [A]).
