/*  Contrôle des extraits de la base de la CI (docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md, § 12.1) : la clôture
    hyperonymique de WOLF dans le WordNet compilé. Lancé par outils/ci/construire_base_ci.sh, sur la base que le moteur lit.

      swipl outils/ci/controler_cloture.pl DOSSIER_DE_LA_BASE MANIFESTE_DES_EXTRAITS

    Pour tout synset de WOLF compilé et tout synset de sa chaîne d'hyperonymes (wordnet:hyp/2) :
      - il a son mot de tête (le mot 1 de wn_s.pl), nominal s'il est nominal (ce que demande
        interpretation:rang_du_synset/2) ;
      - s'il est nominal et sans hyperonyme compilé, c'est une instance (wordnet:ins/2) ou l'un des bouts de chaîne que le
        manifeste déclare sans hyperonyme dans la source (la racine, les instances) : sinon la chaîne est coupée.

    Code 0 : la base est close. Code 1 : des synsets sont sans mot de tête, des chaînes sont coupées, ou le contrôle n'a rien
    pu lire (ressource ou manifeste absent, aucun synset de WOLF, aucun bout déclaré, usage). Aucun repli. */
:- use_module(library(json)).
:- initialization(main, main).

main(Argv) :-
    catch(controler(Argv), E, (print_message(error, E), halt(1))), !.
main(_) :-
    format(user_error, "controler_cloture : le contrôle a échoué sans rendre de verdict~n", []),
    halt(1).

controler(Argv) :-
    (   Argv = [Base, Manifeste] -> true
    ;   throw(error(syntax_error('usage : controler_cloture.pl DOSSIER_DE_LA_BASE MANIFESTE_DES_EXTRAITS'), _)) ),
    must_be(atom, Base), must_be(atom, Manifeste),
    charger(Base, 'wordnet.qlf'), charger(Base, 'ressources.qlf'),
    findall(S, ressources:wolf(S, _), L), sort(L, Synsets),
    (   Synsets == [] -> throw(error(existence_error(synsets_de_wolf, Base), _)) ; true ),
    bouts_declares(Manifeste, Bouts),
    chaines(Synsets, Chaine),
    exclude(a_son_mot_de_tete, Chaine, Sans),
    include(coupe(Bouts), Chaine, Coupes),
    length(Synsets, N), length(Chaine, C),
    (   Sans == [], Coupes == []
    ->  format("extraits clos (§ 12.1) : ~d synsets de WOLF et leurs chaînes d'hyperonymes (~d synsets), tous avec leur mot de tête dans WordNet, aucune chaîne coupée~n", [N, C])
    ;   length(Sans, NS), length(Coupes, NC),
        format(user_error, "extraits non clos (§ 12.1) : sur ~d synsets (WOLF et chaînes), ~d sans mot de tête dans WordNet : ~p ; ~d où la chaîne est coupée : ~p~n", [C, NS, Sans, NC, Coupes]),
        halt(1)
    ).

charger(Base, Fichier) :-
    directory_file_path(Base, Fichier, Chemin),
    (   exists_file(Chemin) -> load_files(Chemin, []) ; throw(error(existence_error(file, Chemin), _)) ).

bouts_declares(Manifeste, Bouts) :-
    setup_call_cleanup(open(Manifeste, read, S, [encoding(utf8)]), json_read_dict(S, M), close(S)),
    (   get_dict(comptes, M, Comptes), get_dict(wordnet, Comptes, W),
        get_dict(synsets_nominaux_sans_hyperonyme_des_chaines_de_wolf, W, Bouts)
    ->  true
    ;   throw(error(existence_error(bouts_de_chaine, Manifeste), _)) ),
    must_be(list(integer), Bouts),
    (   Bouts == [] -> throw(error(existence_error(bouts_de_chaine, Manifeste), _)) ; true ).

% les synsets donnés et tous leurs hyperonymes, chacun une fois (la hiérarchie des verbes a un cycle)
chaines(Synsets, Chaine) :-
    empty_assoc(Vide),
    monter(Synsets, Vide, Vus),
    assoc_to_keys(Vus, Chaine).

monter([], Vus, Vus).
monter([S|Pile], Vus0, Vus) :-
    (   get_assoc(S, Vus0, _) -> monter(Pile, Vus0, Vus)
    ;   put_assoc(S, Vus0, vu, Vus1),
        findall(P, wordnet:hyp(S, P), Ps),
        append(Ps, Pile, Pile1),
        monter(Pile1, Vus1, Vus) ).

a_son_mot_de_tete(S) :-
    (   S // 100000000 =:= 1 -> wordnet:s(S, 1, _, n, _, _) ; wordnet:s(S, 1, _, _, _, _) ), !.

coupe(Bouts, S) :-
    S // 100000000 =:= 1,
    \+ wordnet:hyp(S, _),
    \+ wordnet:ins(S, _),
    \+ memberchk(S, Bouts).
