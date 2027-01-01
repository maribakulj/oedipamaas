/*  L'étiquette d'appui : docs/ETIQUETTE_APPUI.md 1.3, option `etiquettes` de OEDIPAMAAS_SURETE. Tests écrits d'après la
    seule spécification, par un autre agent que l'implémenteur. Aucune valeur attendue ne vient d'une sortie du moteur.
    Phrases construites (donnees_portee/cas_etiquettes.pl).

    INTERFACE. Tout passe par la commande (socle/commande.pl) et son document JSON : `satisfaction.preuves[].temoins[]`
    (champ `perimetre`), `codes[].perimetre_appui`, `versions.reglages.surete` ; le validateur protocole:valider_sortie/2.
    Deux exceptions sans autre voie : les classes `autoportrait` et `portrait` (figuration_lexique:classe_figuration/2,
    nommées au § 2) et le lecteur (interpretation:interpreter/8, comme test_discours) pour « sans l'option » et les
    ressources absentes.

    CE QUE LES TESTS LISENT DANS LA SPÉCIFICATION
      - l'étiquette d'un mot se lit sur ses témoins d'entité, de nom/4 et de propriété, de portée « represente », non niés ;
      - « regles » d'un code : les règles nommées y sont ; une règle D3 voisine peut s'y ajouter (un nom peut relever de
        plusieurs), mais pas D3-d quand D3-a ou D3-b s'appliquent (§ 3) ; la règle E s'ajoute à la règle D qu'elle
        corrige (D2 sous E-sujet, D3-b ou D3-d sous E-pluriel, D3-a ou D3-d sous E-sens) ; les doutes se cumulent ;
      - « les mêmes assertions » que D2 à D4 : est étiquetée l'assertion que l'option `discours` retire, et elle seule.

    NON TESTÉ : « montre le modèle comme l'artiste » (l'analyseur rattache « comme l'artiste » au nom) ; un signe sous négation ; « X is not a painter »
    (« mention » est accepté) ; le conflit en français (aucun mot trouvé) ;
    « une assertion niée n'a pas d'étiquette » : une assertion niée n'entre dans aucune preuve, elle ne se voit donc pas dans
    le JSON (seuls l'invariant « aucun témoin nié étiqueté » et l'accord avec `discours` la touchent).

    PRÉREQUIS. Les tests de la commande demandent OEDIPAMAAS_BASE (iconclass.qlf, wordnet.qlf, ressources.qlf,
    requetes_index.pl), OEDIPAMAAS_UDPIPE et OEDIPAMAAS_MODELES ; sans eux ils sont SAUTÉS, avec un message. Un index périmé
    fait échouer la commande, donc les tests (aucun repli). Le K est l'historique, par défaut. La commande est lancée une
    fois par lot et par réglage, deux processus au plus à la fois ; compter plusieurs minutes.
    GÉNÉRATEUR : graine fixée 20270101, et variable par OEDIPAMAAS_GRAINE_ETIQUETTES (17 par défaut).
    RÉFÉRENCES « sans l'option » : donnees_portee/sans_etiquettes.pl, relevées sur le commit 856d3a11 (avant l'option).  */
:- use_module(aide_portee).
:- use_module('../../oedipamaas/socle/interpretation').
:- use_module('../../oedipamaas/socle/udpipe', []).
:- use_module('../../oedipamaas/socle/json_fixe', []).
:- use_module('../../oedipamaas/socle/protocole', [valider_sortie/2]).
:- use_module('../../oedipamaas/k/figuration_lexique', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(random)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(json)).
:- use_module(library(crypto)).
:- use_module(library(pcre)).
:- use_module(library(filesex)).
:- encoding(utf8).

% --- les données ------------------------------------------------------------------------------------------------------

:- dynamic dossier_etiq/1, doc/5, mention/3, oeuvre/3, indetermine/3, sans_etiquette/3, sans_temoin_etiquete/3,
           praticien/4, signe/3, voisin/2, objet/4, jamais_oeuvre/3, coref_entre_reconnus/3,
           arbre_fige/4, ref_lecteur/3, doc_fige/3, base_figee/1, empreinte_figee/2.

charger_termes(F) :-
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]),
                       ( repeat, read_term(S, T, []), ( T == end_of_file -> ! ; assertz(T), fail ) ),
                       close(S)).

:- prolog_load_context(directory, D), asserta(dossier_etiq(D)),
   forall(member(N, ['cas_etiquettes.pl', 'sans_etiquettes.pl']),
          ( atomic_list_concat([D, '/donnees_portee/', N], F), ( exists_file(F) -> charger_termes(F) ; true ) )).

% --- ce qui est disponible --------------------------------------------------------------------------------------------

base_la(B) :-
    getenv('OEDIPAMAAS_BASE', B), B \== '',
    forall(member(F, ['iconclass.qlf', 'wordnet.qlf', 'ressources.qlf', 'requetes_index.pl']),
           ( directory_file_path(B, F, C), exists_file(C) )).

chaine_la(B) :-
    base_la(B), getenv('OEDIPAMAAS_UDPIPE', U), exists_file(U), getenv('OEDIPAMAAS_MODELES', M), exists_directory(M).

chaine_ou_saut :-
    (   chaine_la(_) -> true
    ;   format(user_error, "test_etiquettes : SAUTÉ (il manque la base, UDPipe ou ses modèles)~n", []), fail ).

base_ou_saut :-
    (   base_la(B)
    ->  forall(member(F, ['wordnet.qlf', 'ressources.qlf']),
               ( directory_file_path(B, F, C), load_files(C, [redefine_module(true), if(not_loaded)]) ))
    ;   format(user_error, "test_etiquettes : SAUTÉ (OEDIPAMAAS_BASE absente ou incomplète)~n", []), fail ).

% =====================================================================================================================
% Le générateur (les documents sont engendrés au chargement : ils partent dans le même lot)
% =====================================================================================================================

graine(fixee, 20270101).
graine(variable, G) :-
    (   getenv('OEDIPAMAAS_GRAINE_ETIQUETTES', A), atom_number(A, G), integer(G) -> true ; G = 17 ).

:- dynamic genere/8.     % genere(Nom, Id, Langue, Texte, Extras, Attentes, Signes, Titre)
                         % Attentes : att(Debut, Fin, Mot, Etiquette)

tirer_doc(La, Texte, Extras, Attentes, Signes, Titre) :-
    random_member(La, [fr, en]),
    findall(p(T, M, N), praticien(La, T, M, N), Ps0), random_permutation(Ps0, Ps1),
    random_member(Np, [1, 1, 1, 2]), length(Prats, Np), append(Prats, _, Ps1),
    findall(s(T, K), signe(La, T, K), Ss0), random_permutation(Ss0, Ss1),
    random_member(Ns, [0, 0, 0, 1, 1, 2]), length(Sgs, Ns), append(Sgs, _, Ss1),
    findall(v(T), voisin(La, T), Vs0), random_permutation(Vs0, Vs1),
    random_between(0, 2, Nv), length(Vois, Nv), append(Vois, _, Vs1),
    findall(o(T, M, E), objet(La, T, M, E), Os0), random_permutation(Os0, Os1),
    random_member(No, [0, 1]), length(Objs, No), append(Objs, _, Os1),
    findall(N, ( member(p(_, _, N), Prats), N \== aucun ), Noms),
    random_member(ChoixTitre, [aucun, aucun, aucun, nom, autre, autoportrait]),
    titre_tire(ChoixTitre, La, Noms, Titre),
    append([Prats, Sgs, Vois, Objs], Frs0), random_permutation(Frs0, Frs),
    composer(Frs, 0, Textes, Places),
    atomics_to_string(Textes, " ", Texte),
    findall(S, member(s(_, S), Sgs), S0),
    ( ( member(Titre, Noms) ; ChoixTitre == autoportrait ) -> append(S0, [s4], S1) ; S1 = S0 ),
    sort(S1, Signes),
    ( Titre == aucun -> Extras = [] ; Extras = [titre(Titre)] ),
    ( Signes == [] -> EtP = mention ; EtP = indetermine ),
    findall(Att, ( member(O-Fr, Places), attente_du_fragment(Fr, O, EtP, Att) ), Attentes).
attente_du_fragment(Fr, O, EtP, Att) :- attente(Fr, O, EtP, Att).

titre_tire(aucun, _, _, aucun).
titre_tire(autre, _, _, "Camille Roux").
titre_tire(nom, _, Noms, T) :- ( Noms == [] -> T = aucun ; random_member(T, Noms) ).
titre_tire(autoportrait, La, _, T) :- ( La == fr -> T = "Autoportrait" ; T = "Self-Portrait" ).

texte_de_fragment(p(T, _, _), T).
texte_de_fragment(s(T, _), T).
texte_de_fragment(v(T), T).
texte_de_fragment(o(T, _, _), T).

composer([], _, [], []).
composer([F|Fs], O, [T|Ts], [O-F|Ps]) :-
    texte_de_fragment(F, T), string_length(T, L), O1 is O + L + 1, composer(Fs, O1, Ts, Ps).

attente(F, O, EtP, att(D, Fin, M, E)) :-
    ( F = p(T, M, _) -> E = EtP ; F = o(T, M, E) ),
    once(occurrence(T, M, 1, D0, F0)), D is O + D0, Fin is O + F0.

engendrer :-
    retractall(genere(_, _, _, _, _, _, _, _)),
    forall(graine(Nom, G),
           ( set_random(seed(G)),
             forall(between(1, 30, I),
                    ( tirer_doc(La, T, Ex, Atts, Sgs, Ti),
                      format(atom(Id), "gen_~w_~w", [Nom, I]),
                      assertz(genere(Nom, Id, La, T, Ex, Atts, Sgs, Ti)) )) )).
:- initialization(engendrer).

% --- les mots ----------------------------------------------------------------------------------------------------------

occurrence(Texte, Mot, K, D, F) :-
    atom_length(Mot, L),
    findall(D0-F0, ( sub_atom(Texte, D0, L, _, Mot), F0 is D0 + L, mot_entier(Texte, D0, F0) ), Os),
    nth1(K, Os, D-F).
mot_entier(T, D, F) :-
    ( D =:= 0 -> true ; D1 is D - 1, sub_atom(T, D1, 1, _, C), \+ char_type(C, alnum) ),
    ( sub_atom(T, F, 1, _, C2) -> \+ char_type(C2, alnum) ; true ).

texte_du_doc(Id, T) :- ( doc(Id, _, _, T, _) -> true ; genere(_, Id, _, T, _, _, _, _) -> true ).

portee_du_mot(Id, M, D, F) :-
    ( M = Mot-K -> true ; Mot = M, K = 1 ), texte_du_doc(Id, T),
    ( occurrence(T, Mot, K, D, F) -> true ; throw(error(mot_absent_de_la_phrase(Id, M), _)) ).

% =====================================================================================================================
% Les lancements de la commande
% =====================================================================================================================

:- dynamic lance/2, echec_de_lancement/3, resume/4, fichier_sortie/3, dossier_de_travail/1.

travail(D) :-
    (   dossier_de_travail(D) -> true
    ;   tmp_file(etiquettes, D), make_directory(D), assertz(dossier_de_travail(D)) ).

% lot(Nom, Id, Objet JSON de l'entrée)
lot(statique, Id, J) :- doc(Id, La, G, T, Ex), entree(Id, La, G, T, Ex, J).
lot(genere, Id, J) :- genere(_, Id, La, T, Ex, _, _, _), entree(Id, La, description, T, Ex, J).
lot(voisins, Id, J) :- member(Id, [d2_des_en, d3a_fr, d4_plume_fr]), doc(Id, La, G, T, Ex), entree(Id, La, G, T, Ex, J).
lot(petit, Id, J) :- lot(voisins, Id, J).
lot(fige, Id, J) :- doc_fige(Id, La, T), entree(Id, La, description, T, [], J).

entree(Id, La, G, T, Extras, J) :-
    atom_string(Id, IdS), atom_string(La, LaS), atom_string(G, GS), string_concat("", T, TS),
    J0 = _{id: IdS, texte: TS, langue: LaS, genre: GS},
    foldl(extra, Extras, J0, J).
extra(titre(T), J, J.put(titre, T)).
extra(strict, J, J.put(options, _{strict: true})).

% les réglages lancés ensemble (deux au plus)
ensemble(statique, [[], [etiquettes]]).
ensemble(statique, [[discours], [discours, etiquettes]]).
ensemble(genere, [[], [etiquettes]]).
ensemble(genere, [[discours]]).
ensemble(voisins, [[etiquette], ['Etiquettes']]).
ensemble(petit, [[], [etiquettes]]).
ensemble(fige, [[]]).

arguments_du_lot(petit, ['--raisonneur', 'historique-t1t2']) :- !.
arguments_du_lot(_, []).

% obtenir(+Lot, +Surete) : le lot a été lu avec ce réglage (lancement paresseux ; un échec est gardé et relevé)
obtenir(Lot, Surete) :-
    (   lance(Lot, Surete) -> true
    ;   echec_de_lancement(Lot, Surete, E) -> throw(E)
    ;   once(( ensemble(Lot, Ss), memberchk(Surete, Ss) )),
        catch(lancer(Lot, Ss), E, ( forall(member(S, Ss), assertz(echec_de_lancement(Lot, S, E))), throw(E) )) ).

lancer(Lot, Suretes) :-
    chaine_la(B), travail(W), dossier_etiq(D),
    directory_file_path(D, '../../oedipamaas/socle/commande.pl', Cmd),
    flatten(Suretes, Noms), atomic_list_concat([Lot|Noms], '_', Nom),
    directory_file_path(W, Nom, Prefixe), atom_concat(Prefixe, '.entree.jsonl', Entree),
    setup_call_cleanup(open(Entree, write, S, [encoding(utf8)]),
                       forall(lot(Lot, _, J), ( json_write_dict(S, J, [width(0)]), nl(S) )),
                       close(S)),
    arguments_du_lot(Lot, Extra),
    maplist(demarrer(B, Cmd, Entree, Prefixe, Extra), Suretes, Procs),
    maplist(attendre, Procs, Statuts),
    maplist(charger_sortie(Lot), Suretes, Statuts).

demarrer(B, Cmd, Entree, Prefixe, Extra, Surete, p(Pid, Err, Sortie)) :-
    atomic_list_concat(['r'|Surete], '_', R),
    atomic_list_concat([Prefixe, '.', R, '.sortie.jsonl'], Sortie),
    append(['--base', B, '--delai-ms', '600000', '--entree', Entree, '--sortie', Sortie], Extra, Args),
    avec_surete(Surete, process_create(path(swipl), [Cmd|Args], [stdout(null), stderr(pipe(Err)), process(Pid)])),
    set_stream(Err, encoding(utf8)).

attendre(p(Pid, Err, Sortie), Statut-Message-Sortie) :-
    read_string(Err, _, Message), close(Err), process_wait(Pid, Statut).

charger_sortie(Lot, Surete, Statut-Message-Sortie) :-
    (   Statut == exit(0) -> true
    ;   throw(error(commande_en_echec(Lot, Surete, Statut, Message), _)) ),
    setup_call_cleanup(open(Sortie, read, S, [encoding(utf8)]), charger_lignes(S, Lot, Surete), close(S)),
    assertz(fichier_sortie(Lot, Surete, Sortie)),
    assertz(lance(Lot, Surete)).

charger_lignes(S, Lot, Surete) :-
    read_line_to_string(S, L),
    (   L == end_of_file -> true
    ;   atom_json_dict(L, J, []), resumer(J, Id, R), assertz(resume(Lot, Surete, Id, R)),
        charger_lignes(S, Lot, Surete) ).

% res(Erreur, ReglagesSurete, Codes, ClesDePerimetre, EmpreinteHorsChamps)
resumer(J, Id, res(Erreur, Regl, Codes, Cles, Empreinte)) :-
    atom_string(Id, J.document), Erreur = J.erreur,
    ( get_dict(reglages, J.versions, Rg), get_dict(surete, Rg, Regl) -> true ; Regl = absent ),
    ( is_list(J.codes) -> maplist(resumer_code, J.codes, Codes) ; Codes = [] ),
    findall(K, cle_de_perimetre(J, K), Cles),
    hors_champs(J, H), variant_sha1(H, Empreinte).

resumer_code(C, c(C.notation, PA, Ps)) :-
    ( get_dict(perimetre_appui, C, PA0) -> PA = pa(PA0) ; PA = sans ),
    maplist(resumer_preuve, C.satisfaction.preuves, Ps).
resumer_preuve(P, p(P.verificateur, Ts)) :- maplist(resumer_temoin, P.temoins, Ts).
resumer_temoin(T, t(Foncteur, A, Mention, Neg, D, F, Perim)) :-
    A = T.assertion,
    ( A \== null, sub_string(A, B, _, _, "(") -> sub_string(A, 0, B, _, Fs), atom_string(Foncteur, Fs) ; Foncteur = aucun ),
    ( is_dict(T.portee) -> Mention = T.portee.mention, Neg = T.portee.negation ; Mention = null, Neg = null ),
    D = T.debut, F = T.fin,
    ( get_dict(perimetre, T, Perim) -> true ; Perim = sans ).

cle_de_perimetre(X, K) :-
    (   is_dict(X)
    ->  dict_pairs(X, _, Ps), member(K0-V, Ps),
        ( memberchk(K0, [perimetre, perimetre_appui]) -> K = K0 ; cle_de_perimetre(V, K) )
    ;   is_list(X), member(V, X), cle_de_perimetre(V, K) ).

% § 4 : la sortie privée de perimetre_appui, de perimetre et du réglage surete (et des durées, qui varient)
hors_champs(J0, J) :-
    sans_champs(J0, J1), ( del_dict(couts_ms, J1, _, J2) -> true ; J2 = J1 ),
    V = J2.versions,
    ( del_dict(surete, V.reglages, _, Rg) -> J = J2.put(versions, V.put(reglages, Rg)) ; J = J2 ).
sans_champs(X, Y) :-
    (   is_dict(X)
    ->  dict_pairs(X, Tag, Ps0),
        exclude([K-_]>>memberchk(K, [perimetre, perimetre_appui]), Ps0, Ps1),
        maplist([K-V0, K-V]>>sans_champs(V0, V), Ps1, Ps), dict_pairs(Y, Tag, Ps)
    ;   is_list(X) -> maplist(sans_champs, X, Y)
    ;   Y = X ).

lecture(Lot, Surete, Id, R) :-
    obtenir(Lot, Surete),
    ( resume(Lot, Surete, Id, R) -> true ; throw(error(document_absent_de_la_sortie(Lot, Surete, Id), _)) ).

lot_du_doc(Id, L) :- ( doc(Id, _, _, _, _) -> L = statique ; L = genere ).

% --- les témoins ------------------------------------------------------------------------------------------------------

temoin(res(_, _, Codes, _, _), T) :- member(c(_, _, Ps), Codes), member(p(_, Ts), Ps), member(T, Ts).

% un témoin qui peut recevoir une étiquette
qualifiant(t(F, _, "represente", false, D, _, _)) :- memberchk(F, [entite, nom, propriete]), integer(D).

sur(D, F, t(_, _, _, _, D1, F1, _)) :- integer(D1), D1 < F, D < F1.

qualifiants_du_mot(R, D, F, Ts) :- findall(T, ( temoin(R, T), qualifiant(T), sur(D, F, T) ), Ts0), sort(Ts0, Ts).

perimetres(Ts, Es) :- findall(E, member(t(_, _, _, _, _, _, E), Ts), Es0), sort(Es0, Es).

etiquette_texte(oeuvre, "oeuvre").
etiquette_texte(mention, "mention").
etiquette_texte(indetermine, "indetermine").

vocabulaire_des_regles(["D2", "D3-a", "D3-b", "D3-c", "D3-d", "D4", "E-complement", "E-coref", "E-pluriel", "E-reprise", "E-sens",
                        "E-sujet"]).

verifie_etiquete(Id, M, Etiquette) :-
    lot_du_doc(Id, Lot), lecture(Lot, [etiquettes], Id, R), portee_du_mot(Id, M, D, F),
    qualifiants_du_mot(R, D, F, Ts), assertion(Id-M-temoins(Ts) \== Id-M-temoins([])),
    perimetres(Ts, Es), etiquette_texte(Etiquette, S), assertion(Id-M-Es == Id-M-[S]).

% aucun témoin du mot, d'aucune sorte, n'a d'étiquette
verifie_sans_etiquette(Id, M) :-
    lot_du_doc(Id, Lot), lecture(Lot, [etiquettes], Id, R), portee_du_mot(Id, M, D, F),
    findall(T, ( temoin(R, T), sur(D, F, T), T = t(_, _, _, _, _, _, E), E \== sans ), Ts),
    assertion(Id-M-Ts == Id-M-[]).

% --- les codes d'un ou deux mots (choisis sur la sortie sans l'option, sans regarder aucune étiquette) ------------------

% les preuves acceptées d'un code, chacune réduite aux mots (parmi Mots) que couvrent ses témoins étiquetables ;
% dehors : un témoin étiquetable hors de ces mots
preuve_sur(Mots, p("accepte", Ts), Couverts) :-
    include(qualifiant, Ts, Qs),
    findall(I, ( member(Q, Qs), ( nth1(I0, Mots, D-F), sur(D, F, Q) -> I = I0 ; I = dehors ) ), Is), sort(Is, Couverts).

acceptees(Ps, As) :- include([p(V, _)]>>(V == "accepte"), Ps, As).

% le code n'est appuyé que par le mot : chaque preuve acceptée l'a, et n'a aucun autre nom étiquetable
code_du_mot(R0, D, F, N) :-
    R0 = res(_, _, Codes, _, _), member(c(N, _, Ps), Codes), acceptees(Ps, As), As \== [],
    forall(member(P, As), preuve_sur([D-F], P, [1])).

% le code a une preuve sur le premier mot seul et une sur le second seul, et aucune ailleurs
code_de_deux_mots(R0, D1-F1, D2-F2, N) :-
    R0 = res(_, _, Codes, _, _), member(c(N, _, Ps), Codes), acceptees(Ps, As),
    maplist(preuve_sur([D1-F1, D2-F2]), As, Cs),
    memberchk([1], Cs), memberchk([2], Cs), forall(member(C, Cs), ( C == [1] ; C == [2] ; C == [1, 2] )).

appui_du_code(res(_, _, Codes, _, _), N, PA) :- memberchk(c(N, PA, _), Codes).

% regles_attendues(Nature, Obligatoires, Admises)
regles_attendues(mention('D2'), ["D2"], ["D2"]).
regles_attendues(oeuvre('D4'), ["D4"], ["D3-a", "D3-b", "D3-c", "D3-d", "D4"]).
% § 3 : « D3-d ne figure que si D3-a et D3-b ne s'appliquent pas »
regles_attendues(oeuvre('D3-a'), ["D3-a"], ["D3-a", "D3-b"]).
regles_attendues(oeuvre('D3-b'), ["D3-b"], ["D3-b"]).
regles_attendues(oeuvre('D3-c'), ["D3-c"], ["D3-c", "D3-d"]).
regles_attendues(oeuvre('D3-d'), ["D3-d"], ["D3-d"]).
% admis(R) : la règle peut figurer, elle n'est pas exigée
regles_attendues(indetermine(Rs), Obligatoires, Admises) :-
    findall(S, ( member(A, Rs), atom(A), atom_string(A, S) ), Obligatoires),
    findall(S, ( member(admis(A), Rs), atom_string(A, S) ), Plus),
    append(Obligatoires, Plus, Admises).

verifie_appui(Contexte, PA, Etiquette, Obligatoires, Admises) :-
    (   PA = pa(P)
    ->  etiquette_texte(Etiquette, E), assertion(Contexte-P.etiquette == Contexte-E),
        assertion(Contexte-P.version == Contexte-"1.3"),
        Rs = P.regles,
        forall(member(O, Obligatoires), assertion(( Contexte \== O, memberchk(O, Rs) ))),
        forall(member(X, Rs), assertion(( Contexte \== X, memberchk(X, Admises) )))
    ;   assertion(Contexte-PA == Contexte-perimetre_appui_attendu(Etiquette)) ).

attente_du_mot(N, Id, M, E) :-
    (   mention(R, Id, M), N = mention(R), E = mention
    ;   oeuvre(R, Id, M), N = oeuvre(R), E = oeuvre
    ;   indetermine(Rs, Id, M), N = indetermine(Rs), E = indetermine ).

% Les mots qui, dans la base, n'appuient aucun code à eux seuls : le test d'un seul mot ne les concerne pas (la propriété
% « célèbre » ; « Silk » et « Soie », dont chaque code a aussi une preuve sur l'autre matière ; les deux praticiens de
% s3_mention, d'es1_tout_en et des cas « comme », qui appuient les mêmes codes). Les codes à deux mots couvrent d4_silk_en et s3_mention.
sans_code_propre(d2_prop_fr, 'célèbre').
sans_code_propre(Id, 'Silk') :- memberchk(Id, [d4_silk_en, d4_fond_en, conflit_en]).
sans_code_propre(Id, 'Soie') :- memberchk(Id, [d4_soie_fr, d4_fond_fr]).
sans_code_propre(s3_mention_en, M) :- memberchk(M, [artist, sculptor]).
sans_code_propre(s3_mention_fr, M) :- memberchk(M, [artiste, sculpteur]).
sans_code_propre(es1_tout_en, M) :- memberchk(M, [artist, sculptor]).
% la seconde mention d'un lemme porte les codes de la première (E-reprise : er_nie_* éprouve « regles » sur un code propre)
sans_code_propre(er_painting_en, painting-2).
sans_code_propre(er_painting_fr, tableau-2).
sans_code_propre(er_photo_en, photograph-2).
sans_code_propre(er_photo_fr, photographie-2).
sans_code_propre(Id, statue-2) :- memberchk(Id, [er_statue_en, er_statue_fr]).
sans_code_propre(ern_apres_en, painting-1).
sans_code_propre(es5_reprise_en, painter-2).
sans_code_propre(es5_reprise_fr, peintre-2).
sans_code_propre(es5_assis_fr, photographe).
sans_code_propre(Id, sculptor) :- memberchk(Id, [es3_comme_en, es3n_comme_en]).
sans_code_propre(Id, sculpteur) :- memberchk(Id, [es3_comme_fr, es3n_comme_fr]).
% « artist » à côté de « His painter » : les deux praticiens appuient les mêmes codes ; après un numéral, la seconde
% occurrence porte les codes de la première
sans_code_propre(es2_sing_en, artist).
sans_code_propre(Id, artiste) :- memberchk(Id, [es2_sing_fr, es2_bronzes_fr]).
sans_code_propre(er_num_en, paintings-2).
sans_code_propre(er_num_fr, tableaux-2).
sans_code_propre(er_num1_en, painting-2).
mot_qui_appuie_seul(Id, M) :- \+ sans_code_propre(Id, M).

% =====================================================================================================================
% Les prémisses : elles passent sans l'implémentation, et disent que les cas ne sont pas vides
% =====================================================================================================================

:- begin_tests(etiquettes_premisses, [condition(chaine_ou_saut)]).
test(aucune_erreur_de_document, [forall(member(L-S, [statique-[], statique-[etiquettes], genere-[], genere-[etiquettes]]))]) :-
    obtenir(L, S),
    findall(Id-E, ( resume(L, S, Id, res(E, _, _, _, _)), E \== null ), Es), assertion(Es == []).
test(le_mot_a_un_temoin,
     [forall(( attente_du_mot(_, Id, M, _) ; sans_etiquette(_, Id, M) ))]) :-
    lecture(statique, [], Id, R), portee_du_mot(Id, M, D, F),
    qualifiants_du_mot(R, D, F, Ts), assertion(Id-M-Ts \== Id-M-[]).
% un mot à étiqueter est un nom que D2 à D4 reconnaissent : « discours » le retire
test(le_mot_est_reconnu, [forall(attente_du_mot(_, Id, M, _))]) :-
    lecture(statique, [discours], Id, R), portee_du_mot(Id, M, D, F),
    qualifiants_du_mot(R, D, F, Ts), assertion(Id-M-Ts == Id-M-[]).
% un mot sans étiquette n'est pas retiré par « discours » (non reconnu, ancré, ou ancrage requis)
test(le_mot_n_est_pas_reconnu, [forall(sans_etiquette(_, Id, M))]) :-
    lecture(statique, [discours], Id, R), portee_du_mot(Id, M, D, F),
    qualifiants_du_mot(R, D, F, Ts), assertion(Id-M-Ts \== Id-M-[]).
test(un_code_ne_tient_qu_au_mot, [forall(( attente_du_mot(_, Id, M, _), mot_qui_appuie_seul(Id, M) ))]) :-
    lecture(statique, [], Id, R), portee_du_mot(Id, M, D, F),
    assertion(( Id-M \== aucun, code_du_mot(R, D, F, _) )).
test(des_codes_tiennent_a_deux_mots, [forall(cas_deux_mots(_, Id, M1, M2, _))]) :-
    lecture(statique, [], Id, R), portee_du_mot(Id, M1, D1, F1), portee_du_mot(Id, M2, D2, F2),
    assertion(( Id \== aucun, code_de_deux_mots(R, D1-F1, D2-F2, _) )).
test(le_generateur_porte_sur_des_mots_reconnus) :-
    forall(genere(_, Id, _, T, _, Atts, _, _),
           ( lecture(genere, [], Id, R), lecture(genere, [discours], Id, Rd),
             forall(member(att(D, F, M, _), Atts),
                    ( qualifiants_du_mot(R, D, F, Ts), qualifiants_du_mot(Rd, D, F, Td),
                      assertion(Id-T-M-avant(Ts) \== Id-T-M-avant([])),
                      assertion(Id-T-M-apres(Td) == Id-T-M-apres([])) )) )).
:- end_tests(etiquettes_premisses).

% E-coref : les attentes reposent sur des faits du lecteur (coref/2), non sur l'étiquetage. Le nom a, dans la même classe de
% coréférence, une entité qui n'est pas un nom propre et que « discours » ne retire pas (donc sans étiquette) si et seulement
% si l'attente cite E-coref. La classe se suit à travers les noms propres (un nom propre à titre, « saint Luc », est pour le
% lecteur un nom commun : il compte). Les cas où les deux noms sont reconnus
% (coref_entre_reconnus/3) ont leur propre prémisse.
% Pour les documents composés : aucune « mention » attendue sur un nom qui a un tel partenaire.
entite_du_mot(Fs, D, F, E) :- member(entite(E, _, P), Fs), memberchk(passage(P, D, F), Fs).
lecture_en_processus(Surete, La, Ps, Texte, Fs) :-
    avec_surete(Surete, interpretation:interpreter(Texte, La, description, 0, Ps, Fs, [ancrage(par_construction), recit_rapporte(true)])).
partenaire_sans_etiquette(La, Texte, D, F) :-
    udpipe:analyser(Texte, La, Ps),
    lecture_en_processus([], La, Ps, Texte, F0), lecture_en_processus([discours], La, Ps, Texte, F1),
    findall(E, ( member(entite(E, _, _), F0), member(portee(E, represente), F0), \+ member(portee(E, represente), F1) ), Retirees),
    member(entite(E0, _, P0), F0), memberchk(passage(P0, D, F), F0), memberchk(E0, Retirees),
    classe_de_coref(F0, [E0], Classe), member(E1, Classe), E1 \== E0, \+ memberchk(E1, Retirees),
    \+ memberchk(entite(E1, nom_propre, _), F0), !.
classe_de_coref(Fs, Vus, Classe) :-
    findall(E2, ( member(E1, Vus), ( member(coref(E1, E2), Fs) ; member(coref(E2, E1), Fs) ), \+ memberchk(E2, Vus) ), N0),
    sort(N0, N),
    ( N == [] -> Classe = Vus ; append(Vus, N, V1), classe_de_coref(Fs, V1, Classe) ).
attente_de_coref(Id, M, Avec) :-
    (   indetermine(Rs, Id, M), ( memberchk('E-coref', Rs) -> Avec = oui ; Rs = [R|_], R \== 'D2', Avec = non )
    ;   mention(_, Id, M), Avec = non
    ;   oeuvre(_, Id, M), Avec = non ).

:- begin_tests(etiquettes_premisses_coref, [condition(( chaine_ou_saut, base_ou_saut ))]).
test(coref, [forall(( attente_de_coref(Id, M, Avec), doc(Id, La, G, T, _), memberchk(G, [description, inconnu]),
                      \+ sans_entite(Id, M), \+ coref_entre_reconnus(Id, _, _) ))]) :-
    portee_du_mot(Id, M, D, F),
    ( partenaire_sans_etiquette(La, T, D, F) -> Vu = oui ; Vu = non ),
    assertion(Id-M-Vu == Id-M-Avec).
% propriété, non entité
sans_entite(d2_prop_fr, 'célèbre').
test(composes, [forall(genere(_, Id, La, T, _, Atts, _, _))]) :-
    forall(( member(att(D, F, M, mention), Atts), partenaire_sans_etiquette(La, T, D, F) ),
           assertion(Id-M == Id-aucun_partenaire)).
test(entre_reconnus, [forall(coref_entre_reconnus(Id, M1, M2))]) :-
    doc(Id, La, _, T, _), portee_du_mot(Id, M1, D1, F1), portee_du_mot(Id, M2, D2, F2),
    udpipe:analyser(T, La, Ps),
    lecture_en_processus([], La, Ps, T, Fs0), lecture_en_processus([discours], La, Ps, T, Fs1),
    assertion(( entite_du_mot(Fs0, D1, F1, E1), entite_du_mot(Fs0, D2, F2, E2),
                classe_de_coref(Fs0, [E1], Classe), memberchk(E2, Classe),
                \+ memberchk(portee(E1, represente), Fs1), \+ memberchk(portee(E2, represente), Fs1) )).
:- end_tests(etiquettes_premisses_coref).

% =====================================================================================================================
% § 2 : l'étiquette d'une assertion (témoins)
% =====================================================================================================================

:- begin_tests(etiquettes_d2, [condition(chaine_ou_saut)]).
test(mention, [forall(mention('D2', Id, M))]) :- verifie_etiquete(Id, M, mention).
test(sans_etiquette, [forall(sans_etiquette('D2', Id, M))]) :- verifie_sans_etiquette(Id, M).
:- end_tests(etiquettes_d2).

:- begin_tests(etiquettes_d3_d4, [condition(chaine_ou_saut)]).
test(oeuvre, [forall(oeuvre(_, Id, M))]) :- verifie_etiquete(Id, M, oeuvre).
test(sans_etiquette, [forall(( member(R, ['D3-a', 'D3-b', 'D3-c', 'D3-d', 'D4']), sans_etiquette(R, Id, M) ))]) :-
    verifie_sans_etiquette(Id, M).
test(portee_oeuvre_sans_etiquette, [forall(sans_temoin_etiquete('D4', Id, M))]) :- verifie_sans_etiquette(Id, M).
:- end_tests(etiquettes_d3_d4).

:- begin_tests(etiquettes_e_pluriel_conflit, [condition(chaine_ou_saut)]).
test(indetermine, [forall(( indetermine(Rs, Id, M), \+ memberchk('E-sujet', Rs) ))]) :- verifie_etiquete(Id, M, indetermine).
test(sans_etiquette, [forall(sans_etiquette('E-pluriel', Id, M))]) :- verifie_sans_etiquette(Id, M).
% § 2 : un nom que la spécification dit douteux, mais que les règles de base peuvent ne pas reconnaître : aucun témoin du mot
% ne dit autre chose que « indetermine » (ou rien)
test(jamais_oeuvre, [forall(jamais_oeuvre(_, Id, M))]) :-
    lot_du_doc(Id, Lot), lecture(Lot, [etiquettes], Id, R), portee_du_mot(Id, M, D, F),
    findall(E, ( temoin(R, T), sur(D, F, T), T = t(_, _, _, _, _, _, E), E \== sans, E \== "indetermine" ), Es),
    assertion(Id-M-Es == Id-M-[]).
:- end_tests(etiquettes_e_pluriel_conflit).

:- begin_tests(etiquettes_e_sujet, [condition(chaine_ou_saut)]).
signe_du_cas(S, Id) :- atom_concat(S, Reste, Id), sub_atom(Reste, 0, 1, _, C), memberchk(C, ['_', n]).
test(s1, [forall(( indetermine(Rs, Id, M), memberchk('E-sujet', Rs), signe_du_cas(es1, Id) ))]) :- verifie_etiquete(Id, M, indetermine).
test(s1_voisin, [forall(( mention('D2', Id, M), signe_du_cas(es1, Id) ))]) :- verifie_etiquete(Id, M, mention).
test(s2, [forall(( indetermine(Rs, Id, M), memberchk('E-sujet', Rs), signe_du_cas(es2, Id) ))]) :- verifie_etiquete(Id, M, indetermine).
test(s2_voisin, [forall(( mention('D2', Id, M), signe_du_cas(es2, Id) ))]) :- verifie_etiquete(Id, M, mention).
test(s3, [forall(( indetermine(Rs, Id, M), memberchk('E-sujet', Rs), signe_du_cas(es3, Id) ))]) :- verifie_etiquete(Id, M, indetermine).
test(s3_voisin, [forall(( mention('D2', Id, M), signe_du_cas(es3, Id) ))]) :- verifie_etiquete(Id, M, mention).
test(s4, [forall(( indetermine(Rs, Id, M), memberchk('E-sujet', Rs), signe_du_cas(es4, Id) ))]) :- verifie_etiquete(Id, M, indetermine).
test(s4_voisin, [forall(( mention('D2', Id, M), signe_du_cas(es4, Id) ))]) :- verifie_etiquete(Id, M, mention).
test(s5, [forall(( indetermine(Rs, Id, M), memberchk('E-sujet', Rs), signe_du_cas(es5, Id) ))]) :- verifie_etiquete(Id, M, indetermine).
test(s5_voisin, [forall(( mention('D2', Id, M), signe_du_cas(es5, Id) ))]) :- verifie_etiquete(Id, M, mention).
test(s6, [forall(( indetermine(Rs, Id, M), memberchk('E-sujet', Rs), signe_du_cas(es6, Id) ))]) :- verifie_etiquete(Id, M, indetermine).
test(s6_voisin, [forall(( mention('D2', Id, M), signe_du_cas(es6, Id) ))]) :- verifie_etiquete(Id, M, mention).
test(d3_non_touche, [forall(( member(Id, [es_d3_en, es4n_objet_en, es_d3_oeuvre_en, es4n_objet_oeuvre_en]),
                             attente_du_mot(N, Id, M, E), \+ ( N = indetermine(Rs), memberchk('E-sujet', Rs) ) ))]) :-
    verifie_etiquete(Id, M, E).
% « le titre n'est ni analysé ni tenu pour une preuve » : à texte égal, avec et sans titre, mêmes codes et mêmes témoins
test(titre_seul_change_l_etiquette) :-
    lecture(statique, [etiquettes], es4_accent_fr, res(_, _, C1, _, _)),
    lecture(statique, [etiquettes], es4n_sans_fr, res(_, _, C2, _, _)),
    squelette(C1, S1), squelette(C2, S2), assertion(S1 == S2).
squelette(Cs, S) :-
    findall(N-Ts, ( member(c(N, _, Ps), Cs), findall(A-D-F, ( member(p(_, T0), Ps), member(t(_, A, _, _, D, F, _), T0) ), Ts) ), S).
:- end_tests(etiquettes_e_sujet).

:- begin_tests(etiquettes_ancrage_requis, [condition(chaine_ou_saut)]).
test(mot, [forall(( sans_etiquette(ancrage, Id, M) ; sans_temoin_etiquete(ancrage, Id, M) ))]) :- verifie_sans_etiquette(Id, M).
% notice, cartel, savant, inconnu strict : aucun champ nulle part
test(aucun_champ, [forall(( doc(Id, _, G, _, Ex), ( memberchk(G, [notice, cartel, savant]) ; memberchk(strict, Ex) ) ))]) :-
    lecture(statique, [etiquettes], Id, res(_, _, _, Cles, _)), assertion(Id-Cles == Id-[]).
:- end_tests(etiquettes_ancrage_requis).

% =====================================================================================================================
% § 3 : l'étiquette d'un code
% =====================================================================================================================

% cas_deux_mots(Nature, Id, Mot1, Mot2, Attendu)
cas_deux_mots(toutes_oeuvre, d4_silk_en, 'Silk', wool, oeuvre-["D4"]-["D4", "D3-a", "D3-b", "D3-c", "D3-d"]).
cas_deux_mots(melees, d3c_en, set, paintings, indetermine-["D3-a", "D3-c", "E-complement"]-["D3-a", "D3-b", "D3-c", "E-complement"]).
cas_deux_mots(toutes_mention, s3_mention_en, artist, sculptor, mention-["D2"]-["D2"]).
cas_deux_mots(toutes_mention, s3_mention_fr, artiste, sculpteur, mention-["D2"]-["D2"]).
cas_deux_mots(melees, s3_mixte_en, artist, sculpture,
              indetermine-["D2", "D3-a"]-["D2", "D3-a", "D3-b"]).
cas_deux_mots(melees, s3_mixte_fr, artiste, sculpture,
              indetermine-["D2", "D3-a"]-["D2", "D3-a", "D3-b"]).
cas_deux_mots(une_sans_etiquette, d2_des_en, artist, lion, aucune).
cas_deux_mots(une_sans_etiquette, d2_des_fr, artiste, lion, aucune).
cas_deux_mots(une_sans_etiquette, d3a_en, cup, lion, aucune).
% « une preuve sans étiquette : le code n'en a pas » : la première statue, à l'indéfini, n'en a pas
cas_deux_mots(une_sans_etiquette, er_statue_en, statue-1, statue-2, aucune).
cas_deux_mots(une_sans_etiquette, er_statue_fr, statue-1, statue-2, aucune).

:- begin_tests(etiquettes_codes, [condition(chaine_ou_saut)]).
test(code_d_un_seul_mot, [forall(( attente_du_mot(N, Id, M, E), mot_qui_appuie_seul(Id, M) ))]) :-
    lecture(statique, [], Id, R), lecture(statique, [etiquettes], Id, Re), portee_du_mot(Id, M, D, F),
    findall(Nt, code_du_mot(R, D, F, Nt), Ns), assertion(Id-M-codes(Ns) \== Id-M-codes([])),
    once(regles_attendues(N, Ob, Ad)),
    forall(member(Nt, Ns), ( appui_du_code(Re, Nt, PA), verifie_appui(Id-M-Nt, PA, E, Ob, Ad) )).
test(code_de_deux_mots, [forall(cas_deux_mots(_, Id, M1, M2, Attendu))]) :-
    lecture(statique, [], Id, R), lecture(statique, [etiquettes], Id, Re),
    portee_du_mot(Id, M1, D1, F1), portee_du_mot(Id, M2, D2, F2),
    findall(Nt, code_de_deux_mots(R, D1-F1, D2-F2, Nt), Ns), assertion(Id-codes(Ns) \== Id-codes([])),
    forall(member(Nt, Ns),
           ( appui_du_code(Re, Nt, PA),
             (   Attendu == aucune -> assertion(Id-Nt-PA == Id-Nt-sans)
             ;   Attendu = E-Ob-Ad, verifie_appui(Id-Nt, PA, E, Ob, Ad) ) )).

% pour tout code de toute sortie : l'étiquette du code se déduit des témoins de ses preuves acceptées
etiquette_deduite(Ps, E) :-
    acceptees(Ps, As),
    (   As \== [],
        forall(member(p(_, Ts), As), ( member(t(_, _, _, _, _, _, X), Ts), X \== sans ))
    ->  findall(X, ( member(p(_, Ts), As), member(t(_, _, _, _, _, _, X), Ts), X \== sans ), Xs0), sort(Xs0, Xs),
        ( Xs = [U], memberchk(U, ["oeuvre", "mention"]) -> E = U ; E = "indetermine" )
    ;   E = aucune ).

code_etiquete(L, Id, N, PA, Ps) :-
    obtenir(L, [etiquettes]), resume(L, [etiquettes], Id, res(_, _, Codes, _, _)), member(c(N, PA, Ps), Codes).
un_code_dit(E) :- code_etiquete(statique, _, _, pa(P), _), get_dict(etiquette, P, E), !.

test(deduite_des_preuves, [forall(member(L, [statique, genere]))]) :-
    findall(Id-N-Att-Vu,
            ( code_etiquete(L, Id, N, PA, Ps), etiquette_deduite(Ps, Att),
              ( PA = pa(P) -> Vu = P.etiquette ; Vu = aucune ), Att \== Vu ),
            Ecarts),
    assertion(Ecarts == []).
test(forme_du_champ, [forall(member(L, [statique, genere]))]) :-
    vocabulaire_des_regles(V),
    forall(code_etiquete(L, Id, N, pa(P), _),
           ( dict_pairs(P, _, Paires), pairs_keys(Paires, Cles),
             assertion(Id-N-Cles == Id-N-[etiquette, regles, version]),
             assertion(Id-N-P.version == Id-N-"1.3"),
             assertion(( Id-N \== aucun, memberchk(P.etiquette, ["oeuvre", "mention", "indetermine"]) )),
             Rs = P.regles, sort(Rs, Tri),
             assertion(Id-N-Rs == Id-N-Tri),
             assertion(Id-N-Rs \== Id-N-[]),
             subtract(Rs, V, Hors), assertion(Id-N-Hors == Id-N-[]) )).
test(regles_coherentes_avec_l_etiquette, [forall(member(L, [statique, genere]))]) :-
    forall(code_etiquete(L, Id, N, pa(P), _),
           assertion(( Id-N-P \== aucun, coherentes(P.etiquette, P.regles) ))).
coherentes("mention", ["D2"]).
coherentes("oeuvre", Rs) :- forall(member(R, Rs), memberchk(R, ["D3-a", "D3-b", "D3-c", "D3-d", "D4"])).
% chaque doute avec la règle qu'il corrige ; sans doute, le conflit de D2 avec D3 ou D4
coherentes("indetermine", Rs) :-
    forall(( member(R, Rs), sub_string(R, 0, _, _, "E-") ), ( corrige(R, Ds), member(D, Ds), memberchk(D, Rs) -> true )),
    (   member(R, Rs), sub_string(R, 0, _, _, "E-") -> true
    ;   memberchk("D2", Rs), member(D, Rs), memberchk(D, ["D3-a", "D3-b", "D3-c", "D3-d", "D4"]) ), !.
corrige("E-sujet", ["D2"]).
corrige("E-pluriel", ["D3-b", "D3-d"]).
corrige("E-sens", ["D3-a", "D3-d"]).
corrige("E-complement", ["D3-c", "D4"]).
corrige("E-reprise", ["D3-a", "D3-b", "D3-c", "D3-d", "D4"]).
corrige("E-coref", ["D2", "D3-a", "D3-b", "D3-c", "D3-d", "D4"]).

test(temoins_etiquetes, [forall(member(L, [statique, genere]))]) :-
    obtenir(L, [etiquettes]),
    findall(Id-T, ( resume(L, [etiquettes], Id, R), temoin(R, T), T = t(_, _, _, _, _, _, E), E \== sans,
                    \+ ( qualifiant(T), memberchk(E, ["oeuvre", "mention", "indetermine"]) ) ), Mauvais),
    assertion(Mauvais == []).
% les invariants ci-dessus ne sont pas vides
test(les_trois_etiquettes_paraissent, [forall(member(E, ["oeuvre", "mention", "indetermine"]))]) :-
    assertion(un_code_dit(E)).
:- end_tests(etiquettes_codes).

% « Les noms reconnus sont ceux de D2, D3 et D4, inchangés, avec les mêmes assertions » : est étiquetée l'assertion que
% « discours » retire, et elle seule
:- begin_tests(etiquettes_memes_noms_que_discours, [condition(chaine_ou_saut)]).
assertion_representee(R, A) :- temoin(R, T), qualifiant(T), T = t(_, A, _, _, _, _, _).
test(etiquetee_donc_retiree, [forall(member(L, [statique, genere]))]) :-
    obtenir(L, [etiquettes]), obtenir(L, [discours]),
    findall(Id-A, ( resume(L, [etiquettes], Id, Re), resume(L, [discours], Id, Rd),
                    temoin(Re, t(_, A, _, _, _, _, E)), E \== sans, assertion_representee(Rd, A) ), Ecarts0),
    sort(Ecarts0, Ecarts), assertion(Ecarts == []).
% une assertion retirée : elle appuyait seule une preuve sans l'option, et n'appuie plus rien sous « discours »
seule(res(_, _, Codes, _, _), A) :-
    member(c(_, _, Ps), Codes), member(p(_, Ts), Ps), include(qualifiant, Ts, Qs), Qs == Ts,
    findall(X, member(t(_, X, _, _, _, _, _), Qs), Xs), sort(Xs, [A]).
test(retiree_donc_etiquetee, [forall(member(L, [statique, genere]))]) :-
    obtenir(L, [etiquettes]), obtenir(L, [discours]), obtenir(L, []),
    findall(Id-A, ( resume(L, [], Id, R), resume(L, [discours], Id, Rd), resume(L, [etiquettes], Id, Re),
                    seule(R, A), \+ assertion_representee(Rd, A),
                    temoin(Re, t(_, A, _, _, _, _, sans)) ), Ecarts0),
    sort(Ecarts0, Ecarts), assertion(Ecarts == []).
:- end_tests(etiquettes_memes_noms_que_discours).

% =====================================================================================================================
% Le générateur
% =====================================================================================================================

:- begin_tests(etiquettes_generateur, [condition(chaine_ou_saut)]).
test(documents_composes, [forall(graine(Nom, G))]) :-
    format(user_error, "générateur étiquettes : graine ~w = ~w~n", [Nom, G]),
    forall(genere(Nom, Id, _, T, _, Atts, Sgs, Titre),
           ( lecture(genere, [etiquettes], Id, R),
             forall(member(att(D, F, M, E), Atts),
                    ( qualifiants_du_mot(R, D, F, Ts), perimetres(Ts, Es), etiquette_texte(E, S),
                      assertion(cas(G, Id, T, Titre, Sgs, M)-Es == cas(G, Id, T, Titre, Sgs, M)-[S]) )) )).
:- end_tests(etiquettes_generateur).

% les tirages ne sont pas vides (sans base)
:- begin_tests(etiquettes_tirages).
test(signes_et_voisins, [forall(graine(Nom, _))]) :-
    findall(La-E, ( genere(Nom, _, La, _, _, Atts, _, _), member(att(_, _, _, E), Atts) ), L0), sort(L0, L),
    forall(( member(La, [fr, en]), member(E, [mention, indetermine]) ), assertion(memberchk(La-E, L))).
test(les_six_signes) :-
    findall(S, ( genere(_, _, _, _, _, _, Ss, _), member(S, Ss) ), L0), sort(L0, L),
    assertion(L == [s1, s2, s3, s4, s5, s6]).
:- end_tests(etiquettes_tirages).

% =====================================================================================================================
% § 4 : les invariants
% =====================================================================================================================

identiques(L, S0, S1) :-
    obtenir(L, S0), obtenir(L, S1),
    findall(Id, ( resume(L, S0, Id, res(_, _, C0, _, H0)), resume(L, S1, Id, res(_, _, C1, _, H1)),
                  H0 \== H1, notations(C0, N0), notations(C1, N1), format(user_error, "~w : ~w / ~w~n", [Id, N0, N1]) ),
            Ecarts),
    assertion(Ecarts == []),
    aggregate_all(count, resume(L, S0, _, _), K0), aggregate_all(count, resume(L, S1, _, _), K1),
    assertion(K0 == K1), assertion(K0 > 0).
notations(Cs, Ns) :- findall(N, member(c(N, _, _), Cs), Ns).

:- begin_tests(etiquettes_invariants, [condition(chaine_ou_saut)]).
test(sans_option_aucun_champ, [forall(member(L, [statique, genere]))]) :-
    obtenir(L, []),
    findall(Id-K, resume(L, [], Id, res(_, _, _, [K|_], _)), Vus), assertion(Vus == []).
test(identique_hors_champs, [forall(member(L, [statique, genere]))]) :- identiques(L, [], [etiquettes]).
test(memes_codes_qu_avec_discours_seule) :- identiques(statique, [discours], [discours, etiquettes]).
test(reglage_declare) :-
    lecture(statique, [etiquettes], d2_des_en, res(_, S, _, _, _)), assertion(S == ["etiquettes"]),
    lecture(statique, [], d2_des_en, res(_, S0, _, _, _)), assertion(S0 == []).
% des valeurs voisines du nom de l'option ne l'activent pas
test(valeurs_voisines, [forall(( member(V, [etiquette, 'Etiquettes']), member(Id, [d2_des_en, d3a_fr, d4_plume_fr]) ))]) :-
    lecture(voisins, [V], Id, res(_, _, Cs, Cles, _)), assertion(Cs \== []), assertion(V-Id-Cles == V-Id-[]).
% « sur le chemin du noyau » : la baseline ignore l'option
test(baseline_sans_effet) :-
    identiques(petit, [], [etiquettes]),
    findall(Id-K, resume(petit, [etiquettes], Id, res(_, _, _, [K|_], _)), Vus), assertion(Vus == []).
:- end_tests(etiquettes_invariants).

% --- § 4 : « sans l'option, la sortie est identique à l'octet » à la sortie figée du commit d'avant l'option -----------

% les deux champs qui varient sans que la lecture change : les durées, et l'empreinte des sources (versions.regles)
neutraliser(L0, L) :-
    re_replace("\"couts_ms\": ?\\{[^{}]*\\}", "\"couts_ms\":0", L0, L1, [global]),
    re_replace("\"regles\": ?\"sha256:[0-9a-f]+\"", "\"regles\":0", L1, L, [global]).
empreinte_de_ligne(L, H) :- neutraliser(L, N), crypto_data_hash(N, H, [algorithm(sha256), encoding(utf8)]).

identifiant_et_empreinte(L, Id-H) :-
    atom_json_dict(L, J, []), atom_string(Id, J.document), ramener_a_la_1_10(L, L110), empreinte_de_ligne(L110, H).

% la référence est sous le protocole 1.10 : la ligne 1.11 est ramenée à la 1.10, sans toucher à la référence. On ôte
% meme_sens_suppose, exigé présent dans chaque preuve (codes et diagnostic), on remet le numéro de version, rien d'autre
% (docs/HYPOTHESE_MEME_SENS.md). Témoin : la même lecture puis écriture, sans rien ôter, rend la ligne à l'octet.
ramener_a_la_1_10(L, L110) :-
    atom_json_dict(L, D, [default_tag(json)]), ligne_json(D, Temoin), assertion(Temoin == L),
    assertion(D.protocole == "1.11"),
    maplist(code_sans_meme_sens, D.codes, Cs),
    (   is_dict(D.diagnostic), get_dict(preuves_avant_interruption, D.diagnostic, Es0)
    ->  maplist(preuves_sans_meme_sens, Es0, Es), Dg = D.diagnostic.put(preuves_avant_interruption, Es)
    ;   Dg = D.diagnostic ),
    ligne_json(D.put(_{protocole: "1.10", codes: Cs, diagnostic: Dg}), L110).
code_sans_meme_sens(C0, C) :- preuves_sans_meme_sens(C0.satisfaction, S), C = C0.put(satisfaction, S).
preuves_sans_meme_sens(D0, D) :- maplist([P0, P]>>del_dict(meme_sens_suppose, P0, _, P), D0.preuves, Ps), D = D0.put(preuves, Ps).
ligne_json(D, L) :- with_output_to(string(L), json_fixe:json_fixe_ecrire(current_output, D, [width(0)])).

lignes_du_fichier(F, Ls) :-
    read_file_to_string(F, S, [encoding(utf8)]), split_string(S, "\n", "", Ls0), exclude(==(""), Ls0, Ls).

% la référence ne vaut que sur la base où elle a été relevée (les codes en dépendent)
reference_applicable :-
    chaine_ou_saut, base_figee(B0),
    obtenir(fige, []), fichier_sortie(fige, [], F), lignes_du_fichier(F, [L|_]), atom_json_dict(L, J, []),
    (   J.versions.base == B0, \+ get_dict(index_perime, J.versions.reglages, _) -> true
    ;   format(user_error,
               "test_etiquettes : SAUTÉ (référence figée relevée sur une autre base : ~w ; ici : ~w)~n", [B0, J.versions.base]),
        fail ).

:- begin_tests(etiquettes_sortie_figee, [condition(reference_applicable)]).
test(identique_a_l_octet) :-
    fichier_sortie(fige, [], F), lignes_du_fichier(F, Ls),
    maplist(identifiant_et_empreinte, Ls, Vus),
    findall(Id-H, empreinte_figee(Id, H), Attendus),
    assertion(Vus == Attendus).
:- end_tests(etiquettes_sortie_figee).

% --- § 4 : le lecteur sans l'option (arbres figés ; sans base) ; et avec elle, aucune assertion ne change ---------------

% Les étiquettes sont demandées par l'option de lecture etiquettes(E) (interface : en-tête d'interpreter/8) : sans elle,
% le lecteur n'en calcule aucune, et ni « aucune assertion ne change » ni « ressource absente » ne seraient éprouvés.
lire_ref(Surete, Id, Lecture, Fs, E) :-
    ( Lecture == description -> A = par_construction ; A = requis ),
    arbre_fige(Id, La, T, Ps),
    avec_surete(Surete, interpretation:interpreter(T, La, Lecture, 0, Ps, Fs,
                                                   [ancrage(A), recit_rapporte(true), etiquettes(E)])).

:- begin_tests(etiquettes_lecteur_sans_option).
test(references_presentes) :- aggregate_all(count, ref_lecteur(_, _, _), N), assertion(N >= 20).
test(identique_a_la_reference, [forall(ref_lecteur(Id, L, Ref))]) :-
    lire_ref([], Id, L, Fs, E), assertion(Id-L-Fs == Id-L-Ref), assertion(Id-L-E == Id-L-[]).
test(valeurs_voisines, [forall(( member(V, [etiquette, 'Etiquettes', etiquettes_]), ref_lecteur(Id, description, Ref) ))]) :-
    lire_ref([V], Id, description, Fs, E), assertion(V-Id-Fs == V-Id-Ref), assertion(V-Id-E == V-Id-[]).
:- end_tests(etiquettes_lecteur_sans_option).

:- begin_tests(etiquettes_lecteur_avec_option, [condition(base_ou_saut)]).
% toute assertion de la lecture sans l'option est là, inchangée (portées, polarités, modalités comprises)
test(aucune_assertion_ne_change, [forall(ref_lecteur(Id, L, Ref))]) :-
    lire_ref([etiquettes], Id, L, Fs, E), assertion(is_list(E)),
    exclude({Fs}/[A]>>memberchk(A, Fs), Ref, Manquantes), assertion(Id-L-Manquantes == Id-L-[]),
    forall(( member(K, [portee, polarite, modalite, enonciateur]), G =.. [K, _, _] ),
           ( aggregate_all(count, member(G, Fs), N1), aggregate_all(count, member(G, Ref), N0),
             assertion(Id-K-N1 == Id-K-N0) )).
% le calcul des étiquettes a bien lieu sur ces arbres (sans quoi le test ci-dessus ne dirait rien)
test(des_etiquettes_sont_calculees) :-
    aggregate_all(count, ( ref_lecteur(Id, description, _), lire_ref([etiquettes], Id, description, _, E), E \== [] ), N),
    assertion(N > 0).
:- end_tests(etiquettes_lecteur_avec_option).

% --- § 2 : les deux classes nouvelles ----------------------------------------------------------------------------------

:- begin_tests(etiquettes_classes, [condition(base_ou_saut)]).
% self-portrait 104169935, portrait (image d'une personne) 103987079 ; 107202391 est le portrait en mots
test(dans_la_classe, [forall(member(C-S, [autoportrait-104169935, portrait-103987079, portrait-104169935]))]) :-
    assertion(figuration_lexique:classe_figuration(C, S)).
test(hyponyme_du_portrait) :-
    forall(wordnet:hyp(S, 103987079), assertion(figuration_lexique:classe_figuration(portrait, S))).
test(hors_de_la_classe, [forall(member(C-S, [autoportrait-103987079, portrait-107202391]))]) :-
    assertion(\+ figuration_lexique:classe_figuration(C, S)).
:- end_tests(etiquettes_classes).

% =====================================================================================================================
% § 3 : le validateur du protocole les connaît
% =====================================================================================================================

ligne_json(Lot, Surete, Id, J) :-
    obtenir(Lot, Surete), fichier_sortie(Lot, Surete, F), atom_string(Id, IdS),
    lignes_du_fichier(F, Ls), member(L, Ls), atom_json_dict(L, J, []), J.document == IdS, !.

% temoins_etiquetes(+E, +Code0, -Code) : chaque témoin d'entité de chaque preuve porte E
temoins_etiquetes(E, C0, C) :-
    Ps0 = C0.satisfaction.preuves, maplist(preuve_etiquetee(E), Ps0, Ps),
    C = C0.put(satisfaction, C0.satisfaction.put(preuves, Ps)).
preuve_etiquetee(E, P0, P0.put(temoins, Ts)) :- maplist(temoin_etiquete(E), P0.temoins, Ts).
temoin_etiquete(E, T0, T) :-
    ( T0.assertion \== null, sub_string(T0.assertion, 0, _, _, "entite(") -> T = T0.put(perimetre, E) ; T = T0 ).

tout_appuye_par_une_entite(C) :-
    forall(member(P, C.satisfaction.preuves),
           ( member(T, P.temoins), T.assertion \== null, sub_string(T.assertion, 0, _, _, "entite(") )).

% injecte(+E, +Regles, -Document) : la sortie SANS l'option, où le premier code appuyé par des entités est étiqueté et
% où le réglage `surete` dit l'option (§ 3 : sans elle, les champs sont refusés)
injecte(E, Regles, J) :-
    ligne_json(statique, [], d2_des_en, J0), Cs0 = J0.codes,
    once(( nth0(I, Cs0, C0, Reste), tout_appuye_par_une_entite(C0) )),
    temoins_etiquetes(E, C0, C1), C = C1.put(perimetre_appui, _{etiquette: E, regles: Regles, version: "1.3"}),
    nth0(I, Cs, C, Reste), J1 = J0.put(codes, Cs), reglee(["etiquettes"], J1, J).
reglee(Surete, J0, J) :-
    get_dict(versions, J0, V0), get_dict(reglages, V0, R0), put_dict(surete, R0, Surete, R), put_dict(reglages, V0, R, V),
    put_dict(versions, J0, V, J).

% muter(+Nom, +Document, -Document mauvais) : le premier code étiqueté est abîmé
muter(M, J0, J) :-
    once(( nth0(I, J0.codes, C0, Reste), get_dict(perimetre_appui, C0, _) )),
    muter_code(M, C0, C), nth0(I, Cs, C, Reste), put_dict(codes, J0, Cs, J).

muter_code(etiquette(V), C0, C) :- changer_l_appui(C0, etiquette, V, C).
muter_code(regles(V), C0, C) :- changer_l_appui(C0, regles, V, C).
muter_code(version(V), C0, C) :- changer_l_appui(C0, version, V, C).
muter_code(champ_en_trop, C0, C) :- changer_l_appui(C0, autre, "x", C).
muter_code(sans(K), C0, C) :- get_dict(perimetre_appui, C0, P0), del_dict(K, P0, _, P), put_dict(perimetre_appui, C0, P, C).
muter_code(pas_un_objet, C0, C) :- put_dict(perimetre_appui, C0, "mention", C).
muter_code(sur_la_preuve, C0, C) :-
    get_dict(perimetre_appui, C0, A), get_dict(satisfaction, C0, S0), get_dict(preuves, S0, [P0|Ps]),
    put_dict(perimetre_appui, P0, A, P), put_dict(preuves, S0, [P|Ps], S), put_dict(satisfaction, C0, S, C).
muter_code(temoin(V), C0, C) :- temoins_etiquetes(V, C0, C).

changer_l_appui(C0, K, V, C) :- get_dict(perimetre_appui, C0, P0), put_dict(K, P0, V, P), put_dict(perimetre_appui, C0, P, C).

mutation(etiquette("contenu")).
mutation(etiquette("Oeuvre")).
mutation(etiquette("")).
mutation(etiquette(null)).
mutation(regles(["D1"])).
mutation(regles(["D2", "E-autre"])).
mutation(regles("D2")).
mutation(version("2.0")).
mutation(version("1.0")).
mutation(champ_en_trop).
mutation(sans(etiquette)).
mutation(sans(regles)).
mutation(sans(version)).
mutation(pas_un_objet).
mutation(sur_la_preuve).
mutation(temoin("contenu")).
mutation(temoin(3)).

:- begin_tests(etiquettes_validateur, [condition(chaine_ou_saut)]).
test(sortie_avec_l_option_conforme,
     [forall(member(Id, [s3_mixte_en, s3_mixte_fr, es1_obj_en, ep_sous_en, conflit_en, d2_des_en]))]) :-
    ligne_json(statique, [etiquettes], Id, J), findall(K, cle_de_perimetre(J, K), Ks),
    assertion(( Id \== aucun, memberchk(perimetre, Ks), memberchk(perimetre_appui, Ks) )),
    valider_sortie(J, Es), assertion(Id-Es == Id-[]).
test(accepte, [forall(member(E-Rs, ["mention"-["D2"], "oeuvre"-["D3-a"],
                                   "indetermine"-["D2", "D3-a", "D3-b", "D3-c", "D3-d", "D4", "E-complement", "E-coref",
                                                  "E-pluriel", "E-reprise", "E-sens", "E-sujet"]]))]) :-
    injecte(E, Rs, J), valider_sortie(J, Es), assertion(E-Es == E-[]).
test(refuse, [forall(mutation(M))]) :-
    injecte("mention", ["D2"], J0), valider_sortie(J0, Es0), assertion(Es0 == []),
    once(muter(M, J0, J)), valider_sortie(J, Es), assertion(M-Es \== M-[]).
% § 3 : « les refuse quand versions.reglages.surete ne contient pas etiquettes » ; voisin : l'option parmi d'autres
test(refuse_sans_l_option, [forall(member(S, [[], ["discours"]]))]) :-
    injecte("mention", ["D2"], J0), reglee(S, J0, J), valider_sortie(J, Es), assertion(S-Es \== S-[]).
test(accepte_l_option_parmi_d_autres) :-
    injecte("mention", ["D2"], J0), reglee(["discours", "etiquettes"], J0, J), valider_sortie(J, Es), assertion(Es == []).
% le champ d'un témoin seul est refusé de même sans l'option ; avec elle, un code sans champ est admis
test(temoin_seul, [forall(member(S-Admis, [[]-non, ["etiquettes"]-oui]))]) :-
    ligne_json(statique, [], d2_des_en, J0), once(( nth0(I, J0.codes, C0, Reste), tout_appuye_par_une_entite(C0) )),
    temoins_etiquetes("mention", C0, C), nth0(I, Cs, C, Reste), put_dict(codes, J0, Cs, J1), reglee(S, J1, J),
    valider_sortie(J, Es), ( Admis == oui -> assertion(Es == []) ; assertion(Es \== []) ).
% « refuse une étiquette de code oeuvre ou mention dont un témoin étiqueté dit autre chose » ; voisin : « indetermine »
test(contredit, [forall(member(C-T, ["oeuvre"-"mention", "oeuvre"-"indetermine", "mention"-"oeuvre", "mention"-"indetermine"]))]) :-
    injecte("mention", ["D2"], J0), abimer_le_code_et_ses_temoins(C, T, J0, J), valider_sortie(J, Es), assertion(C-T-Es \== C-T-[]).
test(indetermine_admet, [forall(member(T, ["oeuvre", "mention", "indetermine"]))]) :-
    injecte("mention", ["D2"], J0), abimer_le_code_et_ses_temoins("indetermine", T, J0, J), valider_sortie(J, Es),
    assertion(T-Es == T-[]).
% le premier code étiqueté dit C, ses témoins disent T
abimer_le_code_et_ses_temoins(C, T, J0, J) :-
    once(( nth0(I, J0.codes, C0, Reste), get_dict(perimetre_appui, C0, _) )),
    changer_l_appui(C0, etiquette, C, C1), temoins_etiquetes(T, C1, C2), nth0(I, Cs, C2, Reste), put_dict(codes, J0, Cs, J).
:- end_tests(etiquettes_validateur).

% =====================================================================================================================
% § 2 : « une ressource absente est une erreur, comme pour discours » : un processus à part, sans base
% =====================================================================================================================

abolir_wordnet :-
    forall(member(N/A, [s/6, hyp/2, ins/2, sim/2, mp/2, mm/2, ms/2, lexfile/2, der/4, per/4]), abolish(wordnet:N/A)).

% Mode = sans_wordnet | sans_wolf (WordNet minuscule, pas de WOLF) ; aide_portee déclare ces prédicats « dynamic »
enfant_ressource(Mode, Id, Surete) :-
    abolish(ressources:wolf/2),
    ( Mode == sans_wordnet -> abolir_wordnet ; true ),
    (   Mode == sans_wolf
    ->  assertz(wordnet:s(100000001, 1, cup, n, 1, 0)), assertz(wordnet:lexfile(100000001, 'noun.artifact')),
        assertz(wordnet:hyp(100000001, 100000002))
    ;   true ),
    (   catch(lire_ref(Surete, Id, description, _, _), error(F, _), true)
    ->  ( nonvar(F) -> format("ERREUR ~q~n", [F]) ; format("SANS_ERREUR~n") )
    ;   format("ECHEC~n") ).

lire_fils(Mode, Id, Surete, Sortie) :-
    dossier_etiq(D), directory_file_path(D, 'test_etiquettes.pl', Fichier),
    format(atom(But), "~q", [enfant_ressource(Mode, Id, Surete)]),
    process_create(path(swipl), ['-q', '-g', But, '-t', 'halt', Fichier],
                   [ stdout(pipe(O)), stderr(null), process(Pid),
                     environment(['OEDIPAMAAS_BASE'='', 'LANG'='C.UTF-8']) ]),
    set_stream(O, encoding(utf8)), read_string(O, _, Sortie), close(O), process_wait(Pid, _).

% le premier arbre figé d'une langue
arbre_de(La, Id) :- once(arbre_fige(Id, La, _, _)).

:- begin_tests(etiquettes_ressources_absentes).
test(temoin_sans_option, [forall(( member(Mode, [sans_wordnet, sans_wolf]), arbre_de(fr, Id) ))]) :-
    lire_fils(Mode, Id, [], S), assertion(Mode-S == Mode-"SANS_ERREUR\n").
test(absente_est_une_erreur,
     [forall(member(Mode-La, [sans_wordnet-en, sans_wordnet-fr, sans_wolf-fr]))]) :-
    arbre_de(La, Id), lire_fils(Mode, Id, [etiquettes], S),
    assertion(sub_string(S, 0, _, _, "ERREUR existence_error(")).
:- end_tests(etiquettes_ressources_absentes).
