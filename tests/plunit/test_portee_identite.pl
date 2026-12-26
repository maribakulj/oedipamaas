/*  La portée, partie I : l'identité niée, sur les ASSERTIONS (coref, polarite, modalite, portee ; propriétés et
    événements du titre). docs/PORTEE_NEGATION_MODALITE.md 0.5, § « Mise en œuvre de I et III », option de sûreté
    OEDIPAMAAS_SURETE=identites. Tests écrits d'après la spécification seule, avant et sans l'implémentation : ils ne
    dépendent ni d'un K ni d'un analyseur (arbres réels d'UDPipe recopiés dans donnees_portee/arbres.pl).

    Les règles : I-a (attribut affirmé : coref), I-b (attribut nié : modalité non_affirme seulement), I-c (le sujet d'une
    copule garde ses qualificatifs), I-d (la sorte ne change pas), I-e (le titre ne produit rien quand le groupe est
    attribut), et la défaillance de la coréférence avec « case ».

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

% « n'est pas seulement / pas uniquement saint Georges » : Georges présent. L'arbre réel met nsubj, cop et « pas » sur
% « saint », épithète (amod) de « Georges » : la coréférence n'y est pas exigée (voir « arbre_epithete » ci-dessous)
cas_present(seul_fr, 'Georges').
cas_present(uniq_fr, 'Georges').

% arbre_epithete(Id) : arbres réels où nsubj, cop et la négation dépendent de « saint », lui-même amod de « Georges ».
% La définition littérale de P (« le jeton du groupe dont la tête est hors du groupe ») désigne alors « Georges », qui
% n'a ni nsubj ni cop : le groupe ne serait pas attribut. Les tests prescrits (« n'est pas vraiment saint Georges » : le
% code est absent) exigent pourtant I-b. Les cas nés de ces arbres sont gardés d'après le test prescrit ; contradiction
% signalée dans le rapport.
arbre_epithete(plus_fr). arbre_epithete(vraiment_fr). arbre_epithete(reell_fr). arbre_epithete(certes_fr).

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

% où la coréférence existante avec « case » apparaît sans l'option (défaut signalé à part par la spécification)
defaut_case(Id) :- memberchk(Id, [behind_en, devant_fr, near_en, avec_fr, with_en, jerome_fr, jerome_en, luc_fr, luke_en]).

% phrases que I ne touche pas : sorties identiques avec et sans l'option (I-d, hors de I, passif, propriété niée)
inchange(unsaint_fr). inchange(asaint_en).                                    % I-d, la sorte
inchange(rubens_fr). inchange(rubens_en). inchange(statue_en).                 % nom propre épithète, hors de I
inchange(peint_fr). inchange(painted_en). inchange(arme_fr). inchange(armed_en).  % passif nié d'un vrai verbe
inchange(quiarme_fr). inchange(whoarmed_en).                                   % propriété niée de l'individu identifié

% où I-a ne s'applique pas : aucune coréférence AJOUTÉE (modal, Mood=Cnd, interrogative, advmod, pluriel, coordination)
sans_ajout(serait_fr). sans_ajout(serait_en). sans_ajout(peutetre_fr). sans_ajout(perhaps_en).
sans_ajout(peut_fr). sans_ajout(may_en). sans_ajout(quest_fr). sans_ajout(quest_en). sans_ajout(quest2_en).
sans_ajout(adv_fr). sans_ajout(adv_en). sans_ajout(plur_fr). sans_ajout(plur_en).
sans_ajout(coordsu_fr). sans_ajout(coordsu_en). sans_ajout(coordgr_fr). sans_ajout(coordgr_en).
sans_ajout(si_fr). sans_ajout(if_en).

% groupes attribut : le titre ne produit rien (I-e)
titre_attribut(Id) :-
    member(Id, [aff_fr, neg_fr, seulfin_fr, ni_fr, il_fr, mais_fr, puis_fr, serait_fr, peutetre_fr, adv_fr, rep_fr,
                coordgr_fr, plur_fr]).

lemme_de_titre(saint). lemme_de_titre(sainte). lemme_de_titre(saindre). lemme_de_titre('Saint').
titre_produit(Fs, P) :- member(propriete(_, _, P, _), Fs), lemme_de_titre(P).
titre_produit(Fs, P) :- member(evenement(_, P, _), Fs), lemme_de_titre(P).

groupe_entites(Id, Fs, Mots, Es) :- entites_du_groupe(Fs, Id, Mots, Es).
sujet_entites(_, _, aucun, []) :- !.
sujet_entites(Id, Fs, Mot, Es) :- entites_du_mot(Fs, Id, Mot, Es).

% aucune coréférence (directe ou par transitivité) entre le sujet et le groupe
sans_lien(Fs, Sujets, Groupe) :-
    forall(( member(S, Sujets), member(G, Groupe), S \== G ),
           assertion(\+ lies(Fs, S, G))).
avec_lien(Fs, Sujets, Groupe) :- once(( member(S, Sujets), member(G, Groupe), lies(Fs, S, G) )).

nom_non_affirme(Fs, A) :- qualif(Fs, A, q(_, non_affirme, _)).

:- begin_tests(portee_identite_nie).

% I-b : entités, noms et propriétés du groupe en modalite non_affirme
test(groupe_non_affirme, [forall(cas_nie(Id, _, Mots))]) :-
    lire(identites, Id, Fs), groupe_entites(Id, Fs, Mots, Es),
    forall(member(E, Es),
           ( qualif(Fs, E, q(Pol, Mod, Por)),
             assertion(Id-E-Mod == Id-E-non_affirme),
             noms_de(Fs, E, Ns), proprietes_de(Fs, E, Qs), append(Ns, Qs, As),
             forall(member(A, As), assertion(nom_non_affirme(Fs, A))),
             assertion(Pol-Por \== neg-source) )).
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
% en anglais, l'arbre réel rattache « Michael » par flat à « George » : on exige que Michel reste affirmé et que Georges
% ne soit ni affirmé ni lié au sujet
test(correction_en) :-
    lire(identites, mais_en, Fs),
    entites_du_mot(Fs, mais_en, 'Michael', Ms), entites_du_mot(Fs, mais_en, 'George', Gs),
    entites_du_mot(Fs, mais_en, figure, Ss),
    forall(member(M, Ms), assertion(figuree(Fs, M))),
    forall(member(G, Gs), ( qualif(Fs, G, q(_, Mod, _)), assertion(Mod == non_affirme) )),
    sans_lien(Fs, Ss, Gs).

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

:- begin_tests(portee_identite_affirme).

% témoins positifs : le groupe est affirmé, figuré, et lié au sujet (I-a)
test(groupe_affirme_et_lie, [forall(cas_affirme(Id, Su, Mots))]) :-
    lire(identites, Id, Fs), groupe_entites(Id, Fs, Mots, Gs), sujet_entites(Id, Fs, Su, Ss),
    forall(member(G, Gs), ( qualif(Fs, G, Q), assertion(Id-Q == Id-q(pos, affirme, represente)) )),
    forall(member(S, Ss), assertion(figuree(Fs, S))),
    assertion(avec_lien(Fs, Ss, Gs)).
% « pas seulement » : Georges présent (arbre réel à épithète : la coréférence n'est pas exigée)
test(focalisation_fr_present, [forall(cas_present(Id, Mot))]) :-
    lire(identites, Id, Fs), entites_du_mot(Fs, Id, Mot, Gs),
    forall(member(G, Gs), assertion(figuree(Fs, G))).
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

% sous l'option : aucun coref entre le sujet et le saint, et le saint reste affirmé
test(aucun_coref, [forall(preposition(Id, Su, Saint))]) :-
    lire(identites, Id, Fs), entites_du_mot(Fs, Id, Su, Ss), entites_du_mot(Fs, Id, Saint, Gs),
    sans_lien(Fs, Ss, Gs),
    forall(member(G, Gs), ( qualif(Fs, G, Q), assertion(Id-Q == Id-q(pos, affirme, represente)) )).
% aucune coréférence n'est émise pour un prédicat qui a un « case »
test(aucun_coref_sur_le_predicat, [forall((preposition(Id, _, Saint), defaut_case(Id)))]) :-
    lire(identites, Id, Fs), entites_du_mot(Fs, Id, Saint, Gs),
    forall(member(G, Gs), assertion(\+ ( member(coref(G, _), Fs) ; member(coref(_, G), Fs) ))).
% sans l'option, le défaut reste (« il est signalé à part »)
test(defaut_case_sans_option_lecture_actuelle, [forall((preposition(Id, Su, Saint), defaut_case(Id)))]) :-
    lire(sans, Id, Fs), entites_du_mot(Fs, Id, Su, Ss), entites_du_mot(Fs, Id, Saint, Gs),
    assertion(avec_lien(Fs, Ss, Gs)).
% le défaut avec « case » touche aussi la seconde phrase « Saint George is on the left » : sous l'option, aucune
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

:- begin_tests(portee_identite_titre).

% I-e : sous l'option, aucune propriété, aucun événement tiré du titre quand le groupe est attribut
test(aucun_titre, [forall(titre_attribut(Id))]) :-
    lire(identites, Id, Fs),
    findall(P, titre_produit(Fs, P), Ps), assertion(Id-Ps == Id-[]).
% et aucun rôle ne reste accroché à un événement absent
test(aucun_role_orphelin, [forall(titre_attribut(Id))]) :-
    lire(identites, Id, Fs),
    forall(member(role(V, _, _), Fs), assertion(memberchk(evenement(V, _, _), Fs))).
% négatif : hors de l'attribut (« est derrière saint Georges »), la lecture du titre ne change pas
test(hors_attribut_inchange) :-
    lire(sans, derriere_fr, F0), lire(identites, derriere_fr, Fs),
    findall(P, titre_produit(F0, P), P0), findall(P, titre_produit(Fs, P), P1), assertion(P1 == P0).
% la lecture actuelle : le titre produit bien une propriété ou un événement sans l'option
test(sans_option_titre_lu_lecture_actuelle, [forall(member(Id, [aff_fr, neg_fr, ni_fr, rep_fr]))]) :-
    lire(sans, Id, Fs), assertion(titre_produit(Fs, _)).

:- end_tests(portee_identite_titre).

% les assertions restent valides (docs/ASSERTIONS.md) sous chaque option
:- use_module('../../oedipamaas/socle/assertions', []).
:- begin_tests(portee_identite_valides).
test(assertions_valides, [forall(cas_de_portee(Id, _, _, _))]) :-
    lire(identites, Id, Fs), assertions:valider(Fs, Err), assertion(Id-Err == Id-[]).
:- end_tests(portee_identite_valides).
