/*  La vérification indépendante de tete_personne/1 (§ 11 à § 13 de docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md) :
    oedipamaas/socle/tete_personne_reference.pl. Le premier groupe écrit ses propres ressources minuscules ; le second lit
    WordNet 3.0 et le WOLF intégraux (OEDIPAMAAS_WN_PROLOG, OEDIPAMAAS_WOLF, sinon les chemins des configurations de K) et
    il est sauté avec un message s'ils sont absents.

        cd tests/plunit && swipl -g run_tests -t halt test_dr_oracle_tete_wordnet.pl
*/
:- encoding(utf8).
:- use_module('../../oedipamaas/socle/tete_personne_reference').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(filesex)).

% --- les ressources écrites à la main ----------------------------------------------------------------------------------

% 100007846 = person.n.01. woman(2) > personne ; womanhood(3) non ; double : premier sens activité (4), second personne (5) ;
% noah : instance d'un patriarche(6) > personne ; 7 = stand_in (mot de tête, rang 2), dont look-alike a le rang 1, > personne ;
% 8 = image (mot de tête, rang 1), non ; 9 = queen (rang 1, non) ; 10 = queen (rang 2), > personne
mini_s([ s(100007846, 1, person, n, 1, 9),
         s(100000002, 1, woman, n, 1, 50), s(100000002, 2, wife, n, 2, 3),
         s(100000003, 1, womanhood, n, 1, 0),
         s(100000004, 1, double, n, 1, 7), s(100000005, 1, double, n, 2, 1),
         s(100000006, 1, patriarch, n, 1, 1), s(100000009, 1, 'Noah', n, 1, 2),
         s(100000007, 1, stand_in, n, 2, 0), s(100000007, 2, 'look-alike', n, 1, 0),
         s(100000008, 1, image, n, 1, 20),
         s(100000011, 1, queen, n, 1, 0), s(100000012, 1, queen, n, 2, 0),
         s(200000001, 1, image, v, 1, 0) ]).
mini_hyp([ hyp(100000002, 100007846), hyp(100000005, 100007846), hyp(100000006, 100007846),
           hyp(100000007, 100007846), hyp(100000003, 100000008), hyp(100000012, 100007846) ]).
mini_ins([ ins(100000009, 100000006) ]).
mini_wolf("00000002-n\tfra:lemma\tfemme\n00000003-n\tfra:lemma\tfemme\n\c
00000002-n\tfra:lemma\tdame\n\c
00000003-n\tfra:lemma\tvue\n00000008-n\tfra:lemma\tvue\n\c
00000007-n\tfra:lemma\timage\n00000008-n\tfra:lemma\timage\n\c
00000005-n\tfra:lemma\tsosie\n\c
00000011-n\tfra:lemma\treine\n00000012-n\tfra:lemma\treine\n\c
00000009-n\tfra:lemma\tnoé\n\c
00000002-n\tfra:lemma\tJonas\n\c
00000003-n\tfra:lemma\tgoliath\n\c00000002-n\tfra:lemma\tGoliath\n\c
00000008-n\tfra:lemma\tComte\n\c00000012-n\tfra:lemma\tcomte\n\c
00000002-v\tfra:lemma\tvoir\n").

ecrire(Dir, Nom, Termes) :-
    directory_file_path(Dir, Nom, F),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
                       forall(member(T, Termes), ( write_canonical(S, T), write(S, '.\n') )), close(S)).
ecrire_mini(Wolf, D, Fw) :-
    tmp_file(tete_personne, D), make_directory(D),
    mini_s(Ss), mini_hyp(Hs), mini_ins(Is),
    ecrire(D, 'wn_s.pl', Ss), ecrire(D, 'wn_hyp.pl', Hs), ecrire(D, 'wn_ins.pl', Is),
    directory_file_path(D, 'wolf.tab', Fw),
    setup_call_cleanup(open(Fw, write, S, [encoding(utf8)]), write(S, Wolf), close(S)).
mini :- mini_wolf(W), ecrire_mini(W, D, Fw), charger_personnes(D, Fw).

:- begin_tests(dr_tete_personne_regle, [setup(mini)]).

test(premier_sens_personne, [all(J == [oui])]) :- jugement_personne(en, woman, J).
test(casse_du_lemme, J == oui) :- jugement_personne(en, 'Woman', J).
% le second sens ne compte pas (le premier est une activité)
test(seul_le_premier_sens, J == non) :- jugement_personne(en, double, J).
test(sens_de_rang_2_seul_connu, J == non) :- jugement_personne(en, wife, J).
test(mot_inconnu, J == non) :- jugement_personne(en, zorglub, J).
% § 12 : les instances ne comptent pas
test(instance_ne_compte_pas_en, J == non) :- jugement_personne(en, noah, J).
test(instance_ne_compte_pas_fr, J == non) :- jugement_personne(fr, 'Noé', J).
% § 12 : à égalité de premier rang, au moins un synset de personne suffit
test(francais_ex_aequo_au_moins_un, J == oui) :- jugement_personne(fr, femme, J).
test(francais_un_synset, J == oui) :- jugement_personne(fr, dame, J).
% le rang d'un synset est celui de son mot de tête : sosie est le synset de rang 2 de « double »
test(francais_synset_de_rang_2, J == oui) :- jugement_personne(fr, sosie, J).
test(francais_sans_personne, J == non) :- jugement_personne(fr, vue, J).
% § 12 : seuls les synsets nominaux comptent
test(francais_verbe_ignore, J == non) :- jugement_personne(fr, voir, J).
% « image » : le synset de personne a le rang 2 pour son mot de tête (le rang 1 d'un autre de ses mots ne compte pas)
test(francais_rang_du_mot_de_tete, J == non) :- jugement_personne(fr, image, J).
% le premier rang seul compte : « reine » a un sens de personne au rang 2, derrière un sens qui n'en est pas un
test(francais_personne_au_rang_2, J == non) :- jugement_personne(fr, reine, J).
% § 13 : une entrée à majuscule n'est pas la tête ; le lemme, lui, est cherché en minuscules
test(entree_a_majuscule_seule, [forall(member(M, [jonas, 'Jonas'])), J == non]) :- jugement_personne(fr, M, J).
% la personne de « Goliath » ne passe pas à « goliath » (même rang : la casse confondue dirait oui)
test(majuscule_ne_prete_pas_son_sens, [forall(member(M, [goliath, 'Goliath'])), J == non]) :-
    jugement_personne(fr, M, J).
% le premier rang se calcule sur les seules entrées en minuscules : « Comte » (rang 1) ne cache pas « comte » (rang 2)
test(majuscule_hors_du_premier_rang, J == oui) :- jugement_personne(fr, comte, J).
test(lemme_en_majuscule_cherche_en_minuscules, J == oui) :- jugement_personne(fr, 'Femme', J).

gouverne(Mot, Extra, [entite(e1, son, p_1), entite(e2, Mot, p_2), relation(r1, e2, of, e1, p_3)|Extra]).

test(graphe_accord, Es == []) :- gouverne(woman, [tete_personne(e2)], G), verifier_tetes_personne(en, G, Es).
test(graphe_trait_manquant, Es == [manquant(e2, [woman])]) :- gouverne(woman, [], G), verifier_tetes_personne(en, G, Es).
test(graphe_trait_injustifie, Es == [injustifie(e2, [double])]) :-
    gouverne(double, [tete_personne(e2)], G), verifier_tetes_personne(en, G, Es).
% la tête de personne se lit sur les coréférents
test(graphe_coreferent, Es == []) :-
    gouverne(thing, [entite(e3, woman, p_4), coref(e2, e3), tete_personne(e3)], G), verifier_tetes_personne(en, G, Es).
% un nom propre d'instance n'appelle aucun trait, et un trait posé sur lui est injustifié
test(graphe_instance, Es == []) :- gouverne(noah, [], G), verifier_tetes_personne(en, G, Es).
test(graphe_instance_avec_trait, Es == [injustifie(e2, [noah])]) :-
    gouverne(noah, [tete_personne(e2)], G), verifier_tetes_personne(en, G, Es).
test(wordnet_absent, throws(error(existence_error(_, _), _))) :-
    tmp_file(tete_vide, D), make_directory(D), charger_personnes(D, D).

:- end_tests(dr_tete_personne_regle).

:- begin_tests(dr_tete_personne_chargement).

test(synset_wolf_sans_rang, throws(error(existence_error(rang_wordnet, _), _))) :-
    ecrire_mini("00000099-n\tfra:lemma\tfantome\n", D, Fw), charger_personnes(D, Fw).

:- end_tests(dr_tete_personne_chargement).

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
% § 12, conséquence déclarée de l'ex aequo en français
test(francais_ex_aequo_declares, [forall(member(M, ['modèle', sujet])), J == oui]) :- jugement_personne(fr, M, J).
% § 12, le défaut du lecteur : « porte » et « maison » ne sont pas des noms de personne, « Noé » n'est qu'une instance
test(phrase_porte_maison_noe, [forall(member(M, [porte, maison, 'Noé'])), J == non]) :- jugement_personne(fr, M, J).
% § 13, casse de WOLF : « américain » n'a de nom qu'à majuscule (gentilé)
test(gentile_a_majuscule, J == non) :- jugement_personne(fr, 'américain', J).

:- end_tests(dr_tete_personne_integrale).
