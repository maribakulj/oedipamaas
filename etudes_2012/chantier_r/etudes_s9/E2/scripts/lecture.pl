/*  E2 : relevé du lecteur avec et sans l'option experience(passe_narratif) (outil de mesure hors moteur ; ne modifie rien du moteur).
    Usage : swipl lecture.pl docs  RACINE_MOTEUR DOCS.jsonl SORTIE.jsonl
            swipl lecture.pl xdesc RACINE_MOTEUR SORTIE.jsonl
    Il appelle les mêmes prédicats que oedipamaas:assertions_de_figure/3 (lire_entree/3, udpipe:analyser_lot/3, lire_la_figure/4), avec un contexte qui
    porte `experience: passe_narratif` (celui que la commande construit avec --experience) ou non. L'analyse UDPipe est faite une fois par texte.
    Mode docs : par document, les assertions dont la portée change (et les comptes `represente` sans/avec).
    Mode xdesc : le jeu X-desc figé du lot D-r (tests/plunit/donnees_d_r/x_desc.pl), par phrase : comptes, assertions `represente` ET `affirme` dans la
    portée du marqueur, contre-exemples (lecture gardée), sans/avec.
    Le jeu X-desc est chargé par les mêmes définitions que tests/plunit/test_d_r_recit.pl ; les prédicats de portée sont ceux de tests/plunit/aide_r.pl.  */
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(json)).
:- use_module(library(readutil)).
:- use_module(library(yall)).

:- dynamic x_desc:phrase/5, x_desc:marquee/5, x_desc:contre/4, x_desc:marqueur/3.

:- initialization(main, main).

main([Mode, Racine|Reste]) :-
    atomic_list_concat([Racine, '/oedipamaas/socle/oedipamaas.pl'], Moteur), load_files(Moteur, [silent(true)]),
    atomic_list_concat([Racine, '/tests/plunit/aide_r.pl'], Aide), load_files(Aide, [silent(true)]),
    atomic_list_concat([Racine, '/tests/plunit/donnees_d_r/x_desc.pl'], Jeu),
    (   Mode == docs -> Reste = [Docs, Sortie], mode_docs(Docs, Sortie)
    ;   Mode == xdesc -> Reste = [Sortie], mode_xdesc(Jeu, Sortie)
    ), halt(0).
main(_) :- format(user_error, "usage : lecture.pl docs|xdesc RACINE ...~n", []), halt(2).

% ---------------------------------------------------------------------------------------------------------------------------------
% lecture d'un document, sans et avec l'option

% lire_doc(+Doc0, -Resultat) : Resultat = ok(Texte, Appliquee, FsSans, FsAvec, ctx(Phrases, Langue, Options)) | sans_figure | erreur(Msg)
lire_doc(Doc0, Res) :-
    catch(lire_doc_(Doc0, Res), E, ( message_to_codes(E, Msg), Res = erreur(Msg) )).
message_to_codes(E, Msg) :- format(string(Msg), "~q", [E]).

lire_doc_(Doc0, Res) :-
    dict_pairs(Doc0, T, Ps0), maplist(oedipamaas:valeur_d_entree, Ps0, Ps), dict_pairs(Doc1, T, Ps),
    oedipamaas:lire_entree(Doc1, R, inconnu),
    (   R = ok(Doc) -> true ; throw(entree_refusee(R)) ),
    (   oedipamaas:texte_de_figure(Doc, Texte)
    ->  get_dict(langue, Doc, Langue),
        udpipe:analyser_lot([Texte], Langue, [Phrases]),
        Ctx0 = ctx{genre: inconnu, strict: false},
        Ctx1 = ctx{genre: inconnu, strict: false, experience: passe_narratif},
        oedipamaas:options_de_lecture(Ctx1, Doc, _, Os1),
        (   memberchk(ancrage(par_construction), Os1) -> Appl = true ; Appl = false ),
        (   oedipamaas:lire_la_figure(Ctx0, Doc, Phrases, FsS) -> true ; throw(lecteur_en_echec(sans)) ),
        (   oedipamaas:lire_la_figure(Ctx1, Doc, Phrases, FsA) -> true ; throw(lecteur_en_echec(avec)) ),
        Res = ok(Texte, Appl, FsS, FsA, ctx(Phrases, Langue, Os1))
    ;   Res = sans_figure
    ).

portee(Fs, Id, P) :- ( memberchk(portee(Id, P0), Fs) -> P = P0 ; P = aucune ).
modalite(Fs, Id, M) :- ( memberchk(modalite(Id, M0), Fs) -> M = M0 ; M = aucune ).

% genre d'assertion et lemme
lemme_de(Fs, Id, Genre, Lemme, D, F) :-
    (   member(entite(Id, T, P), Fs), Genre = entite
    ;   member(evenement(Id, T, P), Fs), Genre = evenement
    ;   member(nom(Id, _, T, P), Fs), Genre = nom
    ;   member(propriete(Id, _, T, P), Fs), Genre = propriete
    ;   member(relation(Id, _, T, _, P), Fs), Genre = relation
    ),
    !, memberchk(passage(P, D, F), Fs), term_string(T, Lemme).
lemme_de(_, _, inconnu, "", -1, -1).

assertion_json(Texte, FsS, FsA, Id, J) :-
    lemme_de(FsS, Id, Genre, Lemme, D, F),
    portee(FsS, Id, PS), portee(FsA, Id, PA), modalite(FsS, Id, M),
    (   D >= 0 -> Len is F - D, sub_string(Texte, D, Len, _, Pass) ; Pass = "" ),
    J = _{id: Id, genre: Genre, lemme: Lemme, passage: [D, F], texte_passage: Pass, portee_sans: PS, portee_avec: PA, modalite: M}.

est_portee(portee(_, _)).
ids_de_toutes(Fs, Ids) :- aide_r:ids_de_toutes_les_assertions(Fs, Ids).

compte_represente(Fs, N) :- ids_de_toutes(Fs, Ids), include(a_portee(Fs, represente), Ids, L), length(L, N).

% ---------------------------------------------------------------------------------------------------------------------------------
% mode docs

mode_docs(Docs, Sortie) :-
    read_file_to_string(Docs, S, [encoding(utf8)]), split_string(S, "\n", "\r", Ls0), exclude(==(""), Ls0, Ls),
    setup_call_cleanup(open(Sortie, write, Out, [encoding(utf8)]), forall(member(L, Ls), ligne_doc(Out, L)), close(Out)).

ligne_doc(Out, L) :-
    atom_json_dict(L, Doc, []), get_dict(id, Doc, Id),
    lire_doc(Doc, Res),
    (   Res = ok(Texte, Appl, FsS, FsA, Cx)
    ->  ids_de_toutes(FsS, Ids),
        findall(J, ( member(I, Ids), portee(FsS, I, PS), portee(FsA, I, PA), PS \== PA, assertion_json(Texte, FsS, FsA, I, J0), ajouter_predicat(Cx, Texte, I, J0, J) ), Changees),
        compte_represente(FsS, NS), compte_represente(FsA, NA),
        length(Ids, NT),
        % l'option n'ajoute jamais de `represente` : contrôle
        findall(I, ( member(I, Ids), portee(FsS, I, PS), portee(FsA, I, PA), PS \== represente, PA == represente ), Ajoutees),
        % les assertions avec et sans ont les mêmes identifiants et le même reste que les portées
        exclude(est_portee, FsS, RS), exclude(est_portee, FsA, RA),
        ( RS == RA -> Reste = identique ; Reste = different ),
        J = _{id: Id, etat: ok, appliquee: Appl, n_assertions: NT, represente_sans: NS, represente_avec: NA, changees: Changees,
              ajoutees: Ajoutees, reste_identique: Reste}
    ;   Res = sans_figure -> J = _{id: Id, etat: sans_figure}
    ;   Res = erreur(Msg) -> J = _{id: Id, etat: erreur, message: Msg}
    ),
    json_write_dict(Out, J, [width(0)]), nl(Out), flush_output(Out).

% ---------------------------------------------------------------------------------------------------------------------------------
% mode xdesc

mode_xdesc(Jeu, Sortie) :-
    setup_call_cleanup(open(Jeu, read, S, [encoding(utf8)]), lire_termes(S), close(S)),
    setup_call_cleanup(open(Sortie, write, Out, [encoding(utf8)]),
                       forall(x_desc:phrase(Id, L, T, Classe, Mq), ligne_xdesc(Out, Id, L, T, Classe, Mq)), close(Out)).

lire_termes(S) :-
    read_term(S, T, []),
    (   T == end_of_file -> true
    ;   ( T = (:- _) -> true ; assertz(x_desc:T) ),
        lire_termes(S)
    ).

ligne_xdesc(Out, Id, L, T, Classe, Mq) :-
    atom_string(Id, IdS), atom_string(L, LS),
    D = _{id: IdS, texte: T, langue: LS, genre: "description"},
    lire_doc(D, Res),
    (   Res = ok(Texte, Appl, FsS, FsA, _)
    ->  ids_de_toutes(FsS, Ids), length(Ids, NT),
        compte_represente(FsS, NS), compte_represente(FsA, NA),
        findall(I, ( member(I, Ids), portee(FsS, I, PS), portee(FsA, I, PA), PS \== PA ), Chg0), length(Chg0, NChg),
        findall(J, ( member(I, Chg0), assertion_json(Texte, FsS, FsA, I, J) ), Changees),
        dans_portee(Id, Classe, Texte, FsS, FsA, Portee),
        gardes(Id, Classe, FsS, FsA, Gardes),
        J2 = _{id: IdS, langue: LS, classe: Classe, marqueur: Mq, texte: Texte, etat: ok, appliquee: Appl, n_assertions: NT,
               represente_sans: NS, represente_avec: NA, n_changees: NChg, changees: Changees, portee: Portee, gardes: Gardes}
    ;   Res = erreur(Msg) -> J2 = _{id: IdS, classe: Classe, etat: erreur, message: Msg}
    ;   J2 = _{id: IdS, classe: Classe, etat: sans_figure}
    ),
    json_write_dict(Out, J2, [width(0)]), nl(Out), flush_output(Out).

% la portée d'un marqueur (phrases marquées) : les assertions dedans, leur portée / modalité, sans et avec
dans_portee(Id, marquee, Texte, FsS, FsA, J) :-
    x_desc:marquee(Id, _, Subs, _, _), !,
    maplist(aide_r:sous_chaine_span(Texte), Subs, Spans),
    aide_r:ids_dans_portee(FsS, Spans, Dedans, _),
    % identifiants des assertions : identiques avec et sans (contrôlé par reste_identique en mode docs ; ici, on lit chaque côté)
    aide_r:ids_dans_portee(FsA, Spans, DedansA, _),
    compte_ra(FsS, Dedans, RS, AS), compte_ra(FsA, DedansA, RA, AA),
    length(Dedans, ND), length(DedansA, NDA),
    J = _{n_dans_portee_sans: ND, n_dans_portee_avec: NDA, represente_sans: RS, represente_avec: RA,
          represente_affirme_sans: AS, represente_affirme_avec: AA}.
dans_portee(_, _, _, _, _, null).

compte_ra(Fs, Ids, NR, NRA) :-
    include(a_portee(Fs, represente), Ids, R), length(R, NR),
    include(a_modalite(Fs, affirme), R, RA), length(RA, NRA).
a_portee(Fs, P, I) :- memberchk(portee(I, P), Fs).
a_modalite(Fs, M, I) :- memberchk(modalite(I, M), Fs).

% contre-exemples : chaque lemme à garder garde sa portée attendue (comme probleme_contre/5 de test_d_r_recit.pl), sans et avec
gardes(Id, contre_exemple, FsS, FsA, J) :-
    x_desc:contre(Id, _, Gardes, Sources), !,
    findall(G, ( member(Var-Portee, Gardes), garde(FsS, FsA, Var, Portee, G) ), Gs),
    findall(G, ( member(Var, Sources), source_ok(FsS, FsA, Var, G) ), Ss),
    J = _{gardes: Gs, sources: Ss}.
gardes(_, _, _, _, null).

garde(FsS, FsA, Var, Portee, _{lemme: LV, portee_attendue: Portee, ok_sans: OS, ok_avec: OA, portees_sans: PS, portees_avec: PA}) :-
    term_string(Var, LV),
    portees_du_lemme(FsS, Var, PS), portees_du_lemme(FsA, Var, PA),
    ( memberchk(Portee, PS) -> OS = true ; OS = false ),
    ( memberchk(Portee, PA) -> OA = true ; OA = false ).
source_ok(FsS, FsA, Var, _{lemme: LV, tous_source_sans: OS, tous_source_avec: OA}) :-
    term_string(Var, LV),
    portees_du_lemme(FsS, Var, PS), portees_du_lemme(FsA, Var, PA),
    ( PS \== [], forall(member(P, PS), P == source) -> OS = true ; OS = false ),
    ( PA \== [], forall(member(P, PA), P == source) -> OA = true ; OA = false ).

portees_du_lemme(Fs, Var, Ps) :-
    aide_r:lemme_ids(Fs, Var, Ids),
    findall(P, ( member(A, Ids), portee(Fs, A, P) ), Ps).

% ---------------------------------------------------------------------------------------------------------------------------------
% le prédicat de la proposition d'une assertion changée : on refait les premières étapes de interpretation:interpreter/8 (jetons, entités, faits,
% qualification : celles d'avant l'ancrage), puis on interroge les prédicats internes de la section « Le passé narratif » (pn_predicat_de/4,
% pn_formes_finies/3, pn_assertion_au_passe/4). Rien n'est modifié ; c'est une lecture du même calcul, pour dire LA proposition qui a causé le changement.
:- dynamic pre_calcul/2.
pre_calcul_de(ctx(Phrases, Langue, Os), Texte, pc(Ts, Ents, Fs10)) :-
    (   pre_calcul(Texte, X) -> X = pc(Ts, Ents, Fs10)
    ;   b_setval(interpretation_langue, Langue), b_setval(interpretation_options, Os),
        interpretation:jetons(Phrases, Ts), interpretation:entites(Ts, Ents),
        findall(F, interpretation:fait(Ts, Ents, F), Fs000), sort(Fs000, Fs00),
        maplist(interpretation:nom_du_texte(Texte), Fs00, Fs01),
        interpretation:identifiants_uniques(Fs01, Fs0),
        interpretation:qualifier(Ts, Ents, Fs0, Fs10),
        retractall(pre_calcul(Texte, _)), assertz(pre_calcul(Texte, pc(Ts, Ents, Fs10)))
    ).

ajouter_predicat(Cx, Texte, Id, J0, J) :-
    pre_calcul_de(Cx, Texte, pc(Ts, Ents, Fs10)),
    (   catch(( interpretation:jeton_de_assertion(Ts, Ents, Fs10, Id, T),
                interpretation:pn_predicat_de(Ts, T, [], P) ), _, fail)
    ->  P = t(S, I, Fo, L, C, Tr, _, R, _, _),
        interpretation:pn_formes_finies(Ts, P, Fins),
        findall(_{forme: FoF, rel: RF, traits: TrF},
                ( member(t(_, _, FoF, _, _, TrF0, _, RF, _, _), Fins), term_string(TrF0, TrF) ), FinsJ),
        term_string(Tr, TrS),
        (   interpretation:pn_assertion_au_passe(Ts, Ents, Fs10, Id) -> Verif = true ; Verif = false ),
        t(_, _, _, _, _, _, H0, _, _, _) = P,
        (   FinsJ == [] -> gouverneurs(Ts, S, H0, [], Chaine) ; Chaine = [] ),
        Pred = _{phrase: S, jeton: I, forme: Fo, lemme: L, cat: C, rel: R, traits: TrS, formes_finies: FinsJ, au_passe_recalcule: Verif,
                 gouverneurs_si_sans_forme_finie: Chaine}
    ;   Pred = null
    ),
    J = J0.put(predicat, Pred).

% la chaîne des gouverneurs d'un prédicat sans forme finie propre (l'héritage xcomp/conj de pn_clause_passee/2) : [_{forme, rel, formes_finies}], jusqu'au premier qui a une forme finie
gouverneurs(Ts, S, H, Vus, Chaine) :-
    (   H > 0, \+ memberchk(H, Vus), interpretation:jeton(Ts, S, H, G)
    ->  G = t(_, _, Fo, _, _, _, H1, R, _, _),
        interpretation:pn_formes_finies(Ts, G, Fins),
        findall(_{forme: FoF, rel: RF, traits: TrF}, ( member(t(_, _, FoF, _, _, TrF0, _, RF, _, _), Fins), term_string(TrF0, TrF) ), FinsJ),
        Chaine = [_{forme: Fo, rel: R, formes_finies: FinsJ}|Reste],
        (   FinsJ == [] -> gouverneurs(Ts, S, H1, [H|Vus], Reste) ; Reste = [] )
    ;   Chaine = []
    ).
