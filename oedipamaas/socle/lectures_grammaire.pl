/*  La grammaire des sites de lecture (spécification de l'étape 1, §§ 4, 11 (A4, A6) et 13) : les opérateurs G1 (portée d'une
    coordination), G2 (distribution), G3 (valeur, options union et coprésence) et la recherche des pronoms de P5, sur les arbres de
    dépendances (mot/9 de conllu.pl). Module général : aucun vocabulaire (ni Iconclass, ni mots pleins), seulement les classes
    d'étiquettes UD et les coordinateurs de disjonction de la grammaire (interpretation:alternative_cc/1).

    Une lecture d'une option est obtenue en transformant l'arbre (retirer un conjoint, le placer à la place du partenaire, recopier
    un dépendant) puis en le relisant par le fermant Lire, fourni par l'appelant : Lire(+Phrases, -lu(Atomes, Raisons)). Les
    atomes de la lecture sont des termes du langage des requêtes ; les variables de mots ne changent pas (les identifiants de mots
    sont conservés). Les lectures ne sont pas énumérées : chaque site est traité à part, les autres coordinations étant réduites à
    leur premier conjoint.

    faits_des_coordinations(+Langue, +Phrases, :Lire, :Convention, :Distinguer, -Resultat)
        Convention(+Coordinateur, +Haut, -Valeur, -Justif)   les valeurs qu'une convention d'écriture écarte (fournie par
                                                             l'adaptateur ; Haut : oui si le partenaire est la tête du segment)
        Distinguer(+Atomes, -Contraintes)                    les contraintes qu'ajoute la conjonction d'atomes (deux noms, deux
                                                             individus) ; pour la seule coprésence
        Resultat = coord(Faits, Raisons, Sites, Dependants, Copies)
          Faits       les termes de lectures.pl (communs à [], choix, fait_en, exclu, exclusion_non_attestee)
          Raisons     celles des lectures (union des raisons de Lire), et coordinations_dependantes(S),
                      partenaire_non_represente(S), conjoint_non_lu(S) (une branche de l'union sans aucun atome à côté d'une
                      branche qui en a : l'union ne dirait plus rien de l'autre conjoint)
          Sites       s(Site, Partenaires, Coordinateur, Hauts, Distributions, Effet)
          Dependants  les atomes des coordinations qui se chevauchent : ils ne vont pas dans la nécessaire
          Copies      i(Variable, Phrase, Rang) : les variables des copies (distribution) et le mot qu'elles copient
    Les coordinations sans effet (aucune lecture ne diffère) n'ouvrent aucun site.

    Choix de forme (étape 1, premier incrément) :
      site(1, Phrase, Rang) d'une coordination : le rang du dernier conjoint (dont le « cc » est le coordinateur, E7) ;
      dimension structure : partenaire(W), seulement s'il y a au moins deux partenaires ;
      dimension coordination : union, copresence ; et, au site porté par un dépendant périphérique, distribue, local ;
      les partenaires : la tête conjointe de l'analyse, et les mots de même classe syntaxique sur la chaîne droite devant le
      coordinateur ;
      un dépendant périphérique : un dépendant du partenaire entièrement à sa gauche, ou un dépendant de la tête conjointe ou du
      dernier conjoint entièrement après celui-ci (porté alors, sans distribution, par le seul dernier conjoint).
    P2 (§ 11, A4) : aucune exclusion ; l'absence de paire de sens des deux conjoints dans un même fichier lexicographique est
    gardée comme indice (exclusion_non_attestee).

    P5 (§ 13, E3) : pronoms_sans_antecedent/4 ; un antécédent est un syntagme nominal qui précède le pronom dans le libellé et
    porte un nom, ou dont la tête désigne une personne (un sens noun.person). Les pronoms explétifs (relation UD expl et ses
    sous-types) n'entrent pas dans P5 (§ 14).
*/
:- module(lectures_grammaire, [ faits_des_coordinations/6,   % +Langue, +Phrases, :Lire, :Convention, :Distinguer, -Resultat
                                groupes_coordonnes/2,        % +Mots, -[g(X, Conjoints)]
                                pronoms_sans_antecedent/4,   % +Langue, +Phrases, +Atomes, -[Phrase-Rang]
                                mot_dans_une_coordination/2  % +Phrases, +Phrase-Rang
                              ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(ordsets)).
:- use_module(library(error)).
:- use_module(interpretation, []).
:- use_module(lectures).

:- meta_predicate faits_des_coordinations(+, +, 2, 4, 2, -).

% --- Les mots -----------------------------------------------------------------------------------------------------------------

id(mot(I, _, _, _, _, _, _, _, _), I).
tete(mot(_, _, _, _, _, H, _, _, _), H).
cat(mot(_, _, _, C, _, _, _, _, _), C).
rel(mot(_, _, _, _, _, _, R, _, _), R).
rel_base(M, B) :- rel(M, R), ( sub_atom(R, Av, _, _, ':') -> sub_atom(R, 0, Av, _, B) ; B = R ).
forme_basse(mot(_, F, _, _, _, _, _, _, _), W) :- downcase_atom(F, W).

mot_de(Ms, I, M) :- member(M, Ms), id(M, I), !.

enfant(Ms, H, M) :- member(M, Ms), tete(M, H).

% sous_arbre(+Mots, +Rang, -Rangs) : Rang et ses descendants, triés
sous_arbre(Ms, I, Is) :- descendants_(Ms, [I], [I], Is0), sort(Is0, Is).
descendants_(_, [], Vus, Vus).
descendants_(Ms, [I|Front], Vus0, Vus) :-
    findall(J, ( enfant(Ms, I, M), id(M, J), \+ memberchk(J, Vus0) ), Js),
    append(Vus0, Js, Vus1), append(Front, Js, Front1),
    descendants_(Ms, Front1, Vus1, Vus).

sous_arbres(Ms, Racines, Is) :- maplist(sous_arbre(Ms), Racines, Ls), append(Ls, L), sort(L, Is).

% la classe d'étiquettes de « même catégorie » (E7)
classe_de_categorie(C, K) :- member(K-Cs, [nominal-['NOUN', 'PROPN', 'PRON'], verbal-['VERB', 'AUX']]), memberchk(C, Cs), !.
classe_de_categorie(C, C).

% --- Les coordinations --------------------------------------------------------------------------------------------------------

% les groupes : la tête conjointe de l'analyse et ses conjoints, dans l'ordre du libellé
groupes_coordonnes(Ms, Gs) :-
    findall(X-Y, ( member(M, Ms), rel_base(M, conj), id(M, Y), tete(M, X), X > 0 ), Ps0),
    keysort(Ps0, Ps), group_pairs_by_key(Ps, Gr),
    findall(g(X, Ys), ( member(X-Ys0, Gr), sort(Ys0, Ys) ), Gs).

% le coordinateur du groupe : le « cc » du dernier conjoint ; à défaut sa virgule
coordinateur(Ms, Yn, mot_cc(W), P) :- enfant(Ms, Yn, M), rel_base(M, cc), !, forme_basse(M, W), id(M, P).
coordinateur(Ms, Yn, virgule, P) :- enfant(Ms, Yn, M), rel_base(M, punct), forme_basse(M, ','), !, id(M, P).
coordinateur(Ms, Yn, aucun, P) :- sous_arbre(Ms, Yn, [P|_]).

% partenaires(+Mots, +X, +Ys, +Yn, +Pos, -Partenaires, -Internes) : G1. La chaîne droite : le mot qui précède le coordinateur et ses
% têtes, restreinte aux mots qui le précèdent et de la classe de Yn ; la tête conjointe X de l'analyse en est toujours. Internes :
% les candidats à l'intérieur d'un conjoint antérieur, que la forme à un site ne représente pas.
partenaires(Ms, X, Ys, Yn, Pos, Ws, Internes) :-
    mot_de(Ms, Yn, MYn), cat(MYn, CY), classe_de_categorie(CY, K),
    findall(I, ( member(M, Ms), id(M, I), I < Pos, cat(M, C), \+ memberchk(C, ['PUNCT', 'CCONJ']) ), Avant),
    ( max_list(Avant, W0) -> chaine(Ms, W0, Ch) ; Ch = [] ),
    include(candidat_(Ms, Pos, K), Ch, Cands0),
    sous_arbres(Ms, Ys, DeY),
    partition(parmi(DeY), Cands0, Dedans, Dehors),
    maplist(tete_du_groupe(Ms, X), Dehors, Ws0),
    sort([X|Ws0], Ws),
    exclude(parmi(Ys), Dedans, Internes0), sort(Internes0, Internes).
parmi(L, X) :- memberchk(X, L).
candidat_(Ms, Pos, K, I) :- I < Pos, mot_de(Ms, I, M), cat(M, C), classe_de_categorie(C, K).
tete_du_groupe(Ms, X, I, W) :- mot_de(Ms, I, M), ( rel_base(M, conj), tete(M, X) -> W = X ; W = I ).

chaine(_, 0, []) :- !.
chaine(Ms, I, [I|R]) :- mot_de(Ms, I, M), tete(M, H), chaine(Ms, H, R).

% haut(+Mots, +W) : le partenaire est la tête du segment (la coordination de plus haut niveau) : sa tête est la racine, ou hors du
% segment défini (avant le dernier « : »)
haut(Ms, W) :-
    mot_de(Ms, W, M), tete(M, H),
    findall(I, ( member(P, Ms), forme_basse(P, ':'), id(P, I), I < W ), Cs),
    ( max_list(Cs, C) -> ( H =:= 0 -> true ; H < C ) ; H =:= 0 ).

% --- Les transformations de l'arbre -------------------------------------------------------------------------------------------

sans(Ms, Is, Ms1) :- exclude(mot_parmi(Is), Ms, Ms1).
mot_parmi(Is, M) :- id(M, I), memberchk(I, Is).

rattacher(Ms, I, H, R, Ms1) :- maplist(mot_rattache(I, H, R), Ms, Ms1).
mot_rattache(I, H, R, mot(I0, F, L, C, T, H0, R0, D, Fi), mot(I0, F, L, C, T, H1, R1, D, Fi)) :-
    ( I0 == I -> H1 = H, R1 = R ; H1 = H0, R1 = R0 ).

% variante(+Mots, +W, +Yi, +AutresConjoints, -Mots1) : la lecture où seul Yi occupe la place du partenaire W : la tête et la relation
% de W, et la préposition de W si Yi n'a pas la sienne
variante(Ms, W, Yi, Autres, Ms2) :-
    sous_arbre(Ms, W, SW), sous_arbre(Ms, Yi, SY), sous_arbres(Ms, Autres, SA),
    ord_subtract(SW, SY, D0), ord_union(D0, SA, D),
    mot_de(Ms, W, MW), tete(MW, H), rel(MW, R),
    sans(Ms, D, Ms0), rattacher(Ms0, Yi, H, R, Ms1),
    (   enfant(Ms, Yi, C), rel_base(C, case)
    ->  Ms2 = Ms1
    ;   findall(Mc, ( enfant(Ms, W, C0), rel_base(C0, case), copier_mot(C0, Yi, Mc) ), Cases),
        append(Ms1, Cases, Ms2)
    ).

% une préposition recopiée sur Yi : un identifiant nouveau, les mêmes positions dans le texte
copier_mot(mot(I, F, L, C, T, _, R, D, Fi), H, mot(I1, F, L, C, T, H, R, D, Fi)) :- I1 is 1000000 + 1000 * H + I.

% --- G2 : les dépendants périphériques ----------------------------------------------------------------------------------------

% G2 porte sur un modifieur ou un complément (§ 4) : ni les mots outils, ni les relations UD de juxtaposition et les relations
% spéciales, qui n'en sont pas (un terme en parataxis ou en apposition d'une liste n'est pas partagé par les conjoints)
non_distribuable(R) :- memberchk(R, [det, case, cc, punct, mark, conj, aux, cop, discourse, fixed, flat,
                                     appos, parataxis, list, dislocated, orphan, reparandum, goeswith, vocative, expl, dep, root]).

dependant_distribuable(Ms, H, I, Is) :-
    enfant(Ms, H, M), id(M, I), rel_base(M, R), \+ non_distribuable(R), sous_arbre(Ms, I, Is).

% à gauche : un dépendant du partenaire, entièrement avant lui, qui ne contient ni la tête conjointe ni un conjoint
a_gauche(Ms, W, X, Ys, D) :-
    dependant_distribuable(Ms, W, D, Is), max_list(Is, Max), Max < W, \+ memberchk(X, Is),
    \+ ( member(Y, Ys), memberchk(Y, Is) ).
% à droite : un dépendant de la tête conjointe ou du dernier conjoint, entièrement après celui-ci
a_droite(Ms, W, X, Ys, Yn, D, H) :-
    (   W =:= X -> Tetes = [X, Yn]
    ;   sous_arbre(Ms, W, SW), memberchk(X, SW) -> Tetes = [X, Yn]
    ;   Tetes = [Yn]
    ),
    sort(Tetes, Ts), member(H, Ts),
    dependant_distribuable(Ms, H, D, Is), min_list(Is, Min), Min > Yn, \+ memberchk(D, Ys).

% copier_sous_arbre(+Mots, +Racine, +Cible, +Numero, -MotsCopies) : le sous-arbre de Racine, recopié sous Cible ; le mot I de la
% copie numéro Numero est 1000 * Numero + I
copier_sous_arbre(Ms, D, Cible, Num, Copies) :-
    sous_arbre(Ms, D, Is),
    findall(mot(I1, F, L, C, T, H1, R, Dd, Fi),
            ( member(I, Is), mot_de(Ms, I, mot(I, F, L, C, T, H, R, Dd, Fi)),
              I1 is 1000 * Num + I,
              ( I =:= D -> H1 = Cible ; H1 is 1000 * Num + H ) ),
            Copies).

% renommer les variables des mots copiés en variables locales au site (A6) : v(l_1_Phrase_RangDuSite_K), K = 1000 * Numero + rang du
% mot copié. Traces : i(Variable, Phrase, RangDuMotCopie)
variables_copiees(Ph, D, Atomes0, Atomes, Traces) :-
    findall(A1-Ts, ( member(A0, Atomes0), renommer(Ph, D, A0, A1, Ts, []) ), Ps),
    pairs_keys_values(Ps, Atomes, Tss), append(Tss, Traces0), sort(Traces0, Traces).

renommer(Ph, D, T, T1, E0, E) :-
    (   T = v(A), atom(A), atomic_list_concat([Pre, AP, AI], '_', A), memberchk(Pre, [e, v]),
        atom_number(AP, Ph), atom_number(AI, I), I >= 1000, I < 1000000
    ->  variable_locale(site(1, Ph, D), I, T1), Orig is I mod 1000, E0 = [i(T1, Ph, Orig)|E]
    ;   compound(T)
    ->  T =.. [N|As], renommer_args(As, Ph, D, Bs, E0, E), T1 =.. [N|Bs]
    ;   T1 = T, E0 = E
    ).
renommer_args([], _, _, [], E, E).
renommer_args([A|As], Ph, D, [B|Bs], E0, E) :- renommer(Ph, D, A, B, E0, E1), renommer_args(As, Ph, D, Bs, E1, E).

% --- Les faits des coordinations ------------------------------------------------------------------------------------------------

faits_des_coordinations(Langue, Phrases, Lire, Convention, Distinguer, coord(Faits, Raisons, Sites, Dependants, Copies)) :-
    must_be(oneof([en, fr]), Langue),
    must_be(list, Phrases),
    findall(c(Ph, X, Ys), ( nth1(Ph, Phrases, phrase(Ms)), groupes_coordonnes(Ms, Gs), member(g(X, Ys), Gs) ), Groupes),
    (   Groupes == []
    ->  Faits = [], Raisons = [], Sites = [], Dependants = [], Copies = []
    ;   reduire(Phrases, Groupes, Phrases0),
        lire(Lire, Phrases0, lu(R0, Rs0)), sort(R0, B),
        maplist(lire_groupe(Phrases, Groupes, Lire, B), Groupes, Lus0),
        include(a_un_effet, Lus0, Lus),
        (   Lus == []
        ->  Faits = [], Raisons = [], Sites = [], Dependants = [], Copies = []
        ;   assembler(Lus, B, Convention, Distinguer, Faits0, Sites, Dependants, RsDep, Copies),
            findall(E, semblables(Langue, Phrases, Groupes, Lus, E), Es0), sort(Es0, Es),
            append(Faits0, Es, Faits),
            findall(R, member(lu_g(_, _, _, _, _, _, _, _, R, _), Lus), Rss), append(Rss, Rs1),
            findall(partenaire_non_represente(S), ( member(lu_g(S, _, _, _, _, _, Internes, _, _, _), Lus), Internes \== [] ), Ri),
            findall(conjoint_non_lu(S), conjoint_non_lu(B, Lus, S), Rv),
            append([Rs0, Rs1, RsDep, Ri, Rv], Raisons0), sort(Raisons0, Raisons)
        )
    ).

lire(Lire, Phrases, lu(Atomes, Raisons)) :-
    (   call(Lire, Phrases, lu(Atomes0, Raisons0)) -> true ; throw(error(echec_de_lecture(Phrases), context(faits_des_coordinations/5, 'la lecture d''une option échoue'))) ),
    maplist(mot_d_origine, Atomes0, Atomes),
    maplist(mot_d_origine, Raisons0, Raisons).

% une préposition recopiée (copier_mot) est le même mot : si la lecture en tire une variable (« including », « according to »), c'est
% celle du mot d'origine (A6 : un même mot donne la même variable dans toutes les options), dans les atomes et dans les raisons (qui
% nomment la variable nue)
mot_d_origine(T, T1) :-
    (   atom(T), atomic_list_concat([Pre, AP, AI], '_', T), memberchk(Pre, [e, v]), atom_number(AP, _), atom_number(AI, I), I >= 1000000
    ->  Orig is I mod 1000, atomic_list_concat([Pre, AP, Orig], '_', T1)
    ;   compound(T)
    ->  T =.. [N|As], maplist(mot_d_origine, As, Bs), T1 =.. [N|Bs]
    ;   T1 = T
    ).

% toutes les coordinations réduites à leur premier conjoint
reduire(Phrases, Groupes, Phrases0) :-
    findall(phrase(Ms0),
            ( nth1(Ph, Phrases, phrase(Ms)),
              findall(Y, ( member(c(Ph, _, Ys), Groupes), member(Y, Ys) ), Racines),
              sous_arbres(Ms, Racines, D), sans(Ms, D, Ms0) ),
            Phrases0).

remplacer_phrase(Phrases, Ph, Ms, Phrases1) :-
    findall(P, ( nth1(K, Phrases, P0), ( K =:= Ph -> P = phrase(Ms) ; P = P0 ) ), Phrases1).

% l'arbre de base d'une coordination : les autres coordinations de la phrase réduites à leur premier conjoint, sauf celles qui
% contiennent celle-ci
base_du_groupe(Phrases, Groupes, c(Ph, X, Ys), Ms) :-
    nth1(Ph, Phrases, phrase(Ms0)),
    findall(Y, ( member(c(Ph, X2, Ys2), Groupes), X2 =\= X, sous_arbres(Ms0, Ys2, S2), \+ ( member(I, [X|Ys]), memberchk(I, S2) ),
                 member(Y, Ys2) ), Racines),
    sous_arbres(Ms0, Racines, D), sans(Ms0, D, Ms).

% lu_g(Site, Phrase, Coordinateur, Valeurs, Partenaires, Lectures, Internes, Distributions, Raisons, Infos)
%   Lectures      W-[Atomes du côté W, Atomes du conjoint 1, …]
%   Distributions dist(W, D, Atomes, Traces)
lire_groupe(Phrases, Groupes, Lire, _B, G,
            lu_g(site(1, Ph, Yn), Ph, Co, Vals, Ws, Lectures, Internes, Dists, Raisons, info(Hauts, X, Ys))) :-
    G = c(Ph, X, Ys), last(Ys, Yn),
    base_du_groupe(Phrases, Groupes, G, Ms),
    coordinateur(Ms, Yn, Co, Pos),
    partenaires(Ms, X, Ys, Yn, Pos, Ws, Internes),
    ( Co = mot_cc(M), interpretation:alternative_cc(M) -> Vals = [union] ; Vals = [union, copresence] ),
    findall(W-H, ( member(W, Ws), ( haut(Ms, W) -> H = oui ; H = non ) ), Hauts),
    maplist(lire_partenaire(Phrases, Ph, Ms, X, Ys, Yn, Lire), Ws, Lectures, Distss, Rss),
    append(Distss, Dists), append(Rss, Raisons0), sort(Raisons0, Raisons).

lire_partenaire(Phrases, Ph, Ms, X, Ys, Yn, Lire, W, W-[A0|As], Dists, Raisons) :-
    % les dépendants à droite de la tête conjointe sont portés, sans distribution, par le dernier conjoint
    findall(D, ( a_droite(Ms, W, X, Ys, Yn, D, H), H =\= Yn ), DroitesX0), sort(DroitesX0, DroitesX),
    foldl(porter_sur(Yn), DroitesX, Ms, Mr),
    sous_arbres(Mr, Ys, SY), sans(Mr, SY, Mw),
    remplacer_phrase(Phrases, Ph, Mw, Pw), lire(Lire, Pw, lu(A0u, R0)), sort(A0u, A0),
    maplist(variante_du_conjoint(Mr, W, Ys), Ys, Variantes),
    maplist(lire_la_phrase(Phrases, Ph, Lire), Variantes, As, Rvs),
    append([R0|Rvs], Raisons0), sort(Raisons0, Raisons),
    findall(g(D), a_gauche(Ms, W, X, Ys, D), Gauches0),
    findall(d(D), a_droite(Ms, W, X, Ys, Yn, D, _), Droites0),
    append(Gauches0, Droites0, Peri0), sort(Peri0, Peri),
    maplist(distribution(Phrases, Ph, Mr, W, Ys, Yn, Variantes, Mw, Lire, [A0|As]), Peri, Dists0),
    append(Dists0, Dists).

cle_egale(K, K0-_) :- K0 =:= K.
porter_sur(Yn, D, M0, M) :- mot_de(M0, D, Md), rel(Md, R), rattacher(M0, D, Yn, R, M).
variante_du_conjoint(Ms, W, Ys, Y, Mv) :- exclude(==(Y), Ys, Autres), variante(Ms, W, Y, Autres, Mv).
lire_la_phrase(Phrases, Ph, Lire, Mv, Atomes, Raisons) :-
    remplacer_phrase(Phrases, Ph, Mv, Pv), lire(Lire, Pv, lu(Au, Raisons)), sort(Au, Atomes).

% distribution(+..., +Dependant, -[dist(W, D, Ajouts, Traces)] ou []) : les atomes qu'ajoute la distribution du dépendant sur les
% autres conjoints (copie du sous-arbre). Ajouts est aligné sur les branches [partenaire | conjoints] (vide pour celle qui porte déjà
% le dépendant) ; rien si aucune branche n'ajoute rien
distribution(Phrases, Ph, Mr, W, Ys, Yn, Variantes, Mw, Lire, [A0|As], Peri, Dists) :-
    pairs_keys_values(CY, Ys, Variantes), pairs_keys_values(LusY, Ys, As),
    (   Peri = g(D) -> Cibles = CY, Lus = LusY
    ;   Peri = d(D), exclude(cle_egale(Yn), CY, Cibles1), Cibles = [W-Mw|Cibles1], Lus = [W-A0|LusY]
    ),
    findall(Cible-(Delta-Traces),
            ( nth1(Num, Cibles, Cible-Mv), memberchk(Cible-Av, Lus),
              copier_sous_arbre(Mr, D, Cible, Num, Copies),
              append(Mv, Copies, Mc),
              remplacer_phrase(Phrases, Ph, Mc, Pc), lire(Lire, Pc, lu(Au, _)), sort(Au, Ac),
              ord_subtract(Ac, Av, Delta0),
              variables_copiees(Ph, D, Delta0, Delta, Traces),
              Delta \== [] ),
            Ps),
    (   Ps == [] -> Dists = []
    ;   maplist(ajouts_de_la_branche(Ps), [W|Ys], Ajouts),
        findall(T, ( member(_-(_-Trs), Ps), member(T, Trs) ), T0), sort(T0, Ts),
        Dists = [dist(W, D, Ajouts, Ts)]
    ).

ajouts_de_la_branche(Ps, K, A) :- ( memberchk(K-(A0-_), Ps) -> A = A0 ; A = [] ).

% une branche de l'union vide à côté d'une branche qui dit quelque chose
conjoint_non_lu(B, Lus, S) :-
    member(L, Lus), L = lu_g(S, _, _, _, _, Lectures, _, _, _, _),
    atomes_du_groupe(B, L, d(D, N)), ord_union(D, N, Du),
    member(_-Vs, Lectures),
    once(( member(V1, Vs), ord_intersection(V1, Du, Br1), Br1 == [] )),
    once(( member(V2, Vs), ord_intersection(V2, Du, Br2), Br2 \== [] )).

% P2 : la non-concordance de sorte, pour un site dont l'union est une valeur
semblables(Langue, Phrases, Groupes, Lus, exclusion_non_attestee(C, justif(semblables, wordnet(lexfile), paire(LX, LY)))) :-
    member(lu_g(S, Ph, _, Vals, Ws, _, _, _, _, info(_, X, Ys)), Lus), memberchk(union, Vals), memberchk(c(Ph, X, Ys), Groupes),
    ( Ws = [_, _|_] -> sort([S=partenaire(X), S=union], C) ; C = [S=union] ),
    nth1(Ph, Phrases, phrase(Ms)),
    mot_de(Ms, X, MX), member(Y, Ys), mot_de(Ms, Y, MY),
    fichiers_des_sens(Langue, MX, LX, FX), fichiers_des_sens(Langue, MY, LY, FY),
    FX \== [], FY \== [], \+ ord_intersect(FX, FY).

fichiers_des_sens(Langue, mot(_, _, L0, C, _, _, _, _, _), L, Fs) :-
    downcase_atom(L0, L),
    ( memberchk(C, ['NOUN', 'PROPN']) -> T = n ; memberchk(C, ['VERB']) -> T = v ; T = aucun ),
    findall(F, ( sens(Langue, T, L, S), wordnet:lexfile(S, F) ), Fs0), sort(Fs0, Fs).

sens(en, T, L, S) :- ( T == n ; T == v ), wordnet:s(S, _, L, T, _, _).
sens(fr, T, L, S) :- ( T == n -> K = 1 ; T == v -> K = 2 ), ressources:wolf(S, L), S // 100000000 =:= K.

% un effet : les lectures des options diffèrent de la lecture réduite, ou une distribution ajoute des atomes
a_un_effet(lu_g(_, _, _, _, _, Lectures, _, Dists, _, _)) :-
    ( member(_-[V0|Vs], Lectures), member(V, Vs), V \== V0 -> true ; Dists \== [] ).

% --- L'assemblage : les faits contextualisés ----------------------------------------------------------------------------------------

assembler(Lus, B, Convention, Distinguer, Faits, Sites, Dependants, RaisonsDep, Copies) :-
    maplist(atomes_du_groupe(B), Lus, Dn),                       % Dn : d(Retires, Ajoutes) par groupe
    findall(A, ( member(d(D, _), Dn), member(A, D) ), Retires0), sort(Retires0, Retires),
    ord_subtract(B, Retires, Communs),
    findall(fait_en([], A), member(A, Communs), FC),
    maplist(faits_du_groupe(Convention, Distinguer, Communs), Lus, Dn, Fss, Sites),
    append(Fss, Fg0),
    % un site de distribution n'est déclaré qu'une fois
    partition(choix_de_distribution, Fg0, Ds0, Fg1), sort(Ds0, Ds),
    append([FC, Ds, Fg1], Faits0), sort(Faits0, Faits),
    dependances(Lus, Dn, Dependants, RaisonsDep),
    findall(T, ( member(lu_g(_, _, _, _, _, _, _, Dists, _, _), Lus), member(dist(_, _, _, Ts), Dists), member(T, Ts) ), Cop0),
    sort(Cop0, Copies).

choix_de_distribution(choix(_, coordination, [distribue, local])).

atomes_du_groupe(B, lu_g(_, _, _, _, _, Lectures, _, _, _, _), d(D, N)) :-
    findall(V, ( member(_-Vs, Lectures), member(V, Vs) ), [V1|Vr]),
    foldl(ord_intersection, Vr, V1, Inter),
    ord_subtract(B, Inter, D),
    ord_union([V1|Vr], U), ord_subtract(U, B, N).

faits_du_groupe(Convention, Distinguer, Communs, lu_g(S, _, Co, Vals, Ws, Lectures, _, Dists, _, info(Hauts, _, _)), d(D, N),
                Faits, s(S, Ws, Co, Hauts, Distributions, Effet)) :-
    ord_union(D, N, Du),
    ( Ws = [_, _|_] -> Plusieurs = oui ; Plusieurs = non ),
    ( Plusieurs == oui -> findall(partenaire(W), member(W, Ws), PVs), Sv = [choix(S, structure, PVs)] ; Sv = [] ),
    findall(F, ( member(W-Vs0, Lectures), faits_du_partenaire(Convention, Distinguer, Communs, Du, S, Plusieurs, Co, Hauts, Vals, W, Vs0, Fs),
                 member(F, Fs) ), Fw),
    findall(F, ( member(dist(W, Dp, Ajouts, _), Dists), contexte_partenaire(S, Plusieurs, W, Ctx0), S = site(P, Ph, _),
                 Sd = site(P, Ph, Dp), memberchk(W-Vs1, Lectures), maplist(ord_intersection(Du), Vs1, Branches),
                 faits_de_la_distribution(S, Sd, Ctx0, Vals, Branches, Ajouts, F) ), Fd),
    findall(Dp, member(dist(_, Dp, _, _), Dists), Distributions0), sort(Distributions0, Distributions),
    ( Du == [], Distributions == [] -> Effet = non ; Effet = oui ),
    append([Sv, [choix(S, coordination, Vals)], Fw, Fd], Faits).

% la distribution et la valeur de la coordination se lisent ensemble (contexte joignant les deux sites) : en union, chaque branche
% porte sa copie (« A avec x, ou B avec x ») ; en coprésence, toutes les copies sont exigées. La lecture « local » n'ajoute rien.
faits_de_la_distribution(_, Sd, _, _, _, _, choix(Sd, coordination, [distribue, local])).
faits_de_la_distribution(S, Sd, Ctx0, Vals, Branches, Ajouts, fait_en(C, ou(Disj))) :-
    memberchk(union, Vals), sort([S=union, Sd=distribue|Ctx0], C),
    maplist(ord_union, Branches, Ajouts, Distribuees), maplist(en_conjonction, Distribuees, Disj).
faits_de_la_distribution(S, Sd, Ctx0, Vals, _, Ajouts, fait_en(C, A)) :-
    memberchk(copresence, Vals), sort([S=copresence, Sd=distribue|Ctx0], C),
    ord_union(Ajouts, Tous), member(A, Tous).

contexte_partenaire(S, oui, W, [S=partenaire(W)]).
contexte_partenaire(_, non, _, []).

faits_du_partenaire(Convention, Distinguer, Communs, Du, S, Plusieurs, Co, Hauts, Vals, W, Lectures, Faits) :-
    contexte_partenaire(S, Plusieurs, W, Ctx0),
    maplist(ord_intersection(Du), Lectures, Branches),
    maplist(en_conjonction, Branches, Disj),
    Union = ou(Disj),
    ord_union(Branches, Co0),
    ord_union(Co0, Communs, Tout0),
    (   memberchk(copresence, Vals)
    ->  call(Distinguer, Tout0, Contraintes0), sort(Contraintes0, Contraintes1), ord_subtract(Contraintes1, Tout0, Contraintes),
        ord_union(Co0, Contraintes, Copres)
    ;   Copres = []
    ),
    memberchk(W-Haut, Hauts),
    ( Co = mot_cc(Mot) -> true ; Mot = Co ),
    findall(F,
            (   member(union, Vals), sort([S=union|Ctx0], C), F = fait_en(C, Union)
            ;   member(copresence, Vals), sort([S=copresence|Ctx0], C), member(A, Copres), F = fait_en(C, A)
            ;   Plusieurs == oui, F = fait_en(Ctx0, Union)     % ce que toute valeur implique (la nécessaire)
            ;   Vals = [_, _|_], call(Convention, Mot, Haut, Val, J), memberchk(Val, Vals), sort([S=Val|Ctx0], C), F = exclu(C, J)
            ),
            Faits).

en_conjonction(Atomes, et(Atomes)).

% les coordinations qui se chevauchent : la nécessaire factorisée par site ne les dit pas, leurs atomes n'y vont pas
dependances(Lus, Dn, Dependants, Raisons) :-
    findall(S1-S2-As1-As2,
            ( nth1(I, Lus, lu_g(S1, _, _, _, _, _, _, _, _, _)), nth1(J, Lus, lu_g(S2, _, _, _, _, _, _, _, _, _)), I < J,
              nth1(I, Dn, d(D1, N1)), nth1(J, Dn, d(D2, N2)), ord_union(D1, N1, As1), ord_union(D2, N2, As2),
              ( ord_intersect(D1, As2) ; ord_intersect(D2, As1) ) ),
            Ps0),
    sort(Ps0, Ps),
    findall(A, ( member(_-_-X-Y, Ps), ( member(A, X) ; member(A, Y) ) ), Ds0), sort(Ds0, Dependants),
    findall(coordinations_dependantes(S), ( member(S1-S2-_-_, Ps), ( S = S1 ; S = S2 ) ), Rs0), sort(Rs0, Raisons).

% --- P5 : les pronoms et possessifs de troisième personne sans antécédent -----------------------------------------------------------

% pronoms_sans_antecedent(+Langue, +Phrases, +Atomes, -Pronoms) : Atomes sont ceux de la lecture du libellé (sans héritage). Un
% antécédent est un atome nom(v(e_P_J), _), ou type(v(e_P_J), T) avec un sens de personne, d'un mot J qui précède le pronom.
pronoms_sans_antecedent(Langue, Phrases, Atomes, Ps) :-
    must_be(oneof([en, fr]), Langue),
    findall(Ph-I, ( nth1(Ph, Phrases, phrase(Ms)), member(M, Ms), M = mot(I, _, _, _, T, _, _, _, _), troisieme_personne(T),
                    \+ rel_base(M, expl), \+ antecedent(Langue, Atomes, Ph-I) ), Ps).

antecedent(Langue, Atomes, Ph-I) :-
    member(A, Atomes), ( A = nom(v(V), _) -> true ; A = type(v(V), T), personne(Langue, T) ),
    atomic_list_concat([e, AP, AJ], '_', V), atom_number(AP, P), atom_number(AJ, J), P-J @< Ph-I, !.

personne(en, T) :- atom(T), wordnet:s(S, _, T, n, _, _), wordnet:lexfile(S, 'noun.person'), !.
personne(fr, T) :- atom(T), ressources:wolf(S, T), S // 100000000 =:= 1, wordnet:lexfile(S, 'noun.person'), !.

troisieme_personne(T) :-
    memberchk('PronType'='Prs', T),
    (   memberchk('Poss'='Yes', T) -> ( memberchk('Person'='3', T) -> true ; memberchk('Person[psor]'='3', T) )
    ;   memberchk('Person'='3', T)
    ), !.

% le mot est dans le sous-arbre d'un conjoint ou de la tête conjointe d'une coordination
mot_dans_une_coordination(Phrases, Ph-I) :-
    nth1(Ph, Phrases, phrase(Ms)), groupes_coordonnes(Ms, Gs), member(g(X, Ys), Gs),
    sous_arbres(Ms, [X|Ys], Is), memberchk(I, Is), !.
