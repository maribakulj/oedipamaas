/*  R-J (D1c) : tests de l'amendement v2 (§ 7) et des décisions du § 8.

    SPÉCIFICATION (fait foi) : SPEC_D1C.md, lot 1 bis de la campagne B. Ce fichier complète
    test_d1c_noms_joints_spec.pl (v1, §§ 1 à 4), qu'il ne modifie pas. Les valeurs attendues viennent des §§ 7 et 8 (et
    du § 1 pour la règle) et du § 9 de docs/CAMPAGNE_B_D1C.md, qui fixe la lecture de la source (2) du § 7 : titres de
    saint seuls ; jamais de la sortie du moteur. Le « titre de saint au sens de A3 » est lu dans
    docs/CAMPAGNE_B_LOT1.md (amendements v3 et v4 : « (St) », « (St.) », « (Ste) », « (Sts) » et leurs variantes,
    « (Saint) », « San », « Santa »).

    INTERFACE supposée (celle du fichier v1) : noms_joints:cles_des_noms_joints/1, noms_joints:ecrire_noms_joints/2 ;
    le fichier écrit se charge comme module noms_joints_index (nom_joint/1) ; lecture par interpretation:interpreter/5 ;
    commande par socle/commande.pl (--base, --texte, --langue).

    Les lexiques des groupes de lecture passent par la CONSTRUCTION puis le chargement du fichier écrit quand la règle
    testée porte sur les clés (’) ; ailleurs ils sont posés à la main, comme en v1.

    Non fixé par la spécification, donc non asserté ici (voir le rapport du testeur) : notations à parenthèses qui ne
    nomment pas une personne (83(…), 73D82(…), 25F35(…)) ; « B de C » quand « A de B » n'est pas au lexique ;
    article en capitale.

    Environnement : OEDIPAMAAS_BASE, une base COMPLÈTE (iconclass.qlf, wordnet.qlf ; index pour le groupe de la
    commande) ; la base d'extraits de la CI ne suffit pas (Iconclass et WordNet réduits),
    OEDIPAMAAS_UDPIPE et OEDIPAMAAS_MODELES, LANG en UTF-8. Un groupe sauté l'écrit sur la sortie d'erreur.

    GÉNÉRATEURS : graine fixée 20261223 ; graine variable : OEDIPAMAAS_GRAINE_D1C=<entier>.

    Lancement (depuis tests/plunit) : swipl -g run_tests -t halt test_d1c_noms_joints_spec_v2.pl  */
:- use_module('../../oedipamaas/socle/interpretation').
:- use_module('../../oedipamaas/socle/noms_propres').
:- use_module('../../oedipamaas/socle/noms_joints', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(yall)).
:- use_module(library(process)).
:- use_module(library(filesex)).
:- use_module(library(readutil)).
:- encoding(utf8).
:- set_prolog_flag(encoding, utf8).

% le dossier du socle, résolu au chargement (indépendant du dossier courant)
:- dynamic socle/1.
:- prolog_load_context(directory, D), atom_concat(D, '/../../oedipamaas/socle', S), assertz(socle(S)).
module_du_socle(Nom) :- socle(S), directory_file_path(S, Nom, F), use_module(F, []).

% ===================================================================================================================
% Outils : analyse fabriquée, lecture, lexiques
% ===================================================================================================================

% j(Forme, Lemme, Categorie, Tete, Relation) ; colle(J) : collé au précédent (élision)
analyse(Jetons, Texte, [phrase(Mots)]) :- fabriquer(Jetons, 1, "", Texte, Mots).

fabriquer([], _, T, T, []).
fabriquer([X|Xs], I, T0, T, [mot(I, Fo, Le, C, [], H, R, D, F)|Ms]) :-
    (   X = colle(j(Fo, Le, C, H, R)) -> Sep = "" ; X = j(Fo, Le, C, H, R), Sep = " " ),
    (   T0 == "" -> T1 = "" ; string_concat(T0, Sep, T1) ),
    string_length(T1, D), string_concat(T1, Fo, T2), string_length(T2, F),
    I1 is I + 1,
    fabriquer(Xs, I1, T2, T, Ms).

lire(L, Jetons, Faits) :- analyse(Jetons, T, Ph), interpretation:interpreter(T, L, description, Ph, Faits).

noms(Faits, Ks) :- findall(K, ( member(nom(_, _, N, _), Faits), normaliser_nom(N, K) ), L), msort(L, Ks).
noms_ecrits(Faits, Ns) :- findall(N, member(nom(_, _, N, _), Faits), L), msort(L, Ns).

retirer_lexique :-
    (   current_predicate(noms_joints_index:nom_joint/1) -> abolish(noms_joints_index:nom_joint/1) ; true ).

% lexique posé à la main (clés normalisées par la clé v1, § 1)
:- meta_predicate avec_lexique(+, 0).
avec_lexique(Cles, But) :-
    maplist(normaliser_nom, Cles, Ks0), sort(Ks0, Ks),
    setup_call_cleanup(
        ( retirer_lexique, dynamic(noms_joints_index:nom_joint/1),
          forall(member(K, Ks), assertz(noms_joints_index:nom_joint(K))) ),
        once(But),
        retirer_lexique).

lire_avec(L, Jetons, Cles, Faits) :- avec_lexique(Cles, lire(L, Jetons, Faits)).

% le fichier de lexique écrit par la construction, chargé tel quel
:- meta_predicate avec_fichier(+, 0).
avec_fichier(Chemin, But) :-
    retirer_lexique,
    setup_call_cleanup(
        load_files(Chemin, [if(true)]),
        once(But),
        ( unload_file(Chemin), retirer_lexique )).

% ===================================================================================================================
% Outils : construction du lexique depuis un Iconclass donné en faits
% ===================================================================================================================

base_la :- getenv('OEDIPAMAAS_BASE', B), directory_file_path(B, 'iconclass.qlf', F), exists_file(F),
    directory_file_path(B, 'wordnet.qlf', W), exists_file(W).

:- dynamic wordnet_pret/0.
preparer_wordnet :- wordnet_pret, !.
preparer_wordnet :-
    getenv('OEDIPAMAAS_BASE', B), directory_file_path(B, 'wordnet.qlf', F),
    load_files(F, [redefine_module(true)]),
    module_du_socle(morphologie),
    morphologie:indexer, assertz(wordnet_pret).

charger_faits(Faits) :-
    decharger,
    forall(member(P, [n/1, enfant/3, libelle/3, mot_cle/3, renvoi/2, equivalent/2, famille_cle/2, suffixe_cle/3,
                      libelle_cle/4, mot_cle_cle/4, renvoi_mot/4, libelle_hors_arbre/3]),
           ( P = N/A, dynamic(iconclass:N/A) )),
    forall(member(F, Faits), assertz(iconclass:F)),
    abolish_all_tables.
decharger :-
    forall(( member(N/A, [n/1, enfant/3, libelle/3, mot_cle/3]), current_predicate(iconclass:N/A) ),
           ( functor(H, N, A), retractall(iconclass:H) )),
    abolish_all_tables.

charger_base :-
    getenv('OEDIPAMAAS_BASE', B), directory_file_path(B, 'iconclass.qlf', F),
    decharger, load_files(F, [redefine_module(true)]), abolish_all_tables.

nouveau_chemin(Chemin) :- tmp_file(noms_joints_v2, Base), atom_concat(Base, '_index.pl', Chemin).

% écrit le lexique des faits chargés ; AUCUNE erreur n'est rattrapée (§ 7 : un lexique vide est écrit sans erreur)
ecrire_lexique(Chemin) :-
    noms_joints:cles_des_noms_joints(Cles), noms_joints:ecrire_noms_joints(Chemin, Cles).

construire(Faits, Chemin, Cles) :-
    preparer_wordnet, charger_faits(Faits), nouveau_chemin(Chemin),
    ecrire_lexique(Chemin), cles_du_fichier(Chemin, Cles), decharger.

cles_du_fichier(Chemin, Ks) :-
    setup_call_cleanup(open(Chemin, read, S, [encoding(utf8)]), cles(S, L), close(S)),
    sort(L, Ks).
cles(S, L) :-
    read_term(S, T, []),
    (   T == end_of_file -> L = []
    ;   T = nom_joint(K) -> L = [K|R], cles(S, R)
    ;   cles(S, L)
    ).

% ===================================================================================================================
% Un petit Iconclass : gabarits et libellés copiés de la ressource ; une notation à nom est enfant de son gabarit
% ===================================================================================================================

gabarit('11H', 'male saints (with NAME)').
gabarit('11HH', 'female saints (with NAME)').
gabarit('11I62', 'male persons from the Old Testament (with NAME) (not in biblical context)').
gabarit('11I72', 'male persons from the New Testament (with NAME) (not in biblical context)').
gabarit('82A', 'male literary characters (with NAME)').
gabarit('82AA', 'female literary characters (with NAME)').
gabarit('83', '(scenes from) specific works of literature (with AUTHOR, Title)').
gabarit('95A', 'the Greek heroic legends (II): heroes (with NAME)').
gabarit('95B', 'the Greek heroic legends (II): heroines (with NAME)').
gabarit('96C', 'heroes, male characters from the legendary origins of Rome (with NAME)').
gabarit('98B', 'male persons from classical history (with NAME)').
gabarit('98C', 'female persons from classical history (with NAME)').

notation_de(N, G) :- gabarit(G, _), atom_concat(G, '(', P), sub_atom(N, 0, _, _, P), !.

% monde(+NotationsEtMotsCles, -Faits) : ajoute gabarits, libellés et rattachements
monde(Fs, Tous) :-
    findall(F, ( gabarit(G, T), atom_concat(G, '(...)', Gab),
                 member(F, [n(G), n(Gab), enfant(G, Gab, 0), libelle(Gab, en, T)]) ), Gs),
    findall(F, ( nth1(I, Fs, n(N)),
                 (   notation_de(N, G), atom_concat(G, '(...)', Gab), N \== Gab
                 ->  member(F, [enfant(Gab, N, I), libelle(N, en, N)])
                 ;   F = libelle(N, en, N) ) ), Es),
    append([Gs, Fs, Es], Tous).

% des individus : § 7, source (1), le nom entre parenthèses ; § 7, source (2), mots clés « Nom (titre) » en/fr
individus([ n('11H(JOSEPH OF ARIMATHAEA)'), n('11HH(JOAN OF ARC)'), n('11I62(ELI DA COSTA)'), n('11I72(SIMON DU PONT)'),
            n('82A(AMADIS DE GAULA)'), n('82AA(LADY OF VERGI)'), n('95A(GLAUCUS, SON OF MINOS)'),
            n('95B(AEDON, WIFE OF ZETHUS)'), n('96C(LAUSUS DI ALBA)'), n('98B(MARCUS VAN TEST)'),
            n('98C(LIVIA VON TEST)'),
            n('11H(LOUIS OF TOULOUSE)'),
            mot_cle('11H(LOUIS OF TOULOUSE)', fr, 'Louis d\'Anjou (St)'),
            mot_cle('11H(LOUIS OF TOULOUSE)', en, 'Franciscans'),
            n('11H(LOUIS OF TOULOUSE)1'),                                   % sous-notation : porte aussi le nom
            mot_cle('11H(LOUIS OF TOULOUSE)1', fr, 'Louis de Marseille (St)'),
            mot_cle('11HH(JOAN OF ARC)', fr, 'Jeanne d’Arc (Ste)'),
            mot_cle('11H(JOSEPH OF ARIMATHAEA)', fr, 'Joseph d\'Arimathie (St)'),
            mot_cle('11H(JOSEPH OF ARIMATHAEA)', en, 'Holy Grail')
          ]).

% A3 : les titres de saint et leurs variantes, un nom distinct par titre
titre('St'). titre('St.'). titre('Ste'). titre('Ste.'). titre('Sts'). titre('Saint'). titre('Sainte'). titre('San').
titre('Santa').

mot_titre(Titre, N, Mc, K) :-
    format(atom(Nom), "Alix de Ville~w", [N]), format(atom(Mc), "~w (~w)", [Nom, Titre]), normaliser_nom(Nom, K).

% des mots clés et des noms qui ne doivent pas entrer (§ 7 : « de ces notations seulement », titre de saint)
non_individus([ n('43A1221'),                                              % aucune parenthèse : pas un individu
                mot_cle('43A1221', fr, 'Nef des fous (la)'),
                mot_cle('43A1221', fr, 'Guy de la Nef (St)'),              % même avec un titre de saint
                n('11H'),
                mot_cle('11H', fr, 'Marc de Ville (St)'),
                mot_cle('11H(...)', en, 'Paul of Gabarit (St.)'),          % « (...) » n'est pas un nom
                n('11I62(NOAH\'S SONS)'),                                  % groupe de personnes
                mot_cle('11I62(NOAH\'S SONS)', fr, 'fils de Noé (les)'),
                n('83(SHAKESPEARE, Midsummernight\'s Dream)'),
                mot_cle('83(SHAKESPEARE, Midsummernight\'s Dream)', fr, 'Songe d\'une nuit d\'été (le)'),
                n('83(BRANT, Ship of Fools)'),
                mot_cle('83(BRANT, Ship of Fools)', fr, 'Nef des fous (la)'),
                n('11H(PETER NOLASCO)'),
                mot_cle('11H(PETER NOLASCO)', fr, 'Frères de la Merci (order)')
              ]).

groupes([ n('11H(MARTYRS OF SEBASTE, FORTY)'),
          mot_cle('11H(MARTYRS OF SEBASTE, FORTY)', fr, 'Martyrs de Sebaste'),          % pas de rôle
          mot_cle('11H(MARTYRS OF SEBASTE, FORTY)', en, 'Sebaste (Forty Martyrs of)'),
          n('11H(SEVEN SLEEPERS)'),
          mot_cle('11H(SEVEN SLEEPERS)', fr, 'Dormants d\'Éphèse (Sts)'),
          n('11H(COSMAS & DAMIAN)')
        ]).

lexique_du_monde(Parties, Ks) :-
    append(Parties, Fs), monde(Fs, Tous), construire(Tous, Chemin, Ks), delete_file(Chemin).

attendus_individus([ 'JOSEPH OF ARIMATHAEA', 'JOAN OF ARC', 'ELI DA COSTA', 'SIMON DU PONT', 'AMADIS DE GAULA',
                     'LADY OF VERGI', 'GLAUCUS, SON OF MINOS', 'AEDON, WIFE OF ZETHUS', 'LAUSUS DI ALBA',
                     'MARCUS VAN TEST', 'LIVIA VON TEST', 'LOUIS OF TOULOUSE' ]).

:- (   base_la -> true
   ;   format(user_error, "d1c_v2 : groupes de construction sautes (OEDIPAMAAS_BASE absente)~n", []) ).

:- begin_tests(d1c_v2_individus, [condition(base_la)]).

test(nom_entre_parentheses, [forall((attendus_individus(L), member(K, L)))]) :-
    individus(Is), lexique_du_monde([Is], Ks), assertion(memberchk(K, Ks)).

test(mots_cles_des_individus_avec_titre) :-
    individus(Is), lexique_du_monde([Is], Ks),
    forall(member(K, ['LOUIS D\'ANJOU', 'LOUIS DE MARSEILLE', 'JOSEPH D\'ARIMATHIE']), assertion(memberchk(K, Ks))).

test(chaque_titre_de_saint, [forall((titre(T)))]) :-
    mot_titre(T, 7, Mc, K),
    lexique_du_monde([[n('11H(ALIX)'), mot_cle('11H(ALIX)', fr, Mc)]], Ks),
    assertion(Ks == [K]).

% § 9 (qui fixe la lecture du § 7, source (2)) : « seuls les mots clés en/fr « Nom (X) » d'une notation d'individu dont
% le rôle X est un titre de saint (A3) entrent au lexique » ; « (King) », « (roi) » ne sont pas des titres de saint : la
% clé n'entre PAS. Les deux mots clés existent tels quels dans la ressource sur des notations de 95B(THEONOE).
% Ancien attendu (§ 7 lu « titre de saint OU rôle de personne »), retiré par le § 9, gardé pour mémoire :
%   assertion(Ks == [K]), avec K = 'ICARUS OF CARIA' (en) et 'ICARE DE CARIE' (fr).
test(role_de_personne_hors_titre_de_saint, [forall(member(L-Mc, [en-'Icarus of Caria (King)',
                                                                fr-'Icare de Carie (roi)']))]) :-
    lexique_du_monde([[n('95B(THEONOE)'), mot_cle('95B(THEONOE)', L, Mc)]], Ks), assertion(Ks == []).

test(meme_nom_avec_titre_de_saint_entre,             % § 9, positif en regard : c'est bien le rôle qui exclut
     [forall(member(L-Mc-K, [en-'Icarus of Caria (St.)'-'ICARUS OF CARIA',
                             fr-'Icare de Carie (St)'-'ICARE DE CARIE']))]) :-
    lexique_du_monde([[n('95B(THEONOE)'), mot_cle('95B(THEONOE)', L, Mc)]], Ks), assertion(Ks == [K]).

% § 9, troisième clé citée, rôle « la » : seul le nom entre parenthèses de la notation (source (1)) entre
test(role_article_hors_titre_de_saint) :-
    lexique_du_monde([[n('82AA(LADY OF VERGI)'),
                       mot_cle('82AA(LADY OF VERGI)', fr, 'Chastelaine de Vergi (la)')]], Ks),
    assertion(Ks == ['LADY OF VERGI']).

test(exclusion_des_mots_cles_d_autres_notations,
     [forall(member(K, ['FILS DE NOE', 'NEF DES FOUS', 'SONGE D\'UNE NUIT D\'ETE', 'GUY DE LA NEF', 'MARC DE VILLE',
                        'PAUL OF GABARIT', 'FRERES DE LA MERCI']))]) :-
    individus(Is), non_individus(Ns), lexique_du_monde([Is, Ns], Ks), assertion(\+ memberchk(K, Ks)).

test(les_non_individus_n_ajoutent_rien) :-           % hors les deux noms d'auteur/titre, sans particule entre parenthèses
    individus(Is), non_individus(Ns),
    lexique_du_monde([Is], K1), lexique_du_monde([Is, Ns], K2), assertion(K1 == K2).

test(role_qui_n_est_ni_titre_ni_personne, [forall(member(R, ['symbol', 'scene', 'sword', 'story']))]) :-
    format(atom(Mc), "Alix de Ville (~w)", [R]),
    lexique_du_monde([[n('11H(ALIX)'), mot_cle('11H(ALIX)', fr, Mc)]], Ks), assertion(Ks == []).

test(meme_mot_cle_sur_un_individu_entre) :-          % positif en regard : c'est bien la notation qui exclut
    lexique_du_monde([[n('43A1221'), mot_cle('43A1221', fr, 'Guy de la Nef (St)')]], K0),
    lexique_du_monde([[n('11H(GUY)'), mot_cle('11H(GUY)', fr, 'Guy de la Nef (St)')]], K1),
    assertion(K0 == []), assertion(K1 == ['GUY DE LA NEF']).

test(groupe_nom_entre_parentheses) :-                % un groupe de personnes à nom entre parenthèses
    groupes(G), lexique_du_monde([G], Ks),
    assertion(memberchk('MARTYRS OF SEBASTE, FORTY', Ks)), assertion(memberchk('DORMANTS D\'EPHESE', Ks)).

test(groupe_mots_cles_sans_titre_exclus) :-
    groupes(G), lexique_du_monde([G], Ks),
    assertion(\+ memberchk('MARTYRS DE SEBASTE', Ks)), assertion(\+ memberchk('SEBASTE', Ks)),
    assertion(\+ memberchk('COSMAS & DAMIAN', Ks)),
    assertion(Ks == ['DORMANTS D\'EPHESE', 'MARTYRS OF SEBASTE, FORTY']).

:- end_tests(d1c_v2_individus).

% ===================================================================================================================
% § 7 sur la ressource réelle
% ===================================================================================================================

lexique_reel(Ks) :-
    preparer_wordnet, charger_base, nouveau_chemin(C), ecrire_lexique(C), cles_du_fichier(C, Ks), delete_file(C).

famille_de_personnes(F) :-
    member(F, ['11H(', '11HH(', '11I62(', '11I63(', '11I72(', '11I73(', '82A(', '82AA(', '95A(', '95B(', '96C(', '96D(',
               '98B(', '98C(']).

parenthese(N, Nom) :-
    once(( sub_atom(N, B, 1, _, '('), B1 is B + 1, sub_atom(N, E, 1, _, ')'), E > B1 )),
    L is E - B1, sub_atom(N, B1, L, _, Nom), Nom \== '...', \+ sub_atom(Nom, 0, 1, _, '+').

particule_entre_deux_mots(K) :-
    atomic_list_concat([_|Suite], ' ', K),
    append(_, [M|Apres], Suite),
    (   memberchk(M, ['OF', 'DE', 'D\'', 'D’', 'DU', 'DES', 'VON', 'VAN', 'DA', 'DI']), Apres \== [] -> true
    ;   ( atom_concat('D\'', R, M) ; atom_concat('D’', R, M) ), R \== ''
    ), !.

% clé de consultation : ’ ramenée à ' (§ 7) ; on compare les ensembles après ce repli des deux côtés
droit(K0, K) :- atomic_list_concat(P, '’', K0), atomic_list_concat(P, '\'', K).
droits(Ks0, Ks) :- maplist(droit, Ks0, Ks1), sort(Ks1, Ks).

mc_nom_tous(N, Nom, Role) :-
    iconclass:mot_cle(N, L, M), memberchk(L, [en, fr]), sub_atom(M, _, _, _, ' ('),
    noms_propres:tete_mot_cle(M, Nom), once(sub_atom(M, B, _, _, ' (')), sub_atom(M, B, _, 0, Role).

:- begin_tests(d1c_v2_base, [condition(base_la)]).

test(noms_entre_parentheses_de_toutes_les_personnes) :-
    lexique_reel(Ks0), droits(Ks0, Ks), charger_base,
    findall(K, ( famille_de_personnes(F), iconclass:n(N), sub_atom(N, 0, _, _, F), parenthese(N, Nom),
                 normaliser_nom(Nom, K0), particule_entre_deux_mots(K0), droit(K0, K) ), L), sort(L, E),
    assertion(E \== []), subtract(E, Ks, Manquent), assertion(Manquent == []).

test(mots_cles_de_saints_avec_titre) :-
    lexique_reel(Ks0), droits(Ks0, Ks), charger_base,
    findall(K, ( member(F, ['11H(', '11HH(']), iconclass:n(N), sub_atom(N, 0, _, _, F), mc_nom_tous(N, Nom, Role),
                 memberchk(Role, [' (St)', ' (St.)', ' (Ste)', ' (Sts)']),
                 normaliser_nom(Nom, K0), particule_entre_deux_mots(K0), droit(K0, K) ), L), sort(L, E),
    assertion(E \== []), subtract(E, Ks, Manquent), assertion(Manquent == []).

test(toute_cle_vient_d_une_notation_a_parentheses) :-     % borne large, indépendante des points ambigus
    lexique_reel(Ks0), droits(Ks0, Ks), charger_base,
    findall(K, ( iconclass:n(N), parenthese(N, Nom), normaliser_nom(Nom, K0), droit(K0, K) ), L1),
    findall(K, ( iconclass:mot_cle(N, _, _), once(parenthese(N, _)), mc_nom_tous(N, Nom, _),
                 normaliser_nom(Nom, K0), droit(K0, K) ), L2),
    append(L1, L2, L), sort(L, E), subtract(Ks, E, EnTrop), assertion(EnTrop == []).

test(exemples_exclus_du_paragraphe_7,
     [forall(member(K, ['FILS DE NOE', 'NEF DES FOUS', 'SONGE D\'UNE NUIT D\'ETE']))]) :-
    lexique_reel(Ks0), droits(Ks0, Ks), assertion(\+ memberchk(K, Ks)).

test(homonyme_de_la_revue_present) :-                % « Louis d'Anjou (St) », mot clé de 11H(LOUIS OF TOULOUSE)
    lexique_reel(Ks), assertion(memberchk('LOUIS D\'ANJOU', Ks)).

:- end_tests(d1c_v2_base).

% ===================================================================================================================
% § 7 : lexique vide valide ; lexique absent = erreur
% ===================================================================================================================

nom_d(A, C, LC, B, [j(A, A, 'PROPN', 0, root), j(C, LC, 'ADP', 3, case), colle(j(B, B, 'PROPN', 1, nmod)),
                    j(".", ".", 'PUNCT', 1, punct)]).
nom_de(A, C, LC, B, [j(A, A, 'PROPN', 0, root), j(C, LC, 'ADP', 3, case), j(B, B, 'PROPN', 1, nmod),
                     j(".", ".", 'PUNCT', 1, punct)]).

sans_particule([ n('11H(JOSEPH)'), mot_cle('11H(JOSEPH)', fr, 'Joseph (St)') ]).

lecture_vide_fichier(Faits, Jetons, L, Fs) :-
    monde(Faits, Tous), construire(Tous, Chemin, Cles), assertion(Cles == []),
    avec_fichier(Chemin, ( assertion(current_predicate(noms_joints_index:nom_joint/1)), lire(L, Jetons, Fs) )),
    delete_file(Chemin).

sans_lexique_lit(L, J, R) :-
    retirer_lexique, catch(( lire(L, J, F) -> R = lu(F) ; R = echec ), E, R = erreur(E)).

explicite(erreur(E)) :- format(string(S), "~q", [E]),
    once(( sub_string(S, _, _, _, "noms_joints") ; sub_string(S, _, _, _, "nom_joint")
         ; sub_string(S, _, _, _, "lexique") )).

:- begin_tests(d1c_v2_vide_absent, [cleanup(retirer_lexique)]).

test(iconclass_sans_nom_a_particule_ecrit_et_lu, [condition(base_la)]) :-
    sans_particule(F), nom_de("Joseph", "of", "of", "Arimathaea", J),
    lecture_vide_fichier(F, J, en, Fs), noms(Fs, Ks), assertion(Ks == ['ARIMATHAEA', 'JOSEPH']).

test(iconclass_sans_aucune_notation_a_nom, [condition(base_la)]) :-          % limite
    nom_d("Sacrifice", "d'", "de", "Isaac", J),
    lecture_vide_fichier([], J, fr, Fs), noms(Fs, Ks), assertion(Ks == ['ISAAC', 'SACRIFICE']).

test(absent_erreur_au_premier_candidat, [forall(member(P, ["of", "de", "von"]))]) :-
    nom_de("Alix", P, P, "Brun", J), sans_lexique_lit(fr, J, R), assertion(explicite(R)).

test(absent_sans_candidat_lecture_acceptee) :-       % limite du § 7 : l'erreur vient « au premier candidat »
    J = [j("Alix", "Alix", 'PROPN', 0, root), j("with", "with", 'ADP', 3, case), j("Brun", "Brun", 'PROPN', 1, nmod),
         j(".", ".", 'PUNCT', 1, punct)],
    sans_lexique_lit(en, J, R), assertion(R = lu(_)),
    R = lu(F), lire_avec(en, J, [], F0), assertion(F == F0).

test(absent_jonction_par_titre_sans_consultation) :-  % § 1 : le titre suffit, le lexique n'est pas consulté
    J = [j("Saint", "Saint", 'PROPN', 0, root), j("Catherine", "Catherine", 'PROPN', 1, flat),
         j("of", "of", 'ADP', 4, case), j("Siena", "Siena", 'PROPN', 2, nmod), j(".", ".", 'PUNCT', 1, punct)],
    sans_lexique_lit(en, J, R), assertion(R = lu(_)), R = lu(F), noms(F, Ks), assertion(Ks == ['CATHERINE OF SIENA']).

:- end_tests(d1c_v2_vide_absent).

% -- la commande exige le lexique au chargement (§ 7) ---------------------------------------------------------------

commande_possible :-
    getenv('OEDIPAMAAS_BASE', B), getenv('OEDIPAMAAS_UDPIPE', _), getenv('OEDIPAMAAS_MODELES', _),
    forall(member(F, ['noms_joints_index.pl', 'requetes_index.pl', 'iconclass.qlf']),
           ( directory_file_path(B, F, C), exists_file(C) )).

% une copie de la base faite de liens (les deux fichiers que la commande peut régénérer sont copiés)
copie_de_base(Sauf, D) :-
    getenv('OEDIPAMAAS_BASE', B), tmp_file(base_d1c_v2, D), make_directory(D),
    directory_files(B, Fs),
    forall(( member(F, Fs), \+ memberchk(F, ['.', '..']), \+ memberchk(F, Sauf) ),
           ( directory_file_path(B, F, Src), directory_file_path(D, F, Dst),
             (   sub_atom(F, 0, _, _, 'requetes_index.qlf') -> copy_file(Src, Dst) ; link_file(Src, Dst, symbolic) ) )).

commande(Base, Texte, Code, Sortie) :- commande(Base, Texte, [], Code, Sortie).

commande(Base, Texte, Env, Code, Sortie) :-
    current_prolog_flag(executable, Swipl),
    module_property(interpretation, file(I)), file_directory_name(I, Socle),
    directory_file_path(Socle, 'commande.pl', Cmd),
    tmp_file_stream(text, Journal, S0), close(S0),
    setup_call_cleanup(
        open(Journal, write, J, [encoding(utf8)]),
        ( process_create(Swipl, [Cmd, '--base', Base, '--texte', Texte, '--langue', en],
                         [stdout(stream(J)), stderr(stream(J)), process(P), environment(Env)]),
          process_wait(P, exit(Code)) ),
        close(J)),
    read_file_to_string(Journal, Sortie, [encoding(utf8)]), delete_file(Journal).

:- (   commande_possible -> true
   ;   format(user_error, "d1c_v2_commande saute : base complete ou UDPipe absents~n", []) ).

:- begin_tests(d1c_v2_commande, [condition(commande_possible)]).

test(base_complete_lit) :-
    copie_de_base([], D), commande(D, 'Joseph of Arimathaea holds the Grail.', Code, S),
    delete_directory_and_contents(D),
    assertion(Code == 0), assertion(sub_string(S, _, _, _, "JOSEPH OF ARIMATHAEA")).

test(lexique_absent_refus_au_chargement, [forall(member(T, ['Joseph of Arimathaea holds the Grail.',
                                                           'A horse in a field.']))]) :-     % limite : sans candidat
    copie_de_base(['noms_joints_index.pl', 'noms_joints_index.qlf'], D), commande(D, T, Code, S),
    delete_directory_and_contents(D),
    assertion(Code \== 0),
    assertion(once(( sub_string(S, _, _, _, "noms_joints") ; sub_string(S, _, _, _, "lexique") ))),
    assertion(\+ sub_string(S, _, _, _, "\"codes\"")).

test(lexique_absent_meme_index_perime_accepte) :-    % l'échappatoire d'expérience n'est pas un repli sur le lexique
    copie_de_base(['noms_joints_index.pl', 'noms_joints_index.qlf'], D),
    commande(D, 'Joseph of Arimathaea holds the Grail.', ['OEDIPAMAAS_INDEX_PERIME'=accepter], Code, S),
    delete_directory_and_contents(D),
    assertion(Code \== 0),
    assertion(once(( sub_string(S, _, _, _, "noms_joints") ; sub_string(S, _, _, _, "lexique") ))),
    assertion(\+ sub_string(S, _, _, _, "\"codes\"")).

:- end_tests(d1c_v2_commande).

% ===================================================================================================================
% § 7 : articles étendus
% ===================================================================================================================

% « Alix <particule> <article> Croix »
avec_article(P, A, [j("Alix", "Alix", 'PROPN', 0, root), j(P, P, 'ADP', 4, case), j(A, A, 'DET', 4, det),
                    j("Croix", "Croix", 'PROPN', 1, nmod), j(".", ".", 'PUNCT', 1, punct)]).

article_ajoute("von", "der"). article_ajoute("van", "den"). article_ajoute("von", "die"). article_ajoute("van", "het").
article_ajoute("da", "del"). article_ajoute("di", "della").
article_ancien("of", "the"). article_ancien("de", "le"). article_ancien("de", "la"). article_ancien("de", "les").
article_ancien("de", "l'"). article_ancien("de", "l’").

article_hors("von", "das"). article_hors("von", "dem"). article_hors("di", "il"). article_hors("di", "lo").
article_hors("de", "el"). article_hors("da", "dell'"). article_hors("von", "derer"). article_hors("van", "de").

:- begin_tests(d1c_v2_articles, [cleanup(retirer_lexique)]).

test(article_etendu, [forall(article_ajoute(P, A))]) :-
    avec_article(P, A, J), format(string(K), "ALIX ~w ~w CROIX", [P, A]),
    lire_avec(fr, J, [K], F), noms(F, Ks), normaliser_nom(K, Kn), assertion(Ks == [Kn]).

test(article_ancien_garde, [forall(article_ancien(P, A))]) :-
    avec_article(P, A, J), format(string(K), "ALIX ~w ~w CROIX", [P, A]),
    lire_avec(fr, J, [K], F), noms(F, Ks), assertion(length(Ks, 1)).

test(mot_hors_ensemble, [forall(article_hors(P, A))]) :-
    avec_article(P, A, J), format(string(K), "ALIX ~w ~w CROIX", [P, A]),
    lire_avec(fr, J, [K], F), noms(F, Ks), assertion(Ks == ['ALIX', 'CROIX']).

test(article_etendu_absent_de_la_cle, [forall(article_ajoute(P, A))]) :-
    avec_article(P, A, J), format(string(K), "ALIX ~w CROIX", [P]),
    lire_avec(fr, J, [K], F), noms(F, Ks), assertion(Ks == ['ALIX', 'CROIX']).

test(deux_articles) :-                               % « suivi d'un article » : un seul
    J = [j("Alix", "Alix", 'PROPN', 0, root), j("von", "von", 'ADP', 5, case), j("der", "der", 'DET', 5, det),
         j("die", "die", 'DET', 5, det), j("Croix", "Croix", 'PROPN', 1, nmod), j(".", ".", 'PUNCT', 1, punct)],
    lire_avec(fr, J, ["ALIX VON DER DIE CROIX"], F), noms(F, Ks), assertion(Ks == ['ALIX', 'CROIX']).

test(article_etendu_sans_particule) :-               % l'article suit la particule, il ne la remplace pas
    J = [j("Alix", "Alix", 'PROPN', 0, root), j("der", "der", 'DET', 3, det), j("Croix", "Croix", 'PROPN', 1, nmod),
         j(".", ".", 'PUNCT', 1, punct)],
    lire_avec(fr, J, ["ALIX DER CROIX"], F), noms(F, Ks), assertion(Ks == ['ALIX', 'CROIX']).

:- end_tests(d1c_v2_articles).

% ===================================================================================================================
% § 7 : ’ ramenée à ' pour la seule consultation (analyse fabriquée : « d’ » est un case)
% ===================================================================================================================

construit_apostrophe(Mc, Jetons, Cles, F) :-
    monde([n('11HH(TEST)'), mot_cle('11HH(TEST)', fr, Mc)], Tous), construire(Tous, Chemin, Cles),
    avec_fichier(Chemin, lire(fr, Jetons, F)), delete_file(Chemin).

% apostrophe_cas(MotCle, Particule, Nom A, Nom B) : le texte est « A <particule>B »
croise("'"). croise("’").

:- begin_tests(d1c_v2_apostrophe, [cleanup(retirer_lexique)]).

test(texte_et_cle_croises, [condition(base_la), forall((croise(Ac), croise(At)))]) :-
    format(atom(Mc), "Joseph d~wArimathie (St)", [Ac]), format(string(P), "d~w", [At]),
    nom_d("Joseph", P, "de", "Arimathie", J), construit_apostrophe(Mc, J, _, F),
    noms(F, Ks), assertion(length(Ks, 1)),
    format(atom(Surface), "Joseph d~wArimathie", [At]),        % la graphie de surface du texte est gardée
    noms_ecrits(F, Ns), assertion(Ns == [Surface]).

test(cle_v1_inchangee_ailleurs) :-                   % « pas de changement de la clé v1 ailleurs »
    normaliser_nom('Joseph d’Arimathie', K), assertion(K == 'JOSEPH D’ARIMATHIE').

test(apostrophe_dans_le_nom_joint_seulement) :-      % ’ dans T, pas dans la particule
    nom_de("Alix", "of", "of", "O’Brien", J), lire_avec(en, J, ["ALIX OF O'BRIEN"], F),
    noms_ecrits(F, Ns), assertion(Ns == ['Alix of O’Brien']).

test(apostrophe_dans_l_article) :-
    J = [j("Marie", "Marie", 'PROPN', 0, root), j("de", "de", 'ADP', 4, case), j("l’", "le", 'DET', 4, det),
         colle(j("Incarnation", "Incarnation", 'PROPN', 1, nmod)), j(".", ".", 'PUNCT', 1, punct)],
    lire_avec(fr, J, ["MARIE DE L'INCARNATION"], F), noms_ecrits(F, Ns), assertion(Ns == ['Marie de l’Incarnation']).

test(autre_signe_non_ramene, [forall(member(S, ["‘", "ʼ", "´", "`"]))]) :-
    format(string(P), "d~w", [S]), nom_d("Joseph", P, "de", "Arimathie", J),
    lire_avec(fr, J, ["JOSEPH D'ARIMATHIE"], F), noms(F, Ks), assertion(length(Ks, 2)).

test(apostrophe_typographique_hors_lexique) :-
    nom_d("Joseph", "d’", "de", "Arimathie", J), lire_avec(fr, J, ["JOSEPH D'ARIMATHEA"], F),
    noms(F, Ks), assertion(Ks == ['ARIMATHIE', 'JOSEPH']).

:- end_tests(d1c_v2_apostrophe).

% ===================================================================================================================
% § 7 : un seul niveau, et « A de B de C »
% ===================================================================================================================

% imbriquée : B complément de A, C complément de B
imbriquee([ j("Alix", "Alix", 'PROPN', 0, root), j("de", "de", 'ADP', 3, case), j("Brun", "Brun", 'PROPN', 1, nmod),
            j("de", "de", 'ADP', 5, case), j("Orso", "Orso", 'PROPN', 3, nmod), j(".", ".", 'PUNCT', 1, punct) ]).
% à plat : B et C compléments directs de A
directe([ j("Alix", "Alix", 'PROPN', 0, root), j("de", "de", 'ADP', 3, case), j("Brun", "Brun", 'PROPN', 1, nmod),
          j("de", "de", 'ADP', 5, case), j("Orso", "Orso", 'PROPN', 1, nmod), j(".", ".", 'PUNCT', 1, punct) ]).
directe3([ j("Alix", "Alix", 'PROPN', 0, root), j("de", "de", 'ADP', 3, case), j("Brun", "Brun", 'PROPN', 1, nmod),
           j("de", "de", 'ADP', 5, case), j("Orso", "Orso", 'PROPN', 1, nmod), j("de", "de", 'ADP', 7, case),
           j("Pazzi", "Pazzi", 'PROPN', 1, nmod), j(".", ".", 'PUNCT', 1, punct) ]).

lu_noms(J, Cles, Ks) :- lire_avec(fr, J, Cles, F), noms(F, Ks).

:- begin_tests(d1c_v2_chaine, [cleanup(retirer_lexique)]).

test(imbriquee_tete_et_complement_direct) :-
    imbriquee(J), lu_noms(J, ["ALIX DE BRUN"], Ks), assertion(Ks == ['ALIX DE BRUN', 'ORSO']).

test(imbriquee_un_seul_niveau) :-                    % les deux paires au lexique : seul « A de B » est joint
    imbriquee(J), lu_noms(J, ["ALIX DE BRUN", "BRUN DE ORSO"], Ks), assertion(Ks == ['ALIX DE BRUN', 'ORSO']).

test(imbriquee_cle_longue_en_plus) :-                % C n'est pas un complément direct de la tête
    imbriquee(J), lu_noms(J, ["ALIX DE BRUN", "BRUN DE ORSO", "ALIX DE BRUN DE ORSO"], Ks),
    assertion(Ks == ['ALIX DE BRUN', 'ORSO']).

test(imbriquee_cle_longue_seule) :-
    imbriquee(J), lu_noms(J, ["ALIX DE BRUN DE ORSO"], Ks), assertion(Ks == ['ALIX', 'BRUN', 'ORSO']).

test(directe_plus_longue_cle) :-
    directe(J), lu_noms(J, ["ALIX DE BRUN", "ALIX DE BRUN DE ORSO"], Ks), assertion(Ks == ['ALIX DE BRUN DE ORSO']).

test(directe_cle_courte_seule) :-
    directe(J), lu_noms(J, ["ALIX DE BRUN"], Ks), assertion(Ks == ['ALIX DE BRUN', 'ORSO']).

test(directe_cle_longue_seule) :-                    % « la plus longue clé … qui finit au dernier mot d'un complément »
    directe(J), lu_noms(J, ["ALIX DE BRUN DE ORSO"], Ks), assertion(Ks == ['ALIX DE BRUN DE ORSO']).

test(directe_cle_qui_saute_un_complement) :-         % « A de C » n'est pas la forme du texte
    directe(J), lu_noms(J, ["ALIX DE ORSO"], Ks), assertion(Ks == ['ALIX', 'BRUN', 'ORSO']).

test(directe_trois_complements) :-
    directe3(J), lu_noms(J, ["ALIX DE BRUN", "ALIX DE BRUN DE ORSO"], Ks),
    assertion(Ks == ['ALIX DE BRUN DE ORSO', 'PAZZI']).

test(directe_une_seule_entite_et_plus_de_relation) :-
    directe(J), lire_avec(fr, J, ["ALIX DE BRUN DE ORSO"], F),
    findall(E, member(entite(E, nom_propre, _), F), Es), assertion(length(Es, 1)),
    assertion(\+ member(relation(_, _, de, _, _), F)).

test(complement_non_contigu, [forall(member(X-C, [j("vieux", "vieux", 'ADJ', 6, amod)-'ADJ',
                                                  j(",", ",", 'PUNCT', 6, punct)-'PUNCT']))]) :-
    J = [j("Alix", "Alix", 'PROPN', 0, root), j("de", "de", 'ADP', 3, case), j("Brun", "Brun", 'PROPN', 1, nmod),
         j("de", "de", 'ADP', 6, case), X, j("Orso", "Orso", 'PROPN', 1, nmod), j(".", ".", 'PUNCT', 1, punct)],
    assertion(C \== ''),
    lu_noms(J, ["ALIX DE BRUN", "ALIX DE BRUN DE ORSO", "ALIX DE BRUN DE VIEUX ORSO", "ALIX DE BRUN DE , ORSO"], Ks),
    assertion(Ks == ['ALIX DE BRUN', 'ORSO']).

test(deux_tetes_distinctes) :-                       % deux jonctions dans la même phrase : un niveau chacune
    J = [j("Alix", "Alix", 'PROPN', 0, root), j("de", "de", 'ADP', 3, case), j("Brun", "Brun", 'PROPN', 1, nmod),
         j("et", "et", 'CCONJ', 5, cc), j("Lucie", "Lucie", 'PROPN', 1, conj), j("de", "de", 'ADP', 7, case),
         j("Orso", "Orso", 'PROPN', 5, nmod), j(".", ".", 'PUNCT', 1, punct)],
    lu_noms(J, ["ALIX DE BRUN", "LUCIE DE ORSO"], Ks), assertion(Ks == ['ALIX DE BRUN', 'LUCIE DE ORSO']).

:- end_tests(d1c_v2_chaine).

% ===================================================================================================================
% § 1, tel que le § 7 l'applique aux chaînes : ce que la forme jointe doit être
% ===================================================================================================================

% « un mot de cas C (lemme de l'ensemble), éventuellement suivi d'un article » : C est entre P et T, c'est le mot de cas
% de T. Dans les trois analyses, T porte aussi un « de » placé APRÈS lui : il ne fait pas partie de la forme.
liaison(mot_hors_ensemble,                       % entre P et T : « with », pas une particule
        j("with", "with", 'ADP', 3, case), "ALIX WITH BRUN").
liaison(pas_un_mot_de_cas,                       % entre P et T : « de », qui n'est pas en relation « case »
        j("de", "de", 'ADP', 3, mark), "ALIX DE BRUN").
liaison(particule_d_un_autre_mot,                % entre P et T : un « de » qui marque un autre mot (le verbe)
        j("de", "de", 'ADP', 5, case), "ALIX DE BRUN").

% « P une racine de grappe nom propre », « T un nom propre » : une racine nom commun n'en devient pas un parce qu'un
% nom propre en dépend (flat)
tete_commune([ j("Mont", "mont", 'NOUN', 0, root), j("Blanc", "Blanc", 'PROPN', 1, flat), j("de", "de", 'ADP', 4, case),
               j("Tacul", "Tacul", 'PROPN', 1, nmod), j(".", ".", 'PUNCT', 1, punct) ]).
dependant_commun([ j("Alix", "Alix", 'PROPN', 0, root), j("de", "de", 'ADP', 3, case), j("Mont", "mont", 'NOUN', 1, nmod),
                   j("Blanc", "Blanc", 'PROPN', 3, flat), j(".", ".", 'PUNCT', 1, punct) ]).

:- begin_tests(d1c_v2_liaison, [cleanup(retirer_lexique)]).

test(le_mot_de_liaison_est_la_particule_de_t, [forall(liaison(_, X, K))]) :-
    J = [j("Alix", "Alix", 'PROPN', 0, root), X, j("Brun", "Brun", 'PROPN', 1, nmod), j("de", "de", 'ADP', 3, case),
         j("porte", "porter", 'VERB', 1, acl), j(".", ".", 'PUNCT', 1, punct)],
    lu_noms(J, [K], Ks), assertion(Ks == ['ALIX', 'BRUN']).

test(racine_nom_commun_avec_nom_propre_en_flat) :-
    tete_commune(J), lire_avec(fr, J, [], F0), lire_avec(fr, J, ["BLANC DE TACUL", "MONT BLANC DE TACUL"], F1),
    assertion(F0 == F1).

test(dependant_nom_commun_avec_nom_propre_en_flat) :-
    dependant_commun(J), lire_avec(fr, J, [], F0), lire_avec(fr, J, ["ALIX DE BLANC", "ALIX DE MONT BLANC"], F1),
    assertion(F0 == F1).

% « le nom de P » peut venir d'une jonction par titre (§ 1) ; la plus longue clé part de ce nom et finit au dernier mot
% d'un autre complément direct (§ 7), que le titre ne joint pas (« von »)
test(complement_apres_une_jonction_par_titre) :-
    J = [j("Saint", "saint", 'ADJ', 2, amod), j("Alix", "Alix", 'PROPN', 0, root), j("of", "of", 'ADP', 4, case),
         j("Siena", "Siena", 'PROPN', 2, nmod), j("von", "von", 'ADP', 6, case), j("Troy", "Troy", 'PROPN', 2, nmod),
         j(".", ".", 'PUNCT', 2, punct)],
    lu_noms(J, ["ALIX OF SIENA VON TROY"], K1), assertion(K1 == ['ALIX OF SIENA VON TROY']),
    lu_noms(J, [], K0), assertion(K0 == ['ALIX OF SIENA', 'TROY']).

:- end_tests(d1c_v2_liaison).

% ===================================================================================================================
% § 8 : limites déclarées (tests de caractérisation)
% ===================================================================================================================

% D1 (décision (a)) : « Louis d'Anjou, roi de Naples » est le roi, pas le saint ; la règle est générale, sans exception
% propre à un nom : la jonction SE FAIT. La distinction relève du K de la campagne B. Ce test change si la décision change.
% Analyse copiée de la forme donnée par UDPipe (roi en apposition).
louis_roi([ j("Louis", "Louis", 'PROPN', 0, root), j("d'", "de", 'ADP', 3, case),
            colle(j("Anjou", "Anjou", 'PROPN', 1, nmod)), j(",", ",", 'PUNCT', 5, punct), j("roi", "roi", 'NOUN', 1, appos),
            j("de", "de", 'ADP', 7, case), j("Naples", "Naples", 'PROPN', 5, nmod), j(".", ".", 'PUNCT', 1, punct) ]).

% C1 : UDPipe analyse « d’ » en PROPN flat:name ; aucun complément « nmod » : PAS de jonction (limite déclarée et
% mesurée, correction hors lot). La règle ’ → ' reste, sans effet ici.
joseph_flat([ j("Joseph", "Joseph", 'PROPN', 4, nsubj), j("d’", "d’", 'PROPN', 1, 'flat:name'),
              colle(j("Arimathie", "Arimathie", 'PROPN', 1, 'flat:name')), j("porte", "porter", 'VERB', 0, root),
              j("le", "le", 'DET', 6, det), j("corps", "corps", 'NOUN', 4, obj), j(".", ".", 'PUNCT', 4, punct) ]).

udpipe_la :- getenv('OEDIPAMAAS_UDPIPE', B), exists_file(B), getenv('OEDIPAMAAS_MODELES', _).
:- (   udpipe_la -> true ; format(user_error, "d1c_v2 : tests UDPipe sautes~n", []) ).

lire_udpipe(L, T, Cles, F) :-
    module_du_socle(udpipe),
    avec_lexique(Cles, ( udpipe:analyser(T, L, Ph), interpretation:interpreter(T, L, description, Ph, F) )).

:- begin_tests(d1c_v2_limites, [cleanup(retirer_lexique)]).

test(homonyme_laic_joint) :-                          % positif : la limite
    louis_roi(J), lu_noms(J, ["LOUIS D'ANJOU"], Ks), assertion(Ks == ['LOUIS D\'ANJOU', 'NAPLES']).

test(homonyme_laic_hors_lexique) :-                   % négatif : sans la clé, rien
    louis_roi(J), lu_noms(J, [], Ks), assertion(Ks == ['ANJOU', 'LOUIS', 'NAPLES']).

test(homonyme_laic_udpipe, [condition(udpipe_la)]) :-
    lire_udpipe(fr, "Louis d'Anjou, roi de Naples, en armure.", ["LOUIS D'ANJOU"], F), noms(F, Ks),
    assertion(memberchk('LOUIS D\'ANJOU', Ks)), assertion(\+ memberchk('LOUIS', Ks)).

test(d_typographique_en_flat_name_non_joint) :-
    joseph_flat(J), lire_avec(fr, J, [], F0), lire_avec(fr, J, ["JOSEPH D'ARIMATHIE"], F1),
    assertion(F0 == F1), noms(F1, Ks), assertion(\+ memberchk('JOSEPH D’ARIMATHIE', Ks)).

test(d_typographique_udpipe_non_joint, [condition(udpipe_la)]) :-
    T = "Joseph d’Arimathie porte le corps du Christ.",
    lire_udpipe(fr, T, [], F0), lire_udpipe(fr, T, ["JOSEPH D'ARIMATHIE"], F1),
    assertion(F0 == F1), noms(F1, Ks), assertion(\+ memberchk('JOSEPH D’ARIMATHIE', Ks)),
    assertion(( member(K, Ks), sub_atom(K, 0, _, _, 'JOSEPH') )).

test(d_droit_udpipe_joint, [condition(udpipe_la)]) :-  % contraste : la limite tient à l'analyse de « d’ »
    lire_udpipe(fr, "Joseph d'Arimathie porte le corps du Christ.", ["JOSEPH D'ARIMATHIE"], F), noms(F, Ks),
    assertion(memberchk('JOSEPH D\'ARIMATHIE', Ks)), assertion(\+ memberchk('JOSEPH', Ks)).

:- end_tests(d1c_v2_limites).

% ===================================================================================================================
% Générateurs
% ===================================================================================================================

graine_base(20261223).
graine_env(G) :- getenv('OEDIPAMAAS_GRAINE_D1C', A), atom_number(A, G).

graines(B, N, Gs) :- M is N - 1, findall(G, ( between(0, M, I), G is B + I ), Gs).

echecs(Verif, Gs, E) :-
    findall(G, ( member(G, Gs),
                 \+ catch(call(Verif, G), X, ( format(user_error, "graine ~w : ~q~n", [G, X]), fail )) ), E).

% -- 1. lexique : mondes tirés au hasard, oracle = § 7 (cas non ambigus seulement) ----------------------------------

gabarit_de_saint_ou_personne(G) :-
    random_member(G, ['11H', '11HH', '11I62', '11I72', '82A', '82AA', '95A', '95B', '96C', '98B', '98C']).

nom_mot(N) :- random_member(N, ['Abel', 'Brun', 'Celeste', 'Dorval', 'Egide', 'Fabre', 'Gaston', 'Helene', 'Lucien', 'Orso']).

% tirer_nom(-Nom, -AParticule)
tirer_nom(Nom, Part) :-
    nom_mot(A), nom_mot(B), random_member(F-Part, ['~w of ~w'-oui, '~w de ~w'-oui, '~w d\'~w'-oui, '~w du ~w'-oui,
                                                   '~w des ~w'-oui, '~w von ~w'-oui, '~w van ~w'-oui, '~w da ~w'-oui,
                                                   '~w di ~w'-oui, '~w ~w'-non, '~w with ~w'-non, '~w in ~w'-non]),
    format(atom(Nom), F, [A, B]).

% une notation tirée : Faits et clés attendues
tirer_notation(I, Faits, Attendues) :-
    random_member(Genre, [personne, personne, personne, sans_nom, gabarit]),
    tirer_nom(NomP, PartP), upcase_atom(NomP, NomPU),
    (   Genre == personne
    ->  gabarit_de_saint_ou_personne(G), format(atom(N), "~w(~w)", [G, NomPU]), Decl = [n(N)]
    ;   Genre == sans_nom
    ->  format(atom(N), "43A~w", [I]), Decl = [n(N)]
    ;   gabarit_de_saint_ou_personne(G), atom_concat(G, '(...)', N), Decl = [] ),
    (   Genre == personne, PartP == oui -> normaliser_nom(NomP, KP), A1 = [KP] ; A1 = [] ),
    random_between(0, 2, NMc),
    findall(Mc-A, ( between(1, NMc, _), tirer_mc(N, Genre, Mc, A) ), L),
    pairs_keys_values(L, Mcs, A2s), append([Decl, Mcs], Faits), append([A1|A2s], Attendues).

tirer_mc(N, Genre, mot_cle(N, L, Mc), A) :-
    tirer_nom(Nom, Part),
    random_member(L, [en, fr, fr, en, de, nl]),
    random_member(R-Saint, ['St'-oui, 'St.'-oui, 'Ste'-oui, 'Sts'-oui, 'Saint'-oui, 'Sainte'-oui, 'order'-non, 'la'-non,
                            'les'-non, 'le'-non, 'King'-non, 'roi'-non, aucun-non]),        % § 9 : titres de saint seuls
    (   R == aucun -> Mc = Nom ; format(atom(Mc), "~w (~w)", [Nom, R]) ),
    (   Genre == personne, Part == oui, Saint == oui, memberchk(L, [en, fr]) -> normaliser_nom(Nom, K), A = [K] ; A = [] ).

verifier_lexique(Graine) :-
    set_random(seed(Graine)),
    findall(F-A, ( between(1, 6, I), tirer_notation(I, F, A) ), L),
    pairs_keys_values(L, Fss, Ass), append(Fss, Faits0), append(Ass, As0), sort(As0, Attendu),
    % deux notations de même code : une seule déclaration
    list_to_set(Faits0, Faits),
    lexique_du_monde([Faits], Obtenu),
    (   Obtenu == Attendu -> true
    ;   format(user_error, "graine ~w~n faits ~q~n attendu ~q~n obtenu ~q~n", [Graine, Faits, Attendu, Obtenu]), fail ).

:- begin_tests(d1c_v2_generatif_lexique, [condition(base_la)]).

test(graine_fixe) :-
    graine_base(B), graines(B, 120, Gs), echecs(verifier_lexique, Gs, E), assertion(E == []).

test(graine_variable, [condition(graine_env(_))]) :-
    graine_env(B), format(user_error, "graine variable D1C v2 (lexique) : ~w~n", [B]),
    graines(B, 120, Gs), echecs(verifier_lexique, Gs, E), assertion(E == []).

test(couverture) :-                                   % le générateur produit des lexiques vides et non vides
    graine_base(B), graines(B, 120, Gs),
    findall(N, ( member(G, Gs), set_random(seed(G)),
                 findall(A, ( between(1, 6, I), tirer_notation(I, _, A) ), Ls), append(Ls, As), sort(As, S),
                 length(S, N) ), Ns),
    sum_list(Ns, Tot), assertion(Tot > 100).

:- end_tests(d1c_v2_generatif_lexique).

% -- 2. lecture : k compléments directs, particule, article, apostrophe ; oracle = plus longue clé ------------------

mot_t(M) :- random_member(M, ["Brun", "Orso", "Pazzi", "Quint", "Raoul", "Siena", "Troy", "Dorval", "Fabre", "Abel"]).

% un maillon : lien(Particule, Article, Nom, Colle)
tirer_lien(lien(P, A, N, Colle)) :-
    mot_t(N),
    random_member(P-A-Colle, ["de"-aucun-non, "of"-aucun-non, "von"-aucun-non, "di"-aucun-non, "von"-"der"-non,
                              "van"-"den"-non, "von"-"die"-non, "van"-"het"-non, "da"-"del"-non, "di"-"della"-non,
                              "de"-"la"-non, "of"-"the"-non, "d'"-aucun-oui, "d’"-aucun-oui]).

lien_surface(lien(P, aucun, N, oui), S) :- !, format(string(S), "~w~w", [P, N]).
lien_surface(lien(P, aucun, N, _), S) :- !, format(string(S), "~w ~w", [P, N]).
lien_surface(lien(P, A, N, _), S) :- format(string(S), "~w ~w ~w", [P, A, N]).

% jetons : tête « Alix » (1), puis les maillons ; chaque complément dépend de la tête
jetons_liens(Liens, [j("Alix", "Alix", 'PROPN', 0, root)|Js]) :- jl(Liens, 2, Js).
jl([], _, [j(".", ".", 'PUNCT', 1, punct)]).
jl([lien(P, aucun, N, Colle)|Ls], I, [j(P, L, 'ADP', IN, case), JN|Js]) :- !,
    IN is I + 1, lemme_part(P, L),
    (   Colle == oui -> JN = colle(j(N, N, 'PROPN', 1, nmod)) ; JN = j(N, N, 'PROPN', 1, nmod) ),
    I2 is I + 2, jl(Ls, I2, Js).
jl([lien(P, A, N, _)|Ls], I, [j(P, L, 'ADP', IN, case), j(A, A, 'DET', IN, det), j(N, N, 'PROPN', 1, nmod)|Js]) :-
    IN is I + 2, lemme_part(P, L), I3 is I + 3, jl(Ls, I3, Js).

lemme_part("d'", "de") :- !. lemme_part("d’", "de") :- !. lemme_part(P, P).

% la clé du préfixe de longueur k : ’ ramenée à ' (§ 7)
cle_prefixe(Liens, K, Cle) :-
    length(Pre, K), append(Pre, _, Liens), maplist(lien_surface, Pre, Ss),
    atomic_list_concat(["Alix"|Ss], " ", F0), atomic_list_concat(Ps, '’', F0), atomic_list_concat(Ps, '\'', F),
    normaliser_nom(F, Cle).

tirer_lecture(Graine, Liens, Lex, Attendu, Max) :-
    set_random(seed(Graine)),
    random_between(1, 4, NL), length(Liens, NL), maplist(tirer_lien, Liens),
    % clés du lexique : des préfixes tirés, et des formes qui sautent un maillon (jamais des formes du texte)
    findall(K-I, ( between(1, NL, I), maybe(0.45), cle_prefixe(Liens, I, K) ), Choix),
    pairs_keys_values(Choix, Cles, Is),
    findall(D, ( between(2, NL, I), nth1(I, Liens, L), maybe(0.3), lien_surface(L, S),
                 format(string(D0), "Alix ~w", [S]), normaliser_nom(D0, D),
                 \+ ( between(1, NL, J0), cle_prefixe(Liens, J0, D) ),
                 nth1(1, Liens, L1), lien_surface(L1, S1), format(string(P1), "Alix ~w", [S1]),
                 normaliser_nom(P1, KP1), KP1 \== D ), Distracteurs),
    append(Cles, Distracteurs, Lex),
    max_member(Max, [0|Is]),
    (   Max =:= 0 -> Attendu0 = ["Alix"|Reste], Debut = 0
    ;   length(Pre, Max), append(Pre, _, Liens), maplist(lien_surface, Pre, Ss),
        atomic_list_concat(["Alix"|Ss], " ", Joint), Attendu0 = [Joint|Reste], Debut = Max ),
    length(Saute, Debut), append(Saute, Suite, Liens),
    findall(N, member(lien(_, _, N, _), Suite), Reste),
    maplist([X, Y]>>normaliser_nom(X, Y), Attendu0, A1), msort(A1, Attendu).

verifier_lecture(Graine) :-
    tirer_lecture(Graine, Liens, Lex, Attendu, _),
    jetons_liens(Liens, J), lu_noms(J, Lex, Obtenu),
    (   Obtenu == Attendu -> true
    ;   format(user_error, "graine ~w~n liens ~q~n lexique ~q~n attendu ~q~n obtenu ~q~n",
               [Graine, Liens, Lex, Attendu, Obtenu]), fail ).

:- begin_tests(d1c_v2_generatif_lecture, [cleanup(retirer_lexique)]).

test(graine_fixe) :-
    graine_base(B), graines(B, 300, Gs), echecs(verifier_lecture, Gs, E), assertion(E == []).

test(graine_variable, [condition(graine_env(_))]) :-
    graine_env(B), format(user_error, "graine variable D1C v2 (lecture) : ~w~n", [B]),
    graines(B, 300, Gs), echecs(verifier_lecture, Gs, E), assertion(E == []).

test(couverture) :-                   % aucune jonction, jonction partielle et jonction totale sont toutes fréquentes
    graine_base(B), graines(B, 300, Gs),
    findall(C, ( member(G, Gs), tirer_lecture(G, Liens, _, _, Max), length(Liens, N),
                 ( Max =:= 0 -> C = aucune ; Max < N -> C = partielle ; C = totale ) ), Cs),
    forall(member(C, [aucune, partielle, totale]),
           ( include(==(C), Cs, L), length(L, NC), assertion(NC >= 40) )).

:- end_tests(d1c_v2_generatif_lecture).
