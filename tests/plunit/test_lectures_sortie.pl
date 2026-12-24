/*  Tests unitaires des prédicats internes de lectures_sortie.pl (spécification de l'étape 1, § 13 : E5). Aucune donnée requise.
    yall est chargée AVANT le module : ses lambdas seraient alors expansées à la compilation.  */
:- use_module(library(yall)).
:- use_module('../../oedipamaas/socle/lectures_sortie', []).
:- use_module(library(plunit)).

:- begin_tests(lectures_sortie_interne).

% une conjonction dans un contexte : un fait par atome, le contexte gardé (lié), la disjonction reste une formule
test(a_plat, Fs == [fait_en([s=a], p), fait_en([s=a], q), fait_en([s=a], ou([et([r]), u]))]) :-
    lectures_sortie:a_plat(fait_en([s=a], et([p, et([q, ou([et([r]), u])])])), Fs).
test(a_plat_autre_terme, Fs == [exclu([s=a], j)]) :-
    lectures_sortie:a_plat(exclu([s=a], j), Fs).

% un site imbriqué n'a pas de forme dans lecture_site/5 : erreur, jamais une perte
test(site_imbrique, error(domain_error(site_de_contexte_vide, _))) :-
    lectures_sortie:terme_de_sortie(n, en, [], [], fait_en([s=a], choix(t, coordination, [b])), _).

:- end_tests(lectures_sortie_interne).
