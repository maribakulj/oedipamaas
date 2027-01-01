:- encoding(utf8).
/*  Univers U-K du banc comparatif (BANC_COMPARATIF_CODAGE_LIBRE.md, § 2.7 ; FORMAT_SORTIE.md : `univers_k.txt`) : les notations pour lesquelles le K employé a une requête
    compilée dans `requetes_index` de sa base.

    DÉFINITION (lecture de la spécification ; le protocole ne l'écrit pas plus précisément) : une notation est dans U-K si `requetes_index:requete_compilee/8`
    porte, pour au moins une langue, une requête de statut `compilee` ou `partielle` : ce sont exactement les requêtes que le moteur essaie (codage.pl : candidates/5,
    indexer/0 : `memberchk(St, [compilee, partielle])`). Une notation de statut `non_prise_en_charge` (suffisante `aucune` : rubriques) n'a pas de requête compilée. Les fichiers
    par langue (U-K en, U-K fr) et les comptes par statut sont écrits à part ; l'union est `univers_k.txt`. U-K n'est pas restreint à U-tout : les comptes disent
    combien de ses notations contiennent « + » ou « ( ».
    LECTURE LARGE ET LECTURE STRICTE : le § 2.7 dit « requête compilée » ; la lecture retenue pour univers_k.txt est large (`compilee` OU `partielle`), la lecture
    stricte (statut `compilee` seul) est écrite à part dans univers_k_compilee.txt ; les deux comptes sont dans univers_k.comptes.json (`univers_k` et
    `univers_k_compilee_seul`) et l'orchestrateur rapporte les deux. Les requêtes de statut `invalide` ne sont dans aucun des deux univers : leur compte
    (faits et notations) est dans les comptes (`requetes_invalides`, `par_statut_union.invalide`), pour que leur exclusion soit visible.

    JUSTIFICATION DU LANGAGE (docs/ARCHITECTURE_LANGAGES.md, § 5 ; protocole du banc, § 9.1) : Prolog, il lit l'index des requêtes compilées de la base.

        swipl outils/comparaisons/lancer_univers_k.pl -- --base=DOSSIER_BASE --sortie=DOSSIER_SORTIE [--univers-tout=FICHIER]

    DOSSIER_BASE : la base du K employé (contient requetes_index.pl ou .qlf). Écrit univers_k.txt (compilee ou partielle), univers_k_compilee.txt (compilee seul),
    univers_k_en.txt, univers_k_fr.txt, univers_k.comptes.json.
    Un U-K vide est une erreur.  */
:- module(univers_k, [ univers_k/3, notations_avec_requete/3, ecrire_univers_k/3, charger_index/1 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(library(option)).
:- use_module(library(json)).
:- use_module(library(readutil)).

% (le lanceur en ligne de commande est lancer_univers_k.pl : un module chargé par un test ne doit pas lancer de programme principal)
% charger_index(+Base) : charge requetes_index (qlf ou pl) de la base ; absent : existence_error
charger_index(Base) :-
    atom_concat(Base, '/requetes_index', F),
    (   ( exists_file(F), true ; atom_concat(F, '.pl', FP), exists_file(FP) ; atom_concat(F, '.qlf', FQ), exists_file(FQ) ) -> true
    ;   existence_error(file, F) ),
    load_files(F, [if(true)]).

% univers_k(+Langue|toutes, +Statuts, -Notations) : les notations (atomes), triées par points de code
univers_k(Langue, Statuts, Notations) :-
    notations_avec_requete(Langue, Statuts, Notations).

notations_avec_requete(Langue, Statuts, Notations) :-
    (   Langue == toutes -> true ; must_be(oneof([en, fr]), Langue) ),
    must_be(list(oneof([compilee, partielle, non_prise_en_charge, invalide])), Statuts),
    findall(N, ( requetes_index:requete_compilee(N, L, _, _, _, St, _, _), ( Langue == toutes ; L == Langue ), memberchk(St, Statuts) ), Ns0),
    sort(Ns0, Ns1),
    trier_codes(Ns1, Notations).

trier_codes(As, Tries) :-
    findall(Co-A, ( member(A, As), atom_codes(A, Co) ), Ps), msort(Ps, Ss), pairs_values_(Ss, Tries).
pairs_values_([], []).
pairs_values_([_-V|T], [V|Vs]) :- pairs_values_(T, Vs).

ecrire_univers_k(Dir, UnivTout, Comptes) :-
    make_directory_path(Dir),
    St = [compilee, partielle],
    notations_avec_requete(toutes, St, Tous), notations_avec_requete(en, St, En), notations_avec_requete(fr, St, Fr),
    (   Tous == [] -> domain_error(univers_k_non_vide, Dir) ; true ),
    notations_avec_requete(toutes, [compilee], Stricte), length(Stricte, NStricte),
    (   Stricte == [] -> domain_error(univers_k_compilee_non_vide, Dir) ; true ),
    ecrire_liste(Dir, 'univers_k.txt', Tous), ecrire_liste(Dir, 'univers_k_compilee.txt', Stricte),
    ecrire_liste(Dir, 'univers_k_en.txt', En), ecrire_liste(Dir, 'univers_k_fr.txt', Fr),
    Statuts = [compilee, partielle, non_prise_en_charge, invalide],
    findall(S-N, ( member(S, Statuts), notations_avec_requete(toutes, [S], Ns), length(Ns, N) ), PS),
    findall(L-S-N, ( member(L, [en, fr]), member(S, Statuts), notations_avec_requete(L, [S], Ns), length(Ns, N) ), PLS),
    findall(S-N, ( member(S, Statuts), aggregate_all(count, requetes_index:requete_compilee(_, _, _, _, _, S, _, _), N) ), Faits0),
    dict_pairs(Faits, c, Faits0), get_dict(invalide, Faits, NInvalides),
    aggregate_all(count, requetes_index:requete_compilee(_, _, _, _, _, _, _, _), NFaits),
    aggregate_all(count, ( requetes_index:requete_compilee(_, _, _, _, _, S0, _, _), \+ memberchk(S0, Statuts) ), NStatutInconnu),
    (   NStatutInconnu =:= 0 -> true ; domain_error(statuts_de_requete_connus, NStatutInconnu) ),
    findall(K-V, ( member(L-S-V, PLS), format(atom(K), "~w_~w", [L, S]) ), KVL), dict_pairs(ParLangueStatut, c, KVL),
    dict_pairs(ParStatut, c, PS),
    aggregate_all(count, ( member(N, Tous), once(( sub_atom(N, _, _, _, '+') ; sub_atom(N, _, _, _, '(') )) ), NCle),
    length(Tous, NT), length(En, NEn), length(Fr, NFr),
    ( UnivTout == aucun -> HorsTout = null ; hors_univers_tout(UnivTout, Tous, HorsTout) ),
    sans_requete_dans_les_deux_langues(Tous, En, Fr, Seul),
    Comptes = _{univers_k: NT, univers_k_compilee_seul: NStricte, requetes_invalides: NInvalides, faits_par_statut: Faits, faits: NFaits,
                en: NEn, fr: NFr, seulement_en: Seul.en, seulement_fr: Seul.fr, par_statut_union: ParStatut, par_langue_et_statut: ParLangueStatut,
                contenant_plus_ou_parenthese: NCle, hors_univers_tout: HorsTout, definition: "statut compilee ou partielle dans requetes_index, au moins une langue",
                definition_stricte: "statut compilee dans requetes_index, au moins une langue (univers_k_compilee.txt)"},
    atomic_list_concat([Dir, '/univers_k.comptes.json'], FC),
    setup_call_cleanup(open(FC, write, S1, [encoding(utf8)]), ( json_write_dict(S1, Comptes, [width(0)]), nl(S1) ), close(S1)).

sans_requete_dans_les_deux_langues(Tous, En, Fr, _{en: NSE, fr: NSF}) :-
    subtract(Tous, Fr, SE), subtract(Tous, En, SF), length(SE, NSE), length(SF, NSF).

hors_univers_tout(F, Tous, N) :-
    read_file_to_string(F, Str, [encoding(utf8)]), split_string(Str, "\n", "", Ls0), exclude(==(""), Ls0, Ls),
    findall(A, ( member(L, Ls), atom_string(A, L) ), Ats), sort(Ats, Set),
    exclude({Set}/[X]>>ord_memberchk(X, Set), Tous, Hors), length(Hors, N).

ecrire_liste(Dir, Nom, Notations) :-
    atomic_list_concat([Dir, '/', Nom], F),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]), forall(member(N, Notations), format(S, "~w~n", [N])), close(S)).
