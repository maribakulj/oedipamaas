/*  La portée, partie I : la particule intérieure au nom propre, sur les ASSERTIONS, sous OEDIPAMAAS_SURETE=identites.
    docs/PORTEE_NEGATION_MODALITE.md 0.10, § « Mise en œuvre de I et III », « La défaillance de la coréférence existante
    avec « case » » : « Un « case » intérieur au nom propre ne compte pas (0.10). C'est celui d'un jeton que la grappe du
    nom rattache à un autre jeton de la grappe par « nmod », comme « de » dans « Antoine de Padoue » : il fait partie du
    nom, et non du lien entre le groupe et la phrase. La même règle vaut pour la condition « P a un « case » » de
    « L'attribut ». »  Le reste des attentes : I-a (coréférence), I-b (modalite non_affirme, aucune coréférence), et, pour
    un « case » ou un adverbe de lieu EXTÉRIEUR au nom, aucune coréférence et aucune requalification (0.9).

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
