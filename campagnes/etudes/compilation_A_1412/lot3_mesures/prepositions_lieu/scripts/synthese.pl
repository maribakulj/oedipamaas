% Synthèse de la mesure (lot 3, prépositions de lieu) : lit atomes.tsv et gerondif.tsv, écrit les TSV et comptes.txt dans le dossier donné.
% Lecture seule de l'index ; aucun K Iconclass.
:- encoding(utf8).
:- consult(charge).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(aggregate)).
:- use_module(library(pairs)).
:- use_module(library(readutil)).
:- dynamic a/11, compl/6.
:- initialization(main, main).

main :-
    current_prolog_flag(argv, [Dossier]),
    must_be(atom, Dossier),
    directory_file_path(Dossier, 'atomes.tsv', FA), lire_atomes(FA),
    aggregate_all(count, a(_,_,_,_,_,_,_,_,_,_,_), NA), ( NA > 0 -> true ; throw(error(existence_error(atomes, FA), _)) ),
    charger,
    load_files('/home/user/scratch/prolog-engineer_lot2/base_apres/requetes_index.pl', [silent(true)]),
    ouvrir(Dossier, 'comptes.txt', Out),
    comptes_generaux(Out),
    comptes_par_prep(Dossier),
    lignes_compilee(Dossier, Out),
    v2(Dossier, Out),
    soeurs(Dossier, Out),
    soeurs_parent(Dossier, Out),
    close(Out).

ouvrir(D, F, Out) :- directory_file_path(D, F, P), open(P, write, Out, [encoding(utf8)]).

lire_atomes(F) :-
    read_file_to_string(F, S, [encoding(utf8)]),
    split_string(S, "\n", "", [_|Ls]),
    forall(( member(L, Ls), L \== "" ),
           ( split_string(L, "\t", "", Cs), maplist([C, A]>>atom_string(A, C), Cs, [N,La,St,Ro,Le,Fo,Lo,Me,G1,G2,V,X]),
             assertz(a(N,La,St,Ro,Le,Fo,Me,G1,G2,V,X)), assertz(compl(N,La,Ro,V,X,Lo)) )).

% --- 1. comptes ----------------------------------------------------------------------------------------------------------
lignes_de(Ro, St, Ls) :- findall(N-L, a(N,L,St,Ro,_,_,_,_,_,_,_), Ls0), sort(Ls0, Ls).

comptes_generaux(Out) :-
    format(Out, "# Comptes généraux (lignes distinctes N-langue ; un atome role(_, R, _) par complément)~n", []),
    forall(member(St, [compilee, partielle, non_prise_en_charge]),
      ( aggregate_all(count, requetes_index:requete_compilee(_,_,_,requete(_,_),_,St,_,_), Tot),
        forall(member(Ro, [lieu, instrument]),
          ( lignes_de(Ro, St, Ls), length(Ls, NL),
            aggregate_all(count, a(_,_,St,Ro,_,_,_,_,_,_,_), NAt),
            aggregate_all(count, a(_,_,St,Ro,_,_,direct,_,_,_,_), ND),
            aggregate_all(count, a(_,_,St,Ro,_,_,ancetre,_,_,_,_), NAn),
            aggregate_all(count, a(_,_,St,Ro,_,_,relatif,_,_,_,_), NR),
            aggregate_all(count, a(_,_,St,Ro,_,_,sans_position,_,_,_,_), NSP),
            aggregate_all(count, a(_,_,St,Ro,_,_,non_resolue,_,_,_,_), NNR),
            format(Out, "statut=~w (~d lignes avec requête) role=~w : ~d lignes, ~d atomes ; préposition retrouvée : direct ~d, ancêtre ~d, relatif ~d ; NON retrouvée : sans_position (variable d'aspect) ~d, non_resolue ~d~n",
                   [St, Tot, Ro, NL, NAt, ND, NAn, NR, NSP, NNR]) )))).

comptes_par_prep(Dossier) :-
    ouvrir(Dossier, 'comptes_par_preposition.tsv', O),
    format(O, "role\tprep\tclasse\tlangue\tstatut\tatomes\tlignes\tatomes_non_gardees_nulle_part\tatomes_non_gardees_sur_ce_complement~n", []),
    findall(Ro-Pr-La-St, a(_,La,St,Ro,Pr,_,_,_,_,_,_), Ks0), sort(Ks0, Ks),
    forall(member(Ro-Pr-La-St, Ks),
      ( aggregate_all(count, a(_,La,St,Ro,Pr,_,_,_,_,_,_), NAt),
        findall(N, a(N,La,St,Ro,Pr,_,_,_,_,_,_), Ns0), sort(Ns0, Ns), length(Ns, NL),
        aggregate_all(count, a(_,La,St,Ro,Pr,_,_,_,non,_,_), NG1),
        aggregate_all(count, a(_,La,St,Ro,Pr,_,_,non,_,_,_), NG2),
        classe_de(Ro, Pr, Cl),
        format(O, "~w\t~w\t~w\t~w\t~w\t~d\t~d\t~d\t~d~n", [Ro, Pr, Cl, La, St, NAt, NL, NG1, NG2]) )),
    close(O).

% classement PROPOSÉ (non tranché ; la propriétaire décide) : générique = lieu sans orientation ni contact ; topologique = contact, support ; spécifique = position relative
classe_prep(instrument, '-', non_retrouvee) :- !.
classe_prep(instrument, _, instrument) :- !.
classe_prep(lieu, '-', non_retrouvee) :- !.
classe_prep(lieu, P, generique) :- memberchk(P, [dans, in, at]), !.
classe_prep(lieu, P, topologique) :- memberchk(P, [sur, on]), !.
classe_prep(lieu, P, specifique) :- memberchk(P, [devant, derrière, sous, près, before, behind, under, near, beside]), !.
classe_prep(lieu, _, autre).

classe_de(Ro, Pr, C) :- classe_prep(Ro, Pr, C0), !, C = C0.

% --- 2. lignes compilee ---------------------------------------------------------------------------------------------------
texte_de(N, L, T, Masque) :-
    fidelite:lecture_de_la_ligne(N, L, Ts),
    findall(F1, ( member(t(_,_,F,Le,_,_,D), Ts),
                  ( Masque == oui, D = case, ( interpretation:lieu_case(Le) ; interpretation:instrument_case(Le) ) -> F1 = '<P>' ; F1 = F ) ), Fs),
    atomic_list_concat(Fs, ' ', T).

lignes_compilee(Dossier, Out) :-
    ouvrir(Dossier, 'lignes_compilee_lieu_instrument.tsv', O),
    format(O, "N\tlangue\trole\tprepositions\tcomplements\tcomplements_non_spatiaux_main\tnb_atomes\tgardee_meme_complement\tgardee_ailleurs\tV1_strict\tV1_meme_complement\tclasse\ttexte~n", []),
    findall(Ro-N-La, a(N,La,compilee,Ro,_,_,_,_,_,_,_), Ks0), sort(Ks0, Ks),
    forall(member(Ro-N-La, Ks),
      ( findall(Pr-G1-G2, a(N,La,compilee,Ro,Pr,_,_,G1,G2,_,_), Ps),
        findall(Pr, member(Pr-_-_, Ps), Prs0), sort(Prs0, Prs), atomic_list_concat(Prs, ',', PrT),
        length(Ps, NAt),
        ( member(_-oui-_, Ps) -> GM = oui ; GM = non ),
        ( member(_-_-oui, Ps) -> GA = oui ; GA = non ),
        ( member(Pr-_-non, Ps), Pr \== '-' -> V1s = oui ; V1s = non ),
        ( member(Pr-non-_, Ps), Pr \== '-' -> V1c = oui ; V1c = non ),
        findall(C, ( member(Pr-_-_, Ps), classe_de(Ro, Pr, C) ), Cs0), sort(Cs0, Cs), atomic_list_concat(Cs, ',', CT),
        texte_de(N, La, Tx, non),
        findall(C, compl(N, La, Ro, _, _, C), Cl0), sort(Cl0, Cl), atomic_list_concat(Cl, ',', ClT),
        include(non_spatial(La), Cl, NS), atomic_list_concat(NS, ',', NST),
        format(O, "~w\t~w\t~w\t~w\t~w\t~w\t~d\t~w\t~w\t~w\t~w\t~w\t~w~n", [N, La, Ro, PrT, ClT, NST, NAt, GM, GA, V1s, V1c, CT, Tx]) )),
    close(O),
    % comptes V1 (lignes compilee)
    format(Out, "~n# V1 : relation_generalisee(Prep, Role) fait passer la ligne en partielle~n", []),
    forall(member(Var-Pos, [strict-9, meme_complement-8]),
      ( findall(N-La, ( a(N,La,compilee,lieu,Pr,_,_,G1,G2,_,_), Pr \== '-', ( Pos == 9 -> G2 = non ; G1 = non ) ), L1_0), sort(L1_0, L1),
        findall(N-La, ( a(N,La,compilee,instrument,Pr,_,_,G1,G2,_,_), Pr \== '-', ( Pos == 9 -> G2 = non ; G1 = non ) ), L2_0), sort(L2_0, L2),
        union(L1, L2, U), intersection(L1, L2, I),
        length(L1, N1), length(L2, N2), length(U, NU), length(I, NI),
        lignes_de(lieu, compilee, Tl), length(Tl, NTl), lignes_de(instrument, compilee, Ti), length(Ti, NTi),
        union(Tl, Ti, TU), length(TU, NTU), aggregate_all(count, requetes_index:requete_compilee(_,_,_,requete(_,_),_,compilee,_,_), NC),
        NNC is NC - NU,
        format(Out, "préposition tenue pour gardée = ~w : lieu seul −~d compilee (sur ~d lignes compilee avec role lieu) ; instrument seul −~d (sur ~d) ; les deux ensemble −~d (intersection ~d ; ~d lignes compilee avec l'un ou l'autre) ; compilee ~d -> ~d~n",
               [Var, N1, NTl, N2, NTi, NU, NI, NTU, NC, NNC]) )),
    % par classe
    format(Out, "~n# lignes compilee à role lieu par classe de préposition (une ligne compte dans chaque classe qu'elle contient)~n", []),
    forall(member(Cl, [generique, topologique, specifique, autre]),
      ( findall(N-La, ( a(N,La,compilee,lieu,Pr,_,_,_,_,_,_), classe_de(lieu, Pr, Cl) ), X0), sort(X0, X), length(X, NX),
        format(Out, "classe ~w : ~d lignes~n", [Cl, NX]) )),
    findall(N-La, ( a(N,La,compilee,lieu,Pr,_,_,_,_,_,_), classe_de(lieu, Pr, Cs), memberchk(Cs, [specifique, topologique]) ), ST0), sort(ST0, STs), length(STs, NST1),
    format(Out, "lignes compilee ayant au moins un lieu de classe spécifique ou topologique (devant, derrière, sous, before, behind, under, near, beside, sur, on) : ~d~n", [NST1]),
    findall(N-La, ( compl(N,La,lieu,_,_,C), a(N,La,compilee,lieu,_,_,_,_,_,_,_), non_spatial(La, C) ), NS0), sort(NS0, NSs), length(NSs, NNS),
    format(Out, "lignes compilee dont au moins un complément de lieu est NON spatial (liste manuelle, approximative ; voir lignes_compilee_lieu_instrument.tsv) : ~d~n", [NNS]),
    findall(N-La, ( a(N,La,compilee,lieu,Pr,_,_,_,_,_,_), classe_de(lieu, Pr, generique) ), G0), sort(G0, G),
    findall(N-La, ( a(N,La,compilee,lieu,Pr,_,_,_,_,_,_), \+ classe_de(lieu, Pr, generique) ), NG0), sort(NG0, NG),
    subtract(G, NG, SeulGen), length(SeulGen, NSG),
    format(Out, "lignes compilee dont TOUS les lieux sont de classe générique : ~d~n", [NSG]).

% complément de lieu NON spatial (temps, circonstance, présence devant une personne, manière) : liste établie À LA MAIN sur les compléments des lignes compilee ;
% approximative (« hand », « way », « work » sont laissés au spatial), elle ne sert qu'à montrer que role(_, lieu, _) recouvre autre chose que le lieu
non_spatial(en, C) :- memberchk(C, [night, day, winter, birth, accession, kingship, sight, dream, presence, favour, guise, idolatry, plotting, name, advice, occasion,
                                     pretence, return, hearing, construction, shape, setting, public, open, way, flight]).
non_spatial(fr, C) :- memberchk(C, [aspect, autorité, conseil, ordre, rêve, complot, idolâtrie, procession, cadre]).

% --- 3. V2 ----------------------------------------------------------------------------------------------------------------
v2(Dossier, Out) :-
    directory_file_path(Dossier, 'gerondif.tsv', FG),
    read_file_to_string(FG, S, [encoding(utf8)]), split_string(S, "\n", "", [_|Ls]),
    ouvrir(Dossier, 'v2_lignes_masquees.tsv', O),
    format(O, "N\tlangue\tstatut_index\trole_masque\tpertes_reel\tpertes_sans_couverture\ttexte~n", []),
    format(Out, "~n# V2 : remplace/2 sans couverture de lieu_case (contrôle de perte de la réécriture des gérondifs)~n", []),
    findall(x, ( member(L, Ls), L \== "" ), Xs), length(Xs, NG), NG1 is NG,
    format(Out, "libellés dont la lecture contient un gérondif réécrit (analyse_corrigee:gerondifs_reecrits) : ~d (sur 81394 parties 1)~n", [NG1]),
    forall(( member(L, Ls), L \== "" ),
      ( split_string(L, "\t", "", [N0,La0,St0,R0,R1,R2,R3,C1,C2]), atom_string(N,N0), atom_string(La,La0), atom_string(St,St0),
        ( C1 == "oui" -> format(O, "~w\t~w\t~w\tlieu\t~s\t~s\t", [N, La, St, R0, R1]), texte_de(N, La, T, non), format(O, "~w~n", [T]) ; true ),
        ( C2 == "oui" -> format(O, "~w\t~w\t~w\tinstrument\t~s\t~s\t", [N, La, St, R0, R2]), texte_de(N, La, T2, non), format(O, "~w~n", [T2]) ; true ),
        R3 = R3 )),
    close(O),
    findall(N-La-St, ( member(L, Ls), L \== "", split_string(L, "\t", "", [N0,La0,St0,_,_,_,_,"oui",_]), atom_string(N,N0), atom_string(La,La0), atom_string(St,St0) ), Lieu),
    findall(N-La-St, ( member(L, Ls), L \== "", split_string(L, "\t", "", [N0,La0,St0,_,_,_,_,_,"oui"]), atom_string(N,N0), atom_string(La,La0), atom_string(St,St0) ), Instr),
    length(Lieu, NLi), length(Instr, NIn),
    findall(N-La-St, ( member(N-La-St, Lieu), St == compilee ), LC), length(LC, NLC),
    findall(N-La-St, ( member(N-La-St, Instr), St == compilee ), IC), length(IC, NIC),
    format(Out, "V2 (sans lieu_case) : ~d ligne(s) dont la perte devient visible : ~q ; dont compilee : ~d~n", [NLi, Lieu, NLC]),
    format(Out, "V2 (sans instrument_case, à part) : ~d ligne(s) : ~q ; dont compilee : ~d~n", [NIn, Instr, NIC]).

% --- 4. sœurs : Q_s identiques (à renommage de variables près) et prépositions différentes -----------------------------------------------
canon(F, G) :- vars_de(F, [], Vs0), reverse(Vs0, Vs), subst(F, Vs, G).
vars_de(v(X), Acc, Acc1) :- !, ( memberchk(X, Acc) -> Acc1 = Acc ; Acc1 = [X|Acc] ).
vars_de(T, Acc, Acc1) :- compound(T), !, T =.. [_|As], foldl(vars_de, As, Acc, Acc1).
vars_de(_, Acc, Acc).
subst(v(X), Vs, v(K)) :- !, nth1(K, Vs, X0), X0 == X, !.
subst(T, Vs, G) :- compound(T), !, T =.. [Fn|As], subst_liste(As, Vs, Bs), G =.. [Fn|Bs].
subst(T, _, T).
subst_liste([], _, []).
subst_liste([A|As], Vs, [B|Bs]) :- subst(A, Vs, B), subst_liste(As, Vs, Bs).

soeurs(Dossier, Out) :-
    % lignes avec au moins un atome lieu|instrument dont la préposition est retrouvée
    findall(N-La, ( a(N,La,_,Ro,Pr,_,_,_,_,_,_), Pr \== '-', memberchk(Ro, [lieu, instrument]) ), Ls0), sort(Ls0, Ls),
    findall(La-CF-(N-St-Ps), ( member(N-La, Ls),
                               requetes_index:requete_compilee(N, La, _, requete(_, F), _, St, _, _),
                               canon(F, CF),
                               findall(Ro-Pr, ( a(N,La,_,Ro,Pr,_,_,_,_,_,_), Pr \== '-' ), Ps0), msort(Ps0, Ps) ), Ts),
    msort(Ts, Sorted), group_pairs_by_key_(Sorted, Groupes),
    ouvrir(Dossier, 'soeurs_memes_Qs.tsv', O),
    format(O, "groupe\tN\tlangue\tstatut\tprepositions\tparent_probable\ttexte\ttexte_hors_prepositions~n", []),
    nb_setval(gnum, 0), nb_setval(g_comp, 0), nb_setval(g_comp_par, 0), nb_setval(g_tot, 0), nb_setval(g_tot_par, 0),
    forall(( member(La-_-Ms, Groupes), Ms = [_,_|_],
             findall(Ps, member(_-_-Ps, Ms), PsL0), sort(PsL0, PsL), PsL = [_,_|_] ),
      ( nb_getval(gnum, G0), G is G0 + 1, nb_setval(gnum, G),
        findall(Pa, ( member(N-_-_, Ms), parent(N, Pa) ), Pas), sort(Pas, PasU),
        ( member(_-compilee-_, Ms) -> HC = oui ; HC = non ),
        ( ( member(N1-_-_, Ms), member(N2-_-_, Ms), N1 @< N2, parent(N1, P), parent(N2, P) ) -> HP = oui ; HP = non ),
        incr(g_tot), ( HC == oui -> incr(g_comp) ; true ),
        ( HP == oui -> incr(g_tot_par) ; true ), ( HC == oui, HP == oui -> incr(g_comp_par) ; true ),
        forall(member(N-St-Ps, Ms),
          ( parent(N, Pa), findall(Pr, member(_-Pr, Ps), Prl0), sort(Prl0, Prl), atomic_list_concat(Prl, ',', PrT),
            texte_de(N, La, T, non), texte_de(N, La, TM, oui),
            format(O, "G~d~w~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w~n", [G, HC, HP, N, La, St, PrT, Pa, T, TM]) )),
        PasU = PasU )),
    close(O),
    nb_getval(g_tot, GT), nb_getval(g_comp, GC), nb_getval(g_tot_par, GTP), nb_getval(g_comp_par, GCP),
    format(Out, "~n# Sœurs : groupes de lignes de même langue, de Q_s identique à renommage de variables près, dont les prépositions lieu/instrument diffèrent~n", []),
    format(Out, "groupes : ~d ; dont avec au moins une ligne compilee : ~d ; dont avec deux membres de parent probable commun (notation sans son dernier caractère) : ~d (avec une compilee : ~d)~n", [GT, GC, GTP, GCP]),
    % nombre de lignes compilee concernées
    findall(N-La, ( member(La-_-Ms, Groupes), Ms = [_,_|_], findall(Ps, member(_-_-Ps, Ms), PsL0), sort(PsL0, PsL), PsL = [_,_|_], member(N-compilee-_, Ms) ), Cc0), sort(Cc0, Cc), length(Cc, NCc),
    format(Out, "lignes compilee appartenant à un tel groupe : ~d~n", [NCc]).

incr(K) :- nb_getval(K, V), V1 is V + 1, nb_setval(K, V1).
parent(N, P) :- atom_length(N, Len), Len > 1, Len1 is Len - 1, sub_atom(N, 0, Len1, _, P).
group_pairs_by_key_(Sorted, Groupes) :-
    findall(La-CF-Ms, ( setof(M, member(La-CF-M, Sorted), Ms), true ), Groupes0),
    Groupes = Groupes0.

% --- 5. sœurs de même parent probable (notation sans son dernier caractère) dont les prépositions de lieu diffèrent (le reste du libellé peut différer) ---------
soeurs_parent(Dossier, Out) :-
    findall(La-Pa-N-St-Pr, ( a(N,La,St,lieu,Pr,_,_,_,_,_,_), Pr \== '-', parent(N, Pa) ), Xs0), sort(Xs0, Xs),
    findall(La-Pa, member(La-Pa-_-_-_, Xs), Ks0), sort(Ks0, Ks),
    ouvrir(Dossier, 'soeurs_meme_parent_lieu.tsv', O),
    format(O, "parent_probable\tlangue\tN\tstatut\tprepositions_lieu\ttexte~n", []),
    nb_setval(sp_all, 0), nb_setval(sp_comp, 0), nb_setval(sp_comp_only, 0),
    forall(member(La-Pa, Ks),
      ( findall(N-St-Pr, member(La-Pa-N-St-Pr, Xs), Ms), findall(Pr, member(_-_-Pr, Ms), Prs0), sort(Prs0, Prs), Prs = [_,_|_],
        findall(N, member(N-_-_, Ms), Ns0), sort(Ns0, Ns), Ns = [_,_|_],
        incr(sp_all),
        ( member(_-compilee-_, Ms) -> incr(sp_comp) ; true ),
        ( \+ ( member(_-St-_, Ms), St \== compilee ), true -> incr(sp_comp_only) ; true ),
        forall(member(N, Ns),
          ( findall(Pr, member(N-_-Pr, Ms), PrN0), sort(PrN0, PrN), atomic_list_concat(PrN, ',', PrT),
            ( member(N-St, [N-compilee]), member(N-compilee-_, Ms) -> S1 = compilee ; member(N-S1-_, Ms) ),
            texte_de(N, La, T, non),
            format(O, "~w\t~w\t~w\t~w\t~w\t~w~n", [Pa, La, N, S1, PrT, T]) )) ;
        true )),
    close(O),
    nb_getval(sp_all, A), nb_getval(sp_comp, C), nb_getval(sp_comp_only, CO),
    format(Out, "~n# Sœurs de même parent probable (notation sans son dernier caractère, même langue), prépositions de lieu différentes (le reste du libellé peut différer)~n", []),
    format(Out, "groupes (tous statuts) : ~d ; avec une ligne compilee : ~d ; dont toutes les lignes sont compilee : ~d~n", [A, C, CO]).
