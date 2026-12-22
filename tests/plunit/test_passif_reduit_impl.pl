/*  Les tests d'IMPLÉMENTATION de PR-1 (passif réduit des libellés Iconclass anglais ; docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md, § 13).
    Les tests de SPÉCIFICATION sont écrits par un autre agent. Ici : des analyses écrites à la main (fixtures synthétiques, aucune base, aucun
    analyseur) qui vérifient les conditions 1 à 4 de la règle, les trois cas (passif, avec_attribut, indetermine), le signal (l'option
    libelle_iconclass : jamais un texte, jamais le français), les raisons et la règle de statut.

    GROUPES
      lecture      les rôles lus par interpreter/7 avec et sans l'option libelle_iconclass.
      conditions   passif_reduit_jeton/3 (par passifs_reduits/3) : chaque condition, à vrai, à faux, à inconnu.
      raisons      raisons_passif_reduit/3 et la requête du compilateur : la langue, l'absence de doublon.
      statut       la règle « compilee -> partielle, les autres inchangés » (compilation:statut_avec_lecture/4 et requetes_iconclass:avec_lecture/6).  */
:- use_module('../../oedipamaas/socle/interpretation', []).
:- use_module('../../oedipamaas/socle/compilation', []).
:- use_module('../../oedipamaas/socle/requetes_iconclass', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- encoding(utf8).

% la chaîne du compilateur consulte WordNet (composés, singuliers) : des relations vides suffisent aux fixtures
:- dynamic wordnet:s/6, wordnet:exc/3, wordnet:ins/2.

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

% « Samuel suckled by Hannah »
ex(allaite, [ m(1, 'Samuel', 'Samuel', 'PROPN', [], 2, nsubj), m(2, suckled, suckle, 'VERB', T, 0, root),
              m(3, by, by, 'ADP', [], 4, case), m(4, 'Hannah', 'Hannah', 'PROPN', [], 2, obl) ]) :- passe(T).
% « David anointed king by elders »
ex(oint, [ m(1, 'David', 'David', 'PROPN', [], 2, nsubj), m(2, anointed, anoint, 'VERB', T, 0, root),
           m(3, king, king, 'NOUN', [], 2, obj), m(4, by, by, 'ADP', [], 5, case), m(5, elders, elder, 'NOUN', [], 2, obl) ]) :- passe(T).
% « monk consecrated bishop by pope »
ex(oint_moine, [ m(1, monk, monk, 'NOUN', [], 2, nsubj), m(2, consecrated, consecrate, 'VERB', T, 0, root),
                 m(3, bishop, bishop, 'NOUN', [], 2, obj), m(4, by, by, 'ADP', [], 5, case), m(5, pope, pope, 'NOUN', [], 2, obl) ]) :- passe(T).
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
% « child suckled by animal » comme épithète (acl) sans Voice=Pass
ex(acl, [ m(1, child, child, 'NOUN', [], 0, root), m(2, suckled, suckle, 'VERB', P, 1, acl),
          m(3, by, by, 'ADP', [], 4, case), m(4, animal, animal, 'NOUN', [], 2, obl) ]) :- participe(P).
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
    assertion(Rs == [anoint-agent-elder, anoint-patient-'David']).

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
    cas(oint_sujet_passif, C), assertion(C == [anointed-avec_attribut]).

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
    assertion(Rs == [suckle-agent-animal, suckle-patient-child]).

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

test(seules_les_raisons_de_lecture, L == [passif_reduit_avec_attribut(v), passif_reduit_indetermine(w)]) :-
    include(requetes_iconclass:est_de_lecture,
            [non_couvert(a), passif_reduit_avec_attribut(v), nouvelle(b), passif_reduit_indetermine(w)], L).

:- end_tests(passif_reduit_statut).
