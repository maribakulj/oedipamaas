/*  La règle « le texte dit ce qu'est X » (spécification et préinscription du 26/12, sha256 212ddb26…). Hors noyau, rien
    n'est branché : le module n'exclut aucun sens et ne certifie aucun code.

    Pour une occurrence nominale X dont le mot W a au moins 2 sens, le texte dit que X est un Y par deux constructions,
    comptées à part :
      - r_app, l'apposition (relation UD `appos`, ou `nmod` sans préposition sur une tête nominale) : « X, un Y »,
        « X (un Y) », « le Y X » ;
      - r_cop, la copule (`cop` sur un attribut nominal) : « X est un Y », « X est le Y ».
    Un sens s de W est gardé s'il existe t parmi les sens de Y tel que s = t, ou que t soit un hyperonyme de s (ou la
    classe dont s est une instance), par fermeture transitive de Parent/2. La règle retient s* si et seulement si un seul
    sens est gardé et qu'aucun cas d'abstention ne s'applique.

    Les abstentions (§ 3), dans l'ordre de la spécification :
      1 negation ; 2 modalite_rapport ; 3 comparaison ; 4 y_sans_sens (Y sans sens) ou y_bottom_seul (tous les sens de Y
      sont ouvert/1 : hors des concepts de K) ; 5 plusieurs_sens ; 6 aucun_sens ; 7 rattachement.
    Les marqueurs des cas 1 à 3 sont dans marqueurs_sens_texte.pl.

    ENTRÉES. Jetons : ceux du lecteur, t(Phrase, Id, Forme, Lemme, Categorie, Traits, Tete, Relation, Debut, Fin)
    (interpretation:jetons/2). SensDe : call(SensDe, Lemme, Noeuds), les sens nominaux du lemme tels que sens/4 les rend
    (entier, identifiant, ouvert(Id)). Parent : call(Parent, Noeud, Pere), les pères directs (hyperonyme ou instance) ;
    énumère toutes les solutions.

    sens_par_texte(+Langue, +Jetons, :SensDe, :Parent, -Lectures)
        Une lecture par construction dont le mot de X a au moins 2 sens, pour les formes de la spécification :
        lecture(Construction, Forme, x(S, I, W), y(S, J, Y), Gardes, Issue), triées.
        Issue : retenu(S) | abstention(Premier, Tous).
    hypotheses_sens_texte(+Lectures, -Hypotheses)
        sens_retenu_par_texte(O, W, S, Y, Construction), O = e_Phrase_Id (la tête de X).
    candidats/3 et lecture_de_candidat/5 : toutes les paires, formes hors de la spécification comprises (Forme =
    autre(_)), pour les comptes de sensibilité ; sens_par_texte/5 ne rend que les formes listées.  */
:- module(sens_par_texte, [ sens_par_texte/5,          % +Langue, +Jetons, :SensDe, :Parent, -Lectures
                            hypotheses_sens_texte/2,   % +Lectures, -Hypotheses
                            candidats/3,               % +Langue, +Jetons, -Candidats
                            lecture_de_candidat/5,     % +Candidat, +Langue, :SensDe, :Parent, -Lecture (échoue si W a moins de 2 sens)
                            forme_listee/1,            % +Forme
                            noeud_de_sens/3            % +Sens, -Noeud, -Statut
                          ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(assoc)).
:- use_module(library(ordsets)).
:- use_module(library(pairs)).
:- use_module(library(error)).
:- use_module(library(yall)).
:- use_module(marqueurs_sens_texte).

:- meta_predicate sens_par_texte(+, +, 2, 2, -), lecture_de_candidat(+, +, 2, 2, -).

sens_par_texte(Langue, Jetons, SensDe, Parent, Lectures) :-
    candidats(Langue, Jetons, Cs0),
    include([C]>>( C = cand(_, F, _, _, _), forme_listee(F) ), Cs0, Cs),
    findall(L, ( member(C, Cs), lecture_de_candidat(C, Langue, SensDe, Parent, L) ), Ls),
    sort(Ls, Lectures).

forme_listee(virgule).
forme_listee(parentheses).
forme_listee(le_y_x).
forme_listee(copule).
forme_listee(marque).          % un appos ou un nmod qui porte un marqueur d'abstention : jamais retenu, compté

hypotheses_sens_texte(Lectures, Hs) :-
    must_be(list, Lectures),
    findall(sens_retenu_par_texte(O, W, S, Y, C),
            ( member(lecture(C, _, x(P, I, W), y(_, _, Y), _, retenu(S)), Lectures),
              atomic_list_concat([e, P, I], '_', O) ),
            Hs0),
    sort(Hs0, Hs).

% --- les sens -----------------------------------------------------------------------------------------------------------

% le nœud d'un sens : l'enveloppe ouvert/1 retirée, un identifiant 'wn30:OOOOOOOO-p' lu comme son synset (la convention
% de K, commun_k:ids_declares/2 et noeud_wn/2)
noeud_de_sens(S, N, Statut) :-
    must_be(ground, S),
    (   S = ouvert(Id) -> Statut = ouvert ; Id = S, Statut = concept ),
    (   integer(Id) -> N = Id
    ;   atom(Id), synset_de_wn30(Id, N0) -> N = N0
    ;   atom(Id) -> N = Id
    ;   domain_error(noeud_de_k, S) ).

synset_de_wn30(Id, N) :-
    atom_concat('wn30:', Reste, Id), sub_atom(Reste, 0, 8, _, Off0), sub_atom(Reste, 8, 1, _, '-'),
    sub_atom(Reste, 9, 1, 0, Pos), atom_number(Off0, Off), memberchk(Pos-P, [n-1, v-2, a-3, s-3, r-4]),
    N is P * 100000000 + Off.

% les sens d'un lemme : Noeud-Statut, un par nœud ; concept l'emporte sur ouvert
sens_du_lemme(SensDe, Lemme, Sens) :-
    findall(Ss, call(SensDe, Lemme, Ss), [Bruts]), !,
    must_be(list, Bruts),
    findall(N-St, ( member(S, Bruts), noeud_de_sens(S, N, St) ), Ps0),
    sort(Ps0, Ps1), group_pairs_by_key(Ps1, G),
    maplist([N-Sts, N-St1]>>( memberchk(concept, Sts) -> St1 = concept ; St1 = ouvert ), G, Sens).
sens_du_lemme(_, Lemme, _) :- throw(error(existence_error(reponse_unique_de_sens, Lemme), _)).

% les ancêtres d'un nœud (lui compris)
fermeture(Parent, N, A) :- fermeture_(Parent, [N], [N], A).
fermeture_(_, [], Vus, Vus).
fermeture_(Parent, [N|File], Vus, A) :-
    findall(P, call(Parent, N, P), Ps0), sort(Ps0, Ps),
    ord_subtract(Ps, Vus, Neufs), ord_union(Vus, Neufs, Vus1),
    append(File, Neufs, File1),
    fermeture_(Parent, File1, Vus1, A).

% --- la lecture d'un candidat ------------------------------------------------------------------------------------------

lecture_de_candidat(cand(Construction, Forme, X, Y, Structure), Langue, SensDe, Parent,
                    lecture(Construction, Forme, X, Y, Gardes, Issue)) :-
    must_be(oneof([fr, en]), Langue),
    X = x(_, _, W), Y = y(_, _, LemY),
    sens_du_lemme(SensDe, W, SensW),
    SensW = [_, _|_],
    sens_du_lemme(SensDe, LemY, SensY),
    pairs_keys(SensY, NsY),
    (   SensY == []
    ->  Gardes = [], CasY = [y_sans_sens]
    ;   findall(S, ( member(S-_, SensW), fermeture(Parent, S, A), ord_intersect(A, NsY) ), Gardes),
        (   forall(member(_-St, SensY), St == ouvert) -> CasY = [y_bottom_seul]
        ;   Gardes = [] -> CasY = [aucun_sens]
        ;   Gardes = [_] -> CasY = []
        ;   CasY = [plusieurs_sens]
        )
    ),
    findall(C, ( member(C, [negation, modalite_rapport, comparaison]), memberchk(C, Structure) ), Avant),
    findall(C, ( member(C, [rattachement]), memberchk(C, Structure) ), Apres),
    append([Avant, CasY, Apres], Tous),
    (   Tous == []
    ->  Gardes = [S1], Issue = retenu(S1)
    ;   Tous = [Premier|_], Issue = abstention(Premier, Tous)
    ).

% --- les candidats : la structure ----------------------------------------------------------------------------------------

% cand(Construction, Forme, x(Phrase, Id, W), y(Phrase, Id, Y), CasStructurels)
candidats(Langue, Jetons, Candidats) :-
    must_be(oneof([fr, en]), Langue),
    must_be(list, Jetons),
    maplist([T]>>( T = t(_, _, _, _, _, _, _, _, _, _) -> true ; type_error(jeton, T) ), Jetons),
    findall(P-T, ( member(T, Jetons), T = t(P, _, _, _, _, _, _, _, _, _) ), Ps0),
    keysort(Ps0, Ps1), group_pairs_by_key(Ps1, Phrases),
    findall(C, ( member(_-Ts, Phrases), indexer(Ts, Ph), ( copule(Langue, Ph, C) ; apposition(Langue, Ph, C) ) ), Cs),
    sort(Cs, Candidats).

% ph(Jetons_par_id, Enfants_par_tete)
indexer(Ts, ph(Par, Enf)) :-
    findall(I-T, ( member(T, Ts), T = t(_, I, _, _, _, _, _, _, _, _) ), P0), list_to_assoc(P0, Par),
    findall(H-T, ( member(T, Ts), T = t(_, _, _, _, _, _, H, _, _, _), H > 0 ), E0),
    keysort(E0, E1), group_pairs_by_key(E1, G), list_to_assoc(G, Enf).

jeton(ph(Par, _), I, T) :- get_assoc(I, Par, T).
tous(ph(Par, _), Ts) :- assoc_to_values(Par, Ts).
enfants(ph(_, Enf), t(_, I, _, _, _, _, _, _, _, _), Es) :- ( get_assoc(I, Enf, Es) -> true ; Es = [] ).
enfant(Ph, T, Rel, E) :- enfants(Ph, T, Es), member(E, Es), rel(E, R), base(R, Rel).

id(t(_, I, _, _, _, _, _, _, _, _), I).
lemme(t(_, _, _, L, _, _, _, _, _, _), L).
forme(t(_, _, F, _, _, _, _, _, _, _), M) :- downcase_atom(F, M).
cat(t(_, _, _, _, C, _, _, _, _, _), C).
rel(t(_, _, _, _, _, _, _, R, _, _), R).
trait(t(_, _, _, _, _, Tr, _, _, _, _), N, V) :- memberchk(N=V, Tr).
base(R0, R) :- ( sub_atom(R0, B, _, _, ':') -> sub_atom(R0, 0, B, _, R) ; R = R0 ).
nominal(T) :- cat(T, C), memberchk(C, ['NOUN', 'PROPN']).
x_de(t(P, I, _, L, _, _, _, _, _, _), x(P, I, L)).
y_de(t(P, I, _, L, _, _, _, _, _, _), y(P, I, L)).

% l'expression d'un jeton et de ses dépendants `fixed`, en lemmes puis en formes
expressions(Ph, T, Es) :-
    findall(F, enfant(Ph, T, fixed, F), Fs0),
    maplist([F, I-F]>>id(F, I), Fs0, Ps0), keysort(Ps0, Ps), pairs_values(Ps, Fs),
    maplist(lemme_minuscule, [T|Fs], Ls), atomic_list_concat(Ls, ' ', E1),
    maplist(forme, [T|Fs], Ms), atomic_list_concat(Ms, ' ', E2),
    sort([E1, E2], Es).
lemme_minuscule(T, L) :- lemme(T, L0), downcase_atom(L0, L).

% le jeton T est un marqueur (Langue, Cas, Sorte)
est_marqueur(Langue, Ph, T, Cas, Sorte) :-
    expressions(Ph, T, Es),
    once(( member(E, Es), marqueur(Langue, Cas, Sorte, E) )).

% --- la copule ----------------------------------------------------------------------------------------------------------

copule(Langue, Ph, cand(r_cop, copule, X, Y, Cas)) :-
    tous(Ph, Ts), member(Attr, Ts), nominal(Attr),
    findall(C, enfant(Ph, Attr, cop, C), Cops), Cops \== [],
    sujet_de_l_attribut(Langue, Ph, Attr, Sujet, Gouverneurs),
    attribut_effectif(Langue, Ph, Attr, TY, Locution),
    admis_comme_attribut(Langue, Ph, Attr, Locution),
    x_de(Sujet, X), y_de(TY, Y),
    Noeuds = [Attr, Sujet|Gouverneurs],
    append(Noeuds, Cops, Proches),
    cas_structurels(Langue, Ph, Attr, Proches, Cops, Sujet, TY, Locution, Cas0),
    ( Gouverneurs == [] -> Cas = Cas0 ; ord_union([modalite_rapport], Cas0, Cas) ).

% le sujet : le nsubj nominal de l'attribut ; sinon, quand l'attribut est le xcomp d'un verbe de modalité ou de rapport
% (« semble être un Y », « is said to be a Y »), le nsubj de ce verbe (le candidat s'abstient alors toujours)
sujet_de_l_attribut(_, Ph, Attr, Sujet, []) :-
    enfant(Ph, Attr, nsubj, Sujet), nominal(Sujet), !.
sujet_de_l_attribut(Langue, Ph, Attr, Sujet, [V]) :-
    \+ enfant(Ph, Attr, nsubj, _),
    rel(Attr, R), base(R, xcomp),
    Attr = t(_, _, _, _, _, _, H, _, _, _), jeton(Ph, H, V),
    lemme_minuscule(V, LV), once(marqueur(Langue, modalite_rapport, verbe, LV)),
    enfant(Ph, V, nsubj, Sujet), nominal(Sujet).

% l'attribut d'une préposition n'est pas « X est un Y » (« est dans le jardin »), sauf si la préposition est un marqueur
% d'abstention, ou l'article « des » (découpé « de » + « les »)
admis_comme_attribut(_, _, _, locution) :- !.
admis_comme_attribut(Langue, Ph, Attr, directe) :-
    forall(enfant(Ph, Attr, case, C),
           ( est_marqueur(Langue, Ph, C, _, preposition) -> true ; article_des(Ph, Attr, C) )).

article_des(Ph, Nom, C) :-
    lemme(C, de), C = t(_, _, _, _, _, _, _, _, D, F), D >= 0,
    enfant(Ph, Nom, det, Det), Det = t(_, _, _, _, _, _, _, _, D, F),
    trait(Det, 'Number', 'Plur').

% « en forme de Y » : Y est le nmod du nom de la locution
attribut_effectif(Langue, Ph, Attr, Y, locution) :-
    locution(Langue, Ph, Attr, Y), !.
attribut_effectif(_, _, Attr, Attr, directe).

locution(Langue, Ph, Nom, Y) :-
    lemme_minuscule(Nom, N),
    enfant(Ph, Nom, case, C), lemme_minuscule(C, P),
    locution_de_comparaison(Langue, P, N),
    enfant(Ph, Nom, nmod, Y), nominal(Y), !.

% --- l'apposition --------------------------------------------------------------------------------------------------------

apposition(Langue, Ph, Cand) :-
    tous(Ph, Ts), member(D, Ts), nominal(D),
    rel(D, R), rel_d_apposition(R),
    D = t(_, ID, _, _, _, _, H, _, _, _), H > 0, jeton(Ph, H, Tete), nominal(Tete),
    id(Tete, IH), ID > IH,
    (   locution(Langue, Ph, D, Y)
    ->  x_de(Tete, X), y_de(Y, Yy),
        cas_structurels(Langue, Ph, Tete, [Y, D, Tete], [], Tete, Y, locution, Cas),
        Cand = cand(r_app, marque, X, Yy, Cas)
    ;   marques_de(Langue, Ph, D, Marques), prepositions_admises(Langue, Ph, D),
        forme_d_apposition(Ph, Tete, D, Marques, Forme, TX, TY),
        x_de(TX, X), y_de(TY, Y2),
        cas_structurels(Langue, Ph, Tete, [TY, TX], [], TX, TY, directe, Cas0),
        (   memberchk(Forme, [virgule, parentheses]), plusieurs_tetes(Ph, D) -> ord_union(Cas0, [rattachement], Cas)
        ;   Cas = Cas0 ),
        Cand = cand(r_app, Forme, X, Y2, Cas)
    ).

rel_d_apposition(nmod) :- !.
rel_d_apposition(R) :- base(R, appos).

% un appos ou un nmod avec préposition n'est candidat que si la préposition est un marqueur d'abstention, ou l'article
% « des » après une ponctuation ouvrante (« X, des Y ») ; sans ponctuation, « des » est le génitif (« le début des
% hostilités »)
prepositions_admises(Langue, Ph, D) :-
    forall(enfant(Ph, D, case, C),
           ( est_marqueur(Langue, Ph, C, _, preposition) -> true ; article_des(Ph, D, C), apres_ponctuation(Ph, D) )).

apres_ponctuation(Ph, D) :-
    debut_du_groupe(Ph, D, Debut), Avant is Debut - 1, jeton(Ph, Avant, P), ponctuation_ouvrante(P, _), !.

% le dépendant de Y porte une marque d'abstention : une comparaison, ou une préposition de la liste (« sans », « selon »)
marques_de(Langue, Ph, D, Marques) :-
    findall(M, ( enfants(Ph, D, Es), member(E, Es), marque_d_apposition(Langue, Ph, E, M) ), M0),
    sort(M0, Marques).

marque_d_apposition(Langue, Ph, E, comparaison) :- marque_directe(Langue, Ph, E, comparaison).
marque_d_apposition(Langue, Ph, E, preposition) :-
    rel(E, R), base(R, case), est_marqueur(Langue, Ph, E, _, preposition).

marque_directe(Langue, Ph, E, comparaison) :-
    rel(E, R), base(R, Rb),
    sorte_de_relation(Rb, S), est_marqueur(Langue, Ph, E, comparaison, S).

% la forme : « X, un Y », « X (un Y) » (X la tête), « le Y X » (Y la tête) ; marque : porte une marque d'abstention ;
% autre(_) : hors de la spécification (comptée seulement par les comptes de sensibilité)
forme_d_apposition(Ph, Tete, D, Marques, Forme, X, Y) :-
    debut_du_groupe(Ph, D, Debut),
    Avant is Debut - 1,
    (   Marques \== []
    ->  Forme = marque, X = Tete, Y = D
    ;   jeton(Ph, Avant, P), ponctuation_ouvrante(P, Genre)
    ->  X = Tete, Y = D,
        ( article_indefini(Ph, D) -> Forme = Genre ; Forme = autre(Genre) )
    ;   juxtaposes(Ph, Tete, D), article_defini(Ph, Tete)
    ->  Forme = le_y_x, X = D, Y = Tete
    ;   Forme = autre(juxtaposition), X = Tete, Y = D
    ).

ponctuation_ouvrante(T, Genre) :-
    cat(T, 'PUNCT'), forme(T, F), ouvrante(F, Genre).
ouvrante(',', virgule).
ouvrante('(', parentheses).
ouvrante('[', parentheses).

article_indefini(Ph, N) :-
    enfant(Ph, N, det, D), ( trait(D, 'Definite', 'Ind'), trait(D, 'PronType', 'Art') -> true ; lemme_minuscule(D, L), memberchk(L, [un, a, an]) ), !.
article_indefini(Ph, N) :- enfant(Ph, N, case, C), article_des(Ph, N, C), !.
article_defini(Ph, N) :-
    enfant(Ph, N, det, D), ( trait(D, 'Definite', 'Def') -> true ; lemme_minuscule(D, L), memberchk(L, [le, the]) ), !.

% « le peintre flamand Rubens » : D suit la tête, sans ponctuation ; entre eux, seulement des épithètes de la tête
juxtaposes(Ph, Tete, D) :-
    id(Tete, IH), debut_du_groupe(Ph, D, Debut), Debut > IH,
    Min is IH + 1, Max is Debut - 1,
    forall(between(Min, Max, K),
           ( jeton(Ph, K, T), rel(T, R), base(R, amod), T = t(_, _, _, _, _, _, IH, _, _, _) )).

% le premier jeton non ponctuation du sous-arbre d'un jeton
debut_du_groupe(Ph, T, Debut) :-
    sous_arbre(Ph, T, Ts),
    findall(I, ( member(U, Ts), \+ cat(U, 'PUNCT'), id(U, I) ), Is),
    min_list(Is, Debut).

sous_arbre(Ph, T, [T|Ds]) :-
    enfants(Ph, T, Es), maplist(sous_arbre(Ph), Es, Ls), append(Ls, Ds).

% plusieurs têtes possibles : un autre nom que la tête finit aussi juste avant le groupe de D (la frontière droite de
% l'arbre : « le chien du roi, un lévrier »). Les parties d'un même nom (flat, compound, fixed) ne comptent pas.
plusieurs_tetes(Ph, D) :-
    sous_arbre(Ph, D, SD), maplist(id, SD, IdsD0), sort(IdsD0, IdsD),
    debut_du_groupe(Ph, D, Debut),
    tous(Ph, Ts),
    findall(I, ( member(U, Ts), \+ cat(U, 'PUNCT'), id(U, I), I < Debut, \+ ord_memberchk(I, IdsD) ), Avants),
    Avants \== [], max_list(Avants, Dernier),
    findall(N, ( member(N, Ts), nominal(N), id(N, IN), \+ ord_memberchk(IN, IdsD),
                 \+ partie_d_un_nom(N),
                 finit_en(Ph, N, IdsD, Debut, Dernier) ),
            Ns),
    Ns = [_, _|_].
partie_d_un_nom(T) :- rel(T, R), base(R, Rb), memberchk(Rb, [flat, compound, fixed]).
finit_en(Ph, N, IdsD, Debut, Dernier) :-
    sous_arbre(Ph, N, S),
    findall(I, ( member(U, S), \+ cat(U, 'PUNCT'), id(U, I), I < Debut, \+ ord_memberchk(I, IdsD) ), Is),
    max_list(Is, Dernier).

% --- les cas structurels (1, 2, 3, 7) ------------------------------------------------------------------------------------

% cas_structurels(+Langue, +Ph, +Sommet, +Proches, +Copules, +X, +Y, +Locution, -Cas)
% Sommet : la tête de la construction (l'attribut, ou la tête de l'apposition) ; Proches : les jetons de la construction,
% dont les dépendants nient ou modalisent
cas_structurels(Langue, Ph, Sommet, Proches, Copules, X, Y, Locution, Cas) :-
    findall(C, cas_structurel(Langue, Ph, Sommet, Proches, Copules, X, Y, Locution, C), C0),
    sort(C0, Cas).

cas_structurel(Langue, Ph, _, Proches, _, _, _, _, negation) :-
    member(N, Proches), enfants(Ph, N, Es), member(E, Es), nie(Langue, Ph, N, E).
cas_structurel(Langue, Ph, Sommet, Proches, Copules, _, _, _, modalite_rapport) :-
    (   member(N, Proches), enfants(Ph, N, Es), member(E, Es), modalise(Langue, Ph, E)
    ;   member(C, Copules), mode_modal(Langue, C)
    ;   member(C, Copules), enfants(Ph, C, Es), member(E, Es), modalise(Langue, Ph, E)
    ;   gouverne_par(Langue, Ph, Sommet)
    ).
cas_structurel(_, _, _, _, _, _, _, locution, comparaison).
cas_structurel(Langue, Ph, _, _, _, _, Y, _, comparaison) :-
    enfants(Ph, Y, Es), member(E, Es), marque_directe(Langue, Ph, E, comparaison).
cas_structurel(_, Ph, _, _, _, X, Y, _, rattachement) :-
    member(T, [X, Y]),
    (   rel(T, R), base(R, conj)
    ;   enfant(Ph, T, conj, _)
    ;   trait(T, 'Number', 'Plur')
    ).

sorte_de_relation(advmod, adverbe).
sorte_de_relation(det, determinant).
sorte_de_relation(case, preposition).
sorte_de_relation(mark, preposition).
sorte_de_relation(cc, coordination).
sorte_de_relation(aux, auxiliaire).
sorte_de_relation(amod, adjectif).

% E, dépendant de N, nie : marqueur de négation ; « sans doute » est une modalité (l'expression `fixed` entière est lue
% avant le seul « sans ») ; « ne … que » restreint et ne nie pas ; « plus » nie avec « ne »
nie(Langue, Ph, N, E) :-
    rel(E, R), base(R, Rb), sorte_de_relation(Rb, S),
    \+ est_marqueur(Langue, Ph, E, modalite_rapport, _),
    (   est_marqueur(Langue, Ph, E, negation, S), \+ restriction(Ph, N, E) -> true
    ;   Langue == fr, lemme_minuscule(E, plus), enfant(Ph, N, advmod, Ne), lemme_minuscule(Ne, L), memberchk(L, [ne, 'n\'']) ).
restriction(Ph, N, E) :-
    lemme_minuscule(E, L), memberchk(L, [ne, 'n\'', 'n’']),
    enfant(Ph, N, advmod, Q), lemme_minuscule(Q, Lq), memberchk(Lq, [que, 'qu\'', 'qu’']), !.

% E modalise : adverbe, préposition de rapport (sur un complément oblique), auxiliaire modal ou au conditionnel
modalise(Langue, Ph, E) :-
    rel(E, R), base(R, Rb),
    (   sorte_de_relation(Rb, S), est_marqueur(Langue, Ph, E, modalite_rapport, S) -> true
    ;   Rb == aux, mode_modal(Langue, E) -> true
    ;   memberchk(Rb, [obl, nmod, advcl, obj]), enfant(Ph, E, case, C), est_marqueur(Langue, Ph, C, modalite_rapport, preposition) -> true
    ;   Rb == parataxis, lemme_minuscule(E, L), marqueur(Langue, modalite_rapport, verbe, L) ).
mode_modal(Langue, T) :- trait(T, 'Mood', M), marqueur(Langue, modalite_rapport, mode, M).

% un ancêtre du sommet gouverne la construction : un verbe de modalité ou de rapport dont elle est le complément, ou un
% ancêtre qui porte un adverbe, un auxiliaire modal, une incise ou un « selon »
gouverne_par(Langue, Ph, T) :-
    T = t(_, _, _, _, _, _, H, R, _, _), H > 0, jeton(Ph, H, P),
    (   base(R, Rb), memberchk(Rb, [ccomp, xcomp, csubj, obj]),
        lemme_minuscule(P, L), marqueur(Langue, modalite_rapport, verbe, L)
    ;   enfants(Ph, P, Es), member(E, Es), id(E, IE), id(T, IT), IE \== IT, modalise(Langue, Ph, E)
    ;   gouverne_par(Langue, Ph, P)
    ), !.
