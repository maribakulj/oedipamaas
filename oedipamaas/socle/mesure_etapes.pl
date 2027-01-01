/*  La mesure facultative du coût par étape (docs/mesures/BANC_COMPARATIF_CODAGE_LIBRE.md, § 4.8 ; docs/MESURE_ETAPES.md).

    Absente par défaut : ce fichier n'est même pas chargé si la mesure n'est pas demandée (commande.pl). Le seul fichier existant du
    moteur qui change est le point d'entrée commande.pl (il charge ce fichier et appelle activer/0 quand l'option est demandée ; sans
    l'option, son code exécuté est celui d'origine) ; aucun autre n'est modifié : ni oedipamaas.pl, ni une règle du lecteur, du noyau, du
    vérificateur ou de la certification, et les sources que versions.regles empreint et celles que la chaîne de la base
    (empreinte_code.pl) contrôle restent les mêmes. Demandée (la variable d'environnement
    OEDIPAMAAS_MESURE_ETAPES, ou le drapeau Prolog oedipamaas_mesure_etapes = true), la mesure pose des ENVELOPPES (wrap_predicate/4,
    comme installer_mesures/0 de oedipamaas.pl) autour des prédicats qui bornent les étapes, appelle le but tel quel (mêmes
    réussites, mêmes liaisons, mêmes exceptions) et cumule, par étape et par document, le temps processeur (statistics(cputime)),
    les inférences (statistics(inferences)) et le temps de mur (get_time/1). Rien n'est écrit dans la ligne de sortie ni dans le
    manifeste : les mesures vont dans un fichier à part (JSONL), si bien que la sortie du moteur est la même avec et sans la mesure
    (à ses champs couts_ms près : des temps de mur).

    OEDIPAMAAS_MESURE_ETAPES (valeur_option/2 ; casse et blancs extérieurs ignorés pour les valeurs reconnues) :
      activée, sans chemin : 1, oui, yes, true, on, vrai, y (« TRUE », « Yes »… comprises) : en lot, SORTIE.mesures_etapes.jsonl à côté
                  de SORTIE.jsonl ; avec --texte, la sortie d'erreur ;
      désactivée  : valeur vide, 0, non, no, false, off, faux, n : aucune enveloppe n'est posée (activer/0 ne fait rien) ; commande.pl
                  reconnaît les mêmes valeurs, sans casse, et ne charge alors pas ce fichier ;
      toute autre valeur non vide : le chemin du fichier de mesure (créé).
    Un fichier de mesure qui existe est REFUSÉ, jamais écrasé en silence : relancer dans le même dossier avec l'option active lève
    permission_error(create, file, Chemin) AVANT le lot (message : « le fichier des mesures existe : supprimez-le ou changez de
    sortie »). C'est voulu, et c'est la seule différence de comportement du moteur, hors mesures, entre avec et sans l'option.

    Les étapes (la carte des frontières est dans docs/MESURE_ETAPES.md) :
      analyseur   udpipe:analyser_lot/4 : l'analyseur externe (UDPipe ou Stanza), une fois par langue pour tout le lot ; enregistrement
                  « analyseur » à part, avec le temps processeur des processus enfants (/proc/self/stat : cutime + cstime, au 1/100 s)
      lecteur     oedipamaas:lire_la_figure/5 : l'interprétation de l'analyse en assertions (interpretation.pl, récit rapporté)
      noyau       codage:coder/5 (indexation, recherche des preuves, statuts, vérification des preuves) et
                  oedipamaas:preuves_avant_interruption/5 (la vérification des preuves trouvées avant une interruption) ;
                  sous-étapes comptées DANS le noyau : indexation (normalisation:enrichir/3, codage:candidates/5), raisonnement
                  (satisfaction:satisfaire_lot/5), verification (verificateur:verifier/6)
                  La commande rappelle enrichir/3 hors de coder/5 (oedipamaas:source_des_temoins/4 recalcule le graphe que le noyau a
                  lu) : hors du noyau, ce calcul est compté dans le noyau (temps, inférences), sans appel de plus, et pas dans la
                  sous-étape indexation
      selection   sortie_noyau:codes_vers_json/7 (la traduction des codes en sortie), oedipamaas:usages_du_document/4 (les usages
                  retenus), oedipamaas:valider_ligne/4 (le contrôle de la ligne par le protocole) et oedipamaas:ecrire_ligne/2
                  (sous-étape « ecriture », comptée dans la sélection)
      (la politique de préférence entre preuves admissibles est exécutée DANS la recherche (satisfaction.pl, poser_preference/2 et
      le calcul des clés de préférence de preference.pl) : elle est comptée dans le noyau (raisonnement), non séparable sans toucher à ses règles)
    Un enregistrement « document » par document (une_ligne/5 et l'écriture de sa ligne), avec le total, les étapes, les sous-étapes et
    ce qui reste hors des étapes (hors_etapes) ; en tête du lot « lot_debut », après le chargement « chargement » (coût et mémoire),
    un « analyseur » par langue, en fin de lot « lot_fin » (mémoire de crête). Le raisonneur historique-t1t2 n'a pas ces étapes :
    chargement.etapes_absentes nomme les prédicats d'étape qui ne sont pas chargés (non testé).  */
:- module(mesure_etapes, [ activer/0,             % installe la mesure (enveloppes du lot ; celles des etapes suivent le chargement du noyau)
                           demandee/0,            % l'option est active (variable d'environnement ou drapeau)
                           desactiver/0,          % retire toutes les enveloppes (les tests)
                           etapes_installees/1,   % -[Etape-Predicat] : les enveloppes des etapes posees
                           enveloppes_du_lot/1    % -[Nom-Predicat/Arite] : les enveloppes du lot
                         ]).
:- encoding(utf8).
:- use_module(library(prolog_wrap)).
:- use_module(json_fixe).
:- use_module(library(readutil)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).

:- create_prolog_flag(oedipamaas_mesure_etapes, false, [type(boolean), keep(true)]).

% --- L'option -------------------------------------------------------------------------------------------------------------

demandee :-
    (   current_prolog_flag(oedipamaas_mesure_etapes, true) -> true
    ;   getenv('OEDIPAMAAS_MESURE_ETAPES', V), valeur_option(V, Sens), Sens \== desactivee
    ).

% valeur_option(+Valeur, -Sens) : desactivee | sans_chemin | chemin(Atome) ; la casse et les blancs extérieurs ne comptent pas pour les
% valeurs reconnues (un chemin garde sa casse et ses blancs)
valeur_option(V, Sens) :-
    must_be(atomic, V),
    atom_string(V, S0), normalize_space(string(S1), S0), string_lower(S1, S),
    (   memberchk(S, ["", "0", "non", "no", "false", "off", "faux", "n"]) -> Sens = desactivee
    ;   memberchk(S, ["1", "oui", "yes", "true", "on", "vrai", "y"]) -> Sens = sans_chemin
    ;   atom_string(A, S0), Sens = chemin(A)
    ).

% la destination : defaut (SORTIE.mesures_etapes.jsonl, ou la sortie d'erreur) ou le chemin donné
destination(Dest) :-
    (   getenv('OEDIPAMAAS_MESURE_ETAPES', V), valeur_option(V, chemin(F))
    ->  Dest = fichier(F)
    ;   Dest = defaut
    ).

% --- Les étapes et leurs enveloppes ---------------------------------------------------------------------------------------

% cle_etape(?Etape, ?Indice) : l'indice de l'étape dans le cumul du document
cle_etape(lecteur, 1).
cle_etape(noyau, 2).
cle_etape(selection, 3).
cle_etape(indexation, 4).
cle_etape(raisonnement, 5).
cle_etape(verification, 6).
cle_etape(ecriture, 7).

% enveloppe(?Etape, ?Module:Tete)
enveloppe(lecteur,      oedipamaas:lire_la_figure(_, _, _, _, _)).
enveloppe(noyau,        codage:coder(_, _, _, _, _)).
enveloppe(noyau,        oedipamaas:preuves_avant_interruption(_, _, _, _, _)).
enveloppe(indexation,   normalisation:enrichir(_, _, _)).
enveloppe(indexation,   codage:candidates(_, _, _, _, _)).
enveloppe(raisonnement, satisfaction:satisfaire_lot(_, _, _, _, _)).
enveloppe(verification, verificateur:verifier(_, _, _, _, _, _)).
enveloppe(selection,    sortie_noyau:codes_vers_json(_, _, _, _, _, _, _)).   % l'arité de la commande (/6 y passe aussi)
enveloppe(selection,    oedipamaas:usages_du_document(_, _, _, _)).
enveloppe(selection,    oedipamaas:valider_ligne(_, _, _, _)).
enveloppe(ecriture,     oedipamaas:ecrire_ligne(_, _)).     % comptée dans « ecriture » ET dans « selection » (ecriture/1)

:- dynamic installee/2, absente/2.      % installee(Etape, Module:Tete) ; absente(Etape, Module:Nom/Arite) : définition introuvable à l'installation

etapes_installees(L) :- findall(E-P, installee(E, P), L).

nom_enveloppe(Nom, Etape, M:Tete) :-
    functor(Tete, F, A), format(atom(Nom), "mesure_etapes_~w_~w_~w_~w", [Etape, M, F, A]).

enveloppes_du_lot([me_lancer-(oedipamaas:lancer/4), me_charger-(oedipamaas:charger_chemin/2), me_charger_k-(oedipamaas:choisir_k/2),
                   me_analyseur-(udpipe:analyser_lot/4), me_document-(oedipamaas:une_ligne/5)]).

% activer : les enveloppes qui doivent être là avant le premier document (le lot, le chargement, l'analyseur, le document) ; celles des
% étapes sont posées après le chargement du chemin (charger_chemin/2 : le noyau n'est chargé qu'alors). Idempotent.
activer :-
    (   nb_current(me_active, vrai) -> true
    ;   option_desactivee_explicitement -> true      % « no », « FALSE », « off »… : commande.pl l'a chargé, rien n'est posé
    ;   nb_setval(me_active, vrai), nb_setval(me_etapes_posees, faux),
        remettre_cumul, nb_setval(me_attente, aucune), nb_setval(me_flux, aucun),
        nb_setval(me_prealable, []), nb_setval(me_en_chargement, faux),
        wrap_predicate(oedipamaas:lancer(Mode, Lg, Ctx, Code), me_lancer, W1, mesure_etapes:lot(Mode, Lg, Ctx, Code, W1)),
        wrap_predicate(oedipamaas:charger_chemin(Ctx2, Ls), me_charger, W2, mesure_etapes:chargement(Ctx2, Ls, W2)),
        wrap_predicate(oedipamaas:choisir_k(Op, KI), me_charger_k, W5, mesure_etapes:chargement_k(Op, KI, W5)),
        wrap_predicate(udpipe:analyser_lot(Ts, La, Os, Ps), me_analyseur, W3, mesure_etapes:analyseur(Ts, La, Os, Ps, W3)),
        wrap_predicate(oedipamaas:une_ligne(Pr, C3, V3, It, Li), me_document, W4, mesure_etapes:document(Pr, C3, V3, It, Li, W4))
    ).

% la variable dit « non » (valeur reconnue) et le drapeau ne dit pas « oui »
option_desactivee_explicitement :-
    \+ current_prolog_flag(oedipamaas_mesure_etapes, true),
    getenv('OEDIPAMAAS_MESURE_ETAPES', V), valeur_option(V, desactivee).

desactiver :-
    (   nb_current(me_active, vrai)
    ->  forall(retract(installee(E, P)),
               ( nom_enveloppe(N, E, P), P = M:T, functor(T, F, A),
                 (   unwrap_predicate(M:F/A, N) -> true ; existence_error(enveloppe, N) ) )),
        retractall(absente(_, _)),
        forall(( enveloppes_du_lot(L), member(N-PI, L) ),
               (   unwrap_predicate(PI, N) -> true ; existence_error(enveloppe, N) )),
        nb_setval(me_active, faux), nb_setval(me_etapes_posees, faux)
    ;   true
    ).

% les enveloppes des étapes : posées une fois, quand le noyau est chargé ; une définition absente (raisonneur historique-t1t2 : pas de
% noyau) est notée et dite (chargement.etapes_absentes), jamais ignorée en silence
installer_etapes :-
    (   nb_current(me_etapes_posees, vrai) -> true
    ;   nb_setval(me_etapes_posees, vrai),
        forall(enveloppe(Etape, P), installer_une(Etape, P))
    ).
installer_une(Etape, M:Tete) :-
    functor(Tete, F, A),
    (   current_module(M), current_predicate(M:F/A)
    ->  nom_enveloppe(Nom, Etape, M:Tete),
        corps_d_enveloppe(Etape, M:Tete, W, Corps),
        wrap_predicate(M:Tete, Nom, W, Corps),
        assertz(installee(Etape, M:Tete))
    ;   assertz(absente(Etape, M:F/A))
    ).

% corps_d_enveloppe(+Etape, +Module:Tete, ?But, -Corps) : ce que fait l'enveloppe autour du but enveloppé
corps_d_enveloppe(ecriture, _, W, mesure_etapes:ecriture(W)) :- !.
corps_d_enveloppe(indexation, normalisation:enrichir(_, _, _), W, mesure_etapes:enrichissement(W)) :- !.
corps_d_enveloppe(Etape, _, W, mesure_etapes:etape(Etape, W)).

% l'enrichissement du graphe. « indexation » est une sous-étape DU noyau (§ 3) : dans coder/5, l'appel y est compté. Hors du noyau
% (oedipamaas:source_des_temoins/4 recalcule le graphe que le noyau a lu, pour les témoins), son temps et ses inférences vont au
% noyau seul, sans appel de plus (les appels du noyau sont ceux de coder/5 et de preuves_avant_interruption/5)
enrichissement(Goal) :-
    (   dans_l_etape(noyau)
    ->  etape(indexation, Goal)
    ;   etape(noyau, 0, Goal)
    ).

% dans_l_etape(+Etape) : un appel de l'étape est en cours (profondeur non nulle)
dans_l_etape(Etape) :-
    cle_etape(Etape, I), nb_getval(me_acc, C), arg(I, C, e(_, _, _, _, P)), P > 0.

% --- Le cumul par étape ---------------------------------------------------------------------------------------------------

% cumul : etapes(E1, ..., E7) ; Ei = e(Cpu, Inferences, Mur, Appels, Profondeur) : la profondeur évite de compter deux fois une étape
% qui s'appelle elle-même (seul l'appel le plus extérieur compte)
remettre_cumul :-
    % sept termes distincts : un terme partagé serait copié avec son partage (nb_setval/2), et les étapes se confondraient
    C = etapes(e(0.0, 0, 0.0, 0, 0), e(0.0, 0, 0.0, 0, 0), e(0.0, 0, 0.0, 0, 0), e(0.0, 0, 0.0, 0, 0),
               e(0.0, 0, 0.0, 0, 0), e(0.0, 0, 0.0, 0, 0), e(0.0, 0, 0.0, 0, 0)),
    nb_setval(me_acc, C).

instant(i(Cpu, Inf, Mur)) :- statistics(cputime, Cpu), statistics(inferences, Inf), get_time(Mur).

% etape(+Etape, :Goal) : Goal est appelé tel quel ; le temps passé dans Goal (de l'appel à la sortie, de la reprise à la sortie
% suivante) est ajouté à l'étape, par réussite, échec ou exception.
% La profondeur (entrer/2, sortir/2) revient TOUJOURS à sa valeur : setup_call_catcher_cleanup/4 la rend à l'échec (même après une
% dernière solution qui laissait un point de choix), à l'exception (y compris asynchrone : alarme), à la coupure et à la sortie
% déterministe ; entrer/2 est exécuté dans le « setup » et chaque changement d'état est atomique (sig_atomic/1). L'état de S
% (dedans / dehors) évite de sortir deux fois : après une sortie non déterministe le chronomètre est arrêté (« dehors »), la reprise le
% relance, et une coupure ou une exception de la suite n'a rien à défaire.
etape(Etape, Goal) :-
    etape(Etape, 1, Goal).

% etape(+Etape, +Appels, :Goal) : la même, chaque sortie de Goal ajoutant Appels (0 ou 1) au compte des appels de l'étape
etape(Etape, Appels, Goal) :-
    cle_etape(Etape, I), nb_getval(me_acc, C), arg(I, C, E),
    S = s(rien, dehors, Appels),
    setup_call_catcher_cleanup(sig_atomic(entrer(E, S)),
                               etape_suivie(E, S, Goal),
                               _Catcher,
                               sig_atomic(sortir(E, S))).

etape_suivie(E, S, Goal) :-
    call_cleanup(Goal, Det = vrai),
    sig_atomic(sortir(E, S)),
    (   Det == vrai -> true
    ;   true
    ;   sig_atomic(entrer(E, S)), fail
    ).

% l'écriture de la ligne : une sous-étape de la sélection, puis l'enregistrement du document qui vient d'être écrit
ecriture(Goal) :-
    etape(selection, mesure_etapes:etape(ecriture, Goal)),
    emettre_attente.

% entrer/2 et sortir/2 sont idempotents sur l'état de S : on n'entre que « dehors », on ne sort que « dedans »
entrer(E, S) :-
    (   arg(2, S, dedans) -> true
    ;   arg(5, E, P0), P is P0 + 1, nb_setarg(5, E, P),
        (   P0 =:= 0 -> instant(T), nb_setarg(1, S, T) ; true ),
        nb_setarg(2, S, dedans)
    ).
sortir(E, S) :-
    (   arg(2, S, dedans)
    ->  nb_setarg(2, S, dehors),
        arg(5, E, P0), P is P0 - 1, nb_setarg(5, E, P),
        (   P =:= 0
        ->  arg(1, S, i(C0, I0, M0)), instant(i(C1, I1, M1)),
            arg(1, E, Cc), arg(2, E, Ic), arg(3, E, Mc), arg(4, E, Ac),
            arg(3, S, N), Cc1 is Cc + (C1 - C0), Ic1 is Ic + (I1 - I0), Mc1 is Mc + (M1 - M0), Ac1 is Ac + N,
            nb_setarg(1, E, Cc1), nb_setarg(2, E, Ic1), nb_setarg(3, E, Mc1), nb_setarg(4, E, Ac1)
        ;   true
        )
    ;   true
    ).

% --- Le lot ------------------------------------------------------------------------------------------------------------------

% lot(+Mode, +Langue, +Ctx, -Code, :Goal) : l'enveloppe de lancer/4 : ouvre le fichier des mesures, appelle le lot, écrit lot_fin
lot(Mode, _, Ctx, _, Goal) :-
    destination(Dest),
    setup_call_cleanup(ouvrir_flux(Mode, Dest, Flux, Ferme),
                       lot_(Mode, Ctx, Goal, Flux),
                       fermer_flux(Ferme, Flux)).

ouvrir_flux(Mode, Dest, Flux, Ferme) :-
    (   Dest = fichier(F) -> Chemin = F
    ;   Mode = lot(_, S) -> file_name_extension(Racine, _, S), atom_concat(Racine, '.mesures_etapes.jsonl', Chemin)
    ;   Chemin = erreur
    ),
    (   Chemin == erreur -> Flux = user_error, Ferme = non
    ;   exists_file(Chemin)
    ->  throw(error(permission_error(create, file, Chemin),
                    context(mesure_etapes:ouvrir_flux/4, 'le fichier des mesures existe : supprimez-le ou changez de sortie (jamais écrasé en silence)')))
    ;   open(Chemin, write, Flux, [encoding(utf8)]), Ferme = oui
    ),
    nb_setval(me_flux, Flux).
fermer_flux(Ferme, Flux) :- nb_setval(me_flux, aucun), ( Ferme == oui -> close(Flux) ; true ).

lot_(Mode, Ctx, Goal, Flux) :-
    nb_setval(me_attente, aucune), remettre_cumul,
    instant(T0), memoire(Rss, Hwm), enfants_s(E0),
    mode_dit(Mode, MD),
    ( get_dict(raisonneur, Ctx, R) -> true ; R = inconnu ),
    current_prolog_flag(version, V), current_prolog_flag(cpu_count, Np),
    statistics(cputime, Cp0),
    emettre(Flux, _{type: lot_debut, mode: MD, raisonneur: R, swipl: V, cpu_count: Np, memoire_kb: _{rss: Rss, pic: Hwm},
                    cpu_processus_depuis_le_demarrage_s: Cp0}),
    nb_getval(me_prealable, Pre), forall(member(D, Pre), emettre(Flux, D)), nb_setval(me_prealable, []),
    (   catch(Goal, Ex, ( fin_du_lot(Flux, T0, E0, exception), throw(Ex) ))
    ->  fin_du_lot(Flux, T0, E0, ok)
    ;   fin_du_lot(Flux, T0, E0, echec), fail
    ).

mode_dit(lot(E, S), _{nature: lot, entree: E, sortie: S}) :- !.
mode_dit(texte(_), _{nature: texte}) :- !.
mode_dit(M, _) :- domain_error(mode_de_lancement, M).

fin_du_lot(Flux, T0, E0, Issue) :-
    T0 = i(C0, I0, M0), enfants_s(E1), Ce is E1 - E0,
    fin_du_lot_(Flux, C0, I0, M0, Ce, Issue).
fin_du_lot_(Flux, C0, I0, M0, Ce, Issue) :-
    emettre_attente,
    instant(i(C1, I1, M1)), memoire(Rss, Hwm),
    Cs is C1 - C0, Is is I1 - I0, Ms is M1 - M0, statistics(cputime, Cp),
    arr(Cs, Cs1), arr(Ms, Ms1), arr(Ce, Ce1), arr(Cp, Cp1),
    emettre(Flux, _{type: lot_fin, issue: Issue, cpu_s: Cs1, inferences: Is, mur_s: Ms1, cpu_enfants_s: Ce1,
                    cpu_processus_total_s: Cp1, memoire_kb: _{rss: Rss, pic: Hwm}}).

% chargement(+Ctx, +Langues, :Goal) : l'enveloppe de charger_chemin/2 (la base, K, l'index, la politique) : son coût, la mémoire au repos
% après chargement ; puis les enveloppes des étapes (le noyau est chargé)
chargement(_, _, Goal) :-
    instant(i(C0, I0, M0)), enfants_s(E0),
    nb_setval(me_en_chargement, vrai),
    call(Goal),
    nb_setval(me_en_chargement, faux),
    instant(i(C1, I1, M1)), enfants_s(E1), memoire(Rss, Hwm),
    installer_etapes,
    findall(S, ( absente(_, M:N/A), format(string(S), "~w:~w/~w", [M, N, A]) ), Abs0), sort(Abs0, Abs),
    Cs is C1 - C0, Is is I1 - I0, Ms is M1 - M0, Ce is E1 - E0,
    arr(Cs, Cs1), arr(Ms, Ms1), arr(Ce, Ce1),
    emettre_si_flux(_{type: chargement, cpu_s: Cs1, inferences: Is, mur_s: Ms1, cpu_enfants_s: Ce1,
                      memoire_kb: _{rss_au_repos: Rss, pic: Hwm}, etapes_absentes: Abs}).

% chargement_k(+Options, -KInfo, :Goal) : l'enveloppe de choisir_k/2 (le K est chargé avant le lot : executer/2) ; l'enregistrement est écrit au
% début du lot (le fichier n'est pas encore ouvert)
chargement_k(_, _, Goal) :-
    instant(i(C0, I0, M0)), enfants_s(E0),
    call(Goal),
    instant(i(C1, I1, M1)), enfants_s(E1), memoire(Rss, Hwm),
    Cs is C1 - C0, Is is I1 - I0, Ms is M1 - M0, Ce is E1 - E0,
    arr(Cs, Cs1), arr(Ms, Ms1), arr(Ce, Ce1),
    nb_getval(me_prealable, Pre),
    nb_setval(me_prealable, [_{type: chargement_k, cpu_s: Cs1, inferences: Is, mur_s: Ms1, cpu_enfants_s: Ce1,
                               memoire_kb: _{rss_au_repos: Rss, pic: Hwm}}|Pre]).

% analyseur(+Textes, +Langue, +Options, -Phrases, :Goal) : l'analyseur externe, par langue pour tout le lot
analyseur(Textes, Langue, _, _, Goal) :-
    instant(i(C0, I0, M0)), enfants_s(E0),
    catch(Goal, Ex, ( rapport_analyseur(Textes, Langue, C0, I0, M0, E0, exception), throw(Ex) )),
    rapport_analyseur(Textes, Langue, C0, I0, M0, E0, ok).
rapport_analyseur(Textes, Langue, C0, I0, M0, E0, Issue) :-
    instant(i(C1, I1, M1)), enfants_s(E1), length(Textes, N),
    Cs is C1 - C0, Is is I1 - I0, Ms is M1 - M0, Ce is E1 - E0,
    arr(Cs, Cs1), arr(Ms, Ms1), arr(Ce, Ce1),
    ( nb_getval(me_en_chargement, vrai) -> Phase = chargement ; Phase = lot ),
    emettre_si_flux(_{type: analyseur, phase: Phase, langue: Langue, textes: N, issue: Issue, cpu_prolog_s: Cs1, inferences: Is, mur_s: Ms1,
                      cpu_enfants_s: Ce1}).

% --- Le document --------------------------------------------------------------------------------------------------------------

% document(+Preparation, +Ctx, +Versions, +Item, -Ligne, :Goal) : l'enveloppe de une_ligne/5. Le cumul des étapes repart de zéro ; le total du
% document est celui de une_ligne/5 ; l'enregistrement est écrit quand la ligne l'a été (ecriture/1), pour que l'écriture y soit
document(_, _, _, Item, _, Goal) :-
    emettre_attente,
    remettre_cumul,
    instant(T0),
    call(Goal),
    instant(T1),
    identite(Item, Id, Langue),
    nb_setval(me_attente, doc(Id, Langue, T0, T1)).

identite(item(_, ok(Doc)), Id, Langue) :- !,
    ( get_dict(id, Doc, Id0) -> Id = Id0 ; Id = null ), ( get_dict(langue, Doc, L0) -> Langue = L0 ; Langue = null ).
identite(item(_, erreur(Id, _, _, _)), Id, null) :- !.
identite(Item, _, _) :- domain_error(item_de_document, Item).

emettre_attente :-
    nb_getval(me_attente, A),
    (   A = doc(Id, Langue, i(C0, I0, M0), i(C1, I1, M1))
    ->  nb_setval(me_attente, aucune),
        nb_getval(me_acc, Acc),
        stats(Acc, lecteur, Sl), stats(Acc, noyau, Sn), stats(Acc, selection, Ss),
        stats(Acc, indexation, Si), stats(Acc, raisonnement, Sr), stats(Acc, verification, Sv), stats(Acc, ecriture, Se),
        % le total : une_ligne/5 plus l'écriture de la ligne
        Cs is (C1 - C0) + Se.cpu_s, Is is (I1 - I0) + Se.inferences, Ms is (M1 - M0) + Se.mur_s,
        Hc is Cs - Sl.cpu_s - Sn.cpu_s - Ss.cpu_s, Hi is Is - Sl.inferences - Sn.inferences - Ss.inferences,
        Hm is Ms - Sl.mur_s - Sn.mur_s - Ss.mur_s,
        arr(Cs, Cs1), arr(Ms, Ms1), arr(Hc, Hc1), arr(Hm, Hm1),
        emettre_si_flux(_{type: document, id: Id, langue: Langue, cpu_s: Cs1, inferences: Is, mur_s: Ms1,
                          etapes: _{lecteur: Sl, noyau: Sn, selection: Ss},
                          sous_etapes: _{indexation: Si, raisonnement: Sr, verification: Sv, ecriture: Se},
                          hors_etapes: _{cpu_s: Hc1, inferences: Hi, mur_s: Hm1}})
    ;   true
    ).

stats(Acc, Etape, _{cpu_s: C, inferences: I, mur_s: M, appels: A}) :-
    cle_etape(Etape, K), arg(K, Acc, e(C0, I, M0, A, _)), arr(C0, C), arr(M0, M).

arr(X, Y) :- Y is round(X * 1000000) / 1000000.

% --- Les sorties et les lectures du système -------------------------------------------------------------------------------------

emettre(Flux, Dict) :- json_fixe_ecrire(Flux, Dict, [width(0)]), nl(Flux), flush_output(Flux).
emettre_si_flux(Dict) :- nb_getval(me_flux, F), ( F == aucun -> true ; emettre(F, Dict) ).

% memoire(-RssKo, -PicKo) : /proc/self/status (VmRSS, VmHWM) ; une plate-forme sans /proc est une erreur : aucune mesure inventée
memoire(Rss, Hwm) :-
    read_file_to_string('/proc/self/status', S, []), split_string(S, "\n", "", Ls),
    champ_ko(Ls, "VmRSS:", Rss), champ_ko(Ls, "VmHWM:", Hwm).
champ_ko(Ls, Prefixe, V) :-
    (   member(L, Ls), string_concat(Prefixe, R, L)
    ->  split_string(R, "", " \tkB", [N]), number_string(V, N)
    ;   existence_error(champ_de_proc_status, Prefixe)
    ).

% enfants_s(-Secondes) : le temps processeur (utilisateur + système) des processus enfants terminés et attendus (l'analyseur externe) :
% cutime et cstime de /proc/self/stat, en ticks de 1/100 s (USER_HZ de Linux)
enfants_s(S) :-
    read_file_to_string('/proc/self/stat', Txt, []),
    sub_string(Txt, Avant, 1, _, ")"), \+ ( sub_string(Txt, A2, 1, _, ")"), A2 > Avant ), !,
    Apres is Avant + 2, sub_string(Txt, Apres, _, 0, Reste),
    split_string(Reste, " ", " \n", Champs),
    nth1(14, Champs, CU), nth1(15, Champs, CS),      % champs 16 et 17 de proc(5), le premier de Reste étant le champ 3
    number_string(U, CU), number_string(Sy, CS),
    S is (U + Sy) / 100.
