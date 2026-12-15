/*  Sonde du test de niveau base de C14 (tests/plunit/test_defauts_ressource.pl, groupe c14_base_registre).
        swipl sonde_base_c14.pl RACINE BASE CIBLES SORTIE BASE_VIDE
    Charge la base comme outils/requetes/compiler_tout.pl, puis le registre de la base (fidelite:charger_registre_de_la_base/1 : le fichier de
    défauts, ou l'absence déclarée par l'index ; à défaut une erreur, enregistrée dans SORTIE : chargement(Base, ok | erreur(E))). BASE_VIDE
    est un dossier sans fichier de défauts ni index : le même chargement y doit échouer (chargement_vide(erreur(E)) ou chargement_vide(ok)).
    Calcule ensuite, par
    requetes_iconclass:compiler_avec_voisins/3, chaque ligne de CIBLES (termes cible(Notation, Langue)), sa jumelle de l'autre langue
    et ses sœurs de la même langue. Écrit dans SORTIE un terme ligne(Role, Notation, Langue, Compilation) par ligne, ou
    erreur(Role, Notation, Langue, Exception). Aucune interprétation : la sonde ne décide de rien.  */
:- initialization(main, main).
:- use_module(library(readutil)).
:- use_module(library(lists)).

main([Racine, Base, Cibles, Sortie, BaseVide]) :-
    atom_concat(Racine, '/oedipamaas/socle', Socle),
    asserta(user:file_search_path(socle, Socle)),
    use_module(socle(oedipamaas)),
    oedipamaas:charger_base(Base),
    forall(member(F, ['/ressources.qlf', '/libelles_lus', '/definitions_index']),
           ( atom_concat(Base, F, C), load_files(C, [silent(true)]) )),
    use_module(socle(requetes_iconclass)),
    catch(( fidelite:charger_registre_de_la_base(BaseVide) -> RV = ok ; RV = echec ), EV, RV = erreur(EV)),
    catch(( fidelite:charger_registre_de_la_base(Base) -> RB = ok ; RB = echec ), EB, RB = erreur(EB)),
    read_file_to_terms(Cibles, Ts, [encoding(utf8)]),
    findall(R-N-L, ( member(cible(N, L), Ts), R = cible ), Cs),
    findall(jumelle-N-L2, ( member(cible(N, L), Ts), autre(L, L2) ), Js),
    findall(soeur-M-L, ( member(cible(N, L), Ts), soeurs(N, Ms), member(M, Ms) ), Ss),
    append([Cs, Js, Ss], Tous0), sort(Tous0, Tous),
    setup_call_cleanup(open(Sortie, write, S, [encoding(utf8)]),
        ( format(S, "~q.~n~q.~n", [chargement_vide(RV), chargement(Base, RB)]),
          forall(member(R-N-L, Tous), calculer(S, R, N, L)) ),
        close(S)).

autre(en, fr).
autre(fr, en).

% au plus trois sœurs (les premières dans l'ordre standard) : les racines 95B(NOM) en ont une cinquantaine chacune, ce qui ferait des milliers de compilations
soeurs(N, Ms) :-
    findall(M, catch(( arbre:parent(N, P), iconclass:enfant(P, M, _), M \== N ), _, fail), Ms0),
    sort(Ms0, Ms1), length(Ms1, K), ( K > 3 -> length(Ms, 3), append(Ms, _, Ms1) ; Ms = Ms1 ).

calculer(S, R, N, L) :-
    catch(( requetes_iconclass:compiler_avec_voisins(N, L, C) -> Res = ligne(R, N, L, C) ; Res = erreur(R, N, L, echec) ),
          E, Res = erreur(R, N, L, E)),
    format(S, "~q.~n", [Res]).
