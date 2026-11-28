:- encoding(utf8).
% aat_charge.pl -- chargement intégral de l'AAT (explicit.zip, N-Triples) dans rdf_db, puis requêtes.
%
% Usage : swipl -q aat_charge.pl -- [--zip=explicit.zip] [--membres=a.nt,b.nt|tous] [--sortie=F]
%   --membres=tous : les 19 membres de l'archive (chargement intégral réel)
%   défaut         : les 3 membres ciblés (concepts, termes, hiérarchie)
% Chaque membre est lu par `unzip -p` et chargé par rdf_load/2 (format ntriples). Après
% chaque membre, une ligne RES (triplets cumulés, pic RSS, temps) est écrite et vidée :
% si le processus est arrêté (ulimit, timeout, mémoire), le dernier état atteint reste visible.
% Si --sortie est donné : même extraction ciblée que aat_flux.pl, par requêtes rdf/3.

:- initialization(main, main).

:- use_module(library(semweb/rdf_db)).
:- use_module(library(semweb/rdf_ntriples)).
:- use_module(library(main)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(commun).
:- use_module(aat_def).

main(Argv) :-
    argv_options(Argv, _, Opts),
    ( memberchk(zip(Zip), Opts) -> true ; Zip = '/home/user/donnees/ressources/aat/explicit.zip' ),
    must_be(atom, Zip),
    (   memberchk(membres(ML), Opts)
    ->  (   ML == tous -> membres_zip(Zip, Ms)
        ;   atomic_list_concat(Ms, ',', ML) )
    ;   membres_cibles(Ms)
    ),
    must_be(list(atom), Ms),
    chrono_debut(T0),
    forall(member(M, Ms), charger(Zip, M)),
    chrono_fin(T0, t(Wall, Cpu)),
    memoire_ko(Pic, Cour),
    rdf_statistics(triples(N)),
    exiger_non_vide(triplets_charges, N),
    res(charge_total, triplets(N)-reel(Wall)-cpu(Cpu)),
    res(pic_rss_ko_apres_charge, Pic), res(rss_ko_apres_charge, Cour),
    rdf_statistics(literals(NL)), res(litteraux_distincts, NL),
    rdf_statistics(resources(NR)), res(ressources, NR),
    ( memberchk(ids(IL), Opts) -> atomic_list_concat(Ids, ',', IL) ; Ids = ['300000206', '300266367', '300424508', '300310112', '300011438', '300015111'] ),
    ( memberchk(libelle(Lib), Opts) -> true ; Lib = chatterton ),
    requetes(Ids, Lib),
    (   memberchk(sortie(Sortie), Opts) -> extraire_store(Sortie) ; true ),
    memoire_ko(Pic2, _), res(pic_rss_ko_final, Pic2),
    rapporter_messages.

membres_zip(Zip, Ms) :-
    process_create(path(unzip), ['-Z1', Zip], [stdout(pipe(S))]),
    read_string(S, _, Str), close(S),
    split_string(Str, "\n", " \r", L0), exclude(==(""), L0, L1),
    maplist([A, B]>>atom_string(B, A), L1, Ms),
    ( Ms == [] -> throw(error(ensemble_attendu_vide(membres_zip), _)) ; true ).

charger(Zip, M) :-
    file_name_extension(G0, _, M), atom_string(G, G0),
    chrono_debut(T0),
    ouvrir_source(zip(Zip, M), In, Ferm),
    rdf_load(In, [ stream(In), format(ntriples), graph(G), silent(true) ]),
    fermer_source(Ferm),
    chrono_fin(T0, t(W, C)),
    memoire_ko(Pic, _),
    rdf_statistics(triples(N)),
    rdf_graph_property(G, triples(NG)),
    res(membre(M), triplets_graphe(NG)-triplets_cumul(N)-reel(W)-cpu(C)-pic_rss_ko(Pic)).

% ------------------------------------------------------------ requêtes ciblées

racine('http://vocab.getty.edu/aat/').

requetes(Ids, Lib) :-
    forall(member(Id, Ids), requete_concept(Id)),
    % recherche par libellé (index sur le littéral) : un libellé fr connu
    iri(literal_form, LF),
    chrono_debut(T0),
    findall(T, rdf(T, LF, literal(lang(fr, Lib))), Ts),
    chrono_fin(T0, t(W, _)),
    length(Ts, NT),
    exiger_non_vide(termes_chatterton, NT),
    res(requete_libelle_fr(Lib), termes(NT)-reel_s(W)).

requete_concept(Id) :-
    racine(R), atom_concat(R, Id, C),
    findall(r(T, Nc, Np, Na), ( between(1, 5, _), temps_concept(C, T, Nc, Np, Na) ), Rs),
    Rs = [r(T1, Nc1, Np1, Na1)|Suiv],
    findall(T, member(r(T, _, _, _), Suiv), Ts), min_list(Ts, TMin),
    exiger_non_vide(libelles_concept(Id), Nc1),
    res(requete_concept(Id), libelles_fr_en(Nc1)-parents(Np1)-ancetres(Na1)-premier_s(T1)-min_suivants_s(TMin)).

temps_concept(C, T, Nc, Np, Na) :-
    iri(literal_form, LF),
    chrono_debut(T0),
    findall(L, ( label_pred(K), rdf(C, K, Te), rdf(Te, LF, L),
                 L = literal(lang(Tag, _)), lang_fr_en(Tag) ), Ls0), sort(Ls0, Ls),
    findall(X, ( rdf(C, P, X), broader_pred(P) ), Xs0), sort(Xs0, Xs),
    BP = 'http://vocab.getty.edu/ontology#broaderPreferred',
    findall(A, ( rdf_reachable(C, BP, A), A \== C ), As0), sort(As0, As),
    chrono_fin(T0, t(T, _)),
    length(Ls, Nc), length(Xs, Np), length(As, Na).

% ------------------------------------------------------------ extraction (mêmes règles que le flux)

extraire_store(Sortie) :-
    must_be(atom, Sortie),
    ouvrir_sortie(Sortie),
    chrono_debut(T0),
    iri(rdf_type, Type), iri(identifier, Dc), iri(literal_form, LF),
    forall(( classe_noeud(CC), rdf(C, Type, CC) ), emet(concept, C, Type, CC)),
    forall(( noeud(C), rdf(C, Dc, V) ), emet(identifiant, C, Dc, V)),
    forall(( label_pred(K), rdf(C, K, T), noeud(C),
             rdf(T, LF, L), L = literal(lang(Tag, _)), lang_fr_en(Tag) ),
           emet(libelle, C, K, L)),
    forall(( rdf(C, P, X), broader_pred(P) ), emet(hierarchie, C, P, X)),
    fermer_sortie,
    chrono_fin(T0, t(W, Cp)),
    valeur(retenus, Ret),
    res(extraction_store, retenus(Ret)-reel(W)-cpu(Cp)),
    forall(member(K, [concept, identifiant, libelle, hierarchie]),
           ( valeur(retenus_kind(K), N), res(retenus_kind(K), N), exiger_non_vide(K, N) )).

%% noeud(?C) : C est typé par l'une des classes de nœuds (au moins une fois)
noeud(C) :-
    iri(rdf_type, Type),
    (   nonvar(C)
    ->  classe_noeud(CC), rdf(C, Type, CC), !
    ;   classe_noeud(CC), rdf(C, Type, CC)
    ).
