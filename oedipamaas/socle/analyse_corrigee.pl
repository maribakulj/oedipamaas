/*  La correction de l'analyse d'un libellé ou d'une définition avant sa lecture (requetes_iconclass.pl) : deux défauts
    connus de l'analyseur syntaxique (Stanza, par la frontière CoNLL-U), corrigés ici, en Prolog, sur l'analyse déjà lue
    (mot/9, conllu.pl) : l'analyseur ne change pas. L'anglais est corrigé par F1 et S2, le français par S3 seul.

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
         sous-arbre), et ce nom est un agent possible (garde positive, C2 a) : WordNet le connaît et son PREMIER sens
         (rang 1, le plus fréquent) est une personne ou un animal. Un nom que WordNet ne connaît pas (« Gibeon »), ou dont
         un autre sens passe d'abord (« Paris » : la ville ; « Friday », « Rome »), n'est pas retenu. Un titre (« St »,
         « Saint ») est sauté : le nom propre qui le suit (son flat) est jugé. Avec plusieurs modificateurs en compound
         (« St John the Evangelist standing »), tous sont des noms propres et chacun est jugé de même ;
      4. le composé « nom + mot » (écrit avec espace, soudé ou à trait d'union) n'est pas un nom de WordNet (« bird
         watching ») ;
      5. le mot n'est pas lui-même modificateur d'un composé (« wedding feast » : le mot est dépendant, non tête) ;
      6. le mot n'a pas de préposition (case) avant le groupe nominal : « St. Francis of Assisi preaching » (le nom en compound
         est le terme de « of » ; le sujet de « preaching » est Francis, non Assisi) et « priest with a tonsure standing ».
      7. le nom ne peut pas être le PATIENT du gérondif (C2 b : « witch burning », « slave trading », « bird hunting »
         disent le brûlage des sorcières, le commerce des esclaves, la chasse aux oiseaux) : le gérondif a son propre
         dépendant (un objet, un complément prépositionnel ou adverbial : obj, iobj, obl, nmod, advmod, xcomp, ccomp), ou son
         verbe n'a aucun cadre transitif dans WordNet (wordnet:fr/3, numéros de cadre 5, 8 à 11, 14 à 21, 24, 25, 30, 31).
         La base de WordNet du moteur n'a pas les cadres verbaux : tant que wordnet:fr/3 n'y est pas, le doute reste et seul
         le dépendant propre permet de réécrire. Sinon le mot garde l'analyse d'origine et le trait NonReecrit=patient_possible.
      8. la réécriture ne perd aucune condition (C1) : cette condition-là n'est pas vérifiée ici mais par
         requetes_iconclass:analyse_corrigee/4, qui compare les contributions de la lecture avant et après (mots pleins,
         prépositions qui portaient un lien, rôles) ; une perte rend l'analyse d'origine pour la définition ENTIÈRE, avec le
         trait NonReecrit=perte(Liste) sur les gérondifs que la règle avait réécrits (sans_gerondif/4).

    La trace : le mot réécrit porte le trait « Reecrit=gerondif » ; requetes_iconclass.pl en fait une raison de la
    compilation (gerondif_reecrit/2), qui garde la définition partielle : une réécriture n'est pas une lecture littérale.
    Une abstention (7 ou 8) porte « NonReecrit=patient_possible » ou « NonReecrit=perte(Liste) » ; requetes_iconclass.pl en fait
    une NOTE (gerondif_non_reecrit/1), qui ne change pas le statut : la compilation est celle d'avant la règle.

    S2 -- le lemme d'un verbe qui n'est pas un lemme verbal (étude, § 4, S2 : « spinn », « worshipp », « flogge »,
    « enthron », « slain », « cloth »). Un mot VERB dont le lemme n'est pas un verbe de WordNet reçoit le lemme verbal
    que WordNet donne à sa forme (exceptions : spinning -> spin, slain -> slay ; règles : enthroned -> enthrone), à la
    seule condition qu'il n'y en ait qu'un ; sinon le lemme n'est pas touché (on ne l'invente pas). Une forme qui n'est ni en
    -ing ni en -ed et qui est aussi un nom concret de WordNet (« dove » : la colombe, étiquetée VERB à tort ; « clothes »)
    n'est pas touchée : l'étiquette est douteuse. Le mot garde le
    lemme d'origine dans le trait « LemmeOrigine » ; requetes_iconclass.pl en fait une NOTE de compilation
    (lemme_corrige/3) : la correction est déterministe, elle ne rend pas la compilation partielle.

    S3 -- le lemme d'un nom français au singulier coupé d'une lettre (« stratus » -> « stratu », « remords » -> « remord »).
    Le singulier d'un nom français ne se forme pas en retirant une lettre : un singulier en -s est son propre lemme. La règle
    s'applique aux mots NOUN (jamais PROPN) d'un libellé français, seulement si TOUTES ces conditions tiennent : le trait
    Number=Sing ; la forme en minuscules F finit par s, x ou z ; le lemme L (en minuscules) est F privé de sa dernière
    lettre ; F est un nom de WOLF (ressources:wolf/2, décalage de catégorie des noms : 1xxxxxxxx) ; L ne l'est pas. Le
    lemme devient F, le lemme d'origine L va dans le trait « LemmeOrigine » (la note lemme_corrige/3 de S2 ; le statut ne
    change pas). Les pluriels (« armoiries », « vêpres ») ne sont pas traités : « troupes » est dans WOLF sans « troupe »,
    la règle y perdrait des rapprochements. Sans WOLF chargé : aucune correction, aucune erreur (comme les règles
    anglaises sans WordNet).

    Le français, participes : l'analyseur étiquette bien les participes présents en -ant (VERB : 3 625 mots des libellés ;
    les 1 789 NOM en -ant sont de vrais noms : enfant, chant, occupant) ; aucun défaut analogue n'est constaté et rien n'y
    est changé. Les lemmes verbaux de WordNet ne jugent que l'anglais.

    reecritures(+Phrases, ?Debuts, -Raisons) : les traces d'une analyse corrigée (gerondif_reecrit(Forme, Lemme),
    lemme_corrige(Forme, Avant, Apres), gerondif_non_reecrit(patient_possible | perte(Liste))) ; Debuts : all, ou la liste des débuts de mots (positions en caractères) à retenir.
*/
:- module(analyse_corrigee, [ corriger_analyse/3, reecritures/3, lemmes_verbaux/2, note/1,
                              gerondifs_reecrits/1, sans_gerondif/4 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).

% une note de compilation n'est pas une raison de statut : elle trace une correction déterministe
note(lemme_corrige(_, _, _)).
% l'abstention de la règle F1 rend l'analyse d'origine : la compilation est celle d'avant la règle, la trace n'en change pas le statut
note(gerondif_non_reecrit(_)).
% une limite de la compilation séparée de la condition nécessaire (necessaire_separee.pl) : elle qualifie Nec, jamais le statut
note(limite_necessaire(_)).
% une récupération constructive du lot 1 (fidelite.pl : L11s verbe seul) : la garde levée est tracée, la
% note ne change jamais le statut et aucune sortie ne la lit (INV-NEC)
note(recuperee(_)).

corriger_analyse(en, Ph0, Ph) :- !, maplist(phrase_corrigee, Ph0, Ph).
corriger_analyse(fr, Ph0, Ph) :- !, maplist(phrase_francaise, Ph0, Ph).
corriger_analyse(_, Ph, Ph).

phrase_francaise(phrase(Ms0), phrase(Ms)) :- maplist(lemme_du_nom_fr, Ms0, Ms).

phrase_corrigee(phrase(Ms0), phrase(Ms)) :-
    gerondifs(Ms0, Ms1),
    maplist(lemme_du_verbe, Ms1, Ms).

% --- F1 : les gérondifs étiquetés noms ---------------------------------------------------------------------------------

gerondifs(Ms0, Ms) :-
    (   member(G, Ms0), \+ non_reecrit(G), candidat(Ms0, G, Plan)
    ->  (   Plan = plan(IG, V, _, _, _), patient_possible(Ms0, IG, V)
        ->  marquer(Ms0, IG, patient_possible, Ms1)
        ;   reecrire(Ms0, Plan, Ms1)
        ),
        gerondifs(Ms1, Ms)
    ;   Ms = Ms0
    ).

non_reecrit(mot(_, _, _, _, Tr, _, _, _, _)) :- memberchk('NonReecrit'=_, Tr).
marquer([], _, _, []).
marquer([mot(I, F, L, C, Tr, H, R, D, Fi)|Ms0], I, Raison, [mot(I, F, L, C, ['NonReecrit'=Raison|Tr], H, R, D, Fi)|Ms]) :- !,
    marquer(Ms0, I, Raison, Ms).
marquer([M|Ms0], I, Raison, [M|Ms]) :- marquer(Ms0, I, Raison, Ms).

% Plan = plan(IG, V, IN, Autres, Ig0) : le gérondif d'identifiant IG, son lemme verbal V, la nouvelle tête nominale IN,
% les autres modificateurs en compound (réduits à des noms propres), le premier identifiant de la chaîne nominale.
% candidat/3 dit le DOMAINE de la règle ; l'abstention qui reste (le nom pourrait être le patient du gérondif) est
% patient_possible/3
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
        agents_possibles(Ms, [mot(IN, FN, LN, CN, [], 0, compound, 0, 0)]),
        \+ compose_lexicalise(FN, LN, F)
    ;   forall(member(mot(_, _, _, CC, _, _, _, _, _), [mot(IN, FN, LN, CN, _, _, _, _, _)|Cs1]), CC == 'PROPN'),
        agents_possibles(Ms, [mot(IN, FN, LN, CN, [], 0, compound, 0, 0)|Cs1]),
        findall(IA, member(mot(IA, _, _, _, _, _, _, _, _), Cs1), Autres)
    ),
    findall(I, ( member(C, [mot(IN, FN, LN, CN, _, _, _, _, _)|Cs1]), C = mot(IC, _, _, _, _, _, _, _, _),
                 sous_arbre(Ms, IC, S), member(I, S) ), Is0),
    min_list(Is0, Debut),
    \+ memberchk(HG, Is0),
    \+ ( member(mot(Ic, _, _, _, _, IG, Rc, _, _), Ms), Ic < Debut, rel_de_base(Rc, case) ).

% les modificateurs sont des agents possibles ; un titre (« St », « Saint ») ne dit pas qui est l'agent : le nom propre qui le suit
% (son flat) le dit, et il faut qu'il y en ait un
agents_possibles(Ms, Mods) :-
    findall(N, ( member(mot(I, F, L, C, _, _, _, _, _), Mods),
                 (   C == 'PROPN', titre(F) -> member(mot(_, Ff, Lf, Cf, _, I, Rf, _, _), Ms), rel_de_base(Rf, flat), \+ titre(Ff),
                                 N = n(Cf, Ff, Lf)
                 ;   N = n(C, F, L) ) ), Ns),
    Ns = [_|_],
    forall(member(n(C, F, L), Ns), agent_possible(C, F, L)).

titre(F) :- downcase_atom(F, W), memberchk(W, ['st', 'st.', 'saint', 'saints', 'sts', 'sts.']).

% C2 (b) : le nom pourrait être le PATIENT du gérondif (« witch burning », « slave trading », « hermit killing »), sauf si
% le gérondif a son propre dépendant (un objet, un complément prépositionnel ou adverbial : « hermit reading in the
% wilderness »), ou si son verbe n'a aucun cadre transitif dans WordNet. Les cadres verbaux (wordnet:fr/3) ne sont pas
% dans la base de WordNet du moteur : sans eux, le doute reste et seul le dépendant propre permet de réécrire
patient_possible(Ms, IG, V) :-
    \+ dependant_propre(Ms, IG),
    (   cadres_connus -> cadre_transitif(V) ; true ).

cadres_connus :- current_predicate(wordnet:fr/3), wordnet:fr(_, _, _), !.

dependant_propre(Ms, IG) :-
    member(mot(_, _, _, _, _, IG, R, _, _), Ms), rel_de_base(R, Rb),
    memberchk(Rb, [obj, iobj, obl, nmod, advmod, xcomp, ccomp]), !.

% un cadre de phrase transitif de WordNet (numéros des cadres : 5 « Something ----s something Adjective/Noun »,
% 8 à 11 « Somebody ----s something/somebody », 14 à 21, 24, 25, 30, 31 : un objet direct) pour un sens du verbe
cadre_transitif(V) :-
    wordnet:s(S, W, V, v, _, _), ( wordnet:fr(S, 0, Fr) ; wordnet:fr(S, W, Fr) ),
    memberchk(Fr, [5, 8, 9, 10, 11, 14, 15, 16, 17, 18, 19, 20, 21, 24, 25, 30, 31]), !.

% le sous-arbre d'un mot : lui et ses descendants
sous_arbre(Ms, I, S) :- sous_arbre_([I], Ms, [I], S).
sous_arbre_([], _, S, S).
sous_arbre_([I|Is], Ms, Acc, S) :-
    findall(J, ( member(mot(J, _, _, _, _, I, _, _, _), Ms), \+ memberchk(J, Acc) ), Js),
    append(Acc, Js, Acc1), append(Is, Js, Is1),
    sous_arbre_(Is1, Ms, Acc1, S).

rel_de_base(R0, R) :- ( sub_atom(R0, B, _, _, ':') -> sub_atom(R0, 0, B, _, R) ; R = R0 ).

% C2 (a) : un agent possible. Le nom est connu de WordNet, l'un de ses sens est une personne ou un animal, et aucun sens d'un
% autre fichier lexicographique n'est plus fréquent que le premier d'entre eux : le PREMIER sens du nom (le rang 1 : WordNet
% range les sens par fréquence) est une personne ou un animal. Un nom que WordNet ne connaît pas (« Gibeon », « Zoar »), ou
% dont un autre sens passe d'abord (« Paris » : la ville), n'est pas retenu : dans le doute, la règle ne s'applique pas.
% La forme cherchée : pour un nom commun le lemme, sinon la forme, en minuscules ; pour un nom propre le lemme ou la forme avec
% leur majuscule, sinon en minuscules (WordNet distingue « Mark » et « mark »).
agent_possible(Cat, F, L) :-
    formes_cherchees(Cat, F, L, Ws),
    member(W, Ws), wordnet:s(_, _, W, n, _, _), !,
    premier_sens(W, Lf), memberchk(Lf, ['noun.person', 'noun.animal']).
formes_cherchees('NOUN', F, L, Ws) :- !, downcase_atom(L, Ld), downcase_atom(F, Fd), list_to_set([Ld, Fd], Ws).
formes_cherchees(_, F, L, Ws) :- downcase_atom(L, Ld), downcase_atom(F, Fd), list_to_set([L, F, Ld, Fd], Ws).
% le fichier lexicographique du sens de rang le plus bas (le plus fréquent) du nom W
premier_sens(W, Lf) :-
    findall(N-S, wordnet:s(S, _, W, n, N, _), Ps), msort(Ps, [_-S0|_]), wordnet:lexfile(S0, Lf), !.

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

% --- S3 : le lemme d'un nom français au singulier --------------------------------------------------------------------

lemme_du_nom_fr(mot(I, F, L, 'NOUN', Tr, H, R, D, Fi), mot(I, F, Fm, 'NOUN', ['LemmeOrigine'=Lm|Tr], H, R, D, Fi)) :-
    memberchk('Number'='Sing', Tr),
    downcase_atom(F, Fm), downcase_atom(L, Lm),
    atom_concat(Lm, Derniere, Fm), memberchk(Derniere, [s, x, z]),
    nom_wolf(Fm), \+ nom_wolf(Lm), !.
lemme_du_nom_fr(M, M).

% un nom de WOLF (le synset d'un nom commence par 1) ; échoue si WOLF n'est pas chargé
nom_wolf(W) :-
    current_predicate(ressources:wolf/2), ressources:wolf(S, W), S // 100000000 =:= 1, !.

% --- C1 : l'abstention d'une définition dont la réécriture perd une condition -----------------------------------------------

% la réécriture a-t-elle touché un gérondif ?
gerondifs_reecrits(Ph) :- member(phrase(Ms), Ph), member(mot(_, _, _, _, Tr, _, _, _, _), Ms), memberchk('Reecrit'=gerondif, Tr), !.

% sans_gerondif(+Phrases0, +PhrasesCorrigees, +Pertes, -Phrases) : l'analyse d'origine (S2 seul) ; les gérondifs que la règle
% avait réécrits portent la trace NonReecrit=perte(Pertes) (Pertes == none : aucune trace, c'est la référence des mesures) ;
% ceux que la règle avait écartés (patient_possible) gardent leur trace
sans_gerondif(Ph0, PhF, Pertes, Ph) :- maplist(phrase_sans(Pertes), Ph0, PhF, Ph).
phrase_sans(Pertes, phrase(Ms0), phrase(MsF), phrase(Ms)) :-
    maplist(mot_sans(Pertes, MsF), Ms0, Ms1), maplist(lemme_du_verbe, Ms1, Ms).
mot_sans(Pertes, MsF, mot(I, F, L, C, Tr, H, R, D, Fi), mot(I, F, L, C, Tr1, H, R, D, Fi)) :-
    memberchk(mot(I, _, _, _, TrF, _, _, _, _), MsF),
    (   memberchk('Reecrit'=gerondif, TrF), Pertes \== none -> Tr1 = ['NonReecrit'=perte(Pertes)|Tr]
    ;   memberchk('NonReecrit'=X, TrF) -> Tr1 = ['NonReecrit'=X|Tr]
    ;   Tr1 = Tr
    ).

% --- Les traces -------------------------------------------------------------------------------------------------------

reecritures(Ph, Debuts, Rs) :-
    findall(R, ( member(phrase(Ms), Ph), member(mot(_, F, L, _, Tr, _, _, D, _), Ms),
                 ( Debuts == all -> true ; memberchk(D, Debuts) ),
                 (   memberchk('Reecrit'=gerondif, Tr), R = gerondif_reecrit(F, L)
                 ;   memberchk('NonReecrit'=X, Tr), R = gerondif_non_reecrit(X)
                 ;   memberchk('LemmeOrigine'=A, Tr), R = lemme_corrige(F, A, L) ) ), Rs0),
    sort(Rs0, Rs).
