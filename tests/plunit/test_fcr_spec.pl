/*  TESTS DE SPÉCIFICATION de FCR : un mot du libellé non représenté interdit le statut `compilee`.

    SPÉCIFICATION. SPEC_COMPLEMENT_NON_REPRESENTE.md v0.1 (30/12), SHA-256 955b60c27977a1a1433d56d8084628f5ac1aa68319f504516f6ec3c4afaa853e
    (copies : /home/user/donnees/etudes/fidelite_complements_3012/ et /mnt/project-files/fidelite_complements_3012/), citée « FCR-n », « In », « Dn » ou
    « Principe ». Le diagnostic (diagnostic/DIAGNOSTIC.md, même dossier) a servi à choisir des libellés ; aucun de ses verdicts n'est un attendu : chaque
    mot attendu est établi ici d'après le Principe, sur l'arbre et sur la suffisante (que FCR ne change pas, FCR-3). Le code testé n'a servi qu'à lire des
    interfaces (formes de partie/7, mot/9, compilation/8, fichiers d'index, frequence/2 que D1 désigne) et à vérifier que les montages sont lus.

    ATTENDUS. Un mot est DISPENSÉ par sa fonction seulement : article (DET PronType=Art, ou à seul trait Definite), ponctuation, cc, aux, cop, mark d'une
    complétive, expl, relatif, adposition dont la relation est couverte, métalangage en tête de libellé, segment « e.g. », contexte avant « : » ;
    advmod de fréquence déclaré (D1). Tout autre mot dépendant d'un mot représenté doit être représenté par un atome, ou nommé dans
    complement_non_represente(Mots), et la ligne est alors `partielle` (FCR-2).

    FORME DE Mots. La spécification ne la fixe pas. Les tests acceptent tout terme dont les feuilles (atomes ou chaînes, découpées aux espaces)
    contiennent la forme ou le lemme de chaque mot attendu. Des positions seules (entiers) feraient échouer ces tests : ce serait à trancher.

    CE QUE LE FICHIER NE DÉCIDE PAS (spécification muette ou contradictoire ; aucun attendu) : déterminants non articles autres que dans « of each »
    (« all »), possessifs, « à » + infinitif, mots étrangers (D3) ; mark d'une circonstancielle ; titre cité en tête ; `individu` et `recit` ; ajout de
    la raison à une ligne déjà `partielle` (I5 ne parle que des statuts).

    GROUPES
      fcr_pronoms, fcr_relations, fcr_particules, fcr_adverbes, fcr_nombres   classes de cause : positifs, négatifs, cas limites
      fcr_dispenses        les dispenses légitimes (la ligne reste `compilee`, ou le mot dispensé n'est pas nommé)
      fcr_forme            I2 : la même forme dispensée ou nommée selon sa fonction
      fcr_invariants       I1, I3, I4, I5, D2 sur les montages
      fcr_cas_reel         31A2523, lectures des deux analyseurs
      fcr_generateur       arbres composés, graine fixée et graine variable
      fcr_commandes        compiler_tout.pl et compiler_definitions.pl sur une base réduite aux montages (FCR-1, D5)
      fcr_index            diff de l'index entier (I1, I5) et bilan (I3) sur deux index donnés par l'environnement

    ENVIRONNEMENT
      OEDIPAMAAS_BASE                  base compilée (iconclass.qlf, wordnet.qlf, ressources.qlf, defauts_ressource.pl…). Absente : tous les groupes sont SAUTÉS,
                                       avec un message ; donnée et incomplète : les tests ÉCHOUENT.
      OEDIPAMAAS_INDEX_AVANT_FCR       requetes_index.pl produit sans FCR, avec la même base
      OEDIPAMAAS_INDEX_APRES_FCR       requetes_index.pl produit avec FCR ; les deux absents : fcr_index est SAUTÉ, avec un message ; un seul : échec.
                                       Le groupe se rejoue pour chacune des quatre variantes (UDPipe, Stanza, avec et sans registre : I1) ; il demande
                                       OEDIPAMAAS_BASE = la base (libelles_lus.pl) des mêmes lectures que ces index.
      OEDIPAMAAS_FCR_RELEVE            facultatif : fichier où écrire toutes les lignes que le bilan I3 signale (hors dépôt)
      OEDIPAMAAS_GRAINE                graine variable du générateur (défaut : horloge, écrite sur la sortie d'erreur) ; la graine fixée est 20261230.

    Les arbres sont dans donnees_fcr/arbres.pl (sorties des deux analyseurs) ; les arbres écrits à la main sont ci-dessous.
    UN TEST QUI ÉCHOUE est un résultat : il ne s'affaiblit pas (rôle : ingénieur de tests).  */
:- encoding(utf8).
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module('../../oedipamaas/socle/requetes_iconclass', []).
:- use_module('../../oedipamaas/socle/fidelite', []).
:- use_module('../../oedipamaas/socle/necessaire_separee', []).
:- use_module('../../oedipamaas/socle/raisonnement', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(random)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(aggregate)).

:- include('donnees_fcr/arbres.pl').

:- dynamic libelles_lus:partie/7.
:- dynamic dossier_des_tests/1, base_chargee/0, memo_compilation/3.
:- prolog_load_context(directory, D), asserta(dossier_des_tests(D)).

% ================================================================================================================================
% Conditions et chargements
% ================================================================================================================================

base_dir(B) :- getenv('OEDIPAMAAS_BASE', B0), B0 \== '', B = B0.
base_donnee :- base_dir(_).

index_donnes :-
    base_donnee,
    ( getenv('OEDIPAMAAS_INDEX_AVANT_FCR', A), A \== '' -> true ; getenv('OEDIPAMAAS_INDEX_APRES_FCR', B), B \== '' ).

:- initialization(annoncer).
annoncer :-
    (   base_donnee -> true
    ;   format(user_error, "test_fcr_spec : tous les groupes SAUTES : OEDIPAMAAS_BASE absente (environnement sans base)~n", [])
    ),
    (   index_donnes -> true
    ;   format(user_error, "test_fcr_spec : groupe fcr_index SAUTE : OEDIPAMAAS_INDEX_AVANT_FCR et OEDIPAMAAS_INDEX_APRES_FCR absents (I1 sur l'index entier non mesure)~n", [])
    ).

charger :-
    (   base_chargee -> true
    ;   base_dir(B),
        oedipamaas:charger_base(B),
        directory_file_path(B, 'ressources.qlf', R), load_files(R, []),
        fidelite:charger_registre_de_la_base(B),
        assertz(base_chargee)
    ).

% ================================================================================================================================
% La compilation d'un montage par le point d'entrée de la spécification (FCR-1 : compiler_avec_voisins/3)
% ================================================================================================================================

% avec_parties(+Ns, +Clauses, :But) : But s'exécute avec les seules Clauses pour les notations Ns ; l'état d'avant est rétabli (le groupe fcr_index
% charge les vrais libellés)
:- meta_predicate avec_parties(+, +, 0).
avec_parties(Ns, Clauses, But) :-
    findall(libelles_lus:partie(N, L, R, G, T, M, P), ( member(N, Ns), libelles_lus:partie(N, L, R, G, T, M, P) ), Avant),
    setup_call_cleanup(
        ( oter(Ns), maplist(assertz, Clauses), abolish_all_tables ),
        once(But),
        ( oter(Ns), maplist(assertz, Avant), abolish_all_tables )).
oter(Ns) :- forall(member(N, Ns), retractall(libelles_lus:partie(N, _, _, _, _, _, _))).

compiler_partie(N, L, Clauses, C) :-
    charger,
    avec_parties([N], Clauses, requetes_iconclass:compiler_avec_voisins(N, L, C)).

% le montage écrit à la spécification : une notation fabriquée par (clé, analyseur), une seule langue
montage(Cle, An, N, L, Txt, Ph) :-
    fcr_arbre(Cle, An, L, Txt, Ph),
    atomic_list_concat(['F9FCR', An, Cle], '_', N).

compiler_arbre(Cle, An, C) :-
    (   memo_compilation(arbre(Cle, An), _, C0) -> C = C0
    ;   montage(Cle, An, N, L, Txt, Ph), !,
        compiler_partie(N, L, [libelles_lus:partie(N, L, 1, propre, Txt, [], Ph)], C),
        assertz(memo_compilation(arbre(Cle, An), N, C))
    ).

% un libellé réel : les deux langues de la base du même analyseur sont posées, comme dans la base (C9 compare les deux)
compiler_reel(N, An, L, C) :-
    (   memo_compilation(reel(N, An, L), _, C0) -> C = C0
    ;   charger,
        findall(libelles_lus:partie(N, Lg, 1, propre, T, [], P), fcr_arbre_reel(N, An, Lg, T, P), Cl),
        Cl \== [],
        avec_parties([N], Cl, requetes_iconclass:compiler_avec_voisins(N, L, C)),
        assertz(memo_compilation(reel(N, An, L), N, C))
    ).

% les arbres écrits à la main : w(Forme, Lemme, Upos, Traits, Tete, Dep), les positions sont calculées
mots_lus(Ws, Net, Ms) :- mots_lus(Ws, 1, 0, Fs, Ms), atomic_list_concat(Fs, Net).
mots_lus([], _, _, [], []).
mots_lus([w(F, Lm, U, Tr, H, Dp)|Ws], I, Prec, [Txt|Fs], [mot(I, F, Lm, U, Tr, H, Dp, Deb, Fin)|Ms]) :-
    (   I == 1 -> Deb = 0, Txt = F ; Deb is Prec + 1, atom_concat(' ', F, Txt) ),
    atom_length(F, Len), Fin is Deb + Len, I1 is I + 1,
    mots_lus(Ws, I1, Fin, Fs, Ms).

compiler_mots(Cle, L, Ws, Ph, C) :-
    mots_lus(Ws, Net, Ms), Ph = [phrase(Ms)],
    atomic_list_concat(['F9FCR_h', Cle], '_', N),
    compiler_partie(N, L, [libelles_lus:partie(N, L, 1, propre, Net, [], Ph)], C).

det(Forme, Tete, w(Forme, Forme, 'DET', ['PronType'='Art'], Tete, det)).
nom(Forme, Lemme, Tete, Dep, w(Forme, Lemme, 'NOUN', ['Number'='Sing'], Tete, Dep)).
adp(Forme, Tete, w(Forme, Forme, 'ADP', [], Tete, case)).

% ================================================================================================================================
% L'oracle des raisons et des mots nommés
% ================================================================================================================================

statut(compilation(_, _, _, _, _, St, _, _), St).
raisons(compilation(_, _, _, _, _, _, Rs, _), Rs).
suffisante(compilation(_, _, _, requete(_, F), _, _, _, _), F).

% les feuilles d'un terme : atomes et chaînes, découpés aux espaces, en minuscules
feuilles(T, Fs) :- findall(F, feuille(T, F), Fs0), sort(Fs0, Fs).
feuille(T, F) :- ( atom(T) ; string(T) ), !, split_string(T, " ", " ", Ps), member(P, Ps), P \== "", string_lower(P, Q), atom_string(F, Q).
feuille(T, F) :- compound(T), !, arg(_, T, A), feuille(A, F).

mots_fcr(C, Fs) :- raisons(C, Rs), findall(M, member(complement_non_represente(M), Rs), Ms), feuilles(Ms, Fs).
a_fcr(C) :- raisons(C, Rs), memberchk(complement_non_represente(_), Rs).

formes_du_mot(mot(_, F, Lm, _, _, _, _, _, _), Ws) :- downcase_atom(F, A), downcase_atom(Lm, B), sort([A, B], Ws).
est_nomme(Feuilles, M) :- formes_du_mot(M, Ws), member(W, Ws), memberchk(W, Feuilles), !.

mot_de(Ph, M) :- member(phrase(Ms), Ph), member(M, Ms).
% le mot d'un attendu : une forme, ou Position-Forme quand la forme se répète
attendu_mot(Ph, I-F, M) :- !, M = mot(I, F0, _, _, _, _, _, _, _), mot_de(Ph, M), downcase_atom(F0, F).
attendu_mot(Ph, F, M) :- M = mot(_, F0, _, _, _, _, _, _, _), mot_de(Ph, M), downcase_atom(F0, F), !.
mot_attendu(Ph, A, M) :- once(attendu_mot(Ph, A, M)).

% verifier_perte(+Libelle, +Ph, +Compilation, +Attendus) : FCR-2 et le Principe. La ligne est `partielle`, porte complement_non_represente, nomme
% chaque mot attendu, et ne nomme aucun autre mot du libellé (un mot dispensé ou représenté n'est pas un reste, FCR-1).
verifier_perte(Lib, Ph, C, Attendus) :-
    maplist(mot_attendu(Ph), Attendus, Ms),
    mots_fcr(C, Fs), statut(C, St), raisons(C, Rs),
    include({Fs}/[M]>>(\+ est_nomme(Fs, M)), Ms, Oublies),
    findall(F, ( mot_de(Ph, M), M = mot(I, F, _, U, _, _, _, _, _), U \== 'PUNCT', \+ memberchk(mot(I, _, _, _, _, _, _, _, _), Ms),
                 formes_du_mot(M, Wm), \+ ( member(Mx, Ms), formes_du_mot(Mx, Wx), ord_intersect(Wm, Wx) ),
                 est_nomme(Fs, M) ), EnTrop),
    (   St == partielle, a_fcr(C), Oublies == [], EnTrop == [] -> true
    ;   maplist([mot(_, F, _, _, _, _, _, _, _), F]>>true, Oublies, FOublies),
        format(user_error, "~n  libelle ~w : attendu partielle + complement_non_represente(~w) ; obtenu statut ~w, raisons ~q ; non nommes ~w ; nommes a tort ~w~n",
               [Lib, Attendus, St, Rs, FOublies, EnTrop]),
        fail
    ).

% verifier_intacte(+Libelle, +Compilation) : une ligne sans perte reste `compilee` et ne porte pas la raison (négatif)
verifier_intacte(Lib, C) :-
    statut(C, St), raisons(C, Rs),
    (   St == compilee, \+ a_fcr(C) -> true
    ;   format(user_error, "~n  libelle ~w : attendu compilee sans complement_non_represente ; obtenu ~w ~q~n", [Lib, St, Rs]), fail
    ).

% verifier_non_nommes(+Libelle, +Ph, +Compilation, +Mots) : ces mots dispensés ne sont jamais un reste, quel que soit le statut de la ligne
verifier_non_nommes(Lib, Ph, C, Mots) :-
    maplist(mot_attendu(Ph), Mots, Ms), mots_fcr(C, Fs),
    include(est_nomme(Fs), Ms, Nommes),
    (   Nommes == [] -> true ; raisons(C, Rs), format(user_error, "~n  libelle ~w : ~w ne devait pas etre nomme ; raisons ~q~n", [Lib, Mots, Rs]), fail ).

perte_arbre(Cle, An, Attendus) :-
    compiler_arbre(Cle, An, C), montage(Cle, An, _, _, Txt, Ph), !, verifier_perte(Txt-An, Ph, C, Attendus).
intacte_arbre(Cle, An) :-
    compiler_arbre(Cle, An, C), montage(Cle, An, _, _, Txt, _), !, verifier_intacte(Txt-An, C).
non_nommes_arbre(Cle, An, Mots) :-
    compiler_arbre(Cle, An, C), montage(Cle, An, _, _, Txt, Ph), !, verifier_non_nommes(Txt-An, Ph, C, Mots).

perte_reelle(N, An, L, Attendus) :-
    compiler_reel(N, An, L, C), fcr_arbre_reel(N, An, L, Txt, Ph), !, verifier_perte(N-An-Txt, Ph, C, Attendus).
intacte_reelle(N, An, L) :-
    compiler_reel(N, An, L, C), fcr_arbre_reel(N, An, L, Txt, _), !, verifier_intacte(N-An-Txt, C).

deux(udpipe). deux(stanza).

% ================================================================================================================================
% Les tables d'attendus : (clé du montage, analyseur, mots perdus), établies d'après le Principe
% ================================================================================================================================

% Classe A : complément à tête pronominale. Un pronom (ou « each other ») n'a pas de variable : il est perdu avec l'adposition de la relation.
pronom_perdu(recip, udpipe, [against, each, other]).          % réciproque (UDPipe : « each » det sans PronType=Art, « other » nmod)
pronom_perdu(recip, stanza, [against, each, other]).          % réciproque (« each » PronType=Rcp, « other » fixed : chaque mot est nommé, I3)
pronom_perdu(recip_fr, stanza, [une, contre, autre]).
pronom_perdu(fighting_each, udpipe, [each, other]).           % réciproque objet, sans adposition
pronom_perdu(fighting_each, stanza, [each, other]).
pronom_perdu(arms_each, udpipe, [around, each, other]).
pronom_perdu(arms_each, stanza, [around, each, other]).
pronom_perdu(anaph_over, udpipe, [over, him]).                % anaphorique
pronom_perdu(anaph_over, stanza, [over, him]).
pronom_perdu(anaph_with, stanza, [with, him]).
pronom_perdu(anaph_fr, udpipe, [devant, lui]).
pronom_perdu(anaph_fr, stanza, [devant, lui]).
pronom_perdu(indef_fr, udpipe, ['d\'', autres]).              % indéfini ; « autres » hors de la tête : D4
pronom_perdu(indef_fr, stanza, ['d\'', autres]).
pronom_perdu(with_others, udpipe, [avec, autres]).            % « d' » article : dispensé
pronom_perdu(with_others, stanza, [avec, autres]).
pronom_perdu(prep_of_lost, udpipe, [of, each]).
pronom_perdu(prep_of_lost, stanza, [of, each]).
pronom_perdu(refl_en, udpipe, [at, himself]).                 % réfléchi complément (obl), non explétif
pronom_perdu(refl_en, stanza, [at, himself]).
pronom_perdu(expl_se, udpipe, [se]).                          % « se » lu obj : un complément, pas un explétif
pronom_perdu(se_battant, udpipe, [se]).

% Classe B : relation prépositionnelle perdue
relation_perdue(behind_stage, udpipe, [behind]).
relation_perdue(behind_stage, stanza, [behind]).
relation_perdue(derriere_scene, udpipe, ['derrière']).
relation_perdue(derriere_scene, stanza, ['derrière']).
relation_perdue(noces_or, udpipe, ['d\'', or]).
relation_perdue(noces_or, stanza, ['d\'', or]).
relation_perdue(or_nom, udpipe, ['d\'', or]).
relation_perdue(or_nom, stanza, ['d\'', or]).
relation_perdue(behind_alone, stanza, [par, 'derrière']).

% Classe C : particule verbale
particule_perdue(carry_off, stanza, [off]).
particule_perdue(cut_off, stanza, [off]).
particule_perdue(sets_out, udpipe, [out]).
particule_perdue(sets_out, stanza, [out]).

% Classe C : adverbe restrictif (advmod hors de la liste de fréquence, D1)
adverbe_perdu(very_old, udpipe, [very]).
adverbe_perdu(very_old, stanza, [very]).
adverbe_perdu(naked_very, udpipe, [very]).
adverbe_perdu(naked_very, stanza, [very]).
adverbe_perdu(tres_vieux, udpipe, ['très']).
adverbe_perdu(tres_vieux, stanza, ['très']).
adverbe_perdu(encore, udpipe, [encore]).
adverbe_perdu(encore, stanza, [encore]).
adverbe_perdu(again, stanza, [again]).
adverbe_perdu(tout_corps, udpipe, [tout]).

% Classe C : nombre en chiffres
nombre_perdu(twelve_hours, udpipe, ['12']).
nombre_perdu(twelve_hours, stanza, ['12']).
nombre_perdu(apostles12, udpipe, ['12']).
nombre_perdu(apostles12, stanza, ['12']).
nombre_perdu(dogs3, udpipe, ['3']).
nombre_perdu(dogs3, stanza, ['3']).
nombre_perdu(douze_heures, udpipe, ['12']).
nombre_perdu(douze_heures, stanza, ['12']).
nombre_perdu(num1, udpipe, ['12']).                           % « the number 12 » : appos (UDPipe), dep (Stanza)
nombre_perdu(num1, stanza, ['12']).
nombre_perdu(num2, udpipe, ['14']).                           % « Louis 14 » : le nom seul est lu
nombre_perdu(num2, stanza, ['14']).

% ================================================================================================================================
% Classe A
% ================================================================================================================================
:- begin_tests(fcr_pronoms, [condition(base_donnee)]).

test(positif, [forall(pronom_perdu(Cle, An, Ms))]) :- perte_arbre(Cle, An, Ms).

% négatif : un complément nominal à variable liée est représenté, son adposition couverte
test(negatif_complement_nominal, [forall(deux(An))]) :- intacte_arbre(man_dog, An), intacte_arbre(homme_chien, An).

% cas limite : « se » explétif (expl:*) de la même phrase que le « se » objet : dispensé par sa fonction
test(limite_se_expletif) :- intacte_arbre(expl_se, stanza), intacte_arbre(se_battant, stanza), intacte_arbre(expl_se2, stanza).
test(limite_se_expletif_udpipe) :- intacte_arbre(expl_se2, udpipe).

% lectures réelles : réciproque, anaphorique, indéfini, réfléchi
test(reel, [forall(member(N-An-L-Ms, [ '71E1211'-udpipe-en-[with, him], '71E1211'-stanza-en-[with, him],
                                       '71E1211'-udpipe-fr-[avec, lui], '71E1211'-stanza-fr-[avec, lui],
                                       '71W5312'-udpipe-en-[over, him], '71W5312'-stanza-en-[over, him],
                                       '71W5312'-udpipe-fr-[sur, lui], '71W5312'-stanza-fr-[sur, lui],
                                       '73A624'-stanza-en-[before, her], '73A624'-stanza-fr-[devant, elle], '73A624'-udpipe-fr-[devant, elle],
                                       '73D733'-udpipe-fr-['d\'', autres], '73D733'-stanza-fr-['d\'', autres],
                                       '31A2525'-udpipe-en-[of, each, other], '31A2525'-udpipe-fr-[une, sur, autre],
                                       '46C131411'-udpipe-fr-[se] ]))]) :-
    perte_reelle(N, An, L, Ms).

:- end_tests(fcr_pronoms).

% ================================================================================================================================
% Classe B
% ================================================================================================================================
:- begin_tests(fcr_relations, [condition(base_donnee)]).

test(positif, [forall(relation_perdue(Cle, An, Ms))]) :- perte_arbre(Cle, An, Ms).

test(positif_mot_avec_preposition_fixe) :-        % pronom sous préposition, forme quelconque (écrit à la main)
    Ws = [W1, W2, W3], nom(man, man, 0, root, W1), adp(with, 3, W2), W3 = w(pendant, pendant, 'PRON', [], 1, nmod),
    compiler_mots(rel_pron, en, Ws, Ph, C), verifier_perte('man with pendant', Ph, C, [with, pendant]).

% l'adposition n'est couverte que si LA RELATION QU'ELLE INTRODUIT l'est (Principe) : la même préposition, lue ailleurs dans le libellé, ne la
% couvre pas
test(positif_preposition_homonyme) :-
    Ws = [W1, W2, W3, W4, W5, W6], nom(man, man, 0, root, W1), adp(with, 4, W2), det(a, 4, W3), nom(dog, dog, 1, nmod, W4),
    adp(with, 6, W5), W6 = w(him, he, 'PRON', ['PronType'='Prs'], 1, nmod),
    compiler_mots(prep_homonyme, en, Ws, Ph, C), verifier_perte('man with a dog with him', Ph, C, [5-with, 6-him]).

% négatif : la relation couverte par un atome relation/3 couvre l'adposition
test(negatif_relation_lue, [forall(( member(Cle, [horse_head, tete_cheval, car_park]), deux(An) ))]) :- intacte_arbre(Cle, An).

% cas limite : le même complément, « of gold », est lu quand sa tête n'est pas « or » (le nom représenté n'est pas un reste)
test(limite_complement_represente, [forall(deux(An))]) :- intacte_arbre(golden_en, An).
test(limite_preposition_francaise_lue) :- intacte_arbre(pendant_fr, stanza).

test(reel, [forall(( member(N-L-Ms, ['48C812'-en-[behind], '48C812'-fr-['derrière'], '42D2543'-fr-['d\'', or]]), deux(An) ))]) :-
    perte_reelle(N, An, L, Ms).
test(reel_particules_de_lieu) :-
    perte_reelle('31A2514', stanza, fr, [par, 'derrière']),
    perte_reelle('31A2321', udpipe, fr, [en]).                % « en » lu advmod de « avant » : dépendance non représentée
test(reel_negatif, [forall(deux(An))]) :- intacte_reelle('42D2543', An, en).

:- end_tests(fcr_relations).

% ================================================================================================================================
% Particule verbale
% ================================================================================================================================
:- begin_tests(fcr_particules, [condition(base_donnee)]).

test(positif, [forall(particule_perdue(Cle, An, Ms))]) :- perte_arbre(Cle, An, Ms).

% négatif : un verbe sans particule reste intact
test(negatif_verbe_sans_particule, [forall(deux(An))]) :- intacte_arbre(rel_sword, An), intacte_arbre(expl_fr, An).

% cas limite : la même forme « out » en préposition dont la relation est lue est couverte
test(limite_out_preposition) :-
    Ws = [W1, W2, W3], nom(man, man, 0, root, W1), adp(out, 3, W2), nom(window, window, 1, nmod, W3),
    compiler_mots(part_out, en, Ws, _, C), verifier_intacte('man out window', C).

:- end_tests(fcr_particules).

% ================================================================================================================================
% Adverbes
% ================================================================================================================================
:- begin_tests(fcr_adverbes, [condition(base_donnee)]).

test(positif, [forall(adverbe_perdu(Cle, An, Ms))]) :- perte_arbre(Cle, An, Ms).

test(reel, [forall(( member(N-L-Ms, ['31A431'-en-[very], '31A431'-fr-['très']]), deux(An) ))]) :- perte_reelle(N, An, L, Ms).

% négatif (D1) : un advmod de fréquence déclaré est dispensé
test(negatif_frequence, [forall(( member(Cle, [sometimes, sometimes2, parfois, souvent, often, mostly, usually]), deux(An) ))]) :-
    intacte_arbre(Cle, An).

% D1 sur toute la liste déclarée par la ressource, à la même place : jamais un reste
test(negatif_toute_la_liste_declaree, [forall(( necessaire_separee:frequence(L, Fs), member(F, Fs) ))]) :-
    frequence_montee(L, F, Ws), atomic_list_concat([freq, F], '_', Cle),
    compiler_mots(Cle, L, Ws, Ph, C), verifier_non_nommes(F, Ph, C, [F]).

% cas limite (D1) : la dispense tient à la fonction advmod ; le même mot en apposition est un reste
test(limite_frequence_hors_advmod) :-
    Ws = [W1, W2, W3, W4, W5], nom(man, man, 0, root, W1), adp(with, 4, W2), det(a, 4, W3), nom(dog, dog, 1, nmod, W4),
    W5 = w(often, often, 'ADV', [], 1, appos),
    compiler_mots(freq_appos, en, Ws, Ph, C), verifier_perte('man with a dog often', Ph, C, [often]).

:- end_tests(fcr_adverbes).

frequence_montee(en, F, [w(man, man, 'NOUN', [], 0, root), w(F, F, 'ADV', [], 5, advmod), w(with, with, 'ADP', [], 5, case),
                          w(a, a, 'DET', ['PronType'='Art'], 5, det), w(dog, dog, 'NOUN', [], 1, nmod)]).
frequence_montee(fr, F, [w(homme, homme, 'NOUN', [], 0, root), w(F, F, 'ADV', [], 5, advmod), w(avec, avec, 'ADP', [], 5, case),
                          w(un, un, 'DET', ['PronType'='Art'], 5, det), w(chien, chien, 'NOUN', [], 1, nmod)]).

% ================================================================================================================================
% Nombres en chiffres
% ================================================================================================================================
:- begin_tests(fcr_nombres, [condition(base_donnee)]).

test(positif, [forall(nombre_perdu(Cle, An, Ms))]) :- perte_arbre(Cle, An, Ms).

test(reel, [forall(deux(An))]) :- perte_reelle('23R31', An, en, ['12']).

% négatif : un nombre qui est lui-même l'entité (représenté par type(_, '12')) n'est pas un reste
test(negatif_nombre_represente) :-
    Ws = [W1, W2], det(the, 2, W1), W2 = w('12', '12', 'NOUN', [], 0, root),
    compiler_mots(num_racine, en, Ws, _, C), verifier_intacte('the 12', C).

% cas limite : chiffres sans adposition ni adjectif, et un libellé français
test(limite_nombre_fr) :-
    Ws = [W1, W2], W1 = w('7', '7', 'NUM', ['NumType'='Card'], 2, nummod), nom(chiens, chien, 0, root, W2),
    compiler_mots(num_fr, fr, Ws, Ph, C), verifier_perte('7 chiens', Ph, C, ['7']).

:- end_tests(fcr_nombres).

% ================================================================================================================================
% Les dispenses légitimes (Principe ; I1 : une ligne sans perte ne change pas)
% ================================================================================================================================
:- begin_tests(fcr_dispenses, [condition(base_donnee)]).

test(article, [forall(deux(An))]) :- intacte_arbre(man_dog, An), intacte_arbre(homme_chien, An).

% déterminant à seul trait Definite (article « défini ou indéfini »)
test(article_definite_seul) :-
    Ws = [w(the, the, 'DET', ['Definite'='Def'], 2, det), W2, W3, W4, W5],
    nom(man, man, 0, root, W2), adp(with, 5, W3), W4 = w(a, a, 'DET', ['Definite'='Ind'], 5, det), nom(dog, dog, 2, nmod, W5),
    compiler_mots(det_definite, en, Ws, _, C), verifier_intacte('the man with a dog (Definite seul)', C).

test(ponctuation, [forall(( member(Cle, [punct_dot, punct_fr, punct_q]), deux(An) ))]) :- intacte_arbre(Cle, An).

test(coordination_cc, [forall(( member(Cle, [cc_en, cc_or_en]), deux(An) ))]) :- intacte_arbre(Cle, An).

test(auxiliaire_et_copule, [forall(( member(Cle, [lion_sleeping, lion_dort, king_old, roi_vieux, cop_dog]), deux(An) ))]) :-
    intacte_arbre(Cle, An).

% mark d'une complétive (ccomp, xcomp, csubj). Ces montages restent partiels pour d'autres causes : on vérifie que le mark n'est pas un reste
test(mark_completive, [forall(member(Cle-L-Ws-M,
        [ csubj-fr-[w(que, que, 'SCONJ', [], 4, mark), w(le, le, 'DET', ['PronType'='Art'], 3, det), w(roi, roi, 'NOUN', [], 4, nsubj),
                    w(dort, dormir, 'VERB', ['VerbForm'='Fin'], 6, csubj), w(est, 'être', 'AUX', [], 6, cop), w('étrange', 'étrange', 'ADJ', [], 0, root)]-que,
          ccomp-en-[w(man, man, 'NOUN', [], 0, root), w(knowing, know, 'VERB', ['VerbForm'='Ger'], 1, acl), w(that, that, 'SCONJ', [], 5, mark),
                    w(dogs, dog, 'NOUN', [], 5, nsubj), w(sleep, sleep, 'VERB', [], 2, ccomp)]-that,
          xcomp-en-[w(man, man, 'NOUN', [], 0, root), w(wanting, want, 'VERB', ['VerbForm'='Ger'], 1, acl), w(to, to, 'PART', [], 4, mark),
                    w(sleep, sleep, 'VERB', ['VerbForm'='Inf'], 2, xcomp)]-to ]))]) :-
    atom_concat(mark_, Cle, K), compiler_mots(K, L, Ws, Ph, C), verifier_non_nommes(Cle, Ph, C, [M]).

test(expletif, [forall(deux(An))]) :- intacte_arbre(expl_en, An), intacte_arbre(expl_fr, An).

test(relatif, [forall(( member(Cle, [rel_sword, rel_sword_fr, relative_fr]), deux(An) ))]) :- intacte_arbre(Cle, An).

% métalangage en tête de libellé (D4) : ces lignes sont déjà partielles par une autre raison ; le mot de tête n'est pas un reste
test(metalangage_en_tete, [forall(deux(An))]) :- non_nommes_arbre(other_head, An, [other]), non_nommes_arbre(specific_head, An, [specific]).

test(exemples_eg, [forall(deux(An))]) :- intacte_arbre(eg_en, An).

test(contexte_avant_deux_points, [forall(( member(Cle, [ctx_b, ctx_d]), deux(An) ))]) :- intacte_arbre(Cle, An).

:- end_tests(fcr_dispenses).

% ================================================================================================================================
% I2 : aucune dispense par la forme
% ================================================================================================================================
formes_variees([or, pendant, one, car, son, will, can, very, other, again, each, against, a, the, omega, zorg]).

% la même forme à une place perdue (advmod non fréquent ; pronom complément) et à une place dispensée
place(perdue_advmod, W, en, [w(man, man, 'NOUN', [], 0, root), w(W, W, 'ADV', [], 1, advmod), w(with, with, 'ADP', [], 5, case),
                             w(a, a, 'DET', ['PronType'='Art'], 5, det), w(dog, dog, 'NOUN', [], 1, nmod)], [W]).
place(perdue_pronom, W, en, [w(man, man, 'NOUN', [], 0, root), w(with, with, 'ADP', [], 3, case), w(W, W, 'PRON', [], 1, nmod)], [with, W]).
place(dispense_article, W, en, [w(W, W, 'DET', ['PronType'='Art'], 2, det), w(man, man, 'NOUN', [], 0, root)], []).
place(dispense_cc, W, en, [w(W, W, 'CCONJ', [], 3, cc), w(a, a, 'DET', ['PronType'='Art'], 3, det), w(dog, dog, 'NOUN', [], 0, root)], []).

:- begin_tests(fcr_forme, [condition(base_donnee)]).

% « or » : nom (noces d'or, collier d'or) perdu ; conjonction (a dog or a cat) dispensée
test(or_nom_et_conjonction, [forall(deux(An))]) :-
    perte_arbre(noces_or, An, ['d\'', or]), intacte_arbre(cc_or_en, An).

% « pendant » : préposition française à relation lue, jamais un reste ; en place de reste (advmod), nommé
test(pendant_preposition_et_adverbe) :-
    intacte_arbre(pendant_fr, stanza),
    Ws = [W1, w(pendant, pendant, 'ADV', [], 1, advmod), W3, W4, W5],
    nom(man, man, 0, root, W1), adp(with, 5, W3), det(a, 5, W4), nom(dog, dog, 1, nmod, W5),
    compiler_mots(pendant_adv, en, Ws, Ph, C), verifier_perte('man pendant with a dog', Ph, C, [pendant]).

% « se » : objet (UDPipe) nommé, explétif (Stanza) dispensé ; « tout » : advmod nommé, adjectif lu intact
test(se_selon_la_fonction) :- perte_arbre(se_battant, udpipe, [se]), intacte_arbre(se_battant, stanza).
test(tout_selon_la_fonction) :- perte_arbre(tout_corps, udpipe, [tout]), intacte_arbre(tout_corps, stanza).

% une lettre seule à une place de reste
test(lettre_seule) :-
    Ws = [W1, w('A', 'A', 'ADV', [], 1, advmod), W3, W4, W5],
    nom(man, man, 0, root, W1), adp(with, 5, W3), det(a, 5, W4), nom(dog, dog, 1, nmod, W5),
    compiler_mots(lettre, en, Ws, Ph, C), verifier_perte('man A with a dog', Ph, C, [2-a]).

% générateur sur la forme : à place égale, toutes les formes ont le même sort. Une forme qu'un AUTRE détecteur rend partielle (« or » coupe les
% segments) est écartée, et dite sur la sortie d'erreur : la spécification ne dit pas si la raison s'ajoute à une ligne déjà partielle
test(formes_a_la_place_perdue, [forall(( member(P, [perdue_advmod, perdue_pronom]), formes_variees(Fs), member(W, Fs) ))]) :-
    place(P, W, L, Ws, Perdus), atomic_list_concat([P, W], '_', Cle),
    compiler_mots(Cle, L, Ws, Ph, C),
    maplist(downcase_atom, Perdus, Att),
    raisons(C, Rs),
    (   member(R, Rs), autre_blocage(R) -> format(user_error, "test_fcr_spec forme : ~w ecartee (~q)~n", [Cle, R])
    ;   verifier_perte(Cle, Ph, C, Att)
    ).
test(formes_a_la_place_dispensee, [forall(( member(P, [dispense_article, dispense_cc]), formes_variees(Fs), member(W, Fs) ))]) :-
    place(P, W, L, Ws, []), atomic_list_concat([P, W], '_', Cle),
    compiler_mots(Cle, L, Ws, Ph, C),
    verifier_non_nommes(Cle, Ph, C, [1-W]),
    \+ a_fcr(C),
    raisons(C, Rs),
    (   member(R, Rs), autre_blocage(R) -> format(user_error, "test_fcr_spec forme : ~w ecartee (~q)~n", [Cle, R])
    ;   verifier_intacte(Cle, C)
    ).

:- end_tests(fcr_forme).

% ================================================================================================================================
% Le bilan I3 : chaque mot est dispensé, représenté ou nommé
% ================================================================================================================================
% L'oracle est LARGE pour la représentation (radical, préfixe de 4 lettres, variable du mot, adposition d'un complément lié) et pour les dispenses
% (tous les mark, les possessifs, les mots étrangers, les titres cités, les pronoms sujets, les déterminants non articles hors complément : points que la
% spécification ne tranche pas). Ce qu'il signale est donc un manque certain.

residu(L, Ms, F, Rs, Residu) :-
    feuilles(Rs, Nommes), atomes_de(F, As), dispenses_positionnelles(Ms, Pos),
    findall(I-W-U-D, ( member(M, Ms), M = mot(I, W, _, U, _, _, D, _, _),
                       \+ dispense_fonction(L, M, Ms), \+ memberchk(I, Pos),
                       \+ represente(M, Ms, As), \+ est_nomme(Nommes, M), \+ unite_couverte(L, M, Ms, As, Nommes) ), Residu).
% l'unité d'une locution (fixed, flat, goeswith) suit sa tête, quand la tête est dispensée ou représentée
unite_couverte(L, mot(_, _, _, _, _, H, D, _, _), Ms, As, _) :-
    memberchk(D, [fixed, flat, 'flat:name', 'flat:foreign', goeswith]),
    member(M, Ms), M = mot(H, _, _, _, _, _, _, _, _), ( dispense_fonction(L, M, Ms) ; represente(M, Ms, As) ), !.

dispense_fonction(L, mot(_, F, _, U, T, _, D, _, _), _) :-
    (   U == 'PUNCT' ; U == 'SYM' ; U == 'X' ; U == 'AUX'
    ;   D == punct ; D == cc ; D == cop ; D == mark ; D == expl
    ;   atom_concat('expl:', _, D) ; D == aux ; atom_concat('aux:', _, D) ; atom_concat('cc:', _, D)
    ;   U == 'DET', ( memberchk('PronType'='Art', T) ; memberchk('Definite'=_, T), \+ memberchk('PronType'=_, T) )
    ;   memberchk('PronType'='Rel', T)
    ;   memberchk('Poss'='Yes', T) ; D == 'nmod:poss' ; D == 'det:poss'
    ;   D == case, memberchk(F, ['\'s', '’s'])
    ;   D == advmod, necessaire_separee:frequence(L, Fs), downcase_atom(F, W), memberchk(W, Fs)
    ;   U == 'PRON', memberchk(D, [nsubj, 'nsubj:pass', root])
    ;   U == 'DET', memberchk(D, [det, 'det:predet'])
    ), !.

dispenses_positionnelles(Ms, Ids) :-
    findall(I, ( avant_deux_points(Ms, I) ; dans_un_exemple(Ms, I) ; metalangage_de_tete(Ms, I) ; titre_cite(Ms, I) ; apres_parenthese(Ms, I) ), Ids0),
    sort(Ids0, Ids).
avant_deux_points(Ms, I) :-
    findall(K, member(mot(K, ':', _, _, _, _, _, _, _), Ms), Ks), Ks \== [], max_list(Ks, Max), member(mot(I, _, _, _, _, _, _, _, _), Ms), I =< Max.
dans_un_exemple(Ms, I) :-
    append(_, [M|Suite], Ms), debut_d_exemple([M|Suite]),
    coupe_au_separateur([M|Suite], Seg), member(mot(I, _, _, _, _, _, _, _, _), Seg).
debut_d_exemple([mot(_, E, _, _, _, _, _, _, _)|Suite]) :-
    downcase_atom(E, W),
    (   memberchk(W, ['e.g.', eg, e, 'p.ex.', 'p.', example, exemple]) -> true
    ;   W == p, Suite = [mot(_, '.', _, _, _, _, _, _, _), mot(_, X, _, _, _, _, _, _, _)|_], downcase_atom(X, ex)
    ).
% une référence dont la parenthèse n'est pas fermée dans la partie (« (Genesis 1:26 ») : la spécification n'en dit rien
apres_parenthese(Ms, I) :-
    member(mot(K, '(', _, _, _, _, _, _, _), Ms), member(mot(I, _, _, _, _, _, _, _, _), Ms), I > K.
coupe_au_separateur([], []).
coupe_au_separateur([mot(_, F, _, _, _, _, _, _, _)|_], []) :- memberchk(F, [';', ':']), !.
coupe_au_separateur([M|Ms], [M|Seg]) :- coupe_au_separateur(Ms, Seg).
metalangage_de_tete(Ms, I) :-
    append(Avant, [mot(I, F, _, _, _, _, _, _, _)|_], Ms), downcase_atom(F, W), memberchk(W, [aspect, aspects, specific, other, others, autre, autres]),
    forall(member(mot(_, _, _, U, _, _, _, _, _), Avant), memberchk(U, ['DET', 'PUNCT'])), !.
titre_cite([mot(_, Q, _, 'PUNCT', _, _, _, _, _)|Ms], I) :-
    memberchk(Q, ['\'', '"', '‘', '«']), append(Titre, [mot(_, Q2, _, 'PUNCT', _, _, _, _, _), mot(_, ',', _, _, _, _, _, _, _)|_], Ms),
    memberchk(Q2, ['\'', '"', '’', '»']), !, member(mot(I, _, _, _, _, _, _, _, _), Titre).

% les arguments atomiques et les variables des atomes (et les termes et/ou/non)
atomes_de(F, As) :- findall(A, atome(F, A), As).
atome(F, A) :- compound(F), F =.. [Op, Arg], memberchk(Op, [et, ou]), is_list(Arg), !, member(X, Arg), atome(X, A).
atome(non(F), A) :- !, atome(F, A).
atome(F, F).

represente(M, Ms, As) :-
    M = mot(I, F, Lm, U, _, H, D, _, _),
    (   member(A, As), sub_term(V, A), atom(V), variable_du_mot(V, I)
    ;   member(A, As), arg(_, A, X), valeur_porte(X, F, Lm)
    ;   member(A, As), A = nom(_, Ks), member(K, Ks), valeur_porte(K, F, Lm)
    ;   member(A, As), A = nombre(_, K), ( atom_number(F, K) ; atom_number(Lm, K) )
    ;   U == 'ADP', member(A, As), lie(A, H)
    ;   memberchk(D, [flat, 'flat:name', fixed, goeswith, compound, 'compound:prt']), D \== 'compound:prt', \+ D == fixed,
        member(Mh, Ms), Mh = mot(H, Fh, Lh, _, _, _, _, _, _), member(A, As), arg(_, A, X), valeur_porte(X, Fh, Lh)
    ), !.
variable_du_mot(V, I) :- atom(V), atomic_list_concat([P, _, K], '_', V), memberchk(P, [e, v]), atom_number(K, I).
lie(A, H) :- ( A = relation(v(X), _, v(Y)) ; A = role(v(X), _, v(Y)) ; A = meme(v(X), v(Y)) ), ( variable_du_mot(X, H) ; variable_du_mot(Y, H) ).
valeur_porte(X, F, Lm) :-
    atom(X), mots_de(X, Ts), member(W0, [F, Lm]), mots_de(W0, Ws), member(W, Ws), member(T, Ts), proche(W, T), !.
mots_de(A, Ws) :- downcase_atom(A, B), split_string(B, " -'’_", " -'’_", Ps), exclude(==(""), Ps, Ps1), maplist([S, X]>>(sansacc(S, X)), Ps1, Ws).
sansacc(S, X) :- atom_string(A, S), ( raisonnement:normaliser_nom(A, U) -> downcase_atom(U, X) ; X = A ).
proche(W, W) :- !.
proche(W, T) :- atom_length(W, L1), atom_length(T, L2), L1 >= 4, L2 >= 4, ( sub_atom(W, 0, 4, _, P), sub_atom(T, 0, 4, _, P) ; sub_atom(T, _, _, 0, W) ; sub_atom(T, 0, _, _, W) ), !.

% ================================================================================================================================
% Invariants sur les montages
% ================================================================================================================================
montages_tous(Cle-An) :- fcr_arbre(Cle, An, _, _, _).

:- begin_tests(fcr_invariants, [condition(base_donnee)]).

% I3 : toute ligne compilee (ou passée partielle par FCR) a un bilan complet
test(i3_bilan, [forall(montages_tous(Cle-An))]) :-
    compiler_arbre(Cle, An, C),
    montage(Cle, An, _, L, Txt, [phrase(Ms)]), !,
    (   ( statut(C, compilee) ; a_fcr(C) ), suffisante(C, F)
    ->  raisons(C, Rs), residu(L, Ms, F, Rs, R),
        (   R == [] -> true ; format(user_error, "~n  I3 ~w-~w « ~w » : mots ni dispenses, ni representes, ni nommes : ~q~n", [Cle, An, Txt, R]), fail )
    ;   true
    ).

% I1, I5 (FCR-3) : la compilation avec voisins ne change ni Q_s, ni Q_n, ni type, ni famille par rapport à compiler/3 ; un statut autre que
% compilee ne change pas ; les raisons ne font que s'allonger
test(i1_i5_retrait_pur, [forall(montages_tous(Cle-An))]) :-
    montage(Cle, An, N, L, Txt, Ph), !,
    charger,
    avec_parties([N], [libelles_lus:partie(N, L, 1, propre, Txt, [], Ph)],
                 ( requetes_iconclass:compiler(N, L, C3), requetes_iconclass:compiler_avec_voisins(N, L, C) )),
    C3 = compilation(N, L, T, S, Nec, St3, Rs3, Fa), C = compilation(N, L, T1, S1, Nec1, St, Rs, Fa1),
    assertion(T1 == T), assertion(S1 =@= S), assertion(Nec1 =@= Nec), assertion(Fa1 == Fa),
    ( St3 == compilee -> assertion(memberchk(St, [compilee, partielle])) ; assertion(St == St3) ),
    assertion(subset(Rs3, Rs)).

% I5 : invalide et non_prise_en_charge sont inchangés
test(i5_non_prise_en_charge) :-
    Ws = [w(man, man, 'NOUN', [], 0, root), w(without, without, 'ADP', [], 4, case), w(a, a, 'DET', ['PronType'='Art'], 4, det), w(hat, hat, 'NOUN', [], 1, nmod)],
    compiler_mots(negation, en, Ws, _, C), statut(C, St), assertion(St == non_prise_en_charge).

% I4 : la règle ne lit que l'arbre ; le même arbre donne la même décision quel que soit l'analyseur déclaré
test(i4_analyseur, [forall(member(Cle-An, [recip-stanza, noces_or-udpipe, twelve_hours-stanza, very_old-udpipe, man_dog-stanza]))]) :-
    charger, montage(Cle, An, N, L, Txt, Ph), !,
    findall(St-Rs,
            ( member(A, ['', stanza, udpipe]),
              setup_call_cleanup( ( A == '' -> unsetenv('OEDIPAMAAS_ANALYSEUR') ; setenv('OEDIPAMAAS_ANALYSEUR', A) ),
                                  compiler_partie(N, L, [libelles_lus:partie(N, L, 1, propre, Txt, [], Ph)], compilation(_, _, _, _, _, St, Rs, _)),
                                  unsetenv('OEDIPAMAAS_ANALYSEUR') ) ),
            Res),
    sort(Res, Uniques), assertion(Uniques = [_]).

% D2 : la branche gabarit est hors de la v0.1
test(d2_gabarit_hors_perimetre, [forall(member(An-L, [udpipe-en, stanza-en]))]) :-
    compiler_reel('83(OVID, Metamorphoses I:765-779)', An, L, C),
    assertion(\+ a_fcr(C)).

:- end_tests(fcr_invariants).

% ================================================================================================================================
% Le cas réel
% ================================================================================================================================
:- begin_tests(fcr_cas_reel, [condition(base_donnee)]).

test(c31A2523_stanza_en) :- perte_reelle('31A2523', stanza, en, [against, each, other]).
test(c31A2523_stanza_fr) :- perte_reelle('31A2523', stanza, fr, [une, contre, autre]).
test(c31A2523_udpipe_en) :- perte_reelle('31A2523', udpipe, en, [against, each, other]).
% I5 : UDPipe en français donne invalide [echec] (graphe vide) : la ligne n'est pas touchée
test(c31A2523_udpipe_fr_inchangee) :-
    compiler_reel('31A2523', udpipe, fr, C), statut(C, St), raisons(C, Rs),
    assertion(St == invalide), assertion(Rs == [echec]).
% FCR-3 : les requêtes du cas sont inchangées (type de la main, rien d'autre)
test(c31A2523_requete_inchangee, [forall(member(An-L-T, [stanza-en-hand, stanza-fr-main, udpipe-en-hand]))]) :-
    compiler_reel('31A2523', An, L, C), suffisante(C, F), assertion(F = type(v(_), T)).

:- end_tests(fcr_cas_reel).

% ================================================================================================================================
% Le générateur d'arbres composés
% ================================================================================================================================
% Une tête nominale, des compléments dont la classe est connue par le Principe : article (dispensé), advmod de fréquence (dispensé, D1),
% autre advmod (perdu), nombre en chiffres (perdu), adjectif épithète (représenté), complément prépositionnel nominal (représenté), complément
% prépositionnel pronominal (perdu avec sa préposition), point final (dispensé).

voca(en, t(man, [often, sometimes, usually], [very, again, also], [old], [dog-dog, house-house, tree-tree], [with, near], [him, her], a)).
voca(fr, t(homme, [souvent, parfois, habituellement], ['très', encore, aussi], [vieux], [chien-chien, maison-maison, arbre-arbre], [avec, 'près'], [lui, elle], un)).

% tirage d'un libellé : la liste des blocs, dans l'ordre du texte
tirer(L, Blocs) :-
    voca(L, t(_, Freqs, Advs, Adjs, Noms, Preps, Prons, _)),
    ( maybe -> Det = [det] ; Det = [] ),
    ( maybe -> random_member(Fq, Freqs), B1 = [freq(Fq)] ; B1 = [] ),
    ( maybe(0.4) -> random_member(Ad, Advs), B2 = [adv(Ad)] ; B2 = [] ),
    ( maybe(0.4) -> random_member(Nb, ['3', '7', '12', '40']), B3 = [nombre(Nb)] ; B3 = [] ),
    ( maybe(0.3) -> random_member(Aj, Adjs), B4 = [adj(Aj)] ; B4 = [] ),
    ( maybe(0.6) -> random_member(No, Noms), random_member(P1, Preps), B5 = [pp_nom(P1, No)] ; B5 = [] ),
    ( maybe(0.4) -> random_member(Pr, Prons), random_member(P2, Preps), B6 = [pp_pron(P2, Pr)] ; B6 = [] ),
    ( maybe -> B7 = [point] ; B7 = [] ),
    append([Det, B1, B2, B3, B4, [tete], B5, B6, B7], Blocs).

% construire les w/6 ; les têtes renvoient au rang de la tête nominale
construire(L, Blocs, Ws, Perdus) :-
    voca(L, V), arg(1, V, Tete), arg(8, V, Art),
    largeurs(Blocs, Larg), rang_de_la_tete(Blocs, Larg, 1, RT),
    construire_(Blocs, Tete, Art, RT, 1, Ws, Perdus).
largeurs([], []).
largeurs([pp_nom(_, _)|B], [3|R]) :- !, largeurs(B, R).
largeurs([pp_pron(_, _)|B], [2|R]) :- !, largeurs(B, R).
largeurs([_|B], [1|R]) :- largeurs(B, R).
rang_de_la_tete([tete|_], _, K, K) :- !.
rang_de_la_tete([_|B], [W|Ws], K0, K) :- K1 is K0 + W, rang_de_la_tete(B, Ws, K1, K).
construire_([], _, _, _, _, [], []).
construire_([B|Bs], Tete, Art, RT, I, Ws, Perdus) :-
    bloc(B, Tete, Art, RT, I, W1, P1),
    length(W1, Lg), I1 is I + Lg,
    construire_(Bs, Tete, Art, RT, I1, W2, P2),
    append(W1, W2, Ws), append(P1, P2, Perdus).
bloc(det, _, A, RT, _, [w(A, A, 'DET', ['PronType'='Art'], RT, det)], []).
bloc(tete, T, _, _, _, [w(T, T, 'NOUN', ['Number'='Sing'], 0, root)], []).
bloc(freq(F), _, _, RT, _, [w(F, F, 'ADV', [], RT, advmod)], []).
bloc(adv(A), _, _, RT, I, [w(A, A, 'ADV', [], RT, advmod)], [I-A]).
bloc(nombre(N), _, _, RT, I, [w(N, N, 'NUM', ['NumType'='Card'], RT, nummod)], [I-N]).
bloc(adj(A), _, _, RT, _, [w(A, A, 'ADJ', [], RT, amod)], []).
bloc(pp_nom(P, N-Lm), _, A, RT, I, [w(P, P, 'ADP', [], J2, case), w(A, A, 'DET', ['PronType'='Art'], J2, det), w(N, Lm, 'NOUN', [], RT, nmod)], []) :-
    J2 is I + 2.
bloc(pp_pron(P, Pr), _, _, RT, I, [w(P, P, 'ADP', [], J, case), w(Pr, Pr, 'PRON', ['PronType'='Prs'], RT, nmod)], [I-P, J-Pr]) :- J is I + 1.
bloc(point, _, _, RT, _, [w('.', '.', 'PUNCT', [], RT, punct)], []).

% un cas : ok (conforme), ecarte (la ligne est déjà refusée par un autre détecteur, sans rapport avec FCR : C2 non_couvert, non_lie…) ou echec
cas_genere(S, K, L, Verdict) :-
    tirer(L, Blocs), construire(L, Blocs, Ws, Perdus), atomic_list_concat([gen, S, K, L], '_', Cle),
    compiler_mots(Cle, L, Ws, Ph, C), raisons(C, Rs),
    (   member(R, Rs), autre_blocage(R) -> Verdict = ecarte(R)
    ;   Perdus == [] -> ( verifier_intacte(Cle, C) -> Verdict = ok ; Verdict = echec(Blocs) )
    ;   verifier_perte(Cle, Ph, C, Perdus) -> Verdict = ok
    ;   Verdict = echec(Blocs)
    ).
autre_blocage(R) :- \+ R = complement_non_represente(_), \+ R = limite_necessaire(_), \+ R = lemme_corrige(_, _, _).

jouer_graine(S) :-
    set_random(seed(S)),
    findall(V, ( between(1, 120, K), ( K mod 2 =:= 0 -> L = en ; L = fr ), cas_genere(S, K, L, V) ), Vs),
    include(=(ok), Vs, Ok), include([E]>>(E = ecarte(_)), Vs, Ec), include([E]>>(E = echec(_)), Vs, Ko),
    length(Ok, NOk), length(Ec, NEc), length(Ko, NKo),
    format(user_error, "test_fcr_spec generateur graine ~d : ~d conformes, ~d ecartes, ~d en echec~n", [S, NOk, NEc, NKo]),
    ( NEc > 0 -> findall(R, member(ecarte(R), Ec), Rsn), sort(Rsn, RsU), format(user_error, "  raisons des ecartes : ~q~n", [RsU]) ; true ),
    ( Ko = [echec(B1)|_] -> format(user_error, "  premier contre-exemple (blocs) : ~q~n", [B1]) ; true ),
    assertion(NOk + NKo >= 96),                               % au moins 80 % des tirages sont exploitables
    assertion(NKo =:= 0).

graine_variable(S) :-
    (   getenv('OEDIPAMAAS_GRAINE', A), atom_number(A, S0), integer(S0) -> S = S0 ; get_time(T), S is floor(T) mod 100000000 ).

:- begin_tests(fcr_generateur, [condition(base_donnee)]).

test(graine_fixee) :- jouer_graine(20261230).
test(graine_variable) :-
    graine_variable(S), format(user_error, "test_fcr_spec : graine variable ~d (OEDIPAMAAS_GRAINE=~d la rejoue)~n", [S, S]), jouer_graine(S).

:- end_tests(fcr_generateur).

% ================================================================================================================================
% Les commandes : compiler_definitions.pl et compiler_tout.pl sur une base réduite aux montages (FCR-1, D5)
% ================================================================================================================================
cas_commande('F9FCR_cmd_temoin', man_dog, stanza, intacte).
cas_commande('F9FCR_cmd_reciproque', recip, stanza, perdu).
cas_commande('F9FCR_cmd_noces', noces_or, stanza, perdu).
cas_commande('F9FCR_cmd_scene', behind_stage, udpipe, perdu).
cas_commande('F9FCR_cmd_douze', twelve_hours, stanza, perdu).

:- dynamic sortie_commandes/3.          % sortie_commandes(Index, N, Statut-Raisons)

preparer_mini_base(Dir) :-
    base_dir(B),
    tmp_file(fcr_mini, Dir), make_directory(Dir),
    directory_files(B, Fs),
    forall(( member(F, Fs), F \== '.', F \== '..', \+ exclu_mini(F) ),
           ( directory_file_path(B, F, De), directory_file_path(Dir, F, Vers), link_file(De, Vers, symbolic) )),
    directory_file_path(Dir, 'libelles_lus.pl', Lus),
    setup_call_cleanup(open(Lus, write, S, [encoding(utf8)]),
        ( format(S, ":- module(libelles_lus, [partie/7]).~n:- encoding(utf8).~n", []),
          forall(cas_commande(N, Cle, An, _),
                 ( fcr_arbre(Cle, An, L, Txt, Ph), format(S, "~q.~n", [partie(N, L, 1, propre, Txt, [], Ph)]) )) ),
        close(S)).
% le registre des défauts de la base est gardé (il ne désigne aucune notation fabriquée) ; les trois index sont écrits à neuf dans le dossier
exclu_mini(F) :-
    member(P, ['libelles_lus', 'definitions_index', 'requetes_index']), atom_concat(P, _, F), !.

lancer(Script, Args) :-
    dossier_des_tests(D), atomic_list_concat([D, '/../../', Script], Abs0), absolute_file_name(Abs0, Abs),
    process_create(path(swipl), [Abs|Args], [stdout(pipe(O)), stderr(pipe(E)), process(P), environment(['LANG'='C.UTF-8', 'LC_ALL'='C.UTF-8'])]),
    read_string(O, _, So), read_string(E, _, Se), close(O), close(E), process_wait(P, St),
    (   St == exit(0) -> true ; format(user_error, "~w a echoue (~w) :~n~s~s~n", [Script, St, So, Se]), fail ).

lire_termes(F, Ts) :- setup_call_cleanup(open(F, read, S, [encoding(utf8)]), boucle(S, Ts), close(S)).
boucle(S, Ts) :- read_term(S, T, []), ( T == end_of_file -> Ts = [] ; Ts = [T|R], boucle(S, R) ).

executer_commandes :-
    (   sortie_commandes(_, _, _) -> true
    ;   preparer_mini_base(Dir),
        setup_call_cleanup(true,
            ( lancer('outils/definitions/compiler_definitions.pl', [Dir]),
              directory_file_path(Dir, 'defauts_ressource.pl', Reg),
              ( exists_file(Reg) -> Opts = [Dir] ; Opts = [Dir, '--sans-registre'] ),
              lancer('outils/requetes/compiler_tout.pl', Opts),
              directory_file_path(Dir, 'definitions_index.pl', Fd), directory_file_path(Dir, 'requetes_index.pl', Fr),
              lire_termes(Fd, Td), lire_termes(Fr, Tr),
              forall(member(statut(N, _, St, Rs), Td), assertz(sortie_commandes(definitions, N, St-Rs))),
              forall(member(requete_compilee(N, _, _, _, _, St, Rs, _), Tr), assertz(sortie_commandes(requetes, N, St-Rs))) ),
            delete_directory_and_contents(Dir))
    ).

verifier_commande(Index, N, Attendu) :-
    executer_commandes,
    (   sortie_commandes(Index, N, St-Rs) -> true ; format(user_error, "~w : pas de ligne pour ~w~n", [Index, N]), fail ),
    (   Attendu == intacte, St == compilee, \+ memberchk(complement_non_represente(_), Rs) -> true
    ;   Attendu == perdu, St == partielle, memberchk(complement_non_represente(_), Rs) -> true
    ;   format(user_error, "~n  ~w_index ~w : attendu ~w, obtenu ~w ~q~n", [Index, N, Attendu, St, Rs]), fail
    ).

:- begin_tests(fcr_commandes, [condition(base_donnee)]).

test(compiler_tout, [forall(cas_commande(N, _, _, A))]) :- verifier_commande(requetes, N, A).
test(definitions_index_d5, [forall(cas_commande(N, _, _, A))]) :- verifier_commande(definitions, N, A).

:- end_tests(fcr_commandes).

% ================================================================================================================================
% L'index entier : I1, I5, I3
% ================================================================================================================================
:- dynamic avant/3, apres/3.       % avant(N, Langue, l(Type, Suff, Nec, Statut, Raisons, Famille)), indexés sur la notation

exiger_env(V, P) :-
    (   getenv(V, P), P \== '', exists_file(P) -> true
    ;   format(user_error, "test_fcr_spec : ~w absent ou sans fichier : le diff ne peut pas se prononcer et ECHOUE~n", [V]), fail ).

charger_index(Nom, V) :-
    Tete =.. [Nom, _, _, _],
    (   \+ \+ call(Tete) -> true
    ;   exiger_env(V, P),
        setup_call_cleanup(open(P, read, S, [encoding(utf8)]), lire_index(S, Nom), close(S)),
        aggregate_all(count, call(Tete), N), assertion(N > 0)
    ).
lire_index(S, Nom) :-
    read_term(S, T, []),
    (   T == end_of_file -> true
    ;   ( T = requete_compilee(N, L, Ty, Su, Ne, St, Rs, Fa) -> F =.. [Nom, N, L, l(Ty, Su, Ne, St, Rs, Fa)], assertz(F) ; true ),
        lire_index(S, Nom)
    ).
index_avant_apres :- charger_index(avant, 'OEDIPAMAAS_INDEX_AVANT_FCR'), charger_index(apres, 'OEDIPAMAAS_INDEX_APRES_FCR').

ecart(cles, N-L) :- avant(N, L, _), \+ apres(N, L, _).
ecart(cles, N-L) :- apres(N, L, _), \+ avant(N, L, _).
ecart(Quoi, N-L) :-
    avant(N, L, l(Ty, Su, Ne, St, Rs, Fa)), apres(N, L, l(Ty1, Su1, Ne1, St1, Rs1, Fa1)),
    (   \+ ( Ty1 == Ty, Su1 =@= Su, Ne1 =@= Ne, Fa1 == Fa ) -> Quoi = requete
    ;   St1 \== St, \+ ( St == compilee, St1 == partielle ) -> Quoi = statut(St, St1)
    ;   exclude([R]>>(R = complement_non_represente(_)), Rs1, Rs1b), Rs1b \== Rs -> Quoi = raisons(Rs, Rs1)
    ;   St == compilee, St1 == partielle, \+ memberchk(complement_non_represente(_), Rs1),
        \+ memberchk(detecteur_en_echec(_), Rs1), \+ memberchk(detecteur_en_erreur(_, _), Rs1) -> Quoi = partielle_sans_raison
    ;   memberchk(complement_non_represente([]), Rs1) -> Quoi = raison_vide
    ;   memberchk(complement_non_represente(_), Rs1), St1 == compilee -> Quoi = compilee_avec_reste
    ;   fail
    ).

:- begin_tests(fcr_index, [condition(index_donnes)]).

test(i1_i5_diff_de_l_index_entier) :-
    index_avant_apres,
    findall(Q-K, ecart(Q, K), Es),
    aggregate_all(count, ( avant(N, L, l(_, _, _, compilee, _, _)), apres(N, L, l(_, _, _, partielle, _, _)) ), Perdues),
    format(user_error, "test_fcr_spec index : ~d lignes passent de compilee a partielle~n", [Perdues]),
    (   Es == [] -> true
    ;   length(Es, NE), findall(E, limit(20, member(E, Es)), Ex), format(user_error, "  ~d ecarts interdits, exemples : ~q~n", [NE, Ex]), fail
    ).

% aucune ligne ne gagne compilee (I1)
test(i1_aucune_compilee_gagnee) :-
    index_avant_apres,
    findall(N-L, ( apres(N, L, l(_, _, _, compilee, _, _)), \+ avant(N, L, l(_, _, _, compilee, _, _)) ), Gs),
    assertion(Gs == []).

% le cas réel dans l'index : une ligne compilee avant ne l'est plus
test(cas_31A2523, [forall(member(L, [en, fr]))]) :-
    index_avant_apres,
    once(avant('31A2523', L, l(_, _, _, StA, _, _))), once(apres('31A2523', L, l(_, _, _, StP, Rs, _))),
    (   StA == compilee
    ->  assertion(StP == partielle), assertion(memberchk(complement_non_represente(_), Rs))
    ;   assertion(StP == StA)
    ).

% I3 sur toutes les lignes compilee d'après (hors gabarit, D2 ; hors individu et recit, non tranché)
test(i3_bilan_de_l_index) :-
    index_avant_apres, charger_libelles,
    findall((N-L)-R, ( apres(N, L, l(Ty, requete(_, F), _, compilee, Rs, _)), memberchk(Ty, [scene, classe, genre]),
                       requetes_iconclass:lecture_corrigee(N, L, Ph), findall(M, ( member(phrase(Ms0), Ph), member(M, Ms0) ), Ms),
                       residu(L, Ms, F, Rs, R), R \== [] ), Vs),
    length(Vs, NV),
    findall(Lg-N1, ( member(Lg, [en, fr]), aggregate_all(count, member((_-Lg)-_, Vs), N1) ), ParLangue),
    format(user_error, "test_fcr_spec index : ~d lignes compilee avec un mot ni dispense, ni represente, ni nomme (~w)~n", [NV, ParLangue]),
    (   getenv('OEDIPAMAAS_FCR_RELEVE', Releve), Releve \== ''
    ->  setup_call_cleanup(open(Releve, write, O, [encoding(utf8)]), forall(member(V0, Vs), format(O, "~q.~n", [V0])), close(O))
    ;   true ),
    (   Vs == [] -> true ; findall(V, limit(25, member(V, Vs)), Ex), forall(member(V1, Ex), format(user_error, "  ~q~n", [V1])), fail ).

:- end_tests(fcr_index).

charger_libelles :-
    charger,
    (   current_predicate(libelles_lus:analyseur_des_libelles/1) -> true
    ;   base_dir(B), directory_file_path(B, 'libelles_lus.pl', P), load_files(P, [])
    ),
    requetes_iconclass:controler_morphologie.
