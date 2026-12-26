/*  Calcule, hors ligne, la ressource des hypothèses de branche H_b(p) ≡ i(p) ∈ {s*, ⊥} (docs/SENS_LIBELLE_PAR_L_ARBRE.md).
    La ressource n'est lue ni par le noyau ni par la commande : elle ne change aucun code.
        swipl outils/typage/calculer_sens_arbre.pl BASE SORTIE --k=DOSSIER --couples=F1.tsv
        swipl outils/typage/calculer_sens_arbre.pl BASE SORTIE --k=DOSSIER --toutes
    BASE contient iconclass.qlf, wordnet.qlf, ressources.qlf, libelles_lus.pl et definitions_index.pl. SORTIE est créé.
    --k        obligatoire : le K de production (mode complet) dont les sens/4 sont V_K (amendement L1_2612, D1)
    --couples  un TSV d'en-tête « langue<TAB>notation<TAB>W… » : les points de chaque couple
    --toutes   tous les points nominaux de toutes les notations, dans les deux langues
    Écrit SORTIE/sens_arbre.pl (version_sens_arbre/2 ; point_arbre(P, Mot, Inventaire, Etat) ; hb(P, Hypothese) ;
    meme_point/2), SORTIE/comptes.tsv et, avec --couples, SORTIE/couples.tsv. Inventaire : les sens nominaux de K, ⊥ non
    compris ; Etat : fixe(s*, [s*, bot]), le domaine sous H_b, ou echec(Conditions, Raison). Les sens sont les nœuds de K.
    SORTIE/non_reliables.tsv : les points dont V_K a un nœud que N ne relie pas, par langue et par sorte de nœud.
    Avec --couples, le nombre de sens de chaque ligne (quatrième colonne) est comparé à K : les écarts sont comptés et dits
    dans SORTIE/ecarts_k.tsv.
    Un ensemble attendu vide est une erreur ; rien n'est masqué.  */
:- encoding(utf8).
:- initialization(main, main).
:- set_prolog_flag(stack_limit, 4_294_967_296).
:- prolog_load_context(directory, D), atom_concat(D, '/../../oedipamaas', R), asserta(user:file_search_path(moteur, R)).
:- use_module(moteur(socle/oedipamaas), []).
:- use_module(moteur(socle/empreinte_code), [sha256_fichier/2]).
:- use_module(moteur(typage/sens_arbre_iconclass)).
:- use_module(moteur(typage/sens_arbre), [hypothese_de_branche/2]).
:- use_module(library(main)).
:- use_module(library(option)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(yall)).
:- use_module(library(filesex)).
:- use_module(library(readutil)).

main(Argv) :-
    argv_options(Argv, Positionnels, Opts),
    (   Positionnels = [Base0, Sortie], option(k(DossierK0), Opts),
        ( option(couples(Couples), Opts) ; option(toutes(true), Opts) )
    ->  true
    ;   throw(error(domain_error(arguments, Argv),
                    context(main/1, 'usage : BASE SORTIE --k=DOSSIER (--couples=F|--toutes)'))) ),
    absolute_file_name(Base0, Base, [file_type(directory), access(read)]),
    absolute_file_name(DossierK0, DossierK, [file_type(directory), access(read)]),
    make_directory_path(Sortie),
    get_time(T0),
    charger_base_arbre(Base, compile(DossierK)),
    (   nonvar(Couples)
    ->  lire_couples(Couples, Cs), length(Cs, NC), format(user_error, "couples lus : ~d~n", [NC]),
        directory_file_path(Sortie, 'ecarts_k.tsv', FEcarts), comparer_a_k(FEcarts, Cs),
        findall(N, member(c(_, N, _, _), Cs), Ns0), sort(Ns0, Ns), Portee = couples(Cs)
    ;   findall(N, iconclass:n(N), Ns0), sort(Ns0, Ns), ( Ns \== [] -> true ; domain_error(ensemble_non_vide, notations) ),
        Portee = toutes ),
    findall(M, ( member(N, Ns), voisins_de_l_arbre(N, Vs), member(M, Vs) ), Ms0), sort(Ms0, Ms),
    preparer_parentheses(Ms),
    get_time(T1), format(user_error, "base et parenthèses prêtes en ~1f s~n", [T1 - T0]),
    points_de_la_portee(Portee, Ns, Lignes, Points0),
    sort(Points0, Points),
    ( Points \== [] -> true ; domain_error(ensemble_non_vide, points) ),
    length(Points, NP), format(user_error, "points à calculer : ~d~n", [NP]),
    calculer_tous(Points, Faits),
    findall(C, ( member(N, Ns), member(L, [en, fr]), copies_de(N, L, Cps), member(C, Cps) ), Copies0), sort(Copies0, Copies),
    version_sens_arbre(Version),
    empreintes(Base, DossierK, Empreintes),
    directory_file_path(Sortie, 'sens_arbre.pl', Ressource),
    ecrire_ressource(Ressource, Version, Empreintes, Faits, Copies),
    directory_file_path(Sortie, 'comptes.tsv', FComptes),
    (   Portee = couples(_)
    ->  directory_file_path(Sortie, 'couples.tsv', FCouples), ecrire_couples(FCouples, Lignes, Faits) ; true ),
    ecrire_comptes(FComptes, Lignes, Faits),
    directory_file_path(Sortie, 'non_reliables.tsv', FNR), ecrire_non_reliables(FNR, Faits),
    liste_manques(Manques), length(Manques, NM),
    directory_file_path(Sortie, 'libelles_sans_analyse.tsv', FManques),
    setup_call_cleanup(open(FManques, write, SM, [encoding(utf8)]),
                       forall(member(MN-ML, Manques), format(SM, "~w\t~w~n", [MN, ML])), close(SM)),
    get_time(T2), format(user_error, "écrit : ~w ; libellés sans analyse : ~d ; durée totale ~1f s~n", [Ressource, NM, T2 - T0]).

lire_couples(F, Cs) :-
    read_file_to_string(F, S, [encoding(utf8)]), split_string(S, "\n", "\r", [Tete|Lignes0]),
    ( sub_string(Tete, 0, _, _, "langue\tnotation\tW") -> true ; domain_error(en_tete_des_couples, Tete) ),
    exclude(==(""), Lignes0, Lignes),
    maplist([Li, c(L, N, W, NS)]>>( split_string(Li, "\t", "", [Ls, Ns, Ws, Nbs|_]), atom_string(L, Ls), atom_string(N, Ns),
                                     atom_string(W, Ws), number_string(NS, Nbs) ), Lignes, Cs),
    ( Cs \== [] -> true ; domain_error(ensemble_non_vide, couples) ),
    forall(member(c(L, N, _, _), Cs), ( memberchk(L, [en, fr]), iconclass:n(N) -> true ; domain_error(couple, L-N) )).

% le K chargé est-il celui de la liste ? le nombre de sens nominaux de chaque ligne, recompté dans K
comparer_a_k(F, Cs) :-
    findall(e(L, N, W, Attendu, Lu),
            ( member(c(L, N, W, Attendu), Cs),
              findall(S, connaissances_k:sens(L, n, W, S), Ss0), sort(Ss0, Ss), length(Ss, Lu), Lu =\= Attendu ),
            Es),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
        ( format(S, "langue\tnotation\tW\tsens_dans_la_liste\tsens_dans_k~n", []),
          forall(member(e(L, N, W, A, B), Es), format(S, "~w\t~w\t~w\t~d\t~d~n", [L, N, W, A, B])) ),
        close(S)),
    length(Cs, NC), length(Es, NE),
    format(user_error, "nombre de sens comparé à K : ~d lignes, ~d écarts~n", [NC, NE]).

% Lignes : couple(L, N, W, Cibles) ; Points : les points à calculer
points_de_la_portee(couples(Cs), _, Lignes, Points) :-
    maplist([c(L, N, W, _), couple(L, N, W, Cibles)]>>cibles(N, L, W, Cibles), Cs, Lignes),
    findall(P, ( member(couple(_, _, _, Cibles), Lignes), member(point(P, _), Cibles) ), Points).
points_de_la_portee(toutes, Ns, [], Points) :-
    findall(P, ( member(N, Ns), member(L, [en, fr]), points_de(N, L, Ps), member(P, Ps) ), Points).

calculer_tous(Points, Faits) :-
    calculer_tous(Points, 0, Faits).
calculer_tous([], _, []).
calculer_tous([P|Ps], I, [F|Fs]) :-
    calculer_point(P, F0), domaine_sous_hb(F0, F),
    ( I > 0, I mod 2000 =:= 0 -> statistics(cputime, C), format(user_error, "  ~d points (~1f s cpu)~n", [I, C]) ; true ),
    I1 is I + 1,
    calculer_tous(Ps, I1, Fs).

% le domaine que H_b laisse au point : {s*, ⊥} (F5), écrit en toutes lettres
domaine_sous_hb(point_arbre(P, W, I, fixe(S), H), point_arbre(P, W, I, fixe(S, D), H)) :- !, hypothese_de_branche(S, D).
domaine_sous_hb(F, F).

empreintes(Base, DossierK, empreintes(Es)) :-
    maplist({Base}/[F, F-H]>>( directory_file_path(Base, F, P), sha256_fichier(P, H) ),
            ['iconclass.pl', 'wordnet.pl', 'ressources.pl', 'libelles_lus.pl', 'definitions_index.pl'], Es0),
    maplist({DossierK}/[F, k(F)-H]>>( directory_file_path(DossierK, F, P), sha256_fichier(P, H) ),
            ['k.pl', 'manifeste.pl'], EsK),
    connaissances_k:version(VK),
    findall(F-H, ( member(F, ['oedipamaas/typage/sens_arbre.pl', 'oedipamaas/typage/sens_arbre_iconclass.pl',
                               'oedipamaas/typage/voisinage.pl', 'oedipamaas/typage/composes.pl']),
                   once(( source_file(Abs), atom_concat(_, F, Abs) )), sha256_fichier(Abs, H) ), Code),
    ( length(Code, 4) -> true ; domain_error(sources_du_module, Code) ),
    append([Es0, EsK, [version_de_k-VK, correspondances_declarees-0], Code], Es).

ecrire_ressource(F, Version, Empreintes, Faits, Copies) :-
    atom_concat(F, '.tmp', Tmp),
    setup_call_cleanup(
        open(Tmp, write, S, [encoding(utf8)]),
        ( format(S, ":- module(sens_arbre, [version_sens_arbre/2, point_arbre/4, hb/2, meme_point/2]).~n", []),
          format(S, ":- encoding(utf8).~n:- discontiguous point_arbre/4, hb/2.~n:- dynamic meme_point/2.~n", []),
          format(S, "~q.~n", [version_sens_arbre(Version, Empreintes)]),
          forall(member(point_arbre(P, W, Inv, Etat, Hyp), Faits),
                 ( format(S, "~q.~n", [point_arbre(P, W, Inv, Etat)]),
                   ( Hyp == aucune -> true ; format(S, "~q.~n", [hb(P, Hyp)]) ) )),
          forall(member(C, Copies), format(S, "~q.~n", [C])) ),
        close(S)),
    rename_file(Tmp, F).

% l'issue d'un point ou d'un couple : fixe, ou la condition qui échoue et sa raison (le terme, sans ses arguments ; pour les
% sens non reliables, avec le diagnostic)
issue(fixe(_, _), fixe, fixe).
issue(echec(Conds, Raison), Cond, R) :- atomic_list_concat(Conds, '+', Cond), nom_de_la_raison(Raison, R).

nom_de_la_raison(sens_non_reliable(_, seul_obstacle), sens_non_reliable_seul_obstacle) :- !.
nom_de_la_raison(sens_non_reliable(_, autre_echec(_)), sens_non_reliable_et_autre_echec) :- !.
nom_de_la_raison(R, N) :- functor(R, N, _).

% un nœud que N ne relie pas, parmi les sens de K
non_reliable(N, Sorte) :- sorte_de_noeud(N, Sorte), memberchk(Sorte, [aat, aat_ouvert, dbnary_ouvert]).

ecrire_non_reliables(F, Faits) :-
    findall(k(L, Sorte),
            ( member(point_arbre(p(_, L, _), _, Inv, _, _), Faits),
              findall(So, ( member(N, Inv), non_reliable(N, So) ), Sos0), sort(Sos0, Sos), member(Sorte, Sos) ),
            K0),
    msort(K0, K), clumped(K, C),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
        ( format(S, "langue\tsorte_de_noeud\tpoints_qui_en_ont~n", []),
          forall(member(k(L, So)-Nb, C), format(S, "~w\t~w\t~d~n", [L, So, Nb])) ),
        close(S)).

issue_du_couple(Cibles, Faits, Issue, Raison, Sens) :-
    findall(E-S, ( member(C, Cibles), etat_de_la_cible(C, Faits, E, S) ), Es),
    ( Es \== [] -> true ; domain_error(couple_sans_cible, Cibles) ),
    pairs_keys_values(Es, Etats, Ss0), sort(Ss0, Ss),
    (   forall(member(E, Etats), E = fixe(_, _)), Ss = [Sens] -> Issue = fixe, Raison = fixe
    ;   forall(member(E, Etats), E = fixe(_, _)) -> Issue = fixes_differents, Raison = fixes_differents, Sens = Ss
    ;   member(fixe(_, _), Etats) -> Issue = partiel, Raison = partiel, Sens = Ss
    ;   Etats = [Prem|_], issue(Prem, Issue, Raison), Sens = [] ).

etat_de_la_cible(point(P, _), Faits, E, S) :-
    memberchk(point_arbre(P, _, _, E, _), Faits), ( E = fixe(S, _) -> true ; S = aucun ).
etat_de_la_cible(echec(C, R), _, echec(C, R), aucun).

ecrire_couples(F, Lignes, Faits) :-
    list_to_assoc_faits(Faits, A),
    setup_call_cleanup(
        open(F, write, S, [encoding(utf8)]),
        ( format(S, "langue\tnotation\tW\tbranche\tissue\traison\tsens\tpoints~n", []),
          forall(member(couple(L, N, W, Cibles), Lignes),
                 ( findall(Fa, ( member(point(P, _), Cibles), get_assoc(P, A, Fa) ), Fs),
                   issue_du_couple(Cibles, Fs, Issue, Raison, Sens),
                   branche_de(N, B),
                   findall(P-G, member(point(P, G), Cibles), Ps),
                   format(S, "~w\t~w\t~w\t~w\t~w\t~w\t~q\t~q~n", [L, N, W, B, Issue, Raison, Sens, Ps]) )) ),
        close(S)).

list_to_assoc_faits(Faits, A) :-
    findall(P-F, ( member(F, Faits), F = point_arbre(P, _, _, _, _) ), L0), sort(1, @<, L0, L), list_to_assoc(L, A).

branche_de(N, B) :- ( sub_atom(N, 0, 2, _, B) -> true ; B = N ).

% comptes.tsv : population, langue, issue, raison, division, n
ecrire_comptes(F, Lignes, Faits) :-
    list_to_assoc_faits(Faits, A),
    findall(k(points, L, I, R, B), ( member(point_arbre(p(N, L, _), _, _, E, _), Faits), issue(E, I, R), branche_de(N, B) ), K1),
    findall(k(couples, L, I, R, B),
            ( member(couple(L, N, _, Cibles), Lignes),
              findall(Fa, ( member(point(P, _), Cibles), get_assoc(P, A, Fa) ), Fs),
              issue_du_couple(Cibles, Fs, I, R, _), branche_de(N, B) ), K2),
    % les points dont V_K a un nœud non reliable, quelle que soit la raison de l'échec ; les points fixés à au moins deux sens
    % (la population L1), et ceux dont V_K a un sens ouvert lu comme son synset
    findall(k(points_avec_un_sens_non_reliable, L, I, R, B),
            ( member(point_arbre(p(N, L, _), _, Inv, E, _), Faits), once(( member(X, Inv), non_reliable(X, _) )),
              issue(E, I, R), branche_de(N, B) ), K3),
    findall(k(points_fixes_au_moins_2_sens, L, fixe, fixe, B),
            ( member(point_arbre(p(N, L, _), _, [_, _|_], fixe(_, _), _), Faits), branche_de(N, B) ), K4),
    findall(k(points_fixes_avec_un_sens_ouvert_wordnet, L, fixe, fixe, B),
            ( member(point_arbre(p(N, L, _), _, Inv, fixe(_, _), _), Faits),
              once(( member(X, Inv), sorte_de_noeud(X, ouvert_wordnet) )), branche_de(N, B) ), K5),
    append([K1, K2, K3, K4, K5], K0), msort(K0, K), clumped(K, C),
    setup_call_cleanup(
        open(F, write, S, [encoding(utf8)]),
        ( format(S, "population\tlangue\tissue\traison\tdivision\tn~n", []),
          forall(member(k(Pop, L, I, R, B)-Nb, C), format(S, "~w\t~w\t~w\t~w\t~w\t~d~n", [Pop, L, I, R, B, Nb])) ),
        close(S)).
