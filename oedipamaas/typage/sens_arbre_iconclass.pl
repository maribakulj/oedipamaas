/*  L'adaptateur Iconclass de typage_sens_arbre (docs/SENS_LIBELLE_PAR_L_ARBRE.md, § 2) : les points nominaux des libellés,
    leur contexte dans l'arbre (ascendants, en-tête classifieur, sœurs), l'identité de l'en-tête recopié (P_pref, forme
    stricte) et les lectures admissibles (docs/ETAPE2_SENS_LIBELLES.md, § 4.8 et § 4.9.6). Il réemploie les prédicats de
    l'étape 2 (typage_adaptateur_iconclass, typage_composes, typage_mot_retenu, typage_k_sans_casse,
    adaptateur_historique) et l'interface de K (k/connaissances_k) ; il ne change le comportement d'aucun. Suppose la base
    chargée et le K déclaré (charger_base_arbre/2, ou declarer_k/1).

    V_K (amendement L1_2612, D1 et D4) : les sens/4 du K déclaré. K en donne trois sortes, gardées toutes : un synset (entier) ;
    un sens ouvert qui est un synset de WordNet (ouvert('wn30:…'), lu comme ce synset) ; un nœud qui n'en est aucun (concept
    AAT, entrée DBnary sans concept), que N ne relie pas. Aucune correspondance AAT vers WordNet n'est déclarée : le K de
    production n'en contient aucune (ses alignements ne partent que de WOLF et de DBnary).

    Choix d'implémentation, tous du côté de l'abstention :
      - le point d'un jeton est nominal si sa catégorie lue est NOUN, ou PROPN écrit en minuscules (les noms propres sont
        des points d'identité), hors métalangage (« aspects », « other »…) ; sa catégorie est n ;
      - tous les libellés d'une notation, toutes leurs parties et leurs parenthèses (§ 4.7 de l'étape 2) ;
      - « X : Y » : la tête X d'un point de la partie R est ce qui précède, dans la même partie, les derniers « : » avant
        lui ; un point d'une parenthèse est dans Y quand le libellé brut écrit « : » avant elle ;
      - identité : quand le libellé d'une notation recopie au sens strict celui d'un ancêtre A, les jetons de la partie
        recopiée sont ceux de A (le plus haut ancêtre qui convient) ; un point du contexte qui recouvre la zone du point
        est exclu (p lui-même et les points identifiés à p) ;
      - un composé (suite contiguë dont une jonction est un lemme de K) : le point qu'il absorbe a une lecture où il n'existe
        pas, donc aucune fixation (« un point composé ne reçoit jamais de retrait », § 4.8) ; au contexte, les lectures
        d'un jeton comprennent les inventaires nominaux des composés qui le contiennent.

    charger_base_arbre(+Base, +K)      K : voir declarer_k/1
    declarer_k(+K)                     K = compile(Dossier) (le K de production, chargé par connaissances_k, mode complet) |
                                       module(M) (M:sens/4 et M:fondement/2, énumérable : les tests) | historique
                                       (adaptateur_historique et typage_k_sans_casse, sur la base synthétique) ; sans
                                       déclaration, toute lecture d'inventaire lève une erreur
    indexer_sens_arbre                 index et mémoïsations, sur la base déjà chargée (les tests l'appellent seuls)
    preparer_parentheses(+Notations)   analyses (UDPipe) des parenthèses de toutes les notations citées, deux langues
    voisins_de_l_arbre(+N, -Ns)        N, ses ancêtres et ses sœurs : les notations que le calcul de N lit
    cibles(+N, +L, +Mot, -Cibles)      les points du couple (N, L, Mot) : point(P) | echec(Conds, Raison)
    points_de(+N, +L, -Points)         les points nominaux de N qui ne sont pas la recopie d'un autre
    copies_de(+N, +L, -Copies)         meme_point(PCopie, POrigine)
    calculer_point(+P, -Fait)          Fait = point_arbre(P, Mot, Inventaire, Etat, Hyp) ; Etat = fixe(S) |
                                       echec(Conds, Raison) ; Hyp = aucune | l'hypothèse citée (H_b, ⊥ gardé) ; les sens
                                       sont les nœuds de K. Quand un sens non reliable empêche la fixation :
                                       echec([f1], sens_non_reliable(Noeuds, Diag)), Diag = seul_obstacle (les autres sens
                                       seraient fixés) | autre_echec(Conds) : un diagnostic, jamais une décision
    sorte_de_noeud(+N, -Sorte)         synset | ouvert_wordnet | aat | aat_ouvert | dbnary_ouvert
    marquage_du_point(+P, -M)          M = marque(Texte, D, E) : le texte (partie du libellé ou parenthèse) qui porte le
                                       point, et sa place (caractères, de D inclus à E exclu)
    version_sens_arbre(-V)  */
:- module(typage_sens_arbre_iconclass,
          [ charger_base_arbre/2, declarer_k/1, indexer_sens_arbre/0, preparer_parentheses/1, voisins_de_l_arbre/2, cibles/4,
            points_de/3, copies_de/3, calculer_point/2, marquage_du_point/2, sorte_de_noeud/2, version_sens_arbre/1,
            liste_manques/1 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(ordsets)).
:- use_module(library(yall)).
:- use_module(library(error)).
:- use_module(library(assoc)).
:- use_module(library(filesex)).
:- use_module(adaptateur_iconclass, []).
:- use_module(sens_arbre).
:- use_module(voisinage).
:- use_module(composes, []).
:- use_module(mot_retenu).
:- use_module(k_sans_casse, []).
:- use_module('../k/adaptateur_historique', []).
:- use_module('../k/connaissances_k', []).
:- use_module('../k/commun_k', [noeud_wn/2]).
:- use_module('../socle/arbre', []).
:- use_module('../socle/udpipe', []).
:- use_module('../socle/oedipamaas', []).

% mémoïsation (la clé la plus sélective en premier argument, pour l'indexation)
:- dynamic par_/3, ana_/3, inv_/5, manque_/2, chaine_/2, lemme_/4, k_declare/1.

version_sens_arbre(v(2, P, note('docs/SENS_LIBELLE_PAR_L_ARBRE.md', '0.2'), amendement('AMENDEMENT_L1_2612'))) :-
    typage_voisinage:parametres(P).

charger_base_arbre(Base, K) :-
    must_be(atom, Base), must_be(nonvar, K),
    forall(member(F, ['iconclass.qlf', 'wordnet.qlf', 'ressources.qlf', 'libelles_lus.pl', 'definitions_index.pl']),
           ( directory_file_path(Base, F, C), ( exists_file(C) -> true ; existence_error(file, C) ) )),
    adaptateur_historique:options_actives(Os),
    ( Os == [] -> true ; domain_error(adaptateur_sans_option, Os) ),
    oedipamaas:charger_ressources(Base),
    oedipamaas:charger_morphologie,
    directory_file_path(Base, 'ressources.qlf', Res), load_files(Res, [redefine_module(true)]),
    directory_file_path(Base, libelles_lus, Lus), load_files(Lus, []),
    directory_file_path(Base, definitions_index, Defs), load_files(Defs, []),
    declarer_k(K),
    indexer_sens_arbre.

% le K dont les sens/4 sont V_K. Le changer oublie les inventaires mémorisés
declarer_k(K) :-
    must_be(nonvar, K),
    controler_k(K),
    retractall(k_declare(_)), assertz(k_declare(K)),
    retractall(ana_(_, _, _)), retractall(inv_(_, _, _, _, _)), retractall(manque_(_, _)).

controler_k(historique) :- !.
controler_k(module(M)) :- !, must_be(atom, M).
controler_k(compile(Dossier)) :- !,
    must_be(atom, Dossier),
    connaissances_k:charger(Dossier),
    connaissances_k:mode(Mode),
    ( Mode == complet -> true ; domain_error(k_en_mode_complet, Mode) ).
controler_k(K) :- domain_error(k_des_inventaires, K).

le_k(K) :- ( k_declare(K0) -> K = K0 ; existence_error(k_des_inventaires, declarer_k/1) ).

% les clés de K, pour proposer les composés que WordNet et WOLF ne portent pas. connaissances_k n'exporte pas
% l'énumération de ses clés : ses faits de sens sont lus, rien n'y est écrit
cles_de_k(compile(_), L, Cles) :- findall(C, connaissances_k:n_sens(L, _, C, _), Cles).
cles_de_k(module(M), L, Cles) :- findall(W, M:sens(L, _, W, _), Cles).
cles_de_k(historique, _, []).

% les index sur la base chargée, et l'oubli des mémoïsations
indexer_sens_arbre :-
    le_k(K),
    typage_k_sans_casse:indexer,
    cles_de_k(K, en, En), cles_de_k(K, fr, Fr),
    ( K \== historique, ( En == [] ; Fr == [] ) -> domain_error(ensemble_non_vide, cles_de_k) ; true ),
    typage_composes:indexer_avec(En, Fr),
    typage_voisinage:indexer(wordnet),
    retractall(par_(_, _, _)), retractall(ana_(_, _, _)), retractall(inv_(_, _, _, _, _)), retractall(manque_(_, _)),
    retractall(chaine_(_, _)), retractall(lemme_(_, _, _, _)).

% ---- l'arbre ---------------------------------------------------------------------------------------------------------------

% les ancêtres stricts, du parent à la racine
ancetres(N, As) :-
    (   chaine_(N, As0) -> As = As0
    ;   ( arbre:parent(N, P) -> ancetres(P, Ps), As = [P|Ps] ; As = [] ),
        assertz(chaine_(N, As)) ).

soeurs(N, Ss) :-
    (   arbre:parent(N, P)
    ->  arbre:enfants(P, Es), exclude(==(N), Es, Ss)
    ;   Ss = [] ).

voisins_de_l_arbre(N, Ns) :-
    ancetres(N, As), soeurs(N, Ss),
    append([[N], As, Ss], Ns0), sort(Ns0, Ns).

% ---- les analyses des libellés --------------------------------------------------------------------------------------------

preparer_parentheses(Notations) :-
    findall(N-L, ( member(N, Notations), member(L, [en, fr]), iconclass:libelle(N, L, _),
                   \+ par_(N, L, _), libelles_lus:partie(N, L, _, _, _, _, _) ), MLs0),
    sort(MLs0, MLs),
    (   MLs == [] -> true
    ;   typage_adaptateur_iconclass:analyses_parentheses(MLs, Par),
        forall(member(M-L2, MLs), ( get_assoc(M-L2, Par, As), assertz(par_(M, L2, As)) )) ).

% les notations qui ont un libellé sans analyse : lues comme sans libellé, et dites
liste_manques(Ms) :- findall(N-L, manque_(N, L), Ms0), sort(Ms0, Ms).

% ana(N, L) : ana(Nets, Occurrences, Composes)
%   Nets : [(G-R)-Net] ; occ(G, Lieu, D, E, Ancre, W, Nominal, Lectures, Sources) ; comp(G, Lieu, D, E, Lectures, Mots, Sources)
%   G : le rang du libellé (plusieurs libellés dans une langue) ; Lieu : part(R) | par(R, K, Texte)
ana(N, L, A) :-
    (   ana_(N, L, A0) -> A = A0
    ;   calculer_ana(N, L, A), assertz(ana_(N, L, A)) ).

calculer_ana(N, L, ana(Nets, Occs, Comps)) :-
    (   iconclass:libelle(N, L, _), libelles_lus:partie(N, L, _, _, _, _, _)
    ->  ( par_(N, L, As) -> true ; existence_error(analyse_des_parentheses, N-L) ),
        typage_adaptateur_iconclass:libelles_de(N, L, Groupes),
        findall((G-R)-Net, ( nth1(G, Groupes, Ps), member(p(R, Net, _, _), Ps) ), Nets),
        findall(G-Lieu-Js, lieu_et_jetons(Groupes, As, G, Lieu, Js), Lieux),
        maplist(occurrences_du_lieu(L), Lieux, Os), append(Os, Occs),
        maplist(composes_du_lieu(L), Lieux, Cs), append(Cs, Comps)
    ;   ( iconclass:libelle(N, L, _) -> ( manque_(N, L) -> true ; assertz(manque_(N, L)) ) ; true ),
        Nets = [], Occs = [], Comps = [] ).

% les jetons d'une partie 2 ou suivante (« ~ ») ont leurs ancres propres (a(r(R), S, I), convention de l'étape 2) : sans
% cela, le premier mot de chaque partie portait la même ancre, et deux occurrences devenaient un seul point
lieu_et_jetons(Groupes, _, G, part(R), Js) :-
    nth1(G, Groupes, Ps), member(p(R, _, _, Ph), Ps),
    (   R =:= 1 -> typage_adaptateur_iconclass:phrases_jetons(Ph, 1, Js)
    ;   typage_adaptateur_iconclass:jetons_du_lieu(Ph, r(R), Js) ).
lieu_et_jetons(Groupes, As, G, par(R, K, Texte), Js) :-
    nth1(G, Groupes, Ps), member(p(R, _, _, _), Ps),
    ( G =:= 1 -> true ; \+ ( nth1(1, Groupes, P1), memberchk(p(R, _, _, _), P1) ) ),
    member(q(R, K, Texte, Ph), As),
    typage_adaptateur_iconclass:jetons_du_lieu(Ph, m(R, K), Js).

occurrences_du_lieu(L, G-Lieu-Js, Occs) :- maplist(occurrence_du_jeton(L, G, Lieu), Js, Occs).

occurrence_du_jeton(L, G, Lieu, J, occ(G, Lieu, D, E, Ancre, W, Nominal, Lectures, Sources)) :-
    J = mot(_, F, Lm, U, _, _, _, D, E),
    typage_adaptateur_iconclass:ancre_jeton(J, Ancre),
    lemme_memo(L, J, W),
    ( nominal(U, F, W) -> Nominal = oui ; Nominal = non(U) ),
    variantes(L, F, Lm, W, Variantes),
    lectures_d_un_mot(L, Variantes, Lectures, Sources).

% le lemme de l'atome (celui des définitions) ne dépend que de la forme, du lemme d'analyse et de la catégorie
lemme_memo(L, J, W) :-
    J = mot(_, F, Lm, U, _, _, _, _, _),
    (   lemme_(F, L, Lm-U, W0) -> W = W0
    ;   typage_adaptateur_iconclass:lemme(L, J, W0) -> assertz(lemme_(F, L, Lm-U, W0)), W = W0
    ;   domain_error(mot_a_lemme, J) ).

nominal(U, F, W) :-
    ( U == 'NOUN' -> true ; U == 'PROPN', downcase_atom(F, F) ),
    downcase_atom(F, Fm), \+ typage_adaptateur_iconclass:metalangage(Fm), \+ typage_adaptateur_iconclass:metalangage(W).

% les variantes d'un jeton (§ 4.8) : [Mot-Autorite], Autorite = sure | detachement (§ 4.9.6 : une variante de règle de
% détachement ou de singulier reconstruit ne supprime pas la lecture sans entrée)
variantes(L, F, Lm, W, Variantes) :-
    typage_adaptateur_iconclass:casses([F, Lm, W], Sures0),
    (   L == en
    ->  formes_de_base(F, Bases), exceptions(F, Exc),
        ord_union(Sures0, Exc, Sures), ord_subtract(Bases, Sures, Regles)
    ;   Sures = Sures0,
        typage_adaptateur_iconclass:casses([F, Lm], Fs),
        findall(S, ( member(X, Fs), singulier_regulier(X, S) ), S0), sort(S0, Sing),
        ord_subtract(Sing, Sures, Regles) ),
    findall(M-sure, member(M, Sures), V1), findall(M-detachement, member(M, Regles), V2),
    append(V1, V2, Variantes).

exceptions(Forme, Bases) :-
    downcase_atom(Forme, Mot),
    findall(B, ( member(Cat, [n, v, a, r]), ( G = Mot ; typage_mot_retenu:graphie(Mot, G) ), wordnet:exc(Cat, G, B) ), Bs),
    sort(Bs, Bases).

% les sens d'un mot sous une catégorie, sous leur forme interne (typage_sens_arbre). K historique : à casse exacte et sans
% casse ; les autres K calculent eux-mêmes leur clé, sans casse
sens_de(Mode, L, Cat, W, S) :-
    (   inv_(W, Mode, L, Cat, S0) -> S = S0
    ;   mode_k(Mode, K), findall(I, ( K:sens(L, Cat, W, X), interne(Cat, X, I) ), Is), sort(Is, S),
        assertz(inv_(W, Mode, L, Cat, S)) ).

modes(Modes) :- le_k(K), modes_de(K, Modes).
modes_de(historique, [exacte, sans]).
modes_de(module(_), [k]).
modes_de(compile(_), [k]).

mode_k(exacte, adaptateur_historique).
mode_k(sans, typage_k_sans_casse).
mode_k(k, M) :- le_k(K), ( K = module(M) -> true ; K = compile(_) -> M = connaissances_k ).

% un nœud de K sous la catégorie Cat -> le sens de typage_sens_arbre
interne(Cat, X, I) :-
    (   integer(X) -> I = X
    ;   X = ouvert(Id), noeud_wn(Id, S)
    ->  ( code_de_categorie(Cat, C), S // 100000000 =:= C -> I = ouvert_wn(S, X)
        ; domain_error(sens_ouvert_de_la_categorie, Cat-X) )
    ;   I = hors_wn(Cat, X) ).

code_de_categorie(n, 1).
code_de_categorie(v, 2).
code_de_categorie(a, 3).

noeud_de(S, S) :- integer(S), !.
noeud_de(ouvert_wn(_, N), N) :- !.
noeud_de(hors_wn(_, N), N) :- !.

nominal_de_k(S) :- integer(S), !, S // 100000000 =:= 1.
nominal_de_k(ouvert_wn(S, _)) :- !, S // 100000000 =:= 1.
nominal_de_k(hors_wn(n, _)).

sorte_de_noeud(N, Sorte) :-
    (   integer(N) -> Sorte = synset
    ;   N = ouvert(Id), noeud_wn(Id, _) -> Sorte = ouvert_wordnet
    ;   N = ouvert(Id), atom(Id), atom_concat('aat:', _, Id) -> Sorte = aat_ouvert
    ;   N = ouvert(Id), atom(Id), atom_concat('http://kaiko.getalp.org/dbnary/', _, Id) -> Sorte = dbnary_ouvert
    ;   atom(N), atom_concat('aat:', _, N) -> Sorte = aat
    ;   domain_error(noeud_de_k, N) ).

% Lectures : les inventaires nominaux distincts non vides ; à défaut, ceux d'une autre catégorie (F4) ; à défaut, [[]]
lectures_d_un_mot(L, Variantes, Lectures, Sources) :-
    modes(Modes),
    findall(src(Mode, W, A, S), ( member(W-A, Variantes), member(Mode, Modes), sens_de(Mode, L, n, W, S), S \== [] ), Sources),
    (   Sources == []
    ->  findall(S, ( member(W-_, Variantes), member(Cat, [v, a, r]), member(Mode, Modes), sens_de(Mode, L, Cat, W, S),
                     S \== [] ), Ss0),
        sort(Ss0, Ss),
        ( Ss == [] -> Lectures = [[]] ; Lectures = Ss )
    ;   findall(S, member(src(_, _, _, S), Sources), Ss0), sort(Ss0, Ss),
        (   memberchk(src(_, _, sure, _), Sources) -> Lectures = Ss ; Lectures = [[]|Ss] ) ).

% ---- les composés (§ 4.8, « Composé ») ------------------------------------------------------------------------------------

composes_du_lieu(L, G-Lieu-Js, Comps) :-
    findall(j(Phrase, I, x(I, Phrase, D, E), Mots),
            ( member(J, Js), J = mot(Id, F, Lm, _, _, _, _, D, E), phrase_et_rang(Id, Phrase, I),
              lemme_memo(L, J, W),
              variantes(L, F, Lm, W, Vs), pairs_keys(Vs, Mots) ),
            Jetons),
    typage_composes:suites_composees(L, Jetons, Suites),
    maplist(compose_de_la_suite(L, G, Lieu, Jetons), Suites, Cs0),
    exclude(==(sans_sens), Cs0, Comps).

phrase_et_rang(S-I, S, I) :- !.
phrase_et_rang(a(Lieu, S, I), Lieu-S, I).

compose_de_la_suite(L, G, Lieu, Jetons, Refs, Comp) :-
    maplist({Jetons}/[x(I, P, _, _), Mots]>>memberchk(j(P, I, x(I, P, _, _), Mots), Jetons), Refs, Listes),
    findall(M, ( maplist([Ms, X]>>member(X, Ms), Listes, Xs), member(Sep, [' ', '-', '']),
                 atomic_list_concat(Xs, Sep, M) ), M0), sort(M0, Mots),
    modes(Modes),
    findall(src(Mode, W, sure, S)-Autres,
            ( member(W, Mots), member(Mode, Modes), sens_de(Mode, L, n, W, S),
              ( S \== [] -> Autres = non
              ; member(Cat, [v, a, r]), sens_de(Mode, L, Cat, W, SA), SA \== [] -> Autres = oui ; fail ) ),
            Paires),
    (   Paires == [] -> Comp = sans_sens
    ;   Refs = [x(_, _, D, _)|_], last(Refs, x(_, _, _, E)),
        pairs_keys(Paires, Srcs0), sort(Srcs0, Sources),
        findall(S, member(src(_, _, _, S), Sources), Ss0), sort(Ss0, Lectures),
        findall(W, member(src(_, W, _, _), Sources), Ws0), sort(Ws0, Ws),
        Comp = comp(G, Lieu, D, E, Lectures, Ws, Sources) ).

% ---- l'identité de l'en-tête recopié (P_pref, forme stricte) --------------------------------------------------------------

% la clé d'une occurrence : k(Notation-G, Lieu, D, E) de son origine
origine(N, L, occ(G, Lieu, D, E, _, _, _, _, _), Cle) :- cle_d_origine(N, L, G, Lieu, D, E, Cle).

cle_d_origine(N, L, G, Lieu, D, E, Cle) :-
    ancetres(N, As), reverse(As, HautDAbord),
    (   member(A, HautDAbord), recopie_stricte(N, A, L), recopie_la_zone(N, G, A, L, Lieu, D, E, GA)
    ->  Cle = k(A-GA, Lieu, D, E)
    ;   Cle = k(N-G, Lieu, D, E) ).

recopie_stricte(N, A, L) :- typage_adaptateur_iconclass:forme_stricte_partout(N, A, L).

recopie_la_zone(N, G, A, L, part(R), _, E, GA) :- !,
    ana(N, L, ana(NetsN, _, _)), memberchk((G-R)-NetN, NetsN),
    ana(A, L, ana(NetsA, _, _)), member((GA-R)-NetA, NetsA),
    sub_atom(NetN, 0, Lg, _, NetA), E =< Lg.
recopie_la_zone(_, _, A, L, par(R, K, T), D, E, GA) :-
    ana(A, L, ana(_, OccsA, _)),
    member(occ(GA, par(R, K, T), D, E, _, _, _, _, _), OccsA), !.

recouvre(k(N, Lieu, D1, E1), k(N, Lieu, D2, E2)) :- D1 < E2, D2 < E1.

% ---- les points ----------------------------------------------------------------------------------------------------------

% le point d'une occurrence nominale de N : celui de l'origine si elle en a un, le sien sinon
point_de_l_occurrence(N, L, O, P, Genre) :-
    O = occ(G, Lieu, D, E, Ancre, _, _, _, _),
    cle_d_origine(N, L, G, Lieu, D, E, k(M-GM, _, _, _)),
    (   M \== N, ana(M, L, ana(_, OccsM, _)),
        member(occ(GM, Lieu, D, E, AncreM, _, oui, _, _), OccsM)
    ->  nom_d_ancre(M, L, GM, AncreM, P), Genre = copie
    ;   nom_d_ancre(N, L, G, Ancre, P), Genre = origine ).

nom_d_ancre(N, L, G, Ancre, p(N, L, Nom)) :-
    ana(N, L, ana(Nets, _, _)),
    (   member((G2-_)-_, Nets), G2 > 1 -> atomic_list_concat([g, G, '_', Ancre], Nom) ; Nom = Ancre ).

nominales(N, L, Os) :-
    ana(N, L, ana(_, Occs, _)),
    include([occ(_, _, _, _, _, _, Nom, _, _)]>>(Nom == oui), Occs, Os).

points_de(N, L, Points) :-
    nominales(N, L, Os),
    findall(P, ( member(O, Os), point_de_l_occurrence(N, L, O, P, origine) ), Ps),
    sort(Ps, Points).

copies_de(N, L, Copies) :-
    nominales(N, L, Os),
    findall(meme_point(p(N, L, Nom), P),
            ( member(O, Os), point_de_l_occurrence(N, L, O, P, copie),
              O = occ(G, _, _, _, Ancre, _, _, _, _), nom_d_ancre(N, L, G, Ancre, p(_, _, Nom)) ),
            C0),
    sort(C0, Copies).

% ---- les cibles d'un couple (notation, langue, mot) ------------------------------------------------------------------------

% le mot d'un couple est celui de l'atome : le mot retenu de l'occurrence, ou, pour un mot sans sens, son singulier (règle D4 du
% compilateur, requetes_iconclass : « mammifères » lu, « mammifère » dans la requête). L'occurrence répond donc si son mot
% retenu, son lemme d'analyse ou le singulier de l'un d'eux est le mot du couple
cibles(N, L, Mot, Cibles) :-
    downcase_atom(Mot, Min),
    ana(N, L, ana(_, Occs, Comps)),
    findall(O, ( member(O, Occs), O = occ(_, _, _, _, _, _, oui, _, _), repond(N, L, O, Min) ), Os),
    (   Os \== []
    ->  findall(point(P, Genre), ( member(O, Os), point_de_l_occurrence(N, L, O, P, Genre) ), C0), sort(C0, Cibles)
    ;   mot_compose(Min, Comps)
    ->  Cibles = [echec([f1], point_compose)]
    ;   member(O, Occs), O = occ(_, _, _, _, _, _, non(U), _, _), repond(N, L, O, Min)
    ->  Cibles = [echec([introuvable], non_nominal(U))]
    ;   Cibles = [echec([introuvable], aucune_occurrence)] ).

% un mot de plusieurs mots (« coucher de soleil », « egg cup ») est un point composé : il n'a jamais de lecture dans chaque
% découpage (§ 4.8). Il est reconnu par un composé du libellé, à l'espace et au trait d'union près, et sinon par son écriture
mot_compose(Min, _) :- sub_atom(Min, _, _, _, ' '), !.
mot_compose(Min, Comps) :-
    sans_separateurs(Min, M),
    member(comp(_, _, _, _, _, Ws, _), Comps), member(W, Ws), sans_separateurs(W, M), !.
sans_separateurs(A, B) :-
    downcase_atom(A, D), atomic_list_concat(P1, ' ', D), atomic_list_concat(P1, '', C), atomic_list_concat(P2, '-', C),
    atomic_list_concat(P2, '', B).

repond(N, L, occ(G, part(R), D, E, _, W, _, _, _), Min) :- !,
    (   forme_du_mot(L, W, Min) -> true ; lemme_d_analyse(N, L, G, R, D, E, Lm), forme_du_mot(L, Lm, Min) ).
repond(_, L, occ(_, _, _, _, _, W, _, _, _), Min) :- forme_du_mot(L, W, Min).

lemme_d_analyse(N, L, G, R, D, E, Lm) :-
    typage_adaptateur_iconclass:libelles_de(N, L, Groupes), nth1(G, Groupes, Ps), member(p(R, _, _, Ph), Ps),
    member(phrase(Ms), Ph), member(mot(_, _, Lm, _, _, _, _, D, E), Ms), !.

forme_du_mot(L, W, Min) :-
    downcase_atom(W, M),
    (   M == Min -> true ; singulier_du_compilateur(L, M, Min) ).
singulier_du_compilateur(en, W, S) :- wordnet:exc(n, W, S).
singulier_du_compilateur(en, W, S) :- atom_concat(R, ies, W), atom_concat(R, y, S).
singulier_du_compilateur(en, W, S) :- atom_concat(S, es, W).
singulier_du_compilateur(en, W, S) :- atom_concat(S, s, W), \+ atom_concat(_, ss, W).
singulier_du_compilateur(fr, W, S) :- atom_concat(R, aux, W), atom_concat(R, al, S).
singulier_du_compilateur(fr, W, S) :- ( atom_concat(S, s, W) ; atom_concat(S, x, W) ), S \== ''.

% ---- le calcul d'un point ---------------------------------------------------------------------------------------------------

calculer_point(P, point_arbre(P, W, Inventaire, Etat, Hyp)) :-
    P = p(N, L, Nom),
    ana(N, L, ana(Nets, Occs, Comps)),
    (   member(O, Occs), O = occ(G0, _, _, _, A0, _, oui, _, _), nom_d_ancre(N, L, G0, A0, p(_, _, Nom)) -> true
    ;   existence_error(point, P) ),
    O = occ(G, Lieu, D, E, _, W, _, Lectures0, Sources),
    (   absorbe(Comps, G, Lieu, D, E) -> Lectures = [absente|Lectures0] ; Lectures = Lectures0 ),
    append(Lectures0, Senses), include(nominal_de_k, Senses, Noms0), sort(Noms0, Noms),
    maplist(noeud_de, Noms, Inv0), sort(Inv0, Inventaire),
    origine(N, L, O, Zone),
    contexte(N, L, G, Lieu, D, Zone, Nets, Contexte, Temoignables),
    voisinage(V),
    fixer(V, n, Lectures, Contexte, R),
    (   R = fixe(S, Temoins, Determinant)
    ->  noeud_de(S, SN), Etat = fixe(SN),
        hypothese(P, L, N, Noms, Sources, S, Temoins, Determinant, Temoignables, Hyp)
    ;   R = echec(Conds, Raison0), raison_de_k(Raison0, Lectures, Contexte, Raison),
        Etat = echec(Conds, Raison), Hyp = aucune ).

voisinage(v(typage_voisinage:soutenus, typage_voisinage:voisin, typage_voisinage:sommet)).

% la raison, en nœuds de K ; pour les sens non reliables, le diagnostic : ce que donneraient les autres sens seuls. Une
% lecture que ce retrait vide disparaît ; une lecture déjà vide reste
raison_de_k(sens_non_reliable(NR), Lectures, Contexte, sens_non_reliable(Noeuds, Diag)) :- !,
    maplist(noeud_de, NR, Noeuds0), sort(Noeuds0, Noeuds),
    convlist(sans_les_sens(NR), Lectures, Autres0), sort(Autres0, Autres),
    (   Autres == [] -> Diag = autre_echec([f1])
    ;   voisinage(V), fixer(V, n, Autres, Contexte, R),
        ( R = fixe(_, _, _) -> Diag = seul_obstacle ; R = echec(Conds, _), Diag = autre_echec(Conds) ) ).
raison_de_k(plusieurs_sens(Ss), _, _, plusieurs_sens(Ns)) :- !, maplist(noeud_de, Ss, Ns0), sort(Ns0, Ns).
raison_de_k(voisins_du_sens(S, Vs), _, _, voisins_du_sens(SN, Ns)) :- !,
    noeud_de(S, SN), maplist(noeud_de, Vs, Ns0), sort(Ns0, Ns).
raison_de_k(Raison, _, _, Raison) :- atom(Raison).

sans_les_sens(_, absente, absente) :- !.
sans_les_sens(NR, L, R) :- ord_subtract(L, NR, R), ( R == [] -> L == [] ; true ).

marquage_du_point(p(N, L, Nom), marque(Texte, D, E)) :-
    ana(N, L, ana(Nets, Occs, _)),
    (   member(occ(G, Lieu, D, E, A, _, oui, _, _), Occs), nom_d_ancre(N, L, G, A, p(_, _, Nom)) -> true
    ;   existence_error(point, p(N, L, Nom)) ),
    (   Lieu = par(_, _, Texte) -> true ; Lieu = part(R), memberchk((G-R)-Texte, Nets) ).

absorbe(Comps, G, Lieu, D, E) :- member(comp(G, Lieu, Dc, Ec, _, _, _), Comps), Dc =< D, E =< Ec, !.

% le contexte de p : une liste c(Sorte, Source, Lectures), dans l'ordre de priorité du témoin déterminant : l'en-tête, puis
% l'ascendant le plus proche, puis les sœurs. Temoignables : Source-Sources(les faits des inventaires du point du contexte)
contexte(N, L, G, Lieu, D, Zone, Nets, Contexte, Temoignables) :-
    entete(N, L, G, Lieu, D, Nets, Entete),
    ancetres(N, As), soeurs(N, Ss),
    findall(cand(1-I, ascendant(A), A, Ga, Li, Dd, Ee, An, Lect, Src),
            ( nth1(I, As, A), candidat(A, L, Ga, Li, Dd, Ee, An, Lect, Src) ), C1),
    findall(cand(2-I, soeur(S), S, Gs, Li, Dd, Ee, An, Lect, Src),
            ( nth1(I, Ss, S), candidat(S, L, Gs, Li, Dd, Ee, An, Lect, Src) ), C2),
    append([Entete, C1, C2], Candidats0),
    maplist(avec_origine(L), Candidats0, Candidats1),
    exclude({Zone}/[K-_]>>recouvre(K, Zone), Candidats1, Candidats2),
    % un point par origine : la sorte de priorité la plus haute, l'union des lectures
    msort(Candidats2, Candidats3), group_pairs_by_key(Candidats3, Groupes),
    maplist(element, Groupes, Elements0),
    keysort(Elements0, Elements), pairs_values(Elements, Es),
    composes_sans_nom(N, L, As, Ss, Zone, G, Lieu, D, Autres),
    findall(c(So, Src, Ls), member(e(So, Src, Ls, _), Es), C0),
    append(C0, Autres, Contexte),
    findall(Src-Srcs, member(e(_, Src, _, Srcs), Es), Temoignables).

% les occurrences nominales d'une notation, avec les lectures des composés qui les contiennent
candidat(M, L, G, Lieu, D, E, Ancre, Lectures, Sources) :-
    ana(M, L, ana(_, Occs, Comps)),
    member(occ(G, Lieu, D, E, Ancre0, _, oui, Lect0, Src0), Occs),
    nom_d_ancre(M, L, G, Ancre0, p(_, _, Ancre)),
    findall(Ls-Srcs, ( member(comp(G, Lieu, Dc, Ec, Ls, _, Srcs), Comps), Dc =< D, E =< Ec ), LS),
    pairs_keys_values(LS, Lcs, Scs),
    append([Lect0|Lcs], Lt0), sort(Lt0, Lectures),
    append([Src0|Scs], Sources).

% la tête X d'un libellé « X : Y » : les jetons de la partie du point avant les derniers « : » qui le précèdent
entete(N, L, G, part(R), D, Nets, Cands) :- !,
    memberchk((G-R)-Net, Nets),
    (   derniers_deux_points_avant(Net, D, B) -> entete_avant(N, L, G, R, B, Cands) ; Cands = [] ).
entete(N, L, G, par(R, _, Texte), _, Nets, Cands) :-
    memberchk((G-R)-Net, Nets),
    (   parenthese_apres_deux_points(N, L, Texte), atom_length(Net, Fin), derniers_deux_points_avant(Net, Fin, B)
    ->  entete_avant(N, L, G, R, B, Cands)
    ;   Cands = [] ).

derniers_deux_points_avant(Net, D, B) :-
    findall(B0, ( sub_atom(Net, B0, 1, _, ':'), B0 < D ), Bs), last(Bs, B).

parenthese_apres_deux_points(N, L, Texte) :-
    iconclass:libelle(N, L, Brut),
    atom_concat('(', Texte, Ouvre),
    sub_atom(Brut, B, _, _, Ouvre), !,
    sub_atom(Brut, C, 1, _, ':'), C < B, !.

entete_avant(N, L, G, R, B, Cands) :-
    findall(cand(0-0, entete, N, G, part(R), D, E, Ancre, Lect, Src),
            ( candidat(N, L, G, part(R), D, E, Ancre, Lect, Src), E =< B ), Cands).

avec_origine(L, cand(Prio, Sorte, M, G, Lieu, D, E, Ancre, Lect, Src), Cle-v(Prio, Sorte, point(M, Ancre), Lect, Src)) :-
    cle_d_origine(M, L, G, Lieu, D, E, Cle).

element(_-Vs, Prio-e(Sorte, Source, Lectures, Sources)) :-
    Vs = [v(Prio, Sorte, Source, _, _)|_],
    findall(Ls, member(v(_, _, _, Ls, _), Vs), Lss), append(Lss, L0), sort(L0, Lectures),
    findall(S, member(v(_, _, _, _, S), Vs), Sss), append(Sss, S0), sort(S0, Sources).

% un composé sans aucun point nominal : sa lecture n'est qu'une des lectures (l'autre : les jetons séparés, sans sens nominal)
composes_sans_nom(N, L, As, Ss, Zone, G, Lieu, D, Cs) :-
    append([[N], As, Ss], Ms),
    findall(c(Sorte, point(M, composes(Gc, Lc, Dc)), Lectures),
            ( member(M, Ms), sorte_de(M, N, As, Sorte),
              ana(M, L, ana(Nets, Occs, Comps)),
              member(comp(Gc, Lc, Dc, Ec, Ls, _, _), Comps),
              \+ ( member(occ(Gc, Lc, Do, Eo, _, _, oui, _, _), Occs), Dc =< Do, Eo =< Ec ),
              ( M == N -> dans_l_entete(N, L, G, Lieu, D, Nets, Gc, Lc, Ec) ; true ),
              cle_d_origine(M, L, Gc, Lc, Dc, Ec, Cle), \+ recouvre(Cle, Zone),
              sort([[]|Ls], Lectures) ),
            Cs0),
    sort(Cs0, Cs).

sorte_de(N, N, _, entete) :- !.
sorte_de(M, _, As, ascendant(M)) :- memberchk(M, As), !.
sorte_de(M, _, _, soeur(M)).

dans_l_entete(_, _, G, part(R), D, Nets, G, part(R), Ec) :-
    memberchk((G-R)-Net, Nets), derniers_deux_points_avant(Net, D, B), Ec =< B.

% ---- l'hypothèse citée (§ 2.3) --------------------------------------------------------------------------------------------

% hyp(connaissance_non_attestee, connaissance(sens_par_arbre(P, S, Temoins, Branche, Version), prov(arbre, Premisses),
% conditions(L, branche(Branche)))) ; les prémisses : l'inventaire du point et celui des témoins, par leurs faits sens/4
hypothese(P, L, N, Inventaire, Sources, S, Temoins, c(So, Src), Temoignables, Hyp) :-
    branche(N, B), version_sens_arbre(V),
    premisses_de(L, Inventaire, Sources, P1),
    findall(Sr-T, member(temoin(_, Sr, T), Temoins), SrTs),
    maplist(premisses_du_temoin(L, Temoignables), SrTs, P2s), append(P2s, P2),
    findall(compose(Sr, TN), ( member(Sr-T, SrTs), Sr = point(_, composes(_, _, _)), noeud_de(T, TN) ), P3),
    append([P1, P2, P3], P0), sort(P0, Premisses),
    noeud_de(S, SN),
    findall(temoin(So1, Sr1, TN1), ( member(temoin(So1, Sr1, T1), Temoins), noeud_de(T1, TN1) ), TemoinsK),
    Hyp = hyp(connaissance_non_attestee,
              connaissance(sens_par_arbre(P, SN, temoins(TemoinsK, determinant(So, Src)), B, V), prov(arbre, Premisses),
                           conditions(L, branche(B)))).

premisses_du_temoin(L, Temoignables, Sr-T, Prs) :-
    ( memberchk(Sr-Srcs, Temoignables) -> true ; Sr = point(_, composes(_, _, _)) -> Srcs = [] ; existence_error(sources, Sr) ),
    ( Srcs == [] -> Prs = [] ; premisses_de(L, [T], Srcs, Prs) ).

% le fait sens/4 de chaque sens, et son fondement ; un sens sans source ou sans fondement est une erreur
premisses_de(L, Senses, Sources, Prs) :- maplist(premisse(L, Sources), Senses, Prs).

premisse(L, Sources, S, sens(L, n, W, N)-F) :-
    (   member(src(Mode, W, _, Ss), Sources), ord_memberchk(S, Ss) -> true ; existence_error(source_du_sens, S) ),
    mode_k(Mode, K), noeud_de(S, N),
    (   K:fondement(sens(L, n, W, N), F) -> true ; existence_error(fondement, sens(L, n, W, N)) ).

% la branche : la division de deux caractères qui contient N (§ 2.3)
branche(N, B) :- ( sub_atom(N, 0, 2, _, B) -> true ; B = N ).
