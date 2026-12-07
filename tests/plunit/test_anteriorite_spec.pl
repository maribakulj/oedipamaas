:- encoding(utf8).
/*  R-ANT : l'événement antérieur. Tests écrits d'après la spécification seule, indépendamment de l'implémentation :
      - donnees/bancs_phase1/v3/diagnostic_co022/DECISION_R_ANT.md (NORMATIF : options D1 (a), D2 (i), D3-b, D6 ; E2 à E7 ;
        défaut annexe de mondes.pl) ;
      - le même dossier, LISEZMOI.md, § 4.1 (énoncé E1 à E7), § 6 (liste de tests).
    Aucun attendu ne vient d'une sortie du code. Les analyses en dépendances (UD) sont écrites à la main (w/7 : identifiant,
    forme, lemme, catégorie, traits, tête, relation ; la tête est l'identifiant d'un autre mot, ou 0) : le test ne dépend ni
    d'UDPipe ni de K Iconclass.

    Ce qui est vérifié, par groupe :
      marqueurs      les constructions D1 (a) donnent `modalite(V, anterieur)`, `polarite(V, pos)`, aucune assertion `neg` ;
      non_marqueurs  les constructions exclues (parfait présent hors after/après, passifs parfaits, être + participe, présent,
                     participe présent, after/après + présent fini : D6) gardent pos / affirme / represente / auteur ;
      e2_*           l'antériorité ne nie jamais (lecteur : aucune assertion neg ; noyau, avec un K fictif : `inconnue`, jamais
                     `ecartee`, et établie par un second événement non marqué de même lemme) ;
      e3, e4, e5_e6  non-propagation, priorité d'une modalité déjà non `affirme`, entités et noms, événements voisins ;
      genres         description, cartel, notice, savant, avec et sans OEDIPAMAAS_REFONTE ;
      idempotence    deux lectures identiques ; un seul terme de chaque qualificatif par assertion ;
      e7             la définition n'est pas relue par la règle (requetes_iconclass ignore les qualificatifs) ;
      assertions     `anterieur` dans le vocabulaire fermé (valider, admissible, contredit, docs/ASSERTIONS.md) ;
      mondes         chaque événement d'un texte est requalifié selon sa propre entrée (défaut annexe, mondes.pl) ;
      proprietes     deux propriétés générées (graine fixe OEDIPAMAAS_GRAINE_ANTERIORITE, nombre OEDIPAMAAS_CAS_ANTERIORITE).

    Points que la spécification ne tranche pas, donc non testés : voir le rapport de l'ingénieur de tests.  */
:- use_module('../../oedipamaas/socle/interpretation').
:- use_module('../../oedipamaas/socle/assertions').
:- use_module('../../oedipamaas/socle/requetes_iconclass').
:- use_module(donnees_noyau04/t_harnais).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(readutil)).

:- prolog_load_context(directory, D), assertz(repertoire_tests(D)).
:- dynamic repertoire_tests/1.

% =================================================================================================================
% Outils : écrire une analyse à la main, lire, interroger les assertions
% =================================================================================================================

% construire(+Phrases, -Texte, -PhrasesMot, -Pos) : Phrases est une liste de phrases, chaque phrase une liste de
% w(Id, Forme, Lemme, Cat, Traits, Tete, Rel) ; les positions sont celles du texte formé des formes séparées par une espace ;
% Pos : d(Id, Debut, Fin) pour chaque mot (les identifiants sont uniques dans tout le texte)
construire(Specs, Texte, Phrases, Pos) :-
    findall(Fo, ( member(P, Specs), member(w(_, Fo, _, _, _, _, _), P) ), Fos),
    atomic_list_concat(Fos, ' ', Texte),
    construire_(Specs, 0, Phrases, Pos).
construire_([], _, [], []).
construire_([P|Ps], Off0, [phrase(Ms)|Phs], Pos) :-
    findall(Id, member(w(Id, _, _, _, _, _, _), P), Ids),
    mots(P, Ids, 1, Off0, Off1, Ms, Pos1),
    construire_(Ps, Off1, Phs, Pos2), append(Pos1, Pos2, Pos).
mots([], _, _, Off, Off, [], []).
mots([w(Id, Fo, Le, C, Tr, H, R)|Ws], Ids, I, Off0, Off, [mot(I, Fo, Le, C, Tr, Hi, R, Off0, F)|Ms], [d(Id, Off0, F)|Ps]) :-
    (   H == 0 -> Hi = 0 ; once(nth1(Hi, Ids, H)) ),
    atom_length(Fo, L), F is Off0 + L, Off1 is F + 1, I1 is I + 1,
    mots(Ws, Ids, I1, Off1, Off, Ms, Ps).

% lire(+Genre, +Langue, +Phrases, -Faits, -Pos)
lire(Genre, Langue, Specs, Fs, Pos) :-
    construire(Specs, Texte, Ph, Pos),
    atom_string(Texte, TexteS),                         % le texte est une chaîne, comme dans le moteur (valider/2 l'exige)
    once(interpretation:interpreter(TexteS, Langue, Genre, Ph, Fs)).

% l'environnement : ni options de sûreté, ni refonte, ni ancrage v1, sauf demande
env_propre :- unsetenv('OEDIPAMAAS_SURETE'), unsetenv('OEDIPAMAAS_REFONTE'), unsetenv('OEDIPAMAAS_ANCRAGE').
avec_refonte(Val, But) :-
    (   Val == non -> unsetenv('OEDIPAMAAS_REFONTE') ; setenv('OEDIPAMAAS_REFONTE', Val) ),
    call_cleanup(once(But), unsetenv('OEDIPAMAAS_REFONTE')).

% l'événement du mot d'identifiant Id (par ses positions dans le texte)
evt(Fs, Pos, Id, V) :-
    memberchk(d(Id, D, F), Pos),
    member(evenement(V, _, P), Fs), memberchk(passage(P, D, F), Fs), !.

% les qualificatifs par défaut (le lecteur écrit exactement un terme de chaque qualificatif : ASSERTIONS.md)
defaut(Fs, A) :-
    memberchk(polarite(A, pos), Fs), memberchk(modalite(A, affirme), Fs),
    memberchk(portee(A, represente), Fs), memberchk(enonciateur(A, auteur), Fs).
% antérieur, qualificatifs de la lecture sans ancrage (genre description, ou OEDIPAMAAS_REFONTE absent) : D3-b ; polarité pos (E2) ;
% D2 (i) : pas de portee histoire
marque_sans_portee(Fs, A) :-                           % la portée dépend de mondes.pl (refonte), non de la règle
    memberchk(polarite(A, pos), Fs), memberchk(modalite(A, anterieur), Fs), memberchk(enonciateur(A, auteur), Fs).
marque(Fs, A) :-                                       % antérieur : D3-b ; polarité pos (E2) ; D2 (i) : pas de portée histoire
    memberchk(polarite(A, pos), Fs), memberchk(modalite(A, anterieur), Fs),
    memberchk(portee(A, represente), Fs), memberchk(enonciateur(A, auteur), Fs).

sans_negation(Fs) :- \+ memberchk(polarite(_, neg), Fs).
sans_anterieur(Fs) :- \+ memberchk(modalite(_, anterieur), Fs).
un_seul_de_chaque(Fs) :-
    forall(( member(F, Fs), F =.. [N, A|_], memberchk(N, [entite, evenement, nom, propriete, relation]) ),
           forall(member(Q, [polarite, modalite, portee, enonciateur]),
                  ( findall(X, ( member(T, Fs), T =.. [Q, A, X] ), Xs), length(Xs, 1) ))).

% les entités et les noms : exactement les qualificatifs par défaut
entites_par_defaut(Fs) :-
    forall(( member(F, Fs), ( F = entite(A, _, _) ; F = nom(A, _, _, _) ) ), defaut(Fs, A)).

% =================================================================================================================
% Les analyses écrites à la main
% =================================================================================================================

% --- des constructions de morphologie verbale
f_fin_pres(['VerbForm'='Fin', 'Tense'='Pres']).
f_fin_past(['VerbForm'='Fin', 'Tense'='Past']).
f_fin_imp(['VerbForm'='Fin', 'Tense'='Imp']).
f_pp(['VerbForm'='Part', 'Tense'='Past']).
f_pp_pass(['VerbForm'='Part', 'Tense'='Past', 'Voice'='Pass']).
f_ppres(['VerbForm'='Part', 'Tense'='Pres']).

% --- des morceaux de phrase réutilisables : la tête verbale est toujours `v`
en_devant_herod(Tete, [w(b, before, before, 'ADP', [], hr, case), w(hr, 'Herod', 'Herod', 'PROPN', [], Tete, obl)]).
fr_devant_herode(Tete, [w(b, devant, devant, 'ADP', [], hr, case), w(hr, 'Hérode', 'Hérode', 'PROPN', [], Tete, obl)]).

% ===== marqueurs (D1 a) =====
% marqueur(Id, Langue, Phrases, Marques, Autres) : Marques et Autres, les mots verbaux dont l'événement est antérieur, ou non
marqueur(en_having, en,
    [[ w(s, 'Salome', 'Salome', 'PROPN', [], v, nsubj), w(h, having, have, 'AUX', ['VerbForm'='Ger'], v, aux),
       w(v, danced, dance, 'VERB', ['Tense'='Past', 'VerbForm'='Part'], 0, root) | Cl ]], [v], []) :- en_devant_herod(v, Cl).
marqueur(en_had, en,
    [[ w(s, 'Salome', 'Salome', 'PROPN', [], v, nsubj), w(h, had, have, 'AUX', ['VerbForm'='Fin', 'Tense'='Past'], v, aux),
       w(v, danced, dance, 'VERB', ['Tense'='Past', 'VerbForm'='Part'], 0, root) | Cl ]], [v], []) :- en_devant_herod(v, Cl).
% « After Nicodemus has drawn the nail » : marqué par la subordonnée after (D1 : « est marqué par la subordonnée after »)
marqueur(en_after_parfait, en,
    [[ w(af, 'After', after, 'SCONJ', [], v, mark), w(n, 'Nicodemus', 'Nicodemus', 'PROPN', [], v, nsubj),
       w(h, has, have, 'AUX', ['VerbForm'='Fin', 'Tense'='Pres'], v, aux),
       w(v, drawn, draw, 'VERB', ['Tense'='Past', 'VerbForm'='Part'], l, advcl),
       w(t1, the, the, 'DET', [], nl, det), w(nl, nail, nail, 'NOUN', [], v, obj),
       w(j, 'Joseph', 'Joseph', 'PROPN', [], l, nsubj), w(l, lowers, lower, 'VERB', ['VerbForm'='Fin', 'Tense'='Pres'], 0, root),
       w(t2, the, the, 'DET', [], bd, det), w(bd, body, body, 'NOUN', [], l, obj) ]], [v], [l]).
marqueur(en_after_ving, en,
    [[ w(af, 'After', after, 'SCONJ', [], v, mark), w(v, drawing, draw, 'VERB', ['VerbForm'='Ger'], l, advcl),
       w(t1, the, the, 'DET', [], nl, det), w(nl, nail, nail, 'NOUN', [], v, obj),
       w(j, 'Joseph', 'Joseph', 'PROPN', [], l, nsubj), w(l, lowers, lower, 'VERB', ['VerbForm'='Fin', 'Tense'='Pres'], 0, root),
       w(t2, the, the, 'DET', [], bd, det), w(bd, body, body, 'NOUN', [], l, obj) ]], [v], [l]).
marqueur(en_after_having, en,
    [[ w(af, 'After', after, 'SCONJ', [], v, mark), w(h, having, have, 'AUX', ['VerbForm'='Ger'], v, aux),
       w(v, drawn, draw, 'VERB', ['Tense'='Past', 'VerbForm'='Part'], l, advcl),
       w(t1, the, the, 'DET', [], nl, det), w(nl, nail, nail, 'NOUN', [], v, obj),
       w(j, 'Joseph', 'Joseph', 'PROPN', [], l, nsubj), w(l, lowers, lower, 'VERB', ['VerbForm'='Fin', 'Tense'='Pres'], 0, root),
       w(t2, the, the, 'DET', [], bd, det), w(bd, body, body, 'NOUN', [], l, obj) ]], [v], [l]).
marqueur(fr_ayant, fr,
    [[ w(s, 'Salomé', 'Salomé', 'PROPN', [], v, nsubj), w(h, ayant, avoir, 'AUX', ['VerbForm'='Part', 'Tense'='Pres'], v, 'aux:tense'),
       w(v, dansé, danser, 'VERB', ['Tense'='Past', 'VerbForm'='Part'], 0, root) | Cl ]], [v], []) :- fr_devant_herode(v, Cl).
marqueur(fr_apres_avoir, fr,
    [[ w(ap, 'Après', après, 'ADP', [], v, mark), w(av, avoir, avoir, 'AUX', ['VerbForm'='Inf'], v, 'aux:tense'),
       w(v, dansé, danser, 'VERB', ['Tense'='Past', 'VerbForm'='Part'], r, advcl), w(b, devant, devant, 'ADP', [], hr, case),
       w(hr, 'Hérode', 'Hérode', 'PROPN', [], v, obl), w(s, 'Salomé', 'Salomé', 'PROPN', [], r, nsubj),
       w(r, reçoit, recevoir, 'VERB', ['VerbForm'='Fin', 'Tense'='Pres'], 0, root),
       w(la, la, le, 'DET', [], te, det), w(te, tête, tête, 'NOUN', [], r, obj) ]], [v], [r]).
marqueur(fr_apres_que, fr,
    [[ w(ap, 'Après', après, 'ADP', [], v, mark), w(qu, que, que, 'SCONJ', [], ap, fixed),
       w(s, 'Salomé', 'Salomé', 'PROPN', [], v, nsubj), w(a, a, avoir, 'AUX', ['VerbForm'='Fin', 'Tense'='Pres'], v, 'aux:tense'),
       w(v, dansé, danser, 'VERB', ['Tense'='Past', 'VerbForm'='Part'], r, advcl), w(b, devant, devant, 'ADP', [], hr, case),
       w(hr, 'Hérode', 'Hérode', 'PROPN', [], v, obl), w(la, la, le, 'DET', [], fo, det), w(fo, foule, foule, 'NOUN', [], r, nsubj),
       w(r, applaudit, applaudir, 'VERB', ['VerbForm'='Fin', 'Tense'='Pres'], 0, root) ]], [v], [r]).
% plus-que-parfait
marqueur(fr_avait, fr,
    [[ w(l, 'La', le, 'DET', [], dm, det), w(dm, dame, dame, 'NOUN', [], v, nsubj),
       w(h, avait, avoir, 'AUX', ['VerbForm'='Fin', 'Tense'='Imp'], v, 'aux:tense'),
       w(v, remis, remettre, 'VERB', ['VerbForm'='Part', 'Tense'='Past'], 0, root),
       w(u, une, un, 'DET', [], bg, det), w(bg, bague, bague, 'NOUN', [], v, obj) ]], [v], []).
% passé antérieur
marqueur(fr_eut, fr,
    [[ w(s, 'Salomé', 'Salomé', 'PROPN', [], v, nsubj), w(h, eut, avoir, 'AUX', ['VerbForm'='Fin', 'Tense'='Past'], v, 'aux:tense'),
       w(v, dansé, danser, 'VERB', ['Tense'='Past', 'VerbForm'='Part'], 0, root) | Cl ]], [v], []) :- fr_devant_herode(v, Cl).
% le plus-que-parfait avec une relation `aux` simple (et non aux:tense)
marqueur(fr_avait_aux_simple, fr,
    [[ w(s, 'Salomé', 'Salomé', 'PROPN', [], v, nsubj), w(h, avait, avoir, 'AUX', ['VerbForm'='Fin', 'Tense'='Imp'], v, aux),
       w(v, dansé, danser, 'VERB', ['Tense'='Past', 'VerbForm'='Part'], 0, root) | Cl ]], [v], []) :- fr_devant_herode(v, Cl).
marqueur(fr_ayant_aux_simple, fr,
    [[ w(s, 'Salomé', 'Salomé', 'PROPN', [], v, nsubj), w(h, ayant, avoir, 'AUX', ['VerbForm'='Part', 'Tense'='Pres'], v, aux),
       w(v, dansé, danser, 'VERB', ['Tense'='Past', 'VerbForm'='Part'], 0, root) | Cl ]], [v], []) :- fr_devant_herode(v, Cl).

% ===== non-marqueurs : qualificatifs inchangés =====
% non_marqueur(Id, Langue, Phrases, Evenements) : les événements (mots verbaux) gardent pos / affirme / represente / auteur
non_marqueur(en_acl_dancing, en,
    [[ w(s, 'Salome', 'Salome', 'PROPN', [], 0, root), w(v, dancing, dance, 'VERB', ['VerbForm'='Part', 'Tense'='Pres'], s, acl) | Cl ]], [v]) :-
    en_devant_herod(v, Cl).
non_marqueur(en_dances, en,
    [[ w(s, 'Salome', 'Salome', 'PROPN', [], v, nsubj), w(v, dances, dance, 'VERB', ['VerbForm'='Fin', 'Tense'='Pres'], 0, root) | Cl ]], [v]) :-
    en_devant_herod(v, Cl).
non_marqueur(en_is_dancing, en,
    [[ w(s, 'Salome', 'Salome', 'PROPN', [], v, nsubj), w(h, is, be, 'AUX', ['VerbForm'='Fin', 'Tense'='Pres'], v, aux),
       w(v, dancing, dance, 'VERB', ['VerbForm'='Part', 'Tense'='Pres'], 0, root) | Cl ]], [v]) :- en_devant_herod(v, Cl).
% D1 (a) : le parfait présent actif hors subordonnée after n'est PAS marqué
non_marqueur(en_has_danced, en,
    [[ w(s, 'Salome', 'Salome', 'PROPN', [], v, nsubj), w(h, has, have, 'AUX', ['VerbForm'='Fin', 'Tense'='Pres'], v, aux),
       w(v, danced, dance, 'VERB', ['Tense'='Past', 'VerbForm'='Part'], 0, root) | Cl ]], [v]) :- en_devant_herod(v, Cl).
non_marqueur(fr_a_danse, fr,
    [[ w(s, 'Salomé', 'Salomé', 'PROPN', [], v, nsubj), w(h, a, avoir, 'AUX', ['VerbForm'='Fin', 'Tense'='Pres'], v, 'aux:tense'),
       w(v, dansé, danser, 'VERB', ['Tense'='Past', 'VerbForm'='Part'], 0, root) | Cl ]], [v]) :- fr_devant_herode(v, Cl).
non_marqueur(fr_present, fr,
    [[ w(s, 'Salomé', 'Salomé', 'PROPN', [], v, nsubj), w(v, danse, danser, 'VERB', ['VerbForm'='Fin', 'Tense'='Pres'], 0, root) | Cl ]], [v]) :-
    fr_devant_herode(v, Cl).
% D5 : tout être + participe
non_marqueur(fr_est_arrivee, fr,
    [[ w(s, 'Salomé', 'Salomé', 'PROPN', [], v, nsubj), w(h, est, être, 'AUX', ['VerbForm'='Fin', 'Tense'='Pres'], v, 'aux:tense'),
       w(v, arrivée, arriver, 'VERB', ['Tense'='Past', 'VerbForm'='Part'], 0, root) | Cl ]], [v]) :- fr_devant_herode(v, Cl).
% tout passif parfait
non_marqueur(en_passif_parfait, en,
    [[ w(t, 'The', the, 'DET', [], tb, det), w(tb, table, table, 'NOUN', [], v, 'nsubj:pass'),
       w(h, has, have, 'AUX', ['VerbForm'='Fin', 'Tense'='Pres'], v, aux), w(be, been, be, 'AUX', ['VerbForm'='Part'], v, 'aux:pass'),
       w(v, overturned, overturn, 'VERB', ['VerbForm'='Part', 'Tense'='Past', 'Voice'='Pass'], 0, root),
       w(by, by, by, 'ADP', [], hr, case), w(hr, 'Herod', 'Herod', 'PROPN', [], v, 'obl:agent') ]], [v]).
non_marqueur(en_passif_perfect_having_been, en,
    [[ w(t, 'The', the, 'DET', [], tb, det), w(tb, table, table, 'NOUN', [], 0, root),
       w(h, having, have, 'AUX', ['VerbForm'='Ger'], v, aux), w(be, been, be, 'AUX', ['VerbForm'='Part'], v, 'aux:pass'),
       w(v, overturned, overturn, 'VERB', ['VerbForm'='Part', 'Tense'='Past', 'Voice'='Pass'], tb, acl),
       w(by, by, by, 'ADP', [], hr, case), w(hr, 'Herod', 'Herod', 'PROPN', [], v, 'obl:agent') ]], [v]).
non_marqueur(fr_a_ete_renverse, fr,
    [[ w(t, 'La', le, 'DET', [], tb, det), w(tb, table, table, 'NOUN', [], v, 'nsubj:pass'),
       w(h, a, avoir, 'AUX', ['VerbForm'='Fin', 'Tense'='Pres'], v, 'aux:tense'), w(be, été, être, 'AUX', ['VerbForm'='Part'], v, 'aux:pass'),
       w(v, renversée, renverser, 'VERB', ['VerbForm'='Part', 'Tense'='Past', 'Voice'='Pass'], 0, root),
       w(by, par, par, 'ADP', [], hr, case), w(hr, 'Hérode', 'Hérode', 'PROPN', [], v, 'obl:agent') ]], [v]).
non_marqueur(fr_ayant_ete, fr,
    [[ w(t, 'La', le, 'DET', [], tb, det), w(tb, table, table, 'NOUN', [], 0, root),
       w(h, ayant, avoir, 'AUX', ['VerbForm'='Part', 'Tense'='Pres'], v, 'aux:tense'), w(be, été, être, 'AUX', ['VerbForm'='Part'], v, 'aux:pass'),
       w(v, renversée, renverser, 'VERB', ['VerbForm'='Part', 'Tense'='Past', 'Voice'='Pass'], tb, acl),
       w(by, par, par, 'ADP', [], hr, case), w(hr, 'Hérode', 'Hérode', 'PROPN', [], v, 'obl:agent') ]], [v]).
% un participe passé sans auxiliaire (« a warrior turned to stone » : une propriété du nom) : rien n'est marqué
non_marqueur(en_turned_to_stone, en,
    [[ w(a, 'A', a, 'DET', [], wa, det), w(wa, warrior, warrior, 'NOUN', [], 0, root),
       w(v, turned, turn, 'VERB', ['VerbForm'='Part', 'Tense'='Past'], wa, acl),
       w(to, to, to, 'ADP', [], st, case), w(st, stone, stone, 'NOUN', [], v, obl) ]], []).
% D6 : after / après + présent fini : non marqué (narration continue possible), principale non marquée aussi
non_marqueur(en_after_present, en,
    [[ w(af, 'After', after, 'SCONJ', [], v, mark), w(n, 'Nicodemus', 'Nicodemus', 'PROPN', [], v, nsubj),
       w(v, draws, draw, 'VERB', ['VerbForm'='Fin', 'Tense'='Pres'], l, advcl),
       w(t1, the, the, 'DET', [], nl, det), w(nl, nail, nail, 'NOUN', [], v, obj),
       w(j, 'Joseph', 'Joseph', 'PROPN', [], l, nsubj), w(l, lowers, lower, 'VERB', ['VerbForm'='Fin', 'Tense'='Pres'], 0, root),
       w(t2, the, the, 'DET', [], bd, det), w(bd, body, body, 'NOUN', [], l, obj) ]], [v, l]).
non_marqueur(fr_apres_que_present, fr,
    [[ w(ap, 'Après', après, 'ADP', [], v, mark), w(qu, que, que, 'SCONJ', [], ap, fixed),
       w(s, 'Salomé', 'Salomé', 'PROPN', [], v, nsubj),
       w(v, danse, danser, 'VERB', ['VerbForm'='Fin', 'Tense'='Pres'], r, advcl), w(b, devant, devant, 'ADP', [], hr, case),
       w(hr, 'Hérode', 'Hérode', 'PROPN', [], v, obl), w(la, la, le, 'DET', [], fo, det), w(fo, foule, foule, 'NOUN', [], r, nsubj),
       w(r, applaudit, applaudir, 'VERB', ['VerbForm'='Fin', 'Tense'='Pres'], 0, root) ]], [v, r]).
% sans événement (une propriété) : rien n'est marqué
non_marqueur(fr_est_assis, fr,
    [[ w(h, 'Hérode', 'Hérode', 'PROPN', [], as, nsubj), w(c, est, être, 'AUX', ['VerbForm'='Fin', 'Tense'='Pres'], as, cop),
       w(as, assis, assis, 'ADJ', [], 0, root) ]], []).
non_marqueur(en_is_seated, en,
    [[ w(h, 'Herod', 'Herod', 'PROPN', [], as, nsubj), w(c, is, be, 'AUX', ['VerbForm'='Fin', 'Tense'='Pres'], as, cop),
       w(as, seated, seated, 'ADJ', [], 0, root) ]], []).

% ===== textes composés pour E3 à E6 =====
% E3 : « Salome having danced before Herod while Nicodemus watches » : `watch` n'hérite pas
texte_e3(en, [[ w(s, 'Salome', 'Salome', 'PROPN', [], v, nsubj), w(h, having, have, 'AUX', ['VerbForm'='Ger'], v, aux),
                w(v, danced, dance, 'VERB', ['Tense'='Past', 'VerbForm'='Part'], 0, root),
                w(b, before, before, 'ADP', [], hr, case), w(hr, 'Herod', 'Herod', 'PROPN', [], v, obl),
                w(wh, while, while, 'SCONJ', [], wt, mark), w(n, 'Nicodemus', 'Nicodemus', 'PROPN', [], wt, nsubj),
                w(wt, watches, watch, 'VERB', ['VerbForm'='Fin', 'Tense'='Pres'], v, advcl) ]], v, wt).
texte_e3(fr, [[ w(s, 'Salomé', 'Salomé', 'PROPN', [], v, nsubj), w(h, ayant, avoir, 'AUX', ['VerbForm'='Part', 'Tense'='Pres'], v, 'aux:tense'),
                w(v, dansé, danser, 'VERB', ['Tense'='Past', 'VerbForm'='Part'], 0, root),
                w(b, devant, devant, 'ADP', [], hr, case), w(hr, 'Hérode', 'Hérode', 'PROPN', [], v, obl),
                w(wh, tandis, tandis, 'SCONJ', [], wt, mark), w(qu, que, que, 'SCONJ', [], wh, fixed),
                w(n, 'Nicodème', 'Nicodème', 'PROPN', [], wt, nsubj),
                w(wt, regarde, regarder, 'VERB', ['VerbForm'='Fin', 'Tense'='Pres'], v, advcl) ]], v, wt).
% E3, objet et complément : « Nicodemus having drawn the nail before Herod »
texte_e3_objet([[ w(n, 'Nicodemus', 'Nicodemus', 'PROPN', [], v, nsubj), w(h, having, have, 'AUX', ['VerbForm'='Ger'], v, aux),
                  w(v, drawn, draw, 'VERB', ['Tense'='Past', 'VerbForm'='Part'], 0, root),
                  w(t1, the, the, 'DET', [], nl, det), w(nl, nail, nail, 'NOUN', [], v, obj),
                  w(b, before, before, 'ADP', [], hr, case), w(hr, 'Herod', 'Herod', 'PROPN', [], v, obl) ]]).
% E5, E6 : « Salome, having danced before Herod, receives the head. »
texte_e5([[ w(s, 'Salome', 'Salome', 'PROPN', [], r, nsubj), w(h, having, have, 'AUX', ['VerbForm'='Ger'], v, aux),
            w(v, danced, dance, 'VERB', ['Tense'='Past', 'VerbForm'='Part'], r, advcl),
            w(b, before, before, 'ADP', [], hr, case), w(hr, 'Herod', 'Herod', 'PROPN', [], v, obl),
            w(r, receives, receive, 'VERB', ['VerbForm'='Fin', 'Tense'='Pres'], 0, root),
            w(la, the, the, 'DET', [], he, det), w(he, head, head, 'NOUN', [], r, obj) ]]).
% E6 : un second événement de même lemme, non marqué : « Salome, having danced before Herod, dances before Nicodemus. »
texte_e6([[ w(s, 'Salome', 'Salome', 'PROPN', [], v2, nsubj), w(h, having, have, 'AUX', ['VerbForm'='Ger'], v, aux),
            w(v, danced, dance, 'VERB', ['Tense'='Past', 'VerbForm'='Part'], v2, advcl),
            w(b, before, before, 'ADP', [], hr, case), w(hr, 'Herod', 'Herod', 'PROPN', [], v, obl),
            w(v2, dances, dance, 'VERB', ['VerbForm'='Fin', 'Tense'='Pres'], 0, root),
            w(b2, before, before, 'ADP', [], hn, case), w(hn, 'Nicodemus', 'Nicodemus', 'PROPN', [], v2, obl) ]]).

% E6 sans marqueur : « Salome dances before Herod. Salome dances before Nicodemus. »
texte_e6b([[ w(s1, 'Salome', 'Salome', 'PROPN', [], v1, nsubj), w(v1, dances, dance, 'VERB', ['VerbForm'='Fin', 'Tense'='Pres'], 0, root),
             w(b1, before, before, 'ADP', [], h1, case), w(h1, 'Herod', 'Herod', 'PROPN', [], v1, obl) ],
           [ w(s2, 'Salome', 'Salome', 'PROPN', [], v2, nsubj), w(v2, dances, dance, 'VERB', ['VerbForm'='Fin', 'Tense'='Pres'], 0, root),
             w(b2, before, before, 'ADP', [], h2, case), w(h2, 'Nicodemus', 'Nicodemus', 'PROPN', [], v2, obl) ]]).

% ===== E4 : une modalité déjà autre qu'`affirme` est conservée =====
% priorite(Id, Langue, Phrases, ModaliteAttendue)
priorite(en_may_have_danced, en,
    [[ w(s, 'Salome', 'Salome', 'PROPN', [], v, nsubj), w(m, may, may, 'AUX', ['VerbForm'='Fin', 'Tense'='Pres'], v, aux),
       w(h, have, have, 'AUX', ['VerbForm'='Inf'], v, aux), w(v, danced, dance, 'VERB', ['Tense'='Past', 'VerbForm'='Part'], 0, root) | Cl ]],
    possible) :- en_devant_herod(v, Cl).
priorite(en_who_formerly_had_danced, en,
    [[ w(s, 'Salome', 'Salome', 'PROPN', [], 0, root), w(wo, who, who, 'PRON', ['PronType'='Rel'], v, nsubj),
       w(fo, formerly, formerly, 'ADV', [], v, advmod), w(h, had, have, 'AUX', ['VerbForm'='Fin', 'Tense'='Past'], v, aux),
       w(v, danced, dance, 'VERB', ['Tense'='Past', 'VerbForm'='Part'], s, 'acl:relcl') | Cl ]], ancien) :- en_devant_herod(v, Cl).
priorite(en_probably_had_danced, en,
    [[ w(s, 'Salome', 'Salome', 'PROPN', [], v, nsubj), w(pr, probably, probably, 'ADV', [], v, advmod),
       w(h, had, have, 'AUX', ['VerbForm'='Fin', 'Tense'='Past'], v, aux),
       w(v, danced, dance, 'VERB', ['Tense'='Past', 'VerbForm'='Part'], 0, root) | Cl ]], probable) :- en_devant_herod(v, Cl).
priorite(fr_pourrait_avoir_danse, fr,
    [[ w(s, 'Salomé', 'Salomé', 'PROPN', [], v, nsubj), w(m, pourrait, pouvoir, 'AUX', ['VerbForm'='Fin', 'Tense'='Pres'], v, aux),
       w(h, avoir, avoir, 'AUX', ['VerbForm'='Inf'], v, 'aux:tense'), w(v, dansé, danser, 'VERB', ['Tense'='Past', 'VerbForm'='Part'], 0, root) | Cl ]],
    possible) :- fr_devant_herode(v, Cl).
priorite(fr_avait_autrefois_danse, fr,
    [[ w(s, 'Salomé', 'Salomé', 'PROPN', [], v, nsubj), w(h, avait, avoir, 'AUX', ['VerbForm'='Fin', 'Tense'='Imp'], v, 'aux:tense'),
       w(au, autrefois, autrefois, 'ADV', [], v, advmod), w(v, dansé, danser, 'VERB', ['Tense'='Past', 'VerbForm'='Part'], 0, root) | Cl ]],
    ancien) :- fr_devant_herode(v, Cl).

% ===== un texte à trois événements de mondes différents (défaut annexe de mondes.pl) =====
% « Salome dances before Herod. The painter depicted a nail. The panel was exhibited in Paris. »
% selon l'en-tête de mondes.pl (PLAN_F3 § 6) : une proposition finie au présent est du monde figuré (represente) ; un verbe de
% création est un pont, « pas une action de la scène » (oeuvre) ; un verbe de l'histoire de l'œuvre (« exhibit ») est du monde réel
% (histoire)
texte_mondes([[ w(s, 'Salome', 'Salome', 'PROPN', [], d, nsubj), w(d, dances, dance, 'VERB', ['VerbForm'='Fin', 'Tense'='Pres'], 0, root),
                w(b, before, before, 'ADP', [], hr, case), w(hr, 'Herod', 'Herod', 'PROPN', [], d, obl) ],
              [ w(t1, 'The', the, 'DET', [], pa, det), w(pa, painter, painter, 'NOUN', [], p, nsubj),
                w(p, depicted, depict, 'VERB', ['VerbForm'='Fin', 'Tense'='Past'], 0, root),
                w(a, a, a, 'DET', [], na, det), w(na, nail, nail, 'NOUN', [], p, obj) ],
              [ w(t2, 'The', the, 'DET', [], pn, det), w(pn, panel, panel, 'NOUN', [], x, 'nsubj:pass'),
                w(wa, was, be, 'AUX', ['VerbForm'='Fin', 'Tense'='Past'], x, 'aux:pass'),
                w(x, exhibited, exhibit, 'VERB', ['VerbForm'='Part', 'Tense'='Past', 'Voice'='Pass'], 0, root),
                w(in, in, in, 'ADP', [], pr, case), w(pr, 'Paris', 'Paris', 'PROPN', [], x, obl) ]]).
% le même texte avec, en tête, un événement antérieur (la cohabitation avec mondes.pl)
texte_mondes_et_anterieur(Ph) :-
    texte_e5(P1), texte_mondes(P2), P2 = [_|Reste],
    % la deuxième et la troisième phrase du texte de mondes, après la phrase antérieure
    append(P1, Reste, Ph).

% =================================================================================================================
% Tests : marqueurs
% =================================================================================================================

:- begin_tests(anteriorite_marqueurs, [setup(env_propre)]).

% D1 (a), D3-b, E2 : l'événement du verbe est antérieur, de polarité pos ; D2 (i) : portée inchangée
test(evenement_marque, [forall(id_marqueur(Id__))]) :-
    marqueur(Id__, L, Ph, Ms, _),
    lire(description, L, Ph, Fs, Pos),
    forall(member(M, Ms),
           (   evt(Fs, Pos, M, V)
           ->  (   marque(Fs, V) -> true
               ;   format(user_error, "~w : l'événement de ~w n'est pas antérieur~n", [Id__, M]), fail )
           ;   format(user_error, "~w : pas d'événement pour ~w~n", [Id__, M]), fail )).
% les autres événements du texte restent présents (E6)
test(autres_evenements_presents, [forall(id_marqueur(Id__))]) :-
    marqueur(Id__, L, Ph, _, As),
    lire(description, L, Ph, Fs, Pos),
    forall(member(A, As), ( evt(Fs, Pos, A, V), defaut(Fs, V) )).
% E2 : aucune assertion négative, aucun appui négatif ; le vocabulaire est valide
test(aucune_assertion_neg, [forall(id_marqueur(Id__))]) :-
    marqueur(Id__, L, Ph, _, _),
    lire(description, L, Ph, Fs, _), sans_negation(Fs).
test(sortie_valide, [forall(id_marqueur(Id__))]) :-
    marqueur(Id__, L, Ph, _, _),
    lire(description, L, Ph, Fs, _), assertions:valider(Fs, E), assertion(E == []).
% l'événement antérieur n'est ni admissible ni contredit
test(ni_admissible_ni_contredit, [forall(id_marqueur(Id__))]) :-
    marqueur(Id__, L, Ph, [M|_], _),
    lire(description, L, Ph, Fs, Pos), evt(Fs, Pos, M, V),
    \+ assertions:admissible(Fs, V), \+ assertions:contredit(Fs, V).
% déterminisme : deux lectures identiques
test(determinisme, [forall(id_marqueur(Id__))]) :-
    marqueur(Id__, L, Ph, _, _),
    lire(description, L, Ph, Fs1, _), lire(description, L, Ph, Fs2, _), assertion(Fs1 == Fs2).
% le mot antérieur n'est jamais `anterieur` ailleurs : seuls les événements marqués portent la valeur
test(seuls_les_marques_portent_anterieur, [forall(id_marqueur(Id__))]) :-
    marqueur(Id__, L, Ph, Ms, _),
    lire(description, L, Ph, Fs, Pos),
    findall(V, member(modalite(V, anterieur), Fs), Vs0), sort(Vs0, Vs),
    findall(V, ( member(M, Ms), evt(Fs, Pos, M, V) ), Ms1), sort(Ms1, Ms2),
    assertion(Vs == Ms2).

:- end_tests(anteriorite_marqueurs).

% =================================================================================================================
% Tests : non-marqueurs
% =================================================================================================================

:- begin_tests(anteriorite_non_marqueurs, [setup(env_propre)]).

test(evenements_inchanges, [forall(id_non_marqueur(Id__))]) :-
    non_marqueur(Id__, L, Ph, Es),
    lire(description, L, Ph, Fs, Pos),
    forall(member(E, Es),
           (   evt(Fs, Pos, E, V) -> ( defaut(Fs, V) -> true ; format(user_error, "~w : ~w n'a pas les qualificatifs par défaut~n", [Id__, E]), fail )
           ;   format(user_error, "~w : pas d'événement pour ~w~n", [Id__, E]), fail )).
test(aucun_anterieur_nulle_part, [forall(id_non_marqueur(Id__))]) :-
    non_marqueur(Id__, L, Ph, _),
    lire(description, L, Ph, Fs, _), sans_anterieur(Fs).
test(aucune_assertion_neg, [forall(id_non_marqueur(Id__))]) :-
    non_marqueur(Id__, L, Ph, _),
    lire(description, L, Ph, Fs, _), sans_negation(Fs).
% toutes les assertions (entités, noms, propriétés, événements) gardent les qualificatifs par défaut
test(toutes_les_assertions_par_defaut, [forall(id_non_marqueur(Id__))]) :-
    non_marqueur(Id__, L, Ph, _),
    lire(description, L, Ph, Fs, _),
    forall(( member(F, Fs), F =.. [N, A|_], memberchk(N, [entite, nom, propriete, evenement, relation]) ), defaut(Fs, A)).

:- end_tests(anteriorite_non_marqueurs).

% =================================================================================================================
% Tests : E2 au niveau du noyau, avec un K fictif
% =================================================================================================================
%
% K fictif : « dance » (verbe) et « woman » (nom), chacun à un seul sens, inventaire attesté exhaustif : aucune hypothèse
% d'inventaire. La requête : un événement `dance` dont `x` est l'agent. Le statut visé d'un événement antérieur seul est
% `inconnue` (D3 du 29/11 : ne pas établir n'est pas réfuter), jamais `ecartee` (DECISION_R_ANT : E2).

:- multifile t_harnais:k04/2.
t_harnais:k04(k_anteriorite,
              [ att(sens(en, v, dance, c_danser)), att(exhaustif(sens(en, v, dance))),
                att(sens(en, n, woman, c_femme)), att(exhaustif(sens(en, n, woman))) ]).

requete_danse(requete(q, et([evenement(v(e), dance), role(v(e), agent, v(x))]))).

noyau_statut(Faits, Statut, Cert, Contra, Fausses) :-
    t_harnais:k_module(k_anteriorite, complet, K), t_harnais:graphe_de(en, Faits, G), requete_danse(Q),
    t_harnais:appeler_optimise(K, G, Q, en, resultat(Statut, _, Cpl)), assertion(Cpl == complet),
    t_harnais:statut_de_reference(K, G, Q, en, Sref), assertion(Sref == Statut),
    t_harnais:vue_optimisee(K, G, Q, en, vue(Cert, Contra, _, Fausses)).

etabli(S) :- memberchk(S, [etablie, etablie_sous_hypotheses]).

% propriété générée : sans aucune négation, un graphe d'événements `dance` de modalités affirme ou anterieur donne un statut
% établi exactement quand un événement est affirmé, `inconnue` sinon ; jamais ecartee (graine OEDIPAMAAS_GRAINE_ANTERIORITE)
graine_ant(S) :- ( getenv('OEDIPAMAAS_GRAINE_ANTERIORITE', A), atom_number(A, S0), integer(S0) -> S = S0 ; S = 20261207 ).
nombre_cas_ant(N) :- ( getenv('OEDIPAMAAS_CAS_ANTERIORITE', A), atom_number(A, N0), integer(N0), N0 > 0 -> N = N0 ; N = 120 ).

graphe_aleatoire(Mods, Faits) :-
    random_between(1, 4, K), length(Mods, K), maplist([M]>>random_member(M, [affirme, anterieur]), Mods),
    findall(F, ( nth1(I, Mods, M), atom_concat(v, I, V), P is I + 1,
                 atom_concat(p_, P, Pa), ( F = evenement(V, dance, Pa) ; F = role(V, agent, e1) ; F = mod(V, M) ) ), Fs),
    Faits = [entite(e1, woman, p_1)|Fs].

:- dynamic probleme_gen/1.
test_graphes_aleatoires(Decalage) :-
    graine_ant(S0), S is S0 + Decalage, nombre_cas_ant(N),
    format(user_error, "anteriorite noyau : graine ~w (OEDIPAMAAS_GRAINE_ANTERIORITE), décalage ~w, ~w cas~n", [S0, Decalage, N]),
    set_random(seed(S)),
    findall(Mods-Faits, ( between(1, N, _), graphe_aleatoire(Mods, Faits) ), Cas),
    findall(Mods-Pb,
            ( member(Mods-Faits, Cas), noyau_statut(Faits, St, _, _, _),
              (   memberchk(St, [ecartee, contradictoire]) -> Pb = jamais_ecartee(St)
              ;   memberchk(affirme, Mods), \+ etabli(St) -> Pb = affirme_non_etabli(St)
              ;   \+ memberchk(affirme, Mods), St \== inconnue -> Pb = sans_affirme_pas_inconnue(St) ) ),
            Pbs),
    signaler(anteriorite_noyau, Pbs), Pbs == [],
    % le générateur éprouve les deux branches
    findall(x, ( member(M2-_, Cas), memberchk(affirme, M2) ), A1), A1 \== [],
    findall(x, ( member(M3-_, Cas), \+ memberchk(affirme, M3) ), A2), A2 \== [].

:- begin_tests(anteriorite_e2_noyau, [setup(env_propre)]).

% positif : un événement antérieur seul n'établit rien : inconnue, pas ecartee
test(anterieur_seul_est_inconnue) :-
    noyau_statut([entite(e1, woman, p_1), evenement(v1, dance, p_2), role(v1, agent, e1), mod(v1, anterieur)], S, Cert, Contra, Fausses),
    assertion(S == inconnue), assertion(Cert == []), assertion(Contra == []), assertion(Fausses == []).
% négatif : jamais ecartee ni contradictoire
test(anterieur_jamais_ecartee) :-
    noyau_statut([entite(e1, woman, p_1), evenement(v1, dance, p_2), role(v1, agent, e1), mod(v1, anterieur)], S, _, _, _),
    assertion(\+ memberchk(S, [ecartee, contradictoire])).
% contre-épreuve : le même événement présent (« dances ») établit
test(contre_epreuve_non_marque_etabli) :-
    noyau_statut([entite(e1, woman, p_1), evenement(v1, dance, p_2), role(v1, agent, e1)], S, _, _, _),
    assertion(etabli(S)).
% limite : un second événement de même lemme, non marqué, établit ; la solution n'emploie pas l'événement antérieur
test(second_evenement_non_marque_etablit) :-
    noyau_statut([entite(e1, woman, p_1), evenement(v1, dance, p_2), role(v1, agent, e1), mod(v1, anterieur),
                  evenement(v2, dance, p_3), role(v2, agent, e1)], S, Cert, _, _),
    assertion(etabli(S)), assertion(Cert \== []),
    forall(member(cert(_, Sigma, _), Cert), assertion(\+ memberchk(v(e)-v1, Sigma))),
    assertion(( member(cert(_, Sigma2, _), Cert), memberchk(v(e)-v2, Sigma2) )).
% l'antériorité ne dit rien de l'ordre dans le graphe
test(second_evenement_en_premier) :-
    noyau_statut([entite(e1, woman, p_1), evenement(v2, dance, p_3), role(v2, agent, e1),
                  evenement(v1, dance, p_2), role(v1, agent, e1), mod(v1, anterieur)], S, Cert, _, _),
    assertion(etabli(S)),
    forall(member(cert(_, Sigma, _), Cert), assertion(\+ memberchk(v(e)-v1, Sigma))).
% l'antériorité n'est pas un appui négatif : un événement antérieur d'un AUTRE lemme ne contredit pas la requête
test(anterieur_d_un_autre_lemme_ne_nie_rien) :-
    noyau_statut([entite(e1, woman, p_1), evenement(v1, dance, p_2), role(v1, agent, e1),
                  evenement(v2, sing, p_3), role(v2, agent, e1), mod(v2, anterieur)], S, _, Contra, Fausses),
    assertion(etabli(S)), assertion(Contra == []), assertion(Fausses == []).

test(propriete_generee_graine_fixe) :- test_graphes_aleatoires(0).
test(propriete_generee_seconde_graine) :- test_graphes_aleatoires(7919).
test(graine_rejouable) :-
    graine_ant(S0), set_random(seed(S0)), graphe_aleatoire(M1, F1), set_random(seed(S0)), graphe_aleatoire(M2, F2),
    assertion(M1-F1 == M2-F2).

:- end_tests(anteriorite_e2_noyau).

% =================================================================================================================
% Tests : E3 (aucun héritage), E4 (priorité), E5, E6 (entités, noms, autres événements)
% =================================================================================================================

:- begin_tests(anteriorite_e3_e6, [setup(env_propre)]).

test(e3_dependant_garde_sa_modalite, [forall(id_texte_e3(Id__))]) :-
    texte_e3(Id__, Ph, Ant, Dep),
    lire(description, Id__, Ph, Fs, Pos),
    evt(Fs, Pos, Ant, VA), evt(Fs, Pos, Dep, VD),
    assertion(marque(Fs, VA)), assertion(defaut(Fs, VD)).
% E3 : ni les entités dépendantes (obj, obl, nsubj), ni le sujet n'héritent
test(e3_entites_dependantes_inchangees, [forall(id_texte_e3(Id__))]) :-
    texte_e3(Id__, Ph, _, _),
    lire(description, Id__, Ph, Fs, _), entites_par_defaut(Fs),
    assertion(Fs \= []), findall(x, member(entite(_, _, _), Fs), Es), assertion(Es \== []).
test(e3_objet_et_complement_inchanges) :-
    texte_e3_objet(Ph), lire(description, en, Ph, Fs, Pos),
    evt(Fs, Pos, v, V), assertion(marque(Fs, V)), entites_par_defaut(Fs), sans_negation(Fs),
    findall(M, member(modalite(_, M), Fs), Ms), msort(Ms, Ms1), assertion(Ms1 \== []),
    assertion(\+ ( member(F, Fs), F = modalite(A, anterieur), A \== V )).
% E4 : la modalité déjà non affirme est conservée ; l'antériorité ne remplace que `affirme`
test(e4_modalite_conservee, [forall(id_priorite(Id__))]) :-
    priorite(Id__, L, Ph, Mod),
    lire(description, L, Ph, Fs, Pos), evt(Fs, Pos, v, V),
    (   memberchk(modalite(V, Mod), Fs) -> true
    ;   format(user_error, "~w : modalité attendue ~w~n", [Id__, Mod]), fail ),
    assertion(\+ memberchk(modalite(V, anterieur), Fs)), assertion(sans_negation(Fs)),
    assertion(un_seul_de_chaque(Fs)).
% E5 : les entités et les noms gardent leurs qualificatifs, E6 : l'autre événement est présent
test(e5_entites_et_noms) :-
    texte_e5(Ph), lire(description, en, Ph, Fs, Pos),
    evt(Fs, Pos, v, VD), evt(Fs, Pos, r, VR),
    assertion(marque(Fs, VD)), assertion(defaut(Fs, VR)), entites_par_defaut(Fs),
    findall(N, member(nom(_, _, N, _), Fs), Ns), assertion(memberchk('Salome', Ns)), assertion(memberchk('Herod', Ns)),
    forall(( member(nom(A, _, N, _), Fs), memberchk(N, ['Salome', 'Herod']) ), assertion(defaut(Fs, A))).
test(e6_second_evenement_de_meme_lemme_reste_present) :-
    texte_e6(Ph), lire(description, en, Ph, Fs, Pos),
    evt(Fs, Pos, v, V1), evt(Fs, Pos, v2, V2),
    assertion(V1 \== V2),
    findall(V, member(evenement(V, dance, _), Fs), Ds), assertion(length(Ds, 2)),
    assertion(marque(Fs, V1)), assertion(defaut(Fs, V2)), entites_par_defaut(Fs).
% E6 : sans marqueur, deux événements de même lemme sont tous deux présents, inchangés
test(e6_deux_evenements_non_marques) :-
    texte_e6b(Ph), lire(description, en, Ph, Fs, Pos),
    evt(Fs, Pos, v1, V1), evt(Fs, Pos, v2, V2), assertion(V1 \== V2),
    assertion(defaut(Fs, V1)), assertion(defaut(Fs, V2)), assertion(sans_anterieur(Fs)).

:- end_tests(anteriorite_e3_e6).

% =================================================================================================================
% Tests : genres, avec ou sans OEDIPAMAAS_REFONTE
% =================================================================================================================

genre_ant(G) :- member(G, [description, cartel, notice, savant]).
id_marqueur(Id) :- marqueur(Id, _, _, _, _).
id_non_marqueur(Id) :- non_marqueur(Id, _, _, _).
id_priorite(Id) :- priorite(Id, _, _, _).
id_texte_e3(L) :- texte_e3(L, _, _, _).

% les polarités, modalités et énonciateurs des ÉVÉNEMENTS (la refonte peut ôter des entités : nom_de_cadre_ou_de_locution)
qualificatifs(Fs, Qs) :-
    findall(Q, ( member(evenement(V, _, _), Fs), member(Q, Fs), Q =.. [N, V, _], memberchk(N, [polarite, modalite, enonciateur]) ), Qs0),
    sort(Qs0, Qs).

:- begin_tests(anteriorite_genres, [setup(env_propre)]).

test(modalite_identique_dans_tous_les_genres, [forall(( id_marqueur(Id__), genre_ant(G), member(R, [non, '1']) ))]) :-
    marqueur(Id__, L, Ph, Ms, As),
    avec_refonte(R, lire(G, L, Ph, Fs, Pos)),
    forall(member(M, Ms), ( evt(Fs, Pos, M, V), memberchk(polarite(V, pos), Fs), memberchk(modalite(V, anterieur), Fs) )),
    forall(member(A, As), ( evt(Fs, Pos, A, V2), memberchk(polarite(V2, pos), Fs), memberchk(modalite(V2, affirme), Fs) )),
    assertion(sans_negation(Fs)).
% les polarités, modalités, énonciateurs : les mêmes faits qu'en `description`, sans refonte
test(lectures_identiques_sans_refonte, [forall(( id_marqueur(Id__), genre_ant(G) ))]) :-
    marqueur(Id__, L, Ph, _, _),
    lire(description, L, Ph, F0, _), lire(G, L, Ph, F1, _),
    selectchk(doc(_, description), F0, F0b), selectchk(doc(_, G), F1, F1b), assertion(F0b == F1b).
% avec refonte : les qualificatifs (hors portée, que mondes.pl peut requalifier) sont ceux de `description`
test(qualificatifs_identiques_avec_refonte, [forall(( id_marqueur(Id__), genre_ant(G) ))]) :-
    marqueur(Id__, L, Ph, _, _),
    lire(description, L, Ph, F0, _), avec_refonte('1', lire(G, L, Ph, F1, _)),
    qualificatifs(F0, Q0), qualificatifs(F1, Q1), assertion(Q0 == Q1).
test(non_marqueurs_identiques_avec_refonte, [forall(( id_non_marqueur(Id__), genre_ant(G) ))]) :-
    non_marqueur(Id__, L, Ph, _),
    lire(description, L, Ph, F0, _), avec_refonte('1', lire(G, L, Ph, F1, _)),
    qualificatifs(F0, Q0), qualificatifs(F1, Q1), assertion(Q0 == Q1), assertion(sans_anterieur(F1)).

:- end_tests(anteriorite_genres).

% =================================================================================================================
% Tests : idempotence et unicité du terme de chaque qualificatif
% =================================================================================================================

:- begin_tests(anteriorite_idempotence, [setup(env_propre)]).

test(un_seul_terme_par_qualificatif, [forall(id_marqueur(Id__))]) :-
    marqueur(Id__, L, Ph, _, _),
    lire(description, L, Ph, Fs, _), assertion(un_seul_de_chaque(Fs)).
test(un_seul_terme_par_qualificatif_non_marqueurs, [forall(id_non_marqueur(Id__))]) :-
    non_marqueur(Id__, L, Ph, _),
    lire(description, L, Ph, Fs, _), assertion(un_seul_de_chaque(Fs)).
test(un_seul_terme_par_qualificatif_avec_refonte, [forall(( id_marqueur(Id__), genre_ant(G) ))]) :-
    marqueur(Id__, L, Ph, _, _),
    avec_refonte('1', lire(G, L, Ph, Fs, _)), assertion(un_seul_de_chaque(Fs)).
% relire n'ajoute aucune marque : le nombre de modalite(_, anterieur) est celui des événements marqués
test(relire_n_ajoute_pas_de_marque, [forall(id_marqueur(Id__))]) :-
    marqueur(Id__, L, Ph, Ms, _),
    lire(description, L, Ph, Fs1, _), lire(description, L, Ph, Fs2, _),
    findall(V, member(modalite(V, anterieur), Fs1), V1), findall(V, member(modalite(V, anterieur), Fs2), V2),
    length(Ms, N), assertion(length(V1, N)), assertion(V1 == V2).

:- end_tests(anteriorite_idempotence).

% =================================================================================================================
% Tests : E7, la définition n'est pas relue par la règle
% =================================================================================================================
%
% E7 : requetes_iconclass n'a aucun accès aux qualificatifs : une définition dont le verbe est au parfait reste une
% condition `evenement` simple. Le test ne charge aucun K Iconclass : le graphe que le lecteur tire du libellé (genre
% description) devient une requête (graphe_requete/4) ; les conditions sont les mêmes avec ou sans les qualificatifs.

% « after having slain the dog » (co-011) : un fragment de libellé
libelle_slain([[ w(af, after, after, 'SCONJ', [], v, mark), w(h, having, have, 'AUX', ['VerbForm'='Ger'], v, aux),
                 w(v, slain, slay, 'VERB', ['Tense'='Past', 'VerbForm'='Part'], 0, root),
                 w(t, the, the, 'DET', [], dg, det), w(dg, dog, dog, 'NOUN', [], v, obj) ]]).
libelle_danse(Ph) :- non_marqueur(en_acl_dancing, _, Ph, _).

conditions(Fs, Cs) :- requetes_iconclass:graphe_requete(Fs, all, Cs, _).
sans_qualificatifs(Fs0, Fs) :- exclude([F]>>( F =.. [N|_], memberchk(N, [polarite, modalite, portee, enonciateur]) ), Fs0, Fs).
contient_terme(T, X) :- T == X, !.
contient_terme(T, X) :- compound(T), T =.. [_|As], member(A, As), contient_terme(A, X), !.

:- begin_tests(anteriorite_e7_definition, [setup(env_propre)]).

test(libelle_perfait_reste_une_condition_evenement_simple) :-
    libelle_slain(Ph), lire(description, en, Ph, Fs, _), conditions(Fs, Cs),
    assertion(( member(evenement(v(V), slay), Cs), member(role(v(V), patient, v(D)), Cs), member(type(v(D), dog), Cs) )).
test(libelle_dancing_inchange) :-
    libelle_danse(Ph), lire(description, en, Ph, Fs, _), conditions(Fs, Cs),
    assertion(( member(evenement(v(V), dance), Cs), member(role(v(V), agent, v(_)), Cs), member(role(v(V), lieu, v(_)), Cs) )).
% les conditions ne dépendent pas des qualificatifs : les mêmes sans eux
test(les_conditions_ignorent_les_qualificatifs) :-
    forall(( libelle_slain(Ph) ; libelle_danse(Ph) ),
           ( lire(description, en, Ph, Fs, _), sans_qualificatifs(Fs, Fs1), conditions(Fs, Cs), conditions(Fs1, Cs1),
             assertion(Cs == Cs1) )).
% aucun terme `anterieur` ne passe dans la requête
test(aucune_trace_d_anteriorite_dans_la_requete) :-
    libelle_slain(Ph), lire(description, en, Ph, Fs, _), conditions(Fs, Cs), assertion(\+ contient_terme(Cs, anterieur)).
% limite : le libellé au parfait compte exactement un événement, comme sans parfait
test(un_seul_evenement_dans_la_requete) :-
    libelle_slain(Ph), lire(description, en, Ph, Fs, _), conditions(Fs, Cs),
    findall(P, member(evenement(_, P), Cs), Ps), assertion(Ps == [slay]).

:- end_tests(anteriorite_e7_definition).

% =================================================================================================================
% Tests : le vocabulaire fermé des assertions (D3-b)
% =================================================================================================================

un_texte_ant(Mod, [texte("Salome danced."), doc(en, description), passage(p1, 0, 6), passage(p2, 7, 13),
                   entite(e1, woman, p1), evenement(v1, dance, p2), role(v1, agent, e1),
                   polarite(e1, pos), modalite(e1, affirme), portee(e1, represente), enonciateur(e1, auteur),
                   polarite(v1, pos), modalite(v1, Mod), portee(v1, represente), enonciateur(v1, auteur)]).

:- begin_tests(anteriorite_assertions).

% positif : `anterieur` est une valeur valide de modalite
test(anterieur_est_valide) :- un_texte_ant(anterieur, Fs), assertions:valider(Fs, E), assertion(E == []).
% l'événement antérieur n'est ni admissible, ni contredit ; son participant, lui, reste admissible
test(anterieur_n_est_ni_admissible_ni_contredit) :-
    un_texte_ant(anterieur, Fs),
    assertion(\+ assertions:admissible(Fs, v1)), assertion(\+ assertions:contredit(Fs, v1)),
    assertion(assertions:admissible(Fs, e1)).
test(contre_epreuve_affirme_est_admissible) :-
    un_texte_ant(affirme, Fs), assertion(assertions:admissible(Fs, v1)).
% négatif : une valeur hors vocabulaire reste refusée ; `anterieur` n'est pas une valeur de portee
test(valeur_hors_vocabulaire_refusee) :-
    un_texte_ant(anterieurement, Fs), assertions:valider(Fs, E), assertion(memberchk(qualificatif(modalite, v1, valeur(anterieurement)), E)).
test(anterieur_n_est_pas_une_portee) :-
    un_texte_ant(anterieur, Fs0), once(select(portee(v1, represente), Fs0, portee(v1, anterieur), Fs)),
    assertions:valider(Fs, E), assertion(memberchk(qualificatif(portee, v1, valeur(anterieur)), E)).
% limite : deux modalités (affirme et anterieur) pour un même événement : une erreur (exactement un terme)
test(deux_modalites_refusees) :-
    un_texte_ant(anterieur, Fs0), assertions:valider([modalite(v1, affirme)|Fs0], E),
    assertion(memberchk(qualificatif(modalite, v1, nombre(2)), E)).
% les valeurs existantes restent valides
test(valeurs_existantes_inchangees, [forall(member(M, [affirme, probable, possible, traditionnel, ancien, non_affirme, titre]))]) :-
    un_texte_ant(M, Fs), assertions:valider(Fs, E), assertion(E == []).
% docs/ASSERTIONS.md documente la valeur
test(doc_assertions_cite_anterieur) :-
    repertoire_tests(D), atomic_list_concat([D, '/../../docs/ASSERTIONS.md'], Chemin),
    read_file_to_string(Chemin, S, [encoding(utf8)]),
    assertion(sub_string(S, _, _, _, "anterieur")).

:- end_tests(anteriorite_assertions).

% =================================================================================================================
% Tests : mondes.pl requalifie CHAQUE événement selon sa propre entrée (défaut annexe, mondes.pl:262)
% =================================================================================================================

:- begin_tests(anteriorite_mondes, [setup(env_propre)]).

% positif : trois événements de trois mondes : chacun a la portée de son monde
test(chaque_evenement_requalifie, [forall(genre_non_description(G))]) :-
    texte_mondes(Ph), avec_refonte('1', lire(G, en, Ph, Fs, Pos)),
    evt(Fs, Pos, d, Vd), evt(Fs, Pos, p, Vp), evt(Fs, Pos, x, Vx),
    assertion(memberchk(portee(Vd, represente), Fs)),
    assertion(memberchk(portee(Vp, oeuvre), Fs)),
    assertion(memberchk(portee(Vx, histoire), Fs)).
% négatif : sans refonte (aucun ancrage), rien n'est requalifié : ce sont les qualificatifs par défaut
test(sans_refonte_rien_n_est_requalifie) :-
    texte_mondes(Ph), lire(cartel, en, Ph, Fs, Pos),
    forall(member(Id, [d, p, x]), ( evt(Fs, Pos, Id, V), memberchk(portee(V, represente), Fs) )).
test(description_n_est_pas_ancree_meme_avec_refonte) :-
    texte_mondes(Ph), avec_refonte('1', lire(description, en, Ph, Fs, Pos)),
    forall(member(Id, [d, p, x]), ( evt(Fs, Pos, Id, V), memberchk(portee(V, represente), Fs) )).
% limite : un texte à un seul événement de monde non figuré (le premier du texte, requalifié aussi avant la correction)
test(un_seul_evenement) :-
    texte_mondes([_, P2, _]), avec_refonte('1', lire(cartel, en, [P2], Fs, Pos)),
    evt(Fs, Pos, p, V), assertion(memberchk(portee(V, oeuvre), Fs)).
% limite : l'ordre des phrases ne change pas la portée de chaque événement
test(ordre_des_phrases_indifferent) :-
    texte_mondes([P1, P2, P3]), avec_refonte('1', lire(cartel, en, [P3, P2, P1], Fs, Pos)),
    evt(Fs, Pos, d, Vd), evt(Fs, Pos, p, Vp), evt(Fs, Pos, x, Vx),
    assertion(memberchk(portee(Vd, represente), Fs)), assertion(memberchk(portee(Vp, oeuvre), Fs)),
    assertion(memberchk(portee(Vx, histoire), Fs)).
% un événement par monde, un seul terme de portée chacun
test(un_seul_terme_de_portee) :-
    texte_mondes(Ph), avec_refonte('1', lire(cartel, en, Ph, Fs, _)), assertion(un_seul_de_chaque(Fs)).
% cohabitation : l'événement antérieur du début du texte garde `anterieur` ; les événements suivants sont requalifiés
test(cohabitation_avec_anteriorite) :-
    texte_mondes_et_anterieur(Ph),
    avec_refonte('1', lire(cartel, en, Ph, Fs, Pos)),
    evt(Fs, Pos, v, VA), evt(Fs, Pos, p, Vp), evt(Fs, Pos, x, Vx),
    assertion(memberchk(modalite(VA, anterieur), Fs)), assertion(memberchk(polarite(VA, pos), Fs)),
    assertion(memberchk(portee(Vp, oeuvre), Fs)), assertion(memberchk(portee(Vx, histoire), Fs)),
    assertion(sans_negation(Fs)).

genre_non_description(G) :- member(G, [cartel, notice, savant]).

:- end_tests(anteriorite_mondes).

% =================================================================================================================
% Propriétés générées : les événements marqués sont exactement ceux que la spécification désigne
% =================================================================================================================
%
% Un générateur de phrases (grammaire : sujet, auxiliaire, participe, complément, adverbe) construit l'analyse en dépendances
% à la main ; la marque attendue ne dépend que de la construction (D1 a, D6), jamais de l'adverbe ni du complément (invariance).
% Genre et OEDIPAMAAS_REFONTE sont tirés aussi : la règle n'en dépend pas.

% forme_en(Forme, Marquee)
forme_en(pres, non). forme_en(prog, non). forme_en(has, non). forme_en(had, oui). forme_en(having, oui).
forme_en(pass_has, non). forme_en(pass_having, non).
forme_en(after_pres, non). forme_en(after_has, oui). forme_en(after_had, oui). forme_en(after_ing, oui). forme_en(after_having, oui).
forme_fr(pres, non). forme_fr(a_pp, non). forme_fr(avait, oui). forme_fr(eut, oui). forme_fr(ayant, oui). forme_fr(est_pp, non).
forme_fr(pass, non).
forme_fr(apres_avoir, oui). forme_fr(apres_pres, non). forme_fr(apres_a, oui). forme_fr(apres_avait, oui).

verbe_en(dance, dances, danced, dancing). verbe_en(kiss, kisses, kissed, kissing).
verbe_en(hold, holds, held, holding). verbe_en(carry, carries, carried, carrying).
verbe_fr(danser, danse, dansé). verbe_fr(embrasser, embrasse, embrassé). verbe_fr(regarder, regarde, regardé).
verbe_fr(remettre, remet, remis).

% --- anglais
sujet_en(salome, T, R, [w(sj, 'Salome', 'Salome', 'PROPN', [], T, R)]).
sujet_en(femme, T, R, [w(dt, 'The', the, 'DET', [], sj, det), w(sj, woman, woman, 'NOUN', [], T, R)]).
compl_en(obl, V, [w(cb, before, before, 'ADP', [], ch, case), w(ch, 'Herod', 'Herod', 'PROPN', [], V, obl)]).
compl_en(obj, V, [w(cd, the, the, 'DET', [], cn, det), w(cn, nail, nail, 'NOUN', [], V, obj)]).
compl_en(agent, V, [w(cb, by, by, 'ADP', [], ch, case), w(ch, 'Herod', 'Herod', 'PROPN', [], V, 'obl:agent')]).
adv_avant_en(oui, V, [w(ad, slowly, slowly, 'ADV', [], V, advmod)]).
adv_avant_en(non, _, []).
adv_apres_en(oui, V, [w(ad2, quickly, quickly, 'ADV', [], V, advmod)]).
adv_apres_en(non, _, []).
principale_en(M, [w(mj, 'Joseph', 'Joseph', 'PROPN', [], M, nsubj), w(M, lowers, lower, 'VERB', ['VerbForm'='Fin', 'Tense'='Pres'], 0, root),
                  w(md, the, the, 'DET', [], mb, det), w(mb, body, body, 'NOUN', [], M, obj)]).

% phrase_en(+Forme, +Verbe, +Sujet, +Compl, +AdvAvant, +AdvApres, -Phrase, -Principale) : le mot verbal est `v` ; Principale vaut
% `m` quand la phrase a une principale non marquée
phrase_en(Forme, verbe(Lem, P3, Pa, Ing), Sujet, Compl0, Av, Ap, Ph, Princ) :-
    (   memberchk(Forme, [pass_has, pass_having]) -> Compl = agent ; Compl = Compl0 ),
    compl_en(Compl, v, Cl), adv_avant_en(Av, v, A1), adv_apres_en(Ap, v, A2),
    (   sub_atom(Forme, 0, _, _, after_) -> Racine = m, Princ = m ; Racine = 0, Princ = aucune ),
    (   Forme == pres -> sujet_en(Sujet, v, nsubj, S), V = w(v, P3, Lem, 'VERB', ['VerbForm'='Fin', 'Tense'='Pres'], Racine, root), Pre = []
    ;   Forme == prog -> sujet_en(Sujet, v, nsubj, S), Pre = [w(au, is, be, 'AUX', ['VerbForm'='Fin', 'Tense'='Pres'], v, aux)],
        V = w(v, Ing, Lem, 'VERB', ['VerbForm'='Part', 'Tense'='Pres'], Racine, root)
    ;   Forme == has -> sujet_en(Sujet, v, nsubj, S), Pre = [w(au, has, have, 'AUX', ['VerbForm'='Fin', 'Tense'='Pres'], v, aux)],
        V = w(v, Pa, Lem, 'VERB', ['VerbForm'='Part', 'Tense'='Past'], Racine, root)
    ;   Forme == had -> sujet_en(Sujet, v, nsubj, S), Pre = [w(au, had, have, 'AUX', ['VerbForm'='Fin', 'Tense'='Past'], v, aux)],
        V = w(v, Pa, Lem, 'VERB', ['VerbForm'='Part', 'Tense'='Past'], Racine, root)
    ;   Forme == having -> sujet_en(Sujet, v, nsubj, S), Pre = [w(au, having, have, 'AUX', ['VerbForm'='Ger'], v, aux)],
        V = w(v, Pa, Lem, 'VERB', ['VerbForm'='Part', 'Tense'='Past'], Racine, root)
    ;   Forme == pass_has -> sujet_en(Sujet, v, 'nsubj:pass', S),
        Pre = [w(au, has, have, 'AUX', ['VerbForm'='Fin', 'Tense'='Pres'], v, aux), w(be, been, be, 'AUX', ['VerbForm'='Part'], v, 'aux:pass')],
        V = w(v, Pa, Lem, 'VERB', ['VerbForm'='Part', 'Tense'='Past', 'Voice'='Pass'], Racine, root)
    ;   Forme == pass_having -> sujet_en(Sujet, v, 'nsubj:pass', S),
        Pre = [w(au, having, have, 'AUX', ['VerbForm'='Ger'], v, aux), w(be, been, be, 'AUX', ['VerbForm'='Part'], v, 'aux:pass')],
        V = w(v, Pa, Lem, 'VERB', ['VerbForm'='Part', 'Tense'='Past', 'Voice'='Pass'], Racine, root)
    ;   Forme == after_pres -> sujet_en(Sujet, v, nsubj, S), Pre = [],
        V = w(v, P3, Lem, 'VERB', ['VerbForm'='Fin', 'Tense'='Pres'], Racine, advcl)
    ;   Forme == after_has -> sujet_en(Sujet, v, nsubj, S), Pre = [w(au, has, have, 'AUX', ['VerbForm'='Fin', 'Tense'='Pres'], v, aux)],
        V = w(v, Pa, Lem, 'VERB', ['VerbForm'='Part', 'Tense'='Past'], Racine, advcl)
    ;   Forme == after_had -> sujet_en(Sujet, v, nsubj, S), Pre = [w(au, had, have, 'AUX', ['VerbForm'='Fin', 'Tense'='Past'], v, aux)],
        V = w(v, Pa, Lem, 'VERB', ['VerbForm'='Part', 'Tense'='Past'], Racine, advcl)
    ;   Forme == after_ing -> S = [], Pre = [], V = w(v, Ing, Lem, 'VERB', ['VerbForm'='Ger'], Racine, advcl)
    ;   Forme == after_having -> S = [], Pre = [w(au, having, have, 'AUX', ['VerbForm'='Ger'], v, aux)],
        V = w(v, Pa, Lem, 'VERB', ['VerbForm'='Part', 'Tense'='Past'], Racine, advcl)
    ),
    (   Princ == m
    ->  principale_en(m, Pr), Debut = [w(af, 'After', after, 'SCONJ', [], v, mark)]
    ;   Pr = [], Debut = []
    ),
    append([Debut, S, Pre, A1, [V], Cl, A2, Pr], Ph).

% --- français
sujet_fr(salome, T, R, [w(sj, 'Salomé', 'Salomé', 'PROPN', [], T, R)]).
sujet_fr(dame, T, R, [w(dt, 'La', le, 'DET', [], sj, det), w(sj, dame, dame, 'NOUN', [], T, R)]).
compl_fr(obl, V, [w(cb, devant, devant, 'ADP', [], ch, case), w(ch, 'Hérode', 'Hérode', 'PROPN', [], V, obl)]).
compl_fr(obj, V, [w(cd, la, le, 'DET', [], cn, det), w(cn, bague, bague, 'NOUN', [], V, obj)]).
compl_fr(agent, V, [w(cb, par, par, 'ADP', [], ch, case), w(ch, 'Hérode', 'Hérode', 'PROPN', [], V, 'obl:agent')]).
adv_avant_fr(oui, V, [w(ad, lentement, lentement, 'ADV', [], V, advmod)]).
adv_avant_fr(non, _, []).
adv_apres_fr(oui, V, [w(ad2, rapidement, rapidement, 'ADV', [], V, advmod)]).
adv_apres_fr(non, _, []).
principale_fr(M, [w(fd, la, le, 'DET', [], ff, det), w(ff, foule, foule, 'NOUN', [], M, nsubj),
                  w(M, applaudit, applaudir, 'VERB', ['VerbForm'='Fin', 'Tense'='Pres'], 0, root)]).

% AuxRel : aux ou aux:tense
phrase_fr(Forme, verbe(Lem, P3, Pp), Sujet, Compl0, Av, Ap, AuxRel, Ph, Princ) :-
    (   Forme == pass -> Compl = agent ; Compl = Compl0 ),
    compl_fr(Compl, v, Cl), adv_avant_fr(Av, v, A1), adv_apres_fr(Ap, v, A2),
    (   sub_atom(Forme, 0, _, _, apres_) -> Racine = r, Princ = r ; Racine = 0, Princ = aucune ),
    Part = ['VerbForm'='Part', 'Tense'='Past'],
    (   Forme == pres -> sujet_fr(Sujet, v, nsubj, S), Pre = [], V = w(v, P3, Lem, 'VERB', ['VerbForm'='Fin', 'Tense'='Pres'], Racine, root)
    ;   Forme == a_pp -> sujet_fr(Sujet, v, nsubj, S), Pre = [w(au, a, avoir, 'AUX', ['VerbForm'='Fin', 'Tense'='Pres'], v, AuxRel)],
        V = w(v, Pp, Lem, 'VERB', Part, Racine, root)
    ;   Forme == avait -> sujet_fr(Sujet, v, nsubj, S), Pre = [w(au, avait, avoir, 'AUX', ['VerbForm'='Fin', 'Tense'='Imp'], v, AuxRel)],
        V = w(v, Pp, Lem, 'VERB', Part, Racine, root)
    ;   Forme == eut -> sujet_fr(Sujet, v, nsubj, S), Pre = [w(au, eut, avoir, 'AUX', ['VerbForm'='Fin', 'Tense'='Past'], v, AuxRel)],
        V = w(v, Pp, Lem, 'VERB', Part, Racine, root)
    ;   Forme == ayant -> sujet_fr(Sujet, v, nsubj, S), Pre = [w(au, ayant, avoir, 'AUX', ['VerbForm'='Part', 'Tense'='Pres'], v, AuxRel)],
        V = w(v, Pp, Lem, 'VERB', Part, Racine, root)
    ;   Forme == est_pp -> sujet_fr(Sujet, v, nsubj, S), Pre = [w(au, est, être, 'AUX', ['VerbForm'='Fin', 'Tense'='Pres'], v, AuxRel)],
        V = w(v, Pp, Lem, 'VERB', Part, Racine, root)
    ;   Forme == pass -> sujet_fr(Sujet, v, 'nsubj:pass', S),
        Pre = [w(au, a, avoir, 'AUX', ['VerbForm'='Fin', 'Tense'='Pres'], v, AuxRel), w(be, été, être, 'AUX', ['VerbForm'='Part'], v, 'aux:pass')],
        V = w(v, Pp, Lem, 'VERB', ['VerbForm'='Part', 'Tense'='Past', 'Voice'='Pass'], Racine, root)
    ;   Forme == apres_avoir -> S = [], Pre = [w(au, avoir, avoir, 'AUX', ['VerbForm'='Inf'], v, AuxRel)],
        V = w(v, Pp, Lem, 'VERB', Part, Racine, advcl)
    ;   Forme == apres_pres -> sujet_fr(Sujet, v, nsubj, S), Pre = [],
        V = w(v, P3, Lem, 'VERB', ['VerbForm'='Fin', 'Tense'='Pres'], Racine, advcl)
    ;   Forme == apres_a -> sujet_fr(Sujet, v, nsubj, S), Pre = [w(au, a, avoir, 'AUX', ['VerbForm'='Fin', 'Tense'='Pres'], v, AuxRel)],
        V = w(v, Pp, Lem, 'VERB', Part, Racine, advcl)
    ;   Forme == apres_avait -> sujet_fr(Sujet, v, nsubj, S), Pre = [w(au, avait, avoir, 'AUX', ['VerbForm'='Fin', 'Tense'='Imp'], v, AuxRel)],
        V = w(v, Pp, Lem, 'VERB', Part, Racine, advcl)
    ),
    (   Princ == r
    ->  principale_fr(r, Pr),
        (   memberchk(Forme, [apres_avoir]) -> Debut = [w(ap, 'Après', après, 'ADP', [], v, mark)]
        ;   Debut = [w(ap, 'Après', après, 'ADP', [], v, mark), w(qu, que, que, 'SCONJ', [], ap, fixed)]
        )
    ;   Pr = [], Debut = []
    ),
    append([Debut, S, Pre, A1, [V], Cl, A2, Pr], Ph).

% un cas tiré : cas(Langue, Forme, Marquee, Phrase, Princ, Genre, Refonte)
cas_aleatoire(cas(L, Forme, Marquee, [Ph], Princ, Genre, Refonte, AdvAv, AdvAp, Compl)) :-
    random_member(L, [en, fr]),
    random_member(AdvAv, [oui, non]), random_member(AdvAp, [oui, non]), random_member(Compl, [obl, obj]),
    random_member(Genre, [description, cartel, notice, savant]), random_member(Refonte, [non, '1']),
    (   L == en
    ->  findall(F-M, forme_en(F, M), Fs), random_member(Forme-Marquee, Fs),
        random_member(Vb, [verbe(dance, dances, danced, dancing), verbe(kiss, kisses, kissed, kissing),
                           verbe(hold, holds, held, holding), verbe(carry, carries, carried, carrying)]),
        random_member(Sujet, [salome, femme]),
        phrase_en(Forme, Vb, Sujet, Compl, AdvAv, AdvAp, Ph, Princ)
    ;   findall(F-M, forme_fr(F, M), Fs), random_member(Forme-Marquee, Fs),
        (   Forme == est_pp -> Vb = verbe(arriver, arrive, arrivé)
        ;   random_member(Vb, [verbe(danser, danse, dansé), verbe(embrasser, embrasse, embrassé),
                               verbe(regarder, regarde, regardé), verbe(remettre, remet, remis)])
        ),
        random_member(Sujet, [salome, dame]), random_member(AuxRel, [aux, 'aux:tense']),
        phrase_fr(Forme, Vb, Sujet, Compl, AdvAv, AdvAp, AuxRel, Ph, Princ)
    ).

verifier_cas(Idx, cas(L, Forme, Marquee, Ph, Princ, Genre, Refonte, AdvAv, AdvAp, Compl), Pbs) :-
    catch(( avec_refonte(Refonte, lire(Genre, L, Ph, Fs, Pos)),
            evt(Fs, Pos, v, V),
            findall(P,
                    (   Marquee == oui, \+ marque_sans_portee(Fs, V), P = non_marque(modalite(V))
                    ;   Marquee == oui, ( Genre == description ; Refonte == non ), \+ marque(Fs, V), P = portee_alteree(V)
                    ;   Marquee == non, \+ memberchk(modalite(V, affirme), Fs), P = marque_a_tort
                    ;   \+ memberchk(polarite(V, pos), Fs), P = polarite_non_pos
                    ;   memberchk(polarite(_, neg), Fs), P = assertion_neg
                    ;   Princ \== aucune, evt(Fs, Pos, Princ, Vm), \+ memberchk(modalite(Vm, affirme), Fs), P = principale_marquee
                    ;   \+ un_seul_de_chaque(Fs), P = qualificatif_pas_unique
                    ;   assertions:valider(Fs, E), E \== [], P = invalide(E)
                    ),
                    Pbs0),
            Pbs1 = Pbs0
          ),
          Err, Pbs1 = [exception(Err)]),
    (   Pbs1 == [] -> Pbs = []
    ;   Pbs = [cas(Idx, L, Forme, Genre, Refonte, AdvAv, AdvAp, Compl)-Pbs1]
    ).

proprietes_cas(Decalage) :-
    graine_ant(S0), S is S0 + Decalage, nombre_cas_ant(N),
    format(user_error, "anteriorite proprietes : graine ~w (OEDIPAMAAS_GRAINE_ANTERIORITE), décalage ~w, ~w cas~n", [S0, Decalage, N]),
    set_random(seed(S)),
    findall(C, ( between(1, N, _), once(cas_aleatoire(C)) ), Cas),
    findall(Pb, ( nth1(I, Cas, C), verifier_cas(I, C, Pbs), member(Pb, Pbs) ), Tous),
    signaler(anteriorite_proprietes, Tous), Tous == [],
    % le générateur éprouve chaque langue et les deux issues
    forall(member(Lg, [en, fr]),
           ( findall(x, member(cas(Lg, _, oui, _, _, _, _, _, _, _), Cas), M1), M1 \== [],
             findall(x, member(cas(Lg, _, non, _, _, _, _, _, _, _), Cas), M2), M2 \== [] )).

:- begin_tests(anteriorite_proprietes, [setup(env_propre)]).

test(marques_exactement_selon_la_construction_graine_fixe) :- proprietes_cas(0).
test(marques_exactement_selon_la_construction_seconde_graine) :- proprietes_cas(104729).
% chaque forme de la grammaire est tirée au moins une fois sur un jeu suffisant (le générateur n'est pas vide de sens)
test(le_generateur_couvre_toutes_les_formes) :-
    graine_ant(S0), set_random(seed(S0)),
    findall(L-F, ( between(1, 600, _), once(cas_aleatoire(cas(L, F, _, _, _, _, _, _, _, _))) ), LFs0), sort(LFs0, LFs),
    forall(( forme_en(F, _) ), assertion(memberchk(en-F, LFs))),
    forall(( forme_fr(F, _) ), assertion(memberchk(fr-F, LFs))).
% idempotence : deux lectures du même cas sont identiques
test(deux_lectures_identiques) :-
    graine_ant(S0), S is S0 + 15485863, set_random(seed(S)), nombre_cas_ant(N), N1 is max(10, N // 4),
    findall(C, ( between(1, N1, _), once(cas_aleatoire(C)) ), Cas),
    forall(member(cas(L, _, _, Ph, _, Genre, Refonte, _, _, _), Cas),
           ( avec_refonte(Refonte, lire(Genre, L, Ph, F1, _)), avec_refonte(Refonte, lire(Genre, L, Ph, F2, _)),
             assertion(F1 == F2) )).

:- end_tests(anteriorite_proprietes).
