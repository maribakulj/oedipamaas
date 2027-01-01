/*  Tests indépendants de l'hypothèse de même sens (protocole 1.11), d'après la seule spécification docs/HYPOTHESE_MEME_SENS.md,
    version 1.0. Les valeurs attendues viennent d'elle : le texte de `enonce` (§ 2), la forme de l'élément (§ 2), les règles M1 à
    M8, le validateur (§ 3), le mode attestees_seules (§ 4) et les cas d'acceptation (§ 5). Du code, seules les interfaces sont
    lues : codage:coder/5, sortie_noyau:codes_vers_json/6, preuves_avant_interruption_json/5, protocole:valider_sortie/2,
    outils/sortie/fusion_rangs.pl et la commande ; les valeurs d'un témoin (referent, champ, debut, fin, mot, atome) sont des
    entrées, que l'élément recopie.

    Groupes :
      meme_sens_validateur    § 3, sans données ;
      meme_sens_traduction    M1 à M5, M7, M8, M6, sur de petits graphes et les K d'essai k_identite_essai et k_identite_alias ;
      meme_sens_mode          § 4 avec un K d'essai privé de faits d'exhaustivité (sans donnée extérieure) ;
      meme_sens_proprietes    graphes tirés (graine 20270101, ou OEDIPAMAAS_GRAINE_MEME_SENS) ; retirer le champ et remettre la
                              1.10 donne une sortie valide en 1.10 ;
      meme_sens_fusion        § 3, dernière phrase : la fusion des deux passes garde le champ ;
      meme_sens_bout_en_bout  § 5 et § 4 par la commande, sur la base (sauté sans elle) ;
      meme_sens_reference_110 § 5, dernière phrase : hors protocole, champ et ce que la version entraîne, la sortie est celle du code
                              d'avant (OEDIPAMAAS_REF_110, défaut 5a060f36, le commit de la spécification).

    Bout en bout : OEDIPAMAAS_BASE, OEDIPAMAAS_UDPIPE, OEDIPAMAAS_MODELES, OEDIPAMAAS_K_COMPLET_ESSAI et
    OEDIPAMAAS_K_ATTESTEES_ESSAI (dossiers de K compilés, hors dépôt). Absentes, le groupe est SAUTÉ et le dit. Une base qui n'a
    pas été produite par le code testé est refusée par la commande (index_perime) : la reconstruire, ou poser
    OEDIPAMAAS_INDEX_PERIME=accepter (docs/TESTS_BASE_INTEGRALE.md) ; le fichier ne la pose pas lui-même.

    Chemins des refus : la convention du validateur (chemin séparé par « / », listes numérotées à partir de 1). La spécification ne
    fixe pas le chemin de chaque refus : un refus est admis au champ muté, au-dessous, ou à un ancêtre qui nomme
    meme_sens_suppose.  */
:- encoding(utf8).
:- use_module(library(plunit)).
:- use_module(library(yall)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(json)).
:- use_module(library(filesex)).

:- dynamic dossier_des_tests/1.
:- prolog_load_context(directory, D), asserta(dossier_des_tests(D)).

racine(R) :- dossier_des_tests(D), directory_file_path(D, '../..', R0), absolute_file_name(R0, R, [file_type(directory)]).
sous_racine(Rel, F) :- racine(R), directory_file_path(R, Rel, F).

:- sous_racine('oedipamaas/socle/protocole.pl', F), use_module(F, []).
:- sous_racine('oedipamaas/socle/codage.pl', F), use_module(F, []).
:- sous_racine('oedipamaas/socle/sortie_noyau.pl', F), use_module(F, []).
:- sous_racine('oedipamaas/k/format_k.pl', F), use_module(F, [empreinte_terme/2]).
:- use_module(k_identite_essai, []).
:- use_module(k_identite_alias, []).

:- dynamic requetes_index:requete_compilee/8.

% =============================================================================================================================
% L'oracle : ce que la spécification dit de l'élément (§ 2, M2 à M5)
% =============================================================================================================================

% M5 : la phrase du § 2, avec le mot, la langue et la notation
enonce(Mot, Langue, Notation, S) :-
    format(string(S), "supposé, non prouvé : « ~s » (~s) a le même sens dans le texte et dans la définition tirée du libellé de ~s ; distinct de l'hypothèse d'inventaire",
           [Mot, Langue, Notation]).

% M2 : le mot de l'atome de la requête, lu dans l'atome (texte) d'un témoin
mot_de_l_atome(AtomeS, Mot) :-
    term_string(A, AtomeS),
    mot_du_terme(A, W),
    format(string(Mot), "~w", [W]).
mot_du_terme(type(_, W), W).
mot_du_terme(genre(W), W).
mot_du_terme(propriete(_, W), W).
mot_du_terme(evenement(_, W), W).
mot_du_terme(relation(_, W, _), W).

element(Langue, Notation, T, _{mot: Mot, langue: Langue,
                               texte: _{referent: T.referent, champ: T.champ, debut: T.debut, fin: T.fin, forme: T.mot},
                               libelle: _{notation: Notation, atome: T.atome}, enonce: E}) :-
    mot_de_l_atome(T.atome, Mot),
    enonce(Mot, Langue, Notation, E).

mot_egal(T) :- get_dict(type_appui, T, "mot_egal").

% un élément par témoin mot_egal, dans l'ordre des témoins (§ 2)
attendus(Langue, Notation, Temoins, Els) :-
    include(mot_egal, Temoins, Ts),
    maplist(element(Langue, Notation), Ts, Els0),
    json_aller_retour(l{l: Els0}, D), Els = D.l.

% un élément écrit à la main : mot, référent, champ, début, fin, forme, atome
el(Langue, Notation, e(Mot, Ref, Champ, D, F, Forme, Atome),
   _{mot: Mot, langue: Langue, texte: _{referent: Ref, champ: Champ, debut: D, fin: F, forme: Forme},
     libelle: _{notation: Notation, atome: Atome}, enonce: E}) :-
    enonce(Mot, Langue, Notation, E).
elements(Langue, Notation, Specs, Els) :-
    maplist(el(Langue, Notation), Specs, Els0),
    json_aller_retour(l{l: Els0}, D), Els = D.l.

json_aller_retour(D0, D) :-
    with_output_to(string(S), json_write_dict(current_output, D0, [width(0)])),
    atom_json_dict(S, D1, []), sans_etiquettes(D1, D).
sans_etiquettes(D, D) :- term_variables(D, Vs), maplist(=(json), Vs).

champ_du_code(meme_sens_suppose).

% =============================================================================================================================
% La traduction en mémoire
% =============================================================================================================================

% une assertion d'un petit graphe : a(Fait, Id, Forme) ; Forme est le mot écrit dans le texte (son passage en vient)
entite_a(E, W, Forme, a(entite(E, W, P), E, P, Forme, represente)) :- atom_concat(p_, E, P).
genre_a(E, W, Forme, a(entite(E, W, P), E, P, Forme, oeuvre)) :- atom_concat(p_, E, P).
propriete_a(Id, E, W, Forme, a(propriete(Id, E, W, P), Id, P, Forme, represente)) :- atom_concat(p_, Id, P).
evenement_a(V, W, Forme, a(evenement(V, W, P), V, P, Forme, represente)) :- atom_concat(p_, V, P).
relation_a(Id, E1, W, E2, Forme, a(relation(Id, E1, W, E2, P), Id, P, Forme, represente)) :- atom_concat(p_, Id, P).
nom_a(Id, E, N, Forme, a(nom(Id, E, N, P), Id, P, Forme, represente)) :- atom_concat(p_, Id, P).

% graphe(+Langue, +Assertions, +Plus, -Graphe, -Texte) : le texte est la suite des formes, les passages en viennent
graphe(Langue, As, Plus, [texte(Texte), doc(Langue, inconnu)|Fs], Texte) :-
    formes_en_texte(As, Texte),
    foldl(faits_de_l_assertion, As, Fs1-0, []-_),
    append(Fs1, Plus, Fs).
formes_en_texte(As, Texte) :-
    maplist([a(_, _, _, F, _), S]>>atom_string(F, S), As, Ss),
    atomics_to_string(Ss, " ", Texte).
faits_de_l_assertion(a(Fait, Id, P, Forme, Portee), Fs-D, Reste-F1) :-
    atom_length(Forme, L), F is D + L, F1 is F + 1,
    Fs = [Fait, polarite(Id, Pol), modalite(Id, affirme), portee(Id, Portee), enonciateur(Id, auteur), passage(P, D, F)|Reste],
    polarite_de(Fait, Pol).
polarite_de(_, pos).

% coder(+K, +Langue, +Requetes, +Graphe, -CodesDuNoyau) : Requetes : Notation-Requete
coder(K, Langue, Requetes, G, Codes) :-
    retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
    forall(member(N-Q, Requetes),
           assertz(requetes_index:requete_compilee(N, Langue, classe, requete(N, Q), aucune, compilee, [], classe/1/[[type]]))),
    codage:reindexer,
    codage:coder(Langue, G, indexe, [k(K), normaliser(non)], Codes).

verdicts(Codes, Verdict, Vd) :-
    findall(H-Verdict, ( member(code(_, _, Ps, _), Codes), is_list(Ps), member(P, Ps), variant_sha1(P, H) ), Vd).

traduire_codes(K, Langue, Usage, Verdict, Codes, Source, Js) :-
    verdicts(Codes, Verdict, Vd),
    sortie_noyau:kctx_de(K, Usage, KCtx),
    sortie_noyau:codes_vers_json(Langue, reglage(100000, 30000, [], Vd), Codes, KCtx, Source, sortie(Js0, _, _, _)),
    maplist(json_aller_retour, Js0, Js).

% traduire(+K, +Langue, +Requetes, +Assertions, +Plus, -Js, -Graphe, -Texte) : la traduction 1.x des codes
traduire(K, Langue, Requetes, As, Plus, Js, G, T) :-
    graphe(Langue, As, Plus, G, T),
    coder(K, Langue, Requetes, G, Codes),
    traduire_codes(K, Langue, "normal", "accepte", Codes, source(G, "texte", T), Js).

code_n(Js, N, J) :- atom_string(N, S), member(J, Js), J.notation == S, !.
preuves(J, Ps) :- get_dict(satisfaction, J, Sat), get_dict(preuves, Sat, Ps).
preuve_unique(Js, N, P) :- code_n(Js, N, J), preuves(J, [P]).

% toutes les preuves (avec la notation de leur code) d'une liste de codes
preuve_d_un_code(Js, N, P) :- member(J, Js), preuves(J, Ps), member(P, Ps), N = J.notation.

champ_de(P, V) :- champ_du_code(C), get_dict(C, P, V).

% le champ de la preuve P est exactement Els ; sinon il est écrit
champ_vaut(P, Els) :-
    (   champ_de(P, V)
    ->  ( V =@= Els -> true ; format(user_error, "~Nchamp obtenu : ~q~nattendu      : ~q~n", [V, Els]), fail )
    ;   format(user_error, "~Nchamp meme_sens_suppose absent d'une preuve~n", []), fail ).

% toutes les preuves de la liste de codes portent l'élément attendu d'après leurs témoins
toutes_conformes(Langue, Js) :-
    forall(preuve_d_un_code(Js, N, P),
           ( attendus(Langue, N, P.temoins, Els), champ_vaut(P, Els) )).

types_d_appui(P, Ts) :- findall(T, ( member(Tm, P.temoins), T = Tm.type_appui ), Ts).

% --- les graphes employés ------------------------------------------------------------------------------------------------------
lions(L, F) :- entite_a(e1, lion, L, F).
femme(F) :- entite_a(e2, femme, femme, F).

% =============================================================================================================================
:- begin_tests(meme_sens_traduction).

% M1 à M5 : le cas écrit à la main ; le texte dit « Lions », le mot de l'atome est « lion » (M2), la forme est celle du témoin (M3)
test(type_un_element_ecrit_a_la_main) :-
    lions('Lions', A),
    traduire(k_identite_essai, fr, ['25F23'-type(v(x), lion)], [A], [], Js, _, _),
    preuve_unique(Js, '25F23', P),
    assertion(types_d_appui(P, ["mot_egal"])),
    elements("fr", "25F23", [e("lion", "e1", "texte", 0, 5, "Lions", "type(v(x),lion)")], Els),
    assertion(champ_vaut(P, Els)).

% M2 : la langue de la requête, ici l'anglais
test(type_en_anglais) :-
    entite_a(e1, lion, lion, A),
    traduire(k_identite_essai, en, ['25F23'-type(v(x), lion)], [A], [], Js, _, _),
    preuve_unique(Js, '25F23', P),
    elements("en", "25F23", [e("lion", "e1", "texte", 0, 4, "lion", "type(v(x),lion)")], Els),
    assertion(champ_vaut(P, Els)).

% M1 : ni la catégorie du mot (propriété, événement, relation, genre)
test(propriete) :-
    entite_a(e1, lion, lion, E), propriete_a(a1, e1, rouge, rouge, A),
    traduire(k_identite_essai, fr, ['1A'-propriete(v(x), rouge)], [E, A], [], Js, _, _),
    preuve_unique(Js, '1A', P),
    assertion(types_d_appui(P, ["mot_egal"])),
    elements("fr", "1A", [e("rouge", "e1", "texte", 5, 10, "rouge", "propriete(v(x),rouge)")], Els),
    assertion(champ_vaut(P, Els)).
test(evenement) :-
    evenement_a(ev1, courir, courir, A),
    traduire(k_identite_essai, fr, ['2B'-evenement(v(e), courir)], [A], [], Js, _, _),
    preuve_unique(Js, '2B', P),
    assertion(types_d_appui(P, ["mot_egal"])),
    elements("fr", "2B", [e("courir", "ev1", "texte", 0, 6, "courir", "evenement(v(e),courir)")], Els),
    assertion(champ_vaut(P, Els)).
test(relation) :-
    lions(lion, A), femme(B), relation_a(r1, e1, sur, e2, sur, R),
    traduire(k_identite_essai, fr, ['3C'-et([type(v(x), lion), relation(v(x), sur, v(y)), type(v(y), femme)])],
             [A, B, R], [], Js, _, _),
    preuve_unique(Js, '3C', P),
    assertion(types_d_appui(P, ["mot_egal", "mot_egal", "mot_egal"])),
    attendus("fr", "3C", P.temoins, Els),
    assertion(length(Els, 3)),
    assertion(( member(X, Els), get_dict(mot, X, "sur"), get_dict(texte, X, Tx), get_dict(debut, Tx, 11), get_dict(fin, Tx, 14) )),
    assertion(champ_vaut(P, Els)).
test(genre) :-
    genre_a(e4, portrait, portrait, A),
    traduire(k_identite_essai, fr, ['4D'-genre(portrait)], [A], [], Js, _, _),
    preuve_unique(Js, '4D', P),
    assertion(types_d_appui(P, ["mot_egal"])),
    elements("fr", "4D", [e("portrait", "e4", "texte", 0, 8, "portrait", "genre(portrait)")], Els),
    assertion(champ_vaut(P, Els)).

% M1 : un mot à un seul sens connu porte l'élément (lion, inventaire exhaustif) ; un mot à deux sens aussi (bat)
test(mot_a_un_seul_sens_connu_porte_l_element) :-
    lions(lion, A),
    traduire(k_identite_essai, fr, ['1A'-type(v(x), lion)], [A], [], Js, _, _),
    preuve_unique(Js, '1A', P), assertion(P.hypotheses == []),
    assertion(champ_de(P, [_])).
test(mot_a_deux_sens_porte_l_element) :-
    entite_a(e1, bat, bat, A),
    traduire(k_identite_essai, fr, ['1A'-type(v(x), bat)], [A], [], Js, _, _),
    preuve_unique(Js, '1A', P),
    elements("fr", "1A", [e("bat", "e1", "texte", 0, 3, "bat", "type(v(x),bat)")], Els),
    assertion(champ_vaut(P, Els)).
% M1 : ni le mode de K (ici une connaissance non attestée : preuve conditionnelle)
test(preuve_conditionnelle_porte_l_element) :-
    entite_a(e1, aigle, aigle, A),
    traduire(k_identite_essai, fr, ['1A'-type(v(x), aigle)], [A], [], Js, _, _),
    preuve_unique(Js, '1A', P), assertion(P.hypotheses \== []),
    elements("fr", "1A", [e("aigle", "e1", "texte", 0, 5, "aigle", "type(v(x),aigle)")], Els),
    assertion(champ_vaut(P, Els)).
% M1 : ni le verdict du vérificateur, ni l'usage du K
test(le_verdict_et_l_usage_ne_changent_pas_l_element,
     [forall(member(Verdict-Usage, ["accepte"-"normal", "rejete"-"normal", "non_verifie"-"normal", "accepte"-"tests"]))]) :-
    lions(lion, A),
    graphe(fr, [A], [], G, T),
    coder(k_identite_essai, fr, ['1A'-type(v(x), lion)], G, Codes),
    traduire_codes(k_identite_essai, fr, Usage, Verdict, Codes, source(G, "texte", T), Js),
    preuve_unique(Js, '1A', P),
    elements("fr", "1A", [e("lion", "e1", "texte", 0, 4, "lion", "type(v(x),lion)")], Els),
    assertion(champ_vaut(P, Els)).

% « dans l'ordre de temoins » : deux témoins mot_egal et une contrainte ; la contrainte n'a pas d'élément (M7)
test(deux_temoins_dans_l_ordre_la_contrainte_sans_element) :-
    entite_a(e1, lion, lion, A), entite_a(e3, lion, 'Lions', B),
    traduire(k_identite_essai, fr, ['1A'-et([type(v(x), lion), type(v(y), lion), distincts(v(x), v(y))])],
             [A, B], [distinct(e1, e3)], Js, _, _),
    code_n(Js, '1A', J), preuves(J, Ps), assertion(Ps \== []),
    forall(member(P, Ps),
           ( assertion(types_d_appui(P, ["mot_egal", "mot_egal", "contrainte"])),
             attendus("fr", "1A", P.temoins, Els), assertion(length(Els, 2)), assertion(champ_vaut(P, Els)) )),
    % les deux substitutions : l'ordre des éléments suit l'ordre des témoins, pas celui du texte
    findall(Ds, ( member(P, Ps), champ_de(P, V), maplist(debut_de_l_element, V, Ds) ), Dss0), sort(Dss0, Dss),
    assertion(Dss == [[0, 5], [5, 0]]).

% M7 : preuve mixte : un élément pour le mot égal, aucun pour l'autre mot
test(preuve_mixte_un_element_pour_le_mot_egal_seul) :-
    lions(lion, A), femme(B),
    traduire(k_identite_essai, fr, ['1A'-et([type(v(x), felin), type(v(y), femme)])], [A, B], [], Js, _, _),
    preuve_unique(Js, '1A', P),
    assertion(P.type_preuve == "mixte"),
    elements("fr", "1A", [e("femme", "e2", "texte", 5, 10, "femme", "type(v(y),femme)")], Els),
    assertion(champ_vaut(P, Els)).

% M7 : couverture vers un autre mot, chemin de sens, désignation, alias : liste vide ; la liste est présente
test(autre_mot_couverture_liste_vide) :-
    lions(lion, A),
    traduire(k_identite_essai, fr, ['1A'-type(v(x), felin)], [A], [], Js, _, _),
    preuve_unique(Js, '1A', P),
    assertion(types_d_appui(P, ["couverture"])),
    assertion(champ_vaut(P, [])).
test(autre_mot_chemin_de_sens_liste_vide) :-
    entite_a(e1, bat, bat, A),
    traduire(k_identite_essai, fr, ['1A'-type(v(x), chauve_souris)], [A], [], Js, _, _),
    preuve_unique(Js, '1A', P),
    assertion(types_d_appui(P, ["chemin_de_sens"])),
    assertion(champ_vaut(P, [])).
test(designation_liste_vide) :-
    lions(lion, A), nom_a(n1, e1, 'Pierre', 'Pierre', N),
    traduire(k_identite_essai, fr, ['1A'-nom(v(x), ['PIERRE'])], [A, N], [], Js, _, _),
    preuve_unique(Js, '1A', P),
    assertion(types_d_appui(P, ["designation"])),
    assertion(champ_vaut(P, [])).
test(alias_liste_vide) :-
    lions(lion, A), nom_a(n1, e1, 'Samuel', 'Samuel', N),
    traduire(k_identite_alias, fr, ['1A'-nom(v(x), ['SAUL'])], [A, N], [], Js, _, _),
    preuve_unique(Js, '1A', P),
    assertion(types_d_appui(P, ["alias"])),
    assertion(champ_vaut(P, [])).
test(egalite_sans_element) :-
    lions(lion, A), evenement_a(ev1, courir, courir, V),
    traduire(k_identite_essai, fr, ['1A'-et([type(v(x), lion), evenement(v(e), courir), role(v(e), agent, v(x))])],
             [A, V], [role(ev1, agent, e1)], Js, _, _),
    preuve_unique(Js, '1A', P),
    assertion(types_d_appui(P, ["mot_egal", "mot_egal", "egalite"])),
    attendus("fr", "1A", P.temoins, Els), assertion(length(Els, 2)),
    assertion(champ_vaut(P, Els)).

% deux preuves du même code : chacune son élément, à sa place dans le texte
test(deux_preuves_chacune_son_passage) :-
    entite_a(e1, lion, lion, A), entite_a(e3, lion, lion, B),
    traduire(k_identite_essai, fr, ['1A'-type(v(x), lion)], [A, B], [], Js, _, _),
    code_n(Js, '1A', J), preuves(J, Ps), assertion(length(Ps, 2)),
    toutes_conformes("fr", Js),
    findall(D, ( member(P, Ps), champ_de(P, [E]), debut_de_l_element(E, D) ), Ds0), msort(Ds0, Ds), assertion(Ds == [0, 5]).

% M3 : le champ et les décalages sont ceux du témoin : ici le champ « description » précédé de deux blancs
test(champ_description_et_decalages_du_champ) :-
    lions('Lions', A),
    graphe(fr, [A], [], G, T),
    coder(k_identite_essai, fr, ['1A'-type(v(x), lion)], G, Codes),
    string_concat("  ", T, Brut0), string_concat(Brut0, "  ", Brut),
    traduire_codes(k_identite_essai, fr, "normal", "accepte", Codes, source(G, "description", Brut), Js),
    preuve_unique(Js, '1A', P),
    elements("fr", "1A", [e("lion", "e1", "description", 2, 7, "Lions", "type(v(x),lion)")], Els),
    assertion(champ_vaut(P, Els)).

% M3 : un témoin sans passage : champ, debut, fin et forme sont nuls ensemble ; le référent reste
test(temoin_sans_passage_quatre_nuls) :-
    sans_passage(Js),
    preuve_unique(Js, '1A', P),
    assertion(( get_dict(temoins, P, [T]), sans_passage_le_temoin(T) )),
    elements("fr", "1A", [e("lion", "e1", null, null, null, null, "type(v(x),lion)")], Els),
    assertion(champ_vaut(P, Els)).

% M4 : libelle ne dit que la notation et l'atome (aucune position) ; schéma fermé de l'élément
test(les_cles_de_l_element_sont_celles_du_paragraphe_2) :-
    lions(lion, A),
    traduire(k_identite_essai, fr, ['1A'-type(v(x), lion)], [A], [], Js, _, _),
    preuve_unique(Js, '1A', P), champ_de(P, [E]),
    cles(E, K), assertion(K == [enonce, langue, libelle, mot, texte]),
    cles(E.texte, Kt), assertion(Kt == [champ, debut, fin, forme, referent]),
    cles(E.libelle, Kl), assertion(Kl == [atome, notation]).

% M8 : meme_sens_suppose n'entre ni dans hypotheses ni dans raisons_non_etablissement
test(le_champ_n_entre_ni_dans_les_hypotheses_ni_dans_les_raisons) :-
    entite_a(e5, aigle, aigle, A), lions(lion, B),
    traduire(k_identite_essai, fr, ['1A'-type(v(x), aigle), '2B'-type(v(x), lion)], [A, B], [], Js, _, _),
    assertion(length(Js, 2)),
    forall(member(J, Js),
           ( sans_meme_sens(J.hypotheses), sans_meme_sens(J.raisons_non_etablissement),
             forall(member(P, J.satisfaction.preuves), sans_meme_sens(P.hypotheses)) )).

% M6 : les preuves d'avant interruption portent le même champ
test(preuves_avant_interruption_portent_le_champ) :-
    avant_interruption(Entree),
    Entree = [E], assertion(E.notation == "1A"),
    assertion(E.preuves \== []),
    forall(member(P, E.preuves), ( attendus("fr", "1A", P.temoins, Els), assertion(length(Els, 1)), assertion(champ_vaut(P, Els)) )).

:- end_tests(meme_sens_traduction).

cles(D, K) :- dict_pairs(D, _, Ps), pairs_keys(Ps, K0), msort(K0, K).
debut_de_l_element(E, D) :- get_dict(texte, E, T), get_dict(debut, T, D).
sans_passage_le_temoin(T) :- forall(member(K, [champ, debut, fin, mot]), get_dict(K, T, null)).

sans_meme_sens(X) :-
    json_aller_retour(l{x: X}, D), term_string(D, S), string_lower(S, Bas),
    assertion(\+ sub_string(Bas, _, _, _, "meme_sens")), assertion(\+ sub_string(Bas, _, _, _, "même sens")).

% un témoin sans passage : le noyau exige un passage par assertion ; on lui donne le graphe complet, puis la traduction reçoit le
% graphe sans passages, les preuves portant son empreinte
sans_passage(Js) :-
    lions(lion, A),
    graphe(fr, [A], [], G, T),
    coder(k_identite_essai, fr, ['1A'-type(v(x), lion)], G, Codes0),
    exclude([X]>>(X = passage(_, _, _)), G, G2),
    satisfaction:empreinte(G2, H),
    maplist(empreinte_de_code(H), Codes0, Codes),
    traduire_codes(k_identite_essai, fr, "normal", "accepte", Codes, source(G2, "texte", T), Js).
empreinte_de_code(H, code(N, S, Ps0, An), code(N, S, Ps, An)) :- maplist(empreinte_de_preuve(H), Ps0, Ps).
empreinte_de_preuve(H, preuve(N, [V1, V2, graphe(_), V4], F, Sg, Js, Hs), preuve(N, [V1, V2, graphe(H), V4], F, Sg, Js, Hs)).

avant_interruption(Json) :-
    lions(lion, A),
    graphe(fr, [A], [], G, T),
    coder(k_identite_essai, fr, ['1A'-type(v(x), lion)], G, Codes),
    member(code('1A', _, Ps, _), Codes), !,
    verdicts(Codes, "accepte", Vd),
    sortie_noyau:preuves_avant_interruption_json(k_identite_essai, Vd, [pi('1A', Ps)], source(G, "texte", T), J0),
    json_aller_retour(l{l: J0}, D), Json = D.l.

% =============================================================================================================================
% § 4 : un mode qui retire des connaissances peut faire apparaître un code (sans donnée extérieure)
% =============================================================================================================================
% k_partiel : k_identite_essai privé de ses faits d'exhaustivité. Avec k_identite_essai, « un lion » et « aucun lion » sont
% incompatibles ; sans eux la négation n'est plus certaine, et le code apparaît, sous hypothèses.

k_partiel:version('identite essai 1 sans exhaustivite').
k_partiel:perimetre(essai).
k_partiel:sens(L, C, W, S) :- k_identite_essai:sens(L, C, W, S).
k_partiel:concept(C) :- k_identite_essai:concept(C).
k_partiel:sous(A, B) :- k_identite_essai:sous(A, B).
k_partiel:inclus(A, B) :- k_identite_essai:inclus(A, B).
k_partiel:exhaustif(_) :- fail.
k_partiel:fondement(F, D) :- k_identite_essai:fondement(F, D).
k_partiel:cle_de_nom(N, C) :- k_identite_essai:cle_de_nom(N, C).
k_partiel:designe(_, _, _) :- fail.
k_partiel:alias(_, _) :- fail.
k_partiel:distincts(_, _, _) :- fail.
k_partiel:rang_relation(R, N) :- k_identite_essai:rang_relation(R, N).

% « Un lion. Aucun lion. » : un lion affirmé, un lion nié
lion_puis_aucun_lion(K, Js) :-
    G = [texte("lion aucun lion"), doc(fr, inconnu),
         entite(e1, lion, p1), polarite(e1, pos), modalite(e1, affirme), portee(e1, represente), enonciateur(e1, auteur),
         entite(e2, lion, p2), polarite(e2, neg), modalite(e2, affirme), portee(e2, represente), enonciateur(e2, auteur),
         passage(p1, 0, 4), passage(p2, 11, 15)],
    coder(K, fr, ['34B11'-type(v(x), lion)], G, Codes),
    traduire_codes(K, fr, "normal", "accepte", Codes, source(G, "texte", "lion aucun lion"), Js).

:- begin_tests(meme_sens_mode).

test(k_complet_refuse_le_code_sans_element) :-
    lion_puis_aucun_lion(k_identite_essai, Js),
    forall(code_n(Js, '34B11', J), assertion(J.satisfaction.preuves == [])),
    % § 4, A2 (1.2) : rendu « contradictoire », donc hors usage : un code que `complet` contredit n'est pas proposable
    code_n(Js, '34B11', J1), assertion(J1.satisfaction.statut == "contradictoire"), assertion(J1.usage.classe == "hors_usage").

test(k_partiel_rend_le_code_conditionnel_avec_l_element) :-
    lion_puis_aucun_lion(k_partiel, Js),
    code_n(Js, '34B11', J), assertion(J.satisfaction.statut == "conditionnel"),
    preuve_unique(Js, '34B11', P),
    elements("fr", "34B11", [e("lion", "e1", "texte", 0, 4, "lion", "type(v(x),lion)")], Els),
    assertion(champ_vaut(P, Els)).

:- end_tests(meme_sens_mode).

% =============================================================================================================================
% Les documents du validateur (sans données) : un squelette écrit à la main, les codes de la traduction, le champ selon l'oracle
% =============================================================================================================================

% le champ retiré de chaque preuve (les codes et le diagnostic) : la traduction, une fois faite, l'écrit elle-même
sans_champ_preuve(P0, P) :- champ_du_code(C), ( del_dict(C, P0, _, P) -> true ; P = P0 ).
sans_champ_code(C0, C) :-
    maplist(sans_champ_preuve, C0.satisfaction.preuves, Ps), C = C0.put(satisfaction, C0.satisfaction.put(preuves, Ps)).
avec_champ_preuve(Langue, N, P0, P) :- champ_du_code(C), attendus(Langue, N, P0.temoins, Els), put_dict(C, P0, Els, P).
avec_champ_code(Langue, C0, C) :-
    maplist(avec_champ_preuve(Langue, C0.notation), C0.satisfaction.preuves, Ps),
    C = C0.put(satisfaction, C0.satisfaction.put(preuves, Ps)).

squelette(Protocole, Langue, Codes, D) :-
    atom_string(Langue, L),
    sortie_noyau:politique_du_noyau(Pol0), json_aller_retour(Pol0, Pol),
    ( Codes = [C|_] -> K = C.qualification.k ; K = "k-essai" ),
    atom_codes(Z, "0000000000000000000000000000000000000000000000000000000000000000"), atom_concat('sha256:', Z, E0),
    atom_string(E0, E),
    V = _{moteur: "1.0.0", noyau: "noyau 0.4", regles: "sha256:ab", base: "iconclass x", k: K, analyseur: "udpipe",
          reglages: _{refonte: false, genre_par_defaut: "inconnu", surete: [], budget: 300000, delai_ms: 30000,
                      garde_ms: 65000, delai_doux: "noyau"},
          k_mode: _{mode: "complet", options: [], usage: "normal"}, langues: _{texte: L, requete: L},
          marqueurs_recit: _{version: 1, empreinte: E}, k_rangs: "publies", second_rang: "non_calcule", politique: Pol},
    D0 = _{protocole: Protocole, document: "d1", raisonneur: "noyau-0.4",
           qualification: "noyau 0.4, non qualifié pour la production ; aucune famille justifiée",
           versions: V, complet: true, complet_diagnostic: true, interruption: null, interruption_diagnostique: null,
           codes: Codes, ecartes: [], diagnostic: null,
           couts_ms: _{lecture: 1, compilation: 1, indexation: 1, raisonnement: 1, verification: 1}, erreur: null,
           lecture: _{genre: "inconnu", ancrage: "par_construction", strict: false, marqueurs_sans_portee: 0}},
    json_aller_retour(D0, D).

% le document principal : quatre codes
%   '11A' : deux preuves (deux lions), un témoin mot_egal chacune
%   '22B' : une preuve mixte (felin par couverture, femme par mot_egal)
%   '33C' : une preuve par un autre mot (felin) : liste vide
%   '44D' : deux témoins mot_egal et une contrainte
codes_principaux(Js) :-
    entite_a(e1, lion, 'Lions', A), entite_a(e3, lion, lion, B), femme(F),
    traduire(k_identite_essai, fr,
             ['11A'-type(v(x), lion), '22B'-et([type(v(x), felin), type(v(y), femme)]), '33C'-type(v(x), felin),
              '44D'-et([type(v(x), lion), type(v(y), lion), distincts(v(x), v(y))])],
             [A, F, B], [distinct(e1, e3)], Js0, _, _),
    maplist(sans_champ_code, Js0, Js).

% le document 1.10 de référence (sans le champ) et le 1.11 (avec, selon l'oracle)
doc110(D) :- codes_principaux(Js), squelette("1.10", fr, Js, D).
doc111(D) :-
    codes_principaux(Js0), maplist(avec_champ_code("fr"), Js0, Js), squelette("1.11", fr, Js, D).

% le code de la notation N dans le document, à l'indice I (à partir de 0)
indice_du_code(D, N, I, C) :- atom_string(N, S), nth0(I, D.codes, C), C.notation == S, !.

% le chemin de la preuve J (à partir de 0) du code N, en liste
chemin_preuve(D, N, J, [codes, I, satisfaction, preuves, J]) :- indice_du_code(D, N, I, _).

% les chemins du validateur comptent les listes à partir de 1
texte_du_chemin(L, A) :- maplist([X, Y]>>( integer(X) -> Y is X + 1 ; Y = X ), L, L1), atomic_list_concat(L1, '/', A).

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
lire([], D, D).
lire([K|Ks], D0, D) :- ( is_dict(D0) -> get_dict(K, D0, S) ; nth0(K, D0, S) ), lire(Ks, S, D).

valide(D, Es) :- protocole:valider_sortie(D, Es).
accepte(D) :- valide(D, Es), ( Es == [] -> true ; format(user_error, "~Nrefusé à tort : ~q~n", [Es]), fail ).
% refusé, et une erreur au moins nomme le champ : au champ, au-dessous, ou à un ancêtre qui nomme meme_sens_suppose
refuse_en(D, Chemin) :-
    texte_du_chemin(Chemin, A), valide(D, Es),
    (   member(erreur(C0, _), Es), format(atom(C), "~w", [C0]), compatible(C, A) -> true
    ;   format(user_error, "~Nrefus attendu sur ~w ; erreurs : ~q~n", [A, Es]), fail ).
compatible(A, A) :- !.
compatible(C, A) :- atom_concat(A, '/', Pre), atom_concat(Pre, _, C), !.
compatible(C, A) :- once(sub_atom(C, _, _, _, meme_sens_suppose)), atom_concat(C, '/', Pre), atom_concat(Pre, _, A).

% =============================================================================================================================
:- begin_tests(meme_sens_validateur).

% le montage : le document 1.10 est valide (les échecs des tests suivants ne viennent pas du squelette)
test(le_montage_1_10_est_valide) :- doc110(D), accepte(D).
test(le_montage_a_les_preuves_voulues) :-
    doc110(D),
    indice_du_code(D, '11A', _, A), assertion(length(A.satisfaction.preuves, 2)),
    % deux lions : deux substitutions aussi pour « felin »
    indice_du_code(D, '22B', _, B), preuves(B, PsB), assertion(length(PsB, 2)),
    forall(member(PB, PsB), assertion(types_d_appui(PB, ["couverture", "mot_egal"]))),
    indice_du_code(D, '33C', _, C), preuves(C, PsC), assertion(length(PsC, 2)),
    forall(member(PC, PsC), assertion(types_d_appui(PC, ["couverture"]))),
    indice_du_code(D, '44D', _, E), preuves(E, PsE), assertion(PsE \== []),
    forall(member(PD, PsE), assertion(types_d_appui(PD, ["mot_egal", "mot_egal", "contrainte"]))).

test(le_protocole_1_11_est_connu_et_ecrit) :-
    protocole:versions_protocole(Vs), assertion(memberchk("1.11", Vs)), assertion(memberchk("1.10", Vs)),
    protocole:version_protocole(V), assertion(V == "1.11").

test(document_1_11_valide) :- doc111(D), accepte(D).
% la 1.11 garde les règles de la 1.10 (la catégorie de chaque code reste obligatoire)
test(la_1_11_garde_les_regles_de_la_1_10) :-
    doc111(D), accepte(D), indice_du_code(D, '11A', I, _), sup([codes, I, categorie], D, M),
    assertion(refuse_en(M, [codes, I, categorie])).

% --- champ obligatoire, schéma fermé ------------------------------------------------------------------------------------------
test(champ_absent_refuse, [forall(member(N-J, ['11A'-1, '22B'-0, '33C'-0]))]) :-
    doc111(D), accepte(D), chemin_preuve(D, N, J, Pr), append(Pr, [meme_sens_suppose], Ch), sup(Ch, D, M),
    assertion(refuse_en(M, Ch)).
test(champ_non_liste_refuse, [forall(member(V, [null, "vague", _{}, 1, true]))]) :-
    doc111(D), accepte(D), chemin_preuve(D, '33C', 0, Pr), append(Pr, [meme_sens_suppose], Ch), maj(Ch, V, D, M),
    assertion(refuse_en(M, Ch)).
test(liste_vide_acceptee_sans_temoin_mot_egal) :-
    doc111(D), accepte(D), chemin_preuve(D, '33C', 0, Pr), append(Pr, [meme_sens_suppose], Ch), lire(Ch, D, V),
    assertion(V == []).

% le champ est refusé dans les versions 1.0 à 1.10 : avec lui, une erreur de plus qui le nomme, sans lui, aucune
test(champ_refuse_de_la_1_0_a_la_1_10,
     [forall(member(P, ["1.0", "1.1", "1.2", "1.3", "1.4", "1.5", "1.6", "1.7", "1.8", "1.9", "1.10"]))]) :-
    doc110(D0), doc111(D1), maj([protocole], P, D0, Sans), maj([protocole], P, D1, Avec),
    valide(Sans, E0), valide(Avec, E1),
    assertion(\+ ( member(E, E0), nomme_meme_sens(E) )),
    assertion(( member(E, E1), nomme_meme_sens(E) )).
nomme_meme_sens(E) :- term_string(E, S), once(sub_string(S, _, _, _, "meme_sens_suppose")).
test(champ_vide_refuse_aussi_en_1_10) :-
    doc110(D), accepte(D), chemin_preuve(D, '33C', 0, Pr), append(Pr, [meme_sens_suppose], Ch), maj(Ch, [], D, M),
    assertion(refuse_en(M, Ch)).

% --- nombre, ordre, contenu : autant d'éléments que de témoins mot_egal -------------------------------------------------------
test(element_manquant_refuse, [forall(member(N-J, ['11A'-1, '22B'-0, '44D'-0]))]) :-
    doc111(D), accepte(D), chemin_preuve(D, N, J, Pr), append(Pr, [meme_sens_suppose], Ch), lire(Ch, D, [_|R]),
    maj(Ch, R, D, M), assertion(refuse_en(M, Ch)).
test(element_en_trop_refuse, [forall(member(N-J, ['11A'-1, '22B'-0, '44D'-0]))]) :-
    doc111(D), accepte(D), chemin_preuve(D, N, J, Pr), append(Pr, [meme_sens_suppose], Ch), lire(Ch, D, [E|Es]),
    maj(Ch, [E, E|Es], D, M), assertion(refuse_en(M, Ch)).
test(ordre_inverse_refuse) :-
    doc111(D), accepte(D), chemin_preuve(D, '44D', 0, Pr), append(Pr, [meme_sens_suppose], Ch), lire(Ch, D, [A, B]),
    assertion(A \== B), maj(Ch, [B, A], D, M), assertion(refuse_en(M, Ch)).
% liste non vide sans témoin mot_egal : l'élément (bien formé) d'un témoin de couverture
test(liste_non_vide_sans_temoin_mot_egal_refusee) :-
    doc111(D), accepte(D), chemin_preuve(D, '33C', 0, Pr), lire(Pr, D, P), P.temoins = [T],
    element("fr", "33C", T, E0), json_aller_retour(E0, E),
    append(Pr, [meme_sens_suppose], Ch), maj(Ch, [E], D, M), assertion(refuse_en(M, Ch)).
% dans une preuve mixte : l'élément du témoin de couverture, en plus ou à la place
test(element_pour_un_temoin_de_couverture_refuse, [forall(member(Forme, [en_plus, a_la_place]))]) :-
    doc111(D), accepte(D), chemin_preuve(D, '22B', 0, Pr), lire(Pr, D, P),
    member(T, P.temoins), T.type_appui == "couverture", !,
    element("fr", "22B", T, E0), json_aller_retour(E0, E),
    append(Pr, [meme_sens_suppose], Ch), lire(Ch, D, V),
    ( Forme == en_plus -> W = [E|V] ; W = [E] ), maj(Ch, W, D, M), assertion(refuse_en(M, Ch)).

% chacun égal à son témoin sur referent, champ, debut, fin, forme et atome (second élément du second témoin)
test(valeur_differente_du_temoin_refusee,
     [forall(member(SousChemin-V, [[texte, referent]-"e9", [texte, referent]-null, [texte, champ]-"description",
                                   [texte, debut]-1, [texte, fin]-99, [texte, forme]-"autre", [texte, forme]-"lion ",
                                   [libelle, atome]-"type(v(x),femme)", [libelle, atome]-"type(v(y),lion)"]))]) :-
    doc111(D), accepte(D), chemin_preuve(D, '11A', 1, Pr), append(Pr, [meme_sens_suppose, 0|SousChemin], Ch),
    lire(Ch, D, Avant), assertion(Avant \== V), maj(Ch, V, D, M), assertion(refuse_en(M, Ch)).

% langue différente de versions.langues.requete : l'énoncé est recalculé avec elle, seule la langue est fausse
test(langue_differente_de_la_requete_refusee) :-
    doc111(D), accepte(D), chemin_preuve(D, '11A', 1, Pr), append(Pr, [meme_sens_suppose, 0], Ce), lire(Ce, D, El),
    enonce(El.mot, "en", "11A", En), maj(Ce, El.put(_{langue: "en", enonce: En}), D, M),
    append(Ce, [langue], Ch), assertion(refuse_en(M, Ch)).
% notation différente de celle du code : énoncé accordé à la notation fausse
test(notation_differente_du_code_refusee) :-
    doc111(D), accepte(D), chemin_preuve(D, '11A', 1, Pr), append(Pr, [meme_sens_suppose, 0], Ce), lire(Ce, D, El),
    enonce(El.mot, "fr", "22B", En), maj(Ce, El.put(_{libelle: El.libelle.put(notation, "22B"), enonce: En}), D, M),
    append(Ce, [libelle, notation], Ch), assertion(refuse_en(M, Ch)).

% énoncé altéré
test(enonce_altere_refuse,
     [forall(member(Alt, [sans_prefixe, apostrophe_typographique, point_final, autre_mot, autre_notation, autre_langue, vide,
                          inventaire]))]) :-
    doc111(D), accepte(D), chemin_preuve(D, '22B', 0, Pr), append(Pr, [meme_sens_suppose, 0, enonce], Ch), lire(Ch, D, E),
    alterer(Alt, E, A), assertion(A \== E), maj(Ch, A, D, M), assertion(refuse_en(M, Ch)).
alterer(sans_prefixe, E, A) :- string_concat("supposé, non prouvé : ", A, E).
alterer(apostrophe_typographique, E, A) :- atomic_list_concat(L, '\'', E), atomic_list_concat(L, '’', A0), atom_string(A0, A).
alterer(point_final, E, A) :- string_concat(E, ".", A).
alterer(autre_mot, _, A) :- enonce("homme", "fr", "22B", A).
alterer(autre_notation, _, A) :- enonce("femme", "fr", "11A", A).
alterer(autre_langue, _, A) :- enonce("femme", "en", "22B", A).
alterer(vide, _, "").
alterer(inventaire, _, "supposé, non prouvé : sens_inventorie").
% le mot seul changé : l'énoncé recalculé ne suit plus
test(mot_altere_seul_refuse) :-
    doc111(D), accepte(D), chemin_preuve(D, '22B', 0, Pr), append(Pr, [meme_sens_suppose, 0, mot], Ch),
    maj(Ch, "homme", D, M), append(Pr, [meme_sens_suppose, 0], Ce), assertion(refuse_en(M, Ce)).

% (spécification 1.1, § 3) mot et énoncé changés ensemble : le mot n'est plus celui de l'atome
test(mot_et_enonce_accordes_mais_faux_refuses) :-
    doc111(D), accepte(D), chemin_preuve(D, '22B', 0, Pr), append(Pr, [meme_sens_suppose, 0], Ce), lire(Ce, D, El),
    enonce("homme", "fr", "22B", En), maj(Ce, El.put(_{mot: "homme", enonce: En}), D, M),
    append(Ce, [mot], Ch), assertion(refuse_en(M, Ch)).

% --- clés en trop ou manquantes ------------------------------------------------------------------------------------------------
test(cle_manquante_refusee,
     [forall(member(Sc, [[mot], [langue], [texte], [libelle], [enonce], [texte, referent], [texte, champ], [texte, debut],
                         [texte, fin], [texte, forme], [libelle, notation], [libelle, atome]]))]) :-
    doc111(D), accepte(D), chemin_preuve(D, '22B', 0, Pr), append(Pr, [meme_sens_suppose, 0|Sc], Ch), sup(Ch, D, M),
    assertion(refuse_en(M, Ch)).
test(cle_en_trop_refusee, [forall(member(Sc-V, [[position]-1, [hypothese]-"x", [texte, mot]-"femme", [texte, passage]-null,
                                                [libelle, debut]-0, [libelle, libelle]-"femme"]))]) :-
    doc111(D), accepte(D), chemin_preuve(D, '22B', 0, Pr), append(Pr, [meme_sens_suppose, 0|Sc], Ch), maj(Ch, V, D, M),
    assertion(refuse_en(M, Ch)).
test(element_qui_n_est_pas_un_objet_refuse, [forall(member(V, [null, "femme", []]))]) :-
    doc111(D), accepte(D), chemin_preuve(D, '22B', 0, Pr), append(Pr, [meme_sens_suppose, 0], Ch), maj(Ch, V, D, M),
    assertion(refuse_en(M, Ch)).

% --- le passage nul ------------------------------------------------------------------------------------------------------------
doc111_sans_passage(D) :-
    sans_passage(Js0), maplist(sans_champ_code, Js0, Js1), maplist(avec_champ_code("fr"), Js1, Js), squelette("1.11", fr, Js, D).
% M3, limite : les quatre nuls ensemble sont admis
test(passage_nul_complet_accepte) :- doc111_sans_passage(D), accepte(D).
test(passage_nul_partiel_refuse_sur_un_temoin_sans_passage,
     [forall(member(K-V, [champ-"texte", debut-0, fin-4, forme-"lion"]))]) :-
    doc111_sans_passage(D), accepte(D), chemin_preuve(D, '1A', 0, Pr), append(Pr, [meme_sens_suppose, 0, texte, K], Ch),
    maj(Ch, V, D, M), assertion(refuse_en(M, Ch)).
test(passage_nul_partiel_refuse_sur_un_temoin_avec_passage, [forall(member(K, [champ, debut, fin, forme]))]) :-
    doc111(D), accepte(D), chemin_preuve(D, '22B', 0, Pr), append(Pr, [meme_sens_suppose, 0, texte, K], Ch),
    maj(Ch, null, D, M), assertion(refuse_en(M, Ch)).
test(passage_entierement_nul_refuse_sur_un_temoin_avec_passage) :-
    doc111(D), accepte(D), chemin_preuve(D, '22B', 0, Pr), append(Pr, [meme_sens_suppose, 0, texte], Ch), lire(Ch, D, T),
    maj(Ch, T.put(_{champ: null, debut: null, fin: null, forme: null}), D, M), assertion(refuse_en(M, Ch)).

% --- M6 : diagnostic.preuves_avant_interruption ------------------------------------------------------------------------------
doc_interrompu(Protocole, AvecChamp, D) :-
    avant_interruption([E0]),
    maplist(sans_champ_preuve, E0.preuves, Ps0),
    ( AvecChamp == true -> maplist(avec_champ_preuve("fr", E0.notation), Ps0, Ps) ; Ps = Ps0 ),
    E = E0.put(preuves, Ps),
    squelette(Protocole, fr, [], D0),
    D = D0.put(_{complet: false, ecartes: null, interruption: _{cause: "delai", phase: "satisfaction"},
                 diagnostic: _{sans_suffisante: null, preuves_avant_interruption: [E]}}).
chemin_diag([diagnostic, preuves_avant_interruption, 0, preuves, 0]).

test(le_montage_interrompu_1_10_est_valide) :- doc_interrompu("1.10", false, D), accepte(D).
test(diagnostic_1_11_valide) :- doc_interrompu("1.11", true, D), accepte(D).
test(diagnostic_champ_absent_refuse) :-
    doc_interrompu("1.11", true, D), accepte(D), chemin_diag(Pr), append(Pr, [meme_sens_suppose], Ch), sup(Ch, D, M),
    assertion(refuse_en(M, Ch)).
test(diagnostic_champ_refuse_en_1_10) :-
    doc_interrompu("1.10", false, T), accepte(T), doc_interrompu("1.10", true, D),
    chemin_diag(Pr), append(Pr, [meme_sens_suppose], Ch), assertion(refuse_en(D, Ch)).
test(diagnostic_element_manquant_refuse) :-
    doc_interrompu("1.11", true, D), accepte(D), chemin_diag(Pr), append(Pr, [meme_sens_suppose], Ch), maj(Ch, [], D, M),
    assertion(refuse_en(M, Ch)).
test(diagnostic_notation_de_l_entree) :-
    doc_interrompu("1.11", true, D), accepte(D), chemin_diag(Pr), append(Pr, [meme_sens_suppose, 0], Ce), lire(Ce, D, El),
    enonce(El.mot, "fr", "9Z", En), maj(Ce, El.put(_{libelle: El.libelle.put(notation, "9Z"), enonce: En}), D, M),
    append(Ce, [libelle, notation], Ch), assertion(refuse_en(M, Ch)).

:- end_tests(meme_sens_validateur).

% =============================================================================================================================
% Propriétés sur des graphes tirés
% =============================================================================================================================

graine(G) :- ( getenv('OEDIPAMAAS_GRAINE_MEME_SENS', A), atom_number(A, G0) -> G = G0 ; G = 20270101 ).
nombre_de_cas(120).

mots_d_entites([lion, femme, homme, chien, felin, bat, aigle]).

% une forme écrite pour un mot : le mot, avec une majuscule ou un pluriel
forme(W, F) :- random_member(Cas, [simple, simple, majuscule, pluriel]), forme_(Cas, W, F).
forme_(simple, W, W).
forme_(majuscule, W, F) :- atom_chars(W, [C0|Cs]), upcase_atom(C0, C), atom_chars(F, [C|Cs]).
forme_(pluriel, W, F) :- atom_concat(W, s, F).

tirer_entite(I, E-W, A) :- atom_concat(e, I, E), mots_d_entites(Ws), random_member(W, Ws), forme(W, F), entite_a(E, W, F, A).

% un cas : des entités, parfois une propriété, un événement, une relation, une distinction ; une requête tirée de ce contenu
tirer_cas(Assertions, Plus, Requetes) :-
    random_between(1, 3, N), numlist(1, N, Is),
    maplist(tirer_entite, Is, Es, As0),
    Es = [E1-W1|_],
    ( maybe -> forme(rouge, Fr), propriete_a(a1, E1, rouge, Fr, Pr), As1 = [Pr], Q1 = [propriete(v(x), rouge)] ; As1 = [], Q1 = [] ),
    ( maybe -> forme(courir, Fc), evenement_a(ev1, courir, Fc, Ev), As2 = [Ev], Q2 = [evenement(v(e), courir)] ; As2 = [], Q2 = [] ),
    ( Es = [_, E2-W2|_], maybe
    -> forme(sur, Fs), relation_a(r1, E1, sur, E2, Fs, Rl), As3 = [Rl],
       Q3 = [et([type(v(x), W1), relation(v(x), sur, v(y)), type(v(y), W2)])]
    ;  As3 = [], Q3 = [] ),
    (   Es = [_, E3-W3|_]
    ->  Plus = [distinct(E1, E3)], Q4 = [et([type(v(x), W1), type(v(y), W3), distincts(v(x), v(y))])]
    ;   Plus = [], Q4 = [] ),
    append([As0, As1, As2, As3], Assertions),
    random_member(Cible, [W1, felin, personne, chauve_souris]),
    random_member(Autre, [femme, lion, chien]),
    Base = [type(v(x), W1), type(v(x), Cible), et([type(v(x), Cible), type(v(y), Autre)]),
            et([type(v(x), felin), type(v(y), W1)])],
    append([Base, Q1, Q2, Q3, Q4], Qs0),
    random_permutation(Qs0, Qs1), length(Qs1, Lq), K is min(5, Lq), length(Qs, K), append(Qs, _, Qs1),
    foldl(nommer, Qs, Requetes, 1, _).
nommer(Q, N-Q, I, I1) :- atom_concat('9Z', I, N), I1 is I + 1.

% un cas traduit : la langue, les codes, le graphe et le texte
cas(G, Langue, Js, Graphe, T) :-
    set_random(seed(G)), random_member(Langue, [fr, en]),
    tirer_cas(As, Plus, Reqs),
    traduire(k_identite_essai, Langue, Reqs, As, Plus, Js, Graphe, T).

% chaque cas a sa graine : un échec se rejoue avec la graine écrite
cas_numerotes(Cas) :-
    graine(G0), nombre_de_cas(N), numlist(1, N, Is),
    maplist({G0}/[I, G]>>(G is G0 * 1000 + I), Is, Cas0), Cas = Cas0-G0.

% la preuve a ses éléments selon l'oracle, et le passage de chacun lit sa forme dans le texte
conforme_au_cas(Langue, T, N, P) :-
    atom_string(Langue, L), attendus(L, N, P.temoins, Els), champ_vaut(P, Els),
    maplist(passage_lu(T), Els).
passage_lu(Texte, E) :-
    get_dict(texte, E, _{referent: _, champ: _, debut: D, fin: F, forme: Forme}),
    (   D == null -> true ; L is F - D, sub_string(Texte, D, L, _, S), assertion(S == Forme) ).

:- begin_tests(meme_sens_proprietes).

test(le_champ_suit_l_oracle_sur_des_graphes_tires) :-
    cas_numerotes(Gs-_),
    maplist([G, R]>>un_cas(G, R), Gs, Rs0),
    append(Rs0, Rs),
    % le tirage n'est pas vide de sens
    assertion(memberchk(avec_element, Rs)), assertion(memberchk(sans_element, Rs)), assertion(memberchk(mixte, Rs)),
    assertion(memberchk(contrainte, Rs)).

un_cas(G, Vus) :-
    cas(G, Langue, Js, _, T),
    findall(N-P, preuve_d_un_code(Js, N, P), Ps),
    (   forall(member(N-P, Ps), conforme_au_cas(Langue, T, N, P)) -> true
    ;   format(user_error, "~Ncas en échec, graine ~w (texte « ~s »)~n", [G, T]), fail ),
    findall(V, ( member(_-P, Ps), vu(P, V) ), Vus0), sort(Vus0, Vus).
vu(P, avec_element) :- get_dict(temoins, P, Ts), once(( member(T, Ts), mot_egal(T) )).
vu(P, sans_element) :- get_dict(temoins, P, Ts), \+ ( member(T, Ts), mot_egal(T) ).
vu(P, mixte) :- get_dict(type_preuve, P, "mixte").
vu(P, contrainte) :- get_dict(temoins, P, Ts), once(( member(T, Ts), get_dict(type_appui, T, "contrainte") )).

% propriété 4 : la sortie 1.11 est valide ; privée du champ et rendue à la 1.10, elle est valide en 1.10
test(retirer_le_champ_et_remettre_la_1_10_donne_une_sortie_valide) :-
    cas_numerotes(Gs-_),
    maplist(invariance_de_la_forme, Gs).
invariance_de_la_forme(G) :-
    cas(G, Langue, Js, _, _),
    squelette("1.11", Langue, Js, D),
    (   valide(D, E1), E1 == [] -> true
    ;   valide(D, E2), format(user_error, "~Ngraine ~w : sortie 1.11 refusée : ~q~n", [G, E2]), fail ),
    maplist(sans_champ_code, D.codes, Cs), squelette("1.10", Langue, Cs, D10),
    (   valide(D10, []) -> true
    ;   valide(D10, E3), format(user_error, "~Ngraine ~w : privée du champ, refusée en 1.10 : ~q~n", [G, E3]), fail ).
% négatif : remettre la 1.10 SANS retirer le champ est refusé ; retirer le champ en gardant la 1.11 aussi
test(le_champ_en_1_10_et_son_absence_en_1_11_sont_refuses) :-
    doc111(D), accepte(D), maj([protocole], "1.10", D, M1), valide(M1, E1), assertion(E1 \== []),
    maplist(sans_champ_code, D.codes, Cs), maj([codes], Cs, D, M2), valide(M2, E2), assertion(E2 \== []).

:- end_tests(meme_sens_proprietes).

% =============================================================================================================================
% § 3 : « La fusion des deux passes garde le champ de chaque preuve. »
% =============================================================================================================================

manifeste_jouet(P, Termes, H) :-
    ( P == 1 -> R2 = cache ; R2 = visible_marque ),
    Corps = [ version_specification('0.3'), mode(attestees_seules), usage(normal),
              k_nomme(k_essai, [], [], [], p, attestees_seules),
              regle_pivot_dbnary(pivot_sens_a_sens_0_2), pivot_rang_2(R2), comptes(essai, P) ],
    empreinte_terme(Corps, H), append(Corps, [empreinte_k(H)], Termes).

% la ligne d'une passe : le document du squelette, au K de la passe
ligne_de_passe(P, Version, Champ, Codes0, D) :-
    manifeste_jouet(P, _, H),
    format(string(K), "k_essai ; noyau 0.4 ; specification 0.3 ; mode(attestees_seules) ; perimetre(p) ; usage(normal) ; empreinte(~w)", [H]),
    maplist(sans_champ_code, Codes0, Codes1),
    ( Champ == true -> maplist(avec_champ_code("fr"), Codes1, Codes2) ; Codes2 = Codes1 ),
    maplist(k_du_code(K), Codes2, Codes),
    squelette(Version, fr, Codes, D0),
    ( P == 1 -> Second = "non_calcule" ; Second = "passage_unique" ),
    D = D0.put(versions, D0.versions.put(_{k: K, second_rang: Second,
                                          k_mode: _{mode: "attestees_seules", options: [], usage: "normal"}})).
k_du_code(K, C0, C) :- C = C0.put(qualification, C0.qualification.put(k, K)).

% deux passes : la passe 1 a le code 11A (mot égal), la passe 2 a en plus le code 55E (autre) de rang 2
codes_des_passes(Cs1, Cs2) :-
    lions(lion, A), femme(B),
    traduire(k_identite_essai, fr, ['11A'-type(v(x), lion), '55E'-type(v(x), femme)], [A, B], [], Js, _, _),
    code_n(Js, '11A', C1), code_n(Js, '55E', C5),
    maplist(en_rang_2, [C5], [C52]),
    Cs1 = [C1], Cs2 = [C1, C52].
en_rang_2(C0, C) :-
    maplist(preuve_en_rang_2, C0.satisfaction.preuves, Ps),
    C = C0.put(_{satisfaction: C0.satisfaction.put(preuves, Ps), usage: C0.usage.put(rang, 2),
                  categorie: _{classe: "exploratoire_non_qualifie", raison: "rang 2", strate: null}}).

preuve_en_rang_2(P0, P) :- put_dict(rang, P0, 2, P).

ecrire_manifeste_jouet(Dir, P) :-
    make_directory(Dir), manifeste_jouet(P, Ts, _), directory_file_path(Dir, 'manifeste.pl', F),
    setup_call_cleanup(open(F, write, O, [encoding(utf8)]), forall(member(X, Ts), format(O, "~q.~n", [X])), close(O)).
ecrire_jsonl(F, Ds) :-
    setup_call_cleanup(open(F, write, O, [encoding(utf8)]),
                       forall(member(D, Ds), ( json_write_dict(O, D, [width(0)]), nl(O) )), close(O)).
lire_lignes(F, Ds) :-
    read_file_to_string(F, Txt, [encoding(utf8)]), split_string(Txt, "\n", "", Ls0), exclude(==(""), Ls0, Ls),
    maplist([L, D]>>( atom_json_dict(L, D0, []), sans_etiquettes(D0, D) ), Ls, Ds).

% fusion(+Ligne1, +Ligne2, -ok(Docs) | refus(Code, Message))
fusion(L1, L2, Res) :-
    tmp_file(meme_sens_fusion, Dos), make_directory(Dos),
    setup_call_cleanup(true, fusion_dans(Dos, L1, L2, Res), delete_directory_and_contents(Dos)).
fusion_dans(Dos, L1, L2, Res) :-
    maplist(directory_file_path(Dos), ['s1.jsonl', 's2.jsonl', k1, k2, 'f.jsonl', 'r.json'], [F1, F2, K1, K2, F, R]),
    ecrire_jsonl(F1, [L1]), ecrire_jsonl(F2, [L2]), ecrire_manifeste_jouet(K1, 1), ecrire_manifeste_jouet(K2, 2),
    sous_racine('outils/sortie/fusion_rangs.pl', Outil), current_prolog_flag(executable, Swipl),
    process_create(Swipl, [Outil, '--passe1', F1, '--k1', K1, '--passe2', F2, '--k2', K2, '--sortie', F, '--rapport', R],
                   [stdin(null), stdout(null), stderr(pipe(S)), process(Pid), environment(['LANG'='C.UTF-8'])]),
    call_cleanup(( set_stream(S, encoding(utf8)), read_string(S, _, Err) ), close(S)),
    process_wait(Pid, St),
    ( St == exit(0) -> lire_lignes(F, Ds), Res = ok(Ds) ; Res = refus(St, Err) ).

:- begin_tests(meme_sens_fusion).

% le montage, et la non-régression : la fusion de deux passes 1.10 aboutit (au commit de la spécification elle s'arrête sur une
% instanciation insuffisante, recategoriser/2 : l'accès « C0.put(...) » est évalué hors de la lambda de maplist)
test(regression_la_fusion_1_10_aboutit) :-
    codes_des_passes(C1, C2),
    ligne_de_passe(1, "1.10", false, C1, L1), ligne_de_passe(2, "1.10", false, C2, L2),
    fusion(L1, L2, R), ( R = ok([D]) -> get_dict(codes, D, Cs), length(Cs, N), assertion(N == 2) ; format(user_error, "~N~q~n", [R]), fail ).

test(la_fusion_1_11_garde_le_champ_de_chaque_preuve) :-
    codes_des_passes(C1, C2),
    ligne_de_passe(1, "1.11", true, C1, L1), ligne_de_passe(2, "1.11", true, C2, L2),
    fusion(L1, L2, R),
    ( R = ok([D]) -> true ; format(user_error, "~Nfusion refusée : ~q~n", [R]), fail ),
    get_dict(protocole, D, Pr), assertion(Pr == "1.11"), accepte(D),
    get_dict(codes, D, Cs), assertion(length(Cs, 2)),
    forall(preuve_d_un_code(Cs, N, P), preuve_fusionnee(N, P)).

preuve_fusionnee(N, P) :-
    get_dict(temoins, P, Ts), attendus("fr", N, Ts, Els), assertion(length(Els, 1)), assertion(champ_vaut(P, Els)).
% négatif : une passe 1.11 sans le champ n'est pas conforme et n'est pas fusionnée
test(la_fusion_refuse_une_passe_1_11_sans_le_champ) :-
    codes_des_passes(C1, C2),
    ligne_de_passe(1, "1.11", true, C1, T1), ligne_de_passe(2, "1.11", true, C2, T2), fusion(T1, T2, R0),
    assertion(R0 = ok(_)),
    ligne_de_passe(1, "1.11", false, C1, L1), fusion(L1, T2, R), assertion(R = refus(_, _)).

:- end_tests(meme_sens_fusion).

% =============================================================================================================================
% Bout en bout par la commande (§ 5, § 4)
% =============================================================================================================================

env_non_vide(N, V) :- getenv(N, V), V \== ''.

manque(Quoi) :-
    (   \+ ( env_non_vide('OEDIPAMAAS_BASE', B), directory_file_path(B, 'requetes_index.pl', I), exists_file(I) )
    ->  Quoi = 'OEDIPAMAAS_BASE (base avec requetes_index.pl)'
    ;   member(Nom, ['OEDIPAMAAS_K_COMPLET_ESSAI', 'OEDIPAMAAS_K_ATTESTEES_ESSAI']),
        \+ ( env_non_vide(Nom, Dk), exists_directory(Dk) )
    ->  Quoi = Nom
    ;   \+ ( env_non_vide('OEDIPAMAAS_UDPIPE', U), exists_file(U) ) -> Quoi = 'OEDIPAMAAS_UDPIPE'
    ;   \+ ( env_non_vide('OEDIPAMAAS_MODELES', M), exists_directory(M) ) -> Quoi = 'OEDIPAMAAS_MODELES'
    ).

meme_sens_base :-
    (   manque(Q) -> format(user_error, "~NSAUTÉ : meme_sens bout en bout : ~w absente ou introuvable~n", [Q]), fail ; true ).
ref_110(R) :- ( env_non_vide('OEDIPAMAAS_REF_110', R) -> true ; R = '5a060f36' ).
meme_sens_reference :-
    meme_sens_base,
    (   racine(Ra), ref_110(Rev), atom_concat(Rev, '^{commit}', Obj),
        catch(process_create(path(git), ['-C', Ra, 'cat-file', '-e', Obj], [stderr(null)]), _, fail)
    ->  true
    ;   format(user_error, "~NSAUTÉ : meme_sens référence 1.10 : le commit OEDIPAMAAS_REF_110 est absent de l'historique~n", []), fail ).

% les textes : § 5 (les trois phrases), § 4, une preuve par un autre mot, deux occurrences, des blancs de bord
texte_d(froid, "fr", "Une vague de froid s'abat sur la ville.").
texte_d(main, "en", "A wave of the hand greets the crowd.").
texte_d(plage, "fr", "Une vague se brise sur la plage.").
texte_d(chien, "fr", "Un chien est couché aux pieds d'un homme. Aucun chien n'est représenté.").
texte_d(deux, "fr", "Une vague suit une vague.").
texte_d(blancs, "fr", "  Une vague se brise sur la plage.  ").

:- dynamic travail/1, lot/2.

preparer_travail :-
    ( travail(_) -> true
    ; tmp_file(meme_sens, T), make_directory(T), assertz(travail(T)),
      directory_file_path(T, 'entree.jsonl', E),
      setup_call_cleanup(open(E, write, O, [encoding(utf8)]),
          forall(texte_d(I, L, X), ( json_write_dict(O, _{id: I, langue: L, texte: X}, [width(0)]), nl(O) )), close(O)) ).

executer(Exe, Args, Cwd) :-
    tmp_file_stream(text, FErr, SErr), close(SErr),
    setup_call_cleanup(
        open(FErr, write, E, [encoding(utf8)]),
        ( process_create(path(Exe), Args, [stdout(null), stderr(stream(E)), process(Pid), cwd(Cwd),
                                           environment(['LANG'='C.UTF-8', 'LC_ALL'='C.UTF-8'])]),
          process_wait(Pid, S) ),
        close(E)),
    (   S == exit(0) -> true
    ;   read_file_to_string(FErr, Err, [encoding(utf8)]),
        format(user_error, "~N~w ~q : ~w~n~s~n", [Exe, Args, S, Err]), fail ).

k_dossier(complet, K) :- getenv('OEDIPAMAAS_K_COMPLET_ESSAI', K).
k_dossier(attestees, K) :- getenv('OEDIPAMAAS_K_ATTESTEES_ESSAI', K).

% lancer(+Nom, +Commande, +Mode) : la commande sur le corpus ; une fois par Nom
lancer(Nom, Commande, Mode) :-
    (   lot(Nom, _) -> true
    ;   travail(T), getenv('OEDIPAMAAS_BASE', B), k_dossier(Mode, K), racine(R),
        directory_file_path(T, 'entree.jsonl', E),
        atomic_list_concat([T, '/', Nom, '.jsonl'], S), atomic_list_concat([T, '/', Nom, '.manifeste.json'], M),
        executer(swipl, [Commande, '--base', B, '--k', K, '--entree', E, '--sortie', S, '--delai-ms', '60000'], R),
        lire_lignes(S, Lignes), lire_json(M, Man),
        assertz(lot(Nom, _{lignes: Lignes, manifeste: Man}))
    ).
lire_json(F, D) :- setup_call_cleanup(open(F, read, S, [encoding(utf8)]), json_read_dict(S, D0), close(S)), sans_etiquettes(D0, D).

nom_du_mode(complet, cur_complet).
nom_du_mode(attestees, cur_attestees).

preparer_bout_en_bout :-
    preparer_travail, sous_racine('oedipamaas/socle/commande.pl', Cmd),
    forall(member(Mode, [complet, attestees]), ( nom_du_mode(Mode, Nom), lancer(Nom, Cmd, Mode) )).

nettoyer_travail :-
    ( travail(T) -> delete_directory_and_contents(T) ; true ), retractall(travail(_)), retractall(lot(_, _)).

document(Mode, Id, D) :-
    nom_du_mode(Mode, Nom), lot(Nom, R), atom_string(Id, S), member(D, R.lignes), D.document == S, !.
code_du(Mode, Id, N, C) :- document(Mode, Id, D), code_n(D.codes, N, C).

verifier_texte(Id, Forme, D, F) :-
    texte_d(Id, _, T), L is F - D, sub_string(T, D, L, _, S), assertion(S == Forme).

% un élément de la preuve : les valeurs écrites à la main ; le référent et l'atome sont ceux du témoin
element_attendu(Id, Notation, Mot, Langue, Debut, Fin, P, T) :-
    member(T, P.temoins), mot_egal(T), T.debut == Debut, !,
    verifier_texte(Id, Mot, Debut, Fin),
    el(Langue, Notation, e(Mot, T.referent, "texte", Debut, Fin, Mot, T.atome), E0), json_aller_retour(E0, E),
    champ_de(P, Els), assertion(memberchk(E, Els)).

:- begin_tests(meme_sens_bout_en_bout, [condition(meme_sens_base), setup(preparer_bout_en_bout), cleanup(nettoyer_travail)]).

% le protocole de la ligne et du manifeste, et la validité de chaque ligne et du manifeste
test(protocole_1_11_et_sorties_valides, [forall(member(Mode, [complet, attestees]))]) :-
    nom_du_mode(Mode, Nom), lot(Nom, R), length(R.lignes, N), assertion(N == 6),
    forall(member(D, R.lignes), ( assertion(D.protocole == "1.11"), assertion(D.erreur == null), accepte(D) )),
    assertion(R.manifeste.protocole == "1.11"),
    protocole:valider_manifeste(R.manifeste, Es), assertion(Es == []).

% § 5, lignes 1 à 3 : élément présent ; la sortie dit l'hypothèse, que le sens soit le même ou non
test(cas_d_acceptation_element_present,
     [forall(member(Mode-Id-Mot-L-Deb-Fin,
                    [complet-froid-"vague"-"fr"-4-9, attestees-froid-"vague"-"fr"-4-9,
                     complet-main-"wave"-"en"-2-6, attestees-main-"wave"-"en"-2-6,
                     complet-plage-"vague"-"fr"-4-9, attestees-plage-"vague"-"fr"-4-9]))]) :-
    code_du(Mode, Id, '25H2311', C), preuves(C, Ps), assertion(Ps \== []),
    member(P, Ps), once(( member(T, P.temoins), mot_egal(T), T.debut == Deb )), !,
    element_attendu(Id, "25H2311", Mot, L, Deb, Fin, P, _),
    champ_de(P, [E]), assertion(E.libelle.notation == "25H2311").

% deux occurrences : deux preuves, chacune à sa place ; et les décalages du champ avec blancs de bord
test(positions_exactes_de_deux_occurrences, [forall(member(Mode, [complet, attestees]))]) :-
    code_du(Mode, deux, '25H2311', C), preuves(C, Ps), assertion(length(Ps, 2)),
    findall(D-F, ( member(P, Ps), champ_de(P, [E]), D = E.texte.debut, F = E.texte.fin ), L0), msort(L0, L),
    assertion(L == [4-9, 19-24]),
    verifier_texte(deux, "vague", 4, 9), verifier_texte(deux, "vague", 19, 24).
test(decalages_avec_blancs_de_bord, [forall(member(Mode, [complet, attestees]))]) :-
    code_du(Mode, blancs, '25H2311', C), preuves(C, [P]),
    element_attendu(blancs, "25H2311", "vague", "fr", 6, 11, P, _).

% tous les codes et toutes les preuves : le champ est exactement un élément par témoin mot_egal ; un témoin d'un autre mot
% (chemin de sens, couverture) n'en a pas, et il y en a dans ce corpus
test(toutes_les_preuves_suivent_l_oracle, [forall(member(Mode, [complet, attestees]))]) :-
    nom_du_mode(Mode, Nom), lot(Nom, R),
    forall(member(D, R.lignes),
           ( texte_d(I, L, _), atom_string(I, D.document), !, toutes_conformes(L, D.codes) )).
test(un_texte_prouve_par_un_autre_mot_n_a_pas_d_element) :-
    document(complet, main, D),
    findall(P, ( preuve_d_un_code(D.codes, _, P), member(T, P.temoins), T.type_appui == "chemin_de_sens" ), Ps0),
    assertion(Ps0 \== []),
    forall(member(P, Ps0),
           ( champ_de(P, Els), findall(T, ( member(T, P.temoins), mot_egal(T) ), Ms),
             length(Els, N), length(Ms, Nm), assertion(N == Nm) )),
    % la preuve mixte « wave » vers « gesture » et « hand » : un élément pour hand seul
    once(( member(P, Ps0), P.type_preuve == "mixte" )),
    assertion(( champ_de(P, [E]), get_dict(mot, E, M), M \== "wave" )).

test(les_champs_qui_decident_ne_disent_rien_du_meme_sens, [forall(member(Mode, [complet, attestees]))]) :-
    nom_du_mode(Mode, Nom), lot(Nom, R),
    forall(( member(D, R.lignes), member(C, D.codes) ),
           ( sans_meme_sens(C.hypotheses), sans_meme_sens(C.raisons_non_etablissement) )).

% § 4 et § 2 : le mode attestees_seules ne sert jamais seul
test(paragraphe_4_complet_refuse_34B11) :-
    forall(code_du(complet, chien, '34B11', C),
           ( assertion(C.satisfaction.statut == "non_certifie"), assertion(C.satisfaction.preuves == []) )).
test(paragraphe_4_attestees_rend_34B11_conditionnel_avec_l_element) :-
    code_du(attestees, chien, '34B11', C), assertion(C.satisfaction.statut == "conditionnel"),
    preuves(C, [P]),
    element_attendu(chien, "34B11", "chien", "fr", 3, 8, P, _),
    champ_de(P, [_]).

% propriété 4 sur la sortie de la commande
test(sortie_privee_du_champ_valide_en_1_10, [forall(member(Mode, [complet, attestees]))]) :-
    nom_du_mode(Mode, Nom), lot(Nom, R),
    forall(member(D, R.lignes),
           ( accepte(D), sans_champ_document(D, D10), accepte(D10) )).

:- end_tests(meme_sens_bout_en_bout).

sans_champ_entree(E0, E) :-
    get_dict(preuves, E0, Ps0), maplist(sans_champ_preuve, Ps0, Ps), put_dict(preuves, E0, Ps, E).
sans_champ_document(D, D1) :-
    maplist(sans_champ_code, D.codes, Cs),
    (   get_dict(diagnostic, D, Dg), Dg \== null, get_dict(preuves_avant_interruption, Dg, Es), is_list(Es)
    ->  maplist(sans_champ_entree, Es, Es1),
        D0 = D.put(diagnostic, Dg.put(preuves_avant_interruption, Es1))
    ;   D0 = D ),
    D1 = D0.put(_{codes: Cs, protocole: "1.10"}).

% =============================================================================================================================
% § 5, dernière phrase : hors protocole, champ et ce que la version entraîne, la sortie est celle d'avant
% =============================================================================================================================

extraire_la_reference(Cmd) :-
    travail(T), directory_file_path(T, ref, Ref), make_directory(Ref),
    directory_file_path(T, 'ref.tar', Tar), racine(R), ref_110(Rev),
    executer(git, ['-C', R, archive, '-o', Tar, Rev, oedipamaas, outils], R),
    executer(tar, ['-xf', Tar, '-C', Ref], T),
    directory_file_path(Ref, 'oedipamaas/socle/commande.pl', Cmd).

preparer_reference :-
    preparer_bout_en_bout, extraire_la_reference(Ref),
    forall(member(Mode-Nom, [complet-ref_complet, attestees-ref_attestees]), lancer(Nom, Ref, Mode)).

% ce que la version entraîne : le protocole et l'empreinte des sources (versions.regles) ; les temps ; et la mention de la
% dérogation OEDIPAMAAS_INDEX_PERIME (versions.reglages.index_perime : la base n'est pas celle du code testé)
sans_empreinte_du_code(V0, V) :-
    ( del_dict(regles, V0, _, V1) -> true ; V1 = V0 ),
    (   get_dict(reglages, V1, R0), is_dict(R0), del_dict(index_perime, R0, _, R) -> put_dict(reglages, V1, R, V) ; V = V1 ).
comparable_ligne(D0, D) :-
    sans_champ_document(D0, D1),
    sans_empreinte_du_code(D1.versions, V),
    D = D1.put(_{versions: V, couts_ms: null}).
comparable_manifeste(M0, M) :-
    M1 = M0.put(_{protocole: "1.10", couts_ms: null, duree_s: null, sha256_sortie: null}),
    sans_empreinte_du_code(M1.versions, V),
    M = M1.put(versions, V).

:- begin_tests(meme_sens_reference_110,
               [condition(meme_sens_reference), setup(preparer_reference), cleanup(nettoyer_travail)]).

test(la_reference_ecrit_la_1_10) :-
    lot(ref_complet, R), forall(member(D, R.lignes), assertion(D.protocole == "1.10")).

test(hors_protocole_et_champ_la_sortie_est_identique,
     [forall(member(Cur-Ref, [cur_complet-ref_complet, cur_attestees-ref_attestees]))]) :-
    lot(Cur, A), lot(Ref, B),
    maplist(comparable_ligne, A.lignes, La), maplist(comparable_ligne, B.lignes, Lb),
    length(La, N), length(Lb, Nb), assertion(N == Nb),
    maplist(memes_lignes, La, Lb),
    comparable_manifeste(A.manifeste, Ma), comparable_manifeste(B.manifeste, Mb),
    assertion(Ma =@= Mb).
memes_lignes(A, B) :-
    ( A =@= B -> true ; get_dict(document, A, I), format(user_error, "~Ndocument ~w différent de la référence~n", [I]), fail ).

:- end_tests(meme_sens_reference_110).
