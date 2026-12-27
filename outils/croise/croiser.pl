/*  L'expérience croisée (27/11) : graphes du lecteur et graphes de référence, requêtes compilées et requêtes de
    référence, par le même noyau, les mêmes connaissances, les mêmes textes, les mêmes budgets.
        swipl outils/croise/croiser.pl BASE LECTEUR.json REFERENCE.json COMPILEES.json REQUETES_REF.json FICHES.json SORTIE.json
                                       [--k historique|DOSSIER [--k-convention d30] [--k-essai]] [--ecraser]
    À l'interface du noyau 0.4 (docs/NOYAU_0_4.md) : satisfaction:satisfaire/5 avec l'option obligatoire langue_requete(LQ),
    codage:statut/10, K à sens/4. Le K : l'adaptateur du K historique (défaut ; avec --k-convention d30, les conventions de la
    comparaison avec 0.3), ou un K nommé, compilé, en attestees_seules ou en complet (outils/noyau/choix_k.pl en donne les
    options). La langue du texte LT est celle du graphe du lecteur (LECTEUR.json) ; celle d'une requête LQ est le champ
    « langue » de la requête (compilée ou de référence ; à défaut, LT, la règle de codage.pl). Une sortie qui existe n'est jamais
    réécrite (sauf --ecraser).
    Sortie : la liste [{k, genre, langue, notation, compilation, conditions, langues, k_mode}] ; chaque condition garde ses champs et
    ajoute etablissement (inconditionnel | conditionnel | non_etabli) et natures_hypotheses ; hypotheses porte les hypothèses
    de la première condition établie sous hypothèses, sous la forme hyp(Nature, Contenu).
    LECTEUR.json : les graphes du lecteur (outils/graphes/lire.pl) ; REFERENCE.json : les graphes de référence en
    assertions (outils/graphes/vers_faits.py) ; COMPILEES.json : les requêtes compilées des notations
    (outils/requetes/compiler_vertical.pl) ; REQUETES_REF.json : les requêtes de référence ; FICHES.json : la
    notation visée de chaque fiche.
    Pour chaque texte et chaque condition (graphe × requête) :
      satisfaction    le statut du noyau pour la condition suffisante de la notation visée (etablie,
                      etablie_sous_hypotheses, non_certifiee, contradictoire, ecartee, inconnue, incomplet, interrompu),
                      et, s'il n'est pas établi, les atomes satisfaits et manquants (partiel/2 du noyau) ; idem pour la
                      condition nécessaire ;
      qualification   le statut du code par la règle du codage (codage.pl, statut/10 : etabli, etablissable, candidat,
                      conditionnel, …) : la requête compilée avec son statut de compilation et sa famille ; la requête
                      de référence comme une requête « compilee » de la famille « reference » (jamais justifiée) ;
      sans_requete    la notation n'a pas de condition suffisante dans cette source (non prise en charge).
    Budgets : celui du noyau par requête (budget/1), et OEDIPAMAAS_INFERENCES (10⁹ par défaut) par condition. Aucune
    normalisation.  */
:- initialization(main, main).
:- prolog_load_context(directory, D), atom_concat(D, '/../../oedipamaas/socle', S), asserta(user:file_search_path(socle, S)).
:- use_module(socle(oedipamaas)).
:- use_module(library(json)).
:- use_module('../noyau/choix_k').

main :-
    current_prolog_flag(argv, [Base, Lecteur, Reference, Compilees, ReqRef, Fiches, Sortie|Args]),
    options_k(Args, Opts, Rest),
    ( Rest == [] -> true ; throw(error(usage_incorrect(arguments_inconnus(Rest)), _)) ),
    sortie_neuve(Sortie, Opts),
    oedipamaas:charger_base(Base),
    forall(member(F, ['/ressources.qlf', '/requetes_index']), ( atom_concat(Base, F, C), load_files(C, []) )),
    use_module(socle(codage)), use_module(socle(satisfaction)), use_module(socle(verificateur)),
    valider_et_choisir_k(Opts, KInfo), k_module(KInfo, K), k_mode_json(KInfo, Km),
    maplist(lire, [Lecteur, Reference, Compilees, ReqRef, Fiches], [Gl, Gr, Qc, Qr, Fs]),
    ( getenv('OEDIPAMAAS_INFERENCES', I0) -> atom_number(I0, Imax) ; Imax = 1000000000 ),
    findall(J, ( member(L, Gl), croiser_un(Imax, K, Km, L, Gr, Qc, Qr, Fs, J) ), Js),
    setup_call_cleanup(open(Sortie, write, S, [encoding(utf8)]), json_write_dict(S, Js, [width(140)]), close(S)),
    length(Js, N), format("~d textes croisés~n", [N]).

lire(F, J) :- setup_call_cleanup(open(F, read, S, [encoding(utf8)]), json_read_dict(S, J), close(S)).

croiser_un(Imax, Kn, Km, L, Gr, Qc, Qr, Fs, _{k: K, genre: G, langue: La, notation: Ns, compilation: Cst, conditions: Cs,
                                              langues: _{texte: La, requete_compilee: LqC, requete_reference: LqR}, k_mode: Km}) :-
    K = L.k, G = L.genre, atom_string(La, L.langue),
    once(( member(Fi, Fs), Fi.k =:= K )), Ns = Fi.notation,
    once(( member(R, Gr), R.k =:= K, R.genre == G )),
    once(( member(C, Qc), C.k =:= K )), Cst = C.statut,
    once(( member(Q, Qr), Q.k =:= K )),
    langue_requete(C, La, LqC), langue_requete(Q, La, LqR),
    graphe(L.faits, Gl), graphe(R.faits, Gref),
    requetes_compilee(C, Sc, Nc, StC, FaC, RsC), requetes_reference(Q, Sr, Nr),
    findall(Nom-V, ( member(Nom-Gx-Lq-Sx-Nx-StX-FaX-RsX, [lecteur_compilee-Gl-LqC-Sc-Nc-StC-FaC-RsC, lecteur_reference-Gl-LqR-Sr-Nr-compilee-reference-[],
                                                            reference_compilee-Gref-LqC-Sc-Nc-StC-FaC-RsC,
                                                            reference_reference-Gref-LqR-Sr-Nr-compilee-reference-[]]),
                     condition(Imax, Kn, La, Lq, Gx, Sx, Nx, StX, FaX, RsX, V) ), Ps),
    dict_pairs(Cs, c, Ps).

% la langue d'une requête : son champ « langue » ; à défaut, celle du texte (la règle de codage.pl : les requêtes sont compilées par
% langue, celle du texte)
langue_requete(Q, LT, LQ) :- ( get_dict(langue, Q, L0) -> atom_string(LQ, L0) ; LQ = LT ).

graphe("erreur", erreur) :- !.
graphe(Fj, G) :- maplist(fait, Fj, G).
fait(["texte", T], texte(T)) :- !.
fait([F|As], T) :- atom_string(Fa, F), maplist(arg_json, As, Bs), T =.. [Fa|Bs].
arg_json(X, X) :- number(X), !.
arg_json(X, A) :- string(X), !, atom_string(A, X).
arg_json(["cite", X], cite(A)) :- !, atom_string(A, X).
arg_json(L, As) :- is_list(L), !, maplist(arg_json, L, As).

% Rs : les raisons de la compilation, pour le plafond de renforcement (R4 bis). COMPILEES.json (compiler_vertical.pl) les écrit en une chaîne,
% le « print » de la liste ; une liste de chaînes (« ~q » de chaque raison) est aussi lue ; renforcement:raison_renforcee/1 reconnaît la note
% comme protocole.pl. Un champ absent ou qui n'est pas une liste est une erreur (aucun repli).
% La famille est écrite comme un terme (Type/NA/Formes ; compiler_vertical.pl) : elle se relit par term_string, le type du libellé
% servant à la signature que la politique approuve (codage:famille_de_requete_justifiee/3).
requetes_compilee(C, Su, Ne, St, Fa, Rs) :-
    atom_string(St, C.statut), term_string(Fa, C.famille), raisons_compilees(C.raisons, Rs),
    texte_requete(C.suffisante, Su), texte_requete(C.necessaire, Ne).
requetes_reference(Q, Su, Ne) :-
    texte_requete(Q.suffisante, Su), ( get_dict(necessaire, Q, N0), N0 \== null -> texte_requete(N0, Ne) ; Ne = aucune ).
raisons_compilees(V, Rs) :- string(V), !, term_string(Rs0, V), must_be(list, Rs0), Rs = Rs0.
raisons_compilees(V, Rs) :- must_be(list, V), Rs = V.
texte_requete(S, aucune) :- ( S == "aucune" ; S == null ), !.
texte_requete(S, Q) :- term_string(Q, S).

condition(_, _, _, _, _, aucune, _, _, _, _, _{satisfaction: sans_requete, qualification: sans_requete}) :- !.
condition(_, _, _, _, erreur, _, _, _, _, _, _{satisfaction: graphe_en_erreur, qualification: graphe_en_erreur}) :- !.
condition(Imax, K, _, LQ, G, Su, Ne, St, Fa, Rs, _{satisfaction: Ss, partiel: Pj, hypotheses: Hj, qualification: Qu,
                                              necessaire: Sn, partiel_necessaire: Pnj, validation: Vj,
                                              etablissement: Et, natures_hypotheses: Nj}) :-
    assertions:valider(G, Ev), maplist(terme, Ev, Vj),
    resoudre(Imax, K, LQ, G, Su, Res),
    ( Res = resultat(Ss, Els, _) -> true ; Ss = Res, Els = [] ),
    partiel_json(Ss, Els, Pj), hypotheses_json(Ss, Els, Hj),
    etablissement(Ss, Et), ( memberchk(Ss, [etablie, etablie_sous_hypotheses]) -> natures_hypotheses(Els, Nj) ; Nj = [] ),
    (   Res = resultat(Ss1, Els1, _)
    ->  ( catch(codage:statut_plafonne(K, G, LQ, Su, St, Fa, Ss1, Els1, Rs, Qu0, _), E, ( print_message(error, E), fail )) -> Qu = Qu0
        ; Qu = erreur_de_qualification )
    ;   Qu = Ss
    ),
    (   Ne == aucune -> Sn = aucune, Pnj = []
    ;   resoudre(Imax, K, LQ, G, Ne, Rn), ( Rn = resultat(Sn, Eln, _) -> partiel_json(Sn, Eln, Pnj) ; Sn = Rn, Pnj = [] )
    ).

resoudre(Imax, K, LQ, G, Q, Res) :-
    catch(call_with_inference_limit(satisfaction:satisfaire(K, G, Q, [langue_requete(LQ)], R0), Imax, I), E, ( print_message(error, E), I = erreur(E) )),
    (   I == inference_limit_exceeded -> Res = interrompu
    ;   I = erreur(_) -> Res = erreur
    ;   Res = R0
    ).

partiel_json(St, [partiel(Sat, Manq)], _{satisfaits: Sj, manquants: Mj}) :- memberchk(St, [inconnue, incomplet]), !,
    maplist(chemin_atome, Sat, Sj), maplist(chemin_atome, Manq, Mj).
partiel_json(_, _, []).
chemin_atome(_-A, S) :- terme(A, S).
hypotheses_json(etablie_sous_hypotheses, Ps, Hs) :- !, hypotheses_chaines(Ps, Hs).
hypotheses_json(_, _, []).
terme(T, S) :- format(string(S), "~q", [T]).
