/*  Les témoins admissibles des liens lexicaux d'une preuve rendue : accès en lecture seule (satisfaction:temoins_admissibles/3) et
    champ facultatif `preuves[].temoins_admissibles` de la commande (option --temoins-admissibles, désactivée par défaut).

    Contrat : l'ensemble des témoins est celui de satisfaction:liens_pos/7 ; l'accès ne change ni les conclusions, ni les preuves,
    ni leur ordre, ni le vérificateur, ni le budget consommé ; sans l'option, la sortie est celle de main octet pour octet ; avec
    elle, seul le champ nouveau s'ajoute.

    Toujours lancés : un K synthétique (module temoins_k) et le contrôle du protocole.

    Le contrôle d'égalité sur un lot réel (groupe egalite_lot_reel) est sauté sans OEDIPAMAAS_EGALITE. Il compare trois sorties
    d'un même lot, faites aux mêmes réglages (base reconstruite pour chaque code, même K), rangées dans le dossier
    OEDIPAMAAS_EGALITE :
        entree.jsonl   le lot
        main.jsonl     le code de origin/main, sans option
        sans.jsonl     le code de la branche, sans option
        avec.jsonl     le code de la branche, avec --temoins-admissibles
    Commandes (BASE_x : la base reconstruite pour le code x par outils/base/reconstruire_chaine.pl) :
        swipl x/oedipamaas/socle/commande.pl --base BASE_x --k K --entree entree.jsonl --sortie x.jsonl [--temoins-admissibles]
        OEDIPAMAAS_EGALITE=DOSSIER swipl --stack-limit=6g -g "run_tests(egalite_lot_reel)" -t halt test_temoins_admissibles.pl
    Une ligne du lot réel pèse jusqu'à des dizaines de Mo : la pile par défaut ne suffit pas. Le délai par document de la commande
    rend la sortie d'un document interrompu dépendante de l'horloge : ces documents se comparent avec un délai plus long, le même
    pour les trois passes.
    Comparaison sans/main : le texte de chaque ligne, octet pour octet, couts_ms retiré et l'empreinte des sources
    (versions.regles, qui change avec tout fichier source du noyau, par construction) remplacée ; les empreintes de main.jsonl et
    de sans.jsonl sont chacune uniques et différentes entre elles. Comparaison avec/sans : couts_ms retiré, puis, en retirant le
    seul champ temoins_admissibles de avec.jsonl, le même texte octet pour octet.  */
:- use_module('../../oedipamaas/socle/satisfaction').
:- use_module('../../oedipamaas/socle/protocole').
:- use_module('../../oedipamaas/socle/sortie_noyau').
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(aggregate)).
:- use_module(library(json)).
:- use_module(library(readutil)).

% --- un K synthétique ---------------------------------------------------------------------------------------------------------
% « bank » : trois sens, deux sous thing (chemin, lecture supposée) ; « dog » : deux sens, tous sous animal (couverture)
temoins_k:version(essai_temoins).
temoins_k:sens(en, n, bank, s_berge).
temoins_k:sens(en, n, bank, s_guichet).
temoins_k:sens(en, n, bank, s_virage).
temoins_k:sens(en, n, dog, s_chien).
temoins_k:sens(en, n, dog, s_canide).
temoins_k:concept(animal).
temoins_k:concept(thing).
temoins_k:sous(s_berge, thing).
temoins_k:sous(s_guichet, thing).
temoins_k:sous(s_chien, animal).
temoins_k:sous(s_canide, animal).
temoins_k:exhaustif(sens(en, n, dog)).
temoins_k:inclus(_, _) :- fail.
temoins_k:cle_de_nom(Nom, Nom).
temoins_k:fondement(_, attestee(essai)).

graphe(Fs, [texte("x"), doc(en, inconnu)|G]) :-
    findall(E, ( member(F, Fs), F = entite(E, _, _) ), Es),
    findall(Q, ( member(E, Es), member(Q, [polarite(E, pos), modalite(E, affirme), portee(E, represente), enonciateur(E, auteur)]) ), Qs),
    findall(passage(P, 0, 1), ( member(F, Fs), arg(_, F, P), atom(P), sub_atom(P, 0, 2, _, p_) ), Ps0), sort(Ps0, Ps),
    append([Fs, Qs, Ps], G).

graphe_essai(G) :- graphe([entite(e1, bank, p_1), entite(e2, dog, p_2)], G).
requete_essai(requete(q, et([type(v(x), thing), type(v(y), animal)]))).
% la condition d'une justification est le chemin de l'atome dans la formule : [1], [2]

resultat_essai(Opts, R) :-
    graphe_essai(G), requete_essai(Q), satisfaire(temoins_k, G, Q, [langue_requete(en)|Opts], R).
preuves_essai(Ps) :- resultat_essai([], resultat(_, Ps, _)).

% le nombre d'appuis examinés pendant Goal (satisfaction:compter/1 : le budget)
appuis_examines(Goal, N) :-
    flag(temoins_compter, _, 0),
    setup_call_cleanup(
        wrap_predicate(satisfaction:compter(_), temoins_compte, W, ( flag(temoins_compter, N0, N0 + 1), W )),
        call(Goal),
        unwrap_predicate(satisfaction:compter/1, temoins_compte)),
    flag(temoins_compter, N, N).

:- begin_tests(temoins_acces).

test(les_temoins_sont_ceux_de_liens_pos) :-
    preuves_essai(Ps), Ps = [_|_],
    temoins_admissibles(temoins_k, Ps, Ls), same_length(Ps, Ls),
    forall(member(L, Ls), length(L, 2)),                                 % deux liens lexicaux par preuve
    forall(( member(L, Ls), member(temoins(C, A, Cat, W, T, Genre, S0, Ss), L) ),
           ( assertion(memberchk(S0, Ss)),
             satisfaction:categorie(A, Cat, T),
             satisfaction:liens_pos(temoins_k, en, en, Cat, W, T, Liens),
             findall(S, member(l(S, _, _, _), Liens), S1), sort(S1, S2), assertion(S2 == Ss),
             assertion(memberchk(C-Genre-W-Ss, [[1]-chemin-bank-[s_berge, s_guichet], [2]-couverture-dog-[s_canide, s_chien]])) )).

test(un_resultat_par_preuve_deterministe) :-
    preuves_essai(Ps),
    findall(Ls, temoins_admissibles(temoins_k, Ps, Ls), Toutes), assertion(Toutes = [_]).

test(aucun_appui_examine_ni_budget) :-
    preuves_essai(Ps),
    appuis_examines(temoins_admissibles(temoins_k, Ps, _), N), assertion(N == 0),
    appuis_examines(preuves_essai(_), N1), assertion(N1 > 0).                  % contrôle négatif : la mesure compte

test(ni_les_preuves_ni_leur_ordre_ni_le_statut_ne_changent) :-
    resultat_essai([], R0), R0 = resultat(_, Ps, _),
    temoins_admissibles(temoins_k, Ps, _),
    resultat_essai([], R1), assertion(R1 == R0),
    resultat_essai([memo(non)], R2), assertion(R2 == R0).

% au budget près : le plus petit budget qui conclut est le même avant et après l'accès
test(le_budget_qui_suffit_est_inchange) :-
    oublier_tables,
    budget_minimal(B0), preuves_essai(Ps), temoins_admissibles(temoins_k, Ps, _), budget_minimal(B1),
    assertion(B0 == B1).

% le résultat est lu après coup : satisfaire/5 n'est pas appelé avec une sortie partiellement liée
budget_minimal(B) :- between(1, 1000, B), resultat_essai([budget(B)], R), R = resultat(_, _, complet), !.

test(sans_les_tables_le_meme_resultat) :-
    preuves_essai(Ps), temoins_admissibles(temoins_k, Ps, L1),
    oublier_tables, temoins_admissibles(temoins_k, Ps, L2), assertion(L1 == L2).

test(un_temoin_hors_admissibles_est_une_erreur, throws(error(temoin_hors_admissibles(_, bank, s_virage, _), _))) :-
    preuves_essai([P|_]), P = preuve(Id, Vs, Rg, S, Js, Hs),
    select(j([1], A, appui(O, E, Pa, chemin(bank, [_|Ch]))), Js, Reste),
    Faux = preuve(Id, Vs, Rg, S, [j([1], A, appui(O, E, Pa, chemin(bank, [s_virage|Ch])))|Reste], Hs),
    temoins_admissibles(temoins_k, [Faux], _).

test(autre_chose_qu_une_preuve_est_refusee, throws(error(domain_error(preuve_du_noyau, rien), _))) :-
    temoins_admissibles(temoins_k, [rien], _).

test(aucune_preuve_aucun_temoin, Ls == []) :-
    temoins_admissibles(temoins_k, [], Ls).

:- end_tests(temoins_acces).

% --- la traduction en JSON et le protocole --------------------------------------------------------------------------------------

codes_essai(Codes, Js0) :-
    preuves_essai(Ps),
    Codes = [code('25F', conditionnel, Ps, annexe(complet, aucune)), code('11A', sans_suffisante, [], annexe(complet, aucune))],
    findall(_{terme: T}, ( member(P, Ps), format(string(T), "~q", [P]) ), PJs),
    Js0 = [_{notation: "25F", satisfaction: _{statut: "conditionnel", preuves: PJs}}].

:- begin_tests(temoins_json).

test(le_champ_s_ajoute_et_rien_d_autre) :-
    codes_essai(Codes, Js0), avec_temoins_admissibles(temoins_k, Codes, Js0, Js),
    Js0 = [J0], Js = [J],
    get_dict(satisfaction, J0, S0), get_dict(satisfaction, J, S), get_dict(preuves, S0, P0s), get_dict(preuves, S, Ps),
    same_length(P0s, Ps),
    forall(nth1(I, Ps, P), ( nth1(I, P0s, P0), del_dict(temoins_admissibles, P, Ls, Sans), assertion(Sans == P0),
                             length(Ls, 2) )),
    put_dict(satisfaction, J, S0, Jr), assertion(Jr == J0).

test(les_chaines_du_champ) :-
    codes_essai(Codes, Js0), avec_temoins_admissibles(temoins_k, Codes, Js0, [J]),
    get_dict(satisfaction, J, S), get_dict(preuves, S, [P|_]), get_dict(temoins_admissibles, P, [L1|_]),
    assertion(L1 =@= _{condition: "[1]", atome: "type(v(x),thing)", categorie: n, mot: "bank", type: "thing", lien: chemin,
                      temoin: "s_berge", temoins: ["s_berge", "s_guichet"]}).

test(une_notation_sans_code_est_une_erreur, throws(error(domain_error(notation_d_un_seul_code, "99Z"), _))) :-
    codes_essai(Codes, _), avec_temoins_admissibles(temoins_k, Codes, [_{notation: "99Z", satisfaction: _{preuves: []}}], _).

test(des_preuves_en_nombre_different_sont_une_erreur, throws(error(domain_error(preuves_traduites, []), _))) :-
    codes_essai(Codes, _), avec_temoins_admissibles(temoins_k, Codes, [_{notation: "25F", satisfaction: _{preuves: []}}], _).

test(les_preuves_avant_interruption) :-
    preuves_essai(Ps), findall(_{terme: "t"}, member(_, Ps), PJs),
    avec_temoins_avant_interruption(temoins_k, [pi('25F', Ps)], [_{notation: "25F", preuves: PJs}], [E]),
    get_dict(preuves, E, [P|_]), get_dict(temoins_admissibles, P, [_, _]).

:- end_tests(temoins_json).

% le contrôle du protocole, sur le champ seul (protocole:c_preuve/4 : la forme d'une preuve)
champ_accepte(Champ) :- erreurs_du_champ(Champ, Es), Es == [].
erreurs_du_champ(Champ, Es) :-
    findall(E, protocole:t_liste(protocole:c_temoins_d_un_lien, c, Champ, E), Es).

lien_valide(_{condition: "[1]", atome: "type(v(x),thing)", categorie: "n", mot: "bank", type: "thing", lien: "chemin",
              temoin: "s_berge", temoins: ["s_berge", "s_guichet"]}).

:- begin_tests(temoins_protocole).

test(un_champ_bien_forme_est_accepte) :-
    lien_valide(L), champ_accepte([L]), champ_accepte([]).

test(un_champ_hors_forme_est_refuse, [forall(member(K-V, [lien-"egal", categorie-"z", temoins-[], temoin-"s_virage", temoins-"s_berge", mot-""]))]) :-
    lien_valide(L0), put_dict(K, L0, V, L), \+ champ_accepte([L]).

test(un_champ_manquant_ou_en_trop_est_refuse) :-
    lien_valide(L0), del_dict(temoins, L0, _, L1), \+ champ_accepte([L1]),
    \+ champ_accepte([L0.put(autre, "x")]).

test(la_preuve_de_1_7_admet_le_champ_facultatif_les_anterieures_non) :-
    lien_valide(L),
    P = _{referents: _{}, belnap: "V", derivation: _{positive: true, negative: false}, certification: _{positive: false, negative: false},
          verificateur: "accepte", hypotheses: [], terme: "t", appui_lexical: "mot_egal_type", rang: 1, temoins_admissibles: [L]},
    erreurs_de_preuve("1.7", P, E7), assertion(\+ sub_term("champ hors de la forme", E7)),
    del_dict(rang, P, _, P6),
    erreurs_de_preuve("1.6", P6, E6), assertion(sub_term("champ hors de la forme", E6)).

erreurs_de_preuve(Version, P, Es) :-
    findall(E, protocole:c_preuve(_{protocole: Version}, c, P, E), Es).

:- end_tests(temoins_protocole).

:- begin_tests(temoins_commande).

test(l_option_est_desactivee_par_defaut) :-
    oedipamaas:analyser_argv(['--base', x, '--texte', t], O), assertion(\+ get_dict('temoins-admissibles', O, _)).
test(l_option_est_reconnue) :-
    oedipamaas:analyser_argv(['--base', x, '--texte', t, '--temoins-admissibles'], O), assertion(O.'temoins-admissibles' == true).
test(l_option_sans_valeur, throws(usage(_))) :-
    oedipamaas:analyser_argv(['--temoins-admissibles=oui'], _).
test(la_baseline_la_refuse, throws(usage(_))) :-
    oedipamaas:analyser_argv(['--temoins-admissibles', '--raisonneur', 'historique-t1t2'], _).

:- end_tests(temoins_commande).

% --- le contrôle d'égalité sur un lot réel ---------------------------------------------------------------------------------------
% Les sorties font des centaines de mégaoctets : elles sont lues ligne à ligne, plusieurs fichiers de front.

egalite_dossier(D) :- getenv('OEDIPAMAAS_EGALITE', D), D \== ''.

% de_front(+Noms, :Pas, +E0, -E) : Pas(LignesDeMemeRang, E0, E) sur chaque rang ; des fichiers de longueurs différentes sont une erreur
:- meta_predicate de_front(+, 3, +, -).
de_front(Noms, Pas, E0, E) :-
    egalite_dossier(D),
    setup_call_cleanup(maplist(ouvrir(D), Noms, Fluxs), rangs(Fluxs, Pas, 0, N, E0, E), maplist(close, Fluxs)),
    N > 0.
ouvrir(D, Nom, S) :- directory_file_path(D, Nom, F), open(F, read, S, [encoding(utf8)]).
rangs(Fluxs, Pas, N0, N, E0, E) :-
    maplist(ligne_suivante, Fluxs, Ls),
    (   maplist(==(end_of_file), Ls) -> N = N0, E = E0
    ;   memberchk(end_of_file, Ls) -> throw(error(sorties_de_longueurs_differentes(N0), _))
    ;   call(Pas, Ls, E0, E1), N1 is N0 + 1, rangs(Fluxs, Pas, N1, N, E1, E)
    ).
ligne_suivante(S, L) :-
    read_line_to_string(S, L0), ( L0 == "" -> ligne_suivante(S, L) ; L = L0 ).
dict_de(L, D) :- atom_json_dict(L, D, []).

% le texte d'une ligne sans l'objet couts_ms (un objet de nombres, sans accolade ni chaîne imbriquée) ; l'écriture JSON met une
% espace avant un objet ou une liste en valeur
sans_couts(L0, L) :-
    (   sub_string(L0, I, N, _, "\"couts_ms\":")
    ->  D is I + N, sub_string(L0, D, _, 0, Reste),
        ( ( sub_string(Reste, 0, _, _, " {") ; sub_string(Reste, 0, _, _, "{") ) -> true ; domain_error(objet_couts_ms, I) ),
        once(sub_string(Reste, _, 1, Apres, "}")),
        sub_string(L0, 0, I, _, Avant), sub_string(Reste, _, Apres, 0, Suite), string_concat(Avant, Suite, L)
    ;   L = L0
    ).
% l'empreinte des sources, versions.regles : sa valeur, et le texte où elle est remplacée
sans_empreinte(L0, E, L) :-
    sub_string(L0, I, N, _, "\"regles\":\"sha256:"), !,
    D is I + N, sub_string(L0, D, 64, _, E), F is D + 64,
    sub_string(L0, 0, D, _, Avant), sub_string(L0, F, _, 0, Apres), atomics_to_string([Avant, "EMPREINTE", Apres], L).

% le texte sans le champ temoins_admissibles : chaque occurrence, de la virgule qui la précède au crochet qui ferme sa liste
% (les crochets des chaînes JSON ne comptent pas)
sans_champ(L0, L) :-
    atomic_list_concat(Parties, ',"temoins_admissibles":', L0),
    Parties = [P0|Ps], maplist(apres_la_liste, Ps, Suites), atomics_to_string([P0|Suites], L).
apres_la_liste(Partie, Suite) :-
    atom_codes(Partie, Cs0), ouvrir_la_liste(Cs0, Cs), fermer(Cs, 1, R), string_codes(Suite, R).
ouvrir_la_liste([0' , 0'[|Cs], Cs) :- !.
ouvrir_la_liste([0'[|Cs], Cs) :- !.
ouvrir_la_liste(Cs, _) :- length(P, 40), ( append(P, _, Cs) -> true ; P = Cs ), atom_codes(A, P), domain_error(liste_temoins_admissibles, A).
fermer(Cs, 0, Cs) :- !.
fermer([0'"|Cs], N, R) :- !, chaine(Cs, Cs1), fermer(Cs1, N, R).
fermer([0'[|Cs], N, R) :- !, N1 is N + 1, fermer(Cs, N1, R).
fermer([0']|Cs], N, R) :- !, N1 is N - 1, fermer(Cs, N1, R).
fermer([_|Cs], N, R) :- fermer(Cs, N, R).
chaine([0'\\, _|Cs], R) :- !, chaine(Cs, R).
chaine([0'"|Cs], Cs) :- !.
chaine([_|Cs], R) :- chaine(Cs, R).

pas_documents([E, M, S, A], N0, N) :-
    dict_de(E, DE), get_dict(id, DE, Id),
    forall(member(L, [M, S, A]), ( dict_de(L, D), get_dict(document, D, I), assertion(I == Id) )),
    N is N0 + 1.
% comme main : les octets, couts_ms retiré et l'empreinte des sources remplacée
pas_comme_main([Lm, Ls], Ds0-Ms0-Bs0, Ds-Ms-Bs) :-
    sans_couts(Lm, A), sans_empreinte(A, Em, A1), sans_couts(Ls, B), sans_empreinte(B, Es, B1),
    ( A1 == B1 -> Ds = Ds0 ; dict_de(Lm, D), Ds = [D.document|Ds0] ),
    ord_add_element(Ms0, Em, Ms), ord_add_element(Bs0, Es, Bs).
pas_seul_le_champ([Ls, La], Ds0, Ds) :-
    sans_couts(Ls, X), sans_couts(La, Y0), sans_champ(Y0, Y),
    assertion(\+ sub_string(Ls, _, _, _, "temoins_admissibles")),
    ( X == Y -> Ds = Ds0 ; dict_de(Ls, D), Ds = [D.document|Ds0] ).
pas_champ([La], NP0-NL0, NP-NL) :-
    dict_de(La, D), findall(N, ( preuve_de(D, P), entrees_fideles(P, N) ), Ns),
    length(Ns, K), sum_list(Ns, S), NP is NP0 + K, NL is NL0 + S.
pas_protocole([Ls, La], N0, N) :-
    forall(member(L, [Ls, La]), ( dict_de(L, D), valider_sortie(D, Es), assertion(Es == []) )),
    N is N0 + 1.

preuve_de(D, P) :-
    get_dict(codes, D, Cs), is_list(Cs), member(C, Cs), member(P, C.satisfaction.preuves).
preuve_de(D, P) :-
    get_dict(diagnostic, D, Dg), is_dict(Dg), get_dict(preuves_avant_interruption, Dg, Av), is_list(Av),
    member(E, Av), member(P, E.preuves).
% le champ a une entrée par justification à lien lexical du terme de la preuve, avec le mot et le témoin de ce lien
entrees_fideles(P, N) :-
    term_string(preuve(_, _, _, _, Js, _), P.terme),
    findall(M-T, ( member(j(_, _, appui(_, _, _, Lien)), Js), lien_du_terme(Lien, W, S0),
                   format(string(M), "~w", [W]), format(string(T), "~q", [S0]) ), Attendus),
    findall(M-T, ( member(E, P.temoins_admissibles), get_dict(mot, E, M), get_dict(temoin, E, T) ), Ecrits),
    length(Ecrits, N),
    ( Ecrits == Attendus -> true ; assertion(Ecrits == Attendus) ).
lien_du_terme(couverture(W, S0, _), W, S0).
lien_du_terme(chemin(W, [S0|_]), W, S0).

:- begin_tests(egalite_lot_reel, [condition(egalite_dossier(_))]).

test(les_memes_documents_dans_le_meme_ordre) :-
    de_front(['entree.jsonl', 'main.jsonl', 'sans.jsonl', 'avec.jsonl'], pas_documents, 0, N),
    format(user_error, "~n% egalite : ~d documents~n", [N]).

test(sans_l_option_octet_pour_octet_comme_main) :-
    de_front(['main.jsonl', 'sans.jsonl'], pas_comme_main, []-[]-[], Ds-Ms-Bs),
    assertion(Ds == []),
    assertion(Ms = [_]), assertion(Bs = [_]), assertion(Ms \== Bs).

test(avec_l_option_seul_le_champ_s_ajoute) :-
    de_front(['sans.jsonl', 'avec.jsonl'], pas_seul_le_champ, [], Ds), assertion(Ds == []).

test(le_champ_suit_les_liens_lexicaux_de_chaque_preuve) :-
    de_front(['avec.jsonl'], pas_champ, 0-0, NP-NL),
    assertion(NP > 0), assertion(NL > 0),
    format(user_error, "~n% egalite : ~d preuves, ~d liens lexicaux~n", [NP, NL]).

test(toutes_les_lignes_sont_conformes_au_protocole) :-
    de_front(['sans.jsonl', 'avec.jsonl'], pas_protocole, 0, N), assertion(N > 0).

:- end_tests(egalite_lot_reel).
