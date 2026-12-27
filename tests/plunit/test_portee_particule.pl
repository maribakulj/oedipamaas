/*  La portée, partie I : la particule intérieure au nom propre, sur les ASSERTIONS, sous OEDIPAMAAS_SURETE=identites.
    docs/PORTEE_NEGATION_MODALITE.md 0.11, § « Mise en œuvre de I et III », « La défaillance de la coréférence existante
    avec « case » » : « Un « case » intérieur au nom propre ne compte pas (0.10). C'est celui d'un jeton de nom propre
    (« PROPN ») que la grappe rattache par « nmod » à un autre jeton de nom propre de la grappe, comme « de » dans
    « Antoine de Padoue » […] (0.11). Un nom commun à une extrémité suffit à garder l'effet du « case » : dans « le saint
    derrière Georges », « saint » est un nom commun, et la phrase situe, sans identifier. »  Le reste des attentes : I-a
    (coréférence), I-b (modalite non_affirme, aucune coréférence), et, pour un « case » ou un adverbe de lieu EXTÉRIEUR au
    nom, aucune coréférence et aucune requalification (0.9). La limite déclarée (deux noms propres mal découpés) n'a
    volontairement aucun test.

    Ni analyseur ni base : le lexique des noms joints (R-J, noms_joints_index:nom_joint/1) est fourni par le test, comme
    dans test_noms_joints_impl.pl ; ses clés sont des clés du lexique de production.

    Générateur : graine fixée (20261226) et graine variable (OEDIPAMAAS_GRAINE_PORTEE, 7 par défaut).  */
:- use_module(aide_portee).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- encoding(utf8).

:- dynamic particule_cas/4, lexique_avant/1, noms_joints_index:nom_joint/1.
:- prolog_load_context(directory, D),
   atomic_list_concat([D, '/donnees_portee/arbres_particule.pl'], F),
   setup_call_cleanup(open(F, read, S, [encoding(utf8)]),
                      ( repeat, read_term(S, T, []),
                        ( T == end_of_file -> ! ; T = cas(I, La, Tx, Ps), assertz(particule_cas(I, La, Tx, Ps)), fail ) ),
                      close(S)).

cle('ANTOINE DE PADOUE').     cle('FRANCOIS D\'ASSISE').   cle('CATHERINE DE SIENNE').  cle('JOSEPH D\'ARIMATHIE').
cle('ANTONY OF PADUA').       cle('FRANCIS OF ASSISI').    cle('CATHERINE OF SIENA').   cle('JOSEPH OF ARIMATHAEA').

poser_lexique(Cles) :-
    findall(K, noms_joints_index:nom_joint(K), Avant), assertz(lexique_avant(Avant)),
    retractall(noms_joints_index:nom_joint(_)),
    forall(member(K2, Cles), assertz(noms_joints_index:nom_joint(K2))).
oter_lexique :-
    retract(lexique_avant(Avant)), retractall(noms_joints_index:nom_joint(_)),
    forall(member(K, Avant), assertz(noms_joints_index:nom_joint(K))).
lexique_plein :- findall(K, cle(K), Ks), poser_lexique(Ks).

% --- accès ------------------------------------------------------------------------------------------------------------

lire_id(Os, Id, Texte, F) :-
    particule_cas(Id, La, Texte, Ps), lire_analyse(Os, La, description-par_construction, Texte, Ps, F).

% les entités dont le passage recouvre le segment (la première occurrence) : au moins une
entites_sur(F, Texte, Segment, Es) :-
    atom_length(Segment, L), once(sub_atom(Texte, D, L, _, Segment)), Fin is D + L,
    findall(E, ( member(entite(E, _, P), F), memberchk(passage(P, D2, F2), F), D2 < Fin, D < F2 ), Es0),
    sort(Es0, Es), assertion(Segment-Es \== Segment-[]).

relies(F, Ss, Gs) :- member(S, Ss), member(G, Gs), S \== G, lies(F, S, G), !.

noms_des(F, Es, Ns) :- findall(N, ( member(E, Es), member(nom(_, E, N0, _), F), atom_string(N0, N) ), Ns0), sort(Ns0, Ns).

% --- les cas des arbres réels -------------------------------------------------------------------------------------------

% Id, mot du sujet, nom : le « case » du nom est celui d'un « nmod » intérieur
affirme(pad_fr,  saint,  'Antoine de Padoue').       affirme(pad_en,  saint,  'Anthony of Padua').
affirme(ass_fr,  saint,  'François d\'Assise').      affirme(ass_en,  saint,  'Francis of Assisi').
affirme(pad2_en, figure, 'Anthony of Padua').        affirme(sie_en,  woman,  'Catherine of Siena').
affirme(ale_en,  saint,  'Catherine of Alexandria'). affirme(ari_en,  man,    'Joseph of Arimathaea').

nie(pad_neg_fr, saint, 'Antoine de Padoue').         nie(pad_neg_en, saint, 'Anthony of Padua').
nie(ass_neg_fr, saint, 'François d\'Assise').        nie(ass_neg_en, saint, 'Francis of Assisi').

% un « case » ou un adverbe de lieu extérieur au nom (avec ou sans particule intérieure)
dehors(pad_der_fr,  dragon, 'Antoine de Padoue').    dehors(pad_der_en,  dragon, 'Anthony of Padua').
dehors(pad_avec_fr, dragon, 'Antoine de Padoue').    dehors(pad_avec_en, dragon, 'Anthony of Padua').
dehors(ass_der_fr,  dragon, 'François d\'Assise').   dehors(ass_der_en,  dragon, 'Francis of Assisi').
dehors(ass_avec_en, dragon, 'Francis of Assisi').

:- begin_tests(portee_particule, [setup(lexique_plein), cleanup(oter_lexique)]).

% la précondition : la particule est bien intérieure (une seule entité sur le nom, et son nom est le nom entier)
test(particule_interieure_au_nom, [forall(( affirme(Id, _, Nom) ; nie(Id, _, Nom) ))]) :-
    lire_id([identites], Id, T, F), entites_sur(F, T, Nom, Es), noms_des(F, Es, Ns), atom_string(Nom, NomS),
    assertion(Id-Ns == Id-[NomS]), assertion(Es = [_]).
% positif : « Le saint est Antoine de Padoue » : la coréférence est gardée, l'individu reste affirmé et figuré
test(coreference_gardee, [forall(affirme(Id, Su, Nom))]) :-
    lire_id([identites], Id, T, F), entites_sur(F, T, Su, Ss), entites_sur(F, T, Nom, Gs),
    assertion(relies(F, Ss, Gs)),
    forall(member(G, Gs), ( qualif(F, G, Q), assertion(Id-Q == Id-q(pos, affirme, represente)) )).
% « la même règle vaut pour la condition « P a un case » » : sous la négation, le groupe reste attribut, donc I-b
test(negation_non_affirme, [forall(nie(Id, Su, Nom))]) :-
    lire_id([identites], Id, T, F), entites_sur(F, T, Su, Ss), entites_sur(F, T, Nom, Gs),
    forall(member(G, Gs), ( qualif(F, G, q(Pol, Mod, _)), assertion(Id-Pol-Mod == Id-pos-non_affirme) )),
    assertion(\+ relies(F, Ss, Gs)).
% négatif : un « case » ou un adverbe de lieu extérieur compte toujours : aucune coréférence, aucune requalification
test(marque_exterieure_aucune_coreference, [forall(dehors(Id, Su, Nom))]) :-
    lire_id([], Id, T, F0), lire_id([identites], Id, T, F),
    entites_sur(F, T, Su, Ss), entites_sur(F, T, Nom, Gs),
    assertion(\+ relies(F, Ss, Gs)),
    forall(member(G, Gs), ( qualif(F0, G, Q0), qualif(F, G, Q), assertion(Id-Q == Id-Q0) )).
% le test précédent ne passe pas à vide : sans l'option, le défaut avec « case » relie certaines de ces phrases
test(marque_exterieure_defaut_sans_option) :-
    findall(Id, ( dehors(Id, Su, Nom), lire_id([], Id, T, F0), entites_sur(F0, T, Su, Ss), entites_sur(F0, T, Nom, Gs),
                  relies(F0, Ss, Gs) ), Ids),
    assertion(Ids \== []).
% limite : « saint Antoine de Padoue », que l'analyseur rattache par flat:name (aucune relation « case ») : I-a
test(particule_en_flat_name) :-
    lire_id([identites], pad2_fr, T, F), entites_sur(F, T, personnage, Ss), entites_sur(F, T, 'Antoine', Gs),
    assertion(relies(F, Ss, Gs)).

:- end_tests(portee_particule).

% limite : sans le nom au lexique ni titre, « of Arimathaea » est un second référent, hors de la grappe ; son « case »
% n'est pas sur le groupe, et la coréférence avec Joseph est gardée
:- begin_tests(portee_particule_non_jointe, [setup(poser_lexique([])), cleanup(oter_lexique)]).

test(second_referent_hors_du_groupe, [forall(member(Id-Su-Nom, [ari_en-man-'Joseph', sie_en-woman-'Catherine']))]) :-
    lire_id([identites], Id, T, F), entites_sur(F, T, Su, Ss), entites_sur(F, T, Nom, Gs),
    noms_des(F, Gs, Ns), atom_string(Nom, NomS), assertion(Id-Ns == Id-[NomS]),
    assertion(relies(F, Ss, Gs)).

:- end_tests(portee_particule_non_jointe).

% =====================================================================================================================
% Le générateur : la propriété vaut pour tout nom joint, sous chaque marque
% =====================================================================================================================

nom_gen(fr, 'Antoine', de, 'Padoue').      nom_gen(fr, 'François', 'd\'', 'Assise').
nom_gen(fr, 'Catherine', de, 'Sienne').    nom_gen(fr, 'Joseph', 'd\'', 'Arimathie').
nom_gen(en, 'Antony', of, 'Padua').        nom_gen(en, 'Francis', of, 'Assisi').
nom_gen(en, 'Catherine', of, 'Siena').     nom_gen(en, 'Joseph', of, 'Arimathaea').

sujet_gen(fr, S) :- member(S, [saint, personnage, homme]).
sujet_gen(en, S) :- member(S, [saint, figure, man]).

% marque extérieure : aucune, préposition ordinaire, adverbe de lieu lu comme préposition (ADP case) ou comme adverbe
marque_gen(fr, aucune).                marque_gen(en, aucune).
marque_gen(fr, case(avec)).            marque_gen(en, case(with)).
marque_gen(fr, case('derrière')).      marque_gen(en, case(behind)).
marque_gen(fr, case(devant)).          marque_gen(en, case(near)).
marque_gen(fr, adv('derrière')).       marque_gen(en, adv(behind)).
marque_gen(fr, adv(loin)).             marque_gen(en, adv(far)).

tirer_p(p(La, Su, Marque, Neg, N1-Part-N2)) :-
    random_member(La, [fr, en]),
    findall(S, sujet_gen(La, S), Ss), random_member(Su, Ss),
    findall(n(A, B, C), nom_gen(La, A, B, C), Ns), random_member(n(N1, Part, N2), Ns),
    findall(M, marque_gen(La, M), Ms), random_member(Marque0, [aucune, x]),
    ( Marque0 == aucune -> Marque = aucune ; random_member(Marque, Ms) ),
    random_member(Neg, [affirme, nie]).

phrase_p(p(La, Su, Marque, Neg, N1-Part-N2), Texte, Nom, Ws) :-
    ( La == fr -> Det = 'Le', Le = le, Est = est, Etre = 'être' ; Det = 'The', Le = the, Est = is, Etre = be ),
    ( Neg == nie -> ( La == fr -> Avant = ['n\''], Apres = [pas] ; Avant = [], Apres = [not] ) ; Avant = [], Apres = [] ),
    ( Marque == aucune -> NM = 0 ; NM = 1 ),
    length(Avant, NA), length(Apres, NP),
    Tete is 4 + NA + NP + NM,                                    % le premier mot du nom est la racine
    Second is Tete + 2,
    findall(w(W, ne, 'ADV', ['Polarity'='Neg'], Tete, advmod), member(W, Avant), W1),
    findall(w(W, W, 'ADV', [], Tete, advmod), member(W, Apres), W2),
    (   Marque = case(M) -> W3 = [w(M, M, 'ADP', [], Tete, case)]
    ;   Marque = adv(M) -> W3 = [w(M, M, 'ADV', [], Tete, advmod)]
    ;   W3 = [] ),
    append([[w(Det, Le, 'DET', [], 2, det), w(Su, Su, 'NOUN', [], Tete, nsubj)], W1,
            [w(Est, Etre, 'AUX', ['Mood'='Ind'], Tete, cop)], W2, W3,
            [w(N1, N1, 'PROPN', [], 0, root), w(Part, Part, 'ADP', [], Second, case),
             w(N2, N2, 'PROPN', [], Tete, nmod), w('.', '.', 'PUNCT', [], Tete, punct)]], Ws),
    nom_ecrit(Part, N1, N2, Nom),
    foldl([w(F, _, _, _, _, _), A0, A]>>coller(A0, F, A), Ws, '', Texte0), atom_string(Texte0, Texte).

nom_ecrit('d\'', N1, N2, Nom) :- !, atomic_list_concat([N1, ' d\'', N2], Nom).
nom_ecrit(P, N1, N2, Nom) :- atomic_list_concat([N1, P, N2], ' ', Nom).
% pas d'espace après une élision ni avant le point
coller('', F, F) :- !.
coller(A, '.', B) :- !, atom_concat(A, '.', B).
coller(A, F, B) :- ( sub_atom(A, _, 1, 0, '\'') -> atom_concat(A, F, B) ; atomic_list_concat([A, F], ' ', B) ).

verifier_p(C) :-
    C = p(La, Su, Marque, Neg, _), phrase_p(C, Texte, Nom, Ws),
    phrase_main(Ws, Texte, 0, _, P),
    lire_analyse([], La, description-par_construction, Texte, [P], F0),
    lire_analyse([identites], La, description-par_construction, Texte, [P], F),
    entites_sur(F, Texte, Su, Ss), entites_sur(F, Texte, Nom, Gs),
    exiger(C-Texte-nom_joint(Gs), Gs = [_]), Gs = [G],
    qualif(F0, G, Q0), qualif(F, G, Q),
    (   Marque \== aucune
    ->  exiger(C-Texte-coreference, \+ relies(F, Ss, Gs)), exiger(C-Texte-qualif(Q0, Q), Q == Q0)
    ;   Neg == nie
    ->  exiger(C-Texte-coreference_niee, \+ relies(F, Ss, Gs)),
        exiger(C-Texte-non_affirme(Q), Q = q(pos, non_affirme, _))
    ;   exiger(C-Texte-coreference_gardee, relies(F, Ss, Gs)),
        exiger(C-Texte-affirme(Q), Q == q(pos, affirme, represente))
    ).

exiger(Contexte, But) :-
    (   \+ \+ call(But) -> true ; throw(error(propriete_violee(Contexte), _)) ).

graine(fixee, G) :- graine_fixee(G).
graine(variable, G) :- graine_variable(G).

:- begin_tests(portee_particule_generateur, [setup(lexique_plein), cleanup(oter_lexique)]).

test(particule, [forall(member(Nom, [fixee, variable]))]) :-
    graine(Nom, G), set_random(seed(G)),
    forall(between(1, 80, _), ( tirer_p(C), verifier_p(C) )).

:- end_tests(portee_particule_generateur).

% =====================================================================================================================
% 0.11 : un nom commun à une extrémité du « nmod » garde l'effet du « case » (« le saint derrière Georges »)
% =====================================================================================================================

% le nom commun est la tête : « … est le saint derrière Georges » (y compris « près de », lu en adverbe en français)
situe(sd_fr).     situe(sd2_fr).    situe(sdev_fr).   situe(savec_fr).  situe(sj_fr).    situe(ss_fr).
situe(spres_fr).  situe(sd_en).     situe(sd2_en).    situe(sdev_en).   situe(savec_en). situe(sj_en).
situe(ss_en).     situe(spres_en).
% l'autre extrémité : le nom propre est la tête et le nom commun porte le « case » (« Georges derrière le saint »)
situe(inv_fr).    situe(inv2_fr).   situe(inv_en).    situe(inv2_en).
% sous la négation : aucune coréférence non plus
situe(sdneg_fr).  situe(sdneg_en).

% un nom commun qui n'est pas un titre reste hors de la grappe (nmod) : Id, sujet, nom propre
non_titre(roi_fr, personnage, 'David').     non_titre(roi_en, figure, 'David').
non_titre(moine_fr, personnage, 'Jérôme').  non_titre(moine_en, figure, 'Jerome').

% la construction est dans le sujet : « Le saint derrière Georges est Michel »
dans_le_sujet(nue_fr, 'Michel').            dans_le_sujet(nue_en, 'Michael').

coref_de(Os, Id, Ps) :- lire_id(Os, Id, _, F), paires_coref(F, Ps).

:- begin_tests(portee_particule_nom_commun, [setup(lexique_plein), cleanup(oter_lexique)]).

% la phrase situe, sans identifier : aucune coréférence
test(situe_aucune_coreference, [forall(situe(Id))]) :-
    coref_de([identites], Id, Ps), assertion(Id-Ps == Id-[]).
% le test précédent ne passe pas à vide : « Sans l'option, le défaut reste »
test(defaut_sans_option, [forall(member(Id, [sd_fr, sd_en, ss_fr, ss_en, inv_fr, inv_en]))]) :-
    coref_de([], Id, Ps), assertion(Id-Ps \== Id-[]).
% limite : « roi », « moine » ne sont pas des titres ; le nom propre reste un référent à part, que rien ne relie au sujet
test(nom_commun_hors_grappe, [forall(non_titre(Id, Su, Nom))]) :-
    lire_id([identites], Id, T, F), entites_sur(F, T, Su, Ss), entites_sur(F, T, Nom, Gs),
    assertion(\+ relies(F, Ss, Gs)).
% limite : le « case » est dans le sujet, pas dans le groupe du prédicat : l'identité affirmée (I-a) est gardée
test(case_dans_le_sujet, [forall(dans_le_sujet(Id, Nom))]) :-
    lire_id([identites], Id, T, F), entites_sur(F, T, saint, Ss), entites_sur(F, T, Nom, Gs),
    assertion(relies(F, Ss, Gs)).

:- end_tests(portee_particule_nom_commun).

% le générateur : langue, sujet, préposition de lieu, nom, côté du nom commun, titre devant le nom, négation
sujet_c(fr, S) :- member(S, [personnage, dragon, moine]).
sujet_c(en, S) :- member(S, [figure, man, dragon]).
prep_c(fr, P) :- member(P, ['derrière', devant, avec]).
prep_c(en, P) :- member(P, [behind, near, with, beside]).
nom_c(fr, N) :- member(N, ['Georges', 'Michel', 'Luc', 'David']).
nom_c(en, N) :- member(N, ['George', 'Michael', 'Luke', 'David']).

tirer_c(c(La, Su, Prep, Nom, Cote, Titre, Neg)) :-
    random_member(La, [fr, en]),
    findall(S, sujet_c(La, S), Ss), random_member(Su, Ss),
    findall(P, prep_c(La, P), Prs), random_member(Prep, Prs),
    findall(N, nom_c(La, N), Ns), random_member(Nom, Ns),
    random_member(Cote, [commun_tete, propre_tete]),
    random_member(Titre, [sans_titre, titre]),
    random_member(Neg, [affirme, nie]).

phrase_c(c(La, Su, Prep, Nom, Cote, Titre, Neg), Texte, Ws) :-
    ( La == fr -> Det = 'Le', Le = le, Est = est, Etre = 'être' ; Det = 'The', Le = the, Est = is, Etre = be ),
    ( Neg == nie -> ( La == fr -> Av = ['n\''], Ap = [pas] ; Av = [], Ap = [not] ) ; Av = [], Ap = [] ),
    length(Av, NA), length(Ap, NP), K is 3 + NA + NP,            % dernier mot avant le prédicat
    ( Titre == titre, Cote == commun_tete -> NT = 1 ; NT = 0 ),
    (   Cote == commun_tete
    ->  Tete is K + 2                                            % « le saint derrière [saint] Georges »
    ;   Tete is K + 1 ),                                         % « Georges derrière le saint »
    findall(w(W, ne, 'ADV', ['Polarity'='Neg'], Tete, advmod), member(W, Av), W1),
    findall(w(W, W, 'ADV', [], Tete, advmod), member(W, Ap), W2),
    (   Cote == commun_tete
    ->  Dep is Tete + 2,
        (   NT =:= 1
        ->  GN = [w(saint, saint, 'PROPN', [], Tete, nmod), w(Nom, Nom, 'PROPN', [], Dep, 'flat:name')]
        ;   GN = [w(Nom, Nom, 'PROPN', [], Tete, nmod)] ),
        append([w(Le, Le, 'DET', [], Tete, det), w(saint, saint, 'NOUN', [], 0, root),
                w(Prep, Prep, 'ADP', [], Dep, case)], GN, Suite)
    ;   Commun is Tete + 3,
        Suite = [w(Nom, Nom, 'PROPN', [], 0, root), w(Prep, Prep, 'ADP', [], Commun, case),
                 w(Le, Le, 'DET', [], Commun, det), w(saint, saint, 'NOUN', [], Tete, nmod)]
    ),
    append([[w(Det, Le, 'DET', [], 2, det), w(Su, Su, 'NOUN', [], Tete, nsubj)], W1,
            [w(Est, Etre, 'AUX', ['Mood'='Ind'], Tete, cop)], W2, Suite, [w('.', '.', 'PUNCT', [], Tete, punct)]], Ws),
    foldl([w(Fo, _, _, _, _, _), A0, A]>>coller(A0, Fo, A), Ws, '', Texte0), atom_string(Texte0, Texte).

verifier_c(C) :-
    C = c(La, _, _, _, _, _, _), phrase_c(C, Texte, Ws),
    phrase_main(Ws, Texte, 0, _, P),
    lire_analyse([], La, description-par_construction, Texte, [P], F0),
    lire_analyse([identites], La, description-par_construction, Texte, [P], F),
    paires_coref(F0, Ps0), paires_coref(F, Ps),
    exiger(C-Texte-temoin_sans_option(Ps0), Ps0 \== []),
    exiger(C-Texte-aucune_coreference(Ps), Ps == []).

:- begin_tests(portee_particule_nom_commun_generateur, [setup(lexique_plein), cleanup(oter_lexique)]).

test(nom_commun_et_case, [forall(member(Nom, [fixee, variable]))]) :-
    graine(Nom, G), set_random(seed(G)),
    forall(between(1, 80, _), ( tirer_c(C), verifier_c(C) )).

:- end_tests(portee_particule_nom_commun_generateur).
