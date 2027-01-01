/*  TESTS DE SPÉCIFICATION : seuls les mots de genre sont des prédicats sur l'œuvre (G1 à G5, critères C-1 à C-4).

    SPÉCIFICATION. SPEC_GENRE.md, v0.1 du 31/12 et v0.2 du 01/01 (/home/user/donnees/etudes/genre_oeuvre_3112/), SHA-256 de la version lue :
    8ec6b0bfe214f0067b1d2deeaf7d50c22025b5e4ee529e3295163fb6660cb775. La v0.2 prévaut. Règle écrite antérieure :
    docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md, C3.

      G1  une unité donne genre(W) si et seulement si elle est (a) genre(W), ou mot(W) avec W dans genre/1 ou genre_mode/1 ; (b) mot(W) de
          plusieurs mots dont la TÊTE est dans genre/1 (dernier mot en anglais, premier en français). La suffisante est la disjonction triée.
          v0.2 : en anglais le composé se coupe aussi au trait d'union (« self-portrait » : tête « portrait ») ; un mot français à trait
          d'union n'est pas coupé ; une tête de deux mots (« nature morte fleurie ») n'est pas reconnue.
      G2  aucun mot de genre : suffisante et nécessaire aucune, non_prise_en_charge, raisons exactement [genre_sans_mot_de_genre].
      G3  la nécessaire est inchangée (l'ancienne disjonction de toutes les unités genre(W) et mot(W)), ou aucune par G2.
      G4  la raison sujet_du_genre_non_representable garde son critère (unite_de_genre/1, sans (b)) : aucune ligne ne gagne compilee.
      G5  avec --coordination-classes, même filtre ; v0.2 : une alternative d'un terme exigé n'est dicible que si TOUS ses mots sont de
          genre, un terme sans alternative dicible est indicible, avec ou sans segment juxtaposé ; conjonction indicible : G2 sans
          juxtaposition, sinon elle disparaît de la disjonction, et G2 s'il ne reste rien.
      25H v0.2 : « landscapes » a la requête de sa sœur 25K, dont le sujet est perdu : C8 (collision_de_soeurs) la rend partielle.
          L'attendu de la v0.1 (compilee) était faux. compiler/3 n'applique pas C8 : il la rend encore compilee.

    ATTENDUS. Établis d'après la spécification. L'oracle de G1 (oracle_g1/4) est écrit ici ; les listes de genre/1 et genre_mode/1 y sont
    recopiées (un témoin vérifie qu'elles sont restées les mêmes, la spécification disant libelles_iconclass.pl inchangé). Sur la base réelle,
    les unités d'une ligne sont lues par definitions:definition/3 et definitions:groupes_de_la_partie_propre/5 (definitions.pl est inchangé par
    la spécification). Les exemples de la spécification sont marqués « spec » ; les autres lignes réelles sont « dérivées » du libellé par G1.
    Le code compilé n'est lu que pour ses noms, signatures et formats.

    CE QUE LE FICHIER NE DÉCIDE PAS (les deux lectures passent ; aucune de ces formes n'est sur une ligne réelle jugée) :
      - « large still-life » : la tête « still-life » est dans genre/1, mais la coupe au trait d'union donne « life » ;
      - une conjonction dont un terme est indicible et dont le segment juxtaposé est dicible : G2, ou ce segment seul ;
      - une alternative faite de mots de genre et d'un nom propre : dicible ou non.
    Aucun attendu non plus pour les raisons de voisinage, FCR et statuts de définitions (C-4 : comptés par l'auteur de la mesure).

    MONTAGES. Sans OEDIPAMAAS_BASE, les groupes sur analyses écrites à la main tournent avec des doublures déclarées (morphologie, WordNet,
    Iconclass vides) ; avec la base, les mêmes groupes tournent sur la vraie morphologie, et les groupes sur base réelle s'ajoutent (sinon
    annoncés SAUTÉS). Les lectures synthétiques n'atteignent que les notations « 97Q… » (libelles_lus:partie/7 et, pour G1 à G4,
    definitions:definition/3 et type_libelle/2, enveloppés le temps du groupe).

    INDEX AVANT / APRÈS (C-1 à C-3 sur toutes les lignes) : OEDIPAMAAS_GENRE_INDEX_AVANT et OEDIPAMAAS_GENRE_INDEX_APRES, deux
    requetes_index.pl construits de la même façon (même registre, même option) ; OEDIPAMAAS_GENRE_OPTION=1 s'ils ont été construits avec
    --coordination-classes. Sans les deux variables le groupe est annoncé SAUTÉ.

    GÉNÉRATEURS. Graine fixée 20261231 et graine variable OEDIPAMAAS_GRAINE (défaut : l'horloge), écrite sur la sortie d'erreur.
    UN TEST QUI ÉCHOUE est un résultat : il ne s'affaiblit pas (rôle : ingénieur de tests).  */
:- encoding(utf8).
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module('../../oedipamaas/socle/requetes_iconclass', []).
:- use_module('../../oedipamaas/socle/definitions', []).
:- use_module('../../oedipamaas/socle/libelles_iconclass', []).
:- use_module('../../oedipamaas/socle/coordination_classes', []).
:- use_module('../../oedipamaas/socle/renforcement', []).
:- use_module('../../oedipamaas/socle/sujets', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(random)).
:- use_module(library(ordsets)).
:- use_module(library(aggregate)).
:- use_module(library(prolog_wrap)).

:- dynamic libelles_lus:partie/7.
:- dynamic g3112_partie/4, g3112_def/3, g3112_base_chargee/0, g3112_doublure/1, g3112_memo/2.

% ================================================================================================================================
% L'oracle de G1, écrit d'après la spécification seule
% ================================================================================================================================

genre_1([landscape, seascape, portrait, view, veduta, cityscape, townscape, panorama, representation, 'still-life', depiction,
         paysage, marine, vue, 'représentation', 'nature morte', portraiture]).
genre_mode_1([portray, depict, represent, portraiturer, 'représenter', figurer]).

dans_genre(W) :- genre_1(G), memberchk(W, G).
dans_mode(W) :- genre_mode_1(G), memberchk(W, G).

mots_de(W, Ms) :- atomic_list_concat(Ms, ' ', W).
tete_de(en, Ms, T) :- last(Ms, T).
tete_de(fr, [T|_], T).

% oracle_g1(+Langue, +Unite, -Atome, -Verdict) : Verdict = oui | non | indetermine ; une unité nom/1 ne donne jamais d'atome
% le verdict est calculé avant d'être unifié : interroger l'oracle avec un verdict donné ne change pas la réponse
oracle_g1(_, genre(W), genre(W), V) :- !, V = oui.
oracle_g1(L, mot(W), genre(W), V) :- !, verdict_mot(L, W, V0), V = V0.
oracle_g1(_, nom(_), aucun, V) :- V = non.

verdict_mot(L, W, V) :-
    (   ( dans_genre(W) ; dans_mode(W) ) -> V = oui
    ;   mots_de(W, Ms), verdict_compose(L, Ms, V) ).

% en français : le premier mot (séparé par des espaces ; un trait d'union ne coupe pas, une tête de deux mots n'est pas reconnue)
verdict_compose(fr, [T, _|_], V) :- !, ( dans_genre(T) -> V = oui ; V = non ).
verdict_compose(fr, [_], non).
% en anglais : le dernier mot, coupé aussi au trait d'union
verdict_compose(en, Ms, V) :-
    last(Ms, D), atomic_list_concat(Ps, '-', D), last(Ps, T),
    (   Ms = [_, _|_], Ps = [_, _|_], dans_genre(D) -> V = indetermine
    ;   Ms = [_, _|_], dans_genre(D) -> V = oui
    ;   ( Ms = [_, _|_] -> true ; Ps = [_, _|_] ), dans_genre(T) -> V = oui
    ;   V = non ).

% attendus(+Langue, +Unites, -Requis, -Permis) : les atomes que la suffisante doit et peut porter
attendus(L, Us, Requis, Permis) :-
    findall(A-V, ( member(U, Us), oracle_g1(L, U, A, V), V \== non ), AVs),
    findall(A, member(A-oui, AVs), R0), sort(R0, Requis),
    findall(A, member(A-_, AVs), P0), sort(P0, Permis).
% l'ancienne disjonction (G3) : genre(W) pour toute unité genre(W) ou mot(W)
ancienne(Us, As) :- findall(genre(W), ( member(U, Us), ( U = genre(W) ; U = mot(W) ) ), A0), sort(A0, As).

unites_de(Groupes, Us) :- findall(U, ( member(un_de(As), Groupes), member(A, As), member(U, A) ), Us).

ou_ou_un_t([F], F) :- !.
ou_ou_un_t(Fs, ou(Fs)).

% --- La forme d'une formule et la logique propositionnelle sur ses atomes -------------------------------------------------------

atomes_de_formule(F, As) :- findall(A, atome_de(F, A), As0), sort(As0, As).
atome_de(et(Fs), A) :- !, member(F, Fs), atome_de(F, A).
atome_de(ou(Fs), A) :- !, member(F, Fs), atome_de(F, A).
atome_de(A, A).

% la formule est une disjonction d'atomes (un atome seul compris)
disjonction_d_atomes(ou(Fs), As) :- !, forall(member(F, Fs), \+ ( F = et(_) ; F = ou(_) )), As = Fs.
disjonction_d_atomes(F, [F]) :- F \= et(_).

vrai(et(Fs), V) :- !, forall(member(F, Fs), vrai(F, V)).
vrai(ou(Fs), V) :- !, once(( member(F, Fs), vrai(F, V) )).
vrai(A, V) :- memberchk(A, V).

% Les formules jugées sont positives (et, ou, atomes) : F entraîne G si et seulement si chaque terme de la forme disjonctive de F,
% ses seuls atomes pris pour vrais, rend G vraie. Exact quel que soit le nombre d'atomes.
dnf(et(Fs), D) :- !, foldl(produit, Fs, [[]], D).
dnf(ou(Fs), D) :- !, maplist(dnf, Fs, Ds), append(Ds, D0), sort(D0, D).
dnf(A, [[A]]).
produit(F, D0, D) :- dnf(F, DF), findall(C, ( member(C0, D0), member(C1, DF), ord_union(C0, C1, C) ), D1), sort(D1, D).

implique(F, G) :- dnf(F, D), forall(member(V, D), vrai(G, V)).
equivalentes(F, G) :- implique(F, G), implique(G, F).

% ================================================================================================================================
% La base et les doublures
% ================================================================================================================================

g3112_base(B) :- getenv('OEDIPAMAAS_BASE', B), B \== ''.

charger_base_une_fois :-
    (   g3112_base_chargee -> true
    ;   g3112_base(B),
        oedipamaas:charger_base(B),
        forall(member(F, [ressources, libelles_lus]), charger_fichier(B, F)),
        assertz(g3112_base_chargee) ).
charger_fichier(B, F) :-
    atomic_list_concat([B, '/', F, '.qlf'], Q),
    (   exists_file(Q) -> load_files(Q, []) ; atomic_list_concat([B, '/', F, '.pl'], P), load_files(P, []) ).

% l'environnement des analyses écrites à la main : la base si elle est donnée, sinon des doublures déclarées
montage_en_place :-
    (   g3112_base(_) -> charger_base_une_fois
    ;   wrap_predicate(sujets:morphologie_exigee, g3112m, _, true),
        assertz(morphologie:lemmes(_, _, []), R1),
        assertz((morphologie:tous_lemmes(W, Ws) :- Ws = [W]), R2),
        dynamic(wordnet:s/6), dynamic(ressources:wolf/2), dynamic(iconclass:n/1), dynamic(iconclass:enfant/3),
        dynamic(iconclass:libelle/3), dynamic(iconclass:mot_cle/3),
        assertz(g3112_doublure(R1)), assertz(g3112_doublure(R2))
    ),
    wrap_predicate(libelles_lus:partie(N, L, R, G, Net, Ms, Ph), g3112, PartieReelle,
                   (   nonvar(N), user:g3112_partie(N, _, _, _)
                   ->  R = 1, G = propre, Ms = [], user:g3112_partie(N, L, Net, Ph)
                   ;   PartieReelle ) ),
    abolish_all_tables.
montage_retire :-
    ignore(unwrap_predicate(libelles_lus:partie/7, g3112)),
    ignore(unwrap_predicate(sujets:morphologie_exigee/0, g3112m)),
    forall(retract(g3112_doublure(R)), erase(R)),
    retractall(g3112_partie(_, _, _, _)),
    abolish_all_tables.

% pour G1 à G4 : la définition est écrite à la main (les « unités de la définition » de G1) et le type est genre
definitions_en_place :-
    montage_en_place,
    wrap_predicate(definitions:definition(N, L, D), g3112, DefReelle,
                   (   nonvar(N), user:g3112_def(N, _, _)
                   ->  user:g3112_def(N, L, Gs), D = def(genre, Gs, [], [], [])
                   ;   DefReelle ) ),
    wrap_predicate(definitions:type_libelle(N2, T), g3112, TypeReel,
                   ( nonvar(N2), user:g3112_def(N2, _, _) -> T = genre ; TypeReel ) ).
definitions_retirees :-
    ignore(unwrap_predicate(definitions:definition/3, g3112)),
    ignore(unwrap_predicate(definitions:type_libelle/2, g3112)),
    retractall(g3112_def(_, _, _)),
    montage_retire.

% analyse(+[w(Forme, Upos, Tete, Dep)], -Net, -Phrases) : lemme = forme ; positions de caractères calculées
analyse(Ws, Net, [phrase(Ms)]) :- analyse_(Ws, 1, 0, Fs, Ms), atomic_list_concat(Fs, Net).
analyse_([], _, _, [], []).
analyse_([w(F, U, H, Dp)|Ws], I, Prec, [Txt|Fs], [mot(I, F, F, U, [], H, Dp, Deb, Fin)|Ms]) :-
    (   I == 1 -> Deb = 0, Txt = F ; Deb is Prec + 1, atom_concat(' ', F, Txt) ),
    atom_length(F, Len), Fin is Deb + Len, I1 is I + 1,
    analyse_(Ws, I1, Fin, Fs, Ms).

% les groupes qui ne tourneront pas sont annoncés au chargement
:- initialization(annoncer_les_sauts).
annoncer_les_sauts :-
    (   g3112_base(_) -> true
    ;   format(user_error, "test_genre_oeuvre : groupes sur base réelle SAUTÉ (OEDIPAMAAS_BASE absente)~n", []) ),
    (   getenv('OEDIPAMAAS_GENRE_INDEX_AVANT', A), A \== '', getenv('OEDIPAMAAS_GENRE_INDEX_APRES', B), B \== '' -> true
    ;   format(user_error, "test_genre_oeuvre : groupe genre_index SAUTÉ (OEDIPAMAAS_GENRE_INDEX_AVANT et _APRES absentes)~n", []) ).

% ================================================================================================================================
% La compilation d'une ligne synthétique
% ================================================================================================================================

notation_synth('97Q1').

% compiler_synth(+Langue, +Groupes, -c(Type, Suff, Nec, Statut, Raisons))
compiler_synth(L, Groupes, C) :-
    notation_synth(N),
    analyse([w(representation, 'NOUN', 0, root)], Net, Ph),
    setup_call_cleanup(
        ( assertz(g3112_partie(N, L, Net, Ph)), assertz(g3112_def(N, L, Groupes)), abolish_all_tables ),
        compiler_ligne(N, L, C),
        ( retractall(g3112_partie(_, _, _, _)), retractall(g3112_def(_, _, _)), abolish_all_tables )).

compiler_ligne(N, L, c(T, S, Ne, St, Rs)) :-
    (   requetes_iconclass:compiler(N, L, compilation(N, L, T, S, Ne, St, Rs, _)) -> true
    ;   throw(error(compiler_echoue(N, L), _)) ).

% un groupe par défaut : une alternative par unité
groupes_de(Us, [un_de(Alts)]) :- maplist([U, [U]]>>true, Us, Alts).

% --- Les jugements ---------------------------------------------------------------------------------------------------------------

raisons_d_erreur(Rs, Es) :-
    include([R]>>( R = exception(_) ; R == echec ; R = detecteur_en_erreur(_, _) ; R = detecteur_en_echec(_) ; R = mal_formee(_) ), Rs, Es).

% G2 : ni requête, ni invalide, ni échec
juger_g2(Cas, c(T, S, Ne, St, Rs)) :-
    (   T == genre, S == aucune, Ne == aucune, St == non_prise_en_charge, Rs == [genre_sans_mot_de_genre]
    ->  true
    ;   format(user_error, "~n  ~w : G2 attendu (aucune, aucune, non_prise_en_charge, [genre_sans_mot_de_genre]), obtenu ~q~n", [Cas, c(T, S, Ne, St, Rs)]),
        fail ).

juger_suffisante(Cas, N, Atomes, c(T, S, Ne, St, Rs)) :-
    sort(Atomes, As), ou_ou_un_t(As, F),
    (   T == genre, S == requete(N, F), St \== non_prise_en_charge, St \== invalide, \+ memberchk(genre_sans_mot_de_genre, Rs),
        raisons_d_erreur(Rs, [])
    ->  true
    ;   format(user_error, "~n  ~w : suffisante attendue ~q, obtenu ~q~n", [Cas, requete(N, F), c(T, S, Ne, St, Rs)]), fail ).

juger_necessaire(Cas, N, Atomes, c(_, _, Ne, _, _)) :-
    sort(Atomes, As), ou_ou_un_t(As, F),
    (   Ne == requete(N, F) -> true
    ;   format(user_error, "~n  ~w : nécessaire attendue ~q, obtenue ~q~n", [Cas, requete(N, F), Ne]), fail ).

% ================================================================================================================================
% 0. L'oracle : ses listes, ses exemples (ces tests jugent l'oracle, non le compilateur)
% ================================================================================================================================

:- begin_tests(genre_oracle).

test(les_listes_de_la_specification_sont_celles_du_module) :-
    genre_1(G), forall(member(W, G), assertion(libelles_iconclass:genre(W))),
    forall(libelles_iconclass:genre(W2), assertion(memberchk(W2, G))),
    genre_mode_1(M), forall(member(W3, M), assertion(libelles_iconclass:genre_mode(W3))),
    forall(libelles_iconclass:genre_mode(W4), assertion(memberchk(W4, M))).
test(exemples_de_l_oracle, [forall(member(L-U-V, [
        en-mot('symbolic representation')-oui, en-mot('promised land')-non, fr-mot('croissant de lune')-non,
        fr-mot('vue panoramique')-oui, fr-mot('paysage en régions tropicales')-oui, en-mot('vue panoramique')-non,
        fr-mot('symbolic representation')-non, en-mot('portrait painter')-non, fr-mot('peinture de paysage')-non,
        en-mot('still-life')-oui, en-mot('self-portrait')-oui, fr-mot('self-portrait')-non, fr-mot('nature morte fleurie')-non,
        en-mot('portrait-bust')-non, en-mot('group self-portrait')-oui, en-mot('self-portrait painter')-non,
        fr-mot('portrait-charge grotesque')-non, fr-mot('paysage sous-marin')-oui, en-mot('large still-life')-indetermine,
        en-mot(painting)-non, en-nom(['PORTRAIT'])-non, en-mot('self represent')-non]))]) :-
    once(oracle_g1(L, U, _, Obtenu)), assertion(Obtenu == V),
    forall(( member(Autre, [oui, non, indetermine]), Autre \== V ), assertion(\+ oracle_g1(L, U, _, Autre))).
test(implication_propositionnelle) :-
    assertion(implique(et([genre(a), genre(b)]), genre(a))), assertion(\+ implique(genre(a), et([genre(a), genre(b)]))),
    assertion(implique(genre(a), ou([genre(a), genre(b)]))), assertion(\+ implique(ou([genre(a), genre(b)]), genre(a))).

:- end_tests(genre_oracle).

% ================================================================================================================================
% 1. G1, G2 : des définitions écrites à la main
% ================================================================================================================================

% g1(Cas, Langue, Unites, Attendu) : Attendu = [Atomes] (suffisante = disjonction triée) | g2
% (a)
g1(a_genre_unite, en, [genre(portrait), mot(horse)], [genre(portrait)]).
g1(a_mot_de_genre_1, en, [mot(landscape), mot(horse)], [genre(landscape)]).
g1(a_mot_de_genre_mode, en, [mot(depict), mot(tile)], [genre(depict)]).
g1(a_francais, fr, [genre('représentation'), mot(figurer), mot(brique)], [genre(figurer), genre('représentation')]).
g1(a_nature_morte, fr, [mot('nature morte'), mot(fleur)], [genre('nature morte')]).
g1(a_still_life, en, [mot('still-life'), mot(flower)], [genre('still-life')]).
g1(a_mots_pleins_ecartes, en, [mot(painting), mot(emblem), mot(allegory), genre(represent)], [genre(represent)]).
g1(a_un_nom_n_est_jamais_un_genre, en, [nom(['PORTRAIT']), genre(view), mot(horse)], [genre(view)]).
g1(a_disjonction_triee_sans_doublon, en, [genre(view), mot(view), genre(portrait), mot(portrait), mot(zog)], [genre(portrait), genre(view)]).
g1(a_un_seul_atome_sans_ou, en, [mot(panorama), mot(zog)], [genre(panorama)]).
% (b), positifs
g1(b_en_symbolic_representation, en, [mot('symbolic representation'), mot(symbolic), mot(allegory)], [genre('symbolic representation')]).
g1(b_en_panoramic_view, en, [mot('panoramic view'), mot(zog)], [genre('panoramic view')]).
g1(b_en_trois_mots, en, [mot('bird eye view'), mot(zog)], [genre('bird eye view')]).
% v0.2 : le trait d'union coupe en anglais, pas en français
g1(b_en_self_portrait, en, [mot('self-portrait'), mot(artist)], [genre('self-portrait')]).
g1(b_en_groupe_self_portrait, en, [mot('group self-portrait'), mot(zog)], [genre('group self-portrait')]).
g1(b_fr_paysage_sous_marin, fr, [mot('paysage sous-marin'), mot(zog)], [genre('paysage sous-marin')]).
g1(b_en_trait_d_union_non_tete, en, [mot('portrait-bust')], g2).
g1(b_en_trait_d_union_tete_hors_genre, en, [mot('view-point'), mot('self-portrait painter')], g2).
g1(b_en_trait_d_union_genre_mode, en, [mot('self-represent')], g2).
g1(b_fr_trait_d_union_non_coupe, fr, [mot('self-portrait'), mot('auto-portrait'), mot('vue-panoramique'), mot('paysage-portrait')], g2).
g1(b_fr_trait_d_union_en_tete, fr, [mot('portrait-charge grotesque')], g2).
g1(b_fr_tete_de_deux_mots, fr, [mot('nature morte fleurie')], g2).
g1(b_fr_vue_panoramique, fr, [mot('vue panoramique'), mot('édifice')], [genre('vue panoramique')]).
g1(b_fr_representation_symbolique, fr, [mot('représentation symbolique'), mot(zog)], [genre('représentation symbolique')]).
g1(b_fr_long_compose, fr, [mot('paysage en régions tropicales'), mot(subtropical)], [genre('paysage en régions tropicales')]).
g1(b_avec_un_mot_simple, en, [mot('symbolic representation'), genre(represent), mot(dove)],
   [genre(represent), genre('symbolic representation')]).
% (b), négatifs
g1(b_promised_land, en, [mot('promised land'), genre(view)], [genre(view)]).
g1(b_croissant_de_lune, fr, [mot('croissant de lune'), mot(forme), mot(visage)], g2).
g1(b_en_non_tete_portrait_painter, en, [mot('portrait painter')], g2).
g1(b_en_non_tete_view_point, en, [mot('view point')], g2).
g1(b_en_non_tete_landscape_garden, en, [mot('landscape garden'), mot(zog)], g2).
g1(b_en_non_tete_representation_theory, en, [mot('representation theory')], g2).
g1(b_fr_non_tete_peinture_de_paysage, fr, [mot('peinture de paysage')], g2).
g1(b_fr_non_tete_maison_de_vue, fr, [mot('maison de vue'), mot(zog)], g2).
g1(b_en_langue_la_tete_est_la_derniere, en, [mot('vue panoramique')], g2).
g1(b_fr_langue_la_tete_est_la_premiere, fr, [mot('symbolic representation')], g2).
g1(b_tete_de_genre_mode_seulement_en, en, [mot('self represent')], g2).
g1(b_tete_de_genre_mode_seulement_fr, fr, [mot('figurer en buste')], g2).
% limite : un mot qui contient un genre sans en être un
g1(b_mot_qui_contient_un_genre, en, [mot(landscaper), mot(viewpoint), mot(portraitist)], g2).

% g2(Cas, Langue, Unites)
g2(mots_hors_genre, en, [mot(dove), mot(flame)]).
g2(seul_un_nom, en, [nom(['GOD'])]).                                     % aujourd'hui : invalide, ce que G2 refuse
g2(nom_et_compose_non_tete, en, [nom(['RESURRECTION']), mot('promised land')]).
g2(francais, fr, [mot(forme), mot(humain)]).
g2(un_mot_de_sujet_seul, en, [mot(musician)]).

:- begin_tests(genre_g1, [setup(definitions_en_place), cleanup(definitions_retirees)]).

test(unite, [forall(g1(Cas, L, Us, Att))]) :-
    groupes_de(Us, Gs), compiler_synth(L, Gs, C), notation_synth(N),
    (   Att == g2 -> juger_g2(Cas, C) ; juger_suffisante(Cas, N, Att, C) ).

% les unités de plusieurs groupes et des alternatives à plusieurs unités sont lues de même
test(plusieurs_groupes_et_alternatives) :-
    Gs = [un_de([[nom(['PICTURA']), mot('symbolic representation')], [mot(symbolic), mot(allegory)]]), un_de([[mot(painting)], [genre(view)]])],
    compiler_synth(en, Gs, C), notation_synth(N),
    juger_suffisante(groupes, N, [genre('symbolic representation'), genre(view)], C).

test(aucun_mot_de_genre, [forall(g2(Cas, L, Us))]) :-
    groupes_de(Us, Gs), compiler_synth(L, Gs, C), juger_g2(Cas, C).

% négatif de G2 : un seul mot de genre (même un genre_mode) parmi des mots de sujet, et la ligne garde une requête
test(un_seul_mot_de_genre_suffit_a_garder_la_requete, [forall(member(U, [genre(represent), mot(landscape)]))]) :-
    groupes_de([mot(dove), mot(flame), U], Gs), compiler_synth(en, Gs, C), notation_synth(N),
    ( U = genre(W) -> true ; U = mot(W) ),
    juger_suffisante(un_seul, N, [genre(W)], C), C = c(_, _, Ne, partielle, _), assertion(Ne \== aucune).

:- end_tests(genre_g1).

% ================================================================================================================================
% G3 : la nécessaire est l'ancienne disjonction
% ================================================================================================================================

% g3(Cas, Langue, Unites)
g3(mot_de_sujet_garde_dans_la_necessaire, en, [genre(portrait), mot(horse)]).
g3(compose_et_ses_mots, en, [mot('symbolic representation'), mot(symbolic), mot(emblem)]).
g3(un_nom_reste_hors_de_la_necessaire, en, [nom(['X']), genre(view), mot(horse)]).
g3(francais, fr, [genre(paysage), mot(novembre), mot(symboliser)]).
% limite : que des mots de genre
g3(que_des_genres, en, [genre(landscape), genre(view)]).

:- begin_tests(genre_g3, [setup(definitions_en_place), cleanup(definitions_retirees)]).

test(la_necessaire_est_l_ancienne_disjonction, [forall(g3(Cas, L, Us))]) :-
    groupes_de(Us, Gs), compiler_synth(L, Gs, C), notation_synth(N), ancienne(Us, A), juger_necessaire(Cas, N, A, C).
% positif et négatif : la suffisante est restreinte, la nécessaire ne l'est pas
test(la_necessaire_n_est_pas_restreinte) :-
    groupes_de([genre(portrait), mot(horse)], Gs), compiler_synth(en, Gs, c(_, S, Ne, _, _)), notation_synth(N),
    assertion(S == requete(N, genre(portrait))),
    assertion(Ne == requete(N, ou([genre(horse), genre(portrait)]))).
test(sans_mot_de_genre_la_necessaire_est_aucune) :-
    groupes_de([mot(dove), mot(flame)], Gs), compiler_synth(en, Gs, c(_, S, Ne, St, _)),
    assertion(S-Ne-St == aucune-aucune-non_prise_en_charge).

:- end_tests(genre_g3).

% ================================================================================================================================
% G4 : la raison C3 garde son critère, sans (b) ; aucune ligne ne gagne compilee
% ================================================================================================================================

:- begin_tests(genre_g4, [setup(definitions_en_place), cleanup(definitions_retirees)]).

% positif : un composé (b) donne la requête, mais la ligne reste partielle avec la raison C3
test(compose_seul_reste_partielle, [forall(member(L-W, [en-'symbolic representation', fr-'vue panoramique']))]) :-
    groupes_de([mot(W)], Gs), compiler_synth(L, Gs, C), notation_synth(N),
    juger_suffisante(W, N, [genre(W)], C), C = c(_, _, _, St, Rs),
    assertion(St == partielle), assertion(memberchk(sujet_du_genre_non_representable, Rs)).
% négatif : un mot du sujet perdu rend partielle
test(mot_perdu_reste_partielle) :-
    groupes_de([genre(landscape), mot(horse)], Gs), compiler_synth(en, Gs, c(_, _, _, St, Rs)),
    assertion(St == partielle), assertion(memberchk(sujet_du_genre_non_representable, Rs)).
% limite : un genre pur est compilee, sans raison (témoin que le montage n'est pas partielle pour une autre cause)
test(genre_pur_compilee, [forall(member(U, [genre(landscape), mot(landscape)]))]) :-
    groupes_de([U], Gs), compiler_synth(en, Gs, c(_, S, _, St, Rs)), notation_synth(N),
    assertion(S == requete(N, genre(landscape))), assertion(St == compilee), assertion(Rs == []).

:- end_tests(genre_g4).

% ================================================================================================================================
% Propriété tirée au hasard : tout atome de la suffisante satisfait G1, et le retrait est pur
% ================================================================================================================================

graine_variable(G) :-
    (   getenv('OEDIPAMAAS_GRAINE', T), atom_number(T, G0), integer(G0) -> G = G0
    ;   get_time(Now), G is truncate(Now * 1000) mod 1000000000 ).
graines(Gs) :- graine_variable(G), Gs = [20261231, G].

% le vivier : unités de chaque catégorie (genre, mode, hors genre, composés à tête et à non-tête, noms)
vivier(en, [genre(portrait), genre(view), genre(represent), mot(landscape), mot(seascape), mot(depict), mot(portray),
            mot(dove), mot(painting), mot(allegory), mot(musician), mot(emblem),
            mot('symbolic representation'), mot('panoramic view'), mot('promised land'), mot('portrait painter'), mot('view point'),
            mot('self represent'), mot('vue panoramique'), mot('self-portrait'), mot('portrait-bust'), nom(['PICTURA']), nom(['PORTRAIT'])]).
vivier(fr, [genre(portrait), genre(paysage), genre(figurer), mot(vue), mot('représentation'), mot(marine),
            mot(colombe), mot(peinture), mot(forme), mot(humain), mot(brique),
            mot('vue panoramique'), mot('représentation symbolique'), mot('croissant de lune'), mot('peinture de paysage'),
            mot('figurer en buste'), mot('symbolic representation'), mot('nature morte'), mot('self-portrait'), mot('nature morte fleurie'),
            mot('paysage sous-marin'), nom(['NERON']), nom(['VUE'])]).

tirer_groupes(L, Gs) :-
    vivier(L, V), random_between(1, 3, NG), length(Gs, NG), maplist(tirer_groupe(V), Gs).
tirer_groupe(V, un_de(Alts)) :- random_between(1, 3, NA), length(Alts, NA), maplist(tirer_alternative(V), Alts).
tirer_alternative(V, A) :- random_between(1, 3, NU), length(A, NU), maplist(tirer_unite(V), A).
tirer_unite(V, U) :- random_member(U, V).

verifier_tirage(K, L, Gs) :-
    compiler_synth(L, Gs, C), notation_synth(N), unites_de(Gs, Us), attendus(L, Us, Requis, _), ancienne(Us, Anc),
    (   Requis == []
    ->  juger_g2(tirage(K, L, Gs), C)
    ;   juger_suffisante(tirage(K, L, Gs), N, Requis, C),
        C = c(_, requete(_, F), _, _, _), atomes_de_formule(F, As),
        forall(member(genre(W), As), once(( member(U, Us), oracle_g1(L, U, genre(W), oui) ))),         % G1
        subset(As, Anc),                                                                               % retrait pur
        juger_necessaire(tirage(K, L, Gs), N, Anc, C) ).

:- begin_tests(genre_propriete, [setup(definitions_en_place), cleanup(definitions_retirees)]).

test(g1_retrait_pur, [forall((graines(Gs), member(G, Gs)))]) :-
    format(user_error, "genre_oeuvre : graine ~w (OEDIPAMAAS_GRAINE)~n", [G]), set_random(seed(G)),
    findall(K-L-Grs,
            ( between(1, 200, K), random_member(L, [en, fr]), tirer_groupes(L, Grs) ), Tirages),
    premier_echec(Tirages, G).

% le premier tirage en échec arrête le test, avec de quoi le rejouer (graine, rang, langue, définition)
premier_echec([], _).
premier_echec([K-L-Grs|Ts], G) :-
    (   verifier_tirage(K, L, Grs) -> premier_echec(Ts, G)
    ;   format(user_error, "~n  genre_oeuvre : échec au tirage ~w (graine ~w, ~w) : ~q~n", [K, G, L, Grs]), fail ).

:- end_tests(genre_propriete).

% ================================================================================================================================
% 2. G5 : avec l'option de la coordination des classes, sur des analyses écrites à la main
% ================================================================================================================================

:- meta_predicate avec_option(0).
avec_option(But) :-
    current_prolog_flag(oedipamaas_coordination_classes, F0),
    findall(P-V, renforcement:regle_de_renforcement(coordination_de_classe, P, V), Entrees),
    setup_call_cleanup(
        ( coordination_classes:activer_coordination_classes, abolish_all_tables ),
        once(But),
        ( set_prolog_flag(oedipamaas_coordination_classes, F0),
          retractall(renforcement:regle_de_renforcement(coordination_de_classe, _, _)),
          forall(member(P1-V1, Entrees), assertz(renforcement:regle_de_renforcement(coordination_de_classe, P1, V1))),
          abolish_all_tables )).

% g5(Cas, Langue, Coordinations, Attendu) : Coordinations = une liste de coordinations (une : conjonction ; deux : juxtaposition A16),
% chacune de deux ou trois termes (un terme : un mot, ou M-T, un modificateur et sa tête), ou hors(Termes, H) : une coordination et un
% segment juxtaposé. Attendu : f(Formule) (propositionnellement) | g2 | un_de(Attendus) (la spécification ne tranche pas)
g5(conj_tous_genres, en, [[landscape, portrait]], f(et([genre(landscape), genre(portrait)]))).
g5(conj_tous_genres_fr, fr, [[paysage, portrait]], f(et([genre(paysage), genre(portrait)]))).
g5(conj_trois_genres, en, [[landscape, seascape, portrait]], f(et([genre(landscape), genre(portrait), genre(seascape)]))).
g5(conj_terme_sans_genre, en, [[landscape, horse]], g2).
g5(conj_terme_sans_genre_fr, fr, [[paysage, cheval]], g2).
g5(conj_trois_un_sans_genre, en, [[landscape, portrait, horse]], g2).                  % jamais et(landscape, portrait)
g5(juxtaposition_tout_dit, en, [[landscape, portrait], [seascape, panorama]],
   f(ou([et([genre(landscape), genre(portrait)]), et([genre(panorama), genre(seascape)])]))).
g5(juxtaposition_une_disparait, en, [[landscape, portrait], [seascape, horse]], f(et([genre(landscape), genre(portrait)]))).
g5(juxtaposition_la_premiere_disparait, en, [[landscape, horse], [seascape, panorama]], f(et([genre(panorama), genre(seascape)]))).
g5(juxtaposition_rien_ne_reste, en, [[landscape, horse], [portrait, eagle]], g2).
% v0.2 : un seul mot hors genre rend l'alternative indicible (la lettre de la v0.1 donnait et(landscape, portrait))
g5(conj_alternative_mixte, en, [[landscape, violin-portrait]], g2).
g5(juxtaposition_alternative_mixte, en, [[landscape, violin-portrait], [seascape, panorama]], f(et([genre(panorama), genre(seascape)]))).
% v0.2 : la règle vaut avec un segment juxtaposé
g5(hors_tout_dit, en, hors([landscape, portrait], seascape), f(ou([et([genre(landscape), genre(portrait)]), genre(seascape)]))).
g5(hors_segment_indicible, en, hors([landscape, portrait], violin-panorama), f(et([genre(landscape), genre(portrait)]))).
g5(hors_rien_de_dicible, en, hors([landscape, horse], eagle), g2).
g5(hors_terme_mixte_et_segment_mixte, en, hors([landscape, violin-portrait], eagle-panorama), g2).
g5(hors_terme_indicible_segment_dicible, en, hors([landscape, horse], seascape), un_de([g2, f(genre(seascape))])).

% « X and Y » et « X, Y and Z » : la tête et ses conj ; « A and B, C and D » : deux coordinations sous la même tête ; « X and Y, H »
jetons_g5(L, hors([X, Y], H), Js) :- !,
    terme(X, 1, 0, root, Jx, Fx), Dy is Fx + 2, terme(Y, Dy, 1, conj, Jy, Fy),                       % « and » entre X et Y
    Dh is Fy + 2, terme(H, Dh, 0, root, Jh, _), et_de(L, Et),                                        % H sous la racine de phrase : ni « conj » ni sous un terme (11B32)
    tete_de_terme(Y, Dy, Ty), tete_de_terme(H, Dh, Th),
    append([Jx, [w(Et, 'CCONJ', Ty, cc)], Jy, [w(',', 'PUNCT', Th, punct)], Jh], Js).
jetons_g5(L, [Termes], Js) :- !, liste_g5(L, Termes, Js).
jetons_g5(L, [[A, B], [C, D]], [w(A, 'NOUN', 0, root), w(Et, 'CCONJ', 3, cc), w(B, 'NOUN', 1, conj), w(',', 'PUNCT', 5, punct),
                                w(C, 'NOUN', 1, conj), w(Et, 'CCONJ', 7, cc), w(D, 'NOUN', 5, conj)]) :- atom(B), !, et_de(L, Et).
% le second terme a un modificateur : les rangs suivants sont décalés d'un
jetons_g5(L, [[A, M-B], [C, D]], [w(A, 'NOUN', 0, root), w(Et, 'CCONJ', 4, cc), w(M, 'NOUN', 4, compound), w(B, 'NOUN', 1, conj),
                                  w(',', 'PUNCT', 6, punct), w(C, 'NOUN', 1, conj), w(Et, 'CCONJ', 8, cc), w(D, 'NOUN', 6, conj)]) :- et_de(L, Et).
liste_g5(L, [X, M-Y], [w(X, 'NOUN', 0, root), w(Et, 'CCONJ', 4, cc), w(M, 'NOUN', 4, compound), w(Y, 'NOUN', 1, conj)]) :- !, et_de(L, Et).
liste_g5(L, [X, Y], [w(X, 'NOUN', 0, root), w(Et, 'CCONJ', 3, cc), w(Y, 'NOUN', 1, conj)]) :- et_de(L, Et).
liste_g5(L, [X, Y, Z], [w(X, 'NOUN', 0, root), w(',', 'PUNCT', 3, punct), w(Y, 'NOUN', 1, conj), w(Et, 'CCONJ', 5, cc),
                        w(Z, 'NOUN', 1, conj)]) :- et_de(L, Et).
% terme(+Terme, +Rang, +Gouverneur, +Relation, -Mots, -DernierRang)
terme(M-T, I, H, R, [w(M, 'NOUN', I1, compound), w(T, 'NOUN', H, R)], I1) :- !, I1 is I + 1.
terme(T, I, H, R, [w(T, 'NOUN', H, R)], I).
tete_de_terme(_-_, I, I1) :- !, I1 is I + 1.
tete_de_terme(_, I, I).
et_de(en, and).
et_de(fr, et).

compiler_g5(L, Coordinations, C, Us, Classe) :-
    notation_synth(N), jetons_g5(L, Coordinations, Js), analyse(Js, Net, Ph), Ph = [phrase(Ms)],
    ( L == en -> L2 = fr ; L2 = en ), jetons_g5(L2, Coordinations, Js2), analyse(Js2, Net2, Ph2),
    setup_call_cleanup(
        ( assertz(g3112_partie(N, L, Net, Ph)), assertz(g3112_partie(N, L2, Net2, Ph2)), abolish_all_tables ),
        ( definitions:definition(N, L, def(genre, E, _, _, _)), unites_de(E, Us),
          b_setval(definitions_langue, L), definitions:analyser_coordination(L, Ms, Ms, Conj, _), classe_de(Conj, Classe),
          compiler_ligne(N, L, C) ),
        ( retractall(g3112_partie(_, _, _, _)), abolish_all_tables )).
classe_de(conjonction(T, H), conjonction(K, H)) :- length(T, K).
classe_de(juxtaposition(G, H), juxtaposition(K, H)) :- length(G, K).
classe_de(aucune, aucune).

% le montage est témoin : la coordination est lue comme écrite (conjonction à k termes, avec ou sans segment juxtaposé, ou deux
% coordinations juxtaposées)
temoin_montage(hors(Ts, _), conjonction(K, [_])) :- !, length(Ts, K).
temoin_montage([Ts], conjonction(K, [])) :- !, length(Ts, K).
temoin_montage(Cs, juxtaposition(K, [])) :- length(Cs, K).

% attendu_tenu(+Notation, +Attendu, +Compilation, +Unites)
attendu_tenu(N, Att, C, Us) :-
    (   Att == g2 -> C = c(genre, aucune, aucune, non_prise_en_charge, [genre_sans_mot_de_genre])
    ;   Att = f(F), C = c(genre, requete(N, Fs), Ne, St, Rs), equivalentes(Fs, F),
        St \== non_prise_en_charge, St \== invalide, raisons_d_erreur(Rs, []),
        ancienne(Us, Anc), ou_ou_un_t(Anc, Fanc), Ne == requete(N, Fanc),                              % G3
        implique(Fs, Fanc) ).                                                                          % C-1 avec l'option

:- begin_tests(genre_g5, [setup(montage_en_place), cleanup(montage_retire)]).

test(avec_l_option, [forall(g5(Cas, L, Cs, Att))]) :-
    temoin_montage(Cs, Temoin),
    avec_option(compiler_g5(L, Cs, C, Us, Classe)),
    assertion(Classe = Temoin),
    notation_synth(N),
    ( Att = un_de(Atts) -> true ; Atts = [Att] ),
    (   member(A, Atts), attendu_tenu(N, A, C, Us) -> true
    ;   format(user_error, "~n  ~w : attendu ~q, obtenu ~q~n", [Cas, Att, C]), fail ).

% sans l'option, rien n'est exigé : l'union restreinte, jamais G2 pour un terme sans mot de genre
test(sans_l_option_le_terme_sans_genre_ne_donne_pas_g2, [nondet, forall(g5(Cas, L, Cs, _))]) :-
    compiler_g5(L, Cs, C, Us, _), attendus(L, Us, Requis, _), notation_synth(N),
    ( Requis == [] -> juger_g2(Cas, C) ; juger_suffisante(Cas, N, Requis, C) ).

:- end_tests(genre_g5).

% ================================================================================================================================
% 3. La base réelle
% ================================================================================================================================

base_disponible :- g3112_base(_).

% ex(Notation, Langue, Attendu, Statut, Origine) : Attendu = [Atomes] | g2
ex('48C510', en, [genre('symbolic representation')], partielle, spec).
ex('71O921', en, [genre(represent)], partielle, spec).
ex('23L42', en, [genre(landscape)], partielle, spec).
ex('11E3', fr, g2, non_prise_en_charge, spec).
ex('73E14', en, [genre('symbolic representation')], partielle, spec).
ex('25H', en, [genre(landscape)], compilee, spec).
ex('25H', fr, [genre(paysage)], compilee, spec).
ex('48C510', fr, [genre('représentation')], partielle, derive).
ex('71O921', fr, [genre(figurer)], partielle, derive).
ex('23L42', fr, [genre(paysage)], partielle, derive).
ex('11E1', en, [genre(represent)], partielle, derive).                        % genre(dove) : le défaut cité par la spec
ex('11E1', fr, [genre('représenter')], partielle, derive).
ex('11E3', en, [genre(represent)], partielle, derive).
ex('73E14', fr, [genre('représentation')], partielle, derive).
ex('71E461', en, [genre(view)], partielle, derive).                          % « promised land »
ex('24B11', fr, g2, non_prise_en_charge, derive).                             % « croissant de lune »
ex('48C14111', fr, [genre('représentation'), genre('vue panoramique')], partielle, derive).
ex('48C14251', fr, [genre('vue panoramique')], partielle, derive).
ex('25K1', fr, [genre('paysage en régions tropicales')], partielle, derive).

unites_reelles(N, L, Us) :-
    once(definitions:definition(N, L, def(_, E, _, _, _))), unites_de(E, Us).

compiler_reel(N, L, C) :-
    abolish_all_tables, compiler_ligne(N, L, C).

charger_base_et_registre :-
    charger_base_une_fois, g3112_base(B), fidelite:charger_registre_de_la_base(B).

:- begin_tests(genre_base_exemples, [condition(base_disponible), setup(charger_base_et_registre)]).

test(exemple, [forall(ex(N, L, Att, St, Origine))]) :-
    compiler_reel(N, L, C),
    (   Att == g2
    ->  juger_g2(N-L-Origine, C)
    ;   juger_suffisante(N-L-Origine, N, Att, C), C = c(_, _, _, Obtenu, _), assertion(Obtenu == St) ).
% G3 sur les exemples : la nécessaire est la disjonction de toutes les unités (aucun marqueur facultatif dans ces libellés)
test(necessaire_des_exemples, [nondet, forall(member(N-L, ['48C510'-en, '48C510'-fr, '71O921'-en, '23L42'-en, '73E14'-en, '11E1'-en, '71E461'-en]))]) :-
    compiler_reel(N, L, C), unites_reelles(N, L, Us), ancienne(Us, A), juger_necessaire(N-L, N, A, C).
% SPEC_GENRE v0.2 : « landscapes » (25H) a désormais la même requête que sa sœur 25K, dont le sujet est perdu ; C8 (collision_de_soeurs)
% la rend partielle. L'attendu de la v0.1 (compilee) était faux ; le retrait est accepté parce qu'il ne fait que retirer.
% compiler_avec_voisins/3 applique C8 ; compiler/3 (les exemples ci-dessus) ne l'applique pas.
test(les_voisins_rendent_25h_partielle, [forall(member(L-W, [en-landscape, fr-paysage]))]) :-
    abolish_all_tables,
    once(requetes_iconclass:compiler_avec_voisins('25H', L, compilation(_, _, genre, S, Ne, St, Rs, _))),
    assertion(S == requete('25H', genre(W))), assertion(Ne == requete('25H', genre(W))),
    assertion(St == partielle), assertion(memberchk(collision_de_soeurs('25K'), Rs)).
% le C3 reste sur 73E14 (G4) et absent de 25H
test(c3_inchangee) :-
    compiler_reel('73E14', en, c(_, _, _, _, Rs)), assertion(memberchk(sujet_du_genre_non_representable, Rs)),
    compiler_reel('25H', en, c(_, _, _, St, Rs2)), assertion(St-Rs2 == compilee-[]).

:- end_tests(genre_base_exemples).

% --- Toutes les lignes de genre de la base -------------------------------------------------------------------------------------

lignes_genre(Ls) :-
    findall(N-L, ( libelles_lus:partie(N, L, 1, _, _, _, _), definitions:type_libelle(N, genre) ), L0), sort(L0, Ls).

% les lignes que la compilation n'entreprend pas pour une autre cause (avant la branche genre, ou C7)
autre_cause(Rs) :-
    member(R, Rs), ( memberchk(R, [gabarit_a_remplir, lettres_doublees, cle, reference_textuelle]) ; R = type(_) ), !.

compiler_tout_genre(Cs) :-
    (   g3112_memo(sans_option, Cs) -> true
    ;   lignes_genre(Ls), abolish_all_tables,
        findall(N-L-C, ( member(N-L, Ls), ( compiler_ligne(N, L, C) -> true ; C = echec ) ), Cs),
        assertz(g3112_memo(sans_option, Cs)) ).

violation_sans_option(N-L-c(T, S, Ne, St, Rs), V) :-
    (   St == invalide -> V = invalide(Rs)
    ;   raisons_d_erreur(Rs, Es), Es \== [] -> V = erreur(Es)
    ;   T \== genre -> fail
    ;   autre_cause(Rs) -> fail
    ;   unites_reelles(N, L, Us), attendus(L, Us, Requis, Permis), ancienne(Us, Anc),
        violation_genre(S, Ne, St, Rs, Requis, Permis, Anc, V) ).

violation_genre(S, Ne, St, Rs, Requis, Permis, _, V) :-
    Permis == [], !,
    \+ ( S == aucune, Ne == aucune, St == non_prise_en_charge, Rs == [genre_sans_mot_de_genre] ),
    V = g2_attendu(Requis, S, St, Rs).
violation_genre(S, _, St, Rs, Requis, _, _, _) :-
    Requis == [], S == aucune, St == non_prise_en_charge, Rs == [genre_sans_mot_de_genre], !, fail.
violation_genre(requete(_, F), Ne, _, _, Requis, Permis, Anc, V) :- !,
    (   \+ disjonction_d_atomes(F, _) -> V = pas_une_disjonction(F)
    ;   atomes_de_formule(F, As), subtract(Requis, As, Manque), subtract(As, Permis, Trop), ( Manque \== [] ; Trop \== [] )
    ->  V = atomes(manque(Manque), en_trop(Trop))
    ;   Ne = requete(_, Fn), atomes_de_formule(Fn, An), \+ subset(An, Anc) -> V = necessaire_hors_de_l_ancienne(An)
    ).
violation_genre(S, _, St, _, Requis, _, _, suffisante_perdue(Requis, S, St)).

:- begin_tests(genre_base_toutes, [condition(base_disponible), setup(charger_base_une_fois)]).

test(montage_non_vide) :-
    lignes_genre(Ls), length(Ls, K), format(user_error, "genre_oeuvre : ~d lignes de genre~n", [K]), assertion(K >= 500).
test(toute_suffisante_satisfait_g1_et_g2) :-
    compiler_tout_genre(Cs),
    findall(N-L-V, ( member(N-L-C, Cs), ( C == echec -> V = compiler_echoue ; violation_sans_option(N-L-C, V) ) ), Vs),
    length(Vs, K), ( Vs == [] -> true ; format(user_error, "genre_oeuvre : ~d violations ; premières :~n", [K]),
                     forall(limit(10, member(X, Vs)), format(user_error, "  ~q~n", [X])) ),
    assertion(K == 0).
% C-3 et G4 : au niveau de compiler/3 (sans C8), seule 25H est compilee parmi les genres ; aucune ligne n'en gagne. Avec les voisins,
% 25H devient partielle (v0.2, test les_voisins_rendent_25h_partielle)
test(seule_25h_est_compilee) :-
    compiler_tout_genre(Cs),
    findall(N-L, member(N-L-c(genre, _, _, compilee, _), Cs), Comp0), sort(Comp0, Comp),
    assertion(Comp == ['25H'-en, '25H'-fr]).

:- end_tests(genre_base_toutes).

% --- G5 sur la base réelle -----------------------------------------------------------------------------------------------------

% g5_reel(Notation, Langue, Attendu) : v0.2, chaque terme a un mot hors genre (« hand », « croix », « doctrine »…) : aucune alternative
% n'est dicible, G2 ; de même 11B32 (conjonction avec un segment juxtaposé, lui aussi indicible)
g5_reel(N, L, g2) :- member(N, ['11B22', '11B23', '73C74', '73C75', '11B32']), member(L, [en, fr]).
g5_reel('25K1', en, g2).                                                      % « landscapes in tropical and sub-tropical regions »
g5_reel('73C8414', fr, g2).

% dicible(+L, +Alternative, -Atomes, -Verdict) : oui si tous les mots de l'alternative sont de genre (au moins un)
dicible(L, Alt, As, V) :-
    findall(A-W, ( member(U, Alt), U \= nom(_), oracle_g1(L, U, A, W) ), AWs), pairs_keys_values(AWs, As0, Ws), sort(As0, As),
    (   memberchk(non, Ws) -> V = non
    ;   memberchk(indetermine, Ws) -> V = indetermine
    ;   Ws == [] -> V = non
    ;   memberchk(nom(_), Alt) -> V = indetermine
    ;   V = oui ).

% la formule d'un groupe d'alternatives : les dicibles ; échoue s'il n'y en a aucune
formule_dicible(L, Alts, F) :-
    findall(E, ( member(A, Alts), dicible(L, A, As, oui), ( As = [E] -> true ; E = et(As) ) ), Es),
    Es \== [], ou_ou_un_t(Es, F).

% la formule attendue d'une conjonction : un groupe par terme (definitions:groupes_de_la_partie_propre/5)
attendu_conjonction(L, Groupes, Att) :-
    (   maplist({L}/[un_de(As), F]>>formule_dicible(L, As, F), Groupes, Fs) -> Att = f(et(Fs)) ; Att = g2 ).

% juxtaposition (A16) : les conjonctions dont chaque terme est dicible, et les segments juxtaposés dicibles
attendu_juxtaposition(L, Coordinations, Juxtaposees, Att) :-
    findall(et(Fs), ( member(Termes, Coordinations), maplist(formule_dicible(L), Termes, Fs) ), Cs),
    ( formule_dicible(L, Juxtaposees, J) -> Js = [J] ; Js = [] ),
    append(Cs, Js, Toutes),
    ( Toutes == [] -> Att = g2 ; Att = f(ou(Toutes)) ).

une_alternative_indeterminee(L, Groupes) :- member(un_de(As), Groupes), member(A, As), dicible(L, A, _, indetermine), !.

indetermine_quelque_part(L, Us) :- member(U, Us), oracle_g1(L, U, _, indetermine), !.

% attendu_g5(+N, +L, -Att) : conj(Attendu) pour une coordination qui change l'union ; hors(Motif) sinon
attendu_g5(N, L, Att) :-
    (   definitions:genre_hors_domaine(N, L) -> Att = hors(hors_domaine)
    ;   unites_reelles(N, L, Us), indetermine_quelque_part(L, Us) -> Att = hors(indetermine)
    ;   definitions:groupes_de_la_partie_propre(N, L, genre, Union, Coord), Union == Coord -> Att = hors(union)
    ;   definitions:groupes_de_la_partie_propre(N, L, genre, _, Coord2), une_alternative_indeterminee(L, Coord2) -> Att = hors(indetermine)
    ;   definitions:groupes_de_la_partie_propre(N, L, genre, _, Coord3),
        libelles_lus:partie(N, L, 1, _, _, _, [phrase(Ms)]), b_setval(definitions_langue, L),
        definitions:analyser_coordination(L, Ms, Ms, Conj, _),
        (   Conj = conjonction(_, _) -> attendu_conjonction(L, Coord3, A), Att = conj(A)
        ;   Conj = juxtaposition(_, _)
        ->  definitions:termes_de_la_partie_propre(N, L, genre, Cs, Js), attendu_juxtaposition(L, Cs, Js, A), Att = conj(A)
        ;   Att = hors(Conj) ) ).

violation_avec_option(N-L-c(T, S, Ne, St, Rs), Att, V) :-
    (   St == invalide -> V = invalide(Rs)
    ;   raisons_d_erreur(Rs, Es), Es \== [] -> V = erreur(Es)
    ;   T \== genre -> fail
    ;   autre_cause(Rs) -> fail
    ;   unites_reelles(N, L, Us), attendus(L, Us, _, Permis), ancienne(Us, Anc),
        violation_option(S, Ne, St, Rs, Att, Permis, Anc, V) ).
violation_option(S, _, _, _, _, Permis, _, atomes_en_trop(Trop)) :-
    S = requete(_, F), atomes_de_formule(F, As), subtract(As, Permis, Trop), Trop \== [], !.
violation_option(requete(_, F), _, _, _, _, _, Anc, n_implique_pas_l_ancienne(F)) :- Anc \== [], ou_ou_un_t(Anc, Fa), \+ implique(F, Fa), !.
violation_option(S, Ne, St, Rs, conj(g2), _, _, g2_attendu(S, St, Rs)) :- !,
    \+ ( S == aucune, Ne == aucune, St == non_prise_en_charge, Rs == [genre_sans_mot_de_genre] ).
violation_option(S, _, St, _, conj(f(Att)), _, _, conjonction_attendue(Att, S, St)) :-
    \+ ( S = requete(_, F), equivalentes(F, Att) ).

:- begin_tests(genre_g5_base, [condition(base_disponible), setup(charger_base_une_fois)]).

test(lignes_reelles, [forall(g5_reel(N, L, Att))]) :-
    avec_option(compiler_reel(N, L, C)),
    (   Att == g2 -> juger_g2(N-L, C)
    ;   Att = f(F), C = c(_, S, _, St, Rs),
        (   S = requete(N, Fs), St == partielle, equivalentes(Fs, F) -> true
        ;   format(user_error, "~n  ~w ~w : attendu ~q, obtenu ~q~n", [N, L, F, c(S, St, Rs)]), fail ) ).
% sans l'option les mêmes lignes restent en union restreinte (jamais G2 par un terme)
test(sans_l_option_11b22_fr_garde_representation) :-
    compiler_reel('11B22', fr, C), juger_suffisante('11B22'-fr, '11B22', [genre('représentation')], C).
test(toutes_les_lignes_avec_l_option) :-
    lignes_genre(Ls),
    avec_option(findall(N-L-C-Att,
                        ( member(N-L, Ls), ( compiler_ligne(N, L, C) -> true ; C = echec ),
                          ( C = c(genre, _, _, _, Rs), \+ autre_cause(Rs) -> attendu_g5(N, L, Att) ; Att = hors(autre) ) ),
                        Cs)),
    findall(N-L-V, ( member(N-L-C-Att, Cs), ( C == echec -> V = compiler_echoue ; violation_avec_option(N-L-C, Att, V) ) ), Vs),
    findall(x, member(_-_-_-conj(_), Cs), Cj), length(Cj, NC),
    findall(N-L, member(N-L-_-hors(indetermine), Cs), Ind), length(Ind, NI),
    format(user_error, "genre_oeuvre G5 : ~d coordinations jugées ; ~d lignes non jugées (indéterminées) ~q~n", [NC, NI, Ind]),
    length(Vs, K), ( Vs == [] -> true ; forall(limit(10, member(X, Vs)), format(user_error, "  ~q~n", [X])) ),
    assertion(NC >= 4), assertion(K == 0).

:- end_tests(genre_g5_base).

% ================================================================================================================================
% 4. Index entiers avant / après : C-1 à C-3 sur toutes les lignes
% ================================================================================================================================

index_env(Avant, Apres) :-
    getenv('OEDIPAMAAS_GENRE_INDEX_AVANT', Avant), Avant \== '',
    getenv('OEDIPAMAAS_GENRE_INDEX_APRES', Apres), Apres \== ''.
index_disponibles :- index_env(_, _).
avec_option_index :- getenv('OEDIPAMAAS_GENRE_OPTION', '1').

lire_index(Fichier, Paires) :-
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), lire_termes(S, P0), close(S)),
    keysort(P0, Paires).
lire_termes(S, Ps) :-
    read_term(S, T, []),
    (   T == end_of_file -> Ps = []
    ;   T = requete_compilee(N, L, Ty, Su, Ne, St, Rs, _) -> Ps = [(N-L)-l(Ty, Su, Ne, St, Rs)|Ps1], lire_termes(S, Ps1)
    ;   lire_termes(S, Ps) ).

% les lignes appariées : Cle-Avant-Apres
index_apparies(Triples) :-
    (   g3112_memo(index, Triples) -> true
    ;   index_env(FA, FB), lire_index(FA, A), lire_index(FB, B),
        pairs_keys(A, KA), pairs_keys(B, KB),
        ( KA == KB -> true ; subtract(KA, KB, D1), subtract(KB, KA, D2), throw(error(index_a_cles_differentes(D1, D2), index_apparies/1)) ),
        pairs_values(A, VA), pairs_values(B, VB),
        maplist([K, X, Y, K-X-Y]>>true, KA, VA, VB, Triples),
        assertz(g3112_memo(index, Triples)) ).

violations(Pred, Vs) :-
    index_apparies(Ts), findall(K-V, ( member(K-A-B, Ts), call(Pred, K, A, B, V) ), Vs).
aucune_violation(Pred) :-
    violations(Pred, Vs), length(Vs, K),
    ( K =:= 0 -> true ; format(user_error, "genre_index ~w : ~d violations ; premières :~n", [Pred, K]),
                        forall(limit(10, member(X, Vs)), format(user_error, "  ~q~n", [X])) ),
    assertion(K == 0).

% C-1
c1(_, l(T, S0, _, _, _), l(_, S, _, _, _), suffisante_d_une_autre_famille(T)) :- T \== genre, S \=@= S0.
c1(_, l(genre, S0, _, _, _), l(_, S, _, _, _), V) :- S \=@= S0, S \== aucune, c1_genre(S0, S, V).
c1_genre(aucune, S, suffisante_nouvelle(S)) :- !.
c1_genre(requete(_, F0), requete(_, F), V) :-
    (   \+ implique(F, F0) -> V = n_implique_pas(F, F0)
    ;   \+ avec_option_index, atomes_de_formule(F, As), atomes_de_formule(F0, As0), \+ subset(As, As0) -> V = atomes_nouveaux(As, As0)
    ;   \+ avec_option_index, \+ disjonction_d_atomes(F, _) -> V = pas_une_disjonction(F)
    ).
% C-2 (les atomes indéterminés par la spécification sont comptés à part)
c2(_-L, _, l(_, requete(_, F), _, _, _), atome_hors_g1(W)) :-
    atomes_de_formule(F, As), member(genre(W), As), oracle_g1(L, mot(W), _, non).
% C-3
c3(_, l(_, _, N0, _, _), l(_, S, N, St, Rs), necessaire_changee(N0, N, St, Rs)) :-
    N \=@= N0, \+ ( N == aucune, S == aucune, St == non_prise_en_charge, Rs == [genre_sans_mot_de_genre] ).
c3_compilee(_, l(_, _, _, St0, _), l(_, _, _, compilee, _), compilee_gagnee(St0)) :- St0 \== compilee.
% G1 et G2 sans l'option : les atomes nouveaux sont exactement ceux des anciens que G1 retient
g1_exact(_-L, l(genre, requete(_, F0), _, _, _), l(_, S, _, St, Rs), V) :-
    \+ avec_option_index, atomes_de_formule(F0, As0), findall(mot(W), member(genre(W), As0), Us),
    \+ indetermine_quelque_part(L, Us), attendus(L, Us, Requis, _),
    (   Requis == []
    ->  \+ ( S == aucune, St == non_prise_en_charge, Rs == [genre_sans_mot_de_genre] ), V = g2_attendu(As0, S, St, Rs)
    ;   \+ ( S = requete(_, F), atomes_de_formule(F, Requis) ), V = suffisante_attendue(Requis, S)
    ).
% G4 : la raison C3 n'est ni ajoutée ni retirée aux lignes de genre qui gardent une suffisante
c3_raison(_, l(genre, _, _, _, Rs0), l(_, S, _, _, Rs), c3_changee(Avant, Apres)) :-
    S \== aucune,
    ( memberchk(sujet_du_genre_non_representable, Rs0) -> Avant = oui ; Avant = non ),
    ( memberchk(sujet_du_genre_non_representable, Rs) -> Apres = oui ; Apres = non ),
    Avant \== Apres.
% G2 : la raison ne va qu'avec (genre, aucune, aucune, non_prise_en_charge), et elle est seule
g2_exact(_, _, l(T, S, N, St, Rs), g2_inexact(T, S, N, St, Rs)) :-
    memberchk(genre_sans_mot_de_genre, Rs),
    \+ ( T == genre, S == aucune, N == aucune, St == non_prise_en_charge, Rs == [genre_sans_mot_de_genre] ).
% G2 n'est ni invalide ni un échec
g2_pas_invalide(_, l(genre, _, _, St0, _), l(_, _, _, invalide, Rs), invalide_nouveau(St0, Rs)) :- St0 \== invalide.

:- begin_tests(genre_index, [condition(index_disponibles), cleanup(retractall(g3112_memo(index, _)))]).

test(montage_non_vide) :-
    index_apparies(Ts), length(Ts, K),
    aggregate_all(count, member(_-l(genre, requete(_, _), _, _, _)-_, Ts), KG),
    aggregate_all(count, ( member(_-A-B, Ts), A = l(_, S0, _, _, _), B = l(_, S, _, _, _), S \=@= S0 ), KC),
    aggregate_all(count, member(_-_-l(genre, aucune, aucune, non_prise_en_charge, [genre_sans_mot_de_genre]), Ts), KG2),
    format(user_error, "genre_index : ~d lignes, ~d genres à suffisante avant, ~d suffisantes changées, ~d en G2~n", [K, KG, KC, KG2]),
    assertion(KG >= 100).
test(c1_seules_les_lignes_genre_changent_et_ne_font_que_retirer) :- aucune_violation(c1).
test(c2_aucun_atome_genre_hors_g1) :-
    index_apparies(Ts),
    findall(K-W, ( member(K-_-l(_, requete(_, F), _, _, _), Ts), K = _-L, atomes_de_formule(F, As), member(genre(W), As),
                   oracle_g1(L, mot(W), _, indetermine) ), Is), length(Is, NI),
    format(user_error, "genre_index : ~d atomes indéterminés par la spécification (trait d'union, tête de deux mots)~n", [NI]),
    aucune_violation(c2).
test(c3_necessaire_identique_ou_g2) :- aucune_violation(c3).
test(c3_aucune_ligne_ne_gagne_compilee) :- aucune_violation(c3_compilee).
% SPEC_GENRE v0.2 : 25H a la requête de sa sœur 25K, dont le sujet est perdu : C8 (collision_de_soeurs) la rend partielle. L'attendu de
% la v0.1 (compilee, inchangée) était faux. La suffisante et la nécessaire, elles, ne changent pas.
test(c3_25h_requete_inchangee_partielle_par_collision) :-
    index_apparies(Ts),
    forall(member(L, [en, fr]),
           ( memberchk(('25H'-L)-A-B, Ts),
             A = l(genre, requete(N, G), Ne, compilee, _), B = l(Ty, S, Ne2, St, Rs),
             assertion(Ty-S-Ne2 =@= genre-requete(N, G)-Ne),
             assertion(St == partielle), assertion(memberchk(collision_de_soeurs('25K'), Rs)) )).
test(g2_raisons_exactes) :- aucune_violation(g2_exact).
test(g1_exact_sans_l_option) :- aucune_violation(g1_exact).
test(g4_raison_c3_inchangee) :- aucune_violation(c3_raison).
test(g2_pas_d_invalide_nouveau) :- aucune_violation(g2_pas_invalide).

:- end_tests(genre_index).
