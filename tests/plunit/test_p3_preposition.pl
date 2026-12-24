:- encoding(utf8).
/*  P3 (F-33 c) : garder la préposition d'un complément « obl » que le lecteur ne range sous aucun rôle. Tests
    d'acceptation écrits d'après la spécification seule, sans analyseur (analyses UD écrites à la main :
    donnees_p3/p3_analyses.pl).

    Spécification : /home/user/donnees/etudes/p3_preposition_2412/SPEC_P3.md v0.1 ; docs/ASSERTIONS.md (formes,
    qualificatifs, validité) ; docs/REGISTRE_DECISIONS.md, F-33.

    Groupes :
      p3_relation          § 2 : une relation portant le lemme de la préposition (composée : « _ ») et le référent du
                           complément (indépendamment du premier argument) ;
      p3_premier_argument  § 2 : le premier argument est l'événement du prédicat, ou son référent quand le prédicat
                           n'ouvre aucun événement (participe épithète, adjectif prédicatif) ;
      p3_inchanges         § 2 : prépositions rangées, « obl:agent », « nmod », complément sans préposition ou sans
                           référent : aucune relation nouvelle, rôle inchangé ;
      p3_qualificatifs     § 2 : polarité, modalité, portée, énonciateur comme toute assertion ;
      p3_graphe_valide     docs/ASSERTIONS.md, « Validation » : une liste invalide n'entre pas dans le raisonnement ;
      p3_requete           § 1, § 2 : la requête d'un libellé porte l'atome, est connexe (plus de « non_lie ») et bien
                           formée (docs/NOYAU.md, § 3) ;
      p3_genere            les mêmes propriétés sur des phrases générées (graine OEDIPAMAAS_GRAINE_P3, défaut 20261224 ;
                           nombre OEDIPAMAAS_CAS_P3, défaut 200).

    Lancer :  cd tests/plunit && LANG=C.UTF-8 swipl -g run_tests -t halt test_p3_preposition.pl  */
:- use_module('../../oedipamaas/socle/interpretation').
:- use_module('../../oedipamaas/socle/assertions').
:- use_module('../../oedipamaas/socle/requetes').
:- use_module('../../oedipamaas/socle/requetes_iconclass', []).
:- use_module(donnees_p3/p3_analyses).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).

:- initialization(( unsetenv('OEDIPAMAAS_SURETE'), unsetenv('OEDIPAMAAS_REFONTE'), unsetenv('OEDIPAMAAS_ANCRAGE') )).

% =================================================================================================================
% Outils
% =================================================================================================================

lire(Langue, Specs, Fs, Pos) :-
    construire(Specs, Texte, Ph, Pos),
    once(interpretation:interpreter(Texte, Langue, description, Ph, Fs)).
lire_options(Langue, Specs, Options, Fs, Pos) :-
    construire(Specs, Texte, Ph, Pos),
    once(interpretation:interpreter(Texte, Langue, description, 0, Ph, Fs, Options)).

% le référent / l'événement dont le passage couvre le mot Id
couvre(Fs, Pos, Id, P) :-
    memberchk(d(Id, D, F), Pos), memberchk(passage(P, D0, F0), Fs), D0 =< D, F =< F0.
ent(Fs, Pos, Id, E) :- member(entite(E, _, P), Fs), couvre(Fs, Pos, Id, P), !.
evt(Fs, Pos, Id, V) :- member(evenement(V, _, P), Fs), couvre(Fs, Pos, Id, P), !.

premier(Fs, Pos, evenement, Pred, V) :- evt(Fs, Pos, Pred, V).
premier(Fs, Pos, referent(R), _, E) :- ent(Fs, Pos, R, E).

% les relations qui ne sont pas celles d'un « nmod » du générateur (le mot « nm », complément du nom du sujet)
relations_obliques(Fs, Pos, Rs) :-
    ( memberchk(d(nm, _, _), Pos), ent(Fs, Pos, nm, Enm) -> true ; Enm = '' ),
    findall(r(A, E1, R, E2), ( member(relation(A, E1, R, E2, _), Fs), E2 \== Enm ), Rs).

% écarts entre les relations et les attendus, sans le premier argument : ensemble des couples (Prep, E2)
ecarts_sans_premier(Fs, Pos, Att, Ecarts) :-
    relations_obliques(Fs, Pos, Rs),
    findall(R-E2, member(r(_, _, R, E2), Rs), Obt0), msort(Obt0, Obt),
    findall(R-E2, ( member(att(_, _, R, C), Att), ( ent(Fs, Pos, C, E2) -> true ; E2 = sans_referent(C) ) ), Voulu0),
    msort(Voulu0, Voulu),
    (   Obt == Voulu -> Ecarts = [] ; Ecarts = [obtenu(Obt), attendu(Voulu)] ).

ecarts_avec_premier(Fs, Pos, Att, Ecarts) :-
    relations_obliques(Fs, Pos, Rs),
    findall(r(E1, R, E2), member(r(_, E1, R, E2), Rs), Obt0), msort(Obt0, Obt),
    findall(r(E1, R, E2),
            ( member(att(P, Sorte, R, C), Att),
              ( premier(Fs, Pos, Sorte, P, E1) -> true ; E1 = absent(Sorte, P) ),
              ( ent(Fs, Pos, C, E2) -> true ; E2 = sans_referent(C) ) ),
            Voulu0),
    msort(Voulu0, Voulu),
    (   Obt == Voulu -> Ecarts = [] ; Ecarts = [obtenu(Obt), attendu(Voulu)] ).

cas_positif(Id) :- cas(Id, _, _, [_|_]).
cas_negatif(Id) :- cas(Id, _, _, []).

role_de_mot(Fs, Pos, Mot, Role) :- ent(Fs, Pos, Mot, E), member(role(_, Role, E), Fs).

un_qualificatif(Fs, A, Q, V) :-
    findall(X, ( member(T, Fs), T =.. [Q, A, X] ), Xs), Xs = [V].

% =================================================================================================================
% § 2 : la relation
% =================================================================================================================

:- begin_tests(p3_relation).

test(lemme_et_referent, [forall(cas_positif(Id)), true(Ecarts == [])]) :-
    cas(Id, La, Specs, Att), lire(La, Specs, Fs, Pos),
    ecarts_sans_premier(Fs, Pos, Att, Ecarts).

% la direction est gardée (F-33 c) : « to » et « from » ne donnent pas la même relation
test(direction_gardee) :-
    cas(en_to_passif, en, [Ws], _),
    once(select(w(c, to, to, C, T, H, R), Ws, w(c, from, from, C, T, H, R), Ws2)),
    lire(en, [Ws], Fs1, _), lire(en, [Ws2], Fs2, _),
    findall(R1, member(relation(_, _, R1, _, _), Fs1), R1s),
    findall(R2, member(relation(_, _, R2, _, _), Fs2), R2s),
    assertion(R1s == [to]), assertion(R2s == [from]).

test(identifiants_de_relation_distincts) :-
    cas(en_deux_obliques, La, Specs, _), lire(La, Specs, Fs, _),
    findall(A, member(relation(A, _, _, _, _), Fs), As), length(As, N), sort(As, S),
    assertion(N == 2), assertion(length(S, 2)).

:- end_tests(p3_relation).

:- begin_tests(p3_premier_argument).

test(evenement_ou_referent_du_predicat, [forall(cas_positif(Id)), true(Ecarts == [])]) :-
    cas(Id, La, Specs, Att), lire(La, Specs, Fs, Pos),
    ecarts_avec_premier(Fs, Pos, Att, Ecarts).

:- end_tests(p3_premier_argument).

% =================================================================================================================
% § 2 : ce qui ne change pas
% =================================================================================================================

:- begin_tests(p3_inchanges).

test(aucune_relation, [forall(cas_negatif(Id)), true(Rs == [])]) :-
    cas(Id, La, Specs, _), lire(La, Specs, Fs, _),
    findall(r(E1, R, E2), member(relation(_, E1, R, E2, _), Fs), Rs).

role_attendu(en_by_passif, d, agent).
role_attendu(fr_par_passif, d, agent).
role_attendu(en_obl_agent, n, agent).
role_attendu(fr_obl_agent_de, n, agent).
role_attendu(en_participe_agent, n, agent).
role_attendu(en_instrument, n, instrument).
role_attendu(en_lieu, n, lieu).

test(role_inchange, [forall(role_attendu(Id, Mot, Role)), true(Rs == [Role])]) :-
    cas(Id, La, Specs, _), lire(La, Specs, Fs, Pos),
    findall(R, role_de_mot(Fs, Pos, Mot, R), Rs).

% chacune des prépositions rangées (F-33 : 14 sous « lieu ») : le rôle, pas de relation
phrase_rangee(La, lieu, P, Specs) :- rangee_lieu(La, P), active(La, P, Specs).
phrase_rangee(La, instrument, P, Specs) :- rangee_instrument(La, P), active(La, P, Specs).
phrase_rangee(La, agent, P, Specs) :- rangee_agent(La, P), passive(La, P, Specs).
active(La, P, [[w(s, S, S, 'PROPN', [], v, nsubj), w(v, V, V, 'VERB', ['VerbForm'='Fin', 'Tense'='Pres'], 0, root),
                w(c, P, P, 'ADP', [], n, case), w(n, N, N, 'NOUN', [], v, obl)]]) :-
    ( La == en -> S = 'John', V = walks, N = wall ; S = 'Jean', V = marche, N = mur ).
passive(La, P, [[w(s, S, S, 'PROPN', [], v, 'nsubj:pass'), w(a, A, AL, 'AUX', ['VerbForm'='Fin', 'Tense'='Pres'], v, 'aux:pass'),
                 w(v, V, V, 'VERB', ['VerbForm'='Part', 'Tense'='Past', 'Voice'='Pass'], 0, root),
                 w(c, P, P, 'ADP', [], n, case), w(n, N, N, 'PROPN', [], v, obl)]]) :-
    ( La == en -> S = 'John', A = is, AL = be, V = carried, N = 'Paul' ; S = 'Jean', A = est, AL = 'être', V = 'porté', N = 'Paul' ).

test(les_prepositions_rangees_gardent_leur_role, [forall(member(La, [en, fr])), true(Mauvais == [])]) :-
    findall(P-Role-Roles-Rels,
            ( phrase_rangee(La, Role, P, Specs), lire(La, Specs, Fs, Pos),
              findall(R, role_de_mot(Fs, Pos, n, R), Roles),
              findall(Rl, member(relation(_, _, Rl, _, _), Fs), Rels),
              \+ ( Roles == [Role], Rels == [] ) ),
            Mauvais).

% aucune liste nouvelle, aucune liste changée
test(classes_inchangees) :-
    findall(P, interpretation:lieu_case(P), L0), msort(L0, L),
    findall(P, ( member(La, [fr, en]), rangee_lieu(La, P) ), V0), msort(V0, V),
    assertion(L == V),
    findall(P, interpretation:instrument_case(P), I0), msort(I0, I), assertion(I == [avec, with]),
    findall(P, interpretation:agent_case(P), G0), msort(G0, G), assertion(G == [by, par]).

% nmod : hors périmètre (déjà relation/3) ; une seule relation, celle du complément du nom
test(nmod_une_seule_relation) :-
    Specs = [[w(d, the, the, 'DET', [], r, det), w(r, road, road, 'NOUN', [], 0, root),
              w(c, to, to, 'ADP', [], e, case), w(e, 'Edessa', 'Edessa', 'PROPN', [], r, nmod)]],
    lire(en, Specs, Fs, Pos),
    findall(E1-R-E2, member(relation(_, E1, R, E2, _), Fs), Rs),
    ent(Fs, Pos, r, Er), ent(Fs, Pos, e, Ee),
    assertion(Rs == [Er-to-Ee]).

test(nmod_et_lieu) :-                                  % « A man walks on the road to Edessa »
    Specs = [[w(m, 'John', 'John', 'PROPN', [], v, nsubj), w(v, walks, walk, 'VERB', ['VerbForm'='Fin', 'Tense'='Pres'], 0, root),
              w(c0, on, on, 'ADP', [], r, case), w(r, road, road, 'NOUN', [], v, obl),
              w(c, to, to, 'ADP', [], e, case), w(e, 'Edessa', 'Edessa', 'PROPN', [], r, nmod)]],
    lire(en, Specs, Fs, Pos),
    findall(E1-R-E2, member(relation(_, E1, R, E2, _), Fs), Rs),
    ent(Fs, Pos, r, Er), ent(Fs, Pos, e, Ee),
    assertion(Rs == [Er-to-Ee]).

:- end_tests(p3_inchanges).

% =================================================================================================================
% § 2 : les qualificatifs
% =================================================================================================================

% la relation de « to » ou « à » (la seule de la phrase)
relation_unique(Fs, A) :- findall(A0, member(relation(A0, _, _, _, _), Fs), As), As = [A].

dieu(Avant, Traits, Apres, Specs) :-
    append([ [w(s, 'God', 'God', 'PROPN', [], v, nsubj)], Avant,
             [w(v, speak, speak, 'VERB', Traits, 0, root), w(c, to, to, 'ADP', [], y, case)], Apres ], Ws),
    Specs = [Ws].

:- begin_tests(p3_qualificatifs).

test(un_de_chaque_par_defaut, [forall(member(Id, [en_to_passif, fr_a_propre, en_adjectif, en_out_of]))]) :-
    cas(Id, La, Specs, _), lire(La, Specs, Fs, _), relation_unique(Fs, A),
    forall(member(Q-V, [polarite-pos, modalite-affirme, portee-represente, enonciateur-auteur]),
           ( un_qualificatif(Fs, A, Q, X), assertion(Q-X == Q-V) )).

test(verbe_nie_non_admissible) :-                     % « God does not speak to Cyrus »
    dieu([w(a, does, do, 'AUX', [], v, aux), w(n, not, not, 'PART', [], v, advmod)], ['VerbForm'='Inf'],
         [w(y, 'Cyrus', 'Cyrus', 'PROPN', [], v, obl)], Specs),
    lire(en, Specs, Fs, _), relation_unique(Fs, A),
    un_qualificatif(Fs, A, polarite, P), un_qualificatif(Fs, A, modalite, M),
    assertion(\+ ( P == pos, M == affirme )),
    assertion(\+ assertions:admissible(Fs, A)).

test(complement_nie) :-                                % « God speaks to no king »
    dieu([], ['VerbForm'='Fin', 'Tense'='Pres'],
         [w(n, no, no, 'DET', [], y, det), w(y, king, king, 'NOUN', [], v, obl)], Specs),
    lire(en, Specs, Fs, _), relation_unique(Fs, A),
    un_qualificatif(Fs, A, polarite, P), assertion(P == neg).

test(modalite_du_predicat) :-                          % « God may speak to Cyrus »
    dieu([w(a, may, may, 'AUX', [], v, aux)], ['VerbForm'='Inf'],
         [w(y, 'Cyrus', 'Cyrus', 'PROPN', [], v, obl)], Specs),
    lire(en, Specs, Fs, _), relation_unique(Fs, A),
    un_qualificatif(Fs, A, modalite, M), assertion(M == possible).

recit(Specs) :-                                        % « The legend tells that God speaks to Cyrus »
    Specs = [[w(d, the, the, 'DET', [], l, det), w(l, legend, legend, 'NOUN', [], t, nsubj),
              w(t, tells, tell, 'VERB', ['VerbForm'='Fin', 'Tense'='Pres'], 0, root), w(m, that, that, 'SCONJ', [], v, mark),
              w(s, 'God', 'God', 'PROPN', [], v, nsubj), w(v, speaks, speak, 'VERB', ['VerbForm'='Fin', 'Tense'='Pres'], t, ccomp),
              w(c, to, to, 'ADP', [], y, case), w(y, 'Cyrus', 'Cyrus', 'PROPN', [], v, obl)]].

test(portee_du_recit) :-
    recit(Specs), lire_options(en, Specs, [recit_rapporte(true)], Fs, Pos),
    relation_unique(Fs, A), evt(Fs, Pos, v, V),
    un_qualificatif(Fs, A, portee, P), un_qualificatif(Fs, V, portee, PV),
    assertion(PV == source), assertion(P == source),
    un_qualificatif(Fs, A, enonciateur, Q), un_qualificatif(Fs, V, enonciateur, QV),
    assertion(Q == QV),
    assertion(\+ assertions:admissible(Fs, A)).

test(sans_recit_rapporte_representee) :-
    recit(Specs), lire(en, Specs, Fs, _), relation_unique(Fs, A),
    un_qualificatif(Fs, A, portee, P), assertion(P == represente).

:- end_tests(p3_qualificatifs).

% =================================================================================================================
% docs/ASSERTIONS.md : le graphe reste valide
% =================================================================================================================

:- begin_tests(p3_graphe_valide).

test(graphe_valide_avec_la_relation, [forall(cas_positif(Id))]) :-
    cas(Id, La, Specs, _), lire(La, Specs, Fs, _),
    assertion(memberchk(relation(_, _, _, _, _), Fs)),
    assertions:valider(Fs, Erreurs), assertion(Erreurs == []).

test(graphe_valide_sans_relation, [forall(cas_negatif(Id)), true(Erreurs == [])]) :-
    cas(Id, La, Specs, _), lire(La, Specs, Fs, _), assertions:valider(Fs, Erreurs).

:- end_tests(p3_graphe_valide).

% =================================================================================================================
% § 1 et § 2 : la requête d'un libellé porte l'atome
% =================================================================================================================

requete_de(Id, Fs, Pos, Cs, Rs) :-
    cas(Id, La, Specs, _), lire(La, Specs, Fs, Pos),
    once(requetes_iconclass:graphe_requete(Fs, all, Cs, Rs)).

:- begin_tests(p3_requete).

cas_de_requete(en_to_passif).      % 11D3112
cas_de_requete(fr_a_propre).       % 71R111
cas_de_requete(en_to_actif).
cas_de_requete(en_apotres).        % 73E375
cas_de_requete(en_adjectif).

test(porte_l_atome, [forall(cas_de_requete(Id)), true(Manquants == [])]) :-
    cas(Id, _, _, Att), requete_de(Id, Fs, Pos, Cs, _),
    findall(relation(v(E1), R, v(E2)),
            ( member(att(P, Sorte, R, C), Att), premier(Fs, Pos, Sorte, P, E1), ent(Fs, Pos, C, E2) ),
            Voulus),
    assertion(Voulus \== []),
    findall(A, ( member(A, Voulus), \+ memberchk(A, Cs) ), Manquants).

% « connexe » : la raison non_lie disparaît (en_apotres garde fish/bread hors de ce test : « bread » est coordonné à
% l'objet, sans rôle, avant comme après)
test(connexe, [forall(( cas_de_requete(Id), Id \== en_apotres )), true(NL == [])]) :-
    requete_de(Id, _, _, _, Rs), findall(X, member(non_lie(X), Rs), NL).

test(bien_formee, [forall(cas_de_requete(Id))]) :-
    requete_de(Id, _, _, Cs, _),
    assertion(member(relation(_, _, _), Cs)),
    requetes:bien_formee(requete(t, et(Cs)), Erreurs), assertion(Erreurs == []).

test(pas_d_atome_pour_un_role, [true(\+ memberchk(relation(_, _, _), Cs))]) :-
    requete_de(en_instrument, _, _, Cs, _).

:- end_tests(p3_requete).

% =================================================================================================================
% Les mêmes propriétés sur des phrases générées
% =================================================================================================================

% le rapport d'un échec : le nombre de cas fautifs et le plus court (l'exemple minimal)
verifier_generes(Controle) :-
    graine(G), nombre_de_cas(Nb), generer(G, Cas),
    format(user_error, "~np3 : ~w, graine ~d, ~d cas~n", [Controle, G, Nb]),
    findall(N-Id-La-Mots-E,
            ( member(cas(Id, La, [Mots], Att), Cas),
              ecarts_genere(Controle, La, Mots, Att, E), E \== [], length(Mots, N) ),
            Fautifs),
    (   Fautifs == [] -> true
    ;   length(Fautifs, K), msort(Fautifs, [_-Id1-La1-Mots1-E1|_]),
        findall(Fo, member(w(_, Fo, _, _, _, _, _), Mots1), Fos), atomic_list_concat(Fos, ' ', Texte),
        format(user_error, "~d cas fautifs (graine ~d) ; le plus court : ~w ~w « ~w »~n  ~q~n  ~q~n",
               [K, G, Id1, La1, Texte, Mots1, E1]),
        fail
    ).

ecarts_genere(Controle, La, Mots, Att, E) :-
    (   lire(La, [Mots], Fs, Pos) -> controle(Controle, Fs, Pos, Att, E) ; E = lecture_en_echec ).

controle(lemme_et_referent, Fs, Pos, Att, E) :- ecarts_sans_premier(Fs, Pos, Att, E).
controle(premier_argument, Fs, Pos, Att, E) :- ecarts_avec_premier(Fs, Pos, Att, E).
controle(graphe_valide, Fs, _, _, E) :- assertions:valider(Fs, E).
controle(un_de_chaque, Fs, _, _, E) :-
    findall(A-Q, ( member(relation(A, _, _, _, _), Fs), member(Q, [polarite, modalite, portee, enonciateur]),
                   \+ un_qualificatif(Fs, A, Q, _) ), E).

:- begin_tests(p3_genere).

test(le_generateur_couvre_les_deux_sens) :-
    graine(G), generer(G, Cas),
    assertion(( member(cas(_, _, _, [_|_]), Cas) )),
    assertion(( member(cas(_, _, _, []), Cas) )),
    assertion(( member(cas(_, _, _, A), Cas), member(att(_, referent(_), _, _), A) )),
    assertion(( member(cas(_, _, _, B), Cas), member(att(_, _, P, _), B), sub_atom(P, _, _, _, '_') )).

test(graine_reproductible) :-
    graine(G), generer(G, C1), generer(G, C2), assertion(C1 =@= C2).

test(lemme_et_referent) :- verifier_generes(lemme_et_referent).
test(premier_argument) :- verifier_generes(premier_argument).
test(graphe_valide) :- verifier_generes(graphe_valide).
test(un_qualificatif_de_chaque) :- verifier_generes(un_de_chaque).

:- end_tests(p3_genere).
