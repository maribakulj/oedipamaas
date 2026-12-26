/*  La portée, partie III : l'œuvre ou la figure, sur les ASSERTIONS (portee, polarite, modalite, coref).
    docs/PORTEE_NEGATION_MODALITE.md 0.6, § « Mise en œuvre de I et III » et « Décisions de l'implémentation », option de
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
retire(plan3_fr, tableau).       retire(plan4_fr, tableau).   % « au premier plan » en obl:mod : pas un destinataire

% identique(Id) : III ne s'applique pas ; la sortie est celle sans option
identique(figure_en).            % sens noun.person de « figure »
identique(model_en).             % sens noun.person de « model »
identique(nom_en).               % sujet hors de la classe
identique(passif_en).            % nsubj:pass, pas d'objet
identique(sansobj_en).           % pas d'objet
identique(dest_en).              % destinataire (iobj : conditions de sujet_d_une_figuration/2)
identique(dest3_fr).             % destinataire : obl:arg introduit par « à » (« montre au roi un lion »)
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

% 0.6 : « Un destinataire est un obl:arg introduit par « à » ou « to ». Un obl:mod n'en est pas un. » Analyses à la
% main, pour fixer la relation : destinataire(Nom, Langue, Texte, Mots, AttenduSurLeSujet)
dest_main(mod_a_droite, fr, "Le tableau montre un lion à droite.",
    [ w('Le', le, 'DET', [], 2, det), w(tableau, tableau, 'NOUN', [], 3, nsubj), w(montre, montrer, 'VERB', [], 0, root),
      w(un, un, 'DET', [], 5, det), w(lion, lion, 'NOUN', [], 3, obj), w('à', 'à', 'ADP', [], 7, case),
      w(droite, droite, 'NOUN', [], 3, 'obl:mod') ], applique).
dest_main(mod_au_plan, fr, "Le tableau montre un lion à le premier plan.",
    [ w('Le', le, 'DET', [], 2, det), w(tableau, tableau, 'NOUN', [], 3, nsubj), w(montre, montrer, 'VERB', [], 0, root),
      w(un, un, 'DET', [], 5, det), w(lion, lion, 'NOUN', [], 3, obj), w('à', 'à', 'ADP', [], 9, case),
      w(le, le, 'DET', [], 9, det), w(premier, premier, 'ADJ', [], 9, amod), w(plan, plan, 'NOUN', [], 3, 'obl:mod') ],
    applique).
dest_main(mod_to_the_right, en, "The painting shows a lion to the right.",
    [ w('The', the, 'DET', [], 2, det), w(painting, painting, 'NOUN', [], 3, nsubj), w(shows, show, 'VERB', [], 0, root),
      w(a, a, 'DET', [], 5, det), w(lion, lion, 'NOUN', [], 3, obj), w(to, to, 'ADP', [], 8, case),
      w(the, the, 'DET', [], 8, det), w(right, right, 'NOUN', [], 3, 'obl:mod') ], applique).
dest_main(arg_a_la_femme, fr, "Le tableau montre un lion à la femme.",
    [ w('Le', le, 'DET', [], 2, det), w(tableau, tableau, 'NOUN', [], 3, nsubj), w(montre, montrer, 'VERB', [], 0, root),
      w(un, un, 'DET', [], 5, det), w(lion, lion, 'NOUN', [], 3, obj), w('à', 'à', 'ADP', [], 8, case),
      w(la, le, 'DET', [], 8, det), w(femme, femme, 'NOUN', [], 3, 'obl:arg') ], identique).
dest_main(arg_to_a_woman, en, "The painting shows a book to a woman.",
    [ w('The', the, 'DET', [], 2, det), w(painting, painting, 'NOUN', [], 3, nsubj), w(shows, show, 'VERB', [], 0, root),
      w(a, a, 'DET', [], 5, det), w(book, book, 'NOUN', [], 3, obj), w(to, to, 'ADP', [], 8, case),
      w(a, a, 'DET', [], 8, det), w(woman, woman, 'NOUN', [], 3, 'obl:arg') ], identique).
% limite : un obl:arg introduit par une autre préposition n'est pas un destinataire
dest_main(arg_dans, fr, "Le tableau montre un lion dans le mur.",
    [ w('Le', le, 'DET', [], 2, det), w(tableau, tableau, 'NOUN', [], 3, nsubj), w(montre, montrer, 'VERB', [], 0, root),
      w(un, un, 'DET', [], 5, det), w(lion, lion, 'NOUN', [], 3, obj), w(dans, dans, 'ADP', [], 8, case),
      w(le, le, 'DET', [], 8, det), w(mur, mur, 'NOUN', [], 3, 'obl:arg') ], applique).
dest_main(arg_in, en, "The painting shows a lion in the wall.",
    [ w('The', the, 'DET', [], 2, det), w(painting, painting, 'NOUN', [], 3, nsubj), w(shows, show, 'VERB', [], 0, root),
      w(a, a, 'DET', [], 5, det), w(lion, lion, 'NOUN', [], 3, obj), w(in, in, 'ADP', [], 8, case),
      w(the, the, 'DET', [], 8, det), w(wall, wall, 'NOUN', [], 3, 'obl:arg') ], applique).

test(destinataire_obl_arg_seul, [forall(dest_main(Nom, La, T, Ws, Attendu))]) :-
    phrase_main(Ws, T, 0, _, P),
    lire_analyse([], La, description-par_construction, T, [P], F0),
    lire_analyse([oeuvre_sujet], La, description-par_construction, T, [P], Fs),
    ( La == fr -> Mot = tableau ; Mot = painting ),
    (   Attendu == identique
    ->  assertion(Nom-Fs == Nom-F0)
    ;   atom_length(Mot, L), sub_string(T, D, L, _, Mot), !, Fin is D + L,
        findall(S, ( member(entite(S, _, Pa), Fs), memberchk(passage(Pa, D2, F2), Fs), D2 < Fin, D < F2 ), Sujets),
        assertion(Nom-Sujets \== Nom-[]),
        forall(member(S1, Sujets), ( qualif(Fs, S1, Q), assertion(Nom-Q == Nom-q(pos, affirme, non_ancre)) ))
    ).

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
