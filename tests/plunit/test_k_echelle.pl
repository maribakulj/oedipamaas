:- encoding(utf8).
/*  Les tests de l'échelle de K (oedipamaas/k/configs/complet.pl ; README de K, « Le K complet ») : les extensions DÉCLARÉES de la
    construction, sur des ressources synthétiques inventées (aucune entrée d'une ressource réelle, aucune lecture de /home/user/donnees).

    Ce que ces tests fixent :
      - `wordnet_extraction = tout` : tous les synsets nominaux sont l'extrait, avec les termes que le sous-arbre donnerait ;
      - `wordnet_autres_fichiers` : les verbes et les adjectifs (satellites `s` sous `-a`, marqueur syntaxique retiré du lemme, cadres
        verbaux lus et ignorés) ; les adverbes sont REFUSÉS (la catégorie `r` du noyau est la relation) ;
      - `dbnary_entrees = toutes`, `aat_extraction = tout` : toutes les entrées françaises, tous les sujets de l'AAT ;
      - le pivot de DBnary ne vise que des concepts NOMINAUX (une traduction « flibber » ne s'aligne pas sur un verbe « flibber ») ;
      - un mot dont l'inventaire contient un sens proposé est retenu dans CHAQUE catégorie de son inventaire (un verbe proposé
        retient aussi le nom attesté de la même clé), jamais l'inverse, et un mot tout attesté est visible dans sa catégorie ;
      - un K sans jugement : historique vide déclaré, `usage(normal)` (aucun relecteur d'essai) ;
      - les index de transformer.pl donnent les mêmes alignements, relations et votes que la définition par parcours (non indexée) ;
      - la configuration du K complet se lit, ne porte aucun jugement, et déclare son historique vide.

    Le constructeur est lancé comme une commande (swipl construire.pl --config ... --sortie ...), comme dans test_k_invariants.pl.  */
:- use_module(library(plunit)).
:- use_module(library(readutil)).
:- use_module(library(process)).
:- use_module(library(filesex)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(assoc)).
:- use_module(library(pairs)).
:- use_module('../../oedipamaas/k/lire_k').
:- use_module('../../oedipamaas/k/flux').
:- use_module('../../oedipamaas/k/transformer').
:- use_module('../../oedipamaas/k/cles').
:- use_module('../../oedipamaas/k/commun_k').
:- use_module('../../oedipamaas/k/importer_wordnet').

:- dynamic ici_/1, a_nettoyer/1.
:- prolog_load_context(directory, D), assertz(ici_(D)).
:- at_halt(( getenv('OEDIPAMAAS_K_CONSERVER', _) -> true ; forall(retract(a_nettoyer(D)), catch(delete_directory_and_contents(D), _, true)) )).

% --- les fichiers de travail ---------------------------------------------------------------------------------------------------
nouveau_dossier(D) :- tmp_file(k_echelle, D), make_directory_path(D), assertz(a_nettoyer(D)).
ecrire(Chemin, Texte) :-
    file_directory_name(Chemin, Dir), make_directory_path(Dir),
    setup_call_cleanup(open(Chemin, write, S, [encoding(utf8)]), write(S, Texte), close(S)).
chemin(D, N, P) :- atomic_list_concat([D, '/', N], P).
sha(Chemin, Hex) :- empreinte_fichier(Chemin, Hex).

% --- WordNet inventé : noms, verbes, adjectifs ----------------------------------------------------------------------------------
% (les décalages sont sur 8 chiffres ; les noms sont 90000001 à 90000004, les verbes 90000010 et 90000011, les adjectifs 90000020 et 90000021)
noms("  1 Echantillon synthetique : licence inventee
90000001 03 n 01 zorgon 0 002 ~ 90000002 n 0000 ~ 90000004 n 0000 | racine inventee
90000002 03 n 02 flibber 0 flob 0 002 @ 90000001 n 0000 ~ 90000003 n 0000 | enfant invente
90000003 03 n 01 glorp 0 001 @ 90000002 n 0000 | petit-enfant invente
90000004 03 n 01 quibble 0 001 @ 90000001 n 0000 | autre enfant, hors des graines
90000005 03 n 01 isole 0 000 | un nom sans parent ni enfant
").
verbes("  1 Echantillon synthetique : licence inventee
90000010 29 v 02 flibber 0 zip 0 001 + 90000002 n 0101 01 + 02 00 | un verbe qui a la clef d un nom
90000011 29 v 01 zorp 0 002 @ 90000010 v 0000 + 90000003 n 0101 02 + 02 00 + 08 00 | un verbe plus particulier
").
adjectifs("  1 Echantillon synthetique : licence inventee
90000020 00 a 01 glorpy 0 001 ! 90000021 a 0101 | un adjectif
90000021 00 s 02 flobby(ip) 0 flabby(a) 0 001 & 90000020 a 0000 | un satellite, avec marqueurs
").
adverbes("  1 Echantillon synthetique : licence inventee
90000030 02 r 01 vite 0 000 | un adverbe
").

% la configuration de WordNet seulement (pour les tests directs de l'importeur)
cfg_wn(D, Extra, Cfg) :-
    chemin(D, 'wn/dict/data.noun', N), chemin(D, 'wn/dict/data.verb', V), chemin(D, 'wn/dict/data.adj', A), chemin(D, 'wn/dict/data.adv', R),
    noms(TN), ecrire(N, TN),
    verbes(TV), ecrire(V, TV), adjectifs(TA), ecrire(A, TA), adverbes(TR), ecrire(R, TR),
    nb_setval(k_echelle_adv, R),
    Base = [ config(wordnet_fichier, N), config(wordnet_version, '3.0') ],
    append(Base, Extra, Cfg).
chemins_va(D, V, A) :- chemin(D, 'wn/dict/data.verb', V), chemin(D, 'wn/dict/data.adj', A).

termes_concepts(Termes, Cs) :- findall(C, member(concept(C, _, _, _, _), Termes), Cs0), sort(Cs0, Cs).
termes_de(Termes, Pat) :- findall(Pat, member(Pat, Termes), L), sort(L, L1), L1 \== [].

:- begin_tests(k_echelle_wordnet).

test(tout_les_synsets_nominaux_sont_l_extrait) :-
    nouveau_dossier(D), cfg_wn(D, [config(wordnet_extraction, tout)], Cfg),
    importer_wordnet:importer_wordnet(Cfg, Termes, Concepts),
    length(Concepts, 5),
    termes_concepts(Termes, Cs), length(Cs, 5),
    memberchk('wn30:90000004-n', Cs), memberchk('wn30:90000005-n', Cs).

test(tout_donne_les_memes_termes_que_les_graines_quand_elles_couvrent_tout) :-
    % les graines (glorp, quibble, isole) et leurs ancêtres couvrent les cinq synsets : le sous-arbre est le fichier entier, mêmes termes, même ordre
    nouveau_dossier(D),
    cfg_wn(D, [config(wordnet_extraction, tout)], CfgT),
    cfg_wn(D, [config(wordnet_graines, [glorp, quibble, isole])], CfgG),
    importer_wordnet:importer_wordnet(CfgT, TT, CT),
    importer_wordnet:importer_wordnet(CfgG, TG, CG),
    TT == TG, CT == CG.

test(les_graines_restent_un_sous_arbre) :-
    nouveau_dossier(D), cfg_wn(D, [config(wordnet_graines, [glorp])], Cfg),
    importer_wordnet:importer_wordnet(Cfg, Termes, Concepts),
    Concepts == ['wn30:90000001-n', 'wn30:90000002-n', 'wn30:90000003-n'],
    \+ memberchk(concept('wn30:90000005-n', _, _, _, _), Termes).

test(verbes_et_adjectifs_ont_leur_categorie_et_leurs_identifiants) :-
    nouveau_dossier(D), cfg_wn(D, [config(wordnet_extraction, tout)], Cfg0), chemins_va(D, V, A),
    append(Cfg0, [config(wordnet_autres_fichiers, [f(v, V), f(a, A)])], Cfg),
    importer_wordnet:importer_wordnet(Cfg, Termes, Concepts),
    memberchk('wn30:90000010-v', Concepts), memberchk('wn30:90000011-v', Concepts),
    memberchk('wn30:90000020-a', Concepts), memberchk('wn30:90000021-a', Concepts),    % le satellite (s) est un adjectif, sous -a (OMW, WOLF)
    \+ memberchk('wn30:90000021-s', Concepts),
    memberchk(concept('wn30:90000010-v', wordnet30, '3.0', _, [categorie-v|_]), Termes),
    memberchk(concept('wn30:90000021-a', wordnet30, '3.0', _, [categorie-a, _, lemmes-[flobby, flabby]]), Termes),   % marqueurs retirés
    memberchk(entree(wordnet30, '3.0', 'wn30:90000021-a/flobby', flobby, _, [concept-'wn30:90000021-a', categorie-a, langue-en, lex_id-0]), Termes),
    \+ ( member(entree(_, _, _, F, _, _), Termes), sub_atom(F, _, _, _, '(') ).

test(l_hyperonymie_verbale_est_lue_et_celle_des_adjectifs_n_existe_pas) :-
    nouveau_dossier(D), cfg_wn(D, [config(wordnet_extraction, tout)], Cfg0), chemins_va(D, V, A),
    append(Cfg0, [config(wordnet_autres_fichiers, [f(v, V), f(a, A)])], Cfg),
    importer_wordnet:importer_wordnet(Cfg, Termes, _),
    findall(R, ( member(relation(_, hyperonymie, [E, P], lecture, ressource_externe, _), Termes), R = E-P ), Rs0), sort(Rs0, Rs),
    memberchk('wn30:90000011-v'-'wn30:90000010-v', Rs),
    \+ ( member(E-_, Rs), sub_atom(E, _, 2, 0, '-a') ),
    % les pointeurs « ! » et « & » des adjectifs, et les pointeurs vers un autre type, ne sont pas des hyperonymies
    \+ memberchk('wn30:90000021-a'-_, Rs).

test(les_adverbes_sont_refuses_par_la_configuration, [throws(error(k_lecture('INV-E1', configuration(wordnet_autres_fichiers), _), _))]) :-
    nouveau_dossier(D), cfg_wn(D, [config(wordnet_extraction, tout)], Cfg0), nb_getval(k_echelle_adv, R),
    append(Cfg0, [config(wordnet_autres_fichiers, [f(r, R)])], Cfg),
    importer_wordnet:importer_wordnet(Cfg, _, _).

test(deux_fois_la_meme_categorie_est_refuse, [throws(error(k_lecture('INV-E1', configuration(wordnet_autres_fichiers), _), _))]) :-
    nouveau_dossier(D), cfg_wn(D, [config(wordnet_extraction, tout)], Cfg0), chemins_va(D, V, _),
    append(Cfg0, [config(wordnet_autres_fichiers, [f(v, V), f(v, V)])], Cfg),
    importer_wordnet:importer_wordnet(Cfg, _, _).

test(un_cadre_verbal_tronque_est_une_erreur_de_lecture, [throws(error(k_lecture('INV-R3', _, _), _))]) :-
    nouveau_dossier(D), cfg_wn(D, [config(wordnet_extraction, tout)], Cfg0), chemins_va(D, V, _),
    ecrire(V, "90000010 29 v 01 zip 0 000 02 + 02 00 | trois cadres annonces, un seul fourni\n"),
    append(Cfg0, [config(wordnet_autres_fichiers, [f(v, V)])], Cfg),
    importer_wordnet:importer_wordnet(Cfg, _, _).

test(un_nom_dans_le_fichier_des_verbes_est_une_erreur_de_lecture, [throws(error(k_lecture('INV-R3', _, _), _))]) :-
    nouveau_dossier(D), cfg_wn(D, [config(wordnet_extraction, tout)], Cfg0), chemins_va(D, V, _),
    ecrire(V, "90000010 03 n 01 zip 0 000 | un nom\n"),
    append(Cfg0, [config(wordnet_autres_fichiers, [f(v, V)])], Cfg),
    importer_wordnet:importer_wordnet(Cfg, _, _).

:- end_tests(k_echelle_wordnet).

% --- les index de transformer.pl contre la définition par parcours ---------------------------------------------------------------------
% La définition d'avant les index (SPECIFICATION_K.md : le pivot de la traduction anglaise ; votes ; relations de lexicalisation), écrite ici
% par parcours de toutes les entrées : elle sert de référence.

ref_alignements_dbnary(Entrees, Pivot, VPivot, Als) :-
    transformer:regle_pivot_dbnary(Regle),
    findall(K-C, ( member(entree(wordnet30, _, _, Lemme, _, A), Entrees), memberchk(categorie-n, A), memberchk(concept-C, A),
                   atomic_list_concat(Mots, '_', Lemme), atomic_list_concat(Mots, ' ', L2), cle_recherche(L2, K) ), Ps0),
    sort(Ps0, Ps), group_pairs_by_key(Ps, Gs), list_to_assoc(Gs, Index),
    findall(E-Tr, ( member(entree(dbnary_fr, _, Tr, F, _, A), Entrees), memberchk(traduction_de-E, A), memberchk(langue-en, A), atom(F) ), TrPaires),
    findall(E, ( member(entree(dbnary_fr, _, E, _, _, A), Entrees), memberchk(langue-fr, A), memberchk(categorie-noun, A) ), Es0),
    sort(Es0, Es),
    findall(alignement(Id, dbnary_fr, V, E, Pivot, VPivot, C, alignement_automatique(Regle), proposee, Via),
            ( member(E, Es),
              once(member(entree(dbnary_fr, V, E, _, _, _), Entrees)),
              findall(C-Tr, ( member(E-Tr, TrPaires), member(entree(dbnary_fr, _, Tr, Ft, _, _), Entrees),
                              cle_recherche(Ft, K), get_assoc(K, Index, Cs), member(C, Cs) ), CTs0),
              sort(CTs0, CTs), pairs_keys(CTs, Cs1), sort(Cs1, Cs2), member(C, Cs2),
              findall(Tr, member(C-Tr, CTs), Via0), sort(Via0, Via),
              transformer:id_alignement(dbnary_fr, V, E, C, Id) ),
            Als).

ref_relations(Als, Entrees, Rels) :-
    findall(R, ( member(alignement(_, R0, V, I, _, _, C, M, _, _), Als),
                 once(member(entree(R0, V, I, _, Prov, _), Entrees)),
                 Args = [e(R0, V, I), C], id_relation(lexicalisation, Args, M, ressource_externe, Id),
                 R = relation(Id, lexicalisation, Args, M, ressource_externe, Prov) ), Rels0),
    sort(Rels0, Rels).

ref_votes(Als, Cles, Votes) :-
    findall((K-C)-e(R, V, I), ( member(alignement(_, R, V, I, _, _, C, _, _, _), Als), member(cle(R, V, I, _, K), Cles) ), Ps0),
    keysort(Ps0, Ps), group_pairs_by_key(Ps, Gs),
    findall(K-C-Es, ( member((K-C)-Es0, Gs), sort(Es0, Es) ), Votes).

% un jeu de DBnary inventé : des entrées nominales (dont deux de même identité, et une sans traduction), des traductions
% anglaises, des lemmes de WordNet nominaux et un lemme verbal de même clé que l'un d'eux
jeu_entrees(Entrees) :-
    P = prov(f, ligne(1), x),
    Wn = [ entree(wordnet30, '3.0', 'wn30:1-n/lion', lion, P, [concept-'wn30:1-n', categorie-n, langue-en, lex_id-0]),
           entree(wordnet30, '3.0', 'wn30:2-n/big_cat', big_cat, P, [concept-'wn30:2-n', categorie-n, langue-en, lex_id-0]),
           entree(wordnet30, '3.0', 'wn30:3-n/Lion', 'Lion', P, [concept-'wn30:3-n', categorie-n, langue-en, lex_id-0]),
           entree(wordnet30, '3.0', 'wn30:9-v/lion', lion, P, [concept-'wn30:9-v', categorie-v, langue-en, lex_id-0]) ],
    Fr = [ entree(dbnary_fr, v1, 'db:lion__nom__1', lion, P, [categorie-noun, langue-fr, sens-['db:s1', 'db:s2']]),
           entree(dbnary_fr, v1, 'db:lion__nom__1', lion, P, [categorie-noun, langue-fr, sens-['db:s1', 'db:s2']]),
           entree(dbnary_fr, v1, 'db:chat__nom__1', chat, P, [categorie-noun, langue-fr, sens-['db:s3']]),
           entree(dbnary_fr, v1, 'db:sans__nom__1', sans, P, [categorie-noun, langue-fr, sens-[]]),
           entree(dbnary_fr, v1, 'db:rugir__verbe__1', rugir, P, [categorie-verb, langue-fr, sens-[]]) ],
    En = [ entree(dbnary_fr, v1, 'db:tr1', 'Lion', P, [langue-en, traduction_de-'db:lion__nom__1', sens-['db:s1']]),
           entree(dbnary_fr, v1, 'db:tr2', lion, P, [langue-en, traduction_de-'db:lion__nom__1', sens-[]]),
           entree(dbnary_fr, v1, 'db:tr3', 'big cat', P, [langue-en, traduction_de-'db:chat__nom__1', sens-['db:s3']]),
           entree(dbnary_fr, v1, 'db:tr4', lion, P, [langue-en, traduction_de-'db:rugir__verbe__1', sens-[]]) ],
    append([Wn, Fr, En], Entrees).

:- begin_tests(k_echelle_transformer).

test(les_alignements_indexes_sont_ceux_du_parcours) :-
    jeu_entrees(Es),
    transformer:alignements_dbnary(Es, wordnet30, '3.0', A1),
    ref_alignements_dbnary(Es, wordnet30, '3.0', A2),
    A1 == A2, A1 \== [].

test(une_entree_nominale_ne_s_aligne_pas_sur_un_verbe) :-
    jeu_entrees(Es),
    transformer:alignements_dbnary(Es, wordnet30, '3.0', Als),
    forall(member(alignement(_, dbnary_fr, _, _, _, _, C, _, _, _), Als), sub_atom(C, _, 2, 0, '-n')),
    findall(C, member(alignement(_, dbnary_fr, _, 'db:lion__nom__1', _, _, C, _, _, _), Als), Cs),
    msort(Cs, ['wn30:1-n', 'wn30:3-n']).

test(les_relations_et_les_votes_indexes_sont_ceux_du_parcours) :-
    jeu_entrees(Es),
    transformer:alignements_dbnary(Es, wordnet30, '3.0', Als),
    findall(cle(R, V, I, K, K), ( member(E, Es), E = entree(R, V, I, _, _, _), cle_de_l_entree(E, K) ), Cles),
    transformer:identites_alignees(Als, Need),
    transformer:index_des_entrees(Es, Need, Idx),
    findall(R, ( member(A, Als), transformer:relation_d_alignement(A, Idx, R) ), R1), sort(R1, Rels1),
    ref_relations(Als, Es, Rels2), Rels1 == Rels2, Rels1 \== [],
    transformer:votes(Als, Need, [ressource(dbnary_fr, v1, l, dbnary, s, d), ressource(wordnet30, '3.0', l, wordnet, s, d)], Cles, Vs),
    findall(K-C-Es1, member(vote(_, K, C, Es1, _, _), Vs), V1),
    ref_votes(Als, Cles, V2), msort(V1, V1s), msort(V2, V2s), V1s == V2s, V1s \== [].

:- end_tests(k_echelle_transformer).

% --- un K construit sur des ressources inventées, avec toutes les extensions ----------------------------------------------------------------
% WordNet : tout, plus les verbes et les adjectifs ; WOLF ; DBnary : toutes les entrées ; l'AAT : tout (un concept hors de toute racine y est).

wolf("# wolf\tfra\thttps://example.invalid/synthetique\tCeCILL-C
90000002-n\tfra:lemma\tmachin
90000002-n\tfra:lemma\tbidule
90000003-n\tfra:lemma\ttrucmuche
90000010-v\tfra:lemma\tzorgon
90000010-v\tfra:lemma\tmachiner
90000020-a\tfra:lemma\tglorpesque
90000030-r\tfra:lemma\trapidement
").

% ATTENTION : WOLF ci-dessus range le verbe 90000010 sous la clé « zorgon », qui est aussi un nom attesté de WordNet (90000001-n) : le mot est
% retenu dans les deux catégories (n et v). « zip » n'a qu'un sens, verbal et attesté : il est visible. « machin » : WOLF et DBnary le proposent.

dbnary_ontolex("@prefix dbnary: <http://kaiko.getalp.org/dbnary#> .
@prefix dbn-fra: <http://kaiko.getalp.org/dbnary/fra/> .
@prefix lexinfo: <http://www.lexinfo.net/ontology/2.0/lexinfo#> .
@prefix lexvo: <http://lexvo.org/id/iso639-3/> .
@prefix ontolex: <http://www.w3.org/ns/lemon/ontolex#> .
@prefix rdfs: <http://www.w3.org/2000/01/rdf-schema#> .

dbn-fra:machin__nom__1 a ontolex:LexicalEntry, ontolex:Word ;
    rdfs:label \"machin\"@fr ;
    lexinfo:partOfSpeech lexinfo:noun ;
    ontolex:sense dbn-fra:__ws_1_machin__nom__1 .

dbn-fra:__ws_1_machin__nom__1 a ontolex:LexicalSense .

dbn-fra:__tr_eng_1_machin__nom__1 a dbnary:Translation ;
    dbnary:isTranslationOf dbn-fra:machin__nom__1 ;
    dbnary:targetLanguage lexvo:eng ;
    dbnary:writtenForm \"flibber\"@en .

dbn-fra:inconnu__nom__1 a ontolex:LexicalEntry, ontolex:Word ;
    rdfs:label \"inconnu\"@fr ;
    lexinfo:partOfSpeech lexinfo:noun ;
    ontolex:sense dbn-fra:__ws_1_inconnu__nom__1 .

dbn-fra:__ws_1_inconnu__nom__1 a ontolex:LexicalSense .
").
dbnary_enhancement("@prefix dbnary: <http://kaiko.getalp.org/dbnary#> .
@prefix dbn-fra: <http://kaiko.getalp.org/dbnary/fra/> .

dbn-fra:__tr_eng_1_machin__nom__1 dbnary:isTranslationOf dbn-fra:__ws_1_machin__nom__1 .
").
dbnary_lime("@prefix dbnary: <http://kaiko.getalp.org/dbnary#> .
@prefix lime: <http://www.w3.org/ns/lemon/lime#> .
@prefix dcterms: <http://purl.org/dc/terms/> .
@prefix rdf: <http://www.w3.org/1999/02/22-rdf-syntax-ns#> .

<http://kaiko.getalp.org/dbnary/fra/fra_dbnary_lexicon> a lime:Lexicon ;
    dbnary:wiktionaryDumpVersion \"20261101\" ;
    dcterms:created \"2026-11-01\" .
").
% les trois membres de l'AAT : 90000100 et son fils 90000101 sous une racine, et 90000200, qui n'est sous aucune des racines d'un sous-arbre
aat_h("<http://vocab.getty.edu/aat/90000101> <http://vocab.getty.edu/ontology#broaderPreferred> <http://vocab.getty.edu/aat/90000100> .
").
aat_s("<http://vocab.getty.edu/aat/90000100> <http://www.w3.org/1999/02/22-rdf-syntax-ns#type> <http://vocab.getty.edu/ontology#Concept> .
<http://vocab.getty.edu/aat/90000101> <http://www.w3.org/1999/02/22-rdf-syntax-ns#type> <http://vocab.getty.edu/ontology#Concept> .
<http://vocab.getty.edu/aat/90000200> <http://www.w3.org/1999/02/22-rdf-syntax-ns#type> <http://vocab.getty.edu/ontology#Concept> .
").
aat_t("<http://vocab.getty.edu/aat/90000100> <http://www.w3.org/2008/05/skos-xl#prefLabel> <http://vocab.getty.edu/aat/term/9100000001> .
<http://vocab.getty.edu/aat/term/9100000001> <http://www.w3.org/2008/05/skos-xl#literalForm> \"créature synthétique\"@fr .
<http://vocab.getty.edu/aat/90000101> <http://www.w3.org/2008/05/skos-xl#prefLabel> <http://vocab.getty.edu/aat/term/9100000002> .
<http://vocab.getty.edu/aat/term/9100000002> <http://www.w3.org/2008/05/skos-xl#literalForm> \"sous-créature synthétique\"@fr .
<http://vocab.getty.edu/aat/90000200> <http://www.w3.org/2008/05/skos-xl#prefLabel> <http://vocab.getty.edu/aat/term/9100000003> .
<http://vocab.getty.edu/aat/term/9100000003> <http://www.w3.org/2008/05/skos-xl#literalForm> \"zorgon\"@en .
").

ecrire_bz2(Chemin, Texte) :-
    file_name_extension(Brut, bz2, Chemin), ecrire(Brut, Texte),
    process_create(path(bzip2), ['-f', '-q', Brut], [process(P)]), process_wait(P, exit(0)).

% écrit les ressources inventées sous D et retourne la configuration (liste de termes) du K complet d'essai
ecrire_ressources(D, Variante, Config) :-
    chemin(D, 'wn/dict/data.noun', N), chemin(D, 'wn/dict/data.verb', V), chemin(D, 'wn/dict/data.adj', A),
    noms(TN), ecrire(N, TN), verbes(TV), ecrire(V, TV), adjectifs(TA), ecrire(A, TA),
    chemin(D, 'omw/omw-1.4/fra/wn-data-fra.tab', W), wolf(TW), ecrire(W, TW),
    chemin(D, 'dbnary/fr_dbnary_ontolex.ttl.bz2', DO), dbnary_ontolex(TO), ecrire_bz2(DO, TO),
    chemin(D, 'dbnary/fr_dbnary_enhancement.ttl.bz2', DE), dbnary_enhancement(TE), ecrire_bz2(DE, TE),
    chemin(D, 'dbnary/fr_dbnary_lime.ttl.bz2', DL), dbnary_lime(TL), ecrire_bz2(DL, TL),
    chemin(D, 'aat_src', Src), make_directory_path(Src),
    chemin(Src, 'AATOut_HierarchicalRels.nt', FH), aat_h(TH), ecrire(FH, TH),
    chemin(Src, 'AATOut_1Subjects.nt', FS), aat_s(TS), ecrire(FS, TS),
    chemin(Src, 'AATOut_2Terms.nt', FT), aat_t(TT), ecrire(FT, TT),
    chemin(D, 'aat/explicit.zip', Zip), file_directory_name(Zip, ZD), make_directory_path(ZD),
    process_create(path(zip), ['-q', '-X', '-j', Zip, FH, FS, FT], [process(Pz)]), process_wait(Pz, exit(0)),
    chemin(D, 'jugements_complet.pl', J), jugements_de(Variante, TJ), ecrire(J, TJ),
    maplist(sha, [N, V, A, W, DO, DE, DL, Zip], [HN, HV, HA, HW, HDO, HDE, HDL, HZ]),
    chemin(D, wn, RWn), chemin(D, omw, ROmw), chemin(D, dbnary, RDb), chemin(D, aat, RAat),
    Config = [
        config(nom_de_la_configuration, 'complet synthetique'),
        config(pivot, wordnet30),
        config(perimetre_restreint, false),            % ressources lues en entier (NOYAU_0_4.md, point 13) : donnée imposée par le contrat 0.4
        config(familles_editoriales, [wordnet, thesaurus]),
        config(jugements, 'jugements_complet.pl'),
        config(redaction_fichier, 'config.pl'),
        historique(aucun, 'K de mesure d echelle d essai : aucun jugement'),
        k_nomme(k_complet_essai, [wordnet30, wolf, dbnary_fr, aat, redaction], [attestee], [], iconographie_fr, attestees_seules),
        regle_statut(statut_effectif_0_1, '0.1', 'regle du statut effectif de l essai'),
        regle_passage('regle:hyperonymie_vers_inclusion_0_1', '0.1', 'l hyperonymie nominale de l essai vaut inclusion',
                      'justification de l essai', hyperonymie, inclusion,
                      [instance_n_est_pas_une_inclusion, hierarchie_documentaire_n_est_jamais_une_inclusion]),
        ressource(wordnet30, '3.0', 'licence WordNet de l essai', wordnet, 'https://example.invalid/wordnet', '2026-11-23'),
        ressource(wolf, 'essai 1.0 (fra)', 'CeCILL-C', wolf, 'https://example.invalid/wolf', '2026-11-24'),
        ressource(dbnary_fr, 'extraction essai du dump 20261101', 'CC BY-SA 4.0', dbnary, 'https://example.invalid/dbnary', '2026-11-28'),
        ressource(aat, 'essai, Last-Modified 17/10/2026', 'ODC-By 1.0', thesaurus, 'https://example.invalid/aat', '2026-11-28'),
        ressource(redaction, '0.1', 'propre au projet', redaction, 'ecrit a la main', '2026-12-06'),
        licence(wordnet30, 'licence WordNet de l essai', oui, non, avec_attribution),
        licence(wolf, 'CeCILL-C', oui, oui, partage_identique),
        licence(dbnary_fr, 'CC BY-SA 4.0', oui, oui, partage_identique),
        licence(aat, 'ODC-By 1.0', oui, non, avec_attribution),
        licence(redaction, 'propre au projet', non, non, permise),
        config(chemins_ressource, r(wordnet30, RWn)), config(chemins_ressource, r(wolf, ROmw)),
        config(chemins_ressource, r(dbnary_fr, RDb)), config(chemins_ressource, r(aat, RAat)),
        config(empreinte_declaree, d(N, HN)), config(empreinte_declaree, d(V, HV)), config(empreinte_declaree, d(A, HA)),
        config(empreinte_declaree, d(W, HW)), config(empreinte_declaree, d(DO, HDO)), config(empreinte_declaree, d(DE, HDE)),
        config(empreinte_declaree, d(DL, HDL)), config(empreinte_declaree, d(Zip, HZ)),
        config(wordnet_fichier, N), config(wordnet_version, '3.0'), config(wordnet_extraction, tout),
        config(wordnet_autres_fichiers, [f(v, V), f(a, A)]),
        config(wolf_fichier, W), config(wolf_version, 'essai 1.0 (fra)'),
        config(dbnary_dossier, RDb), config(dbnary_version, 'extraction essai du dump 20261101'),
        config(dbnary_telechargement, '2026-11-28'), config(dbnary_ontolex, 'fr_dbnary_ontolex.ttl.bz2'),
        config(dbnary_enhancement, 'fr_dbnary_enhancement.ttl.bz2'), config(dbnary_lime, 'fr_dbnary_lime.ttl.bz2'),
        config(dbnary_entrees, toutes),
        config(aat_zip, Zip), config(aat_version, 'essai, Last-Modified 17/10/2026'), config(aat_extraction, tout),
        config(aat_membre_hierarchie, 'AATOut_HierarchicalRels.nt'), config(aat_membre_sujets, 'AATOut_1Subjects.nt'),
        config(aat_membre_termes, 'AATOut_2Terms.nt')
    ].

% Variante : sans_jugement (le K complet : aucun jugement) | regle_attestee (UN jugement d'essai qui atteste la règle de passage : sert à
% montrer que l'hyperonymie nominale seule devient inclusion, jamais celle des verbes)
jugements_de(sans_jugement, "% aucun jugement\n").
jugements_de(regle_attestee, "jugement(j_regle, regle('regle:hyperonymie_vers_inclusion_0_1'), attestee, personne(fixture_a), relecture_de_test, iconographie_fr, guide_0_1, '2026-12-06', 'essai', []).\n").

construire_complet(D, Variante, Code, Sortie) :-
    ecrire_ressources(D, Variante, Cfg), chemin(D, 'config.pl', Config),
    setup_call_cleanup(open(Config, write, S, [encoding(utf8)]), forall(member(T, Cfg), format(S, "~q.~n", [T])), close(S)),
    chemin(D, sortie, Sortie),
    ici_(Ici), atomic_list_concat([Ici, '/../../oedipamaas/k/construire.pl'], Construire),
    process_create(path(swipl), [Construire, '--config', Config, '--sortie', Sortie],
                   [stdout(pipe(O)), stderr(pipe(E)), process(P)]),
    read_string(O, _, _), read_string(E, _, Err), close(O), close(E),
    process_wait(P, exit(Code)),
    (   Code > 1 -> format(user_error, "construire a échoué (~w) : ~s~n", [Code, Err]) ; true ).

:- dynamic k_construit/4.
k_complet(Code, Termes, Man) :- k_complet(sans_jugement, Code, Termes, Man).
k_complet(Variante, Code, Termes, Man) :-
    (   k_construit(Variante, Code, Termes, Man) -> true
    ;   nouveau_dossier(D), construire_complet(D, Variante, Code, Sortie),
        chemin(Sortie, 'k.pl', KPl), chemin(Sortie, 'manifeste.pl', MPl),
        lire_termes(KPl, k, Termes), lire_termes(MPl, manifeste, Man),
        assertz(k_construit(Variante, Code, Termes, Man))
    ).

:- begin_tests(k_echelle_complet, [condition(\+ getenv('OEDIPAMAAS_K_SAUTER_ECHELLE', _))]).

test(la_construction_aboutit_sans_violation) :- k_complet(0, _, _).

test(sans_jugement_l_usage_est_normal_et_l_historique_est_declare_vide) :-
    k_complet(_, Ts, Man),
    memberchk(usage(normal), Man), \+ memberchk(usage(tests), Man),
    memberchk(historique_aucun(R), Man), R \== '',
    \+ member(jugement(_, _, _, _, _, _, _, _, _, _), Ts),
    \+ memberchk(historique(_, _, _), Man).

test(tout_l_aat_y_est_meme_un_concept_hors_de_toute_racine) :-
    k_complet(_, Ts, _),
    memberchk(concept('aat:90000200', aat, _, _, _), Ts),
    memberchk(concept('aat:90000100', aat, _, _, _), Ts), memberchk(concept('aat:90000101', aat, _, _, _), Ts).

test(toutes_les_entrees_francaises_de_dbnary_y_sont) :-
    k_complet(_, Ts, _),
    memberchk(entree(dbnary_fr, _, _, machin, _, _), Ts),
    memberchk(entree(dbnary_fr, _, _, inconnu, _, _), Ts).      % « inconnu » n'est la clé d'aucune autre ressource

test(verbes_et_adjectifs_sont_des_concepts_et_des_entrees) :-
    k_complet(_, Ts, _),
    memberchk(concept('wn30:90000010-v', wordnet30, _, _, _), Ts),
    memberchk(concept('wn30:90000021-a', wordnet30, _, _, _), Ts),
    memberchk(entree(wolf, _, '90000010-v/machiner', machiner, _, [categorie-v|_]), Ts),
    memberchk(entree(wolf, _, '90000020-a/glorpesque', glorpesque, _, [categorie-a|_]), Ts).

test(une_ligne_d_adverbe_de_wolf_n_est_pas_lue_comme_un_sens) :-
    k_complet(_, Ts, Man),
    \+ member(entree(wolf, _, '90000030-r/rapidement', _, _, _), Ts),
    member(comptes(C, N), Man), sub_atom(C, _, _, _, wolf_lignes_hors_selection), N >= 1, !.

test(sans_jugement_la_regle_de_passage_est_proposee_et_aucune_inclusion_n_est_visible) :-
    % la règle de passage est une connaissance qualifiée : sans relecture qui l'atteste, elle est `proposee` (règle 1 du statut effectif)
    % et aucune hyperonymie n'est une inclusion : le noyau ne voit aucune hiérarchie de WordNet
    k_complet(_, Ts, _),
    memberchk(qualification('regle:hyperonymie_vers_inclusion_0_1', proposee, normal, [], []), Ts),
    \+ member(inclusion_k(_, _, _, _, _), Ts),
    memberchk(relation(_, hyperonymie, ['wn30:90000002-n', 'wn30:90000001-n'], lecture, ressource_externe, _), Ts).

test(la_regle_attestee_ne_donne_d_inclusion_qu_a_l_hyperonymie_nominale) :-
    k_complet(regle_attestee, Code, Ts, Man), Code == 0, memberchk(usage(tests), Man),
    \+ ( member(inclusion_k(A, B, _, _, _), Ts), ( sub_atom(A, _, 2, 0, '-v') ; sub_atom(B, _, 2, 0, '-v') ) ),
    memberchk(inclusion_k('wn30:90000002-n', 'wn30:90000001-n', _, _, _), Ts),
    memberchk(inclusion_k('wn30:90000003-n', 'wn30:90000002-n', _, _, _), Ts),
    memberchk(relation(_, hyperonymie, ['wn30:90000011-v', 'wn30:90000010-v'], lecture, ressource_externe, _), Ts),
    member(comptes(C, N), Man), sub_atom(C, _, _, _, compiler_hyperonymies_hors_domaine), N >= 1, !.

test(un_mot_a_un_seul_sens_verbal_attestee_est_visible_dans_sa_categorie) :-
    k_complet(_, Ts, _),
    memberchk(lexicalisation_k('wn30:90000010-v', v, zip, zip, en, _, _), Ts),
    \+ member(mot_retenu_k(_, zip, _, _), Ts).

test(un_verbe_propose_ne_retient_pas_le_nom_atteste_de_la_meme_cle) :-
    % attendu aligné sur NOYAU 0.4 (inventaire par langue, catégorie, clé ; NOYAU_0_4.md, E1 et § 1.4), décision de l'orchestrateur du 07/12.
    % « zorgon » : un nom de WordNet (attesté, en) et, dans WOLF, un verbe (proposé par l'identité du décalage, fr) : le verbe est retenu dans SA
    % catégorie (fr, v) ; le nom attesté n'est pas retenu avec lui, il reste visible dans la sienne (en, n).
    k_complet(_, Ts, _),
    memberchk(mot_retenu_k(fr, v, zorgon, [], Non), Ts), memberchk('wn30:90000010-v', Non),
    \+ member(mot_retenu_k(_, n, zorgon, _, _), Ts),
    memberchk(lexicalisation_k('wn30:90000001-n', n, zorgon, zorgon, en, _, _), Ts),
    \+ member(lexicalisation_k(_, _, zorgon, _, fr, _, _), Ts).

test(le_nom_et_le_verbe_attestes_d_une_meme_cle_sont_visibles_ensemble) :-
    % « flibber » : un nom et un verbe de WordNet, tous deux attestés ; la traduction de DBnary est une preuve du pivot, non un sens
    k_complet(_, Ts, _),
    memberchk(lexicalisation_k('wn30:90000002-n', n, flibber, flibber, en, _, _), Ts),
    memberchk(lexicalisation_k('wn30:90000010-v', v, flibber, flibber, en, _, _), Ts),
    \+ member(mot_retenu_k(_, flibber, _, _), Ts).

test(le_pivot_de_dbnary_n_aligne_machin_que_sur_le_nom) :-
    % la traduction « flibber » de l'entrée nominale « machin » a un nom et un verbe de WordNet : seul le nom est visé
    k_complet(_, Ts, _),
    findall(C, member(alignement(_, dbnary_fr, _, _, _, _, C, _, _, _), Ts), Cs),
    Cs == ['wn30:90000002-n'].

test(les_lexicalisations_proposees_ne_sont_pas_des_appuis) :-
    k_complet(_, Ts, _),
    memberchk(mot_retenu_k(fr, n, machin, [], Non), Ts), memberchk('wn30:90000002-n', Non),      % mot_retenu_k/5 (NOYAU_0_4.md, E1) : la langue en tête
    \+ member(lexicalisation_k(_, _, machin, _, _, _, _), Ts).

test(un_verbe_un_adjectif_et_un_satellite_sont_dans_leur_categorie) :-
    % la catégorie du groupe est celle du concept (attribut `categorie`) : verbe `v`, adjectif `a`, adjectif satellite (`s` dans WordNet) `a`
    k_complet(_, Ts, _),
    memberchk(lexicalisation_k('wn30:90000010-v', v, zip, zip, en, _, _), Ts),
    memberchk(lexicalisation_k('wn30:90000011-v', v, zorp, zorp, en, _, _), Ts),
    memberchk(lexicalisation_k('wn30:90000020-a', a, glorpy, glorpy, en, _, _), Ts),
    memberchk(lexicalisation_k('wn30:90000021-a', a, flobby, flobby, en, _, _), Ts),         % le satellite
    memberchk(lexicalisation_k('wn30:90000021-a', a, flabby, flabby, en, _, _), Ts),
    \+ ( member(lexicalisation_k(C, Cat, _, _, _, _, _), Ts), sub_atom(C, _, 2, 0, Suf), sub_atom(Suf, 1, 1, 0, P), memberchk(P, [n, v, a]),
          Cat \== P ),                                                                       % aucune catégorie hors de celle du concept
    \+ ( member(mot_retenu_k(_, Cat2, _, _, _), Ts), \+ memberchk(Cat2, [n, v, a]) ).

test(un_concept_sans_categorie_hors_de_l_aat_est_compte_et_non_classe) :-
    raz_comptes,
    P = prov(f, ligne(1), x),
    Cfg = [ config(pivot, wordnet30), config(perimetre_restreint, false),
            k_nomme(k_essai, [wordnet30, aat], [attestee], [], iconographie_fr, attestees_seules) ],
    Rel1 = 'rel:1', Rel2 = 'rel:2', Rel3 = 'rel:3',
    Termes = [ % un concept SANS attribut de catégorie, hors de l'AAT : non classé
               entree(wordnet30, '3.0', e1, sanscat, P, [concept-c1, langue-en]),
               concept(c1, wordnet30, '3.0', P, [glose-"g"]),
               relation(Rel1, lexicalisation, [e(wordnet30, '3.0', e1), c1], lecture, ressource_externe, P),
               qualification(Rel1, proposee, normal, [], []),
               % un concept de l'AAT sans attribut : `n`
               entree(aat, '1', e2, aatmot, P, [concept-c2, langue-en]),
               concept(c2, aat, '1', P, [type-"x"]),
               relation(Rel2, lexicalisation, [e(aat, '1', e2), c2], lecture, ressource_externe, P),
               qualification(Rel2, proposee, normal, [], []),
               % un concept `n` dont l'entrée dit `v` : signalé (compté), non corrigé
               entree(wordnet30, '3.0', e3, discord, P, [concept-c3, categorie-v, langue-en]),
               concept(c3, wordnet30, '3.0', P, [categorie-n, glose-"g"]),
               relation(Rel3, lexicalisation, [e(wordnet30, '3.0', e3), c3], lecture, ressource_externe, P),
               qualification(Rel3, proposee, normal, [], []) ],
    compiler:compiler(Cfg, Termes, Compile),
    compte(compiler_lexicalisations_sans_categorie, 1),
    compte(compiler_categorie_entree_differente_du_concept, 1),
    \+ member(mot_retenu_k(_, _, sanscat, _, _), Compile),
    \+ member(lexicalisation_k(_, _, sanscat, _, _, _, _), Compile),
    memberchk(mot_retenu_k(en, n, aatmot, [], [c2]), Compile),
    memberchk(mot_retenu_k(en, n, discord, [], [c3]), Compile).

:- end_tests(k_echelle_complet).

% --- la configuration du K complet ---------------------------------------------------------------------------------------------------
config_complet(C) :- ici_(D), atomic_list_concat([D, '/../../oedipamaas/k/configs/complet.pl'], C).
jugements_complet(C) :- ici_(D), atomic_list_concat([D, '/../../oedipamaas/k/configs/jugements_complet.pl'], C).

:- begin_tests(k_echelle_configuration).

test(la_configuration_se_lit_et_est_celle_d_un_k_sans_jugement) :-
    config_complet(C), lire_fichier_k(C, config, Ts),
    memberchk(k_nomme(k_complet_0_1, _, [attestee], _, _, attestees_seules), Ts),
    \+ member(jugement(_, _, _, _, _, _, _, _, _, _), Ts),
    memberchk(historique(aucun, Raison), Ts), Raison \== '',
    \+ member(config(historique_jugements, _), Ts),
    memberchk(config(wordnet_extraction, tout), Ts), memberchk(config(dbnary_entrees, toutes), Ts),
    memberchk(config(aat_extraction, tout), Ts).

test(le_fichier_des_jugements_est_vide) :-
    jugements_complet(J), lire_fichier_k(J, jugements, Ts), Ts == [].

test(aucun_adverbe_n_est_declare_et_les_empreintes_des_fichiers_lus_le_sont) :-
    config_complet(C), lire_fichier_k(C, config, Ts),
    memberchk(config(wordnet_autres_fichiers, Autres), Ts),
    findall(P, member(f(P, _), Autres), Ps), sort(Ps, [a, v]),
    forall(( member(config(wordnet_fichier, F), Ts) ; member(f(_, F), Autres) ), memberchk(config(empreinte_declaree, d(F, _)), Ts)).

:- end_tests(k_echelle_configuration).

% --- les aides d'échelle de la construction : mêmes résultats que leurs définitions naïves -------------------------------------
:- use_module('../../oedipamaas/k/format_k').
:- use_module('../../oedipamaas/k/compiler', []).
:- use_module('../../oedipamaas/k/valider', []).

ordre_naif(Listes, Termes) :-
    append(Listes, Tous), maplist(format_k:ordre_k, Tous, Paires), msort(Paires, Triees), pairs_values(Triees, Termes).

:- begin_tests(k_echelle_aides).

test(ordonner_termes_k_est_la_definition_naive) :-
    L1 = [ mode_k(zeta), licence("t", a, b, c, d), zz(3), mode_k(alpha) ],
    L2 = [ ressource("x", a, b, "y", c, d), zz(1), mode_k(mu), licence("a", a, b, c, d), yy(1, 2) ],
    L3 = [],
    ordonner_termes_k([L1, L2, L3], T), ordre_naif([L1, L2, L3], N), T == N,
    once(append(_, [zz(1), zz(3), yy(1, 2)], T)).

test(ordonner_termes_k_sans_terme_hors_schema_et_sur_listes_vides) :-
    ordonner_termes_k([[], []], T0), T0 == [],
    L = [ mode_k(b), mode_k(a), mode_k(b) ],
    ordonner_termes_k([L], T), T == [mode_k(a), mode_k(b), mode_k(b)].

test(ordonner_termes_k_garde_les_doublons_et_est_deterministe) :-
    L = [ licence("a", a, b, c, d), mode_k(a), licence("a", a, b, c, d) ],
    findall(T, ordonner_termes_k([L], T), Ts), length(Ts, 1), Ts = [T1], length(T1, 3).

test(assoc_derniere_gagne_la_derniere_valeur_l_emporte) :-
    compiler:assoc_derniere_gagne([a-1, b-2, a-3, c-4, b-5], A),
    assoc_to_list(A, Ps), Ps == [a-3, b-5, c-4].

test(assoc_derniere_gagne_vide_et_cles_composees) :-
    compiler:assoc_derniere_gagne([], A0), assoc_to_list(A0, []),
    compiler:assoc_derniere_gagne([f(2)-x, f(1)-y, f(2)-z], A), assoc_to_list(A, Ps), Ps == [f(1)-y, f(2)-z].

test(fichier_egal_aux_termes_distingue_egal_different_en_trop_en_moins, [setup(nouveau_dossier(D)), cleanup(true)]) :-
    chemin(D, 'k.pl', F),
    ecrire(F, "mode_k(a).\nmode_k(b).\n"),
    fichier_egal_aux_termes(F, k, [mode_k(a), mode_k(b)]),
    \+ fichier_egal_aux_termes(F, k, [mode_k(a), mode_k(c)]),
    \+ fichier_egal_aux_termes(F, k, [mode_k(a)]),
    \+ fichier_egal_aux_termes(F, k, [mode_k(a), mode_k(b), mode_k(c)]),
    \+ fichier_egal_aux_termes(F, k, []).

test(fichier_egal_aux_termes_vide, [setup(nouveau_dossier(D))]) :-
    chemin(D, 'vide.pl', F), ecrire(F, ""),
    fichier_egal_aux_termes(F, k, []),
    \+ fichier_egal_aux_termes(F, k, [mode_k(a)]).

test(fichier_egal_aux_termes_leve_une_erreur_de_lecture_meme_apres_une_difference, [setup(nouveau_dossier(D))]) :-
    chemin(D, 'mal.pl', F), ecrire(F, "mode_k(a).\nmode_k(b, c).\n"),
    catch(fichier_egal_aux_termes(F, k, [mode_k(z)]), error(k_lecture(_, _, _), _), Erreur = oui),
    Erreur == oui.

test(fichier_egal_aux_termes_fichier_absent_est_une_erreur, [setup(nouveau_dossier(D))]) :-
    chemin(D, 'absent.pl', F),
    catch(fichier_egal_aux_termes(F, k, []), error(k_lecture(_, _, _), _), Erreur = oui),
    Erreur == oui.

test(foncteurs_interroges_est_la_liste_des_foncteurs_que_les_regles_interrogent) :-
    valider:foncteurs_interroges(Fs),
    module_property(valider, file(Src)), read_file_to_string(Src, Texte, []),
    forall(schema(k, F/A, _),
           (   format(string(Motif), "t(~w(", [F]),
               (   sub_string(Texte, _, _, _, Motif) -> Dedans = oui ; Dedans = non ),
               (   memberchk(F/A, Fs) -> Liste = oui ; Liste = non ),
               (   ( Dedans == oui, Liste == non ) -> format(user_error, "foncteur interrogé mais non rangé : ~w/~w~n", [F, A]), fail ; true )
           )).

test(groupes_d_entrees_sont_les_groupes_naifs_d_au_moins_deux_entrees) :-
    E = [ entree(r1, v, a, "a", prov(f1, bloc(1), a), []), entree(r1, v, b, "b", prov(f1, bloc(2), b), []),
          entree(r1, v, a, "a", prov(f2, bloc(1), a), []), entree(r1, v, a, "A", prov(f3, bloc(1), a), [x-y]),
          entree(r2, v, a, "a", prov(f1, bloc(3), a), []), entree(r1, v, c, "c", prov(f1, bloc(4), c), []),
          entree(r1, v, c, "c", prov(f1, bloc(5), c), []) ],
    valider:charger_db(E),
    findall((R-Ve-I)-(contenu(F, A)-IdF), member(entree(R, Ve, I, F, prov(IdF, _, _), A), E), Ps0), keysort(Ps0, Ps),
    group_pairs_by_key(Ps, Tous), include([_-Cs]>>(Cs = [_, _|_]), Tous, Attendus),
    valider:groupes_d_entrees(Gs), Gs == Attendus, length(Gs, 2),
    valider:charger_db([]),
    valider:groupes_d_entrees(Vide), Vide == [].

test(identites_repetees_une_fois_chacune) :-
    valider:identites_repetees([a, a, a, b, c, c, d], R), R == [a, c],
    valider:identites_repetees([], R0), R0 == [],
    valider:identites_repetees([a, b], R1), R1 == [].

test(ordre_k_est_le_rang_un_pour_tout_foncteur_du_schema_et_9999_sinon) :-
    format_k:ordre_k(ressource("x", a, b, "y", c, d), N1-_), N1 == 1,
    format_k:ordre_k(mode_k(a), N2-_), N2 == 1,
    format_k:ordre_k(zz(1), N3-_), N3 == 9999,
    % l'ordre des termes du schéma est l'ordre standard (l'arité d'abord), non l'ordre des clauses de schema/3
    ordonner_termes_k([[ressource("x", a, b, "y", c, d)], [mode_k(a)]], T),
    T == [mode_k(a), ressource("x", a, b, "y", c, d)].

:- end_tests(k_echelle_aides).
