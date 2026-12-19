#!/usr/bin/env python3
"""Clés du moteur d'un nom saisi : la clé actuelle (v1) et la clé v2 proposée.

Usage (depuis le dossier du kit) :
    python3 -I cles.py "Joseph d'Arimathie" "Jean-Baptiste" "JÉRÔME"
    python3 -I cles.py --entree noms.txt          (un nom par ligne)

Sortie : TSV `nom`, `cle_v1`, `cle_v2`, `memes_cles` (oui/non).

Clé v1 : la clé du moteur aujourd'hui. Elle reproduit `normaliser_nom/2` de oedipamaas/socle/noms_propres.pl (lignes 21-28) :
  1. les 18 lettres accentuées de la table `accent/2` sont remplacées (é è ê ë à â î ï ô ö ù û ü ç, puis É È À Ç) ;
  2. mise en capitales (`upcase_atom`, correspondance 1 pour 1 de chaque caractère) ;
  3. espaces simples (`normalize_space`).
  Le pli précède la mise en capitales : « JÉRÔME » donne JERÔME (et non JEROME), « Jérôme » donne JEROME (DIAGNOSTIC.md, § 5.1).
  Le trait d'union, les tirets et l'apostrophe typographique ne sont pas touchés : JEAN-BAPTISTE et JEAN BAPTISTE sont deux clés.

Clé v2 : **PROPOSITION NON ADOPTÉE** (diagnostic_noms/DIAGNOSTIC.md, § 2.4 option A1 et § 5.3 option N1 ; aucune décision n'est prise ;
  le moteur ne la lit pas ; elle ne sert ici qu'à montrer au relecteur quelles variantes d'un nom se confondraient). Elle fait :
  1. `-` et les tirets `‐ ‑ – —` (U+2010, U+2011, U+2013, U+2014) deviennent une espace (JEAN-BAPTISTE -> JEAN BAPTISTE) ;
  2. l'apostrophe typographique `’` (U+2019) devient `'` ;
  3. mise en capitales (comme en v1) ;
  4. accents pliés APRÈS la mise en capitales : décomposition NFD sans marques combinantes, Œ -> OE, Æ -> AE (puis une 2e mise en capitales,
     pour qu'une lettre rendue nue par le pli soit en capitale : la clé v2 est idempotente) ;
  5. espaces simples.
  Non couvert par cette proposition (laissé tel quel) : ß, ø, ł, đ et toute lettre sans décomposition NFD ; la ponctuation finale
  d'un jeton (« Jésus; », option N4 du diagnostic) ; le pliage Pâris / Paris (conservé : les deux donnent PARIS, comme aujourd'hui).
"""
import sys
import unicodedata

# normaliser_nom/2, noms_propres.pl:24-28 : table accent/2 (minuscules puis É È À Ç), dans cet ordre
_ACC_DE = "éèêëàâîïôöùûüçÉÈÀÇ"
_ACC_VERS = "eeeeaaiioouuucEEAC"
_ACC = dict(zip(_ACC_DE, _ACC_VERS))

_TIRETS_V2 = "-\u2010\u2011\u2013\u2014"
# `normalize_space` de SWI-Prolog 11.0.3 (locale UTF-8) : mesuré contre le moteur sur tous les points de code (tests/test_cles.py) ;
# il diffère de `str.split()` de Python seulement pour U+001C à U+001F (séparateurs de fichier : espaces pour Python, pas pour le moteur).
_NON_ESPACES = "\x1c\x1d\x1e\x1f"


def _espaces(s):
    out, mot = [], []
    for c in s:
        if c.isspace() and c not in _NON_ESPACES:
            if mot:
                out.append(''.join(mot))
                mot = []
        else:
            mot.append(c)
    if mot:
        out.append(''.join(mot))
    return ' '.join(out)


def _majuscule(s):
    """upcase_atom (towupper) : la majuscule SIMPLE de chaque caractère, un pour un.
    Python donne la majuscule complète (ß -> SS) : quand elle a plusieurs caractères, on prend la forme de titre si elle est simple
    (U+1F80 -> U+1F88, comme le moteur), sinon le caractère reste tel quel (ß, ŉ, ﬁ : comme le moteur)."""
    out = []
    for c in s:
        u = c.upper()
        if len(u) != 1:
            t = c.title()
            u = t if len(t) == 1 else c
        out.append(u)
    return ''.join(out)


def cle_v1(nom):
    return _espaces(_majuscule(''.join(_ACC.get(c, c) for c in nom)))


def cle_v2(nom):
    """PROPOSITION NON ADOPTÉE (DIAGNOSTIC.md, § 2.4 A1 et § 5.3 N1)."""
    s = ''.join(' ' if c in _TIRETS_V2 else ("'" if c == '\u2019' else c) for c in nom)
    s = _majuscule(s)
    s = s.replace('\u0152', 'OE').replace('\u00c6', 'AE')
    s = unicodedata.normalize('NFD', s)
    s = _majuscule(''.join(c for c in s if not unicodedata.combining(c)))   # 2e passe : une lettre dont la majuscule portait la marque (ᾶ) est ramenée en capitale
    return _espaces(s)


def main(argv):
    noms = []
    if len(argv) >= 2 and argv[0] == '--entree':
        with open(argv[1], encoding='utf-8') as f:
            noms = [l.rstrip('\n') for l in f if l.strip()]
    else:
        noms = argv
    if not noms:
        sys.stderr.write(__doc__)
        return 2
    print("nom\tcle_v1\tcle_v2\tmemes_cles")
    for n in noms:
        a, b = cle_v1(n), cle_v2(n)
        print(f"{n}\t{a}\t{b}\t{'oui' if a == b else 'non'}")
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
