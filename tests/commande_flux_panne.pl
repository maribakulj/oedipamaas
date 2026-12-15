:- encoding(utf8).
/*  L'injecteur de pannes de la commande publique (aide de tests/test_chaine_ci_flux.py ; docs/INTEGRATION_NOYAU.md, 4e précision : « Aucun
    crochet d'injection de panne n'est ajouté au code de production » : la panne vient d'ici, par des enveloppes posées de l'extérieur
    avant que la commande ne tourne ; le code de production n'est pas modifié).

    Il lance la commande publique (oedipamaas:main/1, celle que lance oedipamaas/socle/commande.pl) avec les mêmes arguments :

        swipl tests/commande_flux_panne.pl -- ARGUMENTS_DE_LA_COMMANDE

    Deux pannes, chacune par une variable d'environnement (aucune par défaut : sans variable, la commande tourne telle quelle) :

      OEDIPAMAAS_FLUX_PANNE_DOCUMENT = « K:interne,J:garde,... » : le calcul du K-ième document (valide, de 1 en comptant dans l'ordre)
          échoue par une exception, levée dans codage:coder/5, c'est-à-dire DANS la garde par document de la commande.
          « interne » : une exception inattendue (le document est en erreur_interne) ; « garde » : l'exception de la garde dure
          (time_limit_exceeded(garde) : le document est en erreur delai_depasse).
      OEDIPAMAAS_FLUX_PANNE_ECRITURE = N : après N lignes écrites par la commande dans un fichier (ecrire_ligne/2), l'écriture de la
          suivante lève une exception (disque plein) AVANT d'écrire quoi que ce soit : c'est une exception HORS de la garde par document,
          en plein lot. Les N premières lignes sont déjà écrites, la (N+1)-ième ne l'est jamais.

    Le calcul d'un document se distingue de l'échauffement du chargement par l'option echeance(_), que seul le premier passe à coder/5.  */
:- use_module('../oedipamaas/socle/oedipamaas', []).
:- use_module('../oedipamaas/socle/codage', []).
:- use_module(library(prolog_wrap)).
:- use_module(library(readutil)).

:- initialization(principal, main).

principal :-
    current_prolog_flag(argv, Argv),
    nb_setval(flux_documents, 0), nb_setval(flux_ecrites, 0),
    (   getenv('OEDIPAMAAS_FLUX_PANNE_DOCUMENT', Spec) -> pannes_document(Spec, Pannes) ; Pannes = [] ),
    (   Pannes == [] -> true
    ;   wrap_predicate(codage:coder(_, _, _, Opts, _), panne_document, W, ( panne_du_document(Opts, Pannes), W ))
    ),
    (   getenv('OEDIPAMAAS_FLUX_PANNE_ECRITURE', NTxt), atom_number(NTxt, N)
    ->  wrap_predicate(oedipamaas:ecrire_ligne(Out, _), panne_ecriture, W2, ( panne_d_ecriture(Out, N), W2 ))
    ;   true
    ),
    oedipamaas:main(Argv).

pannes_document(Spec, Pannes) :-
    atomic_list_concat(Parts, ',', Spec),
    findall(K-Genre, ( member(P, Parts), atomic_list_concat([KA, GA], ':', P), atom_number(KA, K), Genre = GA ), Pannes).

% un appel de document (l'option echeance(_) y est) : on le compte, et on lève la panne prévue pour ce rang
panne_du_document(Opts, Pannes) :-
    (   is_list(Opts), memberchk(echeance(_), Opts)
    ->  nb_getval(flux_documents, K0), K is K0 + 1, nb_setval(flux_documents, K),
        (   memberchk(K-Genre, Pannes) -> lever_document(Genre, K) ; true )
    ;   true
    ).
lever_document(interne, K) :- throw(erreur_injectee_par_le_test(K)).
lever_document(garde, _) :- throw(time_limit_exceeded(garde)).

% ecrire_ligne/2 dans un fichier (pas la sortie standard) : la (N+1)-ième écriture lève, sans rien écrire
panne_d_ecriture(Out, N) :-
    (   Out == current_output -> true
    ;   nb_getval(flux_ecrites, E0),
        (   E0 >= N -> throw(error(resource_error(disque_plein_injecte_par_le_test), _))
        ;   E is E0 + 1, nb_setval(flux_ecrites, E)
        )
    ).
