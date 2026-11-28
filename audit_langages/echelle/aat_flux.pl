:- encoding(utf8).
% aat_flux.pl -- traitement par flux de l'AAT (explicit.zip, N-Triples) avec extraction ciblée.
%
% Usage : swipl -q aat_flux.pl -- --sortie=FICHIER [--mode=extraire|parse]
%                                 [--zip=explicit.zip] [--membres=a.nt,b.nt]
% Les membres sont lus par `unzip -p` (rien n'est décompressé sur disque) et lus par
% rdf_process_ntriples/3 (un triplet par appel).
%
% Sémantique retenue (la plus large ; voir RAPPORT.md) :
%   concept      : (C, rdf:type, Classe), Classe parmi gvp:Concept, Facet, GuideTerm, Hierarchy
%   identifiant  : (C, dc:identifier, "id") pour ces nœuds
%   libelle      : (C, K, "forme"@langue) joint par le terme, K parmi skosxl:prefLabel,
%                  skosxl:altLabel, gvp:prefLabelGVP, gvp:prefLabelLoC ; langue = fr, en
%                  ou fr-*, en-* (étiquette de skosxl:literalForm) ; la jointure
%                  concept -> terme -> forme est faite en fin de lecture (l'ordre des
%                  triplets n'est pas garanti).
%   hierarchie   : (C, gvp:broaderX, P), X = Generic, Preferred, NonPreferred, Partitive,
%                  Instantial (tout prédicat gvp:broader*) ; les noeuds rdf:Statement
%                  réifiés (rdf:subject/predicate/object) ne sont pas retenus.
% La « version » n'existe dans aucun triplet de ces fichiers (voir RAPPORT.md).

:- initialization(main, main).

:- use_module(library(semweb/rdf_ntriples)).
:- use_module(library(main)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(commun).
:- use_module(aat_def).

:- dynamic concept/1, classe/2, ident/2, lien/3, lit/2, hier/3.

main(Argv) :-
    argv_options(Argv, _, Opts),
    ( memberchk(sortie(Sortie), Opts) -> true ; throw(error(existence_error(option, sortie), _)) ),
    ( memberchk(mode(Mode), Opts) -> true ; Mode = extraire ),
    ( memberchk(zip(Zip), Opts) -> true ; Zip = '/home/user/donnees/ressources/aat/explicit.zip' ),
    ( memberchk(membres(ML), Opts) -> atomic_list_concat(Ms, ',', ML) ; membres_cibles(Ms) ),
    must_be(oneof([extraire, parse]), Mode),
    must_be(atom, Sortie), must_be(atom, Zip), must_be(list(atom), Ms),
    ( Mode == extraire -> ouvrir_sortie(Sortie) ; true ),
    chrono_debut(T0),
    forall(member(M, Ms), lire_membre(Zip, M, Mode)),
    ( Mode == extraire -> joindre_et_emettre ; true ),
    ( Mode == extraire -> fermer_sortie ; true ),
    chrono_fin(T0, t(Wall, Cpu)),
    memoire_ko(Pic, Cour),
    res(mode, Mode),
    res(temps_reel_s, Wall), res(temps_cpu_s, Cpu),
    res(pic_rss_ko, Pic), res(rss_final_ko, Cour),
    valeur(lus, Lus), res(triplets_lus, Lus),
    valeur(retenus, Ret), res(enregistrements_retenus, Ret),
    forall(member(K, [concept, identifiant, libelle, hierarchie]),
           ( valeur(retenus_kind(K), N), res(retenus_kind(K), N) )),
    valeur(erreurs_parse, EP), res(erreurs_parse_total, EP),
    valeur(litteraux_sans_langue, LSL), res(literalForm_sans_langue, LSL),
    valeur(litteraux_autre_langue, LAL), res(literalForm_autre_langue, LAL),
    valeur(liens_hors_concept, LHC), res(liens_libelle_hors_concept, LHC),
    valeur(hier_hors_concept, HHC), res(hierarchie_sujet_hors_concept, HHC),
    valeur(termes_sans_lien, TSL), res(termes_fr_en_sans_lien_vers_concept, TSL),
    rapporter_messages,
    (   Mode == extraire
    ->  forall(member(K, [concept, identifiant, libelle, hierarchie]),
               ( valeur(retenus_kind(K), NK), exiger_non_vide(K, NK) ))
    ;   true
    ).

lire_membre(Zip, M, Mode) :-
    chrono_debut(T0),
    ouvrir_source(zip(Zip, M), In, Ferm),
    valeur(lus, L0),
    rdf_process_ntriples(In, traiter(Mode), [error_count(Ec)]),
    fermer_source(Ferm),
    valeur(lus, L1), Lf is L1-L0,
    chrono_fin(T0, t(W, C)),
    res(membre(M), triplets(Lf)-erreurs_parse(Ec)-reel(W)-cpu(C)),
    incr(erreurs_parse, Ec).

% rdf_process_ntriples/3 appelle call(Rappel, [Triplet], Graphe)
traiter(Mode, Ts, _) :-
    length(Ts, N), incr(lus, N),
    (   Mode == extraire -> forall(member(T, Ts), retenir(T)) ; true ).

retenir(rdf(S, P, O)) :-
    (   iri(rdf_type, P)
    ->  (   classe_noeud(O)
        ->  ( concept(S) -> true ; assertz(concept(S)) ),
            ( classe(S, O) -> true ; assertz(classe(S, O)) )
        ;   true
        )
    ;   iri(identifier, P)
    ->  assertz(ident(S, O))
    ;   label_pred(P)
    ->  assertz(lien(S, P, O))
    ;   iri(literal_form, P)
    ->  (   O = literal(lang(Tag, _))
        ->  (   lang_fr_en(Tag) -> assertz(lit(S, O)) ; incr(litteraux_autre_langue) )
        ;   incr(litteraux_sans_langue)
        )
    ;   broader_pred(P)
    ->  assertz(hier(S, P, O))
    ;   true
    ).

joindre_et_emettre :-
    iri(rdf_type, Type), iri(identifier, Dc),
    forall(classe(C, CC), emet(concept, C, Type, CC)),
    forall(( concept(C), ident(C, V) ), emet(identifiant, C, Dc, V)),
    % libellés : concept -> terme -> forme ; un terme sans forme fr/en n'est pas retenu
    forall(lien(C, K, T),
           (   concept(C)
           ->  forall(lit(T, L), emet(libelle, C, K, L))
           ;   incr(liens_hors_concept)
           )),
    forall(( lit(T, _), \+ lien(_, _, T) ), incr(termes_sans_lien)),
    forall(hier(C, P, X),
           (   ( concept(C) -> true ; incr(hier_hors_concept) ),
               emet(hierarchie, C, P, X)
           )).
