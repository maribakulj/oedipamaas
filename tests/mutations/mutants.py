"""Campagne A, lot A5 : la définition des mutants du noyau (MN), du constructeur (MC) et de l'oracle (MO) (SPEC_CAMPAGNE_A.md, § 5.2, § 5.3, § 5.4).

Un mutant est une COPIE modifiée d'un fichier du dépôt : une liste de remplacements exacts (`ancien` doit apparaître UNE fois dans le fichier, sinon l'application
échoue : jamais de repli). Les copies, les diff et les empreintes sont écrits par `appliquer.py` sous `/home/user/donnees/campagne_a/KSA-2/mutants/<id>/`, jamais dans le
dépôt ; aucun fichier du dépôt n'est modifié.

Champs : `id` ; `famille` (MN | MC | MO | extra) ; `fichiers` : {chemin relatif au dépôt : [(ancien, nouveau), …]} ; `description` ; `tueurs_spec` : les cas ciblés que le
§ 5 de la spécification dit capables de le tuer (information : le score se calcule sur ce que le juge observe, pas sur cette liste) ; `en_attente` : une raison, si le
juge n'existe pas encore (couche C : lot A6).

Lecture des mutants du noyau : chacun est la lecture la plus littérale de la ligne du § 5.2 sur le code que cette ligne vise ; quand la ligne admet plusieurs lectures (MN6,
MN12), la lecture de la spécification est le mutant `MN6` / `MN12`, et les lectures plus fines sont des mutants supplémentaires, marqués `extra`."""

SAT = "oedipamaas/socle/satisfaction.pl"
SORTIE = "oedipamaas/socle/sortie_noyau.pl"
COMPIL = "oedipamaas/k/compiler.pl"
CONSTR = "oedipamaas/k/construire.pl"
ORA = "tests/oracle/oracle_noyau_04.py"

MUTANTS = []


def mutant(id, famille, fichiers, description, tueurs_spec=(), en_attente=None):
    MUTANTS.append(dict(id=id, famille=famille, fichiers=fichiers, description=description, tueurs_spec=list(tueurs_spec), en_attente=en_attente))


# =====================================================================================================================
# Les mutants du noyau (§ 5.2)
# =====================================================================================================================

mutant("MN1", "MN", {SAT: [(
    "    member(I, Is), member(J, Js), alias_mem(K, tout, [], I, J), \\+ certainement_distincts(K, I, J, _), !.",
    "    member(I, Is), member(J, Js), alias_mem(K, tout, [], I, J), !.")]},
    "INC-5 sans B5 : lies_inc5/3 ne regarde plus certainement_distincts/4 (alias quelconques seuls)", ["cf_01", "cf_02"])

mutant("MN2", "MN", {SAT: [(
    "inc6_violee(K, M, Choix, _, Ds) :-\n    Ds \\== [],",
    "inc6_violee(K, M, Choix, _, Ds) :-\n    fail, Ds \\== [],")]},
    "INC-6 retirée : inc6_violee/5 échoue toujours", ["cf3_01", "cf3_04"])

mutant("MN3", "MN", {SAT: [
    ("    append(Ca, Cb, Is), \\+ ( member(X, Is), member(Y, Is), \\+ alias_mem(K, tout, [], X, Y) ), !.",
     "    append(Ca, Cb, Is), \\+ ( member(X, Is), member(Y, Is), \\+ alias_mem_arete(K, X, Y) ), !."),
    ("    findall(Y, ( member(I, Is), alias_liste(K, tout, [], I, Ys), member(Y, Ys) ), Ys0), sort(Ys0, Cl).",
     "    findall(Y, ( member(I, Is), alias_liste_arete(K, I, Ys), member(Y, Ys) ), Ys0), sort(Ys0, Cl).\n"
     "% MN3 : INC-6^arête (SPEC_CAMPAGNE_A.md, § 2.3) : les composantes du graphe d'alias privé de ses arêtes réfutées (un alias non certain entre deux\n"
     "% individus certainement distincts)\n"
     "alias_liste_arete(K, A, Xs) :- alias_fermer_arete(K, [A], [A], Vus), sort(Vus, Xs).\n"
     "alias_mem_arete(K, A, B) :- ( A == B -> true ; alias_liste_arete(K, A, Xs), memberchk(B, Xs) ).\n"
     "alias_fermer_arete(_, [], Vus, Vus).\n"
     "alias_fermer_arete(K, [X|File], Vus0, Vus) :-\n"
     "    alias_pas(K, X, Pas),\n"
     "    findall(B, ( member(p(B, _, C), Pas), ( C == c ; \\+ certainement_distincts(K, X, B, _) ), \\+ memberchk(B, Vus0) ), Bs0), sort(Bs0, Bs),\n"
     "    append(Vus0, Bs, Vus1), append(File, Bs, File1),\n"
     "    alias_fermer_arete(K, File1, Vus1, Vus).")]},
    "INC-6 remplacée par INC-6^arête : composantes d'alias sans arête réfutée", ["cf3_01"])

mutant("MN3b", "MN", {SAT: [(
    "    append(Ca, Cb, Is), \\+ ( member(X, Is), member(Y, Is), \\+ alias_mem(K, tout, [], X, Y) ), !.",
    "    append(Ca, Cb, Is), \\+ ( member(X, Is), member(Y, Is), \\+ lies_inc5(K, [X], [Y]) ), !.")]},
    "INC-6 remplacée par INC-6^couple : violée seulement si tout couple de Comp(A) U Comp(B) est relié au sens de B5 (lies_inc5)", ["cf3_02"])

mutant("MN4", "MN", {SAT: [(
    "    \\+ inc5_violee(K, M, Hs),\n    \\+ inc5_appuis_violee(K, M, Acc),\n",
    "    \\+ inc5_violee(K, M, Hs),\n")]},
    "INC-5 étendue retirée (aux appuis de nom) : seule INC-5 sur les hypothèses designation_supposee reste", ["t2_20", "cas F9"])

mutant("MN5", "MN", {SAT: [(
    "    (   inv_k5_promu_violee(K, P) -> true\n    ;   premisse_niee(K, M, P, Acc) -> true",
    "    (   fail -> true\n    ;   premisse_niee(K, M, P, Acc) -> true")]},
    "B4 retiré : la promotion d'un alias supposé n'est plus contrôlée contre INV-K5 (inv_k5_promu_violee/2 inopérant)", ["cf_04"])

_EXH_HYP = ("    Fait = exhaustif(designe(L, C)),\n    (   K:exhaustif(designe(L, C))\n    ->  fondement_de(K, Fait, F),\n"
            "        (   certain_fondement(F) -> Etat = certain\n        ;   F = hypothese(Nat, Prov, Cond) -> Etat = hyp(Nat, Prov, Cond)\n",
            "    Fait = exhaustif(designe(L, C)),\n    (   K:exhaustif(designe(L, C))\n    ->  fondement_de(K, Fait, F),\n"
            "        (   certain_fondement(F) -> Etat = certain\n        ;   F = hypothese(_, _, _) -> Etat = certain\n")
_EXH_ABS = ("    ;   Etat = absent\n    ).\nexh_des_certain(K, P, L, C) :-",
            "    ;   Etat = certain\n    ).\nexh_des_certain(K, P, L, C) :-")

mutant("MN6", "MN", {SAT: [_EXH_HYP, _EXH_ABS]},
    "une clôture non certaine comptée comme certaine : exhaustif visible proposé/contesté ET exhaustif absent comptés `certain` (exh_des_calcul/4)",
    ["ca_01", "ca_04", "ca_05", "ch_02", "ch_03"])
mutant("MN6a", "extra", {SAT: [_EXH_HYP]},
    "MN6, lecture fine (a) : seule une clôture VISIBLE de fondement hypothèse (proposée, contestée) est comptée certaine", ["ca_04", "ca_05"])
mutant("MN6b", "extra", {SAT: [_EXH_ABS]},
    "MN6, lecture fine (b) : seule l'ABSENCE de clôture est comptée certaine (la présence d'un individu clôt sa clé)", ["ca_01", "ch_02", "ch_03"])

mutant("MN7", "MN", {SAT: [(
    "certain_fondement(attestee(_)).\ncertain_fondement(postulat(_, _)).\n",
    "certain_fondement(attestee(_)).\n")]},
    "un postulat compté comme non certain (lecture P-1 (b)) : certain_fondement/1 ne reconnaît que attestee/1", ["ca_03", "cf26_05"])

mutant("MN8", "MN", {SORTIE: [(
    "    ;   fait_de_contrainte_de_preuve(K, preuve(_, Vs, _, _, Js, _), F)                    % B1 : ceux dont dépendent les contraintes\n",
    "    ;   fail                    % B1 retiré\n")]},
    "B1 retiré : postulats_de_preuve/3 ne liste plus les postulats des faits des contraintes", ["ca_03", "cp_01"])

mutant("MN9", "MN", {SAT: [(
    "    Ks = [C], \\+ exh_des_certain(K, [], LT, C), \\+ exh_des_certain(K, [], LQ, C).",
    "    Ks = [C], \\+ exh_des_certain(K, [], LT, C).")]},
    "« par la clé » sans le test d'exhaustivité de LQ", ["ci_02"])

mutant("MN10", "MN", {SAT: [(
    "    ;   Ai = nom(_, _)\n    ->  msort(Cs0, Cs)",
    "    ;   fail\n    ->  msort(Cs0, Cs)")]},
    "G1 retirée : la politique est consultée aussi pour un atome nom (sous politique adverse)", ["cf26_06"])

mutant("MN11", "MN", {SAT: [(
    "    append([[designe(LT, C, I0), designe(LQ, Kq, In)], Fp], Fs0), sort(Fs0, Fs).",
    "    append([Fp], Fs0), sort(Fs0, Fs).")]},
    "une chaîne de désignation dont un designe non certain ne porte pas d'hypothèse de connaissance : faits_chaine_nom/7 omet les faits designe des extrémités", ["ca_06"])

mutant("MN12", "MN", {SAT: [
    ("    forall(( member(I, D1), member(J, D2) ), certainement_distincts(K, I, J, _)),\n    D1 = [I0|_], D2 = [J0|_], certainement_distincts(K, I0, J0, Src).",
     "    forall(( member(I, D1), member(J, D2) ), certainement_distincts_q(K, I, J, _)),\n    D1 = [I0|_], D2 = [J0|_], certainement_distincts_q(K, I0, J0, Src).\n"
     "% MN12 : la distinction documentaire aux alias QUELCONQUES (au lieu des alias certains)\n"
     "certainement_distincts_q(K, I, J, Src) :-\n"
     "    alias_liste(K, tout, [], I, Xs), alias_liste(K, tout, [], J, Ys),\n"
     "    findall(S0, ( member(X0, Xs), member(Y0, Ys), fait_distincts_certain(K, X0, Y0, S0) ), Ss0),\n"
     "    sort(Ss0, [Src|_]).")]},
    "distinction documentaire aux alias quelconques au lieu des alias certains (tous_distincts/4)", ["cf_05", "cf_06"])

mutant("MN13", "MN", {SAT: [(
    "    (   Vs = [A-B|_] -> throw(error(k_invalide(inv_k5(A, B)), _))",
    "    (   Vs = [A-B|_], fail -> throw(error(k_invalide(inv_k5(A, B)), _))")]},
    "contrôle INV-K5 retiré (controler_inv_k5/1 ne lève plus)", ["ca_08"])

mutant("MN14", "MN", {SAT: [(
    "    (   Vs = [t(L1, Cle1, I1)|_] -> throw(error(k_invalide(inv_x1(L1, Cle1, I1)), _))",
    "    (   Vs = [t(L1, Cle1, I1)|_], fail -> throw(error(k_invalide(inv_x1(L1, Cle1, I1)), _))")]},
    "contrôle INV-X1 retiré (controler_inv_x1/1 ne lève plus)", ["ca_07"])

mutant("MN15", "MN", {SAT: [(
    "    maplist(candidats_d_atome(K, M, S), As, Css),\n    once(( choix_conjoint(K, M, Css, [], Hc, Es, Choix), \\+ inc6_violee(K, M, Choix, Hc, Ds),\n"
    "           premisses_relationnelles_tenues(K, M, Hc, As, Choix) )).",
    "    maplist(candidats_d_atome(K, M, S), As, Css),\n"
    "    (   once(( choix_conjoint(K, M, Css, [], Hc, Es, Choix0), \\+ inc6_violee(K, M, Choix0, Hc, Ds),\n"
    "               premisses_relationnelles_tenues(K, M, Hc, As, Choix0),\n"
    "               Hc == [], \\+ ( member(r(_, _, Ha0), Choix0), Ha0 \\== [] ) ))\n"
    "    ->  Choix = Choix0\n"
    "    ;   once(( choix_conjoint(K, M, Css, [], Hc, Es, Choix), \\+ inc6_violee(K, M, Choix, Hc, Ds),\n"
    "               premisses_relationnelles_tenues(K, M, Hc, As, Choix) ))\n"
    "    ).")]},
    "parcours remplacé par le critère A (deux phases : la première combinaison sans hypothèse s'il en existe, sinon la première)", ["cf26_01", "cf26_03"])

mutant("MN16", "MN", {SAT: [(
    "        (   exh_des_certain(K, [], LT, C) -> Extra = none ; Extra = supposee ),",
    "        Extra = none,")]},
    "designation_supposee omise sous clôture absente (R1 : Extra = none dans tous les cas)", ["ca_01", "ch_02"])

# =====================================================================================================================
# Les mutants du constructeur (§ 5.3) : le juge est la couche C (lot A6, non fait) ; les copies sont prêtes
# =====================================================================================================================

_ATT_A6 = "couche C (oedipamaas/k/configs/synthetique_a.pl, lot A6) non faite : attendus ksa_c_* d'A1 non exécutables"

mutant("MC1", "MC", {COMPIL: [(
    "    ->  Fond = postulat(P, prov_k([rel(R)], []))",
    "    ->  Fond = attestee(prov_k([rel(R)], []))")]},
    "une clôture postulée compilée avec attestee/1 (fondement_des/5)", ["AFF-4"], _ATT_A6)

mutant("MC2", "MC", {COMPIL: [(
    "    sort(ExFk0, ExFk),\n    pairs_keys_values(ExFk, ExhDK, FondK0), sort(FondK0, FondK),",
    "    sort(ExFk0, ExFk1),\n"
    "    findall(Ex-Fk, ( member(designe_k(L, Cle, _, _), DesK), Ex = exhaustif_designe_k(L, Cle, presence),\n"
    "                     Fk = fondement_k(exhaustif(designe(L, Cle)), attestee(prov_k([], []))) ), ExP0),\n"
    "    append(ExFk1, ExP0, ExFk2), sort(ExFk2, ExFk),\n"
    "    pairs_keys_values(ExFk, ExhDK, FondK0), sort(FondK0, FondK),")]},
    "une clôture compilée pour toute clé portée par des individus (présence => exhaustivité)", ["EX-1", "comptes de la couche C"], _ATT_A6)

mutant("MC3", "MC", {COMPIL: [(
    "dom_declare(DesK, L, Cle, Liste) :-\n    findall(I, member(designe_k(L, Cle, I, _), DesK), Is0), sort(Is0, Is), Is \\== [],\n    is_list(Liste), sort(Liste, Declares), Declares == Is.",
    "dom_declare(_DesK, _L, _Cle, _Liste).")]},
    "INV-X2 ignoré pour les désignations : la liste déclarée n'est plus comparée à Dom(L, Cle)", ["les 2 clôtures non conformes"], _ATT_A6)

# REQUALIFIÉ (Q-A1 (a), 19/12). ANCIEN MUTANT MC4 (KSA-2, G-1) : « un alias proposé (ou contesté) compilé comme attesté : tout alias non rejeté est émis » (remplaçait `appui_permis(Rel, Env)` par
# `\+ classe(Rel, Env, rejetee)` dans la compilation des alias). Depuis Q-A1 (a) ce comportement est CELUI DU MODE `complet` : le constructeur ne le contredit plus, le mutant ne s'applique plus au texte
# du compilateur. Nouveau MC4 : l'alias non attesté est émis AUSSI en `attestees_seules` (le mode est ignoré pour les alias : Q1-2 violée), séparé par les comptes de la couche C et le contrôle croisé I/C.
mutant("MC4", "MC", {COMPIL: [(
    "              member(relation(Rel, alias, [I1, I2], _, _, Prov), Termes), Prov = prov(_, bloc(Nom), _),\n              appui_individus(Mode, Rel, Env, Cls) ),\n            Al0), sort(Al0, Al1),",
    "              member(relation(Rel, alias, [I1, I2], _, _, Prov), Termes), Prov = prov(_, bloc(Nom), _),\n              appui_individus(complet, Rel, Env, Cls) ),\n            Al0), sort(Al0, Al1),")]},
    "un alias proposé (ou contesté) compilé aussi en attestees_seules : le mode est ignoré pour les alias (Q1-2 violée)", ["comptes de la couche C", "contrôle croisé I/C"], _ATT_A6)

mutant("MC5", "MC", {CONSTR: [(
    "    (   member(jugement(_, _, _, Src, _, _, _, _, _, _), JugT), source_d_essai(Src) -> Usage = tests ; Usage = normal ),",
    "    (   member(jugement(_, _, _, Src, _, _, _, _, _, _), JugT), source_d_essai(Src), fail -> Usage = tests ; Usage = normal ),")]},
    "jugement d'essai sans usage(tests) : le manifeste d'un K d'essai porte usage(normal)", ["AFF-5"], _ATT_A6)

# =====================================================================================================================
# Les mutants de l'oracle O1 (§ 5.4)
# =====================================================================================================================

mutant("MO1", "MO", {ORA: [(
    "    B5 = True       # interrupteur de diagnostic",
    "    B5 = False       # interrupteur de diagnostic")]},
    "B5 désactivé (INC-5 d'avant B5 : alias quelconques seuls)", ["différentiel sur F8"])

mutant("MO2", "MO", {ORA: [(
    "                comp = lambda ret: frozenset(K.comp_alias(i, False) for i in ret)",
    "                comp = lambda ret: frozenset(K.comp_alias(i, True) for i in ret)")]},
    "INC-6 aux alias certains seulement (composantes d'alias certains)", ["différentiel sur F3", "différentiel sur F8"])

mutant("MO3", "MO", {ORA: [(
    "        return f in self.fond and self.certain(f)\n\n    def dom_certain",
    "        return f in self.fond\n\n    def dom_certain")]},
    "clôture proposée (ou contestée) comptée comme certaine (exh_designe_certain)", ["différentiel sur F1", "différentiel sur F7"])

mutant("MO4", "MO", {ORA: [(
    '        if r is not None and len(r) > 3 and r[3] == "documentaire":',
    '        if False and r is not None and len(r) > 3 and r[3] == "documentaire":')]},
    "postulats des contraintes omis (faits d'une distinction documentaire absents des faits de la solution)", ["différentiel AFF-1"])

mutant("MO5", "MO", {ORA: [(
    "        return any(not hyps for hyps, _ in self.combinaisons_valides(atomes, listes, chyps, cprem, tenues, sigma))",
    "        return next((not hyps for hyps, _ in self.combinaisons_valides(atomes, listes, chyps, cprem, tenues, sigma)), False)")]},
    "recherche exhaustive qui s'arrête à la première combinaison valide", ["contrôle F26-P4"])
