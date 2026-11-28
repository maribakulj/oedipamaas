:- encoding(utf8).
% dbnary_charge.pl -- chargement intégral de DBnary (Turtle .bz2) dans rdf_db, puis requêtes.
%
% Usage : swipl -q dbnary_charge.pl -- [--dir=D] [--fichiers=a.ttl.bz2,b.ttl.bz2] [--sortie=F]
% Chaque fichier est lu en flux par `bzcat` et chargé par rdf_load/2 (format turtle) ;
% la mémoire (pic RSS) et le nombre de triplets sont relevés après chaque fichier,
% si bien qu'un arrêt par ulimit/timeout laisse la dernière ligne RES déjà écrite.
% Si --sortie est donné, la même extraction ciblée que dbnary_flux.pl est faite par
% requêtes rdf/3,4 sur le magasin (comparaison d'exactitude).

:- initialization(main, main).

:- use_module(library(semweb/rdf_db)).
:- use_module(library(semweb/turtle)).
:- use_module(library(main)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(commun).
:- use_module(dbnary_def).

main(Argv) :-
    argv_options(Argv, _, Opts),
    ( memberchk(dir(Dir), Opts) -> true ; Dir = '/home/user/donnees/ressources/dbnary' ),
    ( memberchk(fichiers(FL), Opts) -> atomic_list_concat(Fs, ',', FL) ; fichiers_fr(Fs) ),
    must_be(atom, Dir), must_be(list(atom), Fs),
    chrono_debut(T0),
    forall(member(F, Fs), charger(Dir, F)),
    chrono_fin(T0, t(Wall, Cpu)),
    memoire_ko(Pic, Cour),
    rdf_statistics(triples(N)),
    exiger_non_vide(triplets_charges, N),
    res(charge_total, triplets(N)-reel(Wall)-cpu(Cpu)),
    res(pic_rss_ko_apres_charge, Pic), res(rss_ko_apres_charge, Cour),
    rdf_statistics(literals(NL)), res(litteraux_distincts, NL),
    rdf_statistics(resources(NR)), res(ressources, NR),
    ( memberchk(lemmes(LL), Opts) -> atomic_list_concat(Lemmes, ',', LL) ; Lemmes = [chat, accueil, livre, manger, grand] ),
    requetes(Lemmes),
    (   memberchk(sortie(Sortie), Opts)
    ->  extraire_store(Sortie)
    ;   true
    ),
    memoire_ko(Pic2, _), res(pic_rss_ko_final, Pic2),
    rapporter_messages.

charger(Dir, F) :-
    atomic_list_concat([Dir, '/', F], Path),
    ( sub_atom(F, _, _, 0, '.bz2') -> Spec = bz2(Path) ; Spec = fichier(Path) ),
    atom_concat(Pre, '.ttl.bz2', F), !,
    atom_string(G, Pre),
    chrono_debut(T0),
    ouvrir_source(Spec, In, Ferm),
    rdf_load(In, [ stream(In), format(turtle), graph(G), silent(true),
                   base_uri('http://kaiko.getalp.org/dbnary/fra/') ]),
    fermer_source(Ferm),
    chrono_fin(T0, t(W, C)),
    memoire_ko(Pic, _),
    rdf_statistics(triples(N)),
    rdf_graph_property(G, triples(NG)),
    res(fichier(F), triplets_graphe(NG)-triplets_cumul(N)-reel(W)-cpu(C)-pic_rss_ko(Pic)).

% ------------------------------------------------------------ requêtes ciblées

requetes(Lemmes) :-
    forall(member(L, Lemmes), requete_lemme(L)),
    % requête globale : toutes les traductions en anglais (comptage)
    iri(target_language, TL), iri(eng, Eng),
    chrono_debut(T0),
    aggregate_all(count, rdf(_, TL, Eng), NEng),
    chrono_fin(T0, t(W, _)),
    exiger_non_vide(traductions_eng, NEng),
    res(requete_globale_traductions_eng, nb(NEng)-reel_s(W)).

requete_lemme(L) :-
    iri(rdfs_label, Lab), iri(ontolex_sense, OS), iri(is_translation_of, I),
    iri(target_language, TL), iri(eng, Eng), iri(written_form, WF),
    findall(R, ( between(1, 5, _), temps_requete(L, Lab, OS, I, TL, Eng, WF, R) ), Rs),
    Rs = [t(T1, Res)|Autres],
    findall(T, member(t(T, _), Autres), Ts),
    min_list(Ts, TMin), sort(Ts, TS), length(TS, Len), Mid is Len//2, nth0(Mid, TS, TMed),
    Res = r(NE, NS, NT),
    exiger_non_vide(entrees_du_lemme(L), NE),
    res(requete_lemme(L), entrees(NE)-sens(NS)-traductions_en(NT)-premier_s(T1)-min_suivants_s(TMin)-med_suivants_s(TMed)).

temps_requete(L, Lab, OS, I, TL, Eng, WF, t(T, r(NE, NS, NT))) :-
    chrono_debut(T0),
    findall(E, rdf(E, Lab, literal(lang(fr, L))), Es0), sort(Es0, Es),
    findall(S, ( member(E, Es), rdf(E, OS, S) ), Ss0), sort(Ss0, Ss),
    findall(W, ( member(E, Es), rdf(Tr, I, E), rdf(Tr, TL, Eng), rdf(Tr, WF, W) ), Ws0), sort(Ws0, Ws),
    chrono_fin(T0, t(T, _)),
    length(Es, NE), length(Ss, NS), length(Ws, NT).

% ------------------------------------------------------------ extraction (mêmes règles que le flux)

extraire_store(Sortie) :-
    must_be(atom, Sortie),
    ouvrir_sortie(Sortie),
    chrono_debut(T0),
    iri(rdf_type, Type),
    iri(lexical_entry, LE), iri(lexical_sense, LS), iri(translation, Tr),
    iri(target_language, TL), iri(eng, Eng), iri(lexicon, Lex),
    iri(is_translation_of, I),
    forall(( rdf(B, Type, LE), rdf_is_bnode(B) ), incr(entrees_anonymes)),
    forall(( rdf(B, Type, LS), rdf_is_bnode(B) ), incr(sens_anonymes)),
    valeur(entrees_anonymes, N_EA), valeur(sens_anonymes, N_SA),
    res(entrees_anonymes_non_retenues, N_EA), res(sens_anonymes_non_retenus, N_SA),
    forall(( rdf(E, Type, LE), \+ rdf_is_bnode(E) ),
           ( emet(entree, E, Type, LE),
             preds_entree(Ps), props(entree, E, Ps) )),
    forall(( rdf(S, Type, LS), \+ rdf_is_bnode(S) ),
           ( emet(sens, S, Type, LS),
             preds_sens_simples(Qs), props(sens, S, Qs),
             definitions(S) )),
    forall(( rdf(T, Type, Tr), \+ rdf_is_bnode(T), rdf(T, TL, Eng) ),
           ( emet(trad_en, T, Type, Tr),
             preds_trad(Rs),
             forall(( member(PN, Rs), iri(PN, P), PN \== is_translation_of, rdf(T, P, O) ),
                    emet(trad_en, T, P, O)),
             forall(( rdf(T, I, X, G), graphe(G, ontolex_graphe) ), emet(trad_en, T, I, X)),
             forall(( rdf(T, I, X, G), graphe(G, enhancement_graphe) ), emet(trad_en_sens, T, I, X)) )),
    forall(rdf(D, Type, Lex),
           ( preds_version(Vs), props(version, D, Vs) )),
    fermer_sortie,
    chrono_fin(T0, t(W, C)),
    valeur(retenus, Ret),
    res(extraction_store, retenus(Ret)-reel(W)-cpu(C)),
    forall(member(K, [entree, sens, trad_en, trad_en_sens, version]),
           ( valeur(retenus_kind(K), N), res(retenus_kind(K), N) )),
    valeur(retenus_kind(entree), NE), exiger_non_vide(entree, NE),
    valeur(retenus_kind(sens), NS), exiger_non_vide(sens, NS),
    valeur(retenus_kind(trad_en), NT), exiger_non_vide(trad_en, NT),
    valeur(retenus_kind(trad_en_sens), NTS), exiger_non_vide(trad_en_sens, NTS),
    valeur(retenus_kind(version), NV), exiger_non_vide(version, NV).

props(Kind, S, Ps) :-
    forall(( member(PN, Ps), iri(PN, P), rdf(S, P, O) ), emet(Kind, S, P, O)).

definitions(S) :-
    iri(skos_definition, D), iri(rdf_value, V),
    forall(rdf(S, D, B),
           (   rdf_is_bnode(B)
           ->  forall(rdf(B, V, Val), emet(sens, S, D, Val))
           ;   B = literal(_)
           ->  emet(sens, S, D, B)
           ;   incr(def_forme_inattendue)
           )).

graphe(G, Nom) :-
    ( G = G0:_ -> true ; G0 = G ),
    graphe_nom(Nom, G0).
graphe_nom(ontolex_graphe, fr_dbnary_ontolex).
graphe_nom(enhancement_graphe, fr_dbnary_enhancement).
