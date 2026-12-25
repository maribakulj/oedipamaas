:- encoding(utf8).
/*  Les lecteurs des ressources des politiques contextuelles de sens (X7.3, X7.4 ; docs/mesures/SEL_X7_3_X7_4.md) : ils
    transforment WordNet 3.0, WOLF, DBnary et les alignements de K en les seuls faits dont les politiques ont besoin, et
    lemmatisent par UDPipe. Outil d'import, hors moteur : il ne modifie ni K ni la base.

    Toute ligne hors format, tout identifiant absent et tout ensemble attendu vide est une erreur (aucun repli).  */
:- module(ressources_contexte, [ lire_wordnet/1,            % +DossierDict -> wn_glose/2, wn_voisin/2, wn_domaine/2
                                 wn_glose/2, wn_voisin/2, wn_domaine/2,
                                 ligne_data/4,               % +Ligne, -Id, -Glose, -Pointeurs (pour les tests)
                                 lire_wolf/1, wolf_lemme/2,
                                 lire_alignements_k/1, k_entree/2, k_alignement/3,
                                 lire_liens_traduction_sens/2,
                                 lire_definitions_dbnary/2,
                                 lemmatiser_lignes/4,        % +Udpipe, +Modele, +Lignes, -ListesDeLemmes
                                 analyser_texte/4,           % +Udpipe, +Modele, +Texte, -Phrases
                                 mots_pleins_conllu/2
                               ]).
:- use_module(library(apply)).
:- use_module(library(lists)).
:- use_module(library(error)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(yall)).
:- use_module(library(semweb/turtle)).
:- use_module(library(assoc)).
:- use_module('../../oedipamaas/k/flux', [lire_flux/3]).

:- dynamic wn_glose/2, wn_voisin/2, wn_domaine/2, wolf_lemme/2, k_entree/2, k_alignement/3, lien_tr/2, def_tmp/2.

% =====================================================================================================================
% WordNet 3.0 : data.noun, data.verb, data.adj, data.adv
% =====================================================================================================================

% wn_glose(Id, Glose) ; wn_voisin(Id, Cible) : cible d'un pointeur, quel que soit son symbole ; wn_domaine(Id, Domaine) : « ;c »
% Id = 'wn30:OFFSET-P', P dans {n, v, a, r} (les satellites « s » sous a, comme dans K)
lire_wordnet(Dossier) :-
    retractall(wn_glose(_, _)), retractall(wn_voisin(_, _)), retractall(wn_domaine(_, _)),
    forall(member(F, ['data.noun', 'data.verb', 'data.adj', 'data.adv']), lire_data(Dossier, F)),
    (   predicate_property(wn_glose(_, _), number_of_clauses(N)), N > 0 -> true ; domain_error(wordnet_non_vide, Dossier) ).

lire_data(Dossier, Fichier) :-
    directory_file_path(Dossier, Fichier, Chemin),
    setup_call_cleanup(open(Chemin, read, S, [encoding(utf8)]), lire_data_(S), close(S)).

lire_data_(S) :-
    read_line_to_string(S, L),
    (   L == end_of_file -> true
    ;   (   sub_string(L, 0, 2, _, "  ") -> true            % l'en-tête de licence
        ;   ligne_data(L, Id, Glose, Pointeurs),
            assertz(wn_glose(Id, Glose)),
            forall(member(Sym-Cible, Pointeurs),
                   (   ( wn_voisin(Id, Cible) -> true ; assertz(wn_voisin(Id, Cible)) ),
                       (   Sym == ';c' -> assertz(wn_domaine(Id, Cible)) ; true )
                   ))
        ),
        lire_data_(S)
    ).

% offset lex_filenum ss_type w_cnt (mot lex_id)* p_cnt (symbole offset pos source/cible)* [cadres] | glose
ligne_data(Ligne, Id, Glose, Pointeurs) :-
    (   once(sub_string(Ligne, Avant, 1, _, "|")) -> true ; domain_error(ligne_data_avec_glose, Ligne) ),
    sub_string(Ligne, 0, Avant, _, Corps),
    Debut is Avant + 1, sub_string(Ligne, Debut, _, 0, Glose0),
    split_string(Glose0, "", " ", [Glose]),
    split_string(Corps, " ", "", Champs0), exclude(==(""), Champs0, Champs),
    Champs = [Offset, _, Type, WCnt|Reste],
    hexa(WCnt, NW), Sauter is 2 * NW,
    length(Mots, Sauter), append(Mots, [PCnt|Reste2], Reste),
    number_string(NP, PCnt),
    pointeurs(NP, Reste2, Pointeurs),
    id_synset(Offset, Type, Id).

hexa(S, N) :- string_concat("0x", S, H), number_string(N, H).

pointeurs(0, _, []) :- !.
pointeurs(N, [Sym0, Offset, Pos, _|R], [Sym-Cible|T]) :-
    atom_string(Sym, Sym0), id_synset(Offset, Pos, Cible),
    N1 is N - 1, pointeurs(N1, R, T).

id_synset(Offset, Type, Id) :-
    (   pos_k(Type, P) -> true ; domain_error(partie_du_discours_wordnet, Type) ),
    atomic_list_concat(['wn30:', Offset, -, P], Id).
pos_k("n", n). pos_k("v", v). pos_k("a", a). pos_k("s", a). pos_k("r", r).

% =====================================================================================================================
% WOLF (OMW 1.4 fra) : « offset-pos <TAB> fra:lemma <TAB> forme »
% =====================================================================================================================

lire_wolf(Fichier) :-
    retractall(wolf_lemme(_, _)),
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), lire_wolf_(S), close(S)),
    (   predicate_property(wolf_lemme(_, _), number_of_clauses(N)), N > 0 -> true ; domain_error(wolf_non_vide, Fichier) ).

lire_wolf_(S) :-
    read_line_to_string(S, L),
    (   L == end_of_file -> true
    ;   (   sub_string(L, 0, 1, _, "#") -> true
        ;   split_string(L, "\t", "", [OP, Rel, Forme]) ->
            (   Rel == "fra:lemma"
            ->  split_string(OP, "-", "", [Offset, Pos]), id_synset(Offset, Pos, Id),
                atom_string(A, Forme), assertz(wolf_lemme(Id, A))
            ;   true
            )
        ;   domain_error(ligne_wolf, L)
        ),
        lire_wolf_(S)
    ).

% =====================================================================================================================
% K : les entrées françaises de DBnary et leurs alignements sur WordNet (une clause par ligne, lue comme un terme)
% =====================================================================================================================

% k_entree(Entree, Libelle) ; k_alignement(Entree, Synset, Traductions) : les traductions qui fondent l'alignement
lire_alignements_k(FichierK) :-
    retractall(k_entree(_, _)), retractall(k_alignement(_, _, _)),
    setup_call_cleanup(open(FichierK, read, S, [encoding(utf8)]), lire_k_(S), close(S)),
    (   k_alignement(_, _, _) -> true ; domain_error(alignements_dbnary_non_vides, FichierK) ),
    (   k_entree(_, _) -> true ; domain_error(entrees_dbnary_non_vides, FichierK) ).

lire_k_(S) :-
    read_line_to_string(S, L),
    (   L == end_of_file -> true
    ;   (   sub_string(L, 0, _, _, "alignement(") -> ajouter_alignement(L)
        ;   sub_string(L, 0, _, _, "entree(dbnary_fr,") -> ajouter_entree(L)
        ;   true
        ),
        lire_k_(S)
    ).

ajouter_alignement(L) :-
    term_string(T, L),
    T = alignement(_, R, _, E, Pivot, _, C, _, St, Via),
    % un alignement de rang 2 (`rang_inferieur`) est ignoré ; dans Via, seules les traductions (des atomes) sont prises, non les
    % termes determination/2 (docs/PIVOT_SENS_A_SENS.md, § 3)
    (   R == dbnary_fr, Pivot == wordnet30, St \== rang_inferieur
    ->  include(atom, Via, Traductions), assertz(k_alignement(E, C, Traductions))
    ;   true
    ).

ajouter_entree(L) :-
    term_string(T, L),
    T = entree(dbnary_fr, _, E, Libelle, _, Attrs),
    (   memberchk(langue-fr, Attrs) -> assertz(k_entree(E, Libelle)) ; true ).

% =====================================================================================================================
% DBnary : le lien traduction -> sens (fr_dbnary_enhancement) et les définitions (fr_dbnary_ontolex)
% =====================================================================================================================

iri_dbnary(trans_of,   'http://kaiko.getalp.org/dbnary#isTranslationOf').
iri_dbnary(definition, 'http://www.w3.org/2004/02/skos/core#definition').
iri_dbnary(value,      'http://www.w3.org/1999/02/22-rdf-syntax-ns#value').

% lire_liens_traduction_sens(+FichierBz2, +Voulues) : Voulues, un assoc Traduction -> _ ; Liens : assert lien_tr(Tr, Sens).
% Rend la liste Traduction-Sens par lire_liens_traduction_sens(Fichier, Voulues-Paires).
lire_liens_traduction_sens(Fichier, Voulues-Paires) :-
    retractall(lien_tr(_, _)),
    lire_flux(bz2(Fichier), [], ressources_contexte:turtle_liens(Voulues)),
    findall(Tr-S, lien_tr(Tr, S), Paires0), sort(Paires0, Paires),
    retractall(lien_tr(_, _)),
    (   Paires \== [] -> true ; domain_error(liens_traduction_sens_non_vides, Fichier) ).

turtle_liens(Voulues, In) :-
    rdf_process_turtle(In, ressources_contexte:traiter_liens(Voulues),
                       [base_uri('http://kaiko.getalp.org/dbnary/fra/'), error_count(Ec)]),
    (   Ec =:= 0 -> true ; domain_error(turtle_sans_erreur, Ec) ).

traiter_liens(Voulues, Ts, _) :-
    iri_dbnary(trans_of, P),
    forall(( member(rdf(Tr, P, S), Ts), atom(Tr), atom(S), get_assoc(Tr, Voulues, _) ), assertz(lien_tr(Tr, S))),
    ramasse.

% lire_definitions_dbnary(+FichierBz2, +Sortie) : écrit « sens <TAB> définition » (une ligne par définition française)
lire_definitions_dbnary(Fichier, Sortie) :-
    setup_call_cleanup(
        open(Sortie, write, Out, [encoding(utf8)]),
        ( nb_setval(rc_sortie, Out), flag(rc_definitions, _, 0),
          lire_flux(bz2(Fichier), [], ressources_contexte:turtle_definitions) ),
        close(Out)),
    flag(rc_definitions, N, N),
    (   N > 0 -> true ; domain_error(definitions_dbnary_non_vides, Fichier) ).

turtle_definitions(In) :-
    rdf_process_turtle(In, ressources_contexte:traiter_definitions,
                       [base_uri('http://kaiko.getalp.org/dbnary/fra/'), error_count(Ec)]),
    (   Ec =:= 0 -> true ; domain_error(turtle_sans_erreur, Ec) ).

traiter_definitions(Ts, _) :-
    iri_dbnary(definition, D),
    forall(( member(rdf(S, D, O), Ts), atom(S) ),
           (   findall(V, valeur_de_definition(O, Ts, V), Vs),
               (   Vs == [] -> throw(error(definition_sans_texte(S), _))
               ;   nb_getval(rc_sortie, Out),
                   forall(member(V1, Vs), ( une_ligne(V1, V2), format(Out, "~w\t~w~n", [S, V2]), flag(rc_definitions, N, N + 1) ))
               )
           )),
    ramasse.

valeur_de_definition(literal(lang(_, V)), _, V) :- !.
valeur_de_definition(literal(type(_, V)), _, V) :- !.
valeur_de_definition(literal(V), _, V) :- !.
valeur_de_definition(Noeud, Ts, V) :-
    iri_dbnary(value, P),
    member(rdf(Noeud, P, literal(lang(_, V))), Ts).

ramasse :-
    flag(rc_enonces, N, N + 1),
    (   N mod 20000 =:= 19999 -> garbage_collect ; true ).

% tout blanc (dont les séparateurs de ligne Unicode) devient une espace : une définition tient sur une ligne
une_ligne(V, L) :-
    atom_codes(V, Cs),
    maplist([C, D]>>( blanc_de_ligne(C) -> D = 0' ; D = C ), Cs, Ds),
    split_string(Ds, " ", " ", Parts0), exclude(==(""), Parts0, Parts),
    atomics_to_string(Parts, " ", L).
blanc_de_ligne(C) :- ( C < 32 -> true ; C >= 0x7f, C =< 0xa0 -> true ; C =:= 0x2028 -> true ; C =:= 0x2029 ).

% =====================================================================================================================
% UDPipe
% =====================================================================================================================

% lemmatiser_lignes(+Udpipe, +Modele, +Lignes, -Lemmes) : une glose par ligne (segmentation imposée), étiquetage seul ;
% Lemmes : pour chaque ligne, dans l'ordre, l'ensemble ordonné des lemmes pleins. Autant de phrases que de lignes, sinon erreur.
lemmatiser_lignes(Udpipe, Modele, Lignes, ListesDeLemmes) :-
    must_be(list, Lignes), Lignes \== [],
    setup_call_cleanup(
        ( tmp_file_stream(text, Entree, E), tmp_file(conllu, Sortie) ),
        ( set_stream(E, encoding(utf8)),
          maplist(ecrire_glose(E), Lignes), close(E),
          lancer(Udpipe, ['--tokenize', '--tokenizer=presegmented', '--tag', Modele, Entree], Sortie),
          setup_call_cleanup(open(Sortie, read, S, [encoding(utf8)]), lire_phrases(S, Phrases), close(S)) ),
        ( delete_file(Entree), ( exists_file(Sortie) -> delete_file(Sortie) ; true ) )),
    length(Lignes, NL), length(Phrases, NP),
    (   NL =:= NP -> true ; domain_error(une_phrase_par_ligne(NL), NP) ),
    maplist([Jetons, Lemmes]>>( mots_pleins_conllu(Jetons, Ms), sort(Ms, Lemmes) ), Phrases, ListesDeLemmes).

% une glose vide garderait sa place : UDPipe saute les lignes vides ; « . » n'a aucun lemme plein
ecrire_glose(E, G0) :-
    une_ligne(G0, G),
    (   G == "" -> format(E, ".~n", []) ; format(E, "~s~n", [G]) ).

% analyser_texte(+Udpipe, +Modele, +Texte, -Phrases) : comme au tirage (tokenizer=ranges, étiquetage) ; Phrases : des listes
% de jetons jeton(Id, Forme, Lemme, Upos, Plage) ; Plage : Debut-Fin | aucune
analyser_texte(Udpipe, Modele, Texte, Phrases) :-
    setup_call_cleanup(
        ( tmp_file_stream(text, Entree, E), tmp_file(conllu, Sortie) ),
        ( set_stream(E, encoding(utf8)), write(E, Texte), close(E),
          lancer(Udpipe, ['--tokenize', '--tokenizer=ranges', '--tag', Modele, Entree], Sortie),
          setup_call_cleanup(open(Sortie, read, S, [encoding(utf8)]), lire_phrases(S, Phrases), close(S)) ),
        ( delete_file(Entree), ( exists_file(Sortie) -> delete_file(Sortie) ; true ) )),
    (   Phrases \== [] -> true ; domain_error(texte_analysable, Texte) ).

lancer(Udpipe, Args, Sortie) :-
    setup_call_cleanup(
        open(Sortie, write, O, [type(binary)]),
        ( process_create(Udpipe, Args, [stdout(stream(O)), stderr(null), process(P)]), process_wait(P, Statut) ),
        close(O)),
    (   Statut == exit(0) -> true ; throw(error(process_error(udpipe, Statut), _)) ).

lire_phrases(S, Phrases) :-
    read_line_to_string(S, L),
    lire_phrases_(L, S, [], Phrases).

lire_phrases_(end_of_file, _, Acc, Phrases) :- !,
    (   Acc == [] -> Phrases = [] ; reverse(Acc, P), Phrases = [P] ).
lire_phrases_("", S, Acc, Phrases) :- !,
    (   Acc == [] -> Phrases = Reste ; reverse(Acc, P), Phrases = [P|Reste] ),
    lire_phrases(S, Reste).
lire_phrases_(L, S, Acc, Phrases) :-
    (   sub_string(L, 0, 1, _, "#") -> Acc1 = Acc
    ;   jeton(L, J), Acc1 = [J|Acc]
    ),
    read_line_to_string(S, L1),
    lire_phrases_(L1, S, Acc1, Phrases).

jeton(L, jeton(Id, Forme, Lemme, Upos, Plage)) :-
    (   split_string(L, "\t", "", [Id, Forme, Lemme, Upos, _, _, _, _, _, Divers]) -> true ; domain_error(ligne_conllu, L) ),
    plage(Divers, Plage).

plage(Divers, D-F) :-
    split_string(Divers, "|", "", Parts),
    member(P, Parts), string_concat("TokenRange=", R, P), !,
    split_string(R, ":", "", [DS, FS]), number_string(D, DS), number_string(F, FS).
plage(_, aucune).

% les lemmes pleins d'une phrase : catégorie NOUN, PROPN, VERB, ADJ ou ADV, au moins une lettre, en minuscules
mots_pleins_conllu(Jetons, Lemmes) :-
    findall(L, ( member(jeton(_, _, Lemme, Upos, _), Jetons), upos_plein(Upos), a_une_lettre(Lemme),
                 string_lower(Lemme, Bas), atom_string(L, Bas) ), Lemmes).
upos_plein("NOUN"). upos_plein("PROPN"). upos_plein("VERB"). upos_plein("ADJ"). upos_plein("ADV").
a_une_lettre(S) :- string_codes(S, Cs), member(C, Cs), code_type(C, alpha), !.
