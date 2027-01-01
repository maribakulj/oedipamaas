"""Injection de défauts dans le moteur optimisé du noyau, pour vérifier que les tests savent échouer.

Usage : python outils/noyau/injection.py [--motifs] [--seulement "NOM DU DÉFAUT" ...]
  --seulement : ne mesure que les défauts nommés (répétable ; un nom inconnu est une erreur) ; tous les motifs sont tout de même contrôlés.
  OEDIPAMAAS_INJECTION_PROCESSUS : borne le nombre de processus swipl simultanés (défaut : un par cœur).

Chaque défaut est une altération d'une copie de oedipamaas/socle/satisfaction.pl, verificateur.pl ou inclusion.pl, dans un
dossier temporaire qui reproduit l'arborescence du dépôt (oedipamaas/socle, oedipamaas/k, tests/plunit) ; les tests du
noyau (déterministes, sémantiques, génératifs ; ceux du comparateur pour inclusion.pl) sont lancés contre cette copie : au
moins l'un d'eux doit échouer. Un défaut que le moteur de référence partagerait n'est vu que par les tests déterministes et
sémantiques, dont les attendus ne dépendent d'aucun moteur. Le dépôt n'est pas modifié. Un défaut non détecté est un trou
dans les tests (docs/NOYAU.md, § 7).

Les motifs sont écrits pour le code du moteur : un motif introuvable (le code a changé) est une erreur de l'outil, jamais un
défaut sauté. Les motifs sont tous contrôlés AVANT le premier test, et les bancs sont lancés d'abord sur le code non altéré
(un banc qui échoue sans défaut donnerait tous les défauts pour « détectés »). --motifs ne fait que le contrôle des motifs.

Code de sortie : 0 tous les défauts sont détectés ; 1 au moins un défaut survit (une information : un trou des tests, à décrire) ;
2 l'outil ne peut pas mesurer (motif introuvable, banc en échec sur le code non altéré)."""
import os
import shutil
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ICI = Path(__file__).resolve().parents[2]
SOCLE = ICI / "oedipamaas" / "socle"
TESTS = ICI / "tests" / "plunit"

FAUTES = {
    "négation qui remonte la hiérarchie": (
        "qualifie(M, E, neg, represente, Q), nue(M, E), lien_neg(K, M, P0, L, n, T, W, Lien),",
        "qualifie(M, E, neg, represente, Q), nue(M, E), lien_pos(K, M, L, n, W, T, Lien),"),
    "distinction en monde fermé": (
        "    ;   V = i\n    ).\n% le nombre d'une entité",
        "    ;   V = v(differents)\n    ).\n% le nombre d'une entité"),
    "référent porteur non vérifié": (
        "present(M, E) :- qualifie(M, E, pos, represente, _), !.",
        "present(_, _)."),
    "négation dans une alternative admise": (
        "    \\+ ( M:alternative(_, As), memberchk(A, As) ).\npresent(M, E)",
        "    true.\npresent(M, E)"),
    "certification malgré un appui négatif": (
        # tranche 2 : le candidat est une paire (appui, atome de clé) ; le retrait du contrôle vise le même défaut
        "            ( atome_par_cle(Ai, Ai2), \\+ appui(K, M, Ai2, neg, _, _),\n",
        "            ( atome_par_cle(Ai, Ai2),\n"),
    "source citée certifiée": (
        "arbre(pos(auteur), K, M, F, F, [], [], S0, [], Sel0)",
        "arbre(pos(tout), K, M, F, F, [], [], S0, [], Sel0)"),
    "conjonction : un faux ne suffit pas": (
        "( memberchk(0, Ps) -> P = 0 ; P = 1 ), ( memberchk(1, Ns) -> N = 1 ; N = 0 ).\nvaleur(K, M, ou(Fs)",
        "( memberchk(0, Ps) -> P = 0 ; P = 1 ), ( memberchk(0, Ns) -> N = 0 ; N = 1 ).\nvaleur(K, M, ou(Fs)"),
    "budget épuisé pris pour une conclusion": (
        "        ;   Statut = incomplet, partiel(K, M, F, P), Elements = [P]",
        "        ;   Statut = ecartee, Elements = []"),
    "rôle sans l'état de son événement": (
        "M:role(V, Ro, E), M:classe(E, R), M:evenement(V, _, P), qualifie(M, V, pos, represente, Q0), present(M, E),",
        "M:role(V, Ro, E), M:classe(E, R), M:evenement(V, _, P), Q0 = auteur, present(M, E),"),
    "nombre hors de la classe": (
        "    findall((L-Hs)-F, ( M:classe(F, R), M:nombre(F, Nb), present_auteur(M, F), \\+ porteur_nie(K, M, F),",
        "    findall((L-Hs)-F, ( M:nombre(F, Nb), present_auteur(M, F), \\+ porteur_nie(K, M, F),"),
    # version 0.3 (journal, D23 à D33)
    "négation d'une description répartie": (
        "qualifie(M, E, neg, represente, Q), nue(M, E), lien_neg(K, M, P0, L, n, T, W, Lien),",
        "qualifie(M, E, neg, represente, Q), lien_neg(K, M, P0, L, n, T, W, Lien),"),
    "liste de noms niée par un seul nom": (
        # tranche 2 : la négation d'une liste demande que chaque clé soit certainement touchée (forall) ; le défaut : une seule suffit
        "    (   forall(member(Kq, Ks), nom_niee(K, M, P0, LT, LQ, R, Kq, _, _, _, _, certain))\n"
        "    ->  Sg = neg, nom_niee(K, M, P0, LT, LQ, R, K1, Q, A, E, P, certain)\n",
        "    (   once(( member(Kq, Ks), nom_niee(K, M, P0, LT, LQ, R, Kq, _, _, _, _, certain) ))\n"
        "    ->  Sg = neg, member(Kq, Ks), nom_niee(K, M, P0, LT, LQ, R, Kq, Q, A, E, P, certain)\n"),
    "prémisse contredite certifiée": (
        "conteste(K, M, Ai, Ap) :- M:langues(LT, _), base(M, Ai, Ap, B), once(appui_(K, M, LT, B, neg, _, _)), !.",
        "conteste(_, _, _, _) :- fail."),
    "porteur d'une source citée certifié": (
        "Q0 == auteur, member(E, Es), \\+ present_auteur(M, E) -> once(qualifie(M, E, pos, represente, Q1)), Q = Q1",
        "fail -> true"),
    "nombre d'une entité seulement possible": (
        "M:classe(E, R), M:nombre(E, Nb), present(M, E) -> Pv = p",
        "M:classe(E, R), M:nombre(E, Nb) -> Pv = p"),
    "contrainte à trois valeurs": (
        # la contradiction (meme de deux termes d'une même classe qu'une distinction certaine sépare : valeur b) n'est plus produite
        "    ->  (   Neg == 1 -> V = b\n        ;   documentee_possible_dans(K, M, A) -> V = h(negation_autre_designation(meme(X, Y)))\n",
        "    ->  (   documentee_possible_dans(K, M, A) -> V = h(negation_autre_designation(meme(X, Y)))\n"),
    "distinction documentaire sur un nom cité": (
        "qualifie(M, A, pos, represente, auteur), present_auteur(M, E),\n                 \\+ porteur_nie(K, M, E), ",
        "qualifie(M, A, pos, represente, _),\n                 \\+ porteur_nie(K, M, E), "),
    # audit final (cycle 7)
    "existence du porteur ignorée": (
        "conteste(K, M, Ai, Ap) :- porteur(M, Ai, Ap, E), porteur_nie(K, M, E), !.",
        "conteste(_, _, _, _) :- fail."),
    "événement d'un rôle ignoré": (
        "conteste(K, M, role(V, _, _), _) :-\n"
        "    M:langues(LT, _), M:evenement(V, W, _), once(appui_(K, M, LT, evenement(V, W), neg, _, _)), !.\n",
        ""),
    "identité contre K non réfutée": (
        "    ( ( distinction(K, M, A, B, D), D \\= supposee(_) ; A == B, documentee_dans(K, M, A) ) -> Neg = 1 ; Neg = 0 ),",
        "    ( distinction(K, M, A, B, D), D \\= supposee(_) -> Neg = 1 ; Neg = 0 ),"),
    # D30 (décision du 27/11)
    "lien d'un seul sens pris pour certain": (
        "    sens_conceptuels(K, Cat, W, Ss), Ss \\== [], forall(member(S, Ss), once(chemin_court(K, sous, S, T, _))).",
        "    sens_conceptuels(K, Cat, W, Ss), member(S, Ss), once(chemin_court(K, sous, S, T, _))."),
    "négation d'un seul sens prise pour certaine": (
        "        forall(( member(N, Ns), member(S, Ws) ), reach_mem(K, cert, P, N, S))\n    ->  Classe = certaine",
        "        once(( member(N, Ns), member(S, Ws), reach_mem(K, cert, P, N, S) ))\n    ->  Classe = certaine"),
    # dernier audit (cycle 9)
    "documentaire sur un porteur inexistant": (
        "                 \\+ porteur_nie(K, M, E),                % le porteur existe selon le texte (audit final, B1)\n",
        ""),
    "existence d'une contrainte sans hypothèse": (
        "hypotheses_de_contrainte(K, M, v(nombre(E)), Hs) :- !, existence_supposee(K, M, [E], Hs).",
        "hypotheses_de_contrainte(_, _, v(nombre(_)), []) :- !."),
    # NOYAU 0.4 : la condition B3 (une lecture au moins) est lecture_possible/4, filtre des appuis sains (INC-2) ; les lectures
    # conjointes de 0.3 sont devenues INC-1 (un sens témoin par occurrence, mutant plus bas), INC-3 et INC-4
    "hypothèses sans lecture": (
        "    appui_(K, M, LQ, Ai, pos, auteur, Ap), externe(Ai, E), \\+ conteste(K, M, E, Ap), lecture_possible(K, M, E, Ap).",
        "    appui_(K, M, LQ, Ai, pos, auteur, Ap), externe(Ai, E), \\+ conteste(K, M, E, Ap)."),
    # en 0.4, un type que K déclare nœud est son propre nœud (K:concept/1 ; avant : un type entier)
    "type entier jamais nié": (
        "    (   K:concept(T) -> Ns = [T], NK = noeud",
        "    (   K:concept(T) -> Ns = [], NK = noeud"),
    # lot 4 (L1) : les hypothèses de sens par occurrence, leurs lectures conjointes
    "lectures d'une occurrence non confrontées": (
        "compatibles(K, M, Acc, Hc, Es) :-\n    inc1(Acc),\n",
        "compatibles(K, M, Acc, Hc, Es) :-\n    true,\n"),
    "hypothèse de sens rattachée au lemme": (
        "    ;   Extra == suppose, H = hyp(lecture_sens, sens_suppose(O, W, T))",
        "    ;   Extra == suppose, H = hyp(lecture_sens, sens_suppose(lemme, W, T))"),
    "choix des appuis sans retour arrière": (
        "    member((_-Hs)-(Ap-Ai2), Cs), Acc1 = [r(Ai2, Ap, Hs)|Acc],",
        "    Cs = [(_-Hs)-(Ap-Ai2)|_], Acc1 = [r(Ai2, Ap, Hs)|Acc],"),
    "lecture conjointe sans la négation au sens": (
        "    ->  M:langues(LT, _), au_sens(B, S0, Bs), \\+ appui_(K, M, LT, Bs, neg, _, _)\n",
        "    ->  M:langues(LT, _), au_sens(B, S0, Bs), LT = LT, Bs = Bs\n"),
}


# les défauts du vérificateur : chacun doit faire accepter une preuve fausse que les bancs contiennent
FAUTES_VERIFICATEUR = {
    # 0.4 : les lectures conjointes de 0.3 sont INC-1 (un sens témoin par occurrence) et INC-2 (l'assertion prise en ce sens n'est
    # pas niée de façon certaine), contrôlés par le point « incompatibilites »
    "lectures conjointes non contrôlées": (
        # tranche 2 : inc4, inc5 et inc6 sont dans une alternative (avec ou sans appui de nom) ; on retire inc1 et inc2, comme avant
        "    inc1(C, S, Js), inc2(C, S, Js), inc3(C, Hs),\n    (   \\+ a_un_nom(Js)",
        "    inc3(C, Hs),\n    (   \\+ a_un_nom(Js)"),
    # lot 1 (contrôle indexé / exhaustif) : une exception de ressource n'est pas un verdict
    "budget épuisé pris pour un rejet": (
        "echec_ou_ressource(E) :- ressource(E), !, throw(E).",
        "echec_ou_ressource(_) :- fail, !."),
    "régime non contrôlé": (
        "    ( forall(member(A, As), A = genre(_)) -> Rg == classement ; Rg == figuration ).",
        "    true."),
    "empreinte du graphe non contrôlée": (
        "    Vs = [noyau(Vn), connaissances(Vk), graphe(H), _].",
        "    Vs = [noyau(Vn), connaissances(Vk), graphe(_), _], H = H."),
    # V7 et INC-4 (a) vérifient la même prémisse (INC-4 sous les faits promus) : le retrait d'un seul des deux est un mutant
    # équivalent ; on retire le disjoint des deux, avec C (V7) et C2 (INC-4)
    "appui négatif ignoré": (
        "         (   instancie(A, S, Ag), nie_certain(C, LQ, Ag)\n",
        "         (   fail\n",
        "         (   instancie(A, S, Ag), nie_certain(C2, LQ, Ag)\n",
        "         (   fail\n"),
    # depuis le cycle 9, le contrôle de l'assertion citée est couvert par celui des lectures (une assertion niée de
    # façon certaine n'a aucune lecture), et depuis le lot 4 celui-ci par les lectures conjointes : retirer l'un seul
    # donne un mutant équivalent ; on retire les trois
    # 0.4 : la prémisse contredite (l'assertion citée, avec son propre mot) est contrôlée par V7, par INC-4 (a) et, au sens
    # témoin, par INC-2 ; on les retire tous les trois (un seul est un mutant équivalent)
    "prémisse contredite acceptée": (
        "         ;   instancie(B, S, Bg), nie_certain(C, LT, Bg)\n",
        "         ;   fail\n",
        "         ;   instancie(B, S, Bg), nie_certain(C2, LT, Bg)\n",
        "         ;   fail\n",
        "    inc1(C, S, Js), inc2(C, S, Js), inc3(C, Hs),\n    (   \\+ a_un_nom(Js)",
        "    inc1(C, S, Js), inc3(C, Hs),\n    (   \\+ a_un_nom(Js)"),
    "contrainte contradictoire acceptée": (
        "    \\+ ( member(distinct(E1, E2), G), meme_classe(G, E1, A), meme_classe(G, E2, A), porteur_admis(G, E1),\n         porteur_admis(G, E2) ),",
        "    true,"),
    "nombre non admissible accepté": (
        "val(S, X, R), memberchk(nombre(E, N), G), meme_classe(G, E, R), porteur_admis(G, E),",
        "val(S, X, R), memberchk(nombre(E, N), G), meme_classe(G, E, R),"),
    "sélection non contrôlée": (
        "    findall(C, member(j(C, _, _), Js), Cs), satisfait(F, [], Cs),",
        "    findall(C, member(j(C, _, _), Js), Cs),"),
    "liaisons non exactes": (
        "    sort(Ks, Vs),                                                             % exactement celles des atomes",
        "    true,"),
    "énonciateur de l'appui non contrôlé": (
        "    qualifie(G, E, pos, represente, auteur).\nappui_cite(c(_, G, _, _, _), S, nom(X, _)",
        "    qualifie(G, E, pos, represente, _).\nappui_cite(c(_, G, _, _, _), S, nom(X, _)"),
    "hypothèses non rapprochées": (
        "    append([Hr1, Hr2, Hr3, Hr4], Hr0), sort(Hr0, Hr),\n    Hs == Hr.",
        "    append([Hr1, Hr2, Hr3, Hr4], Hr0), sort(Hr0, Hr), Hr = Hr."),
    "chemin d'un autre atome accepté": (
        "    forall(member(j(C, A, _), Js), ( position(F, C, A0), A0 == A )).",
        "    true."),
    "lien positif non contrôlé": (
        "lien_lexical_valide(C, Cat, W, T, Lien) :-\n    C = c(K, _, LT, LQ, _),",
        "lien_lexical_valide(_, _, _, _, _).\nlien_lexical_valide_(C, Cat, W, T, Lien) :-\n    C = c(K, _, LT, LQ, _),"),
    "porteur présent non contrôlé": (
        "present(G, E) :- qualifie(G, E, pos, represente, _).",
        "present(_, _)."),
    "existence du porteur non contrôlée": (
        "         ;   member(E, Es), inexistante(C, E)\n",
        "         ;   fail\n",
        "         ;   member(E, Es), inexistante(C2, E)\n",
        "         ;   fail\n"),
    "événement d'un rôle non contrôlé": (
        "         ;   member(V, Vs), evenement_nie(C, V) ) ).",
        "         ;   fail ) ).",
        "         ;   member(V, Vs), evenement_nie(C2, V) ) ),",
        "         ;   fail ) ),"),
    "sens supposé non exigé": (
        "    ;   Lien = chemin(_, _), H = hyp(lecture_sens, sens_suppose(O, W, T))\n",
        "    ;   Lien = chemin(_, _), fail\n"),
    "porteur d'une source citée accepté": (
        "porteur_admis(G, E) :- qualifie(G, E, pos, represente, auteur).",
        "porteur_admis(G, E) :- qualifie(G, E, pos, represente, _)."),
}


# les défauts du comparateur (inclusion.pl) : chacun doit faire rendre un verdict faux que les bancs de l'inclusion
# (test_inclusion.pl, attendus écrits à la main ; test_inclusion_generatif.pl, confrontation à des modèles) voient
FAUTES_COMPARATEUR = {
    "budget épuisé pris pour indéterminé": (
        "              ;   ressource(E) -> throw(E)              % un budget ou une limite de temps : jamais un verdict\n",
        ""),
    "cas non contrôlé (Q1 insatisfaisable)": (
        "    ;   St1 \\== etablie -> R = indetermine(cas_non_etabli(As))\n",
        ""),
    "négation non transmise acceptée": (
        "    forall(member(j(_, A, appui(_, _, _, Lien)), Js), transmet(K, L, A, Lien)),",
        "    true,"),
    "distinction documentaire acceptée": (
        "    \\+ ( member(j(_, _, contrainte(Cd)), Js), compound(Cd), functor(Cd, documentaire, _) ),       % quelle que soit l'arité de la justification\n",
        "    true,\n"),
    "normalisation prise pour une équivalence": (
        "    ( S0 == S1 -> G = G0 ; throw(fragment(normalisation_non_equivalente)) ),",
        "    G = G1, S0 = S1,"),
    "noms alternatifs pris pour une conjonction": (
        "cas_de(nom(X, Ks), [nom(X, [K])]) :- !, member(K, Ks).",
        "cas_de(nom(X, Ks), [nom(X, Ks)]) :- !."),
    "le type de Q1 pris pour un mot": (
        "mot(T, M) :- format(atom(M), \"$noeud:~w\", [T]).",
        "mot(T, T)."),
    "identité de Q2 sans identité de Q1": (
        "             aggregate_all(count, ( member(E, C), sub_atom(E, 0, 2, _, '$v') ), Nv), Nv >= 2 )).",
        "             true )).",),
    "statut sous hypothèses pris pour établi": (
        "    ( Complet == incomplet -> St = incomplet ; St = St0 ).",
        "    ( Complet == incomplet -> St = incomplet ; St0 == etablie_sous_hypotheses -> St = etablie ; St = St0 )."),
}

# les bancs de 0.3 (adaptés à 0.4 par tests/plunit/adaptation_04.pl), puis ceux de 0.4 : le vérificateur (V1 à V7), les incompatibilités et
# la négation (INC-1 à INC-4, classes de négation), le chemin canonique, les propriétés, le moteur de référence ; sans eux, la plupart des
# contrôles du vérificateur 0.4 ne seraient vus par aucun banc. test_verificateur_04_mutants.pl : des preuves forgées pour les défauts que les
# autres bancs ne voyaient pas (empreinte, prémisses niées, contraintes). test_surete_lecteur.pl : le lecteur (option certain, X2), seul banc
# du lien lexical de 0.3 (satisfaction:lien_pos_certain/4) que le moteur 0.4 n'appelle plus
BANCS_NOYAU = ("test_noyau.pl", "test_noyau_semantique.pl", "test_noyau_robustesse.pl", "test_noyau_generatif.pl",
               "test_sens_occurrence.pl", "test_ressources.pl",
               "test_verificateur_04.pl", "test_verificateur_04_mutants.pl", "test_noyau_04.pl", "test_noyau_04_audit.pl",
               "test_noyau_04_chemin_canonique.pl", "test_noyau_04_proprietes.pl", "test_reference_04.pl",
               "test_surete_lecteur.pl",
               # tranche 2 (individus et noms propres, docs/NOYAU_0_4.md, § 6) : les cas du contrat, la spécification (négation d'un nom, INC-5 et INC-6
               # étendues, distinction documentaire, INV-K5) et le vérificateur ; sans eux, des défauts sur les noms ne sont vus par aucun banc
               "test_tranche2.pl", "test_tranche2_spec.pl", "test_tranche2_verificateur.pl")
# test_tranche2_spec.pl : `t2_q5_preuve_sure` tue le mutant « distinction documentaire acceptée » (revue finale, D2) : sans lui, le mutant serait
# déclaré non détecté alors qu'un banc le voit
BANCS_INCLUSION = ("test_inclusion.pl", "test_inclusion_generatif.pl", "test_ressources.pl", "test_tranche2_spec.pl")


CIBLES = (("moteur optimisé", "satisfaction.pl", FAUTES, BANCS_NOYAU),
          ("vérificateur", "verificateur.pl", FAUTES_VERIFICATEUR, BANCS_NOYAU),
          ("comparateur", "inclusion.pl", FAUTES_COMPARATEUR, BANCS_INCLUSION))


class MesureImpossible(Exception):
    """L'outil ne peut pas mesurer : motif introuvable, ou banc en échec sur le code non altéré (code de sortie 2)."""


def motifs_introuvables(cibles=None, socle=SOCLE):
    """Les motifs que le code du moteur ne contient plus : [(fichier, défaut, rang du motif)]. Un défaut peut demander
    plusieurs altérations (avant, après, avant, après, …) : chacune est cherchée dans le texte déjà altéré par les précédentes."""
    manquants = []
    for _, fichier, fautes, _ in (CIBLES if cibles is None else cibles):
        source = (socle / fichier).read_text(encoding="utf-8")
        for nom, modifs in fautes.items():
            if len(modifs) % 2:
                raise MesureImpossible(f"{fichier} : {nom} : motifs en nombre impair (avant, après, …)")
            altere = source
            for rang, (avant, apres) in enumerate(zip(modifs[0::2], modifs[1::2])):
                if not avant or avant not in altere:
                    manquants.append((fichier, nom, rang))
                    break
                altere = altere.replace(avant, apres, 1)
    return manquants


def lancer(d, bancs):
    """Les bancs contre l'arborescence d : la liste des bancs qui échouent (leur nom court)."""
    def un_banc(f):
        r = subprocess.run(["swipl", "-g", "run_tests", "-t", "halt", f], cwd=d / "tests" / "plunit",
                           capture_output=True, text=True, env={**os.environ, "LANG": "C.UTF-8", "LC_ALL": "C.UTF-8"})
        return r.returncode
    # des processus swipl indépendants ; OEDIPAMAAS_INJECTION_PROCESSUS borne leur nombre (machine partagée), sinon un par cœur
    with ThreadPoolExecutor(max_workers=int(os.environ.get("OEDIPAMAAS_INJECTION_PROCESSUS") or os.cpu_count() or 1)) as pool:
        codes = list(pool.map(un_banc, bancs))
    return [f.replace("test_noyau", "").replace("test_", "").replace(".pl", "").strip("_") or "deterministes"
            for f, c in zip(bancs, codes) if c]


def essayer(d, nom, fichier, source, modifs, bancs=BANCS_NOYAU):
    """modifs : (avant, après, avant, après, …) : un défaut peut demander plusieurs altérations (un mutant qui ne
    retirerait qu'un de deux contrôles redondants serait équivalent). Un motif introuvable est une erreur, pas un défaut sauté."""
    altere = source
    for avant, apres in zip(modifs[0::2], modifs[1::2]):
        if avant not in altere:
            raise MesureImpossible(f"{fichier} : {nom} : motif introuvable (le code a changé, mettre l'injection à jour)")
        altere = altere.replace(avant, apres, 1)
    cible = d / "oedipamaas" / "socle" / fichier
    cible.write_text(altere, encoding="utf-8")
    try:
        par = lancer(d, bancs)
    finally:
        cible.write_text(source, encoding="utf-8")
    print(f"{nom:42} {'détectée par ' + ', '.join(par) if par else 'NON DÉTECTÉE'}", flush=True)
    return bool(par)


def main(argv):
    seulement = [argv[i + 1] for i, a in enumerate(argv) if a == "--seulement" and i + 1 < len(argv)]
    connus = {nom for _, _, fautes, _ in CIBLES for nom in fautes}
    inconnus = [n for n in seulement if n not in connus]
    if inconnus:
        raise MesureImpossible(f"défaut inconnu : {inconnus}")
    manquants = motifs_introuvables()
    for fichier, nom, rang in manquants:
        print(f"{fichier} : {nom} : motif {rang + 1} introuvable (le code a changé, mettre l'injection à jour)", file=sys.stderr)
    if manquants:
        total = sum(len(f) for _, _, f, _ in CIBLES)
        print(f"{len(manquants)} défaut(s) sur {total} sans motif dans le moteur : aucune mesure", file=sys.stderr)
        return 2
    if "--motifs" in argv:
        print(f"{sum(len(f) for _, _, f, _ in CIBLES)} défauts, tous les motifs sont dans le moteur")
        return 0
    non_detectees = []
    with tempfile.TemporaryDirectory() as t:
        d = Path(t)
        for sous in ("oedipamaas/socle", "oedipamaas/k", "tests/plunit"):
            shutil.copytree(ICI / sous, d / sous, ignore=shutil.ignore_patterns("__pycache__", "*.qlf"))
        print("— code non altéré —", flush=True)
        for bancs in dict.fromkeys(b for _, _, _, b in CIBLES):
            echecs = lancer(d, bancs)
            if echecs:
                raise MesureImpossible(f"des bancs échouent sur le code non altéré : {echecs} (aucune mesure)")
        for titre, fichier, fautes, bancs in CIBLES:
            print(f"— {titre} —", flush=True)
            source = (ICI / "oedipamaas" / "socle" / fichier).read_text(encoding="utf-8")
            for nom, modifs in fautes.items():
                if seulement and nom not in seulement:
                    continue
                if not essayer(d, nom, fichier, source, modifs, bancs):
                    non_detectees.append(nom)
    total = len(seulement) if seulement else sum(len(f) for _, _, f, _ in CIBLES)
    print(f"{total - len(non_detectees)} défauts détectés sur {total}" + (f" ; non détectés : {non_detectees}" if non_detectees else ""))
    return 1 if non_detectees else 0


if __name__ == "__main__":
    try:
        sys.exit(main(sys.argv[1:]))
    except MesureImpossible as e:
        print(f"injection : {e}", file=sys.stderr)
        sys.exit(2)
