:- encoding(utf8).
/*  K1, le lecteur de l'AAT (archive explicit.zip, N-Triples), en flux, dans son espace propre `aat:`.

    Extraction d'un sous-arbre : les racines déclarées (`aat_racines`) et leurs descendants jusqu'à la profondeur
    `aat_profondeur`, par tout prédicat gvp:broader*. La fermeture se fait par passages successifs sur le flux des
    relations hiérarchiques (un passage par niveau) : aucun graphe n'est chargé. Les libellés (fr, en) sont joints par
    tri et fusion (jointure.pl) : terme -> concept (liens) contre terme -> forme (littéraux).

    Ce que le lecteur n'en fait jamais : `gvp:broader*` est lu comme une relation de l'espèce `hierarchie_documentaire`
    (jamais `inclusion`) ; l'AAT garde son espace d'identifiants (`aat:300375726`) et n'est pas projeté sur WordNet.

    Sorties :
      concept(aat:ID, aat, V, prov(F, noeud(IRI), ID), [type-..., identifiant-ID])
      entree(aat, V, 'IDTERME', forme, prov, [langue-L, concept-C, liens-[genres]])        un libellé
      relation(_, hierarchie_documentaire, [Enfant, Parent, Genre], lecture, ressource_externe, prov)
      relation(_, lexicalisation, [e(aat,V,IdTerme), Concept], lecture, ressource_externe, prov)
    L'AAT ne porte sa version dans aucun triplet : la version est celle de la configuration (la date Last-Modified de
    l'archive, avec les empreintes).

    EXTENSION D'ÉCHELLE (K « complet » ; déclarée dans la configuration, sans elle rien ne change) :
    `config(aat_extraction, tout)` : l'extrait est l'AAT entier, tous les sujets de type Concept, Facet, GuideTerm ou Hierarchy
    du membre des sujets (aucune racine, aucune fermeture : `aat_racines` et `aat_profondeur` ne sont pas lus). Les termes de
    chaque terme sont ceux du sous-arbre ; seul l'ensemble des concepts change.

    EXTENSION « PAR GRAINES DE LEMMES » (périmètre Iconclass) : `config(aat_extraction, selection)` : l'extrait est l'ensemble de concepts donné,
    `config(selection_aat, ['aat:ID', ...])` (aucune racine, aucune fermeture : `aat_racines` et `aat_profondeur` ne sont pas lus) ; les
    arêtes, les types et les libellés sont ceux du sous-arbre. graines_aat/4 calcule cet ensemble à partir des graines (perimetre_graines.pl).  */
:- module(importer_aat, [ importer_aat/3, sens_ouverts_aat/3, graines_aat/4 ]).     % +Cfg, +DossierIntermediaires, -Termes
:- use_module(library(semweb/rdf_ntriples)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(assoc)).
:- use_module(library(error)).
:- use_module(flux).
:- use_module(commun_k).
:- use_module(jointure).
:- use_module(format_k).
:- use_module(cles).

:- dynamic sel/2, arete/4, type_c/2, ident_c/2, etiquette/4, ouvert_terme/4, ouvert_lien/3.

base('http://vocab.getty.edu/aat/').
onto('http://vocab.getty.edu/ontology#').
iri(rdf_type, 'http://www.w3.org/1999/02/22-rdf-syntax-ns#type').
iri(identifier, 'http://purl.org/dc/elements/1.1/identifier').
iri(literal_form, 'http://www.w3.org/2008/05/skos-xl#literalForm').
label_pred('http://www.w3.org/2008/05/skos-xl#prefLabel', prefLabel).
label_pred('http://www.w3.org/2008/05/skos-xl#altLabel', altLabel).
label_pred('http://vocab.getty.edu/ontology#prefLabelGVP', prefLabelGVP).
label_pred('http://vocab.getty.edu/ontology#prefLabelLoC', prefLabelLoC).
classe_noeud('http://vocab.getty.edu/ontology#Concept').
classe_noeud('http://vocab.getty.edu/ontology#Facet').
classe_noeud('http://vocab.getty.edu/ontology#GuideTerm').
classe_noeud('http://vocab.getty.edu/ontology#Hierarchy').

genre_broader(P, Genre) :-
    onto(O), atom(P), atom_concat(O, Genre, P), sub_atom(Genre, 0, _, _, broader).

id_concept(Iri, Id) :- base(B), atom(Iri), atom_concat(B, Loc, Iri), atom_codes(Loc, Cs), Cs \== [],
    forall(member(C, Cs), code_type(C, digit)), atom_concat('aat:', Loc, Id).
id_concept_iri(Id, Iri) :- base(B), atom_concat('aat:', Loc, Id), atom_concat(B, Loc, Iri).

importer_aat(Cfg, Interm, Termes) :-
    cfg_typee(Cfg, aat_zip, atom, Zip),
    cfg_typee(Cfg, aat_version, atom, Version),
    cfg_option(Cfg, aat_extraction, sous_arbre, Ext), must_be(oneof([sous_arbre, tout, selection]), Ext),
    (   Ext == sous_arbre
    ->  cfg_typee(Cfg, aat_racines, list(atom), Racines), cfg_typee(Cfg, aat_profondeur, nonneg, Prof)
    ;   Ext == selection
    ->  cfg_typee(Cfg, selection_aat, list(atom), Racines), Prof = 0         % la sélection donnée : ses concepts sont le niveau 0, sans fermeture
    ;   Racines = [], Prof = 0
    ),
    cfg_typee(Cfg, aat_membre_hierarchie, atom, MH),
    cfg_typee(Cfg, aat_membre_sujets, atom, MS),
    cfg_typee(Cfg, aat_membre_termes, atom, MT),
    retractall(sel(_, _)), retractall(arete(_, _, _, _)), retractall(type_c(_, _)),
    retractall(ident_c(_, _)), retractall(etiquette(_, _, _, _)),
    % l'archive absente est une entrée illisible (code 2), jamais une erreur interne ; son empreinte est celle d'avant les
    % lectures, recalculée après (INV-R2) : une archive remplacée entre-temps fait échouer la construction
    (   exists_file(Zip) -> true ; erreur_lecture('INV-R3', Zip, 'archive absente') ),
    empreinte_fichier(Zip, HZip), size_file(Zip, OZip),
    % --- 1. la fermeture hiérarchique, un passage par niveau (ou, pour l'AAT entier, tous les sujets typés) -------------
    (   Ext == tout
    ->  lire_flux(zip(Zip, MS), [], sujets_tout(MS))
    ;   Ext == selection
    ->  forall(member(Id, Racines), assertz(sel(Id, 0)))
    ;   forall(member(R, Racines), ( atom_concat('aat:', R, Id), assertz(sel(Id, 0)) )),
        fermeture(Zip, MH, 0, Prof)
    ),
    aggregate_all(count, sel(_, _), NS), compter(aat_concepts_retenus, NS),
    exiger_non_vide('INV-E1', aat_concepts, NS),
    % --- 2. les arêtes entre concepts retenus -------------------------------------------------------------------------
    lire_flux(zip(Zip, MH), [], aretes(MH)),
    aggregate_all(count, arete(_, _, _, _), NA), compter(aat_aretes_retenues, NA),
    exiger_non_vide('INV-E1', aat_aretes, NA),
    fichiers_lus(L1), nom_membre(Zip, MH, NMH), memberchk(fichier_lu(NMH, _, _), L1),
    % --- 3. les sujets : type et identifiant ------------------------------------------------------------------------
    (   Ext == tout -> true ; lire_flux(zip(Zip, MS), [], sujets(MS)) ),
    % --- 4. les libellés : tri et fusion -------------------------------------------------------------------------------
    maplist({Interm}/[N, P]>>directory_file_path(Interm, N, P), ['aat_lien.brut', 'aat_lit.brut', 'aat_lien.trie', 'aat_lit.trie'],
            [ILien, ILit, TLien, TLit]),
    open(ILien, write, SLien, [encoding(utf8)]), open(ILit, write, SLit, [encoding(utf8)]),
    nb_setval(aat_lien, SLien), nb_setval(aat_lit, SLit),
    call_cleanup(lire_flux(zip(Zip, MT), [], termes(MT)), ( close(SLien), close(SLit) )),
    trier_intermediaire(ILien, TLien), trier_intermediaire(ILit, TLit),
    joindre(TLien, TLit, interm-interm, importer_aat:j_etiquettes),
    aggregate_all(count, etiquette(_, _, _, _), NE), compter(aat_etiquettes_retenues, NE),
    exiger_non_vide('INV-E1', aat_etiquettes, NE),
    fichiers_lus(L2), nom_membre(Zip, MT, NMT), memberchk(fichier_lu(NMT, _, _), L2),
    nom_membre(Zip, MS, NMS), memberchk(fichier_lu(NMS, _, _), L2),
    % --- les termes de K ----------------------------------------------------------------------------------------------
    id_fichier(aat, NMH, FH), id_fichier(aat, NMS, FS), id_fichier(aat, NMT, FT),
    findall(concept(Id, aat, Version, prov(FS, noeud(Iri), Loc), [type-Ty, identifiant-Loc]),
            ( sel(Id, _), id_concept_iri(Id, Iri), atom_concat('aat:', Loc, Id),
              ( type_c(Id, Ty0) -> Ty = Ty0 ; Ty = inconnu, compter(aat_concepts_sans_type) ) ), Cs),
    findall(relation(RId, hierarchie_documentaire, [C, P, Genre], lecture, ressource_externe,
                     prov(FH, noeud(Iri), Loc)),
            ( arete(C, Genre, P, _), id_concept_iri(C, Iri), atom_concat('aat:', Loc, C),
              id_relation(hierarchie_documentaire, [C, P, Genre], lecture, ressource_externe, RId) ), Hs),
    termes_etiquettes(Version, FT, Es, Ls, Vs),
    findall(index(Nom, Version, Sha, Lg),
            ( member(F, [TLien, TLit]), file_base_name(F, Nom), empreinte_fichier(F, Sha), nombre_de_lignes(F, Lg) ), Index),
    empreinte_fichier(Zip, HZip2),
    (   HZip == HZip2 -> true ; erreur_lecture('INV-R2', Zip, archive_modifiee_pendant_la_lecture(HZip, HZip2)) ),
    enregistrer_fichier_lu(Zip, HZip, OZip),
    % les triplets de libellé lus deux fois : un signalement INV-ID3 (les occurrences au-delà de la première, par ressource et par fichier)
    compte(aat_triplets_liens_doublons, NDl), compte(aat_triplets_litteraux_doublons, NDt), ND is NDl + NDt,
    findall(violation('INV-ID3', signalement, source(aat, FT), doublons(ND)), ND > 0, VioDoublons),
    % les faits de travail rendus (seuls les concepts retenus, sel/2, servent encore : sens_ouverts_aat/3 les lit) : sur l'AAT entier
    % ils font plus d'un million de clauses, qui resteraient dans le tas jusqu'à la lecture suivante
    retractall(arete(_, _, _, _)), retractall(type_c(_, _)), retractall(ident_c(_, _)), retractall(etiquette(_, _, _, _)),
    append([Cs, Hs, Es, Ls, Vs, VioDoublons, Index], Termes).

nom_membre(Zip, M, N) :- format(atom(N), '~w!~w', [Zip, M]).

% un passage par niveau : les enfants des concepts du niveau courant
fermeture(Zip, MH, Niveau, Prof) :-
    Niveau < Prof, !,
    findall(C, sel(C, Niveau), Front0), sort(Front0, Front),
    (   Front == [] -> true
    ;   lire_flux(zip(Zip, MH), [], niveau(Front, Niveau)),
        N1 is Niveau + 1,
        (   sel(_, N1) -> fermeture(Zip, MH, N1, Prof) ; true )
    ).
fermeture(_, _, _, _).

niveau(Front, Niveau, In) :-
    N1 is Niveau + 1,
    rdf_process_ntriples(In, niv(Front, N1), [error_count(Ec)]),
    (   Ec =:= 0 -> true ; erreur_lecture('INV-R3', 'AAT hiérarchie', erreurs_de_syntaxe(Ec)) ).
:- meta_predicate niv(+, +, +, +).
niv(Front, N1, Ts, _) :-
    forall(( member(rdf(S, P, O), Ts), genre_broader(P, _), id_concept(S, C), id_concept(O, Par),
             memberchk(Par, Front), \+ sel(C, _) ),
           assertz(sel(C, N1))).

aretes(_, In) :-
    rdf_process_ntriples(In, arete_cb, [error_count(Ec)]),
    (   Ec =:= 0 -> true ; erreur_lecture('INV-R3', 'AAT hiérarchie', erreurs_de_syntaxe(Ec)) ).
arete_cb(Ts, _) :-
    forall(( member(rdf(S, P, O), Ts), genre_broader(P, G), id_concept(S, C), id_concept(O, Par),
             sel(C, _), sel(Par, _) ),
           ( ( arete(C, G, Par, _) -> compter(aat_aretes_doublons_de_source) ; true ),
             assertz(arete(C, G, Par, 1)) )).

% l'AAT entier : tout sujet qui a l'un des types de noeud est un concept de l'extrait, avec son type (le premier lu)
sujets_tout(_, In) :-
    rdf_process_ntriples(In, sujet_tout_cb, [error_count(Ec)]),
    (   Ec =:= 0 -> true ; erreur_lecture('INV-R3', 'AAT sujets', erreurs_de_syntaxe(Ec)) ).
sujet_tout_cb(Ts, _) :-
    iri(rdf_type, Ty),
    forall(( member(rdf(S, Ty, O), Ts), classe_noeud(O), id_concept(S, C) ),
           (   ( sel(C, _) -> true ; assertz(sel(C, 0)) ),
               ( type_c(C, O) -> true ; assertz(type_c(C, O)) ) )).

sujets(_, In) :-
    rdf_process_ntriples(In, sujet_cb, [error_count(Ec)]),
    (   Ec =:= 0 -> true ; erreur_lecture('INV-R3', 'AAT sujets', erreurs_de_syntaxe(Ec)) ).
sujet_cb(Ts, _) :-
    iri(rdf_type, Ty), iri(identifier, Id0),
    forall(( member(rdf(S, P, O), Ts), id_concept(S, C), sel(C, _) ),
           (   P == Ty, classe_noeud(O) -> ( type_c(C, O) -> true ; assertz(type_c(C, O)) )
           ;   P == Id0 -> true
           ;   true
           )).

termes(_, In) :-
    rdf_process_ntriples(In, terme_cb, [error_count(Ec)]),
    (   Ec =:= 0 -> true ; erreur_lecture('INV-R3', 'AAT termes', erreurs_de_syntaxe(Ec)) ).
terme_cb(Ts, _) :-
    iri(literal_form, LF),
    forall(member(rdf(S, P, O), Ts),
           (   label_pred(P, Genre), id_concept(S, C), sel(C, _), atom(O)
           ->  nb_getval(aat_lien, Out), ecrire_intermediaire(Out, O, aat_lien(O, C, Genre))
           ;   P == LF, atom(S)
           ->  (   O = literal(lang(Tag, V))
               ->  (   langue_fr_en(Tag) -> atom_string(F, V), nb_getval(aat_lit, Out), ecrire_intermediaire(Out, S, aat_lit(S, F, Tag))
                   ;   compter(aat_litteraux_autre_langue)
                   )
               ;   compter(aat_litteraux_sans_langue)
               )
           ;   true
           )).
langue_fr_en(Tag) :- atom(Tag), ( memberchk(Tag, [fr, en]) ; sub_atom(Tag, 0, _, _, 'fr-') ; sub_atom(Tag, 0, _, _, 'en-') ), !.

j_etiquettes(Terme, Liens, Lits) :-
    doublons_de_triplets(Liens, aat_triplets_liens_doublons),
    doublons_de_triplets(Lits, aat_triplets_litteraux_doublons),
    forall(( member(aat_lien(_, C, G), Liens), member(aat_lit(_, F, L), Lits) ),
           assertz(etiquette(Terme, C, G, F-L))).

% un triplet lu deux fois dans la source est compté (INV-ID3) : jamais écarté en silence
doublons_de_triplets(L, Compte) :-
    length(L, A), sort(L, S), length(S, B), N is A - B,
    (   N > 0 -> compter(Compte, N) ; true ).

% une entrée par terme, une relation de lexicalisation par couple (terme, concept)
termes_etiquettes(Version, FT, Entrees, Relations, Vios) :-
    findall(T-F-L, etiquette(T, _, _, F-L), P0), sort(P0, Ps),
    findall(E, ( member(T-F-L, Ps), \+ forme_blanche(F), id_terme(T, IdT),
                 findall(C, etiquette(T, C, _, _), Cs0), sort(Cs0, Cs),
                 findall(G, etiquette(T, _, G, _), Gs0), sort(Gs0, Gs),
                 E = entree(aat, Version, IdT, F, prov(FT, noeud(T), IdT), [langue-L, concepts-Cs, liens-Gs]) ), Entrees),
    findall(V, ( etiquette(T, _, _, F1-_), forme_blanche(F1), id_terme(T, IdV),
                 violation_e2(prov(FT, noeud(T), IdV), forme_vide_ou_blanche, V) ), Vios0),
    sort(Vios0, Vios),
    findall(R, ( etiquette(T, C, _, F0-_), \+ forme_blanche(F0), id_terme(T, IdT),
                 R = relation(RId, lexicalisation, [e(aat, Version, IdT), C], lecture, ressource_externe,
                              prov(FT, noeud(T), IdT)),
                 id_relation(lexicalisation, [e(aat, Version, IdT), C], lecture, ressource_externe, RId) ), R0),
    sort(R0, Relations).

id_terme(Iri, Id) :- atomic_list_concat(Ps, '/', Iri), last(Ps, Id).

% --- l'inventaire sur la ressource lue en entier (SPECIFICATION_K.md, § 7.1, règle 2) -------------------------------------------
%!  sens_ouverts_aat(+Cfg, +Cles, -Termes)
%   Deux passages de plus sur les termes de l'archive : (a) les libellés (fr, en) dont la clé est l'une des clés données (Cles : une
%   liste ordonnée) et qui ne sont pas ceux d'un concept de l'extrait ; (b) leurs liens vers leurs concepts. Chaque concept hors de
%   l'extrait qui porte un tel libellé est un sens ouvert, non attesté :
%       sens_ouvert_k(aat, Cle, Forme, Langue, 'aat:ID', prov(F, noeud(IriDuTerme), IdTerme))
%   La mémoire reste bornée par le nombre de libellés qui ont une clé de l'extrait, jamais par la taille de l'archive.
%   (L'extrait de importer_aat/3 doit avoir été lu juste avant : ses concepts retenus sont `sel/2`.)
sens_ouverts_aat(Cfg, Cles, Termes) :-
    cfg_typee(Cfg, aat_zip, atom, Zip),
    cfg_typee(Cfg, aat_membre_termes, atom, MT),
    findall(K-t, member(K, Cles), Ps), list_to_assoc(Ps, Index),
    retractall(ouvert_terme(_, _, _, _)), retractall(ouvert_lien(_, _, _)),
    nb_setval(aat_index_cles, Index),
    lire_flux(zip(Zip, MT), [], ouverts_a),
    lire_flux(zip(Zip, MT), [], ouverts_b),
    nom_membre(Zip, MT, NMT), id_fichier(aat, NMT, FT),
    findall(sens_ouvert_k(aat, Cle, Forme, Lang, Concept, prov(FT, noeud(Terme), IdT)),
            ( ouvert_terme(Terme, Forme, Lang, Cle), ouvert_lien(Terme, Concept, _), id_terme(Terme, IdT) ),
            T0),
    sort(T0, Termes),
    retractall(ouvert_terme(_, _, _, _)), retractall(ouvert_lien(_, _, _)), nb_setval(aat_index_cles, []),
    length(Termes, N), compter(aat_sens_ouverts, N).

ouverts_a(In) :-
    rdf_process_ntriples(In, ouvert_a_cb, [error_count(Ec)]),
    (   Ec =:= 0 -> true ; erreur_lecture('INV-R3', 'AAT termes', erreurs_de_syntaxe(Ec)) ).
ouvert_a_cb(Ts, _) :-
    iri(literal_form, LF), nb_getval(aat_index_cles, Index),
    forall(( member(rdf(S, LF, literal(lang(Tag, V))), Ts), atom(S), langue_fr_en(Tag), atom_string(F, V),
             \+ forme_blanche(F), cle_recherche(F, Cle), get_assoc(Cle, Index, _) ),
           assertz(ouvert_terme(S, F, Tag, Cle))).
ouverts_b(In) :-
    rdf_process_ntriples(In, ouvert_b_cb, [error_count(Ec)]),
    (   Ec =:= 0 -> true ; erreur_lecture('INV-R3', 'AAT termes', erreurs_de_syntaxe(Ec)) ).
ouvert_b_cb(Ts, _) :-
    forall(( member(rdf(S, P, O), Ts), label_pred(P, Genre), atom(O), ouvert_terme(O, _, _, _),
             id_concept(S, C), \+ sel(C, _) ),
           (   ouvert_lien(O, C, Genre) -> true ; assertz(ouvert_lien(O, C, Genre)) )).

% --- la lecture des graines (perimetre_graines.pl) ------------------------------------------------------------------------------
%!  graines_aat(+Cfg, +ClesFr, +ClesEn, -Concepts)
%   Les concepts de l'extrait « par graines » de l'AAT : les concepts (de type Concept, Facet, GuideTerm ou Hierarchy) qui portent un libellé
%   dont la langue est fr (resp. en : la région est retirée) et dont la clé de recherche est une graine de cette langue, et leurs ancêtres par
%   la hiérarchie documentaire (gvp:broader*, tout genre) entre concepts typés. Quatre passages sur l'archive (les sujets, la hiérarchie, les
%   libellés puis leurs liens) ; rien n'est émis. Concepts : une liste triée d'identifiants `aat:ID`. L'état de travail est rendu.
:- dynamic gr_type/1, gr_parent/2, gr_terme/3, gr_lien/2.
graines_aat(Cfg, ClesFr, ClesEn, Concepts) :-
    cfg_typee(Cfg, aat_zip, atom, Zip),
    cfg_typee(Cfg, aat_membre_hierarchie, atom, MH),
    cfg_typee(Cfg, aat_membre_sujets, atom, MS),
    cfg_typee(Cfg, aat_membre_termes, atom, MT),
    (   exists_file(Zip) -> true ; erreur_lecture('INV-R3', Zip, 'archive absente') ),
    empreinte_fichier(Zip, HZip), size_file(Zip, OZip),
    findall(K-t, member(K, ClesFr), Pf), list_to_assoc(Pf, IdxFr),
    findall(K-t, member(K, ClesEn), Pe), list_to_assoc(Pe, IdxEn),
    nb_setval(aat_graines_index, IdxFr-IdxEn),
    retractall(gr_type(_)), retractall(gr_parent(_, _)), retractall(gr_terme(_, _, _)), retractall(gr_lien(_, _)),
    lire_flux(zip(Zip, MS), [], gr_sujets(MS)),
    lire_flux(zip(Zip, MH), [], gr_hierarchie(MH)),
    lire_flux(zip(Zip, MT), [], gr_termes_a(MT)),
    lire_flux(zip(Zip, MT), [], gr_termes_b(MT)),
    empreinte_fichier(Zip, HZip2),
    (   HZip == HZip2 -> true ; erreur_lecture('INV-R2', Zip, archive_modifiee_pendant_la_lecture(HZip, HZip2)) ),
    enregistrer_fichier_lu(Zip, HZip, OZip),
    findall(C, ( gr_lien(T, C), gr_terme(T, _, _) ), G0), sort(G0, G1),
    length(G1, NG), compter(aat_graines_concepts_de_depart, NG),
    cloture_aat(G1, Concepts),
    length(Concepts, NS), compter(aat_graines_concepts_retenus, NS),
    retractall(gr_type(_)), retractall(gr_parent(_, _)), retractall(gr_terme(_, _, _)), retractall(gr_lien(_, _)),
    nb_setval(aat_graines_index, []).

cloture_aat(Depart, Tous) :- cloture_aat_(Depart, Depart, Tous0), sort(Tous0, Tous).
cloture_aat_([], Vus, Vus).
cloture_aat_([C|Reste], Vus, Tous) :-
    findall(P, ( gr_parent(C, P), \+ memberchk(P, Vus) ), Ps0), sort(Ps0, Ps),
    append(Vus, Ps, Vus1), append(Reste, Ps, Reste1),
    cloture_aat_(Reste1, Vus1, Tous).

gr_sujets(_, In) :-
    rdf_process_ntriples(In, gr_sujet_cb, [error_count(Ec)]),
    (   Ec =:= 0 -> true ; erreur_lecture('INV-R3', 'AAT sujets', erreurs_de_syntaxe(Ec)) ).
gr_sujet_cb(Ts, _) :-
    iri(rdf_type, Ty),
    forall(( member(rdf(S, Ty, O), Ts), classe_noeud(O), id_concept(S, C) ),
           ( gr_type(C) -> true ; assertz(gr_type(C)) )).

gr_hierarchie(_, In) :-
    rdf_process_ntriples(In, gr_arete_cb, [error_count(Ec)]),
    (   Ec =:= 0 -> true ; erreur_lecture('INV-R3', 'AAT hiérarchie', erreurs_de_syntaxe(Ec)) ).
gr_arete_cb(Ts, _) :-
    forall(( member(rdf(S, P, O), Ts), genre_broader(P, _), id_concept(S, C), id_concept(O, Par), gr_type(C), gr_type(Par) ),
           ( gr_parent(C, Par) -> true ; assertz(gr_parent(C, Par)) )).

% les libellés (fr, en) dont la clé est une graine de la langue du libellé
gr_termes_a(_, In) :-
    rdf_process_ntriples(In, gr_terme_cb, [error_count(Ec)]),
    (   Ec =:= 0 -> true ; erreur_lecture('INV-R3', 'AAT termes', erreurs_de_syntaxe(Ec)) ).
gr_terme_cb(Ts, _) :-
    iri(literal_form, LF), nb_getval(aat_graines_index, IdxFr-IdxEn),
    forall(( member(rdf(S, LF, literal(lang(Tag, V))), Ts), atom(S), langue_fr_en(Tag), atom_string(F, V),
             \+ forme_blanche(F), cle_recherche(F, Cle), langue_de_etiquette(Tag, L),
             ( L == fr -> get_assoc(Cle, IdxFr, _) ; get_assoc(Cle, IdxEn, _) ) ),
           ( gr_terme(S, F, Tag) -> true ; assertz(gr_terme(S, F, Tag)) )).
langue_de_etiquette(Tag, L) :- ( sub_atom(Tag, 0, _, _, fr) -> L = fr ; L = en ).

% leurs liens vers les concepts typés (tout genre de libellé)
gr_termes_b(_, In) :-
    rdf_process_ntriples(In, gr_lien_cb, [error_count(Ec)]),
    (   Ec =:= 0 -> true ; erreur_lecture('INV-R3', 'AAT termes', erreurs_de_syntaxe(Ec)) ).
gr_lien_cb(Ts, _) :-
    forall(( member(rdf(S, P, O), Ts), label_pred(P, _), atom(O), gr_terme(O, _, _), id_concept(S, C), gr_type(C) ),
           ( gr_lien(O, C) -> true ; assertz(gr_lien(O, C)) )).
