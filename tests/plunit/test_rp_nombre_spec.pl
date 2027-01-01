/*  TESTS DE SPECIFICATION de R-P § 7.5 : le nombre de la tête et le partitif bornent la jonction des noms relationnels.

    SPÉCIFICATION (fait foi) : docs/CAMPAGNE_B_RP.md, § 7.5 (règle, nombre de la notation, nombre de la tête dans le texte,
    partitif, indécidable, retrait pur, invariant I-P7, limites déclarées) ; docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md,
    D-R5, P-5, P-7, Q-1 et § 17.1. Défaut d'origine : I1 de la revue de la PR 132. Aucun attendu ne vient d'une sortie du
    moteur : le code n'est consulté que pour son interface (noms, formats).

    CONTRAT DU LEXIQUE : noms_joints_index exporte nom_joint/1, nom_relationnel/1 (inchangés) et nombre_relationnel(Cle,
    Nombre), Nombre = singulier | pluriel (| indecidable), un fait par couple attesté. La règle s'applique à une clé qui n'a
    que pluriel.

    COUCHES
      rp_nombre_lecteur, _limites, _retrait, _branche, _graphie, _generateur : le lecteur sur des analyses CoNLL-U écrites ici (forme
        des analyses UDPipe : déterminants, apposition, mots composés « des », « du »), lues par conllu.pl ; SANS base. Le
        lexique est posé par le test ; WordNet et WOLF, que seuls les traits de la branche consultent, sont remplacés par des
        faits inertes s'ils ne sont pas chargés.
      rp_nombre_lexique : le constructeur outils/noms_joints/construire_noms_joints.pl sur un petit Iconclass d'essai.
      rp_nombre_commande : de bout en bout par commande.pl, avec une base intégrale construite avec le code testé
        (OEDIPAMAAS_BASE), UDPipe (OEDIPAMAAS_UDPIPE) et ses modèles (OEDIPAMAAS_MODELES) ; sauté avec message sinon.

    Chaque cas négatif a son jumeau : le même texte avec la clé aux deux nombres DOIT être joint (le négatif n'est jamais
    vrai à vide).

    LANCEMENT (locale UTF-8) :
      LANG=C.UTF-8 LC_ALL=C.UTF-8 swipl -g run_tests -t halt tests/plunit/test_rp_nombre_spec.pl
      OEDIPAMAAS_GRAINE_NOMBRE  graine du générateur « graine variable » (sinon l'horloge), écrite sur la sortie d'erreur.
      OEDIPAMAAS_CAS_NOMBRE     nombre de cas tirés par graine (défaut 400).
*/
:- encoding(utf8).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(aggregate)).
:- use_module(library(random)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- ( exists_source(library(json)) -> use_module(library(json)) ; use_module(library(http/json)) ).
:- use_module('../../oedipamaas/socle/interpretation').
:- use_module('../../oedipamaas/socle/conllu').
:- use_module('../../oedipamaas/socle/noms_propres', [normaliser_nom/2]).

:- prolog_load_context(directory, D), assertz(dossier_des_tests(D)).
racine(R) :- dossier_des_tests(D), directory_file_path(D, '../..', R0), absolute_file_name(R0, R).

% ================================================================================================================================
% Le lexique posé par le test
% ================================================================================================================================
cle_du_lexique('FILS DE NOE').          cle_du_lexique('FILS DE FILIPPE').
cle_du_lexique('SONS OF NOAH').         cle_du_lexique('SON OF NOAH').          % « son of Noah » : forme d'une notation au pluriel
cle_du_lexique('NOAH\'S SONS').         cle_du_lexique('NOAH\'S SON').          % (mot clé au singulier d'un nom au pluriel)
cle_du_lexique('SON OF FILIPPO').       cle_du_lexique('SONS OF FILIPPO').

retirer_lexique :-
    forall(member(N/A, [nom_joint/1, nom_relationnel/1, nombre_relationnel/2]),
           ( functor(G, N, A),
             ( predicate_property(noms_joints_index:G, defined) -> abolish(noms_joints_index:N/A) ; true ) )).

% poser_lexique(+Paires) : Paires de Cle-Nombres
poser_lexique(Paires) :-
    retirer_lexique,
    dynamic(noms_joints_index:nom_joint/1), dynamic(noms_joints_index:nom_relationnel/1),
    dynamic(noms_joints_index:nombre_relationnel/2),
    forall(member(K-Ns, Paires),
           ( assertz(noms_joints_index:nom_relationnel(K)),
             forall(member(N, Ns), assertz(noms_joints_index:nombre_relationnel(K, N))) )).

% toutes les clés avec les mêmes nombres ; `sans_cle` : le lexique sans aucun nom relationnel
lexique(sans_cle) :- !, poser_lexique([]).
lexique(Ns) :- findall(K-Ns, cle_du_lexique(K), Ps), poser_lexique(Ps).

% ================================================================================================================================
% WordNet et WOLF inertes : seuls les traits de la branche (tete_personne) les consultent ; aucun mot n'y est un nom de personne
% ================================================================================================================================
:- dynamic inerte_pose/1.
poser_ressources_inertes :-
    forall(member(M:F, [wordnet:s(1, 1, zzz_inerte, n, 1, 0), wordnet:hyp(1, 1), wordnet:lexfile(1, 'noun.Tops'),
                        ressources:wolf(1, zzz_inerte)]),
           ( functor(F, N, A), functor(G, N, A),
             (   predicate_property(M:G, defined) -> true
             ;   assertz(M:F, Ref), assertz(inerte_pose(Ref)) ) )).
retirer_ressources_inertes :- forall(retract(inerte_pose(Ref)), erase(Ref)).

% ================================================================================================================================
% Les analyses CoNLL-U : des mots m(Id, Forme, Lemme, Categorie, Traits, IdTete, Relation), dans l'ordre du texte ; mw(Surface,
% Mots) : un mot composé (« des » = de les) ; les identifiants et les positions (TokenRange) sont calculés sur le texte
% ================================================================================================================================
conllu_de(Texte, Items, Conllu) :-
    numeroter(Items, 1, Nums),
    lignes(Items, Texte, 0, Nums, Ls),
    atomic_list_concat(Ls, '\n', A), atom_concat(A, '\n\n', B), atom_string(B, Conllu).

numeroter([], _, []).
numeroter([mw(_, Ms)|Is], K, Ns) :- !, append(Ms, Is, Tout), numeroter(Tout, K, Ns).
numeroter([m(Id, _, _, _, _, _, _)|Is], K, [Id-K|Ns]) :- K1 is K + 1, numeroter(Is, K1, Ns).

numero(0, _, 0) :- !.
numero(Id, Nums, K) :- memberchk(Id-K, Nums).

position(Texte, P, F, D, Fin) :- once(( sub_atom(Texte, D, L, _, F), D >= P )), Fin is D + L.

lignes([], _, _, _, []).
lignes([mw(Surface, Ms)|Is], Texte, P, Nums, [L|Ls]) :- !,
    position(Texte, P, Surface, D, F),
    Ms = [m(Id1, _, _, _, _, _, _)|_], last(Ms, m(Id2, _, _, _, _, _, _)),
    numero(Id1, Nums, K1), numero(Id2, Nums, K2),
    format(atom(L0), '~w-~w\t~w\t_\t_\t_\t_\t_\t_\t_\tTokenRange=~w:~w', [K1, K2, Surface, D, F]),
    maplist(ligne_sans_position(Nums), Ms, SLs),
    atomic_list_concat([L0|SLs], '\n', L),
    lignes(Is, Texte, F, Nums, Ls).
lignes([m(Id, Fo, Le, C, Tr, H, R)|Is], Texte, P, Nums, [L|Ls]) :-
    position(Texte, P, Fo, D, F), numero(Id, Nums, K), numero(H, Nums, KH),
    format(atom(L), '~w\t~w\t~w\t~w\t_\t~w\t~w\t~w\t_\tTokenRange=~w:~w', [K, Fo, Le, C, Tr, KH, R, D, F]),
    lignes(Is, Texte, F, Nums, Ls).
ligne_sans_position(Nums, m(Id, Fo, Le, C, Tr, H, R), L) :-
    numero(Id, Nums, K), numero(H, Nums, KH),
    format(atom(L), '~w\t~w\t~w\t~w\t_\t~w\t~w\t~w\t_\t_', [K, Fo, Le, C, Tr, KH, R]).

% --- La description d'un cas ---------------------------------------------------------------------------------------------------
%   fr(Appos, Partitif, Det, Number, Possesseurs)
%     Appos : aucun | sem | sem_et_cham ; Partitif : aucun | un_des | deux_des ; Det : aucun | le | un | ce | les | ces | des
%     (article indéfini) | du (« Le portrait du fils ») | portrait_des (« Le portrait des fils ») | un_seul | deux (numéral) ;
%     Number : sing | plur | sans ; Possesseurs : noe | noe_lot | filippe
%   en(Appos, Partitif, Construction, Det, Forme, Number, Possesseurs)
%     Appos : aucun | shem | shem_et_ham ; Partitif : aucun | one_of | two_of ; Construction : of | genitif ;
%     Det (of) : aucun | the | a | this | these | two ; Forme : son | sons ; Number : sing | plur | sans ;
%     Possesseurs : noah | noah_lot | filippo

traits_nombre(sing, 'Number=Sing'). traits_nombre(plur, 'Number=Plur'). traits_nombre(sans, '_').

determinant(le, [m(det, 'Le', le, 'DET', 'Definite=Def|Number=Sing|PronType=Art', tete, det)]).
determinant(un, [m(det, 'Un', un, 'DET', 'Definite=Ind|Number=Sing|PronType=Art', tete, det)]).
determinant(ce, [m(det, 'Ce', ce, 'DET', 'Number=Sing|PronType=Dem', tete, det)]).
determinant(les, [m(det, 'Les', le, 'DET', 'Definite=Def|Number=Plur|PronType=Art', tete, det)]).
determinant(ces, [m(det, 'Ces', ce, 'DET', 'Number=Plur|PronType=Dem', tete, det)]).
determinant(des, [m(det, 'Des', un, 'DET', 'Definite=Ind|Number=Plur|PronType=Art', tete, det)]).
determinant(un_seul, [m(det, 'Un', un, 'DET', 'Definite=Ind|Number=Sing|PronType=Art', tete, det),
                      m(adj, seul, seul, 'ADJ', 'Number=Sing', tete, amod)]).
determinant(deux, [m(det, 'Deux', deux, 'NUM', '_', tete, nummod)]).
determinant(aucun, []).
% deux déterminants en désaccord (§ 7.5 : « aucun indice »)
determinant(le_les, [m(det, 'Le', le, 'DET', 'Definite=Def|Number=Sing|PronType=Art', tete, det),
                     m(det2, les, le, 'DET', 'Definite=Def|Number=Plur|PronType=Art', tete, det)]).
determinant(les_le, [m(det, 'Les', le, 'DET', 'Definite=Def|Number=Plur|PronType=Art', tete, det),
                     m(det2, le, le, 'DET', 'Definite=Def|Number=Sing|PronType=Art', tete, det)]).

partitif_fr(un_des, H, R, [m(det1, 'L\'', le, 'DET', 'Definite=Def|Number=Sing|PronType=Art', part, det),
                           m(part, un, un, 'PRON', 'Number=Sing', H, R)]).
partitif_fr(deux_des, H, R, [m(part, 'Deux', deux, 'PRON', '_', H, R)]).

% les mots d'une apposition à un ou deux noms propres : le nom est la racine, la tête de la phrase en dépend (appos)
appos_mots(aucun, [], 0, root) :- !.
appos_mots(Appos, Ms, ap, appos) :-
    noms_apposes(Appos, Ms0), append(Ms0, [m(virg, ',', ',', 'PUNCT', '_', tete_ou_part, punct)], Ms).
noms_apposes(sem, [m(ap, 'Sem', 'Sem', 'PROPN', '_', 0, root)]).
noms_apposes(shem, [m(ap, 'Shem', 'Shem', 'PROPN', '_', 0, root)]).
noms_apposes(sem_et_cham, [m(ap, 'Sem', 'Sem', 'PROPN', '_', 0, root), m(cc, et, et, 'CCONJ', '_', ap2, cc),
                           m(ap2, 'Cham', 'Cham', 'PROPN', '_', ap, conj)]).
noms_apposes(shem_et_ham, [m(ap, 'Shem', 'Shem', 'PROPN', '_', 0, root), m(cc, and, and, 'CCONJ', '_', ap2, cc),
                           m(ap2, 'Ham', 'Ham', 'PROPN', '_', ap, conj)]).

% la virgule d'une apposition dépend de la tête de la phrase apposée (la tête, ou le partitif)
rattacher(Cible, m(A, B, C, D, E, tete_ou_part, F), M) :- !, M = m(A, B, C, D, E, Cible, F).
rattacher(_, M, M).

% la suite « de Noé [et de Lot] » / « of Noah [and Lot] »
possesseur_fr(noe, [m(de, de, de, 'ADP', '_', x, case), m(x, 'Noé', 'Noé', 'PROPN', '_', tete, nmod)]).
possesseur_fr(filippe, [m(de, de, de, 'ADP', '_', x, case), m(x, 'Filippe', 'Filippe', 'PROPN', '_', tete, nmod)]).
possesseur_fr(noe_lot, Ms) :-
    possesseur_fr(noe, M0),
    append(M0, [m(cc2, et, et, 'CCONJ', '_', y, cc), m(de2, de, de, 'ADP', '_', y, case), m(y, 'Lot', 'Lot', 'PROPN', '_', x, conj)], Ms).
possesseur_en(X, Ms) :- nom_possesseur_en(X, N), !,
    Ms = [m(of, of, of, 'ADP', '_', x, case), m(x, N, N, 'PROPN', 'Number=Sing', tete, nmod)].
possesseur_en(noah_lot, Ms) :-
    possesseur_en(noah, M0), append(M0, [m(cc2, and, and, 'CCONJ', '_', y, cc), m(y, 'Lot', 'Lot', 'PROPN', 'Number=Sing', x, conj)], Ms).
nom_possesseur_en(noah, 'Noah'). nom_possesseur_en(filippo, 'Filippo').

% --- fr ------------------------------------------------------------------------------------------------------------------------
items(fr(Appos, Partitif, Det, Number, Poss), Texte, Items) :- !,
    traits_nombre(Number, Tr0),
    atom_concat('Gender=Masc|', Tr0, Tr1), ( Tr0 == '_' -> Tr = 'Gender=Masc' ; Tr = Tr1 ),
    possesseur_fr(Poss, PossMs),
    (   Partitif == aucun
    ->  appos_mots(Appos, Ap, HTete, RTete),
        (   Det == du
        ->  Pre = [m(det0, 'Le', le, 'DET', 'Definite=Def|Number=Sing|PronType=Art', p, det),
                   m(p, portrait, portrait, 'NOUN', 'Number=Sing', HTete, RTete),
                   mw(du, [m(dec, de, de, 'ADP', '_', tete, case), m(det, le, le, 'DET', 'Definite=Def|Number=Sing|PronType=Art', tete, det)])],
            HN = p, RN = nmod
        ;   Det == portrait_des
        ->  Pre = [m(det0, 'Le', le, 'DET', 'Definite=Def|Number=Sing|PronType=Art', p, det),
                   m(p, portrait, portrait, 'NOUN', 'Number=Sing', HTete, RTete),
                   mw(des, [m(dec, de, de, 'ADP', '_', tete, case), m(det, les, le, 'DET', 'Definite=Def|Number=Plur|PronType=Art', tete, det)])],
            HN = p, RN = nmod
        ;   determinant(Det, Pre), HN = HTete, RN = RTete
        ),
        append([Ap, Pre, [m(tete, fils, fils, 'NOUN', Tr, HN, RN)], PossMs, [m(point, '.', '.', 'PUNCT', '_', tete, punct)]], Items0)
    ;   appos_mots(Appos, Ap, HPart, RPart),
        partitif_fr(Partitif, HPart, RPart, Part),
        append([Ap, Part,
                [mw(des, [m(dec, de, de, 'ADP', '_', tete, case), m(det, les, le, 'DET', 'Definite=Def|Number=Plur|PronType=Art', tete, det)]),
                 m(tete, fils, fils, 'NOUN', Tr, part, nmod)],
                PossMs, [m(point, '.', '.', 'PUNCT', '_', part, punct)]], Items0)
    ),
    ( Partitif == aucun -> Cible = tete ; Cible = part ),
    maplist(rattacher(Cible), Items0, Items1),
    finir(Items1, Texte, Items).

% --- en ------------------------------------------------------------------------------------------------------------------------
items(en(Appos, Partitif, Construction, Det, Forme, Number, Poss), Texte, Items) :-
    traits_nombre(Number, Tr),
    ( Partitif == aucun -> appos_mots(Appos, Ap, HTete, RTete), Part = [], HN = HTete, RN = RTete, Cible = tete
    ;   appos_mots(Appos, Ap, HPart, RPart), partitif_en(Partitif, HPart, RPart, Part), HN = part, RN = nmod, Cible = part ),
    ( Partitif == aucun -> PartOf = [] ; PartOf = [m(ofp, of, of, 'ADP', '_', tete, case)] ),
    (   Construction == of
    ->  det_en(Det, DetMs), possesseur_en(Poss, PossMs),
        append([Ap, Part, PartOf, DetMs, [m(tete, Forme, son, 'NOUN', Tr, HN, RN)], PossMs], Items0)
    ;   nom_possesseur_en(Poss, NX),
        append([Ap, Part, PartOf,
                [m(x, NX, NX, 'PROPN', 'Number=Sing', tete, 'nmod:poss'), m(gen, '\'s', '\'s', 'PART', '_', x, case),
                 m(tete, Forme, son, 'NOUN', Tr, HN, RN)]], Items0)
    ),
    ( Partitif == aucun -> PH = tete ; PH = part ),
    append(Items0, [m(point, '.', '.', 'PUNCT', '_', PH, punct)], Items1),
    maplist(rattacher(Cible), Items1, Items2),
    finir(Items2, Texte, Items).

partitif_en(one_of, H, R, [m(part, 'One', one, 'NUM', 'NumType=Card', H, R)]).
partitif_en(two_of, H, R, [m(part, 'Two', two, 'NUM', 'NumType=Card', H, R)]).

det_en(aucun, []).
det_en(the, [m(det, 'The', the, 'DET', 'Definite=Def|PronType=Art', tete, det)]).
det_en(a, [m(det, 'A', a, 'DET', 'Definite=Ind|PronType=Art', tete, det)]).
det_en(this, [m(det, 'This', this, 'DET', 'Number=Sing|PronType=Dem', tete, det)]).
det_en(these, [m(det, 'These', this, 'DET', 'Number=Plur|PronType=Dem', tete, det)]).
det_en(two, [m(det, 'Two', two, 'NUM', 'NumType=Card', tete, nummod)]).
det_en(this_these, [m(det, 'This', this, 'DET', 'Number=Sing|PronType=Dem', tete, det),
                    m(det2, 'these', this, 'DET', 'Number=Plur|PronType=Dem', tete, det)]).
det_en(these_this, [m(det, 'These', this, 'DET', 'Number=Plur|PronType=Dem', tete, det),
                    m(det2, 'this', this, 'DET', 'Number=Sing|PronType=Dem', tete, det)]).

% le texte : les mots de surface séparés par des espaces, sauf avant « , », « . », « 's » et après « L' » ; la majuscule
% initiale est à la première lettre de la phrase, les autres mots gardent leur écriture (les noms propres en ont une)
finir(Items0, Texte, Items) :-
    minuscules_hors_debut(Items0, Items),
    surfaces(Items, Ss), coller(Ss, Texte).
minuscules_hors_debut([I|Is], [I|Js]) :- maplist(minuscule_item, Is, Js).
minuscule_item(m(A, F0, B, C, D, E, G), m(A, F, B, C, D, E, G)) :- !,
    ( C \== 'PROPN' -> downcase_atom(F0, F) ; F = F0 ).
minuscule_item(mw(S, Ms0), mw(S, Ms)) :- maplist(minuscule_item, Ms0, Ms).
surfaces([], []).
surfaces([mw(S, _)|Is], [S|Ss]) :- !, surfaces(Is, Ss).
surfaces([m(_, F, _, _, _, _, _)|Is], [F|Ss]) :- surfaces(Is, Ss).
coller([S|Ss], T) :- foldl(coller_un, Ss, S, T).
coller_un(S, A0, A) :-
    (   ( memberchk(S, [',', '.', '\'s']) ; sub_atom(A0, _, _, 0, '\'') ) -> atom_concat(A0, S, A)
    ;   atomic_list_concat([A0, S], ' ', A) ).

langue_de(fr(_, _, _, _, _), fr).
langue_de(en(_, _, _, _, _, _, _), en).

% la clé de la forme que ce texte cite
cle_du_cas(fr(_, _, _, _, Poss), K) :- ( Poss == filippe -> K = 'FILS DE FILIPPE' ; K = 'FILS DE NOE' ).
cle_du_cas(en(_, _, of, _, Forme, _, Poss), K) :- !,
    nom_possesseur_en(Poss0, N), ( Poss == noah_lot -> Poss0 = noah ; Poss0 = Poss ), !,
    upcase_atom(Forme, F), upcase_atom(N, U), atomic_list_concat([F, ' OF ', U], K).
cle_du_cas(en(_, _, genitif, _, Forme, _, _), K) :- upcase_atom(Forme, F), atomic_list_concat(['NOAH\'S ', F], K).

% lire(+Cas, +Options, -Faits, -Texte)
lire(Cas, Options, Faits, Texte) :-
    items(Cas, Texte, Items), !,
    conllu_de(Texte, Items, Conllu), conllu_phrases(Conllu, Phrases),
    langue_de(Cas, L), atom_string(Texte, T),
    once(interpretation:interpreter(T, L, description, 0, Phrases, Faits, Options)).

options_jonction([noms_relationnels(true)]).
options_branche([noms_relationnels(true), designation_relationnelle(true)]).

cle_lue(Nom, K) :- normaliser_nom(Nom, K0), atomic_list_concat(Ps, '’', K0), atomic_list_concat(Ps, '\'', K).
noms_de_la_cle(Faits, K, Ids) :- findall(A, ( member(nom(A, _, N, _), Faits), cle_lue(N, K) ), Ids).

% lu_avec(+Lexique, +Cas, -Faits, -Texte) : les faits du chemin de la jonction
lu_avec(Lex, Cas, Faits, Texte) :- lexique(Lex), options_jonction(O), lire(Cas, O, Faits, Texte).

% joint(+Cas, +Nombres) : le lecteur donne au texte le nom relationnel du cas ; non_joint : il ne le donne pas
joint(Cas, Nombres) :-
    lu_avec(Nombres, Cas, Fs, T), cle_du_cas(Cas, K), noms_de_la_cle(Fs, K, Ids),
    ( Ids = [_] -> true ; format(user_error, "« ~w » (~w, ~q) : nom ~w attendu une fois, trouvé ~q~n", [T, Nombres, Cas, K, Ids]), fail ).
non_joint(Cas, Nombres) :-
    lu_avec(Nombres, Cas, Fs, T), cle_du_cas(Cas, K), noms_de_la_cle(Fs, K, Ids),
    ( Ids == [] -> true ; format(user_error, "« ~w » (~w, ~q) : nom ~w donné à tort~n", [T, Nombres, Cas, K]), fail ).

% ================================================================================================================================
% Les cas de la table. attendu(Id, Cas) : `non_joint` quand la clé n'a que pluriel ; `joint` : la règle ne retire rien
% ================================================================================================================================
% --- français, singulier ou partitif : la clé au pluriel seul ne joint pas
sg_ou_partitif(fr_un, fr(aucun, aucun, un, sing, noe)).                         % déterminant
sg_ou_partitif(fr_le, fr(aucun, aucun, le, sing, noe)).
sg_ou_partitif(fr_ce, fr(aucun, aucun, ce, sing, noe)).
sg_ou_partitif(fr_un_seul, fr(aucun, aucun, un_seul, sing, noe)).
sg_ou_partitif(fr_du_fils, fr(aucun, aucun, du, sing, noe)).                    % « du » = de le
sg_ou_partitif(fr_un_number_contraire, fr(aucun, aucun, un, plur, noe)).        % le déterminant l'emporte
sg_ou_partitif(fr_le_number_contraire, fr(aucun, aucun, le, plur, noe)).
sg_ou_partitif(fr_un_sans_number, fr(aucun, aucun, un, sans, noe)).
sg_ou_partitif(fr_sem_apposition, fr(sem, aucun, aucun, sing, noe)).            % apposition à un nom propre non coordonné
sg_ou_partitif(fr_sem_apposition_number_pluriel, fr(sem, aucun, aucun, plur, noe)).   % l'apposition précède Number (« fils »)
sg_ou_partitif(fr_sem_apposition_sans_number, fr(sem, aucun, aucun, sans, noe)).
sg_ou_partitif(fr_sem_le_fils, fr(sem, aucun, le, sing, noe)).
sg_ou_partitif(fr_sem_determinants_en_desaccord, fr(sem, aucun, le_les, sing, noe)).   % aucun indice : l'apposition
sg_ou_partitif(fr_un_des, fr(aucun, un_des, aucun, plur, noe)).                 % le partitif l'emporte sur un pluriel
sg_ou_partitif(fr_deux_des, fr(aucun, deux_des, aucun, plur, noe)).
sg_ou_partitif(fr_sem_un_des, fr(sem, un_des, aucun, plur, noe)).
sg_ou_partitif(fr_un_des_sans_number, fr(aucun, un_des, aucun, sans, noe)).
% --- anglais
sg_ou_partitif(en_a_son, en(aucun, aucun, of, a, son, sing, noah)).
sg_ou_partitif(en_the_son, en(aucun, aucun, of, the, son, sing, noah)).         % « the » ne porte pas de nombre : Number
sg_ou_partitif(en_son_nu, en(aucun, aucun, of, aucun, son, sing, noah)).
sg_ou_partitif(en_shem_son_of, en(shem, aucun, of, aucun, son, sing, noah)).
sg_ou_partitif(en_noahs_son, en(aucun, aucun, genitif, aucun, son, sing, noah)).
sg_ou_partitif(en_shem_noahs_son, en(shem, aucun, genitif, aucun, son, sing, noah)).
sg_ou_partitif(en_this_son_contraire, en(aucun, aucun, of, this, son, plur, noah)).   % « this » l'emporte sur Number=Plur
sg_ou_partitif(en_one_of_noahs_sons, en(aucun, one_of, genitif, aucun, sons, plur, noah)).
sg_ou_partitif(en_one_of_the_sons, en(aucun, one_of, of, the, sons, plur, noah)).
sg_ou_partitif(en_two_of_the_sons, en(aucun, two_of, of, the, sons, plur, noah)).
sg_ou_partitif(en_two_of_noahs_sons, en(aucun, two_of, genitif, aucun, sons, plur, noah)).
sg_ou_partitif(en_shem_one_of_noahs_sons, en(shem, one_of, genitif, aucun, sons, plur, noah)).

sg_ou_partitif(en_determinants_en_desaccord_son, en(aucun, aucun, of, this_these, son, sing, noah)).  % Number décide
sg_ou_partitif(en_determinants_en_desaccord_son_2, en(aucun, aucun, of, these_this, son, sing, noah)).

% --- le pluriel et l'indécidable : la jonction a lieu (même avec la clé au pluriel seul)
pluriel_ou_indecidable(fr_les, fr(aucun, aucun, les, plur, noe)).
pluriel_ou_indecidable(fr_les_number_contraire, fr(aucun, aucun, les, sing, noe)).    % le déterminant l'emporte
pluriel_ou_indecidable(fr_ces, fr(aucun, aucun, ces, plur, noe)).
pluriel_ou_indecidable(fr_des_article, fr(aucun, aucun, des, sing, noe)).
pluriel_ou_indecidable(fr_portrait_des, fr(aucun, aucun, portrait_des, sing, noe)).   % « des » = de les
pluriel_ou_indecidable(fr_sem_et_cham, fr(sem_et_cham, aucun, aucun, sing, noe)).     % apposition à des noms coordonnés
pluriel_ou_indecidable(fr_sem_et_cham_sans_number, fr(sem_et_cham, aucun, aucun, sans, noe)).
pluriel_ou_indecidable(fr_sem_et_cham_les, fr(sem_et_cham, aucun, les, plur, noe)).
pluriel_ou_indecidable(fr_number_pluriel_nu, fr(aucun, aucun, aucun, plur, noe)).
pluriel_ou_indecidable(fr_indecidable, fr(aucun, aucun, aucun, sans, noe)).           % rien ne décide
% graphie invariable, ni déterminant ni apposition : le trait Number ne décide pas (« Fils de Noé. »)
pluriel_ou_indecidable(fr_fils_nu_number_singulier, fr(aucun, aucun, aucun, sing, noe)).
pluriel_ou_indecidable(fr_deux_fils_number_singulier, fr(aucun, aucun, deux, sing, noe)).
pluriel_ou_indecidable(fr_determinants_en_desaccord, fr(aucun, aucun, le_les, sing, noe)).
pluriel_ou_indecidable(fr_determinants_en_desaccord_2, fr(aucun, aucun, les_le, sing, noe)).
pluriel_ou_indecidable(en_determinants_en_desaccord_sons, en(aucun, aucun, of, this_these, sons, plur, noah)).
pluriel_ou_indecidable(fr_deux_fils, fr(aucun, aucun, deux, plur, noe)).              % numéral sans déterminant
pluriel_ou_indecidable(fr_deux_fils_sans_number, fr(aucun, aucun, deux, sans, noe)).
pluriel_ou_indecidable(fr_coordination_des_possesseurs, fr(aucun, aucun, les, plur, noe_lot)).   % limite déclarée
pluriel_ou_indecidable(en_the_sons, en(aucun, aucun, of, the, sons, plur, noah)).
pluriel_ou_indecidable(en_noahs_sons, en(aucun, aucun, genitif, aucun, sons, plur, noah)).
pluriel_ou_indecidable(en_sons_nu, en(aucun, aucun, of, aucun, sons, plur, noah)).
pluriel_ou_indecidable(en_sons_sans_number, en(aucun, aucun, of, aucun, sons, sans, noah)).
pluriel_ou_indecidable(en_two_sons, en(aucun, aucun, of, two, sons, plur, noah)).
pluriel_ou_indecidable(en_these_contraire, en(aucun, aucun, of, these, sons, sing, noah)).   % « these » l'emporte
pluriel_ou_indecidable(en_shem_et_ham, en(shem_et_ham, aucun, of, aucun, sons, plur, noah)).
pluriel_ou_indecidable(en_coordination_des_possesseurs, en(aucun, aucun, of, the, sons, plur, noah_lot)).  % limite déclarée

% --- notation au singulier (et cas inverse, non traité) : la jonction a lieu
notation_singuliere(fr_le_fils_de_filippe, fr(aucun, aucun, le, sing, filippe)).
notation_singuliere(fr_un_fils_de_filippe, fr(aucun, aucun, un, sing, filippe)).
notation_singuliere(fr_sem_fils_de_filippe, fr(sem, aucun, aucun, sing, filippe)).
notation_singuliere(fr_un_des_fils_de_filippe, fr(aucun, un_des, aucun, plur, filippe)).
notation_singuliere(fr_les_fils_de_filippe, fr(aucun, aucun, les, plur, filippe)).          % inverse : non traité (limite)
notation_singuliere(en_the_son_of_filippo, en(aucun, aucun, of, the, son, sing, filippo)).
notation_singuliere(en_one_of_the_sons_of_filippo, en(aucun, one_of, of, the, sons, plur, filippo)).

% ================================================================================================================================
:- begin_tests(rp_nombre_analyses).
% le harnais : les textes engendrés sont ceux attendus, et les positions de l'analyse les relisent (mot composé compris)
test(textes, [forall(member(C-T, [ fr(aucun, aucun, un, sing, noe)-'Un fils de Noé.',
                                   fr(sem, aucun, aucun, sing, noe)-'Sem, fils de Noé.',
                                   fr(sem_et_cham, aucun, aucun, sing, noe)-'Sem et Cham, fils de Noé.',
                                   fr(aucun, un_des, aucun, plur, noe)-'L\'un des fils de Noé.',
                                   en(shem, one_of, genitif, aucun, sons, plur, noah)-'Shem, one of Noah\'s sons.',
                                   en(aucun, two_of, of, the, sons, plur, noah)-'Two of the sons of Noah.' ]))]) :-
    items(C, Texte, _), assertion(Texte == T).
test(mot_compose_lu) :-
    items(fr(aucun, un_des, aucun, plur, noe), T, I), conllu_de(T, I, C), conllu_phrases(C, [phrase(Ms)]),
    assertion(( member(mot(_, de, _, 'ADP', _, _, _, D, F), Ms), member(mot(_, les, _, 'DET', _, _, _, D, F), Ms), D >= 0 )).
:- end_tests(rp_nombre_analyses).

% ================================================================================================================================
% § 7.5, la règle : positif (pluriel : la jonction a lieu), négatif (singulier, partitif : elle n'a pas lieu), limites
:- begin_tests(rp_nombre_lecteur, [cleanup(retirer_lexique)]).
test(singulier_ou_partitif_ne_joint_pas, [forall(sg_ou_partitif(Id, C))]) :-
    assertion(Id \== x), non_joint(C, [pluriel]).
% jumeau, non-vacuité : le même texte est joint quand la clé n'est pas soumise à la règle
test(jumeau_cle_aux_deux_nombres, [forall(sg_ou_partitif(Id, C))]) :-
    assertion(Id \== x), joint(C, [pluriel, singulier]).
test(pluriel_ou_indecidable_joint, [forall(pluriel_ou_indecidable(Id, C))]) :-
    assertion(Id \== x), joint(C, [pluriel]).
% la règle juge chaque mention, et non le texte entier : « le fils de Noé et les fils de Noé » : le seul pluriel est nommé
test(deux_mentions_chacune_jugee) :-
    lexique([pluriel]),
    T = 'Le fils de Noé et les fils de Noé.',
    Items = [ m(d1, 'Le', le, 'DET', 'Number=Sing', a, det), m(a, fils, fils, 'NOUN', 'Number=Sing', 0, root),
              m(de1, de, de, 'ADP', '_', x1, case), m(x1, 'Noé', 'Noé', 'PROPN', '_', a, nmod),
              m(cc, et, et, 'CCONJ', '_', b, cc), m(d2, les, le, 'DET', 'Number=Plur', b, det),
              m(b, fils, fils, 'NOUN', 'Number=Plur', a, conj), m(de2, de, de, 'ADP', '_', x2, case),
              m(x2, 'Noé', 'Noé', 'PROPN', '_', b, nmod), m(p, '.', '.', 'PUNCT', '_', a, punct) ],
    conllu_de(T, Items, C), conllu_phrases(C, Ph), options_jonction(O), atom_string(T, S),
    once(interpretation:interpreter(S, fr, description, 0, Ph, Fs, O)),
    findall(P, ( member(nom(_, E, N, _), Fs), cle_lue(N, 'FILS DE NOE'), member(entite(E, _, Pid), Fs),
                 member(passage(Pid, P, _), Fs) ), Ps),
    once(sub_atom(T, Deuxieme, _, _, 'les fils')), Attendu is Deuxieme + 4,
    assertion(Ps == [Attendu]).
% la règle se lit clé par clé : deux notations dans le même texte, une au pluriel, une au singulier
test(nombre_par_cle) :-
    poser_lexique(['FILS DE NOE'-[pluriel], 'FILS DE FILIPPE'-[singulier]]),
    options_jonction(O),
    lire(fr(aucun, aucun, le, sing, noe), O, F1, _), noms_de_la_cle(F1, 'FILS DE NOE', I1), assertion(I1 == []),
    lire(fr(aucun, aucun, le, sing, filippe), O, F2, _), noms_de_la_cle(F2, 'FILS DE FILIPPE', I2), assertion(I2 = [_]).
:- end_tests(rp_nombre_lecteur).

% ================================================================================================================================
% § 7.5, « Nombre de la notation » et limites déclarées : la règle ne s'applique qu'à une clé qui n'a que pluriel
:- begin_tests(rp_nombre_limites, [cleanup(retirer_lexique)]).
test(notation_au_singulier_jointe, [forall(notation_singuliere(Id, C))]) :-
    assertion(Id \== x), joint(C, [singulier]).
test(cle_aux_deux_nombres_jointe, [forall(sg_ou_partitif(Id, C))]) :-
    assertion(Id \== x), joint(C, [singulier, pluriel]).
test(cle_indecidable_jointe,
     [forall(( member(Ns, [[indecidable], [pluriel, indecidable], [singulier, indecidable]]),
               member(Id-C, [un-fr(aucun, aucun, un, sing, noe), un_des-fr(aucun, un_des, aucun, plur, noe),
                             son-en(aucun, aucun, of, a, son, sing, noah),
                             one_of-en(aucun, one_of, genitif, aucun, sons, plur, noah)]) ))]) :-
    assertion(Id \== x), joint(C, Ns).
:- end_tests(rp_nombre_limites).

% ================================================================================================================================
% § 7.5, « Retrait pur » : la règle n'ôte que l'assertion de nom relationnel et ce qui la qualifie ; rien sans l'option
% ================================================================================================================================
% retrait_pur(+F0, +F1) : F0 (sans la règle), F1 (avec) : F1 est F0 moins les faits du nom K
retrait_pur(F0, F1, K) :-
    subtract_exact(F1, F0, Ajoutes), subtract_exact(F0, F1, Retires),
    findall(A-P, ( member(nom(A, _, N, P), Retires), cle_lue(N, K) ), APs), pairs_keys_values(APs, As, Ps),
    Ajoutes == [], As \== [],
    forall(member(T, Retires), du_nom(T, As, Ps, F1)).
subtract_exact(A, B, C) :- exclude(present_dans(B), A, C).
present_dans(B, X) :- member(Y, B), Y == X, !.
du_nom(passage(P, _, _), _, Ps, F1) :- !, memberchk(P, Ps), \+ ( member(T, F1), T \= passage(_, _, _), cite(T, P) ).
du_nom(T, As, _, _) :- compound(T), arg(1, T, A), memberchk(A, As).
cite(T, X) :- T == X, !.
cite(T, X) :- compound(T), T =.. [_|As], member(A, As), cite(A, X), !.

:- begin_tests(rp_nombre_retrait, [cleanup(retirer_lexique)]).
test(seul_le_nom_relationnel_est_retire, [forall(sg_ou_partitif(Id, C))]) :-
    cle_du_cas(C, K),
    lu_avec([pluriel, singulier], C, F0, _), lu_avec([pluriel], C, F1, T),
    ( retrait_pur(F0, F1, K) -> true
    ; format(user_error, "« ~w » (~w) : pas un retrait pur~nsans la règle ~q~navec ~q~n", [T, Id, F0, F1]), fail ).
% et le résultat est exactement celui d'un lexique qui n'a pas la clé
test(identique_au_lexique_sans_cle, [forall(sg_ou_partitif(Id, C))]) :-
    lu_avec([pluriel], C, F1, T), lu_avec(sans_cle, C, F2, _),
    ( F1 == F2 -> true ; format(user_error, "« ~w » (~w) : diffère du lexique sans clé~n", [T, Id]), fail ).
% négatif : quand la règle ne joue pas, rien ne change du tout
test(pluriel_inchange, [forall(pluriel_ou_indecidable(Id, C))]) :-
    assertion(Id \== x), lu_avec([pluriel, singulier], C, F0, _), lu_avec([pluriel], C, F1, _), assertion(F0 == F1).
% rien ne change sans l'option noms_relationnels, quel que soit le lexique
test(sans_l_option_rien_ne_change,
     [forall(( sg_ou_partitif(Id, C) ; pluriel_ou_indecidable(Id, C) ; notation_singuliere(Id, C) ))]) :-
    lexique(sans_cle), lire(C, [], F0, _),
    lexique([pluriel]), lire(C, [], F1, _),
    lexique([pluriel, singulier]), lire(C, [], F2, _),
    assertion(Id \== x), assertion(F0 == F1), assertion(F0 == F2).
% le détecteur de retrait pur voit un ajout, une perte étrangère au nom et l'absence de retrait
test(detecteur_de_retrait_pur) :-
    N = nom(n1, e1, 'FILS DE NOE', p1),
    assertion(retrait_pur([a(x), N, polarite(n1, pos), passage(p1, 0, 3)], [a(x)], 'FILS DE NOE')),
    assertion(\+ retrait_pur([a(x), N], [a(x), b(y)], 'FILS DE NOE')),
    assertion(\+ retrait_pur([a(x), N], [], 'FILS DE NOE')),
    assertion(\+ retrait_pur([a(x), N], [a(x), N], 'FILS DE NOE')).
:- end_tests(rp_nombre_retrait).

% ================================================================================================================================
% § 7.5, invariant I-P7 : « Pour une notation relationnelle au pluriel, un texte dont la seule mention est au singulier ou
% partitive ne la désigne ni par la jonction ni par la branche. » La branche (P-5, Q-1, P-7) demande à la tête un pluriel, une
% détermination et pas de partitif. « Un seul code dit ce qu'est un partitif. »
% ================================================================================================================================
lu_branche(C, Fs, T) :- lexique([pluriel]), options_branche(O), lire(C, O, Fs, T).
% la tête de la relation qui porte le possesseur
tete_de_relation(Fs, E) :- member(entite(E, L, _), Fs), memberchk(L, [fils, son]), memberchk(relation(_, E, _, _, _), Fs), !.
branche_admise(Fs, E) :-
    memberchk(nombre_grammatical(E, pluriel), Fs), memberchk(determination(E, _), Fs),
    \+ memberchk(quantification(E, partitif), Fs).

% trait_expose(+Cas, -T) : le nombre_grammatical attendu sur la tête. Absent sans trait Number, et quand le déterminant qui porte
% un nombre le contredit (§ 7.5, « La même lecture pour la branche ») ; sinon le trait est exposé (P-5). Avec des déterminants en
% désaccord, la spécification ne dit pas ce qui est exposé : non jugé (non_juge).
trait_expose(C, T) :-
    (   determinants_en_desaccord(C) -> T = non_juge
    ;   trait_du_cas(C, Trait), nombre_du_trait(Trait, N), N \== indecidable,
        \+ ( determinant_de_la_tete(C, D), nombre_du_determinant(D, N2), N2 \== N ) -> T = N
    ;   T = absent ).
trait_du_cas(fr(_, _, _, T, _), T).
trait_du_cas(en(_, _, _, _, _, T, _), T).
determinant_de_la_tete(fr(_, P, D0, _, _), D) :- ( P == aucun -> D = D0 ; D = les ).     % « des » = de les
determinant_de_la_tete(en(_, _, _, D, _, _, _), D).
determinants_en_desaccord(C) :- determinant_de_la_tete(C, D), memberchk(D, [le_les, les_le, this_these, these_this]).
sans_number(fr(A, P, D, _, X), fr(A, P, D, sans, X)).
sans_number(en(A, P, C, D, F, _, X), en(A, P, C, D, F, sans, X)).

% les contradictions entre le déterminant et le trait, dans les deux sens
contredit(le_fils_lu_pluriel, fr(aucun, aucun, le, plur, noe)).
contredit(un_fils_lu_pluriel, fr(aucun, aucun, un, plur, noe)).
contredit(du_fils_lu_pluriel, fr(aucun, aucun, du, plur, noe)).
contredit(les_fils_lu_singulier, fr(aucun, aucun, les, sing, noe)).
contredit(ces_fils_lu_singulier, fr(aucun, aucun, ces, sing, noe)).
contredit(this_son_lu_pluriel, en(aucun, aucun, of, this, son, plur, noah)).
contredit(these_sons_lu_singulier, en(aucun, aucun, of, these, sons, sing, noah)).
% sans contradiction : le fait reste exposé
non_contredit(le_fils, fr(aucun, aucun, le, sing, noe), singulier).
non_contredit(les_fils, fr(aucun, aucun, les, plur, noe), pluriel).
non_contredit(fils_nu_singulier, fr(aucun, aucun, aucun, sing, noe), singulier).
non_contredit(fils_nu_pluriel, fr(aucun, aucun, aucun, plur, noe), pluriel).
non_contredit(this_son, en(aucun, aucun, of, this, son, sing, noah), singulier).
non_contredit(these_sons, en(aucun, aucun, of, these, sons, plur, noah), pluriel).
non_contredit(the_son, en(aucun, aucun, of, the, son, sing, noah), singulier).
non_contredit(the_sons, en(aucun, aucun, of, the, sons, plur, noah), pluriel).

nombres_exposes(Fs, E, Ns) :- findall(N, member(nombre_grammatical(E, N), Fs), Ns).

est_partitif(fr(_, P, _, _, _)) :- P \== aucun.
est_partitif(en(_, P, _, _, _, _, _)) :- P \== aucun.

:- begin_tests(rp_nombre_branche, [setup(poser_ressources_inertes), cleanup((retirer_lexique, retirer_ressources_inertes))]).
test(ni_jonction_ni_branche, [forall(sg_ou_partitif(Id, C))]) :-
    assertion(Id \== x), lu_branche(C, Fs, T), cle_du_cas(C, K),
    noms_de_la_cle(Fs, K, Ids), ( Ids == [] -> true ; format(user_error, "« ~w » : jonction~n", [T]), fail ),
    (   tete_de_relation(Fs, E), branche_admise(Fs, E) -> format(user_error, "« ~w » : la branche admet la tête~n", [T]), fail
    ;   true ).
% un trait Number contredit par le déterminant n'est pas exposé, et rien d'autre ne change : les faits sont ceux du même texte
% sans trait Number (le lexique, avec ou sans la clé, n'y est pour rien)
test(trait_contredit_non_expose, [forall(( contredit(Id, C), member(Lex, [[pluriel], sans_cle]) ))]) :-
    sans_number(C, C0),
    lexique(Lex), options_branche(O), lire(C, O, F1, T), lire(C0, O, F0, _),
    assertion(tete_de_relation(F1, _)), tete_de_relation(F1, E), nombres_exposes(F1, E, Ns),
    ( Ns == [] -> true ; format(user_error, "~w « ~w » : nombre_grammatical ~q exposé~n", [Id, T, Ns]), fail ),
    ( F1 == F0 -> true ; format(user_error, "~w « ~w » : diffère du texte sans Number~n~q~n~q~n", [Id, T, F0, F1]), fail ).
test(trait_non_contredit_expose, [forall(non_contredit(Id, C, N))]) :-
    lu_branche(C, Fs, T), assertion(tete_de_relation(Fs, _)), tete_de_relation(Fs, E), nombres_exposes(Fs, E, Ns),
    ( Ns == [N] -> true ; format(user_error, "~w « ~w » : nombre_grammatical ~q, attendu ~w~n", [Id, T, Ns, N]), fail ).
% le partitif est le même pour la branche (quantification/2) et pour la jonction : tout texte que la jonction écarte pour
% partitif le porte
test(partitif_commun_a_la_branche_et_a_la_jonction, [forall(( sg_ou_partitif(Id, C), est_partitif(C) ))]) :-
    assertion(Id \== x),
    lu_branche(C, Fs, T), cle_du_cas(C, K), noms_de_la_cle(Fs, K, Ids),
    assertion(tete_de_relation(Fs, _)),
    tete_de_relation(Fs, E),
    ( Ids == [], memberchk(quantification(E, partitif), Fs) -> true
    ; format(user_error, "« ~w » : nom ~q, faits de la tête sans partitif ou jonction~n", [T, Ids]), fail ).
% jumeau positif : le pluriel défini est admis par les deux chemins (le négatif n'est pas vrai à vide)
test(pluriel_defini_admis_par_les_deux,
     [forall(member(C, [ fr(aucun, aucun, les, plur, noe), en(aucun, aucun, of, the, sons, plur, noah) ]))]) :-
    lu_branche(C, Fs, _), cle_du_cas(C, K), noms_de_la_cle(Fs, K, Ids), assertion(Ids = [_]),
    assertion(tete_de_relation(Fs, _)), tete_de_relation(Fs, E), assertion(branche_admise(Fs, E)).
:- end_tests(rp_nombre_branche).

% ================================================================================================================================
% § 7.5, « Graphie invariable » : « En français, une tête dont la forme est égale au lemme et finit par s, x ou z. L'anglais n'en a
% pas parmi les noms relationnels. » Produit complet tête x déterminants x Number, sans apposition, lexique au pluriel seul.
% ================================================================================================================================
%   tete(Langue, Forme, Lemme, Cle, DetSingulier, DetPluriel)
tete(fr, 'Fils', fils, 'FILS DE NOE', 'Le', 'Les').
tete(fr, 'Époux', 'époux', 'EPOUX DE NOE', 'Cet', 'Ces').          % invariable en x
tete(fr, 'Fille', fille, 'FILLE DE NOE', 'La', 'Les').              % forme égale au lemme, mais ne finit pas par s, x, z
tete(fr, 'Filles', fille, 'FILLES DE NOE', 'La', 'Les').            % finit par s, mais diffère du lemme
tete(en, 'Son', son, 'SON OF NOAH', 'This', 'These').
tete(en, 'Sons', son, 'SONS OF NOAH', 'This', 'These').

invariable(fr, Forme, Lemme) :- downcase_atom(Forme, Lemme), sub_atom(Lemme, _, 1, 0, C), memberchk(C, [s, x, z]).

liste_det(aucun, []).          liste_det(sg, [sing]).          liste_det(pl, [plur]).
liste_det(sg_pl, [sing, plur]). liste_det(pl_sg, [plur, sing]).

graphie_attendue(L, Fo, Le, Dets, Number, N) :-
    (   Dets = [D] -> nombre_du_trait(D, N)
    ;   invariable(L, Fo, Le) -> N = indecidable
    ;   nombre_du_trait(Number, N) ).

items_tete(L, Fo, Le, DetS, DetP, Dets, Number, Texte, Items) :-
    traits_nombre(Number, Tr),
    det_mots(Dets, L, DetS, DetP, 1, DetMs),
    ( L == fr -> Pr = m(m, de, de, 'ADP', '_', x, case), X = 'Noé' ; Pr = m(m, of, of, 'ADP', '_', x, case), X = 'Noah' ),
    % « Voici » / « Here » : la tête n'ouvre pas la phrase (une majuscule initiale la ferait lire comme un nom propre)
    ( L == fr -> V = 'Voici' ; V = 'Here' ),
    append([m(v, V, V, 'VERB', '_', 0, root)|DetMs],
           [m(tete, Fo, Le, 'NOUN', Tr, v, obj), Pr, m(x, X, X, 'PROPN', '_', tete, nmod),
            m(point, '.', '.', 'PUNCT', '_', v, punct)], Items0),
    finir(Items0, Texte, Items).
det_mots([], _, _, _, _, []).
det_mots([N|Ns], L, DS, DP, K, [m(Id, F, Lemme, 'DET', Tr, tete, det)|Ms]) :-
    atom_concat(det, K, Id), ( N == sing -> F = DS ; F = DP ),
    ( L == fr -> Lemme = le ; Lemme = this ), traits_nombre(N, Tr),
    K1 is K + 1, det_mots(Ns, L, DS, DP, K1, Ms).

lire_tete(L, Items, Texte, Nombres, Cle, Options, Fs) :-
    poser_lexique([Cle-Nombres]),
    conllu_de(Texte, Items, Conllu), conllu_phrases(Conllu, Phrases), atom_string(Texte, T),
    once(interpretation:interpreter(T, L, description, 0, Phrases, Fs, Options)).

cas_graphie(L, Fo, Le, Cle, DetS, DetP, IdDet, Dets, Number) :-
    tete(L, Fo, Le, Cle, DetS, DetP), liste_det(IdDet, Dets), member(Number, [sing, plur, sans]).

:- begin_tests(rp_nombre_graphie, [cleanup(retirer_lexique)]).
test(graphie_et_nombre, [forall(cas_graphie(L, Fo, Le, Cle, DetS, DetP, IdDet, Dets, Number))]) :-
    assertion(IdDet \== x),
    items_tete(L, Fo, Le, DetS, DetP, Dets, Number, Texte, Items), options_jonction(O),
    % non-vacuité : la forme est citée quand la règle ne joue pas, et c'est la jonction qui la cite
    lire_tete(L, Items, Texte, [pluriel, singulier], Cle, O, F0), noms_de_la_cle(F0, Cle, I0), assertion(I0 = [_]),
    lire_tete(L, Items, Texte, [pluriel], 'CLE ABSENTE', O, F2), noms_de_la_cle(F2, Cle, I2), assertion(I2 == []),
    lire_tete(L, Items, Texte, [pluriel], Cle, O, F1), noms_de_la_cle(F1, Cle, I1),
    graphie_attendue(L, Fo, Le, Dets, Number, N),
    ( N == singulier -> Attendu = 0 ; Attendu = 1 ), length(I1, Lu),
    ( Lu == Attendu -> true
    ; format(user_error, "« ~w » Number ~w : ~w nom(s) ~w, attendu ~w~n", [Texte, Number, Lu, Cle, Attendu]), fail ).
:- end_tests(rp_nombre_graphie).

% ================================================================================================================================
% Générateur (la règle est générale) : cas composés au hasard ; l'oracle ci-dessous ne lit que la spécification
% ================================================================================================================================
% le déterminant qui porte un nombre (§ 7.5, 1) ; « the » n'en porte pas ; « a » n'est employé qu'avec Number=Sing ; deux
% déterminants en désaccord (le_les, this_these…) n'en donnent aucun
nombre_du_determinant(le, singulier).  nombre_du_determinant(un, singulier).  nombre_du_determinant(ce, singulier).
nombre_du_determinant(un_seul, singulier). nombre_du_determinant(du, singulier). nombre_du_determinant(this, singulier).
nombre_du_determinant(les, pluriel).   nombre_du_determinant(ces, pluriel).   nombre_du_determinant(des, pluriel).
nombre_du_determinant(portrait_des, pluriel). nombre_du_determinant(these, pluriel).

nombre_du_trait(sing, singulier). nombre_du_trait(plur, pluriel). nombre_du_trait(sans, indecidable).

% nombre_dans_le_texte(+Cas, -N) : premier indice qui décide. En français, toutes les têtes sont « fils » (graphie invariable) :
% déterminant ; apposition ; Number ne décide pas ; sinon indécidable. En anglais la graphie distingue les nombres : déterminant ;
% Number ; sinon indécidable.
nombre_dans_le_texte(fr(Appos, _, Det, _, _), N) :-
    (   nombre_du_determinant(Det, N0) -> N = N0
    ;   Appos == sem -> N = singulier
    ;   Appos == sem_et_cham -> N = pluriel
    ;   N = indecidable ).
nombre_dans_le_texte(en(_, _, _, Det, _, Number, _), N) :-
    ( nombre_du_determinant(Det, N0) -> N = N0 ; nombre_du_trait(Number, N) ).

joint_attendu(Nombres, C) :-
    (   Nombres \== [pluriel] -> true
    ;   \+ est_partitif(C), \+ nombre_dans_le_texte(C, singulier) ).

un_des(Xs, X) :- random_member(X, Xs).

tirer_cas(C) :- ( maybe(0.5) -> tirer_fr(C) ; tirer_en(C) ).
tirer_fr(fr(Appos, Part, Det, Number, Poss)) :-
    un_des([aucun, aucun, aucun, sem, sem_et_cham], Appos),
    un_des([aucun, aucun, aucun, un_des, deux_des], Part),
    un_des([noe, noe, noe, noe_lot, filippe], Poss),
    (   Part \== aucun -> Det = aucun                               % « des » = de les : le partitif porte son déterminant
    ;   Appos == sem_et_cham -> un_des([aucun, les, ces], Det)
    ;   Appos == sem -> un_des([aucun, le, un], Det)
    ;   un_des([aucun, aucun, le, un, ce, un_seul, du, les, ces, des, portrait_des, deux, le_les, les_le], Det)
    ),
    un_des([sing, plur, sans], Number).
tirer_en(en(Appos, Part, Constr, Det, Forme, Number, Poss)) :-
    un_des([aucun, aucun, shem, shem_et_ham], Appos),
    un_des([aucun, aucun, aucun, one_of, two_of], Part),
    un_des([of, of, genitif], Constr),
    (   Part \== aucun -> Forme = sons, Number = plur, ( Constr == of -> Det = the ; Det = aucun ),
        ( Constr == of -> un_des([noah, noah_lot, filippo], Poss) ; Poss = noah )
    ;   un_des([son, sons], Forme),
        ( Constr == genitif -> Det = aucun, Poss = noah ; un_des([noah, noah_lot, filippo], Poss), det_possible(Forme, Det) ),
        number_possible(Forme, Det, Number)
    ).
det_possible(son, D) :- un_des([aucun, the, a, this, this_these], D).
det_possible(sons, D) :- un_des([aucun, the, these, two, these_this], D).
% Number cohérent ou absent ; contraire seulement sous « this » et « these », qui décident
number_possible(son, this, N) :- !, un_des([sing, plur, sans], N).
number_possible(sons, these, N) :- !, un_des([sing, plur, sans], N).
number_possible(son, a, sing) :- !.
number_possible(son, _, N) :- !, un_des([sing, sans], N).
number_possible(sons, _, N) :- un_des([plur, sans], N).

un_cas(I, Graine) :-
    tirer_cas(C),
    un_des([[pluriel], [pluriel], [pluriel], [singulier], [pluriel, singulier], [indecidable], [pluriel, indecidable]], Ns),
    cle_du_cas(C, K),
    lu_avec(sans_cle, C, F2, T), lu_avec([pluriel, singulier], C, F0, _), lu_avec(Ns, C, F1, _),
    noms_de_la_cle(F1, K, Ids1), noms_de_la_cle(F0, K, Ids0),
    (   Ids0 = [_] -> true                                           % non-vacuité : le texte cite bien la forme
    ;   format(user_error, "graine ~w cas ~w : « ~w » (~q) ne joint pas même sans la règle~n", [Graine, I, T, C]), fail ),
    (   joint_attendu(Ns, C)
    ->  ( Ids1 = [_], F1 == F0 -> true
        ; format(user_error, "graine ~w cas ~w : « ~w » ~q ~q : joint attendu, noms ~q~n", [Graine, I, T, C, Ns, Ids1]), fail )
    ;   ( Ids1 == [], retrait_pur(F0, F1, K), F1 == F2 -> true
        ; format(user_error, "graine ~w cas ~w : « ~w » ~q ~q : non joint attendu (retrait pur), noms ~q~n", [Graine, I, T, C, Ns, Ids1]),
          fail )
    ).

campagne(Graine, N) :-
    set_random(seed(Graine)),
    findall(I, ( between(1, N, I), \+ un_cas(I, Graine) ), Echecs),
    length(Echecs, NE),
    format(user_error, "generateur rp_nombre : graine ~w, ~w cas, ~w echecs~n", [Graine, N, NE]),
    assertion(NE == 0).
% la même campagne pour la branche : le trait exposé, et I-P7 sur tout texte que la jonction doit écarter. Les déterminants en
% désaccord sont écartés (ce qui est exposé alors n'est pas fixé).
un_cas_branche(I, Graine) :-
    tirer_cas(C),
    (   determinants_en_desaccord(C) -> true
    ;   lu_branche(C, Fs, T),
        (   tete_de_relation(Fs, E) -> true ; format(user_error, "graine ~w cas ~w : « ~w » sans relation~n", [Graine, I, T]), fail ),
        trait_expose(C, Attendu), ( Attendu == absent -> Ns = [] ; Ns = [Attendu] ),
        nombres_exposes(Fs, E, Lus),
        (   Lus == Ns -> true
        ;   format(user_error, "graine ~w cas ~w : « ~w » ~q : nombre_grammatical ~q, attendu ~q~n", [Graine, I, T, C, Lus, Ns]), fail ),
        (   joint_attendu([pluriel], C) -> true
        ;   \+ branche_admise(Fs, E) -> true
        ;   format(user_error, "graine ~w cas ~w : « ~w » ~q : la branche admet la tête (I-P7)~n", [Graine, I, T, C]), fail )
    ).

campagne_branche(Graine, N) :-
    set_random(seed(Graine)),
    findall(I, ( between(1, N, I), \+ un_cas_branche(I, Graine) ), Echecs),
    length(Echecs, NE),
    format(user_error, "generateur rp_nombre (branche) : graine ~w, ~w cas, ~w echecs~n", [Graine, N, NE]),
    assertion(NE == 0).

graine_variable(G) :-
    (   getenv('OEDIPAMAAS_GRAINE_NOMBRE', A), A \== ''
    ->  ( atom_number(A, G), integer(G) -> true ; domain_error('OEDIPAMAAS_GRAINE_NOMBRE : un entier', A) )
    ;   get_time(T), G is truncate(T * 1000) mod 1000000 ),
    format(user_error, "OEDIPAMAAS_GRAINE_NOMBRE=~w~n", [G]).

nombre_de_cas(N) :- ( getenv('OEDIPAMAAS_CAS_NOMBRE', A), atom_number(A, N) -> true ; N = 400 ).

:- begin_tests(rp_nombre_generateur, [setup(poser_ressources_inertes), cleanup((retirer_lexique, retirer_ressources_inertes))]).
test(graine_fixee) :- nombre_de_cas(N), campagne(1101, N).
test(graine_variable) :- graine_variable(G), nombre_de_cas(N), campagne(G, N).
test(branche_graine_fixee) :- nombre_de_cas(N), campagne_branche(1101, N).
test(branche_graine_variable) :- graine_variable(G), nombre_de_cas(N), campagne_branche(G, N).
% le générateur couvre les deux attendus (sinon il serait vrai à vide)
test(le_tirage_couvre_les_deux_attendus) :-
    set_random(seed(1101)),
    findall(R, ( between(1, 200, _), tirer_cas(C), ( joint_attendu([pluriel], C) -> R = joint ; R = non_joint ) ), Rs),
    aggregate_all(count, member(joint, Rs), J), aggregate_all(count, member(non_joint, Rs), NJ),
    assertion(J > 40), assertion(NJ > 40).
:- end_tests(rp_nombre_generateur).

% ================================================================================================================================
% § 7.5 « Nombre de la notation » : le lexique construit par outils/noms_joints/construire_noms_joints.pl
% ================================================================================================================================
% Un Iconclass d'essai : des héros de légende (95A), dont les formes sont tirées des mots clés (R-P3).
%   notation(Code, LibelleEn, LibelleFr, MotsClesEn, MotsClesFr)
notation_essai('95A(ZORG\'S SONS)', '(story of) Zorg\'s sons', '(histoire de) les fils de Zorg', ['Zorg\'s sons'], ['fils de Zorg (les)']).
notation_essai('95A(ZORG\'S SON)', '(story of) the son of Zorg', '(histoire de) le fils de Zorg', [], ['fils de Zorg']).
notation_essai('95A(BLIK\'S DAUGHTERS)', '(story of) the daughters of Blik', '(histoire de) les filles de Blik',
               ['daughter of Blik'], []).
notation_essai('95A(BLIK\'S DAUGHTERS)1', 'childhood of the daughters of Blik', 'enfance des filles de Blik',
               [], ['filles de Blik (les)']).
notation_essai('95A(VUM\'S WIFE)', '(story of) the wife of Vum', '(histoire de) la femme de Vum', [], ['femme de Vum']).
notation_essai('95A(DRAL\'S CHILDREN)', '(story of) the children of Dral', '(histoire de) les enfants de Dral',
               [], ['enfants de Dral (les)']).
notation_essai('95A(MARTYRS OF QUIM)', '(story of) the martyrs of Quim', '(histoire de) les martyrs du Quim',
               ['Martyrs of Quim'], ['Martyrs du Quim']).
notation_essai('95A(AAA, SON OF ZIB)', '(story of) Aaa, son of Zib', '(histoire de) Aaa, fils de Zib', ['son of Zib'], []).

% les attendus (R-P3 pour les formes, § 7.5 pour le nombre : celui de la tête de R dans Kn)
attendu_lexique('ZORG\'S SONS', [pluriel]).          attendu_lexique('SONS OF ZORG', [pluriel]).
attendu_lexique('ZORG\'S SON', [singulier]).         attendu_lexique('SON OF ZORG', [singulier]).
attendu_lexique('FILS DE ZORG', [pluriel, singulier]).      % forme partagée par une notation au pluriel et une au singulier
attendu_lexique('BLIK\'S DAUGHTERS', [pluriel]).     attendu_lexique('DAUGHTERS OF BLIK', [pluriel]).
attendu_lexique('DAUGHTER OF BLIK', [pluriel]).      attendu_lexique('BLIK\'S DAUGHTER', [pluriel]).   % le nombre de Kn
attendu_lexique('FILLES DE BLIK', [pluriel]).        % mot clé d'une descendante (même nom : formes partagées)
attendu_lexique('VUM\'S WIFE', [singulier]).         attendu_lexique('WIFE OF VUM', [singulier]).
attendu_lexique('FEMME DE VUM', [singulier]).
attendu_lexique('DRAL\'S CHILDREN', [pluriel]).      attendu_lexique('CHILDREN OF DRAL', [pluriel]).    % pluriel irrégulier
attendu_lexique('ENFANTS DE DRAL', [pluriel]).
attendu_lexique('MARTYRS OF QUIM', [pluriel]).       attendu_lexique('QUIM\'S MARTYRS', [pluriel]).
attendu_lexique('MARTYRS DU QUIM', [pluriel]).
attendu_lexique('AAA, SON OF ZIB', [singulier]).     attendu_lexique('SON OF ZIB', [singulier]).
attendu_lexique('ZIB\'S SON', [singulier]).

noms_wn([son, daughter, child, wife, martyr]).
traductions_wn([son-fils, daughter-fille, child-enfant, wife-femme, martyr-martyr]).
exceptions_wn([children-child, wives-wife]).

apos(A, Q) :- format(atom(Q), '~q', [A]).

ecrire_fichier(F, Texte) :- setup_call_cleanup(open(F, write, S, [encoding(utf8)]), format(S, "~w", [Texte]), close(S)).

base_essai(Notations, Base) :-
    tmp_file(base_nombre, Base), make_directory(Base),
    with_output_to(string(I),
        ( format(":- module(iconclass, []).~n:- encoding(utf8).~n:- dynamic n/1, libelle/3, mot_cle/3, enfant/3, famille_cle/2, suffixe_cle/3.~n:- discontiguous n/1, libelle/3, mot_cle/3, enfant/3.~nn('95A(...)').~n"),
          forall(member(N-En-Fr-KE-KF, Notations), ecrire_notation(N, En, Fr, KE, KF)) )),
    directory_file_path(Base, 'iconclass.pl', FI), ecrire_fichier(FI, I),
    noms_wn(Ns), traductions_wn(Ts), exceptions_wn(Xs),
    with_output_to(string(W),
        ( format(":- module(wordnet, []).~n:- dynamic s/6, exc/3, lexfile/2, hyp/2, ins/2, der/4, per/4, mm/2, ms/2, mp/2, sim/2.~n"),
          forall(nth1(K, Ns, M), ( Id is 100000000 + K, format("s(~w, 1, ~q, n, 1, 5).~n", [Id, M]) )),
          forall(member(Forme-Lemme, Xs), format("exc(n, ~q, ~q).~n", [Forme, Lemme])) )),
    directory_file_path(Base, 'wordnet.pl', FW), ecrire_fichier(FW, W),
    with_output_to(string(R),
        ( format(":- module(ressources, []).~n:- encoding(utf8).~n:- dynamic wolf/2.~n"),
          forall(member(E-F, Ts), ( nth1(K, Ns, E), Id is 100000000 + K, format("wolf(~w, ~q).~n", [Id, F]) )) )),
    directory_file_path(Base, 'ressources.pl', FR), ecrire_fichier(FR, R),
    process_create(path(swipl), ['-g', "qcompile('iconclass.pl'), qcompile('wordnet.pl'), qcompile('ressources.pl')", '-t', halt],
                   [cwd(Base), environment(['LANG'='C.UTF-8', 'LC_ALL'='C.UTF-8']), process(P)]),
    process_wait(P, Statut), ( Statut == exit(0) -> true ; throw(error(base_essai(Statut), _)) ).

ecrire_notation(N, En, Fr, KE, KF) :-
    apos(N, Q), apos(En, QEn), apos(Fr, QFr),
    format("n(~w).~nlibelle(~w, en, ~w).~nlibelle(~w, fr, ~w).~n", [Q, Q, QEn, Q, QFr]),
    (   sub_atom(N, B, _, 0, Suite), sub_atom(N, 0, B, _, Parent), atom_concat(Parent, Suite, N), Suite == '1'
    ->  apos(Parent, QP) ; QP = '\'95A(...)\'' ),
    format("enfant(~w, ~w, 1).~n", [QP, Q]),
    forall(member(K, KE), ( apos(K, QK), format("mot_cle(~w, en, ~w).~n", [Q, QK]) )),
    forall(member(K, KF), ( apos(K, QK), format("mot_cle(~w, fr, ~w).~n", [Q, QK]) )).

construire(Base, Sortie) :-
    racine(R), directory_file_path(R, 'outils/noms_joints/construire_noms_joints.pl', C),
    process_create(path(swipl), [C, Base], [stderr(pipe(E)), environment(['LANG'='C.UTF-8', 'LC_ALL'='C.UTF-8']), process(P)]),
    set_stream(E, encoding(utf8)), read_string(E, _, Err), close(E),
    process_wait(P, Statut),
    ( Statut == exit(0) -> true ; format(user_error, "constructeur : ~w~n~w~n", [Statut, Err]), fail ),
    directory_file_path(Base, 'noms_joints_index.pl', Sortie).

lire_termes(F, Ts) :-
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_flux(S, Ts), close(S)).
lire_flux(S, Ts) :- read_term(S, T, []), ( T == end_of_file -> Ts = [] ; Ts = [T|R], lire_flux(S, R) ).

:- dynamic lexique_essai/1, dossier_essai/1.
construire_lexique_essai :-
    findall(N-En-Fr-KE-KF, notation_essai(N, En, Fr, KE, KF), Ns),
    base_essai(Ns, B), assertz(dossier_essai(B)),
    (   construire(B, F) -> lire_termes(F, Ts), assertz(lexique_essai(Ts)) ; assertz(lexique_essai(echec)) ).
detruire_lexique_essai :-
    forall(retract(dossier_essai(B)), delete_directory_and_contents(B)), retractall(lexique_essai(_)).

termes(Ts) :- lexique_essai(Ts), Ts \== echec.
cles_rel(Ks) :- termes(Ts), findall(K, member(nom_relationnel(K), Ts), K0), msort(K0, Ks).
nombres(K, Ns) :- termes(Ts), findall(N, member(nombre_relationnel(K, N), Ts), N0), msort(N0, Ns).

:- begin_tests(rp_nombre_lexique, [setup(construire_lexique_essai), cleanup(detruire_lexique_essai)]).
test(constructeur_reussit) :- assertion(termes(_)).
test(le_module_exporte_nombre_relationnel) :-
    termes(Ts), member((:- module(noms_joints_index, Es)), Ts), !,
    assertion(memberchk(nom_joint/1, Es)), assertion(memberchk(nom_relationnel/1, Es)),
    assertion(memberchk(nombre_relationnel/2, Es)).
% nom_relationnel/1 : les formes de R-P3, inchangées par le § 7.5
test(formes_relationnelles_inchangees) :-
    cles_rel(Ks), findall(K, attendu_lexique(K, _), A0), msort(A0, A), assertion(Ks == A).
test(nombre_de_chaque_forme, [forall(attendu_lexique(K, Ns))]) :-
    nombres(K, Lus), msort(Ns, Attendus),
    ( Lus == Attendus -> true ; format(user_error, "~w : nombres ~q, attendus ~q~n", [K, Lus, Attendus]), fail ).
% un fait par couple attesté ; aucun nombre d'une clé qui n'est pas un nom relationnel ; valeurs du contrat
test(un_fait_par_couple) :-
    termes(Ts), findall(K-N, member(nombre_relationnel(K, N), Ts), L), assertion(L \== []),
    msort(L, M), sort(L, S), assertion(M == S),
    assertion(forall(member(K-_, L), memberchk(nom_relationnel(K), Ts))),
    assertion(forall(member(_-N, L), memberchk(N, [singulier, pluriel, indecidable]))).
test(chaque_forme_a_un_nombre) :-
    termes(Ts), findall(K, member(nom_relationnel(K), Ts), Ks), assertion(Ks \== []),
    assertion(forall(member(K, Ks), memberchk(nombre_relationnel(K, _), Ts))).
% limite : un lexique sans nom relationnel définit quand même nombre_relationnel/2 (défini et vide, non absent)
test(lexique_vide_defini,
     [setup(base_essai(['95A(KORB)'-'(story of) Korb'-'(histoire de) Korb'-[]-[]], B)),
      cleanup(delete_directory_and_contents(B))]) :-
    assertion(construire(B, _)),
    directory_file_path(B, 'noms_joints_index.pl', F),
    format(atom(G), "load_files('~w', []), predicate_property(noms_joints_index:nombre_relationnel(_, _), defined), \\+ noms_joints_index:nombre_relationnel(_, _)", [F]),
    process_create(path(swipl), ['-g', G, '-t', halt], [environment(['LANG'='C.UTF-8', 'LC_ALL'='C.UTF-8']), process(P)]),
    process_wait(P, S), assertion(S == exit(0)).
:- end_tests(rp_nombre_lexique).

% ================================================================================================================================
% De bout en bout : les textes du tableau I1 de la revue (base intégrale construite avec le code testé)
% ================================================================================================================================
base_integrale(B) :-
    getenv('OEDIPAMAAS_BASE', B), B \== '',
    forall(member(F, ['noms_joints_index.pl', 'definitions_index.pl', 'requetes_index.pl', 'wordnet.qlf']),
           ( directory_file_path(B, F, P), exists_file(P) )).
prerequis_commande :-
    (   base_integrale(_),
        getenv('OEDIPAMAAS_UDPIPE', U), U \== '', access_file(U, execute),
        getenv('OEDIPAMAAS_MODELES', M), exists_directory(M)
    ->  true
    ;   format(user_error, "rp_nombre_commande : SAUTÉ (base intégrale OEDIPAMAAS_BASE, OEDIPAMAAS_UDPIPE ou OEDIPAMAAS_MODELES absent)~n", []),
        fail ).

noah('11I62(NOAH\'S SONS)').
filippo('82A(FILIPPO\'S SON)').

% texte(Id, Langue, Texte, Attendu) : present(Notation, Formes) | absent(Notation) ; les lignes du tableau I1 d'abord
texte_i1(t1, fr, "Un fils de Noé porte du bois.", absent(N)) :- noah(N).
texte_i1(t2, fr, "Le fils de Noé porte du bois.", absent(N)) :- noah(N).
texte_i1(t3, fr, "Sem, fils de Noé, porte du bois.", absent(N)) :- noah(N).
texte_i1(t4, fr, "Un seul fils de Noé est présent.", absent(N)) :- noah(N).
texte_i1(t5, fr, "L'un des fils de Noé porte du bois.", absent(N)) :- noah(N).
texte_i1(t6, fr, "Les fils de Noé et de Lot boivent.", present(N, ['FILS DE NOE'])) :- noah(N).            % limite déclarée
texte_i1(t7, en, "A son of Noah carries wood.", absent(N)) :- noah(N).
texte_i1(t8, en, "Shem, son of Noah, carries wood.", absent(N)) :- noah(N).
texte_i1(t9, en, "Shem, one of Noah's sons, carries wood.", absent(N)) :- noah(N).
texte_i1(t10, en, "Two sons of Noah carry wood.", present(N, ['SONS OF NOAH'])) :- noah(N).              % numéral : pluriel
% jumeaux positifs et limites (la lecture n'est pas vide)
texte_i1(j1, fr, "Les fils de Noé portent du bois.", present(N, ['FILS DE NOE'])) :- noah(N).
texte_i1(j2, fr, "Sem et Cham, fils de Noé, portent du bois.", present(N, ['FILS DE NOE'])) :- noah(N).
texte_i1(j3, fr, "Deux fils de Noé portent du bois.", present(N, ['FILS DE NOE'])) :- noah(N).
texte_i1(j4, en, "The sons of Noah carry wood.", present(N, ['SONS OF NOAH'])) :- noah(N).
texte_i1(j5, fr, "Le fils de Filippe porte du bois.", present(N, ['FILS DE FILIPPE'])) :- filippo(N).     % notation au singulier
texte_i1(j6, fr, "Fils de Noé.", present(N, ['FILS DE NOE'])) :- noah(N).                % graphie invariable sans indice : joint

:- dynamic sortie_commande/2.
lancer_commande :-
    retractall(sortie_commande(_, _)),
    base_integrale(B), racine(R), directory_file_path(R, 'oedipamaas/socle/commande.pl', C),
    tmp_file(rp_nombre, D), make_directory(D),
    directory_file_path(D, 'entree.jsonl', E), directory_file_path(D, 'sortie.jsonl', S),
    setup_call_cleanup(open(E, write, Out, [encoding(utf8)]),
        forall(texte_i1(Id, L, T, _),
               ( json_write_dict(Out, _{id: Id, texte: T, langue: L}, [width(0)]), nl(Out) )),
        close(Out)),
    process_create(path(swipl), [C, '--base', B, '--entree', E, '--sortie', S, '--delai-ms', '120000'],
                   [stdout(null), stderr(pipe(Err)), environment(['LANG'='C.UTF-8', 'LC_ALL'='C.UTF-8']), process(P)]),
    set_stream(Err, encoding(utf8)), read_string(Err, _, Msg), close(Err),
    process_wait(P, Statut),
    (   Statut == exit(0) -> true ; format(user_error, "commande : ~w~n~w~n", [Statut, Msg]) ),
    (   exists_file(S)
    ->  read_file_to_string(S, Texte, [encoding(utf8)]),
        split_string(Texte, "\n", "\r", Ls0), exclude(==(""), Ls0, Ls),
        forall(member(Ligne, Ls),
               ( atom_json_dict(Ligne, Doc, []), get_dict(document, Doc, Id0), atom_string(Id, Id0),
                 assertz(sortie_commande(Id, Doc)) ))
    ;   true ),
    delete_directory_and_contents(D).

% (les accès pointés sont faits dans des prédicats à arguments liés : SWI les hisse hors des assertion/1 et des findall/3)
code_du_prefixe(Doc, Prefixe, C) :-
    get_dict(codes, Doc, Cs), member(C, Cs), get_dict(notation, C, M0), atom_string(M, M0), atom_concat(Prefixe, _, M).
codes_de(Doc, Prefixe, Codes) :- findall(C, code_du_prefixe(Doc, Prefixe, C), Codes).

statut_de(C, St) :- get_dict(satisfaction, C, S), get_dict(statut, S, St).
certifiee(C) :-
    get_dict(satisfaction, C, S), get_dict(preuves, S, Ps), member(P, Ps),
    get_dict(certification, P, Cert), get_dict(positive, Cert, true).
% la clé d'une hypothèse de désignation par le nom, dans une preuve du code
cle_designee(C, K) :-
    get_dict(satisfaction, C, S), get_dict(preuves, S, Ps), member(P, Ps), get_dict(hypotheses, P, Hs), member(H, Hs),
    get_dict(nature, H, "designation"), get_dict(contenu, H, Contenu),
    term_string(designation_supposee(_, K, _), Contenu).

juger(Doc, T, absent(N)) :-
    codes_de(Doc, N, Cs),
    (   Cs == [] -> true
    ;   findall(M, ( member(C, Cs), get_dict(notation, C, M) ), Ms), format(user_error, "« ~w » : ~q~n", [T, Ms]), fail ).
% présent : le code est conditionnel, jamais certifié, désigné par une des formes jointes
juger(Doc, T, present(N, Formes)) :-
    codes_de(Doc, N, Cs),
    ( Cs \== [] -> true ; format(user_error, "« ~w » : ~w absent~n", [T, N]), fail ),
    forall(member(C, Cs), ( statut_de(C, St), assertion(St == "conditionnel") )),
    assertion(\+ ( member(C1, Cs), certifiee(C1) )),
    (   member(C2, Cs), cle_designee(C2, K), memberchk(K, Formes) -> true
    ;   format(user_error, "« ~w » : ~w sans désignation par ~q~n", [T, N, Formes]), fail ).

:- begin_tests(rp_nombre_commande, [condition(prerequis_commande), setup(lancer_commande), cleanup(retractall(sortie_commande(_, _)))]).
test(tableau_i1, [forall(texte_i1(Id, _, T, Attendu))]) :-
    (   sortie_commande(Id, Doc) -> true ; format(user_error, "« ~w » : aucune sortie~n", [T]), fail ),
    % un document incomplet ou en erreur ne prouve ni présence ni absence
    get_dict(complet, Doc, Complet), get_dict(erreur, Doc, Erreur), assertion(Complet == true), assertion(Erreur == null),
    juger(Doc, T, Attendu).
:- end_tests(rp_nombre_commande).
