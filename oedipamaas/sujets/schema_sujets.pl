/*  Le validateur de la sortie du canal des sujets (docs/CANAL_SUJETS.md, § 6) : le schéma est FERMÉ (tout champ hors de la forme est
    refusé), comme celui de la commande de figure (docs/INTEGRATION_NOYAU.md, § 3).

    valider_ligne(+Dict, -Erreurs) : Dict est la ligne relue (json_read_dict) ; Erreurs est vide si la ligne est conforme, sinon une
    liste de erreur(Champ, Message), Champ étant le chemin du champ (designations/2/statut ; les éléments se comptent à partir de 1).
    valider_manifeste(+Dict, -Erreurs) : de même pour le manifeste de lot.

    Ce qu'il contrôle, au-delà de la présence et du type de chaque champ :
      - les vocabulaires : canal « sujets », protocole_sujets « 1.0 », declaration (titre, titre_texte, sujet), regles (les quatre
        règles de normalisation, dans l'ordre, sans doublon), source (iconclass, wikidata, iconclass_variante) ;
      - les identifiants : « <document>/sujet/<n> », n = rang de la désignation dans la ligne, à partir de 1 ; une désignation au plus
        par sorte de déclaration (titre, titre_texte, sujet ; l'ordre n'est pas imposé) (titre_texte peut figurer sans titre : un document de genre titre
        dont le texte est la déclaration) ;
      - le statut (S2), relu comme un terme du § 5 : declare(reference(R)) (R non vide) ; designe_sous_hypothese(usage_conventionnel) ;
        designe_sous_hypothese(usage_conventionnel, designation_partielle(R)), R ∈ prefixe_de_titre, nom_seul ; ambigu(Liste, Fondement)
        (§ 7 ter, D9 : Fondement, liste triée sans doublon non vide de usage_conventionnel, designation_partielle(R), reference(R) ;
        la forme ambigu(Liste), sans fondement, d'un fichier de sujets plus ancien, est lue mais plus jamais écrite) ;
        non_resolu. Tout autre terme est refusé : en particulier il n'existe pas de statut `designe` sans hypothèse, ni de `declare`
        sans référence, ni de statut `etabli` ;
      - la cohérence statut/notations : declare et designe_* ont exactement une notation ; ambigu en a au moins deux, égales à sa
        liste, triées, sans doublon ; non_resolu n'en a aucune ; designation_partielle(nom_seul) (seule, ou comme fondement unique d'un ambigu)
        ne désigne que des personnages (11H(NOM) ou 11HH(NOM)), jamais un épisode (D12 : un ambigu dont le fondement contient nom_seul ET
        autre chose, une référence en conflit avec un nom de personnage (D4), est valide : l'épisode vient de la référence) ; une notation n'a ni espace de bord ni parenthèses déséquilibrées ;
      - la provenance (S4) : non vide pour toute désignation autre que non_resolu (qui n'a ni notation ni provenance) ; chaque entrée
        iconclass a pour id une notation de la désignation, chaque entrée wikidata un QID, chaque entrée iconclass_variante le numéro de
        ligne (chiffres, sans zéro initial) de la ressource L1v (D18) ;
      - versions : trois empreintes (chaînes non vides ; § 6 n'en fixe pas la forme : la commande écrit des sha256 hexadécimaux). */
:- module(canal_sujets_schema, [valider_ligne/2, valider_manifeste/2]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pcre)).
:- use_module(library(error)).

valider_ligne(D, Es) :-
    (   is_dict(D) -> findall(E, erreur_ligne(D, E), Es0), sort(0, @>=, Es0, Es1), reverse(Es1, Es2), dedoublonne(Es2, Es)
    ;   Es = [erreur('', "objet JSON attendu")]
    ).

dedoublonne([], []).
dedoublonne([X|T], [X|R]) :- exclude(==(X), T, T1), dedoublonne(T1, R).

err(Ch, Msg, erreur(Ch, Msg)).

% --- l'objet fermé -----------------------------------------------------------------------------------------------------------------
cles_exactes(Ch, D, Cles, E) :-
    dict_keys(D, Ks),
    (   member(K, Ks), \+ memberchk(K, Cles), format(string(M), "champ hors schéma : ~w", [K]), err(Ch, M, E)
    ;   member(K, Cles), \+ memberchk(K, Ks), format(string(M), "champ manquant : ~w", [K]), err(Ch, M, E)
    ).

dict_keys(D, Ks) :- dict_pairs(D, _, Ps), pairs_keys(Ps, Ks).

sous(Ch, K, C) :- ( Ch == '' -> C = K ; format(atom(C), "~w/~w", [Ch, K]) ).

erreur_ligne(D, E) :-
    cles_exactes('', D, [canal, protocole_sujets, document, designations, versions], E).
erreur_ligne(D, E) :-
    get_dict(canal, D, V), V \== "sujets", err(canal, "« sujets » attendu", E).
erreur_ligne(D, E) :-
    get_dict(protocole_sujets, D, V), V \== "1.0", err(protocole_sujets, "« 1.0 » attendu", E).
erreur_ligne(D, E) :-
    get_dict(document, D, V), \+ identifiant_valide(V), err(document, "chaîne non vide ou entier attendu", E).
erreur_ligne(D, E) :-
    get_dict(versions, D, V), erreur_versions(V, E).
erreur_ligne(D, E) :-
    get_dict(designations, D, L),
    (   \+ is_list(L) -> err(designations, "liste attendue", E)
    ;   get_dict(document, D, Doc),
        nth1(N, L, X), erreur_designation(Doc, N, L, X, E)
    ;   erreurs_d_ordre(L, E)
    ).

identifiant_valide(V) :- ( string(V), V \== "" ; integer(V) ), !.

erreur_versions(V, E) :-
    (   \+ is_dict(V) -> err(versions, "objet attendu", E)
    ;   cles_exactes(versions, V, [table, exclusions, regles], E)
    ;   member(K, [table, exclusions, regles]), get_dict(K, V, S), \+ ( string(S), S \== "" ), sous(versions, K, C), err(C, "empreinte (chaîne non vide) attendue", E)
    ).

hexa64(S) :- string(S), re_match("^[0-9a-f]{64}$", S).

declarations([titre, titre_texte, sujet]).

erreurs_d_ordre(L, E) :-
    findall(Dc, ( member(X, L), is_dict(X), get_dict(declaration, X, S), atom_string(Dc, S) ), Cs),
    msort(Cs, Tri), sort(Cs, Uniques),
    (   Tri \== Uniques
    ->  err(designations, "une désignation au plus par sorte de déclaration (titre, titre_texte, sujet)", E)
    ).

% --- une désignation ---------------------------------------------------------------------------------------------------------------------
erreur_designation(Doc, N, _, X, E) :-
    format(atom(Ch), "designations/~d", [N]),
    (   \+ is_dict(X) -> err(Ch, "objet attendu", E)
    ;   cles_exactes(Ch, X, [id, declaration, chaine, forme_normalisee, statut, notations, provenance, regles], E)
    ;   champs_designation(Doc, N, Ch, X, E)
    ).

champs_designation(Doc, N, Ch, X, E) :-
    (   get_dict(id, X, Id), format(string(Attendu), "~w/sujet/~d", [Doc, N]), Id \== Attendu,
        sous(Ch, id, C), format(string(M), "« ~s » attendu (document/sujet/rang)", [Attendu]), err(C, M, E)
    ;   get_dict(declaration, X, V), \+ ( string(V), atom_string(A, V), declarations(Ds), memberchk(A, Ds) ),
        sous(Ch, declaration, C), err(C, "titre, titre_texte ou sujet attendu", E)
    ;   get_dict(chaine, X, V), \+ ( string(V), V \== "" ), sous(Ch, chaine, C), err(C, "chaîne non vide attendue", E)
    ;   get_dict(forme_normalisee, X, V), \+ string(V), sous(Ch, forme_normalisee, C), err(C, "chaîne attendue", E)
    ;   get_dict(regles, X, V), \+ regles_valides(V), sous(Ch, regles, C), err(C, "règles de normalisation connues, dans l'ordre, sans doublon", E)
    ;   get_dict(notations, X, V), \+ notations_valides(V), sous(Ch, notations, C), err(C, "liste de notations (chaînes) triée sans doublon attendue", E)
    ;   get_dict(provenance, X, V), erreur_provenance(Ch, V, E)
    ;   get_dict(statut, X, S), erreur_statut(Ch, X, S, E)
    ).

regles_valides(V) :-
    is_list(V), maplist([S]>>string(S), V), maplist([S, A]>>atom_string(A, S), V, As),
    L = [casse_espaces_apostrophes, article_initial, date_ponctuation_finale, reference_finale],
    forall(member(A, As), memberchk(A, L)),
    findall(R, ( member(R, L), memberchk(R, As) ), Tri), Tri == As.

notations_valides(V) :-
    is_list(V), maplist(notation_valide, V),
    maplist([S, A]>>atom_string(A, S), V, As), msort(As, Tri), sort(As, U), Tri == U, As == U.

notation_valide(S) :-
    string(S), S \== "", split_string(S, "", " \t", [S]), re_match("^[0-9]", S),
    string_codes(S, Cs), equilibre(Cs, 0).
equilibre([], 0).
equilibre([0'(|T], N) :- !, N1 is N + 1, equilibre(T, N1).
equilibre([0')|T], N) :- !, N > 0, N1 is N - 1, equilibre(T, N1).
equilibre([_|T], N) :- equilibre(T, N).

erreur_provenance(Ch, V, E) :-
    sous(Ch, provenance, C0),
    (   \+ is_list(V) -> err(C0, "liste attendue", E)
    ;   nth1(I, V, P), format(atom(C1), "~w/~d", [C0, I]), erreur_entree_provenance(C1, P, E)
    ).

erreur_entree_provenance(Ch, P, E) :-
    (   \+ is_dict(P) -> err(Ch, "objet attendu", E)
    ;   cles_exactes(Ch, P, [source, id, langue, libelle], E)
    ;   get_dict(source, P, S), \+ memberchk(S, ["iconclass", "wikidata", "iconclass_variante"]), sous(Ch, source, C),
        err(C, "iconclass, wikidata ou iconclass_variante attendu", E)
    ;   get_dict(id, P, I), \+ ( string(I), I \== "" ), sous(Ch, id, C), err(C, "chaîne non vide attendue", E)
    ;   get_dict(langue, P, L), \+ memberchk(L, ["fr", "en"]), sous(Ch, langue, C), err(C, "fr ou en attendu (§ 6 ; une clé de personnage porte la langue de la déclaration : § 7 ter, D2)", E)
    ;   get_dict(libelle, P, L), \+ ( string(L), L \== "" ), sous(Ch, libelle, C), err(C, "chaîne non vide attendue", E)
    ;   get_dict(source, P, "wikidata"), get_dict(id, P, I), string(I), \+ re_match("^Q[0-9]+$", I), sous(Ch, id, C), err(C, "QID attendu", E)
    ;   get_dict(source, P, "iconclass_variante"), get_dict(id, P, I), string(I), \+ re_match("^[1-9][0-9]*$", I), sous(Ch, id, C),
        err(C, "numéro de ligne de L1v attendu", E)
    ).

% --- le statut (S2) ------------------------------------------------------------------------------------------------------------------------
erreur_statut(Ch, X, S, E) :-
    sous(Ch, statut, C),
    (   \+ string(S) -> err(C, "chaîne attendue (terme du § 5)", E)
    ;   catch(term_string(T, S, [syntax_errors(error)]), _, fail)
    ->  (   statut_valide(T, Regle, NotationsStatut)
        ->  (   coherence_statut(C, X, Regle, NotationsStatut, E)
            ;   T = ambigu(_, [designation_partielle(nom_seul)]), get_dict(notations, X, Ns), is_list(Ns),       % D12 : seulement un fondement réduit à nom_seul
                member(N, Ns), \+ personnage(N),
                err(C, "un fondement nom_seul ne désigne que des personnages (11H(NOM), 11HH(NOM)), jamais un épisode", E)
            )
        ;   err(C, "statut hors du § 5 (declare(reference(R)), designe_sous_hypothese(usage_conventionnel[, designation_partielle(R)]), ambigu(L, Fondement), non_resolu)", E)
        )
    ;   err(C, "terme illisible", E)
    ).

statut_valide(declare(reference(R)), declare, []) :- atomic(R), R \== '', R \== "".
statut_valide(designe_sous_hypothese(usage_conventionnel), usage, []).
statut_valide(designe_sous_hypothese(usage_conventionnel, designation_partielle(R)), partielle(R), []) :- memberchk(R, [prefixe_de_titre, nom_seul]).
statut_valide(ambigu(L), ambigu, L) :- is_list(L), maplist(atomic, L).             % forme sans fondement : lue, plus écrite
statut_valide(ambigu(L, F), ambigu, L) :- is_list(L), maplist(atomic, L), fondement_valide(F).
statut_valide(non_resolu, non_resolu, []).

fondement_valide(F) :-
    is_list(F), F \== [], sort(F, F), maplist(element_de_fondement, F).
element_de_fondement(usage_conventionnel).
element_de_fondement(designation_partielle(R)) :- memberchk(R, [prefixe_de_titre, nom_seul]).
element_de_fondement(reference(R)) :- atomic(R), R \== '', R \== "".

coherence_statut(C, X, Regle, NotStatut, E) :-
    get_dict(notations, X, Ns), get_dict(provenance, X, Prov), is_list(Ns), is_list(Prov),
    length(Ns, NN), length(Prov, NP),
    (   Regle == non_resolu
    ->  ( NN =\= 0 ; NP =\= 0 ), err(C, "non_resolu n'a ni notation ni provenance", E)
    ;   NP =:= 0, err(C, "provenance non vide exigée (S4) : une désignation sans source n'existe pas", E)
    ;   Regle == ambigu, \+ ( NN >= 2, liste_egale(NotStatut, Ns) ),
        err(C, "ambigu(Liste[, Fondement]) : au moins deux notations, toutes gardées, égales à `notations`", E)
    ;   Regle \== ambigu, NN =\= 1, err(C, "une seule notation exigée hors ambigu", E)
    ;   Regle = partielle(nom_seul), member(N, Ns), \+ personnage(N),
        err(C, "nom_seul ne désigne qu'un personnage (11H(NOM), 11HH(NOM)), jamais un épisode", E)
    ;   member(P, Prov), is_dict(P), get_dict(source, P, "iconclass"), get_dict(id, P, I), \+ memberchk(I, Ns),
        err(C, "l'id d'une provenance iconclass est une notation de la désignation", E)
    ).

liste_egale(L, Ns) :- maplist([A, S]>>( atom_string(A, S0), S = S0 ), L, Ss), Ss == Ns.

personnage(N) :- string(N), re_match("^11HH?\\([^()]+\\)$", N), \+ sub_string(N, _, _, _, "(...)").

% --- le manifeste -------------------------------------------------------------------------------------------------------------------------
valider_manifeste(D, Es) :-
    (   is_dict(D) -> findall(E, erreur_manifeste(D, E), Es) ; Es = [erreur('', "objet JSON attendu")] ).

erreur_manifeste(D, E) :- cles_exactes('', D, [canal, protocole_sujets, entree, sortie, documents, documents_sans_declaration, declarations, documents_texte_ignore_sans_genre, statuts, versions, table], E).
erreur_manifeste(D, E) :- get_dict(canal, D, V), V \== "sujets", err(canal, "« sujets » attendu", E).
erreur_manifeste(D, E) :- get_dict(protocole_sujets, D, V), V \== "1.0", err(protocole_sujets, "« 1.0 » attendu", E).
erreur_manifeste(D, E) :-
    member(K, [documents, documents_sans_declaration, declarations, documents_texte_ignore_sans_genre]), get_dict(K, D, V), \+ ( integer(V), V >= 0 ), err(K, "entier >= 0 attendu", E).
erreur_manifeste(D, E) :-
    get_dict(statuts, D, S),
    (   \+ is_dict(S) -> err(statuts, "objet attendu", E)
    ;   cles_exactes(statuts, S, [declare, usage_conventionnel, partielle_prefixe_de_titre, partielle_nom_seul, ambigu, non_resolu], E)
    ;   dict_pairs(S, _, Ps), member(K-V, Ps), \+ ( integer(V), V >= 0 ), sous(statuts, K, C), err(C, "entier >= 0 attendu", E)
    ;   get_dict(declarations, D, ND), dict_pairs(S, _, Ps2), pairs_values(Ps2, Vs), sum_list(Vs, Somme), Somme =\= ND,
        err(statuts, "la somme des statuts est égale au nombre de déclarations", E)
    ).
erreur_manifeste(D, E) :- get_dict(versions, D, V), erreur_versions(V, E).
erreur_manifeste(D, E) :-
    member(K, [entree, sortie]), get_dict(K, D, F),
    (   \+ is_dict(F) -> err(K, "objet attendu", E)
    ;   cles_exactes(K, F, [fichier, sha256], E)
    ;   get_dict(sha256, F, H), \+ hexa64(H), sous(K, sha256, C), err(C, "sha256 attendu", E)
    ).
erreur_manifeste(D, E) :-
    get_dict(table, D, T),
    (   \+ is_dict(T) -> err(table, "objet attendu", E)
    ;   cles_exactes(table, T, [libelles_l1, libelles_l2], E)
    ).
