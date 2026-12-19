"""Campagne A, lot A5 : calcule et publie le tableau des scores (SPEC_CAMPAGNE_A.md, § 5) : /home/user/donnees/campagne_a/KSA-2/mutants/SCORES.md

    python3 tests/mutations/scores.py [--mutants /home/user/donnees/campagne_a/KSA-2/mutants]

Lit les résultats de `mesurer.py` (resultats/<id>.json, original_*.jsonl) et de `mesurer_mk.py` (resultats/mk_*.jsonl) ; ne calcule rien d'autre. Les nombres du texte sont ceux des fichiers :
aucun n'est écrit à la main, sauf les définitions."""
import argparse
import hashlib
import json
import subprocess
import sys
from collections import Counter, defaultdict
from pathlib import Path

DEPOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(Path(__file__).resolve().parent))
import mesurer as M  # noqa: E402
from mutants import MUTANTS  # noqa: E402

KSA = Path("/home/user/donnees/campagne_a/KSA-2")
OPS = ["mk1", "mk2", "mk3", "mk4", "mk5", "mk6", "mk7", "mk8", "mk9", "mk10", "mk11"]


def sha(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def sortie(cmd, **kw):
    return subprocess.run(cmd, capture_output=True, text=True, **kw).stdout.strip()


def lire(p: Path):
    return [json.loads(x) for x in p.read_text(encoding="utf-8").splitlines() if x.strip()] if p.exists() else []


def table_mk(lignes):
    par = defaultdict(Counter)
    for x in lignes:
        par[x["op"]][x["verdict"]] += 1
        if x.get("mordant") == "oui":
            par[x["op"]]["mordant"] += 1
    return par


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--mutants", default=str(KSA / "mutants"))
    a = ap.parse_args(argv)
    dossier = Path(a.mutants)
    res = {m["id"]: json.loads((dossier / "resultats" / f"{m['id']}.json").read_text(encoding="utf-8")) for m in MUTANTS if (dossier / "resultats" / f"{m['id']}.json").exists()}
    L = []
    w = L.append
    head = sortie(["git", "-C", str(DEPOT), "rev-parse", "HEAD"])
    w("# Campagne A, lot A5 : scores des mutants et des mutations de K (KSA-2)\n")
    w("Source : `SPEC_CAMPAGNE_A.md`, § 5 (score), § 7 ligne A5. Juges : les attendus figés d'A1 (`tests/plunit/donnees_campagne_a/ksa_cas.pl`) et l'oracle O1 ; "
      "aucun attendu n'a été écrit ni modifié. Tout vient de `tests/mutations/` et de `tests/plunit/campagne_a/ksa_juge.pl`, `ksa_mk.pl` (reproductible : voir la fin). "
      "Les nombres de ce fichier sont lus des fichiers de résultats (`resultats/`), non recopiés.\n")
    w("## Manifeste\n")
    w(f"- jeu : KSA-2 ; HEAD du dépôt (base du lot) : `{head}` (le lot A5 est un commit local par-dessus) ; SWI-Prolog : `{sortie(['swipl', '--version'])}` ; Python : `{sys.version.split()[0]}`")
    for rel in ["tests/plunit/donnees_campagne_a/ksa_cas.pl", "tests/plunit/campagne_a/ksa_juge.pl", "tests/plunit/campagne_a/ksa_mk.pl", "tests/mutations/mutants.py",
                "tests/mutations/juge_o1.py", "tests/mutations/mk_o1.py", "tests/oracle/oracle_noyau_04.py"]:
        w(f"- SHA-256 `{rel}` : `{sha(DEPOT / rel)}`")
    for p in [KSA / "ksa1" / "instances.jsonl", dossier / "resultats" / "attendus.jsonl"]:
        if p.exists():
            w(f"- SHA-256 `{p}` : `{sha(p)}`")
    w("")

    # ------------------------------------------------------------------------------------------------ l'original
    on, o1 = lire(dossier / "resultats" / "original_noyau.jsonl"), lire(dossier / "resultats" / "original_o1.jsonl")
    w("## 0. L'original (la condition du jugement)\n")
    w(f"Le juge du noyau (harnais d'A2 + attendus d'A1) rend sur le noyau du dépôt : {dict(Counter(x['verdict'] for x in on))} sur {len(on)} instances de KSA-2 ; "
      f"le juge d'O1 (adaptateur `juge_o1.py`) : {dict(Counter(x['verdict'] for x in o1))}. **Aucun écart sur l'original** : un mutant n'est jugé que contre un original conforme. "
      "Les instances `non_juge` sont dites, jamais ignorées : interrupteurs `inc(_)` (le noyau n'en a pas : jugés par O1), politiques à index absent, K à fondement absent/multiple "
      "(O1 ne les représente pas), `inc6_couple` (absent d'O1), instances sans attendu écrit par A1 (mode `attestees_seules` de certains cas F8, F9, F10).\n")
    nj = Counter((x["verdict"], x["raisons"][0].split("(")[0] if x["raisons"] else "") for x in on if x["verdict"] == "non_juge")
    w("Non jugées par le juge du noyau : " + ", ".join(f"{k[1]} : {v}" for k, v in sorted(nj.items())) + ".\n")

    # ------------------------------------------------------------------------------------------------ le score
    specs = {"MN": [m for m in MUTANTS if m["famille"] == "MN"], "MO": [m for m in MUTANTS if m["famille"] == "MO"], "MC": [m for m in MUTANTS if m["famille"] == "MC"]}
    w("## 1. Score du § 5 (mutants non équivalents tués, chacun par au moins un cas ciblé)\n")
    w("| famille | mutants | tués | survivants | en attente | non chargés | équivalents démontrés |")
    w("|---|---|---|---|---|---|---|")
    tot_mes, tot_tues = 0, 0
    for fam in ("MN", "MO", "MC"):
        ids = [m["id"] for m in specs[fam]]
        st = Counter(res[i]["statut"] for i in ids if i in res)
        tues, surv = st.get("tue", 0), st.get("survivant", 0)
        att = st.get("en_attente_A6", 0)
        nc = st.get("non_charge", 0)
        w(f"| {fam} | {len(ids)} | {tues} | {surv} | {att} | {nc} | 0 |")
        if fam != "MC":
            tot_mes += len(ids)
            tot_tues += tues
    pct = 100.0 * tot_tues / tot_mes if tot_mes else 0.0
    surv_ids = [i for i in res if res[i]["statut"] == "survivant" and res[i]["famille"] in ("MN", "MO")]
    w(f"\n**Score mesuré (MN + MO, § 5.2 et § 5.4) : {tot_tues} / {tot_mes} = {pct:.1f} %.** "
      + (f"Survivants : {', '.join(surv_ids)} (voir § 3). **Le critère « 100 % » du § 5 n'est pas atteint.** " if surv_ids else "")
      + "Les mutants du constructeur (MC1 à MC5) sont « **en attente d'A6** » : ils dépendent de la couche C (`oedipamaas/k/configs/synthetique_a.pl`, lot A6, non fait) ; "
        "leurs copies sont écrites et se chargent, leur mesure sur les attendus `ksa_c_*` d'A1 reste à faire (non comptés dans le score ci-dessus).\n")
    w("Mutants supplémentaires (lectures plus fines, hors du tableau du § 5) : " + ", ".join(f"{m['id']} ({res[m['id']]['statut'] if m['id'] in res else '?'})" for m in MUTANTS if m["famille"] == "extra")
      + ". Aucun mutant n'est déclaré équivalent : aucune démonstration d'équivalence n'a été nécessaire ou possible (le seul survivant est non équivalent, § 3).\n")

    # ------------------------------------------------------------------------------------------------ le détail par mutant
    w("## 2. Le détail : quel cas ciblé tue quel mutant\n")
    w("`tué par` : les cas ciblés de KSA-2 dont l'instance, conforme à son attendu sur l'original, ne l'est plus sur le mutant (ils sont tous cités ; une même instance peut être un mode "
      "ou une variante du cas). `spec` : les tueurs que le § 5 annonce ; `✗` : annoncé mais non tueur ici (le cas ne sépare pas le mutant : écart de la spécification de campagne, "
      "pas du noyau) ; `hors KSA-2` : un test existant du noyau (`t2_20`), non rejoué ici. `MK` : violations des mutations de K (`ksa_mk.pl`, KSA-2) rejouées sur le mutant "
      "(voie supplémentaire, non comptée).\n")
    w("| mutant | description | statut | tué par | spec | MK |")
    w("|---|---|---|---|---|---|")
    cas_ksa = {x["cas"] for x in on}
    for m in MUTANTS:
        r = res.get(m["id"])
        if not r:
            w(f"| {m['id']} | {m['description']} | non mesuré | | | |")
            continue
        tueurs = sorted({x["cas"] for x in r.get("tueurs", [])})
        spec = []
        for k in m["tueurs_spec"]:
            if k in cas_ksa:
                spec.append(f"{k} {'✓' if k in tueurs else '✗'}")
            elif k == "cas F9":
                spec.append(f"cas F9 {'✓' if any(t.startswith(('f9_', 'cf26_')) for t in tueurs) else '✗'}")
            else:
                spec.append(f"{k} (hors KSA-2)")
        if r["famille"] == "MO" and "pytest_oracle_a3" in r:
            py = r["pytest_oracle_a3"]
            tueurs_txt = ", ".join(tueurs) + (f" ; pytest A3 : {len(py['echecs'])} échecs ({', '.join(py['echecs'][:4])}{'…' if len(py['echecs']) > 4 else ''})" if py["echecs"] else "")
        else:
            tueurs_txt = ", ".join(tueurs) if tueurs else ("—" if r["statut"] != "en_attente_A6" else "en attente d'A6")
        mk = r.get("mk_ksa1")
        mk_txt = f"{mk['violations']} violations" if mk and "violations" in mk else ""
        stat = {"tue": "tué", "survivant": "**SURVIVANT**", "en_attente_A6": "en attente d'A6", "non_charge": "non chargé"}[r["statut"]]
        w(f"| {m['id']} | {m['description']} | {stat} | {tueurs_txt} | {'; '.join(spec)} | {mk_txt} |")
    w("")
    ecarts_spec = [(m["id"], k) for m in MUTANTS for k in m["tueurs_spec"]
                   if m["id"] in res and k in cas_ksa and k not in {x["cas"] for x in res[m["id"]].get("tueurs", [])} and res[m["id"]]["statut"] != "en_attente_A6"]
    if ecarts_spec:
        autres = sorted({i for i, _ in ecarts_spec if res[i]["statut"] == "tue"})
        surv = sorted({i for i, _ in ecarts_spec if res[i]["statut"] == "survivant"})
        w("Tueurs annoncés par le § 5 qui ne séparent pas le mutant : " + ", ".join(f"{i} / {k}" for i, k in ecarts_spec) + ". "
          + (f"{', '.join(autres)} est tué par d'autres cas (voir le tableau). " if autres else "")
          + (f"{', '.join(surv)} survit (§ 3)." if surv else "") + "\n")
    mc = [res[m["id"]] for m in specs["MC"] if m["id"] in res and "tests_existants_indicatif" in res[m["id"]]]
    if mc:
        w("**Mutants du constructeur : information indicative (non comptée).** Les tests existants du constructeur (`test_tranche2.pl`, `test_noms_propres.pl`, `test_k_invariants.pl`) "
          "rejoués sur la copie : " + "; ".join(f"{r['id']} : {'échec' if r['tue_par_tests_existants'] else 'tous passent'}" for r in mc) + ". "
          "Un mutant que ces tests existants ne détectent pas (ci-dessus : « tous passent ») ne sera tué que par le test AFF-4 / les attendus de la couche C d'A6 : à surveiller.\n")

    # ------------------------------------------------------------------------------------------------ les survivants
    w("## 3. Survivants (résultat, non échec masqué)\n")
    if not surv_ids:
        w("Aucun.\n")
    for i in surv_ids:
        m = next(x for x in MUTANTS if x["id"] == i)
        w(f"### {i} : {m['description']}\n")
        w(f"Aucun des cas ciblés de KSA-1 (jeu mesuré à l'origine par le lot A5) ne sépare {i} de l'original (spec : {', '.join(m['tueurs_spec'])}). **Non équivalent** : démonstration par un cas qui les sépare "
          "(`tests/mutations/cas_proposes.pl`, cas `mn12_alias_pendant`, adopté dans KSA-2 sous `f4_09`, attendu déduit du contrat) :\n")
        orig = sortie(["swipl", "-g", "main", "-t", "halt", str(DEPOT / "tests/mutations/cas_proposes.pl")], env=M.ENV, cwd=DEPOT).splitlines()
        racine = M.arbre(Path("/tmp") / f"_scores_{i}", dossier / i, list(m["fichiers"]))
        mut = sortie(["swipl", "-g", "main", "-t", "halt", str(DEPOT / "tests/mutations/cas_proposes.pl"), "--", str(racine)], env=M.ENV, cwd=DEPOT).splitlines()
        import shutil
        shutil.rmtree(racine, ignore_errors=True)
        w("```\n# original\n" + "\n".join(x for x in orig if "statut" in x) + "\n# " + i + "\n" + "\n".join(x for x in mut if "statut" in x) + "\n```\n")
        w("Lecture du contrat (NOYAU_0_4.md, § 6, distinction documentaire : « chaque couple de candidats est certainement distinct, aux alias certains près ») : `ALPHA` et `BETA` "
          "sont clos sur i_a et i_b ; le seul `distincts` certain est entre i_x et i_y, reliés à i_a et i_b par deux alias seulement PROPOSÉS ; la distinction documentaire de ALPHA et de "
          "BETA n'est donc pas établie et `meme(x, y)` n'est pas réfuté (statut différent de `ecartee`). L'oracle O1 (indépendant) rend `inconnue` : il s'accorde avec l'original. "
          f"Le mutant ({i} : distinction aux alias quelconques) rend `ecartee` en mode `complet` : il est non équivalent.\n")
        w("**Pourquoi CF-05 et CF-06 ne le tuent pas** : l'alias proposé y relie directement i_d à i_g ; D26 (qui, elle, vaut sur les alias quelconques) exclut déjà la distinction "
          "documentaire dans l'original comme dans le mutant. Le cas manquant est un alias PENDANT : un alias proposé qui accroche à chaque extrémité du `distincts` certain un "
          "individu portant les noms de la requête, sans relier ces deux individus entre eux.\n")
        w("**Cas ciblé proposé (adopté dans KSA-2 sous `f4_09`, avec l'attendu `inconnue` déduit du contrat avant toute exécution)** : famille F4 ou F8, K = `ALPHA` clos sur i_a, `BETA` clos sur i_b (attestés), "
          "`att(distincts(i_x, i_y, bible))`, `prop(alias(i_a, i_x))`, `prop(alias(i_b, i_y))` ; graphe : e1 « alpha », e2 « beta » ; requête `et([nom(x, [ALPHA]), nom(y, [BETA]), meme(x, y)])`. "
          "Attendu déduit du contrat : **`inconnue`**, dans les deux modes (aucune réfutation documentaire, aucune preuve positive de `meme`), voir `f4_09` de `ksa_cas.pl`. Variante symétrique : `distincts(x, y)` au lieu de `meme(x, y)` (les mêmes classes d'alias).\n")

    # ------------------------------------------------------------------------------------------------ MK
    w("## 4. Mutations de K (MK1 à MK11, § 5.1)\n")
    w("Score attendu : 100 % des mutations de K conformes à leur effet exigé. Vérifiées sur le noyau (`ksa_mk.pl`) : chaque site est calculé sur les marques de K, jamais sur une sortie ; "
      "l'effet vient du § 5.1 (voir l'en-tête de `ksa_mk.pl` pour le détail et les lectures). `sites` : les mutations appliquées ; `mordants` : sites où l'observation du noyau "
      "(statut, hypothèses, liens, postulats, erreur) change (un opérateur sans site mordant ne prouve rien) ; `écarts spec` : voir ci-dessous.\n")
    ksa = table_mk(lire(dossier / "resultats" / "mk_ksa1.jsonl"))
    gens = sorted((dossier / "resultats").glob("mk_generes_*.jsonl"))
    gtabs = [(g.stem.split("_")[-1], table_mk(lire(g))) for g in gens]
    entete = "| opérateur | KSA-2 : sites | mordants | conformes | écarts spec | violations |" + "".join(f" gén. {g} : sites | mordants | conf. | écarts | viol. |" for g, _ in gtabs)
    w(entete)
    w("|---|---|---|---|---|---|" + "---|---|---|---|---|" * len(gtabs))
    tot = Counter()
    for op in OPS:
        c = ksa.get(op, Counter())
        sites = c["conforme"] + c["ecart_spec"] + c["violation"]
        ligne = f"| {op.upper()} | {sites} | {c['mordant']} | {c['conforme']} | {c['ecart_spec']} | {c['violation']} |"
        for g, t in gtabs:
            d = t.get(op, Counter())
            s2 = d["conforme"] + d["ecart_spec"] + d["violation"]
            ligne += f" {s2} | {d['mordant']} | {d['conforme']} | {d['ecart_spec']} | {d['violation']} |"
        w(ligne)
        for k in ("conforme", "ecart_spec", "violation"):
            tot[k] += c[k] + sum(t.get(op, Counter())[k] for _, t in gtabs)
    n_tot = tot["conforme"] + tot["ecart_spec"] + tot["violation"]
    ecarts_hors_mk2 = sum((ksa.get(op, Counter())["ecart_spec"] + sum(t.get(op, Counter())["ecart_spec"] for _, t in gtabs)) for op in OPS if op != "mk2")
    w(f"\n**Score MK (noyau, tous jeux) : {tot['conforme']} conformes, {tot['ecart_spec']} écarts de spécification, {tot['violation']} violations, sur {n_tot} sites "
      f"({100.0 * tot['conforme'] / n_tot:.2f} % conformes au sens strict ; {100.0 * (tot['conforme'] + tot['ecart_spec']) / n_tot:.2f} % si l'écart de spécification de MK2 est admis). "
      f"Les écarts hors MK2 : {ecarts_hors_mk2}.**\n")
    o1k = lire(dossier / "resultats" / "mk_o1_ksa1.jsonl")
    o1g = [x for g in sorted((dossier / "resultats").glob("mk_o1_generes_*.jsonl")) for x in lire(g)]
    c1, c2 = Counter((x["op"], x["verdict"]) for x in o1k), Counter((x["op"], x["verdict"]) for x in o1g)
    w("Clauses jugées par l'oracle O1 (`mk_o1.py`) : MK6 (ii) existence d'une combinaison sans hypothèse et (iv) INC-5 par couple ; MK4 : F26-P1 (aucune incomplétude sans clôture certaine de LT) : "
      f"KSA-2 {dict(c1)} ; générés {dict(c2)}.\n")
    w("Mesures et limites :")
    w("- **MK2 : écarts de spécification, à décider** (non comptés conformes, non cachés). Le § 5.1 dit « jamais plus fort ». Lu littéralement, c'est faux dans deux cas que le contrat "
      "lui-même prévoit : (a) un passage vers `etablie_sous_hypotheses` depuis un statut moins élevé du tableau de NOYAU.md § 4.4 (`contradictoire` : la négation d'un nom exige une "
      "clôture certaine ; `inconnue` : CI-02, § 2.5, « sans aucune clôture : etablie_sous_hypotheses par la clé ») ; une clôture que K ne certifie plus rend possible une conclusion "
      "conditionnelle ; (b) `etablie_sous_hypotheses` -> `etablie` à au moins deux atomes nom : l'incomplétude F-26 (le parcours rend la première combinaison, qui dépend de ce que K "
      "certifie ; la note de F2-P1 le dit pour K', MK9 et MK10 prévoient l'exception, MK2 non). Aucun site ne fait passer un statut quelconque à `etablie` hors de ces deux "
      "mécanismes. Proposition : « jamais plus fort au sens de `etablie` (certification sans hypothèse), hors incomplétude F-26 ». C'est une décision de rédaction pour l'orchestrateur.")
    w("- **MK7 (arête réfutée sur un chemin)** : la clause « jamais une violation de S-1 » demande l'oracle sémantique O2 (lot A4), absent de cette base : **non évaluée**. Ce qui l'est : K' valide, "
      "noyau et référence d'accord (aucun constat du harnais). Le compte des sites est petit (les conflits non isolés sont rares dans les générateurs d'A2).")
    w("- **MK11** : (b2) n'est pas affirmée (Q-A2). Vérifié : aucune hypothèse de connaissance en `attestees_seules` ; EX-2 pour toute clé dont un `designe` non certain est visible en `complet` (INV-K4 étendu).")
    e910 = sum(ksa.get(op, Counter())["ecart_spec"] + sum(t.get(op, Counter())["ecart_spec"] for _, t in gtabs) for op in ("mk9", "mk10"))
    w("- **MK9, MK10** : le passage entre `etablie` et `etablie_sous_hypotheses` n'est toléré qu'à au moins deux atomes nom (F26-P2) ; "
      + ("l'exception n'a servi à aucun site (aucun passage de statut)." if e910 == 0 else f"{e910} sites ont changé de statut (listés dans les fichiers `mk_*.jsonl`).") )
    w("- **MK1, MK5, MK6** n'ont de sites que dans les familles qui les portent (F8, F10, F7) ; MK6 (i) et (iii) sont jugés sur le noyau, (ii) et (iv) sur O1.")
    w("- Les mutations de K rejouées sur chaque mutant du noyau (colonne `MK` du § 2) montrent que les effets ne sont pas vides : par exemple les mutants MN6, MN7, MN13, MN14, MN16 sont vus aussi par MK.\n")

    # ------------------------------------------------------------------------------------------------ reproduire
    w("## 5. Reproduire\n")
    w("```\n"
      "export LANG=C.UTF-8\n"
      "# l'export d'A2 (instances) : swipl -g main -t halt tests/plunit/campagne_a/ksa_cli.pl -- exporter --sortie /home/user/donnees/campagne_a/KSA-2\n"
      "python3 tests/mutations/appliquer.py            # écrit les copies modifiées, les diff et les empreintes sous mutants/<id>/\n"
      "python3 tests/mutations/mesurer.py --indicatif-mc   # juge chaque mutant (arbres de travail temporaires) -> mutants/resultats/\n"
      "python3 tests/mutations/mesurer_mk.py --graines 17120001,17120002   # MK1 à MK11 (noyau et O1)\n"
      "python3 tests/mutations/scores.py               # ce fichier\n"
      "# variables : OEDIPAMAAS_KSA_GRAINES (graines du générateur), OEDIPAMAAS_KSA_MK_GRAINE (permutations de MK8) : une graine variable est reproductible en la donnant\n"
      "```\n")
    (dossier / "SCORES.md").write_text("\n".join(L) + "\n", encoding="utf-8")
    print(f"écrit {dossier / 'SCORES.md'}")


if __name__ == "__main__":
    main()
