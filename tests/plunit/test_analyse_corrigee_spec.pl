/*  Tests de la réécriture de l'analyse d'une définition Iconclass anglaise (analyse_corrigee.pl : F1 le gérondif étiqueté nom,
    S2 le lemme verbal) d'après la SPÉCIFICATION de la tâche et l'en-tête du module, jamais d'après les sorties du moteur. Ils
    complètent test_analyse_corrigee.pl (qu'ils ne modifient pas) sur ce que la revue indépendante (C3, C4) a relevé :

      C3  la règle de statut : une définition réécrite (gerondif_reecrit) reste `partielle` ; un lemme corrigé seul
          (lemme_corrige : une NOTE) laisse la compilation `compilee`. Testée de bout en bout, des deux côtés :
            - adaptateur_scene:compiler_definition/4 (analyses écrites à la main, lexique fictif) ;
            - requetes_iconclass:compiler/3 sur de vraies notations de la base (demande OEDIPAMAAS_BASE ; un sous-processus
              swipl charge la base, pour ne pas mêler la vraie WordNet au lexique fictif de ce fichier ; sans base, ces tests
              sont sautés, comme ceux de test_analyse_corrigee_base.pl) ;
      C4  les gardes : chaque fichier lexicographique de G-nom (accepté : noun.person, noun.animal ; refusés : les 24 autres),
          les séparateurs du composé lexicalisé, chaque type de dépendant de G-patient et chaque numéro de cadre, S2 sur zéro,
          un et plusieurs lemmes possibles, une forme absente de WordNet, chaque règle de suffixe de morphy.

    Le lexique est écrit ici (wordnet:s/6, lexfile/2, exc/3, fr/3) ; les analyses sont à la main. Les propriétés générales
    (génération aléatoire contrôlée contre un oracle écrit d'après la spécification) tirent leur graine de la variable
    d'environnement OEDIPAMAAS_GRAINE (défaut 20261207) ; la graine employée est écrite sur la sortie d'erreur.

    La limite connue « witch burning at the stake » (réécrit avec un agent faux) est un test `fixme` : il écrit le comportement
    ATTENDU, échoue aujourd'hui, et n'échoue pas la suite ; il n'est pas donné pour correct. L'autre limite (une préposition répétée
    dont une seule occurrence est perdue) n'a pas pu être reproduite : voir la fin du fichier.  */
:- use_module(library(yall)).
:- use_module('../../oedipamaas/socle/analyse_corrigee').
:- use_module('../../oedipamaas/socle/renforcement', []).
:- use_module('../../oedipamaas/socle/requetes_iconclass').
:- use_module('../../oedipamaas/socle/interpretation').
:- use_module('../../oedipamaas/socle/sujets').
:- use_module('../../oedipamaas/socle/libelles_iconclass').
:- use_module('../../oedipamaas/socle/definitions').
:- use_module('../../outils/bancs/adaptateur_scene').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- encoding(utf8).

:- dynamic wordnet:s/6, wordnet:lexfile/2, wordnet:hyp/2, wordnet:ins/2, wordnet:exc/3, wordnet:fr/3, ressources:wolf/2,
           libelles_lus:partie/7.

% le dossier du socle, fixé au chargement (le sous-processus de la base le charge à son tour)
:- dynamic dossier_socle/1.
:- meta_predicate ok(+, 0).
:- prolog_load_context(directory, D), atom_concat(D, '/../../oedipamaas/socle', S0), absolute_file_name(S0, S),
   assertz(dossier_socle(S)).

% ================================================================================================================================
% Le lexique fictif
% ================================================================================================================================

% les 26 fichiers lexicographiques des noms de WordNet
fichiers_noms(['noun.act', 'noun.animal', 'noun.artifact', 'noun.attribute', 'noun.body', 'noun.cognition', 'noun.communication',
               'noun.event', 'noun.feeling', 'noun.food', 'noun.group', 'noun.location', 'noun.motive', 'noun.object',
               'noun.person', 'noun.phenomenon', 'noun.plant', 'noun.possession', 'noun.process', 'noun.quantity',
               'noun.relation', 'noun.shape', 'noun.state', 'noun.substance', 'noun.time', 'noun.Tops']).
% G-nom : le premier sens est une personne ou un animal
agent_fichier('noun.person').
agent_fichier('noun.animal').
% condition 2 de l'en-tête : un sens de nom concret rend le gérondif un vrai nom
concret_fichier(F) :- memberchk(F, ['noun.artifact', 'noun.object', 'noun.substance', 'noun.food', 'noun.plant', 'noun.animal',
                                    'noun.person', 'noun.body', 'noun.group']).
% S2 : une forme qui est aussi un nom concret de WordNet (hors groupe) a une étiquette VERB douteuse
ambigu_fichier(F) :- concret_fichier(F), F \== 'noun.group'.

suffixe_fichier(F, S) :- sub_atom(F, 5, _, 0, S0), downcase_atom(S0, S).          % noun.act -> act ; noun.Tops -> tops

% un nom modificateur par fichier : « nm_act », « Pn_act » (nom propre), de premier sens ce fichier
nom_commun_de(F, N) :- suffixe_fichier(F, S), atom_concat(nm_, S, N).
nom_propre_de(F, N) :- suffixe_fichier(F, S), atom_concat('Pn_', S, N).
% un gérondif nom de WordNet par fichier (un sens dans ce fichier) : « gf_actzing » ... lemme verbal « gf_act » (cadre 2 : intransitif)
verbe_de_fichier(F, V) :- suffixe_fichier(F, S), atom_concat(gf_, S, V).
gerondif_de_fichier(F, G) :- verbe_de_fichier(F, V), atom_concat(V, ing, G).
% une forme en -s par fichier, aux sens nominaux dans ce fichier, et le verbe dont elle est une forme : S2
verbe_s_de_fichier(F, V) :- suffixe_fichier(F, S), atom_concat(vb_, S, V).

% les verbes à cadres : verbe(Lemme, [Cadres du synset 1, ...]) ; un synset par liste ; le gérondif est Lemme + ing (e final tombé)
verbes([ verbe(dance, [[2]]), verbe(hunt, [[8]]), verbe(kneel, [[2]]), verbe(read, [[8]]), verbe(burn, [[8]]),
         verbe(walk, [[2], [8]]),                 % deux sens : l'un intransitif, l'autre transitif => cadre transitif
         verbe(sleep, [[]]),                      % aucun cadre connu pour ce verbe : intransitif
         verbe(preach, [[2, 8]]) ]).

% ce que la liste des cadres transitifs de l'en-tête dit (5, 8 à 11, 14 à 21, 24, 25, 30, 31)
cadre_transitif(N) :- memberchk(N, [5, 8, 9, 10, 11, 14, 15, 16, 17, 18, 19, 20, 21, 24, 25, 30, 31]).

lexique(Fs) :- findall(F, lexique_(F), Fs).

lexique_(F) :-            % les verbes à cadres
    verbes(Vs), findall(V-Cs, member(verbe(V, Cs), Vs), Ps), nth1(I, Ps, V-Cadres), nth1(J, Cadres, Cs),
    Id is 1000 + I * 10 + J, Rang = J,
    (   F = s(Id, 1, V, v, Rang, 5) ; member(C, Cs), F = fr(Id, 0, C) ).
lexique_(F) :-            % un verbe par numéro de cadre : vf1 ... vf35 (le gérondif « vf1ing » : lemme vf1)
    between(1, 35, N), Id is 2000 + N, atom_concat(vf, N, V),
    (   F = s(Id, 1, V, v, 1, 5) ; F = fr(Id, 0, N) ).
lexique_(F) :-            % le synset à deux mots : « sail » (sans cadre) et « cruise » (cadre transitif du mot 2)
    (   F = s(2100, 1, sail, v, 1, 5) ; F = s(2100, 2, cruise, v, 1, 5) ; F = fr(2100, 2, 8) ).
lexique_(F) :-            % un nom modificateur par fichier, commun et propre
    fichiers_noms(Fs), nth1(I, Fs, Fich), Id is 3000 + I * 4, Id2 is Id + 1,
    nom_commun_de(Fich, N), nom_propre_de(Fich, P),
    (   F = s(Id, 1, N, n, 1, 5) ; F = lexfile(Id, Fich)
    ;   F = s(Id2, 1, P, n, 1, 5) ; F = lexfile(Id2, Fich) ).
lexique_(F) :-            % un gérondif nom, un verbe intransitif et une forme en -s, par fichier
    fichiers_noms(Fs), nth1(I, Fs, Fich), Id is 4000 + I * 4,
    verbe_de_fichier(Fich, V), gerondif_de_fichier(Fich, G), verbe_s_de_fichier(Fich, Vb),
    atom_concat(Vb, s, Forme), Id1 is Id + 1, Id2 is Id + 2, Id3 is Id + 3,
    (   F = s(Id, 1, V, v, 1, 5) ; F = fr(Id, 0, 2)
    ;   F = s(Id1, 1, G, n, 1, 5) ; F = lexfile(Id1, Fich)
    ;   F = s(Id2, 1, Vb, v, 1, 5)
    ;   F = s(Id3, 1, Forme, n, 1, 5) ; F = lexfile(Id3, Fich) ).
lexique_(F) :-            % noms du lexique courant
    member(F, [ s(5001, 1, hermit, n, 1, 5), lexfile(5001, 'noun.person'),
                s(5002, 1, wilderness, n, 1, 5), lexfile(5002, 'noun.location'),
                s(5003, 1, witch, n, 1, 5), lexfile(5003, 'noun.person'),
                s(5004, 1, stake, n, 1, 5), lexfile(5004, 'noun.artifact'),
                s(5005, 1, 'Salome', n, 1, 5), lexfile(5005, 'noun.person'),
                s(5006, 1, banquet, n, 1, 5), lexfile(5006, 'noun.event'),
                s(5007, 1, 'Herod', n, 1, 5), lexfile(5007, 'noun.person'),
                s(5008, 1, man, n, 1, 5), lexfile(5008, 'noun.person'),
                s(5009, 1, distaff, n, 1, 5), lexfile(5009, 'noun.artifact'),
                s(5010, 1, 'Jerome', n, 1, 5), lexfile(5010, 'noun.person'),
                s(5011, 1, 'St', n, 1, 5), lexfile(5011, 'noun.person'),
                s(5012, 1, 'Saint', n, 1, 5), lexfile(5012, 'noun.person'),
                s(5013, 1, crucifix, n, 1, 5), lexfile(5013, 'noun.artifact'),
                s(5014, 1, feast, n, 1, 5), lexfile(5014, 'noun.event'),
                s(5015, 1, king, n, 1, 5), lexfile(5015, 'noun.person'),
                s(5016, 1, 'John', n, 1, 5), lexfile(5016, 'noun.person'), s(5017, 1, 'Evangelist', n, 1, 5), lexfile(5017, 'noun.person'),
                s(5018, 1, zip, v, 1, 5), exc(v, zipping, zip),
                % le premier sens (rang 1) décide, non l'ordre des faits : « wiz » rang 2 personne écrit AVANT rang 1 artéfact
                s(5101, 2, wiz, n, 2, 5), lexfile(5101, 'noun.person'), s(5102, 1, wiz, n, 1, 5), lexfile(5102, 'noun.artifact'),
                s(5103, 1, bog, n, 1, 5), lexfile(5103, 'noun.person'), s(5104, 1, bog, n, 2, 5), lexfile(5104, 'noun.artifact'),
                s(5105, 1, 'Zil', n, 2, 5), lexfile(5105, 'noun.person'), s(5106, 1, 'Zil', n, 1, 5), lexfile(5106, 'noun.location'),
                % un nom connu seulement par un verbe (catégorie v) n'est pas connu comme nom
                s(5107, 1, onlyverb, v, 1, 5),
                % les composés lexicalisés : un séparateur chacun
                s(5201, 1, lx_sp, n, 1, 5), lexfile(5201, 'noun.person'), s(5202, 1, 'lx_sp dancing', n, 1, 5), lexfile(5202, 'noun.act'),
                s(5203, 1, lx_sd, n, 1, 5), lexfile(5203, 'noun.person'), s(5204, 1, lx_sddancing, n, 1, 5), lexfile(5204, 'noun.act'),
                s(5205, 1, lx_tr, n, 1, 5), lexfile(5205, 'noun.person'), s(5206, 1, 'lx_tr-dancing', n, 1, 5), lexfile(5206, 'noun.act'),
                s(5207, 1, lx_vb, n, 1, 5), lexfile(5207, 'noun.person'), s(5208, 1, 'lx_vb dancing', v, 1, 5),
                s(5209, 1, lx_none, n, 1, 5), lexfile(5209, 'noun.person'),
                s(5210, 1, lx_ing, n, 1, 5), lexfile(5210, 'noun.person'),
                s(5211, 1, 'lx_ing dancing', n, 1, 5), lexfile(5211, 'noun.act'),
                % les vrais noms en -ing
                s(5301, 1, painting, n, 1, 5), lexfile(5301, 'noun.act'), s(5302, 2, painting, n, 2, 5), lexfile(5302, 'noun.artifact'),
                s(5303, 1, paint, v, 1, 5),
                s(5304, 1, building, n, 1, 5), lexfile(5304, 'noun.artifact'), s(5305, 1, build, v, 1, 5),
                s(5306, 1, wedding, n, 1, 5), lexfile(5306, 'noun.act'),
                s(5307, 1, clothing, n, 1, 5), lexfile(5307, 'noun.artifact'), s(5308, 1, clothe, v, 1, 5),
                s(5309, 1, droppings, n, 1, 5), lexfile(5309, 'noun.act'), s(5310, 1, drop, v, 1, 5),
                s(5311, 1, dropping, n, 1, 5), lexfile(5311, 'noun.act'),
                s(5312, 1, hop, v, 1, 5), s(5313, 1, hope, v, 1, 5),
                s(5314, 1, 'Friday', n, 1, 5), lexfile(5314, 'noun.time'),
                s(5315, 1, evening, n, 1, 5), lexfile(5315, 'noun.time'),
                s(5316, 1, eve, v, 1, 5), s(5317, 1, even, v, 1, 5),
                % S2 : verbes pour les règles de suffixe de morphy
                s(5401, 1, spin, v, 1, 5), s(5402, 1, flog, v, 1, 5), s(5403, 1, enthrone, v, 1, 5), s(5404, 1, worship, v, 1, 5),
                s(5405, 1, carry, v, 1, 5), s(5406, 1, box, v, 1, 5), s(5407, 1, leave, v, 1, 5), s(5408, 1, rescue, v, 1, 5),
                s(5409, 1, close, v, 1, 5), s(5410, 1, die, v, 1, 5), s(5411, 1, dye, v, 1, 5), s(5412, 1, slay, v, 1, 5),
                s(5413, 1, tie, v, 1, 5), s(5414, 1, wax, v, 1, 5), s(5415, 1, waxe, v, 1, 5),
                s(5416, 1, bear, v, 1, 5), s(5417, 1, bearing, n, 1, 5), lexfile(5417, 'noun.artifact'),
                s(5418, 1, potte, v, 1, 5), s(5419, 1, pott, v, 1, 5),
                exc(v, dying, die), exc(v, dropping, drop), exc(v, slain, slay),
                exc(v, spinning, spin), exc(v, worshipping, worship), exc(v, flogged, flog), exc(v, wept, weep), s(5420, 1, weep, v, 1, 5),
                exc(v, ambi, ambiguo), exc(v, ambi, ambigua), s(5421, 1, ambiguo, v, 1, 5), s(5422, 1, ambigua, v, 1, 5),
                s(5423, 1, saw, v, 1, 5), s(5424, 1, sawn, n, 1, 5), lexfile(5424, 'noun.act'),
                s(5425, 1, bore, n, 1, 5), lexfile(5425, 'noun.act'),
                s(5430, 1, dove, n, 1, 5), lexfile(5430, 'noun.animal'), exc(v, dove, dive), s(5431, 1, dive, v, 1, 5),
                s(5432, 1, slains, n, 1, 5), lexfile(5432, 'noun.group'),
                % français : un nom de WordNet anglais et un gérondif anglais ne font pas un mot français
                s(5501, 1, ermite, n, 1, 5), lexfile(5501, 'noun.person') ]).

avec_lexique :-
    abolish_all_tables,
    forall(member(F, [s/6, lexfile/2, hyp/2, ins/2, exc/3, fr/3]), ( F = N/A, functor(H, N, A), retractall(wordnet:H) )),
    lexique(Fs), forall(member(F, Fs), assertz(wordnet:F)),
    nb_setval(definitions_langue, en).
% le même lexique sans cadres verbaux (la base de WordNet du moteur n'a pas wordnet:fr/3)
sans_cadres :- retractall(wordnet:fr(_, _, _)).

% R5 (docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md, § 6.1 et § 6.3) : les lectures de definitions.pl et de sujets.pl exigent la morphologie
% chargée ET indexée (un index vide ne compte pas ; plus aucun repli silencieux). Les groupes qui passent par le compilateur (spec_g_perte,
% spec_statut_adaptateur) indexent donc la morphologie sur le lexique fictif de ce fichier (comme oedipamaas:charger_morphologie/0 le fait
% sur la vraie base) dans leur setup, et le retirent dans leur cleanup. Leurs assertions ne changent pas.
:- use_module('../../oedipamaas/socle/morphologie', []).
charger_morphologie_essai :- avec_lexique, morphologie:indexer.
retirer_morphologie_essai :-
    forall(member(F, [s/6, lexfile/2, hyp/2, ins/2, exc/3, fr/3]), ( F = N/A, functor(H, N, A), retractall(wordnet:H) )),
    morphologie:indexer.

% ================================================================================================================================
% Les analyses à la main
% ================================================================================================================================

% une phrase : Forme-Lemme-Catégorie-Tête-Relation ; les positions en caractères : 10 par mot
analyse(Specs, [phrase(Ms)]) :-
    findall(M, ( nth1(I, Specs, f(F, L, C, H, R)), D is (I - 1) * 10, Fi is D + 9,
                 ( C == 'VERB' -> Tr = ['VerbForm'='Ger'] ; Tr = ['Number'='Sing'] ), M = mot(I, F, L, C, Tr, H, R, D, Fi) ), Ms).
% la première solution seulement : une solution suivante masquerait une vérification qui échoue (retour arrière dans la correction)
corriger_une(L, A, B) :- once(analyse_corrigee:corriger_analyse(L, A, B)).
corrigee_une(L, T, A, B) :- once(requetes_iconclass:analyse_corrigee(L, T, A, B)).
corrige(Ph0, Ph) :- avec_lexique, corriger_une(en, Ph0, Ph).
mot_(Ph, I, M) :- Ph = [phrase(Ms)], member(M, Ms), arg(1, M, I), !.
trait(Ph, I, K, V) :- mot_(Ph, I, mot(_, _, _, _, Tr, _, _, _, _)), memberchk(K=V, Tr).
traces(Ph, Rs) :- analyse_corrigee:reecritures(Ph, all, Rs).

% un modificateur (mot 1, compound du mot 2) et un gérondif (mot 2, racine) ; Deps : f(...) de tête 2, mots 3...
mg(Mod, Ger, Deps, Specs) :- Mod = f(_, _, _, _, _), Ger = f(_, _, _, _, _), append([[Mod, Ger], Deps], Specs).
modif(F, L, C, f(F, L, C, 2, compound)).
gerond(G, f(G, G, 'NOUN', 0, root)).

nul(Specs) :- analyse(Specs, Ph0), corrige(Ph0, Ph), silencieux(Ph0, Ph).

% F1 a réécrit le mot 2 : un VERBE, acl du mot 1, portant la trace
reecrit(Ph) :- mot_(Ph, 2, mot(2, _, _, 'VERB', Tr, 1, acl, _, _)), memberchk('Reecrit'=gerondif, Tr), \+ memberchk('NonReecrit'=_, Tr).
% rien n'a changé du tout (aucune trace)
silencieux(Ph0, Ph) :- Ph == Ph0.
% écarté avec la trace patient_possible, le mot reste un nom et rien d'autre ne bouge que la trace
ecarte_patient(Ph0, Ph) :-
    mot_(Ph, 2, mot(2, _, _, 'NOUN', Tr, _, _, _, _)), memberchk('NonReecrit'=patient_possible, Tr),
    \+ memberchk('Reecrit'=gerondif, Tr),
    traces(Ph, Rs), Rs == [gerondif_non_reecrit(patient_possible)],
    Ph0 = [phrase(M0)], Ph = [phrase(M1)],
    maplist([mot(I, F, L, C, _, H, R, D, Fi), mot(I, F, L, C, _, H, R, D, Fi)]>>true, M0, M1).

% afficher le cas qui échoue (le test reste un test : le message ne remplace pas l'échec)
ok(Cas, But) :- ( catch(But, E, ( format(user_error, "EXCEPTION ~q : ~q~n", [Cas, E]), fail )) -> true
                ;   format(user_error, "ECHEC ~q~n", [Cas]), fail ).

% ================================================================================================================================
% G-nom : le premier sens du nom modificateur est une personne ou un animal
% ================================================================================================================================

:- begin_tests(spec_g_nom).

% « hermit dancing » : un gérondif intransitif, sans dépendant ; seul le nom modificateur change d'un cas à l'autre
cas_nom(Cat, F, Specs) :- modif(F, F, Cat, M), gerond(dancing, G), mg(M, G, [], Specs).

% chacun des 26 fichiers : accepté seulement pour noun.person et noun.animal ; le refus est SILENCIEUX (aucune trace)
test(chaque_fichier_nom_commun) :-
    fichiers_noms(Fs),
    forall(member(Fich, Fs),
           ( nom_commun_de(Fich, N), cas_nom('NOUN', N, Specs), analyse(Specs, Ph0), corrige(Ph0, Ph),
             (   agent_fichier(Fich) -> ok(Fich-N, reecrit(Ph))
             ;   ok(Fich-N, silencieux(Ph0, Ph)) ) )).
test(chaque_fichier_nom_propre) :-
    fichiers_noms(Fs),
    forall(member(Fich, Fs),
           ( nom_propre_de(Fich, N), cas_nom('PROPN', N, Specs), analyse(Specs, Ph0), corrige(Ph0, Ph),
             (   agent_fichier(Fich) -> ok(Fich-N, reecrit(Ph))
             ;   ok(Fich-N, silencieux(Ph0, Ph)) ) )).
% le même gérondif, accepté : le lemme verbal de WordNet, le nom devient la tête
test(accepte_donne_le_verbe_et_la_place_du_nom) :-
    cas_nom('NOUN', nm_person, Specs), analyse(Specs, Ph0), corrige(Ph0, Ph),
    mot_(Ph, 1, mot(1, nm_person, _, 'NOUN', _, 0, root, _, _)),
    mot_(Ph, 2, mot(2, dancing, dance, 'VERB', _, 1, acl, _, _)).
test(accepte_animal) :-
    cas_nom('NOUN', nm_animal, Specs), analyse(Specs, Ph0), corrige(Ph0, Ph), reecrit(Ph).

% le PREMIER sens (le rang 1) décide : le second sens « personne » d'un nom dont le premier est un artéfact ne suffit pas, quel que
% soit l'ordre des faits de la base
test(second_sens_personne_ne_suffit_pas) :-
    cas_nom('NOUN', wiz, Specs), analyse(Specs, Ph0), corrige(Ph0, Ph), silencieux(Ph0, Ph).
test(premier_sens_personne_second_artefact_suffit) :-
    cas_nom('NOUN', bog, Specs), analyse(Specs, Ph0), corrige(Ph0, Ph), reecrit(Ph).
test(second_sens_personne_nom_propre_ne_suffit_pas) :-      % « Paris » : la ville d'abord
    cas_nom('PROPN', 'Zil', Specs), analyse(Specs, Ph0), corrige(Ph0, Ph), silencieux(Ph0, Ph).

% un nom inconnu de WordNet : pas de réécriture, sans trace (« Gibeon », « Zoar »), même avec un gérondif transitif sans dépendant
test(nom_inconnu_gibeon) :-
    modif('Gibeon', 'Gibeon', 'PROPN', M), gerond(dancing, G), mg(M, G, [], Specs), analyse(Specs, Ph0), corrige(Ph0, Ph),
    silencieux(Ph0, Ph).
test(nom_inconnu_zoar_gerondif_transitif) :-
    modif('Zoar', 'Zoar', 'PROPN', M), gerond(hunting, G), mg(M, G, [], Specs), analyse(Specs, Ph0), corrige(Ph0, Ph),
    silencieux(Ph0, Ph).
test(nom_commun_inconnu) :-
    modif(gibbet, gibbet, 'NOUN', M), gerond(dancing, G), mg(M, G, [], Specs), analyse(Specs, Ph0), corrige(Ph0, Ph),
    silencieux(Ph0, Ph).
% un mot que WordNet ne connaît que comme VERBE n'est pas un nom connu
test(connu_seulement_comme_verbe) :-
    modif(onlyverb, onlyverb, 'NOUN', M), gerond(dancing, G), mg(M, G, [], Specs), analyse(Specs, Ph0), corrige(Ph0, Ph),
    silencieux(Ph0, Ph).

% les titres (St, Saint) ne sont pas le nom : « St » et « Saint » sont des personnes dans le lexique, et pourtant seuls le nom propre qui
% les suit est jugé
titre_et_nom(Titre, Nom, Specs) :-
    Specs = [f(Titre, Titre, 'PROPN', 3, compound), f(Nom, Nom, 'PROPN', 1, flat), f(dancing, dancing, 'NOUN', 0, root)].
test(titre_st_et_nom_connu) :- titre_et_nom('St', 'Jerome', Specs), analyse(Specs, Ph0), corrige(Ph0, Ph), reecrit_3(Ph).
test(titre_saint_et_nom_connu) :- titre_et_nom('Saint', 'Jerome', Specs), analyse(Specs, Ph0), corrige(Ph0, Ph), reecrit_3(Ph).
test(titre_st_point_et_nom_connu) :- titre_et_nom('St.', 'Jerome', Specs), analyse(Specs, Ph0), corrige(Ph0, Ph), reecrit_3(Ph).
test(titre_st_et_nom_inconnu) :- titre_et_nom('St', 'Gibeon', Specs), analyse(Specs, Ph0), corrige(Ph0, Ph), silencieux(Ph0, Ph).
test(titre_saint_et_nom_inconnu) :- titre_et_nom('Saint', 'Zoar', Specs), analyse(Specs, Ph0), corrige(Ph0, Ph), silencieux(Ph0, Ph).
test(titre_st_et_nom_non_agent) :- titre_et_nom('St', 'Friday', Specs), analyse(Specs, Ph0), corrige(Ph0, Ph), silencieux(Ph0, Ph).
% deux titres de suite ne font pas un nom : « Saint » (une personne dans le lexique) n'est pas le nom de « St »
test(titre_suivi_d_un_titre) :-
    analyse([f('St', 'St', 'PROPN', 3, compound), f('Saint', 'Saint', 'PROPN', 1, flat), f(dancing, dancing, 'NOUN', 0, root)], Ph0),
    corrige(Ph0, Ph), silencieux(Ph0, Ph).
test(titre_seul_st) :-
    analyse([f('St', 'St', 'PROPN', 2, compound), f(dancing, dancing, 'NOUN', 0, root)], Ph0), corrige(Ph0, Ph), silencieux(Ph0, Ph).
test(titre_seul_saint) :-
    analyse([f('Saint', 'Saint', 'PROPN', 2, compound), f(dancing, dancing, 'NOUN', 0, root)], Ph0), corrige(Ph0, Ph), silencieux(Ph0, Ph).
reecrit_3(Ph) :- mot_(Ph, 3, mot(3, _, dance, 'VERB', Tr, 1, acl, _, _)), memberchk('Reecrit'=gerondif, Tr),
                 mot_(Ph, 1, mot(1, _, _, _, _, 0, root, _, _)).

% plusieurs modificateurs en compound : tous des noms propres, et chacun jugé comme un agent possible (« St John the Evangelist »)
deux_modificateurs(Second, Specs) :-
    Specs = [f('St', 'St', 'PROPN', 5, compound), f('John', 'John', 'PROPN', 1, flat), f(the, the, 'DET', 4, det),
             f(Second, Second, 'PROPN', 5, compound), f(dancing, dancing, 'NOUN', 0, root)].
test(deux_modificateurs_agents) :-
    deux_modificateurs('Evangelist', Specs), analyse(Specs, Ph0), corrige(Ph0, Ph),
    mot_(Ph, 5, mot(5, _, dance, 'VERB', Tr, 1, acl, _, _)), memberchk('Reecrit'=gerondif, Tr), mot_(Ph, 1, mot(1, _, _, _, _, 0, root, _, _)).
test(deux_modificateurs_dont_un_inconnu) :-
    deux_modificateurs('Gibeon', Specs), analyse(Specs, Ph0), corrige(Ph0, Ph), silencieux(Ph0, Ph).
test(deux_modificateurs_dont_un_non_agent) :-
    deux_modificateurs('Friday', Specs), analyse(Specs, Ph0), corrige(Ph0, Ph), silencieux(Ph0, Ph).
test(deux_modificateurs_dont_le_premier_inconnu) :-
    analyse([f('Gibeon', 'Gibeon', 'PROPN', 3, compound), f('John', 'John', 'PROPN', 3, compound), f(dancing, dancing, 'NOUN', 0, root)], Ph0),
    corrige(Ph0, Ph), silencieux(Ph0, Ph).
test(deux_modificateurs_dont_un_nom_commun) :-      % « man » est une personne, mais n'est pas un nom propre : le doute
    analyse([f('Salome', 'Salome', 'PROPN', 3, compound), f(man, man, 'NOUN', 3, compound), f(dancing, dancing, 'NOUN', 0, root)], Ph0),
    corrige(Ph0, Ph), silencieux(Ph0, Ph).

% le nom est jugé avant la garde du patient : un nom refusé ne laisse pas la trace patient_possible
test(nom_refuse_gerondif_transitif_sans_trace) :-
    modif(nm_artifact, nm_artifact, 'NOUN', M), gerond(hunting, G), mg(M, G, [], Specs), analyse(Specs, Ph0), corrige(Ph0, Ph),
    silencieux(Ph0, Ph).

% la forme cherchée : le lemme du nom commun, sinon sa forme (« hermits » de lemme « hermit »)
test(pluriel_de_lemme_agent) :-
    modif(hermits, hermit, 'NOUN', M), gerond(dancing, G), mg(M, G, [], Specs), analyse(Specs, Ph0), corrige(Ph0, Ph), reecrit(Ph).

:- end_tests(spec_g_nom).

% ================================================================================================================================
% Les vrais noms en -ing, le composé lexicalisé, la préposition, le composé tête
% ================================================================================================================================

:- begin_tests(spec_domaine_ing).


% « painting », « building », « wedding », « clothing » : des noms, jamais réécrits, même derrière un agent et avec un dépendant
test(vrais_noms_en_ing_avec_dependant) :-
    forall(member(G, [painting, building, wedding, clothing]),
           ok(G, ( modif(hermit, hermit, 'NOUN', M), gerond(G, Gs),
                   mg(M, Gs, [f(in, in, 'ADP', 5, case), f(the, the, 'DET', 5, det), f(wilderness, wilderness, 'NOUN', 2, nmod)], Specs),
                   nul(Specs) ))).
test(vrais_noms_en_ing_sans_modificateur) :-
    forall(member(G, [painting, building, wedding, clothing]),
           ok(G, nul([f(the, the, 'DET', 2, det), f(G, G, 'NOUN', 0, root)]))).
% chaque fichier non concret laisse le gérondif réécrit ; chaque fichier concret l'en empêche (condition 2 de l'en-tête)
test(sens_du_gerondif_par_fichier) :-
    fichiers_noms(Fs),
    forall(member(Fich, Fs),
           ( gerondif_de_fichier(Fich, G), modif(hermit, hermit, 'NOUN', M), gerond(G, Gs), mg(M, Gs, [], Specs),
             analyse(Specs, Ph0), corrige(Ph0, Ph),
             (   concret_fichier(Fich) -> ok(Fich-G, silencieux(Ph0, Ph))
             ;   ok(Fich-G, reecrit(Ph)) ) )).
% le pluriel lexicalisé (« droppings ») fait du mot un nom
test(pluriel_lexicalise) :- modif(man, man, 'NOUN', M), gerond(dropping, G), mg(M, G, [], Specs), nul(Specs).
% le lemme verbal du gérondif vient des exceptions de WordNet d'abord (« dying » -> die, et non dye par la règle -ing -> e), et peut ne venir que d'elles
test(gerondif_lemme_par_exception) :-
    modif(hermit, hermit, 'NOUN', M), gerond(dying, G), mg(M, G, [], Specs), analyse(Specs, Ph0), corrige(Ph0, Ph),
    mot_(Ph, 2, mot(2, dying, die, 'VERB', _, 1, acl, _, _)).
test(gerondif_lemme_seulement_par_exception) :-       % « zipping » : zipp, zippe ne sont pas des verbes ; exc(v, zipping, zip)
    modif(hermit, hermit, 'NOUN', M), gerond(zipping, G), mg(M, G, [], Specs), analyse(Specs, Ph0), corrige(Ph0, Ph),
    mot_(Ph, 2, mot(2, zipping, zip, 'VERB', _, 1, acl, _, _)).
% un gérondif qui a deux lemmes verbaux (hop, hope : « hoping ») ou aucun (« wedding ») : le doute
test(deux_lemmes_verbaux) :- modif(hermit, hermit, 'NOUN', M), gerond(hoping, G), mg(M, G, [], Specs), nul(Specs).
test(aucun_lemme_verbal) :- modif(hermit, hermit, 'NOUN', M), gerond(wedding, G), mg(M, G, [], Specs), nul(Specs).
test(evening_date) :-       % « Friday evening » : une date ; evening a deux lemmes (eve, even) et un nom de temps
    analyse([f('Friday', 'Friday', 'PROPN', 2, compound), f(evening, evening, 'NOUN', 0, root)], Ph0), corrige(Ph0, Ph), silencieux(Ph0, Ph).

% le composé lexicalisé, par séparateur (espace, soudé, trait d'union), chacun seul
test(compose_lexicalise_espace) :- modif(lx_sp, lx_sp, 'NOUN', M), gerond(dancing, G), mg(M, G, [], Specs), nul(Specs).
test(compose_lexicalise_soude) :- modif(lx_sd, lx_sd, 'NOUN', M), gerond(dancing, G), mg(M, G, [], Specs), nul(Specs).
test(compose_lexicalise_trait_d_union) :- modif(lx_tr, lx_tr, 'NOUN', M), gerond(dancing, G), mg(M, G, [], Specs), nul(Specs).
test(compose_lexicalise_par_le_lemme_pluriel) :-      % « lx_sps » de lemme « lx_sp » : le composé de WordNet est celui du lemme
    modif(lx_sps, lx_sp, 'NOUN', M), gerond(dancing, G), mg(M, G, [], Specs), nul(Specs).
% le composé s'écrit avec la FORME du texte : le lemme erroné de l'analyseur n'y change rien
test(compose_lexicalise_par_la_forme) :-
    modif(lx_sp, lx_spp, 'NOUN', M), gerond(dancing, G), mg(M, G, [], Specs), nul(Specs).
% positif : aucun séparateur ne donne un nom de WordNet
test(compose_non_lexicalise) :-
    modif(lx_none, lx_none, 'NOUN', M), gerond(dancing, G), mg(M, G, [], Specs), analyse(Specs, Ph0), corrige(Ph0, Ph), reecrit(Ph).
% un composé que WordNet ne connaît que comme verbe n'est pas un nom de WordNet
test(compose_connu_comme_verbe_seulement) :-
    modif(lx_vb, lx_vb, 'NOUN', M), gerond(dancing, G), mg(M, G, [], Specs), analyse(Specs, Ph0), corrige(Ph0, Ph), reecrit(Ph).
% le composé lexicalisé écarte la réécriture même avec un dépendant propre
test(compose_lexicalise_avec_dependant) :-
    modif(lx_sp, lx_sp, 'NOUN', M), gerond(dancing, G),
    mg(M, G, [f(in, in, 'ADP', 5, case), f(the, the, 'DET', 5, det), f(wilderness, wilderness, 'NOUN', 2, nmod)], Specs), nul(Specs).

% le gérondif est modificateur d'un composé (« wedding feast », « hermit dancing room ») : jamais la tête, rien n'est réécrit
test(gerondif_modificateur_d_un_compose) :-
    nul([f(hermit, hermit, 'NOUN', 2, compound), f(dancing, dancing, 'NOUN', 3, compound), f(room, room, 'NOUN', 0, root)]).
% une préposition avant le groupe nominal (« St. Francis of Assisi preaching » : le nom est le terme de « of »)
test(preposition_avant_le_nom) :-
    nul([f('Francis', 'Francis', 'PROPN', 0, root), f(of, of, 'ADP', 4, case), f('Jerome', 'Jerome', 'PROPN', 4, compound),
         f(dancing, dancing, 'NOUN', 1, nmod)]).
% le nom doit précéder immédiatement le gérondif
test(nom_non_adjacent) :-
    nul([f(hermit, hermit, 'NOUN', 4, compound), f(old, old, 'ADJ', 4, amod), f(and, and, 'CCONJ', 4, cc), f(dancing, dancing, 'NOUN', 0, root)]).
% un gérondif déjà analysé comme verbe : pas touché (hormis son lemme : S2)
test(gerondif_deja_verbe) :-
    nul([f(an, a, 'DET', 3, det), f(hermit, hermit, 'NOUN', 3, compound), f(kneeling, kneel, 'VERB', 0, root)]).
% un gérondif qui n'est pas étiqueté NOUN (ADJ, PROPN)
test(gerondif_adjectif) :-
    nul([f(hermit, hermit, 'NOUN', 2, compound), f(dancing, dancing, 'ADJ', 0, root)]).
% un mot en -ing sans -ing (« king » : lemme verbal absent)
test(pas_de_ing) :- nul([f('Jerome', 'Jerome', 'PROPN', 2, compound), f(king, king, 'NOUN', 0, root)]).
% un mot en -ing qui est la tête d'un modificateur mais dont le « compound » n'est pas un dépendant du gérondif
test(compound_d_une_autre_tete) :-
    nul([f(hermit, hermit, 'NOUN', 3, compound), f(wilderness, wilderness, 'NOUN', 0, root), f(dancing, dancing, 'NOUN', 2, nmod)]).

:- end_tests(spec_domaine_ing).

% ================================================================================================================================
% G-patient : un dépendant propre, ou un verbe sans cadre transitif
% ================================================================================================================================

:- begin_tests(spec_g_patient).

% « hermit hunting » (hunt : cadre 8, transitif) avec UN dépendant du gérondif de type R
avec_dependant(R, Specs) :-
    modif(hermit, hermit, 'NOUN', M), gerond(hunting, G),
    (   R == advmod -> D = f(there, there, 'ADV', 2, advmod)
    ;   memberchk(R, [xcomp, ccomp]) -> D = f(rest, rest, 'VERB', 2, R)
    ;   D = f(wilderness, wilderness, 'NOUN', 2, R) ),
    mg(M, G, [D], Specs).

% G-patient : chacun des sept types de dépendant propre permet la réécriture
test(dependant_propre_obj) :- dep_reecrit(obj).
test(dependant_propre_iobj) :- dep_reecrit(iobj).
test(dependant_propre_obl) :- dep_reecrit(obl).
test(dependant_propre_nmod) :- dep_reecrit(nmod).
test(dependant_propre_advmod) :- dep_reecrit(advmod).
test(dependant_propre_xcomp) :- dep_reecrit(xcomp).
test(dependant_propre_ccomp) :- dep_reecrit(ccomp).
dep_reecrit(R) :- avec_dependant(R, Specs), analyse(Specs, Ph0), corrige(Ph0, Ph), reecrit(Ph).

% et seulement ceux-là : un autre dépendant ne lève pas le doute (le gérondif transitif, sans objet, garde le nom patient possible)
test(autres_dependants_ne_levent_pas_le_doute) :-
    forall(member(R, [punct, conj, cc, appos, acl, amod, det, case, mark, nsubj, dep, flat, parataxis, discourse, vocative]),
           ( avec_dependant(R, Specs), analyse(Specs, Ph0), corrige(Ph0, Ph), ok(R, ecarte_patient(Ph0, Ph)) )).
% la relation d'un dépendant peut porter un sous-type (« nmod:poss ») : le type de base fait foi
test(sous_type_de_nmod_compte) :-
    modif(hermit, hermit, 'NOUN', M), gerond(hunting, G),
    mg(M, G, [f(wilderness, wilderness, 'NOUN', 2, 'nmod:tmod')], Specs), analyse(Specs, Ph0), corrige(Ph0, Ph), reecrit(Ph).
% le dépendant doit être celui du GÉRONDIF : un complément du nom, ou d'un troisième mot, ne compte pas
test(dependant_du_nom_ne_compte_pas) :-
    modif(hermit, hermit, 'NOUN', M), gerond(hunting, G),
    mg(M, G, [f(wilderness, wilderness, 'NOUN', 1, nmod)], Specs), analyse(Specs, Ph0), corrige(Ph0, Ph),
    ecarte_patient(Ph0, Ph).
test(dependant_d_un_dependant_ne_compte_pas) :-
    modif(hermit, hermit, 'NOUN', M), gerond(hunting, G),
    mg(M, G, [f(', ', ', ', 'PUNCT', 2, punct), f(wilderness, wilderness, 'NOUN', 3, nmod)], Specs), analyse(Specs, Ph0), corrige(Ph0, Ph),
    ecarte_patient(Ph0, Ph).

% sans dépendant : transitif => écarté avec la trace ; intransitif => réécrit
test(transitif_sans_dependant_trace) :-
    modif(hermit, hermit, 'NOUN', M), gerond(hunting, G), mg(M, G, [], Specs), analyse(Specs, Ph0), corrige(Ph0, Ph),
    ecarte_patient(Ph0, Ph), analyse_corrigee:note(gerondif_non_reecrit(patient_possible)).
test(intransitif_sans_dependant_reecrit) :-
    modif(hermit, hermit, 'NOUN', M), gerond(dancing, G), mg(M, G, [], Specs), analyse(Specs, Ph0), corrige(Ph0, Ph), reecrit(Ph).
test(verbe_sans_aucun_cadre_est_intransitif) :-
    modif(hermit, hermit, 'NOUN', M), gerond(sleeping, G), mg(M, G, [], Specs), analyse(Specs, Ph0), corrige(Ph0, Ph), reecrit(Ph).
% un verbe à deux sens, l'un transitif : le doute
test(un_sens_transitif_suffit) :-
    modif(hermit, hermit, 'NOUN', M), gerond(walking, G), mg(M, G, [], Specs), analyse(Specs, Ph0), corrige(Ph0, Ph),
    ecarte_patient(Ph0, Ph).
test(cadres_2_et_8_dans_un_synset) :-
    modif(hermit, hermit, 'NOUN', M), gerond(preaching, G), mg(M, G, [], Specs), analyse(Specs, Ph0), corrige(Ph0, Ph),
    ecarte_patient(Ph0, Ph).
% un cadre qui vaut pour le seul 2e mot du synset (« cruise » transitif ; « sail » non)
test(cadre_du_deuxieme_mot) :-
    modif(hermit, hermit, 'NOUN', M), gerond(cruising, G), mg(M, G, [], Specs), analyse(Specs, Ph0), corrige(Ph0, Ph),
    ecarte_patient(Ph0, Ph).
test(cadre_de_l_autre_mot_ne_compte_pas) :-
    modif(hermit, hermit, 'NOUN', M), gerond(sailing, G), mg(M, G, [], Specs), analyse(Specs, Ph0), corrige(Ph0, Ph), reecrit(Ph).

% chacun des 35 numéros de cadre : transitif exactement pour 5, 8 à 11, 14 à 21, 24, 25, 30, 31 (en-tête, condition 7)
test(chaque_numero_de_cadre) :-
    forall(between(1, 35, N),
           ( atom_concat(vf, N, V), atom_concat(V, ing, G), modif(hermit, hermit, 'NOUN', M), gerond(G, Gs), mg(M, Gs, [], Specs),
             analyse(Specs, Ph0), corrige(Ph0, Ph),
             (   cadre_transitif(N) -> ok(cadre(N), ecarte_patient(Ph0, Ph))
             ;   ok(cadre(N), reecrit(Ph)) ) )).

% sans cadres verbaux dans la base (la base réelle n'a pas wordnet:fr/3) : le doute reste ; seul un dépendant propre réécrit
test(sans_cadres_sans_dependant) :-
    modif(hermit, hermit, 'NOUN', M), gerond(dancing, G), mg(M, G, [], Specs), analyse(Specs, Ph0),
    avec_lexique, sans_cadres, corriger_une(en, Ph0, Ph), ecarte_patient(Ph0, Ph).
test(sans_cadres_avec_dependant) :-
    avec_dependant(obl, Specs), analyse(Specs, Ph0), avec_lexique, sans_cadres,
    corriger_une(en, Ph0, Ph), reecrit(Ph).

:- end_tests(spec_g_patient).

% ================================================================================================================================
% S2 : le lemme verbal
% ================================================================================================================================

:- begin_tests(spec_s2).

lv(Forme, Lemme0, Lemme, Tr) :-
    avec_lexique,
    % la sortie reste libre à l'appel : lier la sortie avant l'appel changerait les clauses essayées
    corriger_une(en, [phrase([mot(1, Forme, Lemme0, 'VERB', ['VerbForm'='Part'], 0, root, 0, 9)])], Ph),
    Ph = [phrase([mot(_, _, Lemme, 'VERB', Tr, _, _, _, _)])].
corrige_lemme(Forme, Lemme0, Lemme) :- lv(Forme, Lemme0, Lemme, Tr), Lemme \== Lemme0, memberchk('LemmeOrigine'=Lemme0, Tr).
intact(Forme, Lemme0) :- lv(Forme, Lemme0, Lemme0, Tr), \+ memberchk('LemmeOrigine'=_, Tr).

% les cas de la spécification
test(spinn) :- corrige_lemme(spinning, spinn, spin).
test(worshipp) :- corrige_lemme(worshipping, worshipp, worship).
test(flogge) :- corrige_lemme(flogged, flogge, flog).
test(enthron) :- corrige_lemme(enthroned, enthron, enthrone).
test(slain_exception) :- corrige_lemme(slain, slain, slay).

% une règle de suffixe de morphy chacune, un lemme unique
test(regle_s) :- corrige_lemme(spins, spinz, spin).             % s -> ''
test(regle_ies) :- corrige_lemme(carries, carri, carry).         % ies -> y
test(regle_es_e) :- corrige_lemme(leaves, leav, leave).          % es -> e
test(regle_es_vide) :- corrige_lemme(boxes, boxxe, box).         % es -> ''
test(regle_ed_e) :- corrige_lemme(enthroned, enthron, enthrone).   % ed -> e
test(regle_ed_vide) :- corrige_lemme(walked, walkd, walk).             % ed -> ''
test(regle_ing_e) :- corrige_lemme(rescuing, rescuin, rescue).   % ing -> e
test(regle_ing_vide) :- corrige_lemme(walking, walkin, walk).     % ing -> ''
test(exception_avant_les_regles) :- corrige_lemme(dying, dyin, die).      % exc(v, dying, die) ; la règle ing -> e donnerait dye
test(exception_irreguliere) :- corrige_lemme(wept, wep, weep).

% zéro lemme : rien n'est inventé ; plusieurs lemmes (règles ou exceptions) : rien n'est inventé
test(zero_lemme_forme_absente) :- intact(zorbing, zorb).
test(zero_lemme_forme_connue_comme_nom_seulement) :- intact(sawn, sawn).
test(deux_lemmes_regles) :- intact(waxed, waxz).            % wax et waxe : deux lemmes verbaux
test(deux_lemmes_ing) :- intact(hoping, hopin).             % hop... hoping : hop, hope
test(deux_lemmes_exceptions) :- intact(ambi, ambi).         % exc(v, ambi, ambiguo) et exc(v, ambi, ambigua)
test(deux_lemmes_pott) :- intact(potted, pottx).            % pott et potte
% un lemme qui est déjà un verbe de WordNet n'est pas touché, même quand le verbe de la forme est un autre
test(lemme_deja_verbal) :- intact(dying, dye), intact(spinning, spin), intact(tied, tie).
test(lemme_verbal_unique_mais_identique) :- intact(spinning, spin).

% seuls les mots VERB
test(seul_verb_est_corrige) :-
    avec_lexique, forall(member(C, ['NOUN', 'ADJ', 'AUX', 'PROPN']),
        ( Ph0 = [phrase([mot(1, spinning, spinn, C, [], 0, root, 0, 9)])], corriger_une(en, Ph0, Ph), ok(C, Ph == Ph0) )).

% une forme qui n'est ni en -ing ni en -ed et qui est un nom concret : l'étiquette est douteuse (« dove » : la colombe)
test(forme_nom_concret_par_fichier) :-
    fichiers_noms(Fs),
    forall(member(Fich, Fs),
           ( verbe_s_de_fichier(Fich, V), atom_concat(V, s, Forme), atom_concat(V, z, Mauvais),
             (   ambigu_fichier(Fich) -> ok(Fich, intact(Forme, Mauvais))
             ;   ok(Fich, corrige_lemme(Forme, Mauvais, V)) ) )).
test(dove_exception_et_nom_animal) :- intact(dove, dove).
% un nom de groupe (« slains ») n'est pas un nom concret : le lemme est corrigé (voir forme_nom_concret_par_fichier : noun.group)
% mais une forme en -ing ou en -ed qui est aussi un nom concret est corrigée (« bearing » : un artéfact)
test(forme_en_ing_nom_concret_corrigee) :- corrige_lemme(bearing, bearin, bear).
test(forme_en_ed_nom_concret_corrigee) :-
    avec_lexique, assertz(wordnet:s(6001, 1, sawed, n, 1, 5)), assertz(wordnet:lexfile(6001, 'noun.artifact')),
    corriger_une(en, [phrase([mot(1, sawed, sawe, 'VERB', [], 0, root, 0, 9)])], Ph),
    Ph = [phrase([mot(_, _, L, 'VERB', _, _, _, _, _)])], L == saw.

% plusieurs mots : seul le lemme faux est corrigé, l'ordre et le reste sont conservés
test(deux_verbes_dans_une_phrase) :-
    avec_lexique,
    Ph0 = [phrase([mot(1, spinning, spinn, 'VERB', [], 0, root, 0, 7), mot(2, and, and, 'CCONJ', [], 3, cc, 8, 11),
                   mot(3, flogged, flogge, 'VERB', [], 1, conj, 12, 19)])],
    corriger_une(en, Ph0, Ph),
    Ph = [phrase([mot(1, spinning, spin, 'VERB', Tr1, 0, root, 0, 7), M2, mot(3, flogged, flog, 'VERB', Tr3, 1, conj, 12, 19)])],
    M2 = mot(2, and, and, 'CCONJ', [], 3, cc, 8, 11),
    memberchk('LemmeOrigine'=spinn, Tr1), memberchk('LemmeOrigine'=flogge, Tr3).

% la trace d'un lemme corrigé est une NOTE de compilation : elle ne rend pas la compilation partielle
test(trace_lemme_corrige_est_une_note) :-
    avec_lexique,
    corriger_une(en, [phrase([mot(1, spinning, spinn, 'VERB', [], 0, root, 0, 7)])], Ph),
    traces(Ph, Rs), Rs == [lemme_corrige(spinning, spinn, spin)], analyse_corrigee:note(lemme_corrige(spinning, spinn, spin)).
test(aucune_trace_pour_un_lemme_intact) :-
    avec_lexique, corriger_une(en, [phrase([mot(1, closed, close, 'VERB', [], 0, root, 0, 7)])], Ph),
    traces(Ph, Rs), Rs == [].

:- end_tests(spec_s2).

% ================================================================================================================================
% Le français n'est pas touché
% ================================================================================================================================

:- begin_tests(spec_francais).

% une définition française au gérondif apparent : « un ermite lisant » (lisant : participe présent) ; ni F1 ni S2
ph_ermite([phrase([mot(1, un, un, 'DET', ['Definite'='Ind'], 2, det, 0, 2), mot(2, ermite, ermite, 'NOUN', ['Number'='Sing'], 0, root, 3, 9),
                   mot(3, lisant, lire, 'VERB', ['VerbForm'='Part', 'Tense'='Pres'], 2, acl, 10, 16)])]).
test(ermite_lisant_inchange) :-
    avec_lexique, ph_ermite(Ph0), corriger_une(fr, Ph0, Ph), Ph == Ph0.
% même avec une analyse qui ressemble au défaut anglais (nom en compound + « nom » en -ing) : le français n'est pas corrigé
test(analyse_du_defaut_anglais_en_francais) :-
    analyse([f(hermit, hermit, 'NOUN', 2, compound), f(dancing, dancing, 'NOUN', 0, root)], Ph0),
    avec_lexique, corriger_une(fr, Ph0, Ph), Ph == Ph0.
% S2 non plus : un lemme de verbe qui n'est pas un verbe anglais n'est pas « corrigé » en français
test(lemme_francais_inchange) :-
    avec_lexique, Ph0 = [phrase([mot(1, spinning, spinn, 'VERB', [], 0, root, 0, 9)])],
    corriger_une(fr, Ph0, Ph), Ph == Ph0.
% par le chemin du compilateur : la correction de l'analyse du libellé français est l'identité
test(chemin_du_compilateur_en_francais) :-
    avec_lexique, ph_ermite(Ph0), corrigee_une(fr, 'un ermite lisant', Ph0, Ph), Ph == Ph0.
test(chemin_du_compilateur_defaut_anglais_en_francais) :-
    analyse([f(hermit, hermit, 'NOUN', 2, compound), f(dancing, dancing, 'NOUN', 0, root)], Ph0),
    avec_lexique, corrigee_une(fr, 'ermite dancing', Ph0, Ph), Ph == Ph0.
% sans trace pour le français
test(aucune_trace_en_francais) :-
    analyse([f(hermit, hermit, 'NOUN', 2, compound), f(dancing, dancing, 'NOUN', 0, root)], Ph0),
    avec_lexique, corriger_une(fr, Ph0, Ph), traces(Ph, Rs), Rs == [].
% et l'anglais, avec la même analyse, est bien réécrit (le test ne passe pas à vide)
test(le_meme_en_anglais_est_reecrit) :-
    analyse([f(hermit, hermit, 'NOUN', 2, compound), f(dancing, dancing, 'NOUN', 0, root)], Ph0), corrige(Ph0, Ph), reecrit(Ph).

:- end_tests(spec_francais).

% ================================================================================================================================
% G-perte (C1) : la réécriture ne perd rien ; sinon l'analyse d'origine, pour la définition entière
% ================================================================================================================================

:- begin_tests(spec_g_perte, [setup(charger_morphologie_essai), cleanup(retirer_morphologie_essai)]).

% la définition entière : l'analyse corrigée par le chemin du compilateur (réécriture, puis comparaison des contributions)
corrigee(Specs, Texte, Ph0, Ph) :-
    analyse(Specs, Ph0), avec_lexique, corrigee_une(en, Texte, Ph0, Ph).

salome(Prep, Specs) :-
    Specs = [f('Salome', 'Salome', 'PROPN', 2, compound), f(dancing, dancing, 'NOUN', 0, root), f(Prep, Prep, 'ADP', 5, case),
             f(the, the, 'DET', 5, det), f(banquet, banquet, 'NOUN', 2, nmod)].

% « Salome dancing during the banquet » : « during » perd son lien : l'analyse d'origine est gardée, avec la trace perte
test(salome_during_abstention) :-
    salome(during, S), corrigee(S, 'Salome dancing during the banquet', Ph0, Ph),
    mot_(Ph, 2, mot(2, dancing, dancing, 'NOUN', Tr, 0, root, _, _)), memberchk('NonReecrit'=perte(P), Tr), memberchk(during, P),
    \+ memberchk('Reecrit'=gerondif, Tr),
    traces(Ph, Rs), memberchk(gerondif_non_reecrit(perte(P)), Rs), \+ memberchk(gerondif_reecrit(_, _), Rs),
    analyse_corrigee:note(gerondif_non_reecrit(perte(P))),
    % l'arbre est celui d'origine
    Ph0 = [phrase(M0)], Ph = [phrase(M1)],
    maplist([mot(I, F, L, C, _, H, R, D, Fi), mot(I, F, L, C, _, H, R, D, Fi)]>>true, M0, M1).
test(salome_by_abstention) :-
    salome(by, S), corrigee(S, 'Salome dancing by the banquet', _, Ph),
    trait(Ph, 2, 'NonReecrit', perte(P)), memberchk(by, P).
% une préposition de lieu (« before ») : lot 3 : (SPEC_LOT3_DETECTEURS.md § 3, F-33) « before » est dans lieu_case/1 : le rôle lieu efface la préposition, qui n'est plus tenue
% pour couverte : perte([before]), la réécriture est abandonnée, l'analyse d'origine est rendue (avant : « garde son lien comme rôle, réécriture gardée »)
test(salome_before_gardee) :-
    corrigee([f('Salome', 'Salome', 'PROPN', 2, compound), f(dancing, dancing, 'NOUN', 0, root), f(before, before, 'ADP', 4, case),
              f('Herod', 'Herod', 'PROPN', 2, nmod)], 'Salome dancing before Herod', Ph0, Ph),
    \+ trait(Ph, 2, 'Reecrit', gerondif),                                           % lot 3 : abandonnée (avant : réécriture gardée)
    trait(Ph, 2, 'NonReecrit', perte(P)), assertion(P == [before]),
    mot_(Ph, 2, mot(2, dancing, dancing, 'NOUN', _, 0, root, _, _)),                % lot 3 : l'analyse d'origine
    Ph0 = [phrase(M0)], Ph = [phrase(M1)],
    maplist([mot(I, F, L, C, _, H, R, D, Fi), mot(I, F, L, C, _, H, R, D, Fi)]>>true, M0, M1).
test(hermit_in_the_wilderness_gardee) :-
    corrigee([f(hermit, hermit, 'NOUN', 2, compound), f(dancing, dancing, 'NOUN', 0, root), f(in, in, 'ADP', 5, case),
              f(the, the, 'DET', 5, det), f(wilderness, wilderness, 'NOUN', 2, nmod)], 'hermit dancing in the wilderness', _, Ph),
    \+ trait(Ph, 2, 'Reecrit', gerondif),                                           % lot 3 : « in » est dans lieu_case/1 : abandonnée (avant : réécriture gardée)
    trait(Ph, 2, 'NonReecrit', perte(P)), assertion(P == [in]).
% lot 3 : le positif d'avant (réécriture gardée, rien n'est perdu) sur un cas sans préposition à couvrir ; ses assertions d'avant, inchangées
test(sans_preposition_la_reecriture_est_gardee) :-
    corrigee([f(hermit, hermit, 'NOUN', 2, compound), f(dancing, dancing, 'NOUN', 0, root)], 'hermit dancing', _, Ph),
    trait(Ph, 2, 'Reecrit', gerondif), \+ trait(Ph, 2, 'NonReecrit', _), mot_(Ph, 2, mot(2, _, dance, 'VERB', _, 1, acl, _, _)).
% lot 3 : « with » est dans instrument_case/1 : plus couverte par le rôle instrument (§ 3 : le cas de 43C734, sur la fixture salome/2) : perte([with]), abandon
test(salome_with_abandon) :-
    salome(with, S), corrigee(S, 'Salome dancing with the banquet', _, Ph),
    \+ trait(Ph, 2, 'Reecrit', gerondif), trait(Ph, 2, 'NonReecrit', perte(P)), assertion(P == [with]).
% lot 3 : le symétrique : une préposition HORS de lieu_case/1 et d'instrument_case/1 (agent_case/1 : « by ») reste couverte par son rôle ; la comparaison elle-même
% (pertes_de_contribution/3), sur des contributions écrites à la main : r(Prép, Compl)-Prép avant, ro(Rôle, Compl)-Rôle après
test(lot3_preposition_de_lieu_ou_d_instrument_non_couverte, [forall(member(P-Ro, [in-lieu, on-lieu, before-lieu, at-lieu, dans-lieu, sous-lieu, with-instrument, avec-instrument]))]) :-
    requetes_iconclass:pertes_de_contribution([r(P, e)-P], [ro(Ro, e)-Ro], Pertes), assertion(Pertes == [P]).
test(lot3_preposition_hors_lieu_et_instrument_reste_couverte, [forall(member(P-Ro, [by-agent, par-agent]))]) :-
    requetes_iconclass:pertes_de_contribution([r(P, e)-P], [ro(Ro, e)-Ro], Pertes), assertion(Pertes == []).
test(lot3_role_d_un_autre_complement_ne_couvre_pas, [forall(member(P-Ro, [by-agent, in-lieu]))]) :-
    requetes_iconclass:pertes_de_contribution([r(P, e)-P], [ro(Ro, autre)-Ro], Pertes), assertion(Pertes == [P]).
% un mot plein perdu (un participe d'un gérondif nom, « kneeling », plus lu sous un verbe) : abstention
test(mot_plein_perdu) :-
    corrigee([f(hermit, hermit, 'NOUN', 2, compound), f(dancing, dancing, 'NOUN', 0, root), f(',', ',', 'PUNCT', 5, punct),
              f(kneeling, kneel, 'VERB', 2, acl)], 'hermit dancing, kneeling', _, Ph),
    trait(Ph, 2, 'NonReecrit', perte(P)), memberchk(kneeling, P).
% l'abstention vaut pour la définition ENTIÈRE : un autre gérondif, réécrit sans perte, est lui aussi rendu à l'analyse d'origine
test(abstention_de_la_definition_entiere) :-
    corrigee([f('Salome', 'Salome', 'PROPN', 2, compound), f(dancing, dancing, 'NOUN', 0, root), f(during, during, 'ADP', 5, case),
              f(the, the, 'DET', 5, det), f(banquet, banquet, 'NOUN', 2, nmod), f(',', ',', 'PUNCT', 9, punct),
              f(hermit, hermit, 'NOUN', 8, compound), f(kneeling, kneeling, 'NOUN', 2, conj)],
             'Salome dancing during the banquet, hermit kneeling', _, Ph),
    \+ trait(Ph, 2, 'Reecrit', gerondif), \+ trait(Ph, 8, 'Reecrit', gerondif),
    mot_(Ph, 8, mot(8, kneeling, _, 'NOUN', _, _, _, _, _)).
% deux gérondifs : l'un écarté (patient possible), l'autre réécrit puis rendu pour une perte : chacun garde sa trace
test(patient_possible_et_perte_dans_une_definition) :-
    corrigee([f(hermit, hermit, 'NOUN', 2, compound), f(hunting, hunting, 'NOUN', 0, root), f(',', ',', 'PUNCT', 5, punct),
              f('Salome', 'Salome', 'PROPN', 5, compound), f(dancing, dancing, 'NOUN', 2, conj), f(during, during, 'ADP', 8, case),
              f(the, the, 'DET', 8, det), f(banquet, banquet, 'NOUN', 5, nmod)],
             'hermit hunting, Salome dancing during the banquet', _, Ph),
    trait(Ph, 2, 'NonReecrit', patient_possible), trait(Ph, 5, 'NonReecrit', perte(P)), memberchk(during, P),
    \+ trait(Ph, 5, 'Reecrit', gerondif), \+ trait(Ph, 2, 'Reecrit', gerondif),
    traces(Ph, Rs), memberchk(gerondif_non_reecrit(patient_possible), Rs), memberchk(gerondif_non_reecrit(perte(P)), Rs).
% pas de comparaison sans réécriture : une analyse que la règle ne touche pas est rendue telle quelle
test(rien_a_comparer) :-
    corrigee([f(a, a, 'DET', 2, det), f(hermit, hermit, 'NOUN', 0, root)], 'a hermit', Ph0, Ph), Ph == Ph0.
% l'abstention ne défait pas S2 : le lemme verbal d'un VERB reste corrigé dans l'analyse d'origine
test(abstention_garde_s2) :-
    corrigee([f('Salome', 'Salome', 'PROPN', 2, compound), f(dancing, dancing, 'NOUN', 0, root), f(during, during, 'ADP', 5, case),
              f(the, the, 'DET', 5, det), f(banquet, banquet, 'NOUN', 2, nmod), f(',', ',', 'PUNCT', 7, punct),
              f(spinning, spinn, 'VERB', 2, conj)], 'Salome dancing during the banquet, spinning', _, Ph),
    trait(Ph, 2, 'NonReecrit', perte(_)),
    mot_(Ph, 7, mot(7, spinning, spin, 'VERB', Tr, _, _, _, _)), memberchk('LemmeOrigine'=spinn, Tr).

:- end_tests(spec_g_perte).

% ================================================================================================================================
% C3 : la règle de statut, de bout en bout, par l'adaptateur (analyses écrites à la main)
% ================================================================================================================================

:- begin_tests(spec_statut_adaptateur, [setup(charger_morphologie_essai), cleanup(retirer_morphologie_essai)]).

adapte(Texte, Specs, Statut, Raisons) :-
    analyse(Specs, Ph), avec_lexique,
    % la première solution seulement : une solution suivante (le compilateur laisse des points de choix) masquerait un statut faux
    once(adaptateur_scene:compiler_definition(spec, Texte, Ph, adaptation(compilation(_, _, _, _, _, Statut, Raisons, _), _, _, _))).

hermit_in_wilderness([f(hermit, hermit, 'NOUN', 2, compound), f(dancing, dancing, 'NOUN', 0, root), f(in, in, 'ADP', 5, case),
                      f(the, the, 'DET', 5, det), f(wilderness, wilderness, 'NOUN', 2, nmod)]).
man_spinning([f(a, a, 'DET', 2, det), f(man, man, 'NOUN', 0, root), f(spinning, spinn, 'VERB', 2, acl), f(with, with, 'ADP', 6, case),
              f(a, a, 'DET', 6, det), f(distaff, distaff, 'NOUN', 3, obl)]).

% une définition réécrite reste partielle (décision de sûreté) ; la raison est gerondif_reecrit
% lot 3 : (SPEC_LOT3_DETECTEURS.md § 3) « in » est dans lieu_case/1 : la réécriture de « hermit dancing in the wilderness » est abandonnée : gerondif_non_reecrit(perte([in])), plus de
% gerondif_reecrit (avant : réécrite, partielle). Le statut d'une définition abandonnée n'est pas fixé par le § 3 : ce test ne l'affirme pas.
test(gerondif_reecrit_est_partielle) :-
    hermit_in_wilderness(S), adapte('hermit dancing in the wilderness', S, _, Rs),
    memberchk(gerondif_non_reecrit(perte([in])), Rs), \+ memberchk(gerondif_reecrit(_, _), Rs).
% lot 3 : le positif d'avant (réécrite, partielle, raison gerondif_reecrit), sur un gérondif sans préposition à couvrir ; assertions d'avant inchangées
test(gerondif_reecrit_sans_preposition_est_partielle) :-
    adapte('hermit dancing', [f(hermit, hermit, 'NOUN', 2, compound), f(dancing, dancing, 'NOUN', 0, root)], St, Rs),
    St == partielle, memberchk(gerondif_reecrit(dancing, dance), Rs).
test(gerondif_reecrit_pas_compilee) :-
    hermit_in_wilderness(S), adapte('hermit dancing in the wilderness', S, St, _), St \== compilee.
% plusieurs réécritures différentes : toujours partielle
test(gerondifs_reecrits_partielles) :-
    forall(member(G-V, [dancing-dance, kneeling-kneel, sleeping-sleep, sailing-sail]),
           ( ok(G, ( analyse([f(hermit, hermit, 'NOUN', 2, compound), f(G, G, 'NOUN', 0, root)], Ph), avec_lexique,
                     once(adaptateur_scene:compiler_definition(spec, hermit, Ph, adaptation(compilation(_, _, _, _, _, St, Rs, _), _, _, _))),
                     St == partielle, memberchk(gerondif_reecrit(G, V), Rs) )) )).
test(gerondif_reecrit_plus_lemme_corrige_est_partielle) :-
    adapte('hermit dancing, spinning',
           [f(hermit, hermit, 'NOUN', 2, compound), f(dancing, dancing, 'NOUN', 0, root), f(',', ',', 'PUNCT', 4, punct),
            f(spinning, spinn, 'VERB', 2, conj)], St, Rs),
    memberchk(gerondif_reecrit(_, _), Rs), memberchk(lemme_corrige(spinning, spinn, spin), Rs), St == partielle.
% un lemme corrigé seul : une note, la définition reste compilée
test(lemme_corrige_seul_reste_compilee) :-
    man_spinning(S), adapte('a man spinning with a distaff', S, St, Rs),
    St == compilee, memberchk(lemme_corrige(spinning, spinn, spin), Rs).
test(lemme_corrige_seul_aucune_autre_raison) :-
    man_spinning(S), adapte('a man spinning with a distaff', S, St, Rs),
    St == compilee, Rs == [lemme_corrige(spinning, spinn, spin)].
% la même définition sans lemme faux : compilée, sans raison (le témoin)
test(le_temoin_sans_correction_est_compilee) :-
    adapte('a man spinning with a distaff',
           [f(a, a, 'DET', 2, det), f(man, man, 'NOUN', 0, root), f(spinning, spin, 'VERB', 2, acl), f(with, with, 'ADP', 6, case),
            f(a, a, 'DET', 6, det), f(distaff, distaff, 'NOUN', 3, obl)], St, Rs),
    St == compilee, Rs == [].
% la note n'est pas une raison de statut ; la réécriture en est une
test(note_et_raison_de_statut) :-
    analyse_corrigee:note(lemme_corrige(a, b, c)),
    analyse_corrigee:note(gerondif_non_reecrit(patient_possible)),
    analyse_corrigee:note(gerondif_non_reecrit(perte([x]))),
    \+ analyse_corrigee:note(gerondif_reecrit(a, b)),
    \+ analyse_corrigee:note(non_lie([])), \+ analyse_corrigee:note(non_couvert(x)).
% l'abstention (patient possible, perte) : l'analyse d'origine est lue et la définition ne peut pas être « compilee » avec une trace de réécriture
test(abstention_ne_laisse_pas_de_gerondif_reecrit) :-
    salome_during(S), adapte('Salome dancing during the banquet', S, _, Rs),
    memberchk(gerondif_non_reecrit(perte(P)), Rs), memberchk(during, P), \+ memberchk(gerondif_reecrit(_, _), Rs).
test(abstention_patient_possible_trace) :-
    adapte('hermit hunting', [f(hermit, hermit, 'NOUN', 2, compound), f(hunting, hunting, 'NOUN', 0, root)], _, Rs),
    memberchk(gerondif_non_reecrit(patient_possible), Rs), \+ memberchk(gerondif_reecrit(_, _), Rs).
salome_during([f('Salome', 'Salome', 'PROPN', 2, compound), f(dancing, dancing, 'NOUN', 0, root), f(during, during, 'ADP', 5, case),
               f(the, the, 'DET', 5, det), f(banquet, banquet, 'NOUN', 2, nmod)]).
% une définition sans correction : aucune trace, le statut est celui de la lecture
test(sans_correction_aucune_trace) :-
    adapte('a hermit', [f(a, a, 'DET', 2, det), f(hermit, hermit, 'NOUN', 0, root)], _, Rs),
    \+ memberchk(gerondif_reecrit(_, _), Rs), \+ memberchk(lemme_corrige(_, _, _), Rs), \+ memberchk(gerondif_non_reecrit(_), Rs).
% les mêmes règles de statut des deux côtés : requetes_iconclass et adaptateur_scene appliquent la même note/1
test(les_deux_cotes_utilisent_la_meme_definition_de_note) :-
    forall(member(R, [lemme_corrige(a, b, c), gerondif_non_reecrit(patient_possible), gerondif_reecrit(a, b), non_lie([v(e)])]),
           ( ( analyse_corrigee:note(R) -> N = oui ; N = non ),
             ( R = gerondif_reecrit(_, _) -> N == non ; R = non_lie(_) -> N == non ; N == oui ) )).

:- end_tests(spec_statut_adaptateur).

% ================================================================================================================================
% C3 : la règle de statut sur de vraies notations (compiler/3, base réelle dans un sous-processus)
% ================================================================================================================================

:- dynamic base_r/4, base_changee/1, base_chargee/0.

base_disponible :-
    getenv('OEDIPAMAAS_BASE', B),
    atom_concat(B, '/wordnet.qlf', W), atom_concat(B, '/iconclass.qlf', I), exists_file(W), exists_file(I),
    (   atom_concat(B, '/libelles_lus.qlf', L), exists_file(L) -> true       % comme test_compilation_fidelite.pl : le .qlf ou le .pl
    ;   atom_concat(B, '/libelles_lus.pl', L2), exists_file(L2)
    ).

graine(S) :- ( getenv('OEDIPAMAAS_GRAINE', A), atom_number(A, S0), integer(S0) -> S = S0 ; S = 20261207 ).

% le programme du sous-processus : charger la base, compiler les notations dont l'analyse est changée par la correction (en
% anglais) et un échantillon de la base (graine, taille), en anglais et en français ; une ligne r(N, L, Statut, Raisons).
driver_complet(Socle, Base, Graine, Taille, T) :-
    format(atom(Tete), ':- asserta(user:file_search_path(socle, ~q)).~n', [Socle]),
    driver_corps(Base, Graine, Taille, Corps),
    atom_concat(Tete, Corps, T).
driver_corps(Base, Graine, Taille, C) :-
    format(atom(C),
':- use_module(socle(oedipamaas)).
:- use_module(library(lists)).
:- use_module(library(random)).
main :- catch(go, E, ( print_message(error, E), halt(1) )), halt(0).
go :-
    oedipamaas:charger_base(~q),        % R5 : compiler/3 exige la morphologie ; charger_base la charge (charger_ressources : non)
    (   atom_concat(~q, \'/libelles_lus.qlf\', LL0), exists_file(LL0) -> LL = LL0 ; atom_concat(~q, \'/libelles_lus.pl\', LL) ),
    load_files(LL, []),
    atom_concat(~q, \'/ressources.qlf\', RR), load_files(RR, []),
    use_module(socle(requetes_iconclass)), use_module(socle(libelles_iconclass)), use_module(socle(sujets)),
    use_module(socle(conllu)), use_module(socle(definitions)),
    use_module(socle(renforcement), []),
    %% SPEC_COORD_CLASSES, § 3 : règle d\'essai tant que l\'entrée n\'est pas inscrite (sinon les lignes renforcées seraient des « echec »)
    ( renforcement:regle_de_renforcement(coordination_de_classe, _, _) -> true
    ; assertz(renforcement:regle_de_renforcement(coordination_de_classe, \'docs/preuves/COORDINATION_DE_CLASSE.md\', \'revue d essai du test\')) ),
    findall(N, ( libelles_lus:partie(N, en, 1, _, _, _, Ph), Ph \\== [], analyse_corrigee:corriger_analyse(en, Ph, P1), P1 \\== Ph ), Ch0),
    sort(Ch0, Ch),
    findall(N, libelles_lus:partie(N, en, 1, _, _, _, _), Tous0), sort(Tous0, Tous),
    set_random(seed(~d)), random_permutation(Tous, Perm), length(Perm, Len), K is min(~d, Len), length(Pref, K), append(Pref, _, Perm),
    append(Ch, Pref, Ns0), sort(Ns0, Ns),
    forall(member(N, Ch), ( writeq(c(N)), write(\'.\'), nl )),
    forall(( member(N, Ns), member(L, [en, fr]) ), emet(N, L)).
emet(N, L) :-
    (   catch(requetes_iconclass:compiler(N, L, compilation(_, _, _, _, _, St, Rs, _)), _, fail) -> true ; St = echec, Rs = [] ),
    writeq(r(N, L, St, Rs)), write(\'.\'), nl.
:- initialization(main).
',
        [Base, Base, Base, Base, Graine, Taille]).

% charge une fois la sortie du sous-processus (une exception franche si le sous-processus échoue : aucun repli)
charger_base_reelle :-
    (   base_chargee -> true
    ;   getenv('OEDIPAMAAS_BASE', Base), dossier_socle(Socle), graine(Graine), Taille = 1500,
        driver_complet(Socle, Base, Graine, Taille, Texte),
        tmp_file_stream(text, Fichier, S0), write(S0, Texte), close(S0),
        format(atom(Cmd), 'ulimit -v 7000000; LANG=C.UTF-8 LC_ALL=C.UTF-8 exec swipl -q ~w </dev/null', [Fichier]),
        process_create(path(sh), ['-c', Cmd], [stdout(pipe(Out)), stderr(null), process(Pid)]),
        set_stream(Out, encoding(utf8)),
        lire_termes(Out, Ts), close(Out),
        process_wait(Pid, Statut),
        ( Statut == exit(0) -> true ; throw(error(sous_processus_base(Statut), _)) ),
        delete_file(Fichier),
        forall(member(T, Ts), ( T = r(N, L, St, Rs) -> assertz(base_r(N, L, St, Rs)) ; T = c(N) -> assertz(base_changee(N)) ; true )),
        assertz(base_chargee),
        length(Ts, NTs), format(user_error, "base reelle : graine ~d, ~d lignes~n", [Graine, NTs])
    ).
lire_termes(S, Ts) :- read_term(S, T, []), ( T == end_of_file -> Ts = [] ; Ts = [T|Ts1], lire_termes(S, Ts1) ).

raison_de_statut(R) :- \+ analyse_corrigee:note(R).
raison_interdite_sur_compilee(Rs) :- member(R, Rs), \+ renforcement:note_de_compilation(R), !.
raison_interdite_sur_compilee(Rs) :- member(renforcee(Regle), Rs), Regle \== coordination_de_classe, !.
partielle_forcee(Rs) :-          % construction négative/modale ou forme invalide : un autre statut que partielle
    ( member(R, Rs), ( R = construction_negative(_) ; R = construction_modale(_) ; R = mal_formee(_) ) ), !.

:- begin_tests(spec_statut_base, [condition(base_disponible), setup(charger_base_reelle)]).

% des définitions réelles : la notation, la phrase, le statut attendu d'après la règle (réécrite : partielle ; lemme corrigé seul : compilee)
% lot 3 : (SPEC_LOT3_DETECTEURS.md § 3) 43C734 en (« with animals ») et 73C72216 en (« in Sychar ») perdent la réécriture du gérondif : gerondif_non_reecrit(perte([with])) et
% gerondif_non_reecrit(perte([in])), plus de gerondif_reecrit ; déjà partielles, elles le restent (§ 4 : aucune ligne ne passe de partielle à compilee). Les noms de test sont gardés.
test(reecrite_43C734_child_playing_with_animals) :-
    once(base_r('43C734', en, St, Rs)), memberchk(gerondif_non_reecrit(perte([with])), Rs), \+ memberchk(gerondif_reecrit(_, _), Rs), St == partielle.
test(reecrite_73C72216_christ_preaching_in_sychar) :-
    once(base_r('73C72216', en, St, Rs)), memberchk(gerondif_non_reecrit(perte([in])), Rs), \+ memberchk(gerondif_reecrit(_, _), Rs), St == partielle.
test(lemme_corrige_11D322_christ_enthroned) :-
    once(base_r('11D322', en, St, Rs)), memberchk(lemme_corrige(enthroned, enthron, enthrone), Rs), St == compilee.
test(lemme_corrige_11K5_worshipping_the_devil) :-
    once(base_r('11K5', en, St, Rs)), memberchk(lemme_corrige(worshipping, worshipp, worship), Rs), St == compilee.
test(lemme_corrige_11F244_mary_enthroned) :-
    once(base_r('11F244', en, St, Rs)), memberchk(lemme_corrige(enthroned, enthron, enthrone), Rs), St == compilee.

% propriété sur toutes les compilations (les notations changées par la correction + un échantillon de la base, graine OEDIPAMAAS_GRAINE) :
% 1. une raison gerondif_reecrit => jamais compilee (partielle, sauf construction négative, modale ou forme invalide)
test(propriete_gerondif_reecrit_jamais_compilee) :-
    findall(N, ( base_r(N, en, St, Rs), memberchk(gerondif_reecrit(_, _), Rs), St == compilee ), Mauvais), Mauvais == [].
test(propriete_gerondif_reecrit_est_partielle) :-
    findall(N-St, ( base_r(N, en, St, Rs), memberchk(gerondif_reecrit(_, _), Rs), \+ partielle_forcee(Rs), St \== partielle ), Mauvais),
    Mauvais == [].
test(propriete_gerondif_reecrit_existe) :-          % la propriété n'est pas vide
    findall(N, ( base_r(N, en, _, Rs), memberchk(gerondif_reecrit(_, _), Rs) ), Ns), Ns \== [].
% 2. compilee => toutes les raisons sont des notes : lemme_corrige, gerondif_non_reecrit, et, depuis F-28 (R1 : « la note ne rend pas la
% compilation partielle »), la note de renforcement ; la seule règle admise ici est coordination_de_classe (SPEC_COORD_CLASSES, R5)
test(propriete_compilee_ne_porte_que_des_notes) :-
    findall(N-Rs, ( base_r(N, L, compilee, Rs), memberchk(L, [en, fr]), raison_interdite_sur_compilee(Rs) ), Mauvais),
    Mauvais == [].
% 3. un lemme corrigé sans autre raison de statut => compilee ; et il existe de telles définitions
test(propriete_lemme_corrige_seul_est_compilee) :-
    findall(N-St, ( base_r(N, en, St, Rs), memberchk(lemme_corrige(_, _, _), Rs), include(raison_de_statut, Rs, []), St \== compilee ),
            Mauvais), Mauvais == [].
test(propriete_lemme_corrige_seul_existe) :-
    findall(N, ( base_r(N, en, compilee, Rs), memberchk(lemme_corrige(_, _, _), Rs) ), Ns), Ns \== [].
% 4. une abstention (patient possible, perte) est une note : si la définition n'a que cette raison, elle est compilee ; avec une autre raison, partielle
test(propriete_abstention_seule_est_compilee) :-
    findall(N-St, ( base_r(N, en, St, Rs), member(gerondif_non_reecrit(_), Rs), include(raison_de_statut, Rs, []), St \== compilee ),
            Mauvais), Mauvais == [].
test(propriete_abstention_sans_gerondif_reecrit) :-
    findall(N, ( base_r(N, en, _, Rs), member(gerondif_non_reecrit(_), Rs), member(gerondif_reecrit(_, _), Rs) ), Ns), Ns == [].
test(propriete_abstention_existe) :-
    findall(N, ( base_r(N, en, _, Rs), member(gerondif_non_reecrit(_), Rs) ), Ns), Ns \== [].
% 5. le français : aucune trace de F1 ni de S2, jamais
test(propriete_francais_sans_trace) :-
    findall(N, ( base_r(N, fr, _, Rs), member(R, Rs), ( R = gerondif_reecrit(_, _) ; R = lemme_corrige(_, _, _) ; R = gerondif_non_reecrit(_) ) ),
            Mauvais), Mauvais == [].
% 6. le français d'une notation dont l'anglais est corrigé : même statut qu'une compilation française normale (jamais partielle par F1)
test(propriete_changee_en_anglais_francais_sans_gerondif) :-
    forall(( base_changee(N), base_r(N, fr, _, Rs) ),
           ok(N, \+ ( member(R, Rs), functor(R, F, _), memberchk(F, [gerondif_reecrit, gerondif_non_reecrit, lemme_corrige]) ))).
% l'échantillon n'est pas vide
test(echantillon_non_vide) :- aggregate_all(count, base_r(_, en, _, _), N), N > 500.

:- end_tests(spec_statut_base).

% ================================================================================================================================
% Propriété générale : génération aléatoire (graine fixée, ou OEDIPAMAAS_GRAINE) contre un oracle écrit d'après la spécification
% ================================================================================================================================

:- begin_tests(spec_propriete_generative).

% un modificateur : Forme-Lemme-Catégorie, et si la spécification en fait un agent possible
modificateurs(Ms) :-
    findall(m(F, F, 'NOUN', Ag), ( fichiers_noms(Fs), member(Fich, Fs), nom_commun_de(Fich, F), ( agent_fichier(Fich) -> Ag = oui ; Ag = non ) ), L1),
    findall(m(F, F, 'PROPN', Ag), ( fichiers_noms(Fs), member(Fich, Fs), nom_propre_de(Fich, F), ( agent_fichier(Fich) -> Ag = oui ; Ag = non ) ), L2),
    append([L1, L2, [ m(hermit, hermit, 'NOUN', oui), m(witch, witch, 'NOUN', oui), m('Salome', 'Salome', 'PROPN', oui),
                      m('Gibeon', 'Gibeon', 'PROPN', non), m('Zoar', 'Zoar', 'PROPN', non), m('Friday', 'Friday', 'PROPN', non),
                      m(wiz, wiz, 'NOUN', non), m(bog, bog, 'NOUN', oui), m('Zil', 'Zil', 'PROPN', non), m(stake, stake, 'NOUN', non),
                      m(lx_sp, lx_sp, 'NOUN', lexicalise), m(lx_sd, lx_sd, 'NOUN', lexicalise), m(lx_tr, lx_tr, 'NOUN', lexicalise),
                      m(lx_none, lx_none, 'NOUN', oui) ]], Ms).
% un gérondif : Forme, Lemme verbal ou aucun, nature
%   verbe(transitif|intransitif) : un seul lemme verbal, aucun sens concret ; nom : un vrai nom ; deux_lemmes ; aucun_lemme
gerondifs(Gs) :-
    findall(g(G, verbe(T)), ( member(G-T, [dancing-intransitif, kneeling-intransitif, sleeping-intransitif, sailing-intransitif,
                                           hunting-transitif, reading-transitif, burning-transitif, walking-transitif,
                                           cruising-transitif, preaching-transitif]) ), L1),
    findall(g(G, verbe(T)), ( between(1, 35, N), atom_concat(vf, N, V), atom_concat(V, ing, G), ( cadre_transitif(N) -> T = transitif ; T = intransitif ) ), L2),
    append([L1, L2, [ g(painting, nom), g(building, nom), g(wedding, nom), g(clothing, nom), g(dropping, nom), g(hoping, nom), g(king, nom) ]], Gs).
% les dépendants de tête 2
dependants(Ds) :- Ds = [ aucun, d(obj), d(iobj), d(obl), d(nmod), d(advmod), d(xcomp), d(ccomp),
                         d(punct), d(conj), d(cc), d(appos), d(acl), d(amod), d(det), d(case), d(mark), d(flat), d(dep) ].
dependant_propre(d(R)) :- memberchk(R, [obj, iobj, obl, nmod, advmod, xcomp, ccomp]).
dep_spec(aucun, []).
dep_spec(d(R), [D]) :-
    (   R == advmod -> D = f(there, there, 'ADV', 2, advmod)
    ;   memberchk(R, [xcomp, ccomp]) -> D = f(rest, rest, 'VERB', 2, R)
    ;   D = f(wilderness, wilderness, 'NOUN', 2, R) ).

% l'oracle : d'après la spécification, ce que F1 fait du couple (modificateur, gérondif, dépendant)
%   reecrit | patient_possible | silence
oracle(m(_, _, _, Ag0), g(G, verbe(T)), Dep, Res) :-
    % un composé lexicalisé (« lx_sp dancing » : un nom de WordNet) n'écarte que ce gérondif-là
    (   Ag0 == lexicalise -> ( G == dancing -> Ag = non ; Ag = oui ) ; Ag = Ag0 ),
    (   Ag == oui
    ->  (   ( dependant_propre(Dep) ; T == intransitif ) -> Res = reecrit ; Res = patient_possible )
    ;   Res = silence ).
oracle(_, g(_, nom), _, silence).

tirer(Lst, X) :- random_member(X, Lst).

cas_aleatoire(m(F, L, C, Ag), g(G, Nat), Dep, Specs) :-
    modificateurs(Ms), gerondifs(Gs), dependants(Ds), tirer(Ms, m(F, L, C, Ag)), tirer(Gs, g(G, Nat)), tirer(Ds, Dep),
    dep_spec(Dep, Deps), mg(f(F, L, C, 2, compound), f(G, G, 'NOUN', 0, root), Deps, Specs).

observe(Ph0, Ph, Obs) :-
    (   reecrit(Ph) -> Obs = reecrit
    ;   Ph == Ph0 -> Obs = silence
    ;   ecarte_patient(Ph0, Ph) -> Obs = patient_possible
    ;   Obs = autre ).

test(f1_contre_l_oracle, [true(N >= 1000)]) :-
    graine(S), format(user_error, "graine OEDIPAMAAS_GRAINE = ~d (propriete f1_contre_l_oracle)~n", [S]),
    set_random(seed(S)), avec_lexique, N = 1500,
    forall(between(1, N, I),
           ( cas_aleatoire(M, G, Dep, Specs), analyse(Specs, Ph0), corriger_une(en, Ph0, Ph),
             oracle(M, G, Dep, Att), observe(Ph0, Ph, Obs),
             ok(cas(I, S, M, G, Dep, attendu(Att), observe(Obs)), Att == Obs) )).

% les propriétés d'invariance : idempotence, mêmes mots, français inchangé, une analyse changée porte une trace
test(f1_invariants_aleatoires) :-
    graine(S), set_random(seed(S)), avec_lexique,
    forall(between(1, 500, I),
           ( cas_aleatoire(M, G, Dep, Specs), analyse(Specs, Ph0), corriger_une(en, Ph0, Ph1),
             corriger_une(en, Ph1, Ph2),
             ok(idempotence(I, S, M, G, Dep), Ph1 == Ph2),
             Ph0 = [phrase(A)], Ph1 = [phrase(B)],
             findall(F-D, member(mot(_, F, _, _, _, _, _, D, _), A), FD), findall(F-D, member(mot(_, F, _, _, _, _, _, D, _), B), FD1),
             ok(memes_mots(I, S), FD == FD1),
             corriger_une(fr, Ph0, PhFr), ok(francais(I, S), PhFr == Ph0),
             ok(trace_si_change(I, S, M, G, Dep), ( Ph1 == Ph0 -> true ; traces(Ph1, Rs), Rs \== [] )) )).

% la règle de statut sur des définitions aléatoires, par l'adaptateur : réécrit => partielle
test(statut_aleatoire_reecrit_est_partielle) :-
    graine(S), set_random(seed(S)), avec_lexique,
    forall(between(1, 150, I),
           ( cas_aleatoire(M, G, Dep, Specs), analyse(Specs, Ph),
             once(adaptateur_scene:compiler_definition(spec, gen, Ph, adaptation(compilation(_, _, _, _, _, St, Rs, _), _, _, _))),
             (   memberchk(gerondif_reecrit(_, _), Rs) -> ok(statut(I, S, M, G, Dep, St), St == partielle) ; true ),
             % et la raison de réécriture ne paraît que si l'oracle réécrit
             oracle(M, G, Dep, Att),
             (   memberchk(gerondif_reecrit(_, _), Rs) -> ok(raison_sans_oracle(I, S, M, G, Dep), Att == reecrit) ; true ),
             % sans réécriture ni autre correction, aucun gerondif_reecrit
             (   Att \== reecrit -> ok(pas_de_raison(I, S, M, G, Dep), \+ memberchk(gerondif_reecrit(_, _), Rs)) ; true ) )).

:- end_tests(spec_propriete_generative).

% ================================================================================================================================
% Les deux limites connues : le comportement ATTENDU, écrit en fixme (échoue aujourd'hui, n'échoue pas la suite)
% ================================================================================================================================

:- begin_tests(spec_limites_connues).

% « witch burning at the stake » : le gérondif a son propre dépendant (« at the stake ») et la règle réécrit « witch » en AGENT du
% brûlage ; or la sorcière est la brûlée (le patient). Attendu : ne pas réécrire (ou ne pas faire de « witch » l'agent).
test(witch_burning_at_the_stake_agent_faux,
     [ fixme('limite connue : la garde G-patient ne voit que le dependant propre ; \"witch\" est lu agent de burn') ]) :-
    analyse([f(witch, witch, 'NOUN', 2, compound), f(burning, burning, 'NOUN', 0, root), f(at, at, 'ADP', 5, case), f(the, the, 'DET', 5, det),
             f(stake, stake, 'NOUN', 2, nmod)], Ph0),
    corrige(Ph0, Ph),
    \+ ( mot_(Ph, 2, mot(2, _, _, 'VERB', Tr, 1, acl, _, _)), memberchk('Reecrit'=gerondif, Tr) ).

% La seconde limite connue (une préposition répétée dont une seule occurrence est perdue) n'a pas de test ici : six analyses écrites à la
% main (coordination de deux gérondifs sous un même « during », « during » répété sur un même complément) ont toutes donné une perte
% DÉTECTÉE (trace perte([during])) ; l'entrée minimale qui la fait passer inaperçue n'est pas dans la spécification donnée. Un fixme qui
% passerait documenterait un faux : voir le rapport.

:- end_tests(spec_limites_connues).
