/*  Les tests d'IMPLÉMENTATION de PR-1 (passif réduit des libellés Iconclass anglais ; docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md, § 13).
    Les tests de SPÉCIFICATION sont écrits par un autre agent. Ici : des analyses écrites à la main (fixtures synthétiques, aucune base, aucun
    analyseur) qui vérifient les conditions 1 à 4 de la règle, les quatre cas (passif, avec_attribut, voix_indeterminee, indetermine), le signal (l'option
    libelle_iconclass : jamais un texte, jamais le français), les raisons et la règle de statut. Spécification v0.5 : R1 (forme ambiguë), R2 (« by » de
    manière), R3 (patient ambigu), R4 (titre en tête) et les rôles obliques (groupe passif_reduit_v05). Spécification v0.6 : la liste fermée des locutions de
    forme (groupe passif_reduit_v06). Spécification v0.7 (§ 3 septies) : le sujet hérité prudent et la négation de la coordination (groupe passif_reduit_v07).
    Spécification v0.8 (§ 3 octies) : des principes au lieu de listes (forme syncrétique, agent en « by » et lieu en « in » par les types WordNet ;
    groupe passif_reduit_v08). Les listes de R2 et de la v0.6 et la substitution de titre (R4) sont retirées : les tests de ces groupes suivent la v0.8.

    GROUPES
      lecture      les rôles lus par interpreter/7 avec et sans l'option libelle_iconclass.
      conditions   passif_reduit_jeton/3 (par passifs_reduits/3) : chaque condition, à vrai, à faux, à inconnu.
      raisons      raisons_passif_reduit/3 et la requête du compilateur : la langue, l'absence de doublon.
      statut       la règle « compilee -> partielle, les autres inchangés » (compilation:statut_avec_lecture/4 et requetes_iconclass:avec_lecture/6).
      v05          forme syncrétique, « by » sans agent, patient ambigu, rôles obliques, leurs raisons et la non-fuite vers la lecture des textes.
      v06          les noms de forme et d'attribut : aucun lieu.
      v07          la raison passif_reduit_sujet_herite et l'absence d'héritage sous une négation.  */
:- use_module('../../oedipamaas/socle/interpretation', []).
:- use_module('../../oedipamaas/socle/compilation', []).
:- use_module('../../oedipamaas/socle/requetes_iconclass', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- encoding(utf8).

% la chaîne du compilateur consulte WordNet (composés, singuliers), et la règle (v0.8) les verbes et les fichiers lexicographiques : un extrait
% synthétique, aux types relevés dans WordNet 3.0 pour les mots des fixtures (aucune base chargée)
:- dynamic wordnet:s/6, wordnet:exc/3, wordnet:ins/2, wordnet:lexfile/2.

verbe_wn(set). verbe_wn(put). verbe_wn(come).

noms_wn(angel, [person]).        noms_wn(priest, [person]).       noms_wn(pope, [person]).       noms_wn(shepherd, [person]).
noms_wn(saint, [person]).        noms_wn(soldier, [animal, person]).                              noms_wn(tribe, [group]).
noms_wn(elder, [person, plant]). noms_wn(servant, [person, state]).                               noms_wn(bishop, [person, food, artifact]).
noms_wn(animal, ['Tops']).
noms_wn(hand, [body, person, communication, cognition, location, group, artifact, quantity, animal, act]).
noms_wn(land, [possession, object, location, state, group, act]).
noms_wn(night, [time, state]).   noms_wn(force, [attribute, phenomenon, group, act, person]).
noms_wn(shape, [attribute, 'Tops', body, cognition, state]).
noms_wn(form, [communication, cognition, attribute, body, 'Tops', group, artifact]).
noms_wn(guise, [attribute]).     noms_wn(likeness, [attribute, artifact]).
noms_wn(semblance, [attribute, cognition, artifact]).
noms_wn(appearance, [attribute, event, act, cognition]).
noms_wn(disguise, [attribute, artifact, act]).
noms_wn(presence, [state, location, person, cognition, attribute, act]).
noms_wn(church, [act, artifact, group]).  noms_wn(prison, [artifact, state]).
noms_wn(desert, [location]).     noms_wn(meditation, [cognition]).

extrait_wordnet :-
    forall(( verbe_wn(V), \+ wordnet:s(_, _, V, v, _, _) ), ( atom_concat(v_, V, S), assertz(wordnet:s(S, 1, V, v, 1, 0)) )),
    forall(( noms_wn(N, Ts), \+ wordnet:s(_, _, N, n, _, _) ),
           forall(nth1(K, Ts, T), ( atomic_list_concat([n, N, K], '_', S), atom_concat('noun.', T, Lf),
                                    assertz(wordnet:s(S, 1, N, n, K, 0)), assertz(wordnet:lexfile(S, Lf)) ))).
:- initialization(extrait_wordnet).

% --- Fixtures --------------------------------------------------------------------------------------------------------
% m(Rang, Forme, Lemme, Cat, Traits, Tete, Relation) ; les positions en caractères sont calculées (un espace entre les mots)

phrase_de(Ms0, [phrase(Ms)], Texte) :-
    foldl([m(I, F, L, C, T, H, R), D0-Fs0, D1-Fs]>>(
              atom_length(F, N), Fin is D0 + N, D1 is Fin + 1, Fs0 = [mot(I, F, L, C, T, H, R, D0, Fin)|Fs] ),
          Ms0, 0-Ms, _-[]),
    findall(F, member(m(_, F, _, _, _, _, _), Ms0), Fos), atomic_list_concat(Fos, ' ', Texte).

passe(['Tense'='Past', 'VerbForm'='Fin']).
participe(['Tense'='Past', 'VerbForm'='Part']).
present(['Tense'='Pres', 'VerbForm'='Fin']).

:- discontiguous ex/2.
% « Samuel suckled by Hannah »
ex(allaite, [ m(1, 'Samuel', 'Samuel', 'PROPN', [], 2, nsubj), m(2, suckled, suckle, 'VERB', T, 0, root),
              m(3, by, by, 'ADP', [], 4, case), m(4, 'Hannah', 'Hannah', 'PROPN', [], 2, obl) ]) :- passe(T).
% « David anointed king by priests »
ex(oint, [ m(1, 'David', 'David', 'PROPN', [], 2, nsubj), m(2, anointed, anoint, 'VERB', T, 0, root),
           m(3, king, king, 'NOUN', [], 2, obj), m(4, by, by, 'ADP', [], 5, case), m(5, priests, priest, 'NOUN', [], 2, obl) ]) :- passe(T).
% « monk consecrated bishop by pope »
ex(oint_moine, [ m(1, monk, monk, 'NOUN', [], 2, nsubj), m(2, consecrated, consecrate, 'VERB', T, 0, root),
                 m(3, bishop, bishop, 'NOUN', [], 2, obj), m(4, by, by, 'ADP', [], 5, case), m(5, pope, pope, 'NOUN', [], 2, obl) ]) :- passe(T).
% « Nicholas consecrated bishop » : un objet et un sujet, sans « by » (§ 3 ter : voix indécidable)
ex(sans_by, [ m(1, 'Nicholas', 'Nicholas', 'PROPN', [], 2, nsubj), m(2, consecrated, consecrate, 'VERB', T, 0, root),
              m(3, bishop, bishop, 'NOUN', [], 2, obj) ]) :- passe(T).
% le même, noms communs (pour la requête), avec un « in » : un complément de lieu qui n'est pas « by »
ex(sans_by_moine, [ m(1, monk, monk, 'NOUN', [], 2, nsubj), m(2, consecrated, consecrate, 'VERB', T, 0, root),
                    m(3, bishop, bishop, 'NOUN', [], 2, obj), m(4, in, in, 'ADP', [], 5, case),
                    m(5, church, church, 'NOUN', [], 2, obl) ]) :- passe(T).
% le participe étiqueté Voice=Pass, avec objet et sujet, sans « by » : indécidable aussi
ex(sans_by_voix_pass, [ m(1, 'Nicholas', 'Nicholas', 'PROPN', [], 2, nsubj), m(2, consecrated, consecrate, 'VERB', T, 0, root),
                        m(3, bishop, bishop, 'NOUN', [], 2, obj) ]) :- participe(P), T = ['Voice'='Pass'|P].
% « man crowned king » en acl, avec un nsubj propre : le nom de tête ne reçoit pas de rôle non plus
ex(sans_by_acl, [ m(1, man, man, 'NOUN', [], 0, root), m(2, he, he, 'PRON', ['PronType'='Prs'], 3, nsubj),
                  m(3, crowned, crown, 'VERB', T, 1, acl), m(4, king, king, 'NOUN', [], 3, obj) ]) :- passe(T).
% « Samuel mocked and crowned king » : le conjoint hérite le sujet de son gouverneur
ex(herite, [ m(1, 'Samuel', 'Samuel', 'PROPN', [], 2, nsubj), m(2, mocked, mock, 'VERB', T, 0, root),
             m(3, and, and, 'CCONJ', [], 4, cc), m(4, crowned, crown, 'VERB', T, 2, conj),
             m(5, king, king, 'NOUN', [], 4, obj) ]) :- passe(T).
% le même avec « by » sous le conjoint
ex(herite_by, [ m(1, 'Samuel', 'Samuel', 'PROPN', [], 2, nsubj), m(2, mocked, mock, 'VERB', T, 0, root),
                m(3, and, and, 'CCONJ', [], 4, cc), m(4, crowned, crown, 'VERB', T, 2, conj),
                m(5, king, king, 'NOUN', [], 4, obj), m(6, by, by, 'ADP', [], 7, case),
                m(7, priests, priest, 'NOUN', [], 4, obl) ]) :- passe(T).
% un conjoint de conjoint : le sujet est hérité à travers la chaîne
ex(herite_chaine, [ m(1, 'Samuel', 'Samuel', 'PROPN', [], 2, nsubj), m(2, fed, feed, 'VERB', T, 0, root),
                    m(3, mocked, mock, 'VERB', T, 2, conj), m(4, crowned, crown, 'VERB', T, 3, conj),
                    m(5, king, king, 'NOUN', [], 4, obj) ]) :- passe(T).
% le gouverneur a un sujet mais ne satisfait pas la règle (auxiliaire) : le conjoint non plus
ex(herite_aux, [ m(1, 'Samuel', 'Samuel', 'PROPN', [], 3, 'nsubj:pass'), m(2, was, be, 'AUX', A, 3, 'aux:pass'),
                 m(3, mocked, mock, 'VERB', P, 0, root), m(4, crowned, crown, 'VERB', P, 3, conj),
                 m(5, king, king, 'NOUN', [], 4, obj) ]) :- participe(P), passe(A).
% le gouverneur n'a pas de sujet (« crucified Christ and crowned king ») : rien à hériter
ex(herite_sans_sujet, [ m(1, crucified, crucify, 'VERB', T, 0, root), m(2, 'Christ', 'Christ', 'PROPN', [], 1, obj),
                        m(3, and, and, 'CCONJ', [], 4, cc), m(4, crowned, crown, 'VERB', T, 1, conj),
                        m(5, king, king, 'NOUN', [], 4, obj) ]) :- passe(T).
% conjoint sans VerbForm, sujet hérité : indéterminé
ex(herite_indetermine, [ m(1, 'Samuel', 'Samuel', 'PROPN', [], 2, nsubj), m(2, mocked, mock, 'VERB', T, 0, root),
                         m(3, crowned, crown, 'VERB', ['Tense'='Past'], 2, conj), m(4, king, king, 'NOUN', [], 3, obj) ]) :- passe(T).
% « crucified Christ » : un objet et aucun sujet (§ 3 bis)
ex(antepose, [ m(1, crucified, crucify, 'VERB', T, 0, root), m(2, 'Christ', 'Christ', 'PROPN', [], 1, obj),
               m(3, by, by, 'ADP', [], 4, case), m(4, soldiers, soldier, 'NOUN', [], 1, obl) ]) :- passe(T).
% le même avec une condition non établie (relation dep)
ex(antepose_dep, [ m(1, scene, scene, 'NOUN', [], 0, root), m(2, branded, brand, 'VERB', P, 1, dep),
                   m(3, person, person, 'NOUN', [], 2, obj) ]) :- passe(P).
% « Nicholas was consecrated » n'est pas en cause ; un sujet de sous-relation (nsubj:pass) sans auxiliaire compte comme sujet
ex(oint_sujet_passif, [ m(1, 'David', 'David', 'PROPN', [], 2, 'nsubj:pass'), m(2, anointed, anoint, 'VERB', T, 0, root),
                        m(3, king, king, 'NOUN', [], 2, obj) ]) :- passe(T).
% « Jesse brings sons »
ex(present, [ m(1, 'Jesse', 'Jesse', 'PROPN', [], 2, nsubj), m(2, brings, bring, 'VERB', T, 0, root),
              m(3, sons, son, 'NOUN', [], 2, obj) ]) :- present(T).
% « monk who sold soul »
ex(relative, [ m(1, monk, monk, 'NOUN', [], 0, root), m(2, who, who, 'PRON', ['PronType'='Rel'], 3, nsubj),
               m(3, sold, sell, 'VERB', T, 1, 'acl:relcl'), m(4, soul, soul, 'NOUN', [], 3, obj) ]) :- passe(T).
% « man who was caught and bound » : la coordination dans une relative
ex(relative_coord, [ m(1, man, man, 'NOUN', [], 0, root), m(2, who, who, 'PRON', ['PronType'='Rel'], 3, nsubj),
                     m(3, ran, run, 'VERB', P, 1, 'acl:relcl'), m(4, and, and, 'CCONJ', [], 5, cc),
                     m(5, bound, bind, 'VERB', P, 3, conj) ]) :- passe(P).
% « Christ was crucified and buried » : le premier verbe a un auxiliaire, le conjoint ne satisfait pas la condition 3
ex(auxiliaire, [ m(1, 'Christ', 'Christ', 'PROPN', [], 3, 'nsubj:pass'), m(2, was, be, 'AUX', A, 3, 'aux:pass'),
                 m(3, crucified, crucify, 'VERB', P, 0, root), m(4, and, and, 'CCONJ', [], 5, cc),
                 m(5, buried, bury, 'VERB', P, 3, conj) ]) :- participe(P), passe(A).
% « Samuel fed and suckled by Hannah » : conj d'un passif réduit
ex(coordonnes, [ m(1, 'Samuel', 'Samuel', 'PROPN', [], 2, nsubj), m(2, fed, feed, 'VERB', P, 0, root),
                 m(3, and, and, 'CCONJ', [], 4, cc), m(4, suckled, suckle, 'VERB', P, 2, conj),
                 m(5, by, by, 'ADP', [], 6, case), m(6, 'Hannah', 'Hannah', 'PROPN', [], 4, obl) ]) :- passe(P).
% « child suckled by shepherd » comme épithète (acl) sans Voice=Pass
ex(acl, [ m(1, child, child, 'NOUN', [], 0, root), m(2, suckled, suckle, 'VERB', P, 1, acl),
          m(3, by, by, 'ADP', [], 4, case), m(4, shepherd, shepherd, 'NOUN', [], 2, obl) ]) :- participe(P).
% parataxe
ex(parataxe, [ m(1, scene, scene, 'NOUN', [], 0, root), m(2, ',', ',', 'PUNCT', [], 4, punct),
               m(3, 'Samuel', 'Samuel', 'PROPN', [], 4, nsubj), m(4, suckled, suckle, 'VERB', P, 1, parataxis) ]) :- passe(P).
% indéterminés
ex(sans_forme, [ m(1, 'Samuel', 'Samuel', 'PROPN', [], 2, nsubj), m(2, suckled, suckle, 'VERB', ['Tense'='Past'], 0, root) ]).
ex(relation_dep, [ m(1, scene, scene, 'NOUN', [], 0, root), m(2, suckled, suckle, 'VERB', P, 1, dep) ]) :- passe(P).
ex(tete_absente, [ m(1, 'Samuel', 'Samuel', 'PROPN', [], 2, nsubj), m(2, suckled, suckle, 'VERB', P, 9, acl) ]) :- passe(P).
ex(tete_absente_conj, [ m(1, suckled, suckle, 'VERB', P, 9, conj) ]) :- passe(P).
% faux l'emporte sur inconnu : relation dep mais auxiliaire
ex(faux_et_inconnu, [ m(1, was, be, 'AUX', [], 2, aux), m(2, suckled, suckle, 'VERB', P, 3, dep),
                      m(3, scene, scene, 'NOUN', [], 0, root) ]) :- passe(P).
% copule
ex(copule, [ m(1, 'Samuel', 'Samuel', 'PROPN', [], 3, nsubj), m(2, is, be, 'AUX', [], 3, cop),
             m(3, suckled, suckle, 'VERB', P, 0, root) ]) :- participe(P).
% relation hors de la liste
ex(advcl, [ m(1, scene, scene, 'NOUN', [], 0, root), m(2, suckled, suckle, 'VERB', P, 1, advcl) ]) :- participe(P).
ex(sujet_that, [ m(1, that, that, 'PRON', ['PronType'='Dem'], 2, nsubj), m(2, followed, follow, 'VERB', P, 0, root) ]) :- passe(P).

lecture(Cle, Langue, Options, Fs) :-
    ex(Cle, Ms), phrase_de(Ms, Ph, Texte),
    interpretation:interpreter(Texte, Langue, description, 0, Ph, Fs, Options).

% les rôles lus, en « verbe-rôle-tête de l'entité »
roles(Cle, Langue, Options, Rs) :-
    lecture(Cle, Langue, Options, Fs),
    findall(P-R-T,
            ( member(role(V, R, E), Fs), member(evenement(V, P, _), Fs), member(entite(E, T0, _), Fs),
              ( T0 == nom_propre -> member(nom(_, E, Nom, _), Fs), T = Nom ; T = T0 ) ), Rs0),
    sort(Rs0, Rs).

libelle([libelle_iconclass]).

cas(Cle, Cas) :-
    ex(Cle, Ms), phrase_de(Ms, Ph, _),
    interpretation:passifs_reduits(en, Ph, L),
    findall(F-C, member(passif_reduit(_, _, F, _, _, C), L), Cas).

% --- Lecture ---------------------------------------------------------------------------------------------------------

:- begin_tests(passif_reduit_lecture).

test(patient_et_agent, [nondet]) :-
    libelle(O), roles(allaite, en, O, Rs),
    assertion(Rs == [suckle-agent-'Hannah', suckle-patient-'Samuel']).

test(texte_inchange) :-
    roles(allaite, en, [], Rs),
    assertion(Rs == [suckle-agent-'Samuel']).

test(texte_interpreter_5_inchange) :-
    ex(allaite, Ms), phrase_de(Ms, Ph, Texte),
    interpretation:interpreter(Texte, en, description, Ph, Fs),
    assertion(memberchk(role(_, agent, _), Fs)),
    assertion(\+ memberchk(role(_, patient, _), Fs)).

% l'option d'un appel précédent ne persiste pas : la lecture d'un texte après une définition est celle d'un texte
test(option_non_persistante) :-
    libelle(O), roles(allaite, en, O, _),
    roles(allaite, en, [], Rs),
    assertion(Rs == [suckle-agent-'Samuel']).

test(francais_inchange) :-
    libelle(O), roles(allaite, fr, O, Avec), roles(allaite, fr, [], Sans),
    assertion(Avec == Sans).

test(objet_abstention) :-
    libelle(O), roles(oint, en, O, Rs),
    assertion(Rs == [anoint-agent-priest, anoint-patient-'David']).

test(objet_lecture_active_sans_option) :-
    roles(oint, en, [], Rs),
    assertion(Rs == [anoint-agent-'David', anoint-patient-king]).

% § 3 bis : avec un objet et sans sujet, la lecture d'avant est gardée (« by » compris) et aucune raison n'est émise
test(objet_sans_sujet_inchange) :-
    libelle(O),
    forall(member(Cle, [antepose, antepose_dep]),
           ( lecture(Cle, en, O, Avec), lecture(Cle, en, [], Sans), assertion(Avec == Sans),
             cas(Cle, C), assertion(C == []),
             ex(Cle, Ms), phrase_de(Ms, Ph, _), interpretation:raisons_passif_reduit(en, Ph, Rs), assertion(Rs == []) )),
    roles(antepose, en, O, Rc), assertion(Rc == [crucify-patient-'Christ']).

test(sujet_de_sous_relation) :-
    cas(oint_sujet_passif, C), assertion(C == [anointed-voix_indeterminee]),
    libelle(O), roles(oint_sujet_passif, en, O, Rs), assertion(Rs == []).

% § 3 ter : objet et sujet sans « by », ni le sujet ni l'objet n'ont de rôle ; les autres compléments gardent leur lecture
test(voix_indecidable) :-
    libelle(O),
    forall(member(Cle, [sans_by, sans_by_voix_pass, sans_by_acl]),
           ( roles(Cle, en, O, Rs), assertion(Rs == []) )),
    roles(sans_by_moine, en, O, Rm), assertion(Rm == [consecrate-lieu-church]),
    roles(sans_by_moine, en, [], Ra), assertion(Ra == [consecrate-agent-monk, consecrate-lieu-church, consecrate-patient-bishop]),
    roles(sans_by_acl, en, [], Raa), assertion(Raa \== []).

% l'évènement reste, seuls ses rôles de sujet et d'objet tombent
test(voix_indecidable_evenement, Ps == [consecrate]) :-
    libelle(O), lecture(sans_by, en, O, Fs), findall(P, member(evenement(_, P, _), Fs), Ps).

test(sujet_herite) :-
    libelle(O),
    % voix indécidable : le sujet hérité ne reçoit pas de rôle non plus
    roles(herite, en, O, Rs), assertion(Rs == [mock-patient-'Samuel']),
    roles(herite_chaine, en, O, Rc), assertion(Rc == [feed-patient-'Samuel', mock-patient-'Samuel']),
    % avec « by » : le sujet hérité est patient, « by » agent
    roles(herite_by, en, O, Rb), assertion(Rb == [crown-agent-priest, crown-patient-'Samuel', mock-patient-'Samuel']),
    % un passif réduit sans objet hérite aussi ; sans l'option, rien n'est distribué
    roles(coordonnes, en, O, Rp), assertion(memberchk(suckle-patient-'Samuel', Rp)),
    roles(coordonnes, en, [], Rt), assertion(\+ memberchk(suckle-_-'Samuel', Rt)).

test(sujet_herite_refuse) :-
    libelle(O),
    forall(member(Cle, [herite_aux, herite_sans_sujet]),
           ( lecture(Cle, en, O, Avec), lecture(Cle, en, [], Sans),
             findall(F, ( member(F, Avec), F = role(V, _, _), member(evenement(V, crown, _), Avec) ), Ac),
             findall(F, ( member(F, Sans), F = role(V, _, _), member(evenement(V, crown, _), Sans) ), Sc),
             assertion(Ac == Sc), assertion(Ac \== []) )).

test(present_inchange) :-
    libelle(O), roles(present, en, O, Avec), roles(present, en, [], Sans),
    assertion(Avec == Sans), assertion(Avec \== []).

test(relative_inchangee) :-
    libelle(O), roles(relative, en, O, Avec), roles(relative, en, [], Sans),
    assertion(Avec == Sans), assertion(Avec \== []).

test(conjoint) :-
    libelle(O), roles(coordonnes, en, O, Rs),
    assertion(memberchk(feed-patient-'Samuel', Rs)),
    assertion(memberchk(suckle-agent-'Hannah', Rs)).

test(epithete_acl) :-
    libelle(O), roles(acl, en, O, Rs),
    assertion(Rs == [suckle-agent-shepherd, suckle-patient-child]).

test(indetermine_lecture_d_avant) :-
    libelle(O),
    forall(member(Cle, [sans_forme, relation_dep, tete_absente]),
           ( lecture(Cle, en, O, Avec), lecture(Cle, en, [], Sans), assertion(Avec == Sans) )).

:- end_tests(passif_reduit_lecture).

% --- Conditions ------------------------------------------------------------------------------------------------------

:- begin_tests(passif_reduit_conditions).

test(reconnus, Obtenus == [allaite-[suckled-passif], oint-[anointed-avec_attribut], coordonnes-[fed-passif, suckled-passif],
                           acl-[suckled-passif], parataxe-[suckled-passif]]) :-
    findall(Cle-C, ( member(Cle, [allaite, oint, coordonnes, acl, parataxe]), cas(Cle, C) ), Obtenus).

test(objet_selon_by, Obtenus == [sans_by-[consecrated-voix_indeterminee], sans_by_voix_pass-[consecrated-voix_indeterminee],
                                 sans_by_moine-[consecrated-voix_indeterminee], sans_by_acl-[crowned-voix_indeterminee],
                                 oint_moine-[consecrated-avec_attribut],
                                 herite-[mocked-passif, crowned-voix_indeterminee],
                                 herite_by-[mocked-passif, crowned-avec_attribut],
                                 herite_chaine-[fed-passif, mocked-passif, crowned-voix_indeterminee],
                                 herite_aux-[], herite_sans_sujet-[],
                                 herite_indetermine-[mocked-passif, crowned-indetermine]]) :-
    findall(Cle-C, ( member(Cle, [sans_by, sans_by_voix_pass, sans_by_moine, sans_by_acl, oint_moine, herite, herite_by,
                                  herite_chaine, herite_aux, herite_sans_sujet, herite_indetermine]), cas(Cle, C) ), Obtenus).

test(exclus, Obtenus == [present-[], relative-[], relative_coord-[], auxiliaire-[], faux_et_inconnu-[], copule-[], advcl-[],
                         sujet_that-[]]) :-
    findall(Cle-C, ( member(Cle, [present, relative, relative_coord, auxiliaire, faux_et_inconnu, copule, advcl, sujet_that]),
                     cas(Cle, C) ), Obtenus).

test(indetermines, Obtenus == [sans_forme-[suckled-indetermine], relation_dep-[suckled-indetermine],
                               tete_absente-[suckled-indetermine], tete_absente_conj-[suckled-indetermine]]) :-
    findall(Cle-C, ( member(Cle, [sans_forme, relation_dep, tete_absente, tete_absente_conj]), cas(Cle, C) ), Obtenus).

test(deterministe, C == 1) :-
    ex(coordonnes, Ms), phrase_de(Ms, Ph, _),
    findall(L, interpretation:passifs_reduits(en, Ph, L), Ls), length(Ls, C).

test(autre_langue_vide, L == []) :-
    ex(allaite, Ms), phrase_de(Ms, Ph, _), interpretation:passifs_reduits(fr, Ph, L).

test(langue_inconnue, error(type_error(oneof([en, fr]), de))) :-
    interpretation:passifs_reduits(de, [], _).

:- end_tests(passif_reduit_conditions).

% --- Raisons ---------------------------------------------------------------------------------------------------------

:- begin_tests(passif_reduit_raisons).

raisons(Cle, Rs) :-
    ex(Cle, Ms), phrase_de(Ms, Ph, _), interpretation:raisons_passif_reduit(en, Ph, Rs).

test(avec_attribut, Rs == [passif_reduit_avec_attribut(anoint)]) :- raisons(oint, Rs).
test(voix_indeterminee, Rs == [passif_reduit_voix_indeterminee(consecrate)]) :- raisons(sans_by, Rs).
test(voix_indeterminee_heritee, Rs == [passif_reduit_voix_indeterminee(crown)]) :- raisons(herite, Rs).
% § 3 septies (v0.7) : le patient de « crowned » ne vient que du sujet hérité ; la raison s'ajoute à celle de l'attribut
test(avec_attribut_herite, Rs == [passif_reduit_avec_attribut(crown), passif_reduit_sujet_herite(crown)]) :- raisons(herite_by, Rs).
test(passif_lu_sans_raison, Rs == []) :- raisons(allaite, Rs).
test(indetermine, Rs == [passif_reduit_indetermine(suckle)]) :- raisons(sans_forme, Rs).
test(sans_doublon, Rs == [passif_reduit_avec_attribut(anoint)]) :-
    ex(oint, Ms), phrase_de(Ms, [P], _), interpretation:raisons_passif_reduit(en, [P, P], Rs).

test(francais_sans_raison, Rs == []) :-
    ex(oint, Ms), phrase_de(Ms, Ph, _), interpretation:raisons_passif_reduit(fr, Ph, Rs).

% graphe_requete ne dépend pas de la langue globale pour les passifs : il est aussi appelé hors compilation (détecteurs, contributions)
test(graphe_requete_sans_langue_globale) :-
    ex(oint_moine, Ms), phrase_de(Ms, Ph, Texte),
    requetes_iconclass:graphe(x, en, Texte, Ph, Fs),
    ( nb_current(definitions_langue, _) -> nb_delete(definitions_langue) ; true ),
    requetes_iconclass:graphe_requete(Fs, Ph, all, Cs, _),
    assertion(Cs \== []).

% la requête du compilateur n'a pas de rôle pour l'attribut (sujet nom commun : aucune lecture de WordNet des noms)
test(graphe_requete) :-
    ex(oint_moine, Ms), phrase_de(Ms, Ph, Texte),
    b_setval(definitions_langue, en),
    requetes_iconclass:graphe(x, en, Texte, Ph, Fs),
    requetes_iconclass:graphe_requete(Fs, Ph, all, Cs, _),
    assertion(\+ ( member(role(_, _, E), Cs), member(type(E, bishop), Cs) )),
    findall(R, member(role(_, R, _), Cs), Roles0), msort(Roles0, Roles),
    assertion(Roles == [agent, patient]).

test(graphe_requete_voix_indeterminee) :-
    ex(sans_by_moine, Ms), phrase_de(Ms, Ph, Texte),
    b_setval(definitions_langue, en),
    requetes_iconclass:graphe(x, en, Texte, Ph, Fs),
    requetes_iconclass:graphe_requete(Fs, Ph, all, Cs, _),
    findall(R, member(role(_, R, _), Cs), Roles),
    assertion(Roles == [lieu]).

:- end_tests(passif_reduit_raisons).

% --- Statut ----------------------------------------------------------------------------------------------------------

:- begin_tests(passif_reduit_statut).

test(definition, Obtenus == [partielle-[a, p], partielle-[b, p], non_prise_en_charge-[cle], invalide-[x], compilee-[]]) :-
    findall(S-Rs, ( member(Lect-S0-Rs0, [[p]-compilee-[a], [p]-partielle-[b], [p]-non_prise_en_charge-[cle], [p]-invalide-[x],
                                          []-compilee-[]]),
                    compilation:statut_avec_lecture(Lect, S0-Rs0, S, Rs) ), Obtenus).

test(requete, Obtenus == [partielle-[n, p], partielle-[b, p], non_prise_en_charge-[c, p], non_prise_en_charge-[reference_textuelle],
                          compilee-[n]]) :-
    findall(S-Rs, ( member(Lect-Suff-S0-Rs0, [[p]-requete-compilee-[n], [p]-requete-partielle-[b], [p]-requete-non_prise_en_charge-[c],
                                               [p]-aucune-non_prise_en_charge-[reference_textuelle], []-requete-compilee-[n]]),
                    requetes_iconclass:avec_lecture(Lect, Suff, S0, Rs0, S, Rs) ), Obtenus).

test(seules_les_raisons_de_lecture,
     L == [passif_reduit_avec_attribut(v), passif_reduit_voix_indeterminee(x), passif_reduit_indetermine(w)]) :-
    include(requetes_iconclass:est_de_lecture,
            [non_couvert(a), passif_reduit_avec_attribut(v), nouvelle(b), passif_reduit_voix_indeterminee(x), passif_reduit_indetermine(w)], L).

:- end_tests(passif_reduit_statut).

% --- Spécification v0.5, revue par la v0.8 : forme syncrétique, « by » sans agent, patient ambigu, rôles obliques ----
% comme ex/2, mais des passés finis écrits en toutes lettres (la forme et le lemme comptent pour la forme syncrétique)

v(I, F, L, H, R, m(I, F, L, 'VERB', T, H, R)) :- passe(T).
pn(I, F, H, R, m(I, F, F, 'PROPN', [], H, R)).
nc(I, F, L, H, R, m(I, F, L, 'NOUN', [], H, R)).
prep(I, P, H, m(I, P, P, 'ADP', [], H, case)).

% « Jehoram set out » ; « set out » n'a pas d'agent : lecture d'avant
ex(set_out, [A, B, m(3, out, out, 'ADP', [], 2, 'compound:prt')]) :- pn(1, 'Jehoram', 2, nsubj, A), v(2, set, set, 0, root, B).
% « Samuel set upon throne by angels » : forme syncrétique, agent « by » : passif
ex(set_by, [A, B, C, D, E, F]) :-
    pn(1, 'Samuel', 2, nsubj, A), v(2, set, set, 0, root, B), prep(3, upon, 4, C), nc(4, throne, throne, 2, obl, D),
    prep(5, by, 6, E), nc(6, angels, angel, 2, obl, F).
% « by night Joshua come » : seul « by night », qui n'est pas un agent : lecture d'avant, sans raison
ex(come_night, [A, B, C, D]) :-
    prep(1, by, 2, A), nc(2, night, night, 4, obl, B), pn(3, 'Joshua', 4, nsubj, C), v(4, come, come, 0, root, D).
% « beloved » n'est pas la forme de base d'un verbe : pas syncrétique
ex(beloved, [A, B]) :- pn(1, 'Psyche', 2, nsubj, A), v(2, beloved, beloved, 0, root, B).
% « Samuel mocked and put in prison » : la condition porte sur le verbe lu (« put » n'est pas lu, « mocked » si)
ex(put_conj, [A, B, C, D, E, F]) :-
    pn(1, 'Samuel', 2, nsubj, A), v(2, mocked, mock, 0, root, B), m(3, and, and, 'CCONJ', [], 4, cc) = C,
    v(4, put, put, 2, conj, D), prep(5, in, 6, E), nc(6, prison, prison, 4, obl, F).
% « Samuel put and crowned by Christ » : le gouverneur syncrétique sans « by » n'est pas lu, le conjoint hérite quand même
ex(gouverneur_ambigu, [A, B, C, D, E, F]) :-
    pn(1, 'Samuel', 2, nsubj, A), v(2, put, put, 0, root, B), m(3, and, and, 'CCONJ', [], 4, cc) = C,
    v(4, crowned, crown, 2, conj, D), prep(5, by, 6, E), pn(6, 'Christ', 4, obl, F).

% « by » : agent selon les types
ex(by_land, [A, B, C, D]) :- pn(1, 'Joseph', 2, nsubj, A), v(2, led, lead, 0, root, B), prep(3, by, 4, C), nc(4, land, land, 2, obl, D).
ex(by_the_hand, [A, B, C, D, E]) :-
    pn(1, 'Joseph', 2, nsubj, A), v(2, led, lead, 0, root, B), prep(3, by, 5, C), m(4, the, the, 'DET', [], 5, det) = D,
    nc(5, hand, hand, 2, obl, E).
ex(by_his_hand, [A, B, C, D, E]) :-
    pn(1, 'Joseph', 2, nsubj, A), v(2, led, lead, 0, root, B), prep(3, by, 5, C),
    m(4, his, his, 'PRON', [], 5, 'nmod:poss') = D, nc(5, hand, hand, 2, obl, E).
ex(by_servant, [A, B, C, D]) :- pn(1, 'Joseph', 2, nsubj, A), v(2, led, lead, 0, root, B), prep(3, by, 4, C), nc(4, servant, servant, 2, obl, D).
ex(oint_by_force, [A, B, C, D, E]) :-
    pn(1, 'David', 2, nsubj, A), v(2, anointed, anoint, 0, root, B), nc(3, king, king, 2, obj, C), prep(4, by, 5, D),
    nc(5, force, force, 2, obl, E).

% patient ambigu
ex(miracle, [A, B, C, D, E]) :-
    nc(1, miracle, miracle, 5, nsubj, A), prep(2, of, 4, B), m(3, the, the, 'DET', [], 4, det) = C, nc(4, rod, rod, 1, nmod, D),
    v(5, changed, change, 0, root, E).
ex(miracle_moses, [A, B, C, D, E, F, G]) :-
    nc(1, miracle, miracle, 4, nsubj, A), prep(2, of, 3, B), nc(3, rod, rod, 1, nmod, C), v(4, changed, change, 0, root, D),
    prep(5, by, 6, E), pn(6, 'Moses', 4, obl, F), G = m(7, '.', '.', 'PUNCT', [], 4, punct).
ex(mary_of_egypt, [A, B, C, D]) :- pn(1, 'Mary', 4, nsubj, A), prep(2, of, 3, B), pn(3, 'Egypt', 1, nmod, C), v(4, carried, carry, 0, root, D).
ex(ex_voto_acl, [A, B, C, D]) :-
    nc(1, 'ex-voto', 'ex-voto', 0, root, A), prep(2, of, 3, B), nc(3, woman, woman, 1, nmod, C),
    m(4, healed, heal, 'VERB', T, 1, acl) = D, participe(T).

% titres : la convention générale du lecteur (le titre est la tête de l'entité, le nom suit), sans substitution
ex(ambrose_point, [A, B, C, D, E, F]) :-
    pn(1, 'Augustine', 2, nsubj, A), v(2, baptized, baptize, 0, root, B), prep(3, by, 4, C), pn(4, 'St', 2, obl, D),
    m(5, '.', '.', 'PUNCT', [], 6, punct) = E, pn(6, 'Ambrose', 4, flat, F).
ex(ambrose_saint, [A, B, C, D, E]) :-
    pn(1, 'Augustine', 2, nsubj, A), v(2, baptized, baptize, 0, root, B), prep(3, by, 4, C), nc(4, saint, saint, 2, obl, D),
    pn(5, 'Ambrose', 4, appos, E).
ex(lucy, [A, B, C]) :- pn(1, 'St', 3, nsubj, A), pn(2, 'Lucy', 1, flat, B), v(3, beheaded, behead, 0, root, C).
ex(saint_de_sienne, [A, B, C, D, E, F]) :-
    pn(1, 'Augustine', 2, nsubj, A), v(2, baptized, baptize, 0, root, B), prep(3, by, 4, C), nc(4, saint, saint, 2, obl, D),
    prep(5, of, 6, E), pn(6, 'Siena', 4, nmod, F).

% obliques
ex(forme, [A, B, C, D, E, F, G, H]) :-
    pn(1, 'Philyra', 2, nsubj, A), v(2, loved, love, 0, root, B), prep(3, by, 4, C), pn(4, 'Saturn', 2, obl, D),
    prep(5, in, 6, E), nc(6, shape, shape, 2, obl, F), prep(7, of, 8, G), nc(8, horse, horse, 6, nmod, H).
ex(fragment, [A, B, C, D, E, F, G]) :-
    nc(1, gestures, gesture, 2, nsubj, A), v(2, mentioned, mention, 0, root, B), prep(3, under, 4, C),
    m(4, 'A', 'A', 'NOUN', [], 2, obl) = D, m(5, '31', '31', 'NUM', [], 4, nummod) = E, m(6, '25', '25', 'NUM', [], 4, nummod) = F,
    m(7, '1', '1', 'NUM', [], 4, nummod) = G.
ex(avec_sans_agent, [A, B, C, D]) :- pn(1, 'Stephen', 2, nsubj, A), v(2, stoned, stone, 0, root, B), prep(3, with, 4, C), nc(4, stones, stone, 2, obl, D).
ex(avec_agent, [A, B, C, D, E, F]) :-
    pn(1, 'Stephen', 2, nsubj, A), v(2, stoned, stone, 0, root, B), prep(3, by, 4, C), nc(4, soldiers, soldier, 2, obl, D),
    prep(5, with, 6, E), nc(6, stones, stone, 2, obl, F).
ex(avec_voix, [A, B, C, D, E]) :-
    pn(1, 'Peter', 2, nsubj, A), v(2, struck, strike, 0, root, B), nc(3, man, man, 2, obj, C), prep(4, with, 5, D),
    nc(5, sword, sword, 2, obl, E).

:- begin_tests(passif_reduit_v05).

nouveaux([set_out, set_by, come_night, beloved, put_conj, gouverneur_ambigu, by_land, by_the_hand, by_his_hand, by_servant, oint_by_force,
          miracle, miracle_moses, mary_of_egypt, ex_voto_acl, ambrose_point, ambrose_saint, lucy, saint_de_sienne, forme, fragment,
          avec_sans_agent, avec_agent, avec_voix]).

raisons5(Cle, Rs) :- ex(Cle, Ms), phrase_de(Ms, Ph, _), interpretation:raisons_passif_reduit(en, Ph, Rs).
lus(Cle, Rs) :- libelle(O), roles(Cle, en, O, Rs).
avant(Cle, Rs) :- roles(Cle, en, [], Rs).

test(syncretique_sans_agent_lecture_d_avant) :-
    forall(member(Cle, [set_out, come_night]),
           ( lus(Cle, Rs), avant(Cle, Ra), assertion(Rs == Ra), cas(Cle, C), assertion(C == []), raisons5(Cle, R), assertion(R == []) )).
test(syncretique_avec_agent) :- lus(set_by, Rs), assertion(Rs == [set-agent-angel, set-patient-'Samuel']).
test(sans_verbe_de_base) :- cas(beloved, C), assertion(C == [beloved-passif]), lus(beloved, Rs), assertion(Rs == [beloved-patient-'Psyche']).
test(syncretique_verbe_lu) :- cas(put_conj, C), assertion(C == [mocked-passif]),
    lus(put_conj, Rs), assertion(Rs == [mock-patient-'Samuel', put-lieu-prison]).
test(syncretique_pas_le_gouverneur) :-
    cas(gouverneur_ambigu, C), assertion(C == [crowned-passif]),
    lus(gouverneur_ambigu, Rs), assertion(memberchk(crown-patient-'Samuel', Rs)), assertion(memberchk(crown-agent-'Christ', Rs)).

% v0.8 : « by land », « by the hand », « by his hand », « by servant » (servant a aussi un sens d'état) : aucun agent, avec la raison
test(by_sans_agent, [forall(member(Cle, [by_land, by_the_hand, by_his_hand, by_servant]))]) :-
    lus(Cle, Rs), assertion(Rs == [lead-patient-'Joseph']),
    raisons5(Cle, R), assertion(R == [by_non_agentif(lead)]).
test(by_sans_agent_voix_indeterminee) :-
    cas(oint_by_force, C), assertion(C == [anointed-voix_indeterminee]),
    lus(oint_by_force, Rs), assertion(Rs == []),
    raisons5(oint_by_force, R), assertion(R == [by_non_agentif(anoint), passif_reduit_voix_indeterminee(anoint)]).

test(r3_ambigu) :-
    lus(miracle, Rs), assertion(Rs == []), raisons5(miracle, R), assertion(R == [passif_reduit_patient_ambigu(change)]),
    lus(miracle_moses, Rm), assertion(Rm == [change-agent-'Moses']).
test(r3_epithete) :- raisons5(ex_voto_acl, R), assertion(R == [passif_reduit_patient_ambigu(heal)]).
test(r3_nom_propre) :- lus(mary_of_egypt, Rs), assertion(Rs == [carry-patient-'Mary']), raisons5(mary_of_egypt, R), assertion(R == []).

% v0.8 : plus de substitution de titre ; « St » (PROPN) est un nom propre, donc un agent possible ; l'entité est celle de la convention générale
test(titre_agent) :-
    lus(ambrose_saint, Rs), assertion(Rs == [baptize-agent-saint, baptize-patient-'Augustine']),
    libelle(O), lecture(ambrose_saint, en, O, Fs),
    assertion(( member(entite(E, saint, _), Fs), member(nom(_, E, 'Ambrose', _), Fs) )),
    raisons5(ambrose_saint, R), assertion(R == []).
% limite : « St . Ambrose » (le point en un jeton) coupe le nom du titre ; l'agent est l'entité « st », sans nom (R4 le recollait ; point remonté)
test(titre_agent_avec_point) :-
    lus(ambrose_point, Rs), assertion(Rs == [baptize-agent-st, baptize-patient-'Augustine']),
    libelle(O), lecture(ambrose_point, en, O, Fs),
    assertion(( member(entite(E, st, _), Fs), \+ member(nom(_, E, _, _), Fs) )),
    raisons5(ambrose_point, R), assertion(R == []).
test(titre_patient) :- lus(lucy, Rs), assertion(Rs == [behead-patient-st]),
    libelle(O), lecture(lucy, en, O, Fs), assertion(( member(entite(E, st, _), Fs), member(nom(_, E, 'Lucy', _), Fs) )).
test(titre_sans_nom) :- lus(saint_de_sienne, Rs), assertion(memberchk(baptize-agent-saint, Rs)).
test(titre_texte_inchange) :-
    lecture(ambrose_point, en, [], Fs), assertion(member(entite(_, st, _), Fs)).

test(forme_de) :-
    lus(forme, Rs), assertion(Rs == [love-agent-'Saturn', love-patient-'Philyra']),
    raisons5(forme, R), assertion(R == [oblique_non_lu(love, in)]).
test(fragment) :-
    lus(fragment, Rs), assertion(Rs == [mention-patient-gesture]),
    avant(fragment, Ra), assertion(memberchk(mention-lieu-a, Ra)),
    raisons5(fragment, R), assertion(R == [oblique_non_lu(mention, under)]).
test(with_sans_agent) :-
    lus(avec_sans_agent, Rs), assertion(Rs == [stone-patient-'Stephen']),
    raisons5(avec_sans_agent, R), assertion(R == [oblique_non_lu(stone, with)]).
test(with_avec_agent) :-
    lus(avec_agent, Rs), assertion(Rs == [stone-agent-soldier, stone-instrument-stone, stone-patient-'Stephen']),
    raisons5(avec_agent, R), assertion(R == []).
test(with_voix_indeterminee) :-
    cas(avec_voix, C), assertion(C == [struck-voix_indeterminee]),
    lus(avec_voix, Rs), assertion(Rs == []),
    raisons5(avec_voix, R), assertion(R == [passif_reduit_voix_indeterminee(strike), oblique_non_lu(strike, with)]).

% sans l'option, aucune des règles n'agit
test(sans_option_aucune_regle) :-
    nouveaux(Ks),
    forall(member(Cle, Ks),
           ( lecture(Cle, fr, [libelle_iconclass], Fo), lecture(Cle, fr, [], Fs), assertion(Fo == Fs) )).
test(raisons_determinees, N == 1) :-
    ex(oint_by_force, Ms), phrase_de(Ms, Ph, _), findall(R, interpretation:raisons_passif_reduit(en, Ph, R), Ls), length(Ls, N).

:- end_tests(passif_reduit_v05).

% --- Spécification v0.6 : les locutions de forme ---------------------------------------------------------------------
% « Iris fetched in the likeness of Laodice », avec chacun des noms : locution(Nom, Mots)

locution(N, [A, B, C, D, E, F, G]) :-
    pn(1, 'Iris', 2, nsubj, A), v(2, fetched, fetch, 0, root, B), prep(3, in, 5, C), m(4, the, the, 'DET', [], 5, det) = D,
    nc(5, N, N, 2, obl, E), prep(6, of, 7, F), pn(7, 'Laodice', 5, nmod, G).

lecture_locution(N, Options, Roles) :-
    locution(N, Ms), phrase_de(Ms, Ph, Texte),
    interpretation:interpreter(Texte, en, description, 0, Ph, Fs, Options),
    findall(R-L, ( member(role(_, R, E), Fs), libelle_entite(Fs, E, L) ), Rs0), msort(Rs0, Roles).
libelle_entite(Fs, E, L) :- ( memberchk(nom(_, E, N, _), Fs) -> L = N ; memberchk(entite(E, L, _), Fs) ).
raisons_locution(N, Rs) :- locution(N, Ms), phrase_de(Ms, Ph, _), interpretation:raisons_passif_reduit(en, Ph, Rs).

:- begin_tests(passif_reduit_v06).

test(aucun_lieu, [forall(member(N, [shape, form, guise, likeness, semblance, appearance, disguise]))]) :-
    libelle(O),
    lecture_locution(N, O, Rs), assertion(Rs == [patient-'Iris']),
    raisons_locution(N, R), assertion(R == [oblique_non_lu(fetch, in)]).

% v0.8 : « presence » a un sens d'attribut : pas de lieu (la liste de la v0.6 le laissait lieu)
test(presence_a_un_sens_d_attribut) :-
    libelle(O),
    lecture_locution(presence, O, Rs), assertion(Rs == [patient-'Iris']),
    raisons_locution(presence, R), assertion(R == [oblique_non_lu(fetch, in)]).

% un texte n'est pas touché : sans l'option, le lieu reste
test(texte_inchange) :-
    lecture_locution(likeness, [], Rs), assertion(memberchk(lieu-likeness, Rs)).

:- end_tests(passif_reduit_v06).

% --- Spécification v0.7 : sujet hérité prudent, pas d'héritage sous une négation --------------------------------------
% « Samuel fed and suckled » : coordination(Variante, Mots) ; la variante place (ou non) une négation

adv(I, F, L, T, H, m(I, F, L, 'PART', T, H, advmod)).

% sans négation : « suckled » hérite « Samuel »
ex(h_sans, [ A, B, C, D ]) :-
    pn(1, 'Samuel', 2, nsubj, A), v(2, fed, feed, 0, root, B), m(3, and, and, 'CCONJ', [], 4, cc) = C, v(4, suckled, suckle, 2, conj, D).
% « not » sur le gouverneur
ex(h_neg_tete, [ A, N, B, C, D ]) :-
    pn(1, 'Samuel', 3, nsubj, A), adv(2, not, not, [], 3, N), v(3, fed, feed, 0, root, B),
    m(4, and, and, 'CCONJ', [], 5, cc) = C, v(5, suckled, suckle, 3, conj, D).
% « never » sur le gouverneur
ex(h_never, [ A, N, B, C, D ]) :-
    pn(1, 'Samuel', 3, nsubj, A), adv(2, never, never, [], 3, N), v(3, fed, feed, 0, root, B),
    m(4, and, and, 'CCONJ', [], 5, cc) = C, v(5, suckled, suckle, 3, conj, D).
% « n't » : lemme autre, trait Polarity=Neg
ex(h_neg_trait, [ A, N, B, C, D ]) :-
    pn(1, 'Samuel', 3, nsubj, A), adv(2, 'n\'t', 'n\'t', ['Polarity'='Neg'], 3, N), v(3, fed, feed, 0, root, B),
    m(4, and, and, 'CCONJ', [], 5, cc) = C, v(5, suckled, suckle, 3, conj, D).
% « not » sur le conjoint
ex(h_neg_conj, [ A, B, C, N, D ]) :-
    pn(1, 'Samuel', 2, nsubj, A), v(2, fed, feed, 0, root, B), m(3, and, and, 'CCONJ', [], 5, cc) = C,
    adv(4, not, not, [], 5, N), v(5, suckled, suckle, 2, conj, D).
% « not » rattaché à la conjonction « cc »
ex(h_neg_cc, [ A, B, C, N, D ]) :-
    pn(1, 'Samuel', 2, nsubj, A), v(2, fed, feed, 0, root, B), m(3, but, but, 'CCONJ', [], 5, cc) = C,
    adv(4, not, not, [], 3, N), v(5, suckled, suckle, 2, conj, D).
% « not » sur un autre conjoint de la coordination
ex(h_neg_frere, [ A, B, N, C, D ]) :-
    pn(1, 'Samuel', 2, nsubj, A), v(2, fed, feed, 0, root, B), adv(3, not, not, [], 4, N), v(4, mocked, mock, 2, conj, C),
    v(5, suckled, suckle, 2, conj, D).
% « not » en tête d'une chaîne de conj
ex(h_neg_chaine, [ A, N, B, C, D ]) :-
    pn(1, 'Samuel', 3, nsubj, A), adv(2, not, not, [], 3, N), v(3, fed, feed, 0, root, B), v(4, mocked, mock, 3, conj, C),
    v(5, suckled, suckle, 4, conj, D).
% sous négation, « by » reste l'agent du conjoint
ex(h_neg_by, [ A, N, B, C, D, E, F ]) :-
    pn(1, 'Samuel', 3, nsubj, A), adv(2, not, not, [], 3, N), v(3, fed, feed, 0, root, B),
    m(4, and, and, 'CCONJ', [], 5, cc) = C, v(5, suckled, suckle, 3, conj, D), prep(6, by, 7, E), pn(7, 'Hannah', 5, obl, F).
% sous négation, avec objet : la voix reste indécidable, l'objet ne reçoit aucun rôle (rien n'est ajouté)
ex(h_neg_objet, [ A, N, B, C, D, E ]) :-
    pn(1, 'Samuel', 3, nsubj, A), adv(2, not, not, [], 3, N), v(3, mocked, mock, 0, root, B),
    m(4, and, and, 'CCONJ', [], 5, cc) = C, v(5, crowned, crown, 3, conj, D), nc(6, king, king, 5, obj, E).
% une négation hors de la coordination (sur un nom) ne bloque pas l'héritage
ex(h_neg_hors, [ A, B, C, D, E, F ]) :-
    pn(1, 'Samuel', 2, nsubj, A), v(2, fed, feed, 0, root, B), m(3, and, and, 'CCONJ', [], 4, cc) = C, v(4, suckled, suckle, 2, conj, D),
    adv(5, not, not, [], 6, E), nc(6, milk, milk, 4, obl, F).

:- begin_tests(passif_reduit_v07).

lus(Cle, Rs) :- libelle(O), roles(Cle, en, O, Rs).
avant(Cle, Rs) :- roles(Cle, en, [], Rs).
raisons5(Cle, Rs) :- ex(Cle, Ms), phrase_de(Ms, Ph, _), interpretation:raisons_passif_reduit(en, Ph, Rs).
raisons(Cle, Rs) :- raisons5(Cle, Rs).

test(heritage_avec_raison) :-
    lus(h_sans, Rs), assertion(Rs == [feed-patient-'Samuel', suckle-patient-'Samuel']),
    raisons5(h_sans, R), assertion(R == [passif_reduit_sujet_herite(suckle)]).
% le sujet propre ne donne pas la raison
test(sujet_propre_sans_raison) :- raisons(allaite, R), assertion(R == []).
% voix indécidable : aucun rôle hérité, donc pas de raison d'héritage
test(voix_indeterminee_sans_raison) :-
    raisons(herite, R), assertion(R == [passif_reduit_voix_indeterminee(crown)]).
test(heritage_en_chaine) :-
    raisons(coordonnes, R), assertion(R == [passif_reduit_sujet_herite(suckle)]).

test(negation_pas_d_heritage,
     [forall(member(Cle, [h_neg_tete, h_never, h_neg_trait, h_neg_conj, h_neg_cc]))]) :-
    lus(Cle, Rs), assertion(\+ member(suckle-_-_, Rs)), assertion(memberchk(feed-patient-'Samuel', Rs)),
    raisons5(Cle, R), assertion(R == []).
test(negation_d_un_autre_conjoint) :-
    lus(h_neg_frere, Rs), assertion(Rs == [feed-patient-'Samuel']),
    raisons5(h_neg_frere, R), assertion(R == []).
test(negation_en_tete_de_chaine) :-
    lus(h_neg_chaine, Rs), assertion(Rs == [feed-patient-'Samuel']),
    raisons5(h_neg_chaine, R), assertion(R == []).
test(negation_agent_garde) :-
    lus(h_neg_by, Rs), assertion(Rs == [feed-patient-'Samuel', suckle-agent-'Hannah']),
    raisons5(h_neg_by, R), assertion(R == []).
test(negation_avec_objet_rien_ajoute) :-
    cas(h_neg_objet, C), assertion(C == [mocked-passif, crowned-voix_indeterminee]),
    lus(h_neg_objet, Rs), assertion(Rs == [mock-patient-'Samuel']),
    raisons5(h_neg_objet, R), assertion(R == [passif_reduit_voix_indeterminee(crown)]).
test(negation_hors_coordination) :-
    lus(h_neg_hors, Rs), assertion(memberchk(suckle-patient-'Samuel', Rs)),
    raisons5(h_neg_hors, R), assertion(R == [passif_reduit_sujet_herite(suckle)]).
% sans l'option, rien ne change
test(texte_inchange) :-
    avant(h_neg_tete, Rs), avant(h_sans, Ra), assertion(\+ member(suckle-_-'Samuel', Rs)), assertion(\+ member(suckle-_-'Samuel', Ra)).

% la raison rend partielle : requetes_index (avec_lecture/6) et definitions_index (statut_avec_lecture/4)
test(raison_de_lecture_partielle) :-
    R = passif_reduit_sujet_herite(suckle),
    assertion(requetes_iconclass:est_de_lecture(R)),
    requetes_iconclass:avec_lecture([R], requete, compilee, [], S1, Rs1), assertion(S1-Rs1 == partielle-[R]),
    compilation:statut_avec_lecture([R], compilee-[], S2, Rs2), assertion(S2-Rs2 == partielle-[R]).

test(raisons_determinees, N == 1) :-
    ex(h_sans, Ms), phrase_de(Ms, Ph, _), findall(R, interpretation:raisons_passif_reduit(en, Ph, R), Ls), length(Ls, N).

:- end_tests(passif_reduit_v07).

% --- Spécification v0.8 : les principes -------------------------------------------------------------------------------

% « Joseph led by X » : par(Cle, Forme, Lemme, Cat)
par_tete(angels, angels, angel, 'NOUN').
par_tete(tribe, tribe, tribe, 'NOUN').
par_tete(soldiers, soldiers, soldier, 'NOUN').
par_tete(hannah, 'Hannah', 'Hannah', 'PROPN').
par_tete(bishop, bishop, bishop, 'NOUN').
par_tete(elders, elders, elder, 'NOUN').
par_tete(animal, animal, animal, 'NOUN').
par_tete(inconnu, gryphon, gryphon, 'NOUN').
par_tete(pronom, him, he, 'PRON').
ex(par(K), [ A, B, C, m(4, F, L, Cat, [], 2, obl) ]) :-
    par_tete(K, F, L, Cat), pn(1, 'Joseph', 2, nsubj, A), v(2, led, lead, 0, root, B), prep(3, by, 4, C).

% « Joseph seated in X »
ex(dans(N), [ A, B, C, D ]) :- pn(1, 'Joseph', 2, nsubj, A), v(2, seated, seat, 0, root, B), prep(3, in, 4, C), nc(4, N, N, 2, obl, D).

:- begin_tests(passif_reduit_v08).

raisons8(Cle, Rs) :- ex(Cle, Ms), phrase_de(Ms, Ph, _), interpretation:raisons_passif_reduit(en, Ph, Rs).

% tous les sens personne, animal ou groupe, ou un nom propre : agent
test(agent, [forall(member(K-T, [angels-angel, tribe-tribe, soldiers-soldier, hannah-'Hannah']))]) :-
    libelle(O), roles(par(K), en, O, Rs), assertion(Rs == [lead-agent-T, lead-patient-'Joseph']),
    raisons8(par(K), R), assertion(R == []).
% un seul sens d'un autre type, un nom inconnu, un pronom : aucun agent. « animal » (fichier noun.Tops) : la lettre de la spécification
test(aucun_agent, [forall(member(K, [bishop, elders, animal, inconnu, pronom]))]) :-
    libelle(O), roles(par(K), en, O, Rs), assertion(Rs == [lead-patient-'Joseph']),
    raisons8(par(K), R), assertion(R == [by_non_agentif(lead)]).

test(lieu, [forall(member(N, [desert, church, prison, hand]))]) :-
    libelle(O), roles(dans(N), en, O, Rs), assertion(Rs == [seat-lieu-N, seat-patient-'Joseph']),
    raisons8(dans(N), R), assertion(R == []).
test(pas_de_lieu, [forall(member(N, [guise, likeness, meditation, night, gryphon]))]) :-
    libelle(O), roles(dans(N), en, O, Rs), assertion(Rs == [seat-patient-'Joseph']),
    raisons8(dans(N), R), assertion(R == [oblique_non_lu(seat, in)]).
% sans l'option, le lieu reste
test(texte_inchange) :- roles(dans(likeness), en, [], Rs), assertion(memberchk(seat-lieu-likeness, Rs)).

test(forme_syncretique, Obtenu == [set-oui, led-non, beloved-non]) :-
    findall(F-R, ( member(F-L, [set-set, led-lead, beloved-beloved]),
                   ( interpretation:forme_syncretique(t(1, 1, F, L, 'VERB', [], 0, root, 0, 0)) -> R = oui ; R = non ) ), Obtenu).

test(determinisme, Ns == [1, 1, 1]) :-
    findall(N, ( member(K, [angels, bishop, hannah]), ex(par(K), Ms), phrase_de(Ms, Ph, _),
                 findall(L, interpretation:passifs_reduits(en, Ph, L), Ls), length(Ls, N) ), Ns).

:- end_tests(passif_reduit_v08).
