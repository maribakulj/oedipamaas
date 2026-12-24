:- encoding(utf8).
/*  Les cadres verbaux de WordNet 3.0 et de VerbNet 3.3, lus comme des connaissances avec leur provenance
    (docs/CADRES_VERBAUX.md). Version « cadres_0_3 » (0.2 : prépositions lues en liste ou en classe, NP après un mot lexical noté apres_lex ; 0.3 :
    appartenance d'un lemme à une classe en fait séparé, clé de lemme commune). Besoin : docs/PRINCIPES_INTERPRETATION.md (PR 109), § 3.3, § 4.1, § 6.

    CE MODULE NE LIT AUCUN FICHIER : il reçoit des textes et des éléments XML déjà lus, et rend des termes. Les lectures et
    l'écriture sont dans outils/k/importer_cadres_verbaux.pl.

    1. LE SCHÉMA D'UN CADRE DE WORDNET (schema_du_cadre/3). WordNet donne 35 phrases-types (dict/verb.Framestext), par exemple
       « Somebody ----s something to somebody ». On ne les recopie pas à la main : une petite grammaire générale les lit.
         Sujet : `somebody`, `something`, `it` (« It is ----ing », « It ----s that CLAUSE ») ou `partie_du_corps(somebody)`
                 (« Somebody's (body part) ----s ») ;
         Complements, dans l'ordre : objet(Sorte) (« somebody », « something »), pp(Prep, Sorte) (« to somebody »),
                 pp(quelconque) (« PP »), attribut(Cats) (« Adjective », « Adjective/Noun »), infinitive(Marque)
                 (« INFINITIVE », « to INFINITIVE », « whether INFINITIVE »), completive(that) (« that CLAUSE »),
                 gerondif (« VERB-ing »), et « into V-ing something » : pp(into, gerondif(objet(something))).
         Le progressif (« is ----ing ») est noté aspect(progressif) dans les compléments : c'est une contrainte du cadre, non un
         argument. Un mot que la grammaire ne connaît pas est une erreur : aucun cadre n'est lu à moitié.
    2. LA LIAISON D'UN CADRE DE VERBNET (liaison_du_cadre/2). La syntaxe d'un cadre (NP value=Rôle, VERB, PREP value=…, LEX,
       ADJ, ADV) devient une liste de fonctions f(Fonction, role(Role, RestrictionsSyntaxiques)) : le premier NP avant le verbe est le sujet ; les NP après le verbe, sans
       préposition devant, sont objet puis objet2 ; un NP précédé d'une préposition est pp(Spec) ; un NP après un LEX est apres_lex(Mot).
    3. LES RESTRICTIONS (restrictions/2) : <SELRESTRS> en conjonction (par défaut) ou en disjonction (logic="or"), imbriquées :
       et([...]) / ou([...]) de r(Signe, Trait) ; aucune restriction : et([]).
    4. LES CORRESPONDANCES VERS WORDNET d'un membre de VerbNet (cles_wn/2) : les clés de sens (« admire%2:37:00 »), une clé
       préfixée de « ? » est une correspondance que VerbNet marque incertaine.
    5. LA CLÉ D'UN LEMME (cle_lemme/2) : la seule normalisation qui sert à comparer un lemme de VerbNet et un lemme de WordNet :
       minuscules, « _ » et espaces confondus, espaces réduits (« Engage_in », « engage  in » → 'engage in').  */
:- module(cadres_verbaux, [ version_cadres/1, schema_du_cadre/3, liaison_du_cadre/2, restrictions/2, cles_wn/2, cle_lemme/2 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).

version_cadres(cadres_0_3).

% --- 1. le schéma d'un cadre de WordNet ---------------------------------------------------------------------------------------
%!  schema_du_cadre(+Texte, -Sujet, -Complements)
schema_du_cadre(Texte, Sujet, Comps) :-
    must_be(atom, Texte),
    split_string(Texte, " ", " ", Ms0), exclude(==(""), Ms0, Ms1), maplist([S, A]>>atom_string(A, S), Ms1, Ms),
    (   phrase(cadre(Sujet, Comps), Ms) -> true
    ;   domain_error(cadre_wordnet_lisible, Texte)
    ).

cadre(partie_du_corps(somebody), Cs) --> ['Somebody\'s', '(body', 'part)'], verbe(Cs0), complements(Cs1), { append(Cs0, Cs1, Cs) }.
cadre(S, Cs) --> sujet(S), verbe(Cs0), complements(Cs1), { append(Cs0, Cs1, Cs) }.

sujet(somebody) --> ['Somebody'].
sujet(something) --> ['Something'].
sujet(it) --> ['It'].

verbe([]) --> ['----s'].
verbe([aspect(progressif)]) --> [is, '----ing'].

complements([]) --> [].
complements([C|Cs]) --> complement(C), complements(Cs).

complement(pp(into, gerondif(objet(O)))) --> [into, 'V-ing'], sorte(O).
complement(infinitive(to)) --> [to, 'INFINITIVE'].
complement(infinitive(whether)) --> [whether, 'INFINITIVE'].
complement(pp(P, O)) --> [P], { preposition(P) }, sorte(O).
complement(objet(O)) --> sorte(O).
complement(pp(quelconque)) --> ['PP'].
complement(attribut([adjectif, nom])) --> ['Adjective/Noun'].
complement(attribut([adjectif])) --> ['Adjective'].
complement(infinitive(nue)) --> ['INFINITIVE'].
complement(completive(that)) --> [that, 'CLAUSE'].
complement(gerondif) --> ['VERB-ing'].

sorte(somebody) --> [somebody].
sorte(something) --> [something].

preposition(P) :- memberchk(P, [to, on, from, with, of]).

% --- 2. la liaison d'un cadre de VerbNet ------------------------------------------------------------------------------------
%!  liaison_du_cadre(+ElementsSyntaxe, -Liaison)
%   ElementsSyntaxe : les éléments de <SYNTAX>, dans l'ordre, sous la forme element(Nom, Attributs, Contenu) de library(sgml).
%   Liaison : liste de f(Fonction, role(Role, RestrictionsSyntaxiques)), Fonction parmi sujet, objet, objet2, pp(Spec) (Spec :
%   prepositions/3), apres_lex(Mot) (un NP après un mot lexical de VerbNet, qui n'est pas forcément une préposition : « be », « 's »),
%   np_avant ; et verbe, prep(Spec), lex(Mot), adj, adv, dans l'ordre. RestrictionsSyntaxiques : et([r(+, that_comp)]) etc.
liaison_du_cadre(Els0, Liaison) :-
    include([element(N, _, _)]>>( \+ memberchk(N, ['SYNRESTRS', 'SELRESTRS']) ), Els0, Els),   % restrictions syntaxiques : non lues
    lier(Els, avant, aucun_objet, Liaison).

lier([], _, _, []).
lier([element('VERB', _, _)|R], _, Obj, [verbe|L]) :- !, lier(R, apres, Obj, L).
lier([element('PREP', A, C), element('NP', B, BC)|R], Pos, Obj, [f(pp(P), Role)|L]) :- !,
    prepositions(A, C, P), role_np(B, BC, Role), lier(R, Pos, Obj, L).
lier([element('LEX', A, _), element('NP', B, BC)|R], Pos, Obj, [f(apres_lex(P), Role)|L]) :- Pos == apres, memberchk(value=P, A), !,
    role_np(B, BC, Role), lier(R, Pos, Obj, L).
lier([element('NP', B, BC)|R], avant, Obj, [f(sujet, Role)|L]) :- !, role_np(B, BC, Role), lier(R, avant_verbe, Obj, L).
lier([element('NP', B, BC)|R], avant_verbe, Obj, [f(np_avant, Role)|L]) :- !, role_np(B, BC, Role), lier(R, avant_verbe, Obj, L).
lier([element('NP', B, BC)|R], apres, aucun_objet, [f(objet, Role)|L]) :- !, role_np(B, BC, Role), lier(R, apres, un_objet, L).
lier([element('NP', B, BC)|R], apres, _, [f(objet2, Role)|L]) :- !, role_np(B, BC, Role), lier(R, apres, deux_objets, L).
lier([element('PREP', A, C)|R], Pos, Obj, [prep(P)|L]) :- !, prepositions(A, C, P), lier(R, Pos, Obj, L).
lier([element('LEX', A, _)|R], Pos, Obj, [lex(V)|L]) :- !, ( memberchk(value=V, A) -> true ; V = '' ), lier(R, Pos, Obj, L).
lier([element('ADJ', _, _)|R], Pos, Obj, [adj|L]) :- !, lier(R, Pos, Obj, L).
lier([element('ADV', _, _)|R], Pos, Obj, [adv|L]) :- !, lier(R, Pos, Obj, L).
lier([element(N, _, _)|_], _, _, _) :- domain_error(element_de_syntaxe_verbnet, N).

%!  prepositions(+Attributs, +Contenu, -Spec)
%   La préposition d'un <PREP> : preps(Ps), la liste des prépositions permises (value="to towards", "about | of" : les mots
%   séparés par des espaces ou « | » ; « out_of » devient 'out of' ; « ?to » devient optionnelle(to), la marque d'incertitude de
%   VerbNet) ; classe(Restrictions) pour un <PREP> sans valeur mais avec des <SELRESTRS> (+loc, +src, +path : la classe sémantique
%   de la préposition) ; quelconque sans valeur ni restriction.
prepositions(A, C, Spec) :-
    (   memberchk(value=V, A), V \== ''
    ->  split_string(V, " |", " |", Ss0), exclude(==(""), Ss0, Ss), Ss \== [],
        maplist(une_preposition, Ss, Ps), Spec = preps(Ps)
    ;   memberchk(element('SELRESTRS', SA, SC), C)
    ->  restrictions(element('SELRESTRS', SA, SC), Rs), Spec = classe(Rs)
    ;   Spec = quelconque
    ).
une_preposition(S, P) :-
    (   sub_string(S, 0, 1, _, "?") -> sub_string(S, 1, _, 0, S1), P = optionnelle(P1) ; S1 = S, P = P1 ),
    split_string(S1, "_", "", Ms), atomic_list_concat(Ms, ' ', P1).

role_np(A, C, role(Role, Syn)) :-
    ( memberchk(value=R0, A) -> Role = R0 ; Role = sans_role ),
    ( memberchk(element('SYNRESTRS', SA, SC), C) -> restrictions_syn(element('SYNRESTRS', SA, SC), Syn) ; Syn = et([]) ).

% les restrictions syntaxiques d'un NP (« +that_comp », « +sc_ing » : le NP est une proposition), même forme que les sémantiques
restrictions_syn(element('SYNRESTRS', A, C), R) :-
    include([element(_, _, _)]>>true, C, Els),
    maplist(restriction_syn, Els, Rs),
    ( memberchk(logic=or, A) -> R = ou(Rs) ; R = et(Rs) ).
restriction_syn(element('SYNRESTR', A, _), r(S, T)) :- !, memberchk('Value'=S, A), memberchk(type=T, A).
restriction_syn(E, R) :- E = element('SYNRESTRS', _, _), restrictions_syn(E, R).

% --- 3. les restrictions -----------------------------------------------------------------------------------------------------
%!  restrictions(+ElementSELRESTRS, -Restrictions)
restrictions(element('SELRESTRS', A, C), R) :- !,
    include([element(_, _, _)]>>true, C, Els),
    maplist(restriction, Els, Rs),
    ( memberchk(logic=or, A) -> R = ou(Rs) ; R = et(Rs) ).
restrictions(E, _) :- domain_error(selrestrs, E).

restriction(element('SELRESTR', A, _), r(S, T)) :- !, memberchk('Value'=S, A), memberchk(type=T, A).
restriction(E, R) :- E = element('SELRESTRS', _, _), restrictions(E, R).

% --- 4. les correspondances vers WordNet ---------------------------------------------------------------------------------------
%!  cles_wn(+AttributWn, -Cles)  Cles : liste de cle(CleComplete, certaine | incertaine)
cles_wn(Attr, Cles) :-
    split_string(Attr, " ", " ", Ss0), exclude(==(""), Ss0, Ss),
    maplist(cle_wn, Ss, Cles).
cle_wn(S, cle(K, Etat)) :-
    (   sub_string(S, 0, 1, _, "?") -> sub_string(S, 1, _, 0, S1), Etat = incertaine ; S1 = S, Etat = certaine ),
    atom_string(K0, S1), atom_concat(K0, '::', K).

% --- 5. la clé d'un lemme ------------------------------------------------------------------------------------------------------
%!  cle_lemme(+Lemme, -Cle)  Lemme : atome ou chaîne, de VerbNet ou de WordNet. Cle : atome.
cle_lemme(L, Cle) :-
    downcase_atom(L, L1),
    split_string(L1, "_ ", "_ ", Ps0), exclude(==(""), Ps0, Ps),
    atomic_list_concat(Ps, ' ', Cle).

