:- encoding(utf8).
/*  Tests de classer_pilote.pl, le script de campagne voisin de ce fichier (diagnostic X7.1 de la sélection des sens), écrits d'après la spécification seule,
    par un autre agent que l'implémenteur :
      - docs/mesures/SEL_X7_1_DIAGNOSTIC.md, § 2 (les classements B2, B2-f, B3, le groupe de tête, les ex æquo), § 6, § 7 ;
      - docs/POLITIQUE_PREFERENCE.md, § 7.2 (la clé r(0, R) / r(1, 0)), § 7.3 (ce qu'est le rang, les exemples « tombe » et
        « angel »), § 7.5 (sens sans rang, égalités, index périmé), § 7.7 (le format de l'index).

    Les valeurs attendues viennent de ces documents et de la définition de l'ordre standard des termes (nombres avant les
    termes composés ; composés comparés par arité, puis nom, puis arguments), jamais des sorties de l'outil. L'outil n'est
    connu que par son interface (ligne de commande, colonnes d'entrée et de sortie).

    Base d'index jouet : BASE/rangs_sens.pl au format du § 7.7, signé par empreinte_code:ecrire_empreinte_produit/6 (comme
    dans test_preference_spec.pl) ; le contrôle d'empreinte de preference.pl s'applique tel quel, rien n'est contourné.

    Lancement (hors dépôt ; le dépôt à éprouver est donné par la variable obligatoire OEDIPAMAAS_DEPOT) :
        OEDIPAMAAS_DEPOT=DIR swipl -g run_tests -t halt test_classer_pilote.pl

    Groupes plunit :
      cp_classements   B2, B2-f, B3 sur des cas calculés à la main ; groupe de tête ; langue, catégorie, mot
      cp_determinisme  octet pour octet ; indépendance de l'ordre des lignes et du découpage en fichiers
      cp_generatif     propriété générale contre un classement indépendant ; graine fixée et graine variable
                       (OEDIPAMAAS_GRAINE_X71)
      cp_erreurs       nœud illisible, catégorie ou langue inconnue, index périmé ou absent (sans dérogation), sortie existante
      cp_base_reelle   DÉPEND DES DONNÉES : l'index de X7.1 (base_rangs_main) ; sauté, avec un message, si la base manque  */

:- use_module(library(plunit)).
:- use_module(library(process)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(random)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- dynamic cp_racine/1, cp_outil/1.
% sans dépôt, rien n'est éprouvé : arrêt en erreur (une exception de directive ne ferait qu'un avertissement)
:- (   getenv('OEDIPAMAAS_DEPOT', R0), R0 \== ''
   ->  absolute_file_name(R0, R, [file_type(directory), access(read)]),
       retractall(cp_racine(_)), assertz(cp_racine(R)),
       directory_file_path(R, 'oedipamaas/socle/empreinte_code.pl', E),
       use_module(E, [])
   ;   format(user_error, "ERREUR : la variable d'environnement OEDIPAMAAS_DEPOT (racine du dépôt) est obligatoire~n", []),
       halt(2)
   ).
:- prolog_load_context(directory, D), directory_file_path(D, 'classer_pilote.pl', Outil),
   retractall(cp_outil(_)), assertz(cp_outil(Outil)).

graine_fixe(20261223).
graines(Gs) :-
    graine_fixe(G0),
    (   getenv('OEDIPAMAAS_GRAINE_X71', A), atom_number(A, G), integer(G), G \== G0 -> Gs = [G0, G] ; Gs = [G0] ).

colonnes_attendues(['occurrence','sens','langue','cat','lemme','noeud_k','fondement','cle_b2','rang_b2','rang_b2f',
                    'rang_b3','tete_b2','tete_b2f','tete_b3','groupe_tete_b2','taille_groupe_tete_b2']).

% =====================================================================================================================
% La base jouet, les fichiers CLE, le lancement de l'outil, la lecture de sa sortie
% =====================================================================================================================

% les dossiers temporaires (dont la copie de la base réelle) sont supprimés à la fin du processus
:- dynamic cp_temp/1.
dossier_temp(D) :- tmp_file(cp_x71, D), make_directory(D), assertz(cp_temp(D)).
nettoyer :- forall(retract(cp_temp(D)), ( exists_directory(D) -> delete_directory_and_contents(D) ; true )).
:- at_halt(nettoyer).

% Faits : liste de rs(Langue, Cat, Mot, Noeud, Rang)
ecrire_index(Dir, Faits) :-
    directory_file_path(Dir, 'rangs_sens.pl', F),
    setup_call_cleanup(
        open(F, write, S, [encoding(utf8)]),
        ( format(S, ":- module(rangs_sens, [rang_sens/6, index_rangs/5]).~n:- encoding(utf8).~n", []),
          format(S, "index_rangs(definition(1), parametres([casse(exacte)]), ressources([]), convention_noeuds(wn30_pos_offset), couverture([])).~n", []),
          % un index vide ne définirait pas rang_sens/6 : un fait témoin, sur un mot qu'aucun test n'emploie
          format(S, "rang_sens(fr, n, temoin_cp, 1, 1, trad(t)).~n", []),
          forall(member(rs(L, C, W, N, R), Faits),
                 ( ( L == fr -> B = trad(t) ; B = lemme ),
                   format(S, "rang_sens(~q, ~q, ~q, ~q, ~q, ~q).~n", [L, C, W, N, R, B]) )) ),
        close(S)).

signer_index(Dir) :-
    empreinte_code:racine_du_depot(Racine), Rel = 'oedipamaas/socle/preference.pl',
    directory_file_path(Racine, Rel, F), empreinte_code:sha256_fichier(F, Sha),
    empreinte_code:ecrire_empreinte_produit(Dir, rangs_sens, Racine, [Rel-Sha], [], []).

base_jouet(Faits, Dir) :- dossier_temp(Dir), ecrire_index(Dir, Faits), signer_index(Dir).

% Lignes : liste de c(Occurrence, Sens, Langue, Cat, Lemme, TexteDuNoeud, Fondement)
ecrire_cle(F, Lignes) :-
    setup_call_cleanup(
        open(F, write, S, [encoding(utf8), newline(posix)]),
        ( format(S, "occurrence\tsens\tlangue\tcat\tlemme\tnoeud_k\tfondement~n", []),
          forall(member(c(O, Se, L, C, W, N, Fo), Lignes),
                 format(S, "~w\t~w\t~w\t~w\t~w\t~w\t~w~n", [O, Se, L, C, W, N, Fo])) ),
        close(S)).

texte_noeud(N, T) :- with_output_to(string(T), write_canonical(N)).

% la ligne d'entrée d'un sens dont le nœud est un terme
ligne(O, Se, L, C, W, Noeud, Fo, c(O, Se, L, C, W, T, Fo)) :- texte_noeud(Noeud, T).

lancer(Base, Sortie, Cles, Env, Statut, Erreurs) :-
    cp_racine(R), cp_outil(Outil), format(atom(AD), "--depot=~w", [R]),
    format(atom(AB), "--base=~w", [Base]), format(atom(AS), "--sortie=~w", [Sortie]),
    append([Outil, AD, AB, AS], Cles, Args),
    process_create(path(swipl), Args,
                   [stdout(pipe(O)), stderr(pipe(E)), process(Pid), environment(Env)]),
    set_stream(O, encoding(utf8)), set_stream(E, encoding(utf8)),
    read_string(O, _, _), read_string(E, _, Erreurs),
    close(O), close(E),
    process_wait(Pid, Statut).

% succès exigé ; sinon l'erreur de l'outil est affichée
classer(Base, Lignes, Sortie) :-
    dossier_temp(D), directory_file_path(D, 'cle.tsv', Cle), ecrire_cle(Cle, Lignes),
    directory_file_path(D, 'classements.tsv', Sortie),
    lancer(Base, Sortie, [Cle], [], Statut, Err),
    (   Statut == exit(0) -> true ; format(user_error, "~s~n", [Err]), fail ).

octets(F, Codes) :- setup_call_cleanup(open(F, read, S, [type(binary)]), read_stream_to_codes(S, Codes), close(S)).

% lignes de la sortie : dicts, une par couple
lire_sortie(F, Entete, Rangees) :-
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), read_string(S, _, T), close(S)),
    split_string(T, "\n", "", L0), append(L, [""], L0), !,
    L = [E|Corps],
    split_string(E, "\t", "", Es), maplist([X, A]>>atom_string(A, X), Es, Entete),
    maplist(rangee(Entete), Corps, Rangees).
rangee(Entete, Ligne, D) :-
    split_string(Ligne, "\t", "", Champs), same_length(Entete, Champs),
    pairs_keys_values(P, Entete, Champs), dict_pairs(D, r, P).

% la vue canonique d'une rangée : v(Occ, Sens, Fondement01, Cle, Noeud, RB2, RB2f, RB3, T2, T2f, T3, Groupe, Taille)
vue(D, v(O, S, Fo, K, N, R2, R2f, R3, T2, T2f, T3, G, Ta)) :-
    atom_string(O, D.occurrence), atom_string(S, D.sens),
    number_string(Fo, D.fondement), term_string(K, D.cle_b2), term_string(N, D.noeud_k),
    number_string(R2, D.rang_b2), number_string(R2f, D.rang_b2f), number_string(R3, D.rang_b3),
    atom_string(T2, D.tete_b2), atom_string(T2f, D.tete_b2f), atom_string(T3, D.tete_b3),
    atom_string(G, D.groupe_tete_b2), number_string(Ta, D.taille_groupe_tete_b2).

vues(Sortie, Vues) :-
    lire_sortie(Sortie, Entete, Rs), colonnes_attendues(Entete), maplist(vue, Rs, V0), msort(V0, Vues).

% =====================================================================================================================
% Le classement indépendant (spécification § 2 et § 7.2-7.5), pour les cas construits et générés
% =====================================================================================================================

% attendu(+Faits, +Couples, -Vues) : Couples = k(Occ, Sens, Langue, Cat, Mot, Noeud, Fondement) ; Vues triées comme vues/2
attendu(Faits, Couples, Vues) :-
    findall(O, member(k(O, _, _, _, _, _, _), Couples), Os0), sort(Os0, Os),
    findall(V, ( member(O, Os), attendu_occurrence(Faits, Couples, O, V) ), V0),
    msort(V0, Vues).

attendu_occurrence(Faits, Couples, O, v(O, S, F, K, N, R2, R2f, R3, T2, T2f, T3, G, Ta)) :-
    findall(c(S1, N1, F1, K1),
            ( member(k(O, S1, L, C, W, N1, Fo1), Couples), f01(Fo1, F1), cle(Faits, L, C, W, N1, K1) ),
            Cs),
    findall(x(K1, N1)-S1, member(c(S1, N1, _, K1), Cs), P2),
    findall(x(F1, K1, N1)-S1, member(c(S1, N1, F1, K1), Cs), P2f),
    findall(N1-S1, member(c(S1, N1, _, _), Cs), P3),
    rangs(P2, M2), rangs(P2f, M2f), rangs(P3, M3),
    msort(P2, [x(KTete, _)-_|_]),
    aggregate_all(count, member(c(_, _, _, KTete), Cs), Ta),
    member(c(S, N, F, K), Cs),
    memberchk(S-R2, M2), memberchk(S-R2f, M2f), memberchk(S-R3, M3),
    oui_si(R2 == 1, T2), oui_si(R2f == 1, T2f), oui_si(R3 == 1, T3), oui_si(K == KTete, G).

% § 7.2, § 7.5 : r(0, R) si le sens a un rang (langue, catégorie, mot, nœud), sinon r(1, 0)
cle(Faits, L, C, W, N, r(0, R)) :- member(rs(L, C, W, N1, R), Faits), N1 == N, !.
cle(_, _, _, _, _, r(1, 0)).

% § 2 : fondement 0 si attesté, 1 sinon
f01(attestee, F) => F = 0.
f01(_, F) => F = 1.

rangs(Paires, SensRangs) :-
    msort(Paires, Triees), pairs_values(Triees, Sens), findall(S-I, nth1(I, Sens, S), SensRangs).

oui_si(C, R) :- ( call(C) -> R = oui ; R = non ).

lignes_de_couples(Couples, Lignes) :-
    findall(L, ( member(k(O, S, La, C, W, N, Fo), Couples), ligne(O, S, La, C, W, N, Fo, L) ), Lignes).

% =====================================================================================================================
% cp_classements
% =====================================================================================================================

% Occurrence principale, calculée à la main (nœuds : 9 < 100 < 200 < 300 < 1000) :
%   s1 100 r(0,3) hypothèse ; s2 200 r(0,1) hypothèse ; s3 300 r(0,1) attesté ; s4 9 sans rang attesté ; s5 1000 sans rang postulat
%   B3   : s4 s1 s2 s3 s5
%   B2   : s2 s3 (r(0,1), départage par le nœud) ; s1 (r(0,3)) ; s4 s5 (sans rang, par le nœud)
%   B2-f : attestés d'abord (s3 r(0,1), s4 r(1,0)) puis s2, s1, s5
faits_principaux([rs(fr, n, zorglub, 100, 3), rs(fr, n, zorglub, 200, 1), rs(fr, n, zorglub, 300, 1)]).
couples_principaux([k(o1, 'o1-1', fr, n, zorglub, 100, 'hypothese:wolf'),
                    k(o1, 'o1-2', fr, n, zorglub, 200, 'hypothese:wolf'),
                    k(o1, 'o1-3', fr, n, zorglub, 300, attestee),
                    k(o1, 'o1-4', fr, n, zorglub, 9, attestee),
                    k(o1, 'o1-5', fr, n, zorglub, 1000, postulat)]).

principal(Vues) :-
    faits_principaux(F), couples_principaux(C), lignes_de_couples(C, L), base_jouet(F, B), classer(B, L, S), vues(S, Vues).

colonne_de(Vues, Sens, Champ, Valeur) :-
    member(V, Vues), V = v(_, Sens, Fo, K, N, R2, R2f, R3, T2, T2f, T3, G, Ta), !,
    champ(Champ, Fo, K, N, R2, R2f, R3, T2, T2f, T3, G, Ta, Valeur).
champ(fondement, V, _, _, _, _, _, _, _, _, _, _, V).
champ(cle, _, V, _, _, _, _, _, _, _, _, _, V).
champ(rang_b2, _, _, _, V, _, _, _, _, _, _, _, V).
champ(rang_b2f, _, _, _, _, V, _, _, _, _, _, _, V).
champ(rang_b3, _, _, _, _, _, V, _, _, _, _, _, V).
champ(tete_b2, _, _, _, _, _, _, V, _, _, _, _, V).
champ(tete_b2f, _, _, _, _, _, _, _, V, _, _, _, V).
champ(tete_b3, _, _, _, _, _, _, _, _, V, _, _, V).
champ(groupe, _, _, _, _, _, _, _, _, _, V, _, V).
champ(taille, _, _, _, _, _, _, _, _, _, _, V, V).

serie(Vues, Champ, Valeurs) :-
    findall(V, ( member(S, ['o1-1','o1-2','o1-3','o1-4','o1-5']), colonne_de(Vues, S, Champ, V) ), Valeurs).

:- begin_tests(cp_classements).

% § 2, B3 : l'ordre standard du nœud K (positif)
test(b3_est_l_ordre_standard_du_noeud) :-
    principal(V), serie(V, rang_b3, R), assertion(R == [2, 3, 4, 1, 5]),
    serie(V, tete_b3, T), assertion(T == [non, non, non, oui, non]).

% § 2 et § 7.2, B2 : (clé, nœud) ; § 7.5 : les sens sans rang en r(1,0), après les rangés
test(b2_est_cle_puis_noeud) :-
    principal(V), serie(V, cle, K),
    assertion(K == [r(0,3), r(0,1), r(0,1), r(1,0), r(1,0)]),
    serie(V, rang_b2, R), assertion(R == [3, 1, 2, 4, 5]),
    serie(V, tete_b2, T), assertion(T == [non, oui, non, non, non]).

% § 2, B2-f : (fondement, clé, nœud), 0 si attesté
test(b2f_est_fondement_puis_cle_puis_noeud) :-
    principal(V), serie(V, fondement, F), assertion(F == [1, 1, 0, 0, 1]),
    serie(V, rang_b2f, R), assertion(R == [4, 3, 1, 2, 5]),
    serie(V, tete_b2f, T), assertion(T == [non, non, oui, non, non]).

% § 2 : le groupe de tête est l'ensemble des ex æquo (même clé) du sens de rang B2 1 ; § 4 l'emploie pour l'abstention
test(groupe_de_tete_b2) :-
    principal(V), serie(V, groupe, G), assertion(G == [non, oui, oui, non, non]),
    serie(V, taille, T), assertion(T == [2, 2, 2, 2, 2]).

% le même cas contre le classement indépendant de ce fichier (contrôle de l'oracle du test lui-même)
test(cas_principal_conforme_au_classement_independant) :-
    principal(V), faits_principaux(F), couples_principaux(C), attendu(F, C, A), assertion(V == A).

% contrôle négatif : un B3 lu sur le texte des nœuds (« 100 » < « 9 ») ou un B2 qui placerait les non rangés en tête
% sont distincts du résultat attendu ; l'outil ne doit en produire aucun
test(negatif_ni_ordre_des_textes_ni_non_ranges_en_tete) :-
    principal(V), serie(V, rang_b3, R3), assertion(R3 \== [1, 2, 3, 5, 4]),
    serie(V, rang_b2, R2), assertion(R2 \== [5, 3, 4, 1, 2]),
    findall(S, ( member(v(_, S, _, r(1,0), _, R, _, _, _, _, _, _, _), V), R =< 3 ), Mal), assertion(Mal == []).

% nœuds lus comme des termes : entiers, ouvert('…'), mot(L, W), aat:N. Tous sans rang : B2 = B3 = ordre standard.
% nombres < composés d'arité 1 (ouvert/1) < composés d'arité 2 par nom (':'/2 avant mot/2)
test(noeuds_lus_comme_termes) :-
    Ordre = [5, 99999999, 100000000, ouvert('a b'), ouvert(zz), aat:300000001, aat:300011914, mot(fr, chose)],
    findall(k(o, S, fr, n, zorglub, N, attestee),
            % parenthèses : ':' (priorité 600) lie moins fort que '-' (500)
            ( member(I-N, [1-(aat:300011914), 2-ouvert(zz), 3-100000000, 4-mot(fr, chose), 5-5, 6-ouvert('a b'),
                           7-99999999, 8-(aat:300000001)]), format(atom(S), "o-~w", [I]) ),
            C),
    lignes_de_couples(C, L), base_jouet([], B), classer(B, L, Sortie), vues(Sortie, V),
    findall(R-N, member(v(_, _, _, _, N, _, _, R, _, _, _, _, _), V), P0), msort(P0, P), pairs_values(P, Ns),
    assertion(Ns == Ordre),
    forall(member(v(_, _, _, K, _, R2, _, R3, _, _, _, G, Ta), V),
           assertion((K == r(1,0), R2 == R3, G == oui, Ta == 8))).

% limite : une occurrence à un seul sens
test(limite_un_seul_sens) :-
    lignes_de_couples([k(u, 'u-1', en, v, gronk, 42, postulat)], L), base_jouet([], B), classer(B, L, S), vues(S, V),
    assertion(V == [v(u, 'u-1', 1, r(1,0), 42, 1, 1, 1, oui, oui, oui, oui, 1)]).

% limite : tous les sens du même rang ; B2 = B3, et le groupe de tête contient tout (abstention)
test(limite_tous_ex_aequo) :-
    F = [rs(en, n, gronk, 3, 2), rs(en, n, gronk, 1, 2), rs(en, n, gronk, 2, 2)],
    findall(k(t, S, en, n, gronk, N, attestee), member(S-N, ['t-1'-3, 't-2'-1, 't-3'-2]), C),
    lignes_de_couples(C, L), base_jouet(F, B), classer(B, L, So), vues(So, V),
    forall(member(v(_, _, _, K, _, R2, R2f, R3, _, _, _, G, Ta), V),
           assertion((K == r(0,2), R2 == R3, R2f == R3, G == oui, Ta == 3))),
    findall(R, member(v(_, _, _, _, _, R, _, _, _, _, _, _, _), V), Rs0), msort(Rs0, Rs), assertion(Rs == [1, 2, 3]).

% limite : un très grand rang reste avant un sens sans rang (§ 7.5)
test(limite_grand_rang_avant_sans_rang) :-
    lignes_de_couples([k(g, 'g-1', fr, n, zorglub, 1, attestee), k(g, 'g-2', fr, n, zorglub, 2, attestee)], L),
    base_jouet([rs(fr, n, zorglub, 2, 100000)], B), classer(B, L, S), vues(S, V),
    colonne_de(V, 'g-2', rang_b2, R), assertion(R == 1), colonne_de(V, 'g-1', rang_b2, R1), assertion(R1 == 2),
    colonne_de(V, 'g-2', cle, K), assertion(K == r(0, 100000)).

% le rang dépend de la langue, de la catégorie et du mot (§ 7.2 : rang_sens(LT, Cat, W, S0, R, _))
test(le_rang_depend_de_la_langue_de_la_categorie_et_du_mot) :-
    F = [rs(fr, n, zorglub, 10, 1), rs(fr, n, zorglub, 20, 2),
         rs(fr, v, zorglub, 20, 1), rs(fr, v, zorglub, 10, 2),
         rs(fr, a, zorglub, 20, 1),
         rs(fr, r, zorglub, 20, 3),
         rs(en, n, zorglub, 20, 1),
         rs(fr, n, autre, 20, 1), rs(fr, n, 'épée', 20, 4)],
    findall(k(O, S, La, Ca, W, N, attestee),
            ( member(O-La-Ca-W, [on-fr-n-zorglub, ov-fr-v-zorglub, oa-fr-a-zorglub, or-fr-r-zorglub, oen-en-n-zorglub,
                                 oe-fr-n-'épée', oz-en-v-zorglub]),
              member(I-N, [1-10, 2-20]), format(atom(S), "~w-~w", [O, I]) ),
            C),
    lignes_de_couples(C, L), base_jouet(F, B), classer(B, L, So), vues(So, V),
    findall(S, member(v(_, S, _, _, _, _, _, _, oui, _, _, _, _), V), Tetes0), msort(Tetes0, Tetes),
    assertion(Tetes == ['oa-2', 'oe-2', 'oen-2', 'on-1', 'or-2', 'ov-2', 'oz-1']),
    colonne_de(V, 'oe-2', cle, Ke), assertion(Ke == r(0,4)),
    colonne_de(V, 'oen-2', cle, Ken), assertion(Ken == r(0,1)),
    colonne_de(V, 'oz-1', cle, Kz), assertion(Kz == r(1,0)),
    attendu(F, C, A), assertion(V == A).

:- end_tests(cp_classements).

% =====================================================================================================================
% cp_determinisme
% =====================================================================================================================

:- begin_tests(cp_determinisme).

test(deux_passages_donnent_les_memes_octets) :-
    faits_principaux(F), couples_principaux(C), lignes_de_couples(C, L), base_jouet(F, B),
    classer(B, L, S1), classer(B, L, S2), assertion(S1 \== S2),
    octets(S1, O1), octets(S2, O2), assertion(O1 == O2), assertion(O1 \== []).

% § 2 : le classement ne dépend que de la clé, du fondement et du nœud, jamais de l'ordre de présentation
test(independant_de_l_ordre_des_lignes) :-
    faits_principaux(F), couples_principaux(C), reverse(C, CI), base_jouet(F, B),
    lignes_de_couples(C, L), lignes_de_couples(CI, LI),
    classer(B, L, S1), classer(B, LI, S2), vues(S1, V1), vues(S2, V2), assertion(V1 == V2).

% deux fichiers CLE (les deux pilotes) donnent les mêmes classements qu'un seul
test(independant_du_decoupage_en_fichiers) :-
    F = [rs(fr, n, zorglub, 2, 1), rs(en, n, gronk, 1, 1)],
    C1 = [k(a, 'a-1', fr, n, zorglub, 1, attestee), k(a, 'a-2', fr, n, zorglub, 2, attestee)],
    C2 = [k(b, 'b-1', en, n, gronk, 1, attestee), k(b, 'b-2', en, n, gronk, 2, attestee)],
    lignes_de_couples(C1, L1), lignes_de_couples(C2, L2), base_jouet(F, B),
    dossier_temp(D), directory_file_path(D, 'c1.tsv', F1), directory_file_path(D, 'c2.tsv', F2),
    ecrire_cle(F1, L1), ecrire_cle(F2, L2), directory_file_path(D, 'classements.tsv', S),
    lancer(B, S, [F1, F2], [], St, _), assertion(St == exit(0)),
    vues(S, V), append(C1, C2, C), attendu(F, C, A), assertion(V == A).

:- end_tests(cp_determinisme).

% =====================================================================================================================
% cp_generatif : la propriété de § 2 sur des occurrences tirées
% =====================================================================================================================

reservoir([5, 9, 10, 11, 99, 100, 101, 100000000, 103455033, 200000001, ouvert('a b'), ouvert(zz), ouvert('Zed'),
           aat:300000001, aat:300011914, mot(fr, chose), mot(en, 'two words')]).

tirer_faits(Faits) :-
    reservoir(R),
    findall(rs(L, C, W, N, Rang),
            ( member(L, [fr, en]), member(C, [n, a, v, r]), member(W, [zorglub, gronk, 'épée']), member(N, R),
              maybe(0.45), random_between(1, 4, Rang) ),
            Faits).

tirer_couples(NbOcc, Couples) :-
    reservoir(R),
    findall(k(O, S, L, C, W, N, Fo),
            ( between(1, NbOcc, I), format(atom(O), "g~w", [I]),
              random_member(L, [fr, en]), random_member(C, [n, a, v, r]), random_member(W, [zorglub, gronk, 'épée']),
              random_between(1, 9, K), random_permutation(R, P), length(Ns, K), append(Ns, _, P),
              nth1(J, Ns, N), format(atom(S), "~w-~w", [O, J]),
              random_member(Fo, [attestee, attestee, postulat, 'hypothese:wolf']) ),
            Couples).

propriete_generale(Graine) :-
    set_random(seed(Graine)),
    tirer_faits(F), tirer_couples(80, C), lignes_de_couples(C, L), base_jouet(F, B),
    classer(B, L, S), vues(S, V), attendu(F, C, A),
    (   V == A -> true
    ;   subtract(V, A, Obtenus), subtract(A, V, Voulus),
        format(user_error, "graine ~w~nobtenu ~q~nattendu ~q~n", [Graine, Obtenus, Voulus]), fail
    ),
    % ordres totaux 1..n par occurrence
    findall(O-t(R2, R2f, R3), member(v(O, _, _, _, _, R2, R2f, R3, _, _, _, _, _), V), P0),
    keysort(P0, P), group_pairs_by_key(P, Groupes),
    forall(member(_-Ts, Groupes),
           ( length(Ts, N), numlist(1, N, U),
             forall(member(I, [1, 2, 3]),
                    ( maplist([T, X]>>arg(I, T, X), Ts, Xs), msort(Xs, U) )) )).

:- begin_tests(cp_generatif).

test(classements_conformes_sur_des_occurrences_tirees) :-
    graines(Gs), forall(member(G, Gs), assertion(propriete_generale(G))).

% contrôle négatif du générateur et de la comparaison : sans l'index (tous sans rang), les attendus changent
test(negatif_la_comparaison_detecte_un_index_different) :-
    graine_fixe(G), set_random(seed(G)), tirer_faits(F), tirer_couples(80, C),
    attendu(F, C, A1), attendu([], C, A2), assertion(A1 \== A2).

:- end_tests(cp_generatif).

% =====================================================================================================================
% cp_erreurs : code de sortie non nul, aucune sortie écrite
% =====================================================================================================================

lignes_valides([c(e, 'e-1', fr, n, zorglub, "100", attestee), c(e, 'e-2', fr, n, zorglub, "200", attestee)]).

lancer_lignes(Base, Lignes, Env, Statut, Err, Sortie) :-
    dossier_temp(D), directory_file_path(D, 'cle.tsv', Cle), ecrire_cle(Cle, Lignes),
    directory_file_path(D, 'classements.tsv', Sortie),
    lancer(Base, Sortie, [Cle], Env, Statut, Err).

% refus : code non nul et pas de fichier de sortie
refuse(Base, Lignes, Env, Err) :-
    lancer_lignes(Base, Lignes, Env, St, Err, S),
    assertion(St \== exit(0)), assertion(\+ exists_file(S)).

refuse_noeud(Texte) :-
    base_jouet([rs(fr, n, zorglub, 100, 1)], B),
    lignes_valides([L1, c(O, Se, L, C, W, _, Fo)]),
    lancer_lignes(B, [L1, c(O, Se, L, C, W, "200", Fo)], [], Ok, _, _), assertion(Ok == exit(0)),
    refuse(B, [L1, c(O, Se, L, C, W, Texte, Fo)], [], _).

refuse_champ(Cat, Langue) :-
    base_jouet([rs(fr, n, zorglub, 100, 1)], B),
    lignes_valides([L1, c(O, Se, _, _, W, N, Fo)]),
    refuse(B, [L1, c(O, Se, Langue, Cat, W, N, Fo)], [], _).

contient(Texte, Sous) :- sub_string(Texte, _, _, _, Sous), !.

ajouter_au_fichier(F, Texte) :-
    setup_call_cleanup(open(F, append, S, [encoding(utf8)]), format(S, "~s~n", [Texte]), close(S)).

perimer(B) :-
    directory_file_path(B, 'rangs_sens.pl', F), ajouter_au_fichier(F, "rang_sens(fr, n, intrus, 7, 1, trad(x)).").

:- begin_tests(cp_erreurs).

test(noeud_guillemet_non_ferme) :- refuse_noeud("ouvert('abc").
% pas « 12 34 » : SWI-Prolog le lit comme l'entier 1234 (groupes de chiffres)
test(noeud_deux_termes) :- refuse_noeud("ouvert(a) ouvert(b)").
test(noeud_vide) :- refuse_noeud("").
test(noeud_variable) :- refuse_noeud("X").
test(noeud_non_clos) :- refuse_noeud("ouvert(X)").

test(categorie_inconnue) :- refuse_champ(x, fr).
test(categorie_en_toutes_lettres) :- refuse_champ(nom, fr).
test(categorie_en_majuscule) :- refuse_champ('N', fr).
test(langue_inconnue) :- refuse_champ(n, de).

% § 2 (« sans dérogation »), § 7.5 : index périmé
test(index_modifie_depuis_sa_signature) :-
    base_jouet([rs(fr, n, zorglub, 100, 1)], B), lignes_valides(L),
    lancer_lignes(B, L, [], Ok, _, _), assertion(Ok == exit(0)),
    perimer(B), refuse(B, L, [], Err), assertion(contient(Err, "index_perime")).
test(index_sans_empreinte) :-
    dossier_temp(B), ecrire_index(B, [rs(fr, n, zorglub, 100, 1)]), lignes_valides(L),
    refuse(B, L, [], Err), assertion(contient(Err, "index_perime")).
test(index_absent) :-
    dossier_temp(B), lignes_valides(L), refuse(B, L, [], Err), assertion(contient(Err, "index_perime")).
% la dérogation du moteur sert l'index périmé ; le diagnostic, lui, la refuse
test(index_perime_avec_derogation) :-
    base_jouet([rs(fr, n, zorglub, 100, 1)], B), perimer(B), lignes_valides(L),
    refuse(B, L, ['OEDIPAMAAS_INDEX_PERIME'=accepter], Err), assertion(contient(Err, "index_perime")).
test(index_a_jour_avec_la_variable_de_derogation) :-
    % limite : la variable posée sur un index à jour : soit servi (rien n'est dérogé), soit refusé ; jamais de sortie fausse
    F = [rs(fr, n, zorglub, 200, 1)], base_jouet(F, B), lignes_valides(L),
    lancer_lignes(B, L, ['OEDIPAMAAS_INDEX_PERIME'=accepter], St, _, S),
    (   St == exit(0)
    ->  vues(S, V), colonne_de(V, 'e-2', rang_b2, R), assertion(R == 1)
    ;   assertion(\+ exists_file(S))
    ).

test(sortie_existante_n_est_pas_ecrasee) :-
    base_jouet([], B), lignes_valides(L), dossier_temp(D),
    directory_file_path(D, 'cle.tsv', Cle), ecrire_cle(Cle, L), directory_file_path(D, 'classements.tsv', S),
    ajouter_au_fichier(S, "contenu antérieur"), octets(S, Avant),
    lancer(B, S, [Cle], [], St, _), assertion(St \== exit(0)),
    octets(S, Apres), assertion(Avant == Apres).
test(manifeste_existant_n_est_pas_ecrase) :-
    base_jouet([], B), lignes_valides(L), dossier_temp(D),
    directory_file_path(D, 'cle.tsv', Cle), ecrire_cle(Cle, L), directory_file_path(D, 'classements.tsv', S),
    directory_file_path(D, 'MANIFESTE.json', M), ajouter_au_fichier(M, "{}"), octets(M, Avant),
    lancer(B, S, [Cle], [], St, _), assertion(St \== exit(0)), assertion(\+ exists_file(S)),
    octets(M, Apres), assertion(Avant == Apres).
% un second passage vers la même sortie est refusé et ne change rien
test(second_passage_sur_la_meme_sortie) :-
    base_jouet([], B), lignes_valides(L), lancer_lignes(B, L, [], St1, _, S), assertion(St1 == exit(0)),
    octets(S, Avant), file_directory_name(S, D), directory_file_path(D, 'cle.tsv', Cle),
    lancer(B, S, [Cle], [], St2, _), assertion(St2 \== exit(0)), octets(S, Apres), assertion(Avant == Apres).

:- end_tests(cp_erreurs).

% =====================================================================================================================
% cp_base_reelle (dépend des données, absentes de la CI) : § 2 (l'index de X7.1), § 7.3
% =====================================================================================================================

base_reelle(B) :-
    (   getenv('OEDIPAMAAS_BASE_X71', B) -> true
    ;   B = '/home/user/donnees/campagnes_1912/sel_jeu/x7_1/base_rangs_main' ),
    atom_concat(B, '/rangs_sens.pl', F), exists_file(F).

base_reelle_presente :- base_reelle(_).

% le message est écrit au chargement : plunit n'affiche pas la sortie d'une condition
:- base_reelle(_) -> true
   ; format(user_error, "SAUTÉ (cp_base_reelle) : base d'index de X7.1 absente (données hors dépôt)~n", []).

% une copie : l'outil n'écrit jamais sous les données, même s'il régénère un .qlf
copie_base_reelle(D) :-
    base_reelle(B), dossier_temp(D),
    forall(( directory_member(B, F, []), file_base_name(F, N) ),
           ( directory_file_path(D, N, G), copy_file(F, G) )).

% Numéros de sens pris dans index.sense de WordNet 3.0 : tombe -> tomb%1:06 (03455033, n° 1) ;
% angel : 09538915 n° 1, 10546850 n° 2, 09793717 n° 3, 09197660 n° 4 (la chute d'eau, lemme « Angel »).
% § 7.3 : en français la casse est exacte (« ange » -> « angel » n'atteint pas « Angel ») ; en anglais elle est ignorée.
couples_reels([k(t, 't-1', fr, n, tombe, 103455033, attestee),
               k(t, 't-2', fr, n, tombe, 109197660, attestee),
               k(f, 'f-1', fr, n, ange, 109197660, attestee),
               k(f, 'f-2', fr, n, ange, 109538915, attestee),
               k(f, 'f-3', fr, n, ange, 109793717, attestee),
               k(f, 'f-4', fr, n, ange, 110546850, attestee),
               k(e, 'e-1', en, n, angel, 109197660, attestee),
               k(e, 'e-2', en, n, angel, 109538915, attestee),
               k(e, 'e-3', en, n, angel, 109793717, attestee),
               k(e, 'e-4', en, n, angel, 110546850, attestee)]).

:- begin_tests(cp_base_reelle, [condition(base_reelle_presente)]).

test(exemples_de_la_politique_de_preference) :-
    copie_base_reelle(B), couples_reels(C), lignes_de_couples(C, L), classer(B, L, S), vues(S, V),
    findall(Se-K-R, ( member(v(_, Se, _, K, _, R, _, _, _, _, _, _, _), V) ), Obtenu0), msort(Obtenu0, Obtenu),
    assertion(Obtenu == ['e-1'-r(0,4)-4, 'e-2'-r(0,1)-1, 'e-3'-r(0,3)-3, 'e-4'-r(0,2)-2,
                         'f-1'-r(1,0)-4, 'f-2'-r(0,1)-1, 'f-3'-r(0,3)-3, 'f-4'-r(0,2)-2,
                         't-1'-r(0,1)-1, 't-2'-r(1,0)-2]).

:- end_tests(cp_base_reelle).
