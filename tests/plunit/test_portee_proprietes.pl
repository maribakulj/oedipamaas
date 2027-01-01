/*  La portée, parties I et III : les propriétés, la non-régression et le lexique.
    docs/PORTEE_NEGATION_MODALITE.md 0.9, § « Mise en œuvre de I et III » (« Propriétés », « Non-régression ») et
    « Décisions de l'implémentation » ; docs/LEXIQUE_LECTURE.md 1.4, « Classes ajoutées pour la portée ».

    1. Inclusion, les deux options ensemble : les appuis d'après, regroupés par classe de coréférence, sont inclus dans
       la réunion de ceux d'avant et des ajouts attendus de I-a et de I-c, écrits ici phrase par phrase ; là où ni I-a ni
       I-c ne s'applique, l'inclusion est stricte. Elle est vérifiée au niveau de l'assertion (entité par entité), et la
       coréférence à part : c'est plus exigeant que par classe. Les réfutations et les hypothèses de doute se vérifient
       sur la sortie du noyau (test_portee_codes.pl) ; 0.8 : sur les assertions, toute assertion niée d'avant reste, à
       l'identique, titres compris (I-b et I-e ne la touchent pas, III non plus hors du partitif).
    2. Un générateur d'analyses, graine fixée 20261226 et graine variable OEDIPAMAAS_GRAINE_PORTEE (7 par défaut) ; les
       attendus sont calculés des paramètres de la phrase, d'après les règles de la spécification.
    3. Non-régression : sans les options, les assertions sont celles de main (donnees_portee/lecture_sans_option.pl,
       calculées avec le lecteur de main 4149b221).
    4. Le contenu exact des sept classes ajoutées au lexique (1.3 à 1.5).

    K minuscule (aide_portee) pour la partie III ; aucune base, aucun analyseur.  */
:- use_module(aide_portee).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(readutil)).
:- encoding(utf8).

:- prolog_load_context(directory, D),
   atomic_list_concat([D, '/../../oedipamaas/k/lecture_lexique.pl'], F),
   use_module(F, []),
   assertz(fichier_du_lexique(F)).

:- dynamic k_avant/1.
installer :- preparer_mini_k(A), assertz(k_avant(A)).
ranger :- retract(k_avant(A)), restaurer_mini_k(A).

% --- les ajouts attendus, phrase par phrase ---------------------------------------------------------------------------

% ic(Id, MotDuSujet) : I-c, le sujet d'une copule au groupe attribut nié garde ses qualificatifs (ses appuis peuvent
% apparaître)
ic(neg_fr, personnage).       ic(neg_en, figure).
ic(david_fr, personnage).     ic(david_en, figure).         ic(david2_en, figure).
ic(ni_fr, personnage).        ic(ni_en, figure).
ic(plus_fr, personnage).      ic(nolonger_en, figure).
ic(vraiment_fr, personnage).  ic(really_en, figure).
ic(reell_fr, personnage).     ic(actually_en, figure).
ic(certes_fr, personnage).    ic(certainly_en, figure).
ic(seulfin_fr, personnage).   ic(onlyfin_en, figure).
ic(mais_fr, personnage).      ic(mais_en, figure).
ic(puis_fr, personnage).      ic(puis_en, figure).
ic(second2_fr, saint).        ic(second2_en, saint).
% 0.12 : le sujet d'une proposition au groupe attribut nié (les deux sujets quand les deux propositions sont niées)
ic(coord_virg_fr, personnage).   ic(coord_et_fr, personnage).    ic(coord_mais_fr, personnage).
ic(coord_marg_fr, personnage).   ic(coord_neg2_fr, personnage).  ic(coord_neg2_fr, compagnon).
ic(coord_et2_en, figure).        ic(coord_mais_en, figure).      ic(coord_neg2_en, figure).
ic(coord_neg2_en, woman).        ic(coord_cop_fr, personnage).   ic(coord_cop_en, figure).
ic(coord_cop2_fr, personnage).   ic(virg3_en, figure).           ic(virg4_en, figure).
ic(either_en, figure).           ic(either2_en, figure).         ic(nonplus_fr, personnage).
ic(nonplus2_fr, personnage).     ic(nonplus3_fr, personnage).
ic(tempsneg_fr, personnage).     ic(tempsneg_en, figure).        ic(tempsnp_fr, personnage).
ic(tempsnp_en, figure).
% 0.13 : sujet d'un prédicat à groupe nié, partagé par les prédicats coordonnés à copule propre
ic(cp_nini_fr, personnage).      ic(cp_nini3_fr, femme).         ic(cp_nini4_fr, personnage).
ic(cp_nini_en, figure).          ic(cp_nini2_en, figure).        ic(cp_nini3_en, man).
ic(cp_mais2_fr, personnage).     ic(cp_mais2_en, man).           ic(cp_mais3_en, woman).

% ia(Id, MotDuSujet, MotsDuGroupe) : I-a, la coréférence entre le sujet et le groupe affirmé peut apparaître
ia(aff_fr, personnage, ['Georges']).          ia(aff_en, figure, ['George']).
ia(davida_fr, personnage, [roi, 'David']).    ia(davida_en, figure, ['David']).
ia(davida2_en, figure, [king, 'David']).
ia(rep_fr, personnage, ['Georges']).          ia(rep_en, figure, ['George']).
ia(rep2_en, figure, ['George']).
ia(seul_fr, personnage, ['Georges']).         ia(uniq_fr, personnage, ['Georges']).
ia(seul_en, figure, ['George']).              ia(just_en, figure, ['George']).
ia(merely_en, figure, ['George']).
ia(mais_fr, personnage, ['Michel']).          ia(mais_en, figure, ['Michael']).
% 0.12 : la seconde proposition affirmée reçoit sa propre coréférence ; témoins ; « mais est saint Michel » (conjoint
% introduit par « mais ») ; auxiliaire du temps (1.5)
ia(coord_virg_fr, compagnon, ['Michel']).     ia(coord_et_fr, femme, ['Marguerite']).
ia(coord_pt_fr, femme, ['Marguerite']).       ia(coord_mais_fr, femme, ['Marguerite']).
ia(coord_marg_fr, femme, ['Marguerite']).     ia(coord_et_en, woman, ['Margaret']).
ia(coord_et2_en, woman, ['Margaret']).        ia(coord_mais_en, woman, ['Margaret']).
ia(virg2_en, companion, ['Michael']).         ia(virg3_en, companion, ['Michael']).
ia(virg4_en, man, ['Michael']).
ia(coord_aff_fr, personnage, ['Georges']).    ia(coord_aff_fr, compagnon, ['Michel']).
ia(coord_aff_en, woman, ['Margaret']).        ia(coord_cop_fr, personnage, ['Michel']).
ia(marg_seule_fr, femme, ['Marguerite']).     ia(marg_seule_en, woman, ['Margaret']).
ia(michel_seul_fr, compagnon, ['Michel']).    ia(michel_seul_en, companion, ['Michael']).
ia(autre_aucun2_fr, personnage, ['Georges']). ia(autre_aucun2_en, figure, ['George']).
ia(temps_fr, personnage, ['Georges']).        ia(temps_en, figure, ['George']).
% 0.13 : « mais est » (le sujet de P, partagé), témoins, membre du groupe non nié ; apposition sans négation
ia(coord_cop_en, figure, ['Michael']).        ia(cp_mais2_fr, personnage, ['Antoine']).
ia(cp_mais2_en, man, ['Michael']).            ia(cp_mais3_en, woman, ['Catherine']).
ia(cp_seul_fr, personnage, ['Michel']).       ia(cp_seul_en, figure, ['Michael']).
ia(mb_pas_fr, personnage, ['Georges']).       ia(mb_jamais_fr, personnage, ['Antoine']).
ia(mb_etpas_fr, personnage, ['Georges']).     ia(mb_etpas4_fr, personnage, ['Georges']).
ia(mb_etpas5_fr, personnage, ['Michel']).     ia(mb_etpas7_fr, personnage, ['Georges']).
ia(mb_etpas8_fr, homme, ['Antoine']).         ia(mb_etpas_en, figure, ['George']).
ia(mb_etpas2_en, woman, ['Margaret']).        ia(mb_etpas3_en, man, ['Anthony']).
ia(mb_etpas5_en, figure, ['Michael']).        ia(mb_and_never_en, figure, ['George']).
ia(mb_never_en, figure, ['George']).
ia(mb_sans_fr, personnage, ['Georges', 'Michel']).
ia(mb_sans_en, figure, ['George', 'Michael']).

% en notice, la coréférence de I-a rattache le groupe à l'image : ses appuis apparaissent
ia_appuis(rep_fr, 'Georges').                 ia_appuis(rep2_en, 'George').
ia_appuis(rep2_en, figure).

mots_presents(Fs, Id, Mots, Es) :-
    findall(E, ( member(M, Mots), sur_mot(Fs, Id, M, E) ), Es0), sort(Es0, Es).

entite_de_l_appui(a(E, _), E).
entite_de_l_appui(a(_, relation(_, E)), E).

lemme_de_titre(saint). lemme_de_titre(sainte). lemme_de_titre(saindre). lemme_de_titre('Saint').
% un titre n'est jamais un ajout attendu (I-e)
appui_de_titre(a(_, propriete(P))) :- lemme_de_titre(P).
appui_de_titre(a(_, evenement(P))) :- lemme_de_titre(P).

entites_des_ajouts(Id, Fs, Es) :-
    findall(E, ( ( ic(Id, M) ; ia_appuis(Id, M) ), sur_mot(Fs, Id, M, E) ), Es0), sort(Es0, Es).

% hors_attendu(+Id, +F0, +F, -Appuis, -Corefs) : ce que F a de plus que F0 et que la spécification n'annonce pas
hors_attendu(Id, F0, F, Appuis, Corefs) :-
    appuis(F0, A0), appuis(F, A), subtract(A, A0, Nouveaux),
    entites_des_ajouts(Id, F, Es),
    exclude({Es}/[Ap]>>( \+ appui_de_titre(Ap), entite_de_l_appui(Ap, E), memberchk(E, Es) ), Nouveaux, Appuis),
    paires_coref(F0, P0), paires_coref(F, P), subtract(P, P0, Ajoutees),
    exclude({Id, F0, F}/[X-Y]>>( lies(F0, X, Y) ; attendue(Id, F, X, Y) ), Ajoutees, Corefs).
attendue(Id, F, X, Y) :-
    ia(Id, Su, Gr), entites_du_mot(F, Id, Su, Ss), mots_presents(F, Id, Gr, Gs),
    ( memberchk(X, Ss), memberchk(Y, Gs) ; memberchk(Y, Ss), memberchk(X, Gs) ).

% les assertions niées, repérées par leur contenu (les identifiants des propriétés et des relations peuvent bouger)
nies(Fs, L) :-
    findall(n(C, Q), ( contenu(Fs, A, C), qualif(Fs, A, Q), Q = q(neg, _, _) ), L0), sort(L0, L).
contenu(Fs, E, entite(E, T)) :- member(entite(E, T, _), Fs).
contenu(Fs, A, nom(E, N)) :- member(nom(A, E, N, _), Fs).
contenu(Fs, A, propriete(E, P)) :- member(propriete(A, E, P, _), Fs).
contenu(Fs, V, evenement(V, P)) :- member(evenement(V, P, _), Fs).
contenu(Fs, A, relation(E1, R, E2)) :- member(relation(A, E1, R, E2, _), Fs).

:- begin_tests(portee_inclusion, [setup(installer), cleanup(ranger)]).

test(appuis_inclus, [forall(cas_de_portee(Id, _, _, _))]) :-
    lire(sans, Id, F0), lire(deux, Id, F),
    hors_attendu(Id, F0, F, Appuis, Corefs),
    assertion(Id-Appuis-Corefs == Id-[]-[]).

% 0.8 : les assertions niées d'avant restent, avec leurs qualificatifs (ce qui porte les réfutations) ; seule exception,
% le sujet du partitif nié corrigé (« de », et « d' » depuis 0.12)
test(assertions_niees_incluses, [forall(( cas_de_portee(Id, _, _, _), \+ memberchk(Id, [partitif_fr, partd_fr, partd2_fr]) ))]) :-
    lire(sans, Id, F0), lire(deux, Id, F),
    nies(F0, N0), nies(F, N), subtract(N0, N, Perdues),
    assertion(Id-Perdues == Id-[]).
% la propriété n'est pas vide : des titres niés comptent parmi ces assertions
test(des_titres_nies_sans_option) :-
    findall(Id, ( cas_de_portee(Id, _, _, _), lire(sans, Id, F0), nies(F0, N0),
                  ( memberchk(n(propriete(_, P), _), N0) ; memberchk(n(evenement(_, P), _), N0) ), lemme_de_titre(P) ), Ids),
    assertion(Ids \== []).

% témoin que la propriété n'est pas vide : avec les deux options, quelque chose change bien sur les phrases visées
test(les_options_agissent, [forall(member(Id, [neg_fr, neg_en, this_en, autre_en, nodepfr, mais_fr, rep_fr]))]) :-
    lire(sans, Id, F0), lire(deux, Id, F), assertion(F \== F0).

:- end_tests(portee_inclusion).

% =====================================================================================================================
% Le générateur
% =====================================================================================================================

% --- partie I : l'attribut d'une copule -------------------------------------------------------------------------------
% i(Langue, Forme, Negation, Adverbe, Preposition, Correction, PlaceAdverbe, PlacePreposition)
%   Place : naturelle (l'adverbe sur le jeton qui porte la négation, la préposition sur P), ou autre (sur l'autre jeton
%   du groupe). 0.7 : exclusions et conditions de I-a se lisent sur tout le groupe, les attendus n'en dépendent pas
%   Forme : copule (nsubj, cop sur la tête du groupe), passif (français : saint en VERB, aux:pass, Georges en xcomp),
%           objet (anglais : Saint en ADJ, George en obj), epithete (Georges est la racine ; nsubj, cop et la négation
%           sont sur « saint », son amod : 0.6, les marques de l'attribut se cherchent sur tout le groupe) ; quatre formes
%           observées chez UDPipe

tirer(_, i(La, Forme, Neg, Adv, Prep, Corr, PlA, PlP)) :-
    random_member(La, [fr, en]),
    ( La == fr -> random_member(Forme, [copule, passif, epithete]) ; random_member(Forme, [copule, objet, epithete]) ),
    negations(La, Ns), random_member(Neg, [aucune, aucune|Ns]),
    adverbes(La, As),
    random_member(Adv, [aucun, aucun, aucun|As]),
    % une préposition seule (sans adverbe) sur la forme à copule : « n'est pas avec saint Georges »
    ( random(P), P < 0.2, memberchk(Forme, [copule, epithete]), Neg \== nolonger, Adv == aucun
    -> preposition(La, Prep) ; Prep = aucune ),
    ( Neg \== aucune, Prep == aucune, random(Q), Q < 0.3 -> Corr = oui ; Corr = non ),
    random_member(PlA, [naturelle, autre]), random_member(PlP, [naturelle, autre]).

negations(fr, [pas, pas, plus, jamais]).
negations(en, [not, not, never, nolonger]).
adverbes(fr, [vraiment, certainement, seulement, uniquement, 'derrière', devant, 'près', loin]).
adverbes(en, [really, certainly, only, just, merely, behind, beside, near, far]).
preposition(fr, avec).
preposition(en, with).

focalisation(A) :- memberchk(A, [seulement, uniquement, only, just, merely]).
lieu(A) :- memberchk(A, ['derrière', devant, 'près', loin, behind, beside, near, far]).

% les attendus, d'après la spécification
attribut(i(_, _, _, Adv, Prep, _, _, _)) :- Prep == aucune, \+ lieu(Adv).
nie(i(_, _, Neg, Adv, _, _, _, _)) :- Neg \== aucune, \+ focalisation(Adv).
ia_attendu(C) :- C = i(_, _, _, Adv, _, Corr, _, _), attribut(C), \+ nie(C), ( Adv == aucun ; focalisation(Adv) ), Corr == non.

% la phrase et ses mots ; L : le préfixe « sujet copule », N : la négation, A : l'adverbe
phrase_i(i(La, Forme, Neg, Adv, Prep, Corr, PlA, PlP), Texte, Ws) :-
    ( La == fr -> Dem = 'Ce', Nom = personnage, Titre = saint, Qui = 'Georges', Etre = est, LE = 'être', Autre = 'Michel'
    ; Dem = 'This', Nom = figure, Titre = 'Saint', Qui = 'George', Etre = is, LE = be, Autre = 'Michael' ),
    negation_mots(La, Neg, Avant, Apres),
    ( Adv == aucun -> MAdv = [] ; MAdv = [adv(Adv)] ),
    % « certainement / certainly » précède la négation, les autres adverbes la suivent
    ( memberchk(Adv, [certainement, certainly]) -> Milieu0 = MAdv, Milieu1 = [] ; Milieu0 = [], Milieu1 = MAdv ),
    ( Prep == aucune -> MPrep = [] ; MPrep = [prep(Prep)] ),
    append([[det(Dem), sujet(Nom)], Avant, [etre(Etre, LE)], Milieu0, Apres, Milieu1, MPrep, [titre(Titre), qui(Qui)]],
           Base),
    ( Corr == oui
    ->  ( La == fr -> Mais = mais ; Mais = but ),
        append(Base, [mais(Mais), titre2(Titre), autre(Autre)], Ms0)
    ;   Ms0 = Base ),
    append(Ms0, [point], Ms),
    position(titre(_), Ms, IT0), position(qui(_), Ms, IQ), position(sujet(_), Ms, IS),
    % IT : le jeton qui porte le sujet, la copule, la négation et les adverbes (« saint » dans toutes les formes) ;
    % IP : la tête du groupe (la racine), « saint » ou, en forme épithète, le nom propre
    IT = IT0, ( Forme == epithete -> IP = IQ ; IP = IT0 ),
    maplist(mot_de(La, Forme, Ms, IT-IP, IS), Ms, Ws0),
    % l'autre jeton du groupe : le nom propre (« George » ou « Georges ») hors de l'épithète, « saint » ou P en épithète
    ( Forme == epithete -> OA = IQ, OP = IT ; OA = IQ, OP = IQ ),
    ( PlA == autre, Adv \== aucun -> rattacher(Adv, OA, Ws0, Ws1) ; Ws1 = Ws0 ),
    ( PlP == autre, Prep \== aucune -> rattacher(Prep, OP, Ws1, Ws) ; Ws = Ws1 ),
    maplist([w(F, _, _, _, _, _), F]>>true, Ws, Formes),
    atomic_list_concat(Formes, ' ', A), atom_string(A, Texte).

rattacher(Forme, Tete, Ws0, Ws) :-
    maplist({Forme, Tete}/[W0, W]>>( W0 = w(F, L, C, T, _, R), F == Forme -> W = w(F, L, C, T, Tete, R) ; W = W0 ), Ws0, Ws).

negation_mots(_, aucune, [], []) :- !.
negation_mots(fr, N, [ne], [neg(N)]) :- !.
negation_mots(en, nolonger, [], [no, longer]) :- !.
negation_mots(en, N, [], [neg(N)]).

position(M, Ms, I) :- nth1(I, Ms, X), subsumes_term(M, X), !.

mot_de(_, _, _, _, IS, det(D), w(D, D, 'DET', [], IS, det)) :- !.
mot_de(_, Forme, _, IT-_, _, sujet(N), w(N, N, 'NOUN', [], IT, R)) :- !,
    ( Forme == passif -> R = 'nsubj:pass' ; R = nsubj ).
mot_de(_, _, _, IT-_, _, ne, w(ne, ne, 'ADV', ['Polarity'='Neg'], IT, advmod)) :- !.
mot_de(_, Forme, _, IT-_, _, etre(F, L), w(F, L, 'AUX', [], IT, R)) :- !,
    ( Forme == passif -> R = 'aux:pass' ; R = cop ).
mot_de(La, _, _, IT-_, _, neg(N), w(N, N, C, [], IT, advmod)) :- !, ( La == en -> C = 'PART' ; C = 'ADV' ).
mot_de(_, _, Ms, _, _, no, w(no, no, 'ADV', [], I, advmod)) :- !, position(longer, Ms, I).
mot_de(_, _, _, IT-_, _, longer, w(longer, longer, 'ADV', [], IT, advmod)) :- !.
mot_de(_, _, _, IT-_, _, adv(A), w(A, A, 'ADV', [], IT, advmod)) :- !.
mot_de(_, _, _, _-IP, _, prep(P), w(P, P, 'ADP', [], IP, case)) :- !.
mot_de(_, epithete, _, _-IP, _, titre(T), w(T, L, 'ADJ', [], IP, amod)) :- !, ( T == 'Saint' -> L = T ; L = T ).
mot_de(_, Forme, Ms, _, _, titre(T), w(T, L, C, [], 0, root)) :- !,
    length(Ms, _), downcase_atom(T, L0), ( T == 'Saint', Forme \== objet -> L = T, C = 'PROPN' ; L = L0, forme_titre(Forme, C) ).
mot_de(_, epithete, _, _, _, qui(Q), w(Q, Q, 'PROPN', [], 0, root)) :- !.
mot_de(_, Forme, _, IT-_, _, qui(Q), w(Q, Q, 'PROPN', [], IT, R)) :- !, relation_du_nom(Forme, R).
% correction : en épithète, « mais » et le titre du second conjoint dépendent de son nom, qui est conj du premier nom
mot_de(_, epithete, Ms, _, _, mais(M), w(M, M, 'CCONJ', [], I, cc)) :- !, position(autre(_), Ms, I).
mot_de(_, _, Ms, _, _, mais(M), w(M, M, 'CCONJ', [], I, cc)) :- !, position(titre2(_), Ms, I).
mot_de(_, epithete, Ms, _, _, titre2(T), w(T, T, 'ADJ', [], I, amod)) :- !, position(autre(_), Ms, I).
mot_de(_, _, Ms, _, _, titre2(T), w(T, L, 'PROPN', [], I, conj)) :- !,
    position(qui(_), Ms, I), ( T == 'Saint' -> L = T ; L = T ).
mot_de(_, epithete, Ms, _, _, autre(Q), w(Q, Q, 'PROPN', [], I, conj)) :- !, position(qui(_), Ms, I).
mot_de(_, _, Ms, _, _, autre(Q), w(Q, Q, 'PROPN', [], I, 'flat:name')) :- !, position(titre2(_), Ms, I).
mot_de(_, _, _, _-IP, _, point, w('.', '.', 'PUNCT', [], IP, punct)).

forme_titre(copule, 'ADJ').
forme_titre(passif, 'VERB').
forme_titre(objet, 'ADJ').
relation_du_nom(copule, 'flat:name').
relation_du_nom(passif, xcomp).
relation_du_nom(objet, obj).

lire_genere(Os, La, Texte, Ws, F) :-
    phrase_main(Ws, Texte, 0, _, P), lire_analyse(Os, La, description-par_construction, Texte, [P], F).

mot_entites(F, Texte, Mot, Es) :-
    atom_length(Mot, L),
    findall(E, ( sub_atom(Texte, D, L, _, Mot), Fin is D + L, member(entite(E, _, P), F), memberchk(passage(P, D2, F2), F),
                 D2 < Fin, D < F2 ), Es0),
    sort(Es0, Es).

sans_titre_non_nie(Fs) :-
    \+ ( member(propriete(A, _, P, _), Fs), lemme_de_titre(P), \+ memberchk(polarite(A, neg), Fs) ),
    \+ ( member(evenement(V, P2, _), Fs), lemme_de_titre(P2), \+ memberchk(polarite(V, neg), Fs) ).
titres_nies(Fs, L) :-
    nies(Fs, N),
    findall(n(X, Q), ( member(n(X, Q), N), ( X = propriete(_, P) ; X = evenement(_, P) ), lemme_de_titre(P) ), L).

% verifier_i(+Cas) : lève une assertion échouée avec la phrase et les paramètres
verifier_i(C) :-
    C = i(La, _, _, _, _, Corr, _, _), phrase_i(C, Texte, Ws),
    lire_genere([], La, Texte, Ws, F0), lire_genere([identites, oeuvre_sujet], La, Texte, Ws, F),
    ( La == fr -> Su = personnage, Qui = 'Georges', Autre = 'Michel' ; Su = figure, Qui = 'George', Autre = 'Michael' ),
    mot_entites(F, Texte, Su, Ss), mot_entites(F, Texte, Qui, Gs),
    verifier_gen(C-Texte-presence, ( Ss = [_|_], Gs = [_|_] )),
    nies(F0, Nies0), nies(F, Nies), subtract(Nies0, Nies, NiesPerdues),                            % 0.8 : réfutations
    verifier_gen(C-Texte-assertions_niees_perdues(NiesPerdues), NiesPerdues == []),
    (   attribut(C)
    ->  verifier_gen(C-Texte-titre_affirme, sans_titre_non_nie(F)),                                % I-e
        titres_nies(F0, TN0), titres_nies(F, TN),
        verifier_gen(C-Texte-titre_nie(TN0, TN), TN == TN0),                                       % I-e, 0.8
        (   nie(C)
        ->  forall(member(G, Gs),                                                                  % I-b
                   ( qualif(F, G, q(Pol, Mod, Por)), qualif(F0, G, q(Pol0, Mod0, Por0)),
                     ( ( Pol0 == neg ; Mod0 \== affirme ) -> Attendu = Mod0 ; Attendu = non_affirme ),  % déjà niée ou déjà modalisée
                     verifier_gen(C-Texte-groupe(G, Mod), Mod == Attendu),
                     verifier_gen(C-Texte-polarite(G), Pol-Por == Pol0-Por0),
                     forall(member(S, Ss), verifier_gen(C-Texte-coref_nie, \+ lies(F, S, G))) )),
            forall(member(S, Ss), verifier_gen(C-Texte-sujet, figuree(F, S)))                      % I-c
        ;   ia_attendu(C)
        ->  forall(member(G, Gs), verifier_gen(C-Texte-affirme(G), figuree(F, G))),                % I-a
            verifier_gen(C-Texte-coref_ia, ( member(S, Ss), member(G, Gs), lies(F, S, G) ))
        ;   paires_coref(F0, P0), paires_coref(F, P), subtract(P, P0, Aj),                         % aucun ajout
            verifier_gen(C-Texte-coref_ajoutee(Aj), Aj == []),
            % ni « case » ni adverbe de lieu (attribut) : hors correction, la lecture actuelle n'est pas retirée
            (   Corr == non
            ->  subtract(P0, P, Ret), verifier_gen(C-Texte-coref_retiree(Ret), Ret == [])
            ;   true )
        ),
        (   Corr == oui, nie(C)
        ->  mot_entites(F, Texte, Autre, As),
            forall(member(A, As), verifier_gen(C-Texte-correction(A), figuree(F, A))),
            verifier_gen(C-Texte-coref_correction, ( member(S, Ss), member(A, As), lies(F, S, A) ))
        ;   true )
    ;   C = i(_, _, _, _, Prep, _, _, _),
        % 0.7 : rien n'est ajouté ni requalifié (ni I-b, ni I-c, ni I-e) ; seule la coréférence peut partir
        subtract(F0, F, Moins0), exclude([X]>>( X = coref(_, _) ), Moins0, Moins), subtract(F, F0, Plus),
        verifier_gen(C-Texte-lecture_inchangee(Moins, Plus), Moins-Plus == []-[]),
        % 0.9, § I, « La défaillance de la coréférence existante avec « case » » : un jeton du groupe a un « case » ou un
        % adverbe de lieu, donc aucune coréférence n'est émise (ni par I-a, ni par la règle existante)
        verifier_gen(C-Texte-lieu_ou_case, ( Prep \== aucune ; C = i(_, _, _, Adv, _, _, _, _), lieu(Adv) )),
        forall(( member(S, Ss), member(G, Gs) ), verifier_gen(C-Texte-coref_sous_lieu_ou_case, \+ lies(F, S, G))),
        ( La == fr -> Titre = saint ; Titre = 'Saint' ),
        mot_entites(F, Texte, Titre, Ts), append(Gs, Ts, Groupe),          % aucune coréférence ne sort du groupe
        forall(member(coref(X1, X2), F),
               verifier_gen(C-Texte-coref_emise(X1, X2),
                            ( memberchk(X1, Groupe) -> memberchk(X2, Groupe) ; \+ memberchk(X2, Groupe) ))),
        forall(member(G, Gs), ( qualif(F0, G, Q0), qualif(F, G, Q), verifier_gen(C-Texte-groupe_inchange, Q == Q0) ))
    ),
    % inclusion : seuls I-c (sujet) et I-a (coréférence) ajoutent
    appuis(F0, A0), appuis(F, A1), subtract(A1, A0, Nv),
    ( attribut(C) -> exclude({Ss}/[Ap]>>( \+ appui_de_titre(Ap), entite_de_l_appui(Ap, E), memberchk(E, Ss) ), Nv, Hors) ; Hors = Nv ),
    verifier_gen(C-Texte-appuis(Hors), Hors == []),
    paires_coref(F0, Q0s), paires_coref(F, Qs), subtract(Qs, Q0s, AjC),
    mot_entites(F, Texte, Autre, Autres),
    exclude({C, F0, Ss, Gs, Corr, Autres}/[X-Y]>>( lies(F0, X, Y)
                   ; attribut(C), ( ia_attendu(C), Cibles = Gs ; Corr == oui, nie(C), Cibles = Autres ),
                     ( memberchk(X, Ss), memberchk(Y, Cibles) ; memberchk(Y, Ss), memberchk(X, Cibles) ) ),
            AjC, HorsC),
    verifier_gen(C-Texte-corefs(HorsC), HorsC == []).

verifier_gen(Contexte, But) :-
    (   \+ \+ call(But) -> true ; throw(error(propriete_violee(Contexte), _)) ).

% --- partie III : le sujet d'un verbe de figuration -------------------------------------------------------------------
% t(Langue, Sujet, Verbe, Negation, Objet, Complement)
%   Complement (0.7, III ne regarde plus le destinataire) : aucun, lieu(Locution, Relation), dest(Relation)
tirer_iii(t(La, Su, V, Neg, Obj, Compl)) :-
    random_member(La, [fr, en]),
    ( La == fr -> random_member(Su, [tableau, gravure, femme, figure]) ; random_member(Su, [painting, engraving, woman, figure]) ),
    random_member(V, [representer, montrer]),
    random_member(Neg, [aucune, nie, partitif]),
    ( La == fr -> random_member(Obj, [lion, livre, navire]) ; random_member(Obj, [lion, book, ship]) ),
    ( La == fr -> Ls = [droite, gauche, premier_plan, arriere_plan] ; Ls = [right, left, foreground, background] ),
    random_member(Lo, Ls), random_member(Rel, ['obl:arg', 'obl:mod']), random_member(DR, ['obl:arg', iobj]),
    random_member(Compl, [aucun, lieu(Lo, Rel), lieu(Lo, Rel), dest(DR)]).

complement_mots(_, aucun, []).
complement_mots(La, lieu(Lo, Rel), Ws) :- lieu_mots(La, Lo, Avant, Nom), oblique(Avant, Nom, Rel, Ws).
complement_mots(fr, dest(iobj), [w(lui, lui, 'PRON', [], verbe, iobj)]) :- !.
complement_mots(en, dest(iobj), [w(him, he, 'PRON', [], verbe, iobj)]) :- !.
complement_mots(fr, dest('obl:arg'), Ws) :- oblique(['à'-'ADP', le-'DET'], roi, 'obl:arg', Ws).
complement_mots(en, dest('obl:arg'), Ws) :- oblique([to-'ADP', the-'DET'], king, 'obl:arg', Ws).
lieu_mots(fr, droite, ['à'-'ADP'], droite).
lieu_mots(fr, gauche, ['à'-'ADP'], gauche).
lieu_mots(fr, premier_plan, ['à'-'ADP', le-'DET', premier-'ADJ'], plan).
lieu_mots(fr, arriere_plan, ['à'-'ADP', 'l\''-'DET'], 'arrière-plan').
lieu_mots(en, Lo, [to-'ADP', the-'DET'], Lo).
% les têtes sont posées par inserer/3 : « nom » désigne le nom du complément
oblique(Avant, Nom, Rel, Ws) :-
    findall(w(F, F, C, [], nom, R), ( member(F-C, Avant), ( C == 'ADP' -> R = case ; C == 'DET' -> R = det ; R = amod ) ), W0),
    append(W0, [w(Nom, Nom, 'NOUN', [], verbe, Rel)], Ws).

% inserer(+Mots, +Complement, -Mots1) : le complément suit le verbe (le pronom « lui » le précède) ; les têtes sont
% renumérotées
inserer(Ws, [], Ws) :- !.
inserer(Ws, Comp, Ws1) :-
    nth1(IV, Ws, w(_, _, 'VERB', _, 0, root)), !,
    length(Comp, K), ( Comp = [w(lui, _, _, _, _, _)] -> Pos = IV ; Pos is IV + 1 ),
    N0 is Pos - 1, length(Avant, N0), append(Avant, Apres, Ws),
    decale(Pos, K, IV, IVn),
    INom is Pos + K - 1,
    maplist({Pos, K}/[w(F, L, C, T, H, R), w(F, L, C, T, H1, R)]>>decale(Pos, K, H, H1), Avant, Av1),
    maplist({Pos, K}/[w(F, L, C, T, H, R), w(F, L, C, T, H1, R)]>>decale(Pos, K, H, H1), Apres, Ap1),
    maplist({IVn, INom}/[w(F, L, C, T, H, R), w(F, L, C, T, H1, R)]>>( H == verbe -> H1 = IVn ; H1 = INom ), Comp, Co1),
    append([Av1, Co1, Ap1], Ws1).
decale(Pos, K, H, H1) :- ( H >= Pos -> H1 is H + K ; H1 = H ).

% la classe et la garde de personne dans le K minuscule : « figure » a un sens de personne en anglais seulement
s_applique(t(La, Su, _, _, _, _)) :- ( memberchk(Su, [tableau, gravure, painting, engraving]) -> true ; La == fr, Su == figure ).

phrase_iii(t(La, Su, V, Neg, Obj, Compl), Texte, Ws) :-
    base_iii(t(La, Su, V, Neg, Obj), Ws0), complement_mots(La, Compl, Comp), inserer(Ws0, Comp, Ws), texte_des(Ws, Texte).

base_iii(t(fr, Su, V, Neg, Obj), Ws) :- !,
    ( memberchk(Su, [gravure, femme, figure]) -> D = 'La' ; D = 'Le' ),
    ( V == representer -> Fo = 'représente', Le = 'représenter' ; Fo = montre, Le = montrer ),
    ( Neg == aucune
    ->  Ws = [w(D, le, 'DET', [], 2, det), w(Su, Su, 'NOUN', [], 3, nsubj), w(Fo, Le, 'VERB', [], 0, root),
              w(un, un, 'DET', [], 5, det), w(Obj, Obj, 'NOUN', [], 3, obj)]
    ;   Neg == nie
    ->  Ws = [w(D, le, 'DET', [], 2, det), w(Su, Su, 'NOUN', [], 4, nsubj), w(ne, ne, 'ADV', [], 4, advmod),
              w(Fo, Le, 'VERB', [], 0, root), w(pas, pas, 'ADV', [], 4, advmod), w(un, un, 'DET', [], 7, det),
              w(Obj, Obj, 'NOUN', [], 4, obj)]
    ;   Ws = [w(D, le, 'DET', [], 2, det), w(Su, Su, 'NOUN', [], 4, nsubj), w(ne, ne, 'ADV', [], 4, advmod),
              w(Fo, Le, 'VERB', [], 0, root), w(pas, pas, 'ADV', [], 4, advmod), w(de, de, 'ADP', [], 7, case),
              w(Obj, Obj, 'NOUN', [], 4, 'obl:arg')]
    ).
base_iii(t(en, Su, V, Neg, Obj), Ws) :-
    ( V == representer -> Base = depict, S3 = depicts ; Base = show, S3 = shows ),
    ( Neg == partitif -> Det = any ; Det = a ),
    ( Neg == aucune
    ->  Ws = [w('The', the, 'DET', [], 2, det), w(Su, Su, 'NOUN', [], 3, nsubj), w(S3, Base, 'VERB', [], 0, root),
              w(Det, Det, 'DET', [], 5, det), w(Obj, Obj, 'NOUN', [], 3, obj)]
    ;   Ws = [w('The', the, 'DET', [], 2, det), w(Su, Su, 'NOUN', [], 5, nsubj), w(does, do, 'AUX', [], 5, aux),
              w(not, not, 'PART', [], 5, advmod), w(Base, Base, 'VERB', [], 0, root), w(Det, Det, 'DET', [], 7, det),
              w(Obj, Obj, 'NOUN', [], 5, obj)]
    ).

texte_des(Ws, Texte) :-
    maplist([w(F, _, _, _, _, _), F]>>true, Ws, Fs0), atomic_list_concat(Fs0, ' ', A), atom_string(A, Texte).

verifier_iii(C) :-
    C = t(La, Su, _, Neg, Obj, _), phrase_iii(C, Texte, Ws),
    lire_genere([], La, Texte, Ws, F0), lire_genere([identites, oeuvre_sujet], La, Texte, Ws, F),
    atom_string(SuA, Su), mot_entites(F, Texte, SuA, [S]), mot_entites(F, Texte, Obj, [O]),
    qualif(F0, O, QO0), qualif(F, O, QO), verifier_gen(C-Texte-objet(QO0, QO), QO == QO0),
    (   s_applique(C)
    ->  qualif(F, S, Q),
        verifier_gen(C-Texte-sujet(Q), Q = q(pos, affirme, non_ancre)),
        verifier_gen(C-Texte-oeuvre, \+ member(portee(_, oeuvre), F))
    ;   verifier_gen(C-Texte-inchange, F == F0)
    ),
    verifier_gen(C-Texte-coref, \+ lies(F, S, O)),
    % seul le sujet (et ce qui le porte) change : toute autre entité, le complément compris, garde ses qualificatifs
    forall(( member(entite(E, _, _), F0), E \== S ),
           ( qualif(F0, E, QE0), qualif(F, E, QE), verifier_gen(C-Texte-autre(E, QE0, QE), QE == QE0) )),
    appuis(F0, A0), appuis(F, A1), subtract(A1, A0, Nv), verifier_gen(C-Neg-Texte-appuis(Nv), Nv == []).

sorte_compl(aucun, aucun).
sorte_compl(dest(R), dest(R)).
sorte_compl(lieu(_, R), lieu(R)).

:- begin_tests(portee_generateur, [setup(installer), cleanup(ranger)]).

graine(fixee, G) :- graine_fixee(G).
graine(variable, G) :- graine_variable(G).

test(identite, [forall(graine(Nom, G))]) :-
    format(user_error, "générateur I : graine ~w = ~w~n", [Nom, G]),
    set_random(seed(G)),
    forall(between(1, 400, _), ( tirer(_, C), verifier_i(C) )).
% le tirage met bien un destinataire et des lieux devant un sujet de la classe
test(complements_tires, [forall(graine(_, G))]) :-
    set_random(seed(G)),
    findall(K, ( between(1, 200, _), tirer_iii(C), s_applique(C), C = t(_, _, _, _, _, Co), sorte_compl(Co, K) ), L0),
    sort(L0, L),
    assertion(L == [aucun, dest(iobj), dest('obl:arg'), lieu('obl:arg'), lieu('obl:mod')]).
test(oeuvre, [forall(graine(Nom, G))]) :-
    format(user_error, "générateur III : graine ~w = ~w~n", [Nom, G]),
    set_random(seed(G)),
    forall(between(1, 200, _), ( tirer_iii(C), verifier_iii(C) )).

% le générateur produit des phrases bien lues par la lecture actuelle (il ne passe pas à vide) : sans option, chaque
% phrase a son sujet et son groupe
% les quatre formes, épithète comprise, sortent bien du tirage, chacune avec des cas niés et des cas affirmés
test(formes_tirees, [forall(graine(_, G))]) :-
    set_random(seed(G)),
    findall(La-Forme-Nie, ( between(1, 400, _), tirer(_, C), C = i(La, Forme, _, _, _, _, _, _),
                            ( nie(C) -> Nie = nie ; Nie = non_nie ) ), L0),
    sort(L0, L),
    forall(( member(La-Forme, [fr-copule, fr-passif, fr-epithete, en-copule, en-objet, en-epithete]),
             member(Nie, [nie, non_nie]) ),
           assertion(memberchk(La-Forme-Nie, L))).
% et le tirage met bien, sur des groupes attribut, des titres niés et des titres affirmés (0.8 : I-e ne passe pas à vide)
test(titres_nies_et_affirmes_tires, [forall(graine(_, G))]) :-
    set_random(seed(G)),
    findall(Pol,
            ( between(1, 200, _), tirer(_, C), attribut(C), C = i(La, _, _, _, _, _, _, _), phrase_i(C, T, Ws),
              lire_genere([], La, T, Ws, F0),
              ( titres_nies(F0, [_|_]), Pol = nie ; \+ sans_titre_non_nie(F0), Pol = affirme ) ),
            L0),
    sort(L0, L), assertion(L == [affirme, nie]).
% et le tirage met bien des adverbes de lieu et des « case » hors de P (0.7)
test(exclusions_hors_de_p_tirees, [forall(graine(_, G))]) :-
    set_random(seed(G)),
    findall(Fo-Quoi,
            ( between(1, 400, _), tirer(_, C), C = i(_, Fo, _, Adv, Prep, _, PlA, PlP),
              ( lieu(Adv), ( Fo == epithete -> PlA == naturelle ; PlA == autre ), Quoi = lieu
              ; Prep \== aucune, ( Fo == epithete -> PlP == autre ; PlP == autre ), Quoi = case ) ),
            L0),
    sort(L0, L),
    forall(( member(Forme, [copule, epithete]), member(Q, [lieu, case]) ), assertion(memberchk(Forme-Q, L))).
% 0.9 : le tirage met bien des phrases où la lecture actuelle relie le sujet au saint malgré un adverbe de lieu, ou un
% « case » (le retrait de la coréférence est donc exercé, et pas seulement l'absence d'ajout)
test(defaut_de_lieu_et_de_case_tire, [forall(graine(_, G))]) :-
    set_random(seed(G)),
    findall(Quoi,
            ( between(1, 400, _), tirer(_, C), C = i(La, _, _, Adv, Prep, _, _, _),
              ( Prep \== aucune, \+ lieu(Adv) -> Quoi = case ; Prep == aucune, lieu(Adv) -> Quoi = lieu ),
              phrase_i(C, T, Ws), lire_genere([], La, T, Ws, F0),
              ( La == fr -> Su = personnage, Qui = 'Georges' ; Su = figure, Qui = 'George' ),
              mot_entites(F0, T, Su, Ss), mot_entites(F0, T, Qui, Gs),
              once(( member(S, Ss), member(E, Gs), S \== E, lies(F0, S, E) )) ),
            L0),
    sort(L0, L), assertion(L == [case, lieu]).
test(phrases_lues_sans_option, [forall(graine(_, G))]) :-
    set_random(seed(G)),
    forall(between(1, 200, _),
           ( tirer(_, C), C = i(La, _, _, _, _, _, _, _), phrase_i(C, T, Ws), lire_genere([], La, T, Ws, F),
             ( La == fr -> Su = personnage, Q = 'Georges' ; Su = figure, Q = 'George' ),
             verifier_gen(C-T, ( mot_entites(F, T, Su, [_|_]), mot_entites(F, T, Q, [_|_]) )) )).

:- end_tests(portee_generateur).

% =====================================================================================================================
% Non-régression : sans les options, les assertions de main
% =====================================================================================================================

:- dynamic reference_main/3.
:- prolog_load_context(directory, D),
   atomic_list_concat([D, '/donnees_portee/lecture_sans_option.pl'], F),
   (   exists_file(F)
   ->  setup_call_cleanup(open(F, read, S, [encoding(utf8)]),
                          ( repeat, read_term(S, T, []),
                            ( T == end_of_file -> ! ; T = lecture(I, Os, Fs), assertz(reference_main(I, Os, Fs)), fail ) ),
                          close(S))
   ;   true ).

lire_avec(Os, Id, Fs) :-
    cas_de_portee(Id, La, T, Ps),
    ( memberchk(Id, [rep_fr, rep_en, rep2_en]) -> G = notice-requis ; G = description-par_construction ),
    lire_analyse(Os, La, G, T, Ps, Fs).

:- begin_tests(portee_non_regression).

test(reference_complete) :-
    forall(cas_de_portee(Id, _, _, _), assertion(( reference_main(Id, [], _), reference_main(Id, [negations, modalites], _) ))).
test(sans_les_options, [forall(reference_main(Id, Os, Attendu))]) :-
    lire_avec(Os, Id, Fs),
    subtract(Attendu, Fs, Moins), subtract(Fs, Attendu, Plus),
    assertion(Id-Os-Moins-Plus == Id-Os-[]-[]).

:- end_tests(portee_non_regression).

% =====================================================================================================================
% Le lexique (docs/LEXIQUE_LECTURE.md 1.5)
% =====================================================================================================================

classe_ajoutee(fr, copule,            ['être']).
classe_ajoutee(en, copule,            [be]).
classe_ajoutee(fr, focalisation,      [seulement, uniquement]).
classe_ajoutee(en, focalisation,      [only, just, merely]).
classe_ajoutee(fr, correction,        [mais]).
classe_ajoutee(en, correction,        [but]).
classe_ajoutee(en, negation_composee, [longer]).
classe_ajoutee(fr, adverbe_de_lieu,   ['derrière', devant, 'près', loin]).
classe_ajoutee(en, adverbe_de_lieu,   [behind, beside, near, far]).
classe_ajoutee(fr, partitif,          [de, 'd\'']).                        % 1.5
classe_ajoutee(fr, auxiliaire_du_temps, [avoir]).
classe_ajoutee(en, auxiliaire_du_temps, [have]).

% docs/DISCOURS_SUR_L_OEUVRE.md 1.0, D1 : une classe grammaticale de plus, dont la spécification ne fixe pas les mots
% (son noyau est vérifié par test_lecture_lexique.pl)
classe_de_discours(fr, auxiliaire_etre).

nom_ajoute(C) :- memberchk(C, [copule, focalisation, correction, negation_composee, adverbe_de_lieu, partitif,
                               auxiliaire_du_temps]).
classes_d_avant([negation_det, negation_case, negation_cc, negation_adv, negation_nominale, alternative_cc,
                 negation_adj, presence, existence, modal_adv, modal_verbe]).

% un mot d'une classe, qu'elle soit écrite en mot_grammatical/3 ou en entree_lexicale/5
mot(L, C, M) :- lecture_lexique:mot_grammatical(L, C, M).
mot(L, C, M) :- lecture_lexique:entree_lexicale(L, C, M, _, _).

mots(L, C, Ms) :- findall(M, mot(L, C, M), Ms0), msort(Ms0, Ms).

:- begin_tests(portee_lexique).

test(contenu_exact, [forall(classe_ajoutee(L, C, Attendu))]) :-
    mots(L, C, Obtenu), msort(Attendu, A), assertion(L-C-Obtenu == L-C-A).
% négatif : aucun mot de ces classes dans une autre langue ou en plus
test(aucune_entree_en_plus) :-
    findall(L-C-M, ( mot(L, C, M), nom_ajoute(C), \+ ( classe_ajoutee(L, C, Ms), memberchk(M, Ms) ) ), En_plus),
    assertion(En_plus == []).
% limite : negation_composee n'a pas d'entrée française
test(pas_de_negation_composee_francaise) :-
    mots(en, negation_composee, E), assertion(E == [longer]),
    mots(fr, negation_composee, F), assertion(F == []).
% 0.6 : des classes grammaticales, déclarées par classe_grammaticale/3 (aucune n'est close) ; leurs mots sont des
% mot_grammatical/3, sans provenance par entrée
test(declarees_non_closes, [forall(classe_ajoutee(L, C, _))]) :-
    assertion(lecture_lexique:classe_grammaticale(L, C, non_etablie)),
    assertion(\+ ( lecture_lexique:classe_grammaticale(L, C, J), J \== non_etablie )).
% négatif : aucune de ces classes n'est une classe ouverte (entree_lexicale/5, qui porte une provenance par entrée)
test(pas_d_entree_lexicale) :-
    findall(L-C-M, ( lecture_lexique:entree_lexicale(L, C, M, _, _), nom_ajoute(C) ), Es), assertion(Es == []).
% limite : pas de classe déclarée pour une langue qui n'y a aucun mot (negation_composee en français)
test(pas_de_declaration_vide, [forall(( lecture_lexique:classe_grammaticale(L, C, _), nom_ajoute(C) ))]) :-
    mots(L, C, Ms), assertion(L-C-Ms \== L-C-[]).
% « un commentaire du module renvoie à la présente spécification »
test(commentaire_renvoie_a_la_specification) :-
    fichier_du_lexique(F), read_file_to_string(F, Texte, [encoding(utf8)]),
    assertion(sub_string(Texte, _, _, _, "PORTEE_NEGATION_MODALITE")).
% l'inventaire : les classes du module sont celles d'avant, les sept nouvelles (1.3 à 1.5) et auxiliaire_etre
test(inventaire_des_classes) :-
    findall(C, mot(_, C, _), Cs0), sort(Cs0, Cs),
    classes_d_avant(Avant), findall(C, classe_ajoutee(_, C, _), Aj), findall(C, classe_de_discours(_, C), Di),
    append([Avant, Aj, Di], T0), sort(T0, T),
    assertion(Cs == T).
% la classe ajoutée par DISCOURS_SUR_L_OEUVRE : des mots français seulement, déclarée non close, sans entrée lexicale
test(classe_de_discours, [forall(classe_de_discours(L, C))]) :-
    mots(L, C, Ms), assertion(Ms \== []),
    assertion(\+ ( mot(Autre, C, _), Autre \== L )),
    findall(J, lecture_lexique:classe_grammaticale(L, C, J), Js), assertion(Js == [non_etablie]),
    assertion(\+ lecture_lexique:entree_lexicale(_, C, _, _, _)).

:- end_tests(portee_lexique).

