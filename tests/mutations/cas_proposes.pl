:- encoding(utf8).
/*  Campagne A, lot A5 : CAS CIBLÉS PROPOSÉS pour les mutants que la batterie KSA-1 ne tue pas (SPEC_CAMPAGNE_A.md, § 5 : « Un mutant survivant est un trou de la batterie :
    on écrit un cas ciblé d'après la spécification, jamais d'après la sortie »).

    Ces cas NE SONT PAS des attendus : ils ne sont pas dans `ksa_cas.pl` (figé par A1, non modifié) et n'ont ici aucun statut attendu écrit ; la lecture du contrat dont
    chacun se déduit est donnée en commentaire, pour qu'A1 (ou l'orchestrateur) l'adopte dans KSA-2 après revue. Le but de ce fichier : DÉMONTRER que le mutant est
    non équivalent (le cas sépare l'original du mutant), pas fixer un attendu d'après une sortie.

        swipl -g main -t halt tests/mutations/cas_proposes.pl [-- RACINE_D_UN_ARBRE]     (statut du noyau de l'arbre, par cas proposé)

    Chaque cas : cas_propose(Id, MutantVise, K, Graphe, Requete, LT, LQ, Lecture).  */
:- use_module(library(lists)).
:- prolog_load_context(directory, D), asserta(ici(D)).
:- dynamic ici/1.

% --- MN12 : la distinction documentaire aux alias quelconques ----------------------------------------------------------------
% K : ALPHA clos sur i_a, BETA clos sur i_b ; un fait distincts certain entre i_x et i_y, deux alias PROPOSÉS (i_a, i_x) et (i_b, i_y) : i_a et i_b ne sont séparés
% que par des alias quelconques. Graphe : deux entités e1 « alpha », e2 « beta ». Requête : et([nom(x,[ALPHA]), nom(y,[BETA]), meme(x,y)]).
% Lecture du contrat (NOYAU_0_4.md, § 6 ; satisfaction.pl, en-tête de distinction/5 : « chaque couple de candidats est certainement distinct (aux alias certains près) ») :
% la distinction documentaire de ALPHA et de BETA exige un `distincts` certain entre les classes d'alias CERTAINS de i_a et de i_b : il n'y en a pas (les alias qui relient
% i_a à i_x et i_b à i_y sont seulement proposés). Donc aucune réfutation documentaire de meme(x, y) : le statut n'est PAS `ecartee`. Le mutant MN12 (alias quelconques)
% voit la distinction (i_x et i_y sont distincts), et D26 ne l'en empêche pas (i_a et i_b ne sont reliés par aucune chaîne d'alias) : il rend `ecartee`.
% ADOPTÉ DANS KSA-2 sous `f4_09` (tests/plunit/donnees_campagne_a/ksa_cas.pl) : ATTENDU `inconnue` dans les deux modes, sans hypothèse, déduit du contrat (§ 6, « chaque couple de
% candidats est certainement distincts (aux alias certains près) » : (i_a, i_b) ne l'est pas ; NOYAU.md § 4.1 : appui positif de `meme` = même classe, ici deux entités sans
% coréférence ; § 4.4 : « rien de cela » = `inconnue`). Règles : n6_doc, n6_alias_certains, n6_doc_refute, spec_s_def, n34_statuts. Écrit avant toute lecture d'une sortie.
% CF-05/CF-06 ne le séparent pas : l'alias y relie directement i_d à i_g, ce que D26 (alias quelconques) exclut dans l'original comme dans le mutant.
cas_propose(mn12_alias_pendant, 'MN12',
    [att(designe(en,'ALPHA',i_a), r_a), att(exhaustif(designe(en,'ALPHA')), r_xa),
     att(designe(en,'BETA',i_b), r_b), att(exhaustif(designe(en,'BETA')), r_xb),
     att(distincts(i_x,i_y,bible), r_d), prop(alias(i_a,i_x), r_p1), prop(alias(i_b,i_y), r_p2)],
    [entite(e1, homme, p_1), nom(n1, e1, alpha, p_2), entite(e2, homme, p_3), nom(n2, e2, beta, p_4)],
    requete(q, et([nom(v(x), ['ALPHA']), nom(v(y), ['BETA']), meme(v(x), v(y))])),
    en, en,
    'aucune réfutation documentaire (alias seulement proposés entre les extrémités du distincts) : le statut n est pas ecartee').

main :-
    ici(Ici),
    current_prolog_flag(argv, Argv),
    (   Argv = [Racine|_] -> true ; absolute_file_name('../..', Racine, [relative_to(Ici), file_type(directory)]) ),
    directory_file_path(Racine, 'tests/plunit/campagne_a/ksa_harnais.pl', H),
    directory_file_path(Racine, 'tests/plunit/campagne_a/ksa_instances.pl', I),
    load_files([H, I], [silent(true)]), ksa_instances:ksa_charger_cas,
    forall(cas_propose(Id, Mutant, K, G, Q, LT, LQ, Lecture),
           forall(member(Mode, [complet, attestees_seules]),
                  (   Inst = inst{ id: Id, cas: Id, source: ksa1, famille: propose, k: null, graphe_nom: null, requete_nom: null, mode: Mode, lt: LT, lq: LQ,
                                   marques: K, graphe: G, requete: Q, politique: historique, inc: none, erreur_prevue: false, meta: [] },
                      ksa_harnais:ksa_executer(Inst, Res), get_dict(etapes, Res, Es),
                      (   memberchk(noyau-ok(noyau(St, _, _, Hs, _)), Es) -> true ; St = '?', Hs = [] ),
                      format("~w (~w, ~w) : statut ~w, hypotheses ~q~n  lecture : ~w~n", [Id, Mutant, Mode, St, Hs, Lecture]) ))).
