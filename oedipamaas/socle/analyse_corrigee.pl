/*  La correction de l'analyse d'un libellé ou d'une définition avant sa lecture (requetes_iconclass.pl) : deux défauts
    connus de l'analyseur syntaxique (Stanza, par la frontière CoNLL-U), corrigés ici, en Prolog, sur l'analyse déjà lue
    (mot/9, conllu.pl) : l'analyseur ne change pas. Seul l'anglais est corrigé (voir en fin d'en-tête pour le français).

    corriger_analyse(+Langue, +Phrases0, -Phrases)

    F1 -- un gérondif étiqueté nom (étude de la compilation des définitions, ceae221, § 2.3, type A1). Dans un libellé de
    style titre (« hermit reading in the wilderness », « Salome dancing before Herod »), l'analyseur lit « reading » comme
    un NOM, tête d'un composé dont « hermit » est le modificateur ; la requête dit alors type(reading) au lieu d'un
    événement de lire. La correction donne l'analyse que l'analyseur donne à la même phrase quand il la lit bien (« an
    aged hermit kneeling » : kneeling VERB, acl du nom) : le gérondif devient un VERBE, son lemme verbal celui de
    WordNet, relié en acl au nom qui était son modificateur ; ce nom prend la place du gérondif dans l'arbre (sa tête
    et sa relation), avec les déterminants et adjectifs qui précédaient ; les compléments en nmod du gérondif deviennent
    des obl. Le reste est lu par le lecteur, sans règle de plus : le participant et son rôle sont ceux que le lecteur
    donne à un participe présent épithète.

    Le domaine est étroit : en cas de doute, rien n'est changé. La règle s'applique seulement si TOUTES ces conditions
    tiennent (aucune ne se relâche) :
      1. le mot est étiqueté NOUN, écrit en -ing, et a UN SEUL lemme verbal par le procédé de WordNet (morphologie.pl,
         morphy(7) : les listes d'exceptions d'abord, puis les règles -ing -> e, -ing) ; « painting » n'est pas écarté
         par là, c'est la condition 2 qui s'en charge ; « wedding » (aucun verbe) est écarté ici ; « hoping » (hop, hope)
         aussi : deux lemmes ;
      2. le mot n'a dans WordNet aucun sens de nom concret (artéfact, objet, substance, nourriture, plante, animal,
         personne, corps, groupe), et WordNet n'en lexicalise pas le pluriel (« droppings ») : « painting », « building »,
         « drawing », « carving », « clothing » sont des noms ;
      3. il a pour dépendant un nom en compound qui le précède immédiatement (le dernier mot avant lui est de ce
         sous-arbre), et ce nom est un agent possible : un nom propre que WordNet ne réduit pas à un lieu ou à une date
         (« Friday evening », « Rome burning » sont écartés), ou un nom commun dont le PREMIER sens dans WordNet est une
         personne (hermit, centaur, dragon, knight) ; un animal n'est pas retenu (« bird hunting », « cattle driving » :
         l'animal est le complément) ; avec plusieurs modificateurs en compound (« St John the Evangelist standing »),
         tous sont des noms propres ;
      4. le composé « nom + mot » (écrit avec espace, soudé ou à trait d'union) n'est pas un nom de WordNet (« bird
         watching ») ;
      5. le mot n'est pas lui-même modificateur d'un composé (« wedding feast » : le mot est dépendant, non tête) ;
      6. le mot n'a pas de préposition (case) avant le groupe nominal : « St. Francis of Assisi preaching » (le nom en compound
         est le terme de « of » ; le sujet de « preaching » est Francis, non Assisi) et « priest with a tonsure standing ».

    La trace : le mot réécrit porte le trait « Reecrit=gerondif » ; requetes_iconclass.pl en fait une raison de la
    compilation (gerondif_reecrit/2), qui garde la définition partielle : une réécriture n'est pas une lecture littérale.

    S2 -- le lemme d'un verbe qui n'est pas un lemme verbal (étude, § 4, S2 : « spinn », « worshipp », « flogge »,
    « enthron », « slain », « cloth »). Un mot VERB dont le lemme n'est pas un verbe de WordNet reçoit le lemme verbal
    que WordNet donne à sa forme (exceptions : spinning -> spin, slain -> slay ; règles : enthroned -> enthrone), à la
    seule condition qu'il n'y en ait qu'un ; sinon le lemme n'est pas touché (on ne l'invente pas). Une forme qui n'est ni en
    -ing ni en -ed et qui est aussi un nom concret de WordNet (« dove » : la colombe, étiquetée VERB à tort ; « clothes »)
    n'est pas touchée : l'étiquette est douteuse. Le mot garde le
    lemme d'origine dans le trait « LemmeOrigine » ; requetes_iconclass.pl en fait une NOTE de compilation
    (lemme_corrige/3) : la correction est déterministe, elle ne rend pas la compilation partielle.

    Le français : l'analyseur étiquette bien les participes présents en -ant (VERB : 3 625 mots des libellés ; les
    1 789 NOM en -ant sont de vrais noms : enfant, chant, occupant) ; aucun défaut analogue n'est constaté et rien n'y est
    changé. Les lemmes verbaux de WordNet ne jugent que l'anglais.

    reecritures(+Phrases, ?Debuts, -Raisons) : les traces d'une analyse corrigée (gerondif_reecrit(Forme, Lemme),
    lemme_corrige(Forme, Avant, Apres)) ; Debuts : all, ou la liste des débuts de mots (positions en caractères) à retenir.
*/
:- module(analyse_corrigee, [ corriger_analyse/3, reecritures/3, lemmes_verbaux/2, note/1 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).

% une note de compilation n'est pas une raison de statut : elle trace une correction déterministe
note(lemme_corrige(_, _, _)).

corriger_analyse(en, Ph0, Ph) :- !, maplist(phrase_corrigee, Ph0, Ph).
corriger_analyse(_, Ph, Ph).

phrase_corrigee(phrase(Ms0), phrase(Ms)) :-
    gerondifs(Ms0, Ms1),
    maplist(lemme_du_verbe, Ms1, Ms).

% --- F1 : les gérondifs étiquetés noms ---------------------------------------------------------------------------------

gerondifs(Ms0, Ms) :-
    (   member(G, Ms0), candidat(Ms0, G, Plan)
    ->  reecrire(Ms0, Plan, Ms1), gerondifs(Ms1, Ms)
    ;   Ms = Ms0
    ).

% Plan = plan(IG, V, IN, Autres, Ig0) : le gérondif d'identifiant IG, son lemme verbal V, la nouvelle tête nominale IN,
% les autres modificateurs en compound (réduits à des noms propres), le premier identifiant de la chaîne nominale
candidat(Ms, mot(IG, F, _, 'NOUN', _, HG, RG, _, _), plan(IG, V, IN, Autres, Debut)) :-
    sub_atom(F, _, 3, 0, ing),
    lemme_verbal_de_gerondif(F, V),
    \+ sens_concret(F),
    rel_de_base(RG, RGb), RGb \== compound,
    findall(C, ( member(C, Ms), C = mot(IC, _, _, _, _, IG, RC, _, _), IC < IG, rel_de_base(RC, compound) ), Cs0),
    Cs0 = [_|_],
    sort(1, @<, Cs0, [mot(IN, FN, LN, CN, _, _, _, _, _)|Cs1]),
    HG \== IN,
    IP is IG - 1, IP >= 1,
    (   member(C, Cs0), C = mot(IC, _, _, _, _, _, _, _, _), sous_arbre(Ms, IC, S), memberchk(IP, S) -> true ),
    (   Cs1 == []
    ->  Autres = [],
        agent_possible(CN, FN, LN),
        \+ compose_lexicalise(FN, LN, F)
    ;   forall(member(mot(_, _, _, CC, _, _, _, _, _), [mot(IN, FN, LN, CN, _, _, _, _, _)|Cs1]), CC == 'PROPN'),
        findall(IA, member(mot(IA, _, _, _, _, _, _, _, _), Cs1), Autres)
    ),
    findall(I, ( member(C, [mot(IN, FN, LN, CN, _, _, _, _, _)|Cs1]), C = mot(IC, _, _, _, _, _, _, _, _),
                 sous_arbre(Ms, IC, S), member(I, S) ), Is0),
    min_list(Is0, Debut),
    \+ memberchk(HG, Is0),
    \+ ( member(mot(Ic, _, _, _, _, IG, Rc, _, _), Ms), Ic < Debut, rel_de_base(Rc, case) ).

% le sous-arbre d'un mot : lui et ses descendants
sous_arbre(Ms, I, S) :- sous_arbre_([I], Ms, [I], S).
sous_arbre_([], _, S, S).
sous_arbre_([I|Is], Ms, Acc, S) :-
    findall(J, ( member(mot(J, _, _, _, _, I, _, _, _), Ms), \+ memberchk(J, Acc) ), Js),
    append(Acc, Js, Acc1), append(Is, Js, Is1),
    sous_arbre_(Is1, Ms, Acc1, S).

rel_de_base(R0, R) :- ( sub_atom(R0, B, _, _, ':') -> sub_atom(R0, 0, B, _, R) ; R = R0 ).

% un agent possible : un nom propre qui n'est pas, dans WordNet, un lieu ou une date seulement (« Friday evening », « Rome
% burning »), ou un nom commun dont le PREMIER sens est une personne. Un animal n'en est pas un : « bird hunting », « cattle
% driving » disent la chasse aux oiseaux, la conduite du bétail (l'animal y est le complément, non le sujet)
agent_possible('PROPN', F, _) :- !, \+ propre_non_agent(F).
agent_possible('NOUN', F, L) :-
    (   premier_sens_personne(L) -> true ; premier_sens_personne(F) ).
premier_sens_personne(M) :-
    downcase_atom(M, W),
    wordnet:s(S, _, W, n, 1, _), wordnet:lexfile(S, 'noun.person'), !.
% un nom propre que WordNet connaît (avec sa majuscule) et dont aucun sens n'est une personne
propre_non_agent(F) :-
    wordnet:s(_, _, F, n, _, _),
    \+ ( wordnet:s(S, _, F, n, _, _), wordnet:lexfile(S, 'noun.person') ), !.

% un composé de deux noms que WordNet lexicalise : un seul nom, non un nom et un gérondif
compose_lexicalise(FN, LN, G) :-
    member(M, [LN, FN]), downcase_atom(M, Mm), downcase_atom(G, Gm),
    member(Sep, [' ', '', '-']), atomic_list_concat([Mm, Gm], Sep, W),
    wordnet:s(_, _, W, n, _, _), !.

sens_concret(F) :-
    downcase_atom(F, W), wordnet:s(S, _, W, n, _, _), wordnet:lexfile(S, Lf),
    memberchk(Lf, ['noun.artifact', 'noun.object', 'noun.substance', 'noun.food', 'noun.plant', 'noun.animal',
                   'noun.person', 'noun.body', 'noun.group']), !.
% un nom dont WordNet lexicalise le pluriel (« droppings ») est un nom dénombrable : « bird dropping »
sens_concret(F) :- downcase_atom(F, W), atom_concat(W, s, P), wordnet:s(_, _, P, n, _, _), !.

% le lemme verbal d'un gérondif : un seul, par les exceptions de WordNet, sinon par les règles -ing
lemme_verbal_de_gerondif(F, V) :-
    downcase_atom(F, W),
    lemmes_verbaux_ing(W, Vs), Vs = [V].
lemmes_verbaux_ing(W, Vs) :-
    findall(V, wordnet:exc(v, W, V), Es),
    (   Es \== [] -> sort(Es, Vs)
    ;   findall(V, ( member(Rempl, ['', e]), atom_concat(R, ing, W), R \== '', atom_concat(R, Rempl, V), verbe(V) ), Vs0),
        sort(Vs0, Vs)
    ).
verbe(V) :- wordnet:s(_, _, V, v, _, _), !.

% réécriture : le gérondif devient un verbe, acl de la nouvelle tête nominale, qui prend sa place
reecrire(Ms0, plan(IG, V, IN, Autres, Debut), Ms) :-
    member(mot(IG, _, _, _, _, HG, RG, _, _), Ms0), !,
    maplist(reecrire_mot(IG, V, IN, Autres, Debut, HG, RG), Ms0, Ms).

reecrire_mot(IG, V, IN, _, _, _, _, mot(IG, F, _, _, _, _, _, D, Fi), mot(IG, F, V, 'VERB', ['VerbForm'='Ger', 'Reecrit'=gerondif], IN, acl, D, Fi)) :- !.
reecrire_mot(_, _, IN, _, _, HG, RG, mot(IN, F, L, C, Tr, _, _, D, Fi), mot(IN, F, L, C, Tr, HG, RG, D, Fi)) :- !.
reecrire_mot(_, _, IN, Autres, _, _, _, mot(I, F, L, C, Tr, _, _, D, Fi), mot(I, F, L, C, Tr, IN, flat, D, Fi)) :-
    memberchk(I, Autres), !.
reecrire_mot(IG, _, IN, _, Debut, _, _, mot(I, F, L, C, Tr, IG, R, D, Fi), mot(I, F, L, C, Tr, H, R1, D, Fi)) :- !,
    (   I < Debut -> H = IN, R1 = R                        % un déterminant, un adjectif qui précédaient le groupe nominal
    ;   H = IG, ( R == nmod -> R1 = obl ; R1 = R )         % le complément nominal d'un verbe est un obl
    ).
reecrire_mot(_, _, _, _, _, _, _, M, M).

% --- S2 : le lemme verbal -------------------------------------------------------------------------------------------

lemme_du_verbe(mot(I, F, L, 'VERB', Tr, H, R, D, Fi), mot(I, F, V, 'VERB', ['LemmeOrigine'=L|Tr], H, R, D, Fi)) :-
    downcase_atom(L, Lm), \+ verbe(Lm),
    lemmes_verbaux(F, [V]), V \== Lm,
    \+ nom_ambigu(F), !.
lemme_du_verbe(M, M).

% une forme qui n'est ni en -ing ni en -ed et qui est aussi un nom CONCRET de WordNet (« dove » : la colombe, ou le passé
% de dive ; « clothes ») : l'étiquette VERB est douteuse (c'est souvent le nom), le lemme n'est pas touché. « slain » (le
% nom de WordNet est un groupe : « the slain ») reste corrigé.
nom_ambigu(F) :-
    downcase_atom(F, W), \+ sub_atom(W, _, _, 0, ing), \+ sub_atom(W, _, _, 0, ed),
    wordnet:s(S, _, W, n, _, _), wordnet:lexfile(S, Lf),
    memberchk(Lf, ['noun.artifact', 'noun.object', 'noun.substance', 'noun.food', 'noun.plant', 'noun.animal',
                   'noun.person', 'noun.body']), !.

% lemmes_verbaux(+Forme, -Lemmes) : les lemmes verbaux de WordNet d'une forme (morphy(7), comme morphologie.pl) : les
% exceptions d'abord, sinon les règles ; la liste est triée ; vide si WordNet n'en donne aucun
lemmes_verbaux(Forme, Vs) :-
    downcase_atom(Forme, W),
    findall(V, wordnet:exc(v, W, V), Es),
    (   Es \== [] -> sort(Es, Vs)
    ;   findall(V, ( regle_v(Fin, Rempl), atom_concat(R, Fin, W), R \== '', atom_concat(R, Rempl, V), verbe(V) ), Vs0),
        sort(Vs0, Vs)
    ).
regle_v(s, '').   regle_v(ies, y).  regle_v(es, e).   regle_v(es, '').
regle_v(ed, e).   regle_v(ed, '').  regle_v(ing, e).  regle_v(ing, '').

% --- Les traces -------------------------------------------------------------------------------------------------------

reecritures(Ph, Debuts, Rs) :-
    findall(R, ( member(phrase(Ms), Ph), member(mot(_, F, L, _, Tr, _, _, D, _), Ms),
                 ( Debuts == all -> true ; memberchk(D, Debuts) ),
                 (   memberchk('Reecrit'=gerondif, Tr), R = gerondif_reecrit(F, L)
                 ;   memberchk('LemmeOrigine'=A, Tr), R = lemme_corrige(F, A, L) ) ), Rs0),
    sort(Rs0, Rs).
