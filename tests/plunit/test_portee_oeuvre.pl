/*  La portée, partie III : l'œuvre ou la figure, sur les ASSERTIONS (portee, polarite, modalite, coref).
    docs/PORTEE_NEGATION_MODALITE.md 0.7, § « Mise en œuvre de I et III » et « Décisions de l'implémentation », option de
    sûreté OEDIPAMAAS_SURETE=oeuvre_sujet. Tests écrits d'après la spécification seule, avant et sans l'implémentation.

    Le K est minuscule (aide_portee:preparer_mini_k/1, comme test_figuration.pl) : la classe support_ou_representation
    et les sens noun.person sont injectés, pour que ces tests tournent sans base. Les mêmes phrases sont rejouées sur le
    vrai WordNet et le vrai WOLF par test_portee_oeuvre_base.pl. Arbres réels d'UDPipe (donnees_portee/arbres.pl), plus
    quelques contre-exemples analysés à la main (noms inventés).  */
:- use_module(aide_portee).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- encoding(utf8).

% retire(Id, MotDuSujet) : III s'applique ; le sujet (et son nom, ses propriétés non niées) passe de represente à non_ancre
retire(autre_en, painting).      retire(autre_fr, tableau).
retire(nodep_en, painting).      retire(nodepfr, tableau).
retire(anylion_en, painting).    retire(partitif_fr, tableau).
retire(droite_fr, tableau).      retire(droite2_en, painting).
retire(droite3_en, painting).    retire(droite4_en, painting).
retire(vieux_en, painting).      retire(vieux_fr, tableau).
retire(mur_en, painting).        retire(mur_fr, tableau).
retire(gravure_fr, gravure).     retire(engr_en, engraving).
retire(figure_fr, figure).                           % perte déclarée : « figure » sans sens de personne en français
retire(plan3_fr, tableau).       retire(plan4_fr, tableau).
% 0.7 : « III ne tient plus compte du destinataire ». Compléments de lieu, en obl:mod ou obl:arg d'UDPipe, ou nmod
retire(gau1_fr, tableau).        retire(gau2_fr, tableau).        retire(gau3_fr, tableau).
retire(gau4_fr, tableau).        retire(gau5_fr, gravure).        retire(arr1_fr, tableau).
retire(arr2_fr, tableau).        retire(arr3_fr, tableau).        retire(arr4_fr, tableau).
retire(arr5_fr, gravure).        retire(dro1_fr, tableau).        retire(dro2_fr, tableau).
retire(dro3_fr, tableau).        retire(pla5_fr, tableau).
% 0.7 : et les destinataires eux-mêmes, iobj ou obl:arg introduit par « à »
retire(dest_en, painting).       retire(dest_her_en, painting).   retire(dest3_fr, tableau).
retire(dest_lui_fr, tableau).    retire(dest_femme_fr, gravure).

% identique(Id) : III ne s'applique pas ; la sortie est celle sans option
identique(figure_en).            % sens noun.person de « figure »
identique(model_en).             % sens noun.person de « model »
identique(nom_en).               % sujet hors de la classe
identique(passif_en).            % nsubj:pass, pas d'objet
identique(sansobj_en).           % pas d'objet
identique(femme_dest_fr).        identique(woman_dest_en).    % destinataire, sujet hors de la classe
identique(seul_dro_fr).          identique(seul_roi_fr).      % un complément mais aucun objet : III ne s'applique pas
identique(aucun_en).             identique(aucun_fr).         % sujet nié : aucune assertion niée réécrite
identique(femmep_fr).            identique(femmep_en).        % le sujet n'est pas une œuvre : lecture actuelle
identique(rel_fr).               identique(rel_en).           % sujet relatif : hors de III
identique(part_fr).              identique(part_en).          % participe : hors de III
identique(mini_fr).              identique(work_en).
identique(affiche_fr).           identique(estampe_fr).

sujet(Id, Mot, Fs, S) :- entites_du_mot(Fs, Id, Mot, Es), member(S, Es).

% le dernier mot du contenu montré, pour vérifier qu'il garde son appui
contenu(nodep_en, lion).     contenu(nodepfr, lion).
contenu(autre_en, painting-2).  contenu(autre_fr, tableau-2).
contenu(droite_fr, lion).    contenu(droite2_en, lion).  contenu(droite3_en, lion).  contenu(droite4_en, lion).
contenu(vieux_en, lion).     contenu(vieux_fr, lion).    contenu(mur_en, ship).      contenu(mur_fr, navire).
contenu(gravure_fr, navire). contenu(engr_en, ship).     contenu(figure_fr, livre).
contenu(plan3_fr, lion).     contenu(plan4_fr, lion).
contenu(gau1_fr, lion).      contenu(gau2_fr, lion).     contenu(gau3_fr, lion).     contenu(gau4_fr, lion).
contenu(gau5_fr, navire).    contenu(arr1_fr, lion).     contenu(arr2_fr, navire).   contenu(arr3_fr, navire).
contenu(arr4_fr, lion).      contenu(arr5_fr, navire).   contenu(dro1_fr, navire).   contenu(dro2_fr, lion).
contenu(dro3_fr, lion).      contenu(pla5_fr, navire).
contenu(dest_en, book).      contenu(dest_her_en, ship). contenu(dest3_fr, lion).    contenu(dest_lui_fr, lion).
contenu(dest_femme_fr, navire).

en_mini_k(But) :- setup_call_cleanup(preparer_mini_k(A), call(But), restaurer_mini_k(A)).

:- dynamic k_avant/1.
installer :- preparer_mini_k(A), assertz(k_avant(A)).
ranger :- retract(k_avant(A)), restaurer_mini_k(A).

:- begin_tests(portee_oeuvre_retire, [setup(installer), cleanup(ranger)]).

test(sujet_non_ancre, [forall(retire(Id, Mot))]) :-
    lire(oeuvre, Id, Fs),
    forall(sujet(Id, Mot, Fs, S),
           ( qualif(Fs, S, q(Pol, Mod, Por)),
             assertion(Id-Pol-Mod-Por == Id-pos-affirme-non_ancre),
             noms_de(Fs, S, Ns), proprietes_de(Fs, S, Qs), append(Ns, Qs, As),
             forall(( member(A, As), qualif(Fs, A, q(pos, _, PA)) ), assertion(Id-A-PA == Id-A-non_ancre)) )).
% elle n'écrit jamais « oeuvre » : le genre ne vient que de la lecture de base
test(jamais_oeuvre, [forall(retire(Id, _))]) :-
    lire(sans, Id, F0), lire(oeuvre, Id, Fs),
    forall(member(portee(A, oeuvre), Fs), assertion(Id-A-memberchk(portee(A, oeuvre), F0) == Id-A-true)).
% le contenu montré garde son appui ; l'objet nié reste nié (N1), jamais requalifié
test(contenu_garde, [forall(contenu(Id, Mot))]) :-
    lire(sans, Id, F0), lire(oeuvre, Id, Fs),
    forall(sujet(Id, Mot, Fs, O),
           ( qualif(F0, O, Q0), qualif(Fs, O, Q), assertion(Id-Q == Id-Q0) )).
% seul le sujet change : toute autre entité et tout événement gardent leurs qualificatifs (hors partitif nié)
test(rien_d_autre, [forall((retire(Id, Mot), Id \== partitif_fr))]) :-
    lire(sans, Id, F0), lire(oeuvre, Id, Fs),
    entites_du_mot(F0, Id, Mot, Ss),
    findall(X, ( member(S, Ss), ( X = S ; noms_de(F0, S, N), member(X, N) ; proprietes_de(F0, S, P), member(X, P) ) ), Xs),
    forall(( member(polarite(A, _), F0), \+ memberchk(A, Xs) ),
           ( qualif(F0, A, Q0), qualif(Fs, A, Q), assertion(Id-A-Q == Id-A-Q0) )).

% « depicts another painting » : aucun coref entre le sujet et l'objet
test(pas_de_coref_entre_les_deux, [forall(member(Id-M, [autre_en-painting, autre_fr-tableau]))]) :-
    lire(oeuvre, Id, Fs), entites_du_mot(Fs, Id, M-1, A), entites_du_mot(Fs, Id, M-2, B),
    forall(( member(X, A), member(Y, B) ), assertion(\+ lies(Fs, X, Y))),
    forall(member(Y, B), assertion(figuree(Fs, Y))).

% « dans tous les genres, après l'ancrage »
test(en_notice_aussi, [forall(member(Id-M, [autre_en-painting, autre_fr-tableau, gravure_fr-gravure]))]) :-
    cas_de_portee(Id, La, T, Ps),
    options_de_nom(oeuvre, Os), lire_analyse(Os, La, notice-requis, T, Ps, Fs),
    entites_du_mot(Fs, Id, M-1, Ss),
    forall(member(S, Ss), ( qualif(Fs, S, q(_, _, Por)), assertion(Id-Por \== represente) )).

% la lecture actuelle : sans l'option le sujet est figuré (le défaut de l'audit)
test(sans_option_sujet_figure_lecture_actuelle,
     [forall((retire(Id, Mot), Id \== partitif_fr))]) :-
    lire(sans, Id, Fs), forall(sujet(Id, Mot, Fs, S), assertion(figuree(Fs, S))).

:- end_tests(portee_oeuvre_retire).

:- begin_tests(portee_oeuvre_partitif, [setup(installer), cleanup(ranger)]).

% sous l'option : l'obl:arg « de lion » est l'objet nié, le sujet n'est ni nié ni appuyant. 0.6 : « le test du partitif
% s'écrit sur ce qui se voit : le tableau n'est pas nié, et 48C514 est absent » (ce dernier : test_portee_codes.pl)
test(tableau_ni_nie_ni_appuyant) :-
    lire(oeuvre, partitif_fr, Fs), entites_du_mot(Fs, partitif_fr, tableau, [T]), entites_du_mot(Fs, partitif_fr, lion, [L]),
    qualif(Fs, T, q(Pol, _, Por)), assertion(Pol == pos), assertion(Por == non_ancre),
    qualif(Fs, L, q(PolL, _, _)), assertion(PolL == neg).
% sinon, la lecture actuelle reste : aucun sujet ne passe d'une assertion niée à un appui positif
test(sujet_hors_classe_reste_lecture_actuelle) :-
    lire(sans, femmep_fr, F0), lire(oeuvre, femmep_fr, Fs),
    entites_du_mot(F0, femmep_fr, femme, [F]), qualif(F0, F, q(neg, _, _)),
    qualif(F0, F, Q0), qualif(Fs, F, Q), assertion(Q == Q0).
% la lecture actuelle : sans l'option, le partitif nie le tableau
test(sans_option_partitif_nie_le_sujet_lecture_actuelle) :-
    lire(sans, partitif_fr, Fs), entites_du_mot(Fs, partitif_fr, tableau, [T]),
    qualif(Fs, T, q(neg, _, _)).

:- end_tests(portee_oeuvre_partitif).

:- begin_tests(portee_oeuvre_identique, [setup(installer), cleanup(ranger)]).

test(sorties_identiques, [forall(identique(Id))]) :-
    lire(sans, Id, F0), lire(oeuvre, Id, Fs),
    subtract(F0, Fs, Moins), subtract(Fs, F0, Plus), assertion(Id-Moins-Plus == Id-[]-[]).

% nom propre sujet (personne nommée) dont la tête a un sens de la classe : la lecture ne change pas
test(personne_nommee_identique) :-
    T = "Mr Frame shows a lantern.",
    phrase_main([ w('Mr', 'Mr', 'PROPN', [], 3, nsubj), w('Frame', 'Frame', 'PROPN', [], 1, flat),
                  w(shows, show, 'VERB', [], 0, root), w(a, a, 'DET', ['Definite'='Ind'], 5, det),
                  w(lantern, lantern, 'NOUN', [], 3, obj) ], T, 0, _, P),
    lire_analyse([], en, description-par_construction, T, [P], F0),
    lire_analyse([oeuvre_sujet], en, description-par_construction, T, [P], Fs),
    assertion(Fs == F0).

% 0.7 : « III ne tient plus compte du destinataire ». Analyses à la main, pour fixer la relation :
% dest_main(Nom, Langue, Texte, Mots, MotDuSujet, AttenduSurLeSujet)
dest_main(arg_a_la_femme, fr, "Le tableau montre un lion à la femme.",
    [ w('Le', le, 'DET', [], 2, det), w(tableau, tableau, 'NOUN', [], 3, nsubj), w(montre, montrer, 'VERB', [], 0, root),
      w(un, un, 'DET', [], 5, det), w(lion, lion, 'NOUN', [], 3, obj), w('à', 'à', 'ADP', [], 8, case),
      w(la, le, 'DET', [], 8, det), w(femme, femme, 'NOUN', [], 3, 'obl:arg') ], tableau, applique).
dest_main(arg_to_a_woman, en, "The painting shows a book to a woman.",
    [ w('The', the, 'DET', [], 2, det), w(painting, painting, 'NOUN', [], 3, nsubj), w(shows, show, 'VERB', [], 0, root),
      w(a, a, 'DET', [], 5, det), w(book, book, 'NOUN', [], 3, obj), w(to, to, 'ADP', [], 8, case),
      w(a, a, 'DET', [], 8, det), w(woman, woman, 'NOUN', [], 3, 'obl:arg') ], painting, applique).
dest_main(iobj_fr, fr, "Le tableau lui montre un lion.",
    [ w('Le', le, 'DET', [], 2, det), w(tableau, tableau, 'NOUN', [], 4, nsubj), w(lui, lui, 'PRON', [], 4, iobj),
      w(montre, montrer, 'VERB', [], 0, root), w(un, un, 'DET', [], 6, det), w(lion, lion, 'NOUN', [], 4, obj) ],
    tableau, applique).
% négatifs : le sujet n'est pas une œuvre ; le destinataire n'y change rien
dest_main(femme_arg, fr, "La femme montre un lion à la femme.",
    [ w('La', le, 'DET', [], 2, det), w(femme, femme, 'NOUN', [], 3, nsubj), w(montre, montrer, 'VERB', [], 0, root),
      w(un, un, 'DET', [], 5, det), w(lion, lion, 'NOUN', [], 3, obj), w('à', 'à', 'ADP', [], 8, case),
      w(la, le, 'DET', [], 8, det), w(femme, femme, 'NOUN', [], 3, 'obl:arg') ], femme, identique).
dest_main(woman_iobj, en, "The woman shows him a book.",
    [ w('The', the, 'DET', [], 2, det), w(woman, woman, 'NOUN', [], 3, nsubj), w(shows, show, 'VERB', [], 0, root),
      w(him, he, 'PRON', [], 3, iobj), w(a, a, 'DET', [], 6, det), w(book, book, 'NOUN', [], 3, obj) ],
    woman, identique).
% limite : le seul complément est le destinataire, il n'y a pas d'objet
dest_main(arg_sans_objet, fr, "Le tableau montre à la femme.",
    [ w('Le', le, 'DET', [], 2, det), w(tableau, tableau, 'NOUN', [], 3, nsubj), w(montre, montrer, 'VERB', [], 0, root),
      w('à', 'à', 'ADP', [], 6, case), w(la, le, 'DET', [], 6, det), w(femme, femme, 'NOUN', [], 3, 'obl:arg') ],
    tableau, identique).
dest_main(iobj_sans_objet, fr, "Le tableau lui montre.",
    [ w('Le', le, 'DET', [], 2, det), w(tableau, tableau, 'NOUN', [], 4, nsubj), w(lui, lui, 'PRON', [], 4, iobj),
      w(montre, montrer, 'VERB', [], 0, root) ], tableau, identique).

entites_de_la_forme(Fs, Texte, Mot, Es) :-
    atom_length(Mot, L), sub_string(Texte, D, L, _, Mot), !, Fin is D + L,
    findall(E, ( member(entite(E, _, Pa), Fs), memberchk(passage(Pa, D2, F2), Fs), D2 < Fin, D < F2 ), Es0),
    sort(Es0, Es).

attendu_sur_le_sujet(identique, Nom, _, _, F0, Fs) :- assertion(Nom-Fs == Nom-F0).
attendu_sur_le_sujet(applique, Nom, Texte, Mot, _, Fs) :-
    entites_de_la_forme(Fs, Texte, Mot, Sujets), assertion(Nom-Sujets \== Nom-[]),
    forall(member(S, Sujets),
           ( qualif(Fs, S, Q), assertion(Nom-Q == Nom-q(pos, affirme, non_ancre)),
             noms_de(Fs, S, Ns), proprietes_de(Fs, S, Ps), append(Ns, Ps, As),
             forall(( member(A, As), qualif(Fs, A, q(pos, _, PA)) ), assertion(Nom-A-PA == Nom-A-non_ancre)) )),
    assertion(\+ member(portee(_, oeuvre), Fs)).

test(le_destinataire_ne_compte_pas, [forall(dest_main(Nom, La, T, Ws, Mot, Attendu))]) :-
    phrase_main(Ws, T, 0, _, P),
    lire_analyse([], La, description-par_construction, T, [P], F0),
    lire_analyse([oeuvre_sujet], La, description-par_construction, T, [P], Fs),
    attendu_sur_le_sujet(Attendu, Nom, T, Mot, F0, Fs).

% --- les quatre locutions de lieu (0.7) -------------------------------------------------------------------------------
% « L'analyseur donne parfois obl:arg à « à droite » ou « à l'arrière-plan » » : chaque locution sous les deux relations
% obliques, et en nmod du contenu. locution(Nom, Langue, Jetons avant le nom, Nom, Traits du complément)
locution(a_droite,       fr, ['à'-'ADP'], droite).
locution(a_gauche,       fr, ['à'-'ADP'], gauche).
locution(premier_plan,   fr, ['à'-'ADP', le-'DET', premier-'ADJ'], plan).
locution(arriere_plan,   fr, ['à'-'ADP', 'l\''-'DET'], 'arrière-plan').
locution(to_the_right,   en, [to-'ADP', the-'DET'], right).
locution(to_the_left,    en, [to-'ADP', the-'DET'], left).
locution(to_the_foreground, en, [to-'ADP', the-'DET'], foreground).
locution(to_the_background, en, [to-'ADP', the-'DET'], background).

% phrase_locution(+SujetNom, +Locution, +Relation, -Langue, -Texte, -Mots) : la locution suit le verbe (obl) ou l'objet
% (nmod)
phrase_locution(Su, Loc, Rel, La, Texte, Ws) :-
    locution(Loc, La, Avant, Nom),
    ( La == fr -> ( Su == sujet_oeuvre -> S = tableau, D = 'Le' ; S = femme, D = 'La' ),
                  V = montre, LV = montrer, Un = un, O = lion, LD = le
    ; ( Su == sujet_oeuvre -> S = painting ; S = woman ), D = 'The', V = shows, LV = show, Un = a, O = lion, LD = the ),
    length(Avant, N),
    (   Rel == nmod
    ->  IObj = 5, INom is IObj + N + 1, Tete = IObj, RNom = nmod
    ;   INom is 3 + N + 1, IObj is INom + 2, Tete = 3, RNom = Rel ),
    findall(w(F, F, C, [], INom, R), ( member(F-C, Avant), ( C == 'ADP' -> R = case ; C == 'DET' -> R = det ; R = amod ) ),
            Comp0),
    append(Comp0, [w(Nom, Nom, 'NOUN', [], Tete, RNom)], Comp),
    Debut = [w(D, LD, 'DET', [], 2, det), w(S, S, 'NOUN', [], 3, nsubj), w(V, LV, 'VERB', [], 0, root)],
    Objet = [w(Un, Un, 'DET', [], IObj, det), w(O, O, 'NOUN', [], 3, obj)],
    ( Rel == nmod -> append([Debut, Objet, Comp], Ws) ; append([Debut, Comp, Objet], Ws) ),
    maplist([w(F, _, _, _, _, _), F]>>true, Ws, Formes), atomic_list_concat(Formes, ' ', A), atom_string(A, Texte).

lire_locution(Su, Loc, Rel, Os, Texte, F0, Fs) :-
    phrase_locution(Su, Loc, Rel, La, Texte, Ws), phrase_main(Ws, Texte, 0, _, P),
    lire_analyse([], La, description-par_construction, Texte, [P], F0),
    lire_analyse(Os, La, description-par_construction, Texte, [P], Fs).

test(locution_tableau_non_ancre,
     [forall(( locution(Loc, _, _, _), member(Rel, ['obl:arg', 'obl:mod', nmod]), member(Os, [[oeuvre_sujet], [identites, oeuvre_sujet]]) ))]) :-
    lire_locution(sujet_oeuvre, Loc, Rel, Os, T, F0, Fs),
    ( locution(Loc, fr, _, _) -> Mot = tableau ; Mot = painting ),
    attendu_sur_le_sujet(applique, Loc-Rel-Os, T, Mot, F0, Fs),
    % rien d'autre ne change : le contenu et le nom de la locution gardent leurs qualificatifs
    entites_de_la_forme(Fs, T, Mot, Ss),
    findall(X, ( member(S, Ss), ( X = S ; noms_de(Fs, S, N), member(X, N) ; proprietes_de(Fs, S, Q), member(X, Q) ) ), Xs),
    forall(( member(polarite(A, _), F0), \+ memberchk(A, Xs) ),
           ( qualif(F0, A, Q0), qualif(Fs, A, Q1), assertion(Loc-Rel-A-Q1 == Loc-Rel-A-Q0) )).
% négatif : sujet hors de la classe, aucune locution ne change rien
test(locution_sujet_personne_identique,
     [forall(( locution(Loc, _, _, _), member(Rel, ['obl:arg', 'obl:mod', nmod]) ))]) :-
    lire_locution(sujet_personne, Loc, Rel, [oeuvre_sujet], _, F0, Fs), assertion(Loc-Rel-Fs == Loc-Rel-F0).

% sujet coordonné à un verbe de parole, qui n'est pas un verbe de figuration : rien ne change
test(verbe_hors_de_la_liste_identique) :-
    T = "The painting owns a lantern.",
    phrase_main([ w('The', the, 'DET', ['Definite'='Def'], 2, det), w(painting, painting, 'NOUN', [], 3, nsubj),
                  w(owns, own, 'VERB', [], 0, root), w(a, a, 'DET', ['Definite'='Ind'], 5, det),
                  w(lantern, lantern, 'NOUN', [], 3, obj) ], T, 0, _, P),
    lire_analyse([], en, description-par_construction, T, [P], F0),
    lire_analyse([oeuvre_sujet], en, description-par_construction, T, [P], Fs),
    assertion(Fs == F0).

% « représente à droite un lion » : l'objet est un xcomp nominal (déjà couvert par droite_fr) ; limite : un xcomp qui
% n'est pas nominal n'est pas un objet
test(xcomp_non_nominal_identique) :-
    T = "Le tableau montre dormir.",
    phrase_main([ w('Le', le, 'DET', ['Definite'='Def'], 2, det), w(tableau, tableau, 'NOUN', [], 3, nsubj),
                  w(montre, montrer, 'VERB', [], 0, root), w(dormir, dormir, 'VERB', ['VerbForm'='Inf'], 3, xcomp) ],
                T, 0, _, P),
    lire_analyse([], fr, description-par_construction, T, [P], F0),
    lire_analyse([oeuvre_sujet], fr, description-par_construction, T, [P], Fs),
    assertion(Fs == F0).

:- end_tests(portee_oeuvre_identique).

:- use_module('../../oedipamaas/socle/assertions', []).
:- begin_tests(portee_oeuvre_valides, [setup(installer), cleanup(ranger)]).
test(assertions_valides, [forall(( retire(Id, _) ; identique(Id) ))]) :-
    lire(oeuvre, Id, Fs), assertions:valider(Fs, Err), assertion(Id-Err == Id-[]).
:- end_tests(portee_oeuvre_valides).
