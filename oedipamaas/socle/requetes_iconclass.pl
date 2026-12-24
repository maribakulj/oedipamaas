/*  La compilation des libellés d'Iconclass en requêtes du noyau (docs/PLAN_V1.md, C3 ; docs/NOYAU.md, § 3).

    compiler(+N, +Langue, -Compilation)
        Compilation = compilation(N, Langue, Type, Suff, Nec, Statut, Raisons, Famille)
          Suff, Nec   requete(N, Formule) | aucune   la condition suffisante, la condition nécessaire
          Statut      compilee | partielle | non_prise_en_charge | invalide
          Raisons     ce qui rend la compilation partielle, ou pourquoi elle n'est pas prise en charge ; et les notes
                      (lemme_corrige/3, renforcee/1), qui ne la rendent pas partielle
          Famille     la famille de constructions (le type du libellé et la forme de la requête), unité de la mesure de
                      la suffisance (C3.3) : une famille se justifie par jugement, pas une définition

    Comment, par type de libellé (libelles_iconclass:type_de_libelle/4) :
      scene      le graphe que le lecteur des textes tire du libellé devient une requête : une variable par entité et
                 par événement, ses types, noms, propriétés, rôles et relations (un graphe conceptuel est une requête :
                 Sowa) ; les noms de la personne dont la scène fait partie y sont ajoutés (héritage)
      classe     les segments de l'énumération après « : » (definitions.pl, segments_complets/3) sont les alternatives
                 d'un « ou » ; chacune est le graphe du lecteur restreint à ses mots
      gabarit    une notation à nom construite sur un gabarit (25G3(PEAR-TREE) : « trees ») : le nom est la tête, le
                 libellé du gabarit son genre ; en français, les mots de WOLF des sens anglais du nom
      individu, recit   les noms (definitions.pl) ; les aspects (« ~ » et gabarits) en conjonction
      genre      genre(T), une alternative par tête
      attribut, concept, rubrique, « (...) », « (+…) »   non pris en charge à ce jalon (C8, C9)

    Les corrections conservatrices C1 à C9 (chantier A ; fidelite.pl et docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md) ne font
    que RETIRER des conclusions : une compilation qui serait compilee devient partielle (non_prise_en_charge pour C7) quand une
    perte sémantique est démontrée par un critère écrit, avec une raison nommée : coordination_non_resolue(Termes) (C1),
    non_couvert(Mot) (C2 : tout mot alphabétique hors classes fermées, quelle que soit son étiquette),
    sujet_du_genre_non_representable (C3), difference_non_lue (C4), contexte_coupe (C5), exclusion_non_representee et
    residuel_non_represente (C6), reference_textuelle (C7). C8 (collision_de_soeurs(N2)) et C9 (divergence_des_langues) portent sur
    plusieurs compilations : fidelite:corriger_voisinage/2,3 (outils/requetes/compiler_tout.pl), ou compiler_avec_voisins/3. Les
    raisons nouvelles ne s'ajoutent qu'à une compilation qui serait compilee : toute autre compilation est inchangée.
    C14 (defaut_de_ressource(Id), docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md, § 8) vient après C8 et C9, ligne par ligne, sur le
    registre des défauts de la base (fidelite:corriger_defauts/2) : compiler_tout.pl l'applique sur l'ensemble, compiler_avec_voisins/3
    sur les compilations qu'elle calcule, d'après le registre de la base (fidelite:charger_registre_de_la_base/1) ou son absence déclarée. compiler/3, seul, n'applique ni C8, ni C9, ni C14.
    Lot 2 (C15 à C19 : negation_de_modificateur(Mot), genitif_lu_comme_identite(X, Y), absolue_lue_comme_apposition(X, Y), repere_temporel_perdu(Mot),
    adversaire_mal_rattache(X, Y) ; docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md, § 10) : fidelite:corriger_lot2/2, après C14, au même endroit que C14 (compiler_tout.pl,
    compiler_avec_voisins/3) ; compiler/3, seul, ne les applique pas.
    Lot 3 (C20, C21 : relation_generalisee(Prep, lieu), relation_generalisee(Prep, instrument) ; docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md, § 11) : fidelite:corriger_lot3/2,
    après le lot 2, au même endroit ; et remplace/2 ne tient plus pour couverte une préposition de lieu_case/1 ou d'instrument_case/1.
    F-28 R3 : après ces étapes d'ensemble (la dernière comprise), les raisons finales de chaque ligne repassent par renforcement:controler_compilations/1
    (une note renforcee(R) hors registre est une erreur, jamais un repli), dans compiler_avec_voisins/3 comme dans compiler_tout.pl, avant toute écriture.

    Corrections après la revue ciblée (R1 à R5, C10 à C13 ; docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md, § 6), qui ne font de même que
    retirer : R1 (titre cité en tête), R2 (mot à trait d'union), C12 (mots restrictifs à couvrir) précisent C2 ; R3 (ellipse), R4
    (l'autre langue) précisent C1 ; C13 précise C5 (contexte_coupe) ; C10 (possessif_non_lie(Mot)) et C11
    (groupe_lu_comme_union) sont des raisons nouvelles (fidelite.pl).

    R5 -- aucun repli silencieux. compiler/3 EXIGE la morphologie : si elle n'est pas chargée et indexée (oedipamaas:charger_base/1 ;
    morphologie:indexer/0), il lève l'exception
        error(existence_error(ressource, morphologie), context(compiler/3, Message))
    avant toute lecture. compiler_avec_voisins/3 a la même garde et compile toujours la notation demandée (§ 6.3 : jamais d'échec
    silencieux). Les catch(morphologie:..., _, fail) de definitions.pl et de sujets.pl ne sont PAS retirés (§ 6.3, point R5 : escaladé,
    deux fichiers de test dépendent de l'échec silencieux). Un détecteur qui échoue ou lève une exception rend la compilation partielle (detecteur_en_echec(Nom),
    detecteur_en_erreur(Nom, Exception)) ; l'absence du libellé de l'autre langue (« absente ») se distingue d'une erreur.

    Une requête est partielle si son graphe n'est pas connexe (deux entités du libellé sans lien lu : « market
    cross » lu comme deux choses) ou si un mot plein du libellé n'y a pas d'atome. Elle ne peut alors pas établir.

    L'analyse du libellé est corrigée avant d'être lue (analyse_corrigee.pl : un gérondif que l'analyseur étiquette nom,
    « hermit reading » ; un lemme de verbe qui n'est pas un lemme verbal, « spinn »). Chaque correction est tracée dans les
    raisons : gerondif_reecrit(Forme, Lemme) rend la compilation partielle (une réécriture n'est pas une lecture littérale) ;
    lemme_corrige(Forme, Avant, Apres) est une NOTE (analyse_corrigee:note/1) : elle ne rend pas la compilation partielle, une
    compilation « compilee » peut donc porter des notes. Quand la règle s'abstient (le nom pourrait être le patient du
    gérondif, ou la réécriture perdrait une condition : analyse_corrigee/4), l'analyse d'origine est lue et la trace
    gerondif_non_reecrit(patient_possible | perte(Liste)) est aussi une note.

    Lot 1 de récupération constructive (SPEC_LOT1.md ; fidelite.pl, en-tête) : une garde est LEVÉE sur un sous-ensemble fermé, Q_s et Q_n
    inchangées (L11s ; F1-a n'est pas retenue). La garde evenement_sans_participant(V) n'est pas émise pour un libellé qui est un seul verbe (gérondif en, infinitif fr), si aucune autre
    notation de la langue n'a la même suffisante (B4, décidée sur l'ensemble par fidelite:corriger_voisinage/2,3 : compiler/3 seul ne la lève JAMAIS ;
    compiler_sans_garde_l11s/3 (interne) recompile la ligne sans elle, par compiler_brute/4 (Levees = [l11s]), puis necessaire_separee:affiner_compilation/2 et le contrôle R3). La ligne repasse par tous les détecteurs ; si elle devient compilee, elle porte la
    note recuperee(l11_verbe_seul) (analyse_corrigee:note/1) ; sinon la note est retirée (retirer_recuperations/3).

    La condition nécessaire (Nec) est compilée à part, après tout le reste (F-5 (a), necessaire_separee.pl ; docs/INTEGRATION_NOYAU.md, § 8) :
    compiler/3 appelle compiler_brute/3 (= compiler_brute/4 sans garde levée ; la compilation décrite ci-dessus, avec Nec = les seuls types, noms et genres de la
    suffisante), puis necessaire_separee:affiner_compilation/2, qui remplace par ⊤ les atomes que le libellé ne donne que sous un marqueur
    facultatif (« sometimes », « usually »…) ou comme un des termes d'une alternative (« (or X) », « A or B »). Elle ne change ni la
    suffisante, ni le statut, ni les raisons propres, ni le type, ni la famille : elle affaiblit Nec et ajoute à la fin des raisons des
    notes limite_necessaire(R) (analyse_corrigee:note/1) quand la portée d'un marqueur est incertaine.
    Une note de compilation (renforcement:note_de_compilation/1) est une note d'analyse (analyse_corrigee:note/1, liste fermée,
    inchangée) ou une note de renforcement renforcee(Regle) (F-28, Q1 ; renforcement.pl ; docs/RENFORCEMENT_SUFFISANTE.md, R1) : elle
    ne rend pas la compilation partielle. Aucune partie de ce module n'émet renforcee/1 (le registre des règles est vide) ; si une
    raison finale en porte une dont la règle n'est pas au registre, compiler/3 lève error(renforcement(regle_hors_registre(R)), _)
    (R3), il ne la rend ni compilee ni partielle en silence. Au codage une compilation renforcée est au plus etablissable (R4).
*/
:- module(requetes_iconclass, [ compiler/3, compiler_avec_voisins/3, controler_morphologie/0, lecture_corrigee/3,
                                lectures_de_la_compilation/4 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(yall)).
:- use_module(requetes).
:- use_module(analyse_corrigee, []).
:- use_module(renforcement, []).
:- use_module(definitions, []).
:- use_module(libelles_iconclass, []).
:- use_module(interpretation, []).
:- use_module(raisonnement, []).
:- use_module(arbre).
:- use_module(fidelite, []).
:- use_module(necessaire_separee, []).
:- use_module(empreinte_code, []).
:- use_module(lectures_grammaire, []).
:- use_module(lectures_iconclass, []).
:- use_module(lectures_compilation, []).

compiler(N, L, Compilation) :-
    compiler_brute(N, L, C0),
    necessaire_separee:affiner_compilation(C0, Compilation),        % F-5 (a) : seule Nec change, et des notes limite_necessaire(_)
    Compilation = compilation(_, _, _, _, _, _, Raisons, _),
    renforcement:controler_raisons(Raisons).                % R3 : une note renforcee(R) hors registre est une erreur, jamais un repli

% compiler_sans_garde_l11s(+N, +L, -Compilation) : INTERNE (non exporté ; appelé par fidelite:lever_verbes_seuls/3, qui décide B4 sur l'ensemble et ne
% l'appelle que pour une ligne qui vérifie B1 à B3 et n'a aucune collision). compiler/3 SANS la garde evenement_sans_participant(V) (L11s, lot 1),
% levée seulement si la suffisante est exactement evenement(v(V), Lemme) pour le verbe seul de la lecture (B3, fidelite:verbe_seul/3). Sans B4
% vérifié, ne jamais l'appeler : il lève la garde sans collision. R3 (renforcement:controler_raisons/1) vaut aussi pour ce chemin.
compiler_sans_garde_l11s(N, L, Compilation) :-
    compiler_brute(N, L, [l11s], C0),
    necessaire_separee:affiner_compilation(C0, Compilation),
    Compilation = compilation(_, _, _, _, _, _, Raisons, _),
    renforcement:controler_raisons(Raisons).

% une récupération du lot 1 n'est tracée (note recuperee(_)) que sur une ligne qui devient compilee : toute autre garde les reste, sans trace
retirer_recuperations(compilee, Rs, Rs) :- !.
retirer_recuperations(_, Rs0, Rs) :- fidelite:sans_recuperation(Rs0, Rs).

% compiler_brute(+N, +L, -Compilation) : la compilation sans la séparation de Nec (F-5 (a)), sans garde levée
compiler_brute(N, L, C) :- compiler_brute(N, L, [], C).

% compiler_brute(+N, +L, +Levees, -Compilation) : Levees = [] ou [l11s] (lot 1) ; les notes recuperee(_) d'une ligne qui n'est pas compilee sont retirées
compiler_brute(N, L, Levees, compilation(N, L, Type, Suff, Nec, Statut, Raisons, Famille)) :-
    compiler_brute_(N, L, Levees, compilation(N, L, Type, Suff, Nec, Statut, Raisons0, Famille)),
    retirer_recuperations(Statut, Raisons0, Raisons).

compiler_brute_(N, L, Levees, compilation(N, L, Type, Suff, Nec, Statut, Raisons, Famille)) :-
    controler_morphologie,                                  % R5 : pas de lecture sans morphologie
    ( definitions:type_libelle(N, Type0) -> true ; Type0 = inconnu ),
    b_setval(definitions_langue, L),
    b_setval(gardes_levees, Levees),                        % lot 1 : [] ou [l11s] (compiler_sans_garde_l11s/3)
    (   pas_pris_en_charge(N, Type0, R)
    ->  Type = Type0, Suff = aucune, Nec = aucune, Statut = non_prise_en_charge, Raisons = [R], Famille = Type0-aucune
    ;   catch(compiler_(N, L, Type0, Type, F, Fn, Rs00), E, ( Rs00 = [exception(E)], F = aucune, Type = Type0 ))
    ->  partition(est_nouvelle, Rs00, Nv00, Rs0),            % les raisons des corrections conservatrices
        ( selectchk(nouvelle(corrections_dues), Nv00, Nv0) -> Dues = oui ; Nv0 = Nv00, Dues = non ),
        (   F == aucune -> Suff = aucune, Nec = aucune, Statut = invalide, Raisons = Rs0, Famille = Type-aucune
        ;   S0 = requete(N, F),
            requetes:bien_formee(S0, Es),
            ( Fn == aucune -> N0 = aucune, Esn = [] ; N0 = requete(N, Fn), requetes:bien_formee(N0, Esn) ),   % étape 1 : une nécessaire projetée vide
            append([Es, Esn], Ef),
            Famille0 = Type,
            decision_de_statut(Ef, Rs0, Decision),
            (   Decision == invalide -> Statut = invalide, append(Rs0, [mal_formee(Ef)], Raisons), Suff = S0, Nec = N0
            ;   Decision == non_prise_en_charge -> Statut = non_prise_en_charge, Raisons = Rs0, Suff = S0, Nec = N0
            ;   Decision == corriger                                         % compilee jusqu'ici : les corrections conservatrices
            ->  corrections_conservatrices(N, L, Type, F, Nv0, Nv),
                statut_apres_corrections(Nv, Rs0, Statut, Raisons),
                (   Statut == non_prise_en_charge -> Suff = aucune, Nec = aucune        % C7 : jamais une requête
                ;   Suff = S0, Nec = N0
                )
            ;   Dues == oui                                                  % étape 1 : partielle par les lectures seulement
            ->  corrections_conservatrices(N, L, Type, F, Nv0, Nv),
                statut_apres_corrections(Nv, Rs0, Statut0, Raisons),
                (   Statut0 == non_prise_en_charge -> Statut = Statut0, Suff = aucune, Nec = aucune
                ;   Statut = partielle, Suff = S0, Nec = N0
                )
            ;   Statut = partielle, Raisons = Rs0, Suff = S0, Nec = N0
            ),
            (   Suff == aucune -> Famille = Famille0-aucune ; famille(Type, F, Famille) )
        )
    ;   Type = Type0, Suff = aucune, Nec = aucune, Statut = invalide, Raisons = [echec], Famille = Type0-aucune
    ).

% decision_de_statut(+Mal_formees, +Raisons, -Decision) : la décision de statut de compiler/3 avant les corrections conservatrices, sur les
% raisons (sans les « nouvelle(_) ») d'une requête qui existe. Prédicat pur (sans base), point d'injection des tests de branchement.
%   invalide            la requête est mal formée (Mal_formees \== [])
%   non_prise_en_charge une raison construction_negative(_) ou construction_modale(_)
%   corriger            toutes les raisons sont des notes de compilation (renforcement:note_de_compilation/1, F-28 R1 : lemme_corrige/3,
%                       renforcee/1…) : « compilee » jusqu'ici, les corrections conservatrices (C6, C7, C10, C11) restent à passer
%   partielle           sinon : une raison n'est pas une note
decision_de_statut(Ef, Rs0, Decision) :-
    (   Ef \== [] -> Decision = invalide
    ;   member(R, Rs0), memberchk(R, [construction_negative(_), construction_modale(_)]) -> Decision = non_prise_en_charge
    ;   exclude(renforcement:note_de_compilation, Rs0, []) -> Decision = corriger
    ;   Decision = partielle
    ).

% statut_apres_corrections(+Nouvelles, +Raisons, -Statut, -RaisonsFinales) : le statut d'une compilation « compilee » jusqu'ici, après les
% corrections conservatrices (Nouvelles : les nouvelle(_) de compiler_/7 et des détecteurs). Pur. Les notes de Raisons sont gardées
% (R6) : C7 (nouvelle(reference_textuelle)) rend non_prise_en_charge avec [reference_textuelle] seul, sans les notes.
statut_apres_corrections(Nv, Rs0, Statut, Raisons) :-
    (   memberchk(nouvelle(reference_textuelle), Nv) -> Statut = non_prise_en_charge, Raisons = [reference_textuelle]
    ;   Nv == [] -> Statut = compilee, Raisons = Rs0
    ;   Statut = partielle,
        findall(Rn, member(nouvelle(Rn), Nv), Rns0), sort(Rns0, Rns), append(Rs0, Rns, Raisons)
    ).

% R5 : la morphologie (lemmes de WordNet, morphologie.pl) est exigée. Chargée par oedipamaas:charger_base/1 ; sans elle (module
% absent, ou index vide) les lectures de libelles_iconclass.pl et de definitions.pl ne verraient aucune forme fléchie : on lève
% l'exception documentée au lieu de compiler de travers.
controler_morphologie :- libelles_iconclass:morphologie_exigee.        % une seule définition de la garde (§ 6.1, § 6.3)

% les raisons des corrections conservatrices C6, C7, C10 et C11 (celles de C1 à C5 viennent de compiler_/7), pour une compilation qui
% serait compilee : un détecteur qui échoue ou lève une exception ne se tait pas, il rend la compilation partielle
corrections_conservatrices(N, L, Type, F, Nv0, Nv) :-
    detecter(c6, fidelite:marques_non_representees(N, L, Rs6), Rs6, Nv6),
    detecter(c7, ( fidelite:reference_textuelle(N, L) -> Rs7 = [reference_textuelle] ; Rs7 = [] ), Rs7, Nv7),
    detecter(c10, ( fidelite:possessifs_non_lies(N, L, F, Ws10), findall(possessif_non_lie(W), member(W, Ws10), Rs10) ), Rs10, Nv10),
    detecter(c11, ( fidelite:groupe_lu_comme_union(N, L, Type, F) -> Rs11 = [groupe_lu_comme_union] ; Rs11 = [] ), Rs11, Nv11),
    findall(nouvelle(R), member(R, Nv7), Nv7n), findall(nouvelle(R), member(R, Nv6), Nv6n),
    findall(nouvelle(R), member(R, Nv10), Nv10n), findall(nouvelle(R), member(R, Nv11), Nv11n),
    append([Nv0, Nv6n, Nv7n, Nv10n, Nv11n], Nv).

% detecter(+Nom, :But, ?Raisons, -Liste) : Liste = Raisons si But réussit ; une exception donne detecteur_en_erreur(Nom, E)
detecter(Nom, But, Rs, Liste) :-
    (   catch(( call(But), Liste = Rs ), E, Liste = [detecteur_en_erreur(Nom, E)]) -> true
    ;   Liste = [detecteur_en_echec(Nom)]
    ).
est_nouvelle(nouvelle(_)).

pas_pris_en_charge(N, _, cle) :- sub_atom(N, _, _, _, '(+'), !.
pas_pris_en_charge(N, _, gabarit_a_remplir) :- sub_atom(N, _, _, _, '(...)'), !.
pas_pris_en_charge(_, T, type(T)) :- memberchk(T, [rubrique, attribut, concept, inconnu]), !.
% une section à lettres doublées (31AA : figure féminine ; 25FF : fabuleux ; 48CC, 25HH…) : le trait que la lettre
% doublée déclenche n'est pas dans le libellé de la notation ; sans lui la requête est trop faible (C8)
pas_pris_en_charge(N, _, lettres_doublees) :- lettres_doublees(N), !.

% --- Par type ---------------------------------------------------------------------------------------------------------

compiler_(N, L, T0, gabarit, F, Fn, Rs) :-                      % une notation à nom sur un gabarit de choses
    \+ memberchk(T0, [individu, recit]), \+ libelles_iconclass:gabarit_de_personnes(N), nom_de_gabarit(N, Nom, G), !,
    tetes_du_nom(N, L, Nom, Ts), Ts \== [],
    findall(type(v(x), T), member(T, Ts), As), ou_ou_un(As, Fnom),
    % le genre que donne le libellé du gabarit (« bottles » pour PELICAN, « trees » pour PEAR-TREE) : sur la même
    % variable ; impliqué quand le nom n'a qu'un sens, il écarte les autres sens quand il en a plusieurs. Quand aucun
    % sens du nom n'atteint aucune tête du genre dans les connaissances, la conjonction est insatisfaisable par
    % construction : le genre n'est pas exigé, et la requête le dit (partielle ; contre-expertise de la PR #16, D6)
    (   genre_du_gabarit(G, L, Gs), Gs \== []
    ->  (   genre_compatible(L, Ts, Gs)
        ->  findall(type(v(x), Tg), member(Tg, Gs), Ags), ou_ou_un(Ags, Fg), F = et([Fnom, Fg]), Rg = []
        ;   F = Fnom, Rg = [genre_du_gabarit_incompatible(G)]
        )
    ;   F = Fnom, Rg = []
    ),
    Fn = Fnom,
    ( L == fr, formes_anglaises(Nom, Ts) -> Rs0 = [nom_sans_traduction(Nom)] ; Rs0 = [] ),
    % C4 : la branche ne lit que le nom et le gabarit ; le libellé propre d'une subdivision (du texte après la parenthèse du nom,
    % 95A(CADMUS)21) n'est pas lu : la différence de la notation est perdue (P14)
    ( subdivision_apres_nom(N) -> Rd = [nouvelle(difference_non_lue)] ; Rd = [] ),
    append([Rs0, Rg, Rd], Rs).
% une subdivision de personne dont la première partie n'est que la glose de la personne (« the schoolmaster, martyr
% and bishop, Cassian of Imola ») : la glose identifie la personne, elle ne dit pas ce que l'image montre ; la personne
% est donnée par ses noms, et les aspects restent (contre-expertise de la PR #16, D8)
compiler_(N, L, T, T, F, Fn, Rs) :-
    T \== scene, ( memberchk(T, [individu, recit]) ; libelles_iconclass:gabarit_de_personnes(N) ),
    subdivision_de_personne(N), glose(N, L), noms(N, L, Ks), Ks \== [], !,
    aspects(N, L, Gs, Ra),
    append([[nom(v(p), Ks)], Gs], Cs), et_ou_un(Cs, F), Fn = nom(v(p), Ks), Rs = Ra.
compiler_(N, L, T, scene, F, Fn, Rs) :-                         % une subdivision d'une personne (11I62(ADAM)11)
    T \== scene, ( memberchk(T, [individu, recit]) ; libelles_iconclass:gabarit_de_personnes(N) ),
    subdivision_de_personne(N), !,
    compiler_(N, L, scene, scene, F, Fn, Rs).
compiler_(N, L, T, T, F, Fn, Rs) :- memberchk(T, [individu, recit]), !,
    noms(N, L, Ks), Ks \== [],
    aspects(N, L, Gs, Ra),
    append([[nom(v(p), Ks)], Gs], Cs), et_ou_un(Cs, F), Fn = nom(v(p), Ks), Rs = Ra.
compiler_(N, L, genre, genre, F, F, Rs) :- !,
    definitions:definition(N, L, def(_, Ex, _, _, _)),
    findall(genre(W), ( member(un_de(As), Ex), member(A, As), member(U, A), ( U = genre(W) ; U = mot(W) ) ), Gs0),
    sort(Gs0, Gs), Gs \== [], ou_ou_un(Gs, F),
    % C3 : seuls les mots de genre sont des prédicats sur l'œuvre ; tout autre mot plein (ou nom) est une condition de figuration
    % (le sujet du genre, « portraits of Christ ») que genre/1 n'exprime pas
    garde(c3, ( member(un_de(As), Ex), member(A, As), member(U, A), \+ unite_de_genre(U) ), sujet_du_genre_non_representable, Rs).
compiler_(N, L, scene, scene, F, Fn, Rs) :- !,
    partie(N, L, Net, Ph), graphe(N, L, Net, Ph, Fs),
    compiler_scene(N, L, Ph, Fs, F0, Fn0, Rs0, Gs, Fixes),
    avec_les_lectures(N, L, scene, Net, Ph, Fs, anc(F0, Fn0, Rs0, Gs, Fixes), F, Fn, Rs).
compiler_(N, L, classe, classe, F, Fn, Rs) :- !,
    partie(N, L, Net, Ph), graphe(N, L, Net, Ph, Fs),
    compiler_classe(N, L, Ph, Fs, F0, Fn0, Rs0, Gs, Fixes),
    avec_les_lectures(N, L, classe, Net, Ph, Fs, anc(F0, Fn0, Rs0, Gs, Fixes), F, Fn, Rs).

% la compilation d'une scène sans lectures multiples (celle d'avant l'étape 1) ; Gs : les aspects ; Fixes : les raisons qui ne
% dépendent pas du graphe de la partie propre
compiler_scene(N, L, Ph, Fs, F, Fn, Rs, Gs, Fixes) :-
    graphe_requete(Fs, Ph, all, Cs0, Ra0),
    heritage(N, L, Cs0, Cs1), liens_apres_heritage(Cs0, Cs1, Rh),
    aspects(N, L, Gs, Rg), append(Cs1, Gs, Cs),
    Cs \== [], et_ou_un(Cs, F), necessaire(Cs1, Fn), mots_non_couverts(L, Ph, Cs1, Rm),
    couverture_etendue(L, Ph, Cs1, etendu, Rx),
    parentheses_non_lues(N, L, Rp),
    verbe_seul_leve(N, L, F, Ra0, Ra, Rv),
    append([Ra, Rh, Rm, Rg, Rp, Rx, Rv], Rs),
    append(Rg, Rp, Fixes).
compiler_classe(N, L, Ph, Fs, F, Fn, Rs, Gs, Fixes) :-
    definitions:mots(Ph, Ws0), definitions:defini(Ws0, Ws), definitions:segments_complets(L, Ws, Ss),
    findall(Cs1-Ra-S, ( member(S, Ss), debuts_du_segment(S, Ds), graphe_requete(Fs, Ph, debuts(Ds), Cs0, Ra0), Cs0 \== [],
                       heritage(N, L, Cs0, Cs1), liens_apres_heritage(Cs0, Cs1, Rh), append(Ra0, Rh, Ra) ), Alts0),
    Alts0 \== [], tete_partagee_a_droite(L, Alts0, Alts),
    findall(Fa, ( member(Cs-_-_, Alts), et_ou_un(Cs, Fa) ), Fas), ou_ou_un(Fas, F0),
    aspects(N, L, Gs, Rg), ( Gs == [] -> F = F0 ; append([F0], Gs, Fg), F = et(Fg) ),
    parentheses_non_lues(N, L, Rp),
    findall(Fn1, ( member(Cs-_-_, Alts), necessaire(Cs, Fn1) ), Fns), ou_ou_un(Fns, Fn),
    findall(R, ( member(_-Ra-_, Alts), member(R, Ra) ), Rs00),
    verbe_seul_leve(N, L, F, Rs00, Rs0, Rv),                        % L11s (lot 1) : un libellé qui est un seul verbe se range aussi en classe
    findall(R, ( member(Cs-_-S, Alts), mots_non_couverts(L, [phrase(S)], Cs, Rm), member(R, Rm) ), Rs1),
    % C2 : la couverture de tout mot alphabétique, quelle que soit son étiquette ; un segment sans condition (écarté de l'union)
    % ne couvre aucun de ses mots
    findall(R, ( member(Cs-_-S, Alts), couverture_etendue(L, [phrase(S)], Ph, Cs, etendu, Rx0), member(R, Rx0) ), Rs3),
    findall(R, ( member(S, Ss), \+ ( member(_-_-S2, Alts), S2 == S ), couverture_etendue(L, [phrase(S)], Ph, [], tous, Rx1), member(R, Rx1) ), Rs4),
    % C1 : une union dont la fonction (énumération, alternative) n'est pas reconnue
    findall(S, member(S, Ss), SsTous),
    (   F0 = ou(_) -> garde(c1, fidelite:union_non_resolue(N, L, SsTous, Termes), coordination_non_resolue(Termes), Rc1) ; Rc1 = [] ),
    % C5 : le contexte avant le dernier « : » n'est abandonné que si le terme défini en est un hyponyme
    garde(c5, fidelite:contexte_coupe(L, Ws0, SsTous), contexte_coupe, Rc5),
    append([Rs0, Rs1, Rg, Rp, Rs3, Rs4, Rc1, Rc5, Rv], Rs2), sort(Rs2, Rs),
    append([Rg, Rp, Rc1, Rc5], Fixes).

% --- Les lectures multiples (étape 1 : lectures_grammaire, lectures_iconclass, lectures_compilation) ------------------------------
%
% avec_les_lectures(+N, +L, +Type, +Net, +Ph, +Fs, +Anc, -F, -Fn, -Rs) : Anc = anc(F0, Fn0, Rs0, Aspects, Fixes), la compilation
% sans lectures multiples. Une ligne sans site garde cette compilation, à l'octet près. Sinon :
%   - classe dont une rubrique n'est pas un conjoint de l'arbre : la compilation d'avant à l'identique, plus rubriques_non_lues ;
%   - coordination active : la suffisante est la conjonction des options restantes, la nécessaire leur disjonction factorisée,
%     projetée sur les types, noms et genres (à défaut, les événements) ; les raisons sont celles de chaque lecture, celles des
%     lectures contextualisées, et celles de Anc qui ne dépendent pas du graphe ;
%   - pronoms seuls (P5) : la compilation d'avant, plus le nom de la personne sur la variable du pronom, que rien ne lie (non_lie) ;
%   - au-delà de la borne (E6) : la compilation d'avant à l'identique, plus trop_de_lectures(Produit).
% Une suffisante qui n'implique pas celle d'une ligne compilable d'avant porte suffisante_elargie (§ 7).
avec_les_lectures(N, L, Type, Net, Ph, Fs, Anc, F, Fn, Rs) :-
    Anc = anc(F0, Fn0, Rs0, _, _),
    (   F0 \== aucune, lectures_possibles(Ph)
    ->  (   lire_les_sites(N, L, Type, Net, Ph, Fs, Lus) -> true
        ;   throw(error(echec_des_lectures(N, L), context(avec_les_lectures/10, 'la lecture des sites échoue')))      % jamais un repli
        ),
        Lus = lus(_, FaitsP, _, Active, _, _),
        noter_la_capture(Ph, Lus),
        (   Active == oui, Type == classe, lectures_iconclass:rubriques_non_lues(Ph)
        % une rubrique que l'arbre ne lit pas comme un conjoint manquerait aux unions, et la nécessaire d'une branche l'exigerait à
        % tort : la coupe en segments reste, à l'identique, et la ligne est partielle
        ->  F = F0, Fn = Fn0, append(Rs0, [rubriques_non_lues], Rs1)
        ;   ( Active == oui -> true ; FaitsP \== [] )
        ->  compiler_les_lectures(N, Anc, Lus, F, Fn, Rs1)
        ;   F = F0, Fn = Fn0, Rs1 = Rs0
        ),
        marquer_les_corrections_dues(Rs0, Rs1, Rs)
    ;   F = F0, Fn = Fn0, Rs = Rs0
    ).

% les corrections conservatrices (C6, C7, C10, C11) ne passent que sur une ligne « compilee jusqu'ici » (decision_de_statut/3) : les
% raisons qu'ajoutent les lectures ne doivent pas les faire taire. Quand la compilation d'avant les aurait passées, la ligne le
% marque, et compiler_brute_/4 les passe sur la nouvelle suffisante ; la ligne reste partielle
marquer_les_corrections_dues(Rs0, Rs1, Rs) :-
    (   Rs1 \== Rs0, exclude(est_nouvelle, Rs0, Rp), exclude(renforcement:note_de_compilation, Rp, [])
    ->  Rs = [nouvelle(corrections_dues)|Rs1]
    ;   Rs = Rs1
    ).

% un « conj » ou un pronom : la seule source des sites de ce premier incrément
lectures_possibles(Ph) :-
    (   member(phrase(Ms), Ph), member(mot(_, _, _, _, _, _, R, _, _), Ms), sub_atom(R, 0, _, _, conj) -> true
    ;   member(phrase(Ms), Ph), member(mot(_, _, _, _, T, _, _, _, _), Ms), memberchk('PronType'='Prs', T) -> true
    ).

lire_les_sites(N, L, Type, Net, Ph, Fs, Lus) :-
    graphe_requete(Fs, Ph, all, Cs, _),
    lectures_iconclass:ancetres_du_plus_proche(N, Ancetres),
    lectures_iconclass:personnes_des_ancetres(Ancetres, requetes_iconclass:personne_heritee(L), Personnes),
    lectures_iconclass:lectures_de_la_ligne(N, L, Type, Ph, Cs, Personnes,
                                            requetes_iconclass:lire_variante(N, L, Net, Ph),
                                            requetes_iconclass:distinctions, Lus).

personne_heritee(L, A, Ks) :- personne_de(A, L, Ks).

% lire_variante(+N, +L, +Net, +PhDuLibelle, +Phrases, -lu(Atomes, Raisons)) : une lecture d'une option (un arbre transformé), avec
% les mêmes contrôles que le segment d'une classe : graphe, héritage, mots non couverts
lire_variante(N, L, Net, PhLibelle, Ph, lu(Cs, Rs)) :-
    graphe(N, L, Net, Ph, Fs),
    graphe_requete(Fs, Ph, all, Cs0, Ra),
    heritage(N, L, Cs0, Cs), liens_apres_heritage(Cs0, Cs, Rh),
    mots_non_couverts(L, Ph, Cs, Rm),
    couverture_etendue(L, Ph, PhLibelle, Cs, etendu, Rx),
    append([Ra, Rh, Rm, Rx], Rs).

compiler_les_lectures(N, Anc, lus(FaitsC, FaitsP, RaisonsL, Active, Dependants, _), F, Fn, Rs) :-
    Anc = anc(F0, Fn0, Rs0, Aspects, Fixes),
    ( Active == oui -> append(FaitsC, FaitsP, Faits) ; Faits = FaitsP ),
    lectures_compilation:compiler_lectures(Faits, compilation(S, Nec0, _, R1)),
    (   member(trop_de_lectures(P), R1)
    ->  F = F0, Fn = Fn0, append(Rs0, [trop_de_lectures(P)], Rs)
    ;   S == aucune
    ->  F = F0, Fn = Fn0, append(Rs0, [lectures_sans_condition], Rs)
    ;   Active \== oui
    ->  lectures_compilation:conjonction_canonique([S], Sp),
        joindre(F0, Sp, F1),
        necessaire_des_lectures(Nec0, Dependants, Np), joindre(Fn0, Np, Fn),
        composantes_de(F1, Ks), ( Ks = [_, _|_] -> maplist([K, X]>>( K = [X|_] ), Ks, Xs), Rp = [non_lie(Xs)] ; Rp = [] ),
        append([Rs0, R1, Rp], Rs1), elargie(Rs0, F0, F1, Re), append(Rs1, Re, Rs),
        lier_les_contraintes(N, Faits, F1, F)
    ;   ( Aspects == [] -> Fa = S ; conjoints_de(S, Ss), append(Ss, Aspects, As), et_ou_un(As, Fa) ),
        lier_les_contraintes(N, Faits, Fa, F),
        necessaire_des_lectures(Nec0, Dependants, Fn),
        include(raison_hors_du_graphe, Rs0, Rb),
        non_lie_des_lectures(S, Rl),
        elargie(Rs0, F0, F, Re),
        append([Fixes, Rb, RaisonsL, Rl, R1, Re], Rs1), list_to_set(Rs1, Rs2),
        exclude(recuperation, Rs2, Rs)
    ).

recuperation(recuperee(_)).

conjoints_de(et(Fs), Fs) :- !.
conjoints_de(F, [F]).

% lier_les_contraintes(+N, +Faits, +F0, -F) : la suffisante réunit les options entières de sites différents ; une contrainte (meme,
% distincts) d'une option peut alors comparer un référent que les autres options n'introduisent que dans une branche d'un « ou »
% (ou dans une branche vide). La suffisante exige alors aussi les atomes qui introduisent ce référent (type, nom, genre, événement ;
% à défaut tout atome qui le porte), pris dans les faits : elle n'en devient que plus stricte. Un référent qu'aucun atome des faits
% ne porte reste tel quel : la requête est mal formée et la ligne invalide, jamais une contrainte retirée.
lier_les_contraintes(N, Faits, F0, F) :-
    requetes:bien_formee(requete(N, F0), Es),
    findall(V, ( member(E, Es), referent_non_lie(E, F0, V) ), Vs0), sort(Vs0, Vs),
    findall(A, ( member(V, Vs), atome_d_introduction(Faits, V, A) ), As0), sort(As0, As1),
    conjoints_de(F0, Cs),
    exclude(parmi_les_conjoints(Cs), As1, As),            % (pas de lambda à variable globale : sous yall, elle serait locale)
    (   As == [] -> F = F0
    ;   append(Cs, As, Tout), et_ou_un(Tout, F1),
        lier_les_contraintes(N, Faits, F1, F)
    ).

parmi_les_conjoints(Cs, A) :- memberchk(A, Cs).

referent_non_lie(variable_sans_atome(V), _, V).
referent_non_lie(contrainte_non_liee(Co), F, V) :-          % une variable de la contrainte qu'aucun conjoint de tête n'introduit
    requetes:variables(Co, Vs), member(V, Vs), conjoints_de(F, Cs),
    \+ ( member(C, Cs), requetes:atome(C), requetes:variables(C, Vc), memberchk(V, Vc) ).

atome_d_introduction(Faits, V, A) :-
    findall(B, ( member(fait_en(_, G), Faits), atome_de(G, B), requetes:variables(B, Vb), memberchk(V, Vb) ), Bs0), sort(Bs0, Bs),
    include(introduit_un_referent, Bs, Is),
    ( Is == [] -> member(A, Bs) ; member(A, Is) ).

introduit_un_referent(A) :- functor(A, F, _), memberchk(F, [type, nom, genre, evenement]).

atome_de(et(Fs), A) :- !, member(F, Fs), atome_de(F, A).
atome_de(ou(Fs), A) :- !, member(F, Fs), atome_de(F, A).
atome_de(A, A) :- requetes:atome(A).

joindre(F0, aucune, F0) :- !.
joindre(aucune, G, G) :- !.
joindre(F0, G, F) :- conjoints_de(F0, A), conjoints_de(G, B), append(A, B, C), et_ou_un(C, F).

% la nécessaire de requete_compilee/8 (A5) : projetée sur les types, noms et genres, à défaut sur les événements
necessaire_des_lectures(Nec0, Dependants, Fn) :-
    lectures_compilation:retirer_atomes(Dependants, Nec0, Nec1),
    lectures_compilation:projeter_formule([type, nom, genre], Nec1, Fn0),
    ( Fn0 == aucune -> lectures_compilation:projeter_formule([evenement], Nec1, Fn) ; Fn = Fn0 ).

% les raisons de la compilation d'avant qui ne portent pas sur le graphe de la partie propre, et restent donc vraies de ses lectures
raison_hors_du_graphe(construction_negative(_)).
raison_hors_du_graphe(construction_modale(_)).
raison_hors_du_graphe(metalangage(_)).
raison_hors_du_graphe(gerondif_reecrit(_, _)).
raison_hors_du_graphe(lemme_corrige(_, _, _)).
raison_hors_du_graphe(gerondif_non_reecrit(_)).

% suffisante_elargie : la ligne d'avant était compilable (aucune raison qui ne soit une note) et la nouvelle suffisante ne
% l'implique pas
elargie(Rs0, F0, F, Re) :-
    (   \+ member(nouvelle(_), Rs0), exclude(renforcement:note_de_compilation, Rs0, []), \+ lectures_compilation:implique_formule(F, F0)
    ->  Re = [suffisante_elargie]
    ;   Re = []
    ).

composantes_de(F, Ks) :- requetes:atomes(F, As0), findall(A, member(_-A, As0), As), composantes(As, Ks).

% la compositionnalité (C2) reste exigée des lectures : chaque variante ne lit qu'un conjoint, la conjonction de coprésence peut
% réunir des parties que rien ne lie. La raison est portée si une clause de la suffisante des faits n'est pas connexe (une
% alternative ne l'est pas pour autant) ; la première dans l'ordre standard. Au plus 4 096 clauses (la borne est contrôlée avant).
non_lie_des_lectures(S, Rs) :-
    findall(Xs, ( lectures_compilation:clause_de_formule(S, C0), sort(C0, C), composantes(C, Ks), Ks = [_, _|_],
                  maplist(premiere, Ks, Xs) ), Xss0),
    sort(Xss0, Xss),
    ( Xss = [Xs1|_] -> Rs = [non_lie(Xs1)] ; Rs = [] ).
premiere([X|_], X).

% la capture des faits d'une ligne, pour la sortie vers l'étape 2 (lectures_sortie) : seulement quand elle est demandée
noter_la_capture(Ph, Lus) :-
    ( nb_current(lectures_capture, attente) -> nb_setval(lectures_capture, capture(Ph, Lus)) ; true ).

% lectures_de_la_compilation(+N, +L, -Compilation, -Capture) : compiler/3, avec les faits des lectures de la ligne ; Capture =
% capture(Phrases, lus(…)) ou aucune (ligne sans site)
lectures_de_la_compilation(N, L, Compilation, Capture) :-
    setup_call_cleanup(nb_setval(lectures_capture, attente),
                       ( compiler(N, L, Compilation), nb_getval(lectures_capture, C0) ),
                       nb_setval(lectures_capture, aucune)),
    ( C0 == attente -> Capture = aucune ; Capture = C0 ).

% compiler_avec_voisins(+N, +L, -Compilation) : compiler/3, puis C8 (collision de sœurs) et C9 (divergence des deux langues), qui
% demandent les compilations des sœurs et de l'autre langue (fidelite:corriger_voisinage/3, comme outils/requetes/compiler_tout.pl)
% R5 (§ 6.3) : la même garde que compiler/3, et aucun échec silencieux : la notation demandée est toujours compilée par compiler/3
% (une notation sans libellé dans cette langue y a le statut qu'elle y reçoit : invalide, non_prise_en_charge), même si elle n'a pas de partie lue.
compiler_avec_voisins(N, L, C) :-
    controler_morphologie,
    must_be(oneof([en, fr]), L),
    (   once(arbre:parent(N, P)) -> arbre:enfants(P, Es0) ; Es0 = [] ),
    sort([N|Es0], Es),
    findall(M-Lg, ( member(M, Es), member(Lg, [en, fr]), libelles_lus:partie(M, Lg, 1, _, _, _, _) ), Ps0),
    sort([N-L|Ps0], Ps),
    findall(C0, ( member(M-Lg, Ps), compiler(M, Lg, C0) ), Cs0),
    univers_de_la_collision(Cs0, Univers),
    fidelite:corriger_voisinage(Cs0, Univers, Cs1),
    % C14 (défaut de la ressource), APRÈS C8 et C9 : ne change que les lignes qui portent un défaut du registre. Le registre est celui de la
    % base (fidelite:charger_registre_de_la_base/1, à appeler après charger_base) : chargé, ou son absence déclarée (sans_registre dans
    % l'empreinte de l'index). Ni l'un ni l'autre : erreur explicite (corriger_defauts/2), jamais un repli silencieux.
    (   fidelite:registre_absent_declare -> Cs14 = Cs1 ; fidelite:corriger_defauts(Cs1, Cs14) ),
    % lot 2 (C15 à C19), APRÈS C14, ligne par ligne : ajoute des raisons (la ligne devient partielle), ne change ni Q_s ni Q_n
    fidelite:corriger_lot2(Cs14, Cs2),
    % lot 3 (C20, C21), APRÈS le lot 2, de même : ajoute des raisons relation_generalisee(Prep, Role), ne change ni Q_s ni Q_n
    fidelite:corriger_lot3(Cs2, Cs),
    renforcement:controler_compilations(Cs),                % R3 : les raisons FINALES (après C8, C9, C14, lots 2 et 3) : renforcee(R) hors registre = erreur, avant de rendre C
    (   member(C, Cs), C = compilation(N, L, _, _, _, _, _, _) -> true
    ;   throw(error(existence_error(compilation, N-L), context(compiler_avec_voisins/3, 'la compilation demandée manque'))) ).

% univers_de_la_collision(+Cs0, -Univers) : L11s, B4 (fidelite:lever_verbes_seuls/3) se décide sur un univers GLOBAL (PRECISIONS_1612, A1) : toutes les lignes
% de l'index de la base CHARGÉ (requetes_index:requete_compilee/8), de même langue, de statut compilee ou partielle, quelle que soit leur place dans la
% hiérarchie (47I131 en et 47I2122 ne sont pas sœurs), non les seules sœurs que compiler_avec_voisins/3 compile. Univers = [] quand aucune ligne de Cs0
% n'est candidate (rien à décider : l'index n'est pas lu), la liste des lignes de l'index dont la suffisante est un seul événement (seules elles peuvent
% entrer en collision), ou indisponible (index non chargé, ou vide) : la garde reste alors, et fidelite:lever_verbes_seuls/3 le journalise sur la
% sortie d'erreur, jamais en silence. Quand l'index est chargé, sa fraîcheur est contrôlée par le contrôle du dépôt (empreinte_code:controler_produit/4) et sa
% couverture par le paramètre limite(_) de son empreinte ; un index périmé ou partiel est journalisé sur la sortie d'erreur et sert d'univers (le
% contrôle n'est pas refait ici). Limite : un index chargé sans fichier (clauses affirmées à la main) n'a pas d'empreinte : il est dit non contrôlable.
univers_de_la_collision(Cs0, Univers) :-
    (   fidelite:candidats_l11s(Cs0, []) -> Univers = []
    ;   current_predicate(requetes_index:requete_compilee/8), requetes_index:requete_compilee(_, _, _, _, _, _, _, _)
    ->  fraicheur_de_l_index_charge,
        findall(compilation(N, L, T, S, Ne, St, Rs, Fa),
                ( requetes_index:requete_compilee(N, L, T, S, Ne, St, Rs, Fa), S = requete(_, evenement(v(_), _)), memberchk(St, [compilee, partielle]) ),
                Univers)
    ;   Univers = indisponible
    ).

% fraicheur_de_l_index_charge : journalise sur la sortie d'erreur un index chargé périmé (empreinte_code:controler_produit/4, le contrôle du dépôt) ou
% partiel (limite(_) dans son empreinte) ; ne refuse rien
fraicheur_de_l_index_charge :-
    (   module_property(requetes_index, file(F))
    ->  file_directory_name(F, Base),
        (   catch(( empreinte_code:racine_du_depot(Racine), empreinte_code:controler_produit(Base, Racine, requetes_index, V) ), E, V = erreur(E)),
            V \== ok
        ->  format(user_error, "lot 1, L11s : l'index chargé (~w) n'est pas à jour pour ce code : ~q ; il sert d'univers à B4 tel quel~n", [F, V])
        ;   true
        ),
        empreinte_code:fichier_empreinte_produit(Base, requetes_index, Emp),
        (   exists_file(Emp), catch(fidelite:params_de_l_empreinte(Emp, Ps), _, fail), memberchk(limite(Lim), Ps)
        ->  format(user_error, "lot 1, L11s : l'index chargé (~w) est partiel (LIMITE ~w) : l'univers de B4 est incomplet~n", [F, Lim])
        ;   true
        )
    ;   format(user_error, "lot 1, L11s : l'index chargé n'a pas de fichier (clauses affirmées) : sa fraîcheur et sa couverture ne sont pas contrôlables~n", [])
    ).

partie(N, L, Net, Ph) :- libelles_lus:partie(N, L, 1, _, Net, _, Ph0), !, analyse_corrigee(L, Net, Ph0, Ph).

% lecture_corrigee(+N, +L, -Phrases) : la lecture que le compilateur lit (partie 1 du libellé, corrigée par analyse_corrigee/4) ; échoue si (N, L) n'a pas de libellé.
% Les détecteurs C15 à C19 de fidelite.pl la lisent (lot 2, P-8 : la même lecture que le compilateur, non la lecture brute).
lecture_corrigee(N, L, Ph) :- partie(N, L, _, Ph).

% l'analyse du libellé, corrigée avant d'être lue (analyse_corrigee.pl : gérondif étiqueté nom, lemme verbal). Une
% réécriture de gérondif ne doit perdre aucune condition (C1) : chaque mot plein du libellé (nom, verbe, adjectif) et chaque
% préposition qui portait un lien doit contribuer à la requête comme avant ou mieux. Sinon la règle s'abstient pour la
% définition entière : l'analyse d'origine est gardée (le lemme verbal seul est corrigé), avec la trace
% gerondif_non_reecrit(perte(Liste)) ; Liste dit les mots et les liens perdus
analyse_corrigee(L, Net, Ph0, Ph) :-
    analyse_corrigee:corriger_analyse(L, Ph0, Ph1),
    (   analyse_corrigee:gerondifs_reecrits(Ph1)
    ->  analyse_corrigee:sans_gerondif(Ph0, Ph1, none, PhS),
        contributions(L, Net, PhS, Avant),
        (   catch(contributions(L, Net, Ph1, Apres), _, fail)
        ->  pertes_de_contribution(Avant, Apres, Pertes)
        ;   Pertes = [lecture_impossible]
        ),
        (   Pertes == [] -> Ph = Ph1
        ;   analyse_corrigee:sans_gerondif(Ph0, Ph1, Pertes, Ph)
        )
    ;   Ph = Ph1
    ).

% les contributions d'une lecture : les mots pleins couverts par un atome (m(Début), le début du mot en caractères, qui ne
% change pas par la réécriture), les prépositions et conjonctions qui portent un lien de relation, avec le complément qu'elles
% relient (r(Mot, Complément)), les rôles et leur participant (ro(Rôle, Participant)). Les variables se nomment par le mot
% (e_1_5 : le mot 5 de la phrase 1) : elles ne changent pas par la réécriture
contributions(L, Net, Ph, Cts) :-
    graphe(_, L, Net, Ph, Fs), graphe_requete(Fs, Ph, all, Cs, _),
    findall(m(D)-F, ( member(phrase(Ms), Ph), member(M, Ms), M = mot(_, F, _, C, _, _, _, D, _),
                      memberchk(C, ['NOUN', 'VERB', 'ADJ', 'PROPN']), \+ definitions:mot_ferme(F), \+ metalangage_mot(F),
                      mot_couvert(L, Ph, Cs, M) ), Ms0),
    findall(r(R, E)-R, ( member(relation(_, R, E), Cs), atom(R) ), Rs0),
    findall(ro(R, E)-R, member(role(_, R, E), Cs), Ro0),
    append([Ms0, Rs0, Ro0], Cts0), sort(Cts0, Cts).
mot_couvert(L, Ph, Cs, M) :-
    (   definitions:lemme(L, M, W), \+ \+ ( couvert(Cs, W) ; couvert_soude(Ph, Cs, W) ; singulier_de(L, W, Sg), couvert(Cs, Sg) )
    ->  true
    ;   M = mot(_, F, _, _, _, _, _, _, _), downcase_atom(F, Wf), couvert(Cs, Wf)
    ).

% ce qui contribuait avant et ne contribue plus après ; une préposition dont le lien est lu comme un rôle du MÊME complément
% (« by the angel » : relation -> rôle agent de l'ange) contribue toujours. Lot 3 (F-33, § 3 de SPEC_LOT3_DETECTEURS.md) : une préposition de
% lieu_case/1 ou d'instrument_case/1 n'est PLUS tenue pour couverte par un rôle lieu ou instrument : le rôle efface la préposition
% (« derrière » et « devant » donnent lieu), une perte que C20 et C21 nomment n'est pas « couverte » ici (« in Sychar » : la perte de « in »
% rend la réécriture du gérondif abandonnée, gerondif_non_reecrit(perte([in]))). Les autres prépositions (agent_case/1) gardent leur comportement.
pertes_de_contribution(Avant, Apres, Pertes) :-
    findall(P, ( member(C-P, Avant), \+ memberchk(C-_, Apres), \+ remplace(C, Apres) ), Ps),
    sort(Ps, Pertes).
remplace(r(P, E), Apres) :-
    role_de_preposition(P, Ro), \+ role_qui_efface_la_preposition(Ro),
    memberchk(ro(Ro, E)-_, Apres).
role_qui_efface_la_preposition(lieu).
role_qui_efface_la_preposition(instrument).
role_de_preposition(P, lieu) :- interpretation:lieu_case(P).
role_de_preposition(P, instrument) :- interpretation:instrument_case(P).
role_de_preposition(P, agent) :- interpretation:agent_case(P).

graphe(_, L, Net, Ph, Fs) :- interpretation:interpreter(Net, L, description, Ph, Fs).

et_ou_un([A], A) :- !.
et_ou_un(As, et(As)).
ou_ou_un([A], A) :- !.
ou_ou_un(As0, ou(As)) :- sort(As0, As).

% --- Le graphe du lecteur devenu requête ------------------------------------------------------------------------------

% graphe_requete(+Faits, +Portee, -Conditions, -Raisons) : les assertions dont le passage est dans la portée (all, ou
% debuts(Ds) : le passage commence sur l'un des mots du segment, qui n'est pas toujours d'un seul tenant quand la
% coordination elliptique reprend un contexte partagé) ; une variable par entité, par événement
graphe_requete(Fs, Por, Cs, Rs) :- graphe_requete(Fs, [], Por, Cs, Rs).
% avec l'analyse du libellé (Ph) : les corrections du lemme, des composés lexicalisés et des compléments du nom non
% reliés (plus bas)
graphe_requete(Fs, Ph, Por, Cs, Rs) :-
    findall(E, ( member(entite(E, _, P), Fs), dans(Fs, P, Por) ), Es),
    findall(V, ( member(evenement(V, _, P), Fs), dans(Fs, P, Por) ), Vs),
    findall(C, condition(Fs, Es, Vs, C), Cs00), list_to_set(Cs00, Cs01),
    corriger(Ph, Fs, Cs01, Cs02), composes(Cs02, Cs0), list_to_set(Cs0, Cs1),
    distinctions(Cs1, Ds), append(Cs1, Ds, Cs),
    findall(R, raison(Fs, Es, Vs, Cs, R), Rs0),
    ( Ph == [] -> Rt = [] ; ( Por = debuts(Ds0) -> true ; Ds0 = all ), analyse_corrigee:reecritures(Ph, Ds0, Rt) ),
    append(Rs0, Rt, Rs1), sort(Rs1, Rs).

dans(_, _, all) :- !.
dans(Fs, P, debuts(Ds)) :- memberchk(passage(P, Dp, _), Fs), memberchk(Dp, Ds).

condition(Fs, Es, _, type(v(E), T)) :- member(E, Es), member(entite(E, T0, _), Fs), T0 \== nom_propre, mot(T0, T).
condition(Fs, Es, _, nom(v(E), [K])) :-
    member(E, Es), member(nom(_, E, Nom, _), Fs), \+ mot_commun_en_tete(Fs, E, Nom, _), raisonnement:normaliser_nom(Nom, K).
condition(Fs, Es, _, type(v(E), W)) :- member(E, Es), member(nom(_, E, Nom, _), Fs), mot_commun_en_tete(Fs, E, Nom, W).
condition(Fs, Es, _, propriete(v(E), P)) :-
    member(E, Es), member(propriete(_, E, P0, _), Fs), mot(P0, P), \+ metalangage(P).
condition(Fs, _, Vs, evenement(v(V), P)) :- member(V, Vs), member(evenement(V, P0, _), Fs), mot(P0, P).
condition(Fs, Es, Vs, role(v(V), R, v(E))) :- member(V, Vs), member(role(V, R, E), Fs), memberchk(E, Es).
condition(Fs, Es, _, relation(v(E1), R, v(E2))) :-
    member(relation(_, E1, R0, E2, _), Fs), memberchk(E1, Es), memberchk(E2, Es), mot(R0, R).
condition(Fs, Es, _, meme(v(E1), v(E2))) :- member(coref(E1, E2), Fs), memberchk(E1, Es), memberchk(E2, Es).

mot(X, W) :- atom(X), downcase_atom(X, W).

% Iconclass met une majuscule au premier mot d'un libellé : un « nom » qui est le premier mot et un nom commun de la
% langue (un sens qui n'est pas une instance dans WordNet ; un mot de WOLF) est ce nom commun (« Isthmus »)
mot_commun_en_tete(Fs, E, Nom, W) :-
    member(entite(E, nom_propre, P), Fs), memberchk(passage(P, 0, _), Fs),
    \+ sub_atom(Nom, _, _, _, ' '), downcase_atom(Nom, W),
    nb_current(definitions_langue, L),
    (   L == en -> wordnet:s(S, _, W, n, _, _), \+ wordnet:ins(S, _)
    ;   ressources:wolf(S, W), S // 100000000 =:= 1, \+ wordnet:ins(S, _)
    ), !.
metalangage(W) :- memberchk(W, [other, others, autre, autres, specific, spécifique, various, divers]).

% Les composés que la langue lexicalise (WordNet en anglais, WOLF en français) sont un seul type, non une tête et
% son complément : « ring finger » (finger + ring), « mal de tête » (mal de tête), « organe sexuel » (organe + sexuel)
composes(Cs0, Cs) :-
    (   select(type(X, T), Cs0, Cs1), select(propriete(X, P), Cs1, Cs2), compose_de(T, P, W)
    ->  composes([type(X, W)|Cs2], Cs)
    ;   select(type(X, T1), Cs0, Cs1), select(relation(X, R, Y), Cs1, Cs2), memberchk(R, [of, de, du, des]),
        select(type(Y, T2), Cs2, Cs3), \+ autre_condition(Cs3, Y), compose_de_complement(T1, R, T2, W)
    ->  composes([type(X, W)|Cs3], Cs)
    ;   Cs = Cs0
    ).
compose_de(T, P, W) :-
    nb_current(definitions_langue, L),
    ( L == en -> atomic_list_concat([P, T], ' ', W) ; atomic_list_concat([T, P], ' ', W) ), lexicalise(L, W), !.
compose_de_complement(T1, R, T2, W) :-
    nb_current(definitions_langue, L), ( L == en -> R1 = of ; R1 = de ),
    member(R0, [R1, R]), atomic_list_concat([T1, R0, T2], ' ', W), lexicalise(L, W), !.
autre_condition(Cs, Y) :- member(C, Cs), arg(_, C, A), A == Y, !.
lexicalise(en, W) :- wordnet:s(_, _, W, n, _, _), !.
lexicalise(fr, W) :- ressources:wolf(S, W), S // 100000000 =:= 1, !.

% La tête partagée à droite (« skin and venereal diseases ») : la lecture la plus exigeante d'un segment réduit à un
% nom (« skin ») est le composé qu'il forme avec la tête du dernier segment, quand la langue le lexicalise (« skin
% disease ») ; sinon le segment reste tel quel
tete_partagee_a_droite(L, Alts0, Alts) :-
    (   last(Alts0, Cd-_-_), member(type(_, Td0), Cd), tete_finale(Td0, Td)
    ->  maplist(distribuer_a_droite(L, Td), Alts0, Alts)
    ;   Alts = Alts0
    ).
tete_finale(T, H) :- atomic_list_concat(Ps, ' ', T), last(Ps, H).
distribuer_a_droite(L, Td, [type(X, T)]-Ra-S, [type(X, W)]-Ra-S) :-
    ( L == en -> atomic_list_concat([T, Td], ' ', W) ; atomic_list_concat([Td, T], ' ', W) ),
    lexicalise(L, W), !.
distribuer_a_droite(_, _, A, A).

% deux noms propres différents d'un même libellé : deux individus (docs/PLAN_V1.md, C2.3)
distinctions(Cs, Ds) :-
    findall(distincts(X, Y), ( member(nom(X, [K1]), Cs), member(nom(Y, [K2]), Cs), X @< Y, K1 \== K2 ), Ds).

% une négation ou une modalité du libellé (« angels without wings », « possibly ») : le langage des requêtes n'a pas de
% négation, et la condition deviendrait positive ; la construction n'est pas prise en charge (docs/NOYAU.md, § 3)
raison(Fs, Es, Vs, _, construction_negative(A)) :-
    member(polarite(A, neg), Fs), ( memberchk(A, Es) ; memberchk(A, Vs) ; assertion_de_portee(Fs, Es, A) ).
raison(Fs, Es, Vs, _, construction_modale(M)) :-
    member(modalite(A, M), Fs), M \== affirme, ( memberchk(A, Es) ; memberchk(A, Vs) ; assertion_de_portee(Fs, Es, A) ).
assertion_de_portee(Fs, Es, A) :-
    ( member(propriete(A, E, _, _), Fs) ; member(nom(A, E, _, _), Fs) ; member(relation(A, E, _, _, _), Fs) ), memberchk(E, Es), !.
raison(Fs, Es, _, _, metalangage(W)) :- member(E, Es), member(propriete(_, E, P, _), Fs), mot(P, W), metalangage(W).
raison(_, _, _, Cs, non_lie(Xs)) :- composantes(Cs, Ks), Ks = [_, _|_], maplist([K, X]>>( K = [X|_] ), Ks, Xs).
raison(_, _, Vs, Cs, evenement_sans_participant(V)) :- member(V, Vs), \+ memberchk(role(v(V), _, _), Cs).

% les composantes connexes du graphe de la requête (variables liées par rôle, relation, meme)
composantes(Cs, Ks) :-
    requetes:variables(Cs, Vs0), exclude(sans_atome(Cs), Vs0, Vs),
    composantes_(Vs, Cs, Ks).
sans_atome(Cs, V) :- V = v(_), \+ atome_sur(Cs, V).
atome_sur(Cs, V) :- member(A, Cs), requetes:atome(A), requetes:variables(A, Va), memberchk(V, Va), !.
composantes_([], _, []).
composantes_([V|Vs], Cs, [K|Ks]) :- atteint(Cs, [V], [V], K), subtract(Vs, K, Vs1), composantes_(Vs1, Cs, Ks).
atteint(Cs, Front, Vus, K) :-
    findall(Y, ( member(X, Front), lien(Cs, X, Y), \+ memberchk(Y, Vus) ), Ys0), sort(Ys0, Ys),
    ( Ys == [] -> K = Vus ; append(Vus, Ys, V1), atteint(Cs, Ys, V1, K) ).
lien(Cs, X, Y) :- member(C, Cs), ( C = role(A, _, B) ; C = relation(A, _, B) ; C = meme(A, B) ), ( X == A, Y = B ; X == B, Y = A ).

% la condition nécessaire : les seuls types et noms
necessaire(Cs, Fn) :-
    include([C]>>( C = type(_, _) ; C = nom(_, _) ; C = genre(_) ), Cs, Ns0),
    ( Ns0 == [] -> include([C]>>( C = evenement(_, _) ), Cs, Ns) ; Ns = Ns0 ),
    Ns \== [], et_ou_un(Ns, Fn).

% un mot plein du libellé (nom, verbe, adjectif) sans atome dans la requête : la requête n'en dit pas tout
mots_non_couverts(L, Ph, Cs, Rs) :-
    findall(non_couvert(W), ( member(phrase(Ms), Ph), member(M, Ms), M = mot(_, F, _, C, _, _, _, _, _),
                              memberchk(C, ['NOUN', 'VERB', 'ADJ']), \+ definitions:mot_ferme(F), \+ metalangage_mot(F),
                              definitions:lemme(L, M, W), \+ couvert(Cs, W), \+ couvert_soude(Ph, Cs, W),
                              \+ ( singulier_de(L, W, Sg), couvert(Cs, Sg) ) ), Rs1),
    % un mot qui dit plusieurs individus distincts (« différents mammifères », « various ») : les requêtes ne comptent
    % pas les référents ; la requête est partielle
    findall(pluralite(W), ( member(phrase(Ms), Ph), member(M, Ms), arg(2, M, F), downcase_atom(F, W),
                            pluralite_distincte(W) ), Rs2),
    append(Rs1, Rs2, Rs0), sort(Rs0, Rs).
pluralite_distincte(W) :- memberchk(W, [different, various, several, différents, différentes, divers, diverses, plusieurs]).
% un composé que la langue écrit soudé ou à trait d'union (« trademark » pour « trade mark ») couvre ses deux mots
couvert_soude(Ph, Cs, W) :-
    member(type(_, X), Cs), atom(X), member(phrase(Ms), Ph), member(M1, Ms), member(M2, Ms),
    arg(1, M1, I1), I2 is I1 + 1, arg(1, M2, I2), arg(2, M1, F1), arg(2, M2, F2),
    downcase_atom(F1, A), downcase_atom(F2, B), ( atom_concat(A, B, X) ; atomic_list_concat([A, B], '-', X) ),
    ( W == A ; W == B ), !.
metalangage_mot(F) :- downcase_atom(F, W), ( metalangage(W) ; definitions:metalangage(W) ), !.

% C2 : la couverture de TOUT mot alphabétique, hors classes fermées, métalangage et titres (St., saint), quelle que soit son
% étiquette (PROPN, NUM, INTJ, X, ADV, SYM… comme NOUN, VERB, ADJ). Mode etendu : les seuls mots que mots_non_couverts/4 ne regarde
% pas (étiquette autre que NOUN, VERB, ADJ) ; mode tous : tous les mots (un segment sans aucune condition). Un mot d'un segment
% « e.g. » est un exemple : il n'est pas exigé. Les raisons sont des nouvelle(non_couvert(Mot)) (voir compiler/3).
couverture_etendue(L, Ph, Cs, Mode, Rs) :- couverture_etendue(L, Ph, Ph, Cs, Mode, Rs).
% (PhTitre : l'analyse du libellé entier, où se lit le titre cité)
couverture_etendue(L, Ph, PhTitre, Cs, Mode, Rs) :-
    ( member(phrase(Mt), PhTitre) -> ids_du_titre_cite(Mt, Tit) ; Tit = [] ),
    findall(nouvelle(non_couvert(W)),
            ( member(phrase(Ms), Ph), ids_d_exemples(Ms, Exs),
              member(M, Ms), M = mot(I, F, _, C, _, _, _, _, _),
              ( Mode == tous -> true ; fidelite:mot_restrictif(L, M) ; \+ memberchk(C, ['NOUN', 'VERB', 'ADJ']) ),
              definitions:alphabetique(F), ( fidelite:mot_restrictif(L, M) ; \+ definitions:mot_ferme(F) ),      % C12
              \+ metalangage_mot(F), \+ definitions:titre(F),
              \+ memberchk(I, Exs), \+ memberchk(I, Tit),
              definitions:lemme(L, M, W), \+ couvert_etendu(L, Ph, Cs, M, W) ), Rs0),
    sort(Rs0, Rs).
couvert_etendu(L, Ph, Cs, M, W) :-
    (   couvert(Cs, W) ; couvert_soude(Ph, Cs, W) ; singulier_de(L, W, Sg), couvert(Cs, Sg)
    ;   M = mot(_, F, _, _, _, _, _, _, _), downcase_atom(F, Wf), couvert(Cs, Wf)
    ;   M = mot(_, F, _, _, _, _, _, _, _), raisonnement:normaliser_nom(F, Fu),                % un nom normalisé (sans accents)
        member(nom(_, Ks), Cs), member(K, Ks), mots_du_terme(K, Mt), memberchk(Fu, Mt)
    ;   sub_atom(W, _, _, _, '-'), mots_du_terme(W, Ps0), Ps0 = [_, _|_],               % un mot à trait d'union (« Christ-child »)
        un_atome_couvre_toutes(Cs, Ps0)                                                % R2 : un seul et même atome pour toutes ses parties
    ;   \+ sub_atom(W, _, _, _, '-'), mots_du_terme(W, Ps0), Ps0 = [_, _|_],             % (une apostrophe : les parties, séparément)
        forall(member(P, Ps0), ( couvert(Cs, P) ; raisonnement:normaliser_nom(P, Pu), member(nom(_, Ks), Cs), member(K, Ks), mots_du_terme(K, Mt), memberchk(Pu, Mt) ))
    ), !.
% R2 : un atome (l'un des mots de son argument, ou l'un des mots d'un de ses noms, en majuscules ou sans accents) qui porte toutes les parties
un_atome_couvre_toutes(Cs, Ps) :-
    (   member(C, Cs), arg(_, C, X), atom(X), mots_du_terme(X, Ms), forall(member(P, Ps), memberchk(P, Ms))
    ;   member(nom(_, Ks), Cs), member(K, Ks), mots_du_terme(K, Mt),
        forall(member(P, Ps), ( upcase_atom(P, Pu0), memberchk(Pu0, Mt) ; raisonnement:normaliser_nom(P, Pu), memberchk(Pu, Mt) ))
    ), !.
% un titre cité en tête du libellé (« 'Feiertagschristus', Christ with craftsman's tools ») : un second nom de la notion, entre
% guillemets et suivi d'une virgule, qui ouvre le libellé. Il nomme, il ne décrit pas : ses mots ne sont pas exigés (métalangage).
% R1 : il n'est du métalangage que s'il va d'un guillemet ouvrant au guillemet fermant SUIVANT (sans guillemet à l'intérieur), si une
% virgule le suit et si le premier mot après la virgule n'est ni ADP, ni VERB, ni AUX, ni SCONJ, ni CCONJ (« 'De Civitate Dei', by
% St. Augustine » : la suite décrit) ; sinon ses mots doivent être couverts. (Une virgule dans le titre n'est pas admise.)
ids_du_titre_cite(Ms, Ids) :-
    (   Ms = [mot(_, Q, _, 'PUNCT', _, _, _, _, _)|Reste], memberchk(Q, ['\'', '"', '‘', '«']),
        jusqu_au_guillemet(Reste, Titre, [mot(_, Q2, _, 'PUNCT', _, _, _, _, _), mot(_, ',', _, _, _, _, _, _, _)|Apres]),
        memberchk(Q2, ['\'', '"', '’', '»']), Titre \== [], \+ memberchk(mot(_, ',', _, _, _, _, _, _, _), Titre),
        \+ ( Apres = [mot(_, _, _, C1, _, _, _, _, _)|_], memberchk(C1, ['ADP', 'VERB', 'AUX', 'SCONJ', 'CCONJ']) )
    ->  findall(I, member(mot(I, _, _, _, _, _, _, _, _), Titre), Ids)
    ;   Ids = []
    ).
% les mots jusqu'au premier guillemet (aucun guillemet à l'intérieur)
jusqu_au_guillemet([M|Ms], Titre, Reste) :-
    (   M = mot(_, Q, _, 'PUNCT', _, _, _, _, _), memberchk(Q, ['\'', '"', '‘', '’', '«', '»']) -> Titre = [], Reste = [M|Ms]
    ;   Titre = [M|T1], jusqu_au_guillemet(Ms, T1, Reste)
    ).
ids_d_exemples(Ms, Ids) :-
    definitions:segments(Ms, Ss),
    findall(I, ( member(S, Ss), definitions:segment_exemple(S), member(mot(I, _, _, _, _, _, _, _, _), S) ), Ids).

% garde(+Nom, :But, +Raison, -Rs) : une correction conservatrice. Rs = [nouvelle(Raison)] si But réussit (la perte est démontrée
% par le critère), [] s'il échoue ; une exception ne se tait pas : nouvelle(detecteur_en_erreur(Nom, Exception))
garde(Nom, But, Raison, Rs) :-
    catch(( call(But) -> Rs = [nouvelle(Raison)] ; Rs = [] ), E, Rs = [nouvelle(detecteur_en_erreur(Nom, E))]).
% un mot est couvert par un atome qui le porte comme mot entier : l'argument lui-même, ou l'un des mots d'un composé
% (séparés par une espace, un trait d'union ou une apostrophe) ; pour un nom, l'un de ses mots, en majuscules. Jamais
% une sous-chaîne : « woman » ne couvre pas « man » (docs/QUALIFICATION_NOYAU.md, D17)
couvert(Cs, W) :- member(C, Cs), arg(_, C, X), atom(X), mots_du_terme(X, Ms), memberchk(W, Ms), !.
couvert(Cs, W) :- member(nom(_, Ks), Cs), member(K, Ks), upcase_atom(W, Wu), mots_du_terme(K, Ms), memberchk(Wu, Ms), !.
mots_du_terme(X, Ms) :- split_string(X, " -'’", " -'’", Ps), exclude(==(""), Ps, Ps1), maplist(atom_string, Ms, Ps1).

debuts_du_segment(S, Ds) :- findall(X, member(mot(_, _, _, _, _, _, _, X, _), S), Ds).

% une parenthèse en minuscules exigée par la grammaire des libellés (definitions.pl : « facultatif » au sens du
% prétraitement, qui la garde pour l'exiger) : ses mots ne sont pas lus en graphe à ce jalon ; la requête est partielle
parentheses_non_lues(N, L, Rs) :-
    ( libelles_lus:partie(N, L, 1, _, _, Ms, _) -> true ; Ms = [] ),
    findall(parenthese_non_lue(C), ( member(facultatif(C), Ms), definitions:mots_de_parenthese(L, C, [_|_]) ), Rs).

% L11s (lot 1, fidelite:lever_verbes_seuls/3) : sous gardes_levees = [l11s] (compiler_sans_garde_l11s/3), la garde evenement_sans_participant(V)
% n'est pas émise quand la suffisante est exactement evenement(v(V), Lemme) pour le verbe seul de la lecture (B1 à B3) ; la note
% recuperee(l11_verbe_seul) trace la levée. Sinon rien ne change. B4 est décidée par l'appelant, sur l'ensemble.
verbe_seul_leve(N, L, F, Ra0, Ra, Rv) :-
    (   nb_current(gardes_levees, Levees), memberchk(l11s, Levees),
        F = evenement(v(V), Lemme), fidelite:verbe_seul(N, L, Lemme),
        select(evenement_sans_participant(V), Ra0, Ra1)
    ->  Ra = Ra1, Rv = [recuperee(l11_verbe_seul)]
    ;   Ra = Ra0, Rv = []
    ).

% une subdivision d'une notation de personne : du texte après la parenthèse du nom (11I62(ADAM)11, 11H(PETER)5)
subdivision_de_personne(N) :- sub_atom(N, _, 1, A, ')'), A > 0, \+ sub_atom(N, _, _, _, '(+'), !.

% --- Les noms, les aspects, l'héritage --------------------------------------------------------------------------------

noms(N, L, Ks) :- definitions:definition(N, L, def(_, Ex, _, _, _)), member(un_de([[nom(Ks)]]), Ex), is_list(Ks), !.

% les aspects d'une notation à personne (« - miraculous activities and events ») : le graphe de chaque partie de gabarit
aspects(N, L, Gs, Rs) :-
    findall(F-Ra, ( libelles_lus:partie(N, L, R, gabarit, Net, _, Ph0), R > 1, \+ definitions:lettres_doublees(Net),
                    analyse_corrigee(L, Net, Ph0, Ph), graphe(N, L, Net, Ph, Fs), graphe_requete(Fs, Ph, all, Cs, Ra0), Cs \== [],
                    et_ou_un(Cs, F), Ra = [aspect_non_lie_a_la_personne|Ra0] ), Ps),
    pairs_keys_values(Ps, Gs0, Rss), renommer_aspects(Gs0, 1, Gs), append(Rss, Rs1),
    % une partie de gabarit dont la lecture ne donne aucune condition (« ~ cold », un adjectif seul) n'est pas lue :
    % la requête n'en dit pas tout
    findall(aspect_non_lu(Net), ( libelles_lus:partie(N, L, R, gabarit, Net, _, Ph0), R > 1,
                                  \+ definitions:lettres_doublees(Net), analyse_corrigee(L, Net, Ph0, Ph),
                                  graphe(N, L, Net, Ph, Fs),
                                  graphe_requete(Fs, Ph, all, [], _),
                                  mots_non_couverts(L, Ph, [], [_|_]) ), Rs2),
    % C2 : une partie de gabarit sans condition dont un mot (quelle que soit son étiquette : « ~ Christ ») n'est couvert par rien
    findall(nouvelle(aspect_non_lu(Net)), ( libelles_lus:partie(N, L, R, gabarit, Net, _, Ph0), R > 1,
                                            \+ definitions:lettres_doublees(Net), analyse_corrigee(L, Net, Ph0, Ph),
                                            graphe(N, L, Net, Ph, Fs),
                                            graphe_requete(Fs, Ph, all, [], _),
                                            \+ mots_non_couverts(L, Ph, [], [_|_]),
                                            couverture_etendue(L, Ph, [], etendu, [_|_]) ), Rs3),
    append([Rs1, Rs2, Rs3], Rs0), sort(Rs0, Rs).
renommer_aspects([], _, []).
renommer_aspects([G|Gs], I, [G1|Gs1]) :- prefixer(I, G, G1), I1 is I + 1, renommer_aspects(Gs, I1, Gs1).
prefixer(I, v(X), v(Y)) :- !, format(atom(Y), "a~w_~w", [I, X]).
prefixer(I, T, T1) :- compound(T), !, T =.. [F|As], maplist(prefixer(I), As, As1), T1 =.. [F|As1].
prefixer(_, T, T).

% la personne du récit ou de l'individu dont la notation fait partie (FONDEMENTS § 3.4) : sur la variable qui porte
% déjà l'un de ses noms, sinon sur une variable de plus (la personne est dans l'image, son rôle n'est pas dit)
% la personne héritée ajoutée comme une variable de plus n'est liée à rien : la requête dirait sa présence, pas sa
% participation (D18) ; le graphe de la requête n'est plus connexe, elle est partielle et ne peut rien établir
liens_apres_heritage(Cs0, Cs1, Rs) :-
    (   Cs0 == Cs1 -> Rs = []
    ;   composantes(Cs1, Ks), Ks = [_, _|_] -> Rs = [personne_heritee_non_liee]
    ;   Rs = []
    ).

heritage(N, L, Cs0, Cs) :-
    (   arbre:ancetre(N, A), personne_de(A, L, Ks)
    ->  (   select(nom(X, [K]), Cs0, nom(X, Ks2), Cs), memberchk(K, Ks) -> union([K], Ks, Ks2)
        ;   member(nom(_, Ks1), Cs0), intersection(Ks1, Ks, [_|_]) -> Cs = Cs0
        ;   append(Cs0, [nom(v(personne), Ks)], Cs)
        )
    ;   Cs = Cs0
    ).

% la personne d'une notation ancêtre : un individu, un récit « (story of) X », ou un libellé « story of X »,
% « histoire de X » sans parenthèses (« story of Elijah (Elias) » : le même récit, que la typologie range en classe)
personne_de(A, L, Ks) :- definitions:type_libelle(A, TA), memberchk(TA, [individu, recit]), noms(A, L, Ks), !.
personne_de(A, L, Ks) :-
    libelles_lus:partie(A, L, 1, _, Net, _, Ph),
    member(Debut, ['story of ', 'the story of ', 'histoire de ', 'histoire d\'', 'l\'histoire de ']), atom_concat(Debut, _, Net),
    graphe(A, L, Net, Ph, Fs), findall(K, ( member(nom(_, _, Nom, _), Fs), raisonnement:normaliser_nom(Nom, K) ), Ks0),
    sort(Ks0, Ks), Ks \== [], !.

% --- Les notations à nom construites sur un gabarit -------------------------------------------------------------------

nom_de_gabarit(N, Nom, G) :-
    \+ sub_atom(N, _, _, _, '(...)'), sub_atom(N, B, 1, _, '('), \+ sub_atom(N, _, _, _, '(+'),
    sub_atom(N, 0, B, _, Racine), atom_concat(Racine, '(...)', G), iconclass:n(G),
    B1 is B + 1, sub_atom(N, E, 1, _, ')'), E > B1, !, Lg is E - B1, sub_atom(N, B1, Lg, _, Nom).

unite_de_genre(genre(_)).
unite_de_genre(mot(W)) :- ( libelles_iconclass:genre(W) ; libelles_iconclass:genre_mode(W) ), !.

% C4 : du texte après la parenthèse fermante du nom (95A(CADMUS)21 : « 21 » est une subdivision de la notation à nom)
subdivision_apres_nom(N) :- sub_atom(N, B, 1, _, '('), !, sub_atom(N, E, 1, A, ')'), E > B, !, A > 0.

genre_du_gabarit(G, L, Ts) :-
    libelles_lus:partie(G, L, 1, _, Net, Ms, Ph),
    definitions:conditions(classe, G, L, Net, Ph, Ms, Cs), memberchk(tete(r, Ts), Cs), !.

% une notation d'une section à lettres doublées : une lettre majuscule répétée après la division (« 31AA4631 »,
% « 25FF711(…) », « 11HH(BARBARA)32 »)
lettres_doublees(N) :- atom_codes(N, Cs), append(_, [A, A|_], Cs), code_type(A, upper), \+ code_type(A, digit(_)),
    append(Av, [A, A|_], Cs), \+ ( member(X, Av), X == 0'( ), !.

% les têtes d'un nom de gabarit (PEAR-TREE) : en anglais, le lemme (« pear tree », « pear-tree ») ; en français, les
% mots de WOLF des sens anglais de ce lemme
tetes_du_nom(_, en, Nom, Ts) :- formes_anglaises(Nom, Ts).
% en français, quand le libellé français nomme la chose après son dernier « : » (« … : fusée »), la tête est ce mot :
% les mots de WOLF de tous les sens anglais du nom (« rocket » : la roquette, « eruca sativa ») ne sont pas ceux du
% libellé ; les sens de « fusée » sont ceux de K (D30) (contre-expertise de la PR #16, D5)
tetes_du_nom(N, fr, _, [Tf]) :- terme_francais(N, Tf), !.
tetes_du_nom(_, fr, Nom, Ts) :-
    formes_anglaises(Nom, Fs),
    findall(W, ( member(F, Fs), wordnet:s(S, _, F, n, _, _), ressources:wolf(S, W) ), Ws0), sort(Ws0, Ts0),
    ( Ts0 == [] -> Ts = Fs ; Ts = Ts0 ).
terme_francais(N, Tf) :-
    libelles_lus:partie(N, fr, 1, _, Net, _, _), sub_atom(Net, B, 1, _, ':'), \+ ( sub_atom(Net, B2, 1, _, ':'), B2 > B ), !,
    B1 is B + 1, sub_atom(Net, B1, _, 0, T0), normalize_space(atom(T1), T0), downcase_atom(T1, Tf), Tf \== '',
    \+ sub_atom(Tf, _, _, _, ','), \+ sub_atom(Tf, _, _, _, ';').
formes_anglaises(Nom, Ts) :-
    downcase_atom(Nom, W0), atomic_list_concat(Ps, '-', W0), atomic_list_concat(Ps, ' ', W1),
    findall(W, ( member(W, [W0, W1]), wordnet:s(_, _, W, n, _, _) ), Ws0), sort(Ws0, Ws),
    ( Ws == [] -> Ts = [W0] ; Ts = Ws ).

% --- Les familles ---------------------------------------------------------------------------------------------------

% la forme d'une requête : le type du libellé, le nombre d'alternatives (1, 2 ou plus) et, pour chacune, les sortes
% d'atomes qu'elle contient (sans les mots) ; « classe/1/[propriete,type] »
famille(Type, F, Type/NA/Formes) :-
    ( F = ou(As) -> length(As, NA0), ( NA0 > 2 -> NA = n ; NA = NA0 ) ; As = [F], NA = 1 ),
    findall(Fo, ( member(A, As), forme(A, Fo) ), Fos0), sort(Fos0, Formes).
forme(A, Fo) :- requetes:atomes(A, Xs), findall(P, ( member(_-X, Xs), functor(X, P, _) ), Ps), sort(Ps, Fo).

% --- Les corrections fondées (contre-expertise de la PR #16, docs/mesures/C3_CONTRE_EXPERTISE.md) ---------------------
%
% Les seules corrections de la PR #16 que la contre-expertise juge fondées et indépendantes des opérations écartées
% (participes en événements, énumérations en disjonctions, noms d'action en événements, composés non lexicalisés en
% propriétés, compléments de matière, rôles des sujets partagés) :
%   D4  un mot sans sens dans la langue, dont le singulier en a un (« organes ») : le singulier
%   D3  restreint : le nom modifieur d'un composé et sa tête, quand la langue lexicalise le composé (« trade mark »,
%       « trademark ») : un seul type ; un composé non lexicalisé reste tel quel (deux variables, la requête partielle
%       par non_lie) : sa relation implicite (but, lieu, partie, matière…) n'est pas une propriété
%   le complément du nom de forme génitive que l'analyseur n'a pas relié (« contrôle des naissances », où « des » est
%       lu comme un article) : relié à sa tête par « de » / « of », la lecture littérale
%   D5, D6, D8 (plus haut), la pluralité (mots_non_couverts/4) et l'ellipse (definitions.pl)

corriger(Ph, Fs, Cs0, Cs) :-
    nb_current(definitions_langue, L), !,
    maplist(singulier(L), Cs0, Cs1),
    ( Ph == [] -> Cs = Cs1 ; composes_lexicalises(L, Ph, Fs, Cs1, Cs2), complements_non_lus(L, Ph, Fs, Cs2, Cs) ).
corriger(_, _, Cs, Cs).

% le mot d'une assertion du graphe dans l'analyse du libellé : par le début de son passage
entite_du_mot(Fs, M, E) :- arg(8, M, D), member(entite(E, _, P), Fs), memberchk(passage(P, D, _), Fs), !.

% D4 : le singulier
singulier(L, type(X, W), type(X, S)) :- atom(W), \+ connu(L, n, W), singulier_de(L, W, S), connu(L, n, S), !.
singulier(L, propriete(X, W), propriete(X, S)) :- atom(W), \+ connu(L, a, W), singulier_de(L, W, S), connu(L, a, S), !.
singulier(_, C, C).
connu(en, n, W) :- wordnet:s(_, _, W, n, _, _), !.
connu(en, a, W) :- wordnet:s(_, _, W, P, _, _), memberchk(P, [a, s]), !.
connu(fr, n, W) :- ressources:wolf(S, W), S // 100000000 =:= 1, !.
connu(fr, a, W) :- ressources:wolf(S, W), S // 100000000 =:= 3, !.
singulier_de(en, W, S) :- wordnet:exc(n, W, S).
singulier_de(en, W, S) :- atom_concat(R, ies, W), atom_concat(R, y, S).
singulier_de(en, W, S) :- atom_concat(S, es, W).
singulier_de(en, W, S) :- atom_concat(S, s, W), \+ atom_concat(_, ss, W).
singulier_de(fr, W, S) :- atom_concat(R, aux, W), atom_concat(R, al, S).
singulier_de(fr, W, S) :- ( atom_concat(S, s, W) ; atom_concat(S, x, W) ), S \== ''.

% D3 restreint : un composé nominal (« compound » de l'analyse) que la langue lexicalise est un seul type. Les formes
% soudée et à trait d'union d'un composé de deux noms sont des graphies du même mot (« trade mark », « trademark ») ;
% elles ne le sont pas pour un adjectif et un nom (« black bird », « blackbird »), que composes/2 traite sans elles
composes_lexicalises(L, Ph, Fs, Cs0, Cs) :-
    (   member(phrase(Ms), Ph), member(Mm, Ms), Mm = mot(_, _, _, 'NOUN', _, Ih, compound, _, _),
        member(Mh, Ms), arg(1, Mh, Ih), arg(4, Mh, 'NOUN'),
        entite_du_mot(Fs, Mm, Em), entite_du_mot(Fs, Mh, Eh), Em \== Eh,
        select(type(v(Em), Tm), Cs0, Cs1), \+ autre_condition(Cs1, v(Em)), select(type(v(Eh), Th), Cs1, Cs2),
        compose_nominal(L, Tm, Th, W)
    ->  composes_lexicalises(L, Ph, Fs, [type(v(Eh), W)|Cs2], Cs)
    ;   Cs = Cs0
    ).
compose_nominal(en, M, H, W) :- member(Sep, [' ', '', '-']), atomic_list_concat([M, H], Sep, W), lexicalise(en, W), !.
compose_nominal(fr, M, H, W) :- atomic_list_concat([H, M], ' ', W), lexicalise(fr, W), !.

% un complément du nom de forme génitive que le lecteur n'a pas relié : « des », « du » lus comme articles (« contrôle
% des naissances »), ou « de », « of » sans relation lue : la relation littérale
complements_non_lus(L, Ph, Fs, Cs0, Cs) :-
    (   member(phrase(Ms), Ph), member(Mc, Ms), Mc = mot(Ic, _, _, 'NOUN', _, Ih, nmod, _, _),
        member(Mh, Ms), arg(1, Mh, Ih), arg(4, Mh, 'NOUN'),
        member(mot(_, Fd, _, Cd, _, Ic, Dd, _, _), Ms), downcase_atom(Fd, D),
        genitif_du_libelle(L, Cd, Dd, D),
        entite_du_mot(Fs, Mc, Ec), entite_du_mot(Fs, Mh, Eh), Ec \== Eh,
        memberchk(type(v(Ec), _), Cs0), memberchk(type(v(Eh), _), Cs0), \+ relies(Cs0, v(Eh), v(Ec))
    ->  ( L == en -> R = of ; R = de ), complements_non_lus(L, Ph, Fs, [relation(v(Eh), R, v(Ec))|Cs0], Cs)
    ;   Cs = Cs0
    ).
genitif_du_libelle(fr, 'DET', det, D) :- memberchk(D, [des, du]).
genitif_du_libelle(fr, 'ADP', case, D) :- memberchk(D, [de, des, du, 'd\'', 'd’']).
genitif_du_libelle(en, 'ADP', case, of).
relies(Cs, X, Y) :- member(C, Cs), ( C = relation(A, _, B) ; C = role(A, _, B) ; C = meme(A, B) ),
    ( A == X, B == Y ; A == Y, B == X ), !.

% D6 : un sens du nom atteint une tête du genre dans K (hyperonymie, instance)
genre_compatible(L, Ts, _) :- \+ ( member(T, Ts), synset_nom(L, T, _) ), !.   % un nom que K ne connaît pas : le genre
genre_compatible(L, Ts, Gs) :- member(T, Ts), member(G, Gs), atteint_genre(L, T, G), !.  % est son seul accès
atteint_genre(_, T, T) :- !.
atteint_genre(L, T, G) :- synset_nom(L, T, S), synset_nom(L, G, Sg), au_dessus(S, Sg), !.
synset_nom(en, W, S) :- wordnet:s(S, _, W, n, _, _).
synset_nom(fr, W, S) :- ressources:wolf(S, W), S // 100000000 =:= 1.
:- table au_dessus/2.
au_dessus(S, S).
au_dessus(S, P) :- ( wordnet:hyp(S, Q) ; wordnet:ins(S, Q) ), au_dessus(Q, P).

% D8 : la première partie d'une subdivision de personne n'est que sa glose : des noms, des types, des relations « of »,
% « de » vers un nom propre (un lieu), aucun événement
glose(N, L) :- partie(N, L, Net, Ph), graphe(N, L, Net, Ph, Fs), glose_faits(Fs).
glose_faits(Fs) :-
    \+ memberchk(evenement(_, _, _), Fs), memberchk(nom(_, _, _, _), Fs),
    forall(member(relation(_, _, R, E2, _), Fs), ( memberchk(R, [of, de, du, 'd\'']), memberchk(entite(E2, nom_propre, _), Fs) )).
