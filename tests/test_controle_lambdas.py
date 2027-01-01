"""Tests de outils/ci/controle_lambdas.pl, écrits d'après sa spécification, sans lecture de son code.
Destination : tests/test_controle_lambdas.py.

Spécification (arbitrée par l'orchestrateur) :
 - appel : `swipl outils/ci/controle_lambdas.pl -- [--liste] [fichiers…]` ; aucun fichier contrôlé n'est chargé ; avec des fichiers,
   eux seuls sont contrôlés ;
 - l'outil signale fichier:ligne, prédicat et variables qu'une lambda yall partage avec sa clause sans les déclarer par `{…}/`
   (ni `\\X^`) ; une variable est partagée si elle figure dans la clause HORS de toute lambda : présente seulement dans des lambdas,
   même plusieurs, elle est locale ; pour une lambda imbriquée, la lambda englobante tient lieu de clause ;
 - un paramètre est signalé si sa variable figure dans la tête de la clause ; les autres paramètres ne le sont pas (limite déclarée) ;
 - liste fermée outils/ci/lambdas_admises.pl : admise(Fichier, Nom/Arite, Variable, Debut, Raison), Debut = début du texte de la
   lambda visée tel que l'affiche `--liste` ; une entrée couvre une seule lambda ; une entrée orpheline échoue ;
 - sortie 0 sans alerte hors liste (y compris sans aucune lambda), 1 sinon.
Défaut visé : une lambda compilée perd la variable non déclarée (PR 183 et 190).

Lectures que la spécification ne fixe pas :
 L1 la liste fermée est cherchée à côté du script (les essais copient outils/ci dans un arbre temporaire) ;
 L2 Fichier est le chemin relatif à la racine, Variable un atome, Debut et Raison des chaînes (format de la liste livrée) ;
 L3 la ligne signalée est celle de la lambda, pas celle du début de la clause ;
 L4 `_X` partagée est signalée : yall la perd comme les autres ;
 L5 `--liste` affiche le texte de chaque lambda sur une ligne « lambda : … » (format relevé à l'exécution) ;
 L6 sans fichier, l'outil lit les .pl de l'arbre où il se trouve (dépôt git) ;
 L7 un fichier absent ou illisible donne une sortie non nulle (pas de repli silencieux) ;
 L8 le prédicat s'écrit Nom/Arite, une alerte commence par fichier:ligne.
Graine variable du générateur : OEDIPAMAAS_GRAINE_LAMBDAS."""
import os
import random
import re
import shutil
import subprocess
from pathlib import Path

import pytest

RACINE = Path(__file__).resolve().parent.parent
OUTILS_CI = RACINE / "outils" / "ci"
SCRIPT = OUTILS_CI / "controle_lambdas.pl"
ESSAI = "tests/plunit/essai.pl"

pytestmark = pytest.mark.skipif(shutil.which("swipl") is None, reason="swipl absent")


class Arbre:
    """Une racine temporaire : la copie des .pl de outils/ci, une liste fermée propre à l'essai, des fichiers d'essai."""

    def __init__(self, racine):
        self.racine = racine
        assert SCRIPT.is_file(), f"outil absent : {SCRIPT}"
        (racine / "outils" / "ci").mkdir(parents=True)
        for dossier in ("oedipamaas", "tests/plunit"):  # la disposition d'une racine du dépôt
            (racine / dossier).mkdir(parents=True)
        (racine / "oedipamaas" / "neutre.pl").write_text("neutre.\n", encoding="utf-8")
        for source in OUTILS_CI.glob("*.pl"):
            shutil.copy(source, racine / "outils" / "ci" / source.name)
        self.admettre()

    def ecrire(self, nom, texte):
        chemin = self.racine / nom
        chemin.parent.mkdir(parents=True, exist_ok=True)
        chemin.write_text(texte, encoding="utf-8")
        return nom

    def admettre(self, *entrees):
        """entrees : (fichier, predicat_arite, variable, debut)."""
        def chaine(t):
            return '"' + t.replace("\\", "\\\\").replace('"', '\\"') + '"'
        lignes = [":- encoding(utf8)."]
        lignes += [f"admise('{f}', {p}, '{v}', {chaine(d)}, \"entrée d'essai\")." for f, p, v, d in entrees]
        self.ecrire("outils/ci/lambdas_admises.pl", "\n".join(lignes) + "\n")

    def lancer(self, *arguments):
        r = subprocess.run(["swipl", "outils/ci/controle_lambdas.pl", "--", *arguments], cwd=self.racine, capture_output=True,
                           encoding="utf-8", errors="replace", env={**os.environ, "LANG": "C.UTF-8"}, timeout=120)
        r.sortie = r.stdout + "\n" + r.stderr
        return r

    def controler(self, texte, nom=ESSAI):
        return self.lancer(self.ecrire(nom, texte))


@pytest.fixture
def arbre(tmp_path):
    return Arbre(tmp_path / "racine")


def lignes_signalees(r, nom=ESSAI):
    return {int(n) for n in re.findall(re.escape(Path(nom).name) + r":(\d+)", r.sortie)}


def mot(nom, texte):
    return re.search(rf"(?<!\w){re.escape(nom)}(?!\w)", texte) is not None


def attendre_alerte(r, ligne, variables, predicat=None, absentes=(), nom=ESSAI):
    assert r.returncode == 1, f"code {r.returncode}, attendu 1\n{r.sortie}"
    assert ligne in lignes_signalees(r, nom), f"ligne {ligne} non signalée\n{r.sortie}"
    for v in variables:
        assert mot(v, r.sortie), f"variable {v} non signalée\n{r.sortie}"
    for v in absentes:
        assert not mot(v, r.sortie), f"variable {v} signalée à tort\n{r.sortie}"
    if predicat:
        assert predicat in r.sortie, f"prédicat {predicat} non cité\n{r.sortie}"


def textes_affiches(r):
    """Les textes de lambda affichés par --liste (lecture L5)."""
    return re.findall(r"^\s*lambda : (.*?)\s*$", r.stdout, re.M)


def attendre_rien(r, nom=ESSAI):
    assert r.returncode == 0, f"code {r.returncode}, attendu 0\n{r.sortie}"
    assert not lignes_signalees(r, nom), r.sortie
    assert "ERROR" not in r.sortie, r.sortie


# --- positifs : variable partagée non déclarée --------------------------------------------------------------------------------

# identifiant : (texte, ligne, variables signalées, prédicat, variables à ne pas signaler)
POSITIFS = {
    "include_tete": ("garder(Seuil, L, R) :- include([X]>>(X > Seuil), L, R).\n", 1, ["Seuil"], "garder/3", []),
    "exclude_tete": ("oter(Retires, L, R) :- exclude([X]>>memberchk(X, Retires), L, R).\n", 1, ["Retires"], "oter/3", []),
    "maplist_tete": ("prefixer(Prefixe, L, R) :- maplist([X, Y]>>atom_concat(Prefixe, X, Y), L, R).\n", 1, ["Prefixe"],
                     "prefixer/3", []),
    "foldl_tete": ("somme(Poids, L, S) :- foldl([X, A0, A1]>>(A1 is A0 + Poids * X), L, 0, S).\n", 1, ["Poids"], "somme/3", []),
    "corps_avant": ("choisir(L, R) :- cle(Clef), include([X]>>(X == Clef), L, R).\n", 1, ["Clef"], "choisir/2", []),
    "sortie_apres": ("dernier(L) :- maplist([X]>>(Trouve = X), L), writeln(Trouve).\n", 1, ["Trouve"], "dernier/1", []),
    "tete_composee": ("composee(k(Clef), L) :- maplist([X]>>(X == Clef), L).\n", 1, ["Clef"], "composee/2", []),
    "motif_parametre": ("groupes(Sorte, L, R) :- include([_-S]>>functor(S, Sorte, 1), L, R).\n", 1, ["Sorte"], "groupes/3", []),
    "barre_incomplete": ("partiel(Declaree, Oubliee, L) :- maplist({Declaree}/[X]>>p(X, Declaree, Oubliee), L).\n", 1,
                         ["Oubliee"], "partiel/3", ["Declaree"]),
    "barre_vide": ("vide(Seuil, L) :- maplist({}/[X]>>(X > Seuil), L).\n", 1, ["Seuil"], "vide/2", []),
    "imbriquee_interne": ("interne(Cle, Ls) :- maplist({Cle}/[Xs]>>maplist([X]>>(X == Cle), Xs), Ls).\n", 1, ["Cle"],
                          "interne/2", []),
    "imbriquee_externe": ("externe(Cle, Ls) :- maplist([Xs]>>maplist({Cle}/[X]>>(X == Cle), Xs), Ls).\n", 1, ["Cle"],
                          "externe/2", []),
    "imbriquee_aucune": ("aucune(Cle, Ls) :- maplist([Xs]>>maplist([X]>>(X == Cle), Xs), Ls).\n", 1, ["Cle"], "aucune/2", []),
    "imbriquee_parametre_externe": ("couple(L) :- maplist([Borne-Xs]>>maplist([X]>>(X < Borne), Xs), L).\n", 1, ["Borne"],
                                    "couple/1", []),
    "imbriquee_locale_externe": ("loc(L) :- maplist([Xs]>>(borne(Borne), maplist([X]>>(X < Borne), Xs)), L).\n", 1, ["Borne"],
                                 "loc/1", []),
    "forall_call": ("tous(Seuil, L) :- forall(member(E, L), call([X]>>(X > Seuil), E)).\n", 1, ["Seuil"], "tous/2", []),
    "findall": ("tirer(Table, R) :- findall(V, call([X]>>member(X-V, Table), a), R).\n", 1, ["Table"], "tirer/2", []),
    "si_alors_sinon": ("cond(Seuil, L) :- ( L == [] -> true ; maplist([X]>>(X > Seuil), L) ).\n", 1, ["Seuil"], "cond/2", []),
    "dcg": ("regle(Seuil, L) --> { maplist([X]>>(X > Seuil), L) }.\n", 1, ["Seuil"], None, []),
    "directive": (":- Seuil = 3, include([X]>>(X > Seuil), [1, 5], Gardes), writeln(Gardes).\n", 1, ["Seuil"], None, ["Gardes"]),
    "lambda_rangee_en_tete": ("rangee(Clef, [X]>>(X == Clef)).\n", 1, ["Clef"], "rangee/2", []),
    "souligne_nomme": ("souligne(_Seuil, L, R) :- include([X]>>(X == _Seuil), L, R).\n", 1, ["_Seuil"], "souligne/3", []),
    "parametre_dans_la_tete": ("p(Elt, L) :- maplist([Elt]>>q(Elt), L).\n", 1, ["Elt"], "p/2", []),
    "parametre_compose_dans_la_tete": ("p(Cle, L) :- maplist([Cle-Val]>>q(Cle, Val), L).\n", 1, ["Cle"], "p/2", ["Val"]),
    "parametre_dans_la_tete_composee": ("p(k(Elt), L) :- maplist([Elt]>>q(Elt), L).\n", 1, ["Elt"], "p/2", []),
    "parametre_dans_la_tete_avec_barre": ("p(Elt, Aide, L) :- maplist({Aide}/[Elt]>>q(Elt, Aide), L).\n", 1, ["Elt"], "p/3",
                                          ["Aide"]),
    "nom_accentue": ("accent(Écart, L) :- maplist([X]>>(X > Écart), L).\n", 1, ["Écart"], "accent/2", []),
    # PR 190 : test_candidats_k.pl
    "reel_candidats_k": ("du(L0, LS, CS, R) :- include([[L1, C1|_]]>>( L1 == LS, C1 == CS ), L0, R).\n", 1, ["LS", "CS"],
                         "du/4", ["L1", "C1"]),
    # PR 190 : test_archives_campagnes_impl.pl (lambda sur deux lignes)
    "reel_archives": ("refus(R, Ts0, Ts) :- exclude([T]>>( T = fichier(_, R, _)\n"
                      "                                   ; T = sans_objet(R, _) ), Ts0, Ts).\n", 1, ["R"], "refus/3", []),
}


@pytest.mark.parametrize("cas", list(POSITIFS))
def test_variable_partagee_non_declaree(arbre, cas):
    texte, ligne, variables, predicat, absentes = POSITIFS[cas]
    attendre_alerte(arbre.controler(texte), ligne, variables, predicat, absentes)


def test_la_ligne_est_celle_de_la_lambda(arbre):
    texte = ("p(Seuil, L, R) :-\n"
             "    length(L, N),\n"
             "    N > 0,\n"
             "    include([X]>>(X > Seuil), L, R).\n")
    r = arbre.controler(texte)
    attendre_alerte(r, 4, ["Seuil"], "p/3")
    assert lignes_signalees(r) == {4}, r.sortie


def test_chaque_lambda_fautive_est_signalee(arbre):
    # PR 190 : test_ramassage_ligne.pl (les deux sorties restaient libres, les assertions étaient vides)
    texte = ("c7 :-\n"
             "    sur(16, [F1, _]>>hacher(F1, Res1)),\n"
             "    sur(17, [F2, _]>>hacher(F2, Res2)),\n"
             "    assertion(Res1 \\== Res2).\n")
    r = arbre.controler(texte)
    attendre_alerte(r, 2, ["Res1", "Res2"], "c7/0", absentes=["F1", "F2"])
    assert lignes_signalees(r) == {2, 3}, r.sortie


def test_nom_commun_a_deux_lambdas_et_a_la_clause(arbre):
    texte = ("deux(L, M) :-\n"
             "    maplist([X]>>(f(X, Tmp), g(Tmp)), L),\n"
             "    maplist([Y]>>(f(Y, Tmp), g(Tmp)), M),\n"
             "    h(Tmp).\n")
    r = arbre.controler(texte)
    attendre_alerte(r, 2, ["Tmp"], "deux/2")
    assert lignes_signalees(r) == {2, 3}, r.sortie


# --- le cas réel : tests/plunit/test_tranche2_verificateur.pl:50 sur origin/main d9f1807c --------------------------------------

def _tranche2(lambda_):
    return ("\n" * 46
            + "faits_de_k(Nom, Fs) :- cas_0_4:k04(Nom, Fs), !.\n"
            + "faits_de_k(Nom, Fs) :-\n"
            + "    cas_0_4:k04_variante(Nom, Base, Retirer, Ajouter),\n"
            + f"    faits_de_k(Base, Fs0), exclude({lambda_}, Fs0, Fs1), append(Fs1, Ajouter, Fs).\n")


TRANCHE2 = "tests/plunit/test_tranche2_verificateur.pl"


def test_cas_reel_tranche2_avant_pr_190(arbre):
    r = arbre.controler(_tranche2("[X]>>memberchk(X, Retirer)"), TRANCHE2)
    attendre_alerte(r, 50, ["Retirer"], "faits_de_k/2", ["Ajouter", "Base"], nom=TRANCHE2)
    assert lignes_signalees(r, TRANCHE2) == {50}, r.sortie


def test_cas_reel_tranche2_corrige(arbre):
    attendre_rien(arbre.controler(_tranche2("{Retirer}/[X]>>memberchk(X, Retirer)"), TRANCHE2), TRANCHE2)


# --- négatifs et limites -------------------------------------------------------------------------------------------------------

NEGATIFS = {
    "declaree": "p(Seuil, L) :- maplist({Seuil}/[X]>>(X > Seuil), L).\n",
    "deux_declarees": "p(A, B, L) :- maplist({A, B}/[X]>>q(X, A, B), L).\n",
    "declaree_aux_deux_niveaux": "p(Cle, Ls) :- maplist({Cle}/[Xs]>>maplist({Cle}/[X]>>(X == Cle), Xs), Ls).\n",
    "declaree_sortie": "p(L, R) :- maplist({R}/[X]>>(R = X), L).\n",
    "locale": "p(L) :- maplist([X]>>(f(X, Tmp), g(Tmp)), L).\n",
    "locale_singleton": "p(L) :- maplist([X]>>f(X, _Reste), L).\n",
    "locale_imbriquee": "p(Ls) :- maplist([Xs]>>maplist([X]>>(f(X, Tmp), g(Tmp)), Xs), Ls).\n",
    "parametre": "p(L, M) :- maplist([X, Y]>>(Y = X), L, M).\n",
    "parametre_composé": "p(L) :- maplist([Cle-Val]>>q(Cle, Val), L).\n",
    "parametre_externe_declare_dedans": "p(L) :- maplist([B-Xs]>>maplist({B}/[X]>>(X < B), Xs), L).\n",
    "nom_du_parametre_repris_apres": "p(L) :- maplist([X]>>q(X), L), r(X), s(X).\n",
    "barre_oblique_chapeau": "p(Tx, L) :- maplist([E]>>call(\\Tx^q(Tx, E)), L), r(Tx).\n",
    "anonymes": "p(_, L) :- maplist([_]>>true, L), maplist([X]>>(X = f(_, _)), L).\n",
    "hors_lambda_seulement": "p(A, L, R) :- q(A), maplist([X, Y]>>(Y = X), L, R), r(A).\n",
    "nom_commun_a_deux_lambdas": ("p(L, M) :-\n    maplist([X]>>(f(X, Tmp), g(Tmp)), L),\n"
                                  "    maplist([Y]>>(f(Y, Tmp), g(Tmp)), M).\n"),
    "nom_commun_a_trois_lambdas": ("p(L) :- maplist([X]>>f(X, T), L), maplist([Y]>>f(Y, T), L), "
                                   "maplist([Z]>>f(Z, T), L).\n"),
    "nom_commun_a_deux_branches": "p(L) :- ( L == [] -> maplist([X]>>f(X, T), L) ; maplist([Y]>>g(Y, T), L) ).\n",
    "nom_commun_a_deux_lambdas_imbriquees": ("p(Ls) :- maplist([Xs]>>maplist([X]>>f(X, T), Xs), Ls), "
                                             "maplist([Ys]>>maplist([Y]>>f(Y, T), Ys), Ls).\n"),
    "nom_commun_a_deux_lambdas_de_directive": ":- maplist([X]>>(T = X), [a]), maplist([Y]>>(T = Y), [b]).\n",
    "parametre_lie_dans_le_corps": "p(L) :- cle(Cle), r(Cle), maplist([Cle]>>q(Cle), L).\n",
    "parametre_de_directive": ":- X = 1, writeln(X), maplist([X]>>writeln(X), [2]).\n",
    "sans_parametre": "p(L) :- maplist([]>>true, L).\n",
    "meme_nom_autre_clause": "p(Seuil) :- q(Seuil).\np2(L) :- maplist([X]>>(f(X, Seuil), g(Seuil)), L).\n",
    "decalage_arithmetique": "p(A, B, C) :- B is A >> 2, C is (B >> A) + A.\n",
    "barre_arithmetique_et_indicateur": "p(A, B, N/Ar) :- B is A / 2, functor(B, N, Ar).\n",
    "commentaire_et_chaine": "p(A, S) :- S = \"[X]>>q(X, A)\", r(A). % [X]>>q(X, A)\n",
    "directive_declaree": ":- Seuil = 3, include({Seuil}/[X]>>(X > Seuil), [1, 5], Gardes), writeln(Gardes).\n",
    "directive_locale": ":- maplist([X]>>(Y = X, writeln(Y)), [a]).\n",
    "fichier_vide": "",
}


@pytest.mark.parametrize("cas", list(NEGATIFS))
def test_aucune_alerte(arbre, cas):
    attendre_rien(arbre.controler(NEGATIFS[cas]))


# --- la lecture sans chargement ------------------------------------------------------------------------------------------------

@pytest.mark.parametrize("options", [(), ("--liste",)], ids=["sans_option", "liste"])
def test_rien_du_fichier_n_est_execute(arbre, tmp_path, options):
    temoin = (tmp_path / "temoin").as_posix()
    trace = f"open('{temoin}', write, S), close(S)"
    texte = (f":- {trace}.\n"
             f":- initialization(({trace})).\n"
             f":- initialization(({trace}), now).\n"
             f"term_expansion(_, _) :- {trace}, fail.\n"
             f"goal_expansion(_, _) :- {trace}, fail.\n"
             "p(Seuil, L) :- maplist([X]>>(X > Seuil), L).\n"
             ":- halt(0).\n")
    attendre_alerte(arbre.lancer(*options, arbre.ecrire(ESSAI, texte)), 6, ["Seuil"], "p/2")
    assert not os.path.exists(temoin), "le fichier contrôlé a été exécuté"


def test_operateurs_declares_par_le_fichier(arbre):
    texte = (":- module(essai, [op(700, xfx, ~~>)]).\n"
             ":- op(700, xfx, ===>).\n"
             "p(Seuil, L) :- maplist([X]>>(X ===> Seuil, X ~~> a), L).\n")
    attendre_alerte(arbre.controler(texte), 3, ["Seuil"], "p/2")


@pytest.mark.parametrize("texte", ["p( :- .\n", "p(A) :- q(A.\nr(S, L) :- maplist([X]>>(X > S), L).\n"],
                         ids=["seule", "avant_une_lambda"])
def test_erreur_de_syntaxe_n_est_pas_un_succes(arbre, texte):
    r = arbre.controler(texte)
    assert r.returncode != 0, r.sortie


def test_fichier_absent_n_est_pas_un_succes(arbre):
    r = arbre.lancer("tests/plunit/absent.pl")
    assert r.returncode != 0, r.sortie


@pytest.mark.parametrize("fautif_en_premier", [True, False])
def test_plusieurs_fichiers(arbre, fautif_en_premier):
    fautif = arbre.ecrire("tests/plunit/fautif.pl", "p(S, L) :- maplist([X]>>(X > S), L).\n")
    sain = arbre.ecrire("tests/plunit/sain.pl", "p(S, L) :- maplist({S}/[X]>>(X > S), L).\n")
    r = arbre.lancer(*([fautif, sain] if fautif_en_premier else [sain, fautif]))
    assert r.returncode == 1, r.sortie
    assert lignes_signalees(r, fautif) == {1}, r.sortie
    assert not lignes_signalees(r, sain), r.sortie


def test_seuls_les_fichiers_donnes_sont_controles(arbre):
    arbre.ecrire("tests/plunit/fautif.pl", "p(S, L) :- maplist([X]>>(X > S), L).\n")
    attendre_rien(arbre.controler("q(S, L) :- maplist({S}/[X]>>(X > S), L).\n"))


def test_fichier_donne_hors_des_dossiers_du_depot(arbre):
    nom = "ailleurs/essai.pl"
    attendre_alerte(arbre.controler("p(S, L) :- maplist([X]>>(X > S), L).\n", nom), 1, ["S"], "p/2", nom=nom)


@pytest.mark.skipif(shutil.which("git") is None, reason="git absent")
@pytest.mark.parametrize("declare,code", [("", 1), ("{S}/", 0)], ids=["fautif", "sain"])
def test_sans_argument_l_arbre_est_controle(arbre, declare, code):
    # lecture L6
    arbre.ecrire(ESSAI, f"p(S, L) :- maplist({declare}[X]>>(X > S), L).\n")
    for commande in (["init", "-q"], ["add", "-A"]):
        subprocess.run(["git", *commande], cwd=arbre.racine, check=True, capture_output=True)
    r = arbre.lancer()
    assert r.returncode == code, r.sortie
    assert lignes_signalees(r) == ({1} if code else set()), r.sortie


@pytest.mark.skipif(shutil.which("git") is None, reason="git absent")
@pytest.mark.parametrize("orpheline,code", [(False, 0), (True, 1)], ids=["liste_vide", "entree_orpheline"])
def test_arbre_sans_aucune_lambda(arbre, orpheline, code):
    # aucune lambda : 0, ou 1 si une entrée admise reste sans objet
    arbre.ecrire(ESSAI, "p(_, _).\n")
    if orpheline:
        arbre.admettre((ESSAI, "p/2", "Seuil", "[X]>>"))
    # l'outil copié dans l'arbre n'est pas suivi : seuls les essais le sont
    for commande in (["init", "-q"], ["add", "oedipamaas", "tests"]):
        subprocess.run(["git", *commande], cwd=arbre.racine, check=True, capture_output=True)
    r = arbre.lancer()
    assert r.returncode == code, r.sortie


# --- l'option --liste ----------------------------------------------------------------------------------------------------------

def test_liste_affiche_le_texte_de_la_lambda(arbre):
    r = arbre.lancer("--liste", arbre.ecrire(ESSAI, "p(Seuil, L) :- maplist([X]>>(X > Seuil), L).\n"))
    attendre_alerte(r, 1, ["Seuil"], "p/2")
    assert textes_affiches(r) == ["[X]>>(X > Seuil)"], r.sortie


@pytest.mark.parametrize("texte", [
    "p(Seuil, L) :- maplist([X]>>(X > Seuil), L).\n",
    "p(Seuil, L) :-\n    maplist([X]>>\n        ( X > Seuil,\n          X < 9 ), L).\n",
    "p(Seuil, L) :- maplist([X]>>(X \\== \"a\\\\b\", X \\== 'Été', X > Seuil), L).\n",
], ids=["une_ligne", "plusieurs_lignes", "guillemets_et_accents"])
def test_liste_le_texte_affiche_sert_d_entree(arbre, texte):
    nom = arbre.ecrire(ESSAI, texte)
    r = arbre.lancer("--liste", nom)
    affiches = textes_affiches(r)
    assert r.returncode == 1 and len(affiches) == 1, r.sortie
    arbre.admettre((ESSAI, "p/2", "Seuil", affiches[0]))
    r = arbre.lancer(nom)
    assert r.returncode == 0, f"Debut = {affiches[0]!r}\n{r.sortie}"


# --- la liste fermée -----------------------------------------------------------------------------------------------------------

DEUX_VARIABLES = "p(Bas, Haut, L) :- maplist([X]>>(X > Bas, X < Haut), L).\n"
UNE_VARIABLE = "p(Seuil, L) :- maplist([X]>>(X > Seuil), L).\n"
DEUX_LAMBDAS = "p(Seuil, L, M) :-\n    maplist([X]>>(X > Seuil), L),\n    maplist([Y]>>(Y < Seuil), M).\n"


@pytest.mark.parametrize("debut", ["[X]>>", "[X]>>(X > Seuil)"], ids=["prefixe", "texte_entier"])
def test_liste_entree_qui_couvre(arbre, debut):
    arbre.admettre((ESSAI, "p/2", "Seuil", debut))
    r = arbre.controler(UNE_VARIABLE)
    assert r.returncode == 0, r.sortie


def test_liste_couvre_toutes_les_variables(arbre):
    arbre.admettre((ESSAI, "p/3", "Bas", "[X]>>"), (ESSAI, "p/3", "Haut", "[X]>>"))
    r = arbre.controler(DEUX_VARIABLES)
    assert r.returncode == 0, r.sortie


def test_liste_couverture_partielle(arbre):
    arbre.admettre((ESSAI, "p/3", "Bas", "[X]>>"))
    attendre_alerte(arbre.controler(DEUX_VARIABLES), 1, ["Haut"], "p/3")


def test_liste_une_entree_par_lambda(arbre):
    arbre.admettre((ESSAI, "p/3", "Seuil", "[X]>>"), (ESSAI, "p/3", "Seuil", "[Y]>>"))
    r = arbre.controler(DEUX_LAMBDAS)
    assert r.returncode == 0, r.sortie


@pytest.mark.parametrize("admise,autre", [("[X]>>", 3), ("[Y]>>", 2)], ids=["la_premiere", "la_seconde"])
def test_liste_une_entree_ne_couvre_qu_une_lambda(arbre, admise, autre):
    arbre.admettre((ESSAI, "p/3", "Seuil", admise))
    attendre_alerte(arbre.controler(DEUX_LAMBDAS), autre, ["Seuil"], "p/3")


def test_liste_une_entree_et_deux_lambdas_de_meme_texte(arbre):
    arbre.admettre((ESSAI, "p/3", "Seuil", "[X]>>"))
    r = arbre.controler("p(Seuil, L, M) :- maplist([X]>>(X > Seuil), L), maplist([X]>>(X > Seuil), M).\n")
    assert r.returncode == 1, r.sortie


def test_liste_entree_ne_couvre_pas_un_autre_predicat(arbre):
    arbre.admettre((ESSAI, "p/2", "Seuil", "[X]>>"))
    r = arbre.controler(UNE_VARIABLE + "q(Seuil, L) :- maplist([X]>>(X > Seuil), L).\n")
    attendre_alerte(r, 2, ["Seuil"], "q/2")


@pytest.mark.parametrize("entree", [(ESSAI, "p/2", "Autre", "[X]>>"), (ESSAI, "p/3", "Seuil", "[X]>>"),
                                    (ESSAI, "q/2", "Seuil", "[X]>>"), ("tests/plunit/autre.pl", "p/2", "Seuil", "[X]>>"),
                                    (ESSAI, "p/2", "Seuil", "[Y]>>"), (ESSAI, "p/2", "Seuil", "X > Seuil")],
                         ids=["mauvaise_variable", "mauvaise_arite", "mauvais_predicat", "mauvais_fichier", "mauvais_debut",
                              "milieu_du_texte"])
def test_liste_entree_a_cote(arbre, entree):
    arbre.admettre(entree)
    attendre_alerte(arbre.controler(UNE_VARIABLE), 1, ["Seuil"], "p/2")


@pytest.mark.parametrize("texte,debut", [
    ("p(Seuil, L) :- maplist({Seuil}/[X]>>(X > Seuil), L).\n", "[X]>>"),
    ("p(Seuil, L) :- maplist({Seuil}/[X]>>(X > Seuil), L).\n", "{Seuil}/[X]>>"),
    ("p(_, _).\n", "[X]>>"),
], ids=["variable_declaree_depuis", "entree_sur_la_lambda_saine", "lambda_disparue"])
def test_liste_entree_orpheline(arbre, texte, debut):
    arbre.admettre((ESSAI, "p/2", "Seuil", debut))
    r = arbre.controler(texte)
    assert r.returncode == 1, r.sortie
    assert mot("Seuil", r.sortie) and "p/2" in r.sortie, r.sortie


def test_liste_entree_orpheline_a_cote_d_une_entree_qui_couvre(arbre):
    arbre.admettre((ESSAI, "p/2", "Seuil", "[X]>>"), (ESSAI, "p/2", "Disparue", "[X]>>"))
    r = arbre.controler(UNE_VARIABLE)
    assert r.returncode == 1, r.sortie
    assert mot("Disparue", r.sortie), r.sortie


# --- propriété générale : des clauses tirées au hasard -------------------------------------------------------------------------

# signalées : de la tête (déclarée nulle part), produite avant la lambda, consommée après, paramètre figurant dans la tête ;
# les autres ne le sont pas (entre_lambdas : dans deux lambdas de la clause et nulle part ailleurs)
PERDUES = ("tete", "avant", "apres")
SIGNALEES = PERDUES + ("parametre_tete",)
ROLES = SIGNALEES + ("declaree", "locale", "entre_lambdas", "parametre", "dehors", "chapeau")
ENVELOPPES = ("maplist({lam}, L)", "include({lam}, L, _)", "exclude({lam}, L, _)", "foldl({lam}, L, 0, _)",
              "forall(member(E0, L), call({lam}, E0))", "\\+ call({lam}, L)", "( L == [] -> true ; maplist({lam}, L) )")


def engendrer_clause(alea, i):
    """La clause, son indicateur, les variables signalées et le début attendu du texte de la lambda fautive (ou des fautives)."""
    roles = {f"V{i}x{j}": alea.choice(ROLES) for j in range(alea.randint(1, 5))}
    de = lambda *r: [v for v, role in roles.items() if role in r]
    buts = [f"u({v})" for v in de(*PERDUES, "declaree", "parametre", "parametre_tete")]
    buts += [f"v({v}), w({v})" for v in de("locale")]
    buts += [f"v({v})" for v in de("entre_lambdas")]
    buts += [f"call(\\{v}^u({v}))" for v in de("chapeau")]
    if alea.random() < 0.3:
        buts.append("z(E, _)")
    alea.shuffle(buts)
    declarees = de("declaree")
    barre = "{%s}/" % ", ".join(declarees) if declarees else alea.choice(["", "{}/"])
    parametres = ", ".join(["E"] + de("parametre", "parametre_tete"))
    lam = f"{barre}[{parametres}]>>({', '.join(buts) or 'true'})"
    # imbriquée : la lambda extérieure déclare au moins ce que l'intérieure déclare (pas de paramètre de la tête : ambigu ici)
    if not de("parametre_tete") and alea.random() < 0.25:
        externes = declarees + (de(*PERDUES) if alea.random() < 0.5 else [])
        lam = "{%s}/[Z]>>maplist(%s, Z)" % (", ".join(externes), lam)
    en_tete = ("tete", "declaree", "dehors", "chapeau", "parametre_tete")
    tete = ", ".join(de(*en_tete) + ["L"])
    corps = [f"produit({v})" for v in de("avant")]
    corps.append(alea.choice(ENVELOPPES).format(lam=lam))
    if de("entre_lambdas"):
        corps.append("maplist([F]>>(%s), L)" % ", ".join(f"w({v})" for v in de("entre_lambdas")))
    corps += [f"consomme({v})" for v in de("apres", "dehors")]
    arite = len(de(*en_tete)) + 1
    return f"gen{i}({tete}) :- {', '.join(corps)}.", f"gen{i}/{arite}", set(de(*SIGNALEES))


@pytest.mark.parametrize("graine", sorted({20270101, int(os.environ.get("OEDIPAMAAS_GRAINE_LAMBDAS", "31"))}))
def test_generateur(arbre, graine):
    alea = random.Random(graine)
    clauses = [engendrer_clause(alea, i) for i in range(150)]
    lignes = {n for n, (_, _, perdues) in enumerate(clauses, 1) if perdues}
    variables = set().union(*(perdues for _, _, perdues in clauses))
    assert lignes and len(lignes) < len(clauses), f"graine {graine} : tirage sans les deux sortes de clauses"
    r = arbre.controler("".join(texte + "\n" for texte, _, _ in clauses))

    def exemple(ns):
        return "\n".join(clauses[n - 1][0] for n in sorted(ns, key=lambda n: len(clauses[n - 1][0]))[:3])

    rapport = f"graine {graine} (OEDIPAMAAS_GRAINE_LAMBDAS)"
    assert r.returncode == 1, f"{rapport}, code {r.returncode}\n{r.sortie}"
    vues = lignes_signalees(r)
    assert not lignes - vues, f"{rapport} : non signalées\n{exemple(lignes - vues)}"
    assert not vues - lignes, f"{rapport} : signalées à tort\n{exemple(vues - lignes)}"
    citees = set(re.findall(r"(?<!\w)V\d+x\d+(?!\w)", r.sortie))
    assert citees == variables, f"{rapport} : variables en moins {sorted(variables - citees)}, en trop {sorted(citees - variables)}"
    oublies = [ind for _, ind, perdues in clauses if perdues and not re.search(rf"(?<!\w){ind}(?!\d)", r.sortie)]
    assert not oublies, f"{rapport} : prédicats non cités {oublies[:10]}"


def test_generateur_entrees_admises(arbre):
    # la liste fermée bâtie d'après le tirage et les textes de --liste couvre tout ; amputée d'une entrée, elle ne couvre plus
    alea = random.Random(int(os.environ.get("OEDIPAMAAS_GRAINE_LAMBDAS", "20270101")))
    clauses = [engendrer_clause(alea, i) for i in range(60)]
    nom = arbre.ecrire(ESSAI, "".join(c + "\n" for c, _, _ in clauses))
    attendues = {(n, v) for n, (_, _, perdues) in enumerate(clauses, 1) for v in perdues}
    # le début de chaque lambda fautive, lu dans --liste (chaque alerte est suivie du texte de sa lambda)
    r = arbre.lancer("--liste", nom)
    blocs = re.findall(r"essai\.pl:(\d+): (\S+) : [^\n]*?(V\d+x\d+)\n\s*lambda : ([^\n]*)", r.stdout)
    assert attendues == {(int(n), v) for n, _, v, _ in blocs}, r.sortie
    entrees = [(ESSAI, ind, v, texte.rstrip()) for _, ind, v, texte in blocs]
    arbre.admettre(*entrees)
    r = arbre.lancer(nom)
    assert r.returncode == 0, r.sortie
    retiree = entrees.pop(alea.randrange(len(entrees)))
    arbre.admettre(*entrees)
    r = arbre.lancer(nom)
    assert r.returncode == 1 and mot(retiree[2], r.sortie), f"{retiree}\n{r.sortie}"
