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
                 Sowa) ; la personne dont la scène fait partie y est ajoutée (héritage) : sur la variable qui porte déjà
                 l'un de ses noms, les seules variantes déclarées du même individu (E-H, heritage/5)
      classe     les segments de l'énumération après « : » (definitions.pl, segments_complets/3) sont les alternatives
                 d'un « ou » ; chacune est le graphe du lecteur restreint à ses mots
      gabarit    une notation à nom construite sur un gabarit (25G3(PEAR-TREE) : « trees ») : le nom est la tête, le
                 libellé du gabarit son genre ; en français, les mots de WOLF des sens anglais du nom
      individu, recit   les noms (definitions.pl) ; les aspects (« ~ » et gabarits) en conjonction
      genre      genre(T), une alternative par mot de genre (les seuls mots de genre/1 et genre_mode/1, et les composés dont la
                 tête est dans genre/1 ; en anglais, coupés aussi au trait d'union) ; le sujet du genre est perdu ; sans mot de genre,
                 non_prise_en_charge (genre_sans_mot_de_genre)
      attribut, concept, rubrique, « (...) », « (+…) »   non pris en charge à ce jalon (C8, C9)

    Les corrections conservatrices C1 à C9 (chantier A ; fidelite.pl et docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md) ne font
    que RETIRER des conclusions : une compilation qui serait compilee devient partielle (non_prise_en_charge pour C7) quand une
    perte sémantique est démontrée par un critère écrit, avec une raison nommée : coordination_non_resolue(Termes) (C1),
    non_couvert(Mot) (C2 : tout mot alphabétique hors classes fermées, quelle que soit son étiquette),
    sujet_du_genre_non_representable (C3), difference_non_lue (C4), contexte_coupe (C5), exclusion_non_representee et
    residuel_non_represente (C6), reference_textuelle (C7). C8 (collision_de_soeurs(N2)) et C9 (divergence_des_langues) portent sur
    plusieurs compilations : fidelite:corriger_voisinage/2,3 (outils/requetes/compiler_tout.pl), ou compiler_avec_voisins/3. Les
    raisons nouvelles ne s'ajoutent qu'à une compilation qui serait compilee : toute autre compilation est inchangée.
    identite_non_etablie(N1, N2) (DIS v0.2, § 15 du même document) est posée en DERNIER, après toutes les corrections d'ensemble
    (corriger_identites/2 ; compiler/3) : la suffisante exige que deux noms désignent le même individu sans que la forme du texte le
    dise ; la compilation qui serait compilee devient partielle, une autre reçoit la raison en plus.
    C14 (defaut_de_ressource(Id), docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md, § 8) vient après C8 et C9, ligne par ligne, sur le
    registre des défauts de la base (fidelite:corriger_defauts/2) : compiler_tout.pl l'applique sur l'ensemble, compiler_avec_voisins/3
    sur les compilations qu'elle calcule, d'après le registre de la base (fidelite:charger_registre_de_la_base/1) ou son absence déclarée. compiler/3, seul, n'applique ni C8, ni C9, ni C14.
    Lot 2 (C15 à C19 : negation_de_modificateur(Mot), genitif_lu_comme_identite(X, Y), absolue_lue_comme_apposition(X, Y), repere_temporel_perdu(Mot),
    adversaire_mal_rattache(X, Y) ; docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md, § 10) : fidelite:corriger_lot2/2, après C14, au même endroit que C14 (compiler_tout.pl,
    compiler_avec_voisins/3) ; compiler/3, seul, ne les applique pas.
    Lot 3 (C20, C21 : relation_generalisee(Prep, lieu), relation_generalisee(Prep, instrument) ; docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md, § 11) : fidelite:corriger_lot3/2,
    après le lot 2, au même endroit ; et remplace/2 ne tient plus pour couverte une préposition de lieu_case/1 ou d'instrument_case/1.
    FCR (complement_non_represente(Mots) ; docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md, § 13) : fidelite:corriger_complements/2, après le lot 3 et, avec
    l'option de la coordination des classes, après celle-ci (ordre : coordination, puis FCR, puis R3 ; compiler_tout.pl, compiler_avec_voisins/3) : un mot
    du libellé que ni sa fonction dans l'arbre ne dispense ni la suffisante ne représente rend la ligne partielle (une ligne déjà partielle reçoit aussi la
    raison) ; compiler/3, seul, ne l'applique pas.
    La désignation relationnelle (docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md, § 17.5 ; designation_relationnelle.pl) vient après FCR, avant R3, aux deux
    mêmes endroits : la dernière étape d'ensemble, qu'aucune correction ne voit ; compiler/3, seul, ne l'applique pas.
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
    suffisante, ses noms hérités pris avant la restriction aux variantes déclarées : E-H, heritage/5), puis necessaire_separee:affiner_compilation/2, qui remplace par ⊤ les atomes que le libellé ne donne que sous un marqueur
    facultatif (« sometimes », « usually »…) ou comme un des termes d'une alternative (« (or X) », « A or B »). Elle ne change ni la
    suffisante, ni le statut, ni les raisons propres, ni le type, ni la famille : elle affaiblit Nec et ajoute à la fin des raisons des
    notes limite_necessaire(R) (analyse_corrigee:note/1) quand la portée d'un marqueur est incertaine.
    Une note de compilation (renforcement:note_de_compilation/1) est une note d'analyse (analyse_corrigee:note/1, liste fermée,
    inchangée) ou une note de renforcement renforcee(Regle) (F-28, Q1 ; renforcement.pl ; docs/RENFORCEMENT_SUFFISANTE.md, R1) : elle
    ne rend pas la compilation partielle. La seule règle émise par ce module est coordination_de_classe (ci-dessous) ; si une
    raison finale porte une règle qui n'est pas au registre, compiler/3 lève error(renforcement(regle_hors_registre(R)), _)
    (R3), il ne la rend ni compilee ni partielle en silence. Au codage une compilation renforcée est au plus etablissable (R4).

    Coordination des classes et des genres (docs/preuves/COORDINATION_DE_CLASSE.md). OPTION DÉSACTIVÉE PAR DÉFAUT
    (coordination_classes.pl) : ce qui suit ne vaut qu'avec elle. Une coordination conjonctive du libellé
    (chaîne « conj » dont un coordinateur est and, et ou &) exige chacun de ses termes dans la suffisante ; la nécessaire reste
    l'union. Une liste à plusieurs coordinateurs conjonctifs (« A and B, C and D ») est une juxtaposition de coordinations : la
    suffisante est la disjonction des conjonctions, et la ligne est partielle (coordination_incomplete). Un dépendant
    (amod, nmod, acl, complément prépositionnel) écrit hors de l'étendue d'une coordination et rattaché à un seul de ses termes
    est distribué aux autres, sauf à un terme qui a déjà un dépendant de même relation, et la ligne est alors partielle
    (partage_non_distribue) (classes ; chaque terme qui le reçoit le
    requiert en plus, et la suffisante implique celle de la lecture locale). La compilation décrite ci-dessus, gardes comprises,
    se fait sur l'union ; la coordination est appliquée après elle
    (compiler/3 : appliquer_coordination/3 ; compiler_avec_voisins/3 et compiler_tout.pl : corriger_coordination/3, après C8, C9, C14
    et les lots 2 et 3 ; viennent ensuite FCR, qui lit la suffisante finale, puis R3 : coordination, puis FCR, puis R3). Portée douteuse (coordinateurs mêlés, marqueur d'exception, expression figée de la ressource lexicale) : la
    suffisante est inchangée et la ligne est partielle (portee_coordination_ambigue, coordination_sous_exception,
    coordination_figee). De même quand le libellé porte une coordination et qu'après un comitatif (« with », « avec ») une
    virgule ou un point-virgule sans coordinateur ouvre un autre segment (coordination_portee_comitative) : le groupement
    est ambigu. La ligne est aussi partielle quand la conjonction lue
    n'est pas celle de tous les termes (segments
    juxtaposés ou rattachés sous un conjoint, terme sans lecture : coordination_incomplete) et quand un « et » n'est couvert par
    aucune chaîne conjonctive (coordination_non_analysee). Les conjoints d'une région de fréquence ou de facultatif ne sont
    jamais exigés : leur segment est juxtaposé à la coordination, et la ligne est partielle (coordination_sous_frequence). Un
    genre dont la définition a des unités hors de la partie propre (aspects, héritage, parenthèses) est entièrement hors
    domaine. Rien ne s'applique à une ligne non_prise_en_charge ou invalide. Pour un genre, une alternative d'un terme exigé n'est
    dicible que si tous ses mots sont de genre : un terme sans alternative dicible rend sa conjonction indicible (sans
    juxtaposition : non_prise_en_charge, genre_sans_mot_de_genre ; dans une juxtaposition, cette conjonction disparaît), jamais un
    terme exigé abandonné seul.
*/
:- module(requetes_iconclass, [ compiler/3, compiler_sans_identites/3, compiler_avec_voisins/3, version_union/3,
                                corriger_coordination/3, corriger_identites/2, controler_morphologie/0, lecture_corrigee/3 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(yall)).
:- use_module(library(error)).
:- use_module(requetes).
:- reexport(signature_famille, [signature/3]).       % la signature exacte d'une famille (I-5), à côté de famille/3
:- use_module(analyse_corrigee, []).
:- use_module(renforcement, []).
:- use_module(definitions, []).
:- use_module(libelles_iconclass, []).
:- use_module(interpretation, []).
:- use_module(raisonnement, []).
:- use_module(arbre).
:- use_module(fidelite, []).
:- use_module(necessaire_separee, []).
:- use_module(designation_relationnelle, [corriger_designation_relationnelle/2]).
:- use_module(empreinte_code, []).
:- use_module(coordination_classes, []).

compiler(N, L, Compilation) :-
    compiler_sans_coordination(N, L, C0, Coordination),
    appliquer_coordination(Coordination, C0, C1),                   % docs/preuves/COORDINATION_DE_CLASSE.md
    C1 = compilation(_, _, _, _, _, _, Raisons, _),
    renforcement:controler_raisons(Raisons),                % R3 : une note renforcee(R) hors registre est une erreur, jamais un repli
    etape_des_identites(C1, Compilation).                           % DIS v0.2, la dernière étape

% compiler_sans_identites(+N, +L, -Compilation) : compiler/3 sans sa dernière étape (identite_non_etablie). Réservé aux traitements d'ensemble, qui la
% posent après leurs corrections (corriger_identites/2), et à l'examen d'une définition (fidelite:corriger_statut_de_definition), que DIS ne change pas.
% Il passe par compiler/3, seul point d'entrée de la compilation d'une ligne ; l'omission vaut pour ce fil d'exécution et le temps de cet appel
:- thread_local identites_omises/0.
compiler_sans_identites(N, L, Compilation) :-
    setup_call_cleanup(asserta(identites_omises, Ref), compiler(N, L, Compilation), erase(Ref)).
etape_des_identites(C0, C) :- ( identites_omises -> C = C0 ; raisons_d_identite(C0, C) ).

% compiler_sans_coordination(+N, +L, -Compilation, -Coordination) : la compilation avec l'union des classes, sur laquelle les
% gardes et les étapes d'ensemble décident comme avant, et la coordination à appliquer ensuite (corriger_coordination/3).
% Coordination : aucune | appliquer(Suffisante, Raisons), Suffisante = inchangee | renforcee(Formule). Réservé aux traitements d'ensemble : compiler/3 et
% compiler_avec_voisins/3 sont les interfaces d'une ligne.
compiler_sans_coordination(N, L, Compilation, Coordination) :-
    compiler_brute(N, L, C0),
    necessaire_separee:affiner_compilation(C0, C1),                 % F-5 (a) : seule Nec change, et des notes limite_necessaire(_)
    separer_coordination(C1, Compilation, Coordination),
    Compilation = compilation(_, _, _, _, _, _, Raisons, _),
    renforcement:controler_raisons(Raisons).

% compiler_brute/3 rend la coordination à appliquer comme un marqueur privé coordination(C), dernière des raisons
separer_coordination(compilation(N, L, T, S, Ne, St, Rs0, Fa), compilation(N, L, T, S, Ne, St, Rs, Fa), Coordination) :-
    extraire_coordination(Rs0, Coordination, Rs).

% corriger_identites(+Compilations0, -Compilations) : DIS v0.2, la dernière étape, APRÈS toutes les corrections d'ensemble (elle ne change ni ce
% qu'elles lisent ni leurs raisons) : une suffisante qui exige encore meme et distincts d'un même couple (l'identité n'est pas dite par la forme) porte
% identite_non_etablie(N1, N2), et la ligne n'est pas compilee (docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md, § 15)
corriger_identites(Cs0, Cs) :- must_be(list, Cs0), maplist(raisons_d_identite, Cs0, Cs).

raisons_d_identite(C0, C) :-
    C0 = compilation(N, L, T, S, Ne, St0, Rs0, Fa),
    (   nonvar(S), S = requete(_, F), identites_non_etablies(N, L, F, Ids), Ids \== []
    ->  append(Rs0, Ids, Rs1),
        ( St0 == compilee -> St = partielle, fidelite:sans_recuperation(Rs1, Rs) ; St = St0, Rs = Rs1 ),
        C = compilation(N, L, T, S, Ne, St, Rs, Fa)
    ;   C = C0
    ).

% les raisons identite_non_etablie(N1, N2) d'une suffisante : pour chaque branche de sa forme disjonctive, les couples distincts(X, Y) dont X et Y sont
% dans la même classe de ses meme ; N1 précède N2 dans le texte
identites_non_etablies(N, L, F, Ids) :-
    findall(X-Y-As, ( branche_dnf(F, As), classes_de_meme(As, Cl), member(C, As), C = distincts(X, Y), dans_la_meme_classe(Cl, X-Y) ), Couples),
    (   Couples == [] -> Ids = []
    ;   partie(N, L, Net, _), raisonnement:normaliser_nom(Net, Libelle),
        findall(identite_non_etablie(N1, N2), ( member(X-Y-As, Couples), dans_l_ordre(X, Y, A, B),
                                              nom_dit(As, Libelle, A, N1), nom_dit(As, Libelle, B, N2) ), Ids0),
        sort(Ids0, Ids)
    ).
branche_dnf(ou(Fs), As) :- !, member(F, Fs), branche_dnf(F, As).
branche_dnf(et(Fs), As) :- !, maplist(branche_dnf, Fs, Ass), append(Ass, As).
branche_dnf(A, [A]).
dans_la_meme_classe(Classes, X-Y) :- member(K, Classes), memberchk(X, K), memberchk(Y, K), !.
dans_l_ordre(X, Y, A, B) :- position(X, PX), position(Y, PY), ( PX @=< PY -> A = X, B = Y ; A = Y, B = X ).
position(v(V), Indices-V) :- atomic_list_concat(Parties, '_', V), findall(I, ( member(P, Parties), atom_number(P, I) ), Indices).
% le nom d'une variable dans la raison : sa forme ; après l'héritage d'un nom, la liste a plusieurs variantes déclarées du même individu : celle qui
% est écrite dans le libellé, sinon la première. Des distincts n'existent qu'entre des variables nommées : sans nom, erreur
nom_dit(As, Libelle, V, Nom) :-
    findall(K, ( member(nom(V1, Ks), As), V1 == V, formes_du_nom(Ks, Fs), member(K, Fs) ), Ks0), list_to_set(Ks0, Ks1),
    (   member(Nom, Ks1), sub_atom(Libelle, _, _, _, Nom) -> true
    ;   Ks1 = [Nom|_] -> true
    ;   throw(error(existence_error(nom_de_la_variable, V), context(nom_dit/4, _)))
    ).
formes_du_nom(un(Ks), Ks) :- !.
formes_du_nom(Ks, Ks) :- must_be(list, Ks).

% version_union(+Compilation, -Union, -Coordination) : d'une compilation rendue par compiler/3, la compilation sur l'union et la
% coordination à appliquer après les étapes d'ensemble. compiler/3 ne change une ligne qu'en y laissant la note
% renforcee(coordination_de_classe) ou une raison de la coordination : seules ces lignes sont recompilées
version_union(C, Union, Coordination) :-
    C = compilation(N, L, _, _, _, _, Raisons, _),
    (   member(R, Raisons), marque_de_coordination(R)
    ->  compiler_sans_coordination(N, L, Union, Coordination)
    ;   Union = C, Coordination = aucune
    ).
marque_de_coordination(renforcee(coordination_de_classe)).
marque_de_coordination(portee_coordination_ambigue).
marque_de_coordination(coordination_sous_exception).
marque_de_coordination(coordination_figee).
marque_de_coordination(coordination_portee_comitative).
marque_de_coordination(partage_non_distribue).
marque_de_coordination(coordination_incomplete).
marque_de_coordination(coordination_non_analysee).
marque_de_coordination(coordination_sous_frequence).

% corriger_coordination(+Compilations0, +Coordinations, -Compilations) : la dernière étape d'ensemble qui change une suffisante (viennent
% ensuite FCR, puis le contrôle R3 : coordination, puis FCR, puis R3) : la coordination de
% chaque ligne, puis C8 et C9 une seconde fois sur les suffisantes changées (docs/RENFORCEMENT_SUFFISANTE.md, § 2, R6 : les
% corrections s'appliquent après un renforcement). Les raisons déjà acquises sur l'union restent : une ligne n'y gagne jamais
% « compilee » (une collision ou une divergence que le renforcement ferait disparaître est gardée). L'appelant contrôle
% ensuite les raisons finales (renforcement:controler_compilations/1), avant de rendre ou d'écrire la liste
corriger_coordination(Cs0, Coordinations, Cs) :-
    maplist(appliquer_coordination, Coordinations, Cs0, Cs1),
    (   memberchk(appliquer(renforcee(_), _), Coordinations)
    ->  fidelite:corriger_voisinage(Cs1, Cs2),
        maplist(ajouter_raisons_nouvelles, Cs1, Cs2, Cs)
    ;   Cs = Cs1
    ).
ajouter_raisons_nouvelles(compilation(N, L, T, S, Ne, _, Rs1, Fa), compilation(N, L, T, S, Ne, St, Rs2, Fa),
                          compilation(N, L, T, S, Ne, St, Rs, Fa)) :-
    subtract(Rs2, Rs1, Neuves), append(Rs1, Neuves, Rs).

% appliquer_coordination(+Coordination, +Compilation0, -Compilation) : ne touche que les lignes compilee et partielle (une
% ligne non prise en charge ou invalide ne change pas, sans note ni raison). R5 : la suffisante renforcée porte la note
% renforcee(coordination_de_classe) et ne change pas à elle seule le statut. Toute raison de la coordination (R3, incomplétude,
% « et » non analysé) rend la ligne partielle et s'ajoute, même à une ligne déjà partielle
appliquer_coordination(aucune, C, C).
appliquer_coordination(appliquer(Suffisante, Ra), C0, C) :-
    C0 = compilation(N, L, T, S0, Ne, St0, Rs0, Fa0),
    (   memberchk(St0, [compilee, partielle])
    ->  renforcer(Suffisante, N-L, T, S0, Fa0, S, Fa, Notes),
        ( Ra == [] -> St = St0 ; St = partielle ),
        append([Rs0, Notes, Ra], Rs),
        C = compilation(N, L, T, S, Ne, St, Rs, Fa)
    ;   C = C0
    ).

renforcer(inchangee, _, _, S, Fa, S, Fa, []).
renforcer(renforcee(F), Ligne, T, S0, _, requete(Id, F), Fa, [renforcee(coordination_de_classe)]) :-
    (   S0 = requete(Id, _), requetes:bien_formee(requete(Id, F), []) -> true
    ;   throw(error(coordination_mal_formee(Ligne, S0-F), context(appliquer_coordination/3, _)))
    ),
    famille(T, F, Fa).

% compiler_sans_garde_l11s(+N, +L, -Compilation) : INTERNE (non exporté ; appelé par fidelite:lever_verbes_seuls/3, qui décide B4 sur l'ensemble et ne
% l'appelle que pour une ligne qui vérifie B1 à B3 et n'a aucune collision). compiler/3 SANS la garde evenement_sans_participant(V) (L11s, lot 1),
% levée seulement si la suffisante est exactement evenement(v(V), Lemme) pour le verbe seul de la lecture (B3, fidelite:verbe_seul/3). Sans B4
% vérifié, ne jamais l'appeler : il lève la garde sans collision. R3 (renforcement:controler_raisons/1) vaut aussi pour ce chemin.
compiler_sans_garde_l11s(N, L, Compilation) :-
    compiler_brute(N, L, [l11s], C0),
    necessaire_separee:affiner_compilation(C0, C1),
    separer_coordination(C1, Compilation, _),      % sur l'union, comme les lignes de l'ensemble : corriger_coordination/3 applique
    Compilation = compilation(_, _, _, _, _, _, Raisons, _),
    renforcement:controler_raisons(Raisons).

% une récupération du lot 1 n'est tracée (note recuperee(_)) que sur une ligne qui devient compilee : toute autre garde les reste, sans trace
retirer_recuperations(compilee, Rs, Rs) :- !.
retirer_recuperations(_, Rs0, Rs) :- fidelite:sans_recuperation(Rs0, Rs).

% compiler_brute(+N, +L, -Compilation) : la compilation sans la séparation de Nec (F-5 (a)), sans garde levée
compiler_brute(N, L, C) :- compiler_brute(N, L, [], C).

% compiler_brute(+N, +L, +Levees, -Compilation) : Levees = [] ou [l11s] (lot 1) ; les notes recuperee(_) d'une ligne qui n'est pas compilee sont
% retirées ; la compilation est sur l'union des classes, et un marqueur coordination(C) suit les raisons s'il y a une coordination à appliquer
compiler_brute(N, L, Levees, compilation(N, L, Type, Suff, Nec, Statut, Raisons, Famille)) :-
    compiler_brute_(N, L, Levees, compilation(N, L, Type, Suff, Nec, Statut, Raisons0, Famille)),
    retirer_recuperations(Statut, Raisons0, Raisons).

compiler_brute_(N, L, Levees, compilation(N, L, Type, Suff, Nec, Statut, Raisons, Famille)) :-
    controler_morphologie,                                  % R5 : pas de lecture sans morphologie
    ( definitions:type_libelle(N, Type0) -> true ; Type0 = inconnu ),
    b_setval(definitions_langue, L),
    b_setval(gardes_levees, Levees),                        % lot 1 : [] ou [l11s] (compiler_sans_garde_l11s/3)
    (   pas_pris_en_charge(N, Type0, R)
    ->  Type = Type0, Suff = aucune, Nec = aucune, Statut = non_prise_en_charge, Raisons1 = [R], Famille = Type0-aucune,
        Coordination = aucune
    ;   catch(compiler_(N, L, Type0, Type, F, Fn, Rs000), E, ( Rs000 = [exception(E)], F = aucune, Type = Type0 ))
    ->  extraire_coordination(Rs000, Coordination, Rs00),
        partition(est_nouvelle, Rs00, Nv0, Rs0),             % les raisons des corrections conservatrices
        (   F == sans_mot_de_genre                              % G2 : ni invalide ni un échec : aucune requête
        ->  Suff = aucune, Nec = aucune, Statut = non_prise_en_charge, Raisons1 = [genre_sans_mot_de_genre], Famille = Type-aucune
        ;   F == aucune -> Suff = aucune, Nec = aucune, Statut = invalide, Raisons1 = Rs0, Famille = Type-aucune
        ;   S0 = requete(N, F), N0 = requete(N, Fn),
            requetes:bien_formee(S0, Es), requetes:bien_formee(N0, Esn),
            append([Es, Esn], Ef),
            Famille0 = Type,
            decision_de_statut(Ef, Rs0, Decision),
            (   Decision == invalide -> Statut = invalide, append(Rs0, [mal_formee(Ef)], Raisons1), Suff = S0, Nec = N0
            ;   Decision == non_prise_en_charge -> Statut = non_prise_en_charge, Raisons1 = Rs0, Suff = S0, Nec = N0
            ;   Decision == corriger                                         % compilee jusqu'ici : les corrections conservatrices
            ->  corrections_conservatrices(N, L, Type, F, Nv0, Nv),
                statut_apres_corrections(Nv, Rs0, Statut, Raisons1),
                (   Statut == non_prise_en_charge -> Suff = aucune, Nec = aucune        % C7 : jamais une requête
                ;   Suff = S0, Nec = N0
                )
            ;   Statut = partielle, Raisons1 = Rs0, Suff = S0, Nec = N0
            ),
            (   Suff == aucune -> Famille = Famille0-aucune ; famille(Type, F, Famille) )
        )
    ;   Type = Type0, Suff = aucune, Nec = aucune, Statut = invalide, Raisons1 = [echec], Famille = Type0-aucune,
        Coordination = aucune
    ),
    (   Coordination == aucune -> Raisons = Raisons1 ; append(Raisons1, [coordination(Coordination)], Raisons) ).

extraire_coordination(Rs0, Coordination, Rs) :-
    (   select(coordination(Coordination), Rs0, Rs) -> true ; Coordination = aucune, Rs = Rs0 ).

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
% genre(W) dit ce qu'EST l'œuvre, le sujet du genre dit ce qu'elle MONTRE et le noyau n'a pas d'atome pour cela : seuls les mots de genre
% (atome_de_genre/3, G1) sont dans la suffisante ; la nécessaire reste l'ancienne disjonction de tous les mots, plus faible (G3) ; sans aucun
% mot de genre, pas de requête (G2 : F = sans_mot_de_genre, décidé par compiler_brute_/4)
compiler_(N, L, genre, genre, F, Fn, Rs) :- !,
    definitions:definition(N, L, def(_, Ex, _, _, _)),
    findall(U, ( member(un_de(As), Ex), member(A, As), member(U, A) ), Us),
    findall(Ga, ( member(U, Us), atome_de_genre(L, U, Ga) ), Gs0), sort(Gs0, Gs),
    findall(genre(W), ( member(U, Us), ( U = genre(W) ; U = mot(W) ) ), Gn0), sort(Gn0, Gn),
    (   Gs == [] -> F = sans_mot_de_genre, Fn = aucune, Rs = []
    ;   ou_ou_un(Gs, Fs),
        (   coordination_classes:coordination_classes_active -> coordination_de_genre(N, L, Ex, Fs, Coordination) ; Coordination = [] ),
        (   Coordination == sans_mot_de_genre -> F = sans_mot_de_genre, Fn = aucune, Rs = []          % G5 : G2
        ;   F = Fs, ou_ou_un(Gn, Fn),
            % C3 (G4, critère inchangé, sans les composés) : tout autre mot plein (ou nom) est une condition de figuration (le sujet du
            % genre, « portraits of Christ ») que genre/1 n'exprime pas
            garde(c3, ( member(U, Us), \+ unite_de_genre(U) ), sujet_du_genre_non_representable, Rc3),
            append(Rc3, Coordination, Rs)
        )
    ).
compiler_(N, L, scene, scene, F, Fn, Rs) :- !,
    partie(N, L, Net, Ph), graphe(N, L, Net, Ph, Fs),
    graphe_requete(Fs, Ph, all, Cs0, Ra0),
    heritage(N, L, Cs0, Cs1, Ct), liens_apres_heritage(Cs0, Ct, Rh),
    aspects(N, L, Gs, Rg), append(Cs1, Gs, Cs),
    Cs \== [], et_ou_un(Cs, F), necessaire(Ct, Fn), mots_non_couverts(L, Ph, Cs1, Rm),
    couverture_etendue(L, Ph, Cs1, etendu, Rx),
    parentheses_non_lues(N, L, Rp),
    verbe_seul_leve(N, L, F, Ra0, Ra, Rv),
    append([Ra, Rh, Rm, Rg, Rp, Rx, Rv], Rs).
compiler_(N, L, classe, classe, F, Fn, Rs) :- !,
    partie(N, L, Net, Ph), graphe(N, L, Net, Ph, Fs),
    definitions:mots(Ph, Ws0), definitions:defini(Ws0, Ws), definitions:segments_complets(L, Ws, Ss),
    % une alternative : (Cs-Ct)-Ra-S, les conditions émises, la forme à toutes les clés de l'ancêtre (heritage/5), les
    % raisons et le segment
    findall((Cs1-Ct)-Ra-S, ( member(S, Ss), debuts_du_segment(S, Ds), graphe_requete(Fs, Ph, debuts(Ds), Cs0, Ra0), Cs0 \== [],
                       heritage(N, L, Cs0, Cs1, Ct), liens_apres_heritage(Cs0, Ct, Rh), append(Ra0, Rh, Ra) ), Alts0),
    Alts0 \== [], tete_partagee_a_droite(L, Alts0, Alts),
    findall(Fa, ( member((Cs-_)-_-_, Alts), et_ou_un(Cs, Fa) ), Fas), ou_ou_un(Fas, F0),
    aspects(N, L, Gs, Rg), avec_aspects(F0, Gs, F),
    (   coordination_classes:coordination_classes_active
    ->  coordination_de_classe(N-L, Net, Ph, Ws0, Ws, Ss, Alts, Gs, F, Coordination)
    ;   Coordination = []
    ),
    parentheses_non_lues(N, L, Rp),
    findall(Fn1, ( member((_-Ct)-_-_, Alts), necessaire(Ct, Fn1) ), Fns), ou_ou_un(Fns, Fn),
    findall(R, ( member(_-Ra-_, Alts), member(R, Ra) ), Rs00),
    verbe_seul_leve(N, L, F, Rs00, Rs0, Rv),                        % L11s (lot 1) : un libellé qui est un seul verbe se range aussi en classe
    findall(R, ( member((Cs-_)-_-S, Alts), mots_non_couverts(L, [phrase(S)], Cs, Rm), member(R, Rm) ), Rs1),
    % C2 : la couverture de tout mot alphabétique, quelle que soit son étiquette ; un segment sans condition (écarté de l'union)
    % ne couvre aucun de ses mots
    findall(R, ( member((Cs-_)-_-S, Alts), couverture_etendue(L, [phrase(S)], Ph, Cs, etendu, Rx0), member(R, Rx0) ), Rs3),
    findall(R, ( member(S, Ss), \+ ( member(_-_-S2, Alts), S2 == S ), couverture_etendue(L, [phrase(S)], Ph, [], tous, Rx1), member(R, Rx1) ), Rs4),
    % C1 : une union dont la fonction (énumération, alternative) n'est pas reconnue
    findall(S, member(S, Ss), SsTous),
    (   F0 = ou(_) -> garde(c1, fidelite:union_non_resolue(N, L, SsTous, Termes), coordination_non_resolue(Termes), Rc1) ; Rc1 = [] ),
    % C5 : le contexte avant le dernier « : » n'est abandonné que si le terme défini en est un hyponyme
    garde(c5, fidelite:contexte_coupe(L, Ws0, SsTous), contexte_coupe, Rc5),
    append([Rs0, Rs1, Rg, Rp, Rs3, Rs4, Rc1, Rc5, Rv], Rs2), sort(Rs2, Rs5),
    append(Rs5, Coordination, Rs).

avec_aspects(F0, [], F0) :- !.
avec_aspects(F0, Gs, et([F0|Gs])).

% --- La coordination des classes et des genres (D1, étape 0 ; docs/preuves/COORDINATION_DE_CLASSE.md) -------------------
%
% La suffisante d'union reste la requête des gardes ; la coordination à appliquer est rendue comme un marqueur
% coordination(C) parmi les raisons de compiler_/7 (extraire_coordination/3) : [] sans changement.

% coordination_de_classe(+Ligne, +Texte, +Phrases, +Mots, +Definis, +Segments, +Alternatives, +Aspects, +SuffisanteUnion,
% -Marqueur) : Segments, les segments distribués (un à un ceux que numérote definitions:analyser_coordination/5) ;
% Alternatives, les (Cs-Ct)-Raisons-Segment lues : la suffisante se tire de Cs, les conditions émises (E-H), comme
% l'union qu'elle remplace ; Ct ne sert qu'à la nécessaire et n'entre pas ici
coordination_de_classe(N-L, Net, Ph, Ms, Ws, Ss, Alts, Gs, F, Marqueur) :-
    definitions:analyser_coordination(L, Ms, Ws, Conjonction, Ra0),
    findall(I-Fa, ( member((Cs-_)-_-S, Alts), nth1(I, Ss, S0), S0 == S, et_ou_un(Cs, Fa) ), Paires),
    conditions_distribuees(Conjonction, N-L, Net, Ph, Ms, Ws, Ss, Paires, Distribues, Ra2),
    suffisante_de_classe(Conjonction, Paires, Distribues, Gs, F, Suffisante, Ra1),
    append(Ra1, Ra2, Ra3),
    marqueur(Suffisante, Ra0, Ra3, Marqueur).

% A19 : la lecture distribuée d'un dépendant placé hors de l'étendue d'une coordination (definitions:dependants_partages/5).
% conditions_distribuees(+Conjonction, +Ligne, +Texte, +Phrases, +Mots, +Definis, +Segments, +Paires, -Distribues, -Raisons) :
% Distribues, J-Formule : la formule du terme de segment J avec ce que le dépendant lui apporte ; Raisons,
% [partage_non_distribue] quand A20 b) a refusé un partage (A22, D2), sinon []
conditions_distribuees(aucune, _, _, _, _, _, _, _, [], []) :- !.
conditions_distribuees(Conjonction, N-L, Net, Ph, Ms, Ws, Ss, Paires, Distribues, Raisons) :-
    definitions:dependants_partages(L, Ms, Ws, Partages, Bloques),
    ( Bloques == [] -> Raisons = [] ; Raisons = [partage_non_distribue] ),
    termes_de_la_conjonction(Conjonction, Termes),
    definitions:segments_de_base(Ws, Sb),                  % un à un ceux de Ss, sans les mots repris d'un autre segment
    findall(J, member(partage(J, _, _, _), Partages), Js0), sort(Js0, Js),
    findall(J-F, ( member(J, Js), memberchk([J|Sous], Termes),
                   formule_distribuee([J|Sous], Partages, N-L, Net, Ph, Ms, Ss, Sb, Paires, F) ), Distribues).

termes_de_la_conjonction(conjonction(Termes, _), Termes).
termes_de_la_conjonction(juxtaposition(Groupes, _), Termes) :- append(Groupes, Termes).

% la formule d'un terme (les segments [J|Sous], J celui du conjoint) avec les dépendants qu'il reçoit. Seul ce que le
% dépendant apporte est ajouté (A22, C1) : le terme est repris tel qu'il est compilé, sans relecture de ses noms. Dans un
% terme d'un seul segment, l'apport suit le terme. Dans un terme à plusieurs alternatives (A22, C2), la condition est posée
% sur le terme de chaque alternative : un dépendant reçu d'un autre terme, et ce que la compilation lit, sur le segment J,
% d'un dépendant que le terme porte lui-même (le porteur est dans le segment J) ; ce qu'elle ne lit pas de ce dernier est
% posé à côté du terme (A23, 6). Un terme dont le segment J n'a pas de condition lue ne reçoit rien. Ss, les segments dont
% les alternatives sont lues ; Sb, les mêmes sans les mots repris d'un autre segment (la reprise du contexte partagé)
formule_distribuee([J|Sous], Partages, N-L, Net, Ph, Ms, Ss, Sb, Paires, Formule) :-
    memberchk(J-FJ, Paires),
    findall(I-F, ( member(I, [J|Sous]), memberchk(I-F, Paires) ), Branches0),
    findall(D-C, member(partage(J, C, D, _), Partages), DCs0), sort(DCs0, DCs1), un_conjoint_par_dependant(DCs1, DCs),
    atomes_de(FJ, AtomesJ),
    graphe(N, L, Net, Ph, Fs), identites_dites(Ph, Fs, Dites),
    (   Branches0 = [_]                                     % un seul segment lu : tous les dépendants, d'une seule lecture
    ->  apport(DCs, J, Partages, N-L, Net, Ph, Ms, Ss, Paires, A, _, _),
        exclude(deja_dit(AtomesJ), A, Neufs),
        append(AtomesJ, Neufs, Reunis), sans_distinctions_dites(Dites, Reunis, Tous), et_ou_un(Tous, Formule)
    ;   partition(porte_par_le_terme(J, Ms, Ss), DCs, Portes, Recus),
        apport(Portes, J, Partages, N-L, Net, Ph, Ms, Ss, Paires, Ap, _, _),
        exclude(deja_dit(AtomesJ), Ap, NonLus),
        % un dépendant à la fois : chacun a ses mots, et une alternative peut être l'un d'eux sans rien dire des autres
        foldl(recu_dans_les_alternatives(J, Partages, N-L, Net, Ph, Ms, Ss, Sb, Paires, Dites), Recus, Branches0, Branches1),
        foldl(porte_dans_les_alternatives(J, Partages, N-L, Net, Ph, Ms, Ss, Sb, AtomesJ, Dites), Portes, Branches1, Branches),
        pairs_values(Branches, Alternatives),
        ou_ou_un(Alternatives, F0),
        (   NonLus == [] -> Formule = F0
        ;   atomes_de(F0, A0), append(A0, NonLus, Reunis), sans_distinctions_dites(Dites, Reunis, Tous), et_ou_un(Tous, Formule) )
    ).

% un dépendant reçu d'un autre terme (D-C), posé sur chaque alternative Segment-Formule
recu_dans_les_alternatives(J, Partages, N-L, Net, Ph, Ms, Ss, Sb, Paires, Dites, D-C, Bs0, Bs) :-
    apport([D-C], J, Partages, N-L, Net, Ph, Ms, Ss, Paires, A, Cibles, Ids),
    maplist(recu_dans_l_alternative(A, Cibles, Ids, Ms, Sb, Dites), Bs0, Bs).
recu_dans_l_alternative(A, Cibles, Ids, Ms, Sb, Dites, I-F0, I-F) :- branche_distribuee(Dites, A, Cibles, Ids, Ms, Sb, I-F0, F).

% un dépendant que le terme porte lui-même : ce que la compilation en lit est posé sur les autres alternatives
porte_dans_les_alternatives(J, Partages, N-L, Net, Ph, Ms, Ss, Sb, AtomesJ, Dites, D-C, Bs0, Bs) :-
    lu_du_porteur([D-C], J, Partages, N-L, Net, Ph, Ms, Ss, AtomesJ, Lus, Cibles, Ids),
    maplist(porte_dans_l_alternative(Lus, Cibles, Ids, Ms, Sb, Dites), Bs0, Bs).
% une alternative qui est le dépendant ou le contient, ou qui n'a ni le conjoint ni un référent unique, reste telle quelle
porte_dans_l_alternative(Lus, Cibles, Ids, Ms, Sb, Dites, I-F0, I-F) :-
    requetes:variables(F0, Vs),
    (   \+ segment_avec(Sb, I, Ids),
        ( member(C, Cibles), memberchk(C, Vs) -> true ; referent_du_segment(Ms, Sb, I, Vs, _) )
    ->  branche_distribuee(Dites, Lus, Cibles, Ids, Ms, Sb, I-F0, F)
    ;   F = F0
    ).

porte_par_le_terme(J, Ms, Ss, D-_) :- memberchk(mot(D, _, _, _, _, H, _, _, _), Ms), definitions:segment_du_mot(Ss, H, J).

% apport(+Rattachements, +J, +Partages, +Ligne, ..., -Atomes, -Cibles, -Ids) : ce que les dépendants des Rattachements (D-C),
% dont les mots sont Ids, apportent aux conjoints C (leurs variables, Cibles), lu comme le lecteur des textes le lirait si le dépendant était
% rattaché à son conjoint (l'analyse est modifiée sur ce seul rattachement). C'est la différence avec la lecture du seul
% segment J par le même lecteur, sans ce qui décrit le dépendant : ni le conjoint ni ses noms ne sont relus. Les noms
% que le dépendant apporte prennent les listes de la compilation
apport([], _, _, _, _, _, _, _, _, [], [], []) :- !.
apport(DCs, J, Partages, N-L, Net, Ph, Ms, Ss, Paires, Atomes, Cibles, Ids) :-
    rattacher(DCs, Ph, PhJ),
    mots_et_cibles(DCs, J, Partages, Ms, Cibles, Ids, Ds1),
    nth1(J, Ss, S), debuts_du_segment(S, Ds0), append(Ds0, Ds1, Ds),
    graphe(N, L, Net, PhJ, FsJ), graphe_requete(FsJ, PhJ, debuts(Ds), Cs, _),
    conditions_liees(Cs, Cibles, As0),
    graphe(N, L, Net, Ph, Fs), graphe_requete(Fs, Ph, debuts(Ds0), Cs0, _),
    exclude(decrit_un_mot(Ids), Cs0, Conjoint),
    exclude(deja_dit(Conjoint), As0, As1),
    maplist(avec_les_noms_compiles(Paires), As1, As2), list_to_set(As2, Atomes).

% les mots des dépendants (Ids), leurs débuts, et les variables des conjoints qui les reçoivent (Cibles)
mots_et_cibles(DCs, J, Partages, Ms, Cibles, Ids, Debuts) :-
    findall(I, ( member(D-_, DCs), member(partage(J, _, D, Is), Partages), member(I, Is) ), Ids0), sort(Ids0, Ids),
    findall(X, ( member(I, Ids), memberchk(mot(I, _, _, _, _, _, _, X, _), Ms) ), Debuts),
    findall(v(E), ( member(_-C, DCs), atomic_list_concat([e, 1, C], '_', E) ), Cibles0), sort(Cibles0, Cibles).

% les conditions liées à l'une des variables
conditions_liees(Cs, Vars, As) :-
    findall(A, ( member(V, Vars), atteint(Cs, [V], [V], Composante), member(A, Cs), atome_dans(A, Composante) ), As).

% lu_du_porteur(+Rattachements, +J, +Partages, +Ligne, ..., +AtomesJ, -Lus, -Cibles, -Ids) : des conditions du terme de segment
% J (AtomesJ), celles que la compilation lit des dépendants que ce segment porte lui-même : les conditions liées au
% conjoint que la lecture du segment n'a plus quand ces dépendants sont détachés et leurs mots retirés
lu_du_porteur([], _, _, _, _, _, _, _, _, [], [], []) :- !.
lu_du_porteur(DCs, J, Partages, N-L, Net, Ph, Ms, Ss, AtomesJ, Lus, Cibles, Ids) :-
    mots_et_cibles(DCs, J, Partages, Ms, Cibles, Ids, Ds1),
    nth1(J, Ss, S), debuts_du_segment(S, Ds0), subtract(Ds0, Ds1, Ds),
    graphe(N, L, Net, Ph, Fs), graphe_requete(Fs, Ph, debuts(Ds0), Cs, _),
    conditions_liees(Cs, Cibles, As0),
    findall(D-0, member(D-_, DCs), Detaches), rattacher(Detaches, Ph, Ph0),
    graphe(N, L, Net, Ph0, Fs0), graphe_requete(Fs0, Ph0, debuts(Ds), Sans, _),
    exclude(deja_dit(Sans), As0, Apportes),
    include(deja_dit(Apportes), AtomesJ, Lus).

% une des variables de l'atome est celle d'un des mots Ids
decrit_un_mot(Ids, A) :-
    requetes:variables(A, Vs), member(v(Nom), Vs), atomic_list_concat(Parties, '_', Nom), last(Parties, P),
    atom_number(P, I), memberchk(I, Ids), !.

% l'atome est déjà dit : le même, ou un nom de la même entité dont la liste recoupe la sienne (une liste plus courte
% restreindrait le nom compilé)
deja_dit(Atomes, A) :-
    (   memberchk(A, Atomes) -> true
    ;   A = nom(V, Ks), member(nom(V1, Ks1), Atomes), V1 == V, intersection(Ks, Ks1, [_|_]) -> true
    ).

% un nom apporté par le dépendant : la liste que la compilation donne à la même entité (noms d'un même individu compris)
avec_les_noms_compiles(Paires, nom(V, Ks), nom(V, Kc)) :- !,
    findall(K, ( member(_-F, Paires), atomes_de(F, As), member(nom(V1, Ks1), As), V1 == V, intersection(Ks, Ks1, [_|_]),
                 member(K, Ks1) ), Compiles),
    (   Compiles == [] -> Kc = Ks ; list_to_set(Compiles, Kc) ).
avec_les_noms_compiles(_, A, A).

% branche_distribuee(+Dites, +Apport, +Cibles, +Ids, +Mots, +Segments, +I-Formule, -Branche) : l'alternative du segment I avec
% l'apport. Une alternative qui ne parle pas du conjoint (un segment rattaché sous lui) reçoit l'apport sur son propre
% référent, le mot de tête de son segment. L'apport est posé tel quel à côté d'elle quand le segment contient des mots du
% dépendant (l'alternative est alors le dépendant lui-même, ou le contient) ou faute d'un référent unique. Segments : ceux
% de definitions:segments_de_base/2 ; un mot du dépendant repris d'un autre segment n'en fait pas partie
branche_distribuee(Dites, Apport, Cibles, Ids, Ms, Ss, I-F, Branche) :-
    requetes:variables(F, Vs),
    (   Apport == [] -> A = []
    ;   member(C, Cibles), memberchk(C, Vs) -> A = Apport
    ;   \+ segment_avec(Ss, I, Ids), referent_du_segment(Ms, Ss, I, Vs, R)
    ->  findall(C1-R, member(C1, Cibles), Renommages),
        maplist(renommer_terme(Renommages), Apport, A)
    ;   A = Apport
    ),
    atomes_de(F, Atomes), exclude(deja_dit(Atomes), A, Neufs),
    (   Neufs == [] -> Branche = F
    ;   append(Atomes, Neufs, Reunis), sans_distinctions_dites(Dites, Reunis, Tous), et_ou_un(Tous, Branche) ).

segment_avec(Ss, I, Ids) :- nth1(I, Ss, S), member(mot(M, _, _, _, _, _, _, _, _), S), memberchk(M, Ids), !.

% la variable du mot de tête du segment I (un mot dont la tête est hors du segment), s'il n'y en a qu'une parmi Vs et si c'est
% un référent : celle d'un verbe de tête (v_…, « où l'on saute… ») est un événement (requetes:sorte/3), sur lequel rien de ce
% que porte un référent ne peut se poser (formule à deux sortes). Faute de référent, le dépendant reçu est posé tel quel
referent_du_segment(Ms, Ss, I, Vs, R) :-
    nth1(I, Ss, S),
    findall(M, member(mot(M, _, _, _, _, _, _, _, _), S), Is),
    findall(v(E), ( member(M, Is), memberchk(mot(M, _, _, Categorie, _, H, _, _, _), Ms), Categorie \== 'PUNCT',
                    \+ memberchk(H, Is), member(Prefixe, [e, v]), atomic_list_concat([Prefixe, 1, M], '_', E),
                    memberchk(v(E), Vs) ), Referents0),
    sort(Referents0, [R]),
    R = v(Nom), sub_atom(Nom, 0, _, _, 'e_').

atomes_de(et(As), As) :- !.
atomes_de(A, [A]).

% un dépendant d'un terme à deux conjoints dans le même segment est rattaché au premier
un_conjoint_par_dependant([], []).
un_conjoint_par_dependant([D-C|DCs], [D-C|R]) :- exclude(du_dependant(D), DCs, DCs1), un_conjoint_par_dependant(DCs1, R).
du_dependant(D, D0-_) :- D0 == D.

% le rattachement de chaque dépendant D au conjoint C, dans la première phrase (un libellé n'en a qu'une)
rattacher(DCs, [phrase(Ms)|Ph], [phrase(Ms1)|Ph]) :- maplist(rattache(DCs), Ms, Ms1).
rattache(DCs, mot(I, F, Lm, C, Tr, H, R, D, Fin), mot(I, F, Lm, C, Tr, H1, R, D, Fin)) :-
    ( memberchk(I-H0, DCs) -> H1 = H0 ; H1 = H ).

% un atome dont toutes les variables (au moins une) sont dans la composante
atome_dans(A, Composante) :- requetes:variables(A, Vs), Vs \== [], subtract(Vs, Composante, []).

% le marqueur de ce qui s'applique après les étapes d'ensemble : [] quand rien ne change
marqueur(Suffisante, Ra0, Ra1, Marqueur) :-
    append(Ra0, Ra1, Ra2), sort(Ra2, Ra),
    (   Suffisante == inchangee, Ra == [] -> Marqueur = [] ; Marqueur = [coordination(appliquer(Suffisante, Ra))] ).

% Paires : numéro de segment - sa formule. Un terme dont aucun segment n'a de condition ne peut pas être exigé : la
% conjonction lue n'est alors pas celle de la liste (coordination_incomplete), et avec moins de deux termes rien ne s'exige
suffisante_de_classe(aucune, _, _, _, _, inchangee, []).
suffisante_de_classe(conjonction(Termes, Hors), Paires, Distribues, Gs, F, Suffisante, Ra) :-
    termes_lus(Termes, Paires, Lus),
    length(Termes, Nt), length(Lus, Nl),
    (   Nl < Nt -> Ra = [coordination_incomplete] ; Ra = [] ),
    (   Lus = [_, _|_]
    ->  maplist(formule_du_terme(Distribues), Lus, Ts0),
        termes_separes(Ts0, Ts),
        formules_des_segments(Hors, Paires, Fh),
        (   Fh == [] -> F0 = et(Ts) ; ou_ou_un([et(Ts)|Fh], F0) ),
        avec_aspects(F0, Gs, Fr),
        ( Fr == F -> Suffisante = inchangee ; Suffisante = renforcee(Fr) )
    ;   Suffisante = inchangee
    ).
% A16 : une juxtaposition de coordinations est la disjonction de leurs conjonctions (et des segments juxtaposés) ; rien ne
% change si aucune n'a deux termes lus
suffisante_de_classe(juxtaposition(Groupes, Hors), Paires, Distribues, Gs, F, Suffisante, Ra) :-
    findall(G, ( member(Termes, Groupes), termes_lus(Termes, Paires, G), G \== [] ), Lus),
    append(Groupes, Tous), append(Lus, TousLus), length(Tous, Nt), length(TousLus, Nl),
    (   Nl < Nt -> Ra = [coordination_incomplete] ; Ra = [] ),
    (   once(member([_, _|_], Lus))
    ->  maplist(maplist(formule_du_terme(Distribues)), Lus, Tss0),
        append(Tss0, Ts0), termes_separes(Ts0, Ts), decouper(Tss0, Ts, Tss),
        maplist(et_ou_un, Tss, Conjonctions),
        formules_des_segments(Hors, Paires, Fh),
        append(Conjonctions, Fh, Alternatives),
        ou_ou_un(Alternatives, F0),
        avec_aspects(F0, Gs, Fr),
        ( Fr == F -> Suffisante = inchangee ; Suffisante = renforcee(Fr) )
    ;   Suffisante = inchangee
    ).
formules_des_segments(Is, Paires, Fs) :- findall(F, ( member(I, Is), memberchk(I-F, Paires) ), Fs).

% les termes qui ont des conditions : J-Formules, J le segment du terme
termes_lus(Termes, Paires, Lus) :-
    findall(J-Fas, ( member(T, Termes), T = [J|_], formules_des_segments(T, Paires, Fas), Fas \== [] ), Lus).

% un terme : ses alternatives, ou sa formule avec ce que le dépendant distribué lui apporte (A19)
formule_du_terme(Distribues, J-Fas, Formule) :-
    (   memberchk(J-F, Distribues) -> Formule = F ; ou_ou_un(Fas, Formule) ).

% la liste Ts découpée selon les longueurs des listes modèles
decouper([], [], []).
decouper([M|Ms], Ts, [G|Gs]) :- same_length(M, G), append(G, Reste, Ts), decouper(Ms, Reste, Gs).

% deux termes d'une coordination sont deux référents, ni identiques ni distincts : une variable que la reprise d'un contexte
% partagé mettrait dans les deux est renommée dans le second (la personne héritée, v(personne), est la même pour tous)
termes_separes([], []).
termes_separes([T|Ts], Sortie) :- requetes:variables(T, Vs), termes_separes_(Ts, Vs, 2, Ts1), Sortie = [T|Ts1].
termes_separes_([], _, _, []).
termes_separes_([T0|Ts0], Vues, I, [T|Ts]) :-
    requetes:variables(T0, Vs),
    findall(V-V1, ( member(V, Vs), V = v(Nom), Nom \== personne, memberchk(V, Vues), format(atom(Nom1), "~w_t~w", [Nom, I]), V1 = v(Nom1) ), Renommages),
    renommer_terme(Renommages, T0, T),
    requetes:variables(T, Vs1), append(Vues, Vs1, Vues1), I1 is I + 1,
    termes_separes_(Ts0, Vues1, I1, Ts).
renommer_terme([], T, T) :- !.
renommer_terme(Rn, v(N), V) :- !, ( memberchk(v(N)-V1, Rn) -> V = V1 ; V = v(N) ).
renommer_terme(Rn, T, T1) :- compound(T), !, T =.. [F|As], maplist(renommer_terme(Rn), As, As1), T1 =.. [F|As1].
renommer_terme(_, T, T).

% le genre : la suffisante d'union est la disjonction des mots de genre (G1) ; les termes d'une coordination sont exigés, comme
% les groupes de la définition (les seules alternatives dont tous les mots sont de genre). Un genre dont la définition a des
% unités hors des termes (aspects, parenthèses, héritage) est entièrement hors domaine (A11). Marqueur : [] (rien à changer),
% [coordination(appliquer(Suffisante, Raisons))], ou sans_mot_de_genre (G5 : G2)
coordination_de_genre(N, L, Ex, F, Marqueur) :-
    (   definitions:genre_hors_domaine(N, L)
    ->  Marqueur = []
    ;   libelles_lus:partie(N, L, 1, _, _, _, Ph), definitions:mots(Ph, Ms),
        definitions:analyser_coordination(L, Ms, Ms, Conjonction, Ra0),
        suffisante_de_genre(Conjonction, N-L, Ex, F, Suffisante, Ra1),
        (   Suffisante == sans_mot_de_genre -> Marqueur = sans_mot_de_genre
        ;   marqueur(Suffisante, Ra0, Ra1, Marqueur) )
    ).

% suffisante_de_genre(+Conjonction, +Ligne, +Exigences, +SuffisanteUnion, -Suffisante, -Raisons) : Suffisante, inchangee |
% renforcee(Formule) | sans_mot_de_genre (G5). On ne laisse jamais tomber un terme exigé en gardant les autres : un terme sans
% alternative dicible (ou sans lecture) rend sa conjonction indicible
suffisante_de_genre(aucune, _, _, _, inchangee, []).
suffisante_de_genre(conjonction(Termes, _), N-L, Ex, F, Suffisante, Ra) :-
    definitions:groupes_de_la_partie_propre(N, L, genre, Union, Groupes),
    (   Groupes == Ex -> true
    ;   throw(error(definition_incoherente(N-L, Ex), context(suffisante_de_genre/6, _)))
    ),
    length(Termes, Nt), length(Groupes, K),
    maplist(genres_du_groupe(L), Groupes, Fss),
    (   ( K < Nt ; memberchk([], Fss) )                  % un groupe exigé sans alternative dicible, ou un terme sans lecture
    ->  Suffisante = sans_mot_de_genre, Ra = []
    ;   Groupes \== Union
    ->  maplist(ou_ou_un, Fss, Ts),
        ( et(Ts) == F -> Suffisante = inchangee ; Suffisante = renforcee(et(Ts)) ),
        Ra = []
    ;   Suffisante = inchangee, Ra = [coordination_incomplete]
    ).
% A16 : la disjonction des conjonctions des coordinations juxtaposées, et des segments juxtaposés qui ont des mots de genre (la même
% règle d'alternative dicible) ; G5 : une conjonction dont un terme n'a pas d'alternative dicible disparaît de la disjonction (la coordination est alors
% incomplète) ; s'il ne reste rien, G2
suffisante_de_genre(juxtaposition(Juxtaposees0, Hors), N-L, Ex, F, Suffisante, Ra) :-
    definitions:groupes_de_la_partie_propre(N, L, genre, Union, Groupes),
    (   Groupes == Ex -> true
    ;   throw(error(definition_incoherente(N-L, Ex), context(suffisante_de_genre/6, _)))
    ),
    libelles_lus:partie(N, L, 1, _, _, _, Ph),
    definitions:alternatives_par_segment(genre, L, Ph, _, _, Paires),
    maplist(termes_en_formules(L, Paires), Juxtaposees0, Fsss),
    formules_des_segments(L, Paires, Hors, Fj),
    disjonction_de_juxtaposition(Fsss, Fj, Alternatives, Perdue),
    (   Alternatives == [] -> Suffisante = sans_mot_de_genre, Ra = []
    ;   Perdue == false, Groupes == Union -> Suffisante = inchangee, Ra = [coordination_incomplete]
    ;   ou_ou_un(Alternatives, Fr),
        ( Fr == F -> Suffisante = inchangee ; Suffisante = renforcee(Fr) ),
        ( Perdue == true -> Ra = [coordination_incomplete] ; Ra = [] )
    ).

% termes_en_formules(+L, +Paires, +Termes, -Fss) : une coordination : la liste, terme par terme (liste de numéros de segments), des formules
% de ses alternatives dicibles ([] : le terme n'en a pas)
termes_en_formules(L, Paires, Termes, Fss) :- maplist(formules_des_segments(L, Paires), Termes, Fss).
formules_des_segments(L, Paires, Segments, Fs) :-
    findall(A, ( member(I, Segments), memberchk(I-A, Paires) ), Alts),
    genres_du_groupe(L, un_de(Alts), Fs).

% disjonction_de_juxtaposition(+Coordinations, +Hors, -Alternatives, -Perdue) : pur. Coordinations : pour chaque coordination, les
% formules de ses termes ; Hors : les formules des segments hors des coordinations. Alternatives : la conjonction des coordinations
% dont tous les termes ont une alternative dicible, puis Hors ; Perdue : true si une conjonction a disparu
disjonction_de_juxtaposition(Coordinations, Hors, Alternatives, Perdue) :-
    partition([Fss]>>memberchk([], Fss), Coordinations, Perdues, Gardees),
    maplist([Fss, C]>>( maplist(ou_ou_un, Fss, Ts), et_ou_un(Ts, C) ), Gardees, Conjonctions),
    append(Conjonctions, Hors, Alternatives),
    ( Perdues == [] -> Perdue = false ; Perdue = true ).

% les alternatives d'un groupe : chacune, la conjonction de ses mots de genre. Une alternative n'est dicible que si TOUS ses mots sont de
% genre (G5 : sinon la conjonction des seuls mots de genre n'impliquerait plus l'ancienne) ; les noms propres ne sont pas des mots
genres_du_groupe(L, un_de(As), Fs) :-
    findall(F, ( member(A, As), \+ mot_hors_genre(L, A), findall(G, ( member(U, A), atome_de_genre(L, U, G) ), Gs0), sort(Gs0, Gs), Gs \== [], et_ou_un(Gs, F) ), Fs0),
    sort(Fs0, Fs).
mot_hors_genre(L, A) :- member(U, A), U = mot(_), \+ atome_de_genre(L, U, _), !.

% atome_de_genre(+Langue, +Unite, -Atome) : G1. L'atome genre(W) que l'unité d'une définition donne à la suffisante : genre(W) ;
% mot(W), W dans genre/1 ou genre_mode/1 ; mot(W), W composé de plusieurs mots dont la tête est dans genre/1 (un composé endocentrique est
% une sorte de sa tête : dernier mot en anglais, coupé aux blancs et au trait d'union, « self-portrait » ; premier en français, coupé aux
% blancs seuls, la tête d'un mot à trait d'union n'y étant pas d'un côté fixe ; une tête de deux mots n'est pas reconnue : abstention).
% Toute autre unité (mot, nom) n'en donne pas
atome_de_genre(_, genre(W), genre(W)).
atome_de_genre(L, mot(W), genre(W)) :- mot_de_genre(L, W).

mot_de_genre(_, W) :- unite_de_genre(mot(W)), !.
mot_de_genre(L, W) :-
    tete_du_compose(L, W, T), libelles_iconclass:genre(T), !.

% tete_du_compose(+Langue, +Mot, -Tete) : la tête d'un composé d'au moins deux mots (échoue pour un mot simple)
tete_du_compose(en, W, T) :- !,
    split_string(W, " -", "", Ps0), exclude(==(""), Ps0, Ps), Ps = [_, _|_], last(Ps, P), atom_string(T, P).
tete_du_compose(fr, W, T) :- !, atomic_list_concat([T, _|_], ' ', W).
tete_du_compose(L, _, _) :- domain_error(langue, L).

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
    findall(C0-K, ( member(M-Lg, Ps), compiler_sans_coordination(M, Lg, C0, K) ), CKs),
    pairs_keys_values(CKs, Cs0, Coordinations),
    univers_de_la_collision(Cs0, Univers),
    fidelite:corriger_voisinage(Cs0, Univers, Cs1),
    % C14 (défaut de la ressource), APRÈS C8 et C9 : ne change que les lignes qui portent un défaut du registre. Le registre est celui de la
    % base (fidelite:charger_registre_de_la_base/1, à appeler après charger_base) : chargé, ou son absence déclarée (sans_registre dans
    % l'empreinte de l'index). Ni l'un ni l'autre : erreur explicite (corriger_defauts/2), jamais un repli silencieux.
    (   fidelite:registre_absent_declare -> Cs14 = Cs1 ; fidelite:corriger_defauts(Cs1, Cs14) ),
    % lot 2 (C15 à C19), APRÈS C14, ligne par ligne : ajoute des raisons (la ligne devient partielle), ne change ni Q_s ni Q_n
    fidelite:corriger_lot2(Cs14, Cs2),
    % lot 3 (C20, C21), APRÈS le lot 2, de même : ajoute des raisons relation_generalisee(Prep, Role), ne change ni Q_s ni Q_n
    fidelite:corriger_lot3(Cs2, Cs3),
    corriger_coordination(Cs3, Coordinations, Cs4),        % la coordination des classes (docs/preuves/COORDINATION_DE_CLASSE.md)
    % FCR, APRÈS la coordination (la suffisante est finale) : une compilee dont un mot n'est pas représenté devient partielle ; une partielle reçoit la raison
    fidelite:corriger_complements(Cs4, Cs5),
    % la désignation relationnelle (docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md, § 17.5) : la dernière étape d'ensemble, APRÈS
    % toutes les corrections (coordination et FCR ne voient pas la branche), comme compiler_tout.pl
    corriger_designation_relationnelle(Cs5, Cs6),
    corriger_identites(Cs6, Cs),                            % DIS v0.2 : en dernier (identite_non_etablie), comme compiler_tout.pl
    renforcement:controler_compilations(Cs),                % R3 : les raisons FINALES (après C8, C9, C14, lots 2 et 3, coordination, FCR) : renforcee(R) hors registre = erreur, avant de rendre C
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
    distinctions(Ph, Fs, Cs1, Ds), append(Cs1, Ds, Cs),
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
    (   last(Alts0, (Cd-_)-_-_), member(type(_, Td0), Cd), tete_finale(Td0, Td)
    ->  maplist(distribuer_a_droite(L, Td), Alts0, Alts)
    ;   Alts = Alts0
    ).
tete_finale(T, H) :- atomic_list_concat(Ps, ' ', T), last(Ps, H).
distribuer_a_droite(L, Td, ([type(X, T)]-[type(X, T)])-Ra-S, ([type(X, W)]-[type(X, W)])-Ra-S) :-
    ( L == en -> atomic_list_concat([T, Td], ' ', W) ; atomic_list_concat([Td, T], ' ', W) ),
    lexicalise(L, W), !.
distribuer_a_droite(_, _, A, A).

% deux noms propres différents d'un même libellé : deux individus (docs/PLAN_V1.md, C2.3). C'est une PRÉSOMPTION par défaut ; seule une identité
% DITE PAR LA FORME la lève (règle DIS v0.2, docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md, § 15) : un meme ne suffit pas (l'apposition lue par
% l'analyseur est souvent un rattachement faux, un titre ou une énumération). Un meme entre deux noms non établis garde le distincts, et la
% compilation porte identite_non_etablie (raisons_d_identite/2)
distinctions(Ph, Fs, Cs, Ds) :-
    findall(distincts(X, Y), ( member(nom(X, [K1]), Cs), member(nom(Y, [K2]), Cs), X @< Y, K1 \== K2 ), Presumes),
    identites_dites(Ph, Fs, Dites), lever_etablies(Dites, Cs, Presumes, Ds).

% lever_etablies(+Dites, +Atomes, +Ds0, -Ds) : Ds0 sans les distincts(X, Y) dont X et Y sont liés par une chaîne d'identités établies : les
% atomes meme d'Atomes entre deux noms dont la forme dit l'identité (Dites). La forme seule, sans meme, ne lève rien ; un meme que la forme ne
% dit pas, ou qui passe par un référent sans nom, ne compte pas dans la fermeture
lever_etablies(Dites, Atomes, Ds0, Ds) :-
    include(identite_etablie(Dites), Atomes, Etablis), classes_de_meme(Etablis, Closes),
    exclude(distinction_dite(Closes), Ds0, Ds).
identite_etablie(Dites, C) :- nonvar(C), C = meme(X, Y), ( X @< Y -> memberchk(X-Y, Dites) ; memberchk(Y-X, Dites) ).

% sans_distinctions_dites(+Dites, +Conjonction, -Reste) : la même règle sur la conjonction entière, là où la distribution d'un dépendant réunit des
% atomes de deux lectures (les distincts de l'une ignorent les meme de l'autre). Seuls comptent les meme de la conjonction même
sans_distinctions_dites(Dites, As, Reste) :- lever_etablies(Dites, As, As, Reste).
distinction_dite(Classes, C) :- nonvar(C), C = distincts(X, Y), dans_la_meme_classe(Classes, X-Y).
classes_de_meme(As, Classes) :- foldl(unir_meme, As, [], Classes).
unir_meme(C, Classes0, Classes) :-
    (   C = meme(X, Y)
    ->  partition(touche(X, Y), Classes0, Touchees, Autres),
        append([[X, Y]|Touchees], Membres0), sort(Membres0, Membres), Classes = [Membres|Autres]
    ;   Classes = Classes0
    ).
touche(X, Y, K) :- ( memberchk(X, K) -> true ; memberchk(Y, K) ).

% identites_dites(+Phrases, +Faits, -Dites) : les couples X-Y de référents nommés dont la forme du texte DIT l'identité (DIS v0.2), lue sur les mots
% et l'arbre de la même lecture, sans liste de mots. Sans analyse (Phrases = []), le texte n'est pas accessible : aucune identité n'est établie
%   (a) épithète : N1 puis N2, contigus, avec au plus un déterminant défini de N2 entre eux (« John the Baptist », « Dieu le Père ») ;
%   (b) apposition à virgule : N1, virgule (guillemets ignorés), déterminant défini de N2, des modifieurs de N2 admis, N2 ; N1 n'est le complément
%       d'aucun nom ou verbe placé avant lui par une préposition (sinon le rattachement est ambigu : « le devant du Tabernacle, le Hékal »)
identites_dites([], _, []) :- !.
identites_dites(Ph, Fs, Dites) :-
    findall(X-E, ( member(nom(_, Ent, _, P), Fs), X = v(Ent), etendue_du_nom(Ent, P, E) ), Noms),
    findall(X-Y, ( member(X-A, Noms), member(Y-B, Noms), X @< Y, dite_par_la_forme(Ph, A, B) ), Dites0),
    sort(Dites0, Dites).
% nom(S, H, I, J) : le nom, de la phrase S, dont la tête de l'entité est le mot H et qui couvre les mots I à J
etendue_du_nom(Ent, Passage, nom(S, H, I, J)) :-
    (   atomic_list_concat([e, Se, He], '_', Ent), atom_number(Se, S), atom_number(He, H),
        atomic_list_concat([pn, Sp, Ia, Ja], '_', Passage), atom_number(Sp, S), atom_number(Ia, I0), atom_number(Ja, J0)
    ->  I is min(I0, J0), J is max(I0, J0)
    ;   throw(error(domain_error(nom_du_texte, Ent-Passage), context(etendue_du_nom/3, _)))
    ).

dite_par_la_forme(Ph, nom(S, H1, I1, J1), nom(S, H2, I2, J2)) :-
    nth1(S, Ph, phrase(Ms)),
    (   J1 < I2 -> N1 = nom(H1, I1, J1), N2 = nom(H2, I2, J2)
    ;   J2 < I1 -> N1 = nom(H2, I2, J2), N2 = nom(H1, I1, J1)
    ),
    (   epithete(Ms, N1, N2) -> true ; apposition_a_virgule(Ms, N1, N2) ), !.

mots_entre(Ms, J, I, Entre) :- findall(M, ( member(M, Ms), M = mot(K, _, _, _, _, _, _, _, _), K > J, K < I ), Entre).

epithete(Ms, nom(_, _, J1), N2) :-
    N2 = nom(_, I2, _), mots_entre(Ms, J1, I2, Entre),
    (   Entre == [] -> true ; Entre = [D], determinant_defini(D, N2) ).

apposition_a_virgule(Ms, nom(H1, I1, J1), N2) :-
    N2 = nom(_, I2, _), mots_entre(Ms, J1, I2, Entre0), exclude(guillemet, Entre0, [V, D|Modifieurs]),
    V = mot(_, ',', _, _, _, _, _, _, _),
    determinant_defini(D, N2),
    forall(member(M, Modifieurs), modifie(Ms, M, N2)),
    \+ complement_d_un_anterieur(Ms, H1, I1).

guillemet(mot(_, F, _, _, _, _, _, _, _)) :- memberchk(F, ['\'', '"', '«', '»', '“', '”', '‘', '’', '‚', '„', '‹', '›', '`', '´']).

% les amalgames de la préposition et de l'article : classe fermée de la grammaire française, non une liste de cas. Un DET de ces formes vaut une
% préposition suivie d'un article : il compte comme case pour son nom, et n'est jamais un déterminant défini pour (a) ni (b). L'analyseur ne le
% dit pas toujours (Stanza : « du » DET sans préposition). En anglais, rien
amalgame(fr, du).
amalgame(fr, des).
amalgame(fr, au).
amalgame(fr, aux).
% la langue est celle de la lecture en cours (definitions_langue, posée par toute compilation) ; non posée : erreur, jamais un repli
mot_amalgame(mot(_, F, _, 'DET', _, _, _, _, _)) :-
    (   nb_current(definitions_langue, L), L \== [] -> true
    ;   throw(error(existence_error(langue_du_texte, definitions_langue), context(identites_dites/3, _))) ),
    must_be(oneof([en, fr]), L),
    downcase_atom(F, W), amalgame(L, W), !.

% un déterminant défini (traits UD, aucune liste de mots hors la classe des amalgames) qui détermine le nom N2
determinant_defini(D, nom(H2, I2, J2)) :-
    D = mot(_, _, _, 'DET', Traits, H, _, _, _),
    memberchk('Definite'='Def', Traits), \+ mot_amalgame(D), ( H == H2 -> true ; between(I2, J2, H) ).

% le mot, hors ponctuation, dépend (directement ou non) d'un mot du nom N2
modifie(Ms, mot(K, _, _, C, _, H, _, _, _), N2) :- C \== 'PUNCT', monte_vers(Ms, H, N2, [K]).
monte_vers(_, H, nom(H2, I2, J2), _) :- ( H == H2 ; between(I2, J2, H) ), !.
monte_vers(Ms, H, N2, Vus) :-
    H > 0, \+ memberchk(H, Vus), memberchk(mot(H, _, _, _, _, HH, _, _, _), Ms), monte_vers(Ms, HH, N2, [H|Vus]).

% le mot T (ou le premier conjoint de sa coordination) est rattaché par une préposition (ou un amalgame) à un nom ou un verbe placé avant le mot I
complement_d_un_anterieur(Ms, T, I) :-
    memberchk(mot(T, _, _, _, _, H, R, _, _), Ms),
    (   relation_ud(R, conj), H > 0, H \== T -> complement_d_un_anterieur(Ms, H, I)
    ;   introduit_par_une_preposition(Ms, T),
        H > 0, H < I, memberchk(mot(H, _, _, Ch, _, _, _, _, _), Ms), memberchk(Ch, ['NOUN', 'PROPN', 'VERB'])
    ).
introduit_par_une_preposition(Ms, T) :-
    (   member(mot(_, _, _, 'ADP', _, T, Rc, _, _), Ms), relation_ud(Rc, case) -> true
    ;   member(M, Ms), M = mot(_, _, _, 'DET', _, T, _, _, _), mot_amalgame(M) -> true ).
relation_ud(R, Base) :- ( R == Base -> true ; atom_concat(Base, ':', P), sub_atom(R, 0, _, _, P) ).

% une négation ou une modalité du libellé (« angels without wings », « possibly ») : le langage des requêtes n'a pas de
% négation, et la condition deviendrait positive ; la construction n'est pas prise en charge (docs/NOYAU.md, § 3)
raison(Fs, Es, Vs, _, construction_negative(A)) :-
    member(polarite(A, neg), Fs), ( memberchk(A, Es) ; memberchk(A, Vs) ; assertion_de_portee(Fs, Es, A) ).
raison(Fs, Es, Vs, _, construction_modale(M)) :-
    member(modalite(A, M), Fs), M \== affirme, ( memberchk(A, Es) ; memberchk(A, Vs) ; assertion_de_portee(Fs, Es, A) ).
raison(Fs, Es, _, _, metalangage(W)) :- member(E, Es), member(propriete(_, E, P, _), Fs), mot(P, W), metalangage(W).
raison(_, _, _, Cs, non_lie(Xs)) :- composantes(Cs, Ks), Ks = [_, _|_], maplist([K, X]>>( K = [X|_] ), Ks, Xs).
raison(_, _, Vs, Cs, evenement_sans_participant(V)) :- member(V, Vs), \+ memberchk(role(v(V), _, _), Cs).
% (après raison/5, pour que ses clauses soient contiguës : v0.8, M6)
assertion_de_portee(Fs, Es, A) :-
    ( member(propriete(A, E, _, _), Fs) ; member(nom(A, E, _, _), Fs) ; member(relation(A, E, _, _, _), Fs) ), memberchk(E, Es), !.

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

% la condition nécessaire : les seuls types et noms. E-H (26/12) : elle se tire de la forme à toutes les clés de
% l'ancêtre (Ct de heritage/5), pas des conditions émises : retirer un nom d'une nécessaire la renforce, et une nécessaire
% doit rester impliquée par toute lecture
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

%
% heritage(+N, +L, +Cs0, -Cs, -Ct) : Cs, les conditions émises (la suffisante) ; Ct, la forme à toutes les clés de
% l'ancêtre, d'où se tirent la condition nécessaire (necessaire/2) et la raison personne_heritee_non_liee
% (liens_apres_heritage/3). E-H (26/12) : sur la variable qui porte déjà le nom K (forme H1), Cs n'ajoute que les clés de
% l'ancêtre déclarées variantes du même individu (H-1) ; sans déclaration, la liste reste [K] (H-2). La nécessaire, la
% forme H3 et la raison ne changent pas (H-3) : Ct garde en H1 toutes les clés de l'ancêtre, comme avant E-H, et
% Ct == Cs dans les autres formes.
heritage(N, L, Cs0, Cs, Ct) :-
    (   arbre:ancetre(N, A), personne_de(A, L, Ks, Declarees)
    ->  (   select(nom(X, [K]), Cs0, nom(X, Vs), Cs), memberchk(K, Ks)
        ->  variantes_declarees(K, Declarees, Ks, Vs),
            once(select(nom(X, [K]), Cs0, nom(X, Ks), Ct))
        ;   member(nom(_, Ks1), Cs0), intersection(Ks1, Ks, [_|_]) -> Cs = Cs0, Ct = Cs0
        ;   append(Cs0, [nom(v(personne), Ks)], Cs), Ct = Cs
        )
    ;   Cs = Cs0, Ct = Cs0
    ).

% variantes_declarees(+K, +Declarees, +Ks, -Vs) : Vs, les clés de Ks (dans l'ordre de Ks) qui désignent le même individu
% que K : K, et, si K est dans la liste déclarée d'un individu, les autres clés de cette liste
variantes_declarees(K, Declarees, Ks, Vs) :-
    (   memberchk(K, Declarees) -> include(cle_declaree(Declarees), Ks, Vs) ; Vs = [K] ).
cle_declaree(Declarees, K) :- memberchk(K, Declarees).

% la personne d'une notation ancêtre : un individu, un récit « (story of) X », ou un libellé « story of X »,
% « histoire de X » sans parenthèses (« story of Elijah (Elias) » : le même récit, que la typologie range en classe)
%
% personne_de(+A, +L, -Ks, -Declarees) : Ks, les noms de la personne de l'ancêtre ; Declarees, ceux que la ressource
% déclare être les noms d'un même individu. Seule la liste des noms d'une notation d'individu (ou de récit d'une
% personne) le déclare ; les noms propres qu'un libellé « story of X » cite ne déclarent rien (DAVID et GOLIATH sont deux
% individus), et la liste d'une paire « A & B » est celle de deux individus, sans dire quelle clé va à qui : rien n'y est
% déclaré (H-2).
personne_de(A, L, Ks, Declarees) :-
    definitions:type_libelle(A, TA), memberchk(TA, [individu, recit]), noms(A, L, Ks), !,
    ( notation_de_paire(A) -> Declarees = [] ; Declarees = Ks ).
personne_de(A, L, Ks, []) :-
    libelles_lus:partie(A, L, 1, _, Net, _, Ph),
    member(Debut, ['story of ', 'the story of ', 'histoire de ', 'histoire d\'', 'l\'histoire de ']), atom_concat(Debut, _, Net),
    graphe(A, L, Net, Ph, Fs), findall(K, ( member(nom(_, _, Nom, _), Fs), raisonnement:normaliser_nom(Nom, K) ), Ks0),
    sort(Ks0, Ks), Ks \== [], !.

% une notation dont le nom est une paire « A & B » (11H(COSMAS & DAMIAN), 95A(PHILEMON & BAUCIS))
notation_de_paire(A) :- definitions:nom_de_la_notation(A, [K]), sub_atom(K, _, _, _, ' & '), !.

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
