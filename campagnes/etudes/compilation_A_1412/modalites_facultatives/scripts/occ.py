"""Découpage d'un libellé et occurrences de marqueurs (position, profondeur de parenthèses, délimiteurs)."""
import re
from marqueurs import MARQUEURS

def prof(t):
    """profondeur de parenthèses avant chaque indice (liste de longueur len(t)+1)"""
    p = 0; L = [0]
    for c in t:
        if c == "(": p += 1
        elif c == ")" and p > 0: p -= 1
        L.append(p)
    return L

def parties(t):
    """découpe sur ' - ' au niveau 0 : [(début, fin, texte)] (comme libelles:decouper/3)"""
    P = prof(t); out = []; deb = 0; i = 0
    while i < len(t):
        if t.startswith(" - ", i) and P[i] == 0:
            out.append((deb, i, t[deb:i])); deb = i + 3; i += 3
        else: i += 1
    out.append((deb, len(t), t[deb:]))
    return out

def paren_englobante(t, i, P):
    """indices (ouvrante, fermante) de la parenthèse la plus interne qui contient l'indice i, ou None"""
    if P[i] == 0: return None
    p = P[i]; j = i
    while j > 0:
        j -= 1
        if t[j] == "(" and P[j] == p - 1: break
    # fermante
    k = i
    q = p
    while k < len(t):
        if t[k] == ")" and P[k + 1] == p - 1: break
        k += 1
    return (j, k)

def occurrences(lg, t):
    """toutes les occurrences de marqueurs de la langue dans t : liste de dict"""
    P = prof(t); pts = parties(t); out = []
    for (mid, mlg, fam, rx) in MARQUEURS:
        if mlg != lg: continue
        for mt in rx.finditer(t):
            i, j = mt.start(), mt.end()
            part = next(k for k, (a, b, _) in enumerate(pts) if a <= i <= b)
            pa = paren_englobante(t, i, P)
            out.append(dict(id=mid, fam=fam, deb=i, fin=j, texte=mt.group(), part=part + 1, prof=P[i], paren=pa))
    return out

def fin_de_portee(t, i, P, pts_fin, paren):
    """délimiteur qui borne la portée à droite de l'indice i : ')' de la parenthèse, '; ', ' - ', ' ~ ', ': ', ',', ou fin"""
    k = i; lim = paren[1] if paren else pts_fin
    while k < lim:
        if P[k] == (paren and P[paren[0] + 1] or 0):
            if t.startswith("; ", k) or t[k] == ";": return (";", k)
            if t.startswith(" ~ ", k): return ("~", k)
            if t[k] == ",": return (",", k)
            if t.startswith(": ", k) or t.startswith(" : ", k): return (":", k)
        k += 1
    return ("fin_paren" if paren else "fin", lim)
