/*  Le vérificateur de typage (docs/ETAPE2_SENS_LIBELLES.md, § 6.3, avec les §§ 2, 4, 4.6, 5.4, 6.2 et 7.1). Module
    indépendant du calcul : il relit la ressource par son propre lecteur, lit les données de la base (WordNet, WOLF,
    Iconclass, analyse des libellés), la table des sortes et la configuration, et refait chaque contrôle par ses propres
    prédicats. Il n'importe aucun module de oedipamaas/typage/ ni de oedipamaas/k/. Seul le contrôle de fraîcheur
    (socle/empreinte_code.pl) est partagé avec les autres produits de la base. Il ne vérifie pas l'analyse des libellés
    (§ 3.3, deuxième précision) : il lit ce qu'elle a enregistré.

    verifier_base(+Base, +Options, -Rapport)
        Options : config(F) (défaut : oedipamaas/typage/config_defaut.pl), table(F) (défaut :
          oedipamaas/k/sortes_wordnet30.pl), empreinte(exiger|ignorer) (défaut exiger ; ignorer n'est prévu que pour les
          mondes d'essai de tests/typage/mutants/, et le rapport le dit).
        Rapport = rapport(Verdicts, Violations, Constats, Comptes) :
          Verdicts    verdict(P, V, Contrainte, acceptee | refusee(Raison)), une par exclusion, dans l'ordre de la ressource ;
          Violations  liste triée : ce qui refuse la ressource hors d'une exclusion (fraîcheur, INV-Δ2, Δ3, Δ4, témoin,
                      contradictions, domaines, points, identifications) ;
          Constats    liste triée : informations qui ne refusent rien (limites du contrôle) ;
          Comptes     liste Cle-N.
        verifier_ressource/4 fait de même sur une liste de faits donnée (les mutants), avec le même monde.
    charger_monde(+Base, +Options)   charge les données une fois ; les appels suivants les réemploient.
    lire_ressource(+Fichier, -Faits) lecture contrôlée de typage_libelles.pl : jamais consulté.
    ecrire_rapport(+Flux, +Rapport)
*/
:- module(verificateur_typage, [ verifier_base/3, verifier_ressource/4, charger_monde/2, lire_ressource/2, ecrire_rapport/2 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(assoc)).
:- use_module(library(ordsets)).
:- use_module(library(option)).
:- use_module(library(error)).
:- use_module(library(filesex)).
:- use_module(library(ugraphs)).
:- use_module(library(aggregate)).
:- use_module('../socle/empreinte_code', [racine_du_depot/1, controler_produit/4, sha256_fichier/2]).

% le monde : chargé une fois
:- dynamic monde_charge/1, sorte_concept/2, lex_sorte/2, paire_table/3, version_table_lue/1,
           config_fondement/2, config_cloture/3, config_inconnue/1, config_version/1, config_borne/1, memo_sous/2, memo_sens/4, memo_disj/3, table_violation/1.
% la ressource en cours de vérification
:- dynamic pt/6, di/3, ex/5, dm/3, meme/3, app/4, tem/2, prem/2, contra/3, susp/3, version_res/1,
           rep/2, contrainte/3, memo_premisse/2, violation/1, constat/1, anomalie_point/2,
           memo_restreint/2.

% la liste des axiomes de disjonction : § 4.6 (D22, hypothèse H-SORTES) ; trois paires, et elles seules
axiome_disjonction(animal, personne).
axiome_disjonction(animal, plante).
axiome_disjonction(personne, plante).

predicats_ressource([ version_typage/1, point/6, domaine_initial/3, exclusion/4, domaine/3, meme_point/3, appariement/4,
                      temoin/2, premisse/2, contradiction/3, suspension/3 ]).

% =====================================================================================================================
% La lecture contrôlée de la ressource
% =====================================================================================================================

lire_ressource(Fichier, Faits) :-
    must_be(atom, Fichier),
    (   exists_file(Fichier) -> true ; existence_error(file, Fichier) ),
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), lire_flux(S, Faits), close(S)),
    (   Faits == [] -> domain_error(ressource_non_vide, Fichier) ; true ).

lire_flux(S, Faits) :-
    read_term(S, T, [syntax_errors(error)]),
    predicats_ressource(Preds),
    (   T = (:- module(typage_libelles, Exports)), msort(Exports, E1), msort(Preds, E1) -> true
    ;   domain_error(en_tete_de_typage_libelles, T)
    ),
    lire_corps(S, Preds, Faits).

lire_corps(S, Preds, Faits) :-
    read_term(S, T, [syntax_errors(error)]),
    (   T == end_of_file -> Faits = []
    ;   T == (:- encoding(utf8)) -> lire_corps(S, Preds, Faits)
    ;   nonvar(T), T = (:- dynamic PI), memberchk(PI, Preds) -> lire_corps(S, Preds, Faits)
    ;   ground(T), functor(T, N, A), memberchk(N/A, Preds) -> Faits = [T|Fs], lire_corps(S, Preds, Fs)
    ;   domain_error(fait_de_typage_libelles, T)
    ).

% =====================================================================================================================
% Le monde : données de la base, table des sortes, configuration
% =====================================================================================================================

charger_monde(Base, Options) :-
    once(charger_monde_(Base, Options)).
charger_monde_(Base, Options) :-
    must_be(atom, Base), must_be(list, Options),
    racine_du_depot(R),
    directory_file_path(R, 'oedipamaas/typage/config_defaut.pl', ConfigDefaut),
    directory_file_path(R, 'oedipamaas/k/sortes_wordnet30.pl', TableDefaut),
    option(config(Config), Options, ConfigDefaut),
    option(table(Table), Options, TableDefaut),
    Cle = monde(Base, Config, Table),
    (   monde_charge(Cle) -> true
    ;   retractall(monde_charge(_)),
        maplist(charger_donnees(Base), [wordnet, ressources, iconclass, libelles_lus]),
        lire_config(Config),
        lire_table(Table),
        assertz(monde_charge(Cle))
    ).

charger_donnees(Base, Nom) :-
    atom_concat(Nom, '.pl', Fn), directory_file_path(Base, Fn, F),
    (   exists_file(F) -> true ; existence_error(file, F) ),
    (   module_property(Nom, file(Ancien)), Ancien \== F -> unload_file(Ancien) ; true ),
    load_files(F, [silent(true), if(not_loaded), imports([])]).

lire_termes(Fichier, Termes) :-
    (   exists_file(Fichier) -> true ; existence_error(file, Fichier) ),
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), lire_tous(S, Termes), close(S)),
    (   Termes == [] -> domain_error(fichier_non_vide, Fichier) ; true ).
lire_tous(S, Ts) :-
    read_term(S, T, [syntax_errors(error)]),
    ( T == end_of_file -> Ts = [] ; Ts = [T|R], lire_tous(S, R) ).

lire_config(Fichier) :-
    lire_termes(Fichier, Ts),
    retractall(config_fondement(_, _)), retractall(config_cloture(_, _, _)), retractall(config_inconnue(_)),
    retractall(config_version(_)), retractall(config_borne(_)),
    maplist(ranger_config, Ts),
    forall(member(K, [p_cls, p_pref, p_trad, paires]),
           ( config_fondement(K, _) -> true ; existence_error(fondement_de_configuration, K) )),
    ( config_version(_) -> true ; existence_error(terme_de_configuration, version_ressource) ),
    ( config_borne(_) -> true ; existence_error(terme_de_configuration, borne_cas) ).
ranger_config(fondement(K, F)) :- !, assertz(config_fondement(K, F)).
ranger_config(cloture(L, C, F)) :- !, assertz(config_cloture(L, C, F)).
ranger_config(version_ressource(V)) :- !, assertz(config_version(V)).
ranger_config(borne_cas(B)) :- !, assertz(config_borne(B)).
ranger_config(T) :- assertz(config_inconnue(T)).

% la table (une donnée) : sortes, correspondances lexfile, paires déclarées ; contrôles INV-S1 (paires qui servent
% d'axiomes) et INV-S2 (les sortes elles-mêmes), et le point muet noun.object (§ 4.6)
lire_table(Fichier) :-
    lire_termes(Fichier, Ts),
    retractall(sorte_concept(_, _)), retractall(lex_sorte(_, _)), retractall(paire_table(_, _, _)),
    retractall(version_table_lue(_)), retractall(memo_sous(_, _)), retractall(memo_disj(_, _, _)),
    retractall(memo_sens(_, _, _, _)), retractall(table_violation(_)),
    forall(member(sorte(N, C), Ts), assertz(sorte_concept(N, C))),
    forall(member(lexfile_sorte(L, N), Ts), assertz(lex_sorte(L, N))),
    forall(member(paire_declaree(A, B, St), Ts), ( ordonner(A, B, A1, B1), assertz(paire_table(A1, B1, St)) )),
    ( paire_table(_, _, _) -> true ; existence_error(terme_de_table, paire_declaree) ),
    forall(member(version_table(V), Ts), assertz(version_table_lue(V))),
    ( version_table_lue(_) -> true ; existence_error(terme_de_table, version_table) ),
    forall(axiome_disjonction(A, B),
           ( sorte_concept(A, _), sorte_concept(B, _), paire_table(A, B, axiome) -> true
           ; assertz(table_violation(axiome_non_declare_dans_la_table(A, B))) )),
    forall(( paire_table(A, B, axiome), \+ axiome_disjonction(A, B) ),
           assertz(table_violation(axiome_hors_de_la_liste_du_4_6(A, B)))),
    forall(( lex_sorte('noun.object', So) ), assertz(table_violation(noun_object_rattache(So)))),
    forall(sorte_concept(N, C), ( coherent(C) -> true ; assertz(table_violation(inv_s2_sorte_incoherente(N, C))) )),
    forall(( axiome_disjonction(A, B), sorte_concept(A, CA), sorte_concept(B, CB) ), inv_s1(A, CA, B, CB)).

ordonner(A, B, A, B) :- A @< B, !.
ordonner(A, B, B, A).

inv_s1(A, CA, B, CB) :-
    descendants(CA, DA), descendants(CB, DB),
    ord_intersection(DA, DB, I),
    ( I == [] -> true ; I = [E|_], assertz(table_violation(inv_s1(A, B, concept_commun(E)))) ).
descendants(C, D) :- desc_([C], [C], D).
desc_([], V, V).
desc_([X|F], V0, V) :-
    findall(Y, ( wordnet:hyp(Y, X) ; wordnet:ins(Y, X) ), Ys0), sort(Ys0, Ys),
    ord_subtract(Ys, V0, N), ord_union(V0, N, V1), append(N, F, F1),
    desc_(F1, V1, V).

% --- WordNet et WOLF (K de la base : mêmes conventions de graphie que l'adaptateur) -----------------------------------

pas_inclusion(S, P) :- wordnet:hyp(S, P).
pas_inclusion(S, P) :- wordnet:ins(S, P), \+ wordnet:hyp(S, P).

sens_k(L, Cat, Mot, Sens) :-
    (   memo_sens(L, Cat, Mot, S0) -> Sens = S0
    ;   findall(S, sens_un(L, Cat, Mot, S), Ss0), sort(Ss0, Sens), assertz(memo_sens(L, Cat, Mot, Sens))
    ).
sens_un(L, Cat, Mot, S) :- graphies(Mot, Gs), member(W, Gs), sens_graphie(L, Cat, W, S).
graphies(W, [W|Gs]) :-
    findall(G, ( member(De-Vers, ['-'-' ', ' '-'-']), sub_atom(W, _, _, _, De), atomic_list_concat(Ps, De, W),
                 atomic_list_concat(Ps, Vers, G) ), Gs).
sens_graphie(en, Cat, W, S) :- pos_wn(Cat, P), wordnet:s(S, _, W, P, _, _).
sens_graphie(fr, Cat, W, S) :- prefixe_cat(Cat, Pre), ressources:wolf(S, W), S // 100000000 =:= Pre.
pos_wn(n, n). pos_wn(v, v). pos_wn(a, a). pos_wn(a, s). pos_wn(r, r).
prefixe_cat(n, 1). prefixe_cat(v, 2). prefixe_cat(a, 3).

% l'ensemble des ancêtres stricts et de soi
ancetres_wn(S, As) :-
    (   memo_sous(S, A0) -> As = A0
    ;   anc_([S], [S], As), assertz(memo_sous(S, As))
    ).
anc_([], V, V).
anc_([X|F], V0, V) :-
    findall(P, pas_inclusion(X, P), Ps0), sort(Ps0, Ps),
    ord_subtract(Ps, V0, N), ord_union(V0, N, V1), append(N, F, F1),
    anc_(F1, V1, V).

sous_sorte_wn(S, Sorte) :- sorte_concept(Sorte, C), ancetres_wn(S, As), ord_memberchk(C, As).

% INV-S2 : la sorte de la lexfile, quand elle en a une, est parmi les sortes que donne l'hyperonymie
coherent(S) :-
    forall(( wordnet:lexfile(S, Lf), lex_sorte(Lf, A) ), sous_sorte_wn(S, A)).

% disjonction vraie : deux sens cohérents sous les deux sortes d'un axiome
disj_vraie(S, T) :-
    (   memo_disj(S, T, R) -> R == oui
    ;   (   coherent(S), coherent(T), axiome_disjonction(A, B),
            ( sous_sorte_wn(S, A), sous_sorte_wn(T, B) ; sous_sorte_wn(S, B), sous_sorte_wn(T, A) )
        ->  R = oui ; R = non ),
        assertz(memo_disj(S, T, R)),
        R == oui
    ).

% =====================================================================================================================
% La vérification
% =====================================================================================================================

verifier_base(Base, Options, Rapport) :-
    must_be(atom, Base),
    option(empreinte(E), Options, exiger),
    must_be(oneof([exiger, ignorer]), E),
    charger_monde(Base, Options),
    directory_file_path(Base, 'typage_libelles.pl', F),
    lire_ressource(F, Faits),
    once(verifier_(Faits, fraicheur(Base, E), Rapport)).

% sur une liste de faits (mutants) : même monde, déjà chargé par charger_monde/2 ; la fraîcheur n'est pas un fait de ces données
verifier_ressource(Base, Faits, Options, Rapport) :-
    charger_monde(Base, Options),
    once(verifier_(Faits, sans_fraicheur, Rapport)).

verifier_(Faits, Fraicheur, rapport(Verdicts, Violations, Constats, Comptes)) :-
    ranger(Faits),
    controler_version_declaree,
    forall(table_violation(V), violer(table(V))),
    forall(config_inconnue(K), constater(cle_de_configuration_ignoree(K))),
    controler_fraicheur(Fraicheur),
    controler_points,
    classes_de_points,
    controler_domaines_initiaux,
    contraintes_declarees,
    controler_suspensions,
    controler_premisses_enregistrees,
    point_fixe_global(Dstar),
    findall(verdict(P, V, C, R), ( ex(_, P, V, C, Pr), verdict_exclusion(P, V, C, Pr, Dstar, R) ), Verdicts),
    controler_inv_delta2,
    controler_restants(Dstar),
    controler_etats,
    controler_bot(Verdicts),
    controler_temoins,
    controler_contradictions(Dstar),
    constats_globaux(Dstar),
    findall(V, violation(V), Vs0), sort(Vs0, Violations),
    findall(C, constat(C), Cs0), sort(Cs0, Constats),
    comptes(Verdicts, Violations, Comptes).

ranger(Faits) :-
    retractall(pt(_, _, _, _, _, _)), retractall(di(_, _, _)), retractall(ex(_, _, _, _, _)), retractall(dm(_, _, _)),
    retractall(meme(_, _, _)), retractall(app(_, _, _, _)), retractall(tem(_, _)), retractall(prem(_, _)),
    retractall(contra(_, _, _)), retractall(susp(_, _, _)), retractall(version_res(_)), retractall(rep(_, _)), retractall(contrainte(_, _, _)),
    retractall(memo_premisse(_, _)), retractall(violation(_)), retractall(constat(_)),
    retractall(anomalie_point(_, _)), retractall(memo_restreint(_, _)),
    ranger_(Faits, 0),
    (   pt(_, _, _, _, _, _) -> true ; violer(ressource_sans_point) ),
    ( version_res(_) -> true ; violer(ressource_sans_version) ).

ranger_([], _).
ranger_([F|Fs], N) :- ranger_un(F, N, N1), ranger_(Fs, N1).
ranger_un(version_typage(V), N, N) :- !, assertz(version_res(V)).
ranger_un(point(P, No, L, A, C, W), N, N) :- !,
    ( P == p(No, L, A) -> true ; violer(point_mal_nomme(P)) ),
    ( pt(P, _, _, _, _, _) -> violer(point_en_double(P)) ; assertz(pt(P, No, L, A, C, W)) ).
ranger_un(domaine_initial(P, Vs, I), N, N) :- !, ( di(P, _, _) -> violer(domaine_initial_en_double(P)) ; assertz(di(P, Vs, I)) ).
ranger_un(domaine(P, R, E), N, N) :- !, ( dm(P, _, _) -> violer(domaine_en_double(P)) ; assertz(dm(P, R, E)) ).
ranger_un(exclusion(P, V, C, Pr), N, N1) :- !, N1 is N + 1, assertz(ex(N1, P, V, C, Pr)).
ranger_un(meme_point(A, B, M), N, N) :- !, assertz(meme(A, B, M)).
ranger_un(appariement(No, A, B, V), N, N) :- !, assertz(app(No, A, B, V)).
ranger_un(temoin(C, A), N, N) :- !, assertz(tem(C, A)).
ranger_un(premisse(Pr, F), N, N) :- !, assertz(prem(Pr, F)).
ranger_un(contradiction(C, Cs, Pr), N, N) :- !, assertz(contra(C, Cs, Pr)).
ranger_un(suspension(P, C, Vs), N, N) :- !, assertz(susp(P, C, Vs)).
ranger_un(T, _, _) :- domain_error(fait_de_typage_libelles, T).

violer(V) :- ( violation(V) -> true ; assertz(violation(V)) ).
constater(C) :- ( constat(C) -> true ; assertz(constat(C)) ).

% la version de la ressource et la borne de cas sont celles de la configuration (B = 64, § 4.6)
controler_version_declaree :-
    (   version_res(v(V, _, borne_cas(B)))
    ->  ( config_version(V) -> true ; violer(version_de_ressource(V)) ),
        ( config_borne(B) -> true ; violer(borne_des_cas(B)) )
    ;   true
    ).

% toute prémisse enregistrée est fondée, même non citée : les contraintes en sont tirées
controler_premisses_enregistrees :-
    findall(Pr, prem(Pr, _), Ps0), sort(Ps0, Ps),
    forall(( member(Pr, Ps), premisse_ok(Pr, D), D \== ok ), violer(premisse_enregistree_non_fondee(D))).

% --- la fraîcheur et les versions nommées (§ 6.2, § 6.3) -------------------------------------------------------------

controler_fraicheur(sans_fraicheur) :- constater(fraicheur_non_controlee).
controler_fraicheur(fraicheur(_, ignorer)) :- constater(fraicheur_non_controlee).
controler_fraicheur(fraicheur(Base, exiger)) :-
    racine_du_depot(R),
    controler_produit(Base, R, typage_libelles, Verdict),
    ( Verdict == ok -> true ; violer(ressource_perimee(Verdict)) ),
    controler_versions(Base, R).

controler_versions(Base, R) :-
    (   version_res(v(_, empreintes(Es), _)) -> true ; Es = [] ),
    directory_file_path(R, 'oedipamaas/k/sortes_wordnet30.pl', Table),
    forall(member(Nom-Fichier, [iconclass-base('iconclass.pl'), wordnet-base('wordnet.pl'),
                                definitions_index-base('definitions_index.pl'), sortes-abs(Table)]),
           ( chemin_de(Base, Fichier, F), sha256_fichier(F, H),
             ( member(Nom-H0, Es) -> ( H0 == H -> true ; violer(version_differente(Nom)) ) ; violer(version_absente(Nom)) ) )),
    constater(empreintes_k_et_code_non_recalculees).
chemin_de(B, base(N), F) :- directory_file_path(B, N, F).
chemin_de(_, abs(F), F).

% --- les points : l'occurrence existe dans l'analyse enregistrée, avec ce mot et cette catégorie --------------------------

controler_points :-
    forall(pt(P, N, L, A, C, W),
           (   defaut_de_point(N, L, A, C, W, D) -> assertz(anomalie_point(P, D)), violer(point_non_conforme(P, D)) ; true )).

defaut_de_point(_, L, _, _, _, langue_inconnue(L)) :- \+ memberchk(L, [en, fr]), !.
defaut_de_point(N, L, _, _, _, libelle_absent) :- \+ iconclass:libelle(N, L, _), !.
defaut_de_point(N, L, cle(K), C, W, cle_non_conforme) :- !,
    C == n,
    \+ ( cle_de_la_notation(N, K), mot_de_cle(N, L, K, W) ).
defaut_de_point(N, L, A, _, _, ancre_sans_token) :-
    anc_liste(A, As), \+ maplist(token_de(N, L), As, _), !.
defaut_de_point(N, L, A, C, _, categorie_non_conforme) :-
    anc_liste(A, As),
    % l'occurrence partagée avec le parent (préfixe hérité) : la catégorie est celle de l'une des deux analyses
    \+ ( notation_de_l_occurrence(N, L, A, M), maplist(token_de(M, L), As, Ts),
          member(t(_, _, Pos, _, _, _, _), Ts), cat_pos(C, Pos) ), !.
defaut_de_point(N, L, A, _, W, mot_non_conforme) :-
    anc_liste(A, As), maplist(token_de(N, L), As, Ts), \+ mot_conforme(Ts, W).

anc_liste(A, As) :- ( is_list(A) -> As = A ; As = [A] ).
notation_de_l_occurrence(N, _, _, N).
notation_de_l_occurrence(N, L, A, M) :- meme(p(N, L, A), p(M, L, A), prefixe_herite(M)), ancetre_direct(M, N).
cat_pos(n, 'NOUN'). cat_pos(n, 'PROPN'). cat_pos(v, 'VERB'). cat_pos(a, 'ADJ'). cat_pos(a, 'VERB').

% le token p_I_J de la notation dans la langue : t(Forme, Lemme, Pos, Debut, Fin, Tete, Relation)
token_de(N, L, A, T) :-
    atomic_list_concat([p, I0, J0], '_', A), atom_number(I0, I), atom_number(J0, J),
    libelles_lus:partie(N, L, _, _, _, _, Phs), nth1(I, Phs, phrase(Ms)),
    member(mot(J, F, Lm, Pos, _, H, Rel, D, E), Ms), !,
    T = t(F, Lm, Pos, D, E, H, Rel).

% le mot : chaque token y contribue sa forme ou son lemme (avec ou sans pluriel), sans les espaces ni les traits d'union
mot_conforme(Ts, W) :- normaliser(W, NW), mot_conforme_(Ts, NW), !.
mot_conforme_([], '').
mot_conforme_([t(F, Lm, _, _, _, _, _)|Ts], W) :-
    ( V = F ; V = Lm ), variante(V, V1), normaliser(V1, NV), atom_concat(NV, Reste, W), mot_conforme_(Ts, Reste).
variante(V, V).
variante(V, B) :-
    downcase_atom(V, D),
    ( wordnet_exc(D, B) ; member(S, ['s', 'es']), atom_concat(B, S, D) ; atom_concat(R, ies, D), atom_concat(R, y, B) ).
wordnet_exc(F, B) :- current_predicate(wordnet:exc/3), wordnet:exc(_, F, B).
normaliser(A, N) :- downcase_atom(A, D), atomic_list_concat(P1, ' ', D), atomic_list_concat(P1, '', A1),
    atomic_list_concat(P2, '-', A1), atomic_list_concat(P2, '', N).

% la clé d'une notation : la dernière parenthèse
cle_de_la_notation(N, K) :-
    sub_atom(N, B, _, 0, Reste), sub_atom(Reste, 0, 1, _, '('), !,
    Debut is B + 1, sub_atom(N, Debut, Len, 1, K), Len > 0.

% le mot d'une clé : la clé (anglais) ou la partie après les deux-points, au singulier près (l'analyse lemmatise)
mot_de_cle(N, L, K, W) :-
    normaliser(W, NW),
    (   L == en, B = K ; iconclass:libelle(N, L, T), partie_y(T, B) ),
    variante(B, V), normaliser(V, NW), !.
partie_y(T, Y) :- sub_atom(T, B, 1, _, ':'), !, S is B + 1, sub_atom(T, S, _, 0, Y0), rogner(Y0, Y).
partie_y(T, Y) :- sub_atom(T, _, _, 1, I), sub_atom(I, B, 1, _, '('), !, S is B + 1, sub_atom(I, S, _, 0, Y0),
    ( atom_concat('with ', Y1, Y0) -> true ; atom_concat('avec ', Y1, Y0) -> true ; Y1 = Y0 ), rogner(Y1, Y).
rogner(A, B) :- atom_string(A, S0), split_string(S0, "", " .", [S]), atom_string(B, S).

% --- les points identifiés (C-sœurs : préfixe hérité, § 4.4) -------------------------------------------------------------

% l'identification est valide : même langue, ancre, catégorie et mot ; le parent est un ancêtre à travers des « (...) » ;
% le libellé de la sœur est celui du parent suivi de « : » ; les tokens de l'occurrence sont dans le préfixe
meme_valide(P1, P2, Par, Raison) :-
    (   \+ pt(P1, _, _, _, _, _) -> Raison = point_inconnu(P1)
    ;   \+ pt(P2, _, _, _, _, _) -> Raison = point_inconnu(P2)
    ;   pt(P1, N1, L, A, C, W), pt(P2, N2, L2, A2, C2, W2),
        (   \+ (L == L2, A == A2, C == C2, W == W2) -> Raison = points_differents
        ;   N2 \== Par -> Raison = parent_different
        ;   defaut_prefixe(N1, Par, L, D) -> Raison = D
        ;   A \= cle(_), anc_liste(A, As), iconclass:libelle(Par, L, TP), atom_length(TP, LP),
            member(X, As), token_de(N1, L, X, t(_, _, _, _, Fin, _, _)), Fin > LP -> Raison = ancre_hors_prefixe
        ;   Raison = ok
        )
    ).

defaut_prefixe(N, P, L, D) :-
    (   \+ ancetre_direct(P, N) -> D = pas_le_parent
    ;   \+ iconclass:libelle(N, L, _) -> D = libelle_absent
    ;   \+ iconclass:libelle(P, L, _) -> D = libelle_du_parent_absent
    ;   iconclass:libelle(N, L, T), iconclass:libelle(P, L, TP),
        \+ ( atom_concat(TP, Reste, T), ( sub_atom(Reste, 0, _, _, ':') ; sub_atom(Reste, 0, _, _, ' :') ) )
    ->  D = prefixe_different
    ).

% parent direct, en traversant les nœuds « (...) »
ancetre_direct(P, N) :-
    iconclass:enfant(Q, N, _),
    ( Q == P -> true ; sub_atom(Q, _, _, 0, '(...)') -> ancetre_direct(P, Q) ; fail ), !.

classes_de_points :-
    findall(P, pt(P, _, _, _, _, _), Ps0), sort(Ps0, Ps),
    findall(A-B, ( meme(A, B, prefixe_herite(Par)), meme_valide(A, B, Par, R),
                   ( R == ok -> true ; violer(identification_non_fondee(A, B, R)), fail ) ), Aretes),
    composantes(Ps, Aretes, Comps),
    forall(member(Comp, Comps), ( Comp = [Rep|_], forall(member(P, Comp), assertz(rep(P, Rep))) )).

composantes(Sommets, Aretes, Comps) :-
    findall(B-A, member(A-B, Aretes), Inv), append(Aretes, Inv, Sym),
    vertices_edges_to_ugraph(Sommets, Sym, G),
    list_to_assoc(G, GA),
    comps_(Sommets, GA, [], Comps).
comps_([], _, _, []).
comps_([S|Ss], G, Vus, Comps) :-
    (   ord_memberchk(S, Vus) -> comps_(Ss, G, Vus, Comps)
    ;   parcours([S], G, [S], C), ord_union(Vus, C, Vus1), Comps = [C|Cs], comps_(Ss, G, Vus1, Cs)
    ).
parcours([], _, V, V).
parcours([X|F], G, V0, V) :-
    get_assoc(X, G, Ns), ord_subtract(Ns, V0, N), ord_union(V0, N, V1), append(N, F, F1),
    parcours(F1, G, V1, V).

classe(P, C) :- ( rep(P, C0) -> C = C0 ; C = P ).

% --- les domaines initiaux (D2) : recalculés par K et les clôtures DÉCLARÉES, jamais lus de la ressource -----------------

clos(L, C, W) :- config_cloture(L, C, _), sens_k(L, C, W, S), S \== [].
inventaire(P, Vs) :- pt(P, _, L, _, C, W), sens_k(L, C, W, Vs).
domaine_recalcule(P, D, Inv) :-
    pt(P, _, L, _, C, W), sens_k(L, C, W, S),
    ( clos(L, C, W) -> config_cloture(L, C, F), D = S, Inv = clos(F) ; ord_union(S, [bot], D), Inv = ouvert ), !.

controler_domaines_initiaux :-
    forall(pt(P, _, _, _, _, _),
           (   \+ di(P, _, _) -> violer(point_sans_domaine_initial(P))
           ;   di(P, V, I), domaine_recalcule(P, V1, I1),
               ( msort(V, V1) -> true ; violer(domaine_initial_different(P, attendu(V1), trouve(V))) ),
               ( I =@= I1 -> true ; I = clos(_), I1 == ouvert -> violer(inventaire_non_declare_clos(P))
               ; violer(cloture_differente(P, I, I1)) )
           )),
    forall(( pt(P, _, _, _, _, _), \+ dm(P, _, _) ), violer(point_sans_domaine(P))),
    forall(( di(P, _, _), \+ pt(P, _, _, _, _, _) ), violer(domaine_initial_sans_point(P))),
    forall(( dm(P, _, _), \+ pt(P, _, _, _, _, _) ), violer(domaine_sans_point(P))).

% --- les prémisses (§ 6.3 : existent dans les versions nommées, avec le fondement écrit) ----------------------------

premisse_ok(Pr, R) :-
    (   memo_premisse(Pr, R0) -> R = R0
    ;   % un contrôle qui échouerait sans conclure ne vaut pas acceptation
        ( premisse_(Pr, R1) -> R0 = R1 ; R0 = controle_sans_conclusion(Pr) ),
        assertz(memo_premisse(Pr, R0)), R = R0
    ).

premisse_(Pr, R) :-
    (   findall(F, prem(Pr, F), [F]) -> premisse_fait(Pr, F, R)
    ;   prem(Pr, _) -> R = premisse_a_plusieurs_fondements(Pr)
    ;   R = premisse_inconnue(Pr)
    ).

fondement_ok(F, G, Pr, R) :- ( F =@= G -> R = ok ; R = fondement_different(Pr, F) ).

premisse_fait(sens(L, C, W, S), F, R) :- !,
    Pr = sens(L, C, W, S),
    (   sens_k(L, C, W, Ss), ord_memberchk(S, Ss)
    ->  fondement_sens(L, G), fondement_ok(F, G, Pr, R)
    ;   R = premisse_fausse(Pr)
    ).
premisse_fait(inclus(A, B), F, R) :- !,
    (   wordnet:hyp(A, B) -> fondement_ok(F, attestee(prov(wordnet30, hyp)), inclus(A, B), R)
    ;   wordnet:ins(A, B)
    ->  fondement_ok(F, postulat('historique:instance_vaut_inclusion', prov(wordnet30, ins)), inclus(A, B), R)
    ;   R = premisse_fausse(inclus(A, B))
    ).
premisse_fait(lexfile(S, Lf), F, R) :- !,
    (   wordnet:lexfile(S, Lf) -> fondement_ok(F, attestee(prov(wordnet30, lexfile)), lexfile(S, Lf), R)
    ;   R = premisse_fausse(lexfile(S, Lf))
    ).
premisse_fait(paire_disjointe(A, B), F, R) :- !,
    Pr = paire_disjointe(A, B),
    ordonner(A, B, A1, B1),
    (   \+ paire_table(A1, B1, _) -> R = paire_non_declaree(A, B)
    ;   \+ ( paire_table(A1, B1, axiome), axiome_disjonction(A1, B1) ) -> R = paire_non_axiome(A, B)
    ;   table_violation(inv_s1(A1, B1, _)) -> R = paire_viole_inv_s1(A, B)
    ;   version_table_lue(V), config_fondement(paires, G0), copy_term(G0, G), substituer_version(G, V),
        fondement_ok(F, G, Pr, R)
    ).
premisse_fait(non_vacuite, F, R) :- !,
    version_table_lue(V),
    fondement_ok(F, postulat('sortes:non_vacuite_des_concepts', prov(table_sortes, V)), non_vacuite, R).
premisse_fait(exhaustif(sens(L, C, W)), F, R) :- !,
    Pr = exhaustif(sens(L, C, W)),
    (   config_cloture(L, C, G), clos(L, C, W) -> fondement_ok(F, G, Pr, R)
    ;   R = inventaire_non_declare_clos(Pr)
    ).
premisse_fait(prefixe_herite(N, P), F, R) :- !,
    Pr = prefixe_herite(N, P),
    findall(L, ( meme(P1, _, prefixe_herite(P)), pt(P1, N, L, _, _, _) ), Ls0), sort(Ls0, Ls),
    (   Ls == [] -> R = identification_absente(Pr)
    ;   member(L, Ls), defaut_prefixe(N, P, L, D) -> R = prefixe_non_fonde(Pr, D)
    ;   config_fondement(p_pref, G), fondement_ok(F, G, Pr, R)
    ).
premisse_fait(appariement(N, A, B), F, R) :- !,
    Pr = appariement(N, A, B),
    (   \+ app(N, A, B, _) -> R = appariement_non_enregistre(Pr)
    ;   app(N, A, B, vitale(Ar)), defaut_appariement(N, A, B, Ar, D) -> R = D
    ;   config_fondement(p_trad, G), fondement_ok(F, G, Pr, R)
    ).
premisse_fait(classement(N, Y, X, libelle(L, T)), F, R) :- !,
    Pr = classement(N, Y, X, libelle(L, T)),
    (   defaut_classement(N, Y, X, L, T, D) -> R = D
    ;   config_fondement(p_cls, G), fondement_ok(F, G, Pr, R)
    ).
premisse_fait(Pr, _, premisse_de_forme_inconnue(Pr)).

substituer_version(G, V) :- ( sub_term(table_sortes(X), G), var(X) -> X = V ; true ).

fondement_sens(en, attestee(prov(wordnet30, synset))).
fondement_sens(fr, hypothese(connaissance_non_attestee, prov(wolf, omw_1_4), conditions(fr, historique))).

% --- l'appariement : le graphe A_N et l'arête vitale (§ 4.2) ---------------------------------------------------------------
% A_N : les occurrences du libellé anglais et du libellé français de N ; arête si même catégorie et un sens commun.
% L'arête (u, v) est vitale si la retirer fait baisser la taille du couplage maximum (méthode : chemins augmentants,
% avec et sans l'arête), indépendante de la décomposition de Dulmage-Mendelsohn.

defaut_appariement(N, A, B, Declarees, R) :-
    (   \+ pt(A, N, en, _, _, _) -> R = appariement_hors_notation(A)
    ;   \+ pt(B, N, fr, _, _, _) -> R = appariement_hors_notation(B)
    ;   \+ arete(N, A, B) -> R = arete_sans_sens_commun(N, A, B)
    ;   graphe(N, G), msort(Declarees, D1), D1 \== G -> R = graphe_different(N)
    ;   graphe(N, G), \+ vitale(G, A-B) -> R = arete_non_vitale(N, A, B)
    ;   graphe_etendu(N, G2), \+ vitale(G2, A-B) -> R = arete_non_vitale_avec_tous_les_mots(N, A, B)
    ;   fail
    ).

arete(_, A, B) :-
    pt(A, _, en, _, C, _), pt(B, _, fr, _, C, _), inventaire(A, SA), inventaire(B, SB), ord_intersect(SA, SB).

graphe(N, G) :-
    findall(A-B, ( pt(A, N, en, _, _, _), pt(B, N, fr, _, _, _), arete(N, A, B) ), G0), sort(G0, G).

% avec, en plus, les mots de contenu qu'aucun point ne couvre (hors noms propres et mots grammaticaux « other », « autre »)
graphe_etendu(N, G) :-
    findall(S, sommet(N, en, S), En), findall(S, sommet(N, fr, S), Fr),
    findall(IdA-IdB, ( member(s(IdA, C, SA), En), member(s(IdB, C, SB), Fr), ord_intersect(SA, SB) ), G0), sort(G0, G).

sommet(N, L, s(P, C, S)) :- pt(P, N, L, _, C, _), inventaire(P, S).
sommet(N, L, s(tok(L, K, A), C, S)) :-
    libelles_lus:partie(N, L, K, _, _, _, Phs), nth1(I, Phs, phrase(Ms)),
    member(mot(J, F, Lm, Pos, _, _, _, _, _), Ms), cat_pos(C, Pos), Pos \== 'PROPN',
    char_code_lettre(F), downcase_atom(Lm, W), \+ memberchk(W, [other, autre]),
    atomic_list_concat([p, I, J], '_', A),
    \+ couvert(N, L, K, Ms, J, A),
    sens_k(L, C, W, S), S \== [].
char_code_lettre(F) :- atom_codes(F, Cs), member(C, Cs), code_type(C, alpha), !.
% couvert par un point (ancres : la première partie qui porte l'ancre), ou le mot-clé : les mots après les deux-points
couvert(N, L, K, _, _, A) :-
    partie_de_l_ancre(N, L, A, K), pt(_, N, L, Anc, _, _), Anc \= cle(_), anc_liste(Anc, As), memberchk(A, As), !.
couvert(N, L, _, Ms, J, _) :-
    pt(_, N, L, cle(_), _, _), member(mot(J0, ':', _, _, _, _, _, _, _), Ms), J > J0, !.
partie_de_l_ancre(N, L, A, K) :-
    atomic_list_concat([p, I0, J0], '_', A), atom_number(I0, I), atom_number(J0, J),
    libelles_lus:partie(N, L, K, _, _, _, Phs), nth1(I, Phs, phrase(Ms)), memberchk_mot(J, Ms), !.
memberchk_mot(J, Ms) :- member(mot(J, _, _, _, _, _, _, _, _), Ms), !.

vitale(G, U-V) :-
    memberchk(U-V, G),
    taille_couplage(G, K), selectchk(U-V, G, G1), !, taille_couplage(G1, K1), K1 < K.

taille_couplage(G, K) :-
    findall(U, member(U-_, G), Us0), sort(Us0, Us),
    foldl(augmenter(G), Us, [], M), length(M, K).
augmenter(G, U, M0, M) :- ( chemin_augmentant(G, U, M0, [], _, M1) -> M = M1 ; M = M0 ).
% chemin augmentant depuis U ; M : liste V-U
chemin_augmentant(G, U, M0, Vus0, Vus, M) :-
    findall(V, member(U-V, G), Vs),
    essayer(Vs, G, U, M0, Vus0, Vus, M).
essayer([V|Vs], G, U, M0, Vus0, Vus, M) :-
    (   memberchk(V, Vus0) -> essayer(Vs, G, U, M0, Vus0, Vus, M)
    ;   selectchk(V-U1, M0, M1)
    ->  (   chemin_augmentant(G, U1, M1, [V|Vus0], Vus, M2)
        ->  M = [V-U|M2]
        ;   essayer(Vs, G, U, M0, [V|Vus0], Vus, M)
        )
    ;   Vus = [V|Vus0], M = [V-U|M0]
    ).

% --- le classement « X : Y » (P_cls, § 4.3 et § 4.6) -------------------------------------------------------------------------

defaut_classement(N, Y, X, L, T, R) :-
    (   \+ pt(Y, N, L, _, n, _) -> R = classement_point_inconnu(Y)
    ;   \+ pt(X, N, L, _, n, _) -> R = classement_point_inconnu(X)
    ;   \+ iconclass:libelle(N, L, T) -> R = libelle_different(N, L)
    ;   \+ libelles_lus:type(N, classe) -> R = type_non_classe(N)
    ;   \+ forme_classement(N, L, T, _, _) -> R = forme_du_libelle(N, L)
    ;   coordination(N, L, W) -> R = coordination(N, L, W)
    ;   forme_classement(N, L, T, Coupe, _), pt(X, _, _, AX, _, _), \+ avant(N, L, AX, Coupe) -> R = tete_hors_du_classifieur(X)
    ;   forme_classement(N, L, T, Coupe, _), pt(Y, _, _, AY, _, _), \+ apres(N, L, AY, Coupe) -> R = cle_hors_du_classe(Y)
    ;   forme_classement(N, L, T, Coupe, _), modificateur(N, L, Coupe, M) -> R = classifieur_modifie(N, L, M)
    ;   suspension(L, N, V) -> R = axiome_suspendu(N, L, V)
    ;   declare_suspendu(Y, X) -> R = axiome_declare_suspendu(Y, X)
    ;   fail
    ).

% la forme « X : Y » (ou « X (with / avec NAME) ») d'un libellé en UNE partie ; Coupe : la position, dans le texte de la partie,
% qui sépare le classifieur (avant) de la clé (après). Un libellé en plusieurs parties (« ~ ») n'est pas la forme du § 4.3.
forme_classement(N, L, T, Coupe, Genre) :-
    findall(Ms-Txt, libelles_lus:partie(N, L, _, _, Txt, _, [phrase(Ms)]), [Ms-Txt]),
    findall(1, libelles_lus:partie(N, L, _, _, _, _, _), [_]),
    (   findall(D, member(mot(_, ':', _, _, _, _, _, D, _), Ms), [Coupe]) -> Genre = deux_points,
        sub_atom(T, _, _, _, ':')
    ;   \+ sub_atom(T, _, _, _, ':'), ( L == en -> M = ' (with ' ; M = ' (avec ' ), sub_atom(T, _, _, _, M),
        cle_de_la_notation(N, _) -> atom_length(Txt, Len), Coupe is Len + 1, Genre = avec
    ).

declare_suspendu(Y, X) :-
    ( susp(Y, cls(Q), _), cibles(Q, Qs), memberchk(X, Qs) -> true ; susp(X, cls(Q), _), cibles(Q, Qs), memberchk(Y, Qs) ).

coordination(N, L, W) :-
    tokens_libelle(N, L, Ts), member(t(F, _, _, _, _, _, _), Ts), downcase_atom(F, W), memberchk(W, [and, et]), !.
tokens_libelle(N, L, Ts) :-
    findall(t(F, Lm, Pos, D, E, H, Rel),
            ( libelles_lus:partie(N, L, _, _, _, _, Phs), member(phrase(Ms), Phs),
              member(mot(_, F, Lm, Pos, _, H, Rel, D, E), Ms) ), Ts).

avant(N, L, A, Coupe) :- A \= cle(_), anc_liste(A, As), forall(member(X, As), ( token_de(N, L, X, t(_, _, _, _, F, _, _)), F =< Coupe )).
apres(N, _, cle(K), _) :- !, cle_de_la_notation(N, K).
apres(N, L, A, Coupe) :- anc_liste(A, As), forall(member(X, As), ( token_de(N, L, X, t(_, _, _, D, _, _, _)), D >= Coupe )).

% un mot de contenu du classifieur qu'aucune tête ne couvre (« other », « autre » sont grammaticaux) : Q-D, strict
modificateur(N, L, Coupe, M) :-
    libelles_lus:partie(N, L, _, _, _, _, [phrase(Ms)|_]),
    member(mot(J, F, _, Pos, _, _, _, _, E), Ms), E =< Coupe, memberchk(Pos, ['NOUN', 'PROPN', 'ADJ', 'VERB', 'NUM']),
    downcase_atom(F, M), \+ memberchk(M, [other, others, autre, autres]),
    atomic_list_concat([p, 1, J], '_', A),
    \+ ( tete_point(N, L, Coupe, P), pt(P, _, _, Anc, _, _), anc_liste(Anc, As), memberchk(A, As) ), !.

% une tête du classifieur : un point nominal avant la coupe, dont l'occurrence est la racine de la partie, ou coordonnée
% ou apposée à elle (un complément, « les outils d'un artisan », n'est pas un classifieur)
tete_point(N, L, Coupe, P) :-
    pt(P, N, L, A, n, _), A \= cle(_), avant(N, L, A, Coupe),
    anc_liste(A, As), member(X, As), token_de(N, L, X, _), atomic_list_concat([p, _, J0], '_', X), atom_number(J0, J),
    libelles_lus:partie(N, L, _, _, _, _, [phrase(Ms)|_]), tete_syntaxique(Ms, J, 10), !.
tete_syntaxique(Ms, J, K) :-
    K > 0, member(mot(J, _, _, _, _, H, Rel, _, _), Ms), !,
    ( H =:= 0 -> true ; memberchk(Rel, [conj, appos, list, parataxis]), K1 is K - 1, tete_syntaxique(Ms, H, K1) ).

% têtes en apposition lue par l'analyse : la tête de la seconde est la première, relation « appos »
apposition(N, L, Ps) :-
    Ps = [P0|Reste], pt(P0, _, _, A0, _, _), anc_liste(A0, As0),
    forall(member(P, Reste),
           ( pt(P, _, _, A, _, _), anc_liste(A, As), member(X, As), token_de(N, L, X, t(_, _, _, _, _, H, appos)),
             member(Y, As0), atomic_list_concat([p, _, J], '_', Y), atom_number(J, H) )).

% --- la suspension d'un axiome par changement d'état (§ 4.6) ------------------------------------------------------------------
% un verbe du libellé de N ou d'un ancêtre, dans la langue du point, dont un sens (K : WordNet, WOLF) est classé
% verb.change dans WordNet
suspension(L, N, Verbe) :-
    lignee(N, Ns), member(M, Ns), tokens_libelle(M, L, Ts), member(t(_, Lm, 'VERB', _, _, _, _), Ts),
    downcase_atom(Lm, Verbe), sens_de_changement(L, Verbe, _), !.
sens_de_changement(L, Verbe, S) :- sens_k(L, v, Verbe, Ss), member(S, Ss), wordnet:lexfile(S, 'verb.change').
% N et tous ses ancêtres (une notation peut avoir plusieurs parents)
lignee(N, Ns) :- lignee_([N], [N], Ns).
lignee_([], V, V).
lignee_([X|F], V0, V) :-
    findall(P, iconclass:enfant(P, X, _), Ps0), sort(Ps0, Ps), ord_subtract(Ps, V0, Nv), ord_union(V0, Nv, V1),
    append(Nv, F, F1), lignee_(F1, V1, V).

% les suspensions consignées (§ 4.6 : « consignée dans la ressource ») sont fondées : point, contrainte, verbes
controler_suspensions :-
    % « un fait par point de la contrainte » (§ 6.2) : chaque point nommé par une suspension a la sienne, en retour
    forall(( susp(P, cls(Q), _), cibles(Q, Qs), member(X, Qs), \+ ( susp(X, cls(Q2), _), cibles(Q2, Q2s), memberchk(P, Q2s) ) ),
           violer(suspension_partielle(P, X))),
    forall(susp(P, C, Vs),
           (   defaut_suspension(P, C, Vs, D) -> violer(suspension_non_fondee(P, D)) ; true )).
defaut_suspension(P, C, Vs, D) :-
    (   \+ pt(P, _, _, _, _, _) -> D = point_inconnu
    ;   C \= cls(_) -> D = contrainte_inattendue(C)
    ;   C = cls(Q), cibles(Q, Qs), member(X, Qs), \+ pt(X, _, _, _, _, _) -> D = point_inconnu_de_la_contrainte(X)
    ;   Vs == [] -> D = sans_verbe
    ;   pt(P, N, L, _, _, _), member(V, Vs), \+ verbe_de_la_lignee(N, L, V) -> D = verbe_non_fonde(V)
    ;   fail
    ).
cibles(Q, Qs) :- ( is_list(Q) -> Qs = Q ; Qs = [Q] ).
verbe_de_la_lignee(N, L, verbe_de_changement(M, L, W, S)) :-
    lignee(N, Ns), memberchk(M, Ns),
    tokens_libelle(M, L, Ts), member(t(_, Lm, 'VERB', _, _, _, _), Ts), downcase_atom(Lm, W),
    sens_de_changement(L, W, S), !.

% --- les contraintes déclarées par la ressource et légitimes ----------------------------------------------------------------
% contrainte(id, [A, B], id(A, B)) ; contrainte(cls, [Y|Xs], cls(Y, Xs)) ; les points sont des classes

contraintes_declarees :-
    findall(N-A-B, ( app(N, A, B, vitale(Ar)),
                     ( defaut_appariement(N, A, B, Ar, D) -> violer(appariement_refuse(D)), fail ; true ) ), Is),
    forall(member(_-A-B, Is), ( classe(A, CA), classe(B, CB), ajouter_contrainte(id, [CA, CB], id(CA, CB)) )),
    findall(cl(N, Y, L, X), ( prem(classement(N, Y, X, libelle(L, T)), _),
                              premisse_ok(classement(N, Y, X, libelle(L, T)), ok) ), Cls0),
    sort(Cls0, Cls),
    findall(N-Y-L, member(cl(N, Y, L, _), Cls), Clefs0), sort(Clefs0, Clefs),
    forall(member(N-Y-L, Clefs), contrainte_de_classement(N, Y, L)).

contrainte_de_classement(N, Y, L) :-
    iconclass:libelle(N, L, T), forme_classement(N, L, T, Coupe, _),
    findall(P, tete_point(N, L, Coupe, P), Ps0), sort(Ps0, Ps),
    classe(Y, CY),
    (   Ps = [_, _|_], \+ apposition(N, L, Ps)
    ->  maplist(classe, Ps, CXs0), sort(CXs0, CXs), ajouter_contrainte(cls, [CY|CXs], cls(CY, CXs))
    ;   forall(member(P, Ps), ( classe(P, CX), ajouter_contrainte(cls, [CY, CX], cls(CY, [CX])) ))
    ).

ajouter_contrainte(G, Vs, C) :- ( contrainte(G, Vs, C) -> true ; assertz(contrainte(G, Vs, C)) ).

% --- le point fixe (§ 3.6 ; D4) : par composante, révision jusqu'à stabilité --------------------------------------------
% la sémantique : une identité admet (s, s), (s, bot) si s hors de l'inventaire de l'autre, (bot, bot) ; un classement
% admet (y, x) si y ou x est bot, ou si aucune paire d'axiome ne les sépare ; avec plusieurs têtes, une suffit

ok_id(P, Q, S, T) :-
    (   S == bot, T == bot -> true
    ;   S == bot -> inventaire(P, I), \+ ord_memberchk(T, I)
    ;   T == bot -> inventaire(Q, I), \+ ord_memberchk(S, I)
    ;   S == T
    ).
ok_cls(Src, Y, X) :- ( Y == bot -> true ; X == bot -> true ; \+ disj(Src, Y, X) ).

disj(vraie, S, T) :- disj_vraie(S, T).
disj(citees(E, Lx, Paires), S, T) :-
    member(A-B, Paires),
    ( sous_citee(E, Lx, S, A), sous_citee(E, Lx, T, B) ; sous_citee(E, Lx, S, B), sous_citee(E, Lx, T, A) ), !.
% sous la sorte A, avec la lexfile citée et, si elle a une sorte, le chemin vers elle : uniquement par les faits cités
sous_citee(E, Lx, S, A) :-
    sorte_concept(A, C), chemin_cite(E, S, C),
    memberchk(S-Lf, Lx), ( lex_sorte(Lf, B) -> sorte_concept(B, CB), chemin_cite(E, S, CB) ; true ),
    coherent(S).
chemin_cite(E, S, C) :- chemin_cite_(E, [S], [S], C).
chemin_cite_(E, [X|F], V, C) :-
    (   X == C -> true
    ;   findall(P, get_pas(E, X, P), Ps0), sort(Ps0, Ps), ord_subtract(Ps, V, N), ord_union(V, N, V1), append(N, F, F1),
        chemin_cite_(E, F1, V1, C)
    ).
get_pas(E, X, P) :- member(X-P, E).

% reviser(+Source, +Contrainte, +D0, -D) : D0, D : assoc classe -> liste ordonnée
reviser(_, id(A, B), D0, D) :- !,
    get_assoc(A, D0, DA), get_assoc(B, D0, DB),
    transferer(A, B, DA, DB, DA1),
    put_assoc(A, D0, DA1, D1),
    transferer(B, A, DB, DA1, DB1),
    put_assoc(B, D1, DB1, D).
reviser(Src, cls(Y, Xs), D0, D) :-
    get_assoc(Y, D0, DY), maplist(domaine_de(D0), Xs, DXs),
    (   member([], DXs) -> DY1 = []
    ;   include(soutenu_y(Src, DXs), DY, DY1)
    ),
    put_assoc(Y, D0, DY1, D1),
    revise_tetes(Src, Xs, DXs, DY1, 1, D1, D).
% le domaine de P sous l'identité avec Q (§ 4.2) : consistance d'arc ; si Q n'a plus de bot (théorème T2), le bot de P n'a
% plus d'instance que les concepts de Q hors de l'inventaire de P, qui sont alors écrits (« le domaine devient, en
% concepts, celui de l'autre »)
transferer(P, Q, DP, DQ, D) :-
    (   memberchk(bot, DQ)
    ->  include(soutenu_par(P, Q, DQ), DP, D)
    ;   exclude(==(bot), DP, CP), include(dans(DQ), CP, Communs),
        (   memberchk(bot, DP) -> inventaire(P, VP), ord_subtract(DQ, VP, Neufs) ; Neufs = [] ),
        ord_union(Communs, Neufs, D)
    ).
soutenu_par(P, Q, DQ, S) :- member(T, DQ), ok_id(P, Q, S, T), !.
dans(L, X) :- memberchk(X, L).
domaine_de(D, V, Dom) :- get_assoc(V, D, Dom).
soutenu_y(Src, DXs, V) :- member(DX, DXs), member(T, DX), ok_cls(Src, V, T), !.
revise_tetes(_, [], _, _, _, D, D).
revise_tetes(Src, [X|Xs], DXs, DY, I, D0, D) :-
    nth1(I, DXs, DX, Autres),
    include(soutenu_x(Src, DY, Autres), DX, DX1),
    put_assoc(X, D0, DX1, D1),
    I1 is I + 1, revise_tetes(Src, Xs, DXs, DY, I1, D1, D).
soutenu_x(Src, DY, Autres, T) :-
    member(Y, DY), ( ok_cls(Src, Y, T) -> true ; member(DX, Autres), member(T2, DX), ok_cls(Src, Y, T2) ), !.

fixer(Src, Cs, D0, D) :-
    foldl(reviser(Src), Cs, D0, D1),
    ( D1 == D0 -> D = D0 ; assoc_to_list(D1, L1), assoc_to_list(D0, L0), L1 == L0 -> D = D1 ; fixer(Src, Cs, D1, D) ).

% le domaine initial d'une classe : l'intersection de celles de ses points (qui sont le même mot)
domaine_classe(C, D) :- domaine_recalcule(C, D, _).

% les composantes des contraintes : [comp(Classes, Contraintes)]
composantes_contraintes(Classes, Contraintes, Comps) :-
    findall(A-B, ( member(C, Contraintes), portee(C, [A|R]), member(B, R) ), Aretes),
    composantes(Classes, Aretes, Cs),
    index_contraintes(Contraintes, Idx),
    maplist(contraintes_de_la_composante(Idx), Cs, Comps).
contraintes_de_la_composante(Idx, Vars, comp(Vars, Cts)) :-
    findall(Ct, ( member(V, Vars), get_assoc(V, Idx, L), member(Ct, L) ), Cts0), sort(Cts0, Cts).
portee(id(A, B), [A, B]).
portee(cls(Y, Xs), [Y|Xs]).
index_contraintes(Cs, Idx) :-
    findall(V-C, ( member(C, Cs), portee(C, [V|_]) ), Ps0), msort(Ps0, Ps1), group_pairs_by_key(Ps1, G),
    list_to_assoc(G, Idx).

% Dstar : assoc classe -> domaine après point fixe de sa composante ; composante vidée si un domaine l'est (§ 4.6)
point_fixe_global(Dstar-Infos) :-
    findall(C, ( rep(_, C) ), Cl0), sort(Cl0, Classes),
    findall(C, contrainte(_, _, C), Cts0), sort(Cts0, Cts),
    composantes_contraintes(Classes, Cts, Comps),
    empty_assoc(E),
    foldl(point_fixe_composante, Comps, E-[], Dstar-Infos).

point_fixe_composante(comp(Vars, Cts), D0-I0, D-[info(Vars, Cts, Vide)|I0]) :-
    maplist(paire_domaine, Vars, Ps),
    list_to_assoc(Ps, Di),
    fixer(vraie, Cts, Di, Df),
    ( ( member(V, Vars), get_assoc(V, Df, []) ) -> Vide = oui ; Vide = non ),
    foldl(reporter_domaine(Vide, Df), Vars, D0, D).
paire_domaine(V, V-Dom) :- domaine_classe(V, Dom).
reporter_domaine(oui, _, V, A0, A) :- put_assoc(V, A0, [], A).
reporter_domaine(non, Df, V, A0, A) :- get_assoc(V, Df, X), put_assoc(V, A0, X, A).

composante_de(Infos, Classe, info(Vars, Cts, Vide)) :- member(info(Vars, Cts, Vide), Infos), memberchk(Classe, Vars), !.

% --- le verdict d'une exclusion ------------------------------------------------------------------------------------------------

verdict_exclusion(P, V, C, Pr, Dstar, R) :-
    ( raison_de_refus(P, V, C, Pr, Dstar, Raison) -> R = refusee(Raison) ; R = acceptee ).

raison_de_refus(P, _, _, _, _, point_inconnu(P)) :- \+ pt(P, _, _, _, _, _), !.
raison_de_refus(P, V, _, _, _, valeur_hors_domaine_initial) :- \+ ( di(P, Vs, _), memberchk(V, Vs) ), !.
raison_de_refus(P, V, _, _, _, valeur_dans_le_domaine_restant) :- dm(P, R, _), memberchk(V, R), !.
raison_de_refus(P, _, _, _, _, point_non_conforme(D)) :- anomalie_point(P, D), !.
raison_de_refus(_, bot, C, _, _, bot_exclu_par_compatibilite) :- compatibilite_seule(C), !.
raison_de_refus(_, _, _, [], _, sans_premisse) :- !.
raison_de_refus(_, _, _, Pr, _, D) :- member(X, Pr), premisse_ok(X, D), D \== ok, !.
raison_de_refus(P, V, cat, _, _, categorie_compatible) :- !,
    pt(P, _, _, _, Cat, _), ( V == bot -> true ; prefixe_cat(Cat, Pre), V // 100000000 =:= Pre ).
raison_de_refus(P, _, C, _, Dstar, D) :- contrainte_inapplicable(C, P, Dstar, D), !.
raison_de_refus(P, V, _, _, Dstar-_, valeur_avec_support(V)) :-
    classe(P, CP), \+ ( get_assoc(CP, Dstar, D), \+ memberchk(V, D) ), !.
raison_de_refus(P, V, C, Pr, _, premisses_insuffisantes(C)) :- \+ exclue_par_les_citees(P, V, Pr), !.

compatibilite_seule(cls(_)).
compatibilite_seule(cat).
compatibilite_seule(ac(_, S)) :- \+ memberchk(sans_temoin, S), \+ memberchk(trad(_), S).

% la contrainte nommée par l'exclusion doit correspondre à une contrainte déclarée légitime qui porte sur la classe
contrainte_inapplicable(trad(Q), P, _, D) :- !,
    classe(P, CP), classe(Q, CQ),
    \+ ( contrainte(id, _, id(CP, CQ)) ; contrainte(id, _, id(CQ, CP)) ),
    D = pas_d_appariement(P, Q).
contrainte_inapplicable(cls(Q), P, _, D) :- Q = p(_, _, _), !,
    classe(P, CP), classe(Q, CQ),
    (   contrainte(cls, _, cls(CQ, Xs)), memberchk(CP, Xs) -> fail
    ;   contrainte(cls, _, cls(CP, [CQ])) -> fail
    ;   contrainte(cls, _, cls(CP, Xs2)), memberchk(CQ, Xs2) -> D = disjonction_de_tetes_attendue(P, Q)
    ;   D = pas_de_classement(P, Q)
    ).
contrainte_inapplicable(cls(L), P, _, D) :- is_list(L), !,
    classe(P, CP), maplist(classe, L, CL0), sort(CL0, CL),
    \+ contrainte(cls, _, cls(CP, CL)),
    D = pas_de_classement_disjonctif(P, L).
contrainte_inapplicable(ac(comp(C), Supports), P, _-Infos, D) :- !,
    classe(P, CP),
    (   \+ composante_de(Infos, CP, _) -> D = composante_inconnue
    ;   composante_de(Infos, CP, info(Vars, Cts, Vide)),
        (   classe(C, CC), \+ memberchk(CC, Vars) -> D = composante_differente(C)
        ;   member(S, Supports), \+ support_fonde(S, Vars, Cts, Vide) -> D = support_inapplicable(S)
        ;   fail
        )
    ).
contrainte_inapplicable(C, _, _, contrainte_de_forme_inconnue(C)).

support_fonde(sans_temoin, _, _, oui).
support_fonde(trad(Q), _, Cts, _) :- classe(Q, CQ), ( memberchk(id(CQ, _), Cts) ; memberchk(id(_, CQ), Cts) ), !.
support_fonde(cls(Q), _, Cts, _) :- Q = p(_, _, _), !, classe(Q, CQ), member(cls(Y, Xs), Cts), ( Y == CQ ; memberchk(CQ, Xs) ), !.
support_fonde(cls(L), _, Cts, _) :- is_list(L), maplist(classe, L, C0), sort(C0, CL), memberchk(cls(_, CL), Cts).

% --- la suffisance : les seules prémisses citées doivent retirer la valeur (le certificat du § 5.3) -----------------------

exclue_par_les_citees(P, V, Pr) :-
    sort(Pr, Cle),
    (   memo_restreint(Cle, W) -> true ; monde_restreint(Cle, W), assertz(memo_restreint(Cle, W)) ),
    W = w(Rep, D),
    classe_r(Rep, P, CP),
    ( get_assoc(CP, D, X) -> \+ memberchk(V, X) ; domaine_restreint(Cle, CP, X), \+ memberchk(V, X) ).

classe_r(Rep, P, C) :- ( get_assoc(P, Rep, C0) -> C = C0 ; C = P ).

monde_restreint(Pr, w(Rep, D)) :-
    % identifications : seuls les préfixes hérités cités
    findall(N, member(prefixe_herite(N, _), Pr), Ns0), sort(Ns0, Ns),
    findall(A-B, ( meme(A, B, prefixe_herite(Par)), pt(A, N, _, _, _, _), memberchk(N, Ns),
                   memberchk(prefixe_herite(N, Par), Pr) ), Aretes),
    findall(X, ( member(X-_, Aretes) ; member(_-X, Aretes) ), S0), sort(S0, Sommets),
    composantes(Sommets, Aretes, Cps),
    findall(M-R, ( member([R|Ms], Cps), member(M, [R|Ms]) ), Ps0), sort(Ps0, Ps), list_to_assoc(Ps, Rep),
    % contraintes citées
    findall(id(CA, CB), ( member(appariement(_, A, B), Pr), classe_r(Rep, A, CA), classe_r(Rep, B, CB) ), Is),
    findall(N-Y-L-X, member(classement(N, Y, X, libelle(L, _)), Pr), Ks0), sort(Ks0, Ks),
    findall(N-Y-L, member(N-Y-L-_, Ks), Kc0), sort(Kc0, Kc),
    findall(C, ( member(N-Y-L, Kc), contrainte_citee(Rep, Ks, N, Y, L, C) ), Cls),
    append(Is, Cls, Cts0), sort(Cts0, Cts),
    findall(C, ( member(Ct, Cts), portee(Ct, Po), member(C, Po) ), Va0), sort(Va0, Vars),
    maplist(paire_restreinte(Pr), Vars, DPs), list_to_assoc(DPs, D0),
    source_citee(Pr, Src),
    fixer(Src, Cts, D0, D1),
    % une composante vidée : toute la composante (§ 4.6)
    composantes_contraintes(Vars, Cts, Comps),
    foldl(vider_composante(D1), Comps, D1, D).
paire_restreinte(Pr, C, C-Dom) :- domaine_restreint(Pr, C, Dom).
vider_composante(D1, comp(Vs, _), A0, A) :-
    (   member(V0, Vs), get_assoc(V0, D1, []) -> foldl(vider_variable, Vs, A0, A) ; A = A0 ).
vider_variable(V, A0, A) :- put_assoc(V, A0, [], A).

contrainte_citee(Rep, Ks, N, Y, L, C) :-
    iconclass:libelle(N, L, T), forme_classement(N, L, T, Coupe, _),
    findall(P, tete_point(N, L, Coupe, P), Ps0), sort(Ps0, Ps),
    classe_r(Rep, Y, CY),
    (   Ps = [_, _|_], \+ apposition(N, L, Ps)
    ->  maplist(classe_r(Rep), Ps, CXs0), sort(CXs0, CXs), C = cls(CY, CXs)
    ;   member(P, Ps), memberchk(N-Y-L-P, Ks), classe_r(Rep, P, CX), C = cls(CY, [CX])
    ).

domaine_restreint(Pr, C, D) :-
    pt(C, _, L, _, Cat, W), sens_k(L, Cat, W, S),
    ( memberchk(exhaustif(sens(L, Cat, W)), Pr) -> D = S ; ord_union(S, [bot], D) ), !.

source_citee(Pr, citees(E, Lx, Paires)) :-
    findall(A-B, member(inclus(A, B), Pr), E),
    findall(S-Lf, member(lexfile(S, Lf), Pr), Lx),
    (   memberchk(non_vacuite, Pr)
    ->  findall(A-B, ( member(paire_disjointe(A0, B0), Pr), ordonner(A0, B0, A, B) ), Paires)
    ;   Paires = []
    ).

% =====================================================================================================================
% Les invariants (§ 7.1)
% =====================================================================================================================

controler_inv_delta2 :-
    forall(( di(P, I, _), dm(P, R, _) ),
           ( msort(I, IS), msort(R, RS),
             ord_subtract(IS, RS, Retirees),
             findall(V, ex(_, P, V, _, _), Es0), sort(Es0, Es),
             ord_subtract(Retirees, Es, SansCit), ord_subtract(Es, Retirees, Exclues_presentes),
             ( SansCit == [] -> true ; violer(inv_delta2_retrait_sans_exclusion(P, SansCit)) ),
             ( Exclues_presentes == [] -> true ; violer(inv_delta2_valeur_exclue_presente(P, Exclues_presentes)) ) )),
    forall(( ex(_, P, _, _, _), \+ pt(P, _, _, _, _, _) ), violer(exclusion_sans_point(P))),
    % les points identifiés ont le même domaine restant
    forall(( rep(P, C), P \== C, dm(P, R1, _), dm(C, R2, _), msort(R1, S1), msort(R2, S2), S1 \== S2 ),
           violer(domaines_differents_de_points_identifies(P, C))).

% le domaine restant contre le point fixe : toute valeur soutenue y est (une valeur écrite par le transfert n'est pas
% dans le domaine initial : sans elle au restant, elle serait retirée sans exclusion) ; aucune valeur hors du domaine
% initial n'y figure sans support
controler_restants(Dstar-_) :-
    forall(( pt(P, _, _, _, _, _), dm(P, R, _), di(P, I, _), classe(P, C), get_assoc(C, Dstar, D) ),
           ( msort(R, RS), msort(I, IS),
             ord_subtract(D, RS, Manquantes), ord_subtract(Manquantes, IS, Transferees),
             ( Transferees == [] -> true ; violer(valeur_transferee_absente_du_restant(P, Transferees)) ),
             ord_subtract(RS, IS, Extra), ord_subtract(Extra, D, SansSupport),
             ( SansSupport == [] -> true ; violer(restant_hors_initial_sans_support(P, SansSupport)) ) )).

controler_etats :-
    forall(( dm(P, R, E), di(P, I, _) ),
           ( etat_attendu(R, I, E1), ( E1 == E -> true ; violer(etat_different(P, E, attendu(E1))) ) )).
% ordre : vide, fixe, inchangé, ouvert (§ 4.6)
etat_attendu(R, I, E) :-
    (   R == [] -> E = vide
    ;   R = [X], X \== bot -> E = fixe
    ;   msort(R, S), msort(I, S) -> E = inchange
    ;   E = ouvert
    ).

controler_bot(Verdicts) :-
    forall(( member(verdict(P, bot, C, _), Verdicts), compatibilite_seule(C) ), violer(inv_delta4_bot(P, C))).

% INV-Δ3 : un domaine non vide a une valeur dans un témoin, qui satisfait toutes les contraintes légitimes
controler_temoins :-
    findall(P-V, ( tem(_, A), member(P-V, A) ), Aff0), sort(Aff0, Aff1),
    group_pairs_by_key(Aff1, G),
    forall(member(P-Vs, G), ( Vs = [_] -> true ; violer(temoin_contradictoire(P, Vs)) )),
    forall(member(P-_, Aff1), ( pt(P, _, _, _, _, _) -> true ; violer(temoin_sur_un_point_inconnu(P)) )),
    findall(P-V, member(P-[V|_], G), Aff), list_to_assoc(Aff, AA),
    forall(( dm(P, R, E), E \== vide, R \== [] ),
           (   get_assoc(P, AA, V)
           ->  ( memberchk(V, R) -> true ; violer(temoin_hors_domaine(P, V)) )
           ;   violer(inv_delta3_sans_temoin(P))
           )),
    forall(( rep(P, C), get_assoc(P, AA, V1), get_assoc(C, AA, V2), V1 \== V2 ), violer(temoin_non_identifie(P, C))),
    forall(contrainte(_, _, Ct), temoin_satisfait(Ct, AA)).

temoin_satisfait(id(A, B), AA) :- !,
    ( get_assoc(A, AA, S), get_assoc(B, AA, T) -> ( ok_id(A, B, S, T) -> true ; violer(temoin_faux(id(A, B), S, T)) ) ; true ).
temoin_satisfait(cls(Y, Xs), AA) :-
    (   get_assoc(Y, AA, S), maplist(domaine_de(AA), Xs, Ts)
    ->  ( member(T, Ts), ok_cls(vraie, S, T) -> true ; violer(temoin_faux(cls(Y, Xs), S, Ts)) )
    ;   true
    ).

% § 5.4 : un domaine vide a une contradiction de sa composante ; la contradiction est refaite
controler_contradictions(Dstar-Infos) :-
    findall(CR, ( contra(comp(R), _, _), classe(R, CR) ), Rs),
    forall(( dm(P, _, vide) ),
           (   classe(P, CP), composante_de(Infos, CP, info(Vars, _, Vide)), member(R, Rs), memberchk(R, Vars)
           ->  ( Vide == oui -> true
               ; get_assoc(CP, Dstar, D), violer(contradiction_non_confirmee(P, D)) )
           ;   violer(inv_delta3_vide_sans_contradiction(P))
           )),
    forall(contra(comp(R), Cs, Pr), controler_contradiction(R, Cs, Pr, Infos)),
    forall(( member(info(Vars, _, oui), Infos), member(V, Vars), rep(P, V), dm(P, _, E), E \== vide ),
           violer(composante_contradictoire_non_fermee(P))).

controler_contradiction(R, Cs, Pr, Infos) :-
    classe(R, CR),
    (   \+ composante_de(Infos, CR, _) -> violer(contradiction_sur_un_point_inconnu(R))
    ;   composante_de(Infos, CR, info(Vars, Cts, Vide)),
        (   Vide == oui -> true
        ;   sans_solution(Vars, Cts) -> true
        ;   violer(contradiction_non_confirmee(R, composante_satisfiable))
        ),
        forall(( member(P, Pr), premisse_ok(P, D), D \== ok ), violer(premisse_de_contradiction(R, D))),
        forall(( member(C, Cs), \+ support_fonde(C, Vars, Cts, oui) ), violer(contrainte_de_contradiction(R, C))),
        ( sort(Pr, Cle), monde_restreint(Cle, w(Rep, DR)), classe_r(Rep, R, RC), get_assoc(RC, DR, []) -> true
        ; violer(contradiction_premisses_insuffisantes(R)) ),
        forall(( member(V, Vars), rep(P, V), dm(P, X, E), ( X \== [] ; E \== vide ) ),
               violer(contradiction_point_non_vide(P)))
    ).

% recherche complète d'une affectation, seulement pour confirmer une contradiction que le filtrage ne voit pas
sans_solution(Vars, Cts) :-
    maplist(paire_domaine, Vars, Ps), list_to_assoc(Ps, D0),
    \+ solution(Vars, Cts, D0).
solution([], _, _).
solution([V|Vs], Cts, D0) :-
    get_assoc(V, D0, Dom), member(X, Dom),
    put_assoc(V, D0, [X], D1),
    fixer(vraie, Cts, D1, D2),
    \+ ( member(W, [V|Vs]), get_assoc(W, D2, []) ),
    solution(Vs, Cts, D2).

% --- constats : ce que le contrôle ne garantit pas, et ce qui est resté sans exclusion ------------------------------------------
constats_globaux(Dstar-_) :-
    aggregate_all(count, ( rep(P, C), dm(P, R, _), di(P, I, _), get_assoc(C, Dstar, D), sous_exclusion(R, I, D) ), N1),
    ( N1 > 0 -> constater(domaines_plus_larges_que_le_point_fixe(N1)) ; true ),
    temoins_des_classements_derives,
    suspensions_derivees_non_consignees,
    aggregate_all(count, ( pt(P, _, _, _, _, _), \+ rep(P, _) ), N2), ( N2 > 0 -> violer(points_hors_classe(N2)) ; true ),
    % lecture non tranchée par le § 4.6 : un verbe de changement dans le libellé de l'AUTRE langue seulement
    findall(N-L-V, ( prem(classement(N, _, _, libelle(L, _)), _), \+ suspension(L, N, _), autre_langue(L, L2),
                     suspension(L2, N, V) ), S0),
    sort(S0, S), length(S, N3),
    ( N3 > 0 -> constater(verbe_de_changement_dans_l_autre_langue_seulement(N3, S)) ; true ),
    forall(( lex_sorte(Lf, _), Lf == 'noun.object' ), violer(noun_object_rattache)).
autre_langue(en, fr).
autre_langue(fr, en).
sous_exclusion(R, I, D) :- msort(R, RS), msort(I, IS), ord_intersection(RS, IS, RI), ord_subtract(RI, D, X), X \== [].

% les classements « X : Y » qui n'excluent rien ne sont pas enregistrés par la ressource : le témoin est aussi confronté à
% ceux que la forme des libellés permet de reconstruire ; un écart est un constat (l'abstention du calcul peut avoir
% d'autres motifs que ceux que la spécification dit)
temoins_des_classements_derives :-
    findall(N-L, ( pt(_, N, L, cle(_), n, _), libelles_lus:type(N, classe), iconclass:libelle(N, L, T),
                   forme_classement(N, L, T, _, _), \+ coordination(N, L, _), \+ suspension(L, N, _) ), NL0),
    sort(NL0, NL),
    findall(P-V, ( tem(_, A), member(P-V, A) ), Aff0), sort(1, @<, Aff0, Aff), list_to_assoc(Aff, AA),
    findall(N-L, ( member(N-L, NL), viole_derive(N, L, AA) ), Ecarts),
    length(NL, NT), length(Ecarts, NE),
    constater(classements_derives_confrontes_au_temoin(NT, ecarts(NE))),
    ( Ecarts \== [] -> findall(E, ( nth1(I, Ecarts, E), I =< 10 ), Ex), constater(exemples_d_ecarts_derives(Ex)) ; true ).

% les classements reconstruits d'après la forme dont le libellé porte un verbe de changement, sans suspension consignée
suspensions_derivees_non_consignees :-
    findall(N-L, ( pt(Y, N, L, cle(_), n, _), libelles_lus:type(N, classe), iconclass:libelle(N, L, T),
                   forme_classement(N, L, T, Coupe, _), \+ coordination(N, L, _), \+ modificateur(N, L, Coupe, _),
                   tete_point(N, L, Coupe, _), suspension(L, N, _), \+ susp(Y, _, _) ), S0),
    sort(S0, S), length(S, K),
    ( K > 0 -> constater(suspensions_derivees_non_consignees(K, S)) ; true ).

viole_derive(N, L, AA) :-
    iconclass:libelle(N, L, T), forme_classement(N, L, T, Coupe, _), \+ modificateur(N, L, Coupe, _),
    findall(P, tete_point(N, L, Coupe, P), Ps), Ps \== [],
    pt(Y, N, L, cle(_), n, _), get_assoc(Y, AA, S),
    maplist(domaine_de(AA), Ps, Ts),
    \+ ( member(X, Ts), ok_cls(vraie, S, X) ).

% =====================================================================================================================
% Les comptes et le rapport
% =====================================================================================================================

comptes(Verdicts, Violations, [exclusions-N, acceptees-Na, refusees-Nr, violations-Nv, points-Np, contraintes-Nc]) :-
    length(Verdicts, N),
    include(acceptee, Verdicts, A), length(A, Na), Nr is N - Na,
    length(Violations, Nv),
    aggregate_all(count, pt(_, _, _, _, _, _), Np),
    aggregate_all(count, contrainte(_, _, _), Nc).

acceptee(verdict(_, _, _, acceptee)).

ecrire_rapport(S, rapport(Verdicts, Violations, Constats, Comptes)) :-
    format(S, "Vérification du typage (docs/ETAPE2_SENS_LIBELLES.md, § 6.3)~n~n== Comptes~n", []),
    forall(member(K-V, Comptes), format(S, "  ~w : ~w~n", [K, V])),
    format(S, "~n== Refus par raison (foncteur), puis par contrainte~n", []),
    findall(F-G, ( member(verdict(_, _, C, refusee(R)), Verdicts), functor(R, F, _), genre(C, G) ), FGs),
    resumer(S, FGs),
    format(S, "~n== Violations hors des exclusions, par foncteur~n", []),
    findall(F-'-', ( member(Vi, Violations), functor(Vi, F, _) ), VFs), resumer(S, VFs),
    format(S, "~n== Constats (ne refusent rien)~n", []),
    forall(member(C, Constats), format(S, "  ~q.~n", [C])),
    format(S, "~n== Violations (détail)~n", []),
    forall(member(Vi, Violations), format(S, "violation(~q).~n", [Vi])),
    format(S, "~n== Verdicts (un par exclusion)~n", []),
    forall(member(Ve, Verdicts), format(S, "~q.~n", [Ve])).

resumer(S, L) :-
    msort(L, M), clumped(M, Cs),
    ( Cs == [] -> format(S, "  aucun~n", []) ; forall(member((F-G)-N, Cs), format(S, "  ~w ~w : ~d~n", [F, G, N])) ).

genre(cat, cat).
genre(trad(_), trad).
genre(cls(_), cls).
genre(ac(_, S), G) :- ( memberchk(sans_temoin, S) -> G = sans_temoin ; memberchk(cls(_), S) -> G = ac_cls
                      ; memberchk(trad(_), S) -> G = ac_trad ; G = ac_autre ).
