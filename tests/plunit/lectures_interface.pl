/*  INTERFACE DÉCLARÉE par les tests de l'étape 1 (lectures multiples), écrits d'après SPEC_ETAPE1.md (v0.3) et REVUE_FORMELLE.md
    avant d'avoir vu l'implémentation. TOUTES les hypothèses sur les noms et les formats sont ICI, et nulle part ailleurs : pour
    rapprocher les tests de l'implémentation, on modifie ce fichier seulement (jamais les attendus des test_lectures_*.pl).

    NOMS FIXÉS par la spécification (§ 2 ; docs/PRINCIPES_INTERPRETATION.md, § 2) : module oedipamaas/socle/lectures.pl ;
    choix/3, fait_en/2, exclu/2, lectures_admissibles/2, faits_de_la_lecture/3 ; Site = site(Partie, Phrase, Rang) ; raisons
    aucune_lecture_admissible/1, lectures_en_desaccord/1, trop_de_lectures/1.

    HYPOTHÈSES (rien ne les fixe) :
      I1  Faits : une liste de choix/3, fait_en(Contexte, Fait) et exclu(Contexte, justif(Principe, Source, Provenance)). Un Contexte
          est une liste triée de Site=Valeur qui donne TOUT le chemin : sous un site imbriqué, les choix des sites qui l'ouvrent y sont.
      I2  Un site ouvert sous un contexte Ctx non vide se déclare fait_en(Ctx, choix(Site, Dimension, Valeurs)) ; sous [], par
          choix/3 seul.
      I3  lectures_admissibles/2 rend une liste d'affectations, chacune une liste de Site=Valeur des seuls sites ouverts.
          faits_de_la_lecture/3 rend les faits (avec ou sans l'enveloppe fait_en/2 : les deux sont acceptées).
      I4  La compilation d'un ensemble factorisé est lectures_compilation:compiler_lectures(+Faits, -C), module
          oedipamaas/socle/lectures_compilation.pl, C = compilation(Suffisante, Necessaire, Statut, Raisons) : Fait est une formule
          de requête ; Suffisante et Necessaire sont des formules (ou requete(Id, Formule)) ; Necessaire est la forme factorisée
          complète, non projetée ; Statut est compilee ou partielle ; Raisons une liste.
      I5  Une variable locale à un site (lectures distributives, A6) est v(Nom) avec Nom = l_Partie_Phrase_Rang_K.
      I6  La sortie vers l'étape 2 : lectures_sortie:sortie_ligne(+N, +Langue, -Ligne), module oedipamaas/socle/lectures_sortie.pl,
            Ligne  = ligne(N, Langue, Statut, Raisons, Suffisante, Necessaire, Sites, Atomes)
            Sites  = [site(Site, Dimension, Restantes, Ecartees)]
            Restantes = [option(Valeur, Formules)]          Ecartees = [ecartee(Valeur, Formules, justif(P, S, Prov))]
            Atomes = [atome(Formule, Champs)], Champs contient mot(mot(Partie, Phrase, Rang)), lemme(L), categorie(C),
                     langue(Lg), fonction(F), parent(P) (P = aucun, ou l'identifiant du mot du parent)
      I7  lectures_sortie:ecrire_sortie(+Fichier, +Lignes) (Lignes = [N-Langue]) écrit des faits Prolog clos ; l'empreinte du code et
          des entrées est un terme du fichier dont le foncteur contient « empreinte », et qui porte au moins deux sha256
          (hexadécimal, 64 caractères) : le code, les entrées.

    Aucun repli : un module absent ou un prédicat absent fait ÉCHOUER le test qui l'appelle (existence_error), il n'est pas sauté.  */
:- module(lectures_interface,
          [ admissibles/2, faits_lecture/3, compiler_forme/5, site_sous/5, variable_locale/3,
            sortie_de/3, ecrire_fichier_sortie/2, empreintes_du_fichier/2 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pcre)).

:- prolog_load_context(directory, D), atom_concat(D, '/../../oedipamaas/socle/', S),
   forall(member(M, [lectures, lectures_compilation, lectures_sortie]),
          ( atomic_list_concat([S, M, '.pl'], F),
            (   exists_file(F) -> use_module(F, [])
            ;   format(user_error, "lectures_interface : module absent : ~w (les tests qui l'appellent echouent)~n", [F]) ) )).

% I3
admissibles(Faits, As) :- lectures:lectures_admissibles(Faits, As).
faits_lecture(Faits, Affectation, Liste) :-
    lectures:faits_de_la_lecture(Faits, Affectation, L0),
    maplist(sans_enveloppe, L0, Liste).
sans_enveloppe(fait_en(_, F), F) :- !.
sans_enveloppe(F, F).

% I2
site_sous([], S, D, Vs, choix(S, D, Vs)) :- !.
site_sous(Ctx, S, D, Vs, fait_en(Ctx, choix(S, D, Vs))).

% I5
variable_locale(site(P, Ph, R), K, v(Nom)) :- format(atom(Nom), "l_~w_~w_~w_~w", [P, Ph, R, K]).

% I4
compiler_forme(Faits, Suff, Nec, Statut, Raisons) :-
    lectures_compilation:compiler_lectures(Faits, compilation(S0, N0, Statut, Raisons)),
    formule(S0, Suff), formule(N0, Nec).
formule(requete(_, F), F) :- !.
formule(F, F).

% I6
sortie_de(N, L, Ligne) :- lectures_sortie:sortie_ligne(N, L, Ligne).

% I7
% nom distinct de lectures_sortie:ecrire_sortie/2 : module absent, l'appel remonterait à user et bouclerait
ecrire_fichier_sortie(Fichier, Lignes) :- lectures_sortie:ecrire_sortie(Fichier, Lignes).
empreintes_du_fichier(Fichier, Shas) :-
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), lire(S, Ts), close(S)),
    findall(H, ( member(T, Ts), compound(T), functor(T, F, _), sub_atom(F, _, _, _, empreinte),
                 term_to_atom(T, A), re_foldl([M, A0, [H0|A0]]>>( get_dict(0, M, H0s), atom_string(H0, H0s) ),
                                               "[0-9a-f]{64}", A, [], Hs, []), member(H, Hs) ), Shas).
lire(S, Ts) :-
    read_term(S, T, []),
    ( T == end_of_file -> Ts = [] ; Ts = [T|Ts1], lire(S, Ts1) ).
