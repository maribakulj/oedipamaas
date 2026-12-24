/*  P3 (F-33 c) : analyses en dépendances écrites à la main et générateur, communs aux tests
    test_p3_preposition.pl et test_p3_invariants.pl.

    Spécification : /home/user/donnees/etudes/p3_preposition_2412/SPEC_P3.md v0.1, § 2 (règle) et § 3 (invariants) ;
    docs/REGISTRE_DECISIONS.md, F-33 (les 14 prépositions rangées sous le rôle « lieu ») ; docs/ASSERTIONS.md.
    Aucun attendu ne vient d'une sortie du code.

    Un mot : w(Id, Forme, Lemme, Cat, Traits, Tete, Rel) ; Id unique dans le texte, Tete l'Id d'un autre mot ou 0.
    Un cas : cas(Id, Langue, Phrases, Attendus) ; Attendus : att(IdPredicat, Sorte, Prep, IdComplement), Sorte =
    evenement (le premier argument de la relation est l'événement du prédicat) ou referent(IdRef) (le prédicat
    n'ouvre aucun événement, participe épithète ou adjectif prédicatif : le premier argument est le référent dont
    il est prédiqué). Attendus = [] : aucune relation nouvelle.

    Les prépositions rangées (SPEC § 2 ; F-33 : « 14 prépositions sous le seul rôle lieu ») sont recopiées ici pour
    que le test n'emprunte pas la liste au code testé ; un test vérifie qu'elle n'a pas changé (SPEC § 2 : « aucune
    liste nouvelle de prépositions n'est ajoutée »).  */
:- module(p3_analyses, [ construire/4, cas/4, rangee_lieu/2, rangee_instrument/2, rangee_agent/2,
                         generer/2, graine/1, nombre_de_cas/1 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(yall)).

% --- construction ----------------------------------------------------------------------------------------------------

% construire(+Phrases, -Texte, -PhrasesMot, -Positions) : positions dans le texte formé des formes séparées par une
% espace ; Positions : d(Id, Debut, Fin)
construire(Specs, Texte, Phrases, Pos) :-
    findall(Fo, ( member(P, Specs), member(w(_, Fo, _, _, _, _, _), P) ), Fos),
    atomic_list_concat(Fos, ' ', TexteA), atom_string(TexteA, Texte),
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

% --- les prépositions rangées (F-33) ---------------------------------------------------------------------------------

rangee_lieu(fr, P) :- member(P, [dans, sur, devant, derrière, sous, près]).
rangee_lieu(en, P) :- member(P, [in, on, before, behind, under, near, at, beside]).
rangee_instrument(fr, avec).
rangee_instrument(en, with).
rangee_agent(fr, par).
rangee_agent(en, by).

% --- des morceaux ----------------------------------------------------------------------------------------------------

trait_fin(['VerbForm'='Fin', 'Tense'='Pres']).
trait_pp(['VerbForm'='Part', 'Tense'='Past']).
trait_pass(['VerbForm'='Part', 'Tense'='Past', 'Voice'='Pass']).
trait_ger(['VerbForm'='Ger', 'Tense'='Pres']).

det(en, Id, H, w(Id, the, the, 'DET', ['Definite'='Def'], H, det)).
det(fr, Id, H, w(Id, le, le, 'DET', ['Definite'='Def'], H, det)).
np(La, Id, Nom, H, Rel, [D, w(Id, Nom, Nom, 'NOUN', [], H, Rel)]) :- det(La, d(Id), Id, D).
propre(Id, Nom, H, Rel, w(Id, Nom, Nom, 'PROPN', [], H, Rel)).
prep(Id, Forme, Lemme, H, w(Id, Forme, Lemme, 'ADP', [], H, case)).
fixe(Id, Forme, Lemme, Cat, H, w(Id, Forme, Lemme, Cat, [], H, fixed)).

% =================================================================================================================
% Les cas écrits à la main
% =================================================================================================================

% --- positifs (SPEC § 1 et § 2) ---
cas(en_to_passif, en,                                                      % « the Mandylion is brought to Edessa » (11D3112)
    [[ D, w(m, 'Mandylion', 'Mandylion', 'PROPN', [], v, 'nsubj:pass'), w(a, is, be, 'AUX', Tf, v, 'aux:pass'),
       w(v, brought, bring, 'VERB', Tp, 0, root), C, E ]],
    [att(v, evenement, to, e)]) :-
    det(en, d, m, D), trait_fin(Tf), trait_pass(Tp), prep(c, to, to, e, C), propre(e, 'Edessa', v, obl, E).
cas(fr_a_propre, fr,                                                       % « Dieu parle à Cyrus » (71R111), obl:arg
    [[ S, w(v, parle, parler, 'VERB', Tf, 0, root), C, Y ]],
    [att(v, evenement, 'à', y)]) :-
    propre(s, 'Dieu', v, nsubj, S), trait_fin(Tf), prep(c, 'à', 'à', y, C), propre(y, 'Cyrus', v, 'obl:arg', Y).
cas(en_to_actif, en,                                                       % « God speaks to Cyrus »
    [[ S, w(v, speaks, speak, 'VERB', Tf, 0, root), C, Y ]],
    [att(v, evenement, to, y)]) :-
    propre(s, 'God', v, nsubj, S), trait_fin(Tf), prep(c, to, to, y, C), propre(y, 'Cyrus', v, obl, Y).
cas(en_from, en,
    [[ D1, A, w(v, descends, descend, 'VERB', Tf, 0, root), C, H ]],
    [att(v, evenement, from, h)]) :-
    det(en, d1, a, D1), A = w(a, angel, angel, 'NOUN', [], v, nsubj), trait_fin(Tf),
    prep(c, from, from, h, C), H = w(h, heaven, heaven, 'NOUN', [], v, obl).
cas(fr_vers, fr,
    [[ S, w(v, marche, marcher, 'VERB', Tf, 0, root), C, Y ]],
    [att(v, evenement, vers, y)]) :-
    propre(s, 'Moïse', v, nsubj, S), trait_fin(Tf), prep(c, vers, vers, y, C), propre(y, 'Canaan', v, obl, Y).
cas(en_apotres, en,                                                        % « Christ gives fish and bread to the apostles » (73E375)
    [[ S, w(v, gives, give, 'VERB', Tf, 0, root), w(f, fish, fish, 'NOUN', [], v, obj),
       w(cc, and, and, 'CCONJ', [], b, cc), w(b, bread, bread, 'NOUN', [], f, conj), C, D, P ]],
    [att(v, evenement, to, p)]) :-
    propre(s, 'Christ', v, nsubj, S), trait_fin(Tf), prep(c, to, to, p, C), det(en, d, p, D),
    P = w(p, apostles, apostle, 'NOUN', [], v, obl).
cas(en_deux_obliques, en,
    [[ S, w(v, speaks, speak, 'VERB', Tf, 0, root), C1, Y, C2, D, N ]],
    [att(v, evenement, to, y), att(v, evenement, from, n)]) :-
    propre(s, 'God', v, nsubj, S), trait_fin(Tf), prep(c1, to, to, y, C1), propre(y, 'Cyrus', v, obl, Y),
    prep(c2, from, from, n, C2), det(en, d, n, D), N = w(n, cloud, cloud, 'NOUN', [], v, obl).
cas(en_relatif, en,                                                        % « the city to which the Mandylion is brought »
    [[ D, City, C, W, D2, M, A, V ]],
    [att(v, evenement, to, city)]) :-
    det(en, d, city, D), City = w(city, city, city, 'NOUN', [], 0, root), prep(c, to, to, w, C),
    W = w(w, which, which, 'PRON', ['PronType'='Rel'], v, obl), det(en, d2, m, D2),
    M = w(m, 'Mandylion', 'Mandylion', 'PROPN', [], v, 'nsubj:pass'), trait_fin(Tf), trait_pass(Tp),
    A = w(a, is, be, 'AUX', Tf, v, 'aux:pass'), V = w(v, brought, bring, 'VERB', Tp, city, 'acl:relcl').
cas(en_by_actif, en,                                                       % « by » hors passif : rangé sous aucun rôle
    [[ D1, F, w(v, stands, stand, 'VERB', Tf, 0, root), C, D2, K ]],
    [att(v, evenement, by, k)]) :-
    det(en, d1, f, D1), F = w(f, woman, woman, 'NOUN', [], v, nsubj), trait_fin(Tf), prep(c, by, by, k, C),
    det(en, d2, k, D2), K = w(k, cross, cross, 'NOUN', [], v, obl).
cas(en_preposition_inconnue, en,                                           % aucune liste nouvelle : toute préposition
    [[ D1, K, w(v, walks, walk, 'VERB', Tf, 0, root), C, D2, R ]],
    [att(v, evenement, zorg, r)]) :-
    det(en, d1, k, D1), K = w(k, king, king, 'NOUN', [], v, nsubj), trait_fin(Tf), prep(c, zorg, zorg, r, C),
    det(en, d2, r, D2), R = w(r, river, river, 'NOUN', [], v, obl).
cas(en_gerondif, en,                                                       % « an angel kneeling to Mary » : participe, événement
    [[ D, A, V, C, Y ]],
    [att(v, evenement, to, y)]) :-
    det(en, d, a, D), A = w(a, angel, angel, 'NOUN', [], 0, root), trait_ger(Tg),
    V = w(v, kneeling, kneel, 'VERB', Tg, a, acl), prep(c, to, to, y, C), propre(y, 'Mary', v, obl, Y).
cas(en_participe_propriete, en,                                            % « a man bound to a tree » : participe épithète
    [[ D, M, V, C, D2, T ]],
    [att(v, referent(m), to, t)]) :-
    det(en, d, m, D), M = w(m, man, man, 'NOUN', [], 0, root), trait_pp(Tp),
    V = w(v, bound, bind, 'VERB', Tp, m, acl), prep(c, to, to, t, C), det(en, d2, t, D2),
    T = w(t, tree, tree, 'NOUN', [], v, obl).
cas(en_adjectif, en,                                                       % adjectif prédicatif
    [[ D, L, w(c0, is, be, 'AUX', Tf, v, cop), w(v, grateful, grateful, 'ADJ', [], 0, root), C, Y ]],
    [att(v, referent(l), to, y)]) :-
    det(en, d, l, D), L = w(l, lion, lion, 'NOUN', [], v, nsubj), trait_fin(Tf), prep(c, to, to, y, C),
    propre(y, 'Jerome', v, obl, Y).
cas(fr_adjectif, fr,
    [[ D, L, w(c0, est, 'être', 'AUX', Tf, v, cop), w(v, 'fidèle', 'fidèle', 'ADJ', [], 0, root), C, Y ]],
    [att(v, referent(l), 'à', y)]) :-
    det(fr, d, l, D), L = w(l, lion, lion, 'NOUN', [], v, nsubj), trait_fin(Tf), prep(c, 'à', 'à', y, C),
    propre(y, 'Jérôme', v, obl, Y).

% --- prépositions composées (SPEC § 2 : lemmes joints par « _ », dans l'ordre) ---
cas(en_out_of, en,
    [[ D1, O, w(v, comes, come, 'VERB', Tf, 0, root), C1, C2, D2, A ]],
    [att(v, evenement, out_of, a)]) :-
    det(en, d1, o, D1), O = w(o, dove, dove, 'NOUN', [], v, nsubj), trait_fin(Tf), prep(c1, out, out, a, C1),
    fixe(c2, of, of, 'ADP', c1, C2), det(en, d2, a, D2), A = w(a, ark, ark, 'NOUN', [], v, obl).
cas(en_out_of_en_tete, en,                                                 % forme « Out », lemme « out » : les lemmes
    [[ C1, C2, D2, A, w(v, comes, come, 'VERB', Tf, 0, root), D1, O ]],
    [att(v, evenement, out_of, a)]) :-
    prep(c1, 'Out', out, a, C1), fixe(c2, of, of, 'ADP', c1, C2), det(en, d2, a, D2),
    A = w(a, ark, ark, 'NOUN', [], v, obl), trait_fin(Tf), det(en, d1, o, D1), O = w(o, dove, dove, 'NOUN', [], v, nsubj).
cas(fr_a_travers, fr,
    [[ S, w(v, marche, marcher, 'VERB', Tf, 0, root), C1, C2, D, M ]],
    [att(v, evenement, 'à_travers', m)]) :-
    propre(s, 'Moïse', v, nsubj, S), trait_fin(Tf), prep(c1, 'à', 'à', m, C1),
    fixe(c2, travers, travers, 'NOUN', c1, C2), det(fr, d, m, D), M = w(m, mer, mer, 'NOUN', [], v, obl).
cas(fr_a_partir_de, fr,                                                    % trois lemmes, dans l'ordre
    [[ D1, L, w(v, descend, descendre, 'VERB', Tf, 0, root), C1, C2, C3, D, M ]],
    [att(v, evenement, 'à_partir_de', m)]) :-
    det(fr, d1, l, D1), L = w(l, ange, ange, 'NOUN', [], v, nsubj), trait_fin(Tf), prep(c1, 'à', 'à', m, C1),
    fixe(c2, partir, partir, 'VERB', c1, C2), fixe(c3, de, de, 'ADP', c1, C3),
    det(fr, d, m, D), M = w(m, ciel, ciel, 'NOUN', [], v, obl).

% --- négatifs : aucune relation nouvelle (SPEC § 2 : prépositions rangées, obl:agent, nmod) ---
cas(en_by_passif, en,
    [[ G, w(a, is, be, 'AUX', Tf, v, 'aux:pass'), w(v, slain, slay, 'VERB', Tp, 0, root), C, D ]], []) :-
    propre(g, 'Goliath', v, 'nsubj:pass', G), trait_fin(Tf), trait_pass(Tp), prep(c, by, by, d, C),
    propre(d, 'David', v, obl, D).
cas(fr_par_passif, fr,
    [[ G, w(a, est, 'être', 'AUX', Tf, v, 'aux:pass'), w(v, 'tué', tuer, 'VERB', Tp, 0, root), C, D ]], []) :-
    propre(g, 'Goliath', v, 'nsubj:pass', G), trait_fin(Tf), trait_pass(Tp), prep(c, par, par, d, C),
    propre(d, 'David', v, obl, D).
cas(en_obl_agent, en,
    [[ D0, S, w(a, is, be, 'AUX', Tf, v, 'aux:pass'), w(v, surrounded, surround, 'VERB', Tp, 0, root), C, N ]], []) :-
    det(en, d0, s, D0), S = w(s, saint, saint, 'NOUN', [], v, 'nsubj:pass'), trait_fin(Tf), trait_pass(Tp),
    prep(c, by, by, n, C), N = w(n, soldiers, soldier, 'NOUN', [], v, 'obl:agent').
cas(fr_obl_agent_de, fr,                                                   % « entouré de soldats » : obl:agent, préposition « de »
    [[ D0, S, w(a, est, 'être', 'AUX', Tf, v, 'aux:pass'), w(v, 'entouré', entourer, 'VERB', Tp, 0, root), C, N ]], []) :-
    det(fr, d0, s, D0), S = w(s, saint, saint, 'NOUN', [], v, 'nsubj:pass'), trait_fin(Tf), trait_pass(Tp),
    prep(c, de, de, n, C), N = w(n, soldats, soldat, 'NOUN', [], v, 'obl:agent').
cas(en_participe_agent, en,
    [[ D0, S, V, C, D2, N ]], []) :-
    det(en, d0, s, D0), S = w(s, saint, saint, 'NOUN', [], 0, root), trait_pass(Tp),
    V = w(v, slain, slay, 'VERB', Tp, s, acl), prep(c, by, by, n, C), det(en, d2, n, D2),
    N = w(n, soldier, soldier, 'NOUN', [], v, obl).
cas(en_instrument, en,
    [[ S, w(v, strikes, strike, 'VERB', Tf, 0, root), D0, O, C, D2, N ]], []) :-
    propre(s, 'Christ', v, nsubj, S), trait_fin(Tf), det(en, d0, o, D0), O = w(o, devil, devil, 'NOUN', [], v, obj),
    prep(c, with, with, n, C), det(en, d2, n, D2), N = w(n, staff, staff, 'NOUN', [], v, obl).
cas(en_lieu, en,
    [[ S, w(v, sits, sit, 'VERB', Tf, 0, root), C, D, N ]], []) :-
    propre(s, 'Christ', v, nsubj, S), trait_fin(Tf), prep(c, in, in, n, C), det(en, d, n, D),
    N = w(n, temple, temple, 'NOUN', [], v, obl).
cas(en_sans_case, en,                                                      % « obl » sans préposition : rien à nommer
    [[ S, w(v, stood, stand, 'VERB', ['VerbForm'='Fin', 'Tense'='Past'], 0, root), D, N ]], []) :-
    propre(s, 'Christ', v, nsubj, S), det(en, d, n, D), N = w(n, night, night, 'NOUN', [], v, 'obl:tmod').
cas(en_pronom, en,                                                         % complément sans référent : rien
    [[ S, w(v, speaks, speak, 'VERB', Tf, 0, root), C, P ]], []) :-
    propre(s, 'Christ', v, nsubj, S), trait_fin(Tf), prep(c, to, to, p, C),
    P = w(p, him, he, 'PRON', ['PronType'='Prs'], v, obl).
cas(en_nom_predicatif, en,                                                 % prédicat nominal : hors de l'énumération du § 2
    [[ D, M, w(c0, is, be, 'AUX', Tf, v, cop), D2, V, C, Y ]], []) :-
    det(en, d, m, D), M = w(m, man, man, 'NOUN', [], v, nsubj), trait_fin(Tf), det(en, d2, v, D2),
    V = w(v, servant, servant, 'NOUN', [], 0, root), prep(c, to, to, y, C), propre(y, 'Cyrus', v, obl, Y).

% --- phrases où l'image est nommée (ancrage) : la relation ne doit rien changer à la portée des autres assertions (§ 3) ---
cas(anc_montre_gerondif, en,                                               % « the painting shows a king walking to a city »
    [[ D0, P, W, D, K, V, C, D2, Y ]],
    [att(v, evenement, to, y)]) :-
    det(en, d0, p, D0), P = w(p, painting, painting, 'NOUN', [], s, nsubj), trait_fin(Tf), trait_ger(Tg),
    W = w(s, shows, show, 'VERB', Tf, 0, root), det(en, d, k, D), K = w(k, king, king, 'NOUN', [], s, obj),
    V = w(v, walking, walk, 'VERB', Tg, k, acl), prep(c, to, to, y, C), det(en, d2, y, D2),
    Y = w(y, city, city, 'NOUN', [], v, obl).
cas(anc_portrait_relative, en,                                             % « portrait of a king who goes to a city »
    [[ P, O, D, K, Q, V, C, D2, Y ]],
    [att(v, evenement, to, y)]) :-
    P = w(p, portrait, portrait, 'NOUN', [], 0, root), prep(o, of, of, nm, O), det(en, d, nm, D),
    K = w(nm, king, king, 'NOUN', [], p, nmod), Q = w(q, who, who, 'PRON', ['PronType'='Rel'], v, nsubj),
    trait_fin(Tf), V = w(v, goes, go, 'VERB', Tf, nm, 'acl:relcl'), prep(c, to, to, y, C), det(en, d2, y, D2),
    Y = w(y, city, city, 'NOUN', [], v, obl).
cas(anc_representer_fr, fr,                                                % « le tableau représente un roi qui marche vers une ville »
    [[ D0, P, W, D, K, Q, V, C, D2, Y ]],
    [att(v, evenement, vers, y)]) :-
    det(fr, d0, p, D0), P = w(p, tableau, tableau, 'NOUN', [], s, nsubj), trait_fin(Tf),
    W = w(s, 'représente', 'représenter', 'VERB', Tf, 0, root), det(fr, d, k, D), K = w(k, roi, roi, 'NOUN', [], s, obj),
    Q = w(q, qui, qui, 'PRON', ['PronType'='Rel'], v, nsubj), V = w(v, marche, marcher, 'VERB', Tf, k, 'acl:relcl'),
    prep(c, vers, vers, y, C), det(fr, d2, y, D2), Y = w(y, ville, ville, 'NOUN', [], v, obl).
cas(anc_premier_plan, en,                                                  % « in the foreground an angel speaks to a king »
    [[ I, D, F, D1, A, V, C, D2, Y ]],
    [att(v, evenement, to, y)]) :-
    prep(i, in, in, f, I), det(en, d, f, D), F = w(f, foreground, foreground, 'NOUN', [], v, obl),
    det(en, d1, a, D1), A = w(a, angel, angel, 'NOUN', [], v, nsubj), trait_fin(Tf),
    V = w(v, speaks, speak, 'VERB', Tf, 0, root), prep(c, to, to, y, C), det(en, d2, y, D2),
    Y = w(y, king, king, 'NOUN', [], v, obl).
cas(anc_montre_deux_phrases, en,                                           % deux phrases, la seconde non rattachée
    [[ D0, P, W, D, K ], [ D1, F, V, C, D2, Y ]],
    [att(v, evenement, to, y)]) :-
    det(en, d0, p, D0), P = w(p, painting, painting, 'NOUN', [], s, nsubj), trait_fin(Tf),
    W = w(s, shows, show, 'VERB', Tf, 0, root), det(en, d, k, D), K = w(k, king, king, 'NOUN', [], s, obj),
    det(en, d1, f, D1), F = w(f, woman, woman, 'NOUN', [], v, nsubj), V = w(v, travels, travel, 'VERB', Tf, 0, root),
    prep(c, to, to, y, C), det(en, d2, y, D2), Y = w(y, city, city, 'NOUN', [], v, obl).
cas(anc_biographie, en,                                                    % « the painter travelled to Paris »
    [[ D, P, V, C, Y ]],
    [att(v, evenement, to, y)]) :-
    det(en, d, p, D), P = w(p, painter, painter, 'NOUN', [], v, nsubj),
    V = w(v, travelled, travel, 'VERB', ['VerbForm'='Fin', 'Tense'='Past'], 0, root),
    prep(c, to, to, y, C), propre(y, 'Paris', v, obl, Y).

cas(anc_montre_participe, en,                                              % « the painting shows a man bound to a tree »
    [[ D0, P, W, D, M, V, C, D2, T ]],
    [att(v, referent(m), to, t)]) :-
    det(en, d0, p, D0), P = w(p, painting, painting, 'NOUN', [], s, nsubj), trait_fin(Tf), trait_pp(Tp),
    W = w(s, shows, show, 'VERB', Tf, 0, root), det(en, d, m, D), M = w(m, man, man, 'NOUN', [], s, obj),
    V = w(v, bound, bind, 'VERB', Tp, m, acl), prep(c, to, to, t, C), det(en, d2, t, D2),
    T = w(t, tree, tree, 'NOUN', [], v, obl).

% =================================================================================================================
% Le générateur
% =================================================================================================================

graine(G) :- ( getenv('OEDIPAMAAS_GRAINE_P3', A), atom_number(A, G), integer(G) -> true ; G = 20261224 ).
nombre_de_cas(N) :- ( getenv('OEDIPAMAAS_CAS_P3', A), atom_number(A, N), integer(N), N > 0 -> true ; N = 200 ).

% generer(+Graine, -Cas) : Cas = liste de cas/4 (Id = g(I)) ; la même graine donne les mêmes cas
generer(Graine, Cas) :-
    nombre_de_cas(N),
    set_random(seed(Graine)),
    numlist(1, N, Is),
    maplist([I, C]>>once(generer_cas(I, C)), Is, Cas).

generer_cas(I, cas(g(I), La, [Mots], Att)) :-
    random_member(La, [en, fr]),
    random_member(Type, [actif, passif, adjectif, participe_propriete, gerondif, modal, nie]),
    random_between(0, 3, NC),
    sujet(La, Type, Sujet, MotsSujet),
    predicat(La, Type, Sujet, MotsPredicat),
    ( NC =:= 0 -> Ks = [] ; numlist(1, NC, Ks) ),
    complements(La, Type, Ks, MotsC, Att),
    ( maybe(0.25) -> nmod(La, Sujet, MotsNmod) ; MotsNmod = [] ),
    append([MotsSujet, MotsNmod, MotsPredicat, MotsC], Mots).

nom_commun(en, [king, angel, city, river, mountain, tree, cloud, temple, sword, ark, woman, gate, tower, lamb]).
nom_commun(fr, [roi, ange, ville, fleuve, montagne, arbre, nuage, temple, 'épée', arche, femme, porte, tour, agneau]).
un_nom(La, N) :- nom_commun(La, L), random_member(N, L).

% le sujet : « s » ; pour les participes il est la racine
sujet(La, Type, s, [D, W]) :-
    un_nom(La, N), det(La, ds, s, D),
    (   memberchk(Type, [participe_propriete, gerondif]) -> H = 0, Rel = root
    ;   Type == passif -> H = p, Rel = 'nsubj:pass'
    ;   H = p, Rel = nsubj
    ),
    W = w(s, N, N, 'NOUN', [], H, Rel).

nmod(La, s, [C, D, W]) :-
    un_nom(La, N), ( La == en -> P = of ; P = de ), prep(cn, P, P, nm, C), det(La, dnm, nm, D),
    W = w(nm, N, N, 'NOUN', [], s, nmod).

verbes(en, [walk, go, bring, turn, lead, speak]).
verbes(fr, [marcher, aller, porter, tourner, mener, parler]).
adjectifs(en, [grateful, loyal, kind, hostile]).
adjectifs(fr, ['fidèle', cher, hostile]).
un_verbe(La, V) :- verbes(La, L), random_member(V, L).

predicat(La, actif, _, [w(p, V, V, 'VERB', T, 0, root)|O]) :- un_verbe(La, V), trait_fin(T), objet(La, O).
predicat(La, modal, _, [w(aux, M, M, 'AUX', T, p, aux), w(p, V, V, 'VERB', ['VerbForm'='Inf'], 0, root)|O]) :-
    ( La == en -> M = may ; M = pouvoir ), trait_fin(T), un_verbe(La, V), objet(La, O).
predicat(La, nie, _, [w(adv, A, A, 'ADV', [], p, advmod), w(p, V, V, 'VERB', T, 0, root)|O]) :-
    ( La == en -> A = not ; A = pas ), un_verbe(La, V), trait_fin(T), objet(La, O).
predicat(La, passif, _, [w(aux, A, AL, 'AUX', Tf, p, 'aux:pass'), w(p, V, V, 'VERB', Tp, 0, root)]) :-
    ( La == en -> A = is, AL = be ; A = est, AL = 'être' ), un_verbe(La, V), trait_fin(Tf), trait_pass(Tp).
predicat(La, adjectif, _, [w(cop, C, CL, 'AUX', Tf, p, cop), w(p, Adj, Adj, 'ADJ', [], 0, root)]) :-
    ( La == en -> C = is, CL = be ; C = est, CL = 'être' ), trait_fin(Tf), adjectifs(La, As), random_member(Adj, As).
predicat(La, participe_propriete, s, [w(p, V, V, 'VERB', Tp, s, acl)]) :- un_verbe(La, V), trait_pp(Tp).
predicat(La, gerondif, s, [w(p, V, V, 'VERB', Tg, s, acl)]) :- un_verbe(La, V), trait_ger(Tg).

objet(La, O) :-
    (   maybe(0.3) -> un_nom(La, N), det(La, dobj, obj, D), O = [D, w(obj, N, N, 'NOUN', [], p, obj)] ; O = [] ).

% les prépositions rangées sous aucun rôle (simples, inconnue comprise, et composées)
non_rangee(en, P) :- member(P, [to, from, into, toward, of, for, over, through, upon, among, zorg]).
non_rangee(fr, P) :- member(P, ['à', de, vers, pour, contre, envers, parmi, jusque, zorg]).
composee(en, [out-out-'ADP', of-of-'ADP'], out_of).
composee(en, [up-up-'ADP', to-to-'ADP'], up_to).
composee(fr, ['à'-'à'-'ADP', travers-travers-'NOUN'], 'à_travers').
composee(fr, ['à'-'à'-'ADP', partir-partir-'VERB', de-de-'ADP'], 'à_partir_de').

sortes(Type, Sortes) :-
    Base = [rangee_lieu, rangee_instrument, non_rangee, non_rangee, non_rangee, composee, nu],
    (   Type == passif -> Sortes = [rangee_agent, obl_agent|Base]
    ;   memberchk(Type, [actif, modal, nie]) -> Sortes = [by_actif|Base]
    ;   Sortes = Base                        % adjectif et participe : ni « by » ni obl:agent (ils ouvriraient un événement)
    ).

complements(_, _, [], [], []).
complements(La, Type, [K|Ks], Mots, Att) :-
    sortes(Type, Sortes), random_member(Sorte, Sortes),
    complement(La, Sorte, K, Mc, Prep),
    ( Prep == aucune -> Att = Att1 ; attendu(Type, Prep, c(K), A), Att = [A|Att1] ),
    append(Mc, Mots1, Mots),
    complements(La, Type, Ks, Mots1, Att1).

attendu(Type, Prep, C, att(p, Sorte, Prep, C)) :-
    ( memberchk(Type, [adjectif, participe_propriete]) -> Sorte = referent(s) ; Sorte = evenement ).

complement(La, Sorte, K, Mots, Attendue) :-
    un_nom(La, N),
    ( Sorte == obl_agent -> Rel = 'obl:agent' ; Sorte == non_rangee, La == fr -> random_member(Rel, [obl, 'obl:arg', 'obl:mod']) ; Rel = obl ),
    det(La, dc(K), c(K), D), W = w(c(K), N, N, 'NOUN', [], p, Rel),
    preposition(La, Sorte, K, Cas, Attendue),
    append(Cas, [D, W], Mots).

preposition(La, rangee_lieu, K, [C], aucune) :- findall(P, rangee_lieu(La, P), Ps), random_member(P, Ps), prep(cc(K), P, P, c(K), C).
preposition(La, rangee_instrument, K, [C], aucune) :- rangee_instrument(La, P), prep(cc(K), P, P, c(K), C).
preposition(La, rangee_agent, K, [C], aucune) :- rangee_agent(La, P), prep(cc(K), P, P, c(K), C).
preposition(La, obl_agent, K, [C], aucune) :- ( La == en -> P = by ; P = de ), prep(cc(K), P, P, c(K), C).
preposition(La, by_actif, K, [C], P) :- rangee_agent(La, P), prep(cc(K), P, P, c(K), C).
preposition(La, non_rangee, K, [C], P) :- findall(P0, non_rangee(La, P0), Ps), random_member(P, Ps), prep(cc(K), P, P, c(K), C).
preposition(La, composee, K, [C|Fs], Joint) :-
    findall(Ms-J, composee(La, Ms, J), Cs), random_member([F1-L1-_|Reste]-Joint, Cs),
    prep(cc(K), F1, L1, c(K), C),
    findall(W, ( nth1(I, Reste, F-L-Cat), fixe(cf(K, I), F, L, Cat, cc(K), W) ), Fs).
preposition(_, nu, _, [], aucune).
