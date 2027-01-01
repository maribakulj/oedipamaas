:- encoding(utf8).
/*  K1, le lecteur de DBnary français (Turtle compressé en bz2), en flux, sans charger le graphe.

    Ce que lit chaque passage :
    - fr_dbnary_ontolex.ttl.bz2 : les entrées lexicales nommées (`ontolex:LexicalEntry`) dont l'étiquette française, une
      fois pliée (cle_recherche), est un lemme ciblé ; toutes les traductions vers l'anglais (`dbnary:Translation`,
      `targetLanguage lexvo:eng`) ;
    - fr_dbnary_enhancement.ttl.bz2 : le lien traduction -> sens ;
    - fr_dbnary_lime.ttl.bz2 : la version du dump (lime:Lexicon), dont la date de modification est comparée à la date
      de téléchargement (une date postérieure est rapportée, gardée telle quelle).

    La jointure traduction -> entrée -> sens se fait par fichiers intermédiaires triés et fusion triée (jointure.pl) :
    aucun graphe n'est chargé. Chaque intermédiaire trié a son empreinte (index/4 du manifeste).

    Les noeuds anonymes (imbriqués) ne sont pas supprimés sans examen : chaque motif (le prédicat qui les porte) a un
    rôle déclaré ci-dessous. Un motif non déclaré est une erreur de lecture (§ 6.3). Aucun n'est représenté, car aucun
    n'a d'identifiant stable ; tous sont comptés et rapportés comme hors de l'extraction, avec leur raison.

    Les messages de syntaxe de la bibliothèque Turtle sont des erreurs rattachées au fichier (flux.pl).  */
:- module(importer_dbnary, [ importer_dbnary/4,         % +Cfg, +ClesCibles, +DossierIntermediaires, -Termes
                             traductions_fr_en/4 ]).    % +Cfg, +DossierIntermediaires, :Pred, -Version
:- use_module(library(semweb/turtle)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(flux).
:- use_module(commun_k).
:- use_module(cles).
:- use_module(jointure).
:- use_module(format_k).

:- dynamic cible/1, lime_val/2, tr_sens_trouve/2, toutes_les_entrees/0.
:- meta_predicate traductions_fr_en(+, +, 4, -).

iri(rdf_type,   'http://www.w3.org/1999/02/22-rdf-syntax-ns#type').
iri(label,      'http://www.w3.org/2000/01/rdf-schema#label').
iri(entry,      'http://www.w3.org/ns/lemon/ontolex#LexicalEntry').
iri(sense,      'http://www.w3.org/ns/lemon/ontolex#sense').
iri(pos,        'http://www.lexinfo.net/ontology/2.0/lexinfo#partOfSpeech').
iri(dbpos,      'http://kaiko.getalp.org/dbnary#partOfSpeech').
iri(translation,'http://kaiko.getalp.org/dbnary#Translation').
iri(target,     'http://kaiko.getalp.org/dbnary#targetLanguage').
iri(written,    'http://kaiko.getalp.org/dbnary#writtenForm').
iri(trans_of,   'http://kaiko.getalp.org/dbnary#isTranslationOf').
iri(eng,        'http://lexvo.org/id/iso639-3/eng').
iri(lexicon,    'http://www.w3.org/ns/lemon/lime#Lexicon').
iri(dump,       'http://kaiko.getalp.org/dbnary#wiktionaryDumpVersion').
iri(modified,   'http://purl.org/dc/terms/modified').
iri(created,    'http://purl.org/dc/terms/created').

% Les motifs de noeuds anonymes connus, par prédicat porteur, avec leur rôle et leur raison (§ 6.3).
role_anonyme('http://www.w3.org/2004/02/skos/core#definition',
             hors_extraction('texte de définition d un sens : hors du périmètre (entrées et traductions)')).
role_anonyme('http://www.w3.org/2004/02/skos/core#example',
             hors_extraction('exemple d emploi d un sens : hors du périmètre (entrées et traductions)')).
role_anonyme('http://www.w3.org/ns/lemon/vartrans#lexicalRel',
             hors_extraction('relation lexicale réifiée vers une entrée imbriquée sans identifiant stable (spec. § 8.5)')).
role_anonyme('http://www.w3.org/ns/lemon/vartrans#translation',
             hors_extraction('traduction réifiée imbriquée sans identifiant stable')).
role_anonyme('http://www.w3.org/ns/lemon/vartrans#senseRel',
             hors_extraction('relation entre sens réifiée imbriquée sans identifiant stable')).
role_anonyme('http://www.w3.org/ns/lemon/lime#entry',
             hors_extraction('entrée anonyme énumérée par le lexique (fichier lime), sans identifiant stable : seule la version du dump y est lue')).
role_anonyme('[]', hors_extraction('énoncé dont le sujet est anonyme : sans identifiant stable')).

importer_dbnary(Cfg, Cles, Interm, Termes) :-
    cfg_typee(Cfg, dbnary_dossier, atom, Dossier),
    cfg_typee(Cfg, dbnary_version, atom, Version),
    cfg_typee(Cfg, dbnary_telechargement, atom, Date),
    cfg_typee(Cfg, dbnary_ontolex, atom, FOnto),
    cfg_typee(Cfg, dbnary_enhancement, atom, FEnh),
    cfg_typee(Cfg, dbnary_lime, atom, FLime),
    retractall(cible(_)), retractall(lime_val(_, _)), retractall(tr_sens_trouve(_, _)), retractall(toutes_les_entrees),
    % `config(dbnary_entrees, toutes)` (K complet) : toute entrée française est retenue, sans index de clés ; par défaut (`cles`)
    % seules les entrées dont la clé de recherche est l'une des clés données le sont
    cfg_option(Cfg, dbnary_entrees, cles, Entrees), must_be(oneof([cles, toutes]), Entrees),
    (   Entrees == toutes -> assertz(toutes_les_entrees) ; true ),
    forall(member(C, Cles), assertz(cible(C))),
    exiger_non_vide('INV-E1', 'dbnary_lemmes_cibles', 1),
    directory_file_path(Dossier, FOnto, POnto),
    directory_file_path(Dossier, FEnh, PEnh),
    directory_file_path(Dossier, FLime, PLime),
    maplist({Interm}/[N, P]>>directory_file_path(Interm, N, P),
            ['dbnary_ent.brut', 'dbnary_trad.brut', 'dbnary_enh.brut', 'dbnary_lien.brut',
             'dbnary_ent.trie', 'dbnary_trad.trie', 'dbnary_enh.trie', 'dbnary_lien.trie'],
            [IEnt, ITrad, IEnh, ILien, TEnt, TTrad, TEnh, TLien]),
    % --- les trois lectures en flux ------------------------------------------------------------------------------
    open(IEnt, write, SEnt, [encoding(utf8)]), open(ITrad, write, STrad, [encoding(utf8)]),
    open(IEnh, write, SEnh, [encoding(utf8)]),
    nb_setval(db_ent, SEnt), nb_setval(db_trad, STrad), nb_setval(db_enh, SEnh),
    call_cleanup(( lire_flux(bz2(POnto), [], turtle(ontolex, POnto)),
                   lire_flux(bz2(PEnh), [], turtle(enhancement, PEnh)),
                   lire_flux(bz2(PLime), [], turtle(lime, PLime)) ),
                 ( close(SEnt), close(STrad), close(SEnh) )),
    motifs_declares(Version, Motifs),
    version_dump(Version, Date, Anomalies),
    % --- le tri puis la fusion (jamais le graphe en mémoire) -------------------------------------------------------
    maplist(trier_intermediaire, [IEnt, ITrad, IEnh], [TEnt, TTrad, TEnh]),
    open(ILien, write, SLien, [encoding(utf8)]), nb_setval(db_lien, SLien),
    call_cleanup(joindre(TTrad, TEnt, interm-interm, importer_dbnary:j_trad), close(SLien)),
    trier_intermediaire(ILien, TLien),
    retractall(tr_sens_trouve(_, _)),
    joindre(TLien, TEnh, interm-interm, importer_dbnary:j_sens),
    % --- les entrées ------------------------------------------------------------------------------------------------
    id_fichier(dbnary_fr, POnto, IdF),
    % les intermédiaires triés sont lus ligne à ligne et chaque ligne devient tout de suite son terme `entree` : ni la liste des lignes
    % lues ni celle des termes copiés par un findall/3 ne coexistent (sur le dump entier, c'était le pic de mémoire de l'importation)
    lire_vers(TEnt, entree_d_une_ligne(Version, IdF), TEs),
    length(TEs, NE), exiger_non_vide('INV-E1', 'dbnary_entrees', NE),
    lire_vers(TLien, traduction_d_une_ligne(Version, IdF), TTs),
    length(TTs, NL), exiger_non_vide('INV-E1', 'dbnary_traductions', NL),
    compter(dbnary_entrees_retenues, NE), compter(dbnary_traductions_retenues, NL),
    findall(index(Nom, Version, Sha, Lg),
            ( member(F, [TEnt, TTrad, TEnh, TLien]), file_base_name(F, Nom),
              empreinte_fichier(F, Sha), nombre_de_lignes(F, Lg) ), Index),
    findall(anomalie(dbnary_fr, sujets_peut_etre_scindes, Detail),
            ( compte(dbnary_sujets_peut_etre_scindes, NS), NS > 0,
              format(atom(Detail), '~w enonces portent des proprietes d entree ou de traduction sans leur type (hypothese un sujet = un enonce)', [NS]) ),
            AnS),
    % les faits de travail rendus (les clés visées, les sens des traductions : des centaines de milliers de clauses sur le dump entier)
    retractall(cible(_)), retractall(tr_sens_trouve(_, _)),
    append([TEs, TTs, Motifs, Anomalies, AnS, Index], Termes).

% lire_vers(+Fichier, +Pred, -Termes) : pour chaque ligne `Cle<TAB>Terme` du fichier trié, call(Pred, Terme, X) ; Termes = les X, dans l'ordre
lire_vers(Fichier, Pred, Termes) :-
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), lire_vers_(S, Pred, 0, Termes), close(S)).
% (un ramasse-miettes tous les `lot_lignes` lignes : chaque ligne laisse sa chaîne, son terme lu et son terme intermédiaire dans la pile,
% et sans lui la pile double tant que sa taille n'a pas rattrapé la place libre de la mémoire : sur le dump entier, avec les autres
% ressources déjà importées, c'est ce doublement qui dépassait la mémoire)
lot_lignes(50000).
lire_vers_(S, Pred, N, Ts) :-
    read_string(S, "\n", "", Sep, Str),
    (   Sep == -1 -> Ts = []
    ;   once(sub_string(Str, _, 1, Ap, "\t")), sub_string(Str, _, Ap, 0, T),
        lire_k:lire_termes_texte(T, intermediaire, interm, [Terme]),
        call(Pred, Terme, X), !,
        Ts = [X|R], N1 is N + 1, lot_lignes(Lot),
        (   N1 mod Lot =:= 0 -> garbage_collect ; true ),
        lire_vers_(S, Pred, N1, R)
    ).

entree_d_une_ligne(Version, IdF, ent(Iri, Lab, Cat, DbCat, Sens), E) :-
    length(Sens, NS),
    E = entree(dbnary_fr, Version, Iri, Lab, prov(IdF, bloc(Iri), Iri),
               [categorie-Cat, categorie_dbnary-DbCat, langue-fr, nombre_de_sens-NS, sens-Sens]).
% une étiquette d'une entrée à plusieurs étiquettes : l'identité est celle de l'étiquette (IRI/forme exacte) ; le bloc lu reste celui de l'entrée
entree_d_une_ligne(Version, IdF, ent(Iri, Lab, Cat, DbCat, Sens, Id), E) :-
    length(Sens, NS),
    E = entree(dbnary_fr, Version, Id, Lab, prov(IdF, bloc(Iri), Id),
               [categorie-Cat, categorie_dbnary-DbCat, langue-fr, nombre_de_sens-NS, sens-Sens]).
traduction_d_une_ligne(Version, IdF, tr_lien(Tr, Ent, Forme), E) :-
    (   tr_sens_trouve(Tr, Ss) -> true ; Ss = [], compter(dbnary_traductions_sans_sens) ),
    (   forme_blanche(Forme)          % INV-E2 : jamais une entrée vide
    ->  violation_e2(prov(IdF, bloc(Tr), Tr), forme_vide_ou_blanche, E), compter(dbnary_formes_vides)
    ;   E = entree(dbnary_fr, Version, Tr, Forme, prov(IdF, bloc(Tr), Tr),
                   [langue-en, traduction_de-Ent, sens-Ss])
    ).

% --- la lecture Turtle ------------------------------------------------------------------------------------------------
turtle(Genre, Nom, In) :-
    rdf_process_turtle(In, traiter(Genre), [base_uri('http://kaiko.getalp.org/dbnary/fra/'), error_count(Ec)]),
    (   Ec =:= 0 -> true ; erreur_lecture('INV-R3', Nom, erreurs_de_syntaxe(Ec)) ).

:- meta_predicate turtle(+, +, +).

traiter(_, [], _) :- !.
traiter(Genre, Ts, _) :-
    length(Ts, N), compter(dbnary_triplets_lus, N),
    traiter_(Genre, Ts),
    ramasser_de_temps_en_temps.

% Le ramasse-miettes des piles, tous les `lot_ramasse_miettes` énoncés. L'analyseur Turtle rend les triplets de chaque énoncé comme
% termes de la pile globale, avec leurs atomes (étiquettes, définitions, exemples) : quand la pile garde des centaines de Mo de
% données utiles (les ressources déjà importées), son ramasse-miettes ne se déclenche qu'à de grands intervalles, et les atomes de
% tout ce qui est mort depuis restent vivants (plusieurs Go sur le dump entier, jusqu'au dépassement de la mémoire).
lot_ramasse_miettes(20000).
ramasser_de_temps_en_temps :-
    lot_ramasse_miettes(Lot),
    flag(dbnary_enonces_lus, N, N + 1),
    (   N mod Lot =:= Lot - 1 -> garbage_collect ; true ).

traiter_(ontolex, Ts) :-
    motifs_anonymes(Ts),
    findall(S, ( member(rdf(S, _, _), Ts), atom(S) ), L0), sort(L0, Sujets),
    forall(member(S, Sujets), sujet_ontolex(S, Ts)).
traiter_(enhancement, Ts) :-
    motifs_anonymes(Ts),
    iri(trans_of, TO),
    forall(( member(rdf(Tr, TO, Sens), Ts), atom(Tr), atom(Sens) ),
           ( nb_getval(db_enh, S), ecrire_intermediaire(S, Tr, tr_sens(Sens)), compter(dbnary_liens_traduction_sens_lus) )).
traiter_(lime, Ts) :-
    motifs_anonymes(Ts),
    iri(rdf_type, Ty), iri(lexicon, Lx), iri(dump, D), iri(modified, M), iri(created, Cr),
    forall(( member(rdf(S, Ty, Lx), Ts), atom(S), member(rdf(S, P, O), Ts), memberchk(P-Nom, [D-dump, M-modified, Cr-created]) ),
           ( valeur_texte(O, V), assertz(lime_val(Nom, V)) )).

valeur_texte(literal(lang(_, V)), A) :- !, atom_string(A, V).
valeur_texte(literal(type(_, V)), A) :- !, atom_string(A, V).
valeur_texte(literal(V), A) :- !, atom_string(A, V).
valeur_texte(A, A) :- atom(A).

sujet_ontolex(S, Ts) :-
    iri(rdf_type, Ty), iri(entry, E), iri(translation, Tr),
    findall(T, member(rdf(S, Ty, T), Ts), Types),
    (   memberchk(E, Types) -> entree_ontolex(S, Ts)
    ;   memberchk(Tr, Types) -> traduction_ontolex(S, Ts)
    ;   sujet_scinde(S, Ts) -> compter(dbnary_sujets_peut_etre_scindes)
    ;   true
    ).

% Hypothèse de lecture, DÉCLARÉE : tous les triplets d'un sujet d'entrée ou de traduction sont dans un seul énoncé Turtle (les
% dumps DBnary sont groupés par sujet). Un énoncé qui porte des propriétés propres aux entrées ou aux traductions sans leur type
% est le signe possible d'un sujet scindé en deux énoncés : il est compté (dbnary_sujets_peut_etre_scindes) et rapporté au
% manifeste comme anomalie ; il n'arrête pas la lecture, car la donnée est alors incomplète sans qu'on sache laquelle.
sujet_scinde(S, Ts) :-
    iri(sense, Se), iri(target, Tg), iri(trans_of, TO),
    member(rdf(S, P, _), Ts), memberchk(P, [Se, Tg, TO]), !.

entree_ontolex(S, Ts) :-
    compter(dbnary_entrees_lues),
    iri(label, Lb), iri(sense, Se), iri(pos, Po), iri(dbpos, Dp),
    findall(L, ( member(rdf(S, Lb, literal(lang(Tag, V))), Ts), langue_fr(Tag), atom_string(L, V) ), Ls),
    (   Ls == [] -> compter(dbnary_entrees_sans_etiquette_fr)
    ;   findall(Sn, member(rdf(S, Se, Sn), Ts), Ss0), sort(Ss0, Ss), include(atom, Ss, Ss1),
        ( member(rdf(S, Po, P), Ts), atom(P) -> categorie_locale(P, Cat) ; Cat = inconnue ),
        ( member(rdf(S, Dp, literal(Dv)), Ts) -> valeur_texte(literal(Dv), DbCat) ; DbCat = aucune ),
        % IDENTITÉ (SPECIFICATION_K.md, § 2.2) : une entrée à UNE étiquette est identifiée par son IRI ; une entrée à plusieurs étiquettes
        % (formes distinctes : « 10o » et « 10º ») n'a pas d'identifiant pour chaque étiquette lue : chacune est une entrée, d'identité l'IRI
        % de l'entrée suivie de la forme d'origine exacte, sans normalisation (comme un littéral de WOLF dans son synset). Cela dépend de
        % l'entrée seule, jamais de l'extraction (de ses étiquettes ciblées).
        sort(Ls, Distinctes), length(Distinctes, NDist),
        forall(( member(L, Ls), cle_recherche(L, K), ( toutes_les_entrees -> true ; cible(K) ) ),
               (   nb_getval(db_ent, Out),
                   (   NDist =:= 1
                   ->  ecrire_intermediaire(Out, S, ent(S, L, Cat, DbCat, Ss1))
                   ;   format(atom(IdE), '~w/~w', [S, L]),
                       ecrire_intermediaire(Out, S, ent(S, L, Cat, DbCat, Ss1, IdE)), compter(dbnary_entrees_a_plusieurs_etiquettes)
                   ),
                   compter(dbnary_entrees_ciblees)
               ))
    ).
langue_fr(fr). 
langue_fr(Tag) :- atom(Tag), sub_atom(Tag, 0, _, _, 'fr-').

categorie_locale(Iri, Cat) :-
    atomic_list_concat(Parts, '#', Iri),
    (   Parts = [_, _|_] -> last(Parts, Cat) ; Cat = Iri ).

traduction_ontolex(S, Ts) :-
    iri(target, Tg), iri(eng, Eng), iri(written, W), iri(trans_of, TO),
    (   member(rdf(S, Tg, Eng), Ts)
    ->  compter(dbnary_traductions_en_lues),
        (   member(rdf(S, TO, Ent), Ts), atom(Ent)
        ->  (   member(rdf(S, W, literal(lang(Tag, V))), Ts) -> atom_string(F, V), L = Tag
            ;   member(rdf(S, W, literal(V0)), Ts) -> valeur_texte(literal(V0), F), L = aucune
            ;   F = '', L = aucune, compter(dbnary_traductions_sans_forme)
            ),
            nb_getval(db_trad, Out), ecrire_intermediaire(Out, Ent, trad(S, Ent, F, L))
        ;   compter(dbnary_traductions_sans_entree)
        )
    ;   true
    ).

% --- les noeuds anonymes -----------------------------------------------------------------------------------------------
% le motif d'un noeud anonyme est le prédicat qui le porte depuis un sujet nommé ; un noeud anonyme imbriqué dans un
% autre est couvert par le motif de son ancêtre
motifs_anonymes(Ts) :-
    findall(P, ( member(rdf(S, P, node(_)), Ts), atom(S) ), Ps),
    forall(member(P, Ps), compter(motif(P))),
    findall(X, member(rdf(_, _, node(X)), Ts), Os0), sort(Os0, Os),
    findall(X, ( member(rdf(node(X), _, _), Ts), \+ memberchk(X, Os) ), Ss0), sort(Ss0, Ss),
    forall(member(_, Ss), compter(motif('[]'))).

motifs_declares(Version, Termes) :-
    comptes(Cs),
    findall(hors_extraction(dbnary_fr, P, Raison, N),
            ( member(motif(P)-N, Cs),
              (   role_anonyme(P, hors_extraction(Raison)) -> true
              ;   erreur_lecture('INV-R3', dbnary_fr, motif_anonyme_non_declare(P, version(Version)))
              ) ),
            Termes).

% --- la version du dump ------------------------------------------------------------------------------------------------
version_dump(Version, Date, Anomalies) :-
    (   lime_val(dump, D) -> true ; erreur_lecture('INV-E1', dbnary_fr, 'version du dump absente du fichier lime') ),
    (   sub_atom(Version, _, _, _, D) -> true
    ;   erreur_lecture('INV-R2', dbnary_fr, version_declaree_differente(Version, D))
    ),
    compter(dbnary_dump_lu),
    findall(anomalie(dbnary_fr, date_modification_posterieure, Detail),
            ( lime_val(modified, M), sub_atom(M, 0, 10, _, M10), sub_atom(Date, 0, 10, _, D10), M10 @> D10,
              format(atom(Detail), 'dcterms:modified ~w posterieure au telechargement ~w (gardee telle quelle)', [M, Date]) ),
            Anomalies).

% --- les fusions --------------------------------------------------------------------------------------------------------
% traductions (clé : entrée traduite) contre entrées retenues : une ligne par traduction retenue, clé la traduction
j_trad(_, Trads, Ents) :-
    length(Ents, NE), ( NE > 1 -> compter(dbnary_entrees_doublons_de_cle, NE) ; true ),
    nb_getval(db_lien, Out),
    forall(member(trad(Tr, Ent, F, _), Trads), ecrire_intermediaire(Out, Tr, tr_lien(Tr, Ent, F))).
% traductions retenues (clé : la traduction) contre liens de sens
j_sens(Tr, _, Sens) :-
    findall(S, member(tr_sens(S), Sens), Ss0), sort(Ss0, Ss),
    assertz(tr_sens_trouve(Tr, Ss)).

% --- les traductions vers l'anglais, entrée par entrée (l'index des rangs de sens : docs/POLITIQUE_PREFERENCE.md, § 7.7) --------------------------
%!  traductions_fr_en(+Cfg, +Interm, :Pred, -Version)
%   Les mêmes lectures que importer_dbnary/4 (le fichier ontolex en flux, le fichier lime pour la version du dump, les mêmes motifs
%   déclarés, la même jointure triée traduction -> entrée), pour TOUTES les entrées françaises (comme `config(dbnary_entrees, toutes)`), sans
%   le lien de sens ni aucun terme de K. Pour chaque traduction vers l'anglais rattachée à une entrée d'étiquette Lab :
%       call(Pred, Lab, Cat, DbCat, Forme)
%   Cat : la partie du discours lexinfo de l'entrée (noun, properNoun, verb, adjective, adverb, inconnue…), DbCat : celle de DBnary
%   (« -nom- »…), Forme : la forme anglaise écrite de la traduction, telle quelle ; l'ordre des appels est celui de la fusion triée.
%   Une entrée à plusieurs étiquettes donne un appel par étiquette. Version : la version déclarée du dump, vérifiée contre le fichier lime.
%   Interm : un dossier existant, pour les intermédiaires triés (effacés à la fin). Une forme blanche n'est jamais transmise (INV-E2 : comptée,
%   dbnary_formes_vides). Les empreintes des fichiers lus sont dans fichiers_lus/1, les comptes dans comptes/1.
traductions_fr_en(Cfg, Interm, Pred, Version) :-
    cfg_typee(Cfg, dbnary_dossier, atom, Dossier),
    cfg_typee(Cfg, dbnary_version, atom, Version),
    cfg_typee(Cfg, dbnary_telechargement, atom, Date),
    cfg_typee(Cfg, dbnary_ontolex, atom, FOnto),
    cfg_typee(Cfg, dbnary_lime, atom, FLime),
    must_be(atom, Interm),
    retractall(cible(_)), retractall(lime_val(_, _)), retractall(tr_sens_trouve(_, _)), retractall(toutes_les_entrees),
    assertz(toutes_les_entrees),
    directory_file_path(Dossier, FOnto, POnto),
    directory_file_path(Dossier, FLime, PLime),
    directory_file_path(Interm, 'dbnary_ent.brut', IEnt), directory_file_path(Interm, 'dbnary_trad.brut', ITrad),
    directory_file_path(Interm, 'dbnary_ent.trie', TEnt), directory_file_path(Interm, 'dbnary_trad.trie', TTrad),
    open(IEnt, write, SEnt, [encoding(utf8)]), open(ITrad, write, STrad, [encoding(utf8)]),
    nb_setval(db_ent, SEnt), nb_setval(db_trad, STrad),
    call_cleanup(( lire_flux(bz2(POnto), [], turtle(ontolex, POnto)),
                   lire_flux(bz2(PLime), [], turtle(lime, PLime)) ),
                 ( close(SEnt), close(STrad) )),
    motifs_declares(Version, _),
    version_dump(Version, Date, _),
    maplist(trier_intermediaire, [IEnt, ITrad], [TEnt, TTrad]),
    joindre(TTrad, TEnt, interm-interm, importer_dbnary:j_etiquettes(Pred)),
    retractall(toutes_les_entrees), retractall(lime_val(_, _)),
    maplist(delete_file, [TEnt, TTrad]).

% traductions (clé : entrée traduite) contre entrées (clé : l'IRI de l'entrée) : un appel par étiquette de l'entrée et par traduction
:- meta_predicate j_etiquettes(4, +, +, +).
j_etiquettes(Pred, _, Trads, Ents) :-
    forall(( member(trad(_, _, F, _), Trads), member(E, Ents), etiquette_de_l_entree(E, Lab, Cat, DbCat) ),
           (   forme_blanche(F) -> compter(dbnary_formes_vides)
           ;   compter(dbnary_traductions_en_transmises), call(Pred, Lab, Cat, DbCat, F)
           )).
etiquette_de_l_entree(ent(_, Lab, Cat, DbCat, _), Lab, Cat, DbCat).
etiquette_de_l_entree(ent(_, Lab, Cat, DbCat, _, _), Lab, Cat, DbCat).
