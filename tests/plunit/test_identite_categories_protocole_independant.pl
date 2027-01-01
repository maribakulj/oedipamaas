/*  Tests indépendants, d'après la seule spécification « Identité des entités et trois catégories de codes (protocole 1.10) », v0.1 du
    31/12 et ses amendements v0.2 (V1 à V9) : § C (cohérences du protocole), § D.9 (politique vide : la 1.10 privée des champs nouveaux
    est la 1.9) et le bout en bout de § B par la commande (qui connaît les versions courantes). Les propriétés des § A et B sont dans
    test_identite_categories_independant.pl.

    Données (hors dépôt) : base du chemin, UDPipe et ses modèles. Absents, le groupe est SAUTÉ (condition fausse, signalée par plunit) :
        OEDIPAMAAS_BASE_CHEMIN   défaut /home/user/donnees/chemin_2612/base
        OEDIPAMAAS_UDPIPE, OEDIPAMAAS_MODELES
        OEDIPAMAAS_REF_19        la révision de référence de la 1.9, défaut e4958d1b : la dernière 1.9 de main (PR 132
                                 comprise), celle que la 1.10 reprend ; une 1.9 d'avant la PR 132 ne lit pas les mêmes faits (A1-D0b (iv)). Lue par git archive
    Durée : six lancements de la commande (environ quatre minutes). Si la préparation échoue, plunit ne montre pas la cause :
        swipl -g preparer -t halt test_identite_categories_protocole_independant.pl

    Les documents conformes viennent de la commande elle-même (et de la traduction pour les statuts que ces textes ne donnent pas) ;
    chaque refus est précédé du document intact accepté, et n'en diffère que par l'incohérence.

    INTERFACE QUE LA SPEC NE NOMME PAS : le type de Mesure dans une strate (atome ou chaîne : détecté). Une valeur hors liste de
    regime_identite est attendue signalée par un chemin qui nomme le champ (convention erreur(Chemin, Motif) du validateur), sans quoi
    le refus pourrait ne venir que de l'empreinte.  */
:- encoding(utf8).
:- use_module(library(plunit)).
:- use_module(library(yall)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(json)).
:- use_module(library(filesex)).
:- use_module('../../oedipamaas/socle/protocole', []).
:- use_module('../../oedipamaas/socle/requetes_iconclass', []).
:- use_module('../../oedipamaas/socle/requetes', []).
:- use_module('../../oedipamaas/socle/codage', []).
:- use_module('../../oedipamaas/socle/sortie_noyau', []).
:- use_module('../../oedipamaas/socle/signature_famille', []).
:- use_module('../../oedipamaas/socle/categories', []).
:- use_module(k_identite_essai, []).

:- dynamic requetes_index:requete_compilee/8.
:- dynamic iconclass:libelle/3.
:- dynamic fidelite:registre_absent_declare/0.
:- dynamic lot/2, travail/1.

% l'édition d'essai de la traduction en mémoire (la commande, elle, lit la base) : N en fr seulement, de et it dans l'édition
installer_l_edition :-
    forall(member(N-L, ['N'-fr, 'TEMOIN'-de, 'TEMOIN'-it]), assertz(iconclass:libelle(N, L, "libellé d'essai"))),
    ( fidelite:registre_absent_declare -> true ; assertz(fidelite:registre_absent_declare) ).
:- dynamic dossier_des_tests/1.
:- prolog_load_context(directory, D), asserta(dossier_des_tests(D)).

racine(R) :- dossier_des_tests(D), directory_file_path(D, '../..', R0), absolute_file_name(R0, R, [file_type(directory)]).
env_ou(Nom, Defaut, V) :- ( getenv(Nom, V0), V0 \== '' -> V = V0 ; V = Defaut ).
base(B) :- env_ou('OEDIPAMAAS_BASE_CHEMIN', '/home/user/donnees/chemin_2612/base', B).
donnees_presentes :-
    base(B), directory_file_path(B, 'requetes_index.pl', I), exists_file(I),
    getenv('OEDIPAMAAS_UDPIPE', U), exists_file(U), getenv('OEDIPAMAAS_MODELES', M), exists_directory(M).

% =============================================================================================================================
% La commande
% =============================================================================================================================

documents([ "a"-"en"-"A lion.", "b"-"en"-"A man and an apple.", "c"-"en"-"A dog and a horse.",
            "d"-"en"-"A king with a sword and a crown.", "e"-"en"-"An angel holds a lily.", "f"-"fr"-"Un lion et un homme." ]).

environnement(['LANG'='C.UTF-8', 'LC_ALL'='C.UTF-8', 'OEDIPAMAAS_INDEX_PERIME'=accepter]).

executer(Exe, Args, Cwd) :- executer(Exe, Args, Cwd, _).
executer(Exe, Args, Cwd, Out) :-
    environnement(Env),
    tmp_file_stream(text, FErr, SErr), close(SErr),
    setup_call_cleanup(
        ( open(FErr, write, E, [encoding(utf8)]),
          process_create(path(Exe), Args, [stdout(pipe(O)), stderr(stream(E)), process(Pid), cwd(Cwd), environment(Env)]) ),
        ( set_stream(O, encoding(utf8)), read_string(O, _, Out), process_wait(Pid, S) ),
        ( close(O), close(E) )),
    (   S == exit(0) -> true
    ;   read_file_to_string(FErr, Err, [encoding(utf8)]),
        format(user_error, "~N~w ~q : ~w~n~s~n", [Exe, Args, S, Err]), fail ).

% lancer(+Nom, +Programme, +Options) : la commande (Programme : les arguments de swipl avant ceux de la commande) sur le corpus
lancer(Nom, Programme, Options) :-
    travail(T), base(B),
    directory_file_path(T, 'entree.jsonl', E),
    atomic_list_concat([T, '/', Nom, '.jsonl'], S),
    append(Programme, ['--base', B, '--entree', E, '--sortie', S|Options], Args),
    racine(R), executer(swipl, Args, R),
    lire_lignes(S, Lignes),
    atomic_list_concat([T, '/', Nom, '.manifeste.json'], M),
    lire_json(M, Man),
    assertz(lot(Nom, _{lignes: Lignes, manifeste: Man})).

lire_json(F, D) :- setup_call_cleanup(open(F, read, S, [encoding(utf8)]), json_read_dict(S, D0), close(S)), sans_etiquettes(D0, D).
sans_etiquettes(D, D) :- term_variables(D, Vs), maplist(=(json), Vs).
lire_lignes(F, Ds) :-
    read_file_to_string(F, Txt, [encoding(utf8)]), split_string(Txt, "\n", "", Ls0), exclude(==(""), Ls0, Ls),
    maplist([L, D]>>( atom_json_dict(L, D0, []), sans_etiquettes(D0, D) ), Ls, Ds).

preparer_le_travail(T) :-
    tmp_file(identite, T), make_directory(T),
    directory_file_path(T, 'entree.jsonl', E),
    documents(Docs),
    setup_call_cleanup(open(E, write, O, [encoding(utf8)]),
                       forall(member(I-L-X, Docs), ( json_write_dict(O, _{id: I, langue: L, texte: X}, [width(0)]), nl(O) )),
                       close(O)).

% la référence 1.9 : le code de la révision d0c569ab, extrait dans un dossier à part
extraire_la_reference(Cmd) :-
    travail(T), directory_file_path(T, ref, Ref), make_directory(Ref),
    directory_file_path(T, 'ref.tar', Tar), racine(R), env_ou('OEDIPAMAAS_REF_19', 'e4958d1b', Rev),
    executer(git, ['-C', R, archive, '-o', Tar, Rev, oedipamaas], R),
    executer(tar, ['-xf', Tar, '-C', Ref], T),
    directory_file_path(Ref, 'oedipamaas/socle/commande.pl', Cmd).

% le pilote : la commande, après avoir posé la politique, les strates (V9 : une clause porte une liste) et les versions d'un fichier
pilote_source("
:- initialization(principal, main).
principal :-
    current_prolog_flag(argv, [Racine, Conf|Argv]),
    forall(member(M, [oedipamaas, codage, sortie_noyau, categories, versions_libelle]),
           ( atomic_list_concat([Racine, '/oedipamaas/socle/', M], P), use_module(P, []) )),
    setup_call_cleanup(open(Conf, read, S, [encoding(utf8)]), ( read_term(S, T, []), poser(T) ), close(S)),
    oedipamaas:main(Argv).
poser(conf(Familles, Strates, Versions)) :-
    assertz(codage:familles_justifiees(Familles)),
    poser_les_strates(Strates),
    ( Versions == [] -> true ; assertz(versions_libelle:versions_attestees(Versions)) ).
poser_les_strates([]) :- !.
poser_les_strates(Ss) :-
    length(Ss, N),
    (   member(Mesure, [atome, chaine]), maplist(mesurer(Mesure), Ss, Ss1),
        assertz(categories:strates_qualifiees(Ss1), Ref),
        ( catch(sortie_noyau:politique_du_noyau(P), _, fail), get_dict(strates, P, L), length(L, N) -> true
        ; erase(Ref), fail )
    ->  true
    ;   domain_error(strates_acceptees_par_la_politique, Ss) ).
mesurer(atome, S, S).
mesurer(chaine, strate(I, L, G, Na, Ni, M, V), strate(I, L, G, Na, Ni, Ms, V)) :- atom_string(M, Ms).
").

lancer_avec_politique(Nom, Familles, Strates, Versions) :-
    travail(T), directory_file_path(T, 'pilote.pl', P), atomic_list_concat([T, '/', Nom, '.conf'], C),
    pilote_source(Src),
    setup_call_cleanup(open(P, write, O, [encoding(utf8)]), write(O, Src), close(O)),
    setup_call_cleanup(open(C, write, O2, [encoding(utf8)]),
                       write_term(O2, conf(Familles, Strates, Versions), [quoted(true), fullstop(true), nl(true)]), close(O2)),
    racine(R),
    lancer(Nom, [P, R, C], []).

% --- les codes éligibles à une strate, lus dans la sortie sans politique -------------------------------------------------------
% conditionnel, complet, compilé sans note, rang 1, sans clôture postulée, une preuve acceptée d'appui « mot_egal_type » dont les
% seules hypothèses sont d'inventaire, aucune paire libre
eligible(Lot, N, L) :-
    lot(Lot, R), member(D, R.lignes), langue_du_document(D, L), is_list(D.codes), member(C, D.codes), N = C.notation,
    C.satisfaction.statut == "conditionnel", C.complet == true, C.compilation.statut == "compilee", C.compilation.raisons == [],
    C.usage.rang == 1, C.qualification.postulats == [],
    member(P, C.satisfaction.preuves), P.verificateur == "accepte", P.appui_lexical == "mot_egal_type", preuve_sans_paire(P),
    findall(Na, ( member(H, P.hypotheses), Na = H.nature ), Nas0), sort(Nas0, ["inventaire_non_exhaustif"]).
preuve_sans_paire(P) :- ( get_dict(identites, P, I) -> I == [] ; true ).
langue_du_document(D, L) :- documents(Docs), member(I-L-_, Docs), D.document == I, !.

eligibles(Es) :- findall(N-L, eligible(vide, N, L), L0), sort(L0, Es).

% les signatures des suffisantes, lues dans l'index de la base par un processus à part
signatures(Couples, Sigs) :-
    travail(T), base(B), racine(R),
    directory_file_path(T, 'sigs.pl', P), directory_file_path(B, 'requetes_index.qlf', Q0),
    ( exists_file(Q0) -> Q = Q0 ; directory_file_path(B, 'requetes_index.pl', Q) ),
    directory_file_path(R, 'oedipamaas/socle/signature_famille', SF),
    setup_call_cleanup(open(P, write, O, [encoding(utf8)]),
        ( format(O, ":- use_module(~q).~n:- use_module(~q).~n", [SF, Q]),
          format(O, "s(N, L) :- requetes_index:requete_compilee(N0, L, T, F, _, _, _, _), format(atom(N), '~~w', [N0]), !,~n", []),
          format(O, "    signature_famille:signature(T, F, S), writeq(N-L-S), writeln('.').~n", []),
          format(O, "principal :- set_stream(user_output, encoding(utf8)), forall(member(N-L, ~q), ( s(N, L) -> true ; true )).~n", [Couples]) ),
        close(O)),
    executer(swipl, ['-g', principal, '-t', halt, P], T, Out),
    split_string(Out, "\n", "", Ls0), exclude(==(""), Ls0, Ls),
    maplist([Li, X]>>( sub_string(Li, 0, _, 1, Corps), term_string(X, Corps) ), Ls, Sigs).

% --- la préparation : six lancements -------------------------------------------------------------------------------------------
% La première notation éligible reçoit une exclusion de sa version anglaise (contredite : bloquée même attestée).
preparer :-
    retractall(lot(_, _)), retractall(travail(_)),
    preparer_le_travail(T), assertz(travail(T)),
    extraire_la_reference(Ref), lancer(ref19, [Ref], []),
    racine(R), directory_file_path(R, 'oedipamaas/socle/commande.pl', Cmd),
    lancer(vide, [Cmd], []),
    lancer(historique, [Cmd], ['--raisonneur', 'historique-t1t2']),
    eligibles(El),
    format(user_error, "~N% codes éligibles à une strate : ~q~n", [El]),
    El = [Exclue-_, _|_],
    maplist([N-L, A-L]>>format(atom(A), '~w', [N]), El, Couples0),
    maplist([A-L0, A-L]>>atom_string(L, L0), Couples0, Couples),
    signatures(Couples, Sigs),
    findall(S-L, member(_-L-S, Sigs), SL0), sort(SL0, SL),
    findall(famille_justifiee(S, L), member(S-L, SL), Familles),
    lot(vide, V), V.lignes = [D0|_], Vs = D0.versions,
    atom_string(KA, Vs.k), atom_string(KA, K), Base = Vs.base, Regles = Vs.regles,       % V7 : les chaînes entières
    findall(strate(Id, L, S, [inventaire_mot_egal], 'A', mesure_essai, versions(K, Base, Regles)),
            ( nth1(I, SL, S-L), format(atom(Id), 's~d', [I]) ), Strates),
    findall(version_attestee(S, L, notations(Ns), qualification(essai, '2027-01-01', 'docs/essai.md')),
            ( member(S-L, SL), findall(A, member(A-L-S, Sigs), As), sort(As, Ns) ), Attestations),
    format(atom(ExclueA), '~w', [Exclue]),
    Versions = [version_exclue(ExclueA, en, source_essai)|Attestations],
    lancer_avec_politique(qualifie, Familles, Strates, Versions),
    lancer_avec_politique(non_attestee, Familles, Strates, []),
    findall(strate(Id, L, S, [inventaire_mot_egal], 'A', mesure_essai, versions(Kw, Bw, Rw)),
            ( nth1(I, SL, S-L),
              member(Q-Kw-Bw-Rw, [k-"un autre K"-Base-Regles, base-K-"une autre base"-Regles, regles-K-Base-"d'autres règles"]),
              format(atom(Id), 's~d_~w', [I, Q]) ), StratesAutres),
    lancer_avec_politique(autres_versions, Familles, StratesAutres, Versions).

nettoyer :- ( travail(T) -> delete_directory_and_contents(T) ; true ).

% le code de la notation N dans le document I du lot
code_de(Lot, I, N, C) :- lot(Lot, R), member(D, R.lignes), D.document == I, is_list(D.codes), member(C, D.codes), C.notation == N.
tous_les_codes(Lot, I, C) :- lot(Lot, R), member(D, R.lignes), I = D.document, is_list(D.codes), member(C, D.codes).

categories_possibles(["etabli", "conditionnel_qualifie", "exploratoire_non_qualifie", "hors_categorie"]).

% V9 : le champ codes_par_categorie, les quatre clés toujours présentes
compte_par_categorie(Man, Compte) :-
    categories_possibles(Cs), maplist([S, A]>>atom_string(A, S), Cs, As0), msort(As0, As),
    get_dict(codes_par_categorie, Man, Compte), dict_pairs(Compte, _, Ps), pairs_keys(Ps, Ks), msort(Ks, KsT), KsT == As.

valide(D, Es) :- protocole:valider_sortie(D, Es).
accepte(D) :- valide(D, Es), ( Es == [] -> true ; format(user_error, "~Nrefusé à tort : ~q~n", [Es]), fail ).
refuse(D) :- valide(D, Es), assertion(Es \== []).

% =============================================================================================================================
% La traduction en mémoire : des codes de statuts que ces textes ne donnent pas (etabli, etablissable, rejeté)
% =============================================================================================================================

json_aller_retour(D0, D) :- with_output_to(string(S), json_write_dict(current_output, D0, [width(0)])), atom_json_dict(S, D1, []), sans_etiquettes(D1, D).

% la politique du processus de test, avec ces familles et ces strates (Mesure : atome ou chaîne, comme dans le pilote)
politique_avec_strates(Familles, Strates, P) :-
    length(Strates, N),
    member(Mesure, [atome, chaine]), maplist(mesurer(Mesure), Strates, Ss),
    ( Ss == [] -> Cs = [] ; Cs = [categories:strates_qualifiees(Ss)] ),
    catch(setup_call_cleanup(
              ( assertz(codage:familles_justifiees(Familles), R1), maplist([C, Ref]>>assertz(C, Ref), Cs, Refs) ),
              sortie_noyau:politique_du_noyau(P0),
              ( erase(R1), maplist(erase, Refs) )), _, fail),
    get_dict(strates, P0, L), length(L, N), !,
    json_aller_retour(P0, P).
mesurer(atome, S, S).
mesurer(chaine, strate(I, L, G, Na, Ni, M, V), strate(I, L, G, Na, Ni, Ms, V)) :- atom_string(M, Ms).

graphe(Es, Extra, [texte(T), doc(fr, inconnu)|Fs], T) :-
    findall(W, member(e(_, W, _), Es), Ws), atomics_to_string(Ws, " ", T0), string_concat(T0, " et la suite du texte", T),
    findall(X, ( member(e(E, W, P), Es),
                 member(X, [entite(E, W, P), polarite(E, pos), modalite(E, affirme), portee(E, represente), enonciateur(E, auteur)]) ), L1),
    findall(passage(P, 0, 3), member(e(_, _, P), Es), L2),
    append([L1, L2, Extra], Fs).

% code_en_memoire(+Requete, +Entites, +Extra, +Familles, +Verdict, +StatutForce, -J) : le code 'N' traduit, en JSON relu
code_en_memoire(F, Es, Extra, Familles, Verdict, Force, J) :-
    retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
    assertz(requetes_index:requete_compilee('N', fr, classe, requete('N', F), aucune, compilee, [], classe/1/[[type]])),
    codage:reindexer,
    graphe(Es, Extra, G, Texte),
    setup_call_cleanup(assertz(codage:familles_justifiees(Familles), Ref),
        ( codage:coder(fr, G, indexe, [k(k_identite_essai), normaliser(non)], Codes0),
          ( Force == aucun -> Codes = Codes0 ; Codes0 = [code(N, _, Det, A)], Codes = [code(N, Force, Det, A)] ),
          findall(H-Verdict, ( member(code(_, _, Ps, _), Codes), is_list(Ps), member(P, Ps), variant_sha1(P, H) ), Vd),
          sortie_noyau:kctx_de(k_identite_essai, "normal", KCtx),
          sortie_noyau:codes_vers_json(fr, reglage(100000, 30000, [], Vd), Codes, KCtx, source(G, "texte", Texte), sortie(Js, _, _, _)) ),
        erase(Ref)),
    Js = [J0], !,
    json_aller_retour(J0, J).

sig_lion(S) :- signature_famille:signature(classe, type(v(x), lion), S).
q_paire(et([type(v(x), lion), type(v(y), felin)])).

% episser(+Codes, +Familles, -Doc) : un document français de la commande, ses codes et sa politique remplacés ; accepté (contrôle)
episser(Codes, Familles, D) :-
    lot(vide, R), member(D0, R.lignes), D0.document == "f", !,
    politique_avec_strates(Familles, [], P),
    D = D0.put(_{codes: Codes, ecartes: [], versions: D0.versions.put(politique, P)}).

code_etabli(C, Familles) :-
    sig_lion(S), Familles = [famille_justifiee(S, fr)],
    code_en_memoire(type(v(x), lion), [e(e1, lion, p_1)], [], Familles, "accepte", aucun, C).
code_etablissable(C) :- code_en_memoire(type(v(x), lion), [e(e1, lion, p_1)], [], [], "accepte", aucun, C).
code_hors_usage(C) :- code_en_memoire(type(v(x), lion), [e(e1, lion, p_1)], [], [], "rejete", rejete_par_le_verificateur, C).
code_a_paire(C) :- q_paire(F), code_en_memoire(F, [e(e1, lion, p_1), e(e2, felin, p_2)], [distinct(e1, e2)], [], "accepte", aucun, C).

% maj(+Chemin, +Valeur, +Doc0, -Doc) ; les indices de liste à partir de 0
maj([K], V, D0, D) :- !, ( is_dict(D0) -> put_dict(K, D0, V, D) ; remplacer_nth(K, D0, V, D) ).
maj([K|Ks], V, D0, D) :-
    (   is_dict(D0) -> get_dict(K, D0, S0), maj(Ks, V, S0, S), put_dict(K, D0, S, D)
    ;   nth0(K, D0, S0), maj(Ks, V, S0, S), remplacer_nth(K, D0, S, D) ).
remplacer_nth(I, L0, V, L) :- nth0(I, L0, _, R), nth0(I, L, V, R).
sup([K], D0, D) :- !, del_dict(K, D0, _, D).
sup([K|Ks], D0, D) :-
    (   is_dict(D0) -> get_dict(K, D0, S0), sup(Ks, S0, S), put_dict(K, D0, S, D)
    ;   nth0(K, D0, S0), sup(Ks, S0, S), remplacer_nth(K, D0, S, D) ).

% un document de la commande avec un code conditionnel_qualifie, et l'indice de ce code
document_qualifie(D, I, C) :-
    lot(qualifie, R), member(D, R.lignes), is_list(D.codes), nth0(I, D.codes, C), C.categorie.classe == "conditionnel_qualifie", !.

categorie(Classe, Strate, _{classe: Classe, raison: "essai", strate: Strate}).

% =============================================================================================================================
:- begin_tests(identite_categories_commande, [condition(donnees_presentes), setup(( installer_l_edition, preparer )), cleanup(nettoyer)]).

% --- le montage -------------------------------------------------------------------------------------------------------------------
test(versions_des_protocoles) :-
    lot(ref19, R19), forall(member(D, R19.lignes), assertion(D.protocole == "1.9")),
    forall(( member(L, [vide, qualifie, non_attestee, autres_versions, historique]), lot(L, R) ),
           ( forall(member(D, R.lignes), assertion(D.protocole == "1.11")), assertion(R.manifeste.protocole == "1.11") )).
test(toutes_les_lignes_et_les_manifestes_sont_valides, [forall(member(L, [vide, qualifie, non_attestee, autres_versions, historique, ref19]))]) :-
    lot(L, R), assertion(R.lignes \== []),
    forall(member(D, R.lignes), ( assertion(D.erreur == null), accepte(D) )),
    protocole:valider_manifeste(R.manifeste, Es), assertion(L-Es == L-[]).

% --- D.9 : politique vide, la 1.10 privée des champs nouveaux est la 1.9 ------------------------------------------------------------
sans_nouveaux(D0, D) :-
    D1 = D0.put(protocole, "1.9"),
    D1.versions = V0,
    ( get_dict(reglages, V0, Rg0), del_dict(index_perime, Rg0, _, Rg) -> V1 = V0.put(reglages, Rg) ; V1 = V0 ),
    politique_sans_nouveaux(V1, V2),
    ( del_dict(regles, V2, _, V3) -> true ; V3 = V2 ),                  % l'empreinte des sources : le code a changé
    D2 = D1.put(versions, V3),
    ( get_dict(couts_ms, D2, _) -> D3 = D2.put(couts_ms, null) ; D3 = D2 ),
    ( get_dict(codes, D3, Cs0), is_list(Cs0) -> maplist(sans_nouveaux_code, Cs0, Cs), D = D3.put(codes, Cs) ; D = D3 ).
% V2 : listes vides, l'identifiant et l'empreinte restent ceux d'aujourd'hui : ils sont COMPARÉS ; seuls les champs nouveaux sont ôtés
politique_sans_nouveaux(V0, V) :-
    (   get_dict(politique, V0, P0), is_dict(P0)
    ->  ( del_dict(strates, P0, _, P1) -> true ; P1 = P0 ),
        ( del_dict(versions_attestees, P1, _, P) -> true ; P = P1 ),
        put_dict(politique, V0, P, V)
    ;   V = V0 ).
sans_nouveaux_code(C0, C) :-
    sans_categorie_ni_identites(C0, C1),
    ( del_dict(versions_libelle, C1, _, C) -> true ; C = C1 ).
sans_categorie_ni_identites(C0, C) :-
    ( del_dict(categorie, C0, _, C1) -> true ; C1 = C0 ),
    C1.satisfaction = S0, maplist(preuve_sans_identites, S0.preuves, Ps),
    C = C1.put(satisfaction, S0.put(preuves, Ps)).

preuve_sans_identites(P0, P) :-
    ( del_dict(identites, P0, _, P1) -> true ; P1 = P0 ),
    ( del_dict(meme_sens_suppose, P1, _, P) -> true ; P = P1 ).                % la 1.11

test(politique_vide_la_sortie_privee_des_champs_nouveaux_est_la_1_9) :-
    lot(vide, R), lot(ref19, R19), length(R.lignes, N), length(R19.lignes, N19), assertion(N == N19),
    maplist(memes_lignes, R.lignes, R19.lignes).
memes_lignes(A, B) :-
    sans_nouveaux(A, A1), sans_nouveaux(B, B1),
    ( A1 =@= B1 -> true ; get_dict(document, A, I), format(user_error, "~Ndocument ~w : ~q~n~q~n", [I, A1, B1]), fail ).
test(politique_vide_le_manifeste_prive_des_champs_nouveaux_est_celui_de_la_1_9) :-
    lot(vide, R), lot(ref19, R19), manifeste_sans_nouveaux(R.manifeste, M), manifeste_sans_nouveaux(R19.manifeste, M19),
    assertion(M =@= M19).
% les temps, les empreintes de la sortie et des sources et le compte par catégorie (nouveau) sont ôtés
manifeste_sans_nouveaux(M0, M) :-
    ( compte_par_categorie(M0, Cpt), cle_du_compte(M0, K), del_dict(K, M0, Cpt, M1) -> true ; M1 = M0 ),
    M2 = M1.put(_{protocole: "1.9", couts_ms: null, duree_s: null, sha256_sortie: null}),
    get_dict(versions, M2, V0),
    politique_sans_nouveaux(V0, V1),
    ( del_dict(regles, V1, _, V2) -> true ; V2 = V1 ),
    ( get_dict(reglages, V2, Rg0), del_dict(index_perime, Rg0, _, Rg) -> put_dict(reglages, V2, Rg, V3) ; V3 = V2 ),
    put_dict(versions, M2, V3, M).

test(politique_vide_les_champs_nouveaux_sont_la) :-
    lot(vide, R),
    forall(member(D, R.lignes),
           ( P = D.versions.politique, assertion(P.strates == []), assertion(P.familles == []), assertion(P.versions_attestees == []),
             assertion(P.identifiant == "aucune") )),
    forall(tous_les_codes(vide, _, C),
           ( assertion(get_dict(categorie, C, _)), assertion(get_dict(versions_libelle, C, null)),      % V3 : aucune famille justifiée
             assertion(preuves_avec_identites(C)) )).
% identites est un constat sur la preuve : présent (liste), quelle que soit la politique
preuves_avec_identites(C) :- forall(member(P, C.satisfaction.preuves), ( get_dict(identites, P, I), is_list(I) )).
test(politique_vide_jamais_1_ni_2) :-                                   % D.8 par la commande
    forall(tous_les_codes(vide, _, C),
           assertion(memberchk(C.categorie.classe, ["exploratoire_non_qualifie", "hors_categorie"]))),
    forall(tous_les_codes(vide, _, C), ( C.usage.classe == "hors_usage" -> assertion(C.categorie.classe == "hors_categorie")
                                        ; assertion(C.categorie.classe == "exploratoire_non_qualifie") )).

% --- le manifeste compte les codes par catégorie (§ B) ----------------------------------------------------------------------------
test(le_manifeste_compte_par_categorie, [forall(member(L, [vide, qualifie, non_attestee, autres_versions, historique]))]) :-
    lot(L, R), compte_par_categorie(R.manifeste, Cpt), categories_possibles(Cs),
    forall(member(S, Cs),
           ( atom_string(A, S), findall(x, ( tous_les_codes(L, _, C), C.categorie.classe == S ), Xs), length(Xs, N),
             get_dict(A, Cpt, V), assertion(L-S-V == L-S-N) )).

% --- § B de bout en bout (V1 : la fidélité vient de la politique des versions) --------------------------------------------------------
code_de_langue(Lot, L, N, C) :- tous_les_codes(Lot, I, C), C.notation == N, documents(Ds), atom_string(I, I1), member(I0-L-_, Ds), atom_string(I0, I1).
raison_non_etablie("fidélité des versions linguistiques non établie (VER-26) : version_non_etablie(").
etat_de(C, L, E) :- member(V, C.versions_libelle), get_dict(langue, V, L), get_dict(etat, V, E), !.
autre_version_presente(C, LQ) :- member(V, C.versions_libelle), get_dict(langue, V, L), L \== LQ, get_dict(etat, V, E), E \== "absente", !.

test(les_codes_eligibles_attestes_sont_qualifies) :-
    eligibles([_|Autres]), assertion(Autres \== []),
    forall(( member(N-L, Autres), eligible(vide, N, L), code_de_langue(qualifie, L, N, C) ),
           ( assertion(N-C.categorie.classe == N-"conditionnel_qualifie"), assertion(string(C.categorie.strate)),
             assertion(C.satisfaction.statut == "conditionnel"), assertion(C.exploitabilite.exploitable == false),
             assertion(C.usage.classe \== "certifie"), assertion(etat_de(C, L, "formalisee")) )).
test(version_contredite_bloque_meme_attestee) :-
    eligibles([N-L|_]), raison_non_etablie(R),
    forall(code_de_langue(qualifie, L, N, C),
           ( assertion(C.categorie.classe == "exploratoire_non_qualifie"), assertion(etat_de(C, L, "contredite")),
             assertion(sub_string(C.categorie.raison, _, _, _, R)),
             assertion(sub_string(C.categorie.raison, _, _, _, "version_non_etablie(en)")) )).
% sans attestation, un code n'est qualifié que si sa version est seule présente (docs/VERSIONS_LIBELLE.md § 1)
test(sans_attestation_les_autres_versions_bloquent) :-
    eligibles(Es), raison_non_etablie(R),
    findall(N-C, ( member(N-L, Es), code_de_langue(non_attestee, L, N, C), autre_version_presente(C, L) ), Bloques),
    assertion(Bloques \== []),                                         % contrôle : l'édition réelle a d'autres versions
    forall(member(N-C, Bloques),
           ( assertion(N-C.categorie.classe == N-"exploratoire_non_qualifie"),
             assertion(sub_string(C.categorie.raison, _, _, _, R)) )),
    forall(( member(N-L, Es), code_de_langue(non_attestee, L, N, C1), \+ autre_version_presente(C1, L) ),
           assertion(N-C1.categorie.classe == N-"conditionnel_qualifie")).
test(seuls_les_inventaires_sont_qualifies) :-                          % la seule strate porte sur inventaire_mot_egal
    forall(( tous_les_codes(qualifie, _, C), C.categorie.classe == "conditionnel_qualifie" ),
           ( assertion(C.compilation.statut == "compilee"), assertion(C.complet == true), assertion(preuve_d_inventaire(C)) )).
preuve_d_inventaire(C) :-
    member(P, C.satisfaction.preuves), P.verificateur == "accepte", P.appui_lexical == "mot_egal_type",
    maplist(hypothese_d_inventaire, P.hypotheses), !.
hypothese_d_inventaire(H) :- get_dict(nature, H, "inventaire_non_exhaustif").
test(strates_d_autres_versions_ne_s_appliquent_pas) :-
    forall(tous_les_codes(autres_versions, _, C), assertion(C.categorie.classe \== "conditionnel_qualifie")),
    eligibles([_|Autres]),
    forall(( member(N-L, Autres), code_de_langue(autres_versions, L, N, C1) ),
           assertion(sub_string(C1.categorie.raison, _, _, _, "strate mesurée sur d'autres versions"))).

% --- V3 et V2 dans la sortie de la commande ----------------------------------------------------------------------------------------
test(etats_des_versions_par_code, [forall(member(L, [qualifie, non_attestee, autres_versions]))]) :-
    assertion(un_code_a_famille_justifiee(L)),
    forall(tous_les_codes(L, _, C), controler_les_versions(C)).
un_code_a_famille_justifiee(L) :- tous_les_codes(L, _, C), get_dict(qualification, C, Q), get_dict(famille_justifiee, Q, true), !.
controler_les_versions(C) :-
    get_dict(versions_libelle, C, V),
    (   C.qualification.famille_justifiee == true
    ->  assertion(is_list(V)), maplist([E, Lg]>>get_dict(langue, E, Lg), V, Ls), sort(Ls, Ts), assertion(Ls == Ts),
        forall(member(E, V), assertion(etat_bien_forme(E)))
    ;   assertion(V == null) ).
etat_bien_forme(E) :-
    dict_pairs(E, _, Ps), pairs_keys(Ps, [etat, langue, raison]),
    get_dict(etat, E, Et), memberchk(Et, ["absente", "contredite", "non_formalisee", "formalisee"]),
    get_dict(raison, E, R), ( R == null -> true ; string(R) ).
test(versions_attestees_publiees_et_couvertes) :-
    lot(qualifie, Q), lot(non_attestee, N), Q.lignes = [DQ|_], N.lignes = [DN|_],
    PQ = DQ.versions.politique, PN = DN.versions.politique,
    assertion(PN.versions_attestees == []), assertion(PQ.versions_attestees \== []), assertion(PQ.empreinte \== PN.empreinte),
    assertion(( member(A, PQ.versions_attestees), get_dict(qualification, A, _) )),
    assertion(( member(X, PQ.versions_attestees), get_dict(source, X, _) )).

% I-1 : la politique, les strates et la fidélité ne changent aucun autre champ d'un code conditionnel (hors famille_justifiee)
test(aucun_autre_champ_modifie_par_les_strates) :-
    forall(( tous_les_codes(vide, I, C0), C0.satisfaction.statut == "conditionnel", N = C0.notation, code_de(qualifie, I, N, C1) ),
           ( reduire(C0, R0), reduire(C1, R1), assertion(N-R1 =@= N-R0) )).
reduire(C0, C) :-
    del_dict(categorie, C0, _, C1), del_dict(versions_libelle, C1, _, C2),
    del_dict(famille_justifiee, C2.qualification, _, Q), C = C2.put(qualification, Q).
test(familles_approuvees_dites_sans_objet_et_strates_publiees) :-
    lot(qualifie, R),
    forall(member(D, R.lignes),
           ( P = D.versions.politique, assertion(P.familles \== []), assertion(P.strates \== []),
             forall(member(F, P.familles), assertion(F.regime_identite == "sans_objet")) )),
    assertion(R.manifeste.versions.politique.identifiant \== "aucune").

% --- la baseline : mêmes règles d'absence que pour les champs 1.9 -------------------------------------------------------------------
test(baseline_politique_nulle) :-
    lot(historique, R), forall(member(D, R.lignes), assertion(D.versions.politique == null)).

% =============================================================================================================================
% § C : les cohérences. Pour chacune, le document cohérent accepté et le document incohérent refusé
% =============================================================================================================================

test(c_conditionnel_qualifie_accepte) :- document_qualifie(D, _, _), accepte(D).
test(c_conditionnel_qualifie_strate_nulle) :-
    document_qualifie(D0, I, _), accepte(D0), maj([codes, I, categorie, strate], null, D0, D), refuse(D).
test(c_conditionnel_qualifie_strate_absente_de_la_politique) :-
    document_qualifie(D0, I, _), accepte(D0), maj([codes, I, categorie, strate], "strate_qui_n_existe_pas", D0, D), refuse(D).
test(c_conditionnel_qualifie_politique_sans_strates) :-                 % la politique recalculée, donc cohérente par ailleurs
    document_qualifie(D0, _, _), accepte(D0), familles_du_document(D0, Fs),
    politique_avec_strates(Fs, [], P), maj([versions, politique], P, D0, D), refuse(D).
test(c_conditionnel_qualifie_strate_d_un_autre_identifiant) :-
    document_qualifie(D0, _, _), accepte(D0), familles_du_document(D0, Fs),
    strate_d_essai(autre_identifiant, S), politique_avec_strates(Fs, [S], P), maj([versions, politique], P, D0, D), refuse(D).
familles_du_document(D, Fs) :-
    P = D.versions.politique,
    findall(famille_justifiee(Sg, L), ( member(F, P.familles), Sg = F.signature, atom_string(L, F.langue) ), Fs).
strate_d_essai(Id, strate(Id, fr, S, [inventaire_mot_egal], 'A', mesure_essai, versions("k", "b", "r"))) :- sig_lion(S).

test(c_conditionnel_qualifie_sur_un_statut_non_conditionnel) :-
    strate_d_essai(s1, St), code_etablissable(C0),
    categorie("exploratoire_non_qualifie", null, Cat), episser([C0.put(categorie, Cat)], [], D0), accepte(D0),
    politique_avec_strates([], [St], P), categorie("conditionnel_qualifie", "s1", Cat2),
    maj([versions, politique], P, D0, D1), accepte(D1),                  % contrôle : la seule strate ne gêne pas
    maj([codes, 0, categorie], Cat2, D1, D), refuse(D).

test(c_etabli_certifie_accepte) :-
    code_etabli(C, Fs), assertion(C.usage.classe == "certifie"),
    categorie("etabli", null, Cat), episser([C.put(categorie, Cat)], Fs, D), accepte(D).
test(c_etabli_sans_certifie_refuse) :-
    code_etablissable(C), assertion(C.usage.classe \== "certifie"),
    categorie("exploratoire_non_qualifie", null, Cat), episser([C.put(categorie, Cat)], [], D0), accepte(D0),
    categorie("etabli", null, Cat2), maj([codes, 0, categorie], Cat2, D0, D), refuse(D).
test(c_etabli_sur_un_code_conditionnel_de_la_commande) :-
    document_qualifie(D0, I, _), accepte(D0), categorie("etabli", null, Cat), maj([codes, I, categorie], Cat, D0, D), refuse(D).

test(c_hors_usage_hors_categorie_accepte) :-
    code_hors_usage(C), assertion(C.usage.classe == "hors_usage"),
    categorie("hors_categorie", null, Cat), episser([C.put(categorie, Cat)], [], D), accepte(D).
test(c_hors_usage_dans_une_autre_categorie_refuse, [forall(member(Cl, ["exploratoire_non_qualifie", "etabli"]))]) :-
    code_hors_usage(C), categorie("hors_categorie", null, Cat), episser([C.put(categorie, Cat)], [], D0), accepte(D0),
    categorie(Cl, null, Cat2), maj([codes, 0, categorie], Cat2, D0, D), refuse(D).
test(c_hors_categorie_sans_hors_usage_refuse) :-
    code_etablissable(C), assertion(C.usage.classe \== "hors_usage"),
    categorie("exploratoire_non_qualifie", null, Cat), episser([C.put(categorie, Cat)], [], D0), accepte(D0),
    categorie("hors_categorie", null, Cat2), maj([codes, 0, categorie], Cat2, D0, D), refuse(D).

% --- les listes fermées et le schéma fermé --------------------------------------------------------------------------------------
test(c_categorie_hors_vocabulaire) :-
    document_qualifie(D0, I, _), accepte(D0), maj([codes, I, categorie, classe], "plausible", D0, D), refuse(D).
test(c_categorie_champs, [forall(member(K, [classe, raison, strate]))]) :-
    document_qualifie(D0, I, _), accepte(D0), sup([codes, I, categorie, K], D0, D), refuse(D).
test(c_categorie_champ_en_trop) :-
    document_qualifie(D0, I, _), accepte(D0), maj([codes, I, categorie, extra], "x", D0, D), refuse(D).
test(c_categorie_absente) :-
    document_qualifie(D0, I, _), accepte(D0), sup([codes, I, categorie], D0, D), refuse(D).
test(c_strates_absentes_de_la_politique) :-
    document_qualifie(D0, _, _), accepte(D0), sup([versions, politique, strates], D0, D), refuse(D).
test(c_regime_identite, [forall(member(V, ["autre", null, 1]))]) :-
    document_qualifie(D0, _, _), accepte(D0), maj([versions, politique, familles, 0, regime_identite], V, D0, D),
    valide(D, Es), assertion(( member(erreur(Ch, _), Es), sub_atom(Ch, _, _, _, regime_identite) )).
test(c_regime_identite_absent) :-
    document_qualifie(D0, _, _), accepte(D0), sup([versions, politique, familles, 0, regime_identite], D0, D), refuse(D).

doc_a_paire(D) :-
    code_a_paire(C), categorie("exploratoire_non_qualifie", null, Cat), episser([C.put(categorie, Cat)], [], D),
    assertion(a_une_preuve_a_paire(C)).
a_une_preuve_a_paire(C) :- member(P, C.satisfaction.preuves), get_dict(identites, P, I), I \== [], !.
indice_de_preuve_a_paire(D, J) :- D.codes = [C|_], nth0(J, C.satisfaction.preuves, P), P.identites \== [], !.
test(c_identites_accepte) :- doc_a_paire(D), accepte(D).
test(c_identites_mutees, [forall(member(Chemin-V, [[classes]-"autre", [nature]-"autre", [variables]-"x", [variables]-["x"], [extra]-"x"]))]) :-
    doc_a_paire(D0), accepte(D0), indice_de_preuve_a_paire(D0, J),
    append([codes, 0, satisfaction, preuves, J, identites, 0], Chemin, Ch), maj(Ch, V, D0, D), refuse(D).
test(c_identites_champ_absent, [forall(member(K, [variables, nature, classes]))]) :-
    doc_a_paire(D0), accepte(D0), indice_de_preuve_a_paire(D0, J),
    sup([codes, 0, satisfaction, preuves, J, identites, 0, K], D0, D), refuse(D).
test(c_identites_absent_de_la_preuve) :-
    doc_a_paire(D0), accepte(D0), sup([codes, 0, satisfaction, preuves, 0, identites], D0, D), refuse(D).

% --- V3 : l'état des versions par code (liste fermée, forme) -----------------------------------------------------------------------
indice_de_code_a_versions(D, I) :- nth0(I, D.codes, C), is_list(C.versions_libelle), C.versions_libelle \== [], !.
doc_qualifie_a_versions(D, I) :- document_qualifie(D, I, C), assertion(is_list(C.versions_libelle)).
test(c_versions_libelle_mutees, [forall(member(Chemin-V, [[etat]-"plausible", [etat]-null, [raison]-1, [langue]-1, [extra]-"x"]))]) :-
    doc_qualifie_a_versions(D0, I), accepte(D0),
    append([codes, I, versions_libelle, 0], Chemin, Ch), maj(Ch, V, D0, D), refuse(D).
test(c_versions_libelle_champ_absent, [forall(member(K, [langue, etat, raison]))]) :-
    doc_qualifie_a_versions(D0, I), accepte(D0), sup([codes, I, versions_libelle, 0, K], D0, D), refuse(D).
test(c_versions_libelle_absent_du_code) :-
    doc_qualifie_a_versions(D0, I), accepte(D0), sup([codes, I, versions_libelle], D0, D), refuse(D).
% --- V2 : les versions attestées de la politique, couvertes par l'empreinte -------------------------------------------------------
test(c_versions_attestees_absentes) :-
    document_qualifie(D0, _, _), accepte(D0), sup([versions, politique, versions_attestees], D0, D), refuse(D).
test(c_versions_attestees_videes_sans_recalcul) :-
    document_qualifie(D0, _, _), accepte(D0), maj([versions, politique, versions_attestees], [], D0, D), refuse(D).

% --- les versions antérieures restent validables, sans les champs nouveaux --------------------------------------------------------
test(c_une_1_9_reste_valide) :- lot(ref19, R), forall(member(D, R.lignes), accepte(D)), protocole:valider_manifeste(R.manifeste, E), assertion(E == []).
test(c_une_1_9_avec_les_champs_nouveaux_est_refusee) :-
    lot(ref19, R), member(D0, R.lignes), is_list(D0.codes), D0.codes \== [], !,
    accepte(D0), categorie("exploratoire_non_qualifie", null, Cat),
    maj([codes, 0, categorie], Cat, D0, D1), refuse(D1),
    maj([codes, 0, satisfaction, preuves, 0, identites], [], D0, D2), refuse(D2),
    maj([versions, politique, strates], [], D0, D3), refuse(D3),
    maj([codes, 0, versions_libelle], null, D0, D4), refuse(D4),
    maj([versions, politique, versions_attestees], [], D0, D5), refuse(D5).
test(c_une_1_10_etiquetee_1_9_est_refusee) :-
    document_qualifie(D0, _, _), accepte(D0), maj([protocole], "1.9", D0, D), refuse(D).

% --- le manifeste ------------------------------------------------------------------------------------------------------------------
cle_du_compte(Man, K) :- compte_par_categorie(Man, Cpt), get_dict(K, Man, V), V == Cpt.
test(c_manifeste_quatre_cles, [forall(member(A, [etabli, conditionnel_qualifie, exploratoire_non_qualifie, hors_categorie]))]) :-
    lot(qualifie, R), M0 = R.manifeste, protocole:valider_manifeste(M0, E0), assertion(E0 == []),
    cle_du_compte(M0, K), !, sup([K, A], M0, M), protocole:valider_manifeste(M, E), assertion(E \== []).
test(c_manifeste_cle_en_trop) :-
    lot(qualifie, R), M0 = R.manifeste, cle_du_compte(M0, K), !,
    maj([K, plausible], 0, M0, M), protocole:valider_manifeste(M, E), assertion(E \== []).
test(c_manifeste_sans_compte_refuse) :-
    lot(qualifie, R), M0 = R.manifeste, cle_du_compte(M0, K), !,
    sup([K], M0, M), protocole:valider_manifeste(M, E), assertion(E \== []).

:- end_tests(identite_categories_commande).
