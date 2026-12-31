/*  Lot D-r (docs/CHANTIER_R.md, § 4.2, Q-R13 (a)) : le récit rapporté. Tests d'acceptation R1 à R3, écrits d'après la seule spécification, avant
    et indépendamment de l'implémentation. R4 (mesure sur le banc R) n'est pas un test de ce fichier.

    SPÉCIFICATION (fait foi) : docs/CHANTIER_R.md, § 4.2 (points 1 à 5 ; critères R1 à R3), lue avec § 1 et § 2 ; docs/ASSERTIONS.md pour les
    termes (portee/2, modalite/2, enonciateur/2, entite/3, evenement/3, nom/4...). Les valeurs attendues ne viennent d'aucune sortie du moteur.

    INTERFACES employées (fixées par le contrat) :
      oedipamaas:assertions_de_figure(+Base, +Doc, -Fs) : les assertions validées que le chemin du noyau passe au codage (Doc : celui de lire_entree/3) ;
      la commande (oedipamaas/socle/commande.pl, option de lot, sortie JSONL) pour R2 (codes) et R3 (sortie).
    Ce qui manque tant que le lot n'est pas implémenté (assertions_de_figure/3) fait échouer les tests avec l'erreur d'existence : c'est attendu.

    CRITÈRES ET TESTS
      R1  (jeu X-desc, donnees_d_r/x_desc.pl, empreinte dans EMPREINTE ; 35 phrases marquées, 11 contre-exemples, 10 phrases non marquées)
          jeu_fige, jeu_couverture                : le jeu est celui qui a été figé et il couvre ce que R1 exige (comptes, langues, chaque marqueur de M) ;
          r1_zero_represente_dans_la_portee       : 0 assertion de portée `represente` dans la portée d'un marqueur (genre description) ;
          r1_portee_source_et_enonciateur_cite    : § 4.2 point 3 : dans la portée, portee source, enonciateur cite(X), ou cite(recit_non_nomme) sans source nommée ;
          r1_lemmes_interdits_non_represente      : les référents et événements annoncés par le jeu ne sont pas `represente` (lecture par lemme) ;
          r1_contre_exemples_gardent_leur_lecture : les contre-exemples gardent leur lecture (dont les trois que la spécification impose) ;
          r1_tous_les_genres                      : point 4 : actif pour tous les genres (inconnu, et un échantillon en notice, cartel, savant) ;
          r1_phrases_non_marquees_comptees        : compte et affiche, SANS seuil, les phrases non marquées lues en figure (hors garantie).
      R2  r2_sondes_portee, r2_sondes_codes     : S09, S12, S13 : aucune assertion `represente` dans la portée ; aucun code ≥ conditionnel tiré de la portée
                                                  (les preuves ne s'appuient sur aucun référent de la portée) ; un contrôle négatif montre que la mesure voit des appuis.
      R3  r3_assertions_identiques, r3_sortie_identique : sans marqueur de M, mêmes assertions et même sortie qu'avant le lot (références figées sur e0935dc).

    LECTURE DE LA SPÉCIFICATION (ambiguïtés relevées, voir le rapport de l'agent) :
      (1) La portée syntaxique (§ 4.2 point 2) liste « la tête gouvernée et ses dépendants xcomp, ccomp, advcl » : le test lit la portée comme la
          PROPOSITION gouvernée, arguments (sujet, objet, obliques) compris, puisque le point 3 parle de « référents introduits seulement dans la portée ».
      (2) « 0 assertion affirme/represente » : le critère testé est portee ≠ represente (une assertion n'appuie rien sans `represente`, ASSERTIONS.md,
          « Prémisse admissible ») ; la modalité n'est pas exigée autre qu'affirme.
      (3) Le marqueur lui-même (le syntagme « selon la Genèse ») et sa source X ne sont PAS dans la portée : leurs assertions ne sont pas contrôlées.
      (4) « aucun code ≥ conditionnel » : statut ∈ {etabli, etablissable, candidat, conditionnel, conditionnel_par_derivation} (docs/USAGES_SORTIE.md, règle 3).

    PRÉREQUIS : OEDIPAMAAS_BASE (la base compilée ; pour la COMMANDE, avec requetes_index.pl), OEDIPAMAAS_UDPIPE, OEDIPAMAAS_MODELES, swipl. Un prérequis absent est un
    saut déclaré sur la sortie d'erreur ; avec OEDIPAMAAS_CI_CHAINE=1 c'est un échec. Une chaîne de base périmée est refusée par la commande (code 2) sauf
    OEDIPAMAAS_INDEX_PERIME=accepter dans l'environnement (ce fichier ne la pose que pour la commande sur la base des références, aide_ref_1912.pl).
    R3 (sortie identique) tourne sur la base des références, désignée par OEDIPAMAAS_BASE_REF_1912, avec la liste FERMÉE des changements admis depuis la
    1.4 (aide_ref_1912.pl) ; les autres critères tournent sur OEDIPAMAAS_BASE.  */
:- use_module(aide_r).
:- use_module(aide_ref_1912).
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module('../../oedipamaas/socle/protocole', []).
:- use_module(library(plunit)).
:- use_module(library(json)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(readutil)).
:- use_module(library(yall)).
:- encoding(utf8).

:- set_test_options([output(always)]).

:- prolog_load_context(directory, D), asserta(dossier_des_tests(D)).
donnees(F, P) :- dossier_des_tests(D), directory_file_path(D, 'donnees_d_r', DD), directory_file_path(DD, F, P).

lecteur_ou_saut :- aide_r:chaine_ou_saut('test_d_r_recit', lecteur).
commande_ou_saut :- aide_r:commande_ou_saut('test_d_r_recit', commande).

% ------------------------------------------------------------------------------------------------------------------
% le jeu X-desc : chargé dans le module x_desc (des faits, jamais exécutés)

:- dynamic jeu_charge/0.
:- dynamic x_desc:phrase/5, x_desc:marquee/5, x_desc:contre/4, x_desc:marqueur/3.

charger_jeu :- jeu_charge, !.
charger_jeu :-
    donnees('x_desc.pl', F),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_termes(S), close(S)),
    assertz(jeu_charge).
lire_termes(S) :-
    read_term(S, T, []),
    (   T == end_of_file -> true
    ;   ( T = (:- _) -> true ; assertz(x_desc:T) ),
        lire_termes(S)
    ).

phrases_de(Classe, Ps) :- charger_jeu, findall(p(Id, L, T, M), x_desc:phrase(Id, L, T, Classe, M), Ps).

% ------------------------------------------------------------------------------------------------------------------
% la lecture : oedipamaas:assertions_de_figure/3, mémoïsée par (identifiant, genre, strict)

:- dynamic lu/4.

% lire(+Cle, +Langue, +Genre, +Texte, +Strict, -Fs) : Genre : atome, ou `aucun` (document sans genre) ; Strict : true | false | aucun
lire(Cle, _, Genre, _, Strict, Fs) :- lu(Cle, Genre, Strict, Fs0), !, Fs = Fs0.
lire(Cle, Langue, Genre, Texte, Strict, Fs) :-
    base(B),
    aide_r:doc_de_figure(Cle, Langue, Genre, Texte, Strict, Doc),
    oedipamaas:assertions_de_figure(B, Doc, Fs),
    assertz(lu(Cle, Genre, Strict, Fs)).

lire_phrase(Id, Genre, Fs) :- charger_jeu, x_desc:phrase(Id, L, T, _, _), lire(Id, L, Genre, T, aucun, Fs).

est_represente(Fs, A) :- aide_r:portee_de(Fs, A, represente).
dans(Liste, X) :- memberchk(X, Liste).
span_de(T, S, Sp) :- aide_r:sous_chaine_span(T, S, Sp).
compte_positif(_-N) :- N > 0.
json_ligne(L, D) :- atom_json_dict(L, D, []).

% la portée d'une phrase marquée : les spans de ses sous-chaînes, et celui du marqueur
spans_de(T, Subs, Spans) :- maplist(span_de(T), Subs, Spans).

% dans_la_portee(+Id, +Fs, -Dedans) : les identifiants des assertions de la portée de la phrase marquée Id
dans_la_portee(Id, Fs, Dedans) :-
    x_desc:phrase(Id, _, T, _, _), x_desc:marquee(Id, _, Subs, _, _),
    spans_de(T, Subs, Spans),
    aide_r:ids_dans_portee(Fs, Spans, Dedans, _).

% ------------------------------------------------------------------------------------------------------------------
% R1, le jeu

:- begin_tests(d_r_jeu).

test(jeu_fige) :-
    charger_jeu,
    donnees('x_desc.pl', F), donnees('sondes_s09_s12_s13.jsonl', S), donnees('EMPREINTE', E),
    exists_file(E),
    aide_r:empreinte_fichier(F, H1), aide_r:empreinte_fichier(S, H2),
    read_file_to_string(E, Texte, [encoding(utf8)]),
    split_string(Texte, "\n", " \r", Ls0), exclude(==(""), Ls0, Ls),
    findall(H-N, ( member(L, Ls), sub_string(L, 0, 64, _, H), sub_string(L, 64, _, 0, N0), split_string(N0, "", " ", [N]), N \== "" ), Paires),
    atom_string(H1, H1S), atom_string(H2, H2S),
    (   memberchk(H1S-"x_desc.pl", Paires), memberchk(H2S-"sondes_s09_s12_s13.jsonl", Paires) -> true
    ;   format(user_error, "  le jeu a changé depuis son empreinte : x_desc.pl ~w, sondes ~w, EMPREINTE ~w~n", [H1, H2, Paires]), fail ).

test(jeu_couverture) :-
    charger_jeu,
    findall(Id, x_desc:phrase(Id, _, _, marquee, _), Ms), length(Ms, NM), assertion(NM >= 30),
    findall(Id, x_desc:phrase(Id, _, _, contre_exemple, _), Cs), length(Cs, NC), assertion(NC >= 10),
    findall(Id, x_desc:phrase(Id, _, _, non_marquee, _), Ns), length(Ns, NN), assertion(NN >= 10),
    % fr et en parmi les marquées
    forall(member(L, [fr, en]), assertion(( x_desc:phrase(_, L, _, marquee, _) ))),
    % chaque marqueur de la liste M (§ 4.2 point 1) a au moins une phrase marquée
    forall(x_desc:marqueur(M, _, _), assertion(( x_desc:phrase(_, _, _, marquee, M) ))),
    % les trois contre-exemples que la spécification impose
    forall(member(Sous, ["gravure d'après Rubens", "selon un axe diagonal", "According to the inscription"]),
           assertion(( x_desc:phrase(_, _, T, contre_exemple, _), sub_string(T, _, _, _, Sous) ))),
    % chaque phrase marquée : le marqueur et la portée sont dans le texte, sans recouvrement
    forall(x_desc:marquee(Id, Mq, Subs, Src, Int),
           (   x_desc:phrase(Id, _, T, marquee, _),
               assertion(aide_r:sous_chaine_span(T, Mq, _)),
               aide_r:sous_chaine_span(T, Mq, MB-ME),
               forall(member(Sub, Subs),
                      (   assertion(aide_r:sous_chaine_span(T, Sub, _)),
                          aide_r:sous_chaine_span(T, Sub, B-E),
                          assertion(( E =< MB ; B >= ME )) )),
               assertion(memberchk(Src, [nomme, non_nomme, incertain])),
               assertion(Int \== []) )).

:- end_tests(d_r_jeu).

% ------------------------------------------------------------------------------------------------------------------
% R1

:- begin_tests(d_r_r1, [condition(lecteur_ou_saut)]).

% R1 : 0 assertion `represente` dans la portée d'un marqueur
test(r1_zero_represente_dans_la_portee) :-
    phrases_de(marquee, Ps),
    findall(Id-Ids, ( member(p(Id, _, _, _), Ps), lire_phrase(Id, description, Fs), dans_la_portee(Id, Fs, Dedans),
                      include(est_represente(Fs), Dedans, Ids), Ids \== [] ), Viol),
    length(Ps, N), length(Viol, NV),
    format(user_error, "  R1 : ~w phrases marquées, ~w avec au moins une assertion `represente` dans la portée : ~w~n", [N, NV, Viol]),
    assertion(Viol == []).

% § 4.2 point 3 : portee source et enonciateur cite(X) dans la portée ; cite(recit_non_nomme) sans source nommée ; la portée n'est pas vide
test(r1_portee_source_et_enonciateur_cite) :-
    phrases_de(marquee, Ps),
    findall(Pb, ( member(p(Id, _, _, _), Ps), lire_phrase(Id, description, Fs), dans_la_portee(Id, Fs, Dedans),
                  x_desc:marquee(Id, _, _, Src, _), probleme_source(Id, Fs, Dedans, Src, Pb) ), Pbs),
    (   Pbs == [] -> true ; forall(member(P, Pbs), format(user_error, "  écart : ~p~n", [P])) ),
    assertion(Pbs == []).

probleme_source(Id, _, [], _, vide(Id)) :- !.
probleme_source(Id, Fs, Dedans, Src, Pb) :-
    member(A, Dedans),
    (   \+ aide_r:portee_de(Fs, A, source) -> aide_r:portee_de(Fs, A, P), Pb = pas_source(Id, A, P)
    ;   \+ aide_r:enonciateur_de(Fs, A, cite(_)) -> ( aide_r:enonciateur_de(Fs, A, E) -> true ; E = aucun ), Pb = pas_cite(Id, A, E)
    ;   Src == non_nomme, \+ aide_r:enonciateur_de(Fs, A, cite(recit_non_nomme)) -> aide_r:enonciateur_de(Fs, A, E), Pb = devrait_etre_recit_non_nomme(Id, A, E)
    ;   Src == nomme, aide_r:enonciateur_de(Fs, A, cite(recit_non_nomme)) -> Pb = source_nommee_perdue(Id, A)
    ).

% lecture par lemme : les référents et événements que le jeu annonce ne sont pas `represente` (où qu'ils soient dans la phrase)
test(r1_lemmes_interdits_non_represente) :-
    phrases_de(marquee, Ps),
    findall(Id-Var-A, ( member(p(Id, _, _, _), Ps), lire_phrase(Id, description, Fs), x_desc:marquee(Id, _, _, _, Int),
                        member(Var, Int), aide_r:lemme_ids(Fs, Var, Ids), member(A, Ids), aide_r:portee_de(Fs, A, represente) ), Viol),
    findall(Id-Var, ( member(p(Id, _, _, _), Ps), lire_phrase(Id, description, Fs), x_desc:marquee(Id, _, _, _, Int),
                      member(Var, Int), aide_r:lemme_ids(Fs, Var, []) ), Absents),
    findall(Id-Var, ( member(p(Id, _, _, _), Ps), x_desc:marquee(Id, _, _, _, Int), member(Var, Int) ), Tous),
    length(Absents, NA), length(Tous, NT),
    format(user_error, "  R1 lemmes : ~w groupes de lemmes attendus, ~w non retrouvés par le lecteur (hors garantie de ce test) : ~w~n", [NT, NA, Absents]),
    (   Viol == [] -> true ; forall(member(V, Viol), format(user_error, "  écart (lemme `represente`) : ~p~n", [V])) ),
    assertion(Viol == []),
    assertion(NA < NT).         % non vacuité : au moins un lemme annoncé a été retrouvé

% les contre-exemples gardent leur lecture
test(r1_contre_exemples_gardent_leur_lecture) :-
    charger_jeu,
    findall(Pb, ( x_desc:contre(Id, _, Gardes, Sources), lire_phrase(Id, description, Fs), probleme_contre(Id, Fs, Gardes, Sources, Pb) ), Pbs),
    (   Pbs == [] -> true ; forall(member(P, Pbs), format(user_error, "  écart : ~p~n", [P])) ),
    assertion(Pbs == []).

probleme_contre(Id, Fs, Gardes, _, Pb) :-
    member(Var-Portee, Gardes),
    aide_r:lemme_ids(Fs, Var, Ids),
    (   Ids == [] -> Pb = lemme_absent(Id, Var)
    ;   findall(P, ( member(A, Ids), aide_r:portee_de(Fs, A, P) ), Ps),
        \+ memberchk(Portee, Ps), Pb = lecture_perdue(Id, Var, attendu(Portee), lu(Ps))
    ).
probleme_contre(Id, Fs, _, Sources, Pb) :-
    member(Var, Sources),
    aide_r:lemme_ids(Fs, Var, Ids),
    (   Ids == [] -> Pb = source_absente(Id, Var)
    ;   member(A, Ids), aide_r:portee_de(Fs, A, P), P \== source, Pb = pas_source(Id, Var, A, P)
    ).

% point 4 : pour tous les genres
test(r1_tous_les_genres) :-
    phrases_de(marquee, Ps),
    % genre inconnu, hors mode strict : lu comme une description (docs/CHANTIER_R.md § 4.1 point 3) : même critère que r1_zero_represente_dans_la_portee
    findall(Id-Ids, ( member(p(Id, _, _, _), Ps), lire_phrase(Id, inconnu, Fs), dans_la_portee(Id, Fs, Dedans),
                      include(est_represente(Fs), Dedans, Ids), Ids \== [] ), VInc),
    % un échantillon (une phrase par marqueur) dans les genres non descriptifs : rien de `represente` dans la portée
    findall(Id, ( x_desc:marqueur(M, _, _), once(x_desc:phrase(Id, _, _, marquee, M)) ), Echantillon),
    findall(G-Id-Ids, ( member(G, [notice, cartel, savant]), member(Id, Echantillon), lire_phrase(Id, G, Fs), dans_la_portee(Id, Fs, Dedans),
                        include(est_represente(Fs), Dedans, Ids), Ids \== [] ), VNd),
    (   VInc == [] -> true ; format(user_error, "  écart (inconnu) : ~p~n", [VInc]) ),
    (   VNd == [] -> true ; format(user_error, "  écart (genres non descriptifs) : ~p~n", [VNd]) ),
    assertion(VInc == []), assertion(VNd == []).

% hors garantie : les phrases à récit non marqué lues en figure, comptées et affichées, sans seuil
test(r1_phrases_non_marquees_comptees) :-
    phrases_de(non_marquee, Ps),
    findall(Id-Lu, ( member(p(Id, _, _, _), Ps), lire_phrase(Id, description, Fs),
                     ids_figures(Fs, Figures), length(Figures, Lu) ), Comptes),
    include(compte_positif, Comptes, Lues), length(Lues, NL), length(Ps, N),
    format(user_error, "  R1 (hors garantie, sans seuil) : ~w phrases non marquées sur ~w sont lues en figure (assertion `represente`) : ~w~n", [NL, N, Comptes]),
    assertion(length(Comptes, N)).

ids_figures(Fs, Ids) :-
    aide_r:ids_de_toutes_les_assertions(Fs, Tous),
    include(est_represente(Fs), Tous, Ids).

:- end_tests(d_r_r1).

% ------------------------------------------------------------------------------------------------------------------
% R2 : les sondes S09, S12, S13

sonde(Id, Doc) :-
    donnees('sondes_s09_s12_s13.jsonl', F),
    read_file_to_string(F, T, [encoding(utf8)]), split_string(T, "\n", "\r", Ls0), exclude(==(""), Ls0, Ls),
    member(L, Ls), atom_json_dict(L, Doc, []), get_dict(id, Doc, IdS), atom_string(Id, IdS).

% la portée et le marqueur de chaque sonde (la proposition rapportée, arguments compris ; le marqueur et sa source X sont hors portée)
sonde_portee('S09', "Dans l'histoire d'Abraham", ["un bélier est sacrifié à la place d'Isaac"]).
sonde_portee('S12', "In the biblical story", ["a ram caught in a thicket was sacrificed instead of Isaac"]).
sonde_portee('S13', "Selon la Genèse", ["Dieu ordonne à Abraham de sacrifier Isaac"]).

% la même proposition sans marqueur de M : le contrôle négatif
sonde_temoin('S09', "Un bélier est sacrifié à la place d'Isaac.").
sonde_temoin('S12', "A ram caught in a thicket was sacrificed instead of Isaac.").
sonde_temoin('S13', "Dieu ordonne à Abraham de sacrifier Isaac.").

lire_sonde(Id, Fs) :-
    sonde(Id, Doc), get_dict(texte, Doc, T), get_dict(langue, Doc, L),
    lire(Id, L, aucun, T, aucun, Fs).

ids_de_la_portee_sonde(Id, Fs, Dedans) :-
    sonde(Id, Doc), get_dict(texte, Doc, T), sonde_portee(Id, _, Subs),
    spans_de(T, Subs, Spans), aide_r:ids_dans_portee(Fs, Spans, Dedans, _).

:- begin_tests(d_r_r2, [condition(lecteur_ou_saut)]).

test(r2_sondes_portee, [forall(member(Id, ['S09', 'S12', 'S13']))]) :-
    lire_sonde(Id, Fs), ids_de_la_portee_sonde(Id, Fs, Dedans),
    assertion(Dedans \== []),
    include(est_represente(Fs), Dedans, Viol),
    (   Viol == [] -> true ; format(user_error, "  écart : ~w : ~w `represente` dans la portée~n", [Id, Viol]) ),
    assertion(Viol == []).

:- end_tests(d_r_r2).

:- begin_tests(d_r_r2_codes, [condition(commande_ou_saut)]).

statuts_de_code([etabli, etablissable, candidat, conditionnel, conditionnel_par_derivation]).

% les référents (identifiants d'assertions) des preuves d'un code
referents_du_code(Code, Rs) :-
    findall(R, ( get_dict(satisfaction, Code, Sat), get_dict(preuves, Sat, Ps), is_list(Ps), member(P, Ps), get_dict(referents, P, Refs), is_dict(Refs),
                 get_dict(_, Refs, V), atom_string(R, V) ), Rs0),
    sort(Rs0, Rs).

code_dans_statuts(Code) :-
    get_dict(satisfaction, Code, Sat), get_dict(statut, Sat, S0), atom_string(S, S0), statuts_de_code(Ss), memberchk(S, Ss).

:- dynamic lot_sondes/1.
sorties_sondes(Sorties) :- lot_sondes(Sorties), !.
sorties_sondes(Sorties) :-
    findall(Doc, sonde(_, Doc), Docs0),
    findall(_{id: IdT, texte: T, langue: L}, ( sonde(Id, D), get_dict(langue, D, L), sonde_temoin(Id, T), atom_concat(Id, '_temoin', IdT) ), Docs1),
    append(Docs0, Docs1, Docs),
    aide_r:lot_fichier_exit(Docs, [], [], Exit, Sorties, _, Err, _),
    (   Exit == 0 -> true ; format(user_error, "  la commande a rendu le code ~w : ~s~n", [Exit, Err]), throw(error(commande_en_echec(Exit), _)) ),
    assertz(lot_sondes(Sorties)).

% R2 : aucun code ≥ conditionnel tiré de la portée : aucune preuve d'un tel code ne s'appuie sur un référent de la portée
test(r2_sondes_codes, [forall(member(Id, ['S09', 'S12', 'S13']))]) :-
    sorties_sondes(Sorties), atom_string(Id, IdS), memberchk_doc(Sorties, IdS, S),
    lire_sonde(Id, Fs), ids_de_la_portee_sonde(Id, Fs, Dedans),
    get_dict(codes, S, Codes),
    findall(N-Rs, ( member(C, Codes), code_dans_statuts(C), referents_du_code(C, Rs0), include(dans(Dedans), Rs0, Rs), Rs \== [],
                    get_dict(notation, C, N) ), Viol),
    (   Viol == [] -> true ; format(user_error, "  écart : ~w : codes tirés de la portée : ~w~n", [Id, Viol]) ),
    assertion(Viol == []).

% contrôle négatif : sans marqueur de M, la même proposition donne des codes appuyés sur ses référents (la mesure voit des appuis)
test(r2_controle_la_mesure_voit_des_appuis, [forall(member(Id, ['S09', 'S12', 'S13']))]) :-
    sorties_sondes(Sorties), atom_concat(Id, '_temoin', IdT), atom_string(IdT, IdTS), memberchk_doc(Sorties, IdTS, S),
    get_dict(codes, S, Codes),
    findall(N, ( member(C, Codes), code_dans_statuts(C), referents_du_code(C, Rs), Rs \== [], get_dict(notation, C, N) ), Appuyes),
    assertion(Appuyes \== []).

memberchk_doc(Sorties, IdS, S) :- member(S, Sorties), get_dict(document, S, IdS), !.

:- end_tests(d_r_r2_codes).

% ------------------------------------------------------------------------------------------------------------------
% R3 : sans marqueur de M, la même sortie qu'avant le lot, hors versions

:- begin_tests(d_r_r3, [condition(lecteur_ou_saut)]).

% les assertions : celles du lecteur d'avant (donnees_d_r/ref_pre_lot.pl, figées sur e0935dc par figer_references.pl), phrases sans marqueur de M
test(r3_assertions_identiques) :-
    donnees('ref_pre_lot.pl', F),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_refs(S, Refs), close(S)),
    assertion(Refs \== []),
    findall(Id, ( member(ref(Id, Fs0), Refs), charger_jeu, x_desc:phrase(Id, L, T, _, _),
                  lire(Id, L, description, T, aucun, Fs), msort(Fs, A), msort(Fs0, B), A \== B ), Differents),
    length(Refs, N),
    (   Differents == [] -> true ; format(user_error, "  écart : ~w phrases sur ~w n'ont plus les assertions d'avant le lot : ~w~n", [Differents, N, Differents]) ),
    assertion(Differents == []).

lire_refs(S, Refs) :-
    read_term(S, T, []),
    (   T == end_of_file -> Refs = []
    ;   T = ref(_, _) -> Refs = [T|R], lire_refs(S, R)
    ;   lire_refs(S, Refs) ).

:- end_tests(d_r_r3).


:- begin_tests(d_r_r3_commande, [condition(commande_ou_saut)]).

% la sortie : les empreintes champ par champ de la commande sur r3.entree.jsonl, avant le lot (r3.attendu_e0935dc.pl), hors protocole, couts_ms, lecture
% et versions.regles ; les sous-champs de `versions` ajoutés par le lot (l'empreinte de la liste M, § 4.2 point 4) sont tolérés et affichés
test(r3_sortie_identique) :-
    r3_lot_ref(Sorties, Attendu),
    assertion(length(Sorties, 14)),
    findall(Pb, ( member(Sortie, Sorties), comparer_ref_1912(Sortie, Attendu, Pb) ), Pbs),
    (   Pbs == [] -> true ; forall(member(P, Pbs), format(user_error, "  écart : ~p~n", [P])) ),
    assertion(Pbs == []).
% témoin : un changement hors de la liste fermée sur une ligne réelle fait sortir `codes` en écart
test(r3_temoin_sur_la_sortie) :-
    r3_lot_ref(Sorties, Attendu),
    member(S, Sorties), S.codes = [C|Cs], !,
    get_dict(document, S, Id),
    assertion(\+ comparer_ref_1912(S, Attendu, champ_different(Id, codes))),
    assertion(comparer_ref_1912(S.put(codes, [C.put(champ_invente, "x")|Cs]), Attendu, champ_different(Id, codes))).

% la commande sur r3.entree.jsonl et la base des références
r3_lot_ref(Sorties, Attendu) :-
    donnees('r3.entree.jsonl', E), donnees('r3.attendu_e0935dc.pl', A),
    read_file_to_string(E, T, [encoding(utf8)]), split_string(T, "\n", "\r", Ls0), exclude(==(""), Ls0, Ls),
    maplist(json_ligne, Ls, Docs),
    lot_sur_base_ref(r3_ref, Docs, Exit, Sorties, Err),
    (   Exit == 0 -> true ; format(user_error, "  la commande a rendu le code ~w : ~s~n", [Exit, Err]), throw(error(commande_en_echec(Exit), _)) ),
    aide_r:lire_attendu_fichier(A, Attendu).


:- end_tests(d_r_r3_commande).
