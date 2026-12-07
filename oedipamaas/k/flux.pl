:- encoding(utf8).
/*  K1, la lecture par flux, durcie (docs/SPECIFICATION_K.md, § 6.3 ; INV-R2, INV-R3).

    - Une source se lit en flux : un fichier simple (`fichier(F)`), un .bz2 (`bz2(F)`, par `bzcat`) ou un membre d'une
      archive zip (`zip(Archive, Membre)`, par `unzip -p`). Rien n'est décompressé sur disque.
    - L'empreinte sha256 est calculée sur les octets effectivement lus : un fil lit le fichier par blocs, les passe à
      l'empreinte et les écrit dans le sous-processus qui les décode (INV-R2). Pour une archive zip, que `unzip` lit par
      accès direct, l'empreinte d'un membre est celle de ses octets décompressés tels que lus ; celle de l'archive est
      calculée à part par le lecteur de l'archive, avant et après toutes les lectures, et les deux doivent être égales
      (limite déclarée, rapport.txt). Un même fichier lu plusieurs fois (passages) doit donner la même empreinte à
      chaque passage, sinon la lecture échoue (INV-R2).
    - Tout message d'erreur ou d'avertissement émis pendant une lecture (syntaxe, octet UTF-8 invalide) est rattaché au
      fichier lu, puis fait échouer la lecture (INV-R3, code de sortie 2). Le résultat ne dépend pas de la locale :
      l'encodage (utf8) est déclaré sur chaque flux, et les fins de ligne sont LF ou CRLF (un CR suivi de LF appartient
      à la fin de ligne ; tout autre CR reste un caractère de la forme, de contrôle : INV-N3).
    - Un ensemble attendu vide (un fichier sans ligne) est une violation primaire INV-E1, notée (violations_notees/1) et
      rapportée par le constructeur ; la lecture continue.
    - Un sous-processus qui sort avec un code non nul (fichier tronqué, bz2 corrompu) fait échouer la lecture.

    Les erreurs sont `error(k_lecture(Regle, Detail), _)` ; construire.pl les traduit en code 2.  */
:- module(k_flux, [ lire_flux/3,            % +Spec, +Options, :Pred         call(Pred, Flux), puis contrôles
                    lire_lignes/3,          % +Spec, +Options, :Pred         call(Pred, NumeroLigne, Chaine)
                    empreinte_fichier/2,    % +Chemin, -Sha256Hex
                    fichiers_lus/1,         % -[fichier_lu(Nom, Sha256, Octets)]
                    oublier_fichiers_lus/0,
                    enregistrer_fichier_lu/3,   % +Nom, +Sha256, +Octets
                    retirer_fichier_lu/1,       % +Nom  (un fichier relu pour vérification, hors de l'inventaire des fichiers lus)
                    erreur_lecture/3,       % +Regle, +Fichier, +Detail   (lève)
                    exiger_non_vide/3,      % +Regle, +Nom, +Nombre       (INV-E1 : note une violation, ne lève pas)
                    violations_notees/1,    % -[violation(Regle, primaire, Objet, Detail)]
                    noter_violation/1,      % +Violation
                    compter/1, compter/2, compte/2, comptes/1, raz_comptes/0, restaurer_comptes/1
                  ]).
:- encoding(utf8).
:- use_module(library(process)).
:- use_module(library(crypto)).
:- use_module(library(readutil)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(library(option)).
:- use_module(library(thread)).

:- meta_predicate lire_flux(+, +, 1), lire_lignes(+, +, 2).

:- dynamic fichier_lu_/3, contexte_actif/1, message_vu/2, violation_notee_/1.
:- thread_local compte_/2.

erreur_lecture(Regle, Fichier, Detail) :- throw(error(k_lecture(Regle, fichier(Fichier), Detail), _)).

% INV-E1 : un ensemble attendu non vide qui est vide est une violation primaire (code 1), jamais un code 0 avec une
% sortie vide : elle est notée ici et rapportée par le constructeur.
exiger_non_vide(Regle, Nom, N) :-
    (   N > 0 -> true
    ;   noter_violation(violation(Regle, primaire, ensemble(Nom), ensemble_attendu_vide))
    ).
noter_violation(V) :- ( violation_notee_(V) -> true ; assertz(violation_notee_(V)) ).
violations_notees(L) :- findall(V, violation_notee_(V), L0), sort(L0, L).

% --- les comptes (rapportés, jamais silencieux) ---------------------------------------------------------------------
compter(C) :- compter(C, 1).
compter(C, D) :- ( retract(compte_(C, N0)) -> true ; N0 = 0 ), N is N0 + D, assertz(compte_(C, N)).
compte(C, N) :- ( compte_(C, N0) -> N = N0 ; N = 0 ).
comptes(L) :- findall(C-N, compte_(C, N), L0), sort(L0, L).
raz_comptes :- retractall(compte_(_, _)), retractall(violation_notee_(_)).
% les comptes tels qu'ils étaient (une lecture à blanc, perimetre_graines.pl, ne double pas ceux de la lecture qui suit) ; les violations notées restent
restaurer_comptes(Cs) :- retractall(compte_(_, _)), forall(member(C-N, Cs), assertz(compte_(C, N))).

% --- les messages ---------------------------------------------------------------------------------------------------
% Pendant une lecture, tout message de gravité error ou warning est retenu avec le nom du fichier lu et n'est pas
% imprimé : la lecture échouera à la fin (INV-R3). Hors lecture, le hook échoue : le message suit son cours.
:- multifile user:message_hook/3.
:- dynamic user:message_hook/3.
user:message_hook(Term, Kind, Lines) :-
    memberchk(Kind, [error, warning]),
    contexte_actif(Nom), !,
    k_flux:retenir_message(Nom, Term, Lines).

retenir_message(Nom, Term, Lines) :-
    catch(with_output_to(string(S), print_message_lines(current_output, '', Lines)), _, S = "(message illisible)"),
    (   Term = error(syntax_error(_), _) -> T = syntaxe ; T = message ),
    with_mutex(k_flux_messages, assertz(message_vu(Nom, T-S))).

% --- l'empreinte ----------------------------------------------------------------------------------------------------
empreinte_fichier(Chemin, Hex) :-
    crypto_context_new(C0, [algorithm(sha256), encoding(octet)]),
    setup_call_cleanup(open(Chemin, read, S, [type(binary)]), hacher(S, C0, C, 0, _), close(S)),
    crypto_context_hash(C, Hex).

% (un ramasse-miettes tous les 16 Mo lus : chaque bloc lu laisse sa liste de codes dans la pile, et sur un fichier de plus d'un Go la
% pile, à sa taille maximale, déborde sans que le ramasse-miettes automatique soit passé)
hacher(S, C0, C, N0, N) :-
    read_pending_codes(S, Cs, []),
    (   Cs == [] -> ( at_end_of_stream(S) -> C = C0, N = N0 ; hacher(S, C0, C, N0, N) )
    ;   length(Cs, L), N1 is N0 + L, crypto_data_context(Cs, C0, C1),
        (   N1 // 16777216 =\= N0 // 16777216 -> garbage_collect ; true ),
        hacher(S, C1, C, N1, N)
    ).

% --- les sources ----------------------------------------------------------------------------------------------------
exiger_fichier(F) :-
    (   exists_file(F) -> true ; throw(error(k_lecture('INV-R3', fichier(F), 'fichier introuvable'), _)) ).

nom_source(fichier(F), F). nom_source(bz2(F), F). nom_source(zip(Z, M), N) :- format(atom(N), '~w!~w', [Z, M]).

% Le fil de lecture : lit un flux d'octets par blocs, hache ce qu'il lit et le pousse dans le sous-processus décodeur
% (`cat` ou `bzcat`). L'empreinte est donc celle des octets effectivement donnés au décodeur.
alimenter_chemin(Chemin, Entree) :-
    catch(open(Chemin, read, S, [type(binary)]), E, ( catch(close(Entree), _, true), thread_exit(erreur(E)) )),
    alimenter_flux(S, Entree).

alimenter_flux(S, Entree) :-
    catch(( crypto_context_new(C0, [algorithm(sha256), encoding(octet)]),
            pousser(S, Entree, C0, C, 0, N),
            crypto_context_hash(C, Hex),
            R = ok(Hex, N) ),
          E, R = erreur(E)),
    catch(close(S), _, true),
    catch(close(Entree), _, true),
    thread_exit(R).

pousser(S, Sortie, C0, C, N0, N) :-
    read_pending_codes(S, Cs, []),
    (   Cs == [] -> ( at_end_of_stream(S) -> C = C0, N = N0 ; pousser(S, Sortie, C0, C, N0, N) )
    ;   length(Cs, L), N1 is N0 + L, crypto_data_context(Cs, C0, C1),
        catch(format(Sortie, '~s', [Cs]), _, true),      % le décodeur a pu s'arrêter avant : son code de sortie le dira
        pousser(S, Sortie, C1, C, N1, N)
    ).

%!  lire_flux(+Spec, +Options, :Pred)
%   Appelle call(Pred, Flux) sur le flux décodé (utf8), qu'il lit jusqu'à la fin, puis contrôle : code de sortie du
%   sous-processus, messages (INV-R3), enregistre l'empreinte (INV-R2). Option : encodage(utf8) (déclaré).
lire_flux(Spec, Opts, Pred) :-
    nom_source(Spec, Nom),
    option(encodage(Enc), Opts, utf8),
    retractall(message_vu(Nom, _)),
    setup_call_cleanup(assertz(contexte_actif(Nom), Ref),
                       lire_flux_(Spec, Nom, Enc, Pred),
                       erase(Ref)),
    controler_messages(Nom).

lire_flux_(zip(Zip, Membre), Nom, Enc, Pred) :- !,
    exiger_fichier(Zip),
    process_create(path(unzip), ['-p', Zip, Membre], [stdout(pipe(Src, [type(binary)])), stderr(null), process(PidU)]),
    process_create(path(cat), [], [stdin(pipe(In, [type(binary)])), stdout(pipe(Out, [encoding(Enc)])), stderr(null),
                                   process(Pid)]),
    thread_create(alimenter_flux(Src, In), Fil, []),
    catch(appeler(Pred, Out, Nom, Pid, cat), E, ( process_kill(PidU), thread_join(Fil, _), throw(E) )),
    thread_join(Fil, Statut),
    process_wait(PidU, StU),
    (   StU == exit(0) -> true ; erreur_lecture('INV-R3', Nom, sortie(unzip, StU)) ),
    (   Statut = exited(ok(Hex, N)) -> true ; erreur_lecture('INV-R2', Nom, empreinte_impossible(Statut)) ),
    enregistrer_passe(Nom, Hex, N).
lire_flux_(Spec, Nom, Enc, Pred) :-
    arg(1, Spec, Chemin), exiger_fichier(Chemin),
    ( Spec = bz2(_) -> Exe = bzcat ; Exe = cat ),
    process_create(path(Exe), [],
                   [stdin(pipe(In, [type(binary)])), stdout(pipe(Out, [encoding(Enc)])), stderr(null), process(Pid)]),
    thread_create(alimenter_chemin(Chemin, In), Fil, []),
    catch(appeler(Pred, Out, Nom, Pid, Exe), E, ( thread_join(Fil, _), throw(E) )),
    thread_join(Fil, Statut),
    (   Statut = exited(ok(Hex, N)) -> true ; erreur_lecture('INV-R2', Nom, empreinte_impossible(Statut)) ),
    enregistrer_passe(Nom, Hex, N).

appeler(Pred, Out, Nom, Pid, Exe) :-
    (   catch(call(Pred, Out), E, ( catch(close(Out), _, true), process_kill(Pid), process_wait(Pid, _), throw(E) ))
    ->  true
    ;   catch(close(Out), _, true), process_kill(Pid), process_wait(Pid, _),
        erreur_lecture('INV-R3', Nom, 'le lecteur a échoué')
    ),
    close(Out),
    process_wait(Pid, Status),
    (   Status == exit(0) -> true
    ;   erreur_lecture('INV-R3', Nom, sortie(Exe, Status))
    ).

controler_messages(Nom) :-
    findall(S, message_vu(Nom, _-S), Ms),
    retractall(message_vu(Nom, _)),
    (   Ms == [] -> true
    ;   Ms = [Premier|_], length(Ms, N), erreur_lecture('INV-R3', Nom, messages(N, Premier))
    ).

enregistrer_fichier_lu(Nom, H, N) :- enregistrer_passe(Nom, H, N).

% un même fichier lu plusieurs fois doit donner les mêmes octets à chaque passage (INV-R2)
enregistrer_passe(Nom, H, N) :-
    (   fichier_lu_(Nom, H0, _)
    ->  (   H0 == H -> true
        ;   erreur_lecture('INV-R2', Nom, passages_differents(H0, H))
        )
    ;   assertz(fichier_lu_(Nom, H, N))
    ).
fichiers_lus(L) :- findall(fichier_lu(N, H, O), fichier_lu_(N, H, O), L0), sort(L0, L).
oublier_fichiers_lus :- retractall(fichier_lu_(_, _, _)).
retirer_fichier_lu(Nom) :- retractall(fichier_lu_(Nom, _, _)).

%!  lire_lignes(+Spec, +Options, :Pred)
%   Pred(NumeroLigne, Chaine) pour chaque ligne. Les fins de ligne sont LF et CRLF : un CR immédiatement suivi de LF
%   appartient à la fin de ligne ; tout autre CR reste un caractère du champ (de contrôle, INV-N3). U+0085, U+2028 et
%   U+2029 sont des caractères. Une dernière ligne sans fin de ligne est un fichier tronqué (INV-R3). Un fichier sans
%   ligne est une violation INV-E1 (code 1) sauf option vide_permis(true).
lire_lignes(Spec, Opts, Pred) :-
    nom_source(Spec, Nom),
    nb_setval(k_flux_lignes, 0), nb_setval(k_flux_tronque, non),
    lire_flux(Spec, Opts, lignes(Pred)),
    nb_getval(k_flux_lignes, N), nb_getval(k_flux_tronque, T),
    (   T == oui
    ->  throw(error(k_lecture('INV-R3', fichier(Nom), 'dernière ligne sans fin de ligne : fichier tronqué'), _))
    ;   N =:= 0, \+ option(vide_permis(true), Opts)
    ->  noter_violation(violation('INV-E1', primaire, fichier(Nom), aucune_ligne_lue))
    ;   true
    ).

:- meta_predicate lignes(2, +).
lignes(Pred, S) :- lignes_(S, 1, Pred).
lignes_(S, N0, Pred) :-
    read_string(S, "\n", "", Sep, Str),
    (   Sep == -1
    ->  N is N0 - 1, nb_setval(k_flux_lignes, N),
        (   Str == "" -> true ; nb_setval(k_flux_tronque, oui) )
    ;   ( sub_string(Str, B, 1, 0, "\r") -> sub_string(Str, 0, B, _, Ligne) ; Ligne = Str ),
        call(Pred, N0, Ligne), N1 is N0 + 1, lignes_(S, N1, Pred)
    ).
