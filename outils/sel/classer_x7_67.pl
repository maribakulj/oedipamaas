:- encoding(utf8).
/*  Les classements des politiques X7.6 (cohérence entre occurrences), X7.7 (préférences de sélection) et « rôles et
    structure argumentative » pour un jeu au format SEL (définitions : docs/mesures/SEL_X7_6_X7_7.md, § 2, et la
    préinscription qu'il cite).

        swipl --stack-limit=6g classer_x7_67.pl --jeu=DIR --tables=DIR|aucune --cadres=cadres_verbaux.pl --wordnet=DIR \
              --udpipe=BIN --modeles=DIR --noms-joints=noms_joints_index.pl --sortie=DIR

    --jeu       le dossier qui contient cle/ (noeuds, classements de B2, occurrences, textes, mots et candidats de K) ;
    --tables    les tables de X7.4 (signatures.pl, idf.pl, contextes.pl) ; « aucune » : sans les politiques de cohérence ;
    --cadres    les cadres verbaux de la PR 111 ; --wordnet : WordNet 3.0 (dict/) ;
    --noms-joints   le lexique des noms joints de la base (noms_joints_index.pl), que le lecteur du moteur exige ;
    --sortie    un dossier existant, sans classements.tsv, occurrences.tsv, details.tsv ni MANIFESTE.json.

    Script de campagne dans le dépôt, hors moteur : il lit la colonne cle_b2 déjà calculée pour le jeu, ne lit AUCUNE
    annotation, ne modifie ni K, ni le noyau, ni les tables de X7.4. Toute anomalie (occurrence sans candidat, sans
    contexte, sans signature, table vide) arrête l'outil ; les cas sans information (occurrence non alignée, lemme sans
    candidat) sont COMPTÉS et la politique s'abstient.  */
:- initialization(main, main).
:- use_module(library(apply)).
:- use_module(library(lists)).
:- use_module(library(assoc)).
:- use_module(library(error)).
:- use_module(library(pairs)).
:- use_module(library(ordsets)).
:- use_module(library(readutil)).
:- use_module(library(process)).
:- use_module(library(crypto)).
:- use_module(library(json)).
:- use_module(library(yall)).
:- use_module(ressources_contexte, [ligne_data/4, analyser_texte/4, mots_pleins_conllu/2]).
:- use_module('../../oedipamaas/socle/contexte_classement').
:- use_module('../../oedipamaas/socle/contexte_lesk', [cle_lesk/6]).
:- use_module('../../oedipamaas/socle/contexte_coherence').
:- use_module('../../oedipamaas/socle/contexte_selection').
:- use_module('../../oedipamaas/socle/contexte_roles').
:- use_module('../../oedipamaas/socle/udpipe', []).
:- use_module('../../oedipamaas/socle/interpretation', []).
:- use_module('../../oedipamaas/k/cadres_verbaux', [cle_lemme/2]).

:- dynamic sig/4, idf/3, ctx/5, cv_fait/1, hyper/2, mots_verbe/2, sans_candidat/3.

main(Argv) :-
    set_stream(user_output, encoding(utf8)), set_stream(user_error, encoding(utf8)),
    maplist(option(Argv), [jeu, tables, cadres, wordnet, udpipe, modeles, 'noms-joints', sortie],
            [Jeu, Tables, FCadres, DWn, Udpipe, Modeles, FNoms, Sortie]),
    charger_noms_joints(FNoms),
    maplist(sortie_neuve(Sortie), ['classements.tsv', 'occurrences.tsv', 'details.tsv', 'MANIFESTE.json'],
            [FCl, FOc, FDet, FMa]),
    set_prolog_flag(oedipamaas_udpipe, Udpipe),
    set_prolog_flag(oedipamaas_modeles, Modeles),
    charger_cadres(FCadres),
    charger_wordnet(DWn),
    charger_jeu(Jeu, Sens, Occurrences, Textes, Mots, Candidats),
    (   Tables == aucune -> Coh = non ; Coh = oui, charger_tables(Tables) ),
    analyses_des_textes(Occurrences, Textes, Analyses),
    (   Coh == oui -> contextes_tag(Udpipe, Modeles, Occurrences, Textes, Contextes) ; Contextes = aucun ),
    maplist(classer_occurrence(Sens, Mots, Candidats, Analyses, Contextes), Occurrences, Resultats),
    ecrire_classements(FCl, Resultats),
    ecrire_occurrences(FOc, Resultats),
    ecrire_details(FDet, Resultats),
    manifeste(FMa, Jeu, Tables, [FCadres, FNoms], [FCl, FOc, FDet], Occurrences, Sens),
    length(Occurrences, NOcc),
    format("occurrences ~d~n", [NOcc]).

option(Argv, Nom, V) :-
    atomic_list_concat(['--', Nom, '='], P),
    (   member(A, Argv), atom_concat(P, V, A), V \== '' -> true ; existence_error(option, Nom) ).

sortie_neuve(Dossier, Nom, F) :-
    directory_file_path(Dossier, Nom, F),
    (   exists_file(F) -> permission_error(ecraser, fichier_de_sortie, F) ; true ).

% =====================================================================================================================
% Les ressources
% =====================================================================================================================

charger_cadres(F) :-
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_cadres(S, N), close(S)),
    (   N > 0 -> true ; domain_error(cadres_non_vides, F) ),
    forall(member(P, [schema_cadre/4, cadre_wn/4, vn_classe/3, vn_appartenance/3, vn_membre/4, vn_role/4, vn_cadre/4]),
           (   P = Nom/A, functor(G, Nom, A), once(cv_fait(G)) -> true ; existence_error(faits_de_cadres, P) )).

lire_cadres(S, N) :-
    read_term(S, T, []),
    (   T == end_of_file -> N = 0 ; assertz(cv_fait(T)), lire_cadres(S, N0), N is N0 + 1 ).

% le lecteur refuse un nom propre suivi d'une particule sans le lexique des noms joints : on le charge, ou on s'arrête
charger_noms_joints(F) :-
    load_files(F, []),
    (   predicate_property(noms_joints_index:nom_joint(_), defined) -> true ; existence_error(lexique_des_noms_joints, F) ).

% hyper(Synset, Parent) : les pointeurs @ et @i de data.noun ; mots_verbe(Synset, Mots) : les mots d'un synset de verbe, dans l'ordre
charger_wordnet(Dossier) :-
    directory_file_path(Dossier, 'data.noun', FN),
    directory_file_path(Dossier, 'data.verb', FV),
    lire_lignes(FN, ligne_nom),
    lire_lignes(FV, ligne_verbe),
    (   hyper(_, _), mots_verbe(_, _) -> true ; domain_error(wordnet_non_vide, Dossier) ).

lire_lignes(F, Traiter) :-
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_lignes_(S, Traiter), close(S)).
lire_lignes_(S, Traiter) :-
    read_line_to_string(S, L),
    (   L == end_of_file -> true
    ;   ( sub_string(L, 0, 2, _, "  ") -> true ; call(Traiter, L) ),
        lire_lignes_(S, Traiter)
    ).

ligne_nom(L) :-
    ligne_data(L, Id, _, Pointeurs),
    forall(( member(Sym-Cible, Pointeurs), memberchk(Sym, ['@', '@i']) ), assertz(hyper(Id, Cible))).

ligne_verbe(L) :-
    split_string(L, " ", "", [Offset, _, Type, WCnt|Reste]),
    string_concat("0x", WCnt, H), number_string(N, H), Long is 2 * N,
    length(Champs, Long), append(Champs, _, Reste),
    mots_des_champs(Champs, Mots),
    format(atom(Id), 'wn30:~s-~s', [Offset, Type]),
    assertz(mots_verbe(Id, Mots)).
mots_des_champs([], []).
mots_des_champs([M, _|R], [A|As]) :- atom_string(A0, M), cle_lemme(A0, A), mots_des_champs(R, As).

% la fermeture par hyperonymie d'un synset de nom, le synset compris
fermeture(Id, F) :- fermeture_([Id], [], F).
fermeture_([], Vus, Vus).
fermeture_([X|Xs], Vus, F) :-
    (   ord_memberchk(X, Vus) -> fermeture_(Xs, Vus, F)
    ;   ord_add_element(Vus, X, Vus1), findall(P, hyper(X, P), Ps), append(Ps, Xs, Xs1), fermeture_(Xs1, Vus1, F) ).

sous_un_type(Id, Trait, V) :-
    fermeture(Id, F),
    type_du_synset(F, Trait, V).

% « somebody » (mesure « rôles », définition préinscrite) : un sens sous person, animal, spiritual_being ou imaginary_being ;
% liste propre aux rôles, que la table des types de la sélection ne change pas
somebody(Id) :-
    fermeture(Id, F),
    member(S, ['wn30:00007846-n', 'wn30:00015388-n', 'wn30:09504135-n', 'wn30:09483738-n']),
    ord_memberchk(S, F), !.

synset_de_nom(Id) :- sub_atom(Id, 0, _, _, 'wn30:'), sub_atom(Id, _, 2, 0, '-n').

% =====================================================================================================================
% Le jeu
% =====================================================================================================================

% Sens : assoc Occurrence -> [s(SensFiche, Langue, Cat, Lemme, Identifiant, CleB2, RangB3)]
% Occurrences : [o(O, Texte, Langue, Debut, Fin)] ; Textes : assoc Id -> t(Langue, Chaine)
% Mots : assoc (Texte, Langue, Cat, Lemme) -> [Debut] ; Candidats : assoc (Langue, Cat, Lemme) -> [Identifiant-Nature]
charger_jeu(Jeu, Sens, Occurrences, Textes, Mots, Candidats) :-
    tsv(Jeu, 'cle/sel_noeuds.tsv', [occurrence, sens, sens_fiche, langue, cat, lemme, identifiant], Noeuds),
    tsv(Jeu, 'cle/classements/classements.tsv', [occurrence, sens, cle_b2, rang_b3], B2),
    joindre(Noeuds, B2, Sens),
    tsv(Jeu, 'cle/sel_occurrences.tsv', [occurrence, occurrence_source, texte, langue], Occs),
    maplist(occurrence_lue, Occs, Occurrences),
    assoc_to_keys(Sens, KS0), findall(O, member(o(O, _, _, _, _), Occurrences), KO0), sort(KO0, KO), sort(KS0, KS),
    (   KS == KO -> true ; domain_error(memes_occurrences, noeuds_et_occurrences) ),
    directory_file_path(Jeu, 'cle/etape1/textes_sel.jsonl', FT), lire_textes(FT, Textes),
    tsv(Jeu, 'cle/etape1/occurrences_candidates.tsv', [texte, langue, cat, lemme, debut], LM),
    findall(k(T, L, C, W)-D, ( member([TS, LS, CS, WS, DS], LM), maplist(atom_string, [T, L, C, W], [TS, LS, CS, WS]), number_string(D, DS) ), M0),
    grouper(M0, Mots),
    tsv(Jeu, 'cle/etape2_candidats/candidats_k.tsv', [langue, cat, lemme, nature, identifiant], Ks),
    findall(k(L, C, W)-(I-N), ( member([LS, CS, WS, NS, IS], Ks), maplist(atom_string, [L, C, W, N, I], [LS, CS, WS, NS, IS]) ), K0),
    grouper(K0, Candidats).

grouper(Paires0, Assoc) :-
    sort(Paires0, Paires), group_pairs_by_key(Paires, G), list_to_assoc(G, Assoc).

joindre(Noeuds, B2, Sens) :-
    findall((O-S)-n(SF, L, C, W, I),
            ( member([OS, SS, SFS, LS, CS, WS, IS], Noeuds), maplist(atom_string, [O, S, SF, L, C, W, I], [OS, SS, SFS, LS, CS, WS, IS]) ), N0),
    findall((O-S)-b(K, R),
            ( member([OS, SS, KS, RS], B2), atom_string(O, OS), atom_string(S, SS), term_string(K, KS), number_string(R, RS) ), B0),
    keysort(N0, N), keysort(B0, B),
    pairs_keys(N, KN), pairs_keys(B, KB),
    (   KN == KB -> true ; domain_error(memes_couples_cle_et_classements, difference) ),
    maplist([(O-S)-n(SF, L, C, W, I), (O-S)-b(K, R), O-s(SF, L, C, W, I, K, R)]>>true, N, B, P0),
    keysort(P0, P), group_pairs_by_key(P, G),
    (   G \== [] -> true ; domain_error(occurrences_non_vides, G) ),
    list_to_assoc(G, Sens).

occurrence_lue([OS, SrcS, TS, LS], o(O, T, L, D, F)) :-
    maplist(atom_string, [O, T, L], [OS, TS, LS]),
    split_string(SrcS, "#", "", Parts), last(Parts, R),
    split_string(R, "-", "", [DS, FS]), number_string(D, DS), number_string(F, FS).

lire_textes(F, Assoc) :-
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_jsonl(S, Ds), close(S)),
    findall(Id-t(L, T), ( member(D, Ds), atom_string(Id, D.id), atom_string(L, D.langue), T = D.texte ), P0),
    sort(1, @<, P0, P), length(Ds, N),
    (   length(P, N), N > 0 -> true ; domain_error(textes_distincts, F) ),
    list_to_assoc(P, Assoc).
lire_jsonl(S, Ds) :-
    read_line_to_string(S, L),
    (   L == end_of_file -> Ds = []
    ;   L == "" -> lire_jsonl(S, Ds)
    ;   atom_json_dict(L, D, []), Ds = [D|R], lire_jsonl(S, R)
    ).

charger_tables(Dossier) :-
    forall(member(Nom, ['signatures.pl', 'idf.pl', 'contextes.pl']),
           ( directory_file_path(Dossier, Nom, F), charger_table(F) )).
charger_table(F) :-
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_table(S, N), close(S)),
    (   N > 0 -> true ; domain_error(table_non_vide, F) ).
lire_table(S, N) :-
    read_term(S, T, []),
    (   T == end_of_file -> N = 0 ; ajouter(T), lire_table(S, N0), N is N0 + 1 ).
ajouter(signature(L, W, I, Sg)) :- !, assertz(sig(L, W, I, Sg)).
ajouter(signature_sans_propre(_, _, _, _)) :- !.
ajouter(idf(L, M, V)) :- !, assertz(idf(L, M, V)).
ajouter(documents(_, _)) :- !.
ajouter(contexte(O, L, W, P, T)) :- !, assertz(ctx(O, L, W, P, T)).
ajouter(T) :- domain_error(fait_de_table, T).

idf_de(L, M, V) :- idf(L, M, V).

% =====================================================================================================================
% L'analyse : l'arbre et les rôles du moteur, par texte
% =====================================================================================================================

% Analyses : assoc Texte -> a(Phrases, Faits) ; Phrases : udpipe:analyser/3 ; Faits : interpretation:interpreter/5
analyses_des_textes(Occurrences, Textes, Analyses) :-
    findall(T, member(o(_, T, _, _, _), Occurrences), Ts0), sort(Ts0, Ts),
    maplist(analyser_texte_moteur(Textes), Ts, As),
    pairs_keys_values(P, Ts, As), list_to_assoc(P, Analyses).

analyser_texte_moteur(Textes, Id, a(Phrases, Faits)) :-
    (   get_assoc(Id, Textes, t(L, T)) -> true ; existence_error(texte, Id) ),
    udpipe:analyser(T, L, Phrases),
    (   Phrases \== [] -> true ; domain_error(texte_analysable, Id) ),
    interpretation:interpreter(T, L, description, Phrases, Faits).

% le jeton qui commence à D, sinon celui qui le contient ; sinon aucun (occurrence non alignée)
jeton_de(Phrases, D, S-I) :-
    (   nth1(S, Phrases, phrase(Ms)), member(mot(I, _, _, _, _, _, _, D, _), Ms) -> true
    ;   nth1(S, Phrases, phrase(Ms)), member(mot(I, _, _, _, _, _, _, D0, F0), Ms), D0 =< D, D < F0 -> true
    ), !.
mot_de(Phrases, S-I, M) :-
    nth1(S, Phrases, phrase(Ms)), M = mot(I, _, _, _, _, _, _, _, _), memberchk(M, Ms), !.

% --- les contextes de X7.4 (étiquetage seul, comme preparer_contexte.pl), pour les frères ---------------------------
contextes_tag(Udpipe, Modeles, Occurrences, Textes, Assoc) :-
    findall(T-L, member(o(_, T, L, _, _), Occurrences), P0), sort(P0, P),
    maplist(contexte_du_texte(Udpipe, Modeles, Textes), P, As),
    pairs_keys(P, Ts), pairs_keys_values(Q, Ts, As), list_to_assoc(Q, Assoc).
contexte_du_texte(Udpipe, Modeles, Textes, Id-L, Phrases) :-
    (   get_assoc(Id, Textes, t(L, T)) -> true ; existence_error(texte, Id-L) ),
    modele_de(L, Nom), directory_file_path(Modeles, Nom, M),
    analyser_texte(Udpipe, M, T, Phrases).
modele_de(en, 'english-ewt-ud-2.5-191206.udpipe').
modele_de(fr, 'french-gsd-ud-2.5-191206.udpipe').

% la phrase (au sens de X7.4) qui contient la position D, ses lemmes pleins, et ceux du texte
phrase_et_texte(Phrases, D, Phrase, Texte) :-
    (   member(P, Phrases), phrase_contient(P, D) -> true ; existence_error(phrase_de_position, D) ),
    mots_pleins_conllu(P, Phrase),
    findall(Ms, ( member(Q, Phrases), mots_pleins_conllu(Q, Ms) ), Mss), append(Mss, Texte).
phrase_contient(P, D) :-
    findall(A-B, member(jeton(_, _, _, _, A-B), P), Plages),
    Plages \== [],
    pairs_keys(Plages, As), pairs_values(Plages, Bs),
    min_list(As, Min), max_list(Bs, Max),
    D >= Min, D < Max.

% =====================================================================================================================
% Une occurrence
% =====================================================================================================================

classer_occurrence(Sens, Mots, Candidats, Analyses, Contextes, o(O, T, L, D, _), r(O, L, Groupes, Infos, Detail)) :-
    get_assoc(O, Sens, Ss),
    Ss = [s(_, L1, Cat, W, _, _, _)|_],
    (   L1 == L, forall(member(s(_, L2, C2, W2, _, _, _), Ss), ( L2 == L, C2 == Cat, W2 == W )) -> true
    ;   domain_error(un_lemme_par_occurrence, O) ),
    findall(SF-K, member(s(SF, _, _, _, _, K, _), Ss), CB2),
    findall(SF-R, member(s(SF, _, _, _, _, _, R), Ss), CB3),
    get_assoc(T, Analyses, a(Phrases, Faits)),
    (   jeton_de(Phrases, D, Jeton) -> Aligne = oui ; Jeton = aucun, Aligne = non ),
    cles_selection(Candidats, L, Cat, Phrases, Jeton, Ss, CSel, ConcSel, DetSel),
    cles_roles(Candidats, L, Cat, Phrases, Faits, Jeton, Ss, CRol, ConcRol, DetRol),
    composer(CSel, CB2, SelB2), composer(CB2, CSel, B2Sel),
    composer(CRol, CB2, RolB2), composer(CB2, CRol, B2Rol),
    Base = [b2-CB2, b3-CB3, selection-CSel, selection_puis_b2-SelB2, b2_puis_selection-B2Sel,
            roles-CRol, roles_puis_b2-RolB2, b2_puis_roles-B2Rol],
    cles_coherence(Contextes, Mots, O, T, L, Cat, W, D, Ss, CB2, CCoh, NbFreres),
    append(Base, CCoh, Cles),
    maplist([N-C, N-G]>>classer(C, G), Cles, Groupes),
    ( departage(Groupes, selection) -> DSel = oui ; DSel = non ),
    ( departage(Groupes, roles) -> DRol = oui ; DRol = non ),
    ( NbFreres > 0 -> Frere = oui ; Frere = non ),
    length(Ss, NS),
    Infos = i(NS, Aligne, Cat, Frere, NbFreres, ConcSel, DSel, ConcRol, DRol),
    Detail = d(DetSel, DetRol).

departage(Groupes, P) :- memberchk(P-G, Groupes), \+ abstention(G).

egales(Ss, K, Paires) :- findall(SF-K, member(s(SF, _, _, _, _, _, _), Ss), Paires).

% --- X7.7 -------------------------------------------------------------------------------------------------------------
% Détail : det(Fonctions, Attendues) ; « concernée » : au moins une restriction attendue non vide
cles_selection(Candidats, L, n, Phrases, S-I, Ss, Cles, Conc, det(Args, Attendues)) :- !,
    nth1(S, Phrases, phrase(Ms)),
    fonctions_d_argument(Ms, I, Args),
    findall(A, ( member(verbe(V, _)-F, Args), mot_de(Phrases, S-V, mot(_, _, Lv, _, _, _, _, _, _)),
                 attente_du_verbe(Candidats, L, Lv, F, A) ), Attentes),
    unir_attentes(Attentes, Attendues),
    ( Attendues == [] -> Conc = non ; Conc = oui ),
    maplist(cle_de_selection(Attendues), Ss, Cles).
cles_selection(_, _, _, _, _, Ss, Cles, non, det([], [])) :-
    egales(Ss, sel(0), Cles).

cle_de_selection(Attendues, s(SF, _, _, _, I, _, _), SF-K) :-
    cle_selection(Attendues, type_du_sens(I), K).
type_du_sens(I, Trait, V) :-
    (   synset_de_nom(I) -> sous_un_type(I, Trait, V) ; V = inconnu ).

% l'attente à la fonction F des classes du verbe (leurs cadres et ceux des classes mères) : libre si une classe ou un cadre
% laisse la position libre, sinon l'union des restrictions
attente_du_verbe(Candidats, L, Lemme, F0, Attente) :-
    classes_du_verbe(Candidats, L, Lemme, Classes),
    transitivite(Classes, Tr),
    resoudre_fonction(F0, Tr, Fs0),
    ( L == fr -> exclude([X]>>(X = pp(_)), Fs0, Fs) ; Fs = Fs0 ),   % les prépositions de VerbNet sont anglaises
    maplist(classe_lue, Classes, Lues),
    attentes_des_classes(Fs, Lues, Attente).

classe_lue(C, c(Cadres, Roles)) :-
    cadres_de_la_classe(C, Cadres),
    findall(Role-R, cv_fait(vn_role(C, Role, R, _)), Roles).

cadres_de_la_classe(C, Cadres) :-
    ancetres(C, Cs),
    findall(Lia, ( member(C1, Cs), cv_fait(vn_cadre(C1, _, Lia, _)) ), Cadres).
ancetres(C, [C|As]) :-
    (   cv_fait(vn_classe(C, P, _)), P \== aucune -> ancetres(P, As) ; As = [] ).

transitivite([], aucun_cadre) :- !.
transitivite(Classes, Tr) :-
    findall(T, ( member(C, Classes), cadres_de_la_classe(C, Cadres), member(Lia, Cadres),
                 ( memberchk(f(objet, _), Lia) -> T = oui ; T = non ) ), Ts0),
    sort(Ts0, Ts),
    (   Ts == [] -> Tr = aucun_cadre ; Ts == [oui] -> Tr = transitifs ; Ts == [non] -> Tr = intransitifs ; Tr = les_deux ).

% anglais : par le lemme (VerbNet) ; français : par les synsets que K donne au verbe (correspondance VerbNet-WordNet)
classes_du_verbe(_, en, Lemme, Classes) :- !,
    cle_lemme(Lemme, Cle),
    findall(C, cv_fait(vn_appartenance(C, Cle, _)), C0), sort(C0, Classes).
classes_du_verbe(Candidats, fr, Lemme, Classes) :-
    synsets_de_verbe(Candidats, fr, Lemme, Ids),
    maplist(numero_de_synset, Ids, Ns),
    findall(C, ( cv_fait(vn_membre(C, _, Senses, _)), member(sens(N, _), Senses), memberchk(N, Ns) ), C0),
    sort(C0, Classes).

synsets_de_verbe(Candidats, L, Lemme, Ids) :-
    atom_string(W0, Lemme), downcase_atom(W0, W),
    candidats_du_mot(Candidats, L, v, W, Cs),
    findall(I, ( member(I-N, Cs), memberchk(N, [wordnet, ouvert_wordnet]) ), I0), sort(I0, Ids).

% les candidats de K d'un mot ; un mot absent de la liste du tirage est sans information : noté (compté au manifeste)
candidats_du_mot(Candidats, L, Cat, W, Cs) :-
    (   get_assoc(k(L, Cat, W), Candidats, Cs)
    ->  true
    ;   Cs = [], ( sans_candidat(L, Cat, W) -> true ; assertz(sans_candidat(L, Cat, W)) ) ).

% 'wn30:00001740-v' <-> 200001740 (la numérotation de wn_fr.pl)
numero_de_synset(Id, N) :-
    atomic_list_concat(['wn30', R], ':', Id), atomic_list_concat([Off, v], '-', R),
    atom_concat('2', Off, A), atom_number(A, N).

% --- rôles ------------------------------------------------------------------------------------------------------------
cles_roles(Candidats, L, v, Phrases, Faits, S-I, Ss, Cles, Conc, det(a(A1, A2, A3))) :- !,
    format(atom(V), 'v_~d_~d', [S, I]),
    findall(E, member(role(V, agent, E), Faits), E1),
    findall(E, ( member(role(V, R, E), Faits), memberchk(R, [patient, theme]) ), E2),
    findall(E, member(role(V, destinataire, E), Faits), E3),
    nth1(S, Phrases, phrase(Ms)),
    sujets_pronoms(Ms, I, Pronoms),
    argument_present(Candidats, L, Phrases, E1, P1),
    argument_present(Candidats, L, Phrases, E2, P2),
    argument_present(Candidats, L, Phrases, E3, A3),
    argument_du_pronom(L, a1, Pronoms, P1, A1),
    argument_du_pronom(L, a2, Pronoms, P2, A2),
    (   A1 == absent, A2 == absent, A3 == absent
    ->  Conc = non, egales(Ss, rv(0), Cles)
    ;   Conc = oui, maplist(cle_du_verbe(L, A1, A2), Ss, Cles)
    ).
cles_roles(Candidats, L, n, Phrases, Faits, S-I, Ss, Cles, Conc, det(n(Roles, Attendues))) :- !,
    format(atom(E), 'e_~d_~d', [S, I]),
    findall(R-V, ( member(role(V, R, E), Faits), memberchk(evenement(V, _, _), Faits) ), RV0), sort(RV0, Roles),
    findall(So, ( member(R-V, Roles), jeton_d_identifiant(V, J), mot_de(Phrases, J, mot(_, _, Lv, 'VERB', _, _, _, _, _)),
                  cadres_du_verbe(Candidats, L, Lv, Cadres), sortes_attendues(R, Cadres, Sos), member(So, Sos) ), So0),
    sort(So0, Attendues),
    ( Attendues = [_] -> Conc = oui ; Conc = non ),
    maplist(cle_du_nom(Attendues), Ss, Cles).
cles_roles(_, _, _, _, _, _, Ss, Cles, non, det(aucun)) :-
    egales(Ss, rv(0), Cles).

jeton_d_identifiant(A, S-I) :-
    atomic_list_concat([_, SA, IA], '_', A), atom_number(SA, S), atom_number(IA, I).

cadres_du_verbe(Candidats, L, Lemme, Cadres) :-
    synsets_de_verbe(Candidats, L, Lemme, Ids),
    atom_string(W, Lemme), cle_lemme(W, Cle),
    findall(C, ( member(Id, Ids), cadres_du_synset(L, Cle, Id, Cs), member(C, Cs) ), C0),
    sort(C0, Cadres).

% les cadres de WordNet d'un synset ; en anglais, ceux du mot (numéro du lemme) ou du synset entier (0)
cadres_du_synset(L, Cle, Id, Cadres) :-
    numero_de_synset(Id, N),
    ( mots_verbe(Id, Ms) -> true ; existence_error(synset_de_verbe, Id) ),
    findall(cadre(Sujet, Complements),
            ( cv_fait(cadre_wn(N, Num, F, _)), mot_admis(L, Num, Cle, Ms),
              cv_fait(schema_cadre(F, Sujet, Complements, _)) ),
            C0),
    sort(C0, Cadres).
mot_admis(_, 0, _, _) :- !.
mot_admis(fr, _, _, _) :- !.
mot_admis(en, Num, Cle, Ms) :- nth1(Num, Ms, M), M == Cle.

argument_present(_, _, _, [], absent) :- !.
argument_present(Candidats, L, Phrases, Es, present(Sortes)) :-
    findall(S, ( member(E, Es), sortes_de_l_entite(Candidats, L, Phrases, E, Sos), member(S, Sos) ), S0),
    sort(S0, Sortes).

% le lecteur ne donne aucun rôle au pronom sujet : quand il ne donne pas l'argument, le pronom lu dans l'arbre le réalise
argument_du_pronom(L, Arg, Pronoms, absent, present(Sortes)) :-
    memberchk(_-Arg, Pronoms), !,
    findall(So, ( member(Forme-Arg, Pronoms), sortes_du_mot(_, L, 'PRON', Forme, _, Sos), member(So, Sos) ), S0),
    sort(S0, Sortes).
argument_du_pronom(_, _, _, A, A).

toutes_les_sortes([it, somebody, something]).

sortes_de_l_entite(Candidats, L, Phrases, E, Sortes) :-
    jeton_d_identifiant(E, J),
    (   mot_de(Phrases, J, mot(_, Forme, Lemme, Cat, _, _, _, _, _))
    ->  sortes_du_mot(Candidats, L, Cat, Forme, Lemme, Sortes)
    ;   toutes_les_sortes(Sortes) ).

sortes_du_mot(_, L, 'PRON', Forme, _, Sortes) :- !,
    downcase_atom(Forme, F),
    (   L == en, memberchk(F, [he, she, him, her]) -> Sortes = [somebody]
    ;   L == en, F == it -> Sortes = [it, something]
    ;   toutes_les_sortes(Sortes) ).
sortes_du_mot(Candidats, L, 'NOUN', _, Lemme, Sortes) :- !,
    atom_string(W0, Lemme), downcase_atom(W0, W),
    candidats_du_mot(Candidats, L, n, W, Cs),
    findall(S, ( member(I-_, Cs), synset_de_nom(I), ( somebody(I) -> S = somebody ; S = something ) ), S0),
    sort(S0, S1),
    (   S1 == [] -> toutes_les_sortes(Sortes) ; Sortes = S1 ).
sortes_du_mot(_, _, _, _, _, Sortes) :-
    toutes_les_sortes(Sortes).

cle_du_verbe(L, A1, A2, s(SF, _, _, W, I, _, _), SF-K) :-
    (   sub_atom(I, 0, _, _, 'wn30:'), sub_atom(I, _, 2, 0, '-v')
    ->  cle_lemme(W, Cle), cadres_du_synset(L, Cle, I, Cadres)
    ;   Cadres = [] ),
    cle_verbe(Cadres, A1, A2, K).

cle_du_nom(Attendues, s(SF, _, _, _, I, _, _), SF-K) :-
    (   synset_de_nom(I)
    ->  ( somebody(I) -> Sorte = somebody ; Sorte = something )
    ;   Sorte = inconnu ),
    cle_nom(Attendues, Sorte, K).

% --- X7.6 -------------------------------------------------------------------------------------------------------------
cles_coherence(aucun, _, _, _, _, _, _, _, _, _, [], 0) :- !.
cles_coherence(Contextes, Mots, O, T, L, Cat, W, D, Ss, CB2, Cles, N) :-
    get_assoc(T, Contextes, Phrases),
    (   ctx(O, L, W, PhraseT, TexteT) -> true ; existence_error(contexte, O) ),
    phrase_et_texte(Phrases, D, PhraseC, TexteC),
    % contrôle : le contexte recalculé est celui de la table de X7.4
    (   PhraseC == PhraseT, TexteC == TexteT -> true ; domain_error(contexte_de_la_table(O), PhraseC-TexteC) ),
    (   get_assoc(k(T, L, Cat, W), Mots, Debuts) -> true ; existence_error(mot_du_texte, k(T, L, Cat, W)) ),
    (   selectchk(D, Debuts, Freres) -> true ; existence_error(occurrence_dans_les_mots_du_texte, O) ),
    cles_lesk_de(Ss, L, W, PhraseC, TexteC, CLesk),
    composer(CLesk, CB2, LpB), composer(CB2, CLesk, BpL),
    maplist(tetes_du_frere(Phrases, Ss, L, W, CB2), Freres, T1, T2),
    coherence(Ss, T1, Coh1),
    coherence(Ss, T2, Coh2),
    composer(Coh1, LpB, CohLpB), composer(LpB, Coh1, LpBCoh),
    composer(Coh2, BpL, CohBpL), composer(BpL, Coh2, BpLCoh),
    length(Freres, N),
    Cles = [lesk-CLesk, lesk_puis_b2-LpB, b2_puis_lesk-BpL, coh_lpb-Coh1, coh_puis_lpb-CohLpB, lpb_puis_coh-LpBCoh,
            coh_bpl-Coh2, coh_puis_bpl-CohBpL, bpl_puis_coh-BpLCoh].

cles_lesk_de(Ss, L, W, Phrase, Texte, Paires) :-
    maplist(cle_lesk_de(L, W, Phrase, Texte), Ss, Paires).
cle_lesk_de(L, W, Phrase, Texte, s(SF, _, _, _, I, _, _), SF-K) :-
    (   sig(L, W, I, Sg) -> true ; existence_error(signature, L-W-I) ),
    cle_lesk(W, Phrase, Texte, Sg, idf_de(L), K).

% les groupes de tête des deux premières passes pour un frère (même lemme, donc mêmes candidats et même B2)
tetes_du_frere(Phrases, Ss, L, W, CB2, D, Tete1, Tete2) :-
    phrase_et_texte(Phrases, D, Phrase, Texte),
    cles_lesk_de(Ss, L, W, Phrase, Texte, CLesk),
    composer(CLesk, CB2, LpB), composer(CB2, CLesk, BpL),
    classer(LpB, [Tete1|_]), classer(BpL, [Tete2|_]).

coherence(Ss, Tetes, Paires) :-
    findall(SF, member(s(SF, _, _, _, _, _, _), Ss), Ids),
    maplist({Tetes}/[Id, Id-K]>>cle_coherence(Id, Tetes, K), Ids, Paires).

% =====================================================================================================================
% Les sorties
% =====================================================================================================================

ecrire_classements(F, Resultats) :-
    setup_call_cleanup(open(F, write, S, [encoding(utf8), newline(posix)]),
        ( format(S, "occurrence\tsens\tpolitique\tgroupe~n", []),
          forall(( member(r(O, _, Gs, _, _), Resultats), member(P-G, Gs), nth1(N, G, Es), member(E, Es) ),
                 format(S, "~w\t~w\t~w\t~d~n", [O, E, P, N])) ),
        close(S)).

ecrire_occurrences(F, Resultats) :-
    setup_call_cleanup(open(F, write, S, [encoding(utf8), newline(posix)]),
        ( format(S, "occurrence\tlangue\tnb_candidats\taligne\tcat\tavec_frere\tnb_freres\tselection_concernee\tselection_departage\troles_concernee\troles_departage~n", []),
          forall(member(r(O, L, _, i(N, A, C, Fr, NF, CS, DS, CR, DR), _), Resultats),
                 format(S, "~w\t~w\t~d\t~w\t~w\t~w\t~d\t~w\t~w\t~w\t~w~n", [O, L, N, A, C, Fr, NF, CS, DS, CR, DR])) ),
        close(S)).

ecrire_details(F, Resultats) :-
    setup_call_cleanup(open(F, write, S, [encoding(utf8), newline(posix)]),
        ( format(S, "occurrence\tselection\troles~n", []),
          forall(member(r(O, _, _, _, d(DS, DR)), Resultats),
                 format(S, "~w\t~q\t~q~n", [O, DS, DR])) ),
        close(S)).

manifeste(F, Jeu, Tables, Ressources, Sorties, Occurrences, Sens) :-
    findall(P, ( member(R, ['cle/sel_noeuds.tsv', 'cle/classements/classements.tsv', 'cle/sel_occurrences.tsv',
                            'cle/etape1/textes_sel.jsonl', 'cle/etape1/occurrences_candidates.tsv',
                            'cle/etape2_candidats/candidats_k.tsv']), directory_file_path(Jeu, R, P) ), Entrees0),
    (   Tables == aucune -> EntreesT = []
    ;   findall(P, ( member(R, ['signatures.pl', 'idf.pl', 'contextes.pl']), directory_file_path(Tables, R, P) ), EntreesT) ),
    append([Entrees0, EntreesT, Ressources, Sorties], Fichiers),
    maplist(empreinte, Fichiers, Empreintes),
    prolog_load_context_fichier(Outil), empreinte(Outil, EOutil),
    file_directory_name(Outil, DOutil), file_directory_name(DOutil, DOutils), file_directory_name(DOutils, Depot),
    findall(E, ( member(M, ['contexte_classement.pl', 'contexte_lesk.pl', 'contexte_coherence.pl', 'contexte_selection.pl',
                            'contexte_roles.pl', 'udpipe.pl', 'interpretation.pl']),
                 atomic_list_concat([Depot, '/oedipamaas/socle/', M], P), empreinte(P, E) ), Modules),
    git(Depot, ['rev-parse', 'HEAD'], Commit), git(Depot, ['status', '--porcelain'], Etat0),
    ( Etat0 == "" -> Etat = propre ; Etat = modifie ),
    length(Occurrences, NOcc), assoc_to_values(Sens, VS), append(VS, Tous), length(Tous, NSens),
    version_types(VT),
    findall([La, Ca, Wa], sans_candidat(La, Ca, Wa), Absents0), sort(Absents0, Absents),
    get_time(Heure), format_time(string(Date), '%FT%T%:z', Heure),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
        json_write_dict(S, _{date: Date, depot_commit: Commit, depot_etat: Etat, occurrences: NOcc, sens: NSens,
                             types: VT, lemmes_sans_candidat: Absents, outil: EOutil, modules: Modules, fichiers: Empreintes}, [width(0)]),
        close(S)).

prolog_load_context_fichier(F) :- source_file(main(_), F), !.

empreinte(F, _{chemin: F, sha256: H}) :- crypto_file_hash(F, H, [algorithm(sha256), encoding(octet)]).

git(Dossier, Args, Sortie) :-
    setup_call_cleanup(
        process_create(path(git), ['-C', Dossier|Args], [stdout(pipe(O)), process(Pid)]),
        read_string(O, _, S0), close(O)),
    process_wait(Pid, Statut),
    (   Statut == exit(0) -> true ; throw(error(process_error(git, Statut), _)) ),
    split_string(S0, "", " \n", [Sortie]).

% --- TSV --------------------------------------------------------------------------------------------------------------
tsv(Jeu, Rel, Colonnes, Lignes) :-
    directory_file_path(Jeu, Rel, F), lire_tsv(F, Colonnes, Lignes).

lire_tsv(Fichier, Colonnes, Lignes) :-
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), read_string(S, _, Texte), close(S)),
    split_string(Texte, "\n", "", L0),
    (   append(L1, [""], L0) -> true ; domain_error(tsv_avec_fin_de_ligne, Fichier) ),
    (   L1 = [Entete|Corps], Corps \== [] -> true ; domain_error(tsv_non_vide, Fichier) ),
    split_string(Entete, "\t", "", Noms0), maplist([S0, A]>>atom_string(A, S0), Noms0, Noms),
    maplist(position(Fichier, Noms), Colonnes, Pos),
    length(Noms, NN),
    maplist(ligne_tsv(Fichier, NN, Pos), Corps, Lignes).
position(F, Noms, N, I) :- ( nth1(I, Noms, N) -> true ; existence_error(colonne, F-N) ).
ligne_tsv(F, NN, Pos, L, V) :-
    split_string(L, "\t", "", C),
    (   length(C, NN) -> true ; domain_error(nombre_de_champs(NN), F-L) ),
    maplist(champ(C), Pos, V).
champ(C, I, V) :- nth1(I, C, V).
