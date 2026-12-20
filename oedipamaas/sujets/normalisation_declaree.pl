/*  La normalisation déclarée (docs/CANAL_SUJETS.md, § 4). Appliquée à la déclaration et aux libellés de la table, dans cet ordre.
    Chaque règle a un exemple et un contre-exemple ; les mêmes sont des tests (tests/plunit/test_sujets_impl.pl).

    normaliser(+Chaine, -Norm) : Norm = norm(Forme, FormeCasse, Regles, Refs)
      Forme       la forme normalisée (minuscules) ;
      FormeCasse  la même, casse d'origine conservée (la règle de complément `prefixe_de_titre` lit la majuscule d'un nom propre) ;
      Regles      les règles qui ont changé quelque chose, dans l'ordre : casse_espaces_apostrophes, article_initial,
                  date_ponctuation_finale, reference_finale ;
      Refs        les références citées (liste de ref(Cle, Chap, Versets, Canon), références.pl) : celles de la parenthèse finale
                  retirée (règle 4), ou la déclaration entière quand elle est elle-même une référence (« Genèse 22 », champ sujet).
                  Gardées à part : le statut declare(reference(R)) en dépend (§ 5).
      Texte_ref   voir normaliser/3 pour le texte de la référence telle que citée.

    Règle 1 (casse, espaces, apostrophes). Minuscules ; les suites d'espaces (insécables comprises) deviennent une espace ; les
      apostrophes U+2019 et U+02BC deviennent U+0027.
        « Le  Sacrifice d’Isaac »  ->  « le sacrifice d'isaac »
        contre-exemple : l'accent n'est pas touché (« Moïse » -> « moïse », jamais « moise »), et U+0060 (accent grave) reste.
    Règle 2 (article initial facultatif) : « le », « la », « les », « l' », « the », un seul, au début, devant un autre mot.
        « Le Sacrifice d'Isaac » -> « sacrifice d'isaac » ; « L'Annonciation » -> « annonciation » ; « The Flood » -> « flood »
        contre-exemples : « Lazare » (le « la » n'est pas un mot), « Theodore », « Les » seul (rien ne reste : on le garde) ;
        un seul article : « Le La Fontaine » -> « la fontaine ».
    Règle 3 (date finale et ponctuation finale) : « , vers 1603 », « , c. 1603 », « , ca. 1603 », « , circa 1603 », « , 1603 »,
        « (1603) », « (vers 1603) » en fin de chaîne ; puis la ponctuation finale (. , ; : ! ? …).
        « Judith, vers 1603. » -> « judith » ; « Judith (1603) » -> « judith »
        contre-exemples : « Judith, 1603 av. J.-C. » (la date n'est pas finale), « Louis XIV (14) » (deux chiffres : pas une date),
        « Les 1001 nuits » (pas de virgule ni de parenthèse), « Judith (Gn 22) » (une référence, pas une date : règle 4).
    Règle 4 (parenthèse de référence finale) : « (Gn 22) » et toute parenthèse finale dont chaque partie (séparées par « ; ») se lit
        comme une référence connue : elle est retirée, la référence est gardée à part.
        « Le Sacrifice d'Isaac (Gn 22) » -> forme « sacrifice d'isaac », Refs = [genesis 22]
        contre-exemples : « Judith (Holopherne) » (pas une référence : la parenthèse reste) ; « Saul (1 Samuel 9 et 10) » (« et » :
        pas une référence lue, la parenthèse reste) ; « Gn 22 » sans parenthèse (la déclaration entière est la référence : gardée, non retirée).

    Ne sont PAS normalisés : le complément d'agent (« par Abraham »), le génitif saxon, les sous-chaînes, les accents, les pluriels.
    Aucune règle ne cherche une sous-chaîne libre. */
:- module(canal_sujets_normalisation,
          [ normaliser/2, regles_de_normalisation/1, est_article_initial/1, plier_accents/2, sans_prefixe_de_saint/2 ]).
:- encoding(utf8).
:- use_module(library(pcre)).
:- use_module(library(lists)).
:- use_module(library(unicode)).
:- use_module(references).

regles_de_normalisation([casse_espaces_apostrophes, article_initial, date_ponctuation_finale, reference_finale]).

normaliser(Chaine, norm(Forme, FormeCasse, Regles, Refs)) :-
    text_to_string(Chaine, S0),
    regle1(S0, S1, R1),
    regle2(S1, S2, R2),
    regle3(S2, S3, R3),
    regle4(S3, S4, Refs, R4),
    FormeCasse = S4,
    string_lower(S4, Forme),
    findall(R, member(R-true, [casse_espaces_apostrophes-R1, article_initial-R2,
                               date_ponctuation_finale-R3, reference_finale-R4]), Regles).

% --- règle 1 : casse, espaces, apostrophes (la mise en minuscules est la dernière opération : voir normaliser/2) -----------------
regle1(S0, S, Applique) :-
    re_replace("[\u2019\u02BC]"/g, "'", S0, A1),
    re_replace("[\u00A0\u202F\u2009\u2007]"/g, " ", A1, A2),
    normalize_space(string(S), A2),
    string_lower(S0, L0),
    (   ( S \== S0 ; L0 \== S0 ) -> Applique = true ; Applique = false ).

% --- règle 2 : article initial -----------------------------------------------------------------------------------------------
regle2(S0, S, Applique) :-
    (   re_matchsub("^(?:(?:le|la|les|the)\\s+|l')(?=\\S)"/i, S0, D, []),
        string_length(D.0, N), sub_string(S0, N, _, 0, S)
    ->  Applique = true
    ;   S = S0, Applique = false
    ).

est_article_initial(S) :- member(S, ["le", "la", "les", "l'", "the"]).

% --- règle 3 : date finale, ponctuation finale -------------------------------------------------------------------------------
regle3(S0, S, Applique) :-
    retire_ponctuation(S0, S1),
    retire_date(S1, S2),
    retire_ponctuation(S2, S),
    (   S \== S0 -> Applique = true ; Applique = false ).

retire_ponctuation(S0, S) :-
    re_replace("[\\s.,;:!?\u2026]+$", "", S0, S1), S = S1.

retire_date(S0, S) :-
    Date = "\\d{3,4}",
    Marque = "(?:vers|c\\.|ca\\.?|circa)",
    format(string(Re), "(?:\\s*\\(\\s*(?:~s\\s*)?~s\\s*\\)|\\s*,\\s*(?:~s\\s*)?~s)$", [Marque, Date, Marque, Date]),
    (   re_matchsub(Re/i, S0, D, []), string_length(D.0, N), string_length(S0, L), K is L - N, sub_string(S0, 0, K, _, S1)
    ->  S = S1
    ;   S = S0
    ).

% --- règle 4 : parenthèse de référence finale ----------------------------------------------------------------------------------
regle4(S0, S, Refs, Applique) :-
    (   sub_string(S0, _, 1, 0, ")"),
        re_matchsub("\\s*\\((?<c>[^()]*)\\)$", S0, D, []),
        references_de_parenthese(D.c, Refs0),
        string_length(D.0, N), string_length(S0, L), K is L - N, sub_string(S0, 0, K, _, S1)
    ->  retire_ponctuation(S1, S), Refs = Refs0, Applique = true
    ;   analyser_reference(S0, R)
    ->  S = S0, Refs = [R], Applique = false
    ;   S = S0, Refs = [], Applique = false
    ).

% --- le repli des accents et le préfixe de saint (docs/CANAL_SUJETS.md, § 7 ter, D2) ------------------------------------------------
% Ce ne sont PAS des règles de la normalisation du § 4 : ils ne servent qu'à la comparaison d'une déclaration avec les clés des
% personnages de la table (designation.pl, étape « personnage »), jamais à l'index des libellés ni à la forme normalisée écrite.

%   plier_accents(+Texte, -Plie) : minuscules, accents ôtés (décomposition canonique, marques combinantes retirées).
%     « Jérôme » -> « jerome » ; « JEROME » -> « jerome » ; contre-exemple : « œ » et « ß » restent (ce ne sont pas des accents).
plier_accents(T, Plie) :-
    text_to_string(T, S0), string_lower(S0, S1),
    unicode_nfd(S1, D0), text_to_string(D0, D),
    re_replace("\\p{M}+"/g, "", D, Plie0), text_to_string(Plie0, Plie).

%   sans_prefixe_de_saint(+Plie, -Reste) : retire un préfixe initial saint, sainte, st, st., ste (suivi d'une espace et d'un autre mot) ;
%     échoue s'il n'y en a pas. « saint jerome » -> « jerome » ; « st. jerome » -> « jerome » ; échec : « saintongeais », « st » seul,
%     « sainte-beuve » (pas d'espace après le préfixe).
sans_prefixe_de_saint(Plie, Reste) :-
    re_matchsub("^(?:saint|sainte|st|ste)\\.?\\s+(?=\\S)"/i, Plie, D, []),
    string_length(D.0, N), sub_string(Plie, N, _, 0, Reste).
