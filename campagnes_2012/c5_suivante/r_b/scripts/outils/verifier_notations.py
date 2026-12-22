#!/usr/bin/env python3
"""Contrôle d'un fichier phase1_*.jsonl (annotation R-B, phase 1).

Spécification : CONSIGNE_RB_PHASE1.md, section « Sortie, une ligne JSON par notation » et règles 1, 2, 5 et 8 ;
PROTOCOLE_C5_SUIVANTE_RAPPEL.md, § 10.2. Aucune sortie de moteur n'est lue.

    verifier_notations.py phase1_A.jsonl [--textes feuilles/complet/A/textes.jsonl]

Erreur (code de sortie 1) : ce que la consigne impose n'est pas respecté. Avertissement : à relire, sans rejet.
Avec --textes : chaque texte de la feuille doit avoir au moins une ligne, et aucun texte étranger n'est admis.
"""

import argparse
import json
import os
import sys

# -I retire le dossier du script du chemin d'import.
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import chercher_iconclass as ci  # noqa: E402

# Consigne, « Sortie » : champs d'une ligne avec notation, et d'une ligne pour un texte sans notation.
CHAMPS = ("id_texte", "notation", "libelle", "extrait", "certitude", "rattachement", "source", "alternative_de", "remarque")
CHAMPS_VIDE = ("id_texte", "notation", "remarque")
CERTITUDES = ("forte", "faible")
SOURCES = ("description", "titre")
RATTACHEMENTS = ("exact", "approche")  # consigne 0.2, règle 11


def sans_doublon_de_cle(paires):
    cles = [k for k, _ in paires]
    if len(cles) != len(set(cles)):
        raise ValueError("champ répété dans l'objet")
    return dict(paires)


def lire_textes(chemin):
    with open(chemin, encoding="utf-8") as f:
        return {d["id_texte"]: d for d in (json.loads(l) for l in f if l.strip())}


def verifier(lignes, ic, textes=None):
    """Renvoie (erreurs, avertissements, comptes) ; chaque message commence par le numéro de ligne."""
    erreurs, avertissements = [], []
    par_texte, vides = {}, {}
    n_lignes = n_notations = 0
    for numero, brute in enumerate(lignes, 1):
        if not brute.strip():
            avertissements.append("ligne %d : ligne vide" % numero)
            continue
        n_lignes += 1

        def erreur(message):
            erreurs.append("ligne %d : %s" % (numero, message))

        def avertir(message):
            avertissements.append("ligne %d : %s" % (numero, message))

        try:
            d = json.loads(brute, object_pairs_hook=sans_doublon_de_cle)
        except ValueError as e:
            erreur("JSON non valide (%s)" % e)
            continue
        if not isinstance(d, dict):
            erreur("la ligne n'est pas un objet JSON")
            continue
        identifiant = d.get("id_texte")
        if not isinstance(identifiant, str) or not identifiant:
            erreur("« id_texte » absent ou vide")
            continue
        texte = None
        if textes is not None:
            texte = textes.get(identifiant)
            if texte is None:
                erreur("texte inconnu de la feuille : %s" % identifiant)
        if "notation" not in d:
            erreur("champ « notation » absent")
            continue
        notation = d["notation"]
        attendus = CHAMPS_VIDE if notation is None else CHAMPS
        manquants = [c for c in attendus if c not in d]
        en_trop = sorted(c for c in d if c not in attendus)
        if manquants:
            erreur("champs absents : %s" % ", ".join(manquants))
        if en_trop:
            erreur("champs non prévus par la consigne : %s" % ", ".join(en_trop))
        if "remarque" in d and not isinstance(d["remarque"], str):
            erreur("« remarque » doit être une chaîne")

        # Règle 8 : « Vide permis [...] liste vide et une remarque ».
        if notation is None:
            if identifiant in vides:
                erreur("deux lignes « sans notation » pour %s" % identifiant)
            if isinstance(d.get("remarque"), str) and not d["remarque"].strip():
                erreur("un texte sans notation demande une remarque (règle 8)")
            vides[identifiant] = numero
            continue

        n_notations += 1
        if not isinstance(notation, str):
            erreur("« notation » doit être une chaîne ou null")
            continue
        connues = par_texte.setdefault(identifiant, {})
        if notation in connues:
            erreur("notation %s déjà donnée pour ce texte (ligne %d) : une notation par contenu (règle 3)"
                   % (notation, connues[notation]["ligne"]))
        else:
            connues[notation] = {"ligne": numero, "alternative_de": d.get("alternative_de")}

        # Règle 5 : « Toute notation doit exister dans Iconclass ».
        infos = ic.analyser(notation)
        if infos is None:
            casse = ic.proches(notation)[0]
            erreur("notation inexistante : %s%s" % (notation, " (voir %s)" % ", ".join(casse) if casse else ""))
        else:
            if "(...)" in notation:
                avertir("%s : forme générique « (...) » ; la règle 4 attend le nom quand le texte nomme" % notation)
            if infos["statut"] == "nom" and not infos["nom_liste"]:
                avertir("%s : nom libre, absent des listes Iconclass ; chercher d'abord un nom listé" % notation)
                if infos["nom"] != infos["nom"].upper():
                    avertir("%s : nom entre parenthèses non écrit en capitales" % notation)
            libelle = d.get("libelle")
            if isinstance(libelle, str) and libelle.strip():
                connus = ic.libelles(notation).values()
                if libelle.strip() not in connus:
                    avertir("libellé différent des libellés Iconclass fr et en de %s" % notation)

        for champ in ("libelle", "extrait"):
            if champ in d and (not isinstance(d[champ], str) or not d[champ].strip()):
                erreur("« %s » doit être une chaîne non vide" % champ)
        if "certitude" in d and d["certitude"] not in CERTITUDES:
            erreur("« certitude » doit valoir « forte » ou « faible »")
        if "rattachement" in d and d["rattachement"] not in RATTACHEMENTS:
            erreur("« rattachement » doit valoir « exact » ou « approche »")
        if "source" in d and d["source"] not in SOURCES:
            erreur("« source » doit valoir « description » ou « titre »")
        alternative = d.get("alternative_de")
        if alternative is not None and not isinstance(alternative, str):
            erreur("« alternative_de » doit être null ou une chaîne")
        if texte is not None:
            if d.get("source") == "titre" and not texte.get("titre"):
                erreur("source « titre » pour un texte sans titre")
            champ = texte.get("titre") if d.get("source") == "titre" else texte.get("description")
            extrait = d.get("extrait")
            if isinstance(extrait, str) and champ and extrait.casefold() not in champ.casefold():
                avertir("l'extrait n'est pas un passage littéral de la source « %s »" % d.get("source"))

    if not n_lignes:
        erreurs.append("fichier : aucune ligne")
    for identifiant, connues in par_texte.items():
        if identifiant in vides:
            erreurs.append("ligne %d : %s a une ligne « sans notation » et des notations" % (vides[identifiant], identifiant))
        for notation, fiche in connues.items():
            alternative = fiche["alternative_de"]
            # Règle 3 : « alternative_de » désigne l'autre notation, écrite sur la seconde.
            if isinstance(alternative, str) and (alternative == notation or alternative not in connues):
                avertissements.append("ligne %d : « alternative_de » ne désigne pas une autre notation de %s"
                                      % (fiche["ligne"], identifiant))
            # Règle 2 : « La notation la plus précise justifiée, pas ses ancêtres ».
            if ic.analyser(notation) is not None:
                for ancetre in ic.ancetres(notation):
                    if ancetre in connues:
                        avertissements.append("ligne %d : %s est un ancêtre de %s pour %s (règle 2)"
                                              % (connues[ancetre]["ligne"], ancetre, notation, identifiant))
    if textes is not None:
        for identifiant in textes:
            if identifiant not in par_texte and identifiant not in vides:
                erreurs.append("fichier : aucune ligne pour le texte %s (règle 8)" % identifiant)
    comptes = {"lignes": n_lignes, "notations": n_notations, "textes": len(set(par_texte) | set(vides)),
               "textes_sans_notation": len(set(vides) - set(par_texte))}
    return erreurs, avertissements, comptes


def main(argv=None):
    analyseur = argparse.ArgumentParser(description="Contrôle d'un fichier phase1_*.jsonl (R-B).")
    analyseur.add_argument("fichiers", nargs="+")
    analyseur.add_argument("--textes", help="textes.jsonl de la feuille : contrôle la couverture des textes")
    analyseur.add_argument("--donnees", default=ci.DONNEES)
    analyseur.add_argument("--index", default=ci.INDEX)
    a = analyseur.parse_args(argv)
    try:
        ic = ci.Iconclass(a.donnees, a.index)
        textes = lire_textes(a.textes) if a.textes else None
        total = 0
        for chemin in a.fichiers:
            with open(chemin, encoding="utf-8") as f:
                erreurs, avertissements, comptes = verifier(f.read().rstrip("\n").split("\n"), ic, textes)
            for m in erreurs:
                print("%s : ERREUR : %s" % (chemin, m))
            for m in avertissements:
                print("%s : avertissement : %s" % (chemin, m))
            print("%s : %d erreur(s), %d avertissement(s) ; %d ligne(s), %d notation(s), %d texte(s) dont %d sans notation"
                  % (chemin, len(erreurs), len(avertissements), comptes["lignes"], comptes["notations"],
                     comptes["textes"], comptes["textes_sans_notation"]))
            total += len(erreurs)
        return 1 if total else 0
    except (ci.Erreur, OSError, ValueError) as e:
        sys.stderr.write("erreur : %s\n" % e)
        return 2


if __name__ == "__main__":
    sys.exit(main())
