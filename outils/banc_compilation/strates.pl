:- encoding(utf8).
/*  Détecteur de strates S1 à S23 du banc de compilation (vague 0).
    Spécification : SPEC_V0.md § 3 (dossier d'étude compilation_A_1412/banc), PROTOCOLE_BANC.md § 3.

    UNITÉ : (Notation, Langue), la langue étant `en` ou `fr`.

    CE QUE LE DÉTECTEUR LIT (et rien d'autre), par des prédicats d'accès que la base alimente et qu'un test peut
    remplacer par des faits jouets (déclarés dynamic et multifile dans le module `strates`) :
        strates:libelle_brut(+Notation, +Langue, -Texte)   le libellé brut (atome ou chaîne) ;
        strates:lecture(+Notation, +Langue, -Mots)         une phrase lue : liste de mot/9 comme dans partie/7,
                                                           mot(Indice, Forme, Lemme, Upos, Traits, Tete, Dep, Debut, Fin) ;
                                                           une clause par phrase, dans l'ordre du libellé (une liste
                                                           d'éléments phrase(Mots) est aussi acceptée) ;
        strates:parent(+Notation, -Parent)                 le parent dans la hiérarchie ;
        strates:mots_cles(+Notation, +Langue, -Mots)       les mots-clés (liste d'atomes ; un atome seul est accepté).
    Aucun de ces prédicats n'est défini par une clause du module : un test les alimente par assertz/1 ou par des faits
    `strates:libelle_brut(...)`. charger_donnees/1 les alimente avec la base (iconclass.pl et libelles_lus.pl).
    Le détecteur ne lit aucune sortie du compilateur, aucun index ni résultat de compilation : seulement le libellé, la lecture,
    le parent et les mots-clés ci-dessus. Un test vérifie que ce fichier ne charge pas ces modules et n'y fait pas référence.

    PRÉDICATS EXPOSÉS
        strates_libelle(+Notation, +Langue, -Strates, -StrateTirage)
              Strates : la liste ordonnée des strates (atomes 'S1' … 'S23', dans l'ordre S1 < … < S23) ;
              StrateTirage : la première de la liste dans l'ordre de tirage S1 à S12, S19, S20, S13, S14 à S18, S21 à S23
              (SPEC_V0 § 9), ou 'S0' (résiduel) si la liste est vide.
              Erreur explicite (existence_error) si le libellé brut manque. Sans lecture, seuls les critères portés par
              le texte et la notation peuvent se déclencher (le programme principal vérifie, avant l'exécution complète,
              que toute unité de la population a une lecture).
        famille(+Notation, -Famille)
              Famille iconographique, un atome : la division '0' … '9' ; '11' (section 11 de la division 1) ; '71' et
              '73' (divisions 7) ; '92' … '98' (division 9). Les autres notations de 7 et 9 restent '7' et '9'.
        ordre_strates(-Liste), exclusion(+Notation, -Motif)  (Motif : gabarit ou cle_plus), charger_donnees(+Dossier).

    CONVENTIONS DES CRITÈRES
        Les critères sont des heuristiques d'échantillonnage (SPEC § 3) : une erreur de strate change l'efficacité du tirage,
        non la validité du banc, car toutes les strates de chaque unité sont enregistrées. Chaque critère cite la ligne de la
        table de la spécification (S1 … S23) ; les choix d'implémentation sont écrits à côté.
        - Le texte est mis en minuscules, les apostrophes typographiques sont ramenées à « ' », les diacritiques sont
          ôtés (« général » -> « general ») pour toutes les listes de mots.
        - « Phrase » désigne une phrase lue de lecture/3 (un segment du libellé). Les parenthèses du libellé ne sont pas
          dans la lecture (partie/7 les met à part) : les critères de parenthèse lisent le texte brut.
        - Une coordination est un groupe de mots reliés par des dépendances « conj » (la tête étant le premier terme), avec ses
          coordonnants : mots « cc », virgules et points-virgules rattachés aux termes. « Et » : and, et, &, virgule ;
          « ou » : or, ou.
        - « Nu » : un terme nominal sans groupe prépositionnel, verbe, possessif ni as/comme/en dans son propre sous-arbre.

    Voir en fin de fichier le chargement des données (charger_donnees/1).  */
:- module(strates, [strates_libelle/4, famille/2, ordre_strates/1, exclusion/2, charger_donnees/1]).
:- use_module(library(lists)).
:- use_module(library(apply)).

:- dynamic libelle_brut/3, lecture/3, parent/2, mots_cles/3.
:- multifile libelle_brut/3, lecture/3, parent/2, mots_cles/3.
:- discontiguous critere/2, critere_temoin/3.
:- dynamic mc_tmp/3.

ordre_strates(['S1','S2','S3','S4','S5','S6','S7','S8','S9','S10','S11','S12','S13','S14','S15','S16','S17','S18',
               'S19','S20','S21','S22','S23']).

/* ------------------------------------------------------------------------------------------------------------- */
/* Population : les exclusions (SPEC § 2)                                                                          */

%  exclusion(+Notation, -Motif) : gabarit « (...) » ou clé « (+…) » ; échoue pour une notation de la population.
exclusion(N, gabarit) :- sub_atom(N, _, _, _, '(...)'), !.
exclusion(N, cle_plus) :- sub_atom(N, _, _, _, '(+'), !.

/* ------------------------------------------------------------------------------------------------------------- */
/* Famille iconographique (SPEC § 3, strate de famille, sur la notation seule)                                    */

famille(N, F) :-
    must_be(atom, N),
    atom_chars(N, Cs),
    (   Cs = [D|_], char_type(D, digit(_)) -> true
    ;   throw(error(domain_error(notation_iconclass, N), context(famille/2, 'la notation ne commence pas par un chiffre')))
    ),
    famille_(Cs, F).

famille_(['1','1'|_], '11') :- !.
famille_(['7',S|_], F) :- memberchk(S, ['1','3']), !, atom_chars(F, ['7',S]).
famille_(['9',S|_], F) :- memberchk(S, ['2','3','4','5','6','7','8']), !, atom_chars(F, ['9',S]).
famille_([D|_], D).

/* ------------------------------------------------------------------------------------------------------------- */
/* Détecteur                                                                                                       */

strates_libelle(N, L, Strates, Tirage) :-
    must_be(atom, N),
    must_be(oneof([en, fr]), L),
    contexte(N, L, Ctx),
    numlist(1, 16, K1), maplist([K, S]>>atom_concat('S', K, S), K1, Premiers),
    include(critere_ok(Ctx), Premiers, S1a16),
    numlist(19, 23, K2), maplist([K, S]>>atom_concat('S', K, S), K2, Derniers),
    include(critere_ok(Ctx), Derniers, S19a23),
    %  amendement du 15/12 (SPEC_V0 § 9) : S17 et S18 exigent en plus l'absence de S19 à S23
    (   S19a23 == [], critere_temoin('S17', Ctx, S1a16) -> T17 = ['S17'] ; T17 = [] ),
    (   S19a23 == [], critere_temoin('S18', Ctx, S1a16) -> T18 = ['S18'] ; T18 = [] ),
    append([S1a16, T17, T18, S19a23], Strates),
    strate_de_tirage(Strates, Tirage).

%  Ordre de tirage (SPEC_V0 § 9) : S1 à S12, S19, S20, S13, S14 à S18, S21 à S23. La liste des strates garde l'ordre S1 < … < S23.
ordre_tirage(['S1','S2','S3','S4','S5','S6','S7','S8','S9','S10','S11','S12','S19','S20','S13','S14','S15','S16','S17',
              'S18','S21','S22','S23']).

strate_de_tirage(Strates, Tirage) :-
    ordre_tirage(O),
    (   member(T, O), memberchk(T, Strates) -> Tirage = T ; Tirage = 'S0' ).

critere_ok(Ctx, S) :- critere(S, Ctx).

contexte(N, L, ctx(N, L, Texte, Min, Toks, Phrases)) :-
    (   once(libelle_brut(N, L, T0)) -> true
    ;   throw(error(existence_error(libelle_brut, N-L), context(strates_libelle/4, 'libellé brut absent : le détecteur ne devine rien')))
    ),
    text_to_string(T0, Texte0),
    normaliser_apostrophes(Texte0, Texte),
    normaliser_texte(Texte, Min),
    tokens_de(Min, Toks),
    findall(P, ( lecture(N, L, Ms0), phrases_de(Ms0, Ps), member(P, Ps) ), Phrases).

phrases_de(Ms, Ps) :-
    (   Ms = [phrase(_)|_] -> findall(P, member(phrase(P), Ms), Ps)
    ;   Ms == [] -> Ps = []
    ;   Ps = [Ms]
    ).

/* ---------- normalisation du texte ---------- */

normaliser_apostrophes(S0, S) :-
    string_codes(S0, Cs0),
    maplist(apos, Cs0, Cs),
    string_codes(S, Cs).
apos(0'’, 0'') :- !.
apos(0'‘, 0'') :- !.
apos(0'´, 0'') :- !.
apos(0' , 0' ) :- !.
apos(C, C).

normaliser_texte(S0, S) :-
    string_lower(S0, S1),
    string_codes(S1, Cs0),
    sans_accents(Cs0, Cs),
    string_codes(S, Cs).

sans_accents([], []).
sans_accents([C|Cs], Out) :-
    (   C == 0'œ -> Out = [0'o, 0'e|T]
    ;   C == 0'æ -> Out = [0'a, 0'e|T]
    ;   accent(C, B) -> Out = [B|T]
    ;   Out = [C|T]
    ),
    sans_accents(Cs, T).

accent(C, B) :-
    string_codes("àâäáãåçéèêëíìîïñóòôöõùûüúýÿ", Av),
    string_codes("aaaaaaceeeeiiiinooooouuuuyy", Ap),
    nth0(I, Av, C), !,
    nth0(I, Ap, B).

sans_accents_atome(A0, A) :-
    atom_string(A0, S0), normaliser_apostrophes(S0, S0a), string_lower(S0a, S1), string_codes(S1, Cs0),
    sans_accents(Cs0, Cs), atom_codes(A, Cs).

%  tokens_de(+Chaîne, -Jetons) : suites de lettres et suites de chiffres, en atomes (l'apostrophe et le « / » séparent).
tokens_de(S, Toks) :- string_codes(S, Cs), tok(Cs, Toks).

tok([], []).
tok([C|Cs], [T|Ts]) :-
    lettre(C), !,
    prendre(lettre, Cs, W, Rest), atom_codes(T, [C|W]),
    tok(Rest, Ts).
tok([C|Cs], [T|Ts]) :-
    code_type(C, digit), !,
    prendre(chiffre, Cs, W, Rest), atom_codes(T, [C|W]),
    tok(Rest, Ts).
tok([_|Cs], Ts) :- tok(Cs, Ts).

prendre(Type, [C|Cs], [C|W], R) :- appartient(Type, C), !, prendre(Type, Cs, W, R).
prendre(_, R, [], R).
appartient(lettre, C) :- lettre(C).
appartient(chiffre, C) :- code_type(C, digit).
lettre(C) :- code_type(C, alpha), \+ code_type(C, digit), C \== 0'_.

/* ---------- mots ---------- */

forme_min(mot(_,F,_,_,_,_,_,_,_), Fm) :- sans_accents_atome(F, Fm).
lemme_min(mot(_,_,L,_,_,_,_,_,_), Lm) :- sans_accents_atome(L, Lm).
upos(mot(_,_,_,U,_,_,_,_,_), U).
indice(mot(I,_,_,_,_,_,_,_,_), I).
tete(mot(_,_,_,_,_,H,_,_,_), H).
dep(mot(_,_,_,_,_,_,D,_,_), B) :- dep_base_(D, B).
traits(mot(_,_,_,_,Fs,_,_,_,_), Fs).

dep_base_(D, B) :-
    (   atom(D), sub_atom(D, P, _, _, ':') -> sub_atom(D, 0, P, _, B)
    ;   B = D
    ).

mot_a(Ms, I, M) :- member(M, Ms), indice(M, I), !.

est_nom(M) :- upos(M, U), ( U == 'NOUN' ; U == 'PROPN' ), !.
est_propre_pos(M) :- upos(M, 'PROPN').
est_verbe(M) :- upos(M, 'VERB').
%  verbe : un VERB qui n'est pas un participe adjectival (dépendance amod).
est_verbe_vrai(M) :- est_verbe(M), \+ dep(M, amod).
a_verbe_vrai(Ms) :- member(M, Ms), est_verbe_vrai(M), !.

%  possessif : his, their, its ; son, sa, ses, leurs (sans ambiguïté, quels que soient les traits, hors NOUN et X) ; her et leur
%  seulement s'ils sont déterminants, génitifs (Case=Gen, Poss=Yes) ou rattachés par nmod:poss / det:poss (her peut être un
%  pronom objet, leur un pronom datif) ; « 's » (forme brute).
est_possessif(M) :-
    forme_min(M, F), upos(M, U), U \== 'NOUN', U \== 'X',
    (   memberchk(F, [his, their, its, son, sa, ses, leurs]) -> true
    ;   memberchk(F, [her, leur]),
        traits(M, Fs), M = mot(_, _, _, _, _, _, D, _, _),
        (   U == 'DET' -> true
        ;   memberchk('Case'='Gen', Fs) -> true
        ;   memberchk('Poss'='Yes', Fs) -> true
        ;   memberchk(D, ['nmod:poss', 'det:poss'])
        )
    ), !.
est_possessif(M) :- forme_min(M, F), memberchk(F, ['\'s']), !.

/* ---------- coordinations ---------- */

%  groupes_conj(+Ms, -Groupes) : Groupes = liste de g(Racine, Membres, Coordonnants) ; Membres triés par indice,
%  la racine d'abord (premier terme) ; Coordonnants : formes en minuscules des cc, virgules, points-virgules rattachés.
groupes_conj(Ms, Gs) :-
    findall(R, ( member(M, Ms), dep(M, conj), conj_racine(Ms, M, 0, R) ), Rs0),
    sort(Rs0, Rs),
    findall(g(R, Membres, Coords),
            (   member(R, Rs),
                findall(Mb, ( member(Mb, Ms), ( indice(Mb, R) ; dep(Mb, conj), conj_racine(Ms, Mb, 0, R) ) ), Membres0),
                sort_par_indice(Membres0, Membres),
                coordonnants(Ms, Membres, Coords)
            ), Gs).

conj_racine(Ms, M, Prof, R) :-
    (   dep(M, conj), Prof < 40, tete(M, H), mot_a(Ms, H, MH)
    ->  Prof1 is Prof + 1, conj_racine(Ms, MH, Prof1, R)
    ;   indice(M, R)
    ).

sort_par_indice(Ms0, Ms) :-
    findall(I-M, ( member(M, Ms0), indice(M, I) ), Ps0), sort(1, @<, Ps0, Ps), pairs_values(Ps, Ms).

coordonnants(Ms, Membres, Coords) :-
    findall(I, ( member(M, Membres), indice(M, I) ), Is),
    findall(F, ( member(C, Ms), tete(C, H), memberchk(H, Is),
                 (   dep(C, cc)
                 ;   dep(C, punct), forme_min(C, F0), memberchk(F0, [',', ';'])
                 ),
                 forme_min(C, F) ), Coords).

coord_et(Coords) :- member(C, Coords), memberchk(C, [and, et, '&', ',', ';', '/']), !.
coord_ou(Coords) :- member(C, Coords), memberchk(C, [or, ou]), !.

%  sous-arbre propre : le mot et ses descendants, sans suivre les dépendances conj, cc, punct.
sous_arbre_propre(Ms, M, Is) :- indice(M, I), sap(Ms, [I], [I], Is).
sap(_, [], Acc, Acc).
sap(Ms, [I|Q], Acc, Is) :-
    findall(J, ( member(C, Ms), tete(C, I), indice(C, J), \+ memberchk(J, Acc), \+ dep(C, conj), \+ dep(C, cc), \+ dep(C, punct) ), Js0),
    sort(Js0, Js),
    append(Acc, Js, Acc1), append(Q, Js, Q1),
    sap(Ms, Q1, Acc1, Is).

a_enfant_dep(Ms, M, D) :- indice(M, I), member(C, Ms), tete(C, I), dep(C, D), !.

/* ---------- critères : table de la spécification § 3 ---------- */

%  S1 énumération : au moins deux groupes nominaux nus coordonnés (virgule, and/et, &) ; ni possessif, ni as/comme/en,
%  ni verbe, ni with/avec, ni of/de entre les termes ; têtes non PROPN (toutes NOUN). « Nu » : aucun ADP, verbe, auxiliaire,
%  possessif, as/comme/en/with/avec dans le sous-arbre propre des termes, ni entre eux. Une coordination avec « ou » est S2.
critere('S1', ctx(_, L, _, _, _, Ps)) :-
    member(Ms, Ps), \+ a_verbe_vrai(Ms),
    groupes_conj(Ms, Gs), member(g(_, Membres, Coords), Gs),
    Membres = [_,_|_], Coords \== [], coord_et(Coords), \+ coord_ou(Coords),
    forall(member(M, Membres), upos(M, 'NOUN')),
    span_nu(Ms, L, Membres), !.

span_nu(Ms, L, Membres) :-
    findall(I, ( member(M, Membres), sous_arbre_propre(Ms, M, Is), member(I, Is) ), Is0),
    min_list(Is0, Lo), max_list(Is0, Hi),
    \+ ( member(W, Ms), indice(W, I), I >= Lo, I =< Hi, interdit_s1(L, W) ).

interdit_s1(_, W) :- upos(W, U), memberchk(U, ['ADP', 'VERB', 'AUX', 'SCONJ']), !.
interdit_s1(_, W) :- est_possessif(W), !.
interdit_s1(L, W) :- lemme_min(W, Le), forme_min(W, F), mots_interdits_s1(L, Ws), ( memberchk(Le, Ws) ; memberchk(F, Ws) ), !.
mots_interdits_s1(en, [as, with, of]).
mots_interdits_s1(fr, [comme, en, avec, de, 'd']).

%  S2 variante : « or », « ou », « and/or », « et/ou », « alternatively », ou une parenthèse « (or …) » : lecture sur les
%  jetons du texte brut, parenthèses comprises (le « / » sépare : and/or donne and, or).
critere('S2', ctx(_, L, _, _, Toks, _)) :- marqueur_variante(L, Toks), !.
marqueur_variante(en, Toks) :- ( memberchk(or, Toks) ; memberchk(alternatively, Toks) ), !.
marqueur_variante(fr, Toks) :- memberchk(ou, Toks), !.

%  S3 coordination d'entités : au moins deux noms propres (PROPN, ou majuscule initiale hors début de libellé) dans une
%  même coordination, sans verbe (dans la phrase).
critere('S3', ctx(_, _, _, _, _, Ps)) :-
    Ps = [P0|_], premier_mot(P0, M0),
    member(Ms, Ps), \+ a_verbe_vrai(Ms),
    groupes_conj(Ms, Gs), member(g(_, Membres, Coords), Gs), Coords \== [],
    include(propre_ou_capitale(M0), Membres, Pr), Pr = [_,_|_], !.

premier_mot(Ms, M) :- Ms = [M|_] -> true ; M = aucun.
propre_ou_capitale(_, M) :- est_propre_pos(M), !.
propre_ou_capitale(M0, M) :-
    M \== M0, upos(M, U), memberchk(U, ['NOUN', 'X', 'ADJ']),
    M = mot(_, F, _, _, _, _, _, _, _), atom_chars(F, [C|_]), char_type(C, upper), !.

%  S4 composition de scène : une coordination (au moins deux termes nominaux) suivie d'un complément commun : une
%  préposition de lieu ou with/avec (« in the background », « à l'arrière-plan » commencent par une préposition de la liste)
%  placée après le dernier terme.
critere('S4', ctx(_, L, _, _, _, Ps)) :-
    member(Ms, Ps), groupes_conj(Ms, Gs), member(g(_, Membres, Coords), Gs), Coords \== [],
    include(est_nom, Membres, Nom), Nom = [_,_|_],
    last(Membres, Dernier), indice(Dernier, Max),
    member(W, Ms), indice(W, I), I > Max, upos(W, 'ADP'), lemme_min(W, Le), prep_complement(L, Ps0), memberchk(Le, Ps0), !.
prep_complement(en, [on, in, at, near, under, above, beside, behind, before, by, with, from, over, among, against, around,
                     within, upon, inside, outside, below, beneath, across]).
prep_complement(fr, [sur, dans, a, au, aux, pres, sous, devant, derriere, avec, contre, parmi, autour, chez, vers, dessus,
                     dessous]).

%  S5 relation entre personnages : « between » / « entre », ou un VERB (hors participe adjectival), avec au moins deux
%  participants nominaux (noms hors compound, flat, fixed).
%  Choix d'implémentation (la table est contradictoire sur « David beheads Goliath », qui est l'exemple de S18 mais
%  satisfait la lettre de S5) : avec un verbe, il faut en plus que deux participants soient coordonnés ; sans verbe,
%  « between »/« entre » suffit. Une scène à un seul verbe sans coordination reste à S18.
critere('S5', ctx(_, L, _, _, _, Ps)) :-
    member(Ms, Ps), participants(Ms, Ns), Ns = [_,_|_],
    (   member(W, Ms), lemme_min(W, Le), forme_min(W, F), entre(L, E), ( Le == E ; F == E )
    ->  true
    ;   a_verbe_vrai(Ms), groupes_conj(Ms, Gs), member(g(_, Membres, _), Gs), include(est_nom, Membres, [_,_|_])
    ), !.
entre(en, between).
entre(fr, entre).

participants(Ms, Ns) :-
    findall(M, ( member(M, Ms), est_nom(M), \+ dep(M, compound), \+ dep(M, flat), \+ dep(M, fixed), \+ dep(M, goeswith) ), Ns).

%  S6 personnage–objet : with/avec, holding/tenant ou un verbe de tenue, entre un nom de personne (PROPN ou nom de la
%  liste des personnes ci-dessous) avant le mot et un nom après.
critere('S6', ctx(_, L, _, _, _, Ps)) :-
    member(Ms, Ps), member(W, Ms), indice(W, I), indicateur_tenue(L, W),
    member(P, Ms), indice(P, IP), IP < I, est_personne(L, P),
    member(O, Ms), indice(O, IO), IO > I, est_nom(O), !.

indicateur_tenue(L, W) :- upos(W, 'ADP'), forme_min(W, F), avec(L, F), !.
indicateur_tenue(L, W) :- est_verbe(W), lemme_min(W, Le), verbe_tenue(L, Vs), memberchk(Le, Vs), !.
indicateur_tenue(L, W) :- est_verbe(W), forme_min(W, F), forme_tenue(L, Fs), memberchk(F, Fs), !.
avec(en, with).
avec(fr, avec).
verbe_tenue(en, [hold, carry, bear, wield, grasp, clasp, clutch, grip, brandish, show, display]).
verbe_tenue(fr, [tenir, porter, brandir, saisir, serrer, agripper, montrer]).
forme_tenue(en, [holding, holds, held, carrying, carries, carried, bearing, bears, wielding, wields, grasping, clutching,
                 brandishing, showing, shows, displaying]).
forme_tenue(fr, [tenant, tient, tiennent, tenu, tenue, portant, porte, portent, brandissant, saisissant, montrant, montre]).

est_personne(_, M) :- est_propre_pos(M), !.
est_personne(L, M) :- upos(M, 'NOUN'), lemme_min(M, Le), personnes(L, Ps), memberchk(Le, Ps), !.
personnes(en, [man, woman, child, boy, girl, infant, baby, person, people, mother, father, son, daughter, brother, sister,
               king, queen, prince, princess, saint, monk, nun, priest, bishop, pope, apostle, angel, soldier, warrior, hero,
               god, goddess, lady, knight, shepherd, pilgrim, hermit, martyr, virgin, youth, maid, maiden, student, farmer,
               peasant, sailor, hunter, merchant, doctor, physician, philosopher, prophet, emperor, judge, widow, bride,
               bridegroom, dwarf, giant, devil, demon, christ, madonna, beggar, musician, workman, craftsman, fisherman]).
personnes(fr, [homme, femme, enfant, garcon, fille, bebe, personne, mere, pere, fils, frere, soeur, roi, reine, prince,
               princesse, saint, saints, sainte, moine, nonne, pretre, eveque, pape, apotre, ange, soldat, guerrier, heros, dieu,
               deesse, dame, chevalier, berger, pelerin, ermite, martyr, vierge, jeune, servante, etudiant, fermier, paysan,
               marin, chasseur, marchand, docteur, medecin, philosophe, prophete, empereur, juge, veuve, mariee, marie,
               nain, geant, diable, demon, christ, madone, mendiant, musicien, ouvrier, artisan, pecheur]).

%  S7 possession, parenté : un déterminant possessif (his, her, their, its ; son, sa, ses, leur, leurs), « 's », ou
%  of/de suivi d'un nom propre (les déterminants du groupe sont sautés).
critere('S7', ctx(_, L, _, _, _, Ps)) :-
    member(Ms, Ps),
    (   member(W, Ms), est_possessif(W)
    ->  true
    ;   member(W, Ms), upos(W, 'ADP'), lemme_min(W, Le), de_of(L, Le), indice(W, I),
        suivant_hors_det(Ms, I, S), est_propre_pos(S)
    ), !.
de_of(en, of).
de_of(fr, de).
de_of(fr, 'd\'').

suivant_hors_det(Ms, I, S) :-
    I1 is I + 1, mot_a(Ms, I1, M),
    (   upos(M, 'DET') -> suivant_hors_det(Ms, I1, S) ; S = M ).

%  S8 personnage et notion : un nom propre (PROPN) coordonné à un nom d'action ou de notion : NOUN dont le lemme se termine
%  par -tion, -ment, -ance, -ité (-ity en anglais), -ion, ou NOUN sans déterminant (ni det, ni possessif dépendant).
critere('S8', ctx(_, _, _, _, _, Ps)) :-
    member(Ms, Ps), groupes_conj(Ms, Gs), member(g(_, Membres, Coords), Gs), Coords \== [],
    member(P, Membres), est_propre_pos(P),
    member(N, Membres), N \== P, upos(N, 'NOUN'),
    (   nom_action(N) -> true ; \+ a_determinant(Ms, N) ), !.

nom_action(M) :- lemme_min(M, Le), member(Suf, [tion, ment, ance, ite, ity, ion]), atom_concat(_, Suf, Le), !.
a_determinant(Ms, M) :- indice(M, I), member(C, Ms), tete(C, I), ( dep(C, det) ; est_possessif(C) ), !.

%  S9 « X as Y » : as (en), en/comme (fr), suivi d'un nom (en sautant déterminants, adjectifs, numéraux), hors locutions
%  figées : such as, as well as, as … as, en général, comme si.
critere('S9', ctx(_, L, _, _, _, Ps)) :-
    member(Ms, Ps), member(W, Ms), indice(W, I), forme_min(W, F), conj_role(L, F),
    \+ locution_figee(Ms, L, I, F),
    suivi_d_un_nom(Ms, I), !.
conj_role(en, as).
conj_role(fr, en).
conj_role(fr, comme).

locution_figee(Ms, _, I, as) :- I0 is I - 1, mot_a(Ms, I0, P), forme_min(P, such), !.
locution_figee(Ms, _, I, as) :- I1 is I + 1, mot_a(Ms, I1, S), forme_min(S, well), !.
locution_figee(Ms, _, I, as) :- I1 is I + 1, member(S, Ms), indice(S, J), J > I1, J =< I + 4, forme_min(S, as), !.
locution_figee(Ms, _, I, F) :- memberchk(F, [en, comme]), I1 is I + 1, mot_a(Ms, I1, S), forme_min(S, G), memberchk(G, [general, si]), !.

suivi_d_un_nom(Ms, I) :-
    I1 is I + 1, mot_a(Ms, I1, M),
    (   est_nom(M) -> true
    ;   upos(M, U), memberchk(U, ['DET', 'ADJ', 'NUM']), suivi_d_un_nom(Ms, I1)
    ).

%  S10 référence textuelle : un nom de livre biblique suivi d'un numéro (« Genesis 3:1 », « Judges 6-12 », « 1 Kings 3 »),
%  ou une référence numérique : chiffres avec « : » ou « , » (« 3:1 », « 3,1-5 »). Le nom de livre seul ne suffit pas (Job,
%  John, Daniel sont aussi des prénoms).
critere('S10', ctx(_, _, Texte, _, Toks, _)) :-
    (   livre_suivi_d_un_numero(Toks) -> true
    ;   reference_numerique(Texte)
    ), !.

livre_suivi_d_un_numero(Toks) :-
    append(_, [B, N|_], Toks), livre_biblique(B), atom_number(N, _), !.

reference_numerique(Texte) :-
    string_codes(Texte, Cs),
    append(_, [D1, S|Rest], Cs), code_type(D1, digit), memberchk(S, [0':, 0',]),
    saute_espaces(Rest, [D2|_]), code_type(D2, digit), !.
saute_espaces([0' |T], R) :- !, saute_espaces(T, R).
saute_espaces(R, R).

livre_biblique(B) :- memberchk(B, [genesis, exodus, leviticus, numbers, deuteronomy, joshua, judges, ruth, samuel, kings,
        chronicles, ezra, nehemiah, esther, job, psalms, psalm, proverbs, ecclesiastes, isaiah, jeremiah, lamentations, ezekiel,
        daniel, hosea, joel, amos, obadiah, jonah, micah, nahum, habakkuk, zephaniah, haggai, zechariah, malachi, tobit, judith,
        wisdom, sirach, ecclesiasticus, baruch, maccabees, matthew, mark, luke, john, acts, romans, corinthians, galatians,
        ephesians, philippians, colossians, thessalonians, timothy, titus, philemon, hebrews, james, peter, jude, revelation,
        apocalypse, genese, exode, levitique, nombres, deuteronome, josue, juges, rois, chroniques, esdras, nehemie, psaumes,
        proverbes, ecclesiaste, isaie, jeremie, ezechiel, osee, abdias, jonas, michee, habacuc, sophonie, aggee, zacharie,
        malachie, matthieu, marc, luc, jean, actes, romains, corinthiens, galates, ephesiens, philippiens, colossiens,
        thessaloniciens, timothee, tite, hebreux, jacques, pierre]).

%  S11 ellipse : « respectively »/« respectivement » ; ou un « / » entre segments (hors and/or, et/ou et fractions) ; ou
%  une coordination de syntagmes prépositionnels dont chaque terme porte sa préposition (dépendance case) et dont au moins
%  un terme est réduit à sa tête (ses seuls dépendants sont case, cc, punct, conj).
critere('S11', ctx(_, _, _, Min, Toks, Ps)) :-
    (   ( memberchk(respectively, Toks) ; memberchk(respectivement, Toks) ) -> true
    ;   barre_entre_segments(Min) -> true
    ;   member(Ms, Ps), groupes_conj(Ms, Gs), member(g(_, Membres, _), Gs),
        include(avec_case(Ms), Membres, Cs), Cs = [_,_|_],
        member(R, Cs), reduit_a_sa_tete(Ms, R)
    ), !.

avec_case(Ms, M) :- a_enfant_dep(Ms, M, case).
reduit_a_sa_tete(Ms, M) :-
    indice(M, I),
    \+ ( member(C, Ms), tete(C, I), \+ ( dep(C, D), memberchk(D, [case, cc, punct, conj]) ) ).

barre_entre_segments(Min) :-
    string_codes(Min, Cs0),
    retire_sous(Cs0, "and/or", Cs1), retire_sous(Cs1, "et/ou", Cs2),
    append(Av, [0'/|Ap], Cs2),
    \+ ( Av \== [], last(Av, A), code_type(A, digit), Ap = [B|_], code_type(B, digit) ), !.

retire_sous(Cs, Motif, Out) :-
    string_codes(Motif, M),
    (   append(Av, Reste0, Cs), append(M, Ap, Reste0) -> append(Av, [0' |Ap], Cs1), retire_sous(Cs1, Motif, Out)
    ;   Out = Cs
    ).

%  S12 genre ou mode : landscape(s), portrait(s), view(s) of, representation(s), still life ; paysage(s), nature(s) morte(s),
%  vue(s) de/d', représentation(s), portrait(s).
critere('S12', ctx(_, _, _, _, Toks, _)) :-
    (   member(T, Toks), memberchk(T, [landscape, landscapes, portrait, portraits, representation, representations,
                                       paysage, paysages])
    ;   append(_, [V, P|_], Toks), memberchk(V, [view, views]), P == of
    ;   append(_, [V, P|_], Toks), memberchk(V, [vue, vues]), memberchk(P, [de, d])
    ;   append(_, [S, Lf|_], Toks), S == still, memberchk(Lf, [life, lifes, lives])
    ;   append(_, [N, M|_], Toks), memberchk(N, [nature, natures]), memberchk(M, [morte, mortes])
    ), !.

%  S13 subdivision à nom : la notation contient « ( », un nom en majuscules, « ) » suivie d'un suffixe non vide.
critere('S13', ctx(N, _, _, _, _, _)) :- subdivision_a_nom(N, _, _).

%  S14 « : » : un deux-points du libellé hors référence numérique (chiffre, « : », chiffre).
critere('S14', ctx(_, _, Texte, _, _, _)) :- deux_points_hors_reference(Texte), !.

deux_points_hors_reference(Texte) :-
    string_codes(Texte, Cs),
    append(Av, [0':|Ap], Cs),
    \+ ( Av \== [], last(Av, A), code_type(A, digit), saute_espaces(Ap, [D|_]), code_type(D, digit) ), !.

%  S15 exclusion, « other » : other(s), except ; autre(s), excepté, sauf ; « in general », « en général ».
critere('S15', ctx(_, L, _, _, Toks, _)) :- marqueur_exclusion(L, Toks), !.
marqueur_exclusion(en, Toks) :- ( member(T, Toks), memberchk(T, [other, others, except]) ; append(_, [in, general|_], Toks) ), !.
marqueur_exclusion(fr, Toks) :- ( member(T, Toks), memberchk(T, [autre, autres, excepte, sauf]) ; append(_, [en, general|_], Toks) ), !.

%  S16 numéral : un mot NUM (hors one, un, une, qui sont des déterminants indéfinis étiquetés NUM) ou un nombre écrit
%  (two … twelve ; deux … douze).
critere('S16', ctx(_, L, _, _, Toks, Ps)) :-
    (   member(Ms, Ps), member(M, Ms), upos(M, 'NUM'), forme_min(M, F), \+ memberchk(F, [one, un, une])
    ;   member(T, Toks), nombre_ecrit(L, Ns), memberchk(T, Ns)
    ), !.
nombre_ecrit(en, [two, three, four, five, six, seven, eight, nine, ten, eleven, twelve]).
nombre_ecrit(fr, [deux, trois, quatre, cinq, six, sept, huit, neuf, dix, onze, douze]).

%  S17 témoin classe simple : un seul groupe nominal (un nom tête non subordonné à un autre nom), sans verbe ni
%  coordination, et aucune des constructions S1 à S16.
critere_temoin('S17', ctx(_, _, _, _, _, Ps), S1a16) :-
    S1a16 == [],
    findall(G, ( member(Ms, Ps), groupe_nominal(Ms, G) ), Gs), Gs = [_],
    \+ ( member(Ms, Ps), a_verbe_vrai(Ms) ),
    \+ ( member(Ms, Ps), groupes_conj(Ms, [_|_]) ).

groupe_nominal(Ms, M) :-
    member(M, Ms), est_nom(M),
    \+ dep(M, compound), \+ dep(M, flat), \+ dep(M, fixed), \+ dep(M, goeswith),
    \+ ( tete(M, H), mot_a(Ms, H, MH), est_nom(MH) ).

%  S18 témoin scène simple : exactement un VERB (hors participe adjectival), au moins un nom ou pronom, sans
%  coordination, et aucune des constructions S1 à S16.
critere_temoin('S18', ctx(_, _, _, _, _, Ps), S1a16) :-
    S1a16 == [],
    findall(V, ( member(Ms, Ps), member(V, Ms), est_verbe_vrai(V) ), [_]),
    member(Ms, Ps), member(A, Ms), ( est_nom(A) ; upos(A, 'PRON') ), !,
    \+ ( member(Ms1, Ps), ( groupes_conj(Ms1, [_|_]) ; member(C, Ms1), dep(C, cc) ) ).

%  S19 aspect de gabarit de personne : la notation est une subdivision à nom d'un gabarit de personne (11H(…), 11HH(…),
%  61B2(…)) dont le suffixe est non vide (il porte un aspect). S19 est contenue dans S13 : elle passe avant S13
%  dans l'ordre de tirage (SPEC_V0 § 9).
critere('S19', ctx(N, _, _, _, _, _)) :-
    subdivision_a_nom(N, Prefixe, Suffixe), Suffixe \== '',
    memberchk(Prefixe, ['11H', '11HH', '61B2']), !.

%  S20 personne héritée : la notation descend (par parent/2, un ancêtre au moins) d'une notation à nom, c'est-à-dire dont la
%  notation contient « ( », un nom en majuscules, « ) » (la clé nue comme 11H(JEROME) ou une subdivision S13), sans que son
%  libellé répète le nom (tous les mots du nom, sans accents ni casse, absents du libellé). Contenue dans S13 en pratique.
critere('S20', ctx(N, _, _, Min, _, _)) :-
    ancetre_a_nom(N, Nom, 0),
    \+ nom_repete(Nom, Min), !.

ancetre_a_nom(N, Nom, Prof) :-
    Prof < 40, parent(N, P),
    (   nom_de_cle(P, Nom) -> true
    ;   Prof1 is Prof + 1, ancetre_a_nom(P, Nom, Prof1)
    ).

nom_repete(Nom, Min) :-
    sans_accents_atome(Nom, N1), tokens_de(N1, Ws0),
    include([W]>>( atom_length(W, Len), Len >= 2 ), Ws0, Ws),
    Ws \== [],
    forall(member(W, Ws), sub_string(Min, _, _, _, W)).

%  S21 parenthèse : une parenthèse facultative ou qualificative dans le libellé, hors celles qui portent S2 (variante) ou
%  S15 (exclusion).
critere('S21', ctx(_, L, Texte, _, _, _)) :-
    parentheses_de(Texte, Contenus),
    member(C, Contenus),
    normaliser_texte(C, Cm), tokens_de(Cm, Ts),
    \+ marqueur_variante(L, Ts), \+ marqueur_exclusion(L, Ts), !.

%  S22 lettres doublées : deux lettres majuscules identiques consécutives dans la notation hors parenthèses (11HH, 25FF).
critere('S22', ctx(N, _, _, _, _, _)) :-
    notation_hors_parentheses(N, Cs),
    append(_, [A, A|_], Cs), char_type(A, upper), !.

%  S23 « ~ » de contexte : « ~ », « contexte : », « context: ».
critere('S23', ctx(_, _, Texte, Min, _, _)) :-
    (   sub_string(Texte, _, _, _, "~") -> true
    ;   member(M, ["contexte :", "contexte:", "context:", "context :"]), sub_string(Min, _, _, _, M)
    ), !.

/* ---------- aides sur la notation et le texte ---------- */

%  subdivision_a_nom(+Notation, -Préfixe, -Suffixe) : « P(NOM)S » avec NOM sans minuscule et au moins une lettre
%  majuscule, S non vide ; Préfixe = P.
subdivision_a_nom(N, Prefixe, Suffixe) :-
    sub_atom(N, Av, 1, _, '('), !,
    sub_atom(N, 0, Av, _, Prefixe0),
    Av1 is Av + 1,
    sub_atom(N, Av1, _, 0, Reste),
    sub_atom(Reste, Ap, 1, _, ')'), !,
    sub_atom(Reste, 0, Ap, _, Nom),
    Ap1 is Ap + 1, sub_atom(Reste, Ap1, _, 0, Suffixe0),
    Suffixe0 \== '',
    nom_en_majuscules(Nom),
    Prefixe = Prefixe0, Suffixe = Suffixe0.

%  nom_de_cle(+Notation, -Nom) : le nom entre parenthèses (en majuscules) d'une notation à nom, suffixe ou non.
nom_de_cle(N, Nom) :-
    sub_atom(N, Av, 1, _, '('), !,
    Av1 is Av + 1, sub_atom(N, Av1, _, 0, Reste),
    sub_atom(Reste, Ap, 1, _, ')'), !,
    sub_atom(Reste, 0, Ap, _, Nom),
    nom_en_majuscules(Nom).

nom_en_majuscules(Nom) :-
    atom_chars(Nom, Cs),
    \+ ( member(C, Cs), char_type(C, lower) ),
    member(C, Cs), char_type(C, upper), !.

notation_hors_parentheses(N, Cs) :-
    atom_chars(N, Cs0), hors_parentheses(Cs0, 0, Cs).
hors_parentheses([], _, []).
hors_parentheses(['('|T], D, Out) :- !, D1 is D + 1, hors_parentheses(T, D1, Out).
hors_parentheses([')'|T], D, Out) :- !, D1 is max(0, D - 1), hors_parentheses(T, D1, Out).
hors_parentheses([C|T], 0, [C|Out]) :- !, hors_parentheses(T, 0, Out).
hors_parentheses([_|T], D, Out) :- hors_parentheses(T, D, Out).

%  parentheses_de(+Texte, -Contenus) : contenus des parenthèses de niveau 1 (textes), dans l'ordre.
parentheses_de(Texte, Contenus) :-
    string_codes(Texte, Cs), pars(Cs, 0, [], Contenus).
pars([], _, _, []).
pars([0'(|T], 0, _, Out) :- !, pars(T, 1, [], Out).
pars([0'(|T], D, Acc, Out) :- D > 0, !, D1 is D + 1, pars(T, D1, [0'(|Acc], Out).
pars([0')|T], 1, Acc, [C|Out]) :- !, reverse(Acc, R), string_codes(C, R), pars(T, 0, [], Out).
pars([0')|T], D, Acc, Out) :- D > 1, !, D1 is D - 1, pars(T, D1, [0')|Acc], Out).
pars([C|T], D, Acc, Out) :- D > 0, !, pars(T, D, [C|Acc], Out).
pars([_|T], 0, Acc, Out) :- pars(T, 0, Acc, Out).

/* ------------------------------------------------------------------------------------------------------------- */
/* Chargement des données (iconclass.pl, libelles_lus.pl) : alimente les quatre prédicats d'accès                  */

%  charger_donnees(+Dossier) : lit Dossier/iconclass.pl (libelle/3, enfant/3, mot_cle/3 en en et fr) et
%  Dossier/libelles_lus.pl (partie/7 en en et fr) ; remplace les faits précédents. Échoue avec un message explicite si un
%  fichier manque. Une notation peut avoir plusieurs parents (parent/2 a alors plusieurs solutions : les notations à lettres
%  doublées sont aussi filles de leur pendant à lettre simple) ; partition.pl en tient compte.
charger_donnees(Dossier) :-
    must_be(atom, Dossier),
    forall(member(P, [libelle_brut(_,_,_), lecture(_,_,_), parent(_,_), mots_cles(_,_,_)]), retractall(P)),
    atomic_list_concat([Dossier, '/iconclass.pl'], Ic),
    atomic_list_concat([Dossier, '/libelles_lus.pl'], Ll),
    forall(member(F, [Ic, Ll]),
           (   exists_file(F) -> true
           ;   throw(error(existence_error(file, F), context(charger_donnees/1, 'fichier de la base absent')))
           )),
    retractall(mc_tmp(_, _, _)),
    lire_termes(Ic, charge_iconclass),
    vider_mots_cles,
    lire_termes(Ll, charge_lus).

lire_termes(Fichier, Action) :-
    setup_call_cleanup(
        open(Fichier, read, S, [encoding(utf8)]),
        repeat_lire(S, Action),
        close(S)).

repeat_lire(S, Action) :-
    read_term(S, T, []),
    (   T == end_of_file -> true
    ;   call(Action, T), repeat_lire(S, Action)
    ).

charge_iconclass(libelle(N, L, T)) :- memberchk(L, [en, fr]), !, assertz(libelle_brut(N, L, T)).
charge_iconclass(enfant(P, C, _)) :- !,
    (   parent(C, P) -> true ; assertz(parent(C, P)) ).      % une notation peut avoir plusieurs parents (lettres doublées)
charge_iconclass(mot_cle(N, L, K)) :- memberchk(L, [en, fr]), !,
    assertz(mc_tmp(N, L, K)).
charge_iconclass(_).

vider_mots_cles :-
    findall((N-L)-K, mc_tmp(N, L, K), Ps0), retractall(mc_tmp(_, _, _)),
    msort(Ps0, Ps), group_pairs_by_key(Ps, Gs),
    forall(member((N-L)-Ks, Gs), assertz(mots_cles(N, L, Ks))).

charge_lus(partie(N, L, _, _, _, _, Ph)) :- memberchk(L, [en, fr]), !,
    forall(member(phrase(Ms), Ph), assertz(lecture(N, L, Ms))).
charge_lus(_).
