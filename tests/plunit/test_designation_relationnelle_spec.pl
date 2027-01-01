/*  Désignation relationnelle : tests écrits d'après la spécification seule, indépendamment de l'implémentation.

    SPÉCIFICATION (fait foi) : docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md ; les §§ 6 (D-R1 à D-R8, N1, N6) et 7 (P-1 à
    P-7) l'emportent sur les §§ 1 à 5. Contre-modèles : § 4 ; liste « à ajouter » et annexe de la relecture indépendante.
    Aucun attendu ne vient d'une sortie du code : le code n'est consulté que pour son interface (noms, formats).

    Le § 8 (décisions après la première implémentation : Q-1 à Q-5) l'emporte sur les §§ 1 à 7, et les §§ 9 à 13 l'emportent sur
    le § 8 : le § 9 retire Q-3 (la jonction de R-P v3 est rétablie, la branche s'y ajoute), amende P-6 (la portée ne s'applique
    qu'à une tête gouvernante qui est un nom de personne) et tranche les points A à H ; les §§ 10 à 13 fixent le nom de personne
    (sens dominant ; en français, synsets nominaux WOLF, rang du mot de tête anglais, au moins un des ex aequo ; WOLF cherché en
    minuscules), la portée de x (toute portée) et la lecture sur les coréférents.

    INTERFACE : là où la spécification ne fixe rien (forme du constructeur, noms des faits du lecteur, option de lecture,
    contenu de l'hypothèse), les tests suivent l'interface publiée par l'ingénieur du moteur
    (donnees/campagne_b_1912/lot_rp/dr_moteur/INTERFACE.md), jamais le code :
      - `relationnelle(P, r(Nombre, Tete, Tetes, Ks), X, [type(P, Tete), D, nom(X, KsX)])`, X variable propre à la branche,
        D une relation ou `ou` des relations sur les marques de P-2 ;
      - faits de la tête et du relatum : nombre_grammatical/2, determination/2, quantification/2,
        modifieur_non_subsectif/1, coordonne/1, nom_sans_titre/2, nom_incomplet/1 (option designation_relationnelle(true)) ;
      - l'hypothèse (D-R1) : `hyp(designation, designation_relationnelle_supposee(Oe, Tete, Ox, Ks))`.
    Là où cette interface est plus étroite ou plus large que la spécification, les tests suivent la spécification : le nom
    du relatum limité aux portées `represente` et `source` (§ 8, Q-2 : « x nommé, pas présent »), et la règle de portée
    limitée à une autre entité « présente » (P-6 ; depuis le § 9, la présence de
    l'entité qui gouverne n'intervient pas).

    COUCHES
      1a  graphes écrits à la main (avec les faits du § 8), K d'essai (ouvert et clos) : moteur, oracle, vérificateur et leur
          accord ;
      1b  analyses UD écrites à la main, lues par le lecteur (avec WordNet et WOLF de la base : wordnet.qlf, ressources.qlf), puis
          les mêmes moteurs (nombre, partitif, coordination, nom de personne) ;
      compilation  la base compilée (requetes_index.pl) : forme de la branche ;
      2   de bout en bout par commande.pl.
    Le nom de personne (§§ 11 à 13) est aussi recalculé ICI, depuis WordNet 3.0 et le WOLF sources, sans le code testé
    (générateur du groupe `dr_lecteur_personne_generateur`).

    DONNÉES ET LANCEMENT (locale UTF-8)
      OEDIPAMAAS_BASE_DR     base de la désignation (défaut : /home/user/donnees/campagne_b_1912/lot_rp/bases/apres_dr5). Les
                             groupes `dr_lecteur*`, `dr_compilation*` et `dr_commande*` sont conditionnés à sa présence.
      OEDIPAMAAS_WOLF        wn-data-fra.tab (générateur du nom de personne) ; OEDIPAMAAS_WN_PROLOG : dossier de wn_s.pl et
                             wn_hyp.pl (défaut /home/user/donnees/prolog). Absents : ce générateur est sauté avec un message.
      OEDIPAMAAS_CAS_DR_MOTS nombre de mots tirés par graine et par langue (défaut 120).
      OEDIPAMAAS_UDPIPE, OEDIPAMAAS_MODELES   pour les groupes `dr_commande*`.
      OEDIPAMAAS_GRAINE_DR   graine du générateur « graine variable » (sinon l'horloge), écrite sur la sortie d'erreur.
      OEDIPAMAAS_CAS_DR      nombre de cas par graine (défaut 150).
      LANG=C.UTF-8 LC_ALL=C.UTF-8 swipl -g run_tests -t halt tests/plunit/test_designation_relationnelle_spec.pl
*/
:- encoding(utf8).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(readutil)).
:- ( exists_source(library(json)) -> use_module(library(json)) ; use_module(library(http/json)) ).
:- use_module(donnees_noyau04/t_harnais).
:- use_module('../../oedipamaas/socle/interpretation').
:- use_module('../../oedipamaas/socle/assertions').
:- use_module('../../oedipamaas/socle/requetes').
:- use_module(aide_r, []).
:- use_module(library(aggregate)).
:- use_module(library(filesex)).
:- use_module(library(time)).

:- dynamic k_fait/2, marques_memo/3, doc_memo/2.

% =================================================================================================================
% Le K d'essai : `ouvert` (aucune désignation exhaustive) et `clos` (toute désignation exhaustive) ; les sens sont
% attestés et exhaustifs, pour que les seules hypothèses possibles soient celles de la désignation
% =================================================================================================================

sens_k(en, son, c_son).           sens_k(en, boy, c_son).          % même concept : synonymes du même synset (D-R6)
sens_k(en, daughter, c_daughter). sens_k(en, wife, c_wife).        sens_k(en, orphan, c_orphan).
sens_k(en, friend, c_friend).     sens_k(en, martyr, c_martyr).    sens_k(en, mother, c_mother).
sens_k(en, 'mother-in-law', c_mil). sens_k(en, child, c_child).    sens_k(en, godson, c_godson).
sens_k(en, brother, c_brother).   sens_k(en, brother, c_bro_ami).  % un sens de « brother » est un hyponyme de « friend »
sens_k(en, ark, c_ark).           sens_k(en, stepbrother, c_stepbrother).
sens_k(fr, fils, c_son).          sens_k(fr, martyr, c_martyr).    sens_k(fr, femme, c_wife).
sens_k(fr, fille, c_daughter).

inclus_k(c_mil, c_mother).        inclus_k(c_godson, c_child).     inclus_k(c_bro_ami, c_friend).
inclus_k(c_stepbrother, c_brother).

desig_k(en, 'NOAH', i_noah).                 desig_k(en, 'LOT', i_lot).
desig_k(en, 'HAM', i_ham).                   desig_k(en, 'NOAH\'S SONS', i_ns).
desig_k(en, 'SONS OF NOAH', i_ns).           desig_k(en, 'NOAH\'S DAUGHTERS', i_nd).
desig_k(en, 'LOT\'S SONS', i_ls).            desig_k(en, 'LOT\'S DAUGHTERS', i_ld).
desig_k(en, 'DION', i_dion).                 desig_k(en, 'DION\'S WIFE', i_dw).
desig_k(en, 'DION\'S MOTHER', i_dm).         desig_k(en, 'FILIPPO', i_fil).
desig_k(en, 'FILIPPO\'S SON', i_fs).         desig_k(en, 'PANDAREUS', i_pan).
desig_k(en, 'PANDAREUS\' DAUGHTERS', i_pd).  desig_k(en, 'JOB', i_job).
desig_k(en, 'JOB\'S FRIENDS', i_jf).         desig_k(en, 'JOB\'S CHILD', i_jc).
desig_k(en, 'JOB\'S BROTHER', i_jb).         desig_k(en, 'MAROC', i_maroc).
desig_k(en, 'MARTYRS OF MAROC', i_mm).       desig_k(en, 'NOAH\'S SON', i_ns1).
desig_k(fr, 'NOÉ', i_noah).                  desig_k(fr, 'FILS DE NOÉ', i_ns).
desig_k(fr, 'MAROC', i_maroc).               desig_k(fr, 'MARTYRS DU MAROC', i_mm).

faits_k(Genre, Fs) :-
    findall(att(sens(L, n, W, C)), sens_k(L, W, C), S),
    findall(L-W, sens_k(L, W, _), LW0), sort(LW0, LW),
    findall(att(exhaustif(sens(L, n, W))), member(L-W, LW), SE),
    findall(att(inclus(A, B)), inclus_k(A, B), I),
    findall(att(designe(L, C, Ind)), desig_k(L, C, Ind), D),
    ( Genre == ouvert -> DE = [] ; findall(att(exhaustif(designe(L, C))), desig_k(L, C, _), DE) ),
    ( Genre == inventaire -> Marq = [att(sens(en, r, of, c_of))] ; Marq = [] ),
    append([S, SE, I, D, DE, Marq, [att(distincts(i_ham, i_ns, bible))]], Fs).

k_dr(Genre, M) :-
    atom_concat(k_dr_, Genre, M),
    (   k_fait(Genre, M) -> true
    ;   faits_k(Genre, Fs), reconstruire_k(M, Genre, complet, Fs), assertz(k_fait(Genre, M)) ).

% =================================================================================================================
% Les requêtes. notation(Notation, LQ, Ks de l'atome nom(v(p), Ks), Xs du possesseur, R, R et son concept)
% =================================================================================================================

notation(noah_sons, en, ['NOAH\'S SONS', 'SONS OF NOAH'], ['NOAH'], son).
notation(noah_sons, fr, ['FILS DE NOÉ', 'NOAH\'S SONS'], ['NOÉ'], fils).
notation(noah_daughters, en, ['NOAH\'S DAUGHTERS'], ['NOAH'], daughter).
notation(lot_sons, en, ['LOT\'S SONS'], ['LOT'], son).
notation(lot_daughters, en, ['LOT\'S DAUGHTERS'], ['LOT'], daughter).
notation(noah_son, en, ['NOAH\'S SON'], ['NOAH'], son).                 % notation au singulier (d'essai)
notation(filippo_son, en, ['FILIPPO\'S SON'], ['FILIPPO'], son).        % au singulier
notation(dion_wife, en, ['DION\'S WIFE'], ['DION'], wife).              % au singulier
notation(dion_mother, en, ['DION\'S MOTHER'], ['DION'], mother).        % au singulier
notation(pandareus, en, ['PANDAREUS\' DAUGHTERS'], ['PANDAREUS'], daughter).
notation(job_friends, en, ['JOB\'S FRIENDS'], ['JOB'], friend).
notation(job_child, en, ['JOB\'S CHILD'], ['JOB'], child).
notation(job_brother, en, ['JOB\'S BROTHER'], ['JOB'], brother).
notation(martyrs, en, ['MARTYRS OF MAROC'], ['MAROC'], martyr).
notation(martyrs, fr, ['MARTYRS DU MAROC', 'MARTYRS OF MAROC'], ['MAROC'], martyr).

% P-2 : les marques du génitif et du complément de nom de la langue de la requête
marques_p2(en, ['\'s', '\'', of]).
marques_p2(fr, [de, 'd\'', du, des]).

% le nombre de la notation est celui de la tête de R (P-5) ; les lemmes anglais de R
singuliere(noah_son).   singuliere(filippo_son).   singuliere(dion_wife).   singuliere(dion_mother).
singuliere(job_child).  singuliere(job_brother).
nombre_notation(N, singulier) :- singuliere(N), !.
nombre_notation(_, pluriel).
lemme_en(fils, son) :- !.
lemme_en(R, R).

atomes_branche(N, LQ, X, [type(v(p), R), D, nom(X, Xs)]) :-
    notation(N, LQ, _, Xs, R), !, marques_p2(LQ, Ms),
    findall(relation(v(p), Mq, X), member(Mq, Ms), Rels),
    ( Rels = [D] -> true ; D = ou(Rels) ).

% la branche sous la forme publiée ; X : la variable propre à la branche
branche_x(N, LQ, X, relationnelle(v(p), r(Nb, R, [En], Ks), X, As)) :-
    notation(N, LQ, Ks, _, R), !, nombre_notation(N, Nb), lemme_en(R, En), atomes_branche(N, LQ, X, As).
branche_de(N, LQ, B) :- branche_x(N, LQ, v(dr_x1), B).
branche_de(N, LQ, B, Ks) :- branche_de(N, LQ, B), notation(N, LQ, Ks, _, _).

q_nom(N, LQ, requete(q, nom(v(p), Ks))) :- notation(N, LQ, Ks, _, _), !.
q_dr(N, LQ, requete(q, ou([nom(v(p), Ks), B]))) :- branche_de(N, LQ, B, Ks), !.

constructeur_connu :-
    q_dr(noah_sons, en, Q), catch(bien_formee(Q, []), _, fail).

% =================================================================================================================
% Les graphes. Faits à la main (harnais) ; `tete(E, Profil)` est remplacé par les faits de la tête du profil (faits_tete/3),
% écrits à la main d'après P-5, § 8 (Q-1, Q-4) et l'interface publiée pour le nom du trait de nombre
% =================================================================================================================

% profil(Nom, Langue, lemme de tête, analyse : w(Forme, Lemme, Cat, Traits, Tête (rang), Relation))
profil(pl_def, en, son, [w(the, the, 'DET', ['Definite'='Def', 'PronType'='Art'], 2, det), w(sons, son, 'NOUN', ['Number'='Plur'], 0, root),
                    w(of, of, 'ADP', [], 4, case), w('Noah', 'Noah', 'PROPN', ['Number'='Sing'], 2, nmod)]).
profil(pl_gen, en, son, [w('Noah', 'Noah', 'PROPN', ['Number'='Sing'], 3, 'nmod:poss'), w('\'s', '\'s', 'PART', [], 1, case),
                    w(sons, son, 'NOUN', ['Number'='Plur'], 0, root)]).
profil(sg_def, en, son, [w(the, the, 'DET', ['Definite'='Def', 'PronType'='Art'], 2, det), w(son, son, 'NOUN', ['Number'='Sing'], 0, root),
                    w(of, of, 'ADP', [], 4, case), w('Noah', 'Noah', 'PROPN', ['Number'='Sing'], 2, nmod)]).
profil(sg_gen, en, son, [w('Noah', 'Noah', 'PROPN', ['Number'='Sing'], 3, 'nmod:poss'), w('\'s', '\'s', 'PART', [], 1, case),
                    w(son, son, 'NOUN', ['Number'='Sing'], 0, root)]).
profil(pl_nu, en, son, [w(sons, son, 'NOUN', ['Number'='Plur'], 0, root), w(of, of, 'ADP', [], 3, case),
                   w('Noah', 'Noah', 'PROPN', ['Number'='Sing'], 1, nmod)]).
profil(sg_nu, en, son, [w(son, son, 'NOUN', ['Number'='Sing'], 0, root), w(of, of, 'ADP', [], 3, case),
                   w('Noah', 'Noah', 'PROPN', ['Number'='Sing'], 1, nmod)]).
profil(pl_num, en, son, [w('Noah', 'Noah', 'PROPN', ['Number'='Sing'], 4, 'nmod:poss'), w('\'s', '\'s', 'PART', [], 1, case),
                    w(three, three, 'NUM', ['NumType'='Card'], 4, nummod), w(sons, son, 'NOUN', ['Number'='Plur'], 0, root)]).
profil(fr_pl_def, fr, fils, [w(les, le, 'DET', ['Definite'='Def', 'Number'='Plur', 'PronType'='Art'], 2, det),
                       w(fils, fils, 'NOUN', ['Gender'='Masc', 'Number'='Plur'], 0, root), w(de, de, 'ADP', [], 4, case),
                       w('Noé', 'Noé', 'PROPN', [], 2, nmod)]).
profil(fr_sans_det, fr, fils, [w(fils, fils, 'NOUN', ['Gender'='Masc'], 0, root), w(de, de, 'ADP', [], 3, case),
                         w('Noé', 'Noé', 'PROPN', [], 1, nmod)]).
profil(fr_sg_def, fr, fils, [w(le, le, 'DET', ['Definite'='Def', 'Number'='Sing', 'PronType'='Art'], 2, det),
                       w(fils, fils, 'NOUN', ['Gender'='Masc', 'Number'='Sing'], 0, root), w(de, de, 'ADP', [], 4, case),
                       w('Noé', 'Noé', 'PROPN', [], 2, nmod)]).

% les faits de la tête par profil : attendus du lecteur, et contenu des graphes de la couche 1a
faits_tete(pl_def, E, [nombre_grammatical(E, pluriel), determination(E, defini)]).          % the sons of Noah
faits_tete(pl_gen, E, [nombre_grammatical(E, pluriel), determination(E, genitif)]).         % Noah's sons
faits_tete(sg_def, E, [nombre_grammatical(E, singulier), determination(E, defini)]).        % the son of Noah
faits_tete(sg_gen, E, [nombre_grammatical(E, singulier), determination(E, genitif)]).       % Noah's son
faits_tete(pl_nu,  E, [nombre_grammatical(E, pluriel)]).                                    % sons of Noah
faits_tete(sg_nu,  E, [nombre_grammatical(E, singulier)]).                                  % son of Noah
faits_tete(pl_num, E, [nombre_grammatical(E, pluriel), determination(E, genitif), quantification(E, numeral), nombre(E, 3)]).
faits_tete(fr_pl_def, E, [nombre_grammatical(E, pluriel), determination(E, defini)]).       % les fils de Noé
faits_tete(fr_sg_def, E, [nombre_grammatical(E, singulier), determination(E, defini)]).     % le fils de Noé
faits_tete(fr_sans_det, _, []).                                                             % fils de Noé : nombre inconnu

% WordNet et WOLF du lecteur, tels que la base les compile ; puis la morphologie du noyau, que le lecteur demande en anglais
% (docs/CAMPAGNE_B_RP.md, §§ 7.3 et 7.5), chargée et indexée après WordNet
:- dynamic ressources_chargees/0.
charger_ressources_dr :- ressources_chargees, !.
charger_ressources_dr :-
    base_dr(B),
    forall(member(F, ['wordnet.qlf', 'ressources.qlf']), ( directory_file_path(B, F, P), load_files(P, [if(not_loaded)]) )),
    dossier_du_test(D), directory_file_path(D, '../../oedipamaas/socle/morphologie.pl', Morpho0),
    absolute_file_name(Morpho0, Morpho), use_module(Morpho, []), morphologie:indexer,
    assertz(ressources_chargees).

% le lecteur sur une analyse écrite à la main (positions : formes séparées par une espace), environnement sans option
lire_analyse(L, Ws, Faits) :-
    charger_ressources_dr,
    unsetenv('OEDIPAMAAS_SURETE'), unsetenv('OEDIPAMAAS_REFONTE'), unsetenv('OEDIPAMAAS_ANCRAGE'),
    findall(Fo, member(w(Fo, _, _, _, _, _), Ws), Fos), atomic_list_concat(Fos, ' ', T0), atom_string(T0, T),
    mots(Ws, 1, 0, Ms),
    once(interpretation:interpreter(T, L, description, 0, [phrase(Ms)], Faits, [designation_relationnelle(true)])).
mots([], _, _, []).
mots([w(F, Le, C, Tr, H, R)|Ws], I, D, [mot(I, F, Le, C, Tr, H, R, D, Fin)|Ms]) :-
    atom_length(F, N), Fin is D + N, D1 is Fin + 1, I1 is I + 1, mots(Ws, I1, D1, Ms).

% les foncteurs du contrat actuel des assertions (docs/ASSERTIONS.md, avant la désignation)
foncteur_actuel(F) :-
    memberchk(F, [texte, doc, passage, entite, nom, propriete, nombre, evenement, role, relation, polarite, modalite, portee,
                  enonciateur, alternative, coref, distinct, incompris, saillance]).

% les marques de la tête d'un profil : termes nouveaux (ou nombre/2) qui citent la tête ; `'$TETE'` y remplace son identifiant
marques(P, E, Ms) :-
    (   marques_memo(P, Hid, Ms0) -> true
    ;   profil(P, L, Lemme, Ws), lire_analyse(L, Ws, Fs),
        once(member(entite(Hid, Lemme, _), Fs)),
        findall(T, ( member(T, Fs), functor(T, F, _), ( \+ foncteur_actuel(F) ; F == nombre ), cite(T, Hid) ), Ms0),
        assertz(marques_memo(P, Hid, Ms0)) ),
    maplist(renommer(Hid, E), Ms0, Ms).
cite(T, Id) :- T == Id, !.
cite(T, Id) :- compound(T), T =.. [_|As], member(A, As), cite(A, Id), !.
renommer(A, B, T, U) :- T == A, !, U = B.
renommer(A, B, T, U) :- compound(T), !, T =.. [F|As], maplist(renommer(A, B), As, Bs), U =.. [F|Bs].
renommer(_, _, T, T).

% g(Langue, Faits, G)
graphe(L, Faits0, G) :-
    partition([F]>>( F = tete(_, _) ), Faits0, Tetes, Faits1),
    findall(M, ( member(tete(E, P), Tetes), faits_tete(P, E, Ms), member(M, Ms) ), Marques),
    graphe_de(L, Faits1, G0), append(G0, Marques, G).

% le graphe de base « the sons of Noah » (e1 : la tête ; e2 : Noé ; r1 : de Noé), tête selon le profil
base_noah(Profil, [entite(e1, son, p_1), entite(e2, homme, p_2), nom(n2, e2, 'Noah', p_3), relation(r1, e1, of, e2, p_4),
                   tete(e1, Profil)]).
base_fr(Profil, [entite(e1, fils, p_1), entite(e2, homme, p_2), nom(n2, e2, 'Noé', p_3), relation(r1, e1, de, e2, p_4),
                 tete(e1, Profil)]).
% un graphe générique : la tête (lemme W), le possesseur X nommé Nom, la marque M
base_de(W, Nom, Marque, Profil, [entite(e1, W, p_1), entite(e2, homme, p_2), nom(n2, e2, Nom, p_3),
                                 relation(r1, e1, Marque, e2, p_4), tete(e1, Profil)]).

% =================================================================================================================
% Évaluer (moteur, oracle, vérificateur) et juger
% =================================================================================================================

evaluer(K, G, Q, LQ, ev(S, SR, V, VR, Ps, Vs)) :-
    satisfaction:oublier_tables,
    appeler_optimise(K, G, Q, LQ, resultat(S, Els, _)), preuves_de(Els, Ps),
    statut_de_reference(K, G, Q, LQ, SR),
    vue_optimisee(K, G, Q, LQ, V), vue_de_reference(K, G, Q, LQ, VR),
    findall(Verdict, ( member(P, Ps), verifier_preuve(K, G, Q, LQ, P, Verdict) ), Vs).

accord(ev(S, SR, V, VR, _, Vs), Pbs) :-
    findall(P, ( S \== SR, P = desaccord_oracle(moteur(S), oracle(SR)) ), P1),
    findall(P, ( V \== VR, P = vues_differentes(V, VR) ), P2),
    findall(P, ( member(Vd, Vs), Vd \== accepte, P = preuve_refusee(Vd) ), P3),
    append([P1, P2, P3], Pbs).

relationnelle_hyp(hyp(_, designation_relationnelle_supposee(_, _, _, _))).

% attendu : la branche désigne : etablie_sous_hypotheses, chaque preuve porte exactement l'hypothèse relationnelle
% (tête Oe, assertion de nom Ox, clés de la notation), plus Autres
designe(KG, G, N, LQ, Oe, Ox, Autres, Pbs) :-
    (   \+ constructeur_connu -> Pbs = [constructeur_relationnelle_inconnu_de_requetes]
    ;   avec_exceptions(designe_(KG, G, N, LQ, Oe, Ox, Autres, Pbs), Pbs) ).
designe_(KG, G, N, LQ, Oe, Ox, Autres, Pbs) :-
    k_dr(KG, K), q_dr(N, LQ, Q), notation(N, LQ, Ks0, _, R), !,
    evaluer(K, G, Q, LQ, Ev), Ev = ev(S, _, _, _, Ps, _),
    accord(Ev, A),
    findall(P, ( S \== etablie_sous_hypotheses, P = statut(attendu(etablie_sous_hypotheses), obtenu(S)) ), P1),
    findall(P, ( Ps == [], P = aucune_preuve ), P2),
    findall(P, ( member(Pr, Ps), pb_hyps(Pr, Oe, [R], Ox, Ks0, Autres, P) ), P3),
    append([A, P1, P2, P3], Pbs).
pb_hyps(Pr, Oe, Rs, Ox, Ks0, Autres0, P) :-
    hyps_de(Pr, Hs), sort(Autres0, Autres),
    partition(relationnelle_hyp, Hs, Rel, Reste),
    (   Rel = [hyp(designation, designation_relationnelle_supposee(Oe1, R1, Ox1, Ks1))]
    ->  (   Oe1 == Oe, Ox1 == Ox, memberchk(R1, Rs), is_list(Ks1), Ks0 = [K0|_], memberchk(K0, Ks1), Reste == Autres
        ->  fail
        ;   P = hypotheses(attendues(tete(Oe), r(Rs), nom(Ox), cles(Ks0), autres(Autres)), obtenues(Hs)) )
    ;   P = pas_exactement_une_hypothese_relationnelle(Hs) ).

% attendu : la branche ne désigne pas : statut parmi Statuts (moteur et oracle), aucune preuve portant l'hypothèse
absent(KG, G, N, LQ, Statuts, Pbs) :-
    (   \+ constructeur_connu -> Pbs = [constructeur_relationnelle_inconnu_de_requetes]
    ;   avec_exceptions(absent_(KG, G, N, LQ, Statuts, Pbs), Pbs) ).
absent_(KG, G, N, LQ, Statuts, Pbs) :-
    k_dr(KG, K), q_dr(N, LQ, Q), evaluer(K, G, Q, LQ, Ev), Ev = ev(S, _, _, _, Ps, _),
    accord(Ev, A),
    findall(P, ( \+ memberchk(S, Statuts), P = statut(attendu(Statuts), obtenu(S)) ), P1),
    findall(P, ( member(Pr, Ps), hyps_de(Pr, Hs), member(H, Hs), relationnelle_hyp(H), P = preuve_par_la_branche(Hs) ), P2),
    append([A, P1, P2], Pbs).
absent(KG, G, N, LQ, Pbs) :- absent(KG, G, N, LQ, [inconnue], Pbs).

% les deux K : les « Autres » hypothèses attendues en ouvert sont la désignation supposée du possesseur (règle existante, c2)
autres(ouvert, Ox, XNom, [hyp(designation, designation_supposee(Ox, Cle, Xs))], N, LQ) :- notation(N, LQ, _, Xs, _), Cle = XNom.
autres(clos, _, _, [], _, _).

% positif sous les deux K : tête e1, nom du possesseur n2, clé du possesseur XCle
positif(L, Faits, N, LQ, XCle, Pbs) :-
    graphe_sur(L, Faits, G),
    findall(KG-P, ( member(KG, [ouvert, clos]), pb_positif(KG, G, N, LQ, XCle, Ps), member(P, Ps) ), Pbs).
pb_positif(KG, G, N, LQ, XCle, Ps) :- autres(KG, n2, XCle, A, N, LQ), designe(KG, G, N, LQ, e1, n2, A, Ps).

negatif(L, Faits, N, LQ, Pbs) :-
    graphe_sur(L, Faits, G),
    findall(KG-P, ( member(KG, [ouvert, clos]), absent(KG, G, N, LQ, Ps), member(P, Ps) ), Pbs).

graphe_sur(L, Faits, G) :- graphe(L, Faits, G), !.

% une paire : le jumeau positif (e1, n2) et le contre-modèle, sous les deux K ; le négatif n'est jamais jugé seul
paire(Nom, pos(Lp, Fp, Np, Qp, Cp), neg(Ln, Fn, Nn, Qn)) :-
    positif(Lp, Fp, Np, Qp, Cp, P1), negatif(Ln, Fn, Nn, Qn, P2),
    findall(jumeau(X), member(X, P1), A), findall(contre_modele(X), member(X, P2), B), append(A, B, Pbs),
    conclure(Nom, Pbs).
conclure(Nom, Pbs) :- signaler(Nom, Pbs), assertion(Pbs == []).

% le jumeau positif usuel : « the sons of Noah »
jumeau_noah(pos(en, F, noah_sons, en, 'NOAH')) :- base_noah(pl_def, F).

% =================================================================================================================
% Couche 1a : la garantie (D-R1, D-R2), les statuts (D-R3), la compatibilité (D-R4)
% =================================================================================================================

:- begin_tests(dr_noyau_garantie).

% c1, c2 : jamais certifié ; sous K clos, etablie_sous_hypotheses avec la seule hypothèse relationnelle
test(c1_c2_sous_hypothese_dans_les_deux_k) :-
    base_noah(pl_def, F), positif(en, F, noah_sons, en, 'NOAH', Pbs), conclure(c1_c2, Pbs).

test(c1_jumeau_fr_sous_hypothese) :-
    base_fr(fr_pl_def, F), positif(fr, F, noah_sons, fr, 'NOÉ', Pbs), conclure(c1_fr, Pbs).

% contre-épreuve de la garantie : le nom de la tête certifie sous K clos (règle existante) ; la branche ne l'affaiblit pas
test(le_nom_seul_certifie_toujours_sous_k_clos) :-
    graphe(en, [entite(e1, son, p_1), nom(n1, e1, 'Noah\'s sons', p_5)], G), k_dr(clos, K),
    q_nom(noah_sons, en, QA), q_dr(noah_sons, en, QB),
    once(avec_exceptions(( evaluer(K, G, QA, en, ev(SA, _, _, _, _, _)), evaluer(K, G, QB, en, Ev), Ev = ev(SB, _, _, _, _, _),
                      accord(Ev, Ac),
                      findall(P, ( SA \== etablie, P = controle_a_seule(SA) ), P1),
                      findall(P, ( SB \== etablie, P = certification_perdue(SB) ), P2),
                      append([Ac, P1, P2], Pbs) ), Pbs)),
    conclure(certification_conservee, Pbs).

:- end_tests(dr_noyau_garantie).

:- begin_tests(dr_noyau_statuts).

% c3 : « not Noah's sons » : la réfutation de la seule branche A devient inconnue sous K clos (D-R3, déclaré)
test(c3_refutation_de_a_devient_inconnue) :-
    graphe(en, [entite(e1, son, p_1), nom(n1, e1, 'Noah\'s sons', p_5), neg(n1)], G), k_dr(clos, K),
    q_nom(noah_sons, en, QA), avec_exceptions(( evaluer(K, G, QA, en, ev(SA, _, _, _, _, _)),
        findall(P, ( SA \== ecartee, P = controle_a_seule(SA) ), P0) ), P0),
    absent(clos, G, noah_sons, en, P1),
    base_noah(pl_def, F), positif(en, F, noah_sons, en, 'NOAH', P2),
    append([P0, P1, P2], Pbs), conclure(c3, Pbs).

% c6 : le nom de Noé affirmé et nié : A seule est inconnue ; avec la branche, non_certifiee ou contradictoire, jamais établie
test(c6_contradiction_sur_le_possesseur) :-
    base_noah(pl_def, F), append(F, [nom(n5, e2, 'Noah', p_9), neg(n5)], Fc), graphe(en, Fc, G),
    absent(clos, G, noah_sons, en, [non_certifiee, contradictoire], P1),
    positif(en, F, noah_sons, en, 'NOAH', P2), append(P1, P2, Pbs), conclure(c6, Pbs).

% N6 : sur « Noah's sons » nommé ET relationnel, le statut n'est pas affaibli par rapport au nom seul
test(n6_les_deux_chemins) :-
    base_noah(pl_def, F), append(F, [nom(n1, e1, 'Noah\'s sons', p_5)], Fd), graphe(en, Fd, G),
    avec_exceptions(( findall(KG-SA-SB, ( member(KG, [ouvert, clos]), k_dr(KG, K), q_nom(noah_sons, en, QA), q_dr(noah_sons, en, QB),
            evaluer(K, G, QA, en, ev(SA, _, _, _, _, _)), evaluer(K, G, QB, en, Ev), Ev = ev(SB, _, _, _, _, _), accord(Ev, []) ), T),
        findall(x(KG, SA, SB), ( member(KG-SA-SB, T), SA \== SB ), Pbs0),
        ( length(T, 2) -> Pbs = Pbs0 ; Pbs = [desaccord_oracle_ou_preuve_refusee|Pbs0] ) ), Pbs),
    conclure(n6, Pbs).

:- end_tests(dr_noyau_statuts).

pb_c8(K, G, P) :-
    q_nom(noah_sons, en, QA), q_dr(noah_sons, en, QB),
    appeler_optimise(K, G, QA, en, resultat(_, ElsA, _)), preuves_de(ElsA, PsA),
    (   PsA == [] -> P = controle_aucune_preuve_de_a
    ;   member(Pr, PsA), verifier_preuve(K, G, QA, en, Pr, V), V \== accepte, P = preuve_ancienne_refusee(V)
    ;   appeler_optimise(K, G, QB, en, resultat(_, ElsB, _)), preuves_de(ElsB, PsB),
        member(preuve(_, _, _, SA, _, HsA), PsA), restreindre(SA, SAp),
        \+ ( member(preuve(_, _, _, SB, _, HsB), PsB), restreindre(SB, SAp), HsB == HsA ),
        P = pas_de_preuve_equivalente(SAp, HsA) ).
restreindre(S, R) :- include([v(p)-_]>>true, S, R).

:- begin_tests(dr_noyau_compatibilite).

% c8 : une preuve par le nom (ancienne requête) reste acceptée contre l'ancienne requête ; la requête avec la branche a une
% preuve de même σ restreinte à p et de mêmes hypothèses (D-R4, monotonie)
test(c8_preuve_ancienne_et_monotonie) :-
    graphe(en, [entite(e1, son, p_1), nom(n1, e1, 'Noah\'s sons', p_5)], G),
    (   constructeur_connu ->
        avec_exceptions(findall(P, ( member(KG, [ouvert, clos]), k_dr(KG, K), pb_c8(K, G, P) ), Pbs), Pbs)
    ;   Pbs = [constructeur_relationnelle_inconnu_de_requetes] ),
    conclure(c8, Pbs).
:- end_tests(dr_noyau_compatibilite).

% =================================================================================================================
% Couche 1a : la relation (P-2, D-R6)
% =================================================================================================================

:- begin_tests(dr_noyau_relation).

% chaque marque de P-2 désigne ; en anglais et en français (positifs)
test(marques_en) :-
    findall(M-P, ( member(M, ['\'s', '\'', of]), base_de(son, 'Noah', M, pl_def, F), positif(en, F, noah_sons, en, 'NOAH', P0), member(P, P0) ), Pbs),
    conclure(marques_en, Pbs).
test(marques_fr) :-
    findall(M-P, ( member(M, [de, 'd\'', du, des]), base_de(fils, 'Noé', M, fr_pl_def, F), positif(fr, F, noah_sons, fr, 'NOÉ', P0), member(P, P0) ), Pbs),
    conclure(marques_fr, Pbs).

% une autre préposition ne désigne pas (limite : elle ne doit pas être lue comme un génitif)
test(autre_preposition_ne_designe_pas) :-
    jumeau_noah(J),
    forall(member(M, [with, for, by, to, near, behind, in]),
           ( base_de(son, 'Noah', M, pl_def, F), paire(autre_prep(M), J, neg(en, F, noah_sons, en)) )).

% c10 : texte français, requête anglaise : la branche est inerte (limite déclarée de P-2) ; jumeau dans la même langue
test(c10_entre_langues_inerte) :-
    base_fr(fr_pl_def, F),
    paire(c10, pos(fr, F, noah_sons, fr, 'NOÉ'), neg(fr, F, noah_sons, en)).

% § 9, A : K inventorie un sens de la marque sans exhaustivité : la branche désigne encore, avec l'hypothèse sens_inventorie
test(marque_inventoriee_sans_exhaustivite) :-
    base_noah(pl_def, F), graphe(en, F, G), k_dr(inventaire, K), q_dr(noah_sons, en, Q),
    (   constructeur_connu
    ->  avec_exceptions(( evaluer(K, G, Q, en, Ev), Ev = ev(S, _, _, _, Ps, _), accord(Ev, A),
            findall(P, ( S \== etablie_sous_hypotheses, P = statut(S) ), P1),
            findall(P, ( Ps == [], P = aucune_preuve ), P2),
            findall(P, ( member(Pr, Ps), hyps_de(Pr, Hs),
                         \+ ( member(H, Hs), relationnelle_hyp(H) ), P = sans_hypothese_relationnelle(Hs) ), P3),
            findall(P, ( member(Pr, Ps), hyps_de(Pr, Hs), \+ member(hyp(_, sens_inventorie(r1, _)), Hs),
                         P = sans_sens_inventorie(Hs) ), P4),
            append([A, P1, P2, P3, P4], Pbs) ), Pbs)
    ;   Pbs = [constructeur_relationnelle_inconnu_de_requetes] ),
    conclure(marque_inventoriee, Pbs).

% même synset : un synonyme désigne (D-R6)
test(meme_synset_designe) :-
    base_de(boy, 'Noah', of, pl_def, F), positif(en, F, noah_sons, en, 'NOAH', Pbs), conclure(synonyme, Pbs).

% autre relation : orphelins de Pandarée et amis de Noé ne désignent pas (P3, D-R6), sans appui négatif
test(autre_relation_orphelins_de_pandaree) :-
    base_de(daughter, 'Pandareus', of, pl_def, Fp), base_de(orphan, 'Pandareus', of, pl_def, Fn),
    paire(orphelins, pos(en, Fp, pandareus, en, 'PANDAREUS'), neg(en, Fn, pandareus, en)).
test(autre_relation_amis_de_noe) :-
    jumeau_noah(J), base_de(friend, 'Noah', of, pl_def, F), paire(amis, J, neg(en, F, noah_sons, en)).

% c7 : un hyponyme n'est pas la même relation (D-R6)
test(c7_belle_mere_n_est_pas_mere) :-
    base_de(mother, 'Dion', of, sg_def, Fp), base_de('mother-in-law', 'Dion', of, sg_def, Fn),
    paire(belle_mere, pos(en, Fp, dion_mother, en, 'DION'), neg(en, Fn, dion_mother, en)).
test(filleul_n_est_pas_enfant) :-
    base_de(child, 'Job', of, sg_def, Fp), base_de(godson, 'Job', of, sg_def, Fn),
    paire(filleul, pos(en, Fp, job_child, en, 'JOB'), neg(en, Fn, job_child, en)).
test(beau_frere_n_est_pas_frere) :-
    base_de(brother, 'Job', of, sg_def, Fp), base_de(stepbrother, 'Job', of, sg_def, Fn),
    paire(beau_frere, pos(en, Fp, job_brother, en, 'JOB'), neg(en, Fn, job_brother, en)).
% « the brothers of Job » face à JOB'S FRIENDS : un sens de brother est un hyponyme de friend, pas le même synset
test(freres_n_est_pas_amis) :-
    base_de(friend, 'Job', of, pl_def, Fp), base_de(brother, 'Job', of, pl_def, Fn),
    paire(freres_amis, pos(en, Fp, job_friends, en, 'JOB'), neg(en, Fn, job_friends, en)).

% D-R6 : les modifieurs non subsectifs annulent la branche ; un adjectif subsectif n'intervient pas
test(modifieurs_non_subsectifs_en) :-
    base_de(son, 'Filippo', of, sg_def, F0), append(F0, [propriete(q1, e1, young, p_6)], Fp),
    forall(member(Adj, [adoptive, spiritual, putative, alleged, former, false]),
           ( append(F0, [propriete(q1, e1, Adj, p_6)], Fn),
             paire(modifieur(Adj), pos(en, Fp, filippo_son, en, 'FILIPPO'), neg(en, Fn, filippo_son, en)) )).
test(modifieurs_non_subsectifs_fr) :-
    base_fr(fr_pl_def, F0), append(F0, [propriete(q1, e1, jeune, p_6)], Fp),
    forall(member(Adj, [adoptif, spirituel, putatif, 'prétendu', ancien, faux]),
           ( append(F0, [propriete(q1, e1, Adj, p_6)], Fn),
             paire(modifieur(Adj), pos(fr, Fp, noah_sons, fr, 'NOÉ'), neg(fr, Fn, noah_sons, fr)) )).

:- end_tests(dr_noyau_relation).

% =================================================================================================================
% Couche 1a : le nombre et la définitude (D-R5, P-5), le relatum, la portée (D-R8, P-6)
% =================================================================================================================

:- begin_tests(dr_noyau_nombre).

test(pluriel_defini_par_determinant_et_par_genitif) :-
    findall(P, ( member(Pr, [pl_def, pl_gen]), base_noah(Pr, F), positif(en, F, noah_sons, en, 'NOAH', P0), member(P, P0) ), Pbs),
    conclure(pl_defini, Pbs).

% Q-1 : la définitude décide, pas le numéral. « Noah's three sons » désigne le groupe
test(noahs_three_sons_designe) :-
    base_noah(pl_num, F), positif(en, F, noah_sons, en, 'NOAH', Pbs), conclure(trois_fils, Pbs).
% cas limite de Q-1 : le cardinal, même faux, reste une préférence, jamais une exclusion
test(le_cardinal_n_exclut_pas) :-
    findall(N-P, ( member(N, [1, 2, 5, 40]), base_noah(pl_gen, F0),
                   append(F0, [quantification(e1, numeral), nombre(e1, N)], F),
                   positif(en, F, noah_sons, en, 'NOAH', P0), member(P, P0) ), Pbs),
    conclure(cardinal, Pbs).
test(les_cinq_martyrs_du_maroc_au_noyau) :-
    base_de(martyr, 'Maroc', du, fr_pl_def, F0), append(F0, [quantification(e1, numeral), nombre(e1, 5)], F),
    positif(fr, F, martyrs, fr, 'MAROC', Pbs), conclure(cinq_martyrs, Pbs).
% négatif de Q-1 : le partitif dénote une partie, il ne désigne pas, même défini
test(partitif_ne_designe_pas) :-
    jumeau_noah(J),
    forall(member(Pr, [pl_def, pl_gen]),
           ( base_noah(Pr, F0), append(F0, [quantification(e1, partitif)], F),
             paire(partitif(Pr), J, neg(en, F, noah_sons, en)) )),
    base_noah(sg_def, Fs), append(Fs, [quantification(e1, partitif)], Fsn),
    paire(partitif_singulier, pos(en, Fs, noah_son, en, 'NOAH'), neg(en, Fsn, noah_son, en)).
% négatif : « three sons of Noah », numéral sans détermination : la définitude manque
test(numeral_sans_determination_ne_designe_pas) :-
    jumeau_noah(J), base_noah(pl_nu, F0), append(F0, [quantification(e1, numeral), nombre(e1, 3)], F),
    paire(three_sons_of_noah, J, neg(en, F, noah_sons, en)).

% au singulier, pas de désignation d'une notation au pluriel (D-R5)
test(singulier_ne_designe_pas_le_groupe) :-
    jumeau_noah(J), base_noah(sg_def, F), paire(singulier, J, neg(en, F, noah_sons, en)).
% c4 littéral : « Ham, son of Noah » : apposition, singulier sans déterminant
test(c4_litteral_ham_fils_de_noe) :-
    jumeau_noah(J), base_noah(sg_nu, F0), append(F0, [entite(e3, homme, p_6), nom(n3, e3, 'Ham', p_7), coref(e1, e3)], F),
    paire(ham, J, neg(en, F, noah_sons, en)).
test(pluriel_nu_ne_designe_pas) :-          % « sons of Noah » : ni déterminant défini, ni génitif (P-5)
    jumeau_noah(J), base_noah(pl_nu, F), paire(pluriel_nu, J, neg(en, F, noah_sons, en)).
test(nombre_inconnu_ne_designe_pas) :-      % « fils » invariable sans déterminant (P-5)
    base_fr(fr_pl_def, Fp), base_fr(fr_sans_det, Fn),
    paire(fils_sans_det, pos(fr, Fp, noah_sons, fr, 'NOÉ'), neg(fr, Fn, noah_sons, fr)).
test(sans_aucune_marque_le_nombre_est_inconnu) :-
    jumeau_noah(J),
    paire(sans_marque, J, neg(en, [entite(e1, son, p_1), entite(e2, homme, p_2), nom(n2, e2, 'Noah', p_3), relation(r1, e1, of, e2, p_4)],
                              noah_sons, en)).
test(francais_singulier_ne_designe_pas_le_groupe) :-
    base_fr(fr_pl_def, Fp), base_fr(fr_sg_def, Fn),
    paire(fr_sg, pos(fr, Fp, noah_sons, fr, 'NOÉ'), neg(fr, Fn, noah_sons, fr)).

% notation au singulier : tête au singulier avec déterminant défini ou génitif ; le pluriel ne la désigne pas
test(notation_singuliere_tete_singuliere) :-
    findall(P, ( member(Pr, [sg_def, sg_gen]), base_noah(Pr, F), positif(en, F, noah_son, en, 'NOAH', P0), member(P, P0) ), Pbs),
    conclure(sg_notation, Pbs).
test(notation_singuliere_pas_le_pluriel_ni_le_nu) :-
    base_noah(sg_def, Fp),
    forall(member(Pr, [pl_def, sg_nu]),
           ( base_noah(Pr, Fn), paire(sg_notation_neg(Pr), pos(en, Fp, noah_son, en, 'NOAH'), neg(en, Fn, noah_son, en)) )).

:- end_tests(dr_noyau_nombre).

:- begin_tests(dr_noyau_portee_presence).

% c9 : « the wife of Noah's sons » : « sons » est le complément de « wife », il n'est pas la figure codée (P-6)
test(c9_tete_complement_d_un_autre_nom) :-
    jumeau_noah(J), base_noah(pl_gen, F0), append(F0, [entite(e5, wife, p_10), tete_personne(e5), relation(r3, e5, of, e1, p_11)], F),
    paire(c9_pluriel, J, neg(en, F, noah_sons, en)).
test(c9_litteral_epouse_du_fils) :-          % « the wife of Noah's son » face à une notation NOAH'S SON
    base_noah(sg_gen, Fp), append(Fp, [entite(e5, wife, p_10), tete_personne(e5), relation(r3, e5, of, e1, p_11)], Fn),
    paire(c9_singulier, pos(en, Fp, noah_son, en, 'NOAH'), neg(en, Fn, noah_son, en)).

% § 9 : une œuvre, un objet ou un lieu (« a painting of the daughters of Orion ») n'écarte pas : le gouverneur sans
% tete_personne laisse la désignation
test(gouverneur_qui_n_est_pas_une_personne_designe) :-
    base_noah(pl_def, F0), append(F0, [entite(e5, painting, p_10), relation(r3, e5, of, e1, p_11)], F),
    positif(en, F, noah_sons, en, 'NOAH', Pbs), conclure(tableau_des_fils, Pbs).
% § 9, B et I : l'exclusion vaut quelles que soient la polarité et la modalité de la relation, et la présence du gouverneur
test(gouverneur_personne_quels_que_soient_les_qualificatifs) :-
    base_noah(pl_def, Fp),
    append(Fp, [entite(e5, wife, p_10), tete_personne(e5), relation(r3, e5, of, e1, p_11)], F0),
    J = pos(en, Fp, noah_sons, en, 'NOAH'),
    forall(member(Qs, [[neg(r3)], [mod(r3, possible)], [neg(e5)], [mod(e5, possible)],
                       [por(e5, autre_oeuvre), por(r3, autre_oeuvre)], [por(e5, source)]]),
           ( append(F0, Qs, F), paire(gouverneur(Qs), J, neg(en, F, noah_sons, en)) )).
% § 10 : la tête gouvernante se lit sur ses coréférents (contre-exemple du tour 2 de l'oracle) ; jumeau : sans personne
test(gouverneur_personne_par_un_coreferent) :-
    base_noah(pl_def, F0),
    append(F0, [entite(e5, thing, p_10), entite(e6, wife, p_12), coref(e5, e6), relation(r3, e5, of, e1, p_11)], Fp),
    append(Fp, [tete_personne(e6)], Fn),
    paire(coreferent_gouverneur, pos(en, Fp, noah_sons, en, 'NOAH'), neg(en, Fn, noah_sons, en)).
% la tête e est la classe : être le complément par un de ses coréférents écarte aussi
test(complement_par_un_coreferent_de_la_tete) :-
    jumeau_noah(J), base_noah(pl_def, F0),
    append(F0, [entite(e7, man, p_9), coref(e1, e7), entite(e5, wife, p_10), tete_personne(e5), relation(r3, e5, of, e7, p_11)], F),
    paire(coreferent_complement, J, neg(en, F, noah_sons, en)).

% « the sons of Noah's ark » : la relation va à l'arche, pas à Noé
test(fils_de_l_arche_de_noe) :-
    jumeau_noah(J),
    paire(arche, J, neg(en, [entite(e1, son, p_1), entite(e3, ark, p_5), relation(r1, e1, of, e3, p_4), entite(e2, homme, p_2),
                             nom(n2, e2, 'Noah', p_3), relation(r2, e3, '\'s', e2, p_6), tete(e1, pl_def)], noah_sons, en)).

% la tête e doit être un porteur présent (figurée) (D-R8, P-6)
test(tete_non_figuree) :-
    jumeau_noah(J), base_noah(pl_def, F0),
    forall(member(Q, [por(e1, autre_oeuvre), por(e1, source), por(e1, histoire), por(e1, non_ancre)]),
           ( append(F0, [Q], F), paire(tete_non_figuree(Q), J, neg(en, F, noah_sons, en)) )).
% tête dite par un autre que l'auteur : porteur non admis (D25) ; au plus non_certifiee, jamais établie ni par la branche
test(tete_seulement_citee) :-
    base_noah(pl_def, F0), append(F0, [enon(e1, cite(x))], F), graphe(en, F, G),
    findall(KG-P, ( member(KG, [ouvert, clos]), absent(KG, G, noah_sons, en, [inconnue, non_certifiee], Ps), member(P, Ps) ), P1),
    positif(en, F0, noah_sons, en, 'NOAH', P2), append(P1, P2, Pbs), conclure(tete_citee, Pbs).

% le complément d'un événement n'en relève pas : « the sons of Noah building the ark » désigne (P1, § 2)
test(evenement_sur_la_tete) :-
    base_noah(pl_def, F0),
    append(F0, [evenement(v1, build, p_7), role(v1, agent, e1), entite(e3, ark, p_8), role(v1, patient, e3)], F),
    positif(en, F, noah_sons, en, 'NOAH', Pbs), conclure(batir_arche, Pbs).
% « of Noah » attaché à un autre nom que la tête : rien
test(of_noah_attache_a_l_arche) :-
    jumeau_noah(J),
    paire(of_sur_arche, J, neg(en, [entite(e1, son, p_1), entite(e2, homme, p_2), nom(n2, e2, 'Noah', p_3), entite(e3, ark, p_8),
                                    evenement(v1, build, p_7), role(v1, agent, e1), role(v1, patient, e3),
                                    relation(r1, e3, of, e2, p_4), tete(e1, pl_def)], noah_sons, en)).

:- end_tests(dr_noyau_portee_presence).

% =================================================================================================================
% Couche 1a : négation, modalité, alternative, mention (règles existantes, atome par atome, D-R1)
% =================================================================================================================

:- begin_tests(dr_noyau_polarite).

qualif_negatif(neg(e1)).        % « no sons of Noah » : la tête niée
qualif_negatif(neg(r1)).        % « the sons, not of Noah » : la relation niée
qualif_negatif(neg(n2)).        % « sons, not of a man called Noah » : le nom du possesseur nié
qualif_negatif(mod(e1, possible)).      % « perhaps the sons of Noah »
qualif_negatif(mod(r1, possible)).
qualif_negatif(mod(n2, possible)).      % « the sons of a patriarch, perhaps Noah »
qualif_negatif(mod(e1, probable)).

test(negation_et_modalite) :-
    jumeau_noah(J), base_noah(pl_def, F0),
    forall(qualif_negatif(Q), ( append(F0, [Q], F), paire(qualif(Q), J, neg(en, F, noah_sons, en)) )).

% « Noah without his sons » : la tête niée, sans relation : toujours aucune désignation, et aucun appui négatif
test(sans_ses_fils) :-
    jumeau_noah(J),
    paire(sans, J, neg(en, [entite(e1, son, p_1), neg(e1), entite(e2, homme, p_2), nom(n2, e2, 'Noah', p_3), tete(e1, pl_def)],
                       noah_sons, en)).

% « the sons of Noah or of Lot » : les deux relations en alternative ; ni Noé, ni Lot
test(alternative) :-
    jumeau_noah(J), base_noah(pl_def, F0),
    append(F0, [entite(e4, homme, p_6), nom(n4, e4, 'Lot', p_7), relation(r2, e1, of, e4, p_8), alternative(g1, [r1, r2])], F),
    paire(alternative_noah, J, neg(en, F, noah_sons, en)),
    paire(alternative_lot, J, neg(en, F, lot_sons, en)).

% mention (« a book about the sons of Noah ») : la tête et la relation viennent d'une source, rien n'est figuré
test(mention_dans_une_source) :-
    jumeau_noah(J), base_noah(pl_def, F0),
    append(F0, [por(e1, source), por(e2, source), por(n2, source), por(r1, source)], F),
    paire(mention, J, neg(en, F, noah_sons, en)).
% figuration : « a portrait of Noah's sons » dans une autre œuvre
test(figure_dans_une_autre_oeuvre) :-
    jumeau_noah(J), base_noah(pl_gen, F0),
    append(F0, [por(e1, autre_oeuvre), por(e2, autre_oeuvre), por(n2, autre_oeuvre), por(r1, autre_oeuvre)], F),
    paire(autre_oeuvre, J, neg(en, F, noah_sons, en)).

:- end_tests(dr_noyau_polarite).

% =================================================================================================================
% Couche 1a : coordination (P-7), noms portés par p (D-R2), nom plus long (I-P6)
% =================================================================================================================

:- begin_tests(dr_noyau_coordination_noms).

% c5 : « the sons of Noah and of Lot » : une entité, deux relata : ni NOAH'S SONS ni LOT'S SONS (P-7)
test(c5_de_noe_et_de_lot) :-
    jumeau_noah(J), base_noah(pl_def, F0),
    append(F0, [entite(e4, homme, p_6), nom(n4, e4, 'Lot', p_7), relation(r2, e1, of, e4, p_8)], F),
    paire(c5_noah, J, neg(en, F, noah_sons, en)),
    paire(c5_lot, J, neg(en, F, lot_sons, en)).

% § 9, G : deux relata par une marque de P-2 valent une coordination, quelle que soit la polarité : « of Noah, not of Lot »
test(deux_relata_dont_un_nie) :-
    jumeau_noah(J), base_noah(pl_def, F0),
    append(F0, [entite(e4, homme, p_6), nom(n4, e4, 'Lot', p_7), relation(r2, e1, of, e4, p_8), neg(r2)], F),
    paire(of_noah_not_of_lot, J, neg(en, F, noah_sons, en)).
% cas limite : deux relations vers la même classe (coréférents) ne sont pas une coordination
test(deux_relations_vers_la_meme_classe) :-
    base_noah(pl_def, F0),
    append(F0, [entite(e4, man, p_6), coref(e2, e4), relation(r2, e1, of, e4, p_8)], F),
    positif(en, F, noah_sons, en, 'NOAH', Pbs), conclure(meme_classe, Pbs).

% § 9, C : le contrôle des noms portés par p lit la forme sans titre (« King Ham » porté par la tête)
test(c4_nom_porte_titre) :-
    base_noah(pl_def, F0),
    append(F0, [entite(e3, homme, p_6), nom(n3, e3, 'King Ham', p_7), coref(e1, e3)], F1),
    append(F1, [nom_sans_titre(n3, 'Ham')], Fn),
    jumeau_noah(J), paire(nom_porte_titre, J, neg(en, Fn, noah_sons, en)).

% « the sons of Noah and the daughters of Lot » : aucun croisement
test(aucun_croisement) :-
    F = [entite(e1, son, p_1), entite(e2, homme, p_2), nom(n2, e2, 'Noah', p_3), relation(r1, e1, of, e2, p_4), tete(e1, pl_def),
         entite(e3, daughter, p_5), entite(e4, homme, p_6), nom(n4, e4, 'Lot', p_7), relation(r2, e3, of, e4, p_8), tete(e3, pl_def)],
    base_noah(pl_def, Fn), J = pos(en, Fn, noah_sons, en, 'NOAH'),
    paire(noah_daughters, J, neg(en, F, noah_daughters, en)),
    paire(lot_sons, J, neg(en, F, lot_sons, en)),
    graphe(en, F, G),
    absent_ou_designe(G, Pbs), conclure(croisement_positifs, Pbs).
absent_ou_designe(G, Pbs) :-
    designe(clos, G, noah_sons, en, e1, n2, [], P1), designe(clos, G, lot_daughters, en, e3, n4, [], P2), append(P1, P2, Pbs).

% c4 (D-R2) : la tête porte elle-même un nom dont les candidats sont certainement distincts de ceux de la notation
test(c4_nom_porte_distinct) :-
    base_noah(pl_def, F0),
    append(F0, [entite(e3, homme, p_6), nom(n3, e3, 'Ham', p_7), coref(e1, e3)], F),
    jumeau_noah(J), paire(nom_distinct, J, neg(en, F, noah_sons, en)).
% sans distinction documentée (le nom porté n'est pas connu), la branche vaut
test(nom_porte_non_distinct) :-
    base_noah(pl_def, F0),
    append(F0, [entite(e3, homme, p_6), nom(n3, e3, 'Shemite', p_7), coref(e1, e3)], F),
    graphe(en, F, G), designe(clos, G, noah_sons, en, e1, n2, [], Pbs), conclure(nom_non_distinct, Pbs).

% « the sons of Noah Webster » : le nom du possesseur est plus long (I-P6)
test(nom_plus_long) :-
    jumeau_noah(J), base_de(son, 'Noah Webster', of, pl_def, F),
    paire(webster, J, neg(en, F, noah_sons, en)).

% le possesseur sans nom : « the sons of the patriarch » ne désigne pas
test(possesseur_non_nomme) :-
    jumeau_noah(J),
    paire(sans_nom, J, neg(en, [entite(e1, son, p_1), entite(e2, patriarch, p_2), relation(r1, e1, of, e2, p_4), tete(e1, pl_def)],
                          noah_sons, en)).

:- end_tests(dr_noyau_coordination_noms).

% =================================================================================================================
% Couche 1a : les faits du § 8 (Q-4) consommés par la branche (modifieur, coordination, titre, nom incomplet)
% =================================================================================================================

:- begin_tests(dr_noyau_traits).

test(modifieur_non_subsectif_annule_la_branche) :-
    base_de(son, 'Filippo', of, sg_def, Fp), append(Fp, [modifieur_non_subsectif(e1)], Fn),
    paire(trait_modifieur, pos(en, Fp, filippo_son, en, 'FILIPPO'), neg(en, Fn, filippo_son, en)).

% « the sons of Noah and (of) Lot » tel que le lecteur l'écrit : le relatum porte coordonne/1 ; ni l'un ni l'autre
test(relatum_coordonne) :-
    jumeau_noah(J), base_noah(pl_def, F0),
    append(F0, [coordonne(e2)], F1), paire(coordonne_un_lien, J, neg(en, F1, noah_sons, en)),
    append(F0, [coordonne(e2), entite(e4, homme, p_6), nom(n4, e4, 'Lot', p_7), relation(r2, e1, of, e4, p_8), coordonne(e4)], F2),
    paire(coordonne_noah, J, neg(en, F2, noah_sons, en)),
    paire(coordonne_lot, J, neg(en, F2, lot_sons, en)).

% § 9, E : la classe fermée des modifieurs se lit aussi sur les coréférents de la tête ; un adjectif subsectif, non
test(modifieur_sur_un_coreferent) :-
    base_de(son, 'Filippo', of, sg_def, F0), append(F0, [entite(e9, man, p_8), coref(e1, e9)], F1),
    append(F1, [propriete(q9, e9, young, p_6)], Fp),
    forall(member(Q, [propriete(q9, e9, adoptive, p_6), modifieur_non_subsectif(e9)]),
           ( append(F1, [Q], Fn),
             paire(modifieur_coreferent(Q), pos(en, Fp, filippo_son, en, 'FILIPPO'), neg(en, Fn, filippo_son, en)) )).

% le titre : le nom sans titre désigne ; sans ce fait, « Prophet Noah » n'est pas « Noah » (I-P6, D-R7)
test(nom_sans_titre) :-
    Base = [entite(e1, son, p_1), entite(e2, homme, p_2), nom(n2, e2, 'Prophet Noah', p_3), relation(r1, e1, of, e2, p_4),
            tete(e1, pl_def)],
    append(Base, [nom_sans_titre(n2, 'Noah')], Fp),
    paire(titre, pos(en, Fp, noah_sons, en, 'NOAH'), neg(en, Base, noah_sons, en)).

% le nom qui continue ne désigne pas, même si sa forme est la clé (I-P6)
test(nom_incomplet_annule_la_branche) :-
    jumeau_noah(J), base_noah(pl_def, F0), append(F0, [nom_incomplet(n2)], F),
    paire(incomplet, J, neg(en, F, noah_sons, en)).

:- end_tests(dr_noyau_traits).

% =================================================================================================================
% Couche 1a : le vérificateur (V5, D-R1, revue ciblée) : preuves forgées à partir d'une preuve acceptée
% =================================================================================================================

:- begin_tests(dr_noyau_verificateur).

preuve_c1(K, G, Q, Pr) :-
    base_noah(pl_def, F), graphe(en, F, G), k_dr(clos, K), q_dr(noah_sons, en, Q), constructeur_connu,
    satisfaction:oublier_tables,
    appeler_optimise(K, G, Q, en, resultat(_, Els, _)), preuves_de(Els, [Pr|_]).

% chaque altération de l'ensemble d'hypothèses est refusée
forge(retrait, preuve(I, V, R, S, J, Hs), preuve(I, V, R, S, J, Hs1)) :- exclude(relationnelle_hyp, Hs, Hs1).
forge(doublon_autre_tete, preuve(I, V, R, S, J, Hs), preuve(I, V, R, S, J, Hs1)) :-
    sort([hyp(designation, designation_relationnelle_supposee(e2, son, n2, ['NOAH\'S SONS', 'SONS OF NOAH']))|Hs], Hs1).
forge(tete, P0, P) :- alterer(1, e2, P0, P).
forge(relation, P0, P) :- alterer(2, wife, P0, P).
forge(assertion_de_nom, P0, P) :- alterer(3, n99, P0, P).
forge(cles, P0, P) :- alterer(4, ['LOT\'S SONS'], P0, P).
forge(nature, preuve(I, V, R, S, J, Hs), preuve(I, V, R, S, J, Hs2)) :-
    selectchk(hyp(_, designation_relationnelle_supposee(A, B, C, D)), Hs, Hs1),
    sort([hyp(identite, designation_relationnelle_supposee(A, B, C, D))|Hs1], Hs2).
forge(remplacee_par_designation_supposee, preuve(I, V, R, S, J, Hs), preuve(I, V, R, S, J, Hs2)) :-
    selectchk(hyp(_, designation_relationnelle_supposee(_, _, _, _)), Hs, Hs1),
    sort([hyp(designation, designation_supposee(n2, 'NOAH', ['NOAH']))|Hs1], Hs2).
alterer(N, Val, preuve(I, V, R, S, J, Hs), preuve(I, V, R, S, J, Hs2)) :-
    selectchk(hyp(Nat, C), Hs, Hs1), C = designation_relationnelle_supposee(_, _, _, _),
    C =.. [F|As], nth1(N, As, _, Reste), nth1(N, As2, Val, Reste), C2 =.. [F|As2], !,
    sort([hyp(Nat, C2)|Hs1], Hs2).

test(hypotheses_forgees_refusees) :-
    (   catch(preuve_c1(K, G, Q, Pr), _, fail) ->
        findall(P, ( forge_nom(Nom), pb_forge(Nom, K, G, Q, Pr, P) ), Pbs)
    ;   Pbs = [pas_de_preuve_par_la_branche_a_forger] ),
    conclure(forge_hypotheses, Pbs).
forge_nom(N) :- member(N, [retrait, doublon_autre_tete, tete, relation, assertion_de_nom, cles, nature, remplacee_par_designation_supposee]).
pb_forge(Nom, K, G, Q, Pr, P) :-
    (   forge(Nom, Pr, Pr1), Pr1 \== Pr
    ->  catch(verifier_preuve(K, G, Q, en, Pr1, V), E, V = exception(E)), \+ V = rejete(_), P = forge_non_refusee(Nom, V)
    ;   P = forge_sans_effet(Nom) ).

% la même preuve sur un graphe qui ne permet plus la désignation (empreinte recalculée) est refusée : le vérificateur
% rejoue les conditions de la branche, indépendamment du moteur
graphe_interdit(relation_niee, F0, F) :- append(F0, [neg(r1)], F).
graphe_interdit(relation_modale, F0, F) :- append(F0, [mod(r1, possible)], F).
graphe_interdit(nom_nie, F0, F) :- append(F0, [neg(n2)], F).
graphe_interdit(tete_non_figuree, F0, F) :- append(F0, [por(e1, autre_oeuvre)], F).
graphe_interdit(singulier, F0, F) :- select(tete(e1, _), F0, F1), append(F1, [tete(e1, sg_def)], F).
graphe_interdit(nombre_inconnu, F0, F) :- select(tete(e1, _), F0, F).
graphe_interdit(deux_relata, F0, F) :-
    append(F0, [entite(e4, homme, p_6), nom(n4, e4, 'Lot', p_7), relation(r2, e1, of, e4, p_8)], F).
graphe_interdit(complement_d_un_autre, F0, F) :-
    append(F0, [entite(e5, wife, p_10), tete_personne(e5), relation(r3, e5, of, e1, p_11)], F).
graphe_interdit(nom_porte_distinct, F0, F) :- append(F0, [entite(e3, homme, p_6), nom(n3, e3, 'Ham', p_7), coref(e1, e3)], F).
graphe_interdit(non_subsectif, F0, F) :- append(F0, [propriete(q1, e1, adoptive, p_6)], F).
graphe_interdit(partitif, F0, F) :- append(F0, [quantification(e1, partitif)], F).
graphe_interdit(numeral_sans_determination, F0, F) :-
    select(tete(e1, _), F0, F1), append(F1, [tete(e1, pl_nu), quantification(e1, numeral)], F).
graphe_interdit(coordonne, F0, F) :- append(F0, [coordonne(e2)], F).
graphe_interdit(trait_non_subsectif, F0, F) :- append(F0, [modifieur_non_subsectif(e1)], F).
graphe_interdit(nom_incomplet, F0, F) :- append(F0, [nom_incomplet(n2)], F).
% § 9, E : le trait sur un coréférent de la tête (le lecteur l'écrit sur la tête d'une relation, coréférent ou non)
graphe_interdit(trait_non_subsectif_coreferent, F0, F) :-
    append(F0, [entite(e9, man, p_8), coref(e1, e9), modifieur_non_subsectif(e9)], F).
graphe_interdit(gouverneur_personne_coreferent, F0, F) :-
    append(F0, [entite(e5, thing, p_10), entite(e6, wife, p_12), coref(e5, e6), tete_personne(e6), relation(r3, e5, of, e1, p_11)], F).
graphe_interdit(autre_marque, F0, F) :-
    select(relation(r1, e1, of, e2, P), F0, F1), append(F1, [relation(r1, e1, with, e2, P)], F).

test(preuve_refusee_sur_un_graphe_interdit) :-
    (   catch(preuve_c1(K, G, Q, Pr), _, fail) ->
        base_noah(pl_def, F0),
        findall(P, ( graphe_interdit(Nom, F0, F), graphe(en, F, G2), G2 \== G, pb_graphe(Nom, K, G2, Q, Pr, P) ), Pbs)
    ;   Pbs = [pas_de_preuve_par_la_branche_a_forger] ),
    conclure(graphes_interdits, Pbs).
pb_graphe(Nom, K, G2, Q, preuve(I, [N, C, _, L], R, S, J, Hs), P) :-
    satisfaction:empreinte(G2, H),
    catch(verifier_preuve(K, G2, Q, en, preuve(I, [N, C, graphe(H), L], R, S, J, Hs), V), E, V = exception(E)),
    \+ V = rejete(_), P = acceptee(Nom, V).

% une preuve par le nom à laquelle on ajoute l'hypothèse relationnelle est refusée (V5 : égalité exacte)
test(hypothese_relationnelle_en_trop_refusee) :-
    graphe(en, [entite(e1, son, p_1), nom(n1, e1, 'Noah\'s sons', p_5)], G), k_dr(clos, K), q_dr(noah_sons, en, Q),
    (   constructeur_connu, catch(( appeler_optimise(K, G, Q, en, resultat(_, Els, _)), preuves_de(Els, [preuve(I, V, R, S, J, Hs)|_]) ), _, fail)
    ->  sort([hyp(designation, designation_relationnelle_supposee(e1, son, n1, ['NOAH\'S SONS', 'SONS OF NOAH']))|Hs], Hs1),
        verifier_preuve(K, G, Q, en, preuve(I, V, R, S, J, Hs1), Vd),
        ( Vd = rejete(_) -> Pbs = [] ; Pbs = [acceptee(Vd)] )
    ;   Pbs = [pas_de_preuve] ),
    conclure(en_trop, Pbs).

:- end_tests(dr_noyau_verificateur).

% =================================================================================================================
% Couche 1a : la grammaire des requêtes (P-1)
% =================================================================================================================

:- begin_tests(dr_noyau_grammaire).

test(requete_avec_branche_bien_formee) :-
    q_dr(noah_sons, en, Q), bien_formee(Q, Es), assertion(Es == []).
test(chemins_et_selection) :-
    q_dr(noah_sons, en, requete(_, F)),
    assertion(constructeur_connu),
    requetes:atomes(F, As),
    assertion(member(_-nom(v(dr_x1), ['NOAH']), As)),
    assertion(member(_-type(v(p), son), As)),
    assertion(member(_-relation(v(p), of, v(dr_x1)), As)),
    forall(member(Ch-A, As), assertion(requetes:sous_formule(F, Ch, A))).
% négatif : une branche dont un atome est mal formé n'est pas acceptée (le constructeur n'est pas opaque)
test(branche_mal_formee_refusee) :-
    assertion(constructeur_connu),
    B = relationnelle(v(p), r(pluriel, son, [son], ['NOAH\'S SONS']), v(dr_x1),
                      [type(e1, son), relation(v(p), of, v(dr_x1)), nom(v(dr_x1), [])]),
    bien_formee(requete(q, ou([nom(v(p), ['NOAH\'S SONS']), B])), Es),
    assertion(Es \== []).
% cas limite : une branche par tête, chacune avec sa variable (N4, P-1)
test(deux_branches_a_variables_distinctes) :-
    assertion(constructeur_connu),
    branche_x(noah_sons, en, v(dr_x1), B1), branche_x(noah_sons, en, v(dr_x2), B2),
    bien_formee(requete(q, ou([nom(v(p), ['NOAH\'S SONS']), B1, B2])), Es), assertion(Es == []).
test(variable_de_branche_partagee_entre_branches_refusee) :-
    assertion(constructeur_connu),
    branche_x(noah_sons, en, v(dr_x1), B1), branche_x(noah_sons, en, v(dr_x1), B2),
    bien_formee(requete(q, ou([nom(v(p), ['NOAH\'S SONS']), B1, B2])), Es), assertion(Es \== []).
test(variable_de_branche_egale_a_p_refusee) :-
    assertion(constructeur_connu),
    branche_x(noah_sons, en, v(p), B),
    bien_formee(requete(q, ou([nom(v(p), ['NOAH\'S SONS']), B])), Es), assertion(Es \== []).

:- end_tests(dr_noyau_grammaire).

% =================================================================================================================
% Couche 1a : générateur (graine fixée, et graine variable reproductible par OEDIPAMAAS_GRAINE_DR)
% =================================================================================================================

% un cas sur deux est tiré librement ; l'autre est un voisin d'un cas désigné, dont une seule dimension est tirée librement
cas_dr(C) :-
    cas_libre(Libre),
    (   maybe -> C = Libre
    ;   Libre = c(L, _, KG, _, _, _, _, _, _, _, _, _, _, _, _), cas_designe(L, KG, Base),
        random_between(4, 15, I), arg(I, Libre, V), Base =.. [F|As], nth1(I, As, _, Reste), nth1(I, As2, V, Reste),
        C =.. [F|As2] ).
cas_designe(en, KG, c(en, en, KG, of, pl_def, son, aucun, aucun, represente, aucun, aucun, aucun, aucun, aucun, represente)).
cas_designe(fr, KG, c(fr, fr, KG, de, fr_pl_def, fils, aucun, aucun, represente, aucun, aucun, aucun, aucun, aucun, represente)).

cas_libre(c(L, LQ, KG, Marque, Profil, Tete, Neg, Mod, Portee, Second, Complement, NomTete, Quant, Coord, PortX)) :-
    random_member(L, [en, en, en, fr]),
    ( L == en -> LQ = en ; random_member(LQ, [fr, fr, en]) ),
    random_member(KG, [ouvert, clos]),
    ( L == en -> random_member(Marque, ['\'s', '\'', of, of, of, of, with, for]),
                 random_member(Profil, [pl_def, pl_def, pl_def, pl_gen, pl_gen, sg_def, pl_nu, sg_nu])
    ;            random_member(Marque, [de, de, de, du, avec]), random_member(Profil, [fr_pl_def, fr_pl_def, fr_pl_def, fr_sg_def, fr_sans_det]) ),
    ( L == en -> random_member(Tete, [son, son, son, daughter, orphan, boy]) ; random_member(Tete, [fils, fils, fils, fille]) ),
    peut(Neg, [e1, r1, n2]), peut(Mod, [e1, r1, n2]),
    random_member(Portee, [represente, represente, represente, autre_oeuvre, source]),
    peut(Second, [lot]), peut(Complement, [wife, painting]),
    ( L == en -> random_member(NomTete, [aucun, aucun, aucun, aucun, noah_sons, ham]) ; NomTete = aucun ),
    peut(Quant, [numeral, partitif]), peut(Coord, [coordonne]),
    random_member(PortX, [represente, represente, autre_oeuvre, source, histoire, non_ancre, oeuvre]).
peut(V, Vs) :- ( random(R), R < 0.88 -> V = aucun ; random_member(V, Vs) ).

faits_cas(c(L, _, _, Marque, Profil, Tete, Neg, Mod, Portee, Second, Complement, NomTete, Quant, Coord, PortX), Fs) :-
    ( L == en -> Nom = 'Noah' ; Nom = 'Noé' ),
    F0 = [entite(e1, Tete, p_1), entite(e2, homme, p_2), nom(n2, e2, Nom, p_3), relation(r1, e1, Marque, e2, p_4), tete(e1, Profil)],
    findall(F, qualif_cas(Neg, Mod, Portee, F), Q),
    ( Second == aucun -> S = [] ; S = [entite(e4, homme, p_6), nom(n4, e4, 'Lot', p_7), relation(r2, e1, Marque, e4, p_8)] ),
    complement_faits(Complement, Marque, C),
    nom_tete_faits(NomTete, N),
    ( Quant == aucun -> Qu = [] ; Qu = [quantification(e1, Quant)] ),
    ( Coord == aucun -> Co = [] ; Co = [coordonne(e2)] ),
    ( PortX == represente -> Px = [] ; Px = [por(e2, PortX), por(n2, PortX)] ),
    append([F0, Q, S, C, N, Qu, Co, Px], Fs).
qualif_cas(N, _, _, neg(N)) :- N \== aucun.
qualif_cas(_, M, _, mod(M, possible)) :- M \== aucun.
qualif_cas(_, _, P, por(e1, P)) :- P \== represente.
complement_faits(aucun, _, []).
complement_faits(wife, M, [entite(e5, wife, p_10), tete_personne(e5), relation(r3, e5, M, e1, p_11)]).
complement_faits(painting, M, [entite(e5, painting, p_10), relation(r3, e5, M, e1, p_11)]).   % § 9 : n'écarte pas
nom_tete_faits(aucun, []).
nom_tete_faits(noah_sons, [nom(n1, e1, 'Noah\'s sons', p_12)]).
nom_tete_faits(ham, [entite(e3, homme, p_13), nom(n3, e3, 'Ham', p_14), coref(e1, e3)]).

% l'oracle de spécification : la branche désigne-t-elle NOAH'S SONS (D-R5, D-R6, D-R8, P-2, P-5, P-6, P-7, Q-1, Q-2, § 9) ?
% La portée du relatum (PortX) n'intervient pas (Q-2, § 10) ; le numéral non plus (Q-1), le partitif et la coordination excluent ;
% un gouverneur qui est une personne (wife) écarte, une œuvre (painting) non (§ 9).
branche_designe(c(L, LQ, _, Marque, Profil, Tete, Neg, Mod, Portee, Second, Complement, NomTete, Quant, Coord, _)) :-
    L == LQ,                                     % P-2 : inerte entre langues
    marques_p2(LQ, Ms), memberchk(Marque, Ms),
    ( L == en -> memberchk(Profil, [pl_def, pl_gen]), memberchk(Tete, [son, boy]) ; Profil == fr_pl_def, Tete == fils ),
    Neg == aucun, Mod == aucun, Portee == represente,
    Second == aucun, Complement \== wife, NomTete \== ham,
    Quant \== partitif, Coord == aucun.

pb_cas(Cas, P) :-
    Cas = c(L, LQ, KG, _, _, _, _, _, _, _, _, _, _, _, _),
    faits_cas(Cas, Fs), graphe(L, Fs, G), k_dr(KG, K), q_nom(noah_sons, LQ, QA), q_dr(noah_sons, LQ, QB),
    satisfaction:oublier_tables,
    catch(( evaluer(K, G, QA, LQ, EvA), evaluer(K, G, QB, LQ, EvB) ), E, true),
    (   nonvar(E) -> P = exception(E)
    ;   pb_evals(Cas, EvA, EvB, P) ).
pb_evals(_, _, EvB, P) :- accord(EvB, A), member(X, A), P = accord(X).
% D-R3 : aucune certification par la branche, aucune perte de certifiable ; N1 : aucune réfutation née de la branche
pb_evals(_, ev(SA, _, _, _, _, _), ev(SB, _, _, _, _, _), P) :- SB == etablie, SA \== etablie, P = certifie_par_la_branche(SA, SB).
pb_evals(_, ev(SA, _, _, _, _, _), ev(SB, _, _, _, _, _), P) :- SB == ecartee, SA \== ecartee, P = refutation_nee_de_la_branche(SA).
pb_evals(_, ev(_, _, _, VA, _, _), ev(_, _, _, VB, _, _), P) :-
    VA = vue(CA, _, _, _), VB = vue(CB, _, _, _),
    member(cert(Cl, S, _), CA), restreindre_p(S, Sp),
    \+ ( member(cert(Cl, S2, _), CB), restreindre_p(S2, Sp) ),
    P = certifiable_perdu(Cl, Sp).
pb_evals(Cas, ev(SA, _, _, _, _, _), ev(SB, _, _, _, PsB, _), P) :-
    \+ memberchk(SA, [etablie, etablie_sous_hypotheses]),
    (   branche_designe(Cas)
    ->  (   SB \== etablie_sous_hypotheses -> P = branche_attendue(statut(SB))
        ;   member(Pr, PsB), hyps_de(Pr, Hs), \+ ( member(H, Hs), relationnelle_hyp(H) ), P = preuve_sans_hypothese_relationnelle(Hs) )
    ;   (   memberchk(SB, [etablie, etablie_sous_hypotheses]) -> P = designe_a_tort(SB)
        ;   member(Pr, PsB), hyps_de(Pr, Hs), member(H, Hs), relationnelle_hyp(H), P = preuve_par_la_branche(Hs) ) ).
pb_evals(Cas, ev(SA, _, _, _, _, _), ev(_, _, _, _, PsB, _), P) :-      % quand A certifie aussi, pas de preuve de branche interdite
    memberchk(SA, [etablie, etablie_sous_hypotheses]), \+ branche_designe(Cas),
    member(Pr, PsB), hyps_de(Pr, Hs), member(H, Hs), relationnelle_hyp(H), P = preuve_par_la_branche(Hs).
restreindre_p(S, R) :- include([X]>>( X = v(p)-_ ), S, R).

jouer(Graine, N, Pbs, Desig) :-
    set_random(seed(Graine)),
    length(Cs, N), maplist(cas_dr, Cs),
    include(branche_designe, Cs, Ds), length(Ds, Desig),
    findall(Cas-P, ( member(Cas, Cs), once(pb_cas(Cas, P)) ), Pbs).
nombre_cas(N) :- ( getenv('OEDIPAMAAS_CAS_DR', A), atom_number(A, N) -> true ; N = 150 ).

:- begin_tests(dr_noyau_generateur).

test(graine_fixe) :- jouer_et_conclure(20261226, fixe).
test(graine_variable) :-
    ( getenv('OEDIPAMAAS_GRAINE_DR', A), atom_number(A, G) -> true ; get_time(T), G is truncate(T) mod 1000000000 ),
    jouer_et_conclure(G, variable).

jouer_et_conclure(Graine, Etiquette) :-
    nombre_cas(N),
    (   constructeur_connu
    ->  jouer(Graine, N, Pbs, D), length(Pbs, NP),
        format(user_error, "générateur DR ~w : graine ~d, ~d cas, ~d désignations attendues, ~d cas en échec~n", [Etiquette, Graine, N, D, NP]),
        assertion(D > 0)                               % le tirage n'est pas vide : des cas positifs sont bien joués
    ;   format(user_error, "générateur DR ~w : graine ~d~n", [Etiquette, Graine]),
        Pbs = [constructeur_relationnelle_inconnu_de_requetes] ),
    conclure(generateur(Etiquette, Graine), Pbs).

:- end_tests(dr_noyau_generateur).

% =================================================================================================================
% Couche 1b : le lecteur (P-5, ajout au contrat des assertions), puis les moteurs (partitif, coordination, titres exclus)
% =================================================================================================================

% sorties du lecteur avant l'implémentation (commit de la spécification), pour « de façon additive » (P-5)
ancien(pl_def, en, [texte("the sons of Noah"),doc(en,description),enonciateur(e_1_2,auteur),enonciateur(e_1_4,auteur),enonciateur(n_e_1_4,auteur),enonciateur(r_1_4,auteur),modalite(e_1_2,affirme),modalite(e_1_4,affirme),modalite(n_e_1_4,affirme),modalite(r_1_4,affirme),polarite(e_1_2,pos),polarite(e_1_4,pos),polarite(n_e_1_4,pos),polarite(r_1_4,pos),portee(e_1_2,represente),portee(e_1_4,represente),portee(n_e_1_4,represente),portee(r_1_4,represente),entite(e_1_2,son,pn_1_2_2),entite(e_1_4,nom_propre,pn_1_4_4),passage(p_1_4,12,16),passage(pn_1_2_2,4,8),passage(pn_1_4_4,12,16),nom(n_e_1_4,e_1_4,'Noah',pn_1_4_4),relation(r_1_4,e_1_2,of,e_1_4,p_1_4)]).
ancien(pl_gen, en, [texte("Noah 's sons"),doc(en,description),enonciateur(e_1_1,auteur),enonciateur(e_1_3,auteur),enonciateur(n_e_1_1,auteur),enonciateur(r_1_1,auteur),modalite(e_1_1,affirme),modalite(e_1_3,affirme),modalite(n_e_1_1,affirme),modalite(r_1_1,affirme),polarite(e_1_1,pos),polarite(e_1_3,pos),polarite(n_e_1_1,pos),polarite(r_1_1,pos),portee(e_1_1,represente),portee(e_1_3,represente),portee(n_e_1_1,represente),portee(r_1_1,represente),entite(e_1_1,nom_propre,pn_1_1_1),entite(e_1_3,son,pn_1_3_3),passage(p_1_1,0,4),passage(pn_1_1_1,0,4),passage(pn_1_3_3,8,12),nom(n_e_1_1,e_1_1,'Noah',pn_1_1_1),relation(r_1_1,e_1_3,'\'s',e_1_1,p_1_1)]).
ancien(sg_def, en, [texte("the son of Noah"),doc(en,description),enonciateur(e_1_2,auteur),enonciateur(e_1_4,auteur),enonciateur(n_e_1_4,auteur),enonciateur(r_1_4,auteur),modalite(e_1_2,affirme),modalite(e_1_4,affirme),modalite(n_e_1_4,affirme),modalite(r_1_4,affirme),polarite(e_1_2,pos),polarite(e_1_4,pos),polarite(n_e_1_4,pos),polarite(r_1_4,pos),portee(e_1_2,represente),portee(e_1_4,represente),portee(n_e_1_4,represente),portee(r_1_4,represente),entite(e_1_2,son,pn_1_2_2),entite(e_1_4,nom_propre,pn_1_4_4),passage(p_1_4,11,15),passage(pn_1_2_2,4,7),passage(pn_1_4_4,11,15),nom(n_e_1_4,e_1_4,'Noah',pn_1_4_4),relation(r_1_4,e_1_2,of,e_1_4,p_1_4)]).
ancien(fr_pl_def, fr, [texte("les fils de Noé"),doc(fr,description),enonciateur(e_1_2,auteur),enonciateur(e_1_4,auteur),enonciateur(n_e_1_4,auteur),enonciateur(r_1_4,auteur),modalite(e_1_2,affirme),modalite(e_1_4,affirme),modalite(n_e_1_4,affirme),modalite(r_1_4,affirme),polarite(e_1_2,pos),polarite(e_1_4,pos),polarite(n_e_1_4,pos),polarite(r_1_4,pos),portee(e_1_2,represente),portee(e_1_4,represente),portee(n_e_1_4,represente),portee(r_1_4,represente),entite(e_1_2,fils,pn_1_2_2),entite(e_1_4,nom_propre,pn_1_4_4),passage(p_1_4,12,15),passage(pn_1_2_2,4,8),passage(pn_1_4_4,12,15),nom(n_e_1_4,e_1_4,'Noé',pn_1_4_4),relation(r_1_4,e_1_2,de,e_1_4,p_1_4)]).

:- begin_tests(dr_lecteur_contrat, [condition(base_presente)]).

% additif : tout terme d'avant demeure ; le résultat reste valide ; tout nouveau terme est « listé » dans docs/ASSERTIONS.md
test(ajout_additif_valide_et_liste) :-
    dossier_du_test(D), atom_concat(D, '/../../docs/ASSERTIONS.md', Doc),
    read_file_to_string(Doc, Texte, [encoding(utf8)]),
    findall(P, ( ancien(Pr, L, Av), profil(Pr, L, _, Ws), lire_analyse(L, Ws, Ap), pb_additif(Pr, Av, Ap, Texte, P) ), Pbs),
    conclure(additif, Pbs).
pb_additif(Pr, Av, Ap, _, perdu(Pr, T)) :- member(T, Av), \+ memberchk(T, Ap).
pb_additif(Pr, _, Ap, _, invalide(Pr, Es)) :- assertions:valider(Ap, Es), Es \== [].
pb_additif(Pr, Av, Ap, Texte, non_liste(Pr, F)) :-
    subtract(Ap, Av, Nv), member(T, Nv), functor(T, F, _), \+ foncteur_actuel(F),
    format(string(S), "~w(", [F]), \+ sub_string(Texte, _, _, _, S).

% le nombre de la tête est exposé : pluriel et singulier se distinguent, le nombre inconnu ne porte pas le pluriel
test(le_nombre_de_la_tete_est_expose) :-
    findall(P, pb_nombre(P), Pbs), conclure(nombre_expose, Pbs).
pb_nombre(pas_de_marque(Pr)) :- member(Pr, [pl_def, pl_gen, sg_def, fr_pl_def, fr_sg_def]), marques(Pr, t, []).
pb_nombre(identiques(A, B)) :-
    member(A-B, [pl_def-sg_def, pl_gen-sg_gen, fr_pl_def-fr_sg_def, fr_pl_def-fr_sans_det, pl_def-pl_nu]),
    marques(A, t, Ma), marques(B, t, Mb), msort(Ma, S), msort(Mb, S).

:- end_tests(dr_lecteur_contrat).

:- dynamic dossier_du_test/1.
:- prolog_load_context(directory, D), assertz(dossier_du_test(D)).

% analyse(Nom, Langue, Phrase)
analyse(sons_of_noah, en, A) :- profil(pl_def, en, _, A).
analyse(noahs_sons, en, A) :- profil(pl_gen, en, _, A).
analyse(sons_nu, en, A) :- profil(pl_nu, en, _, A).
analyse(son_of_noah, en, A) :- profil(sg_def, en, _, A).
analyse(noahs_son, en, A) :- profil(sg_gen, en, _, A).
analyse(and_lot, en, [w(the, the, 'DET', ['Definite'='Def'], 2, det), w(sons, son, 'NOUN', ['Number'='Plur'], 0, root), w(of, of, 'ADP', [], 4, case),
                      w('Noah', 'Noah', 'PROPN', [], 2, nmod), w(and, and, 'CCONJ', [], 6, cc), w('Lot', 'Lot', 'PROPN', [], 4, conj)]).
analyse(and_of_lot, en, [w(the, the, 'DET', ['Definite'='Def'], 2, det), w(sons, son, 'NOUN', ['Number'='Plur'], 0, root), w(of, of, 'ADP', [], 4, case),
                      w('Noah', 'Noah', 'PROPN', [], 2, nmod), w(and, and, 'CCONJ', [], 7, cc), w(of, of, 'ADP', [], 7, case),
                      w('Lot', 'Lot', 'PROPN', [], 4, conj)]).
analyse(or_of_lot, en, [w(the, the, 'DET', ['Definite'='Def'], 2, det), w(sons, son, 'NOUN', ['Number'='Plur'], 0, root), w(of, of, 'ADP', [], 4, case),
                      w('Noah', 'Noah', 'PROPN', [], 2, nmod), w(or, or, 'CCONJ', [], 7, cc), w(of, of, 'ADP', [], 7, case),
                      w('Lot', 'Lot', 'PROPN', [], 4, conj)]).
analyse(two_of, en, [w(two, two, 'NUM', ['NumType'='Card'], 0, root), w(of, of, 'ADP', [], 5, case), w('Noah', 'Noah', 'PROPN', [], 5, 'nmod:poss'),
                     w('\'s', '\'s', 'PART', [], 3, case), w(sons, son, 'NOUN', ['Number'='Plur'], 1, nmod)]).
analyse(two_of_the, en, [w(two, two, 'NUM', ['NumType'='Card'], 0, root), w(of, of, 'ADP', [], 4, case),
                     w(the, the, 'DET', ['Definite'='Def'], 4, det), w(sons, son, 'NOUN', ['Number'='Plur'], 1, nmod), w(of, of, 'ADP', [], 6, case),
                     w('Noah', 'Noah', 'PROPN', [], 4, nmod)]).
analyse(some_of, en, [w(some, some, 'DET', ['PronType'='Ind'], 2, det), w(sons, son, 'NOUN', ['Number'='Plur'], 0, root), w(of, of, 'ADP', [], 4, case),
                     w('Noah', 'Noah', 'PROPN', [], 2, nmod)]).
analyse(no_sons, en, [w(no, no, 'DET', ['PronType'='Neg'], 2, det), w(sons, son, 'NOUN', ['Number'='Plur'], 0, root), w(of, of, 'ADP', [], 4, case),
                     w('Noah', 'Noah', 'PROPN', [], 2, nmod)]).
analyse(ham_son, en, [w('Ham', 'Ham', 'PROPN', [], 0, root), w(',', ',', 'PUNCT', [], 3, punct), w(son, son, 'NOUN', ['Number'='Sing'], 1, appos),
                     w(of, of, 'ADP', [], 5, case), w('Noah', 'Noah', 'PROPN', [], 3, nmod)]).
analyse(wife_of_noahs_son, en, [w(the, the, 'DET', ['Definite'='Def'], 2, det), w(wife, wife, 'NOUN', ['Number'='Sing'], 0, root), w(of, of, 'ADP', [], 6, case),
                     w('Noah', 'Noah', 'PROPN', [], 6, 'nmod:poss'), w('\'s', '\'s', 'PART', [], 4, case), w(son, son, 'NOUN', ['Number'='Sing'], 2, nmod)]).
analyse(building, en, [w(the, the, 'DET', ['Definite'='Def'], 2, det), w(sons, son, 'NOUN', ['Number'='Plur'], 0, root), w(of, of, 'ADP', [], 4, case),
                     w('Noah', 'Noah', 'PROPN', [], 2, nmod), w(building, build, 'VERB', ['VerbForm'='Part'], 2, acl),
                     w(the, the, 'DET', ['Definite'='Def'], 7, det), w(ark, ark, 'NOUN', ['Number'='Sing'], 5, obj)]).
analyse(webster, en, [w(the, the, 'DET', ['Definite'='Def'], 2, det), w(sons, son, 'NOUN', ['Number'='Plur'], 0, root), w(of, of, 'ADP', [], 4, case),
                     w('Noah', 'Noah', 'PROPN', [], 2, nmod), w('Webster', 'Webster', 'PROPN', [], 4, flat)]).
analyse(les_fils, fr, A) :- profil(fr_pl_def, fr, _, A).
analyse(fils_sans, fr, A) :- profil(fr_sans_det, fr, _, A).

analyse(adoptive_son, en, [w(the, the, 'DET', ['Definite'='Def'], 3, det), w(adoptive, adoptive, 'ADJ', [], 3, amod),
                      w(son, son, 'NOUN', ['Number'='Sing'], 0, root), w(of, of, 'ADP', [], 5, case),
                      w('Filippo', 'Filippo', 'PROPN', [], 3, nmod)]).
analyse(the_sons, en, [w(the, the, 'DET', ['Definite'='Def'], 2, det), w(sons, son, 'NOUN', ['Number'='Plur'], 0, root)]).

% les faits du § 8 lus sur une analyse
trait_nouveau(nombre_grammatical(_, _)).   trait_nouveau(determination(_, _)).   trait_nouveau(quantification(_, _)).
trait_nouveau(modifieur_non_subsectif(_)). trait_nouveau(coordonne(_)).          trait_nouveau(nom_sans_titre(_, _)).
trait_nouveau(nom_incomplet(_)).
traits_lus(Nom, G, Ts) :-
    lire_graphe(Nom, _, G), findall(T, ( member(T, G), est_trait(T) ), Ts0), sort(Ts0, Ts).
est_trait(T) :- trait_nouveau(P), subsumes_term(P, T), !.

:- begin_tests(dr_lecteur_traits, [condition(base_presente)]).

% positif : pour chaque phrase de référence, le lecteur écrit exactement les faits de la tête du profil (P-5, Q-4)
test(faits_de_la_tete_par_profil) :-
    findall(P, pb_traits(P), Pbs), conclure(traits_de_la_tete, Pbs).
pb_traits(traits(Pr, attendus(Att), obtenus(Obt))) :-
    member(Pr, [pl_def, pl_gen, sg_def, sg_gen, pl_nu, sg_nu, pl_num, fr_pl_def, fr_sg_def, fr_sans_det]),
    profil_lu(Pr, L, Lemme, Ws), lire_analyse(L, Ws, G), once(member(entite(E, Lemme, _), G)),
    faits_tete(Pr, E, F0), exclude([X]>>( X = nombre(_, _) ), F0, F1), sort(F1, Att),
    findall(T, ( member(T, G), est_trait(T), arg(1, T, A), A == E ), T0), sort(T0, Obt),
    Att \== Obt.
profil_lu(Pr, L, Lemme, Ws) :- profil(Pr, L, Lemme, Ws).

test(partitif_lu) :-
    traits_lus(two_of, G, Ts), once(member(entite(E, son, _), G)), assertion(memberchk(quantification(E, partitif), Ts)).
test(coordination_lue) :-
    traits_lus(and_lot, G, Ts), once(member(nom(_, E, 'Noah', _), G)), assertion(memberchk(coordonne(E), Ts)).
test(nom_incomplet_lu) :-
    traits_lus(webster, G, Ts), once(( member(nom(A, _, N, _), G), sub_atom(N, 0, _, _, 'Noah') )),
    assertion(( memberchk(nom_incomplet(A), Ts) ; N == 'Noah Webster' )).
test(modifieur_non_subsectif_lu) :-
    traits_lus(adoptive_son, G, Ts), once(member(entite(E, son, _), G)),
    assertion(memberchk(modifieur_non_subsectif(E), Ts)).
% négatif : la phrase de référence ne porte ni partitif, ni coordination, ni modifieur, ni nom incomplet, ni titre
test(rien_de_trop_sur_the_sons_of_noah) :-
    traits_lus(sons_of_noah, _, Ts),
    forall(member(P, [quantification(_, _), modifieur_non_subsectif(_), coordonne(_), nom_incomplet(_), nom_sans_titre(_, _)]),
           assertion(\+ ( member(T, Ts), subsumes_term(P, T) ))).
% § 9 à 11 : la tête d'une relation qui est un nom de personne (son, fils) porte tete_personne, même au nombre inconnu
test(tete_personne_sur_les_tetes_de_personne) :-
    findall(sans(Pr), ( member(Pr, [pl_def, pl_gen, sg_def, sg_gen, pl_nu, sg_nu, pl_num, fr_pl_def, fr_sg_def, fr_sans_det]),
                        profil_lu(Pr, L, Lemme, Ws), lire_analyse(L, Ws, G), once(member(entite(E, Lemme, _), G)),
                        \+ memberchk(tete_personne(E), G) ), Pbs),
    conclure(tete_personne_des_tetes, Pbs).
% cas limite : sans relation, aucun fait de tête (interface publiée : émis pour la seule tête d'une relation)
test(aucun_fait_sans_relation) :-
    traits_lus(the_sons, _, Ts), assertion(Ts == []),
    lire_graphe(the_sons, _, G), assertion(\+ memberchk(tete_personne(_), G)).

:- end_tests(dr_lecteur_traits).

% de la lecture à la preuve : la tête (lemme de la notation) et le nom de Noé donnent Oe et Ox
lire_graphe(Nom, L, G) :- analyse(Nom, L, Ws), lire_analyse(L, Ws, G).

designe_lu(Nom, N, LQ, Lemme, XNom, XCle, Pbs) :-
    analyse(Nom, L, _),
    avec_exceptions(( lire_graphe(Nom, L, G), once(member(entite(E, Lemme, _), G)), once(member(nom(Ox, _, XNom, _), G)),
        findall(KG-P, ( member(KG, [ouvert, clos]), autres(KG, Ox, XCle, A, N, LQ), designe(KG, G, N, LQ, E, Ox, A, Ps), member(P, Ps) ), Pbs) ), Pbs).
absent_lu(Nom, N, LQ, Pbs) :-
    analyse(Nom, L, _),
    avec_exceptions(( lire_graphe(Nom, L, G),
        findall(KG-P, ( member(KG, [ouvert, clos]), absent(KG, G, N, LQ, Ps), member(P, Ps) ), Pbs) ), Pbs).
paire_lue(Nom, Pos, Neg) :-
    Pos = p(Ap, Np, Qp, Lemme, XNom, XCle), Neg = n(An, Nn, Qn),
    designe_lu(Ap, Np, Qp, Lemme, XNom, XCle, P1), absent_lu(An, Nn, Qn, P2),
    findall(jumeau(X), member(X, P1), A), findall(contre_modele(X), member(X, P2), B), append(A, B, Pbs),
    conclure(Nom, Pbs).
j_lu(p(sons_of_noah, noah_sons, en, son, 'Noah', 'NOAH')).

:- begin_tests(dr_lecteur_noyau, [condition(base_presente)]).

test(sons_of_noah_et_noahs_sons_designent) :-
    findall(P, ( member(A, [sons_of_noah, noahs_sons]), designe_lu(A, noah_sons, en, son, 'Noah', 'NOAH', P0), member(P, P0) ), Pbs),
    conclure(lu_positifs, Pbs).
test(fils_de_noe_designe) :-
    designe_lu(les_fils, noah_sons, fr, fils, 'Noé', 'NOÉ', Pbs), conclure(lu_fr, Pbs).
test(building_the_ark_designe) :-
    designe_lu(building, noah_sons, en, son, 'Noah', 'NOAH', Pbs), conclure(lu_arche, Pbs).
test(noahs_son_singulier_designe_la_notation_au_singulier) :-
    designe_lu(noahs_son, noah_son, en, son, 'Noah', 'NOAH', Pbs), conclure(lu_sg, Pbs).

test(coordination_and_lot) :- j_lu(J), paire_lue(and_lot, J, n(and_lot, noah_sons, en)).
test(coordination_and_of_lot) :- j_lu(J), paire_lue(and_of_lot, J, n(and_of_lot, noah_sons, en)).
test(alternative_or_of_lot) :- j_lu(J), paire_lue(or_of_lot, J, n(or_of_lot, noah_sons, en)).
test(partitif_two_of_noahs_sons) :- j_lu(J), paire_lue(two_of, J, n(two_of, noah_sons, en)).
test(partitif_two_of_the_sons) :- j_lu(J), paire_lue(two_of_the, J, n(two_of_the, noah_sons, en)).
test(partitif_some_sons) :- j_lu(J), paire_lue(some_of, J, n(some_of, noah_sons, en)).
test(negation_no_sons) :- j_lu(J), paire_lue(no_sons, J, n(no_sons, noah_sons, en)).
test(singulier_the_son_of_noah) :- j_lu(J), paire_lue(son_of_noah, J, n(son_of_noah, noah_sons, en)).
test(apposition_ham_son_of_noah) :- j_lu(J), paire_lue(ham_son, J, n(ham_son, noah_sons, en)).
test(pluriel_nu_sons_of_noah) :- j_lu(J), paire_lue(sons_nu, J, n(sons_nu, noah_sons, en)).
test(nom_plus_long_noah_webster) :- j_lu(J), paire_lue(webster, J, n(webster, noah_sons, en)).
test(portee_wife_of_noahs_son) :-
    paire_lue(wife_son, p(noahs_son, noah_son, en, son, 'Noah', 'NOAH'), n(wife_of_noahs_son, noah_son, en)).
test(invariable_fils_sans_determinant) :-
    paire_lue(fils_sans, p(les_fils, noah_sons, fr, fils, 'Noé', 'NOÉ'), n(fils_sans, noah_sons, fr)).

:- end_tests(dr_lecteur_noyau).

% =================================================================================================================
% Couche 1a : le relatum mentionné (D-R8, P-6, § 8 Q-2)
% =================================================================================================================

:- begin_tests(dr_noyau_presence_relatum).
% « devant un portrait de leur père » : x nommé, pas présent ; le nom ET la relation l'admettent, seule la tête doit être
% présente. L'interface publiée n'admet le nom qu'en `represente` ou `source` : autre_oeuvre, histoire et non_ancre suivent
% la spécification, plus large.
test(fils_devant_un_portrait_de_leur_pere) :-
    base_noah(pl_def, F0), append(F0, [por(e2, autre_oeuvre), por(n2, autre_oeuvre)], F),
    positif(en, F, noah_sons, en, 'NOAH', Pbs), conclure(portrait_du_pere, Pbs).
% cas limites : x seulement mentionné par une source, l'histoire de l'œuvre, ou un énoncé non rattaché à l'image
test(relatum_dans_une_source) :- relatum_mentionne(source).
test(relatum_dans_l_histoire) :- relatum_mentionne(histoire).
test(relatum_non_ancre) :- relatum_mentionne(non_ancre).
relatum_mentionne(Por) :-
    base_noah(pl_def, F0), append(F0, [por(e2, Por), por(n2, Por)], F),
    positif(en, F, noah_sons, en, 'NOAH', Pbs), conclure(relatum(Por), Pbs).
% négatif : l'exception porte sur la présence, pas sur la polarité ni la modalité du nom ou de la relation
test(relatum_mentionne_mais_nie_ou_modal) :-
    base_noah(pl_def, F0), append(F0, [por(e2, autre_oeuvre), por(n2, autre_oeuvre)], Fp),
    forall(member(Q, [neg(n2), mod(n2, possible), neg(r1), mod(r1, possible)]),
           ( append(Fp, [Q], Fn),
             paire(relatum_qualifie(Q), pos(en, Fp, noah_sons, en, 'NOAH'), neg(en, Fn, noah_sons, en)) )).
% l'exception ne vaut pas pour la tête ni pour le type : une tête seulement mentionnée ne désigne pas
test(mais_la_tete_doit_etre_presente) :-
    jumeau_noah(J), base_noah(pl_def, F0), append(F0, [por(e1, autre_oeuvre)], F),
    paire(tete_mentionnee, J, neg(en, F, noah_sons, en)).
% l'exception ne s'étend pas au nom seul de la tête (A) : « a painting of Noah's sons » ne certifie rien par A
test(aucun_autre_atome_ne_recoit_l_exception) :-
    graphe(en, [entite(e1, son, p_1), nom(n1, e1, 'Noah\'s sons', p_5), por(e1, autre_oeuvre), por(n1, autre_oeuvre)], G),
    absent(clos, G, noah_sons, en, Pbs), conclure(exception_reservee, Pbs).
% § 10 (H) : toute portée, y compris `oeuvre`
test(relatum_dans_l_oeuvre) :- relatum_mentionne(oeuvre).
% § 9, D : l'énonciateur du porteur suit la règle ordinaire : x dit par un autre, la branche ne donne rien de certifiable
test(porteur_dit_par_un_autre) :-
    base_noah(pl_def, F0), append(F0, [enon(e2, cite(x))], F), graphe(en, F, G),
    findall(KG-P, ( member(KG, [ouvert, clos]), absent(KG, G, noah_sons, en, [inconnue, non_certifiee], Ps), member(P, Ps) ), P1),
    positif(en, F0, noah_sons, en, 'NOAH', P2), append(P1, P2, Pbs), conclure(porteur_cite, Pbs).
% § 9, F : la « même forme d'origine » porte sur la forme sans titre : « King Noah » et « Noah » nié sur le même porteur
test(nom_titre_contredit) :-
    Base = [entite(e1, son, p_1), entite(e2, homme, p_2), nom(n2, e2, 'King Noah', p_3), nom_sans_titre(n2, 'Noah'),
            relation(r1, e1, of, e2, p_4), tete(e1, pl_def)],
    append(Base, [nom(n5, e2, 'Noah', p_9), neg(n5)], Fn), graphe(en, Fn, G),
    findall(KG-P, ( member(KG, [ouvert, clos]), absent(KG, G, noah_sons, en, [non_certifiee, contradictoire], Ps), member(P, Ps) ), P1),
    positif(en, Base, noah_sons, en, 'NOAH', P2), append(P1, P2, Pbs), conclure(nom_titre_contredit, Pbs).
:- end_tests(dr_noyau_presence_relatum).

% =================================================================================================================
% Couche 1b : le nom de personne (§§ 10 à 13). « the W of Noah » / « le W de Noé » : relation(W, of, Noah), et tete_personne(W)
% si et seulement si W est un nom de personne
% =================================================================================================================

analyse_mot(en, W, [w(the, the, 'DET', ['Definite'='Def'], 2, det), w(W, W, 'NOUN', ['Number'='Sing'], 0, root),
                    w(of, of, 'ADP', [], 4, case), w('Noah', 'Noah', 'PROPN', [], 2, nmod)]).
analyse_mot(fr, W, [w(le, le, 'DET', ['Definite'='Def'], 2, det), w(W, W, 'NOUN', ['Number'='Sing'], 0, root),
                    w(de, de, 'ADP', [], 4, case), w('Noé', 'Noé', 'PROPN', [], 2, nmod)]).
% personne_lue(L, Lemme, R) : R = personne | non | sans_relation
personne_lue(L, W, R) :-
    analyse_mot(L, W, Ws), lire_analyse(L, Ws, G),
    (   member(entite(E, W, _), G), memberchk(relation(_, E, _, _, _), G)
    ->  ( memberchk(tete_personne(E), G) -> R = personne ; R = non )
    ;   R = sans_relation ).

% attendu(L, Lemme, R) : écrit à la main depuis la spécification (exemples cités) et, pour le rang, recalculé depuis WordNet 3.0
% et WOLF (voir le rapport). § 11 : wife son daughter mother femme fils mère écartent ; study figure head image model subject non
attendu(en, W, personne) :- member(W, [wife, son, daughter, mother]).
attendu(en, W, non) :- member(W, [study, figure, head, image, model, subject, painting, portrait, house, door]).
attendu(fr, W, personne) :- member(W, [femme, fils, 'mère', fille, 'frère']).
attendu(fr, W, non) :- member(W, [image, figure, 'tête', 'étude', peinture, portrait, porte, maison, statue]).
% § 12, ex aequo : au moins un des synsets nominaux de premier rang est une personne
ex_aequo(enfant).   ex_aequo(roi).   ex_aequo('maître').   ex_aequo('modèle').   ex_aequo(sujet).

pb_mot(L, W, Att, mot(L, W, attendu(Att), lu(R))) :- personne_lue(L, W, R), R \== Att.

:- begin_tests(dr_lecteur_personne, [condition(base_presente)]).

test(sens_dominant_en) :-
    findall(P, ( attendu(en, W, A), pb_mot(en, W, A, P) ), Pbs), conclure(sens_dominant_en, Pbs).
test(sens_dominant_fr) :-
    findall(P, ( attendu(fr, W, A), pb_mot(fr, W, A, P) ), Pbs), conclure(sens_dominant_fr, Pbs).
test(ex_aequo_fr_au_moins_un) :-
    findall(P, ( ex_aequo(W), pb_mot(fr, W, personne, P) ), Pbs), conclure(ex_aequo, Pbs).
% § 12, limite déclarée : queen et reine n'écartent pas (leur premier sens n'est pas une personne)
test(queen_et_reine_limite_declaree) :-
    findall(P, ( member(L-W, [en-queen, fr-reine]), pb_mot(L, W, non, P) ), Pbs), conclure(queen_reine, Pbs).
% § 13 : la tête est cherchée en minuscules, sans confondre les casses : l'entrée « Lion » (signe), « Français » (peuple),
% « Américain » (gentilé) ne sont pas la tête ; un lemme arrivé avec une majuscule est cherché en minuscules
test(casse_de_wolf) :-
    findall(P, ( member(W, [lion, 'français', 'américain']), pb_mot(fr, W, non, P) ), Pbs1),
    findall(P, ( member(W-Min, ['Femme'-femme, 'Fils'-fils]), analyse_mot(fr, Min, Ws0),
                 select(w(Min, Min, C, T, H, R), Ws0, w(W, W, C, T, H, R), Ws), lire_analyse(fr, Ws, G),
                 \+ ( member(entite(E, _, _), G), memberchk(relation(_, E, _, _, _), G), memberchk(tete_personne(E), G) ),
                 P = majuscule(W) ), Pbs2),
    append(Pbs1, Pbs2, Pbs), conclure(casse, Pbs).

% § 12, défaut bloquant : la montée des synsets verbaux de « porte » et « maison » bouclait ; non-régression
test(porte_de_la_maison_sans_debordement) :-
    Ws = [w('La', le, 'DET', ['Definite'='Def'], 2, det), w(porte, porte, 'NOUN', ['Number'='Sing'], 0, root),
          w(de, de, 'ADP', [], 5, case), w(la, le, 'DET', ['Definite'='Def'], 5, det),
          w(maison, maison, 'NOUN', ['Number'='Sing'], 2, nmod), w(de, de, 'ADP', [], 7, case), w('Noé', 'Noé', 'PROPN', [], 5, nmod)],
    call_with_time_limit(60, lire_analyse(fr, Ws, G)),
    assertion(\+ memberchk(tete_personne(_), G)),
    assertion(memberchk(relation(_, _, de, _, _), G)).

:- end_tests(dr_lecteur_personne).

% ----- générateur : le nom de personne recalculé ICI depuis les sources (WordNet 3.0, WOLF), comparé au lecteur

wn_dossier(D) :- ( getenv('OEDIPAMAAS_WN_PROLOG', D), D \== '' -> true ; D = '/home/user/donnees/prolog' ).
sources_presentes :-
    base_presente,
    (   wn_dossier(D), directory_file_path(D, 'wn_s.pl', S), exists_file(S), getenv('OEDIPAMAAS_WOLF', W), exists_file(W) -> true
    ;   format(user_error, "générateur du nom de personne : SAUTÉ (OEDIPAMAAS_WOLF ou WordNet Prolog absent)~n", []), fail ).

:- dynamic ref_s/3, ref_tete/2, ref_hyp/2, ref_wolf/2, ref_majuscule/2.
% ref_s(Lemme en minuscules, Synset, rang) ; ref_tete(Synset, rang du mot de tête) ; ref_wolf(forme telle qu'écrite, Synset)
charger_sources :- ref_hyp(_, _), !.
charger_sources :-
    wn_dossier(D), directory_file_path(D, 'wn_s.pl', FS), directory_file_path(D, 'wn_hyp.pl', FH),
    lire_prolog(FS, noter_s), lire_prolog(FH, noter_h),
    getenv('OEDIPAMAAS_WOLF', W),
    setup_call_cleanup(open(W, read, St, [encoding(utf8)]), lire_wolf(St), close(St)).
lire_prolog(F, Noter) :-
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]),
                       ( repeat, read_term(S, T, []), ( T == end_of_file -> ! ; ignore(call(Noter, T)), fail ) ), close(S)).
noter_s(s(Id, N, Mot, n, Rang, _)) :-
    downcase_atom(Mot, Min), assertz(ref_s(Min, Id, Rang)),
    ( N == 1 -> assertz(ref_tete(Id, Rang)) ; true ),
    ( Min == Mot -> true ; assertz(ref_majuscule(en, Min)) ).
noter_h(hyp(A, B)) :- assertz(ref_hyp(A, B)).
lire_wolf(S) :-
    read_line_to_string(S, L),
    (   L == end_of_file -> true
    ;   ( split_string(L, "\t", "", [Id0, "fra:lemma", M0]), string_concat(Num, "-n", Id0), number_string(N, Num)
        -> atom_string(M, M0), Id is 100000000 + N, assertz(ref_wolf(M, Id)), downcase_atom(M, Min),
           ( Min == M -> true ; assertz(ref_majuscule(fr, Min)) )
        ;  true ),
        lire_wolf(S) ).
sous_personne(Id) :- Id == 100007846, !.
sous_personne(Id) :- ref_hyp(Id, H), sous_personne(H), !.
personne_spec(en, W, R) :-
    ( ref_s(W, Id, 1), sous_personne(Id) -> R = personne ; R = non ).
personne_spec(fr, W, R) :-
    findall(Rang-Id, ( ref_wolf(W, Id), ref_tete(Id, Rang) ), L0), sort(L0, L),
    ( L = [Min-_|_], member(Min-Id, L), sous_personne(Id) -> R = personne ; R = non ).

% mots simples, sans homographe à majuscule (la casse a ses tests)
mot_simple(W) :- atom_codes(W, Cs), Cs = [_, _|_], forall(member(C, Cs), code_type(C, alpha)), downcase_atom(W, W).
mots_de(en, Ms) :- findall(W, ( ref_s(W, _, _), mot_simple(W), \+ ref_majuscule(en, W) ), L), sort(L, Ms).
mots_de(fr, Ms) :- findall(W, ( ref_wolf(W, _), mot_simple(W), \+ ref_majuscule(fr, W) ), L), sort(L, Ms).

% moitié de personnes, moitié d'autres : les deux réponses sont jouées
tirer(L, N, Tires) :-
    mots_de(L, Ms), partition({L}/[W]>>personne_spec(L, W, personne), Ms, Ps, Ns),
    K is N // 2, random_permutation(Ps, Ps1), random_permutation(Ns, Ns1),
    premiers(K, Ps1, A), premiers(K, Ns1, B), append(A, B, Tires).
premiers(K, L0, L) :- length(L, K), append(L, _, L0), !.

jouer_mots(Graine, Etiquette) :-
    charger_sources, set_random(seed(Graine)),
    ( getenv('OEDIPAMAAS_CAS_DR_MOTS', A0), atom_number(A0, N) -> true ; N = 120 ),
    findall(L-W-Att-R, ( member(L, [en, fr]), tirer(L, N, Ms), member(W, Ms), personne_spec(L, W, Att), personne_lue(L, W, R) ), Cas),
    include([_-_-_-R]>>(R == sans_relation), Cas, Sans), length(Cas, NC), length(Sans, NS),
    findall(mot(L, W, attendu(Att), lu(R)), ( member(L-W-Att-R, Cas), R \== sans_relation, R \== Att ), Pbs),
    length(Pbs, NP),
    format(user_error, "nom de personne, graine ~w ~d : ~d mots, ~d sans relation lue, ~d écarts~n", [Etiquette, Graine, NC, NS, NP]),
    assertion(NS * 5 =< NC),                                  % au moins quatre mots sur cinq sont réellement jugés
    conclure(mots(Etiquette, Graine), Pbs).

:- begin_tests(dr_lecteur_personne_generateur, [condition(sources_presentes)]).
test(graine_fixe) :- jouer_mots(20261227, fixe).
test(graine_variable) :-
    ( getenv('OEDIPAMAAS_GRAINE_DR', A), atom_number(A, G) -> true ; get_time(T), G is truncate(T) mod 1000000000 ),
    jouer_mots(G, variable).
:- end_tests(dr_lecteur_personne_generateur).

% =================================================================================================================
% La base compilée (P-1, P-2, P-3, N4) : forme de la branche, et la branche compilée jouée au noyau
% =================================================================================================================

base_dr(B) :-
    ( getenv('OEDIPAMAAS_BASE_DR', B), B \== '' -> true ; B = '/home/user/donnees/campagne_b_1912/lot_rp/bases/apres_dr5' ),
    directory_file_path(B, 'requetes_index.pl', F), exists_file(F).
base_presente :-
    ( base_dr(_) -> true
    ; format(user_error, "groupes conditionnés à la base de la désignation : SAUTÉS (base apres_dr absente ; OEDIPAMAAS_BASE_DR)~n", []), fail ).

% dit au chargement (plunit capture la sortie des conditions : sans ceci le saut serait silencieux)
:- ( base_dr(_) -> true
   ; format(user_error, "ATTENTION : base de la désignation absente (OEDIPAMAAS_BASE_DR) : les groupes dr_lecteur*, dr_compilation* \
et dr_commande* sont SAUTÉS~n", []) ).

:- dynamic compilee/3, types_de_branche/2.
charger_compilees :- types_de_branche(_, _), !.
charger_compilees :-
    base_dr(B), directory_file_path(B, 'requetes_index.pl', F),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_compilees(S), close(S)),
    ( types_de_branche(_, _) -> true ; assertz(types_de_branche(aucune, [])) ).
lire_compilees(S) :-
    repeat, read_term(S, T, []),
    ( T == end_of_file -> ! ; ( T = requete_compilee(N, L, _, Qs, _, _, _, _) -> noter(N, L, Qs) ; true ), fail ).
noter(N, L, Qs) :-
    ( memberchk(N, ['11I62(NOAH\'S SONS)', '98C(DION\'S WIFE)', '11H(MARTYRS OF MAROC)', '82A(FILIPPO\'S SON)', '11H(PETER)'])
    -> assertz(compilee(N, L, Qs)) ; true ),
    findall(B, sous(B, relationnelle(_, _, _, _), Qs), Bs),
    ( Bs \== [] -> findall(W, ( member(Br, Bs), sous(type(_, W), type(_, _), Br) ), Ws), assertz(types_de_branche(N-L, Ws)) ; true ).
sous(T, Patron, T0) :- T = T0, nonvar(T), subsumes_term(Patron, T).
sous(T, Patron, T0) :- compound(T0), arg(_, T0, A), sous(T, Patron, A).

branche_compilee(N, L, Br, Qs) :- compilee(N, L, Qs), sous(Br, relationnelle(_, _, _, _), Qs).

:- begin_tests(dr_compilation, [condition(base_presente), setup(charger_compilees)]).

notation_attendue('11I62(NOAH\'S SONS)', en, ['NOAH']).
notation_attendue('11I62(NOAH\'S SONS)', fr, ['NOE', 'NOÉ']).
notation_attendue('98C(DION\'S WIFE)', en, ['DION']).
notation_attendue('98C(DION\'S WIFE)', fr, ['DION']).
notation_attendue('11H(MARTYRS OF MAROC)', en, ['MAROC', 'MOROCCO']).
notation_attendue('11H(MARTYRS OF MAROC)', fr, ['MAROC', 'MOROCCO']).
notation_attendue('82A(FILIPPO\'S SON)', en, ['FILIPPO', 'FILIPPE', 'PHILIPPE']).
notation_attendue('82A(FILIPPO\'S SON)', fr, ['FILIPPO', 'FILIPPE', 'PHILIPPE']).

nombre_attendu('11I62(NOAH\'S SONS)', pluriel).   nombre_attendu('11H(MARTYRS OF MAROC)', pluriel).
nombre_attendu('98C(DION\'S WIFE)', singulier).    nombre_attendu('82A(FILIPPO\'S SON)', singulier).
apostrophe_droite(M, N) :- atomic_list_concat(Morceaux, '’', M), atomic_list_concat(Morceaux, '\'', N).

test(branche_presente_et_conforme) :-
    findall(P, ( notation_attendue(N, L, Xs), pb_branche(N, L, Xs, P) ), Pbs), conclure(compilation, Pbs).
pb_branche(N, L, _, pas_de_branche(N, L)) :- \+ branche_compilee(N, L, _, _), !.
pb_branche(N, L, Xs, P) :-
    branche_compilee(N, L, Br, Qs), Br = relationnelle(_, _, _, _), pb_une(N, L, Xs, Br, Qs, P).
% les marques de P-2, toutes présentes ; en plus, seulement leurs graphies à apostrophe typographique (même mot)
pb_une(N, L, _, Br, _, marques(N, L, Ms)) :-
    findall(M, sous(relation(_, M, _), relation(_, _, _), Br), Ms0), sort(Ms0, Ms),
    marques_p2(L, Att0), sort(Att0, Att), maplist(apostrophe_droite, Ms, Ns0), sort(Ns0, Ns),
    ( Ns \== Att ; subtract(Att, Ms, Manque), Manque \== [] ).
pb_une(N, L, _, Br, _, nombre_de_la_notation(N, L, Nb, attendu(Att))) :-       % P-5 : SONS est un pluriel, WIFE un singulier
    nombre_attendu(N, Att), Br = relationnelle(_, r(Nb, _, _, _), _, _), Nb \== Att.
pb_une(N, L, Xs, Br, _, possesseur(N, L, Ks)) :-
    findall(Kq, ( sous(nom(_, Ks0), nom(_, _), Br), member(Kq, Ks0) ), Ks), \+ ( member(X, Xs), memberchk(X, Ks) ).
pb_une(N, L, _, Br, _, pas_de_type(N, L)) :- \+ sous(type(_, _), type(_, _), Br).
pb_une(N, L, _, _, Qs, pas_a_cote_du_nom(N, L)) :-
    \+ ( sous(ou(Bs), ou(_), Qs), member(nom(v(P), _), Bs), member(relationnelle(v(P), _, _, _), Bs) ).
% N4 : les variables propres à la branche n'apparaissent nulle part ailleurs dans la requête
pb_une(N, L, _, Br, requete(_, F), variable_partagee(N, L, V)) :-
    Br = relationnelle(v(P), _, _, _), variables(Br, Vs), member(V, Vs), V \== v(P),
    occurrences(V, F, NF), occurrences(V, Br, NB), NF > NB.
occurrences(V, T, N) :- aggregate_all(count, sous(V, V, T), N).

test(pas_de_branche_hors_nom_relationnel) :-
    assertion(once(branche_compilee('11I62(NOAH\'S SONS)', en, _, _))),      % jumeau : des branches existent
    assertion(compilee('11H(PETER)', en, _)),                                % et la notation témoin est bien compilée
    findall(L, branche_compilee('11H(PETER)', L, _, _), Ls), assertion(Ls == []).

% P-3 : martyr n'est pas déverbal ; founder, murderer, teacher le sont (aucune branche ne porte ces types)
test(deverbaux_exclus_martyr_garde) :-
    assertion(types_de_branche('11H(MARTYRS OF MAROC)'-en, _)),
    findall(N-W, ( types_de_branche(N, Ws), member(W, Ws), memberchk(W, [founder, murderer, teacher, follower, fondateur, meurtrier]) ), D),
    assertion(D == []).

:- end_tests(dr_compilation).

% la branche telle que la base la compile, sur les graphes de la couche 1a : protège contre une forme supposée fausse
:- begin_tests(dr_compilation_noyau, [condition(base_presente), setup(charger_compilees)]).

jouer_compilee(Faits, L, Qs, S, Hs) :-
    graphe(L, Faits, G), k_dr(clos, K), satisfaction:oublier_tables,
    appeler_optimise(K, G, Qs, L, resultat(S, Els, _)), preuves_de(Els, Ps),
    findall(H, ( member(Pr, Ps), hyps_de(Pr, H0), member(H, H0), relationnelle_hyp(H) ), Hs),
    statut_de_reference(K, G, Qs, L, SR), assertion(SR == S),
    forall(member(Pr, Ps), ( verifier_preuve(K, G, Qs, L, Pr, V), assertion(V == accepte) )).

test(c1_avec_la_requete_compilee) :-
    assertion(compilee('11I62(NOAH\'S SONS)', en, _)),
    compilee('11I62(NOAH\'S SONS)', en, Qs), base_noah(pl_def, F),
    jouer_compilee(F, en, Qs, S, Hs), assertion(S == etablie_sous_hypotheses), assertion(Hs \== []).
test(singulier_et_nu_avec_la_requete_compilee) :-
    compilee('11I62(NOAH\'S SONS)', en, Qs),
    base_noah(pl_def, F0), jouer_compilee(F0, en, Qs, _, H0), assertion(H0 \== []),
    forall(member(Pr, [sg_def, pl_nu]),
           ( base_noah(Pr, F), jouer_compilee(F, en, Qs, _, Hs), assertion(Hs == []) )).

:- end_tests(dr_compilation_noyau).

% =================================================================================================================
% Couche 2 : de bout en bout par commande.pl (§ 4, P-4 à P-7)
% =================================================================================================================

prerequis_commande :-
    base_presente,
    (   getenv('OEDIPAMAAS_UDPIPE', U), U \== '', access_file(U, execute), getenv('OEDIPAMAAS_MODELES', M), exists_directory(M) -> true
    ;   format(user_error, "commande : SAUTÉE (OEDIPAMAAS_UDPIPE ou OEDIPAMAAS_MODELES absent)~n", []), fail ).

% phrase(Id, Langue, Texte)
phrase_dr(sons_noah, en, "The sons of Noah.").
phrase_dr(three_sons, en, "Noah's three sons.").
phrase_dr(five_sons, en, "Noah's five sons.").
phrase_dr(three_sons_of, en, "Three sons of Noah.").
phrase_dr(beloved_sons, en, "Noah's beloved sons.").
phrase_dr(prophet_noah, en, "The sons of Prophet Noah.").
phrase_dr(building, en, "The sons of Noah building the ark.").
phrase_dr(martyrs_fr, fr, "Les cinq martyrs franciscains du Maroc.").
phrase_dr(martyrs_sans_numeral, fr, "Les martyrs franciscains du Maroc.").
phrase_dr(fils_noe_adj, fr, "Les fils bien-aimés de Noé.").
phrase_dr(wife_king, en, "The wife of King Dion.").
phrase_dr(femme_roi, fr, "La femme du roi Dion.").
phrase_dr(wife_earl, en, "The wife of Earl Dion.").           % résidu déclaré de P-4 : lu comme un titre
phrase_dr(son_king, en, "The son of King Filippo.").
phrase_dr(daughters_king, en, "The poor daughters of King Pandareus.").
phrase_dr(ham, en, "Ham, son of Noah.").
phrase_dr(and_lot, en, "The sons of Noah and Lot.").
phrase_dr(two_of, en, "Two of Noah's sons.").
phrase_dr(mil, en, "The mother-in-law of Dion.").
phrase_dr(orphans, en, "The orphans of Pandareus.").
phrase_dr(rose, en, "The sons of Rose Noah.").
phrase_dr(pierre_noe, fr, "Les fils de Pierre Noé.").
phrase_dr(grace, en, "The wife of Grace Dion.").
phrase_dr(webster, en, "The sons of Noah Webster.").
phrase_dr(adoptive, en, "The adoptive son of Filippo.").
phrase_dr(wife_of_son, en, "The wife of Noah's son.").
phrase_dr(campement, fr, "Campement de caïds (Maroc)").
phrase_dr(armes, fr, "aux armes de Philippe de Béthune").
phrase_dr(arcs, en, "Noah's Arcs").
phrase_dr(study, en, "A study of the daughters of Orion.").
phrase_dr(painting, en, "A painting of the daughters of Orion.").
phrase_dr(fils_filippo, fr, "Le fils de Filippo.").
phrase_dr(femme_fils, fr, "La femme du fils de Filippo.").

% une seule exécution de la commande pour tout le lot
sorties_dr(Docs) :- doc_memo(Docs, ok), !.
sorties_dr(Docs) :-
    base_dr(Base), aide_r:dossier_neuf(Dir),
    findall(_{id: IdS, texte: T, langue: LS, genre: "description"},
            ( phrase_dr(Id, L, T), atom_string(Id, IdS), atom_string(L, LS) ), Entrees),
    directory_file_path(Dir, 'entree.jsonl', E), aide_r:ecrire_entree(E, Entrees),
    directory_file_path(Dir, 'sortie.jsonl', S), aide_r:commande_pl(Cmd),
    aide_r:lancer(Cmd, ['--base', Base, '--entree', E, '--sortie', S], [], Exit, _, Err),
    (   Exit == 0 -> true ; throw(error(commande_en_echec(Exit, Err), _)) ),
    aide_r:lire_sorties(S, Lignes),
    findall(Id-D, ( member(D, Lignes), atom_string(Id, D.document) ), Docs0),
    length(Entrees, NE), length(Docs0, NS), assertion(NE =:= NS),
    Docs = Docs0, assertz(doc_memo(Docs, ok)).

doc(Id, D) :- sorties_dr(Docs), memberchk(Id-D, Docs).

relationnelle_texte(H) :- sub_string(H.contenu, 0, _, _, "designation_relationnelle_supposee(").
hyps_code(C, Hs) :-
    findall(H, ( member(H, C.hypotheses) ; member(P, C.satisfaction.preuves), member(H, P.hypotheses) ), Hs).
code_relationnel(D, N) :- member(C, D.codes), atom_string(N, C.notation), hyps_code(C, Hs), member(H, Hs), relationnelle_texte(H).

% désignée : la notation, conditionnelle, avec l'hypothèse relationnelle citant la clé, une preuve acceptée, jamais certifiée
pb_designee(Id, N, Cle, Pb) :-
    doc(Id, D),
    (   \+ ( member(C, D.codes), atom_string(N, C.notation) ) -> Pb = code_absent(Id, N)
    ;   member(C, D.codes), atom_string(N, C.notation), !, pb_code(Id, N, Cle, C, Pb) ).
pb_code(Id, N, _, C, Pb) :- C.satisfaction.statut \== "conditionnel", Pb = statut(Id, N, C.satisfaction.statut).
pb_code(Id, N, Cle, C, Pb) :-
    \+ ( member(P, C.satisfaction.preuves), member(H, P.hypotheses), relationnelle_texte(H), H.nature == "designation",
         sub_string(H.contenu, _, _, _, Cle), P.verificateur == "accepte" ),
    hyps_code(C, Hs), Pb = sans_preuve_relationnelle_acceptee(Id, N, Hs).
% jamais certifié : aucune preuve portant l'hypothèse relationnelle n'est certifiante, aucun code qui l'a n'est « etabli »
pb_certification(Id, Pb) :-
    doc(Id, D), member(C, D.codes), hyps_code(C, Hs), member(H, Hs), relationnelle_texte(H),
    (   C.satisfaction.statut == "etabli" -> Pb = etabli(Id, C.notation)
    ;   member(P, C.satisfaction.preuves), member(H2, P.hypotheses), relationnelle_texte(H2), P.certification.positive == true,
        Pb = certification(Id, C.notation) ).

designee(Id, N, Cle) :- ecarts_designee(Id, N, Cle, Pbs), conclure(Id, Pbs).
ecarts_designee(Id, N, Cle, Pbs) :-
    findall(P, pb_designee(Id, N, Cle, P), P1), findall(P, pb_certification(Id, P), P2), append(P1, P2, Pbs).
% non désignée, avec un jumeau désigné (le négatif n'est pas jugé seul)
non_designee(Id, Jumeau, NJ, CleJ) :- ecarts_non_designee(Id, Jumeau, NJ, CleJ, Pbs), conclure(Id, Pbs).
ecarts_non_designee(Id, Jumeau, NJ, CleJ, Pbs) :-
    findall(jumeau(P), pb_designee(Jumeau, NJ, CleJ, P), P1),
    doc(Id, D),
    findall(par_la_branche(Id, N), code_relationnel(D, N), P2),
    append(P1, P2, Pbs).
ecarts_sans_designation(Id, N, Pbs) :-
    doc(Id, D),
    findall(incomplet(Id), \+ ( D.complet == true, D.erreur == null ), P1),
    findall(par_la_branche(Id, M), code_relationnel(D, M), P2),
    findall(designation(Id, N, H), ( member(C, D.codes), atom_string(N, C.notation), hyps_code(C, Hs), member(H, Hs),
                                     H.nature == "designation" ), P3),
    append([P1, P2, P3], Pbs).
% sous fixme, plunit compte « passé » un test dont seule une assertion échoue : ces tests-là échouent franchement
sans_ecart(Id, Pbs) :- signaler(Id, Pbs), Pbs == [].

:- begin_tests(dr_commande_designees, [condition(prerequis_commande)]).

% § 9 : la branche est un chemin de plus, à côté de la jonction : la forme contiguë a aussi une preuve par la branche
test(sons_of_noah) :- designee(sons_noah, '11I62(NOAH\'S SONS)', "NOAH").
test(noahs_beloved_sons) :- designee(beloved_sons, '11I62(NOAH\'S SONS)', "NOAH").
% Q-1 : le numéral n'écarte pas une tête définie ; un cardinal douteux n'exclut pas
test(noahs_three_sons) :- designee(three_sons, '11I62(NOAH\'S SONS)', "NOAH").
test(noahs_five_sons) :- designee(five_sons, '11I62(NOAH\'S SONS)', "NOAH").
test(les_cinq_martyrs_franciscains_du_maroc) :- designee(martyrs_fr, '11H(MARTYRS OF MAROC)', "MARTYRS").
test(sons_of_prophet_noah) :- designee(prophet_noah, '11I62(NOAH\'S SONS)', "NOAH").
test(les_fils_bien_aimes_de_noe,
     [ fixme('hors lot (docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md, § 14), limite déclarée de l\'analyseur : « fils bien-aimés de Noé » est lu sans relation entre « fils » et « Noé »') ]) :-
    ecarts_designee(fils_noe_adj, '11I62(NOAH\'S SONS)', "NOAH", Pbs), sans_ecart(fils_noe_adj, Pbs).
test(les_martyrs_franciscains_du_maroc) :- designee(martyrs_sans_numeral, '11H(MARTYRS OF MAROC)', "MARTYRS").
test(wife_of_king_dion) :- designee(wife_king, '98C(DION\'S WIFE)', "DION").
test(femme_du_roi_dion) :- designee(femme_roi, '98C(DION\'S WIFE)', "DION").
test(wife_of_earl_dion_residu_declare) :- designee(wife_earl, '98C(DION\'S WIFE)', "DION").
test(son_of_king_filippo) :- designee(son_king, '82A(FILIPPO\'S SON)', "FILIPPO").
test(daughters_of_king_pandareus) :- designee(daughters_king, '95B(PANDAREUS\' DAUGHTERS)', "PANDAREUS").
test(sons_of_noah_building_the_ark,
     [ fixme('hors lot (docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md, § 14), limite déclarée de l\'analyseur : « building » est lu comme une entité') ]) :-
    ecarts_designee(building, '11I62(NOAH\'S SONS)', "NOAH", Pbs), sans_ecart(building, Pbs).
% §§ 9 à 11 : une étude ou un tableau n'écarte pas
test(a_study_of_the_daughters_of_orion) :- designee(study, '95B(ORION\'S DAUGHTERS)', "ORION").
test(a_painting_of_the_daughters_of_orion) :- designee(painting, '95B(ORION\'S DAUGHTERS)', "ORION").
test(le_fils_de_filippo) :- designee(fils_filippo, '82A(FILIPPO\'S SON)', "FILIPPO").

:- end_tests(dr_commande_designees).

:- begin_tests(dr_commande_non_designees, [condition(prerequis_commande)]).

test(ham_son_of_noah) :- non_designee(ham, beloved_sons, '11I62(NOAH\'S SONS)', "NOAH").
test(sons_of_noah_and_lot) :- non_designee(and_lot, beloved_sons, '11I62(NOAH\'S SONS)', "NOAH").
test(two_of_noahs_sons) :- non_designee(two_of, beloved_sons, '11I62(NOAH\'S SONS)', "NOAH").
test(three_sons_of_noah_indefini) :- non_designee(three_sons_of, three_sons, '11I62(NOAH\'S SONS)', "NOAH").
% § 9 : la jonction de R-P v3 est rétablie et garde ses limites déclarées : elle désigne encore, comme hypothèse, la
% coordination et « adoptive son » (sans aucune preuve par la branche : voir les tests ci-dessus).
% Le partitif n'en est plus (docs/CAMPAGNE_B_RP.md, § 7.5, 1er janvier) : « la jonction n'a pas lieu si la tête, dans le
% texte, est au singulier ou prise dans un **partitif** » ; I-P7 : un tel texte « ne la désigne ni par la jonction ni par
% la branche ». « Two of Noah's sons » : aucune désignation de la notation, sur un document complet.
test(la_jonction_garde_ses_limites) :-
    findall(P, ( member(Id-N, [and_lot-'11I62(NOAH\'S SONS)', adoptive-'82A(FILIPPO\'S SON)']),
                 pb_jonction(Id, N, P) ), Pbs1),
    ecarts_sans_designation(two_of, '11I62(NOAH\'S SONS)', Pbs2),
    append(Pbs1, Pbs2, Pbs),
    conclure(jonction_limites, Pbs).
pb_jonction(Id, N, sans_jonction(Id, N)) :-
    doc(Id, D),
    \+ ( member(C, D.codes), atom_string(N, C.notation), C.satisfaction.statut == "conditionnel", hyps_code(C, Hs),
          member(H, Hs), H.nature == "designation", sub_string(H.contenu, 0, _, _, "designation_supposee("),
          sous_chaine_de_la_notation(N, H.contenu) ).
% une hypothèse qui cite le nom relationnel de la notation (entre parenthèses), quelle que soit sa forme
sous_chaine_de_la_notation('11I62(NOAH\'S SONS)', C) :- contient_une(C, ["NOAH\\'S SONS", "SONS OF NOAH"]).
sous_chaine_de_la_notation('82A(FILIPPO\'S SON)', C) :- contient_une(C, ["FILIPPO\\'S SON", "SON OF FILIPPO"]).
contient_une(C, Ks) :- member(K, Ks), sub_string(C, _, _, _, K), !.
test(mother_in_law_of_dion) :- non_designee(mil, wife_king, '98C(DION\'S WIFE)', "DION").
test(orphans_of_pandareus) :- non_designee(orphans, daughters_king, '95B(PANDAREUS\' DAUGHTERS)', "PANDAREUS").
test(sons_of_rose_noah) :- non_designee(rose, prophet_noah, '11I62(NOAH\'S SONS)', "NOAH").
% I-P6 (docs/CAMPAGNE_B_RP.md, § 7.2) : ni par la branche, ni par aucune désignation de la notation ; document complet,
% pour que l'absence ne vienne pas d'une analyse interrompue
test(les_fils_de_pierre_noe) :-
    ecarts_sans_designation(pierre_noe, '11I62(NOAH\'S SONS)', Pbs), conclure(pierre_noe, Pbs).
% son jumeau positif : lui seul échoue par l'analyseur
test(les_fils_de_pierre_noe_jumeau_positif,
     [ fixme('hors lot (docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md, § 14), limite déclarée de l\'analyseur : le jumeau positif « fils bien-aimés de Noé » est lu sans relation entre « fils » et « Noé »') ]) :-
    ecarts_designee(fils_noe_adj, '11I62(NOAH\'S SONS)', "NOAH", Pbs), sans_ecart(fils_noe_adj, Pbs).
test(wife_of_grace_dion) :- non_designee(grace, wife_king, '98C(DION\'S WIFE)', "DION").
test(sons_of_noah_webster) :- non_designee(webster, prophet_noah, '11I62(NOAH\'S SONS)', "NOAH").
test(adoptive_son_of_filippo) :- non_designee(adoptive, son_king, '82A(FILIPPO\'S SON)', "FILIPPO").
test(wife_of_noahs_son) :- non_designee(wife_of_son, wife_king, '98C(DION\'S WIFE)', "DION").
% § 11 : « femme » est un nom de personne : « fils » n'est pas la figure codée
test(la_femme_du_fils_de_filippo) :- non_designee(femme_fils, fils_filippo, '82A(FILIPPO\'S SON)', "FILIPPO").

% les trois faux du banc : ni par la branche, ni par aucune désignation de la notation fautive
faux(campement, martyrs_sans_numeral, '11H(MARTYRS OF MAROC)', '11H(MARTYRS OF MAROC)', "MARTYRS").
faux(armes, son_king, '82A(FILIPPO\'S SON)', '82A(FILIPPO\'S SON)', "FILIPPO").
faux(arcs, prophet_noah, '11I62(NOAH\'S SONS)', '11I62(NOAH\'S SONS)', "NOAH").

test(les_trois_faux_du_banc) :-
    forall(faux(Id, J, NF, NJ, CleJ),
           ( non_designee(Id, J, NJ, CleJ),
             doc(Id, D), findall(H, ( member(C, D.codes), atom_string(NF, C.notation), hyps_code(C, Hs), member(H, Hs),
                                      H.nature == "designation" ), Fx),
             assertion(Fx == []) )).

:- end_tests(dr_commande_non_designees).

% § 12, défaut bloquant : une exécution à part, pour qu'un débordement ne masque pas les autres tests
:- begin_tests(dr_commande_sans_debordement, [condition(prerequis_commande)]).
test(porte_de_la_maison_de_noe, [forall(member(Id-L-T, [porte-"fr"-"La porte de la maison de Noé.",
                                                        regle-"fr"-"La règle de saint Benoît."]))]) :-
    base_dr(Base), aide_r:dossier_neuf(Dir), atom_string(Id, IdS),
    directory_file_path(Dir, 'entree.jsonl', E), aide_r:ecrire_entree(E, [_{id: IdS, texte: T, langue: L, genre: "description"}]),
    directory_file_path(Dir, 'sortie.jsonl', S), aide_r:commande_pl(Cmd),
    aide_r:lancer(Cmd, ['--base', Base, '--entree', E, '--sortie', S], [], Exit, _, Err),
    ( Exit == 0 -> true ; format(user_error, "~w : code ~w~n~s~n", [Id, Exit, Err]) ),
    assertion(Exit == 0),
    aide_r:lire_sorties(S, [D]),
    assertion(D.complet == true), assertion(D.erreur == null).
:- end_tests(dr_commande_sans_debordement).
