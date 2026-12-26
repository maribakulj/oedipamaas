/*  La règle « le texte dit ce qu'est X » (outils/sens_texte) : un test par construction et un par cas d'abstention, sur
    des phrases forgées, avec leurs analyses UD écrites à la main (les patrons d'UDPipe 2.5) et un lexique forgé.
        swipl -g run_tests -t halt tests/plunit/test_sens_par_texte.pl  */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module('../../outils/sens_texte/sens_par_texte').
:- use_module('../../outils/sens_texte/marqueurs_sens_texte').
:- encoding(utf8).

% --- le lexique forgé : sens(Lemme, Sens), pere(Noeud, Pere) -------------------------------------------------------------
% un mot W a ses sens ; le sens attendu est le premier
sens(serpent, [101, 102]).
sens(lion, [111, 112]).
sens('Rembrandt', [131, 132]).
sens('Rubens', [133, 134]).
sens(figure, [141, 142]).
sens(femme, [151, 152]).
sens(woman, [151, 152]).
sens(monstre, [161, 162]).
sens(monster, [161, 162]).
sens('bête', [163, 164]).
sens(colombe, [171, 172]).
sens(vase, [173, 174]).
sens(soldat, [181, 182]).
sens(chien, [191, 192]).
sens(saint, [193]).
sens(roi, [121, 122]).
sens(king, [121, 122]).
sens(animal, [200]).
sens(fauve, [210]).
sens(peintre, [220]).
sens(reine, [230]).
sens(queen, [230]).
sens(dragon, [240]).
sens(or, [250]).
sens('lévrier', [260]).
sens('Romains', [270]).
sens(chose, [500]).
sens(objet, [ouvert('wn30:00000600-n')]).
sens(cheval, [990]).
sens(mars, [310, 311]).
sens('Mars', [310, 311]).
sens(god, [320]).
sens(jardin, [330]).
sens(_, []).

sensde(L, S) :- sens(L, S), !.

pere(101, 105). pere(105, 200).           % fermeture à deux pas
pere(111, 210).
pere(131, 220). pere(133, 220).
pere(141, 121).
pere(151, 230).
pere(161, 240). pere(163, 240).
pere(171, 250).
pere(191, 260).
pere(181, 270).
pere(141, 500). pere(142, 500).          % « chose » garde les deux sens de figure
pere(141, 100000600).                    % le synset d'un sens ouvert
pere(310, 320).

% --- les analyses : w(Forme, Lemme, Categorie, Tete, Relation, Traits) ; des(Forme, Lemme, …) : un mot contracté -----------
jetons(Ws, Ts) :- jetons(Ws, 1, 0, Ts).
jetons([], _, _, []).
jetons([W0|Ws], I, D0, [t(1, I, F, L, C, Tr, H, R, D, Fin)|Ts]) :-
    (   W0 = w(F, L, C, H, R, Tr) -> atom_length(F, N), D = D0, Fin is D0 + N
    ;   W0 = contracte(F, L, C, H, R, Tr) -> D = D0, Fin is D0 + 3
    ),
    I1 is I + 1, D1 is Fin + 1,
    ( Ws = [contracte(_, _, _, _, _, _)|_], W0 = contracte(_, _, _, _, _, _) -> D2 = D0 ; D2 = D1 ),
    jetons(Ws, I1, D2, Ts).

ind(['Definite'='Ind', 'PronType'='Art']).
def(['Definite'='Def', 'PronType'='Art']).
sing(['Number'='Sing']).
plur(['Number'='Plur']).

det(F, H, w(F, L, 'DET', H, det, T)) :- ( F == 'Le' -> L = le, def(T) ; F == le -> L = le, def(T) ; F == 'La' -> L = le, def(T)
                                        ; F == the -> L = the, def(T) ; F == 'The' -> L = the, def(T)
                                        ; F == a -> L = a, ind(T) ; F == 'A' -> L = a, ind(T)
                                        ; L = un, ind(T) ), !.
n(F, L, H, R, w(F, L, 'NOUN', H, R, T)) :- sing(T).
p(F, H, w(F, F, 'PUNCT', H, punct, [])).
adv(F, L, H, w(F, L, 'ADV', H, advmod, [])).
cas(F, L, H, w(F, L, 'ADP', H, case, [])).
aux(F, L, H, R, w(F, L, 'AUX', H, R, [])).
v(F, L, H, R, w(F, L, 'VERB', H, R, [])).

% la copule : « DET X est DET Y. » avec des jetons en plus entre « est » et l'article de Y
copule_fr(X, Y, Plus, Ts) :-
    length(Plus, K), Y_id is 5 + K, D_id is Y_id - 1,
    det('La', 2, D1), det(un, Y_id, D2), n(X, X, Y_id, nsubj, Nx), aux(est, 'être', Y_id, cop, E), n(Y, Y, 0, root, Ny), p('.', Y_id, P),
    maplist({Y_id}/[A-L, w(A, L, 'ADV', Y_id, advmod, [])]>>true, Plus, Ms),
    D_id > 0,
    append([[D1, Nx, E], Ms, [D2, Ny, P]], Ws), jetons(Ws, Ts).

lectures(Langue, Ts, Ls) :- sens_par_texte(Langue, Ts, sensde, pere, Ls).

une(Langue, Ts, Construction, Forme, W, Y, Issue) :-
    lectures(Langue, Ts, Ls),
    assertion(length(Ls, 1)),
    Ls = [lecture(Construction, Forme, x(_, _, W), y(_, _, Y), _, Issue)].

:- begin_tests(constructions).

test(app_virgule_fr) :-          % « Le saint tient un serpent, un animal venimeux. »
    jetons([w('Le', le, 'DET', 2, det, []), w(saint, saint, 'NOUN', 3, nsubj, []), w(tient, tenir, 'VERB', 0, root, []),
            w(un, un, 'DET', 5, det, ['Definite'='Ind', 'PronType'='Art']), w(serpent, serpent, 'NOUN', 3, obj, []),
            w(',', ',', 'PUNCT', 8, punct, []), w(un, un, 'DET', 8, det, ['Definite'='Ind', 'PronType'='Art']),
            w(animal, animal, 'NOUN', 5, appos, []), w(venimeux, venimeux, 'ADJ', 8, amod, []), w('.', '.', 'PUNCT', 3, punct, [])], Ts),
    une(fr, Ts, Construction, Forme, W, Y, Issue),
    assertion(Construction-Forme-W-Y == r_app-virgule-serpent-animal),
    assertion(Issue == retenu(101)),
    lectures(fr, Ts, Ls), hypotheses_sens_texte(Ls, Hs),
    assertion(Hs == [sens_retenu_par_texte(e_1_5, serpent, 101, animal, r_app)]).

test(app_virgule_en) :-          % « The saint holds a serpent, a venomous animal. »
    jetons([w('The', the, 'DET', 2, det, []), w(saint, saint, 'NOUN', 3, nsubj, []), w(holds, hold, 'VERB', 0, root, []),
            w(a, a, 'DET', 5, det, []), w(serpent, serpent, 'NOUN', 3, obj, []), w(',', ',', 'PUNCT', 5, punct, []),
            w(a, a, 'DET', 9, det, ['Definite'='Ind', 'PronType'='Art']), w(venomous, venomous, 'ADJ', 9, amod, []),
            w(animal, animal, 'NOUN', 5, appos, []), w('.', '.', 'PUNCT', 3, punct, [])], Ts),
    une(en, Ts, r_app, virgule, serpent, animal, Issue),
    assertion(Issue == retenu(101)).

test(app_parentheses) :-         % « Un lion (un fauve) est couché. »
    jetons([w('Un', un, 'DET', 2, det, []), w(lion, lion, 'NOUN', 8, 'nsubj:pass', []), w('(', '(', 'PUNCT', 5, punct, []),
            w(un, un, 'DET', 5, det, ['Definite'='Ind', 'PronType'='Art']), w(fauve, fauve, 'NOUN', 2, appos, []),
            w(')', ')', 'PUNCT', 5, punct, []), w(est, 'être', 'AUX', 8, 'aux:pass', []), w('couché', coucher, 'VERB', 0, root, [])], Ts),
    une(fr, Ts, r_app, parentheses, lion, fauve, Issue),
    assertion(Issue == retenu(111)).

test(app_le_y_x) :-              % « On voit le peintre Rembrandt. » : Y est la tête
    jetons([w('On', on, 'PRON', 2, nsubj, []), w(voit, voir, 'VERB', 0, root, []),
            w(le, le, 'DET', 4, det, ['Definite'='Def', 'PronType'='Art']), w(peintre, peintre, 'NOUN', 2, obj, []),
            w('Rembrandt', 'Rembrandt', 'PROPN', 4, appos, [])], Ts),
    une(fr, Ts, r_app, le_y_x, W, Y, Issue),
    assertion(W-Y == 'Rembrandt'-peintre),
    assertion(Issue == retenu(131)).

test(app_le_y_x_epithete_et_nmod) :-   % « le peintre flamand Rubens » rattaché en nmod sans préposition
    jetons([w('Le', le, 'DET', 2, det, ['Definite'='Def', 'PronType'='Art']), w(peintre, peintre, 'NOUN', 5, nsubj, []),
            w(flamand, flamand, 'ADJ', 2, amod, []), w('Rubens', 'Rubens', 'PROPN', 2, nmod, []),
            w(travaille, travailler, 'VERB', 0, root, [])], Ts),
    une(fr, Ts, r_app, le_y_x, 'Rubens', peintre, Issue),
    assertion(Issue == retenu(133)).

test(cop_un) :-                  % « La figure est un roi. »
    copule_fr(figure, roi, [], Ts),
    une(fr, Ts, r_cop, copule, figure, roi, Issue),
    assertion(Issue == retenu(141)),
    lectures(fr, Ts, Ls), hypotheses_sens_texte(Ls, Hs),
    assertion(Hs == [sens_retenu_par_texte(e_1_2, figure, 141, roi, r_cop)]).

test(cop_le_en) :-               % « The figure is the king. »
    jetons([w('The', the, 'DET', 2, det, []), w(figure, figure, 'NOUN', 5, nsubj, []), w(is, be, 'AUX', 5, cop, []),
            w(the, the, 'DET', 5, det, ['Definite'='Def', 'PronType'='Art']), w(king, king, 'NOUN', 0, root, [])], Ts),
    une(en, Ts, r_cop, copule, figure, king, Issue),
    assertion(Issue == retenu(141)).

test(x_monosemique_aucune_lecture, [fail]) :-     % « Le saint est un roi. » : « saint » n'a qu'un sens
    copule_fr(saint, roi, [], Ts),
    lectures(fr, Ts, [_|_]).

test(complement_prepositionnel_pas_de_candidat) :-   % « La figure est dans le jardin. » ; « la figure du roi »
    jetons([w('La', le, 'DET', 2, det, []), w(figure, figure, 'NOUN', 6, nsubj, []), w(est, 'être', 'AUX', 6, cop, []),
            w(dans, dans, 'ADP', 6, case, []), w(le, le, 'DET', 6, det, []), w(jardin, jardin, 'NOUN', 0, root, [])], Ts),
    candidats(fr, Ts, Cs1),
    jetons([w('La', le, 'DET', 2, det, []), w(figure, figure, 'NOUN', 0, root, []), w(de, de, 'ADP', 5, case, []),
            w(le, le, 'DET', 5, det, []), w(roi, roi, 'NOUN', 2, nmod, [])], Ts2),
    candidats(fr, Ts2, Cs2),
    assertion(Cs1-Cs2 == []-[]).

test(genitif_des_pas_de_candidat) :-      % « le début des hostilités » : « des » = « de » + « les »
    jetons([w(le, le, 'DET', 2, det, ['Definite'='Def', 'PronType'='Art']), w('début', 'début', 'NOUN', 0, root, []),
            contracte(de, de, 'ADP', 5, case, []), contracte(les, le, 'DET', 5, det, ['Definite'='Def', 'Number'='Plur']),
            w('hostilités', 'hostilité', 'NOUN', 2, nmod, ['Number'='Plur'])], Ts),
    candidats(fr, Ts, Cs),
    assertion(Cs == []).

test(apposition_des_apres_virgule_candidate) :-   % « Les bêtes, des lions » : candidat, abstention (pluriel)
    jetons([w('Les', le, 'DET', 2, det, []), w('bêtes', 'bête', 'NOUN', 0, root, ['Number'='Plur']), w(',', ',', 'PUNCT', 6, punct, []),
            contracte(de, de, 'ADP', 6, case, []), contracte(les, le, 'DET', 6, det, ['Definite'='Def', 'Number'='Plur']),
            w(lions, lion, 'NOUN', 2, appos, ['Number'='Plur'])], Ts),
    candidats(fr, Ts, Cs),
    assertion(Cs = [cand(r_app, virgule, x(1, 2, 'bête'), y(1, 6, lion), [rattachement])]).

test(forme_hors_specification_non_lue) :-   % « Mars, god of war » : sans article, comptée à part seulement
    jetons([w('Mars', 'Mars', 'PROPN', 0, root, []), w(',', ',', 'PUNCT', 3, punct, []), w(god, god, 'NOUN', 1, appos, []),
            w(of, of, 'ADP', 5, case, []), w(war, war, 'NOUN', 3, nmod, [])], Ts),
    lectures(en, Ts, Ls),
    assertion(Ls == []),
    candidats(en, Ts, Cs),
    assertion(Cs = [cand(r_app, autre(virgule), x(1, 1, 'Mars'), y(1, 3, god), [])]),
    Cs = [C],
    lecture_de_candidat(C, en, sensde, pere, L),
    assertion(L = lecture(r_app, autre(virgule), _, _, [310], retenu(310))).

test(nmod_possessif_pas_de_candidat) :-
    jetons([w(figure, figure, 'NOUN', 0, root, []), w(king, king, 'NOUN', 1, 'nmod:poss', [])], Ts),
    candidats(en, Ts, Cs),
    assertion(Cs == []).

test(sens_ouvert_et_wn30) :-
    noeud_de_sens(ouvert('wn30:00000141-n'), N1, S1),
    noeud_de_sens(101, N2, S2),
    noeud_de_sens('aat:300375726', N3, S3),
    assertion([N1-S1, N2-S2, N3-S3] == [100000141-ouvert, 101-concept, 'aat:300375726'-concept]).

test(marqueurs_declares_fr_et_en) :-
    forall(member(L-Cas, [fr-negation, fr-modalite_rapport, fr-comparaison, en-negation, en-modalite_rapport, en-comparaison]),
           assertion(\+ \+ marqueur(L, Cas, _, _))),
    findall(N, locution_de_comparaison(_, _, N), Ns), length(Ns, K),
    assertion(K =:= 8).

:- end_tests(constructions).

:- begin_tests(abstentions).

% 1. négation
test(negation_cop_fr) :-         % « La femme n'est pas une reine. »
    copule_fr(femme, reine, ['n\''-ne, pas-pas], Ts),
    une(fr, Ts, r_cop, copule, femme, reine, I),
    assertion(I == abstention(negation, [negation])).

test(negation_apposition) :-     % « Un lion, pas un fauve, dort. »
    jetons([w('Un', un, 'DET', 2, det, []), w(lion, lion, 'NOUN', 8, nsubj, []), w(',', ',', 'PUNCT', 6, punct, []),
            w(pas, pas, 'ADV', 6, advmod, []), w(un, un, 'DET', 6, det, ['Definite'='Ind', 'PronType'='Art']),
            w(fauve, fauve, 'NOUN', 2, appos, []), w(',', ',', 'PUNCT', 6, punct, []), w(dort, dormir, 'VERB', 0, root, [])], Ts),
    une(fr, Ts, r_app, virgule, lion, fauve, I),
    assertion(I == abstention(negation, [negation])).

test(negation_sans) :-           % « La figure sans roi » (nmod avec « sans ») : compté, jamais lu « le Y X »
    jetons([w('La', le, 'DET', 2, det, ['Definite'='Def', 'PronType'='Art']), w(figure, figure, 'NOUN', 0, root, []),
            w(sans, sans, 'ADP', 4, case, []), w(roi, roi, 'NOUN', 2, nmod, [])], Ts),
    une(fr, Ts, r_app, marque, figure, roi, I),
    assertion(I = abstention(negation, _)).

test(ne_que_ne_nie_pas) :-       % « La femme n'est qu'une reine. » : restriction
    copule_fr(femme, reine, ['n\''-ne, 'qu\''-que], Ts),
    une(fr, Ts, r_cop, copule, femme, reine, I),
    assertion(I == retenu(151)).

test(negation_en) :-             % « The woman isn't a queen. »
    jetons([w('The', the, 'DET', 2, det, []), w(woman, woman, 'NOUN', 6, nsubj, []), w(is, be, 'AUX', 6, cop, []),
            w('n\'t', not, 'PART', 6, advmod, []), w(a, a, 'DET', 6, det, []), w(queen, queen, 'NOUN', 0, root, [])], Ts),
    une(en, Ts, r_cop, copule, woman, queen, I),
    assertion(I == abstention(negation, [negation])).

% 2. modalité ou rapport
test(modalite_adverbe) :-        % « La figure est peut-être un roi. »
    copule_fr(figure, roi, ['peut-être'-'peut-être'], Ts),
    une(fr, Ts, r_cop, copule, figure, roi, I),
    assertion(I == abstention(modalite_rapport, [modalite_rapport])).

test(modalite_sans_doute_n_est_pas_une_negation) :-
    jetons([w('La', le, 'DET', 2, det, []), w(figure, figure, 'NOUN', 7, nsubj, []), w(est, 'être', 'AUX', 7, cop, []),
            w(sans, sans, 'ADP', 7, advmod, []), w(doute, doute, 'NOUN', 4, fixed, []), w(un, un, 'DET', 7, det, []),
            w(roi, roi, 'NOUN', 0, root, [])], Ts),
    une(fr, Ts, r_cop, copule, figure, roi, I),
    assertion(I == abstention(modalite_rapport, [modalite_rapport])).

test(modalite_auxiliaire_et_conditionnel) :-   % « The woman may be a queen. » ; « La femme serait une reine. »
    jetons([w('The', the, 'DET', 2, det, []), w(woman, woman, 'NOUN', 6, nsubj, []), w(may, may, 'AUX', 6, aux, []),
            w(be, be, 'AUX', 6, cop, []), w(a, a, 'DET', 6, det, []), w(queen, queen, 'NOUN', 0, root, [])], Ts),
    une(en, Ts, r_cop, copule, woman, queen, I),
    assertion(I == abstention(modalite_rapport, [modalite_rapport])),
    jetons([w('La', le, 'DET', 2, det, []), w(femme, femme, 'NOUN', 5, nsubj, []),
            w(serait, 'être', 'AUX', 5, cop, ['Mood'='Cnd']), w(une, un, 'DET', 5, det, []), w(reine, reine, 'NOUN', 0, root, [])], Ts2),
    une(fr, Ts2, r_cop, copule, femme, reine, I2),
    assertion(I2 == abstention(modalite_rapport, [modalite_rapport])).

test(modalite_semble_etre) :-    % « La figure semble être un roi. »
    jetons([w('La', le, 'DET', 2, det, []), w(figure, figure, 'NOUN', 3, nsubj, []), w(semble, sembler, 'VERB', 0, root, []),
            w('être', 'être', 'AUX', 6, cop, []), w(un, un, 'DET', 6, det, []), w(roi, roi, 'NOUN', 3, xcomp, [])], Ts),
    une(fr, Ts, r_cop, copule, figure, roi, I),
    assertion(I == abstention(modalite_rapport, [modalite_rapport])).

test(modalite_said_to_be) :-     % « The figure is said to be a king. »
    jetons([w('The', the, 'DET', 2, det, []), w(figure, figure, 'NOUN', 4, 'nsubj:pass', []), w(is, be, 'AUX', 4, 'aux:pass', []),
            w(said, say, 'VERB', 0, root, []), w(to, to, 'PART', 8, mark, []), w(be, be, 'AUX', 8, cop, []),
            w(a, a, 'DET', 8, det, []), w(king, king, 'NOUN', 4, xcomp, [])], Ts),
    une(en, Ts, r_cop, copule, figure, king, I),
    assertion(I == abstention(modalite_rapport, [modalite_rapport])).

test(modalite_selon_et_according_to) :-   % « Selon la légende, le monstre est un dragon. »
    jetons([w('Selon', selon, 'ADP', 3, case, []), w(la, le, 'DET', 3, det, []), w('légende', 'légende', 'NOUN', 9, 'obl:mod', []),
            w(',', ',', 'PUNCT', 3, punct, []), w(le, le, 'DET', 6, det, []), w(monstre, monstre, 'NOUN', 9, nsubj, []),
            w(est, 'être', 'AUX', 9, cop, []), w(un, un, 'DET', 9, det, []), w(dragon, dragon, 'NOUN', 0, root, [])], Ts),
    une(fr, Ts, r_cop, copule, monstre, dragon, I),
    assertion(I == abstention(modalite_rapport, [modalite_rapport])),
    jetons([w('According', accord, 'VERB', 4, case, []), w(to, to, 'ADP', 4, case, []), w(the, the, 'DET', 4, det, []),
            w(legend, legend, 'NOUN', 10, obl, []), w(',', ',', 'PUNCT', 10, punct, []), w(the, the, 'DET', 7, det, []),
            w(monster, monster, 'NOUN', 10, nsubj, []), w(is, be, 'AUX', 10, cop, []), w(a, a, 'DET', 10, det, []),
            w(dragon, dragon, 'NOUN', 0, root, [])], Ts2),
    une(en, Ts2, r_cop, copule, monster, dragon, I2),
    assertion(I2 == abstention(modalite_rapport, [modalite_rapport])).

test(modalite_verbe_gouverneur) :-   % « On dit que la bête est un dragon. »
    jetons([w('On', on, 'PRON', 2, nsubj, []), w(dit, dire, 'VERB', 0, root, []), w(que, que, 'SCONJ', 8, mark, []),
            w(la, le, 'DET', 5, det, []), w('bête', 'bête', 'NOUN', 8, nsubj, []), w(est, 'être', 'AUX', 8, cop, []),
            w(un, un, 'DET', 8, det, []), w(dragon, dragon, 'NOUN', 2, ccomp, [])], Ts),
    une(fr, Ts, r_cop, copule, 'bête', dragon, I),
    assertion(I == abstention(modalite_rapport, [modalite_rapport])).

% 3. comparaison
test(comparaison_comme_et_like) :-    % « La femme, comme une reine, est assise. » ; « like a queen »
    jetons([w('La', le, 'DET', 2, det, []), w(femme, femme, 'NOUN', 9, 'nsubj:pass', []), w(',', ',', 'PUNCT', 6, punct, []),
            w(comme, comme, 'ADP', 6, case, []), w(une, un, 'DET', 6, det, ['Definite'='Ind', 'PronType'='Art']),
            w(reine, reine, 'NOUN', 2, nmod, []), w(',', ',', 'PUNCT', 2, punct, []), w(est, 'être', 'AUX', 9, 'aux:pass', []),
            w(assise, asseoir, 'VERB', 0, root, [])], Ts),
    une(fr, Ts, r_app, marque, femme, reine, I),
    assertion(I == abstention(comparaison, [comparaison])),
    jetons([w('The', the, 'DET', 2, det, []), w(woman, woman, 'NOUN', 9, 'nsubj:pass', []), w(',', ',', 'PUNCT', 2, punct, []),
            w(like, like, 'ADP', 6, case, []), w(a, a, 'DET', 6, det, []), w(queen, queen, 'NOUN', 2, nmod, []),
            w(',', ',', 'PUNCT', 9, punct, []), w(is, be, 'AUX', 9, 'aux:pass', []), w(seated, seat, 'VERB', 0, root, [])], Ts2),
    une(en, Ts2, r_app, marque, woman, queen, I2),
    assertion(I2 == abstention(comparaison, [comparaison])).

test(comparaison_telle) :-       % « La femme, telle une reine, est assise. »
    jetons([w('La', le, 'DET', 2, det, []), w(femme, femme, 'NOUN', 9, 'nsubj:pass', []), w(',', ',', 'PUNCT', 6, punct, []),
            w(telle, tel, 'ADJ', 6, amod, []), w(une, un, 'DET', 6, det, []), w(reine, reine, 'NOUN', 2, appos, []),
            w(',', ',', 'PUNCT', 2, punct, []), w(est, 'être', 'AUX', 9, 'aux:pass', []), w(assise, asseoir, 'VERB', 0, root, [])], Ts),
    une(fr, Ts, r_app, marque, femme, reine, I),
    assertion(I == abstention(comparaison, [comparaison])).

test(comparaison_en_y) :-        % « La colombe est en or. »
    jetons([w('La', le, 'DET', 2, det, []), w(colombe, colombe, 'NOUN', 5, nsubj, []), w(est, 'être', 'AUX', 5, cop, []),
            w(en, en, 'ADP', 5, case, []), w(or, or, 'NOUN', 0, root, [])], Ts),
    une(fr, Ts, r_cop, copule, colombe, or, I),
    assertion(I == abstention(comparaison, [comparaison])).

test(comparaison_en_forme_de) :-      % « Un vase en forme de lion. » ; « The vase is in the form of a lion. »
    jetons([w('Un', un, 'DET', 2, det, []), w(vase, vase, 'NOUN', 0, root, []), w(en, en, 'ADP', 4, case, []),
            w(forme, forme, 'NOUN', 2, nmod, []), w(de, de, 'ADP', 6, case, []), w(lion, lion, 'NOUN', 4, nmod, [])], Ts),
    une(fr, Ts, r_app, marque, vase, lion, I),
    assertion(I = abstention(comparaison, [comparaison|_])),
    jetons([w('The', the, 'DET', 2, det, []), w(vase, vase, 'NOUN', 6, nsubj, []), w(is, be, 'AUX', 6, cop, []),
            w(in, in, 'ADP', 6, case, []), w(the, the, 'DET', 6, det, []), w(form, form, 'NOUN', 0, root, []),
            w(of, of, 'ADP', 9, case, []), w(a, a, 'DET', 9, det, []), w(lion, lion, 'NOUN', 6, nmod, [])], Ts2),
    une(en, Ts2, r_cop, copule, vase, lion, I2),
    assertion(I2 = abstention(comparaison, [comparaison|_])).

% 4. Y sans sens, ou tous les sens de Y ouverts
test(y_sans_sens) :-
    copule_fr(figure, zzz, [], Ts),
    une(fr, Ts, r_cop, copule, figure, zzz, I),
    assertion(I == abstention(y_sans_sens, [y_sans_sens])).

test(y_bottom_seul) :-           % « objet » : un seul sens, ouvert ; il garderait 141
    copule_fr(figure, objet, [], Ts),
    lectures(fr, Ts, [lecture(_, _, _, _, G, I)]),
    assertion(G == [141]),
    assertion(I == abstention(y_bottom_seul, [y_bottom_seul])).

% 5. plusieurs sens gardés
test(plusieurs_sens) :-          % « La figure est une chose. »
    copule_fr(figure, chose, [], Ts),
    lectures(fr, Ts, [lecture(_, _, _, _, G, I)]),
    assertion(G == [141, 142]),
    assertion(I == abstention(plusieurs_sens, [plusieurs_sens])).

% 6. aucun sens gardé
test(aucun_sens) :-
    copule_fr(figure, cheval, [], Ts),
    une(fr, Ts, r_cop, copule, figure, cheval, I),
    assertion(I == abstention(aucun_sens, [aucun_sens])).

% 7. rattachement incertain
test(rattachement_coordination) :-   % « La figure et le serpent sont … » : sujet coordonné
    jetons([w('La', le, 'DET', 2, det, []), w(figure, figure, 'NOUN', 8, nsubj, []), w(et, et, 'CCONJ', 5, cc, []),
            w(le, le, 'DET', 5, det, []), w(serpent, serpent, 'NOUN', 2, conj, []), w(est, 'être', 'AUX', 8, cop, []),
            w(un, un, 'DET', 8, det, []), w(roi, roi, 'NOUN', 0, root, [])], Ts),
    une(fr, Ts, r_cop, copule, figure, roi, I),
    assertion(I == abstention(rattachement, [rattachement])).

test(rattachement_pluriel) :-    % « Les soldats sont des Romains. » : « des » découpé « de » + « les »
    jetons([w('Les', le, 'DET', 2, det, ['Number'='Plur']), w(soldats, soldat, 'NOUN', 6, nsubj, ['Number'='Plur']),
            w(sont, 'être', 'AUX', 6, cop, []), contracte(de, de, 'ADP', 6, case, []),
            contracte(les, le, 'DET', 6, det, ['Definite'='Def', 'Number'='Plur', 'PronType'='Art']),
            w('Romains', 'Romains', 'PROPN', 0, root, [])], Ts),
    une(fr, Ts, r_cop, copule, soldat, 'Romains', I),
    assertion(I == abstention(rattachement, [rattachement])).

test(rattachement_plusieurs_tetes) :-   % « Le chien du roi, un lévrier, dort. »
    jetons([w('Le', le, 'DET', 2, det, []), w(chien, chien, 'NOUN', 10, nsubj, []), w(de, de, 'ADP', 5, case, []),
            w(le, le, 'DET', 5, det, []), w(roi, roi, 'NOUN', 2, nmod, []), w(',', ',', 'PUNCT', 8, punct, []),
            w(un, un, 'DET', 8, det, ['Definite'='Ind', 'PronType'='Art']), w('lévrier', 'lévrier', 'NOUN', 2, appos, []),
            w(',', ',', 'PUNCT', 8, punct, []), w(dort, dormir, 'VERB', 0, root, [])], Ts),
    une(fr, Ts, r_app, virgule, chien, 'lévrier', I),
    assertion(I == abstention(rattachement, [rattachement])).

test(nom_en_plusieurs_mots_n_est_pas_deux_tetes) :-   % « Le lion Aslan, un fauve » : flat ne compte pas
    jetons([w('Le', le, 'DET', 2, det, []), w(lion, lion, 'NOUN', 0, root, []), w('Aslan', 'Aslan', 'PROPN', 2, 'flat:name', []),
            w(',', ',', 'PUNCT', 6, punct, []), w(un, un, 'DET', 6, det, ['Definite'='Ind', 'PronType'='Art']),
            w(fauve, fauve, 'NOUN', 2, appos, [])], Ts),
    une(fr, Ts, r_app, virgule, lion, fauve, I),
    assertion(I == retenu(111)).

test(ordre_des_cas) :-           % « La figure n'est peut-être pas une chose. » : tous les cas, dans l'ordre du § 3
    copule_fr(figure, chose, [pas-pas, 'peut-être'-'peut-être'], Ts),
    une(fr, Ts, r_cop, copule, figure, chose, I),
    assertion(I == abstention(negation, [negation, modalite_rapport, plusieurs_sens])).

:- end_tests(abstentions).
