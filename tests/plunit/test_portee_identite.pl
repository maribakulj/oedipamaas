/*  La portée, partie I : l'identité niée, sur les ASSERTIONS (coref, polarite, modalite, portee ; propriétés et
    événements du titre). docs/PORTEE_NEGATION_MODALITE.md 0.9, § « Mise en œuvre de I et III » et « Décisions de l'implémentation », option de sûreté
    OEDIPAMAAS_SURETE=identites. Tests écrits d'après la spécification seule, avant et sans l'implémentation : ils ne
    dépendent ni d'un K ni d'un analyseur (arbres réels d'UDPipe recopiés dans donnees_portee/arbres.pl).

    Les règles : I-a (attribut affirmé : coref), I-b (attribut nié : modalité non_affirme seulement), I-c (le sujet d'une
    copule garde ses qualificatifs), I-d (la sorte ne change pas), I-e (quand le groupe est attribut, le titre affirmé ne
    produit rien ; 0.8 : un titre nié reste), et la défaillance de la coréférence avec « case » (0.9 : et avec un adverbe de lieu).

    Les groupes « *_lecture_actuelle » fixent ce que le lecteur fait SANS l'option et doit continuer de faire.  */
:- use_module(aide_portee).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- encoding(utf8).

% cas_nie(Id, MotDuSujet ou aucun, MotsDuGroupe) : « Tests prescrits : I, cas niés » et « négation avec un autre adverbe »
cas_nie(neg_fr,      personnage, ['Georges']).
cas_nie(neg_en,      figure,     ['George']).
cas_nie(this_fr,     aucun,      ['Georges']).            % sujet pronom : pas d'entité, I-b s'applique quand même
cas_nie(this_en,     aucun,      ['George']).
cas_nie(il_fr,       aucun,      ['Georges']).
cas_nie(he_en,       aucun,      ['George']).
cas_nie(david_fr,    personnage, [roi, 'David']).         % « le roi David » a deux entités
cas_nie(david_en,    figure,     ['David']).
cas_nie(david2_en,   figure,     ['David']).            % « the king David »
cas_nie(ni_fr,       personnage, ['Georges', 'Michel']).
cas_nie(ni_en,       figure,     ['George', 'Michael']).
cas_nie(plus_fr,     personnage, ['Georges']).
cas_nie(nolonger_en, figure,     ['George']).
cas_nie(vraiment_fr, personnage, ['Georges']).
cas_nie(really_en,   figure,     ['George']).
cas_nie(reell_fr,    personnage, ['Georges']).
cas_nie(actually_en, figure,     ['George']).
cas_nie(certes_fr,   personnage, ['Georges']).
cas_nie(certainly_en, figure,    ['George']).
% focalisation présente mais non adjacente au mot de négation : I-b s'applique (cas limite de I-b)
cas_nie(seulfin_fr,  personnage, ['Georges']).
cas_nie(onlyfin_en,  figure,     ['George']).

% cas_affirme(Id, MotDuSujet, MotsDuGroupe) : « I, témoins positifs » ; coréférence attendue (I-a ou règle existante)
cas_affirme(aff_fr,    personnage, ['Georges']).
cas_affirme(aff_en,    figure,     ['George']).
cas_affirme(davida_fr, personnage, ['David']).
cas_affirme(davida_en, figure,     ['David']).
cas_affirme(davida2_en, figure,    ['David']).
cas_affirme(rep_fr,    personnage, ['Georges']).          % notice : I-a
cas_affirme(rep_en,    figure,     ['George']).
cas_affirme(seul_en,   figure,     ['George']).
cas_affirme(just_en,   figure,     ['George']).
cas_affirme(merely_en, figure,     ['George']).
% « pas seulement / pas uniquement » : UDPipe prend Georges pour racine et met nsubj, cop et « pas » sur « saint », son
% amod. 0.6 : les marques de l'attribut se cherchent sur tout le groupe ; I-b n'est pas retenu (focalisation), I-a vaut.
cas_affirme(seul_fr,   personnage, ['Georges']).
cas_affirme(uniq_fr,   personnage, ['Georges']).

% prepositions(Id, MotDuSujet, MotDuSaint) : « I, prépositions » (le groupe n'est pas attribut)
preposition(derriere_fr, dragon, 'Georges').
preposition(behind_en,   dragon, 'George').
preposition(devant_fr,   dragon, 'Georges').
preposition(near_en,     dragon, 'George').
preposition(avec_fr,     dragon, 'Georges').
preposition(with_en,     dragon, 'George').
preposition(jerome_fr,   lion,   'Jérôme').
preposition(jerome_en,   lion,   'Jerome').
preposition(luc_fr,      tableau, 'Luc').
preposition(luke_en,     painting, 'Luke').
% 0.7 : négatives réelles ; « derrière » (advmod) et « devant » (case) y tiennent à « saint », hors de P = le nom propre
preposition(ndr_fr,      personnage, 'Georges').
preposition(ndrd_fr,     dragon, 'Georges').
preposition(npder_fr,    lion,   'Jérôme').
preposition(npdev_fr,    moine,  'Jérôme').
preposition(ndr_en,      figure, 'George').
preposition(ndrd_en,     dragon, 'George').
negative_avec_lieu_ou_case(Id) :- memberchk(Id, [ndr_fr, ndrd_fr, npder_fr, npdev_fr, ndr_en, ndrd_en]).

% où la coréférence existante avec « case » apparaît sans l'option (défaut signalé à part par la spécification)
defaut_case(Id) :- memberchk(Id, [behind_en, devant_fr, near_en, avec_fr, with_en, jerome_fr, jerome_en, luc_fr, luke_en]).

% phrases que I ne touche pas : sorties identiques avec et sans l'option (I-d, hors de I, passif, propriété niée)
inchange(unsaint_fr). inchange(asaint_en).                                    % I-d, la sorte
inchange(rubens_fr). inchange(rubens_en). inchange(statue_en).                 % nom propre épithète, hors de I
% « saint Georges n'est pas armé » (arme_fr, armed_en) est hors de I : 0.8, aucun test ne fige sa lecture
inchange(peint_fr). inchange(painted_en).                                      % passif nié d'un vrai verbe
inchange(quiarme_fr). inchange(whoarmed_en).                                   % propriété niée de l'individu identifié

% où I-a ne s'applique pas : aucune coréférence AJOUTÉE (modal, Mood=Cnd, interrogative, advmod, pluriel, coordination)
sans_ajout(serait_fr). sans_ajout(serait_en). sans_ajout(peutetre_fr). sans_ajout(perhaps_en).
sans_ajout(peut_fr). sans_ajout(may_en). sans_ajout(quest_fr). sans_ajout(quest_en). sans_ajout(quest2_en).
sans_ajout(adv_fr). sans_ajout(adv_en). sans_ajout(plur_fr). sans_ajout(plur_en).
sans_ajout(coordsu_fr). sans_ajout(coordsu_en). sans_ajout(coordgr_fr). sans_ajout(coordgr_en).
sans_ajout(si_fr). sans_ajout(if_en).

% groupes attribut : le titre affirmé ne produit rien (I-e) ; un titre nié reste (0.8)
titre_attribut(Id) :-
    member(Id, [aff_fr, neg_fr, seulfin_fr, ni_fr, il_fr, mais_fr, puis_fr, serait_fr, peutetre_fr, adv_fr, rep_fr,
                coordgr_fr, plur_fr, seul_fr, uniq_fr, plus_fr, vraiment_fr, reell_fr, certes_fr]).

% les phrases où la lecture sans option porte un titre NIÉ sur un groupe attribut (0.8 : « I-e ne touche pas une assertion
% niée » ; il reste, avec ses qualificatifs et ses rôles)
titre_nie(neg_fr). titre_nie(seulfin_fr). titre_nie(ni_fr). titre_nie(mais_fr). titre_nie(puis_fr).

lemme_de_titre(saint). lemme_de_titre(sainte). lemme_de_titre(saindre). lemme_de_titre('Saint').
titre_produit(Fs, P) :- member(propriete(_, _, P, _), Fs), lemme_de_titre(P).
titre_produit(Fs, P) :- member(evenement(_, P, _), Fs), lemme_de_titre(P).
titre_assertion(Fs, P, A) :- member(propriete(A, _, P, _), Fs), lemme_de_titre(P).
titre_assertion(Fs, P, A) :- member(evenement(A, P, _), Fs), lemme_de_titre(P).

% les titres d'une lecture, sans les identifiants des propriétés : porteur, prédicat, qualificatifs ; les rôles des
% événements tirés d'un titre suivent
titre_qualifie(Fs, t(propriete(E), P, Q)) :- member(propriete(A, E, P, _), Fs), lemme_de_titre(P), qualif(Fs, A, Q).
titre_qualifie(Fs, t(evenement(V), P, Q)) :- member(evenement(V, P, _), Fs), lemme_de_titre(P), qualif(Fs, V, Q).
titres_nies(Fs, L) :-
    findall(T, ( titre_qualifie(Fs, T), T = t(_, _, q(neg, _, _)) ), L0),
    findall(r(V, R, E), ( member(t(evenement(V), _, _), L0), member(role(V, R, E), Fs) ), Rs),
    append(L0, Rs, L1), sort(L1, L).
titres_non_nies(Fs, L) :-
    findall(T, ( titre_qualifie(Fs, T), T = t(_, _, q(Pol, _, _)), Pol \== neg ), L0), sort(L0, L).

groupe_entites(Id, Fs, Mots, Es) :- entites_du_groupe(Fs, Id, Mots, Es).
sujet_entites(_, _, aucun, []) :- !.
sujet_entites(Id, Fs, Mot, Es) :- entites_du_mot(Fs, Id, Mot, Es).

% aucune coréférence (directe ou par transitivité) entre le sujet et le groupe
sans_lien(Fs, Sujets, Groupe) :-
    forall(( member(S, Sujets), member(G, Groupe), S \== G ),
           assertion(\+ lies(Fs, S, G))).
avec_lien(Fs, Sujets, Groupe) :- once(( member(S, Sujets), member(G, Groupe), lies(Fs, S, G) )).

% les assertions du groupe, repérées de façon stable d'une lecture à l'autre : l'entité, son nom, ses propriétés (par
% leur contenu : les identifiants des propriétés peuvent bouger quand I-e en retire une)
assertion_du_groupe(Fs, E, entite(E), E) :- memberchk(entite(E, _, _), Fs).
assertion_du_groupe(Fs, E, nom(E, N), A) :- member(nom(A, E, N, _), Fs).
assertion_du_groupe(Fs, E, propriete(E, P), A) :- member(propriete(A, E, P, _), Fs).

:- begin_tests(portee_identite_nie).

% I-b : entités, noms et propriétés du groupe en modalite non_affirme ; 0.6 : une assertion déjà niée (dans la lecture
% sans option) garde tous ses qualificatifs
test(groupe_non_affirme, [forall(cas_nie(Id, _, Mots))]) :-
    lire(sans, Id, F0), lire(identites, Id, Fs), groupe_entites(Id, Fs, Mots, Es),
    forall(( member(E, Es), assertion_du_groupe(Fs, E, Cle, A) ),
           ( qualif(Fs, A, Q), Q = q(Pol, Mod, Por),
             (   assertion_du_groupe(F0, E, Cle, A0), qualif(F0, A0, q(neg, Mod0, Por0))
             ->  assertion(Id-Cle-Q == Id-Cle-q(neg, Mod0, Por0))
             ;   assertion(Id-Cle-Mod == Id-Cle-non_affirme),
                 assertion(Pol-Por \== neg-source)
             ) )).
% I-b n'écrit que la modalité : la polarité et la portée sont celles de la lecture sans option (une assertion déjà
% niée le reste ; aucune n'est niée par I)
test(polarite_et_portee_inchangees, [forall(cas_nie(Id, _, Mots))]) :-
    lire(sans, Id, F0), lire(identites, Id, Fs), groupe_entites(Id, Fs, Mots, Es),
    forall(member(E, Es),
           ( qualif(F0, E, q(Pol0, _, Por0)), qualif(Fs, E, q(Pol, _, Por)),
             assertion(Id-E-Pol-Por == Id-E-Pol0-Por0) )).
% I-b : aucune coréférence avec le sujet, y compris par la règle existante de la copule
test(aucune_coreference, [forall((cas_nie(Id, Su, Mots), Su \== aucun))]) :-
    lire(identites, Id, Fs), sujet_entites(Id, Fs, Su, Ss), groupe_entites(Id, Fs, Mots, Gs),
    sans_lien(Fs, Ss, Gs).
% I-c : le sujet de la copule garde ses qualificatifs (description : affirmé, figuré)
test(sujet_affirme, [forall((cas_nie(Id, Su, _), Su \== aucun))]) :-
    lire(identites, Id, Fs), sujet_entites(Id, Fs, Su, Ss),
    forall(member(S, Ss), ( qualif(Fs, S, Q), assertion(Id-Q == Id-q(pos, affirme, represente)) )).

% correction : le conjoint introduit par « mais » / « but » est affirmé ; Georges ne l'est pas
test(correction_fr) :-
    lire(identites, mais_fr, Fs),
    entites_du_mot(Fs, mais_fr, 'Michel', Ms), entites_du_mot(Fs, mais_fr, 'Georges', Gs),
    entites_du_mot(Fs, mais_fr, personnage, Ss),
    forall(member(M, Ms), assertion(figuree(Fs, M))),
    assertion(avec_lien(Fs, Ss, Ms)),
    forall(member(G, Gs), ( qualif(Fs, G, q(_, Mod, _)), assertion(Mod == non_affirme) )),
    sans_lien(Fs, Ss, Gs),
    forall(member(S, Ss), assertion(figuree(Fs, S))).
% en anglais : Georges n'est ni affirmé ni lié au sujet (I-b)
test(correction_en_georges_non_affirme) :-
    lire(identites, mais_en, Fs),
    entites_du_mot(Fs, mais_en, 'George', Gs), entites_du_mot(Fs, mais_en, figure, Ss),
    forall(member(G, Gs), ( qualif(Fs, G, q(_, Mod, _)), assertion(Mod == non_affirme) )),
    sans_lien(Fs, Ss, Gs).
% I-b : « le conjoint introduit par « mais » / « but » est affirmé, et c'est lui qui reçoit la coréférence ». En anglais,
% § « Les tests » (0.10) : « … but Saint Michael » garde l'attente prescrite ; l'échec, dû à l'analyse, est une limite
% déclarée : « Les tests de ce cas, assertions et codes, restent, marqués « échec connu » (fixme de plunit), et leur but
% échoue vraiment quand l'attente n'est pas tenue ». Buts simples, sans assertion/1 : sous fixme, plunit (SWI 11.0.3)
% compte « passed » un test dont seule une assertion échoue. Au niveau des codes : michel_present_en
% (test_portee_codes.pl)
test(correction_en_michel_affirme,
     [fixme('limite déclarée, portée § « Les tests » : « … but Saint Michael » mal analysé en anglais ; Michel affirmé reste attendu')]) :-
    lire(identites, mais_en, Fs),
    entites_du_mot(Fs, mais_en, 'Michael', Ms),
    forall(member(M, Ms), figuree(Fs, M)).
test(correction_en_michel_coreference,
     [fixme('limite déclarée, portée § « Les tests » : « … but Saint Michael » mal analysé en anglais ; la coréférence avec Michel reste attendue')]) :-
    lire(identites, mais_en, Fs),
    entites_du_mot(Fs, mais_en, 'Michael', Ms), entites_du_mot(Fs, mais_en, figure, Ss),
    avec_lien(Fs, Ss, Ms).

% la négative suivie d'une mention affirmée : la première seule change
test(seconde_mention, [forall(member(Id-Mot, [puis_fr-'Georges', puis_en-'George', second2_fr-'Georges',
                                              second2_en-'George']))]) :-
    lire(identites, Id, Fs),
    entites_du_mot(Fs, Id, Mot-1, Es1), entites_du_mot(Fs, Id, Mot-2, Es2),
    forall(member(E, Es1), ( qualif(Fs, E, q(_, M1, _)), assertion(Id-M1 == Id-non_affirme) )),
    forall(member(E, Es2), ( qualif(Fs, E, Q), assertion(Id-Q == Id-q(pos, affirme, represente)) )).

% la lecture actuelle : sans l'option, l'individu nié reste affirmé (le défaut de l'audit), sauf avec « ni … ni »
test(sans_option_individu_affirme_lecture_actuelle,
     [forall((cas_nie(Id, _, [Mot|_]), \+ memberchk(Id, [ni_fr, ni_en, david_fr])))]) :-
    lire(sans, Id, Fs), entites_du_mot(Fs, Id, Mot, Es),
    assertion(( member(E, Es), figuree(Fs, E) )).

:- end_tests(portee_identite_nie).

% 0.6 : « I-b ne touche aucune assertion de polarite neg » ; « ni … ni » est déjà nié par la lecture actuelle
niees(Fs, Es, L) :-
    findall(Cle-Q, ( member(E, Es), assertion_du_groupe(Fs, E, Cle, A), qualif(Fs, A, Q),
                     Q = q(neg, _, _) ), L0),
    sort(L0, L).

% les variantes « deux » activent aussi III, qui demande un K : le K minuscule d'aide_portee
:- dynamic k_avant/1.
installer_k :- preparer_mini_k(A), assertz(k_avant(A)).
ranger_k :- retract(k_avant(A)), restaurer_mini_k(A).

:- begin_tests(portee_identite_deja_niee, [setup(installer_k), cleanup(ranger_k)]).

% positif : les assertions déjà niées des deux groupes restent niées, affirmées et figurées, avec identites (seule ou avec
% oeuvre_sujet) comme sans option ; la précondition (il y en a) est vérifiée
test(ni_ni_reste_nie, [forall(( member(Id-Mots, [ni_fr-['Georges', 'Michel'], ni_en-['George', 'Michael']]),
                                member(O, [identites, deux]) ))]) :-
    lire(sans, Id, F0), groupe_entites(Id, F0, Mots, E0), niees(F0, E0, N0),
    assertion(Id-precondition-N0 \== Id-precondition-[]),
    lire(O, Id, Fs), groupe_entites(Id, Fs, Mots, Es), niees(Fs, Es, N),
    assertion(Id-O-N == Id-O-N0),
    forall(member(_-q(_, Mod, _), N), assertion(Mod == affirme)).
% négatif : dans la même phrase, l'entité du groupe que la lecture actuelle n'a pas niée, elle, reçoit I-b
% (en anglais, l'arbre réel ne laisse au groupe de « George » aucune entité non niée : le contraste est en français)
test(ni_ni_le_reste_du_groupe_non_affirme, [forall(member(Id-Mots, [ni_fr-['Georges']]))]) :-
    lire(sans, Id, F0), lire(identites, Id, Fs), groupe_entites(Id, Fs, Mots, Es),
    findall(E, ( member(E, Es), qualif(F0, E, q(pos, _, _)) ), Pos),
    assertion(Id-precondition-Pos \== Id-precondition-[]),
    forall(member(E, Pos), ( qualif(Fs, E, q(Pol, Mod, _)), assertion(Id-Pol-Mod == Id-pos-non_affirme) )).
% limite : une négation portée par le déterminant (« aucun … ») hors de tout groupe de désignation n'est pas touchée
test(negation_hors_du_groupe_inchangee, [forall(member(Id, [aucun_fr, aucun_en]))]) :-
    lire(sans, Id, F0), lire(identites, Id, Fs),
    subtract(F0, Fs, Moins), subtract(Fs, F0, Plus), assertion(Id-Moins-Plus == Id-[]-[]).

:- end_tests(portee_identite_deja_niee).

:- begin_tests(portee_identite_affirme).

% témoins positifs : le groupe est affirmé, figuré, et lié au sujet (I-a)
test(groupe_affirme_et_lie, [forall(cas_affirme(Id, Su, Mots))]) :-
    lire(identites, Id, Fs), groupe_entites(Id, Fs, Mots, Gs), sujet_entites(Id, Fs, Su, Ss),
    forall(member(G, Gs), ( qualif(Fs, G, Q), assertion(Id-Q == Id-q(pos, affirme, represente)) )),
    forall(member(S, Ss), assertion(figuree(Fs, S))),
    assertion(avec_lien(Fs, Ss, Gs)).
% négatif : « seulement » ne fait rien nier
test(focalisation_rien_de_non_affirme, [forall(member(Id, [seul_fr, uniq_fr, seul_en, just_en, merely_en]))]) :-
    lire(identites, Id, Fs),
    assertion(\+ member(modalite(_, non_affirme), Fs)),
    assertion(\+ member(polarite(_, neg), Fs)).

% l'asymétrie de la notice : sans l'option, rien en français, déjà proposé en anglais
test(notice_fr_sans_option_lecture_actuelle) :-
    lire(sans, rep_fr, Fs), entites_du_mot(Fs, rep_fr, 'Georges', Gs), entites_du_mot(Fs, rep_fr, personnage, Ss),
    forall(member(G, Gs), assertion(\+ figuree(Fs, G))),
    sans_lien(Fs, Ss, Gs).
test(notice_en_sans_option_lecture_actuelle) :-
    lire(sans, rep_en, Fs), entites_du_mot(Fs, rep_en, 'George', Gs), entites_du_mot(Fs, rep_en, figure, Ss),
    assertion(( member(G, Gs), figuree(Fs, G) )), assertion(avec_lien(Fs, Ss, Gs)).

:- end_tests(portee_identite_affirme).

:- begin_tests(portee_identite_sans_ajout).

% « serait saint Georges » et les autres cas hors de I-a : la lecture actuelle reste, aucune coréférence ajoutée
test(aucune_coreference_ajoutee, [forall(sans_ajout(Id))]) :-
    lire(sans, Id, F0), lire(identites, Id, Fs),
    paires_coref(F0, P0), paires_coref(Fs, P), subtract(P, P0, Ajoutees),
    assertion(Id-Ajoutees == Id-[]).
% et aucune modalité ni polarité n'est réécrite sur les référents (I-a ne s'applique pas, I-b non plus)
test(qualificatifs_des_entites_inchanges, [forall(sans_ajout(Id))]) :-
    lire(sans, Id, F0), lire(identites, Id, Fs),
    findall(E-Q, ( member(entite(E, _, _), F0), qualif(F0, E, Q) ), L0),
    findall(E-Q, ( member(entite(E, _, _), Fs), qualif(Fs, E, Q) ), L),
    assertion(Id-L == Id-L0).

:- end_tests(portee_identite_sans_ajout).

:- begin_tests(portee_identite_prepositions).

% Les « aucun coref » de ce groupe suivent la puce de docs/PORTEE_NEGATION_MODALITE.md 0.9, § I, « La défaillance de la
% coréférence existante avec « case » » : « Sous l'option, aucune coréférence n'est émise pour un prédicat dont un jeton
% du groupe a un « case » ou un « advmod » de la classe « adverbe_de_lieu » (0.9). Les deux marquent un lieu, et non une
% identité. » Elle vaut aussi pour la règle existante de la copule

% sous l'option : aucun coref entre le sujet et le saint, et le saint reste affirmé
test(aucun_coref, [forall(preposition(Id, Su, Saint))]) :-
    lire(identites, Id, Fs), entites_du_mot(Fs, Id, Su, Ss), entites_du_mot(Fs, Id, Saint, Gs),
    sans_lien(Fs, Ss, Gs),
    forall(member(G, Gs), ( qualif(Fs, G, Q), assertion(Id-Q == Id-q(pos, affirme, represente)) )).
% 0.9 (puce ci-dessus) : aucune coréférence, « case » ou « advmod » de lieu (derriere_fr, ndr_fr, ndrd_fr, npder_fr)
test(aucun_coref_sur_le_predicat, [forall(preposition(Id, _, Saint))]) :-
    lire(identites, Id, Fs), entites_du_mot(Fs, Id, Saint, Gs),
    forall(member(G, Gs), assertion(\+ ( member(coref(G, _), Fs) ; member(coref(_, G), Fs) ))).
% limite de la puce : sans « case » ni adverbe de lieu (autre « advmod », modal, « mark », interrogative), la
% coréférence de la lecture actuelle n'est pas retirée (I-a : « la lecture actuelle reste, sauf si I-b s'applique »)
sans_lieu(Id) :-
    member(Id, [serait_fr, serait_en, peutetre_fr, perhaps_en, peut_fr, may_en, quest_fr, quest_en, quest2_en,
                adv_fr, adv_en, si_fr, if_en]).
test(sans_lieu_coreference_gardee, [forall(sans_lieu(Id))]) :-
    lire(sans, Id, F0), lire(identites, Id, Fs),
    paires_coref(F0, P0), paires_coref(Fs, P), subtract(P0, P, Retirees), assertion(Id-Retirees == Id-[]).
% et ce test ne passe pas à vide : sans l'option, certaines de ces phrases portent bien une coréférence
test(sans_lieu_coreference_non_vide) :-
    findall(Id, ( sans_lieu(Id), lire(sans, Id, F0), paires_coref(F0, [_|_]) ), L), assertion(L \== []).
% sans l'option, le défaut reste (« il est signalé à part »)
test(defaut_case_sans_option_lecture_actuelle, [forall((preposition(Id, Su, Saint), defaut_case(Id)))]) :-
    lire(sans, Id, Fs), entites_du_mot(Fs, Id, Su, Ss), entites_du_mot(Fs, Id, Saint, Gs),
    assertion(avec_lien(Fs, Ss, Gs)).
% le défaut avec « case » touche aussi la seconde phrase « Saint George is on the left » : sous l'option, aucune
% (puce ci-dessus ; « gauche » / « left » a un « case », sans nom propre dans son groupe)
test(a_gauche_pas_de_coref, [forall(member(Id-Mot, [puis_fr-gauche, puis_en-left]))]) :-
    lire(identites, Id, Fs), entites_du_mot(Fs, Id, Mot, Ls),
    forall(member(L, Ls), assertion(\+ ( member(coref(L, _), Fs) ; member(coref(_, L), Fs) ))).

:- end_tests(portee_identite_prepositions).

:- begin_tests(portee_identite_inchange).

test(sorties_identiques, [forall(inchange(Id))]) :-
    lire(sans, Id, F0), lire(identites, Id, Fs),
    subtract(F0, Fs, Moins), subtract(Fs, F0, Plus),
    assertion(Id-Moins-Plus == Id-[]-[]).
% I-d : « n'est pas un saint » garde son coref
test(sorte_garde_le_coref, [forall(member(Id-Su, [unsaint_fr-personnage, asaint_en-figure]))]) :-
    lire(identites, Id, Fs), entites_du_mot(Fs, Id, Su, Ss), entites_du_mot(Fs, Id, saint, Gs),
    assertion(avec_lien(Fs, Ss, Gs)).
% « saint Georges, qui n'est pas armé » : l'identité reste affirmée
test(propriete_niee_identite_affirmee, [forall(member(Id-Mot, [quiarme_fr-'Georges', whoarmed_en-'George']))]) :-
    lire(identites, Id, Fs), entites_du_mot(Fs, Id, Mot, Es),
    forall(member(E, Es), assertion(figuree(Fs, E))).

:- end_tests(portee_identite_inchange).

:- begin_tests(portee_identite_titre, [setup(installer_k), cleanup(ranger_k)]).

% I-e, positif : sous l'option, aucune propriété, aucun événement non nié tiré du titre quand le groupe est attribut
test(aucun_titre_affirme, [forall(titre_attribut(Id))]) :-
    lire(identites, Id, Fs),
    titres_non_nies(Fs, L), assertion(Id-L == Id-[]).
% et aucun rôle ne reste accroché à un événement absent
test(aucun_role_orphelin, [forall(titre_attribut(Id))]) :-
    lire(identites, Id, Fs),
    forall(member(role(V, _, _), Fs), assertion(memberchk(evenement(V, _, _), Fs))).
% négatif : hors de l'attribut (« est derrière saint Georges »), la lecture du titre ne change pas
test(hors_attribut_inchange) :-
    lire(sans, derriere_fr, F0), lire(identites, derriere_fr, Fs),
    findall(P, titre_produit(F0, P), P0), findall(P, titre_produit(Fs, P), P1), assertion(P1 == P0).
% I-e, négatif (0.8) : un titre NIÉ reste, avec ses qualificatifs et ses rôles, comme toute assertion niée sous I-b
test(titre_nie_reste, [forall(( titre_nie(Id), member(O, [identites, deux]) ))]) :-
    lire(sans, Id, F0), titres_nies(F0, L0),
    assertion(Id-precondition-L0 \== Id-precondition-[]),
    lire(O, Id, Fs), titres_nies(Fs, L),
    assertion(Id-O-L == Id-O-L0).
% limite : un titre nié et un titre affirmé dans le même texte, sur deux groupes attribut : le premier reste, le second
% disparaît
test(titre_nie_et_titre_affirme, [forall(member(O, [identites, deux]))]) :-
    T = "Ce personnage n'est pas saint Georges. Ce guerrier est saint Michel.",
    phrase_main([ w('Ce', ce, 'DET', [], 2, det), w(personnage, personnage, 'NOUN', [], 6, 'nsubj:pass'),
                  w('n\'', ne, 'ADV', ['Polarity'='Neg'], 6, advmod), w(est, 'être', 'AUX', [], 6, 'aux:pass'),
                  w(pas, pas, 'ADV', ['Polarity'='Neg'], 6, advmod), w(saint, saint, 'VERB', [], 0, root),
                  w('Georges', 'Georges', 'PROPN', [], 6, xcomp), w('.', '.', 'PUNCT', [], 6, punct) ], T, 0, P1, Ph1),
    phrase_main([ w('Ce', ce, 'DET', [], 2, det), w(guerrier, guerrier, 'NOUN', [], 4, nsubj),
                  w(est, 'être', 'AUX', [], 4, cop), w(saint, saint, 'ADJ', [], 0, root),
                  w('Michel', 'Michel', 'PROPN', [], 4, 'flat:name'), w('.', '.', 'PUNCT', [], 4, punct) ], T, P1, _, Ph2),
    lire_analyse([], fr, description-par_construction, T, [Ph1, Ph2], F0),
    options_de_nom(O, Os), lire_analyse(Os, fr, description-par_construction, T, [Ph1, Ph2], Fs),
    titres_nies(F0, N0), titres_non_nies(F0, A0),
    assertion(N0 \== []), assertion(A0 \== []),
    titres_nies(Fs, N), titres_non_nies(Fs, A),
    assertion(O-N == O-N0), assertion(O-A == O-[]).
% négatif : hors d'un groupe attribut, même sous une négation (« ni lion ni saint Georges » : pas de nsubj ni de
% copule), le titre n'est pas retiré
test(titre_hors_attribut_nie_garde) :-
    T = "Ni lion ni saint Georges.",
    phrase_main([ w('Ni', ni, 'CCONJ', [], 2, cc), w(lion, lion, 'NOUN', [], 0, root), w(ni, ni, 'CCONJ', [], 5, cc),
                  w(saint, saint, 'ADJ', [], 5, amod), w('Georges', 'Georges', 'PROPN', [], 2, conj) ], T, 0, _, P),
    lire_analyse([], fr, description-par_construction, T, [P], F0),
    findall(X-Q, ( titre_assertion(F0, X, A), qualif(F0, A, Q) ), L0),
    assertion(L0 \== []), assertion(member(polarite(_, neg), F0)),
    lire_analyse([identites], fr, description-par_construction, T, [P], Fs),
    findall(X-Q, ( titre_assertion(Fs, X, A), qualif(Fs, A, Q) ), L),
    assertion(L == L0).
% la lecture actuelle : le titre produit bien une propriété ou un événement sans l'option
test(sans_option_titre_lu_lecture_actuelle, [forall(member(Id, [aff_fr, neg_fr, ni_fr, rep_fr]))]) :-
    lire(sans, Id, Fs), assertion(titre_produit(Fs, _)).

:- end_tests(portee_identite_titre).

% =====================================================================================================================
% 0.7 : « Les exclusions et les conditions de I-a se lisent aussi sur tout le groupe : case, adverbe de lieu, advmod,
% modalité, mark. Sur P seul, « n'est pas derrière saint Georges » retirait Georges. »
% =====================================================================================================================

% la lecture entière : sous l'option, rien n'est ajouté ni requalifié ; seule peut disparaître la coréférence (défaut avec
% « case », et « aucun coref » des tests prescrits). Cela couvre : pas de non_affirme (I-b), titre gardé (I-e), sujet
% inchangé (I-c), aucune coréférence ajoutée (I-a)
seule_la_coreference_peut_partir(Contexte, F0, Fs) :-
    subtract(F0, Fs, Moins), subtract(Fs, F0, Plus),
    exclude([X]>>( X = coref(_, _) ), Moins, Autres),
    assertion(Contexte-Autres-Plus == Contexte-[]-[]).

:- begin_tests(portee_identite_hors_p_reel, [setup(installer_k), cleanup(ranger_k)]).

test(negative_le_saint_n_est_pas_retire,
     [forall(( preposition(Id, _, Saint), negative_avec_lieu_ou_case(Id), member(O, [identites, deux]) ))]) :-
    lire(sans, Id, F0), lire(O, Id, Fs),
    seule_la_coreference_peut_partir(Id-O, F0, Fs),
    entites_du_mot(Fs, Id, Saint, Gs),
    forall(member(G, Gs), ( qualif(Fs, G, Q), assertion(Id-O-Q == Id-O-q(pos, affirme, represente)) )).
% témoin : la même négation sans complément de lieu ni préposition nie bien l'identité (I-b)
test(temoin_negation_sans_lieu, [forall(member(Id-Saint, [neg_fr-'Georges', neg_en-'George']))]) :-
    lire(identites, Id, Fs), entites_du_mot(Fs, Id, Saint, Gs),
    forall(member(G, Gs), ( qualif(Fs, G, q(_, Mod, _)), assertion(Id-Mod == Id-non_affirme) )).

:- end_tests(portee_identite_hors_p_reel).

% --- la matrice, à la main : forme du groupe, marque, polarité --------------------------------------------------------
% epithete : « saint » (amod) n'est pas P ; nsubj, copule, négation ET marque tiennent à « saint » ; P = Georges (arbre
%            réel de « n'est pas derrière saint Georges »)
% plat     : « saint » est P, « Georges » (flat:name) n'est pas P ; la marque tient à « Georges »
% roi      : « roi » est P, « David » (appos) n'est pas P ; la marque tient à « David »
forme_hp(Forme) :- member(Forme, [fr-epithete, fr-plat, fr-roi, en-epithete, en-plat, en-roi]).

% marque(Langue, Famille, Mot) ; exclusion : le groupe n'est pas attribut ; condition : I-a ne s'applique pas
marque(fr, exclusion, case(avec)).
marque(en, exclusion, case(with)).
marque(fr, exclusion, lieu(M)) :- member(M, ['derrière', devant, 'près', loin]).
marque(en, exclusion, lieu(M)) :- member(M, [behind, beside, near, far]).
marque(fr, condition, adv(M)) :- member(M, [vraiment, certainement, 'peut-être']).
marque(en, condition, adv(M)) :- member(M, [really, actually, perhaps]).
marque(fr, condition, modal(peut, pouvoir)).
marque(en, condition, modal(may, may)).
marque(fr, condition, mark(si)).
marque(en, condition, mark(if)).
marque(fr, condition, cnd(serait)).
marque(fr, condition, sub(soit)).
% focalisation : I-a vaut toujours
marque_focale(fr, adv(seulement)). marque_focale(fr, adv(uniquement)).
marque_focale(en, adv(only)).      marque_focale(en, adv(just)).      marque_focale(en, adv(merely)).

mots_de_la_langue(fr, 'Ce', personnage, est, 'être', saint, 'Georges', roi, 'David', le).
mots_de_la_langue(en, 'This', figure, is, be, 'Saint', 'George', king, 'David', the).

% phrase_hp(+Forme, +Marque ou aucune, +Polarité, -Texte, -Mots, -MotsDuGroupe)
% Jetons : det(1) sujet(2) copule(3) [ne] [pas] [marque] puis le groupe. « avant » : indice du premier mot du groupe
phrase_hp(La-Forme, Marque, Pol, Texte, Ws, Groupe) :-
    mots_de_la_langue(La, Dem, Nom, Etre, LEtre, Saint, Qui, Roi, David, LeArt),
    ( Marque = cnd(FCnd) -> Cop = FCnd, Traits = ['Mood'='Cnd'] ; Marque = sub(FSub) -> Cop = FSub, Traits = ['Mood'='Sub']
    ; Cop = Etre, Traits = ['Mood'='Ind'] ),
    ( Pol == nie -> ( La == fr -> NAvant = [ne], NApres = [pas] ; NAvant = [], NApres = [not] ) ; NAvant = [], NApres = [] ),
    ( ( Marque == aucune ; Marque = cnd(_) ; Marque = sub(_) ) -> MM = [] ; MM = [marque] ),
    length(NAvant, A), length(NApres, B), length(MM, C),
    ( Forme == roi -> G0 = 2 ; G0 = 1 ),                        % « le roi » : un déterminant de plus
    Premier is 3 + A + B + C + G0,
    Second is Premier + 1,
    % tete : le jeton qui porte le sujet, la copule et la négation ; p : la racine ; hors : où va la marque
    (   Forme == epithete -> Tete = Premier, P = Second, Hors = Premier
    ;   Tete = Premier, P = Premier, Hors = Second ),
    findall(w(N, N, 'ADV', [], Tete, advmod), member(N, NAvant), W1),
    findall(w(N, N, 'ADV', [], Tete, advmod), member(N, NApres), W2),
    (   MM == [] -> W3 = []
    ;   marque_jeton(Marque, Hors, W), W3 = [W] ),
    groupe_jetons(Forme, P, Premier, LeArt, Saint, Qui, Roi, David, W4, Groupe),
    append([[w(Dem, Dem, 'DET', [], 2, det), w(Nom, Nom, 'NOUN', [], Tete, nsubj),
             w(Cop, LEtre, 'AUX', Traits, Tete, cop)], W1, W2, W3, W4], Ws),
    maplist([w(F, _, _, _, _, _), F]>>true, Ws, Formes), atomic_list_concat(Formes, ' ', At), atom_string(At, Texte).

marque_jeton(case(M), H, w(M, M, 'ADP', [], H, case)).
marque_jeton(lieu(M), H, w(M, M, 'ADV', [], H, advmod)).
marque_jeton(adv(M), H, w(M, M, 'ADV', [], H, advmod)).
marque_jeton(modal(F, L), H, w(F, L, 'AUX', [], H, aux)).
marque_jeton(mark(M), H, w(M, M, 'SCONJ', [], H, mark)).

groupe_jetons(epithete, _, I1, _, Saint, Qui, _, _,
              [w(Saint, Saint, 'ADJ', [], I2, amod), w(Qui, Qui, 'PROPN', [], 0, root)], [Saint, Qui]) :- I2 is I1 + 1.
groupe_jetons(plat, _, I1, _, Saint, Qui, _, _,
              [w(Saint, Saint, 'PROPN', [], 0, root), w(Qui, Qui, 'PROPN', [], I1, 'flat:name')], [Saint, Qui]).
groupe_jetons(roi, _, I1, LeArt, _, _, Roi, David,
              [w(LeArt, LeArt, 'DET', [], I1, det), w(Roi, Roi, 'NOUN', [], 0, root),
               w(David, David, 'PROPN', [], I1, appos)], [Roi, David]).

entites_des_mots(Fs, Texte, Mots, Es) :-
    findall(E, ( member(M, Mots), atom_length(M, L), sub_atom(Texte, D, L, _, M), Fin is D + L,
                 member(entite(E, _, Pa), Fs), memberchk(passage(Pa, D2, F2), Fs), D2 < Fin, D < F2 ), Es0),
    sort(Es0, Es).

lire_hp(Forme, Marque, Pol, Texte, Groupe, F0, Fs) :-
    Forme = La-_, phrase_hp(Forme, Marque, Pol, Texte, Ws, Groupe), phrase_main(Ws, Texte, 0, _, P),
    lire_analyse([], La, description-par_construction, Texte, [P], F0),
    lire_analyse([identites], La, description-par_construction, Texte, [P], Fs).

cas_hp(Famille, Forme, Marque, Pol) :-
    forme_hp(Forme), Forme = La-_, marque(La, Famille, Marque), member(Pol, [affirme, nie]).

sujet_et_groupe(Fs, Texte, Forme, Groupe, Ss, Gs) :-
    ( Forme = fr-_ -> Su = personnage ; Su = figure ),
    entites_des_mots(Fs, Texte, [Su], Ss), entites_des_mots(Fs, Texte, Groupe, Gs),
    assertion(Forme-Ss \== Forme-[]), assertion(Forme-Gs \== Forme-[]).

:- begin_tests(portee_identite_hors_p_matrice).

% case et adverbe de lieu hors de P (ou porté par « saint » épithète) : le groupe n'est pas attribut, affirmé ou nié
test(exclusion_hors_de_p_rien_de_requalifie, [forall(cas_hp(exclusion, Forme, Marque, Pol))]) :-
    lire_hp(Forme, Marque, Pol, T, _, F0, Fs),
    seule_la_coreference_peut_partir(T, F0, Fs).
% 0.9, § I, « La défaillance de la coréférence existante avec « case » » : « aucune coréférence n'est émise pour un
% prédicat dont un jeton du groupe a un « case » ou un « advmod » de la classe « adverbe_de_lieu » » : ni avec le sujet,
% ni aucune qui sorte du groupe (la coréférence interne au groupe, « le roi » = « David », n'est pas visée)
test(exclusion_hors_de_p_aucun_coref, [forall(cas_hp(exclusion, Forme, Marque, Pol))]) :-
    lire_hp(Forme, Marque, Pol, T, Groupe, _, Fs),
    sujet_et_groupe(Fs, T, Forme, Groupe, Ss, Gs),
    forall(( member(S, Ss), member(G, Gs), S \== G ), assertion(\+ lies(Fs, S, G))),
    forall(member(coref(A, B), Fs), assertion(( memberchk(A, Gs) -> memberchk(B, Gs) ; \+ memberchk(B, Gs) ))).
% le test précédent ne passe pas à vide, pour les adverbes de lieu comme pour « case » : sans l'option, la lecture
% actuelle relie bien le sujet et le groupe dans certains de ces cas (« Sans l'option, le défaut reste »)
test(exclusion_hors_de_p_defaut_sans_option, [forall(member(Famille, [lieu, case]))]) :-
    findall(T,
            ( cas_hp(exclusion, Forme, Marque, Pol), functor(Marque, Famille, _),
              lire_hp(Forme, Marque, Pol, T, Groupe, F0, _),
              sujet_et_groupe(F0, T, Forme, Groupe, Ss, Gs),
              once(( member(S, Ss), member(G, Gs), S \== G, lies(F0, S, G) )) ),
            L),
    assertion(Famille-L \== Famille-[]).
% advmod, modalité, mark, Cnd, Sub hors de P, à l'affirmative : I-a ne s'applique pas, rien n'est ajouté ; et comme il
% n'y a ni « case » ni adverbe de lieu (puce 0.9), la coréférence de la lecture actuelle n'est pas retirée
test(condition_hors_de_p_pas_de_i_a, [forall(cas_hp(condition, Forme, Marque, affirme))]) :-
    lire_hp(Forme, Marque, affirme, T, Groupe, F0, Fs),
    sujet_et_groupe(Fs, T, Forme, Groupe, _, Gs),
    paires_coref(F0, P0), paires_coref(Fs, P), subtract(P, P0, Ajoutees), assertion(T-Ajoutees == T-[]),
    subtract(P0, P, Retirees), assertion(T-Retirees == T-[]),
    forall(member(G, Gs), ( qualif(F0, G, Q0), qualif(Fs, G, Q), assertion(T-Q == T-Q0) )).
% témoin positif : sans marque, la même phrase reçoit I-a (le test précédent ne passe donc pas à vide)
test(temoin_sans_marque_i_a, [forall(forme_hp(Forme))]) :-
    lire_hp(Forme, aucune, affirme, T, Groupe, _, Fs),
    sujet_et_groupe(Fs, T, Forme, Groupe, Ss, Gs),
    assertion(once(( member(S1, Ss), member(G1, Gs), lies(Fs, S1, G1) ))),
    forall(member(G2, Gs), ( qualif(Fs, G2, Q), assertion(T-Q == T-q(pos, affirme, represente)) )).
% limite : « seulement / only » hors de P n'empêche pas I-a
test(focalisation_hors_de_p_i_a, [forall(( forme_hp(Forme), Forme = La-_, marque_focale(La, Marque) ))]) :-
    lire_hp(Forme, Marque, affirme, T, Groupe, _, Fs),
    sujet_et_groupe(Fs, T, Forme, Groupe, Ss, Gs),
    assertion(once(( member(S, Ss), member(G, Gs), lies(Fs, S, G) ))).
% témoin de la négative : sans marque, I-b nie l'identité du groupe
test(temoin_sans_marque_i_b, [forall(forme_hp(Forme))]) :-
    lire_hp(Forme, aucune, nie, T, Groupe, _, Fs),
    sujet_et_groupe(Fs, T, Forme, Groupe, Ss, Gs),
    forall(member(G, Gs), ( qualif(Fs, G, q(_, Mod, _)), assertion(T-Mod == T-non_affirme) )),
    forall(( member(S, Ss), member(G, Gs), S \== G ), assertion(\+ lies(Fs, S, G))).
% la négation avec un autre adverbe hors de P reste une identité niée (I-b : « un autre adverbe ne l'empêche pas ») ;
% « aucune modalité déjà posée autre que affirme n'est écrasée » (« peut-être », « perhaps »)
test(adverbe_hors_de_p_et_negation_i_b, [forall(( forme_hp(Forme), Forme = La-_, marque(La, condition, adv(M)) ))]) :-
    lire_hp(Forme, adv(M), nie, T, Groupe, F0, Fs),
    sujet_et_groupe(Fs, T, Forme, Groupe, _, Gs),
    forall(member(G, Gs),
           ( qualif(F0, G, q(_, Mod0, _)), qualif(Fs, G, q(_, Mod, _)),
             ( Mod0 == affirme -> Attendu = non_affirme ; Attendu = Mod0 ),
             assertion(T-Mod == T-Attendu) )).

:- end_tests(portee_identite_hors_p_matrice).

% les assertions restent valides (docs/ASSERTIONS.md) sous chaque option
:- use_module('../../oedipamaas/socle/assertions', []).
:- begin_tests(portee_identite_valides).
test(assertions_valides, [forall(cas_de_portee(Id, _, _, _))]) :-
    lire(identites, Id, Fs), assertions:valider(Fs, Err), assertion(Id-Err == Id-[]).
:- end_tests(portee_identite_valides).
