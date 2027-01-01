/*  Lot D0-b (docs/CHANTIER_R.md, § 4.1, Q-R2 (b)) : les genres non descriptifs et le mode strict. Tests d'acceptation A1 à A5, écrits d'après la
    seule spécification, avant et indépendamment de l'implémentation. A6 (mesure sur le banc R) n'est pas un test de ce fichier.

    SPÉCIFICATION (fait foi) : docs/CHANTIER_R.md, § 4.1 (points 1 à 7 ; critères A1 à A5), lue avec § 1 et § 2 ; docs/ASSERTIONS.md (portee/2 : represente, non_ancre,
    histoire, oeuvre ; enonciateur/2) ; docs/INTEGRATION_NOYAU.md, § 3 (le protocole). Les valeurs attendues ne viennent d'aucune sortie du moteur,
    sauf A1 et A2 : leurs références sont, PAR LA SPÉCIFICATION MÊME (« même ligne qu'en 1.4 », « chemin historique inchangé »), les sorties de la version d'avant (e0935dc,
    protocole 1.4), figées dans donnees_d0b/ par figer_references.pl avant le lot.

    INTERFACES employées (fixées par le contrat) :
      oedipamaas:assertions_de_figure(+Base, +Doc, -Fs), Doc : celui de lire_entree/3, `options.strict` booléen facultatif ;
      la commande (oedipamaas/socle/commande.pl) : `--strict`, `options.strict` du document, champ de sortie `lecture` {genre, ancrage, strict},
        `"protocole": "1.9"` ; protocole:valider_sortie/2, valider_manifeste/2, lire_entree/3, version_protocole/1.
    Le compteur du manifeste (« le manifeste compte les documents par valeur d'ancrage », point 5) n'a pas de nom fixé : il est cherché comme un dict
    à clés requis / par_construction, à n'importe quelle profondeur du manifeste.

    CRITÈRES ET TESTS
      A1  a1_ligne_identique_a_la_1_4 (noyau, description / inconnu hors strict : mêmes empreintes champ par champ qu'en 1.4, hors protocole, versions.regles,
          couts_ms, lecture) ; a1_lecture_ecrite (le champ `lecture` : genre, ancrage par_construction, strict faux) ; a1_protocole_1_6.
      A2  a2_chemin_historique_inchange (mêmes empreintes ; aucun champ ni sous-champ de `versions` hors de ceux que documente le protocole en
          vigueur, listés dans donnees_d0b/champs_documentes.pl : amendement A2-D0b, DECISIONS.md) ; a2_champs_documentes_a_jour ;
          a2_temoin_champ_invente (base non requise) ; a2_temoin_sur_la_sortie ; a2_pas_de_lecture.
      A3  a3_sans_rattachement_aucun_represente / a3_sans_rattachement_aucun_code (les trois textes de la spécification, genres notice, cartel, savant, inconnu strict) ;
          a3_rattaches_gardent_represente (les deux textes rattachés de la spécification) ; a3_controle_description (négatif : les mêmes textes, genre description,
          donnent des codes : la mesure n'est pas vide).
      A4  a4_option_du_document_l_emporte (lot sans --strict, lot avec --strict : les deux sens) ; a4_inconnu_strict_equivaut_a_notice (assertions) ;
          a4_strict_change_la_lecture (négatif) ; a4_codes_selon_le_mode.
      A5  a5_ligne_1_5_valide, a5_refuse_sans_lecture, a5_refuse_lecture_hors_schema, a5_accepte_1_4_sans_lecture, a5_sans_texte_de_figure_sans_lecture,
          a5_manifeste_compte_les_ancrages, p_entree_1_5, p_options_strict, p_version.
      A1, amendement (iv) de la comparaison à la 1.4 (aide_ref_1912.pl : l'empreinte du graphe, privé des seuls faits que la désignation relationnelle
          écrit en plus, docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md, § 7, § 8 Q-4, §§ 10 à 12) : groupe d0b_ref_1912_iv (sans base ; iv_generateur a
          une graine fixée et une graine libre, OEDIPAMAAS_GRAINE_REF_1912) et, sur les lignes réelles, a1_iv_* (groupe d0b_a1_a2).

    LECTURE DE LA SPÉCIFICATION (ambiguïtés relevées, voir le rapport de l'agent) :
      (1) Le point 6 de l'A1 (« à l'octet près hors protocole, versions.regles, couts_ms et lecture ») et le point 4 de D-r (une empreinte de la liste M « écrite
          dans `versions` ») se contredisent si les deux lots sont fusionnés : ici, les sous-champs de `versions` AJOUTÉS sont tolérés pour le noyau (et affichés) ;
          pour le chemin historique, seuls le sont ceux que documente le protocole en vigueur, à la valeur documentée (donnees_d0b/champs_documentes.pl ;
          amendement A2-D0b, DECISIONS.md, choix du coordinateur du 30/12, réversible). La liste est FERMÉE et explicite, tirée du
          protocole en vigueur, jamais de la sortie : un champ ajouté sans être documenté fait toujours échouer A2 (témoin
          a2_temoin_champ_invente). Les sous-champs qui existaient restent comparés un à un.
      (2) « Aucun code ≥ conditionnel » : statut ∈ {etabli, etablissable, candidat, conditionnel, conditionnel_par_derivation} (docs/USAGES_SORTIE.md, règle 3).
      (3) `lecture.genre` est le genre EFFECTIF : celui du document, ou le défaut de la commande (inconnu), jamais titre ; inconnu reste « inconnu » en mode strict
          (c'est `ancrage` qui devient « requis »).
      (4) `lecture.strict` est le mode effectif (l'option du document l'emporte), écrit aussi pour un genre qu'il ne touche pas (notice, description).
      (5) Un document sans texte de figure (titre seul) et une ligne en erreur n'ont pas de `lecture` (« sur chaque ligne du noyau qui a un texte de figure ») ;
          le validateur 1.5 les accepte sans.

    PRÉREQUIS : OEDIPAMAAS_BASE (la base compilée ; pour la COMMANDE, avec requetes_index.pl), OEDIPAMAAS_UDPIPE, OEDIPAMAAS_MODELES, swipl. Un prérequis absent est un saut
    déclaré sur la sortie d'erreur ; avec OEDIPAMAAS_CI_CHAINE=1 c'est un échec. Une chaîne de base périmée est refusée par la commande (code 2) sauf
    OEDIPAMAAS_INDEX_PERIME=accepter dans l'environnement (ce fichier ne la pose que pour les commandes sur la base des références, aide_ref_1912.pl). Les références
    A1/A2 dépendent de la base : celle qui a servi est dite en tête de donnees_d0b/(fichiers .attendu_e0935dc.pl) (versions.base). A1 (ligne identique à la 1.4) tourne
    sur cette base, désignée par OEDIPAMAAS_BASE_REF_1912, avec la liste FERMÉE des changements admis depuis la 1.4 (aide_ref_1912.pl) ; les autres critères
    tournent sur OEDIPAMAAS_BASE.  */
:- use_module(aide_r).
:- use_module(aide_ref_1912).
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module('../../oedipamaas/socle/protocole', []).
:- use_module('../../oedipamaas/socle/satisfaction', []).
:- use_module(library(random)).
:- use_module(library(plunit)).
:- use_module(library(json)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(readutil)).
:- encoding(utf8).

:- set_test_options([output(always)]).

:- prolog_load_context(directory, D), asserta(dossier_des_tests(D)).
donnees(F, P) :- dossier_des_tests(D), directory_file_path(D, 'donnees_d0b', DD), directory_file_path(DD, F, P).

:- ensure_loaded(donnees_d0b/champs_documentes).

% A2 amendé (A2-D0b) : la comparaison à la référence, comme en « historique » (aide_r:comparer_sortie/4 : aucun additif), puis seuls sont admis les
% sous-champs de `versions` écrits dans champs_documentes.pl, à la valeur que la documentation fixe pour le chemin historique.
ecart_a2(Sortie, Attendu, Pb) :-
    aide_r:comparer_sortie(Sortie, Attendu, historique, Pb0),
    (   Pb0 = versions_additive(Id, Sub), atom_concat('versions/', Sub, Chemin), champ_documente(_, Chemin, _, _, _)
    ->  get_dict(versions, Sortie, Vs), get_dict(Sub, Vs, V),
        \+ ( champ_documente(_, Chemin, Admise, _, _), V == Admise ),
        Pb = valeur_non_documentee(Id, Chemin, V)
    ;   Pb = Pb0
    ).

lecteur_ou_saut :- aide_r:chaine_ou_saut('test_d0b_genres', lecteur).
commande_ou_saut :- aide_r:commande_ou_saut('test_d0b_genres', commande).

json_ligne(L, D) :- atom_json_dict(L, D, []).
docs_du_fichier(F, Docs) :-
    read_file_to_string(F, T, [encoding(utf8)]), split_string(T, "\n", "\r", Ls0), exclude(==(""), Ls0, Ls),
    maplist(json_ligne, Ls, Docs).

% ------------------------------------------------------------------------------------------------------------------
% les lots de la commande, lancés une fois par nom

:- dynamic lot_memo/3.
% lot(+Nom, +Docs, +ArgsSup, -Sorties-Manifeste)
lot(Nom, _, _, R) :- lot_memo(Nom, S, M), !, R = S-M.
lot(Nom, Docs, Args, S-M) :-
    aide_r:lot_fichier_exit(Docs, Args, [], Exit, S, M, Err, _),
    (   Exit == 0 -> true ; format(user_error, "  la commande a rendu le code ~w : ~s~n", [Exit, Err]), throw(error(commande_en_echec(Exit), _)) ),
    assertz(lot_memo(Nom, S, M)).

par_id(Sorties, Id, S) :- atom_string(Id, IdS), member(S, Sorties), get_dict(document, S, IdS), !.

statuts_de_code([etabli, etablissable, candidat, conditionnel, conditionnel_par_derivation]).
code_dans_statuts(Code) :-
    get_dict(satisfaction, Code, Sat), get_dict(statut, Sat, S0), atom_string(S, S0), statuts_de_code(Ss), memberchk(S, Ss).
% une ligne en erreur n'a pas de codes : ce n'est pas une mesure (elle ferait passer « aucun code » par vacuité) : l'erreur est levée
codes_forts(Sortie, _) :-
    get_dict(erreur, Sortie, E), E \== null, get_dict(document, Sortie, Id),
    throw(error(ligne_en_erreur(Id, E), context(codes_forts/2, 'la ligne est en erreur : elle ne dit rien des codes'))).
codes_forts(Sortie, Ns) :-
    (   get_dict(codes, Sortie, Cs), is_list(Cs) -> true ; Cs = [] ),
    findall(N, ( member(C, Cs), code_dans_statuts(C), get_dict(notation, C, N) ), Ns).

% lecture_de(+Sortie, -Genre, -Ancrage, -Strict) : les trois champs de `lecture` (chaînes et booléens du JSON relu)
lecture_de(Sortie, G, A, S) :-
    get_dict(lecture, Sortie, L), is_dict(L), get_dict(genre, L, G0), get_dict(ancrage, L, A0), get_dict(strict, L, S),
    atom_string(G, G0), atom_string(A, A0).

% ------------------------------------------------------------------------------------------------------------------
% la lecture (assertions_de_figure/3), mémoïsée

:- dynamic lu/5.
% lire(+Cle, +Langue, +Genre, +Texte, +Strict, -Fs) : Genre : atome ou `aucun` ; Strict : true | false | aucun
lire(Cle, _, Genre, Texte, Strict, Fs) :- lu(Cle, Genre, Texte, Strict, Fs0), !, Fs = Fs0.
lire(Cle, Langue, Genre, Texte, Strict, Fs) :-
    base(B),
    aide_r:doc_de_figure(Cle, Langue, Genre, Texte, Strict, Doc),
    oedipamaas:assertions_de_figure(B, Doc, Fs),
    assertz(lu(Cle, Genre, Texte, Strict, Fs)).

representes(Fs, Ids) :-
    aide_r:ids_de_toutes_les_assertions(Fs, Tous),
    include(est_represente(Fs), Tous, Ids).
est_represente(Fs, A) :- aide_r:portee_de(Fs, A, represente).

% ------------------------------------------------------------------------------------------------------------------
% les textes de la spécification (A3)

% sans rattachement à l'image (§ 4.1 A3)
texte_sans_rattachement(t1, fr, "Le Sacrifice d'Isaac.").
texte_sans_rattachement(t2, fr, "Abraham sacrifie son fils Isaac.").
texte_sans_rattachement(t3, fr, "Saint Jérôme, vers 1603.").
% rattachés (§ 4.1 A3) ; Referents : des lemmes dont une assertion garde `represente`
texte_rattache(t4, fr, "On y voit un ange qui retient le bras d'Abraham.", [[ange], [bras], [abraham]]).
texte_rattache(t5, en, "The painting shows a lion.", [[lion]]).

genre_non_descriptif(notice, notice, aucun).
genre_non_descriptif(cartel, cartel, aucun).
genre_non_descriptif(savant, savant, aucun).
genre_non_descriptif(inconnu_strict, inconnu, true).      % nom du cas, genre du document, options.strict

tous_les_textes(Ts) :-
    findall(t(Id, L, T), ( texte_sans_rattachement(Id, L, T) ; texte_rattache(Id, L, T, _) ), Ts).

% les documents du lot « genres » : chaque texte dans chaque genre non descriptif, plus le témoin `description`
docs_genres(Docs) :-
    tous_les_textes(Ts),
    findall(D, ( member(t(Id, L, T), Ts), ( genre_non_descriptif(Nom, G, Strict), doc_texte(Id, Nom, L, G, Strict, T, D)
                                         ; doc_texte(Id, description, L, description, aucun, T, D) ) ), Docs).

doc_texte(Id, Nom, L, G, Strict, T, D) :-
    format(string(IdS), "~w_~w", [Id, Nom]), atom_string(L, LS), atom_string(G, GS),
    D0 = _{id: IdS, texte: T, langue: LS, genre: GS},
    (   Strict == aucun -> D = D0 ; D = D0.put(options, _{strict: Strict}) ).

id_doc(Id, Nom, IdDoc) :- format(atom(IdDoc), "~w_~w", [Id, Nom]).

% ==================================================================================================================
% P : le protocole (entrée, version) : ne demande ni la base ni UDPipe

:- begin_tests(d0b_protocole).

test(p_version) :- protocole:version_protocole(V), assertion(V == "1.11").

% A2 amendé : la liste des champs documentés couvre la version en vigueur, et chaque entrée est bien écrite dans le document qu'elle cite
test(a2_champs_documentes_a_jour) :-
    protocole:version_protocole(V), protocole_couvert(C), assertion(C == V),
    dossier_des_tests(D),
    forall(champ_documente(_, Chemin, _, Doc, Ecriture),
           (   atomic_list_concat([D, '/../../', Doc], F), read_file_to_string(F, T, [encoding(utf8)]),
               (   sub_string(T, _, _, _, Ecriture) -> true
               ;   format(user_error, "  écart : ~w : « ~s » n'est pas écrit dans ~w~n", [Chemin, Ecriture, Doc]), fail ) )).

% témoin de A2 : un champ inventé, à la racine ou dans `versions`, et une valeur non documentée d'un champ documenté sont des écarts ;
% les champs documentés, à leur valeur du chemin historique, n'en sont pas
test(a2_temoin_champ_invente) :-
    Attendu = [ligne("t")],
    Admise = _{document: "t", protocole: "1.9", versions: _{k_rangs: null, second_rang: "sans_objet", politique: null}},
    assertion(\+ ecart_a2(Admise, Attendu, _)),
    findall(P1, ecart_a2(Admise.put(versions/champ_invente, 1), Attendu, P1), Pbs1),
    assertion(Pbs1 == [versions_additive("t", champ_invente)]),
    findall(P2, ecart_a2(Admise.put(champ_invente, 1), Attendu, P2), Pbs2),
    assertion(Pbs2 == [champ_additif("t", champ_invente)]),
    findall(P3, ecart_a2(Admise.put(versions/second_rang, "calcule"), Attendu, P3), Pbs3),
    assertion(Pbs3 == [valeur_non_documentee("t", 'versions/second_rang', "calcule")]),
    findall(P4, ecart_a2(Admise.put(versions/politique, _{identifiant: "aucune"}), Attendu, P4), Pbs4),
    assertion(Pbs4 = [valeur_non_documentee("t", 'versions/politique', _)]).

test(p_entree_1_5) :-
    protocole:lire_entree(_{id: "x", texte: "Un lion.", langue: "fr", protocole: "1.5"}, R, inconnu),
    assertion(R = ok(_)).

% option de document `strict` : un booléen ; autre chose est champ_invalide (options.strict) ; absente, elle n'invente rien
test(p_options_strict) :-
    protocole:lire_entree(_{id: "x", texte: "Un lion.", langue: "fr", options: _{strict: true}}, R1, inconnu),
    assertion(( R1 = ok(D1), get_dict(options, D1, O1), get_dict(strict, O1, true) )),
    protocole:lire_entree(_{id: "x", texte: "Un lion.", langue: "fr", options: _{strict: false}}, R2, inconnu),
    assertion(( R2 = ok(D2), get_dict(options, D2, O2), get_dict(strict, O2, false) )),
    protocole:lire_entree(_{id: "x", texte: "Un lion.", langue: "fr"}, R3, inconnu),
    assertion(( R3 = ok(D3), \+ ( get_dict(options, D3, O3), get_dict(strict, O3, _) ) )),
    forall(member(Mauvais, ["oui", 1, null]),
           (   protocole:lire_entree(_{id: "x", texte: "Un lion.", langue: "fr", options: _{strict: Mauvais}}, R, inconnu),
               assertion(( R = erreur(champ_invalide, Champ, _), format(atom(C), "~w", [Champ]), C == 'options.strict' )) )).

% les versions antérieures restent valides en entrée
test(p_entree_1_4_toujours_acceptee) :-
    protocole:lire_entree(_{id: "x", texte: "Un lion.", langue: "fr", protocole: "1.4"}, R, inconnu),
    assertion(R = ok(_)).

:- end_tests(d0b_protocole).

% ==================================================================================================================
% A1, amendement (iv) : la comparaison à la 1.4 ramène l'empreinte du graphe. Graphes écrits à la main ou tirés : ni base ni UDPipe

% la liste de la spécification (§ 7 P-5, § 8 Q-4, §§ 10 à 12), un terme de chaque
faits_listes([nombre_grammatical(e1, pluriel), determination(e1, defini), quantification(e1, numeral), modifieur_non_subsectif(e1),
              coordonne(e2), nom_sans_titre(n_e2, 'Dion'), nom_incomplet(n_e2), tete_personne(e1)]).
% des faits d'avant le lot, dont nombre/2, voisin de nombre_grammatical/2
faits_historiques([texte("Un texte."), doc(fr, description), entite(e1, fils, p1), entite(e2, noe, p2), nom(n_e2, e2, "Noé", p2),
                   relation(r1, e1, de, e2, p1), nombre(e1, 3), coref(e1, e3), distinct(e1, e2), portee(e1, represente)]).

empreinte_du_graphe(G, H) :- satisfaction:empreinte(G, H).

% terme_de_preuve(+H, -T) : un terme de preuve tel que la sortie l'écrit, réduit à ses versions
terme_de_preuve(H, T) :-
    format(string(T), "~q", [preuve('11A', [noyau('noyau 0.4'), connaissances(k), graphe(H), langues(fr, en)], 1, [], [], [])]).

% une ligne avec le terme aux deux emplacements documentés, et la même chaîne hors d'eux
ligne_essai(H, _{document: "x", codes: [_{notation: T, satisfaction: _{statut: "etabli", preuves: [_{terme: T}, _{terme: T}]}}],
                 diagnostic: _{trace: T, preuves_avant_interruption: [_{notation: "11A", preuves: [_{terme: T}]}]}}) :-
    terme_de_preuve(H, T).

% ligne_attendue(+H, +H0) : H0 aux seuls emplacements documentés, H partout ailleurs
ligne_attendue(H, H0, _{document: "x", codes: [_{notation: T, satisfaction: _{statut: "etabli", preuves: [_{terme: T0}, _{terme: T0}]}}],
                        diagnostic: _{trace: T, preuves_avant_interruption: [_{notation: "11A", preuves: [_{terme: T0}]}]}}) :-
    terme_de_preuve(H, T), terme_de_preuve(H0, T0).

empreinte_inventee('0123456789abcdef0123456789abcdef01234567').
empreinte_inventee(abcdefabcdefabcdefabcdefabcdefabcdefabcd).

graine_ref_1912(fixee, 1912).
graine_ref_1912(libre, G) :-
    (   getenv('OEDIPAMAAS_GRAINE_REF_1912', A), atom_number(A, G) -> true ; random_between(1, 1000000, G) ),
    format(user_error, "  iv_generateur : OEDIPAMAAS_GRAINE_REF_1912=~w~n", [G]).

sous_liste(L, S) :- include([_]>>maybe, L, S).

:- begin_tests(d0b_ref_1912_iv).

% positif : les huit faits de la liste, et eux seuls, sont retirés
test(iv_liste_fermee_positif) :-
    faits_listes(L), faits_historiques(Hist), append(L, Hist, G0), random_permutation(G0, G),
    graphe_sans_designation(G, R), msort(R, R1), msort(Hist, Hist1), assertion(R1 == Hist1).

% négatif : un fait hors liste, même voisin par le nom ou l'arité, reste
test(iv_liste_fermee_negatif) :-
    Voisins = [nombre(e1, 2), nombre_grammatical(e1, pluriel, x), determination(e1), tete_personne(e1, e2), coordonne(e1, e2), champ_invente(x)],
    graphe_sans_designation(Voisins, R), assertion(R == Voisins).

% positif : H devient H0 aux emplacements graphe(H) des termes de preuves (codes et preuves avant interruption), et nulle part ailleurs
test(iv_emplacements) :-
    faits_historiques(Hist), faits_listes(L), append(Hist, L, G),
    empreinte_du_graphe(G, H), empreinte_du_graphe(Hist, H0), assertion(H \== H0),
    ligne_essai(H, S0), ramener_empreinte(G, S0, S), ligne_attendue(H, H0, Att), assertion(S =@= Att).

% négatif : un H qui n'est pas l'empreinte du graphe complet n'est pas remplacé
test(iv_h_invente, [forall(empreinte_inventee(F))]) :-
    faits_historiques(Hist), faits_listes(L), append(Hist, L, G),
    ligne_essai(F, S0), ramener_empreinte(G, S0, S), assertion(S =@= S0).

% limite : un graphe sans aucun fait de la liste : aucun remplacement, quel que soit H
test(iv_sans_fait_aucun_remplacement) :-
    faits_historiques(Hist), empreinte_du_graphe(Hist, H), once(empreinte_inventee(F)),
    forall(member(E, [H, F]), ( ligne_essai(E, S0), ramener_empreinte(Hist, S0, S), assertion(S =@= S0) )).

% propriété : pour tout graphe historique G et tout ensemble non vide A de faits listés, H(G+A) est ramenée à H(G) ; avec un fait historique
% retiré, ou un fait hors liste ajouté, le résultat n'est pas H(G)
test(iv_generateur, [forall(member(Sorte, [fixee, libre]))]) :-
    graine_ref_1912(Sorte, Graine), set_random(seed(Graine)),
    faits_historiques(Hist), faits_listes(L),
    forall(between(1, 100, I),
           (   sous_liste(Hist, G1), random_member(X, Hist), union([X], G1, G), random_member(Y, L), sous_liste(L, A0), union([Y], A0, A),
               append(G, A, Complet0), random_permutation(Complet0, Complet),
               empreinte_du_graphe(G, H14), empreinte_du_graphe(Complet, H),
               ligne_essai(H, S0), ramener_empreinte(Complet, S0, S), ligne_attendue(H, H14, Att),
               assertion(S =@= Att),
               subtract(Complet, [X], Retire), Ajoute = [ajout(I)|Complet],
               forall(member(Change, [Retire, Ajoute]),
                      ( empreinte_du_graphe(Change, Hc), ligne_essai(Hc, C0), ramener_empreinte(Change, C0, C), assertion(\+ C =@= Att) ))
           )).

:- end_tests(d0b_ref_1912_iv).

% ==================================================================================================================
% A1, A2 : identité avec la 1.4 / le chemin historique

:- begin_tests(d0b_a1_a2, [condition(commande_ou_saut)]).

a1_docs(Docs) :- donnees('a1.entree.jsonl', F), docs_du_fichier(F, Docs).

a1_lot(S-M) :- a1_docs(Docs), lot(a1_noyau, Docs, [], S-M).
a2_lot(S-M) :- a1_docs(Docs), lot(a1_historique, Docs, ['--raisonneur', 'historique-t1t2'], S-M).

% A1 : mêmes empreintes, champ par champ, qu'en 1.4 (hors protocole, versions.regles, couts_ms, lecture), pour les documents description et inconnu hors strict,
% sur la base des références et aux seuls changements admis près (aide_ref_1912.pl : liste fermée)
test(a1_ligne_identique_a_la_1_4) :-
    a1_lot_ref(Sorties), donnees('a1_noyau.attendu_e0935dc.pl', A), aide_r:lire_attendu_fichier(A, Attendu),
    a1_docs(Docs), length(Docs, N), assertion(length(Sorties, N)),
    findall(Pb, ( member(S, Sorties), comparer_ref_1912(S, Attendu, Pb) ), Pbs),
    (   Pbs == [] -> true ; forall(member(P, Pbs), format(user_error, "  écart : ~p~n", [P])) ),
    assertion(Pbs == []).

a1_lot_ref(Sorties) :-
    a1_docs(Docs), lot_sur_base_ref(a1_noyau_ref, Docs, Exit, Sorties, Err),
    (   Exit == 0 -> true ; format(user_error, "  la commande a rendu le code ~w : ~s~n", [Exit, Err]), throw(error(commande_en_echec(Exit), _)) ).

% témoins de la liste fermée (sur des codes écrits à la main, sans commande). C_partiel : un code de définition partielle tel que la 1.10 l'écrit
code_essai(StatutCompilation, Classe, Raison,
           _{notation: "11A", complet: true, compilation: _{statut: StatutCompilation, raisons: []},
             categorie: _{classe: "exploratoire_non_qualifie", raison: "r", strate: null}, versions_libelle: null,
             exploitabilite: _{exploitable: false, raisons: []},
             satisfaction: _{statut: "etabli", preuves: [_{terme: "p", identites: [], rang: 1, temoins: [], type_preuve: "mot_egal", sans_lien_lexical: false}]},
             usage: _{classe: Classe, appui_lexical: "mot_egal_type", raison: Raison, nature: "presentation", rang: 1, sans_lien_lexical: false}}).
code_essai_1_4(StatutCompilation, Raison,
               _{notation: "11A", complet: true, compilation: _{statut: StatutCompilation, raisons: []},
                 exploitabilite: _{exploitable: false, raisons: []},
                 satisfaction: _{statut: "etabli", preuves: [_{terme: "p"}]},
                 usage: _{classe: "appui_lexical_direct", appui_lexical: "mot_egal_type", raison: Raison, nature: "presentation"}}).
raison_retrogradee("règle 3 : statut etabli, au moins une preuve acceptée ; pas appui_lexical_direct : définition partielle (compilation partielle)").
raison_1_4("règle 2 : statut etabli, code complet, appui lexical mot_egal_type").
raison_1_6("règle 2 : statut etabli, code complet, définition compilée, appui lexical mot_egal_type").
ramene(C0, C) :- ramener_a_la_1_4(_{codes: [C0]}, S), S.codes = [C].
meme_json(A, B) :- aide_r:canon_sha(A, H1), aide_r:canon_sha(B, H2), H1 == H2.
% positif : champs 1.7 à 1.10 ignorés ; partielle rétrogradée et compilee avec « définition compilée » reviennent à la forme 1.4
test(a1_admis_positif) :-
    raison_retrogradee(R3), raison_1_4(R14), raison_1_6(R16),
    code_essai("partielle", "exploratoire", R3, P0), ramene(P0, P), code_essai_1_4("partielle", R14, AttP), assertion(meme_json(P, AttP)),
    code_essai("compilee", "appui_lexical_direct", R16, C0), ramene(C0, C), code_essai_1_4("compilee", R14, AttC), assertion(meme_json(C, AttC)).
% négatif : la rétrogradation d'un code compilee ou non_prise_en_charge n'est pas admise ; un champ non listé reste un écart
test(a1_admis_negatif, [forall(member(St, ["compilee", "non_prise_en_charge"]))]) :-
    raison_retrogradee(R3), code_essai(St, "exploratoire", R3, C0), ramene(C0, C),
    assertion(C.usage.classe == "exploratoire"), assertion(C.usage.raison == R3).
test(a1_admis_champ_hors_liste) :-
    raison_retrogradee(R3), raison_1_4(R14), code_essai("partielle", "exploratoire", R3, P0),
    ramene(P0.put(champ_invente, 1), P), code_essai_1_4("partielle", R14, Att),
    assertion(\+ meme_json(P, Att)), assertion(P.champ_invente == 1).
% limite : les champs de la 1.10 ne sont ignorés qu'à leurs emplacements documentés
test(a1_admis_limite_1_10) :-
    raison_retrogradee(R3), code_essai("partielle", "exploratoire", R3, P0),
    ramene(P0.put(identites, []), P1), assertion(P1.identites == []),
    ramene(P0.put(usage/categorie, "x"), P2), assertion(P2.usage.categorie == "x").
% limite : « rang » n'est ignoré qu'à ses emplacements documentés ; une autre raison sur un code partiel n'est pas restituée
test(a1_admis_limite) :-
    raison_retrogradee(R3), code_essai("partielle", "exploratoire", R3, P0),
    ramene(P0.put(rang, 1), P1), assertion(P1.rang == 1),
    code_essai("partielle", "exploratoire", "règle 3 : statut etabli, au moins une preuve acceptée", Q0), ramene(Q0, Q),
    assertion(Q.usage.classe == "exploratoire").
% négatif, condition par condition : un code partiel auquel manque UNE des conditions de la règle 2 n'est pas restitué (code rendu tel quel, hors champs 1.7 à 1.10)
hors_condition(incomplet, P0, P0.put(complet, false)).
hors_condition(exploitable, P0, P0.put(exploitabilite/exploitable, true)).
hors_condition(statut_etablissable, P0, P) :-
    R = "règle 3 : statut etablissable, au moins une preuve acceptée ; pas appui_lexical_direct : définition partielle (compilation partielle)",
    P = P0.put(satisfaction/statut, "etablissable").put(usage/raison, R).
hors_condition(appui_direct, P0, P0.put(usage/appui_lexical, "direct")).
hors_condition(classe_hors_usage, P0, P0.put(usage/classe, "hors_usage")).
inchange(C0) :-
    ramene(C0, C),
    assertion(C.usage.classe == C0.usage.classe), assertion(C.usage.raison == C0.usage.raison).
test(a1_admis_negatif_condition_par_condition,
     [forall(member(Cas, [incomplet, exploitable, statut_etablissable, appui_direct, classe_hors_usage]))]) :-
    raison_retrogradee(R3), code_essai("partielle", "exploratoire", R3, P0),
    hors_condition(Cas, P0, P), inchange(P).
% négatif, seconde moitié : « définition compilée » n'est retirée ni d'un code partiel, ni d'une autre classe
test(a1_admis_negatif_definition_compilee,
     [forall(member(St-Classe, ["partielle"-"appui_lexical_direct", "non_prise_en_charge"-"appui_lexical_direct", "compilee"-"exploratoire"]))]) :-
    raison_1_6(R16), code_essai(St, Classe, R16, C0), inchange(C0).
% témoin sur les lignes réelles : un changement hors liste fait sortir `codes` en écart (la comparaison n'est pas vide)
test(a1_temoin_sur_la_sortie) :-
    a1_lot_ref(Sorties), donnees('a1_noyau.attendu_e0935dc.pl', A), aide_r:lire_attendu_fichier(A, Attendu),
    member(S, Sorties), S.codes = [C|Cs], !,
    get_dict(document, S, Id),
    assertion(\+ comparer_ref_1912(S, Attendu, champ_different(Id, codes))),
    assertion(comparer_ref_1912(S.put(codes, [C.put(champ_invente, "x")|Cs]), Attendu, champ_different(Id, codes))).

% témoins de (iv) sur les lignes réelles. Une ligne réelle, sa référence, le graphe relu de son document et le graphe privé des faits listés
ligne_reelle(Id, S, Attendu, G, G0) :-
    a1_lot_ref(Sorties), donnees('a1_noyau.attendu_e0935dc.pl', A), aide_r:lire_attendu_fichier(A, Attendu),
    par_id(Sorties, Id, S), atom_string(Id, IdS), graphe_du_document_ref(IdS, G), graphe_sans_designation(G, G0).

% la ligne telle que l'écrirait un moteur dont le graphe a l'empreinte H1 au lieu de H (substitution écrite ici, indépendante de l'aide)
avec_empreinte(H, H1, S0, S) :-
    format(string(A), "graphe(~q)", [H]), format(string(B), "graphe(~q)", [H1]),
    maplist(code_avec(A, B), S0.codes, Cs), S1 = S0.put(codes, Cs),
    (   get_dict(diagnostic, S1, D), is_dict(D), get_dict(preuves_avant_interruption, D, Es0), is_list(Es0)
    ->  maplist(entree_avec(A, B), Es0, Es), S = S1.put(diagnostic, D.put(preuves_avant_interruption, Es))
    ;   S = S1 ).
code_avec(A, B, C0, C) :-
    (   get_dict(satisfaction, C0, Sat), get_dict(preuves, Sat, Ps0) -> maplist(preuve_avec(A, B), Ps0, Ps), C = C0.put(satisfaction/preuves, Ps) ; C = C0 ).
entree_avec(A, B, E0, E) :- maplist(preuve_avec(A, B), E0.preuves, Ps), E = E0.put(preuves, Ps).
preuve_avec(A, B, P0, P) :- atomic_list_concat(Parts, A, P0.terme), atomic_list_concat(Parts, B, T0), atom_string(T0, T), P = P0.put(terme, T).

% le graphe du moteur changé en G1 (et la ligne avec son empreinte) : `codes` doit rester en écart avec la 1.4
reste_un_ecart(Id, S, Attendu, G, G1) :-
    empreinte_du_graphe(G, H), empreinte_du_graphe(G1, H1), assertion(H \== H1),
    avec_empreinte(H, H1, S, S1), assertion(S1 \== S),
    atom_string(Id, IdS), assertion(comparer_ref_1912_avec(G1, S1, Attendu, champ_different(IdS, codes))).

doc_avec_faits_listes(a1_desc_fr).
doc_avec_faits_listes(a1_budget_court).

% positif (et non-vacuité des négatifs) : des faits listés sont dans le graphe, et la ligne est conforme à la 1.4
test(a1_iv_positif, [forall(doc_avec_faits_listes(Id))]) :-
    ligne_reelle(Id, S, Attendu, G, G0), assertion(G0 \== G),
    assertion(\+ comparer_ref_1912(S, Attendu, _)).

test(a1_iv_fait_hors_liste, [forall(doc_avec_faits_listes(Id))]) :-
    ligne_reelle(Id, S, Attendu, G, _),
    reste_un_ecart(Id, S, Attendu, G, [champ_invente(e_1_1)|G]).

test(a1_iv_fait_historique_retire, [forall(doc_avec_faits_listes(Id))]) :-
    ligne_reelle(Id, S, Attendu, G, _),
    F = entite(_, _, _), once(select(F, G, G1)),
    reste_un_ecart(Id, S, Attendu, G, G1).

test(a1_iv_fait_historique_modifie, [forall(doc_avec_faits_listes(Id))]) :-
    ligne_reelle(Id, S, Attendu, G, _),
    once(select(entite(E, T, P), G, Reste)), atom_concat(T, '_modifie', T1),
    reste_un_ecart(Id, S, Attendu, G, [entite(E, T1, P)|Reste]).

% H inventé, avec le graphe réel du document (comparer_ref_1912 le relit lui-même)
test(a1_iv_h_invente, [forall(( doc_avec_faits_listes(Id), empreinte_inventee(F) ))]) :-
    ligne_reelle(Id, S, Attendu, G, _), empreinte_du_graphe(G, H),
    avec_empreinte(H, F, S, S1), atom_string(Id, IdS),
    assertion(comparer_ref_1912(S1, Attendu, champ_different(IdS, codes))).

% de même dans diagnostic.preuves_avant_interruption seul (codes laissés tels quels)
test(a1_iv_h_invente_diagnostic) :-
    ligne_reelle(a1_budget_court, S, Attendu, G, _), empreinte_du_graphe(G, H), empreinte_inventee(F), !,
    avec_empreinte(H, F, S, S1), S2 = S.put(diagnostic, S1.diagnostic), assertion(S2 \== S),
    assertion(comparer_ref_1912(S2, Attendu, champ_different("a1_budget_court", diagnostic))).

% limite : un document réel sans aucun fait de la liste n'a aucun remplacement
test(a1_iv_sans_fait_listes) :-
    ligne_reelle(a1_titre_et_description, S, _, G, G0), assertion(G0 == G),
    ramener_empreinte(G, S, S1), assertion(S1 == S).

% A1/point 5 : le champ `lecture` : genre effectif, ancrage, strict
test(a1_lecture_ecrite) :-
    a1_lot(Sorties-_),
    % Id - genre effectif attendu
    Attendus = [a1_desc_fr-description, a1_desc_en-description, a1_inconnu_fr-inconnu, a1_sans_genre_en-inconnu,
                a1_titre_et_description-description, a1_budget_court-description],
    findall(Pb, ( member(Id-G, Attendus), par_id(Sorties, Id, S),
                  (   lecture_de(S, G1, A1, St1) -> ( G1 == G, A1 == par_construction, St1 == false -> fail ; Pb = lecture(Id, G1, A1, St1, attendu(G, par_construction, false)) )
                  ;   Pb = lecture_absente(Id) ) ), Pbs),
    (   Pbs == [] -> true ; forall(member(P, Pbs), format(user_error, "  écart : ~p~n", [P])) ),
    assertion(Pbs == []).

test(a1_protocole_1_10) :-
    a1_lot(Sorties-M),
    forall(member(S, Sorties), assertion(( get_dict(protocole, S, P), P == "1.11" ))),
    assertion(( get_dict(protocole, M, MP), MP == "1.11" )).

% A2 : le chemin historique : mêmes empreintes, aucun champ ni sous-champ hors de ceux que documente le protocole en vigueur (A2-D0b)
test(a2_chemin_historique_inchange) :-
    a2_lot(Sorties-_), donnees('a2_historique.attendu_e0935dc.pl', A), aide_r:lire_attendu_fichier(A, Attendu),
    a1_docs(Docs), length(Docs, N), assertion(length(Sorties, N)),
    findall(Pb, ( member(S, Sorties), ecart_a2(S, Attendu, Pb) ), Pbs),
    (   Pbs == [] -> true ; forall(member(P, Pbs), format(user_error, "  écart : ~p~n", [P])) ),
    assertion(Pbs == []).

% témoin de A2 sur les lignes réelles du chemin historique : un champ inventé ajouté à une ligne est un écart (la comparaison n'est pas vide)
test(a2_temoin_sur_la_sortie) :-
    a2_lot(Sorties-_), donnees('a2_historique.attendu_e0935dc.pl', A), aide_r:lire_attendu_fichier(A, Attendu),
    assertion(Sorties \== []),
    forall(member(S, Sorties),
           (   get_dict(document, S, Id),
               assertion(ecart_a2(S.put(versions/champ_invente, "x"), Attendu, versions_additive(Id, champ_invente))),
               assertion(ecart_a2(S.put(champ_invente, "x"), Attendu, champ_additif(Id, champ_invente))) )).

% A2/point 7 : le chemin historique n'a pas de `lecture` (le champ est « sur chaque ligne du noyau »)
test(a2_pas_de_lecture) :-
    a2_lot(Sorties-_),
    forall(member(S, Sorties), assertion(\+ get_dict(lecture, S, _))).

:- end_tests(d0b_a1_a2).

% ==================================================================================================================
% A3 : sans rattachement, aucun code ≥ conditionnel ; avec rattachement, des assertions `represente`

:- begin_tests(d0b_a3_lecteur, [condition(lecteur_ou_saut)]).

% § 4.1 point 1 : sans rattachement, une assertion n'a pas la portée `represente` (non_ancre, histoire ou oeuvre) : aucune assertion `represente`
test(a3_sans_rattachement_aucun_represente, [forall(( texte_sans_rattachement(Id, L, T), genre_non_descriptif(Nom, G, Strict) ))]) :-
    id_doc(Id, Nom, Cle),
    lire(Cle, L, G, T, Strict, Fs),
    representes(Fs, Reps),
    (   Reps == [] -> true ; format(user_error, "  écart : ~w (~w) : assertions `represente` sans rattachement : ~w~n", [Id, Nom, Reps]) ),
    assertion(Reps == []),
    % la portée n'est jamais autre que celles de ASSERTIONS.md
    aide_r:ids_de_toutes_les_assertions(Fs, Tous),
    forall(member(A, Tous), assertion(( aide_r:portee_de(Fs, A, P), memberchk(P, [non_ancre, histoire, oeuvre, autre_oeuvre, source]) ))).

% § 4.1 A3, négatif : le même texte lu comme une description (ancré par construction) garde ses assertions `represente`
test(a3_controle_description_assertions, [forall(texte_sans_rattachement(Id, L, T))]) :-
    id_doc(Id, description, Cle),
    lire(Cle, L, description, T, aucun, Fs),
    representes(Fs, Reps),
    assertion(Reps \== []).

% texte rattaché : les référents rattachés gardent `represente` (genres non descriptifs et inconnu strict)
test(a3_rattaches_gardent_represente, [forall(( texte_rattache(Id, L, T, Lemmes), genre_non_descriptif(Nom, G, Strict) ))]) :-
    id_doc(Id, Nom, Cle),
    lire(Cle, L, G, T, Strict, Fs),
    forall(member(V, Lemmes),
           (   aide_r:lemme_ids(Fs, V, Ids),
               findall(P, ( member(A, Ids), aide_r:portee_de(Fs, A, P) ), Ps),
               (   memberchk(represente, Ps) -> true ; format(user_error, "  écart : ~w (~w) : le lemme ~w n'a pas `represente` (portées lues : ~w)~n", [Id, Nom, V, Ps]), fail ) )).

:- end_tests(d0b_a3_lecteur).

:- begin_tests(d0b_a3_codes, [condition(commande_ou_saut)]).

genres_lot(Docs, Sorties-M) :- docs_genres(Docs), lot(genres, Docs, [], Sorties-M).

% A3 : aucun code ≥ conditionnel pour un texte sans rattachement
test(a3_sans_rattachement_aucun_code, [forall(( texte_sans_rattachement(Id, _, _), genre_non_descriptif(Nom, _, _) ))]) :-
    genres_lot(_, Sorties-_), id_doc(Id, Nom, Cle), par_id(Sorties, Cle, S),
    codes_forts(S, Ns),
    (   Ns == [] -> true ; format(user_error, "  écart : ~w (~w) : codes ≥ conditionnel : ~w~n", [Id, Nom, Ns]) ),
    assertion(Ns == []).

% négatif : les mêmes textes lus en description donnent des codes (sinon la mesure précédente serait vide)
test(a3_controle_description) :-
    genres_lot(_, Sorties-_),
    findall(Id-Ns, ( texte_sans_rattachement(Id, _, _), id_doc(Id, description, Cle), par_id(Sorties, Cle, S), codes_forts(S, Ns), Ns \== [] ), Avec),
    format(user_error, "  A3 contrôle : textes sans rattachement qui donnent des codes en description : ~w~n", [Avec]),
    assertion(Avec \== []).

:- end_tests(d0b_a3_codes).

% ==================================================================================================================
% A4 : l'option du document l'emporte sur --strict ; inconnu strict ≡ notice

:- begin_tests(d0b_a4_lecteur, [condition(lecteur_ou_saut)]).

sans_doc(Fs, Fs1) :- exclude(est_doc, Fs, Fs0), msort(Fs0, Fs1).
est_doc(doc(_, _)).

% inconnu strict ≡ notice sur les assertions (hors le terme doc/2, qui dit le genre)
test(a4_inconnu_strict_equivaut_a_notice, [forall(( tous_les_textes(Ts), member(t(Id, L, T), Ts) ))]) :-
    id_doc(Id, a4_inconnu_strict, C1), id_doc(Id, a4_notice, C2),
    lire(C1, L, inconnu, T, true, F1), lire(C2, L, notice, T, aucun, F2),
    sans_doc(F1, A), sans_doc(F2, B),
    assertion(A == B).

% l'option du document : `strict: true` (inconnu) ≡ notice ; `strict: false` ≡ option absente
test(a4_option_du_document_sur_les_assertions, [forall(( tous_les_textes(Ts), member(t(Id, L, T), Ts) ))]) :-
    id_doc(Id, a4_doc_false, C1), id_doc(Id, a4_doc_absente, C2),
    lire(C1, L, inconnu, T, false, F1), lire(C2, L, inconnu, T, aucun, F2),
    msort(F1, A), msort(F2, B),
    assertion(A == B).

% négatif : le mode strict change la lecture d'un texte sans rattachement (inconnu hors strict : lu comme une description)
test(a4_strict_change_la_lecture, [forall(texte_sans_rattachement(Id, L, T))]) :-
    id_doc(Id, a4_ns, C1), id_doc(Id, a4_s, C2),
    lire(C1, L, inconnu, T, false, F1), lire(C2, L, inconnu, T, true, F2),
    representes(F1, R1), representes(F2, R2),
    assertion(R1 \== []), assertion(R2 == []).

:- end_tests(d0b_a4_lecteur).

:- begin_tests(d0b_a4_commande, [condition(commande_ou_saut)]).

a4_docs([_{id: "d1", texte: "Le Sacrifice d'Isaac.", langue: "fr", genre: "inconnu"},
         _{id: "d2", texte: "Le Sacrifice d'Isaac.", langue: "fr", genre: "inconnu", options: _{strict: true}},
         _{id: "d3", texte: "Le Sacrifice d'Isaac.", langue: "fr", genre: "inconnu", options: _{strict: false}},
         _{id: "d4", texte: "Le Sacrifice d'Isaac.", langue: "fr", genre: "notice", options: _{strict: false}},
         _{id: "d5", texte: "Le Sacrifice d'Isaac.", langue: "fr", genre: "description", options: _{strict: true}},
         _{id: "d6", texte: "Le Sacrifice d'Isaac.", langue: "fr"}]).

% (Id, genre, ancrage, strict) attendus sans --strict puis avec --strict
a4_attendu(sans, d1, inconnu, par_construction, false).
a4_attendu(sans, d2, inconnu, requis, true).
a4_attendu(sans, d3, inconnu, par_construction, false).
a4_attendu(sans, d4, notice, requis, false).
a4_attendu(sans, d5, description, par_construction, true).
a4_attendu(sans, d6, inconnu, par_construction, false).
a4_attendu(avec, d1, inconnu, requis, true).
a4_attendu(avec, d2, inconnu, requis, true).
a4_attendu(avec, d3, inconnu, par_construction, false).       % l'option du document l'emporte sur --strict
a4_attendu(avec, d4, notice, requis, false).
a4_attendu(avec, d5, description, par_construction, true).
a4_attendu(avec, d6, inconnu, requis, true).

a4_lot(Mode, Sorties-M) :-
    a4_docs(Docs),
    (   Mode == sans -> lot(a4_sans, Docs, [], Sorties-M) ; lot(a4_avec, Docs, ['--strict'], Sorties-M) ).

test(a4_option_du_document_l_emporte, [forall(member(Mode, [sans, avec]))]) :-
    a4_lot(Mode, Sorties-_),
    findall(Pb, ( a4_attendu(Mode, Id, G, A, St), par_id(Sorties, Id, S),
                  (   lecture_de(S, G1, A1, St1) -> ( G1 == G, A1 == A, St1 == St -> fail ; Pb = ecart(Mode, Id, lu(G1, A1, St1), attendu(G, A, St)) )
                  ;   Pb = lecture_absente(Mode, Id) ) ), Pbs),
    (   Pbs == [] -> true ; forall(member(P, Pbs), format(user_error, "  écart : ~p~n", [P])) ),
    assertion(Pbs == []).

% les codes suivent le mode effectif : texte sans rattachement, aucun code ≥ conditionnel en mode strict effectif ; des codes (négatif) hors strict
test(a4_codes_selon_le_mode) :-
    a4_lot(sans, S1-_), a4_lot(avec, S2-_),
    forall(member(Id, [d2, d4]), ( par_id(S1, Id, S), codes_forts(S, Ns), assertion(Ns == []) )),                  % sans --strict : requis par le document, ou notice
    forall(member(Id, [d1, d3, d5, d6]), ( par_id(S1, Id, S), codes_forts(S, Ns), assertion(Ns \== []) )),         % lus comme des descriptions
    forall(member(Id, [d1, d2, d4, d6]), ( par_id(S2, Id, S), codes_forts(S, Ns), assertion(Ns == []) )),          % avec --strict
    forall(member(Id, [d3, d5]), ( par_id(S2, Id, S), codes_forts(S, Ns), assertion(Ns \== []) )).                 % le document l'emporte / description

:- end_tests(d0b_a4_commande).

% ==================================================================================================================
% A5 : le validateur 1.5

:- begin_tests(d0b_a5, [condition(commande_ou_saut)]).

% une ligne 1.5 avec texte de figure, prise au lot « genres » (notice)
ligne_1_5(S) :-
    docs_genres(Docs), lot(genres, Docs, [], Sorties-_), id_doc(t4, notice, Id), par_id(Sorties, Id, S),
    (   get_dict(lecture, S, _) -> true ; format(user_error, "  écart : la ligne ~w n'a pas de champ `lecture`~n", [Id]), fail ).

champ_cite(Erreurs, Mot) :- member(erreur(Champ, _), Erreurs), format(atom(C), "~w", [Champ]), sub_atom(C, _, _, _, Mot), !.

test(a5_ligne_1_5_valide) :-
    docs_genres(Docs), lot(genres, Docs, [], Sorties-_),
    forall(member(S, Sorties),
           (   protocole:valider_sortie(S, Es), get_dict(document, S, Id),
               (   Es == [] -> true ; format(user_error, "  écart : ~w : ~p~n", [Id, Es]), fail ) )),
    forall(member(S, Sorties), assertion(( get_dict(protocole, S, P), P == "1.11" ))),
    forall(member(S, Sorties), assertion(get_dict(lecture, S, _))).

% une ligne avec texte de figure sans `lecture` est refusée, et l'erreur nomme `lecture`
test(a5_refuse_sans_lecture) :-
    ligne_1_5(S), del_dict(lecture, S, _, S1),
    protocole:valider_sortie(S1, Es),
    assertion(Es \== []), assertion(champ_cite(Es, lecture)).

% toute valeur hors schéma : refus
test(a5_refuse_lecture_hors_schema, [forall(mutation(Nom, _))]) :-
    ligne_1_5(S), get_dict(lecture, S, L), mutation(Nom, Mut), call(Mut, L, L1),
    S1 = S.put(lecture, L1),
    protocole:valider_sortie(S1, Es),
    (   Es \== [] -> true ; format(user_error, "  écart : la mutation ~w de lecture est acceptée~n", [Nom]), fail ).

mutation(genre_inconnu_du_schema, m_genre("peinture")).
mutation(genre_titre, m_genre("titre")).
mutation(genre_nombre, m_genre(1)).
mutation(ancrage_hors_schema, m_ancrage("autre")).
mutation(ancrage_booleen, m_ancrage(true)).
mutation(strict_chaine, m_strict("oui")).
mutation(strict_nul, m_strict(null)).
mutation(strict_nombre, m_strict(1)).
mutation(cle_en_trop, m_en_trop).
mutation(sans_genre, m_sans(genre)).
mutation(sans_ancrage, m_sans(ancrage)).
mutation(sans_strict, m_sans(strict)).
mutation(lecture_pas_un_dict, m_remplace("notice")).

m_genre(V, L, L1) :- L1 = L.put(genre, V).
m_ancrage(V, L, L1) :- L1 = L.put(ancrage, V).
m_strict(V, L, L1) :- L1 = L.put(strict, V).
m_en_trop(L, L1) :- L1 = L.put(autre_cle, "x").
m_sans(K, L, L1) :- del_dict(K, L, _, L1).
m_remplace(V, _, V).

% la 1.10 ajoute, par code, categorie et, par preuve, identites (versions.politique est retiré en entier avec les champs 1.9)
sans_champs_1_10(S0, S) :-
    get_dict(codes, S0, Cs0), maplist(sans_categorie_1_10, Cs0, Cs), S = S0.put(codes, Cs).
sans_categorie_1_10(C0, C) :-
    del_dict(categorie, C0, _, Ca), del_dict(versions_libelle, Ca, _, C1),
    get_dict(satisfaction, C1, S0), get_dict(preuves, S0, Ps0), maplist(del_dict_identites, Ps0, Ps),
    C = C1.put(satisfaction, S0.put(preuves, Ps)).
del_dict_identites(P0, P) :- del_dict(identites, P0, _, P1), del_dict(meme_sens_suppose, P1, _, P).       % et la 1.11

% la ligne écrite (1.8) sans ce que la 1.7 et la 1.8 ajoutent : usage.rang, rang des preuves, versions.k_rangs, versions.second_rang
% la 1.9 ajoute versions.politique, usage.sans_lien_lexical et, par preuve, temoins, type_preuve et sans_lien_lexical
sans_champs_1_9(S0, S) :-
    get_dict(versions, S0, V0), del_dict(politique, V0, _, V),
    get_dict(codes, S0, Cs0), maplist(sans_temoins_1_9, Cs0, Cs), S = S0.put(versions, V).put(codes, Cs).
sans_temoins_1_9(C0, C) :-
    get_dict(usage, C0, U0), del_dict(sans_lien_lexical, U0, _, U),
    get_dict(satisfaction, C0, S0), get_dict(preuves, S0, Ps0), maplist(preuve_sans_temoins_1_9, Ps0, Ps),
    C = C0.put(usage, U).put(satisfaction, S0.put(preuves, Ps)).
preuve_sans_temoins_1_9(P0, P) :-
    del_dict(temoins, P0, _, P1), del_dict(type_preuve, P1, _, P2), del_dict(sans_lien_lexical, P2, _, P).

sans_champs_1_7(S0, S) :-
    get_dict(versions, S0, V0), del_dict(k_rangs, V0, _, Va), del_dict(second_rang, Va, _, V),
    get_dict(codes, S0, Cs0), maplist(sans_rang_1_7, Cs0, Cs), S = S0.put(versions, V).put(codes, Cs).
% la 1.7 ajoute `usage.rang` et le `rang` des preuves (1 ici : ces K ne publient aucun second rang), hors de la forme des versions antérieures
sans_rang_1_7(C0, C) :-
    get_dict(usage, C0, U0), del_dict(rang, U0, R, U), assertion(R == 1),
    get_dict(satisfaction, C0, S0), get_dict(preuves, S0, Ps0), maplist(preuve_sans_rang_1_7, Ps0, Ps),
    C = C0.put(usage, U).put(satisfaction, S0.put(preuves, Ps)).
preuve_sans_rang_1_7(P0, P) :- del_dict(rang, P0, R, P), assertion(R == 1).

% les versions antérieures restent valides : la même ligne, étiquetée 1.4 et sans `lecture`
test(a5_accepte_1_4_sans_lecture) :-
    ligne_1_5(S110), sans_champs_1_10(S110, S19), sans_champs_1_9(S19, S17), sans_champs_1_7(S17, S), del_dict(lecture, S, _, S0), S1 = S0.put(protocole, "1.4"),
    protocole:valider_sortie(S1, Es),
    (   Es == [] -> true ; format(user_error, "  écart : ~p~n", [Es]) ),
    assertion(Es == []).

% sans texte de figure (titre seul), et en erreur : pas de `lecture`, ligne valide
test(a5_sans_texte_de_figure_sans_lecture) :-
    donnees('a1.entree.jsonl', F), docs_du_fichier(F, Docs), lot(a1_noyau, Docs, [], Sorties-_),
    forall(member(Id, [a1_titre_seul, a1_erreur_genre]),
           (   par_id(Sorties, Id, S), assertion(\+ get_dict(lecture, S, _)),
               protocole:valider_sortie(S, Es),
               (   Es == [] -> true ; format(user_error, "  écart : ~w : ~p~n", [Id, Es]), fail ) )).

% le chemin historique écrit des lignes 1.5 valides, sans `lecture`
test(a5_historique_valide) :-
    donnees('a1.entree.jsonl', F), docs_du_fichier(F, Docs), lot(a1_historique, Docs, ['--raisonneur', 'historique-t1t2'], Sorties-_),
    forall(member(S, Sorties),
           (   protocole:valider_sortie(S, Es), get_dict(document, S, Id),
               (   Es == [] -> true ; format(user_error, "  écart : ~w : ~p~n", [Id, Es]), fail ) )).

% le manifeste compte les documents par valeur d'ancrage : 20 documents `requis` (5 textes × 4 genres non descriptifs), 5 `par_construction` (les témoins)
test(a5_manifeste_compte_les_ancrages) :-
    docs_genres(Docs), lot(genres, Docs, [], _-M),
    protocole:valider_manifeste(M, Es), assertion(Es == []),
    (   compteur_ancrage(M, Req, Par) -> true ; format(user_error, "  écart : aucun compteur par valeur d'ancrage dans le manifeste~n", []), fail ),
    assertion(Req == 20), assertion(Par == 5).

% compteur_ancrage(+Manifeste, -Requis, -ParConstruction) : un dict à clés requis et/ou par_construction, à n'importe quelle profondeur
compteur_ancrage(V, R, P) :- is_dict(V), ( get_dict(requis, V, _) ; get_dict(par_construction, V, _) ), !,
    ( get_dict(requis, V, R0) -> R = R0 ; R = 0 ), ( get_dict(par_construction, V, P0) -> P = P0 ; P = 0 ), integer(R), integer(P).
compteur_ancrage(V, R, P) :- is_dict(V), get_dict(_, V, X), compteur_ancrage(X, R, P), !.

:- end_tests(d0b_a5).
