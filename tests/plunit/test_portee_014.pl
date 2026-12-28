/*  La portée 0.14, docs/PORTEE_NEGATION_MODALITE.md, § « Héritage et conjoints non affirmés », règles (1) à (3), sur
    les ASSERTIONS, sous l'option identites (seule, puis avec oeuvre_sujet). Tests écrits d'après la spécification
    seule ; les arbres sont ceux d'UDPipe (donnees_portee/arbres_014.pl) ou faits à la main par le générateur, dans la
    forme d'UDPipe.

    (1) « Un prédicat coordonné qui partage le sujet hérite des marques non affirmatives de P [...] Les conditions de
        I-a se vérifient donc sur P et sur le prédicat coordonné. »
    (2) « Un conjoint du groupe qui porte lui-même un advmod de la classe modal_adv, ou une marque non affirmative
        propre [...] ne reçoit aucune coréférence, ne compte pas parmi les groupes affirmés coordonnés, et ses entités
        reçoivent modalite non_affirme (jamais polarite neg). P garde la coréférence si rien d'autre ne l'en empêche. »
    (3) « Un nom [...] rattaché à un jeton du groupe par acl, appos ou conj, et qui porte lui-même un advmod de la
        classe negation_adv sans particule de focalisation [...] est un membre nié du groupe : aucune coréférence,
        entités non_affirme. » « Les trois règles ne valent que sous l'option. »
    Titres : « quelle que soit la catégorie que l'analyseur lui donne » (groupe de désignation) ; UDPipe étiquette
    VERB le « saint » de l'acl de l'exemple de (3), qui reste l'exemple de la spécification.

    Sans objet (arbre d'UDPipe hors de la construction visée, aucun test) : « peut ne pas être ... mais être »
    (Georges en xcomp de « peut ») ; « pourrait ne pas être » (P sans nsubj) ; « Whether ... » (sujet pris dans le
    second prédicat) ; « Si ce personnage ... saint Michel, » (Michel en punct) ; « peut-être sainte Marguerite »
    (le nom hors du conjoint) ; « formerly », « likely » (amod et non advmod) ; « , perhaps Saint Michael » en anglais
    (appos, et non conjoint) ; « , not Saint Michael » en anglais (not en cc, limite déclarée 0.13) ; « Cette figure
    ..., pas saint Michel » (advcl) ; « pas saint Antoine », « pas sainte Catherine » et « pas du tout » quand la
    négation est portée par un amod et non par le nom rattaché.

    0.15 (même paragraphe). La règle (3) « vaut pour tout groupe de désignation, attribut ou non (« Le tableau
    représente saint Georges, pas saint Michel » : aucune coréférence entre Georges et Michel, Michel non_affirme) ».
    (4) « Un groupe dont un conjoint est introduit par un mot de la classe alternative_cc (« saint Georges ou peut-être
    saint Michel », « Saint George or Saint Michael ») ne pose aucune identité : aucune coréférence pour aucun de ses
    membres. » « Les règles ne valent que sous l'option. » Arbres : donnees_portee/arbres_015.pl.
    Les limites déclarées en 0.15 (négation en advcl, modal dans une apposition, phrase sans copule, « not » en cc) n'ont
    aucun test qui les fige. Sans objet en 0.15 (arbre hors de la construction) : « sainte Marguerite ou peut-être
    sainte Catherine » (Marguerite amod de Catherine) ; « but never Saint George » et les appositions rattachées au
    verbe et non à un jeton du groupe.  */
:- use_module(aide_portee).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- encoding(utf8).

:- dynamic k_avant/1.
% Les cas 0.14 ne restent pas dans la base commune de aide_portee : les propriétés des versions précédentes
% (test_portee_proprietes) parcourent tous les cas_de_portee avec leurs propres tables d'ajouts attendus. Ils y sont
% posés au début de chaque unité et retirés à la fin.
:- dynamic cas_014/4.
:- prolog_load_context(directory, D),
   forall(member(Nf, ['/donnees_portee/arbres_014.pl', '/donnees_portee/arbres_015.pl']),
          ( atomic_list_concat([D, Nf], F),
            setup_call_cleanup(open(F, read, S, [encoding(utf8)]),
                               ( repeat, read_term(S, T, []),
                                 ( T == end_of_file -> !
                                 ; T = cas(I, La, Tx, Ps), assertz(cas_014(I, La, Tx, Ps)), fail ) ),
                               close(S)) )).

installer :- preparer_mini_k(A), assertz(k_avant(A)),
    forall(cas_014(I, La, T, Ps), assertz(aide_portee:cas_de_portee(I, La, T, Ps))).
ranger :- retract(k_avant(A)), restaurer_mini_k(A),
    forall(cas_014(I, La, T, Ps), retract(aide_portee:cas_de_portee(I, La, T, Ps))).

% --- accesseurs -------------------------------------------------------------------------------------------------------

:- meta_predicate verifie(+, 0).
verifie(Contexte, But) :- ( \+ \+ But -> true ; assertion(Contexte == non_tenu(But)) ).

% aucune coréférence, directe ou par chaîne, entre As et Bs
sans_lien(Fs, Contexte, As, Bs) :-
    forall(( member(A, As), member(B, Bs), A \== B ), verifie(Contexte, \+ lies(Fs, A, B))).
avec_lien(Fs, Contexte, As, Bs) :-
    verifie(Contexte-As-Bs, ( member(A, As), member(B, Bs), lies(Fs, A, B) )).

affirmes(Fs, Contexte, Es) :-
    verifie(Contexte-entites, Es \== []),
    forall(member(E, Es), ( qualif(Fs, E, Q), assertion(Contexte-Q == Contexte-q(pos, affirme, represente)) )).

assertion_de(Fs, E, entite(E), E) :- memberchk(entite(E, _, _), Fs).
assertion_de(Fs, E, nom(E, N), A) :- member(nom(A, E, N, _), Fs).
assertion_de(Fs, E, propriete(E, P), A) :- member(propriete(A, E, P, _), Fs).

% règle (2) : entités, noms et propriétés en non_affirme, « jamais polarite neg »
non_affirmes_pos(Fs, Contexte, Es) :-
    verifie(Contexte-entites, Es \== []),
    forall(( member(E, Es), assertion_de(Fs, E, Cle, A) ),
           ( qualif(Fs, A, q(Pol, Mod, _)), assertion(Contexte-Cle-Pol-Mod == Contexte-Cle-pos-non_affirme) )).

% règle (3) : non_affirme ; une assertion déjà niée sans l'option le reste (I-b), aucune n'est niée par l'option
non_affirmes(F0, Fs, Contexte, Es) :-
    verifie(Contexte-entites, Es \== []),
    forall(( member(E, Es), assertion_de(Fs, E, Cle, A) ),
           ( qualif(Fs, A, q(Pol, Mod, _)),
             (   assertion_de(F0, E, Cle, A0), qualif(F0, A0, q(neg, _, _))
             ->  assertion(Contexte-Cle-Pol == Contexte-Cle-neg)
             ;   assertion(Contexte-Cle-Pol-Mod == Contexte-Cle-pos-non_affirme) ) )).

% la qualification des entités, noms et propriétés d'un mot ne change pas avec l'option
inchanges(F0, Fs, Contexte, Es) :-
    verifie(Contexte-entites, Es \== []),
    forall(( member(E, Es), assertion_de(Fs, E, Cle, A) ),
           ( qualif(Fs, A, Q),
             verifie(Contexte-Cle, assertion_de(F0, E, Cle, _)),
             forall(assertion_de(F0, E, Cle, A0),
                    ( qualif(F0, A0, Q0) -> assertion(Contexte-Cle-Q == Contexte-Cle-Q0) ; true )) )).

option_i(identites).
option_i(deux).

es_mots(Fs, Id, Mots, Es) :-
    findall(E, ( member(M, Mots), sur_mot(Fs, Id, M, E) ), L), sort(L, Es),
    forall(member(M, Mots), verifie(Id-mot(M), sur_mot(Fs, Id, M, _))).
es_sujet(_, _, aucun, []) :- !.
es_sujet(Fs, Id, S, Es) :- es_mots(Fs, Id, [S], Es).

% =====================================================================================================================
% (1) Héritage des marques non affirmatives
% =====================================================================================================================

% herite(Id, Marque, Sujet, Nom1, Nom2) : aucune coréférence
herite(h_may_en,          aux_modal,    figure,     'George',   'Michael').     % exemple de la spécification
herite(h_might_en,        aux_modal,    man,        'George',   'Michael').
herite(h_could_en,        aux_modal,    woman,      'Margaret', 'Catherine').
herite(h_maysans_en,      aux_modal,    figure,     'George',   'Michael').     % conjoint sans copule propre
herite(h_may2_en,         aux_modal,    figure,     'George',   'Michael').     % les deux prédicats ont « may »
herite(h_would_en,        aux_would,    figure,     'George',   'Michael').
herite(h_ifit_en,         mark,         aucun,      'George',   'Michael').     % exemple de la spécification (pronom)
herite(h_if_en,           mark,         figure,     'George',   'Michael').
herite(h_if3_en,          mark,         man,        'George',   'Michael').
herite(h_perhaps_en,      modalite_P,   figure,     'George',   'Michael').
herite(h_perhaps2_en,     modalite_P,   figure,     'George',   'Michael').
herite(h_probably_en,     modalite_P,   figure,     'George',   'Michael').
herite(h_cnd_fr,          mood_cnd,     personnage, 'Georges',  'Michel').      % Cnd sur les deux copules
herite(h_cndP_fr,         mood_cnd,     personnage, 'Georges',  'Michel').      % Cnd sur P seul : héritage
herite(h_cndsans_fr,      mood_cnd,     personnage, 'Georges',  'Michel').
herite(h_si_fr,           mark,         personnage, 'Georges',  'Antoine').
herite(h_sub_fr,          mood_sub,     personnage, 'Georges',  'Michel').
herite(h_sub2_fr,         mood_sub,     personnage, 'Georges',  'Michel').
herite(h_peutetre_fr,     modalite_P,   personnage, 'Georges',  'Michel').
herite(h_peutetre2_fr,    mark,         personnage, 'Georges',  'Michel').
herite(h_probablement_fr, modalite_P,   personnage, 'Georges',  'Michel').
% la condition se vérifie aussi sur le prédicat coordonné
herite(h_conjmay_en,      sur_coordonne, figure,    'George',   'Michael').

% temoin(Id, Sujet, Nom1, Nom2) : les mêmes phrases sans la marque ; la coréférence vers le second existe
temoin(t_but_en,   figure,     'George',  'Michael').
temoin(t_but2_en,  man,        'George',  'Michael').
temoin(t_mais_fr,  personnage, 'Georges', 'Michel').
temoin(t_mais2_fr, personnage, 'Georges', 'Antoine').

:- begin_tests(portee014_1_heritage, [setup(installer), cleanup(ranger)]).

test(temoin_coreference, [forall(( temoin(Id, S, _, N2), option_i(O) ))]) :-
    lire(O, Id, Fs), es_sujet(Fs, Id, S, Ss), es_mots(Fs, Id, [N2], E2),
    affirmes(Fs, Id-O, E2), avec_lien(Fs, Id-O, Ss, E2).

test(aucune_coreference, [forall(( herite(Id, _, S, N1, N2), option_i(O) ))]) :-
    lire(O, Id, Fs), es_sujet(Fs, Id, S, Ss), es_mots(Fs, Id, [N1], E1), es_mots(Fs, Id, [N2], E2),
    sans_lien(Fs, Id-O-sujet_second, Ss, E2), sans_lien(Fs, Id-O-sujet_premier, Ss, E1),
    sans_lien(Fs, Id-O-entre, E1, E2).

:- end_tests(portee014_1_heritage).

% =====================================================================================================================
% (2) Le conjoint qui porte sa propre marque non affirmative
% =====================================================================================================================

% modal(Id, Sujet, NomAffirme, NomModal)
modal(m_perhaps_en,          figure,     'George',    'Michael').          % exemple de la spécification
modal(m_perhaps2_en,         man,        'George',    'Michael').
modal(m_possibly_en,         figure,     'George',    'Michael').
modal(m_probably_en,         man,        'Anthony',   'George').
modal(m_maybe_en,            figure,     'George',    'Michael').
modal(m_perhaps3_en,         woman,      'Margaret',  'Catherine').
modal(m_also_en,             figure,     'George',    'Michael').
modal(m_virg_en,             figure,     'George',    'Michael').
modal(m_apparently_en,       figure,     'George',    'Michael').
modal(m_possibly2_en,        figure,     'Michael',   'Anthony').
modal(m_peutetre_fr,         personnage, 'Georges',   'Michel').           % exemple de la spécification
modal(m_peutetre2_fr,        personnage, 'Georges',   'Michel').
modal(m_virg_fr,             personnage, 'Georges',   'Michel').
modal(m_probablement_fr,     personnage, 'Georges',   'Michel').
modal(m_probablement2_fr,    homme,      'Antoine',   'Georges').
modal(m_vraisemblablement_fr, personnage, 'Georges',  'Michel').
modal(m_autrefois_fr,        personnage, 'Georges',   'Michel').
modal(m_peutetre3_fr,        personnage, 'Michel',    'Antoine').

% sans marque : les deux groupes sont affirmés
deux_affirmes(d_and_en,   figure,     'George',  'Michael').
deux_affirmes(d_also_en,  figure,     'George',  'Michael').
deux_affirmes(d_et_fr,    personnage, 'Georges', 'Michel').
deux_affirmes(d_aussi_fr, personnage, 'Georges', 'Michel').

% le prédicat coordonné marqué ne compte pas parmi les groupes affirmés : P garde la coréférence
coord_marque(c_may_en,      figure,     'George',  'Michael').
coord_marque(c_might_en,    figure,     'George',  'Michael').
coord_marque(c_would_en,    figure,     'George',  'Michael').
coord_marque(c_serait_fr,   personnage, 'Georges', 'Michel').
coord_marque(c_pourrait_fr, personnage, 'Georges', 'Michel').

:- begin_tests(portee014_2_conjoint_modal, [setup(installer), cleanup(ranger)]).

test(premier_affirme_et_coreferent, [forall(( modal(Id, S, N1, _), option_i(O) ))]) :-
    lire(O, Id, Fs), es_sujet(Fs, Id, S, Ss), es_mots(Fs, Id, [N1], E1),
    affirmes(Fs, Id-O, Ss), affirmes(Fs, Id-O, E1), avec_lien(Fs, Id-O, Ss, E1).
test(second_non_affirme_jamais_neg, [forall(( modal(Id, _, _, N2), option_i(O) ))]) :-
    lire(O, Id, Fs), es_mots(Fs, Id, [N2], E2), non_affirmes_pos(Fs, Id-O, E2).
test(second_sans_coreference, [forall(( modal(Id, S, N1, N2), option_i(O) ))]) :-
    lire(O, Id, Fs), es_sujet(Fs, Id, S, Ss), es_mots(Fs, Id, [N1], E1), es_mots(Fs, Id, [N2], E2),
    append(Ss, E1, Autres), sans_lien(Fs, Id-O, Autres, E2).

test(temoin_sans_marque_affirmes, [forall(( deux_affirmes(Id, S, N1, N2), option_i(O) ))]) :-
    lire(O, Id, Fs), es_sujet(Fs, Id, S, Ss), es_mots(Fs, Id, [N1], E1), es_mots(Fs, Id, [N2], E2),
    affirmes(Fs, Id-O, Ss), affirmes(Fs, Id-O, E1), affirmes(Fs, Id-O, E2).

test(predicat_marque_premier_coreferent, [forall(( coord_marque(Id, S, N1, _), option_i(O) ))]) :-
    lire(O, Id, Fs), es_sujet(Fs, Id, S, Ss), es_mots(Fs, Id, [N1], E1), avec_lien(Fs, Id-O, Ss, E1).
test(predicat_marque_second_sans_coreference, [forall(( coord_marque(Id, S, N1, N2), option_i(O) ))]) :-
    lire(O, Id, Fs), es_sujet(Fs, Id, S, Ss), es_mots(Fs, Id, [N1], E1), es_mots(Fs, Id, [N2], E2),
    append(Ss, E1, Autres), sans_lien(Fs, Id-O, Autres, E2).

% « Les trois règles ne valent que sous l'option » : sous oeuvre_sujet seule, rien ne change pour le conjoint
test(hors_option_inchange, [forall(modal(Id, _, _, N2))]) :-
    lire(sans, Id, F0), lire(oeuvre, Id, Fs), es_mots(Fs, Id, [N2], E2), inchanges(F0, Fs, Id, E2).

:- end_tests(portee014_2_conjoint_modal).

% =====================================================================================================================
% (3) Le membre nié rattaché par acl, appos ou conj
% =====================================================================================================================

% nie_nom(Id, Sujet, NomAffirme, MotsNies) : sujet nominal, les conditions de I-a tiennent pour le nom affirmé
nie_nom(n_cavalier_fr,   cavalier,   'Georges',   ['Michel']).               % acl, cop
nie_nom(n_femme_fr,      femme,      'Catherine', ['Marguerite']).           % acl, aux:pass
nie_nom(n_principal_fr,  personnage, 'Georges',   ['Michel']).               % acl, aux:pass
nie_nom(n_conj_fr,       personnage, 'Georges',   ['Michel']).               % conj
nie_nom(n_knight_en,     knight,     'George',    ['Michael']).              % appos, never
nie_nom(n_statue_en,     statue,     'George',    ['Michael']).
nie_nom(n_woman_en,      woman,      'Catherine', ['Margaret']).
nie_nom(n_figure_en,     figure,     'George',    ['Michael']).
nie_nom(n_man_en,        man,        'Anthony',   ['George']).
nie_nom(n_woman2_en,     woman,      'Margaret',  ['Catherine']).
nie_nom(n_definitely_en, figure,     'George',    ['Michael']).              % conj, autre adverbe
nie_nom(n_certainly_en,  figure,     'George',    ['Michael']).              % appos, autre adverbe
nie_nom(n_archange_en,   figure,     'George',    [archangel, 'Michael']).   % appos, nom commun porteur
nie_nom(n_archange2_en,  figure,     'George',    [archangel, 'Michael']).
nie_nom(n_archange3_en,  figure,     'George',    [archangel, 'Michael']).   % conj
nie_nom(n_archange4_en,  figure,     'George',    [archangel, 'Michael']).

% sujet pronominal, ou groupe qui n'est pas attribut : aucune coréférence vers Georges n'est attendue
nie_sans_sujet(n_cest_fr,       'Georges', ['Michel']).      % exemple de la spécification (acl)
nie_sans_sujet(n_cestjamais_fr, 'Georges', ['Michel']).
nie_sans_sujet(n_cest2_fr,      'Antoine', ['Georges']).
nie_sans_sujet(n_disloque_fr,   'Georges', ['Michel']).
nie_sans_sujet(n_it_en,         'George',  ['Michael']).
nie_sans_sujet(n_tableau_fr,    'Georges', ['Michel']).      % non attribut : « représente ... , pas ... »

% 0.15 : « tout groupe de désignation, attribut ou non »
nie_sans_sujet(q_r_tab2_fr,     'Antoine',  ['Georges']).    % montre ... , pas ... (acl)
nie_sans_sujet(q_r_tab3_fr,     'Georges',  ['Michel']).     % montre ... , jamais ... (acl sur le nom)
nie_sans_sujet(q_e2,            'George',   ['Michael']).    % shows ... , never ... (appos)
nie_sans_sujet(q_e3,            'George',   ['Michael']).    % represents
nie_sans_sujet(q_e4,            'Margaret', ['Catherine']).

% limite : avec une particule de focalisation, ce n'est pas un membre nié
focalise(f_seulement_fr,  ['Michel']).
focalise(f_seulement2_fr, ['Michel']).
focalise(f_just_en,       ['Michael']).
focalise(f_only_en,       ['Michael']).
focalise(f_neveronly_en,  ['Michael']).

cas_nie(Id, N1, N2s) :- nie_nom(Id, _, N1, N2s).
cas_nie(Id, N1, N2s) :- nie_sans_sujet(Id, N1, N2s).

:- begin_tests(portee014_3_membre_nie, [setup(installer), cleanup(ranger)]).

test(nie_non_affirme, [forall(( cas_nie(Id, _, N2s), option_i(O) ))]) :-
    lire(sans, Id, F0), lire(O, Id, Fs), es_mots(Fs, Id, N2s, E2), non_affirmes(F0, Fs, Id-O, E2).
test(nie_sans_coreference_avec_le_membre_affirme, [forall(( cas_nie(Id, N1, N2s), option_i(O) ))]) :-
    lire(O, Id, Fs), es_mots(Fs, Id, [N1], E1), es_mots(Fs, Id, N2s, E2), sans_lien(Fs, Id-O, E1, E2).
test(nie_sans_coreference_avec_le_sujet, [forall(( nie_nom(Id, S, _, N2s), option_i(O) ))]) :-
    lire(O, Id, Fs), es_sujet(Fs, Id, S, Ss), es_mots(Fs, Id, N2s, E2), sans_lien(Fs, Id-O, Ss, E2).
test(premier_affirme, [forall(( cas_nie(Id, N1, _), option_i(O) ))]) :-
    lire(O, Id, Fs), es_mots(Fs, Id, [N1], E1), affirmes(Fs, Id-O, E1).
test(premier_coreferent, [forall(( nie_nom(Id, S, N1, _), option_i(O) ))]) :-
    lire(O, Id, Fs), es_sujet(Fs, Id, S, Ss), es_mots(Fs, Id, [N1], E1),
    affirmes(Fs, Id-O, Ss), avec_lien(Fs, Id-O, Ss, E1).

test(focalisation_pas_un_membre_nie, [forall(( focalise(Id, N2s), option_i(O) ))]) :-
    lire(sans, Id, F0), lire(O, Id, Fs), es_mots(Fs, Id, N2s, E2), inchanges(F0, Fs, Id-O, E2).

test(temoin_apposition_sans_negation, [forall(option_i(O))]) :-
    lire(O, s_appos_fr, Fs), es_mots(Fs, s_appos_fr, ['Georges'], E1), es_mots(Fs, s_appos_fr, ['Michel'], E2),
    affirmes(Fs, O, E1), affirmes(Fs, O, E2).

test(hors_option_inchange, [forall(cas_nie(Id, _, N2s))]) :-
    lire(sans, Id, F0), lire(oeuvre, Id, Fs), es_mots(Fs, Id, N2s, E2), inchanges(F0, Fs, Id, E2).

:- end_tests(portee014_3_membre_nie).

% témoin de la règle (3) hors attribut : sans négation, les deux membres restent affirmés
representes(q_r_tab_et_fr, 'Georges', 'Michel').
representes(q_r_tab_et_en, 'George',  'Michael').

:- begin_tests(portee015_3_non_attribut, [setup(installer), cleanup(ranger)]).
test(temoin_sans_negation_affirmes, [forall(( representes(Id, N1, N2), option_i(O) ))]) :-
    lire(O, Id, Fs), es_mots(Fs, Id, [N1], E1), es_mots(Fs, Id, [N2], E2),
    affirmes(Fs, Id-O, E1), affirmes(Fs, Id-O, E2).
:- end_tests(portee015_3_non_attribut).

% =====================================================================================================================
% (4) Le groupe disjonctif
% =====================================================================================================================

% disjonctif(Id, Sujet, Nom1, Nom2) : aucune identité
disjonctif(q_o_fr,     personnage, 'Georges',  'Michel').       % exemple de la spécification
disjonctif(q_o_en,     figure,     'George',   'Michael').      % exemple de la spécification
disjonctif(q_o_nu_fr,  personnage, 'Georges',  'Michel').
disjonctif(q_o_per_en, figure,     'George',   'Michael').
disjonctif(q_o2_fr,    homme,      'Antoine',  'Georges').
disjonctif(q_o2_en,    man,        'Anthony',  'George').
disjonctif(q_o3_en,    woman,      'Margaret', 'Catherine').
disjonctif(q_o4_fr,    personnage, 'Georges',  'Michel').       % avec virgule
disjonctif(q_o4_en,    figure,     'George',   'Michael').
% limite : le groupe n'est pas attribut
disjonctif(q_o_tab_fr, aucun,      'Georges',  'Michel').
disjonctif(q_o_tab_en, aucun,      'George',   'Michael').

% témoins : la coréférence vers le premier existe (seul ; puis « et peut-être », règle (2), à côté de « ou peut-être » ;
% puis « ou » hors du groupe, qui n'introduit aucun conjoint du groupe)
temoin4(q_o_seul_fr, personnage, 'Georges').
temoin4(q_o_seul_en, figure,     'George').
temoin4(q_o_et_fr,   personnage, 'Georges').
temoin4(q_o_et_en,   figure,     'George').
temoin4(q_o_arme_fr, personnage, 'Georges').
temoin4(q_o_arme_en, figure,     'George').

% le conjoint disjoint qui porte un adverbe modal reste soumis à la règle (2)
disjonctif_modal(q_o_fr, 'Michel').
disjonctif_modal(q_o_per_en, 'Michael').
disjonctif_modal(q_o2_en, 'George').

:- begin_tests(portee015_4_disjonction, [setup(installer), cleanup(ranger)]).

test(aucune_coreference, [forall(( disjonctif(Id, S, N1, N2), option_i(O) ))]) :-
    lire(O, Id, Fs), es_sujet(Fs, Id, S, Ss), es_mots(Fs, Id, [N1], E1), es_mots(Fs, Id, [N2], E2),
    sans_lien(Fs, Id-O-sujet_premier, Ss, E1), sans_lien(Fs, Id-O-sujet_second, Ss, E2),
    sans_lien(Fs, Id-O-entre, E1, E2).

test(temoin_coreference, [forall(( temoin4(Id, S, N1), option_i(O) ))]) :-
    lire(O, Id, Fs), es_sujet(Fs, Id, S, Ss), es_mots(Fs, Id, [N1], E1),
    affirmes(Fs, Id-O, E1), avec_lien(Fs, Id-O, Ss, E1).

test(disjoint_modal_non_affirme, [forall(( disjonctif_modal(Id, N2), option_i(O) ))]) :-
    lire(O, Id, Fs), es_mots(Fs, Id, [N2], E2), non_affirmes_pos(Fs, Id-O, E2).

test(hors_option_inchange, [forall(disjonctif(Id, _, N1, N2))]) :-
    lire(sans, Id, F0), lire(oeuvre, Id, Fs), es_mots(Fs, Id, [N1, N2], Es), inchanges(F0, Fs, Id, Es),
    paires_coref(F0, P0), paires_coref(Fs, P), verifie(Id-coref, P == P0).

:- end_tests(portee015_4_disjonction).

% =====================================================================================================================
% Le générateur (analyses faites à la main, dans la forme d'UDPipe), graine fixée et graine variable
% OEDIPAMAAS_GRAINE_PORTEE
% =====================================================================================================================

% jetons j(Etiquette, Forme, Lemme, Categorie, Traits, EtiquetteDeTete, Relation)
numeroter(Js, Ws) :-
    findall(E, member(j(E, _, _, _, _, _, _), Js), Es),
    maplist(numero(Es), Js, Ws).
numero(Es, j(_, F, L, C, Tr, H, R), w(F, L, C, Tr, I, R)) :-
    ( H == racine -> I = 0 ; once(nth1(I, Es, H)) ).

texte_de(Ws, Texte) :-
    maplist([w(F, _, _, _, _, _), F]>>true, Ws, Fs), atomic_list_concat(Fs, ' ', A), atom_string(A, Texte).

lire_w(Os, La, Ws, Texte, Fs) :-
    phrase_main(Ws, Texte, 0, _, P), lire_analyse(Os, La, description-par_construction, Texte, [P], Fs).

es_de(Fs, Texte, Mot, Es) :-
    atom_length(Mot, L),
    findall(E, ( sub_atom(Texte, D, L, _, Mot), Fin is D + L,
                 ( D =:= 0 -> true ; D1 is D - 1, sub_atom(Texte, D1, 1, _, ' ') ),
                 ( sub_atom(Texte, Fin, 1, _, C) -> C == ' ' ; true ),
                 member(entite(E, _, Pa), Fs), memberchk(passage(Pa, D2, F2), Fs), D2 < Fin, D < F2 ), Es0),
    sort(Es0, Es).

sujet(fr, nom('Ce', personnage)). sujet(fr, nom('La', femme)). sujet(fr, nom('Cet', homme)). sujet(fr, pronom).
sujet(en, nom('This', figure)).   sujet(en, nom('The', woman)). sujet(en, nom('The', man)).  sujet(en, pronom).
saint_de(fr, saint, 'Georges'). saint_de(fr, sainte, 'Marguerite'). saint_de(fr, saint, 'Michel').
saint_de(fr, sainte, 'Catherine'). saint_de(fr, saint, 'Antoine').
saint_de(en, 'Saint', 'George'). saint_de(en, 'Saint', 'Margaret'). saint_de(en, 'Saint', 'Michael').
saint_de(en, 'Saint', 'Catherine'). saint_de(en, 'Saint', 'Anthony').
paire(La, T1, N1, T2, N2) :-
    findall(T-N, saint_de(La, T, N), L), random_permutation(L, [T1-N1, T2-N2|_]).
tirer_sujet(La, Su) :- findall(S, sujet(La, S), Ss), random_member(Su, Ss).

jetons_sujet(fr, pronom, R, [j(s, 'Ce', ce, 'PRON', [], p1, R)]) :- !.
jetons_sujet(en, pronom, R, [j(s, 'This', this, 'PRON', [], p1, R)]) :- !.
jetons_sujet(_, nom(D, S), R, [j(det, D, D, 'DET', [], s, det), j(s, S, S, 'NOUN', [], p1, R)]).

% la copule du prédicat : Mood ∈ ind | cnd | sub
copule(fr, ind, est, ['Mood'='Ind']).  copule(fr, cnd, serait, ['Mood'='Cnd']). copule(fr, sub, soit, ['Mood'='Sub']).
copule(en, ind, is, ['Mood'='Ind']).   copule(en, inf, be, ['VerbForm'='Inf']).

% forme du groupe prédicatif : fr « copule » (ADJ, flat:name) ou « passif » (VERB, xcomp) ; en « titre » (flat)
forme(fr, F) :- random_member(F, [copule, passif]).
forme(en, titre).
rel_cop(passif, 'aux:pass') :- !.
rel_cop(_, cop).
tete_nom(passif, 'VERB', xcomp).
tete_nom(copule, 'ADJ', 'flat:name').
tete_nom(titre, 'PROPN', flat).
groupe(Forme, T-N, P, Nm, H, R, [j(P, T, T, C, [], H, R), j(Nm, N, N, 'PROPN', [], P, RN)]) :- tete_nom(Forme, C, RN).

nier(fr, nie, P, [j(ne, ne, ne, 'ADV', [], P, advmod)], [j(pas, pas, pas, 'ADV', [], P, advmod)]).
nier(en, nie, P, [], [j(pas, not, not, 'PART', [], P, advmod)]).
nier(_, affirme, _, [], []).

% -- (1) héritage : P nié et marqué, prédicat coordonné ou conjoint corrigé ----------------------------------------------

% Marque : aucune (témoin) | modal (en) | mark | cnd | sub (fr) | adv | sur_coordonne
marque_de(fr, M) :- random_member(M, [aucune, mark, cnd, sub, adv, sur_coordonne]).
marque_de(en, M) :- random_member(M, [aucune, modal, mark, adv, sur_coordonne]).

tirer_h(h(La, Su, Marque, Forme2, Fo1, Fo2, Adv, Modal, S1, S2)) :-
    random_member(La, [fr, en]), tirer_sujet(La, Su), marque_de(La, Marque),
    ( Marque == sur_coordonne -> Forme2 = propre ; random_member(Forme2, [propre, sans_copule]) ),
    forme(La, Fo1), forme(La, Fo2),
    ( La == fr -> random_member(Adv, ['peut-être', probablement]) ; random_member(Adv, [perhaps, probably, possibly]) ),
    random_member(Modal, [may, might, could]),
    paire(La, T1, N1, T2, N2), S1 = T1-N1, S2 = T2-N2.

% la copule de P et les marques portées par P
copule_P(fr, cnd, _, Fo, [j(c1, F, 'être', 'AUX', Tr, p1, R)]) :- !, copule(fr, cnd, F, Tr), rel_cop(Fo, R).
copule_P(fr, sub, _, Fo, [j(c1, F, 'être', 'AUX', Tr, p1, R)]) :- !, copule(fr, sub, F, Tr), rel_cop(Fo, R).
copule_P(fr, _, _, Fo, [j(c1, F, 'être', 'AUX', Tr, p1, R)]) :- !, copule(fr, ind, F, Tr), rel_cop(Fo, R).
copule_P(en, _, _, _, [j(c1, F, be, 'AUX', Tr, p1, cop)]) :- copule(en, ind, F, Tr).

phrase_h(h(La, Su, Marque, Forme2, Fo1, Fo2, Adv, Modal, S1, S2), Ws) :-
    ( Fo1 == passif -> RS = 'nsubj:pass' ; RS = nsubj ),
    jetons_sujet(La, Su, RS, Sj),
    ( Marque == mark
    -> ( La == fr -> M = [j(mk, 'Si', si, 'SCONJ', [], p1, mark)] ; M = [j(mk, 'If', if, 'SCONJ', [], p1, mark)] )
    ;  M = [] ),
    nier(La, nie, p1, Ne, Pas),
    ( Marque == modal -> Aux = [j(mod, Modal, Modal, 'AUX', [], p1, aux)], copule(en, inf, Fb, Trb),
                         Cop = [j(c1, Fb, be, 'AUX', Trb, p1, cop)]
    ;  Aux = [], copule_P(La, Marque, Modal, Fo1, Cop) ),
    ( Marque == adv -> A = [j(adv, Adv, Adv, 'ADV', [], p1, advmod)] ; A = [] ),
    ( La == fr -> append([Ne, Cop, A, Pas], Avant) ; append([Aux, A, Cop, Pas], Avant) ),
    % en anglais sans modal : « is perhaps not » ; avec modal : « may not be »
    ( La == en, Marque == modal -> append([Aux, Pas, Cop], Avant1) ; Avant1 = Avant ),
    groupe(Fo1, S1, p1, n1, racine, root, G1),
    ( La == fr -> Cc = j(cc, mais, mais, 'CCONJ', [], p2, cc) ; Cc = j(cc, but, but, 'CCONJ', [], p2, cc) ),
    second_h(La, Marque, Forme2, Fo2, Modal, Second),
    groupe(Fo2, S2, p2, n2, p1, conj, G2),
    append([M, Sj, Avant1, G1, [Cc], Second, G2, [j(pt, '.', '.', 'PUNCT', [], p1, punct)]], Js),
    numeroter(Js, Ws).

second_h(_, _, sans_copule, _, _, []) :- !.
second_h(fr, sur_coordonne, propre, Fo, _, [j(c2, serait, 'être', 'AUX', ['Mood'='Cnd'], p2, R)]) :- !, rel_cop(Fo, R).
second_h(en, sur_coordonne, propre, _, Modal,
         [j(mod2, Modal, Modal, 'AUX', [], p2, aux), j(c2, be, be, 'AUX', ['VerbForm'='Inf'], p2, cop)]) :- !.
second_h(en, modal, propre, _, _, [j(c2, be, be, 'AUX', ['VerbForm'='Inf'], p2, cop)]) :- !.
second_h(fr, _, propre, Fo, _, [j(c2, est, 'être', 'AUX', ['Mood'='Ind'], p2, R)]) :- !, rel_cop(Fo, R).
second_h(en, _, propre, _, _, [j(c2, is, be, 'AUX', ['Mood'='Ind'], p2, cop)]).

verifier_h(C) :-
    C = h(La, Su, Marque, _, _, _, _, _, _-N1, _-N2),
    phrase_h(C, Ws), texte_de(Ws, T),
    forall(option_i(O),
           ( options_de_nom(O, Os), lire_w(Os, La, Ws, T, Fs),
             es_de(Fs, T, N1, E1), es_de(Fs, T, N2, E2),
             ( Su = nom(_, S) -> es_de(Fs, T, S, Ss), verifie(C-sujet, Ss \== []) ; Ss = [] ),
             verifie(C-groupes, ( E1 \== [], E2 \== [] )),
             (   Marque == aucune
             ->  affirmes(Fs, C-T-O, E2), ( Ss == [] -> true ; avec_lien(Fs, C-T-O, Ss, E2) ),
                 sans_lien(Fs, C-T-O-premier, Ss, E1)
             ;   sans_lien(Fs, C-T-O-second, Ss, E2), sans_lien(Fs, C-T-O-premier, Ss, E1),
                 sans_lien(Fs, C-T-O-entre, E1, E2) ) )).

% -- (2) conjoint avec ou sans adverbe modal ------------------------------------------------------------------------

adverbe_modal(fr, ['peut-être', possiblement, probablement, vraisemblablement, apparemment, traditionnellement,
                   autrefois, anciennement, jadis]).
adverbe_modal(en, [perhaps, possibly, maybe, probably, likely, apparently, traditionally, formerly, previously]).

% Attache : le conjoint pend à P ou au nom (fr, UDPipe) ; Tete : le conjoint est le titre ou le nom (en)
tirer_m(m(La, Su, Adv, Fo, Attache, Tete, Virgule, S1, S2)) :-
    random_member(La, [fr, en]), tirer_sujet(La, Su), forme(La, Fo),
    adverbe_modal(La, L), random_member(Adv, [aucun, aucun, aucun|L]),
    ( La == fr -> random_member(Attache, [p1, n1]), Tete = titre
    ;  Attache = p1, random_member(Tete, [titre, nom]) ),
    random_member(Virgule, [oui, non]),
    paire(La, T1, N1, T2, N2), S1 = T1-N1, S2 = T2-N2.

phrase_m(m(La, Su, Adv, Fo, Attache, Tete, Virgule, S1, T2-N2), Ws) :-
    ( Fo == passif -> RS = 'nsubj:pass' ; RS = nsubj ),
    jetons_sujet(La, Su, RS, Sj),
    copule_P(La, ind, _, Fo, Cop),
    groupe(Fo, S1, p1, n1, racine, root, G1),
    ( La == fr -> F = et ; F = and ),
    ( Virgule == oui -> V = [j(v, ',', ',', 'PUNCT', [], p2, punct)] ; V = [] ),
    Cc = j(cc, F, F, 'CCONJ', [], p2, cc),
    ( Adv == aucun -> A = [] ; A = [j(adv, Adv, Adv, 'ADV', [], p2, advmod)] ),
    ( Tete == nom
    -> G2 = [j(t2, T2, T2, 'PROPN', [], p2, compound), j(p2, N2, N2, 'PROPN', [], Attache, conj)]
    ;  groupe(Fo, T2-N2, p2, n2, Attache, conj, G2) ),
    append([Sj, Cop, G1, V, [Cc], A, G2, [j(pt, '.', '.', 'PUNCT', [], p1, punct)]], Js),
    numeroter(Js, Ws).

verifier_m(C) :-
    C = m(La, Su, Adv, _, _, _, _, _-N1, _-N2),
    phrase_m(C, Ws), texte_de(Ws, T),
    forall(option_i(O),
           ( options_de_nom(O, Os), lire_w(Os, La, Ws, T, Fs),
             es_de(Fs, T, N1, E1), es_de(Fs, T, N2, E2),
             ( Su = nom(_, S) -> es_de(Fs, T, S, Ss), affirmes(Fs, C-T-O-sujet, Ss) ; Ss = [] ),
             affirmes(Fs, C-T-O-premier, E1),
             (   Adv == aucun
             ->  affirmes(Fs, C-T-O-second, E2)
             ;   non_affirmes_pos(Fs, C-T-O-second, E2),
                 append(Ss, E1, Autres), sans_lien(Fs, C-T-O-second, Autres, E2),
                 ( Ss == [] -> true ; avec_lien(Fs, C-T-O-premier, Ss, E1) ) ) )).

% -- (3) membre nié ----------------------------------------------------------------------------------------------------

particule(fr, P) :- random_member(P, [seulement, uniquement]).
particule(en, P) :- random_member(P, [only, just, merely]).
negateur(fr, N) :- random_member(N, [pas, jamais]).
negateur(en, N) :- random_member(N, [never, not]).

% Rel : acl (fr, « saint » étiqueté VERB par UDPipe) | appos | conj ; Attache : p1 ou n1
tirer_n(n(La, Su, Neg, Rel, Attache, Focal, Fo, S1, S2)) :-
    random_member(La, [fr, en]), tirer_sujet(La, Su), forme(La, Fo), negateur(La, Neg),
    ( La == fr -> random_member(Rel, [acl, appos, conj]) ; random_member(Rel, [appos, conj]) ),
    random_member(Attache, [p1, n1]),
    particule(La, Pa), random_member(Focal, [non, non, non, oui(Pa)]),
    paire(La, T1, N1, T2, N2), S1 = T1-N1, S2 = T2-N2.

phrase_n(n(La, Su, Neg, Rel, Attache, Focal, Fo, S1, T2-N2), Ws) :-
    ( Fo == passif -> RS = 'nsubj:pass' ; RS = nsubj ),
    jetons_sujet(La, Su, RS, Sj),
    copule_P(La, ind, _, Fo, Cop),
    groupe(Fo, S1, p1, n1, racine, root, G1),
    ( Neg == not -> CatNeg = 'PART' ; CatNeg = 'ADV' ),
    ( Focal = oui(Pa) -> Foc = [j(foc, Pa, Pa, 'ADV', [], p2, advmod)] ; Foc = [] ),
    ( Rel == conj
    -> ( La == fr -> F = et ; F = and ), Cc = [j(cc, F, F, 'CCONJ', [], p2, cc)]
    ;  Cc = [] ),
    ( Rel == acl
    -> G2 = [j(p2, T2, T2, 'VERB', [], Attache, acl), j(n2, N2, N2, 'PROPN', [], p2, xcomp)]
    ;  La == fr
    -> G2 = [j(p2, T2, T2, 'PROPN', [], Attache, Rel), j(n2, N2, N2, 'PROPN', [], p2, 'flat:name')]
    ;  G2 = [j(p2, T2, T2, 'PROPN', [], Attache, Rel), j(n2, N2, N2, 'PROPN', [], p2, flat)] ),
    append([Sj, Cop, G1, [j(v, ',', ',', 'PUNCT', [], p2, punct)], Cc,
            [j(neg, Neg, Neg, CatNeg, [], p2, advmod)], Foc, G2, [j(pt, '.', '.', 'PUNCT', [], p1, punct)]], Js),
    numeroter(Js, Ws).

verifier_n(C) :-
    C = n(La, Su, _, _, _, Focal, _, _-N1, _-N2),
    phrase_n(C, Ws), texte_de(Ws, T),
    lire_w([], La, Ws, T, F0),
    forall(option_i(O),
           ( options_de_nom(O, Os), lire_w(Os, La, Ws, T, Fs),
             es_de(Fs, T, N1, E1), es_de(Fs, T, N2, E2),
             ( Su = nom(_, S) -> es_de(Fs, T, S, Ss), verifie(C-sujet, Ss \== []) ; Ss = [] ),
             (   Focal \== non
             ->  inchanges(F0, Fs, C-T-O-focalise, E2)
             ;   non_affirmes(F0, Fs, C-T-O-nie, E2),
                 append(Ss, E1, Autres), sans_lien(Fs, C-T-O-nie, Autres, E2),
                 affirmes(Fs, C-T-O-premier, E1),
                 ( Ss == [] -> true ; affirmes(Fs, C-T-O-sujet, Ss), avec_lien(Fs, C-T-O-premier, Ss, E1) ) ) )).

% -- (4) disjonction : les arbres de (2), avec « ou » / « or » ; témoin : « et » / « and » avec adverbe modal -------

tirer_o(o(K, m(La, Su, Adv, Fo, Attache, Tete, Virgule, S1, S2))) :-
    tirer_m(m(La, Su, Adv0, Fo, Attache, Tete, Virgule, S1, S2)),
    random_member(K, [ou, ou, et]),
    ( K == et, Adv0 == aucun -> adverbe_modal(La, L), random_member(Adv, L) ; Adv = Adv0 ).

conjonction(ou, fr, ou).
conjonction(ou, en, or).
phrase_o(o(K, M), Ws) :-
    M = m(La, _, _, _, _, _, _, _, _), phrase_m(M, Ws0),
    ( K == et -> Ws = Ws0
    ; conjonction(K, La, F), maplist(remplacer_cc(F), Ws0, Ws) ).
remplacer_cc(F, w(_, _, 'CCONJ', Tr, H, R), w(F, F, 'CCONJ', Tr, H, R)) :- !.
remplacer_cc(_, W, W).

verifier_o(C) :-
    C = o(K, m(La, Su, Adv, _, _, _, _, _-N1, _-N2)),
    phrase_o(C, Ws), texte_de(Ws, T),
    forall(option_i(O),
           ( options_de_nom(O, Os), lire_w(Os, La, Ws, T, Fs),
             es_de(Fs, T, N1, E1), es_de(Fs, T, N2, E2),
             ( Su = nom(_, S) -> es_de(Fs, T, S, Ss), verifie(C-sujet, Ss \== []) ; Ss = [] ),
             verifie(C-groupes, ( E1 \== [], E2 \== [] )),
             (   Adv == aucun -> true ; non_affirmes_pos(Fs, C-T-O-second, E2) ),
             (   K == ou
             ->  sans_lien(Fs, C-T-O-sujet_premier, Ss, E1), sans_lien(Fs, C-T-O-sujet_second, Ss, E2),
                 sans_lien(Fs, C-T-O-entre, E1, E2)
             ;   affirmes(Fs, C-T-O-premier, E1),
                 ( Ss == [] -> true ; avec_lien(Fs, C-T-O-temoin, Ss, E1) ) ) )).

% -- (3) hors attribut : « Le tableau représente saint Georges, pas saint Michel » ----------------------------------

% Neg : aucun (témoin) ou un mot de négation ; Focal seulement avec une négation
tirer_r(r(La, Neg, Rel, Attache, Focal, S1, S2)) :-
    random_member(La, [fr, en]),
    ( random_between(1, 4, 1) -> Neg = aucun ; negateur(La, Neg) ),
    ( La == fr -> random_member(Rel, [acl, appos, conj]) ; random_member(Rel, [appos, conj]) ),
    random_member(Attache, [p1, n1]),
    particule(La, Pa),
    ( Neg == aucun -> Focal = non ; random_member(Focal, [non, non, non, oui(Pa)]) ),
    paire(La, T1, N1, T2, N2), S1 = T1-N1, S2 = T2-N2.

verbe(fr, [j(det, 'Le', le, 'DET', [], s, det), j(s, tableau, tableau, 'NOUN', [], v, nsubj),
           j(v, 'représente', 'représenter', 'VERB', [], racine, root)], 'flat:name', et).
verbe(en, [j(det, 'The', the, 'DET', [], s, det), j(s, painting, painting, 'NOUN', [], v, nsubj),
           j(v, shows, show, 'VERB', [], racine, root)], flat, and).

phrase_r(r(La, Neg, Rel, Attache, Focal, T1-N1, T2-N2), Ws) :-
    verbe(La, Debut, Flat, Et),
    ( Neg == aucun -> Ng = []
    ; ( Neg == not -> Cat = 'PART' ; Cat = 'ADV' ), Ng = [j(neg, Neg, Neg, Cat, [], p2, advmod)] ),
    ( Focal = oui(Pa) -> Foc = [j(foc, Pa, Pa, 'ADV', [], p2, advmod)] ; Foc = [] ),
    ( Rel == conj -> Cc = [j(cc, Et, Et, 'CCONJ', [], p2, cc)] ; Cc = [] ),
    ( Rel == acl
    -> G2 = [j(p2, T2, T2, 'VERB', [], Attache, acl), j(n2, N2, N2, 'PROPN', [], p2, xcomp)]
    ;  G2 = [j(p2, T2, T2, 'PROPN', [], Attache, Rel), j(n2, N2, N2, 'PROPN', [], p2, Flat)] ),
    append([Debut, [j(p1, T1, T1, 'PROPN', [], v, obj), j(n1, N1, N1, 'PROPN', [], p1, Flat),
                    j(vg, ',', ',', 'PUNCT', [], p2, punct)], Cc, Ng, Foc, G2,
            [j(pt, '.', '.', 'PUNCT', [], v, punct)]], Js),
    numeroter(Js, Ws).

verifier_r(C) :-
    C = r(La, Neg, _, _, Focal, _-N1, _-N2),
    phrase_r(C, Ws), texte_de(Ws, T),
    lire_w([], La, Ws, T, F0),
    forall(option_i(O),
           ( options_de_nom(O, Os), lire_w(Os, La, Ws, T, Fs),
             es_de(Fs, T, N1, E1), es_de(Fs, T, N2, E2),
             verifie(C-groupes, ( E1 \== [], E2 \== [] )),
             (   Neg == aucun -> affirmes(Fs, C-T-O-premier, E1), affirmes(Fs, C-T-O-second, E2)
             ;   Focal \== non -> inchanges(F0, Fs, C-T-O-focalise, E2)
             ;   non_affirmes(F0, Fs, C-T-O-nie, E2), affirmes(Fs, C-T-O-premier, E1),
                 sans_lien(Fs, C-T-O-entre, E1, E2) ) )).

:- begin_tests(portee014_generateur, [setup(installer), cleanup(ranger)]).

graine(fixee, G) :- graine_fixee(G).
graine(variable, G) :- graine_variable(G).

test(heritage, [forall(graine(Nom, G))]) :-
    format(user_error, "générateur 0.14, héritage : graine ~w = ~w~n", [Nom, G]),
    set_random(seed(G)), forall(between(1, 200, _), ( tirer_h(C), verifier_h(C) )).
test(conjoint_modal, [forall(graine(Nom, G))]) :-
    format(user_error, "générateur 0.14, conjoint modal : graine ~w = ~w~n", [Nom, G]),
    set_random(seed(G)), forall(between(1, 200, _), ( tirer_m(C), verifier_m(C) )).
test(membre_nie, [forall(graine(Nom, G))]) :-
    format(user_error, "générateur 0.14, membre nié : graine ~w = ~w~n", [Nom, G]),
    set_random(seed(G)), forall(between(1, 200, _), ( tirer_n(C), verifier_n(C) )).
test(disjonction, [forall(graine(Nom, G))]) :-
    format(user_error, "générateur 0.15, disjonction : graine ~w = ~w~n", [Nom, G]),
    set_random(seed(G)), forall(between(1, 200, _), ( tirer_o(C), verifier_o(C) )).
test(membre_nie_non_attribut, [forall(graine(Nom, G))]) :-
    format(user_error, "générateur 0.15, membre nié hors attribut : graine ~w = ~w~n", [Nom, G]),
    set_random(seed(G)), forall(between(1, 200, _), ( tirer_r(C), verifier_r(C) )).
test(tirages_015_non_vides, [forall(graine(_, G))]) :-
    set_random(seed(G)),
    findall(La-K-A, ( between(1, 200, _), tirer_o(o(K, m(La, _, A0, _, _, _, _, _, _))),
                      ( A0 == aucun -> A = sans ; A = avec ) ), O0), sort(O0, Os),
    assertion(Os == [en-et-avec, en-ou-avec, en-ou-sans, fr-et-avec, fr-ou-avec, fr-ou-sans]),
    findall(La2-N-F, ( between(1, 200, _), tirer_r(r(La2, N0, _, _, F0, _, _)),
                       ( N0 == aucun -> N = sans ; N = avec ), ( F0 == non -> F = non ; F = oui ) ), R0), sort(R0, Rs),
    assertion(Rs == [en-avec-non, en-avec-oui, en-sans-non, fr-avec-non, fr-avec-oui, fr-sans-non]).
test(tirages_non_vides, [forall(graine(_, G))]) :-
    set_random(seed(G)),
    findall(La-M, ( between(1, 200, _), tirer_h(h(La, _, M, _, _, _, _, _, _, _)) ), H0), sort(H0, H),
    forall(( member(L1, [fr, en]), member(M1, [aucune, mark, adv, sur_coordonne]) ), assertion(memberchk(L1-M1, H))),
    assertion(( memberchk(fr-cnd, H), memberchk(fr-sub, H), memberchk(en-modal, H) )),
    findall(La2-A, ( between(1, 200, _), tirer_m(m(La2, _, A0, _, _, _, _, _, _)),
                     ( A0 == aucun -> A = sans ; A = avec ) ), M0), sort(M0, Ms),
    assertion(Ms == [en-avec, en-sans, fr-avec, fr-sans]),
    findall(La3-R-F, ( between(1, 200, _), tirer_n(n(La3, _, _, R, _, F0, _, _, _)),
                       ( F0 == non -> F = non ; F = oui ) ), N0), sort(N0, Ns),
    forall(( member(L3-R3, [fr-acl, fr-appos, fr-conj, en-appos, en-conj]), member(F3, [oui, non]) ),
           assertion(memberchk(L3-R3-F3, Ns))).

:- end_tests(portee014_generateur).
