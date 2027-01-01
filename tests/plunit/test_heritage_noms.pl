/*  Acceptation de « l'héritage d'une personne n'élargit pas un nom aux autres individus » (SPEC_HERITAGE_NOMS v0.2, 27/12,
    section « v0.2 » ; sha256 : a4aef1b5f02664e7… ; la v0.1 donne le constat, H-1 à H-3 et les invariants).

    CE QUE LA SPÉCIFICATION DIT.
      H-1     l'héritage H1 n'ajoute à nom(X, [K]) que les variantes déclarées du même individu, ou K (idéal) ;
      D-EH-A  sont des déclarations de variantes les listes de noms des notations d'individu ET de récit qui ne sont ni un
              libellé « story of X » ni une paire. Le choix se fait par ancêtre, pas par clé : les listes impures restent
              donc ajoutées (limite écrite) ;
      D-EH-P  une paire « A & B » (reconnue au seul « & ») ne déclare aucune variante : [K] seul (limite écrite) ;
      H-2     sans variante déclarée, nom(X, [K]) reste tel quel ;
      H-3     la forme H3 (v(personne)) et la raison personne_heritee_non_liee ne changent pas ;
      invariants : retrait seulement (nouvelle suffisante => ancienne) ; aucune ligne ne gagne « compilee ».
    La v0.2 rend l'attendu de chaque ligne EXACT : avec un ancêtre qui déclare, la liste est celle d'avant ; sinon [K].

    L'ORACLE (section « L'oracle » ci-dessous) n'emploie que la spécification, la ressource et l'index d'AVANT :
      l'ancêtre : le premier, dans l'ordre d'arbre:ancetre/2, qui est une notation d'individu ou de récit à liste de noms
        (def/5 de definitions_index) ou dont le libellé est « story of X » / « histoire de X » (la désignation de l'ancêtre
        n'est pas changée par E-H) ;
      K : le nom de l'ancienne liste écrit dans le libellé au rang du mot que porte la variable (e_P_I : mot I de la
        phrase P), titres sautés ;
      la paire : « & » dans le nom entre parenthèses de la notation.
    Le code testé n'est appelé que pour compiler. La nécessaire n'est pas nommée par la v0.2 : les tests exigent seulement
    qu'elle reste un retrait et qu'elle soit impliquée par la suffisante.

    LES LIMITES CONNUES (v0.2, « Tests ») : l'ensemble des lignes en défaut doit être exactement l'ensemble publié. D'où
    viennent les listes de la revue (/mnt/project-files/heritage_noms_2612/revue_2612/) et ce qu'on en retient ici :
      pertes_meme_individu.tsv (127 lignes) : comparaison de l'index d'avant et de l'index reconstruit avec le code, filtrée
        par le jugement « même individu » de l'auditeur. La colonne « nouvelle liste » est une sortie du code : elle n'est
        PAS reprise. L'ensemble des 127 lignes, lui, se retrouve à l'identique par l'oracle (spécification, ressource, table
        meme_individu/1) : il sert d'attendu (pertes_publiees/1).
      h1_impures.tsv (217 lignes) : journal des appels internes de H1 pendant l'exécution du code (wrap_predicate sur
        heritage), croisé avec le jugement d'impureté de l'implémenteur, non revu. NON REPRIS comme ensemble de lignes : ce
        n'est pas l'ensemble des suffisantes en défaut. 7 de ses lignes n'ont pas la liste impure dans leur suffisante
        (11H(ALBERT THE GREAT)12 en ; 11H(FIDELIS)11 et )119 en et fr ; 11H(THOMAS AQUINAS)12 et )121 fr), et 35 lignes qui
        l'ont y manquent (dont 11H(THOMAS OF VILLANUEVA) en, 98B(SEXTUS, M.)51, 98C(SPARTAN WOMEN)4). Moyen proposé et
        employé : la dérivation par l'oracle sur les suffisantes, 245 lignes (impures_en_defaut/1). Seul le JUGEMENT par
        liste (quelles clés ne sont pas le même individu : jugement/2, colonne 6 du fichier) est repris : c'est une lecture
        de la ressource, pas une sortie du code. Il n'est pas exhaustif (seules les listes vues par ce journal sont jugées).
      h1_k_autre.tsv (2465 lignes) : même journal ; lignes où H1 ajoute au moins deux clés et où K n'est pas le nom de la
        notation. Ce n'est pas une liste de défauts (ACACE / ACHATIUS y figurent) : non repris. L'exactitude ligne à ligne
        sur l'index complet couvre toutes ces lignes.

    LES CAS FIXES : libellé et ressource ; le test « attendus_coherents_avec_l_oracle » le contrôle. Cas « tirage » : 40
    lignes à héritage H1 de l'index d'avant (liste triée des N-L, set_random(seed(20261226)), random_permutation/2, les 40
    premières ; l'une d'elles, 71H1451 en, est rangée avec les lignes nommées).

    R-P (docs/CAMPAGNE_B_RP.md, §§ 1, 6, 7 ; PR 132). R-P change les listes des notations à nom relationnel (« R OF X »,
    « X'S R ») : le possesseur X en sort, les formes de R-P3 y entrent. L'héritage emploie la liste de l'ancêtre telle que la
    ressource la donne ; les attendus qui en dépendent sont donc écrits pour les deux états, et l'état est lu dans le CODE
    (présence de socle/noms_relationnels.pl), jamais dans la base ni dans une sortie (section « R-P »). La désignation
    relationnelle (docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md, § 2) ajoute dans les index une branche à côté de
    nom(v(P), Ks) ; elle ne relève pas de l'héritage (sans_branche/2). Avec R-P, les trois lignes en de
    11H(MARTYRS OF MAROC) héritent toujours d'une liste impure (« MARTYRS ») : la table des jugements porte les listes
    nouvelles, sans quoi le détecteur, qui juge des listes exactes, les perdrait.

    BASE. E-H s'accepte sur ses données d'origine (décision G3 de l'orchestrateur, 31/12, tri des tests sautés) : une base
    d'AVANT E-H lue par UDPipe, avec R-P (docs/TESTS_BASE_INTEGRALE.md), désignée par OEDIPAMAAS_HERITAGE_BASE ; à défaut, OEDIPAMAAS_BASE (si elle est
    d'avant E-H ; sinon l'index d'avant est refusé). Les tables ci-dessous sont écrites sur la lecture UDPipe et ne sont pas
    réécrites pour Stanza. L'index d'avant
    est BASE/requetes_index.pl, ou le fichier de OEDIPAMAAS_HERITAGE_AVANT quand la base a été reconstruite avec le nouveau
    code. L'index d'avant est celui du MÊME code sans E-H : avec R-P, la base est reconstruite par le code de la branche et
    l'index d'avant est compilé sur elle par ce code privé d'E-H (git diff 89ae20db^1 89ae20db -- oedipamaas | git apply -R) ;
    l'index d'avant d'un autre état de la ressource est refusé (charger_avant). Sans base : groupes SAUTÉS, avec un
    avertissement. Avec une base donnée, une donnée absente ou refusée fait échouer le test nommé
    heritage_noms_donnees:donnees_d_acceptation_presentes_et_chargees (les groupes sur la base réelle ne sont alors pas joués).
    INVARIANT SOUS STANZA (groupe heritage_noms_invariant_stanza) : « aucune ligne ne gagne compilee », sous la lecture Stanza, pour
    73A237 en. Même contrôle que memes_lignes_et_invariants (violation/4), sur cette seule ligne : avant = l'index Stanza sans E-H
    (OEDIPAMAAS_HERITAGE_AVANT_STANZA), après = requetes_index.pl de la base intégrale OEDIPAMAAS_BASE. Le test nommé juge
    gagne_compilee seule, autres_invariants_73A237_en les autres violations : les deux doivent tenir.
    MARQUE « échec attendu » RETIRÉE (SPEC_COMPLEMENT_NON_REPRESENTE.md, v0.9, DEG) : la violation gagne_compilee(partielle) tenait à ce
    que « later » n'était porté que par son lemme « late » ; un principe général (et non une exception à la ligne) rend la ligne
    `partielle`. L'échec d'une base compilée sans DEG est désormais un résultat comme un autre.
    OEDIPAMAAS_INDEX_APRES (requetes_index.pl reconstruit avec le nouveau code) active le contrôle sur
    l'index complet ; sans elle il est sauté, avec un avertissement.
    DIS (SPEC_DISTINCTION.md v0.2). L'index d'avant, figé, porte encore les distincts(X, Y) entre deux noms que le libellé dit identiques :
    sa suffisante est insatisfiable et ne peut pas être impliquée. De la suffisante d'AVANT, et d'elle seule, sont retirés les distincts
    entre deux variables que la v0.2 tient pour établies identiques (identite_par_la_forme.pl : formes (a) et (b), fermeture sur les
    seules identités établies ; aucun code du moteur). La nécessaire, l'après et les autres conjoints restent ; toutes les assertions
    restent. Témoins : groupe heritage_noms_controle, tests « dis_* ».

    GÉNÉRATIF. Graine 20261226, ou OEDIPAMAAS_GRAINE_HERITAGE ; taille 150, ou OEDIPAMAAS_TAILLE_HERITAGE (par strate) ;
    un échec écrit la graine, la ligne et les violations.  */
:- encoding(utf8).
:- use_module(library(plunit)).
:- use_module(identite_par_la_forme, [sans_identites_etablies/3]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(assoc)).
:- use_module('../../oedipamaas/socle/noms_propres', [normaliser_nom/2]).
:- use_module(connaissances_essai).
:- use_module(adaptation_04, []).

:- prolog_load_context(directory, D), atom_concat(D, '/../../oedipamaas/socle', S),
   asserta(user:file_search_path(socle_heritage, S)).

:- dynamic avant/3, charge/0, apres_lu/1.
:- discontiguous cas/4.

% ===================================================================================================================
% La base
% ===================================================================================================================

base_heritage(B) :-
    (   getenv('OEDIPAMAAS_HERITAGE_BASE', B0), B0 \== '' -> B = B0 ; getenv('OEDIPAMAAS_BASE', B), B \== '' ).
base_demandee :- base_heritage(_).
fichier_base(F, C) :- base_heritage(B), atomic_list_concat([B, '/', F], C).

chemin_avant(P) :- ( getenv('OEDIPAMAAS_HERITAGE_AVANT', P0), P0 \== '' -> P = P0 ; fichier_base('requetes_index.pl', P) ).

fichier_requis(F) :- member(F, ['iconclass.qlf', 'wordnet.qlf', 'ressources.qlf', 'libelles_lus.pl', 'definitions_index.pl']).
fichiers_presents :-
    base_demandee,
    forall(fichier_requis(F), ( fichier_base(F, C), exists_file(C) )),
    chemin_avant(P), exists_file(P).
donnee_manquante(C) :- fichier_requis(F), fichier_base(F, C), \+ exists_file(C).
donnee_manquante(P) :- chemin_avant(P), \+ exists_file(P).

% les données présentes, et le chargement (index d'avant accepté) réussi ; une erreur de chargement est retenue (une fois) pour
% que le test nommé la dise : levée dans le setup d'un groupe, plunit la masquerait
:- dynamic chargement/1.
etat_du_chargement(E) :-
    (   chargement(E0) -> E = E0
    ;   (   catch(charger, Ex, true) -> ( var(Ex) -> E = ok ; E = erreur(Ex) ) ; E = echec ),
        assertz(chargement(E))
    ).
base_disponible :- fichiers_presents, etat_du_chargement(ok).

index_apres(P) :- getenv('OEDIPAMAAS_INDEX_APRES', P), P \== ''.
apres_disponible :- base_disponible, index_apres(P), exists_file(P).

:- (   fichiers_presents -> true
   ;   format(user_error, "test_heritage_noms : ATTENTION : OEDIPAMAAS_BASE absente ou incomplète (iconclass.qlf, wordnet.qlf, ressources.qlf, libelles_lus.pl, definitions_index.pl, et l'index d'avant requetes_index.pl ou OEDIPAMAAS_HERITAGE_AVANT) : les groupes heritage_noms_reel sont SAUTÉS~n", [])
   ).
:- (   index_apres(P0) -> ( exists_file(P0) -> true ; throw(error(existence_error(file, P0), 'OEDIPAMAAS_INDEX_APRES')) )
   ;   format(user_error, "test_heritage_noms : OEDIPAMAAS_INDEX_APRES non définie : le groupe heritage_noms_index_complet est SAUTÉ~n", [])
   ).

charger :- charge, !.
charger :-
    use_module(socle_heritage(oedipamaas), []),
    fichier_base('.', Base0), absolute_file_name(Base0, Base, [file_type(directory)]),
    oedipamaas:charger_base(Base),
    forall(member(F, ['ressources.qlf', 'libelles_lus.pl', 'definitions_index.pl']),
           ( fichier_base(F, C), load_files(C, [if(not_loaded)]) )),
    use_module(socle_heritage(requetes_iconclass), []),
    use_module(socle_heritage(arbre), []),
    charger_avant,
    assertz(charge).

% les lignes d'un index d'AVANT DIS : la suffisante sans les distincts levés par la v0.2 (libellé lu : libelles_lus:partie/7 ; sans
% libellé, rien n'est retiré)
lire_lignes_avant(Fichier, Lignes) :-
    lire_lignes(Fichier, Ls), maplist(ligne_sous_dis, Ls, Lignes).
ligne_sous_dis((N-L)-l(T, S0, Ne, St, Rs), (N-L)-l(T, S, Ne, St, Rs)) :-
    (   S0 = requete(_, F), sub_term(M, F), nonvar(M), M = meme(_, _),
        libelles_lus:partie(N, L, 1, _, _, _, Phrases)
    ->  sans_identites_etablies(Phrases, S0, S)
    ;   S = S0 ).

lire_lignes(Fichier, Lignes) :-
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), lire_(S, Lignes), close(S)).
lire_(S, Ls) :-
    read_term(S, T, []),
    (   T == end_of_file -> Ls = []
    ;   T = requete_compilee(N, L, Ty, Su, Ne, St, Rs, _) -> Ls = [(N-L)-l(Ty, Su, Ne, St, Rs)|Ls1], lire_(S, Ls1)
    ;   lire_(S, Ls)
    ).

% L'index d'avant doit bien être un index d'AVANT : sinon tout « retrait » serait vide de sens. Erreur, pas de repli.
charger_avant :-
    chemin_avant(P), lire_lignes_avant(P, Ls),
    forall(member((N-L)-R, Ls), ( avant(N, L, _) -> true ; assertz(avant(N, L, R)) )),
    (   avant('71H1451', en, l(_, requete(_, F), _, _, _)), paire_de(F, _-Ks), msort(Ks, ['DAVID', 'GOLIATH']) -> true
    ;   throw(error(domain_error(index_d_avant_l_heritage_corrige, P),
                    'l\'index d\'avant doit porter nom(_, [\'DAVID\',\'GOLIATH\']) sur 71H1451 en ; donner OEDIPAMAAS_HERITAGE_BASE (base d\'avant E-H) ou OEDIPAMAAS_HERITAGE_AVANT'))
    ),
    verifier_etat_de_l_avant(P).

% avant et après doivent venir de la même ressource : sinon l'écart mesuré serait celui de R-P, pas celui d'E-H
verifier_etat_de_l_avant(P) :-
    etat_rp(E), A = '98C(DION\'S WIFE)',
    forall(member(L, [en, fr]),
           (   liste_ancetre(E, A, L, Ks0), sort(Ks0, Ks), avant(A, L, l(_, requete(_, F), _, _, _)),
               paire_de(F, p-O), sort(O, Ks)
           ->  true
           ;   throw(error(domain_error(index_d_avant_du_meme_etat_de_r_p(E), P),
                           'l\'index d\'avant ne porte pas les listes relationnelles du code testé ; voir l\'en-tête'))
           )).

% ===================================================================================================================
% R-P : les ancêtres à nom relationnel (docs/CAMPAGNE_B_RP.md)
% ===================================================================================================================
% Attendus tirés de la spécification et des mots clés d'Iconclass, jamais d'une sortie :
%   sans R-P, la liste porte le possesseur X (limite écrite d'E-H : liste de récit impure, D-EH-A) ;
%   avec R-P, X en sort (§ 1 ; § 4, table), le nom entre parenthèses reste, le mot clé fr « martyrs du Maroc »,
%   « femme de Dion », « femme d'Hasdrubal » entre dans la liste fr (§ 7, R-P3) et l'alternant anglais du génitif dans la
%   liste en (§ 7 : « X'S R » <=> « R OF X »).

etat_rp(E) :-
    (   absolute_file_name(socle_heritage(noms_relationnels), _, [file_type(prolog), access(read), file_errors(fail)])
    ->  E = avec ; E = sans ).

possesseur_de('11H(MARTYRS OF MAROC)', 'MAROC').
possesseur_de('98C(DION\'S WIFE)', 'DION').
possesseur_de('98C(HASDRUBAL\'S WIFE)', 'HASDRUBAL').

% liste_ancetre(Etat, Ancetre, Langue, Liste)
liste_ancetre(sans, '11H(MARTYRS OF MAROC)', _, ['MAROC', 'MARTYRS', 'MARTYRS OF MAROC']).
liste_ancetre(sans, '98C(DION\'S WIFE)', _, ['DION', 'DION\'S WIFE']).
liste_ancetre(sans, '98C(HASDRUBAL\'S WIFE)', _, ['HASDRUBAL', 'HASDRUBAL\'S WIFE']).
liste_ancetre(avec, '11H(MARTYRS OF MAROC)', en, ['MAROC\'S MARTYRS', 'MARTYRS', 'MARTYRS OF MAROC']).
liste_ancetre(avec, '11H(MARTYRS OF MAROC)', fr, ['MARTYRS', 'MARTYRS DU MAROC', 'MARTYRS OF MAROC']).
liste_ancetre(avec, '98C(DION\'S WIFE)', en, ['DION\'S WIFE', 'WIFE OF DION']).
liste_ancetre(avec, '98C(DION\'S WIFE)', fr, ['DION\'S WIFE', 'FEMME DE DION']).
liste_ancetre(avec, '98C(HASDRUBAL\'S WIFE)', en, ['HASDRUBAL\'S WIFE', 'WIFE OF HASDRUBAL']).
liste_ancetre(avec, '98C(HASDRUBAL\'S WIFE)', fr, ['FEMME D\'HASDRUBAL', 'HASDRUBAL\'S WIFE']).

% ligne_relationnelle(Ancetre, Suffixe, Langue, Famille) : TOUTES les lignes scène ou classe sous ces ancêtres (contrôlé)
%   possesseur(V)    le libellé écrit X au mot de la variable V
%   groupe(V)        le libellé écrit le nom entier de l'ancêtre au rang de V
%   personne_seule   aucun nom de l'ancêtre dans le libellé : forme H3
ligne_relationnelle('11H(MARTYRS OF MAROC)', '6', en, groupe(e_1_9)).
ligne_relationnelle('11H(MARTYRS OF MAROC)', '6', fr, possesseur(e_1_14)).
ligne_relationnelle('11H(MARTYRS OF MAROC)', '61', en, personne_seule).
ligne_relationnelle('11H(MARTYRS OF MAROC)', '61', fr, personne_seule).
ligne_relationnelle('11H(MARTYRS OF MAROC)', '68', en, groupe(e_1_9)).
ligne_relationnelle('11H(MARTYRS OF MAROC)', '68', fr, possesseur(e_1_14)).
ligne_relationnelle('11H(MARTYRS OF MAROC)', '69', en, groupe(e_1_9)).
ligne_relationnelle('11H(MARTYRS OF MAROC)', '69', fr, possesseur(e_1_14)).
ligne_relationnelle('98C(DION\'S WIFE)', '6', en, possesseur(e_1_5)).
ligne_relationnelle('98C(DION\'S WIFE)', '6', fr, possesseur(e_1_8)).
ligne_relationnelle('98C(DION\'S WIFE)', '61', en, possesseur(e_1_7)).
ligne_relationnelle('98C(DION\'S WIFE)', '61', fr, possesseur(e_1_4)).
ligne_relationnelle('98C(DION\'S WIFE)', '68', en, possesseur(e_1_5)).
ligne_relationnelle('98C(DION\'S WIFE)', '68', fr, possesseur(e_1_8)).
ligne_relationnelle('98C(DION\'S WIFE)', '69', en, possesseur(e_1_5)).
ligne_relationnelle('98C(DION\'S WIFE)', '69', fr, possesseur(e_1_8)).
ligne_relationnelle('98C(HASDRUBAL\'S WIFE)', '6', en, possesseur(e_1_5)).
ligne_relationnelle('98C(HASDRUBAL\'S WIFE)', '6', fr, possesseur(e_1_8)).
ligne_relationnelle('98C(HASDRUBAL\'S WIFE)', '68', en, possesseur(e_1_3)).
ligne_relationnelle('98C(HASDRUBAL\'S WIFE)', '68', fr, possesseur(e_1_6)).
ligne_relationnelle('98C(HASDRUBAL\'S WIFE)', '69', en, possesseur(e_1_5)).
ligne_relationnelle('98C(HASDRUBAL\'S WIFE)', '69', fr, possesseur(e_1_8)).

ligne_relationnelle_nl(N-L, A, Famille) :- ligne_relationnelle(A, S, L, Famille), atom_concat(A, S, N).

% violations_relationnel(+Etat, +Famille, +X, +Ks, +Suffisante, +Raisons, -Violations)
% Toute liste qui touche X ou un nom de l'ancêtre est exactement celle que la famille prévoit : rien d'un autre individu
% n'est ajouté à la variable qui nomme X, et la liste héritée est celle de l'ancêtre, sur la variable prévue.
violations_relationnel(Etat, Famille, X, Ks0, requete(_, F0), Rs, Vs) :-
    sans_branche(F0, F), sort(Ks0, Ks), sort([X|Ks0], Concernees),
    findall(V-O, ( paire_de(F, V-O0), sort(O0, O), ord_intersect(O, Concernees) ), T0), msort(T0, Touchees),
    (   heritage_attendu(Famille, Etat, X, Ks, Attendues0), msort(Attendues0, Attendues), Attendues == Touchees
    ->  V1 = [] ; V1 = [heritage_non_attendu(Etat, Famille, Touchees)] ),
    % avec R-P, la personne ajoutée à côté du possesseur n'est liée à rien (D18 ; docs/RENFORCEMENT_SUFFISANTE.md)
    (   Etat == avec, Famille = possesseur(_), \+ memberchk(personne_heritee_non_liee, Rs) -> V2 = [raison_absente] ; V2 = [] ),
    append(V1, V2, Vs).
heritage_attendu(possesseur(V), sans, _, Ks, [V-Ks]).
heritage_attendu(possesseur(V), avec, X, Ks, [V-[X], personne-Ks]).
heritage_attendu(groupe(V), _, _, Ks, [V-Ks]).
heritage_attendu(personne_seule, _, _, Ks, [personne-Ks]).

% La désignation relationnelle ajoute à nom(v(P), Ks) une branche (DR § 2) ; elle n'est ôtée que sous cette forme exacte
% (même variable, mêmes clés) : toute autre forme reste et se voit.
sans_branche(ou([nom(v(P), Ks), relationnelle(v(P1), r(_, _, _, Ks1), _, _)]), nom(v(P), Ks)) :- P == P1, Ks == Ks1, !.
sans_branche(T0, T) :- compound(T0), T0 \= v(_), !, T0 =.. [F|As0], maplist(sans_branche, As0, As), T =.. [F|As].
sans_branche(T, T).

% ===================================================================================================================
% L'oracle (spécification v0.2, ressource, index d'avant)
% ===================================================================================================================

% la liste de noms d'une notation dans la ressource
noms_ressource(A, L, Ks) :-
    definitions_index:definition(A, L, def(_, Ex, _, _, _)), member(un_de([[nom(Ks0)]]), Ex), is_list(Ks0), !, sort(Ks0, Ks).
type_ressource(A, L, T) :- definitions_index:definition(A, L, def(T, _, _, _, _)), !.

% un libellé « story of X » (en français « histoire de X »), sans parenthèses
libelle_histoire(A, L) :-
    libelles_lus:partie(A, L, 1, _, Net, _, _),
    member(D, ['story of ', 'the story of ', 'histoire de ', 'histoire d\'', 'l\'histoire de ']), atom_concat(D, _, Net), !.

% une paire : « & » dans le nom entre parenthèses de la notation (D-EH-P)
notation_paire(A) :-
    sub_atom(A, B, 1, _, '('), !, B1 is B + 1, sub_atom(A, E, 1, _, ')'), E > B1, !,
    Lg is E - B1, sub_atom(A, B1, Lg, _, Nom), sub_atom(Nom, _, _, _, ' & ').

% nature(A, L, Nature) : la notation porte une personne ; declarant(Type, Noms), ou non_declarant(histoire | paire(Noms))
nature(A, L, Nature) :-
    type_ressource(A, L, T), memberchk(T, [individu, recit]), noms_ressource(A, L, Ks), Ks \== [], !,
    (   libelle_histoire(A, L) -> Nature = non_declarant(histoire)
    ;   notation_paire(A) -> Nature = non_declarant(paire(Ks))
    ;   Nature = declarant(T, Ks) ).
nature(A, L, non_declarant(histoire)) :- libelle_histoire(A, L).

ancetre_personne(N, L, A, Nature) :- arbre:ancetre(N, A), nature(A, L, Nature), !.

% les noms de Ks écrits dans le libellé à partir du rang que porte la variable ; le plus proche (les titres sont sautés)
noms_ecrits(N, L, V, Ks, Cands) :-
    atomic_list_concat(Seg, '_', V), append(_, [e, P0, I0], Seg), !, atom_number(P0, P), atom_number(I0, I),
    once(libelles_lus:partie(N, L, 1, _, _, _, Ph)), nth1(P, Ph, phrase(Mots)),
    findall(D-K,
            ( member(mot(J, _, _, _, _, _, _, _, _), Mots),
              findall(F, ( member(mot(J2, F, _, _, _, _, _, _, _), Mots), J2 >= J ), Fs),
              member(K, Ks), ecrit_en_tete(Fs, K),
              atomic_list_concat(Ms, ' ', K), length(Ms, Lk), J + Lk - 1 >= I, D is abs(J - I) ),
            DKs0),
    msort(DKs0, DKs), DKs = [Dm-_|_], findall(K, member(Dm-K, DKs), Cands0), sort(Cands0, Cands).
ecrit_en_tete(Fs, K) :-
    atomic_list_concat(Fs, ' ', T0), normaliser_nom(T0, T), atom_concat(K, R, T),
    ( R == '' -> true ; sub_atom(R, 0, 1, _, C), \+ char_type(C, csym) ), !.

% attendu(N, L, +SuffisanteAvant, -Attendue) : chaque liste héritée devient la liste attendue ; [K] s'écrit un(Candidats)
attendu(N, L, requete(Id, F0), requete(Id, F)) :-
    (   ancetre_personne(N, L, _, Nature) -> attendu_(F0, N, L, Nature, F) ; F = F0 ).
attendu(_, _, aucune, aucune).
attendu_(nom(v(V), O), N, L, Nature, nom(v(V), Att)) :- !,
    sort(O, S),
    (   V \== personne, S = [_, _|_], Nature = non_declarant(_)
    ->  (   noms_ecrits(N, L, V, S, Cands) -> Att = un(Cands)
        ;   throw(error(domain_error(nom_ecrit_dans_le_libelle, N-L-V-S), _)) )
    ;   Att = O ).
attendu_(v(X), _, _, _, v(X)) :- !.
attendu_(T0, N, L, Nature, T) :- compound(T0), !, T0 =.. [F|As0], attendus_(As0, N, L, Nature, As), T =.. [F|As].
attendu_(T, _, _, _, T).
attendus_([], _, _, _, []).
attendus_([A0|As0], N, L, Nature, [A|As]) :- attendu_(A0, N, L, Nature, A), attendus_(As0, N, L, Nature, As).

% conforme(+Attendue, +Obtenue) : identiques, à l'ordre des listes de noms près
conforme(nom(V, un(Cs)), nom(V2, L)) :- !, V == V2, L = [K], memberchk(K, Cs).
conforme(nom(V, L1), nom(V2, L2)) :- !, V == V2, sort(L1, S1), sort(L2, S2), S1 == S2.
conforme(A, B) :- compound(A), compound(B), !, A =.. [F|As], B =.. [F|Bs], maplist(conforme, As, Bs).
conforme(A, B) :- A == B.

violation_attendu(N, L, l(_, S0, _, _, _), l(_, S1, _, _, _), suffisante_non_conforme(attendu(Att), obtenu(S1))) :-
    attendu(N, L, S0, Att), \+ conforme(Att, S1).

% ===================================================================================================================
% Les jugements de lecture (aucun ne sert au code testé ; la spécification interdit ces listes dans le code)
% ===================================================================================================================

% le même individu sous deux noms, pour les lignes des paires et des « story of » (écrit avant l'implémentation, sauf
% BABEL / TOWER : revue, point 2)
meme_individu(K, M) :-
    member(G, [ ['COSMAS', 'COME'], ['DAMIAN', 'DAMIEN'], ['CRISPIN', 'CREPIN'], ['CRISPINIAN', 'CREPINIEN'],
                ['GERVASE', 'GERVAIS'], ['PROTASE', 'PROTAIS'], ['CYR', 'CYRICUS'], ['JULITTA', 'JULITTE'],
                ['GIOVANNI', 'JEAN', 'JOHN'], ['PAOLO', 'PAUL'], ['BAPTIST', 'JOHN'], ['BABEL', 'TOWER'] ]),
    member(K, G), member(M, G), M \== K.

% jugement(Liste, Impures) : dans cette liste déclarée, les clés qui ne désignent pas le même individu (jugement de
% l'implémenteur, colonne 6 de h1_impures.tsv, non revu ; un jugement contesté ne changerait que cette table)
jugement(['AGRICOLA', 'ISIDORE', 'ISIDORE LE LABOUREUR', 'ISIDORE THE LABOURER', 'ISIDORE THE LABOURER OF MADRID'], ['AGRICOLA']).
jugement(['ALBERT', 'ALBERT LE GRAND', 'ALBERT THE GREAT', 'ALBERTUS MAGNUS', 'DOMINICAN'], ['DOMINICAN']).
jugement(['ANSELM', 'ANSELME', 'CANTERBERY'], ['CANTERBERY']).
jugement(['ANTIOCH', 'IGNACE D\'ANTIOCHE', 'IGNATIUS OF ANTIOCH', 'THEOPHOROS'], ['ANTIOCH']).
jugement(['ANTIOCH', 'IGNACE D\'ANTIOCHE', 'IGNATIUS OF ANTIOCH'], ['ANTIOCH']).
jugement(['AUGUSTINE', 'NICHOLAS OF TOLENTINO', 'NICOLAS DE TOLENTINO'], ['AUGUSTINE']).
jugement(['BENEDICTINE', 'GUILLAUME D\'AQUITAINE', 'WILLIAM OF AQUITAINE'], ['BENEDICTINE']).
jugement(['CANTERBURY', 'THOMAS BECKET'], ['CANTERBURY']).
jugement(['CARMELITE', 'JEAN DE LA CROIX', 'JOHN OF THE CROSS'], ['CARMELITE']).
jugement(['CARTHUSIAN', 'HUGH OF LINCOLN', 'HUGO', 'HUGUES', 'HUGUES DE LINCOLN'], ['CARTHUSIAN']).
jugement(['CURTIUS, M.', 'MANLIUS', 'MARCUS CURTIUS'], ['MANLIUS']).
jugement(['CYCLOPES', 'VULCAIN', 'VULCAN'], ['CYCLOPES']).
jugement(['DAMON', 'PHINTIAS'], ['PHINTIAS']).
jugement(['DEATH', 'HYPNOS', 'SLEEP'], ['DEATH']).
jugement(['DION', 'DION\'S WIFE'], ['DION']).
jugement(['DOMINICAN', 'RAYMOND', 'RAYMUND'], ['DOMINICAN']).
jugement(['DOMINICAN', 'THOMAS AQUINAS', 'THOMAS D\'AQUIN'], ['DOMINICAN']).
jugement(['DONAT', 'DONAT D\'AREZZO', 'DONATIEN', 'DONATUS', 'DONATUS OF AREZZO'], ['DONATIEN']).
jugement(['EUSTACE', 'EUSTACHE', 'ROMAN'], ['ROMAN']).
jugement(['FIDELE DE SIGMARINGEN', 'FIDELIS', 'FIDELIS OF SIGMARINGEN', 'FRANCISCAN'], ['FRANCISCAN']).
jugement(['FRANCIS OF PAOLA', 'FRANCISCAINS', 'FRANCOIS DE PAULE'], ['FRANCISCAINS']).
jugement(['GRAAL', 'JOSEPH D\'ARIMATHIE', 'JOSEPH OF ARIMATHAEA'], ['GRAAL']).
jugement(['HASDRUBAL', 'HASDRUBAL\'S WIFE'], ['HASDRUBAL']).
jugement(['LAZARIST', 'VINCENT DE PAUL', 'VINCENTIAN CONGREGATION'], ['LAZARIST', 'VINCENTIAN CONGREGATION']).
jugement(['LEBUIN', 'LIEVIN', 'LIEVIN DE GAND', 'LIVINUS', 'LIVINUS OF GHENT'], ['LEBUIN']).
jugement(['MARCUS', 'MARCUS SEXTUS', 'SEXTUS, M.'], ['MARCUS']).
jugement(['MAROC', 'MARTYRS', 'MARTYRS OF MAROC'], ['MAROC', 'MARTYRS']).
jugement(['MARTYRS', 'MARTYRS OF JAPAN'], ['MARTYRS']).
% les listes de 11H(MARTYRS OF MAROC) avec R-P (MAROC sorti, formes de R-P3 ajoutées) : « MARTYRS » y reste, et n'est pas
% davantage un nom qu'avant ; même lecture que la ligne ci-dessus
jugement(['MAROC\'S MARTYRS', 'MARTYRS', 'MARTYRS OF MAROC'], ['MARTYRS']).
jugement(['MARTYRS', 'MARTYRS DU MAROC', 'MARTYRS OF MAROC'], ['MARTYRS']).
jugement(['ROMAN', 'ROMAN WOMEN'], ['ROMAN']).
jugement(['SABINE', 'SABINE WOMEN', 'SABINES'], ['SABINE', 'SABINES']).
jugement(['SESTOS', 'SESTOS, WOMAN OF'], ['SESTOS']).
jugement(['SPARTA', 'SPARTAN WOMEN', 'SPARTE'], ['SPARTA', 'SPARTE']).
jugement(['THOMAS DE VILLENEUVE', 'THOMAS OF VILLANUEVA', 'VILLANUEVA'], ['VILLANUEVA']).

% ===================================================================================================================
% Les ensembles publiés des limites connues
% ===================================================================================================================

% D-EH-P et D-EH-A : les 127 lignes qui perdent une clé du même individu (pertes_meme_individu.tsv)
pertes_publiees([
    '11H(COSMAS & DAMIAN)51'-[en,fr], '11H(COSMAS & DAMIAN)52'-[en,fr], '11H(COSMAS & DAMIAN)521'-[en,fr],
    '11H(COSMAS & DAMIAN)6'-[en,fr], '11H(COSMAS & DAMIAN)61'-[en,fr], '11H(COSMAS & DAMIAN)62'-[en,fr],
    '11H(COSMAS & DAMIAN)63'-[en,fr], '11H(COSMAS & DAMIAN)64'-[en,fr], '11H(COSMAS & DAMIAN)68'-[en,fr],
    '11H(COSMAS & DAMIAN)681'-[en,fr], '11H(COSMAS & DAMIAN)69'-[en,fr], '11H(CRISPIN & CRISPINIAN)41'-[en,fr],
    '11H(CRISPIN & CRISPINIAN)411'-[en,fr], '11H(CRISPIN & CRISPINIAN)412'-[en,fr],
    '11H(CRISPIN & CRISPINIAN)6'-[en,fr], '11H(CRISPIN & CRISPINIAN)61'-[en,fr],
    '11H(CRISPIN & CRISPINIAN)611'-[en,fr], '11H(CRISPIN & CRISPINIAN)62'-[en,fr],
    '11H(CRISPIN & CRISPINIAN)63'-[en,fr], '11H(CRISPIN & CRISPINIAN)64'-[en,fr],
    '11H(CRISPIN & CRISPINIAN)68'-[en,fr], '11H(CRISPIN & CRISPINIAN)69'-[fr], '11H(CYRICUS & JULITTA)6'-[en,fr],
    '11H(CYRICUS & JULITTA)61'-[en,fr], '11H(CYRICUS & JULITTA)62'-[en,fr], '11H(CYRICUS & JULITTA)63'-[en,fr],
    '11H(CYRICUS & JULITTA)68'-[en,fr], '11H(CYRICUS & JULITTA)69'-[en,fr], '11H(GERVASE & PROTASE)3'-[en,fr],
    '11H(GERVASE & PROTASE)31'-[en,fr], '11H(GERVASE & PROTASE)32'-[en,fr], '11H(GERVASE & PROTASE)33'-[en,fr],
    '11H(GERVASE & PROTASE)34'-[en,fr], '11H(GERVASE & PROTASE)35'-[en,fr], '11H(GERVASE & PROTASE)36'-[en,fr],
    '11H(GERVASE & PROTASE)37'-[en,fr], '11H(GERVASE & PROTASE)6'-[en,fr], '11H(GERVASE & PROTASE)61'-[en,fr],
    '11H(GERVASE & PROTASE)68'-[en,fr], '11H(GERVASE & PROTASE)69'-[en,fr], '11H(GERVASE & PROTASE)81'-[en,fr],
    '11H(GERVASE & PROTASE)811'-[en,fr], '11H(GERVASE & PROTASE)82'-[en,fr], '11H(JOHN & PAUL)6'-[fr],
    '11H(JOHN & PAUL)68'-[fr], '11H(JOHN & PAUL)69'-[fr], '71B42'-[en], '71B421'-[en], '71B4211'-[en], '71B422'-[en],
    '71B42211'-[en], '73A11'-[en], '73A12'-[en], '73A14'-[en], '73A141'-[en], '73A15'-[en], '73A16'-[en],
    '73A183'-[en], '73C11'-[en], '73C112'-[en], '73C12'-[en], '73C121'-[en], '73C1211'-[en], '73C122'-[en],
    '73C13'-[en], '73C1322'-[en], '73C1332'-[en], '73C13321'-[en], '73C1333'-[en], '73C1334'-[en], '73C13341'-[en],
    '73C1335'-[en], '73C1336'-[en], '73C1337'-[en], '73C134'-[en], '73C135'-[en], '73C1352'-[en], '73C13521'-[en],
    '73C1353'-[en], '73C135311'-[en], '73C13532'-[en], '73C135321'-[en], '73C135322'-[en], '73C135323'-[en],
    '73C13533'-[en]
]).


% D-EH-A : les 245 lignes dont la suffisante porte encore, par H1, une liste jugée impure (dérivation par l'oracle ;
% remplace h1_impures.tsv, voir l'en-tête)
impures_en_defaut([
    '11H(ANSELM)3'-[fr], '11H(ANSELM)31'-[fr], '11H(ANSELM)32'-[fr], '11H(ANSELM)33'-[fr], '11H(ANSELM)34'-[fr],
    '11H(ANSELM)35'-[fr], '11H(ANSELM)36'-[fr], '11H(ANSELM)37'-[fr], '11H(DONATUS)51'-[fr], '11H(DONATUS)52'-[fr],
    '11H(DONATUS)6'-[fr], '11H(DONATUS)68'-[fr], '11H(DONATUS)69'-[fr], '11H(EUSTACE)3'-[en,fr],
    '11H(EUSTACE)31'-[en,fr], '11H(EUSTACE)32'-[en,fr], '11H(EUSTACE)33'-[en,fr], '11H(EUSTACE)34'-[en,fr],
    '11H(EUSTACE)35'-[en,fr], '11H(EUSTACE)36'-[en,fr], '11H(EUSTACE)37'-[en,fr], '11H(EUSTACE)6'-[en,fr],
    '11H(EUSTACE)61'-[en,fr], '11H(EUSTACE)62'-[en,fr], '11H(EUSTACE)68'-[en,fr], '11H(EUSTACE)69'-[en,fr],
    '11H(FIDELIS)6'-[en], '11H(FIDELIS)68'-[en,fr], '11H(FIDELIS)69'-[en], '11H(FRANCIS OF PAOLA)34'-[fr],
    '11H(FRANCIS OF PAOLA)51'-[fr], '11H(FRANCIS OF PAOLA)52'-[fr], '11H(FRANCIS OF PAOLA)53'-[fr],
    '11H(HUGH OF LINCOLN)51'-[en], '11H(HUGH OF LINCOLN)52'-[en], '11H(IGNATIUS OF ANTIOCH)6'-[en,fr],
    '11H(IGNATIUS OF ANTIOCH)68'-[en,fr], '11H(IGNATIUS OF ANTIOCH)69'-[en], '11H(ISIDORE)51'-[en],
    '11H(ISIDORE)52'-[en], '11H(JOHN OF THE CROSS)3'-[en], '11H(JOHN OF THE CROSS)31'-[en],
    '11H(JOHN OF THE CROSS)32'-[en], '11H(JOHN OF THE CROSS)33'-[en], '11H(JOHN OF THE CROSS)34'-[en],
    '11H(JOHN OF THE CROSS)341'-[en], '11H(JOHN OF THE CROSS)35'-[en], '11H(JOHN OF THE CROSS)36'-[en],
    '11H(JOHN OF THE CROSS)37'-[en], '11H(JOSEPH OF ARIMATHAEA)3'-[en], '11H(JOSEPH OF ARIMATHAEA)31'-[en],
    '11H(JOSEPH OF ARIMATHAEA)32'-[en], '11H(JOSEPH OF ARIMATHAEA)33'-[en], '11H(JOSEPH OF ARIMATHAEA)34'-[en,fr],
    '11H(JOSEPH OF ARIMATHAEA)35'-[en], '11H(JOSEPH OF ARIMATHAEA)36'-[en], '11H(JOSEPH OF ARIMATHAEA)37'-[en],
    '11H(JOSEPH OF ARIMATHAEA)41'-[en,fr], '11H(JOSEPH OF ARIMATHAEA)42'-[en,fr], '11H(LIVINUS)6'-[en],
    '11H(LIVINUS)61'-[en], '11H(LIVINUS)68'-[en], '11H(LIVINUS)69'-[en], '11H(MARTYRS OF JAPAN)6'-[en],
    '11H(MARTYRS OF JAPAN)68'-[en], '11H(MARTYRS OF JAPAN)69'-[en], '11H(MARTYRS OF MAROC)6'-[en,fr],
    '11H(MARTYRS OF MAROC)68'-[en,fr], '11H(MARTYRS OF MAROC)69'-[en,fr], '11H(NICHOLAS OF TOLENTINO)3'-[en],
    '11H(NICHOLAS OF TOLENTINO)31'-[en], '11H(NICHOLAS OF TOLENTINO)32'-[en], '11H(NICHOLAS OF TOLENTINO)33'-[en],
    '11H(NICHOLAS OF TOLENTINO)34'-[en,fr], '11H(NICHOLAS OF TOLENTINO)35'-[en], '11H(NICHOLAS OF TOLENTINO)36'-[en],
    '11H(NICHOLAS OF TOLENTINO)37'-[en], '11H(NICHOLAS OF TOLENTINO)41'-[fr], '11H(NICHOLAS OF TOLENTINO)51'-[en],
    '11H(NICHOLAS OF TOLENTINO)52'-[en], '11H(NICHOLAS OF TOLENTINO)53'-[en], '11H(NICHOLAS OF TOLENTINO)54'-[en,fr],
    '11H(RAYMUND)51'-[en], '11H(THOMAS AQUINAS)3'-[en], '11H(THOMAS AQUINAS)31'-[en], '11H(THOMAS AQUINAS)32'-[en],
    '11H(THOMAS AQUINAS)33'-[en], '11H(THOMAS AQUINAS)34'-[en,fr], '11H(THOMAS AQUINAS)35'-[en,fr],
    '11H(THOMAS AQUINAS)36'-[en], '11H(THOMAS AQUINAS)37'-[en,fr], '11H(THOMAS AQUINAS)41'-[fr],
    '11H(THOMAS AQUINAS)51'-[fr], '11H(THOMAS AQUINAS)7'-[fr], '11H(THOMAS BECKET)51'-[fr], '11H(THOMAS BECKET)6'-[fr],
    '11H(THOMAS BECKET)61'-[fr], '11H(THOMAS BECKET)68'-[fr], '11H(THOMAS BECKET)681'-[fr],
    '11H(THOMAS BECKET)682'-[fr], '11H(THOMAS BECKET)69'-[fr], '11H(THOMAS OF VILLANUEVA)0'-[en],
    '11H(THOMAS OF VILLANUEVA)1'-[en], '11H(THOMAS OF VILLANUEVA)11'-[en], '11H(THOMAS OF VILLANUEVA)119'-[en],
    '11H(THOMAS OF VILLANUEVA)12'-[en], '11H(THOMAS OF VILLANUEVA)13'-[en], '11H(THOMAS OF VILLANUEVA)131'-[en],
    '11H(THOMAS OF VILLANUEVA)2'-[en], '11H(THOMAS OF VILLANUEVA)3'-[en], '11H(THOMAS OF VILLANUEVA)31'-[en],
    '11H(THOMAS OF VILLANUEVA)32'-[en], '11H(THOMAS OF VILLANUEVA)33'-[en], '11H(THOMAS OF VILLANUEVA)34'-[en],
    '11H(THOMAS OF VILLANUEVA)35'-[en], '11H(THOMAS OF VILLANUEVA)36'-[en], '11H(THOMAS OF VILLANUEVA)37'-[en],
    '11H(THOMAS OF VILLANUEVA)41'-[en,fr], '11H(THOMAS OF VILLANUEVA)5'-[en], '11H(THOMAS OF VILLANUEVA)59'-[en],
    '11H(THOMAS OF VILLANUEVA)6'-[en], '11H(THOMAS OF VILLANUEVA)68'-[en], '11H(THOMAS OF VILLANUEVA)69'-[en],
    '11H(THOMAS OF VILLANUEVA)7'-[en], '11H(THOMAS OF VILLANUEVA)8'-[en], '11H(THOMAS OF VILLANUEVA)81'-[en],
    '11H(THOMAS OF VILLANUEVA)82'-[en], '11H(THOMAS OF VILLANUEVA)83'-[en], '11H(THOMAS OF VILLANUEVA)84'-[en],
    '11H(THOMAS OF VILLANUEVA)9'-[en], '11H(VINCENT DE PAUL)3'-[en], '11H(VINCENT DE PAUL)31'-[en],
    '11H(VINCENT DE PAUL)32'-[en], '11H(VINCENT DE PAUL)33'-[en], '11H(VINCENT DE PAUL)34'-[en],
    '11H(VINCENT DE PAUL)35'-[en], '11H(VINCENT DE PAUL)36'-[en], '11H(VINCENT DE PAUL)37'-[en],
    '11H(VINCENT DE PAUL)42'-[en], '11H(VINCENT DE PAUL)43'-[en], '11H(WILLIAM OF AQUITAINE)3'-[en,fr],
    '11H(WILLIAM OF AQUITAINE)31'-[en,fr], '11H(WILLIAM OF AQUITAINE)32'-[en,fr],
    '11H(WILLIAM OF AQUITAINE)33'-[en,fr], '11H(WILLIAM OF AQUITAINE)34'-[en,fr],
    '11H(WILLIAM OF AQUITAINE)35'-[en,fr], '11H(WILLIAM OF AQUITAINE)36'-[en,fr],
    '11H(WILLIAM OF AQUITAINE)37'-[en,fr], '92B2911'-[fr], '92B29111'-[fr], '92B29112'-[fr], '92B29113'-[fr],
    '92B2912'-[fr], '92B29121'-[fr], '92B29122'-[fr], '92B29123'-[fr], '92N51'-[fr], '92N52'-[fr],
    '96D(SABINE WOMEN)6'-[en,fr], '96D(SABINE WOMEN)61'-[en,fr], '96D(SABINE WOMEN)611'-[en],
    '96D(SABINE WOMEN)68'-[en,fr], '96D(SABINE WOMEN)69'-[en,fr], '98B(CURTIUS, M.)6'-[en,fr],
    '98B(CURTIUS, M.)68'-[fr], '98B(CURTIUS, M.)69'-[en,fr], '98B(DAMON)6'-[en,fr], '98B(DAMON)61'-[en,fr],
    '98B(DAMON)68'-[en,fr], '98B(DAMON)69'-[en,fr], '98B(SEXTUS, M.)5'-[en,fr], '98B(SEXTUS, M.)51'-[en,fr],
    '98C(DION\'S WIFE)6'-[en,fr], '98C(DION\'S WIFE)61'-[en,fr], '98C(DION\'S WIFE)68'-[en,fr],
    '98C(DION\'S WIFE)69'-[en,fr], '98C(HASDRUBAL\'S WIFE)6'-[en,fr], '98C(HASDRUBAL\'S WIFE)68'-[en,fr],
    '98C(HASDRUBAL\'S WIFE)69'-[en,fr], '98C(ROMAN WOMEN)5'-[en], '98C(ROMAN WOMEN)51'-[en],
    '98C(SESTOS, WOMAN OF)6'-[en,fr], '98C(SESTOS, WOMAN OF)68'-[en,fr], '98C(SESTOS, WOMAN OF)69'-[en,fr],
    '98C(SPARTAN WOMEN)4'-[en,fr], '98C(SPARTAN WOMEN)41'-[en]
]).
% D-EH-A : « leur épuration relève de D2 (ressources), hors E-H ; toute variation se voit ». R-P est une telle épuration :
% sur les lignes dont le libellé écrit le possesseur, la liste héritée ne se pose plus sur sa variable. L'ensemble attendu
% est exactement l'ensemble publié, moins ces 17 lignes avec R-P. Les trois lignes en de 11H(MARTYRS OF MAROC) restent en
% défaut : leur liste porte encore « MARTYRS ».
impures_attendues(Cles) :-
    cles_publiees(impures_en_defaut, P),
    (   etat_rp(sans) -> Cles = P
    ;   findall(K, ligne_relationnelle_nl(K, _, possesseur(_)), R0), sort(R0, R), ord_subtract(P, R, Cles) ).

cles_publiees(Pred, Cles) :-
    call(Pred, Es), findall(N-L, ( member(N-Ls, Es), member(L, Ls) ), C0), sort(C0, Cles).

% la ligne perd une clé du même individu que le nom gardé ; les deux formules sont parcourues ensemble, atome par atome
% (une même variable peut porter des atomes différents dans deux alternatives)
perte_du_meme_individu(l(_, requete(_, F0), _, _, _), l(_, requete(_, F1), _, _, _)) :-
    atomes_alignes(F0, F1, V, O0, O1), V \== personne,
    member(K, O1), meme_individu(K, M), memberchk(M, O0), \+ memberchk(M, O1), !.
atomes_alignes(nom(v(V), O0), nom(v(V), O1), V, O0, O1) :- !.
atomes_alignes(T0, T1, V, O0, O1) :-
    compound(T0), T0 \= v(_), compound(T1), T0 =.. [F|As0], T1 =.. [F|As1],
    membres_apparies(As0, As1, A0, A1), atomes_alignes(A0, A1, V, O0, O1).
membres_apparies([A0|_], [A1|_], A0, A1).
membres_apparies([_|As0], [_|As1], A0, A1) :- membres_apparies(As0, As1, A0, A1).

% la suffisante porte, hors H3, une liste jugée impure
porte_liste_impure(l(_, requete(_, F0), _, _, _)) :-
    sans_branche(F0, F), paires(requete(a, F), P), member(V-O, P), V \== personne, jugement(J, [_|_]), sort(J, O), !.

% les lignes (N-L) d'une liste de Ligne-R qui vérifient un but sur R
cles_qui(But, Lignes, Cles) :- findall(K, ( member(K-R, Lignes), call(But, R) ), C0), sort(C0, Cles).

memes_ensembles(Nom, Obtenu, Publie) :-
    ord_subtract(Obtenu, Publie, EnTrop), ord_subtract(Publie, Obtenu, Manquantes),
    (   EnTrop == [], Manquantes == [] -> true
    ;   length(EnTrop, A), length(Manquantes, B),
        format(user_error, "~n~w : ~d ligne(s) en défaut non publiées, ~d publiée(s) non en défaut~n", [Nom, A, B]),
        forall(( nth1(I, EnTrop, X), I =< 8 ), format(user_error, "    en trop : ~q~n", [X])),
        forall(( nth1(J, Manquantes, Y), J =< 8 ), format(user_error, "    manque : ~q~n", [Y])), fail
    ).

% ===================================================================================================================
% Les cas fixes
% ===================================================================================================================
% cas(Notation, Langue, Origine, Attendus) ; Attendus : V-Borne, une par variable qui porte un atome nom ;
%   ex(K, Ks)  la liste nouvelle est exactement Ks (K : le mot du libellé)
%   h3(Ks)     forme H3 (v(personne)) : liste inchangée

% --- lignes nommées (ANALYSE_303, § 4) ; ancêtres « story of » : [K] ---
cas('71H1451', en, nomme, [e_1_1-ex('DAVID', ['DAVID']), e_1_3-ex('GOLIATH', ['GOLIATH']), e_1_7-ex('SAUL', ['SAUL'])]).
cas('71H1451', fr, nomme, [e_1_1-ex('DAVID', ['DAVID']), e_1_6-ex('GOLIATH', ['GOLIATH']), e_1_8-ex('SAUL', ['SAUL'])]).
cas('73A23321', en, nomme, [e_1_6-ex('JOACHIM', ['JOACHIM'])]).
cas('71C33261', fr, nomme, [e_1_4-ex('TAMAR', ['TAMAR']), e_1_8-ex('JUDA', ['JUDA']), e_1_10-ex('TIMNA', ['TIMNA'])]).
cas('96B324', en, nomme, [e_1_1-ex('IARBAS', ['IARBAS']), e_1_4-ex('JUPITER', ['JUPITER']), e_1_8-ex('MERCURY', ['MERCURY']),
                          e_1_10-ex('AENEAS', ['AENEAS'])]).

% --- H1 et H3 dans la même ligne, ou H3 seul (cas choisis) ---
cas('73A231', en, choisi, [e_1_3-ex('ANNA', ['ANNA']), e_1_7-ex('EMERENTIA', ['EMERENTIA']), e_1_9-ex('STOL', ['STOL']),
                           personne-h3(['ANNA', 'JOACHIM'])]).
cas('71F3781', en, choisi, [e_1_3-ex('SAMSON', ['SAMSON']), e_1_5-ex('GAZA', ['GAZA']), personne-h3(['DELILAH', 'SAMSON'])]).
cas('71F3781', fr, choisi, [e_1_2-ex('GAZA', ['GAZA']), e_1_4-ex('SAMSON', ['SAMSON']), personne-h3(['DALILA', 'SAMSON'])]).
cas('71A814', fr, choisi, [e_1_1-ex('ABEL', ['ABEL'])]).
cas('71A814', en, choisi, [personne-h3(['ABEL', 'CAIN'])]).
cas('71H141', en, choisi, [personne-h3(['DAVID', 'GOLIATH']), a1_e_1_3-ex('DAVID', ['DAVID']), a1_e_1_5-ex('GOLIATH', ['GOLIATH']),
                           e_1_17-ex('ELAH', ['ELAH']), e_1_5-ex('ISRAELITES', ['ISRAELITES']), e_1_8-ex('PHILISTINES', ['PHILISTINES'])]).
cas('96D(ANNA)1', en, choisi, [e_1_3-ex('DIDO', ['DIDO']), personne-h3(['ANNA', 'ANNE'])]).
cas('11A2', en, choisi, [e_1_2-ex('DIVINE NATURE', ['DIVINE NATURE'])]).

% --- D-EH-P : les paires (individu et récit) : [K] seul ---
cas('11H(COSMAS & DAMIAN)51', en, paire, [e_1_1-ex('COSMAS', ['COSMAS']), e_1_4-ex('DAMIAN', ['DAMIAN'])]).
cas('11H(COSMAS & DAMIAN)51', fr, paire, [e_1_1-ex('STS COME', ['STS COME']), e_1_4-ex('DAMIEN', ['DAMIEN']), e_1_23-ex('MAURE', ['MAURE'])]).
cas('95A(PELIAS & NELEUS)2', fr, paire, [e_1_1-ex('PELIAS', ['PELIAS'])]).

% --- « story of » (classe et scène) : [K] ; BAPTIST / JOHN et BABEL / TOWER sont des limites connues ---
cas('73A11', en, histoire, [e_1_6-ex('JOHN', ['JOHN']), e_1_8-ex('BAPTIST', ['BAPTIST']), e_1_10-ex('ZACHARIAS', ['ZACHARIAS'])]).
cas('71B42', en, histoire, [e_1_2-ex('TOWER', ['TOWER']), e_1_4-ex('BABEL', ['BABEL'])]).
cas('71B251', en, histoire, [e_1_1-ex('ENOCH', ['ENOCH'])]).
cas('71B251', fr, histoire, [e_1_1-ex('HENOK', ['HENOK'])]).

% --- contre-exemples de la v0.2 (D-EH-A) : la liste déclarée reste entière, impuretés comprises (limite connue) ---
cas('98B(DAMON)6', fr, limite, [e_1_5-ex('DAMON', ['DAMON', 'PHINTIAS'])]).
cas('11H(NICHOLAS OF TOLENTINO)54', en, limite, [e_1_1-ex('NICHOLAS OF TOLENTINO', ['AUGUSTINE', 'NICHOLAS OF TOLENTINO', 'NICOLAS DE TOLENTINO'])]).
cas('92B2911', fr, limite, [e_1_2-ex('VULCAIN', ['CYCLOPES', 'VULCAIN', 'VULCAN'])]).

% --- tirage à graine fixe (20261226) ---
cas('11H(JEROME)35', fr, tirage, [e_1_1-ex('JEROME', ['HIERONYMUS', 'JEROME'])]).
cas('96B12', en, tirage, [e_1_13-ex('POLYDORUS', ['POLYDORUS']), e_1_20-ex('POLYDORUS', ['POLYDORUS']), e_1_22-ex('AENEAS', ['AENEAS'])]).
cas('11H(FRANCIS OF SALES)7', fr, tirage, [e_1_1-ex('FRANCOIS DE SALES', ['FRANCIS OF SALES', 'FRANCOIS DE SALES']),
                                           e_1_7-ex('GENEVE', ['GENEVE']), e_1_9-ex('DOCTEUR', ['DOCTEUR'])]).
cas('11H(IGNATIUS)82', fr, tirage, [e_1_19-ex('IGNACE DE LOYOLA', ['IGNACE DE LOYOLA', 'IGNATIUS'])]).
cas('11H(PETER NOLASCO)35', fr, tirage, [e_1_5-ex('PIERRE NOLASQUE', ['PETER NOLASCO', 'PIERRE NOLASQUE'])]).
cas('11H(CHARLES BORROMEO)411', en, tirage, [e_1_1-ex('CHARLES BORROMEO', ['CHARLES BORROMEE', 'CHARLES BORROMEO'])]).
cas('92I212131', en, tirage, [e_1_6-ex('PELEUS', ['PELEE', 'PELEUS']), e_1_8-ex('THETIS', ['THETIS']), e_1_12-ex('CHIRON', ['CHIRON'])]).
cas('92B312', en, tirage, [e_1_7-ex('APOLLO', ['APOLLO', 'APOLLON', 'PHEBUS', 'PHOEBUS']),
                           personne-h3(['APOLLO', 'APOLLON', 'PHEBUS', 'PHOEBUS'])]).
cas('11H(ANDREW CORSINI)35', en, tirage, [e_1_4-ex('ANDREW CORSINI', ['ANDRE CORSINI', 'ANDREW CORSINI'])]).
cas('94L2', fr, tirage, [e_1_4-ex('HERCULE', ['HERACLES', 'HERCULE', 'HERCULES'])]).
cas('11H(PETER NOLASCO)0', fr, tirage, [e_1_1-ex('PIERRE NOLASQUE', ['PETER NOLASCO', 'PIERRE NOLASQUE'])]).
cas('71K2821', en, tirage, [e_1_1-ex('AHAZIAH', ['AHAZIAH'])]).
cas('71L185', fr, tirage, [e_1_3-ex('JOAS', ['JOAS'])]).
cas('11H(RAYMUND)6', fr, tirage, [e_1_1-ex('RAYMOND', ['DOMINICAN', 'RAIMOND', 'RAYMOND', 'RAYMOND DE PEÑAFORT', 'RAYMUND']),
                                  e_1_3-ex('PEÑAFORT', ['PEÑAFORT']), e_1_13-ex('NOTRE-DAME-DE-LA-MERCI', ['NOTRE-DAME-DE-LA-MERCI'])]).
cas('98B(CORVUS, M.V.)41', fr, tirage, [e_1_1-ex('MARCUS VALERIUS CORVUS', ['CORVINUS', 'CORVUS, M.V.', 'MARCUS VALERIUS CORVUS']),
                                        e_1_28-ex('GAULOIS', ['GAULOIS'])]).
cas('71L1312', en, tirage, [e_1_1-ex('ASA', ['ASA']), e_1_5-ex('GOD', ['GOD'])]).
cas('71L2323', fr, tirage, [e_1_24-ex('JUDA', ['JUDA']), a1_e_1_4-ex('ACHAZ', ['ACHAZ']), a1_e_1_7-ex('SYRIE', ['SYRIE']),
                            a1_e_1_9-ex('ISRAEL', ['ISRAEL'])]).
cas('98B(HARPAGUS)6', fr, tirage, [e_1_5-ex('HARPAGE', ['HARPAGE', 'HARPAGUS'])]).
cas('98B(CURTIUS, M.)6', fr, tirage, [e_1_5-ex('MARCUS CURTIUS', ['CURTIUS, M.', 'MANLIUS', 'MARCUS CURTIUS'])]).   % limite connue
cas('11H(LAURENCE)34', en, tirage, [e_1_4-ex('LAURENCE', ['LAURENCE', 'LAURENT', 'LAURENT DE ROME'])]).
cas('98B(AUGUSTUS)9', fr, tirage, [e_1_3-ex('AUGUSTUS', ['AUGUSTE', 'AUGUSTUS'])]).
cas('94L327', en, tirage, [e_1_2-ex('CRETAN', ['CRETAN']), e_1_7-ex('HERCULES', ['HERACLES', 'HERCULE', 'HERCULES'])]).
cas('11H(PETER MARTYR)69', en, tirage, [e_1_9-ex('PETER MARTYR', ['PETER MARTYR', 'PETER MARTYR OF VERONA', 'PIERRE MARTYR', 'PIERRE MARTYR DE VERONE'])]).
cas('92D1523', fr, tirage, [e_1_1-ex('CUPIDON', ['CUPID', 'CUPIDON', 'EROS'])]).
cas('94L5121', fr, tirage, [e_1_1-ex('HERCULE', ['HERACLES', 'HERCULE', 'HERCULES']), e_1_3-ex('ALCESTE', ['ALCESTE'])]).
cas('98B(POMPEIUS, S.)5', fr, tirage, [e_1_5-ex('SEXTUS POMPEIUS', ['POMPEIUS, S.', 'SEXTUS POMPEIUS'])]).
cas('98B(AURELIAN)51', en, tirage, [e_1_4-ex('AURELIAN', ['AURELIAN', 'AURELIEN']), e_1_7-ex('ROMAN', ['ROMAN']),
                                    e_1_12-ex('ZENOBIA', ['ZENOBIA']), e_1_16-ex('PALMYRA', ['PALMYRA']), e_1_19-ex('TETRICUS', ['TETRICUS'])]).
cas('92F29', fr, tirage, [e_1_8-ex('ESCULAPE', ['AESCULAPIUS', 'ASCLEPIUS', 'ESCULAPE'])]).
cas('11H(JEROME)52', fr, tirage, [e_1_8-ex('JEROME', ['HIERONYMUS', 'JEROME'])]).
cas('94L241', fr, tirage, [e_1_1-ex('HERCULE', ['HERACLES', 'HERCULE', 'HERCULES']), e_1_16-ex('PAN', ['PAN']),
                           e_1_21-ex('OMPHALE', ['OMPHALE'])]).
cas('92H19', fr, tirage, [e_1_8-ex('NEPTUNE', ['NEPTUNE', 'POSEIDON'])]).
% tirage de la v0.2 ; la liste de l'ancêtre change avec R-P (section « R-P ») : le mot « Maroc » ne porte plus alors que
% lui-même (H-2) et la personne s'ajoute sur v(personne) (H-3, forme inchangée)
cas('11H(MARTYRS OF MAROC)68', fr, tirage, Att) :- etat_rp(E), cas_martyrs(E, Att).
cas('91B11279', en, tirage, [e_1_7-ex('OCEANUS', ['OCEAN', 'OCEANUS']), personne-h3(['OCEAN', 'OCEANUS'])]).
cas('92B1226', fr, tirage, [e_1_1-ex('JUPITER', ['JUPITER', 'ZEUS'])]).
cas('95A(NEOPTOLEMUS)79', en, tirage, [e_1_1-ex('NEOPTOLEMUS', ['NEOPTOLEME', 'NEOPTOLEMUS'])]).
cas('94M68', fr, tirage, [e_1_3-ex('THESEE', ['THESEE']), e_1_5-ex('LYCOMEDE', ['LYCOMEDE']), e_1_9-ex('SCYROS', ['SCYROS']),
                          e_1_12-ex('THESEE', ['THESEE', 'THESEUS'])]).
cas('11H(ELOI)3', en, tirage, [e_1_4-ex('ELOI', ['ELIGIUS', 'ELOI'])]).
cas('71L2745', en, tirage, [e_1_1-ex('JOSIAH', ['JOSIAH']), e_1_12-ex('JERUSALEM', ['JERUSALEM'])]).
cas('11H(DONATUS)68', fr, tirage, [e_1_1-ex('DONAT', ['DONAT', 'DONAT D\'AREZZO', 'DONATIEN', 'DONATUS', 'DONATUS OF AREZZO'])]).

cas_martyrs(E, [e_1_10-ex('STS MARTYRS', ['STS MARTYRS'])|Att]) :-
    liste_ancetre(E, '11H(MARTYRS OF MAROC)', fr, Ks),
    (   E == sans -> Att = [e_1_14-ex('MAROC', Ks)] ; Att = [e_1_14-ex('MAROC', ['MAROC']), personne-h3(Ks)] ).

% ===================================================================================================================
% Le contrôle (pur : une ligne d'avant, une ligne d'après)
% ===================================================================================================================

% les paires Variable-ListeDeNoms d'une formule (les doublons sont gardés)
paire_de(T, V-Ks) :- sous_terme(nom(v(V), Ks), T).
sous_terme(T, T).
sous_terme(S, T) :- compound(T), T \= v(_), T =.. [_|As], member(A, As), sous_terme(S, A).

paires(requete(_, F), Ps) :- !, findall(V-Ks, ( paire_de(F, V-Ks0), sort(Ks0, Ks) ), Ps).
paires(aucune, []).

% N implique O par pur retrait de clés (formules sans négation : une liste de noms plus courte est plus forte)
implique(requete(Id, N), requete(Id, O)) :- !, implique_(N, O).
implique(aucune, aucune) :- !.
implique_(nom(V, L1), nom(V, L0)) :- !, L1 \== [], sort(L1, S1), sort(L0, S0), ord_subset(S1, S0).
implique_(ou(Ns), ou(Os)) :- !, forall(member(N, Ns), ( member(O, Os), implique_(N, O) -> true )).
implique_(ou(Ns), O) :- !, forall(member(N, Ns), implique_(N, O)).
implique_(N, ou(Os)) :- !, member(O, Os), implique_(N, O), !.
implique_(et(Ns), et(Os)) :- !,
    forall(member(O, Os), ( member(N, Ns), implique_(N, O) -> true )),
    forall(member(N, Ns), ( member(O, Os), implique_(N, O) -> true )).
implique_(X, X).

% les raisons posées par les étapes d'ensemble de compiler_tout.pl : compiler/3, seul, ne les rend pas
raison_d_ensemble(R) :-
    functor(R, F, _),
    memberchk(F, [collision_de_soeurs, divergence_des_langues, defaut_de_ressource, defaut_de_ressource_importe,
                  negation_de_modificateur, genitif_lu_comme_identite, absolue_lue_comme_apposition, repere_temporel_perdu,
                  adversaire_mal_rattache, relation_generalisee, recuperee]).

% les notes de compilation ne rendent pas une ligne partielle (requetes_iconclass.pl, en-tête)
note(R) :- functor(R, F, _), memberchk(F, [lemme_corrige, gerondif_non_reecrit, limite_necessaire, recuperee, renforcee]).

porte_heritage(Rs) :- memberchk(personne_heritee_non_liee, Rs).

% violation(+Borne..., +Avant, +Apres, -X) : les invariants, pour toute ligne ; Ensemble = oui si Apres a passé les étapes
% d'ensemble (index complet), non si elle sort de compiler/3
violation(_, l(T, _, _, _, _), l(T2, _, _, _, _), type_change(T, T2)) :- T \== T2.
violation(_, l(_, S0, _, _, _), l(_, S1, _, _, _), suffisante_pas_un_retrait(S1)) :- \+ implique(S1, S0).
violation(_, l(_, _, N0, _, _), l(_, _, N1, _, _), necessaire_pas_un_retrait(N1)) :- \+ implique(N1, N0).
violation(_, _, l(_, S1, N1, _, _), necessaire_non_impliquee_par_la_suffisante(V, Ks)) :-
    paires(N1, PN), paires(S1, PS), member(V-Kn, PN), \+ ( member(V-Ks0, PS), ord_subset(Ks0, Kn) ),
    member(V-Ks, PS), !.
violation(_, l(_, S0, _, _, _), l(_, S1, _, _, _), h3_change(P0, P1)) :-
    paires(S0, A), paires(S1, B),
    findall(K, member(personne-K, A), P00), sort(P00, P0), findall(K, member(personne-K, B), P10), sort(P10, P1), P0 \== P1.
violation(_, l(_, _, _, _, R0), l(_, _, _, _, R1), raison_personne_heritee_non_liee(avant(A), apres(B))) :-
    ( porte_heritage(R0) -> A = presente ; A = absente ), ( porte_heritage(R1) -> B = presente ; B = absente ), A \== B.
violation(oui, l(_, _, _, St0, _), l(_, _, _, compilee, _), gagne_compilee(St0)) :- St0 \== compilee.
violation(non, l(_, _, _, St0, R0), l(_, _, _, compilee, _), gagne_compilee(St0, Bloquantes)) :-
    St0 \== compilee, exclude(raison_d_ensemble, R0, Rs1), exclude(note, Rs1, Bloquantes), Bloquantes \== [].

% le contrôle des bornes d'un cas fixe
violation_bornes(Att, l(_, S1, _, _, _), X) :-
    paires(S1, P),
    (   member(V-B, Att), \+ memberchk(V-_, P), X = variable_disparue(V, B)
    ;   member(V-Ks, P), \+ memberchk(V-_, Att), X = variable_inattendue(V, Ks)
    ;   member(V-Ks, P), memberchk(V-B, Att), borne(B, Att0), Ks \== Att0, X = liste_non_attendue(V, Ks, attendu(Att0))
    ).
borne(ex(_, Ks0), Ks) :- sort(Ks0, Ks).
borne(h3(Ks0), Ks) :- sort(Ks0, Ks).

violations_fixes(Att, Avant, Apres, Vs) :-
    findall(X, ( violation(non, Avant, Apres, X) ; violation_bornes(Att, Apres, X) ), Vs0), sort(Vs0, Vs).

% ===================================================================================================================
% Compilation
% ===================================================================================================================

apres(N, L, l(T, Su, Ne, St, Rs)) :-
    once(requetes_iconclass:compiler(N, L, compilation(N, L, T, Su, Ne, St, Rs, _))).

ligne_avant(N, L, R) :- ( avant(N, L, R0) -> R = R0 ; throw(error(existence_error(ligne_d_avant, N-L), _)) ).

verifier_cas(N, L) :-
    cas(N, L, _, Att), !,
    ligne_avant(N, L, A), apres(N, L, B),
    violations_fixes(Att, A, B, Vs),
    (   Vs == [] -> true
    ;   format(user_error, "~n~w ~w~n", [N, L]), forall(member(V, Vs), format(user_error, "    ~q~n", [V])), fail
    ).

graine(G) :- ( getenv('OEDIPAMAAS_GRAINE_HERITAGE', A), A \== '' -> atom_number(A, G) ; G = 20261226 ).
taille(T) :- ( getenv('OEDIPAMAAS_TAILLE_HERITAGE', A), A \== '' -> atom_number(A, T) ; T = 150 ).

a_heritage_h1(l(Ty, requete(_, F), _, _, _)) :- memberchk(Ty, [scene, classe]),
    once(( paire_de(F, V-Ks), V \== personne, Ks = [_, _|_] )).
a_heritage_h3(l(Ty, requete(_, F), _, _, _)) :- memberchk(Ty, [scene, classe]),
    once(( paire_de(F, personne-Ks), Ks = [_, _|_] )).

% filtres de tirage (N-L en sus de la ligne) : héritage H1 selon la nature de l'ancêtre
h1_declarant(N-L, R) :- a_heritage_h1(R), ancetre_personne(N, L, _, declarant(_, _)).
h1_non_declarant(N-L, R) :- a_heritage_h1(R), ancetre_personne(N, L, _, non_declarant(_)).

tirage(Filtre, Graine, Taille, E) :-
    findall(N-L, ( avant(N, L, R), filtre(Filtre, N-L, R) ), P0), sort(P0, P),
    set_random(seed(Graine)), random_permutation(P, Q),
    length(Q, Lq), Lg is min(Taille, Lq), length(E, Lg), append(E, _, Q).

filtre(h1_declarant, K, R) :- !, h1_declarant(K, R).
filtre(h1_non_declarant, K, R) :- !, h1_non_declarant(K, R).
filtre(F, _, R) :- call(F, R).

% les lignes en échec d'une propriété, avec la graine ; la première est montrée en entier
sans_echec(Nom, Graine, Echecs) :-
    (   Echecs == [] -> true
    ;   length(Echecs, NE), format(user_error, "~n~w : ~d ligne(s) en échec (graine ~d)~n", [Nom, NE, Graine]),
        forall(( nth1(I, Echecs, E), I =< 5 ), format(user_error, "    ~q~n", [E])), fail
    ).

% ===================================================================================================================
% Le contrôle lui-même, sur des formules écrites ici (sans base)
% ===================================================================================================================

:- begin_tests(heritage_noms_controle).

test(implique_retrait_positif) :-
    implique(requete(a, et([nom(v(x), ['DAVID']), type(v(y), tete)])),
             requete(a, et([nom(v(x), ['DAVID', 'GOLIATH']), type(v(y), tete)]))).
test(implique_ajout_negatif, [fail]) :-
    implique(requete(a, nom(v(x), ['DAVID', 'SAUL'])), requete(a, nom(v(x), ['DAVID', 'GOLIATH']))).
test(implique_conjonction_perdue_negatif, [fail]) :-
    implique(requete(a, nom(v(x), ['DAVID'])), requete(a, et([nom(v(x), ['DAVID']), type(v(y), tete)]))).
test(implique_conjonction_ajoutee_negatif, [fail]) :-
    implique(requete(a, et([nom(v(x), ['DAVID']), nom(v(personne), ['DAVID'])])), requete(a, nom(v(x), ['DAVID']))).
% DIS (v0.2) : « Peter the Martyr » est une épithète (a) ; « Peter, Martyr » sans déterminant n'établit rien
phrase_dis(epithete, [mot(1, 'Peter', 'Peter', 'PROPN', [], 0, root, 0, 5),
                      mot(2, the, the, 'DET', ['Definite'='Def', 'PronType'='Art'], 3, det, 6, 9),
                      mot(3, 'Martyr', 'Martyr', 'PROPN', [], 1, appos, 10, 16)]).
phrase_dis(virgule_nue, [mot(1, 'Peter', 'Peter', 'PROPN', [], 0, root, 0, 5), mot(2, ',', ',', 'PUNCT', [], 3, punct, 5, 6),
                         mot(3, 'Martyr', 'Martyr', 'PROPN', [], 1, appos, 7, 13)]).
dis_avant(requete(a, et([nom(v(e_1_1), ['PETER']), nom(v(e_1_3), ['MARTYR']), type(v(e_1_4), tete), meme(v(e_1_1), v(e_1_3)),
                         distincts(v(e_1_1), v(e_1_3))]))).
% la suffisante d'après : celle d'avant privée des conjoints donnés
dis_apres(Otes, requete(a, et(Cs))) :- dis_avant(requete(a, et(Cs0))), exclude({Otes}/[C]>>memberchk(C, Otes), Cs0, Cs).
dis_compare(Phrase, Otes) :-
    phrase_dis(Phrase, Ms), dis_avant(A0), sans_identites_etablies([phrase(Ms)], A0, A), dis_apres(Otes, B), implique(B, A).

test(dis_positif_la_distinction_levee_est_retiree_d_avant) :-
    assertion(\+ ( dis_avant(A), dis_apres([distincts(v(e_1_1), v(e_1_3))], B), implique(B, A) )),   % témoin : sans retrait, refusé
    assertion(dis_compare(epithete, [distincts(v(e_1_1), v(e_1_3))])).
test(dis_negatif_un_autre_conjoint_perdu_fait_toujours_echouer,
     [forall(member(Perdu, [type(v(e_1_4), tete), meme(v(e_1_1), v(e_1_3)), nom(v(e_1_3), ['MARTYR'])]))]) :-
    assertion(\+ dis_compare(epithete, [distincts(v(e_1_1), v(e_1_3)), Perdu])).
test(dis_limite_identite_non_etablie_rien_n_est_retire) :-
    assertion(\+ dis_compare(virgule_nue, [distincts(v(e_1_1), v(e_1_3))])),
    assertion(dis_compare(virgule_nue, [])).
test(implique_liste_vide_limite, [fail]) :- implique(requete(a, nom(v(x), [])), requete(a, nom(v(x), ['DAVID']))).
test(implique_alternatives_confondues_limite) :-
    implique(requete(a, nom(v(x), ['ABEL'])),
             requete(a, ou([nom(v(x), ['ABEL', 'CAIN']), nom(v(x), ['CAIN', 'SETH'])]))).

test(conforme_positif) :-
    conforme(et([nom(v(x), ['B', 'A']), nom(v(y), un(['D']))]), et([nom(v(x), ['A', 'B']), nom(v(y), ['D'])])).
test(conforme_cle_de_trop_negatif, [fail]) :- conforme(nom(v(x), un(['DAVID'])), nom(v(x), ['DAVID', 'GOLIATH'])).
test(conforme_cle_en_moins_negatif, [fail]) :- conforme(nom(v(x), ['HERCULE', 'HERCULES']), nom(v(x), ['HERCULE'])).
test(conforme_autre_nom_negatif, [fail]) :- conforme(nom(v(x), un(['DAVID'])), nom(v(x), ['GOLIATH'])).
test(conforme_conjonction_perdue_limite, [fail]) :- conforme(et([a, nom(v(x), ['A'])]), et([nom(v(x), ['A'])])).
test(conforme_candidats_limite) :- conforme(nom(v(x), un(['GERVASE', 'GERVASE & PROTASE'])), nom(v(x), ['GERVASE'])).

test(gagne_compilee_positif, [nondet]) :-
    violation(non, l(scene, aucune, aucune, partielle, [non_lie([a, b])]), l(scene, aucune, aucune, compilee, []),
              gagne_compilee(_, _)).
test(statut_des_etapes_d_ensemble_limite, [fail]) :-     % compiler/3 rend compilee ce que l'index dégrade ensuite
    violation(non, l(scene, aucune, aucune, partielle, [collision_de_soeurs(x)]), l(scene, aucune, aucune, compilee, []), _).
test(notes_de_compilation_limite, [fail]) :-             % partielle dans l'index par une étape d'ensemble, plus une note
    violation(non, l(scene, aucune, aucune, partielle, [limite_necessaire(x), divergence_des_langues]),
              l(scene, aucune, aucune, compilee, [limite_necessaire(x)]), _).
test(gagne_compilee_index_complet, [nondet]) :-
    violation(oui, l(scene, aucune, aucune, partielle, [collision_de_soeurs(x)]), l(scene, aucune, aucune, compilee, []),
              gagne_compilee(_)).
test(raison_heritee_perdue, [nondet]) :-
    violation(non, l(scene, aucune, aucune, partielle, [personne_heritee_non_liee]), l(scene, aucune, aucune, partielle, []),
              raison_personne_heritee_non_liee(_, _)).
test(raison_heritee_gagnee, [nondet]) :-
    violation(non, l(scene, aucune, aucune, partielle, []), l(scene, aucune, aucune, partielle, [personne_heritee_non_liee]),
              raison_personne_heritee_non_liee(_, _)).

% les deux détecteurs des limites
test(perte_du_meme_individu_positif) :-
    ligne_de(nom(v(x), ['COME', 'COSMAS', 'DAMIAN']), A), ligne_de(nom(v(x), ['COSMAS']), B), perte_du_meme_individu(A, B).
test(perte_d_un_autre_individu_negatif, [fail]) :-
    ligne_de(nom(v(x), ['COSMAS', 'DAMIAN']), A), ligne_de(nom(v(x), ['COSMAS']), B), perte_du_meme_individu(A, B).
test(rien_perdu_limite, [fail]) :- ligne_de(nom(v(x), ['COME', 'COSMAS']), A), perte_du_meme_individu(A, A).
test(liste_impure_positif) :- ligne_de(nom(v(x), ['DAMON', 'PHINTIAS']), A), porte_liste_impure(A).
test(liste_impure_filtree_negatif, [fail]) :- ligne_de(nom(v(x), ['DAMON']), A), porte_liste_impure(A).
test(liste_impure_sur_personne_limite, [fail]) :-     % la forme H3 n'est pas H1
    ligne_de(nom(v(personne), ['DAMON', 'PHINTIAS']), A), porte_liste_impure(A).
test(liste_impure_apres_r_p_positif) :-
    ligne_de(nom(v(x), ['MAROC\'S MARTYRS', 'MARTYRS', 'MARTYRS OF MAROC']), A), porte_liste_impure(A).
test(liste_impure_apres_r_p_negatif, [fail]) :- ligne_de(nom(v(x), ['DION\'S WIFE', 'WIFE OF DION']), A), porte_liste_impure(A).
test(liste_impure_possesseur_seul_limite, [fail]) :- ligne_de(nom(v(x), ['MAROC']), A), porte_liste_impure(A).

% la branche relationnelle
test(sans_branche_positif) :-
    sans_branche(et([ou([nom(v(p), ['A']), relationnelle(v(p), r(pluriel, t, [t], ['A']), v(x), [nom(v(x), ['X'])])]), type(v(y), t)]),
                 F),
    F == et([nom(v(p), ['A']), type(v(y), t)]).
test(sans_branche_cles_differentes_negatif) :-
    B = ou([nom(v(p), ['A']), relationnelle(v(p), r(pluriel, t, [t], ['A', 'B']), v(x), [nom(v(x), ['X'])])]),
    sans_branche(B, F), F == B.
test(sans_branche_sans_objet_limite) :- F0 = ou([nom(v(p), ['A']), nom(v(p), ['B'])]), sans_branche(F0, F), F == F0.

% le contrôle des lignes relationnelles
test(relationnel_avec_positif) :-
    violations_relationnel(avec, possesseur(e), 'X', ['R OF X', 'X\'S R'],
                           requete(n, et([nom(v(e), ['X']), nom(v(personne), ['X\'S R', 'R OF X']), nom(v(f), ['Y'])])),
                           [personne_heritee_non_liee], []).
test(relationnel_possesseur_elargi_negatif) :-
    violations_relationnel(avec, possesseur(e), 'X', ['R OF X'],
                           requete(n, et([nom(v(e), ['R OF X', 'X']), nom(v(personne), ['R OF X'])])),
                           [personne_heritee_non_liee], [heritage_non_attendu(_, _, _)]).
test(relationnel_personne_perdue_negatif) :-
    violations_relationnel(avec, possesseur(e), 'X', ['R OF X'], requete(n, nom(v(e), ['X'])),
                           [personne_heritee_non_liee], [heritage_non_attendu(_, _, _)]).
test(relationnel_raison_perdue_negatif) :-
    violations_relationnel(avec, possesseur(e), 'X', ['R OF X'],
                           requete(n, et([nom(v(e), ['X']), nom(v(personne), ['R OF X'])])), [], [raison_absente]).
test(relationnel_sans_positif) :-
    violations_relationnel(sans, possesseur(e), 'X', ['X', 'X\'S R'], requete(n, nom(v(e), ['X', 'X\'S R'])), [], []).
test(relationnel_nom_entier_limite) :-           % le libellé écrit le nom de l'ancêtre : H1 dans les deux états
    violations_relationnel(avec, groupe(e), 'X', ['R OF X', 'X\'S R'], requete(n, nom(v(e), ['R OF X', 'X\'S R'])), [], []).

test(ensembles_egaux_positif) :- memes_ensembles(essai, [a, b], [a, b]).
test(ensemble_en_trop_negatif, [fail]) :- memes_ensembles(essai, [a, b, c], [a, b]).
test(ensemble_manquant_limite, [fail]) :- memes_ensembles(essai, [], [a]).

:- end_tests(heritage_noms_controle).

ligne_de(F, l(scene, requete(n, F), aucune, partielle, [])).

% ===================================================================================================================
% Sur la base réelle
% ===================================================================================================================

% les lignes d'avant de type scène ou classe (les seules où H1 agit)
ligne_h1(N-L, Ty, F, St) :- avant(N, L, l(Ty, requete(_, F), _, St, _)), memberchk(Ty, [scene, classe]).

nature_de_la_ligne(N-L, Nature) :- ancetre_personne(N, L, _, Nature).

% les lignes où l'oracle attend un changement
lignes_changees(Cles) :-
    findall(N-L, ( avant(N, L, l(Ty, S0, _, _, _)), memberchk(Ty, [scene, classe]), attendu(N, L, S0, Att), \+ conforme(Att, S0) ),
            C0), sort(C0, Cles).

lignes_derivees_pertes(Cles) :-
    findall(N-L, ( lignes_changees(C), member(N-L, C), avant(N, L, A), A = l(T, S0, Ne, St, Rs),
                   attendu(N, L, S0, Att), premier_candidat(Att, S1), perte_du_meme_individu(A, l(T, S1, Ne, St, Rs)) ), C0),
    sort(C0, Cles).
premier_candidat(T0, T) :- T0 = un([K|_]), !, T = [K].
premier_candidat(v(X), v(X)) :- !.
premier_candidat(T0, T) :- compound(T0), !, T0 =.. [F|As0], maplist(premier_candidat, As0, As), T =.. [F|As].
premier_candidat(T, T).

lignes_derivees_impures(Cles) :-
    findall(N-L, ( ligne_h1(N-L, _, _, _), nature_de_la_ligne(N-L, declarant(_, _)), avant(N, L, A), porte_liste_impure(A) ), C0),
    sort(C0, Cles).

% remplace la liste de noms de la variable V
remplace_liste(V, Ks, F0, F) :- muter_(V, Ks, F0, F).

% la situation « l'autre individu seul » satisfait-elle la suffisante ? (inclusion du noyau, connaissances d'essai)
seul_satisfait(F, V, Autre, R) :-
    remplace_liste(V, [Autre], F, Sit),
    once(adaptation_04:inclusion(connaissances_essai, aucune, requete(n, Sit), requete(a, F), R)).

% Les données d'acceptation : avec une base donnée, leur absence ou leur refus est un échec nommé (sans base : rien n'est défini,
% la sortie de la CI est inchangée)
:- if(base_demandee).
:- begin_tests(heritage_noms_donnees).
test(donnees_d_acceptation_presentes_et_chargees) :-
    findall(M, donnee_manquante(M), Ms),
    (   Ms == [] -> true
    ;   format(user_error, "test_heritage_noms : DONNEE D'ACCEPTATION MANQUANTE (OEDIPAMAAS_HERITAGE_BASE, a defaut OEDIPAMAAS_BASE ; OEDIPAMAAS_HERITAGE_AVANT) : ~q~n", [Ms]), fail ),
    etat_du_chargement(E),
    (   E == ok -> true
    ;   format(user_error, "test_heritage_noms : DONNEE D'ACCEPTATION REFUSEE : il faut la base d'avant E-H (OEDIPAMAAS_HERITAGE_BASE, docs/TESTS_BASE_INTEGRALE.md) ; chargement : ~q~n", [E]), fail ).
:- end_tests(heritage_noms_donnees).
:- endif.

:- if(base_demandee).
:- begin_tests(heritage_noms_invariant_stanza).
% plus d'échec attendu (v0.9, DEG : « later » porté par son seul lemme rend la ligne `partielle`)
test(aucune_ligne_ne_gagne_compilee_73A237_en) :-
    violations_73A237(Vs),
    findall(gagne_compilee(S), member(gagne_compilee(S), Vs), Gs),
    (   Gs == [] -> true ; format(user_error, "73A237 en (invariant de SPEC_HERITAGE_NOMS, lecture Stanza) : ~q~n", [Gs]) ),
    assertion(Gs == []).
% les autres invariants de la même ligne : doivent tenir
test(autres_invariants_73A237_en) :-
    violations_73A237(Vs),
    findall(V, ( member(V, Vs), V \= gagne_compilee(_) ), Autres),
    assertion(Autres == []).
:- end_tests(heritage_noms_invariant_stanza).
:- endif.

violations_73A237(Vs) :-
    index_stanza(avant, P0), index_stanza(apres, P1),
    lire_lignes_avant(P0, L0), lire_lignes(P1, L1),
    findall(R, member(('73A237'-en)-R, L0), [R0]), findall(R, member(('73A237'-en)-R, L1), [R1]),
    % précondition : avant E-H, la ligne n'est pas compilee
    assertion(R0 = l(_, _, _, partielle, _)),
    findall(X, violation(oui, R0, R1, X), Vs).

index_stanza(Cote, P) :-
    (   chemin_stanza(Cote, P), exists_file(P) -> true
    ;   variable_stanza(Cote, V),
        format(user_error, "test_heritage_noms : DONNEE D'ACCEPTATION MANQUANTE : ~w (index Stanza, ~w l'heritage) ; ce test ECHOUE~n", [V, Cote]), fail
    ).
chemin_stanza(avant, P) :- getenv('OEDIPAMAAS_HERITAGE_AVANT_STANZA', P), P \== ''.
chemin_stanza(apres, P) :- getenv('OEDIPAMAAS_BASE', B), B \== '', atomic_list_concat([B, '/requetes_index.pl'], P).
variable_stanza(avant, 'OEDIPAMAAS_HERITAGE_AVANT_STANZA').
variable_stanza(apres, 'OEDIPAMAAS_BASE/requetes_index.pl').

:- begin_tests(heritage_noms_reel, [condition(base_disponible), setup(charger)]).

% --- L'oracle et les attendus, contrôlés contre la ressource (aucun n'appelle le code testé) ---------------------------

test(attendus_coherents_avec_l_oracle) :-
    findall(N-L-Pb,
            ( cas(N, L, _, Att), ligne_avant(N, L, l(Ty, S0, _, _, _)),
              ( memberchk(Ty, [scene, classe]) -> attendu(N, L, S0, requete(_, FA0)) ; S0 = requete(_, FA0) ),
              sans_branche(FA0, FA),
              (   member(V-ex(K, Ks), Att), \+ memberchk(K, Ks), Pb = k_absent(V, K)
              ;   appliquer(Att, FA, FC), \+ conforme(FA, FC), Pb = attendu_contraire_a_l_oracle(FA)
              ;   findall(V, sous_terme(nom(v(V), _), FA), Vs0), sort(Vs0, Vs), findall(W, member(W-_, Att), Ws0), sort(Ws0, Ws),
                  Vs \== Ws, Pb = variables(oracle(Vs), cas(Ws)) ) ),
            Pbs),
    ( Pbs == [] -> true ; format(user_error, "~n~q~n", [Pbs]), fail ).

test(listes_declarees_de_l_index_d_avant_egales_a_la_ressource) :-
    findall(N-L-O-Ks,
            ( ligne_h1(N-L, _, F, _), nature_de_la_ligne(N-L, Nat), ( Nat = declarant(_, Ks) ; Nat = non_declarant(paire(Ks)) ),
              paires(requete(a, F), P), member(V-O, P), V \== personne, O = [_, _|_], O \== Ks ),
            Inc),
    ( Inc == [] -> true ; format(user_error, "~n~q~n", [Inc]), fail ).

% les comptes publiés par la revue (974 lignes changées, en 516, fr 458) retrouvés depuis la spécification
test(oracle_974_lignes) :-
    lignes_changees(C), length(C, 974),
    aggregate_count(C, en, 516), aggregate_count(C, fr, 458).

% D-EH-P et D-EH-A : les 127 pertes publiées sont celles que donne la spécification ; 88 en paire (aucune compilee),
% 34 BAPTIST (aucune compilee), 5 BABEL (dont 3 compilee)
test(pertes_publiees_derivables_de_la_specification) :-
    cles_publiees(pertes_publiees, P), lignes_derivees_pertes(D), memes_ensembles(pertes_derivees, D, P),
    findall(Fam-St, ( member(N-L, P), famille_de_perte(N, L, Fam), avant(N, L, l(_, _, _, St, _)) ), FS),
    compte(paire-_, FS, 88), compte(paire-compilee, FS, 0),
    compte(baptist-_, FS, 34), compte(baptist-compilee, FS, 0),
    compte(babel-_, FS, 5), compte(babel-compilee, FS, 3).

test(lignes_impures_derivables_de_la_specification) :-
    cles_publiees(impures_en_defaut, P0), length(P0, 245),
    impures_attendues(P), lignes_derivees_impures(D), memes_ensembles(impures_derivees, D, P),
    etat_rp(E), length(P, Np), memberchk(E-Np, [sans-245, avec-228]).

% --- Les ancêtres à nom relationnel : propriété d'héritage sur toutes leurs lignes scène et classe (R-P) --------------

test(listes_des_ancetres_relationnels) :-
    etat_rp(E),
    forall(( possesseur_de(A, X), member(L, [en, fr]) ),
           ( liste_ancetre(E, A, L, Ks0), sort(Ks0, Ks), noms_ressource(A, L, Res), Res == Ks,
             ( E == avec -> \+ memberchk(X, Res) ; memberchk(X, Res) ) )).

test(lignes_relationnelles_toutes_classees) :-
    findall(N-L, ( possesseur_de(A, _), ligne_h1(N-L, _, _, _), arbre:ancetre(N, A) ), C0), sort(C0, C),
    findall(K, ligne_relationnelle_nl(K, _, _), T0), sort(T0, T), memes_ensembles(lignes_relationnelles, C, T),
    length(T, 22).

test(heritage_relationnel, [ forall(ligne_relationnelle_nl(N-L, A, Famille)) ]) :-
    etat_rp(E), possesseur_de(A, X), noms_ressource(A, L, Ks),
    apres(N, L, l(_, S, _, _, Rs)),
    violations_relationnel(E, Famille, X, Ks, S, Rs, Vs),
    ( Vs == [] -> true ; format(user_error, "~n~w ~w : ~q~n", [N, L, Vs]), fail ).

% mutant : le possesseur réinscrit à côté des noms de l'ancêtre (ou retiré de la liste d'avant R-P) est refusé
test(mutant_heritage_relationnel_refuse, [ forall(ligne_relationnelle_nl(N-L, A, possesseur(V))) ]) :-
    etat_rp(E), possesseur_de(A, X), noms_ressource(A, L, Ks),
    apres(N, L, l(_, requete(I, S0), _, _, Rs)), sans_branche(S0, S1),
    ( E == avec -> sort([X|Ks], Mauvaise) ; Mauvaise = [X] ),
    muter_(V, Mauvaise, S1, S2),
    violations_relationnel(E, possesseur(V), X, Ks, requete(I, S2), Rs, Vs), Vs \== [].

% --- H-1, négatif : les autres individus ne sont pas ajoutés (lignes nommées) ----------------------------------------
test(david_n_est_pas_goliath_en) :- verifier_cas('71H1451', en).
test(david_n_est_pas_goliath_fr) :- verifier_cas('71H1451', fr).
test(joachim_n_est_pas_anna) :- verifier_cas('73A23321', en).
test(tamar_n_est_pas_juda_fr) :- verifier_cas('71C33261', fr).
test(enee_n_est_pas_l_italie) :- verifier_cas('96B324', en).

% la correction vue par l'inclusion du noyau : l'autre individu seul satisfaisait l'ancienne suffisante, pas la nouvelle
% (71H1451 n'en est pas un témoin : sa conjonction « distincts » rend le cas indéterminé avant comme après)
test(cain_seul_ne_satisfait_plus_abel) :- corrige('71A814', fr, e_1_1, 'CAIN').
test(anne_seule_ne_satisfait_plus_joachim) :- corrige('73A23321', en, e_1_6, 'ANNA').
test(italie_seule_ne_satisfait_plus_enee) :- corrige('96B324', en, e_1_10, 'ITALY').
test(juda_seul_ne_satisfait_plus_asa) :- corrige('71L1312', en, e_1_1, 'JUDAH').

% --- D-EH-A : positif (les listes d'individu et de récit restent entières), limite (impuretés comprises) --------------
test(individu_jerome_hieronymus_restent_et_la_ligne_reste_compilee) :-
    verifier_cas('11H(JEROME)35', fr), apres('11H(JEROME)35', fr, l(_, _, _, compilee, _)).
test(individu_jerome_partielle) :- verifier_cas('11H(JEROME)52', fr).
test(recit_hercule_heracles_restent) :- verifier_cas('94L2', fr).
test(recit_jupiter_zeus_restent) :- verifier_cas('92B1226', fr).

test(limite_recit_damon_phintias_seul_satisfait) :- limite_connue('98B(DAMON)6', fr, e_1_5, 'PHINTIAS').
test(limite_individu_nicolas_augustin_seul_satisfait) :- limite_connue('11H(NICHOLAS OF TOLENTINO)54', en, e_1_1, 'AUGUSTINE').
test(limite_recit_curtius_manlius_seul_satisfait) :- limite_connue('98B(CURTIUS, M.)6', fr, e_1_5, 'MANLIUS').
test(limite_recit_cyclopes_vulcain_seul_satisfait) :- limite_connue('92B2911', fr, e_1_2, 'VULCAIN').

% --- D-EH-P : positif [K], négatif (ni l'autre membre ni l'autre langue), limite (le « & » seul) ----------------------
test(paire_en_donne_k_seul) :- verifier_cas('11H(COSMAS & DAMIAN)51', en).
test(paire_fr_donne_k_seul) :- verifier_cas('11H(COSMAS & DAMIAN)51', fr).
test(paire_de_recit_donne_k_seul) :- verifier_cas('95A(PELIAS & NELEUS)2', fr).
test(paire_damian_seul_ne_satisfait_pas_cosmas) :-
    apres('11H(COSMAS & DAMIAN)51', en, l(_, requete(_, F), _, _, _)), seul_satisfait(F, e_1_1, 'DAMIAN', R), R \== oui.
test(limite_paire_la_forme_de_l_autre_langue_est_perdue) :-
    apres('11H(COSMAS & DAMIAN)51', en, l(_, requete(_, F), _, _, _)), seul_satisfait(F, e_1_1, 'COME', R), R \== oui.
test(limite_paire_sans_esperluette_passe_pour_un_individu) :-      % DAMON et PHINTIAS : le même test que la limite D-EH-A
    verifier_cas('98B(DAMON)6', fr).

% --- « story of » (classe et scène) : [K], et les deux limites BAPTIST / BABEL -----------------------------------------
test(histoire_baptist_john) :- verifier_cas('73A11', en).
test(histoire_babel_tower_limite_compilee) :- verifier_cas('71B42', en), apres('71B42', en, l(_, _, _, compilee, _)).
test(histoire_de_type_scene_en) :- verifier_cas('71B251', en).
test(histoire_de_type_scene_fr) :- verifier_cas('71B251', fr).

% limite : K n'est pas le premier de la liste héritée ; un nom de LIEU élargi à des rois ; H1 et H3 dans la même ligne
test(limite_lieu_elargi_aux_rois) :- verifier_cas('71L2323', fr).
test(limite_h1_et_h3_dans_la_meme_ligne) :- verifier_cas('73A231', en).
test(limite_compilee_le_reste) :-
    verifier_cas('71L1312', en), apres('71L1312', en, l(_, _, _, compilee, _)).
test(limite_ligne_sans_heritage) :- verifier_cas('11A2', en), ligne_avant('11A2', en, l(_, S, N, St, _)),
    apres('11A2', en, l(_, S1, N1, St1, _)), S1 == S, N1 == N, St1 == St.

% H-3 : la forme v(personne) ne change pas
test(h3_inchange_david_et_goliath) :- verifier_cas('71H141', en).
test(h3_inchange_nom_d_un_autre_dans_le_libelle) :- verifier_cas('96D(ANNA)1', en).

% tous les cas fixes (un échec par ligne, toutes les violations écrites)
test(cas_fixe, [ forall(cas(N, L, _, _)) ]) :- verifier_cas(N, L).

% déterminisme : deux passes, dont une en ordre inverse, rendent la même compilation
test(deterministe) :-
    findall(N-L, cas(N, L, _, _), Cles), reverse(Cles, Inv),
    findall((N-L)-R, ( member(N-L, Cles), apres(N, L, R) ), A0), msort(A0, A),
    findall((N-L)-R, ( member(N-L, Inv), apres(N, L, R) ), B0), msort(B0, B),
    A =@= B.
test(deterministe_une_seule_compilation_par_ligne) :-
    forall(cas(N, L, _, _),
           ( findall(C, requetes_iconclass:compiler(N, L, C), Cs0), sort(Cs0, Cs), length(Cs, 1) )).

% la nouvelle suffisante implique l'ancienne au sens de l'inclusion du noyau (inclusion.pl) : jamais de contre-exemple.
% « indetermine » n'est pas une preuve : il est compté et écrit ; la preuve structurelle (implique/2) reste exigée.
test(inclusion_noyau_sans_contre_exemple) :-
    findall(N-L-R,
            ( cas(N, L, _, _), ligne_avant(N, L, l(_, requete(_, F0), _, _, _)), apres(N, L, l(_, requete(_, F1), _, _, _)),
              F0 \== F1,
              adaptation_04:inclusion(connaissances_essai, aucune, requete(n, F1), requete(a, F0), R) ),
            Rs),
    findall(N-L, ( member(N-L-non(_), Rs) ), Non),
    findall(x, member(_-_-oui, Rs), Oui), length(Oui, NO), length(Rs, NR),
    format(user_error, "inclusion du noyau sur les lignes changées : ~d « oui » sur ~d~n", [NO, NR]),
    ( Non == [] -> true ; format(user_error, "contre-exemples : ~q~n", [Non]), fail ).

% --- Propriété générale, lignes tirées (graine fixe ou OEDIPAMAAS_GRAINE_HERITAGE) : la liste est celle de l'oracle ---
test(generatif_h1_ancetre_declarant_conforme) :- generatif(generatif_declarant, h1_declarant).
test(generatif_h1_paire_ou_histoire_conforme) :- generatif(generatif_non_declarant, h1_non_declarant).

% même tirage : retrait seulement, H3, raison héritée, aucun gain de compilee
test(generatif_h1_invariants) :-
    graine(G), taille(T), tirage(a_heritage_h1, G, T, E),
    findall(N-L-Vs,
            ( member(N-L, E), ligne_avant(N, L, A), apres(N, L, B),
              findall(X, violation(non, A, B, X), Vs), Vs \== [] ),
            Ko),
    sans_echec(generatif_h1_invariants, G, Ko).

% lignes à héritage H3 tirées : suffisante, nécessaire et raison inchangées pour v(personne)
test(generatif_h3_inchange) :-
    graine(G), taille(T), tirage(a_heritage_h3, G, T, E),
    findall(N-L-Vs,
            ( member(N-L, E), ligne_avant(N, L, A), apres(N, L, B),
              findall(X, violation(non, A, B, X), Vs), Vs \== [] ),
            Ko),
    sans_echec(generatif_h3_inchange, G, Ko).

% --- Mutations : le contrôle doit refuser chacun de ces comportements ------------------------------------------------

% l'ancien comportement (l'union de tout) : la ligne d'avant elle-même
test(mutant_union_de_tout_refuse_sur_les_lignes_nommees) :-
    forall(member(N-L, ['71H1451'-en, '71H1451'-fr, '73A23321'-en, '71C33261'-fr, '96B324'-en, '71L2323'-fr, '73A231'-en,
                        '11H(COSMAS & DAMIAN)51'-en, '95A(PELIAS & NELEUS)2'-fr, '71B42'-en]),
           ( cas(N, L, _, Att), ligne_avant(N, L, A), violations_fixes(Att, A, A, Vs), memberchk(liste_non_attendue(_, _, _), Vs),
             violation_attendu(N, L, A, A, _) )).

% aucune variante gardée : nom(X, [K]) seul (H-1 lu sans ressource)
test(mutant_sans_variantes_refuse) :- mutant_cas('11H(JEROME)35', fr, e_1_1, ['JEROME']).
% le récit ne déclare pas (lecture « individu seulement » de D-EH-A)
test(mutant_recit_non_declarant_refuse) :- mutant_cas('94L2', fr, e_1_4, ['HERCULE']).
% filtre clé par clé des impuretés : contraire à « par ancêtre, pas par clé »
test(mutant_filtre_cle_par_cle_refuse) :- mutant_cas('98B(CURTIUS, M.)6', fr, e_1_5, ['CURTIUS, M.', 'MARCUS CURTIUS']).
% une paire déclarant par membre (appariement des langues)
test(mutant_paire_appariee_refuse) :- mutant_cas('11H(COSMAS & DAMIAN)51', en, e_1_1, ['COME', 'COSMAS']).
% le nom du libellé remplacé par l'autre individu
test(mutant_mauvais_individu_refuse) :- mutant_cas('71H1451', en, e_1_1, ['GOLIATH']).
% H3 restreint aussi
test(mutant_h3_restreint_refuse) :-
    ligne_avant('71H141', en, A), muter_noms(personne, ['DAVID'], A, B),
    once(violation(non, A, B, h3_change(_, _))).
% la raison héritée retirée
test(mutant_raison_retiree_refuse) :-
    ligne_avant('71H1451', en, A), A = l(T, S, N, St, Rs), delete(Rs, personne_heritee_non_liee, Rs1),
    once(violation(non, A, l(T, S, N, St, Rs1), raison_personne_heritee_non_liee(_, _))).
% une clé ajoutée
test(mutant_cle_ajoutee_refuse) :-
    ligne_avant('71H1451', en, A), muter_noms(e_1_3, ['DAVID', 'GOLIATH'], A, B),
    once(violation(non, A, B, suffisante_pas_un_retrait(_))).

:- end_tests(heritage_noms_reel).

aggregate_count(Cles, L, N) :- findall(x, member(_-L, Cles), Xs), length(Xs, N).
compte(Motif, Liste, N) :- findall(x, ( member(E, Liste), subsumes_term(Motif, E) ), Xs), length(Xs, N).

famille_de_perte(N, _, paire) :- notation_paire(N), !.
famille_de_perte(N, L, babel) :- avant(N, L, l(_, requete(_, F), _, _, _)), paires(requete(a, F), P), member(_-['BABEL', 'TOWER'], P), !.
famille_de_perte(_, _, baptist).

% applique les listes d'un cas à une suffisante (pour comparer le cas à l'oracle)
appliquer(Att, F0, F) :- foldl(appliquer_, Att, F0, F).
appliquer_(V-B, F0, F) :- borne(B, Ks), remplace_liste(V, Ks, F0, F).

% la limite est exactement celle écrite : liste entière, et l'autre individu seul satisfait la suffisante
limite_connue(N, L, V, Autre) :-
    verifier_cas(N, L), apres(N, L, l(_, requete(_, F), _, _, _)), once(seul_satisfait(F, V, Autre, oui)).

% l'autre individu satisfaisait l'ancienne suffisante (le test discrimine), pas la nouvelle
corrige(N, L, V, Autre) :-
    ligne_avant(N, L, l(_, requete(_, F0), _, _, _)), seul_satisfait(F0, V, Autre, oui),
    apres(N, L, l(_, requete(_, F1), _, _, _)), seul_satisfait(F1, V, Autre, R), R \== oui.

% un mutant : la ligne d'après attendue, avec une liste fautive, est refusée par le cas et par l'oracle
mutant_cas(N, L, V, Ks) :-
    once(cas(N, L, _, Att)), ligne_avant(N, L, A),
    appliquer_cas(Att, A, Juste), violations_fixes(Att, A, Juste, []), \+ violation_attendu(N, L, A, Juste, _),
    muter_noms(V, Ks, Juste, B),
    violations_fixes(Att, A, B, Vs), memberchk(liste_non_attendue(V, _, _), Vs), once(violation_attendu(N, L, A, B, _)).
appliquer_cas(Att, l(T, requete(I, S0), requete(J, N0), St, Rs), l(T, requete(I, S), requete(J, N), St, Rs)) :-
    appliquer(Att, S0, S), reduire_necessaire(S, N0, N).
% dans la nécessaire d'un mutant « juste », chaque liste est celle de la suffisante pour la même variable
reduire_necessaire(S, nom(v(V), _), nom(v(V), Ks)) :- sous_terme(nom(v(V), Ks), S), !.
reduire_necessaire(_, v(X), v(X)) :- !.
reduire_necessaire(S, T0, T) :- compound(T0), !, T0 =.. [F|As0], maplist(reduire_necessaire(S), As0, As), T =.. [F|As].
reduire_necessaire(_, T, T).

generatif(Nom, Filtre) :-
    graine(G), taille(T), tirage(Filtre, G, T, E), E \== [],
    findall(N-L-Vs,
            ( member(N-L, E), ligne_avant(N, L, A), apres(N, L, B),
              findall(X, violation_attendu(N, L, A, B, X), Vs), Vs \== [] ),
            Ko),
    sans_echec(Nom, G, Ko).

% remplace la liste de noms de la variable V, dans la suffisante et la nécessaire
muter_noms(V, Ks, l(T, S0, N0, St, Rs), l(T, S, N, St, Rs)) :- muter_(V, Ks, S0, S), muter_(V, Ks, N0, N).
muter_(V, Ks, nom(v(V), _), nom(v(V), Ks)) :- !.
muter_(V, Ks, T0, T) :- compound(T0), !, T0 =.. [F|As0], maplist(muter_(V, Ks), As0, As), T =.. [F|As].
muter_(_, _, T, T).

% ===================================================================================================================
% L'index complet reconstruit (OEDIPAMAAS_INDEX_APRES)
% ===================================================================================================================

lignes_par_cle(Ls, A) :- msort(Ls, S), group_pairs_by_key(S, G), list_to_assoc(G, A).

charger_apres :-
    index_apres(P1), lire_lignes(P1, L1), retractall(apres_lu(_)), assertz(apres_lu(L1)).

:- begin_tests(heritage_noms_index_complet, [condition(apres_disponible), setup((charger, charger_apres))]).

test(memes_lignes_et_invariants) :-
    chemin_avant(P0), lire_lignes_avant(P0, L0), apres_lu(L1),
    lignes_par_cle(L0, A0), lignes_par_cle(L1, A1),
    assoc_to_keys(A0, C0), assoc_to_keys(A1, C1), C0 == C1,
    findall(K-X,
            ( member(K, C0), get_assoc(K, A0, V0), get_assoc(K, A1, V1),
              (   length(V0, Nb), length(V1, Nb) -> nth1(I, V0, R0), nth1(I, V1, R1), violation(oui, R0, R1, X)
              ;   X = nombre_de_lignes_change ) ),
            Ko),
    sans_echec(index_complet_invariants, 0, Ko).

% CHAQUE ligne : la suffisante attendue par l'oracle ; hors héritage H1, suffisante et nécessaire inchangées
test(suffisantes_conformes_a_l_oracle) :-
    chemin_avant(P0), lire_lignes_avant(P0, L0), apres_lu(L1),
    lignes_par_cle(L0, A0), lignes_par_cle(L1, A1),
    findall(K-X,
            ( gen_assoc(K, A0, V0), get_assoc(K, A1, V1), K = N-L, nth1(I, V0, R0), nth1(I, V1, R1),
              (   a_heritage_h1(R0) -> violation_attendu(N, L, R0, R1, X)
              ;   R0 = l(_, S0, N0, _, _), R1 = l(_, S1, N1, _, _), S0-N0 \== S1-N1, X = changee_sans_heritage_h1 ) ),
            Ko),
    sans_echec(index_complet_oracle, 0, Ko).

% les limites connues : l'ensemble des lignes en défaut DANS L'INDEX DU CODE est exactement l'ensemble publié
test(limite_pertes_du_meme_individu_exactement_publiees) :-
    chemin_avant(P0), lire_lignes_avant(P0, L0), apres_lu(L1), lignes_par_cle(L0, A0),
    findall(K, ( member(K-R1, L1), get_assoc(K, A0, [R0|_]), perte_du_meme_individu(R0, R1) ), D0), sort(D0, D),
    cles_publiees(pertes_publiees, P), memes_ensembles(pertes_dans_l_index, D, P).

test(limite_listes_impures_exactement_publiees) :-
    apres_lu(L1),
    findall(K, ( member(K-R, L1), R = l(Ty, _, _, _, _), memberchk(Ty, [scene, classe]), porte_liste_impure(R) ), D0),
    sort(D0, D),
    impures_attendues(P), memes_ensembles(impures_dans_l_index, D, P).

% la même propriété relationnelle sur les lignes de l'index reconstruit
test(heritage_relationnel_dans_l_index) :-
    etat_rp(E), apres_lu(L1),
    findall(K-Vs,
            ( ligne_relationnelle_nl(K, A, Famille), K = N-L, possesseur_de(A, X), noms_ressource(A, L, Ks),
              findall(V0, ( member(K-l(_, S, _, _, Rs), L1), violations_relationnel(E, Famille, X, Ks, S, Rs, V0) ), Vss),
              ( Vss = [Vs], Vs \== [] -> true ; Vss = [_] -> fail ; Vs = lignes(N, L, Vss) ) ),
            Ko),
    sans_echec(index_complet_relationnel, 0, Ko).

:- end_tests(heritage_noms_index_complet).
