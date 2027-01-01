:- encoding(utf8).
/*  Les tests du K « Iconclass » (oedipamaas/k/configs/iconclass_04.pl ; oedipamaas/k/perimetre_graines.pl ; outils/k/graines_iconclass.pl), d'après la
    spécification du contrat : sur des ressources synthétiques inventées (aucune entrée d'une ressource réelle ; seule la lecture de la configuration livrée
    et de l'empreinte du fichier de graines touche /home/user/donnees).

    Ce que ces tests fixent :
      - les graines : le script les produit, triées, sans doublon, déterministes (deux exécutions, mêmes octets), avec leur empreinte et leurs décomptes ;
        les adverbes (catégorie r) et les langues autres que fr et en sont écartés ;
      - les clés d'une graine (cles_du_lemme/2) sont celles de connaissances_k:cles_du_mot/2 ;
      - la clôture : les synsets des graines (anglaises : WordNet ; françaises : WOLF ; le pivot de DBnary ; l'AAT), toutes catégories, et leurs ANCÊTRES ;
        ni les fils, ni les frères ; les sens ouverts des trois catégories (jamais l'adverbe) ;
      - l'identité des entrées DBnary à plusieurs étiquettes (SPECIFICATION_K.md, § 2.2) : une entrée par étiquette, IRI suivie de la forme exacte, sans
        violation INV-ID2 ; une entrée à une étiquette garde l'IRI ; les deux étiquettes s'alignent par les traductions de l'entrée ;
      - la configuration : mode complet, périmètre restreint (lexique_partiel pour fr et en), aucun jugement, empreinte du fichier de graines déclarée
        (une empreinte fausse est une violation INV-R2) ;
      - les catégories des verbes et des adjectifs ; les comptes de la lecture à blanc de DBnary ne sont pas doublés.  */
:- use_module(library(plunit)).
:- use_module(library(readutil)).
:- use_module(library(process)).
:- use_module(library(filesex)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module('../../oedipamaas/k/lire_k').
:- use_module('../../oedipamaas/k/flux').
:- use_module('../../oedipamaas/k/cles').
:- use_module('../../oedipamaas/k/connaissances_k', []).

:- dynamic ici_/1, a_nettoyer/1.
:- prolog_load_context(directory, D), assertz(ici_(D)).
:- at_halt(( getenv('OEDIPAMAAS_K_CONSERVER', _) -> true ; forall(retract(a_nettoyer(D)), catch(delete_directory_and_contents(D), _, true)) )).

nouveau_dossier(D) :- tmp_file(k_iconclass, D), make_directory_path(D), assertz(a_nettoyer(D)).
ecrire(Chemin, Texte) :-
    file_directory_name(Chemin, Dir), make_directory_path(Dir),
    setup_call_cleanup(open(Chemin, write, S, [encoding(utf8)]), write(S, Texte), close(S)).
chemin(D, N, P) :- atomic_list_concat([D, '/', N], P).
sha(Chemin, Hex) :- empreinte_fichier(Chemin, Hex).
depot(Rel, Chemin) :- ici_(D), atomic_list_concat([D, '/../../', Rel], Chemin).

% --- le script des graines ------------------------------------------------------------------------------------------------------------
base_libelles("% les libellés lus (synthétiques)
:- module(libelles_lus, [partie/7]).
:- encoding(utf8).
partie('1', en, 1, propre, 'Big lions', [], [phrase([mot(1,'Big',big,'ADJ',[],2,amod,0,3),mot(2,lions,lion,'NOUN',[],0,root,4,9),mot(3,runs,run,'VERB',[],0,x,0,0),mot(4,'Rome','Rome','PROPN',[],0,x,0,0),mot(5,the,the,'DET',[],0,x,0,0)])]).
partie('1', fr, 1, propre, 'Grands lions', [], [phrase([mot(1,'Grands',grand,'ADJ',[],2,amod,0,6),mot(2,lions,lion,'NOUN',[],0,root,7,12),mot(3,vite,vite,'ADV',[],0,x,0,0)])]).
partie('2', de, 1, propre, 'Loewe', [], [phrase([mot(1,'Loewe',loewe,'NOUN',[],0,root,0,5)])]).
").
base_definitions("% les définitions (synthétiques)
:- module(definitions_index, [definition/3, statut/4, sens/5]).
:- encoding(utf8).
definition('1', en, def(rubrique,[un_de([[nom(['ABSTRACT ART']),mot(sacred)]])],[],[],[])).
definition('1', fr, def(rubrique,[un_de([[nom(['ART']),mot('sacré')]])],[],[],[])).
definition('2', de, def(rubrique,[un_de([[mot(heilig)]])],[],[],[])).
statut('1', fr, non_prise_en_charge, [rubrique]).
sens('1', fr, 'sacré', [100000001, 400000004], [bilingue]).
sens('1', fr, marcher, [200000002], []).
sens('1', fr, joli, [300000003], []).
sens('1', fr, vite, [400000005], []).
sens('1', en, mystery, [], [aucun]).
").
% ce que le contrat dit des graines de cette base : (langue, catégorie, lemme), l'adverbe (400000004, 400000005) et l'allemand écartés,
% le nombre du texte devenu atome ; `?` : un mot de définition sans catégorie connue
graines_attendues([ graine(en, a, big), graine(en, n, lion), graine(en, v, run),
                    graine(fr, a, grand), graine(fr, n, lion),
                    graine(en, '?', 'abstract art'), graine(en, '?', sacred), graine(fr, '?', art), graine(fr, '?', 'sacré'),
                    graine(fr, n, 'sacré'), graine(fr, v, marcher), graine(fr, a, joli), graine(en, '?', mystery) ]).

graines_script(D, Sortie) :-
    chemin(D, base, Base), chemin(D, Sortie, Sor),
    base_libelles(L), ecrire_dans(Base, 'libelles_lus.pl', L),
    base_definitions(Df), ecrire_dans(Base, 'definitions_index.pl', Df),
    depot('outils/k/graines_iconclass.pl', Script),
    process_create(path(swipl), [Script, '--base', Base, '--sortie', Sor], [stdout(pipe(O)), stderr(pipe(E)), process(P)]),
    read_string(O, _, _), read_string(E, _, _), close(O), close(E),
    process_wait(P, exit(Code)), Code == 0.
ecrire_dans(Dir, Nom, Texte) :- chemin(Dir, Nom, F), ecrire(F, Texte).

:- begin_tests(k_iconclass_graines).

test(le_script_produit_les_graines_attendues_triees_sans_doublon, [setup(nouveau_dossier(D))]) :-
    graines_script(D, s1), chemin(D, 's1/graines.pl', F), lire_termes(F, graines, Gs),
    graines_attendues(Att), msort(Att, AttS), Gs == AttS,
    sort(Gs, Gs).                                                % triées et sans doublon

test(deux_executions_donnent_les_memes_octets_et_la_meme_empreinte, [setup(nouveau_dossier(D))]) :-
    graines_script(D, s1), graines_script(D, s2),
    chemin(D, 's1/graines.pl', F1), chemin(D, 's2/graines.pl', F2),
    read_file_to_string(F1, T1, []), read_file_to_string(F2, T2, []), T1 == T2,
    sha(F1, H1), sha(F2, H2), H1 == H2,
    chemin(D, 's1/graines.pl.sha256', FS), read_file_to_string(FS, S, []), split_string(S, "\n", "", [Dit|_]), atom_string(H1, Dit),
    chemin(D, 's1/decomptes.tsv', Dc1), chemin(D, 's2/decomptes.tsv', Dc2),
    read_file_to_string(Dc1, X1, []), read_file_to_string(Dc2, X2, []), X1 == X2.

test(les_decomptes_sont_par_origine_langue_et_categorie, [setup(nouveau_dossier(D))]) :-
    graines_script(D, s1), chemin(D, 's1/decomptes.tsv', F), read_file_to_string(F, T, []),
    split_string(T, "\n", "", Ls),
    forall(member(L, ["libelle\ten\tn\t1", "libelle\ten\ta\t1", "libelle\ten\tv\t1", "libelle\tfr\tn\t1", "libelle\tfr\ta\t1",
                      "def_sens\tfr\tn\t1", "def_sens\tfr\tv\t1", "def_sens\tfr\ta\t1", "def_nom\ten\t?\t1", "def_mot\tfr\t?\t1"]),
           memberchk(L, Ls)),
    % les langues écartées sont dites, jamais gardées
    memberchk("hors_fr_en\tde\tlibelle\t(langue ecartee)", Ls),
    \+ sub_string(T, _, _, _, "loewe").

test(les_adverbes_et_l_allemand_ne_sont_pas_des_graines, [setup(nouveau_dossier(D))]) :-
    graines_script(D, s1), chemin(D, 's1/graines.pl', F), lire_termes(F, graines, Gs),
    \+ memberchk(graine(_, _, vite), Gs), \+ memberchk(graine(_, _, loewe), Gs), \+ memberchk(graine(_, _, heilig), Gs),
    \+ memberchk(graine(_, _, 'Rome'), Gs).                      % un nom propre (PROPN) n'est pas une graine

test(une_base_sans_fichier_est_une_erreur, [setup(nouveau_dossier(D))]) :-
    chemin(D, vide, Base), make_directory_path(Base), chemin(D, sortie, Sor),
    depot('outils/k/graines_iconclass.pl', Script),
    process_create(path(swipl), [Script, '--base', Base, '--sortie', Sor], [stdout(null), stderr(null), process(P)]),
    process_wait(P, exit(Code)), Code \== 0.

:- end_tests(k_iconclass_graines).

% --- les clés d'une graine -------------------------------------------------------------------------------------------------------------
:- begin_tests(k_iconclass_cles).

test(cles_du_lemme_est_cles_du_mot_du_noyau) :-
    forall(member(W, ['Lion', lion, 'sous-créature', 'tête_de_mort', 'Saint-Jérôme', 'a-b_c', 'İstanbul', 'ÉCOLE', '12', 'chien  de garde']),
           (   cles_du_lemme(W, C1), connaissances_k:cles_du_mot(W, C2), C1 == C2 )).

test(cles_du_lemme_donne_la_cle_et_ses_variantes_trait_d_union_et_soulignement) :-
    cles_du_lemme('sous-créature', Cs), Cs == ['sous créature', 'sous-créature'],
    cles_du_lemme('a_b', Cs2), Cs2 == ['a b', 'a_b'],
    cles_du_lemme(lion, Cs3), Cs3 == [lion].

:- end_tests(k_iconclass_cles).

% --- des ressources synthétiques pour un K « par graines » ---------------------------------------------------------------------------------
% WordNet : noms 91000001 (racine « orb ») ; 91000002 « flibber » (graine anglaise) ; 91000003 « glorp » (fils de la graine : exclu) ; 91000004 « quibble »
% (frère : exclu) ; 91000005 « isole » ; 91000006 « wugwump » (que vise le pivot de DBnary pour « machin ») ; verbes 91000010 « zip » (exclu), 91000011 « flibber »
% (même clé que le nom : une graine est indifférente à sa catégorie), 91000012 « move » (son hyperonyme), 91000013 « orb » (hors de l'extrait, de la clé d'un
% nom de l'extrait : un sens ouvert verbal) ; adjectifs 91000020 « glorpy » (que vise « glorpesque » de WOLF) et 91000021 « flabby » (satellite, exclu).
noms("  1 Echantillon synthetique : licence inventee
91000001 03 n 01 orb 0 002 ~ 91000002 n 0000 ~ 91000004 n 0000 | racine inventee
91000002 03 n 01 flibber 0 002 @ 91000001 n 0000 ~ 91000003 n 0000 | la graine anglaise
91000003 03 n 01 glorp 0 001 @ 91000002 n 0000 | fils de la graine, hors de la cloture
91000004 03 n 01 quibble 0 001 @ 91000001 n 0000 | frere de la graine, hors de la cloture
91000005 03 n 01 isole 0 000 | un nom sans parent
91000006 03 n 01 wugwump 0 001 @ 91000001 n 0000 | la cible du pivot de DBnary
").
verbes("  1 Echantillon synthetique : licence inventee
91000010 29 v 01 zip 0 001 @ 91000012 v 0000 00 | un verbe hors de la cloture
91000011 29 v 01 flibber 0 001 @ 91000012 v 0000 00 | un verbe qui a la cle de la graine
91000012 29 v 01 move 0 000 00 | l hyperonyme verbal
91000013 29 v 01 orb 0 001 @ 91000012 v 0000 00 | un verbe hors de l extrait, de la cle d un nom de l extrait
").
adjectifs("  1 Echantillon synthetique : licence inventee
91000020 00 a 01 glorpy(a) 0 000 | un adjectif
91000021 00 s 01 flabby 0 000 | un satellite hors de la cloture
").
wolf("# wolf\tfra\thttps://example.invalid/synthetique\tCeCILL-C
91000002-n\tfra:lemma\tbidule
91000002-n\tfra:lemma\tbidulle
91000012-v\tfra:lemma\tmouvoir
91000013-v\tfra:lemma\tbidule
91000020-a\tfra:lemma\tglorpesque
91000021-a\tfra:lemma\tflasque
91000030-r\tfra:lemma\tbidule
").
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
    dbnary:writtenForm \"wugwump\"@en .

dbn-fra:bidule__nom__1 a ontolex:LexicalEntry, ontolex:Word ;
    rdfs:label \"bidule\"@fr, \"bidulle\"@fr ;
    lexinfo:partOfSpeech lexinfo:noun ;
    ontolex:sense dbn-fra:__ws_1_bidule__nom__1 .

dbn-fra:__ws_1_bidule__nom__1 a ontolex:LexicalSense .

dbn-fra:__tr_eng_1_bidule__nom__1 a dbnary:Translation ;
    dbnary:isTranslationOf dbn-fra:bidule__nom__1 ;
    dbnary:targetLanguage lexvo:eng ;
    dbnary:writtenForm \"flibber\"@en .

dbn-fra:solo__nom__1 a ontolex:LexicalEntry, ontolex:Word ;
    rdfs:label \"solo\"@fr ;
    lexinfo:partOfSpeech lexinfo:noun ;
    ontolex:sense dbn-fra:__ws_1_solo__nom__1 .

dbn-fra:__ws_1_solo__nom__1 a ontolex:LexicalSense .
").
dbnary_enhancement("@prefix dbnary: <http://kaiko.getalp.org/dbnary#> .
@prefix dbn-fra: <http://kaiko.getalp.org/dbnary/fra/> .

dbn-fra:__tr_eng_1_machin__nom__1 dbnary:isTranslationOf dbn-fra:__ws_1_machin__nom__1 .
dbn-fra:__tr_eng_1_bidule__nom__1 dbnary:isTranslationOf dbn-fra:__ws_1_bidule__nom__1 .
").
dbnary_lime("@prefix dbnary: <http://kaiko.getalp.org/dbnary#> .
@prefix lime: <http://www.w3.org/ns/lemon/lime#> .
@prefix dcterms: <http://purl.org/dc/terms/> .

<http://kaiko.getalp.org/dbnary/fra/fra_dbnary_lexicon> a lime:Lexicon ;
    dbnary:wiktionaryDumpVersion \"20261101\" ;
    dcterms:created \"2026-11-01\" .
").
% l'AAT : 91000100 « créature synthétique », son fils 91000101 « sous créature » (la graine française « sous-créature » : la variante du trait d'union),
% son petit-fils 91000102 (exclu), et 91000200, hors de toute branche, dont le libellé anglais « orb » est la clé d'un nom de l'extrait (un sens ouvert)
aat_h("<http://vocab.getty.edu/aat/91000101> <http://vocab.getty.edu/ontology#broaderPreferred> <http://vocab.getty.edu/aat/91000100> .
<http://vocab.getty.edu/aat/91000102> <http://vocab.getty.edu/ontology#broaderPreferred> <http://vocab.getty.edu/aat/91000101> .
").
aat_s("<http://vocab.getty.edu/aat/91000100> <http://www.w3.org/1999/02/22-rdf-syntax-ns#type> <http://vocab.getty.edu/ontology#Concept> .
<http://vocab.getty.edu/aat/91000101> <http://www.w3.org/1999/02/22-rdf-syntax-ns#type> <http://vocab.getty.edu/ontology#Concept> .
<http://vocab.getty.edu/aat/91000102> <http://www.w3.org/1999/02/22-rdf-syntax-ns#type> <http://vocab.getty.edu/ontology#Concept> .
<http://vocab.getty.edu/aat/91000200> <http://www.w3.org/1999/02/22-rdf-syntax-ns#type> <http://vocab.getty.edu/ontology#Concept> .
").
aat_t("<http://vocab.getty.edu/aat/91000100> <http://www.w3.org/2008/05/skos-xl#prefLabel> <http://vocab.getty.edu/aat/term/9200000001> .
<http://vocab.getty.edu/aat/term/9200000001> <http://www.w3.org/2008/05/skos-xl#literalForm> \"créature synthétique\"@fr .
<http://vocab.getty.edu/aat/91000101> <http://www.w3.org/2008/05/skos-xl#prefLabel> <http://vocab.getty.edu/aat/term/9200000002> .
<http://vocab.getty.edu/aat/term/9200000002> <http://www.w3.org/2008/05/skos-xl#literalForm> \"sous créature\"@fr .
<http://vocab.getty.edu/aat/91000102> <http://www.w3.org/2008/05/skos-xl#prefLabel> <http://vocab.getty.edu/aat/term/9200000003> .
<http://vocab.getty.edu/aat/term/9200000003> <http://www.w3.org/2008/05/skos-xl#literalForm> \"sous-sous créature\"@fr .
<http://vocab.getty.edu/aat/91000200> <http://www.w3.org/2008/05/skos-xl#prefLabel> <http://vocab.getty.edu/aat/term/9200000004> .
<http://vocab.getty.edu/aat/term/9200000004> <http://www.w3.org/2008/05/skos-xl#literalForm> \"orb\"@en .
").
% les graines du K d'essai (le fichier que produirait le script)
graines_k("graine(en,n,flibber).
graine(fr,n,machin).
graine(fr,a,glorpesque).
graine(fr,n,'sous-créature').
graine(en,v,absent).
").

ecrire_bz2(Chemin, Texte) :-
    file_name_extension(Brut, bz2, Chemin), ecrire(Brut, Texte),
    process_create(path(bzip2), ['-f', '-q', Brut], [process(P)]), process_wait(P, exit(0)).

% écrit les ressources inventées sous D et rend la configuration (liste de termes) du K par graines d'essai ;
% ShaGraines : l'empreinte déclarée du fichier de graines (`vraie` : celle du fichier ; sinon la valeur donnée)
ecrire_ressources(D, ShaGraines, Config) :-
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
    chemin(D, 'graines/graines.pl', G), graines_k(TG), ecrire(G, TG),
    chemin(D, 'jugements_vide.pl', J), ecrire(J, "% aucun jugement\n"),
    maplist(sha, [N, V, A, W, DO, DE, DL, Zip], [HN, HV, HA, HW, HDO, HDE, HDL, HZ]),
    (   ShaGraines == vraie -> sha(G, HG) ; HG = ShaGraines ),
    chemin(D, wn, RWn), chemin(D, omw, ROmw), chemin(D, dbnary, RDb), chemin(D, aat, RAat), chemin(D, graines, RGr),
    Config = [
        config(nom_de_la_configuration, 'iconclass synthetique'),
        config(pivot, wordnet30),
        config(perimetre_restreint, true),
        config(familles_editoriales, [wordnet, thesaurus]),
        config(jugements, 'jugements_vide.pl'),
        config(redaction_fichier, 'config.pl'),
        historique(aucun, 'K d essai : aucun jugement'),
        k_nomme(k_iconclass_essai, [wordnet30, wolf, dbnary_fr, aat, redaction], [attestee], [], iconographie_fr, complet),
        regle_statut(statut_effectif_0_1, '0.1', 'regle du statut effectif de l essai'),
        regle_passage('regle:hyperonymie_vers_inclusion_0_1', '0.1', 'l hyperonymie nominale de l essai vaut inclusion',
                      'justification de l essai', hyperonymie, inclusion,
                      [instance_n_est_pas_une_inclusion, hierarchie_documentaire_n_est_jamais_une_inclusion]),
        ressource(wordnet30, '3.0', 'licence WordNet de l essai', wordnet, 'https://example.invalid/wordnet', '2026-11-23'),
        ressource(wolf, 'essai 1.0 (fra)', 'CeCILL-C', wolf, 'https://example.invalid/wolf', '2026-11-24'),
        ressource(dbnary_fr, 'extraction essai du dump 20261101', 'CC BY-SA 4.0', dbnary, 'https://example.invalid/dbnary', '2026-11-28'),
        ressource(aat, 'essai, Last-Modified 17/10/2026', 'ODC-By 1.0', thesaurus, 'https://example.invalid/aat', '2026-11-28'),
        ressource(redaction, '0.1', 'propre au projet', redaction, 'ecrit a la main', '2026-12-06'),
        ressource(graines_iconclass, '0.4', 'CC0 1.0 (essai)', redaction, 'graines d essai', '2026-12-07'),
        licence(wordnet30, 'licence WordNet de l essai', oui, non, avec_attribution),
        licence(wolf, 'CeCILL-C', oui, oui, partage_identique),
        licence(dbnary_fr, 'CC BY-SA 4.0', oui, oui, partage_identique),
        licence(aat, 'ODC-By 1.0', oui, non, avec_attribution),
        licence(redaction, 'propre au projet', non, non, permise),
        licence(graines_iconclass, 'CC0 1.0 (essai)', non, non, permise),
        config(chemins_ressource, r(wordnet30, RWn)), config(chemins_ressource, r(wolf, ROmw)),
        config(chemins_ressource, r(dbnary_fr, RDb)), config(chemins_ressource, r(aat, RAat)),
        config(chemins_ressource, r(graines_iconclass, RGr)),
        config(empreinte_declaree, d(N, HN)), config(empreinte_declaree, d(V, HV)), config(empreinte_declaree, d(A, HA)),
        config(empreinte_declaree, d(W, HW)), config(empreinte_declaree, d(DO, HDO)), config(empreinte_declaree, d(DE, HDE)),
        config(empreinte_declaree, d(DL, HDL)), config(empreinte_declaree, d(Zip, HZ)), config(empreinte_declaree, d(G, HG)),
        config(graines_fichier, G),
        config(sens_ouverts_categories, [n, v, a]),
        config(wordnet_fichier, N), config(wordnet_version, '3.0'), config(wordnet_extraction, selection),
        config(wordnet_autres_fichiers, [f(v, V), f(a, A)]),
        config(wolf_fichier, W), config(wolf_version, 'essai 1.0 (fra)'),
        config(dbnary_dossier, RDb), config(dbnary_version, 'extraction essai du dump 20261101'),
        config(dbnary_telechargement, '2026-11-28'), config(dbnary_ontolex, 'fr_dbnary_ontolex.ttl.bz2'),
        config(dbnary_enhancement, 'fr_dbnary_enhancement.ttl.bz2'), config(dbnary_lime, 'fr_dbnary_lime.ttl.bz2'),
        config(dbnary_entrees, cles),
        config(aat_zip, Zip), config(aat_version, 'essai, Last-Modified 17/10/2026'), config(aat_extraction, selection),
        config(aat_membre_hierarchie, 'AATOut_HierarchicalRels.nt'), config(aat_membre_sujets, 'AATOut_1Subjects.nt'),
        config(aat_membre_termes, 'AATOut_2Terms.nt')
    ].

construire_graines(D, ShaGraines, Code, Sortie) :-
    ecrire_ressources(D, ShaGraines, Cfg), chemin(D, 'config.pl', Config),
    setup_call_cleanup(open(Config, write, S, [encoding(utf8)]), forall(member(T, Cfg), format(S, "~q.~n", [T])), close(S)),
    chemin(D, sortie, Sortie),
    depot('oedipamaas/k/construire.pl', Construire),
    process_create(path(swipl), [Construire, '--config', Config, '--sortie', Sortie],
                   [stdout(pipe(O)), stderr(pipe(E)), process(P)]),
    read_string(O, _, _), read_string(E, _, Err), close(O), close(E),
    process_wait(P, exit(Code)),
    (   Code > 1 -> format(user_error, "construire a échoué (~w) : ~s~n", [Code, Err]) ; true ).

:- dynamic k_construit/4.
% la construction d'essai, faite une fois : code, termes de k.pl, manifeste, dossier
k_graines(Code, Termes, Man) :- k_graines(vraie, Code, Termes, Man, _).
k_graines(Sha, Code, Termes, Man, Sortie) :-
    (   k_construit(Sha, Code, Termes, Man-Sortie) -> true
    ;   nouveau_dossier(D), construire_graines(D, Sha, Code, Sortie),
        chemin(Sortie, 'k.pl', KPl), chemin(Sortie, 'manifeste.pl', MPl),
        lire_termes(KPl, k, Termes), lire_termes(MPl, manifeste, Man),
        assertz(k_construit(Sha, Code, Termes, Man-Sortie))
    ).
comptes_du(Man, C, N) :- member(comptes(C0, N), Man), atom(C0), C0 == C, !.
compte_de(Man, C, N) :- ( comptes_du(Man, C, N0) -> N = N0 ; N = 0 ).

:- begin_tests(k_iconclass_extraction, [condition(\+ getenv('OEDIPAMAAS_K_SAUTER_ECHELLE', _))]).

test(la_construction_aboutit_sans_violation_primaire_ni_derivee) :- k_graines(0, _, _).

test(les_concepts_de_wordnet_sont_les_graines_et_leurs_ancetres_toutes_categories) :-
    k_graines(_, Ts, _),
    findall(C, member(concept(C, wordnet30, _, _, _), Ts), Cs0), sort(Cs0, Cs),
    % graines : flibber (nom 91000002 et verbe 91000011), WOLF « glorpesque » (adjectif 91000020), le pivot de « machin » (nom 91000006) ;
    % ancêtres : 91000001 (nom), 91000012 (verbe)
    Cs == ['wn30:91000001-n', 'wn30:91000002-n', 'wn30:91000006-n', 'wn30:91000011-v', 'wn30:91000012-v', 'wn30:91000020-a'].

test(ni_les_fils_ni_les_freres_ni_les_autres_synsets) :-
    k_graines(_, Ts, _),
    forall(member(C, ['wn30:91000003-n', 'wn30:91000004-n', 'wn30:91000005-n', 'wn30:91000010-v', 'wn30:91000013-v', 'wn30:91000021-a']),
           \+ memberchk(concept(C, wordnet30, _, _, _), Ts)),
    \+ memberchk(entree(wordnet30, _, _, glorp, _, _), Ts).

test(les_concepts_de_l_aat_sont_les_graines_et_leurs_ancetres) :-
    k_graines(_, Ts, _),
    findall(C, member(concept(C, aat, _, _, _), Ts), Cs0), sort(Cs0, Cs),
    Cs == ['aat:91000100', 'aat:91000101'],            % la graine « sous-créature » trouve « sous créature » (variante du trait d'union) ; ni fils ni 91000200
    memberchk(relation(_, hierarchie_documentaire, ['aat:91000101', 'aat:91000100', _], lecture, ressource_externe, _), Ts).

test(wolf_ne_donne_que_les_lignes_des_synsets_de_l_extrait) :-
    k_graines(_, Ts, _),
    findall(I, member(entree(wolf, _, I, _, _, _), Ts), Is0), sort(Is0, Is),
    Is == ['91000002-n/bidule', '91000002-n/bidulle', '91000012-v/mouvoir', '91000020-a/glorpesque'].

test(dbnary_ne_garde_que_les_entrees_dont_la_cle_est_celle_d_une_entree_de_l_extrait) :-
    % « machin » (la graine française) n'a aucune entrée : sa clé n'est celle d'aucune entrée de l'extrait (la définition de l'étude), alors que son
    % concept (wugwump) y est ; « solo » non plus ; « bidule » et « bidulle » sont des formes de WOLF dans l'extrait
    k_graines(_, Ts, _),
    findall(F, ( member(entree(dbnary_fr, _, _, F, _, A), Ts), memberchk(langue-fr, A) ), Fs0), sort(Fs0, Fs),
    Fs == [bidule, bidulle],
    memberchk(concept('wn30:91000006-n', wordnet30, _, _, _), Ts).

test(les_sens_ouverts_sont_cherches_dans_les_trois_categories_jamais_l_adverbe) :-
    k_graines(_, Ts, _),
    memberchk(sens_ouvert_k(wordnet30, orb, orb, en, 'wn30:91000013-v', _), Ts),         % le verbe hors de l'extrait, de la clé d'un nom de l'extrait
    memberchk(sens_ouvert_k(wolf, bidule, bidule, fr, 'wn30:91000013-v', _), Ts),
    \+ ( member(sens_ouvert_k(_, _, _, _, C, _), Ts), sub_atom(C, _, 2, 0, '-r') ),
    memberchk(sens_ouvert_k(aat, orb, orb, en, 'aat:91000200', _), Ts).

test(les_comptes_de_la_selection) :-
    k_graines(_, _, Man),
    compte_de(Man, graines_g1_wordnet, 2), compte_de(Man, graines_g1_wolf, 1), compte_de(Man, graines_g1_dbnary, 1),
    compte_de(Man, graines_s_wordnet, 6), compte_de(Man, aat_graines_concepts_de_depart, 1), compte_de(Man, aat_graines_concepts_retenus, 2),
    compte_de(Man, graines_lues, 5).

test(la_lecture_a_blanc_de_dbnary_ne_double_pas_les_comptes) :-
    k_graines(_, _, Man),
    compte_de(Man, dbnary_entrees_lues, 3),            % les trois entrées du dump d'essai : lues une fois pour le comptes de la construction, non deux
    compte_de(Man, dbnary_entrees_a_plusieurs_etiquettes, 2).

:- end_tests(k_iconclass_extraction).

:- begin_tests(k_iconclass_dbnary_etiquettes, [condition(\+ getenv('OEDIPAMAAS_K_SAUTER_ECHELLE', _))]).

test(une_entree_par_etiquette_iri_et_forme_exacte) :-
    k_graines(_, Ts, _),
    findall(I-F, member(entree(dbnary_fr, _, I, F, _, _), Ts), Ps),
    Iri = 'http://kaiko.getalp.org/dbnary/fra/bidule__nom__1',
    atom_concat(Iri, '/bidule', I1), atom_concat(Iri, '/bidulle', I2),
    memberchk(I1-bidule, Ps), memberchk(I2-bidulle, Ps),
    \+ memberchk(Iri-_, Ps).                                    % l'IRI nue n'est l'identité d'aucune étiquette de l'entrée à plusieurs étiquettes

test(le_bloc_lu_reste_celui_de_l_entree_et_les_attributs_sont_ceux_de_l_entree) :-
    k_graines(_, Ts, _),
    Iri = 'http://kaiko.getalp.org/dbnary/fra/bidule__nom__1',
    atom_concat(Iri, '/bidulle', I2),
    memberchk(entree(dbnary_fr, _, I2, bidulle, prov(_, bloc(Iri), I2), A), Ts),
    memberchk(categorie-noun, A), memberchk(langue-fr, A), memberchk(nombre_de_sens-1, A).

test(aucune_violation_inv_id2_et_aucun_doublon) :-
    k_graines(Code, Ts, Man),
    Code == 0,
    memberchk(violations(0, 0, S), Man), S == 0,
    findall(I, member(entree(dbnary_fr, _, I, _, _, _), Ts), Is), msort(Is, Ms), sort(Is, Us), Ms == Us.

test(les_deux_etiquettes_s_alignent_par_les_traductions_de_l_entree) :-
    k_graines(_, Ts, _),
    Iri = 'http://kaiko.getalp.org/dbnary/fra/bidule__nom__1',
    forall(member(Et, ['/bidule', '/bidulle']),
           (   atom_concat(Iri, Et, I),
               memberchk(alignement(_, dbnary_fr, _, I, wordnet30, _, 'wn30:91000002-n', _, proposee, Via), Ts),
               Via == ['http://kaiko.getalp.org/dbnary/fra/__tr_eng_1_bidule__nom__1'] )).

test(les_traductions_citent_l_iri_de_l_entree) :-
    k_graines(_, Ts, _),
    memberchk(entree(dbnary_fr, _, 'http://kaiko.getalp.org/dbnary/fra/__tr_eng_1_bidule__nom__1', flibber, _, A), Ts),
    memberchk(traduction_de-'http://kaiko.getalp.org/dbnary/fra/bidule__nom__1', A).

:- end_tests(k_iconclass_dbnary_etiquettes).

:- begin_tests(k_iconclass_configuration, [condition(\+ getenv('OEDIPAMAAS_K_SAUTER_ECHELLE', _))]).

test(le_k_d_essai_est_en_mode_complet_et_a_perimetre_restreint) :-
    k_graines(_, Ts, Man),
    memberchk(mode_k(complet), Ts), memberchk(perimetre_restreint_k(true), Ts),
    memberchk(lexique_partiel_k(fr), Ts), memberchk(lexique_partiel_k(en), Ts),
    memberchk(k_nomme(k_iconclass_essai, _, _, _, iconographie_fr, complet), Man), memberchk(mode(complet), Man),
    memberchk(usage(normal), Man), memberchk(historique_aucun(R), Man), R \== '',
    \+ member(jugement(_, _, _, _, _, _, _, _, _, _), Ts).

test(le_fichier_de_graines_est_une_ressource_lue_avec_son_empreinte) :-
    k_graines(_, _, Man),
    memberchk(fichier(_, graines_iconclass, 'graines.pl', Sha, _), Man),
    k_graines(vraie, _, _, _, Sortie), file_directory_name(Sortie, D), chemin(D, 'graines/graines.pl', G), sha(G, Sha).

test(une_empreinte_declaree_fausse_est_une_violation_inv_r2) :-
    Fausse = '0000000000000000000000000000000000000000000000000000000000000000',
    k_graines(Fausse, Code, _, _, Sortie),
    Code == 1,
    chemin(Sortie, 'violations.pl', V), lire_termes(V, violations, Vs),
    memberchk(violation('INV-R2', primaire, _, _), Vs).

test(deux_constructions_donnent_le_meme_k_pl, [setup(nouveau_dossier(D))]) :-
    construire_graines(D, vraie, 0, S1),
    nouveau_dossier(D2), construire_graines(D2, vraie, 0, S2),
    % les chemins des dossiers diffèrent : on compare les termes d'entrée sans les fichiers de provenance
    chemin(S1, 'k.pl', K1), chemin(S2, 'k.pl', K2),
    lire_termes(K1, k, T1), lire_termes(K2, k, T2),
    exclude(est_fichier, T1, U1), exclude(est_fichier, T2, U2), U1 == U2.
est_fichier(fichier(_, _, _, _, _)).

test(les_verbes_et_les_adjectifs_ont_leur_categorie_dans_les_sens_compiles) :-
    k_graines(_, Ts, Man),
    memberchk(fondement_k(sens(fr, v, mouvoir, 'wn30:91000012-v'), _), Ts),
    memberchk(fondement_k(sens(fr, a, glorpesque, 'wn30:91000020-a'), _), Ts),
    memberchk(fondement_k(sens(en, v, flibber, 'wn30:91000011-v'), _), Ts),
    memberchk(fondement_k(sens(en, n, flibber, 'wn30:91000002-n'), _), Ts),
    compte_de(Man, compiler_lexicalisations_sans_categorie, 0),
    compte_de(Man, compiler_categorie_entree_differente_du_concept, 0).

:- end_tests(k_iconclass_configuration).

% --- l'inclusion par la règle de passage non attestée, en mode complet (décision de l'orchestrateur du 07/12, NOYAU_0_4.md, § 1.2) -----------------------
:- begin_tests(k_iconclass_inclusion_hypothetique, [condition(\+ getenv('OEDIPAMAAS_K_SAUTER_ECHELLE', _))]).

inclusions_de_la_regle(Ts, Incs) :-
    findall(inclusion_k(A, B, R, Rel, P), ( member(inclusion_k(A, B, R, Rel, P), Ts), sub_atom(R, 0, _, _, 'regle:') ), Incs).

test(sans_jugement_la_regle_est_proposee_et_les_hyperonymies_deviennent_des_inclusions_hypothetiques) :-
    k_graines(0, Ts, _),
    memberchk(qualification('regle:hyperonymie_vers_inclusion_0_1', proposee, normal, [], []), Ts),
    inclusions_de_la_regle(Ts, Incs), Incs \== [],
    forall(member(inclusion_k(A, B, _, Rel, _), Incs),
           (   findall(F, member(fondement_k(inclus(A, B), F), Ts), [Fond]),
               Fond = hypothese(connaissance_non_attestee, prov_k(Items, []), conditions(toutes, iconographie_fr)),
               memberchk(rel(Rel), Items), memberchk(regle('regle:hyperonymie_vers_inclusion_0_1'), Items)
           )).

test(aucune_inclusion_n_est_certaine_sans_jugement_et_sans_postulat) :-
    k_graines(0, Ts, _),
    \+ ( member(fondement_k(inclus(_, _), F), Ts), ( F = attestee(_) ; F = postulat(_, _) ) ),
    \+ member(postulat_retenu_k(_, _), Ts).

test(les_instances_et_la_hierarchie_documentaire_ne_passent_toujours_pas_en_inclusion) :-
    k_graines(0, Ts, _),
    forall(( member(inclusion_k(A, B, _, _, _), Ts) ),
           (   sub_atom(A, 0, _, _, 'wn30:'), sub_atom(B, 0, _, _, 'wn30:'),
               memberchk(relation(_, hyperonymie, [A, B], _, _, _), Ts) )).

test(le_k_est_chargeable_et_ses_inclusions_sont_des_hypotheses_avec_sous) :-
    k_graines(_, Ts, _),
    inclusions_de_la_regle(Ts, [inclusion_k(A, B, _, _, _)|_]),
    k_graines(vraie, _, _, _, Sortie),
    connaissances_k:charger(Sortie),
    connaissances_k:noeud(A, NA), connaissances_k:noeud(B, NB),
    connaissances_k:inclus(NA, NB), connaissances_k:sous(NA, NB),
    findall(F, connaissances_k:fondement(inclus(NA, NB), F), [hypothese(connaissance_non_attestee, _, conditions(toutes, _))]),
    forall(connaissances_k:inclus(X, Y), connaissances_k:sous(X, Y)).

:- end_tests(k_iconclass_inclusion_hypothetique).

% --- la configuration livrée ----------------------------------------------------------------------------------------------------
config_iconclass(C) :- depot('oedipamaas/k/configs/iconclass_04.pl', C).
config_complet(C) :- depot('oedipamaas/k/configs/complet.pl', C).
config_de_production(passe1, C) :- config_iconclass(C).
config_de_production(passe2, C) :- depot('oedipamaas/k/configs/iconclass_04_marque.pl', C).

% L'AAT des configurations de production. L'attendu n'est plus celui de complet.pl (explicit.zip, ODC-By) : les K de production ont été construits avec
% l'extraction SPARQL du Getty du 17/12 (explicit_getty202612.zip, CC0), et les configurations doivent déclarer la ressource réellement employée ;
% l'ancien explicit.zip n'est plus servi ni archivé (PR 199). Sources : docs/LICENCE_AAT.md et outils/ci/empreintes_ressources.conf (SHA_AAT_EXPLICIT).
aat_version_attendue('SPARQL data.getty.edu/vocab, extraction du 2026-12-17, modèle Linked Art converti').
aat_licence_attendue('CC0 1.0 (Getty Vocabularies)').
aat_source_attendue('https://data.getty.edu/vocab/sparql').
aat_zip_attendu('/home/user/donnees/ressources/aat/explicit_getty202612.zip').
aat_empreinte_attendue('62659e79d81635a8506cb6c8eb4b5b73e46c9d5c3bd442064f0cbbcaf3e4b940').

% les défauts d'une configuration : la liste des ressources, les autres ressources et licences (celles de complet.pl, à l'identique), puis l'AAT
defaut_config(Ts, identifiants(Rs, Rc1)) :-
    config_complet(C0), lire_fichier_k(C0, config, T0),
    findall(R, member(ressource(R, _, _, _, _, _), Ts), Rs0), msort(Rs0, Rs),
    findall(R, member(ressource(R, _, _, _, _, _), T0), Rc0), msort([graines_iconclass|Rc0], Rc1),
    Rs \== Rc1.
defaut_config(Ts, licence_differente(L)) :-
    config_complet(C0), lire_fichier_k(C0, config, T0),
    member(L, T0), L = licence(Id, _, _, _, _), Id \== aat, \+ memberchk(L, Ts).
defaut_config(Ts, ressource_differente(Id)) :-
    config_complet(C0), lire_fichier_k(C0, config, T0),
    member(ressource(Id, V, Li, Fam, So, _), T0), Id \== redaction, Id \== aat,
    \+ memberchk(ressource(Id, V, Li, Fam, So, _), Ts).
defaut_config(Ts, D) :- defauts_aat(Ts, Ds), member(D, Ds).

% chaque déclaration de l'AAT est présente exactement une fois, avec la valeur attendue ; la famille reste celle de complet.pl
defauts_aat(Ts, Ds) :- findall(aat(Cle, Vs), ( valeurs_aat(Cle, Ts, Vs, Attendu), Vs \== [Attendu] ), Ds).
valeurs_aat(ressource, Ts, Vs, r(V, L, F, S)) :-
    aat_version_attendue(V), aat_licence_attendue(L), aat_source_attendue(S),
    config_complet(C0), lire_fichier_k(C0, config, T0), memberchk(ressource(aat, _, _, F, _, _), T0),
    findall(r(V1, L1, F1, S1), member(ressource(aat, V1, L1, F1, S1, _), Ts), Vs).
valeurs_aat(licence, Ts, Vs, l(L, non, non, permise)) :-            % sans attribution exigée, sans partage identique, redistribution permise
    aat_licence_attendue(L), findall(l(T, A, P, R), member(licence(aat, T, A, P, R), Ts), Vs).
valeurs_aat(empreinte, Ts, Vs, Zip-Sha) :-
    aat_zip_attendu(Zip), aat_empreinte_attendue(Sha),
    findall(F-H, ( member(config(empreinte_declaree, d(F, H)), Ts), sub_atom(F, _, _, _, '/ressources/aat/') ), Vs).
valeurs_aat(aat_zip, Ts, Vs, Zip) :- aat_zip_attendu(Zip), findall(Z, member(config(aat_zip, Z), Ts), Vs).
valeurs_aat(aat_version, Ts, Vs, V) :- aat_version_attendue(V), findall(X, member(config(aat_version, X), Ts), Vs).

% mutations en mémoire d'une ligne de l'AAT (les valeurs de l'ancienne distribution sont celles de complet.pl)
mutation_aat(ressource_version, ressource(aat, _, L, F, S, D), ressource(aat, 'explicit.zip, Last-Modified 17/10/2026', L, F, S, D)).
mutation_aat(ressource_licence, ressource(aat, V, _, F, S, D), ressource(aat, V, 'ODC-By 1.0', F, S, D)).
mutation_aat(ressource_source, ressource(aat, V, L, F, _, D), ressource(aat, V, L, F, 'http://aatdownloads.getty.edu/VocabData/explicit.zip', D)).
mutation_aat(ressource_famille, ressource(aat, V, L, _, S, D), ressource(aat, V, L, redaction, S, D)).
mutation_aat(licence_odc_by, licence(aat, _, _, _, _), licence(aat, 'ODC-By 1.0', oui, non, avec_attribution)).
mutation_aat(licence_attribution, licence(aat, T, _, P, R), licence(aat, T, oui, P, R)).
mutation_aat(empreinte_ancienne, config(empreinte_declaree, d(F, _)),
             config(empreinte_declaree, d(F, '8330c9f3015d068a9d3fafc504d3711e76b952824dbedbeb8119955f46a764e5'))) :-
    sub_atom(F, _, _, _, '/ressources/aat/').
mutation_aat(empreinte_autre, config(empreinte_declaree, d(F, _)),
             config(empreinte_declaree, d(F, '0000000000000000000000000000000000000000000000000000000000000000'))) :-
    sub_atom(F, _, _, _, '/ressources/aat/').
mutation_aat(zip_ancien, config(aat_zip, _), config(aat_zip, '/home/user/donnees/ressources/aat/explicit.zip')).
mutation_aat(version_ancienne, config(aat_version, _), config(aat_version, 'explicit.zip, Last-Modified 17/10/2026')).

:- begin_tests(k_iconclass_config_livree).

test(la_configuration_livree_est_celle_du_k_iconclass_en_mode_complet_a_perimetre_restreint) :-
    config_iconclass(C), lire_fichier_k(C, config, Ts),
    memberchk(k_nomme(k_iconclass_0_4, Ress, [attestee], Postulats, _, complet), Ts),
    memberchk(aat, Ress),
    Postulats == [],
    \+ memberchk(postulat(_, _, _, _, _, _), Ts),
    \+ memberchk(config(relation_postulat, _), Ts),
    memberchk(config(perimetre_restreint, true), Ts),
    memberchk(config(wordnet_extraction, selection), Ts), memberchk(config(aat_extraction, selection), Ts),
    memberchk(config(dbnary_entrees, cles), Ts),
    memberchk(config(sens_ouverts_categories, [n, v, a]), Ts),
    memberchk(config(graines_fichier, G), Ts), memberchk(config(empreinte_declaree, d(G, Sha)), Ts), atom_length(Sha, 64).

test(aucun_jugement_et_historique_vide_declare) :-
    config_iconclass(C), lire_fichier_k(C, config, Ts),
    \+ member(jugement(_, _, _, _, _, _, _, _, _, _), Ts),
    memberchk(historique(aucun, R), Ts), R \== '',
    \+ member(config(historique_jugements, _), Ts),
    memberchk(config(jugements, J), Ts), file_directory_name(C, Dir), chemin(Dir, J, JP), lire_fichier_k(JP, jugements, Js), Js == [].

% Les deux configurations de production contre complet.pl, qui reste un K historique (explicit.zip, ODC-By) : égalité stricte pour toutes les ressources
% et licences (la rédaction sans sa date), SAUF l'AAT, dont les valeurs exactes sont exigées (defauts_aat/2).
test(memes_ressources_et_memes_licences_que_le_k_complet_et_les_graines_en_plus, [true(Defauts == [])]) :-
    findall(Nom-D, ( config_de_production(Nom, C), lire_fichier_k(C, config, Ts), defaut_config(Ts, D) ), Defauts).

% négatif : chaque ligne AAT remise à l'ancienne distribution, ou changée, est vue, dans chacune des deux configurations
test(un_aat_qui_n_est_pas_celui_du_k_de_production_est_vu,
     [forall(( config_de_production(Nom, _),
               member(Mutation, [ressource_version, ressource_licence, ressource_source, ressource_famille,
                                 licence_odc_by, licence_attribution, empreinte_ancienne, empreinte_autre,
                                 zip_ancien, version_ancienne]) )),
      true(Ds \== [])]) :-
    config_de_production(Nom, C), !, lire_fichier_k(C, config, Ts),
    maplist({Mutation}/[T, U]>>( mutation_aat(Mutation, T, V) -> U = V ; U = T ), Ts, M), M \== Ts,
    defauts_aat(M, Ds).

% cas limites : l'ancienne déclaration écrite À CÔTÉ de la nouvelle est vue ; une liste sans AAT n'est pas conforme
test(l_ancien_aat_declare_a_cote_du_nouveau_est_vu,
     [forall(( config_de_production(Nom, _),
               member(Mutation, [ressource_licence, licence_odc_by, empreinte_ancienne, zip_ancien, version_ancienne]) )),
      true(Ds \== [])]) :-
    config_de_production(Nom, C), !, lire_fichier_k(C, config, Ts),
    member(T, Ts), mutation_aat(Mutation, T, Ancien), !,
    append(Ts, [Ancien], M), defauts_aat(M, Ds).

test(une_configuration_sans_aat_n_est_pas_conforme, [true(Cles == [aat_version, aat_zip, empreinte, licence, ressource])]) :-
    defauts_aat([], Ds), findall(Cle, member(aat(Cle, _), Ds), Cles0), msort(Cles0, Cles).

% le fichier de graines est une donnée hors du dépôt (/home/user/donnees) : sans lui, le test échoue, jamais en silence ; OEDIPAMAAS_K_SAUTER (machine
% sans ces données, comme le job « Tests sans données » de la CI) le saute explicitement, avec un message, comme test_k_verticale.pl
graines_livrees_a_controler :-
    config_iconclass(C), lire_fichier_k(C, config, Ts), memberchk(config(graines_fichier, G), Ts),
    (   exists_file(G) -> true
    ;   getenv('OEDIPAMAAS_K_SAUTER', _)
    ->  format(user_error, "test_k_iconclass : fichier de graines absent (~w) : SAUTÉ, NON RÉUSSI (OEDIPAMAAS_K_SAUTER)~n", [G]), fail
    ;   true      % le test s'exécute et échoue sur le fichier absent
    ).

test(l_empreinte_declaree_est_celle_du_fichier_de_graines_livre, [condition(graines_livrees_a_controler)]) :-
    config_iconclass(C), lire_fichier_k(C, config, Ts),
    memberchk(config(graines_fichier, G), Ts), memberchk(config(empreinte_declaree, d(G, Sha)), Ts),
    sha(G, Sha),
    atom_concat(G, '.sha256', FS), read_file_to_string(FS, S, []), split_string(S, "\n", "", [Dit|_]), atom_string(Sha, Dit).

:- end_tests(k_iconclass_config_livree).
