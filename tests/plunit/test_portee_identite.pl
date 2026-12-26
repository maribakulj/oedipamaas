/*  La portée, partie I : l'identité niée, sur les ASSERTIONS (coref, polarite, modalite, portee ; propriétés et
    événements du titre). docs/PORTEE_NEGATION_MODALITE.md 0.6, § « Mise en œuvre de I et III » et « Décisions de l'implémentation », option de sûreté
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
                coordgr_fr, plur_fr, seul_fr, uniq_fr, plus_fr, vraiment_fr, reell_fr, certes_fr]).

% les phrases où la lecture sans option porte un titre NIÉ sur un groupe attribut : une réfutation qui doit disparaître
% (0.6 : I-e est une correction de la lecture de base, sans I-REFUTATION)
titre_nie(neg_fr). titre_nie(seulfin_fr). titre_nie(ni_fr). titre_nie(mais_fr). titre_nie(puis_fr).

lemme_de_titre(saint). lemme_de_titre(sainte). lemme_de_titre(saindre). lemme_de_titre('Saint').
titre_produit(Fs, P) :- member(propriete(_, _, P, _), Fs), lemme_de_titre(P).
titre_produit(Fs, P) :- member(evenement(_, P, _), Fs), lemme_de_titre(P).
titre_assertion(Fs, P, A) :- member(propriete(A, _, P, _), Fs), lemme_de_titre(P).
titre_assertion(Fs, P, A) :- member(evenement(A, P, _), Fs), lemme_de_titre(P).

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

% 0.6 : « I-b ne touche aucune assertion de polarite neg » ; « ni … ni » est déjà nié par la lecture actuelle
niees(Fs, Es, L) :-
    findall(Cle-Q, ( member(E, Es), assertion_du_groupe(Fs, E, Cle, A), Cle \= propriete(_, _), qualif(Fs, A, Q),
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

:- begin_tests(portee_identite_titre, [setup(installer_k), cleanup(ranger_k)]).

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
% 0.6 : le titre NIÉ disparaît aussi ; la réfutation qu'il portait (polarite neg, affirmée) n'est plus là : attendu
test(titre_nie_disparait, [forall(( titre_nie(Id), member(O, [identites, deux]) ))]) :-
    lire(sans, Id, F0),
    assertion(( titre_assertion(F0, _, A0), qualif(F0, A0, q(neg, affirme, _)) )),
    lire(O, Id, Fs),
    findall(P-Q, ( titre_assertion(Fs, P, A), qualif(Fs, A, Q) ), Restants),
    assertion(Id-O-Restants == Id-O-[]).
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

% les assertions restent valides (docs/ASSERTIONS.md) sous chaque option
:- use_module('../../oedipamaas/socle/assertions', []).
:- begin_tests(portee_identite_valides).
test(assertions_valides, [forall(cas_de_portee(Id, _, _, _))]) :-
    lire(identites, Id, Fs), assertions:valider(Fs, Err), assertion(Id-Err == Id-[]).
:- end_tests(portee_identite_valides).
