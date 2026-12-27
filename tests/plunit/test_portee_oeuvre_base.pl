/*  La portée, partie III, sur le vrai K du lecteur (WordNet 3.0 et WOLF de la base) :
    docs/PORTEE_NEGATION_MODALITE.md 0.7, § « Mise en œuvre de I et III », option OEDIPAMAAS_SURETE=oeuvre_sujet.
    Demande OEDIPAMAAS_BASE (wordnet.qlf, ressources.qlf), comme test_analyse_corrigee_base.pl ; sans elle les tests
    sont SAUTÉS, avec un message. Les analyses sont les arbres réels de donnees_portee/arbres.pl et arbres_012.pl.

    La spécification nomme ces faits : « figure » et « model » exclus par leur sens de personne en anglais ; « une figure
    montre un livre » passe à non_ancre en français (perte déclarée) ; « estampe », « vitrail », « planche »,
    « miniature », « affiche », « œuvre » et « work » hors de la classe.  */
:- use_module(aide_portee).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- encoding(utf8).

base_la(B) :-
    getenv('OEDIPAMAAS_BASE', B), B \== '',
    directory_file_path(B, 'wordnet.qlf', W), exists_file(W),
    directory_file_path(B, 'ressources.qlf', R), exists_file(R).

charger_si_possible :-
    (   base_la(B)
    ->  forall(member(F, ['wordnet.qlf', 'ressources.qlf']),
               ( directory_file_path(B, F, C), load_files(C, [redefine_module(true)]) ))
    ;   format(user_error, "test_portee_oeuvre_base : SAUTÉ (OEDIPAMAAS_BASE absente ou sans wordnet.qlf / ressources.qlf)~n", [])
    ).
:- initialization(charger_si_possible).

retire(autre_en, painting).      retire(autre_fr, tableau).
retire(nodep_en, painting).      retire(nodepfr, tableau).
retire(partitif_fr, tableau).    retire(droite_fr, tableau).
retire(droite2_en, painting).    retire(vieux_en, painting).     retire(vieux_fr, tableau).
retire(mur_en, painting).        retire(mur_fr, tableau).
retire(gravure_fr, gravure).     retire(engr_en, engraving).
retire(figure_fr, figure).                            % perte déclarée
retire(plan3_fr, tableau).       retire(plan4_fr, tableau).
% 0.7 : compléments de lieu (obl:mod, obl:arg, nmod), puis destinataires : III ne les regarde plus
retire(gau1_fr, tableau).        retire(gau2_fr, tableau).        retire(gau3_fr, tableau).
retire(gau4_fr, tableau).        retire(gau5_fr, gravure).        retire(arr1_fr, tableau).
retire(arr2_fr, tableau).        retire(arr3_fr, tableau).        retire(arr4_fr, tableau).
retire(arr5_fr, gravure).        retire(dro1_fr, tableau).        retire(dro2_fr, tableau).
retire(dro3_fr, tableau).        retire(pla5_fr, tableau).
% 0.12 : « la gravure et le dessin représentent un lion » : le sujet et chacun de ses conj
retire(coords3_fr, gravure).     retire(coords3_fr, dessin).
retire(coords3_en, engraving).   retire(coords3_en, drawing).
retire(coords4_fr, tableau).     retire(coords4_fr, gravure).
retire(coords4_en, painting).    retire(coords4_en, engraving).
retire(coordm2_fr, gravure).     retire(coordm4_en, engraving).     % la tête du sujet (« femme », « woman ») reste
retire(partd_fr, tableau).       retire(partd2_fr, gravure).        % « d' »
retire(dest3_fr, tableau).       retire(dest_lui_fr, tableau).    retire(dest_femme_fr, gravure).

identique(figure_en).            % « figure » a un sens noun.person
identique(model_en).             % « model » aussi
identique(work_en).              % « work » hors de la classe
identique(mini_fr).              % « miniature » hors de la classe
identique(affiche_fr).           % « affiche » hors de la classe
identique(estampe_fr).           % « estampe » hors de la classe
identique(femmep_fr).            identique(aucun_fr).           identique(rel_en).
identique(femme_dest_fr).        identique(woman_dest_en).        % destinataire, sujet hors de la classe
identique(seul_dro_fr).          identique(seul_roi_fr).          % aucun objet
identique(coordp_fr).            identique(coordsans_fr).          identique(partd3_fr).           % 0.12

:- begin_tests(portee_oeuvre_base, [condition(base_la(_))]).

test(sujet_non_ancre, [forall(retire(Id, Mot))]) :-
    lire(oeuvre, Id, Fs), entites_du_mot(Fs, Id, Mot, Ss),
    forall(member(S, Ss), ( qualif(Fs, S, q(Pol, _, Por)), assertion(Id-Pol-Por == Id-pos-non_ancre) )).

test(sorties_identiques, [forall(identique(Id))]) :-
    lire(sans, Id, F0), lire(oeuvre, Id, Fs),
    subtract(F0, Fs, Moins), subtract(Fs, F0, Plus), assertion(Id-Moins-Plus == Id-[]-[]).

% la lecture actuelle
test(sans_option_figure_fr_figuree_lecture_actuelle) :-
    lire(sans, figure_fr, Fs), entites_du_mot(Fs, figure_fr, figure, [F]), assertion(figuree(Fs, F)).

:- end_tests(portee_oeuvre_base).
