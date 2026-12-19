/*  La commande publique, avec des espions qui n'altèrent rien (tests/plunit/test_d0_titre.pl, groupe espions_lecture_et_assertions).

    Même point d'entrée que oedipamaas/socle/commande.pl : swipl espion_commande.pl --base BASE --entree E --sortie S ...
    Chaque appel de assertions:valider/2 (la liste des assertions du lecteur, avant le noyau) écrit `valider(N, M)` dans le fichier
    nommé par D0_ESPION_JOURNAL : N la longueur de la liste, M `oui` si une assertion de modalité `titre` s'y trouve, `non` sinon.
    Si oedipamaas:texte_et_titre/3 et oedipamaas:dit_par_le_titre/3 existent, leur fin du titre est écrite (`texte_et_titre(Fin)`,
    `dit_par_le_titre(Fin)`) : la SPEC (R3) veut qu'elle soit toujours 0. L'enveloppe appelle toujours le prédicat enveloppé, tel quel.
    Si D0_ESPION_REFUSER=ID est posée, le verdict de protocole:valider_sortie/2 sur la ligne (sans erreur) du document ID est remplacé par un refus d'essai :
    la ligne devient une erreur sortie_non_conforme (revue C8) ; le code de production n'a aucun crochet pour cela.  */
:- encoding(utf8).
:- use_module(library(prolog_wrap)).
:- use_module(library(filesex)).
:- prolog_load_context(directory, D),
   directory_file_path(D, '../../../oedipamaas/socle/oedipamaas', M0),
   absolute_file_name(M0, M, [file_type(prolog), access(read)]),
   use_module(M).

journaliser(T) :-
    (   getenv('D0_ESPION_JOURNAL', F)
    ->  setup_call_cleanup(open(F, append, S, [encoding(utf8)]), format(S, "~q.~n", [T]), close(S))
    ;   true
    ).

:- wrap_predicate(assertions:valider(Fs, _), d0_valider, W,
       (   (   is_list(Fs) -> length(Fs, N) ; N = inconnu ),
           (   \+ \+ sub_term(modalite(_, titre), Fs) -> Mt = oui ; Mt = non ),
           journaliser(valider(N, Mt)),
           call(W) )).

:- (   current_predicate(oedipamaas:texte_et_titre/3)
   ->  wrap_predicate(oedipamaas:texte_et_titre(_, _, Fin), d0_texte_et_titre, W,
                      ( call(W), journaliser(texte_et_titre(Fin)) ))
   ;   true ).

:- (   current_predicate(oedipamaas:dit_par_le_titre/3)
   ->  wrap_predicate(oedipamaas:dit_par_le_titre(Fin, _, _), d0_dit_par_le_titre, W,
                      ( journaliser(dit_par_le_titre(Fin)), call(W) ))
   ;   true ).

:- wrap_predicate(protocole:valider_sortie(D, Es), d0_refus, W,
       (   getenv('D0_ESPION_REFUSER', IdA), is_dict(D), get_dict(document, D, Doc), get_dict(erreur, D, null),
           text_to_string(IdA, IdS), text_to_string(Doc, IdS)
       ->  Es = [erreur(champ_d_essai, "refus d'essai")]
       ;   call(W) )).

:- initialization(main, main).
main :- current_prolog_flag(argv, Argv), oedipamaas:main(Argv).
