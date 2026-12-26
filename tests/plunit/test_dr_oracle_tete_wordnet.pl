/*  La vérification indépendante de tete_personne/1 (§ 11 de docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md) :
    oedipamaas/socle/tete_personne_reference.pl. Le premier groupe écrit ses propres ressources minuscules ; le second lit
    WordNet 3.0 et le WOLF intégraux (OEDIPAMAAS_WN_PROLOG, OEDIPAMAAS_WOLF, sinon les chemins des configurations de K) et
    il est sauté avec un message s'ils sont absents.

        cd tests/plunit && swipl -g run_tests -t halt test_dr_oracle_tete_wordnet.pl
*/
:- encoding(utf8).
:- use_module('../../oedipamaas/socle/tete_personne_reference').
:- use_module(library(plunit)).
:- use_module(library(lists)).

% --- les ressources écrites à la main ----------------------------------------------------------------------------------

% 100007846 = person.n.01. mots : woman(2) > personne ; womanhood(3) non ; double : premier sens activité (4), second personne (5) ;
% noah : instance d'un patriarche(6) > personne ; look : dédoublé (7 personne, 8 image) pour l'égalité des rangs en français
mini_s([ s(100007846, 1, person, n, 1, 9),
         s(100000002, 1, woman, n, 1, 50), s(100000002, 2, wife, n, 2, 3),
         s(100000003, 1, womanhood, n, 1, 0),
         s(100000004, 1, double, n, 1, 7), s(100000005, 1, double, n, 2, 1),
         s(100000006, 1, patriarch, n, 1, 1), s(100000009, 1, 'Noah', n, 1, 2),
         s(100000007, 1, stand_in, n, 2, 0), s(100000007, 2, 'look-alike', n, 1, 0),
         s(100000008, 1, image, n, 1, 20),
         s(200000001, 1, image, v, 1, 0) ]).
mini_hyp([ hyp(100000002, 100007846), hyp(100000005, 100007846), hyp(100000006, 100007846),
           hyp(100000007, 100007846), hyp(100000003, 100000008) ]).
mini_ins([ ins(100000009, 100000006) ]).
mini_wolf("00000002-n\tfra:lemma\tfemme\n00000003-n\tfra:lemma\tfemme\n\c
00000002-n\tfra:lemma\tdame\n\c
00000003-n\tfra:lemma\tvue\n00000008-n\tfra:lemma\tvue\n\c
00000007-n\tfra:lemma\timage\n00000008-n\tfra:lemma\timage\n\c
00000002-v\tfra:lemma\tvoir\n").

ecrire(Dir, Nom, Termes) :-
    directory_file_path(Dir, Nom, F),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
                       forall(member(T, Termes), ( write_canonical(S, T), write(S, '.\n') )), close(S)).
mini :-
    tmp_file(tete_personne, D), make_directory(D),
    mini_s(Ss), mini_hyp(Hs), mini_ins(Is), mini_wolf(W),
    ecrire(D, 'wn_s.pl', Ss), ecrire(D, 'wn_hyp.pl', Hs), ecrire(D, 'wn_ins.pl', Is),
    directory_file_path(D, 'wolf.tab', Fw),
    setup_call_cleanup(open(Fw, write, S, [encoding(utf8)]), write(S, W), close(S)),
    charger_personnes(D, Fw).

:- begin_tests(dr_tete_personne_regle, [setup(mini)]).

test(premier_sens_personne, [all(J == [oui])]) :- jugement_personne(en, woman, J).
test(casse_du_lemme, J == oui) :- jugement_personne(en, 'Woman', J).
% le second sens ne compte pas (le premier est une activité)
test(seul_le_premier_sens, J == non) :- jugement_personne(en, double, J).
test(sens_de_rang_2_seul_connu, J == non) :- jugement_personne(en, wife, J).
test(mot_inconnu, J == non) :- jugement_personne(en, zorglub, J).
test(instance_non_tranchee, J == indetermine(instance)) :- jugement_personne(en, noah, J).
test(francais_unanime_oui, J == oui) :- jugement_personne(fr, femme, J).
test(francais_un_synset, J == oui) :- jugement_personne(fr, dame, J).
test(francais_sans_personne, J == non) :- jugement_personne(fr, vue, J).
test(francais_verbe_ignore, J == non) :- jugement_personne(fr, voir, J).
% un synset de personne dont un mot est de rang 1 mais pas le premier : les lectures divergent
test(francais_lectures_divergentes) :- jugement_personne(fr, image, J), J = indetermine(lectures(_)).

gouverne(Mot, Extra, [entite(e1, son, p_1), entite(e2, Mot, p_2), relation(r1, e2, of, e1, p_3)|Extra]).

test(graphe_accord, Es == []) :- gouverne(woman, [tete_personne(e2)], G), verifier_tetes_personne(en, G, Es).
test(graphe_trait_manquant, Es == [manquant(e2, [woman])]) :- gouverne(woman, [], G), verifier_tetes_personne(en, G, Es).
test(graphe_trait_injustifie, Es == [injustifie(e2, [double])]) :-
    gouverne(double, [tete_personne(e2)], G), verifier_tetes_personne(en, G, Es).
% la tête de personne se lit sur les coréférents
test(graphe_coreferent, Es == []) :-
    gouverne(thing, [entite(e3, woman, p_4), coref(e2, e3), tete_personne(e3)], G), verifier_tetes_personne(en, G, Es).
test(graphe_indetermine, Es == [indetermine(e2, noah, instance)]) :-
    gouverne(noah, [], G), verifier_tetes_personne(en, G, Es).
test(wordnet_absent, throws(error(existence_error(_, _), _))) :-
    tmp_file(tete_vide, D), make_directory(D), charger_personnes(D, D).

:- end_tests(dr_tete_personne_regle).

% --- WordNet 3.0 et WOLF intégraux ---------------------------------------------------------------------------------------

chemin(Var, Defaut, C) :- ( getenv(Var, V) -> C = V ; C = Defaut ).
integrales(D, W) :-
    chemin('OEDIPAMAAS_WN_PROLOG', '/home/user/donnees/prolog', D),
    chemin('OEDIPAMAAS_WOLF', '/home/user/donnees/ressources/omw/omw-1.4/fra/wn-data-fra.tab', W).
disponibles :-
    integrales(D, W), directory_file_path(D, 'wn_s.pl', F),
    (   exists_file(F), exists_file(W) -> true
    ;   format(user_error, "tete_personne : ~w ou ~w absent, groupe intégral sauté~n", [F, W]), fail ).
charger_integrales :- integrales(D, W), charger_personnes(D, W).

:- begin_tests(dr_tete_personne_integrale, [condition(disponibles), setup(charger_integrales)]).

% § 11, les mots cités
personne_citee(en, wife). personne_citee(en, son). personne_citee(en, daughter). personne_citee(en, mother).
personne_citee(fr, femme). personne_citee(fr, fils). personne_citee(fr, 'mère').
pas_personne_citee(study). pas_personne_citee(figure). pas_personne_citee(head). pas_personne_citee(image).
pas_personne_citee(model). pas_personne_citee(subject).

test(cites_qui_ecartent, [forall(personne_citee(L, M)), J == oui]) :- jugement_personne(L, M, J).
test(cites_qui_n_ecartent_pas, [forall(pas_personne_citee(M)), J == non]) :- jugement_personne(en, M, J).
test(francais_non_personne, [forall(member(M, ['étude', figure, portrait, statue])), J == non]) :-
    jugement_personne(fr, M, J).
% le § 11 ne tranche pas l'égalité des rangs en français : ces mots dépendent de la lecture retenue
test(francais_non_tranches, [forall(member(M, [image, 'modèle', sujet, 'tête']))]) :-
    jugement_personne(fr, M, J), J = indetermine(lectures(_)).

:- end_tests(dr_tete_personne_integrale).
