"""Génère etats/Ei/scripts/rejeu_phase_b.pl (copie adaptée de l'original de la baseline), rejeu_phase_b.diff et ADAPTATIONS.md, pour chaque état.
    python3 -I generer_scripts.py
Original : /home/user/donnees/campagnes_1912/sources_1412/bancs_phase1/v3/precision_codage_libre/scripts/rejeu_phase_b.pl (copié dans scripts_communs/).
Adaptations (A1 à A5) : voir la table RAISONS ; chacune est faite par une substitution exacte qui doit trouver sa cible (aucun repli)."""
import os, re, subprocess, sys
R = '/home/user/donnees/campagnes_1912/c5_ablations/etats'
ORIG = open(R + '/scripts_communs/rejeu_phase_b.ORIGINAL.pl', encoding='utf-8').read()
COMMITS = {'E0': '6c9eadb', 'E1': '467c586', 'E2': 'c6745e4', 'E3': 'bdfba75', 'E4': '0a36e4d', 'E5': '9c5aa55', 'E6': 'd883734', 'E7': '853b607'}

def rep(s, a, b):
    if s.count(a) != 1:
        raise SystemExit('adaptation : %d occurrence(s) de %r' % (s.count(a), a[:70]))
    return s.replace(a, b)

A_AUTRES = """    % ADAPTATION A2 : les autres codes dont la suffisante est établie (etabli, etablissable, candidat) gardent leurs preuves compactes, dans `autres`
    % (le champ `conditionnels` reste celui de l'original) ; les statuts sont ceux de codage:coder/5
    (   is_list(Res)
    ->  findall(C, ( member(code(Nc, S, Ps, _), Res), memberchk(S, [etabli, etablissable, candidat]), code_compact(K, _, Nc, Ps, C0), avec_note(L, Nc, C0, C1), avec_usage(Us, Nc, C1, C2), C = C2.put(st, S) ), Au)
    ;   Au = []
    ),
"""
USAGE = """% ADAPTATION A5 : la classe d'usage et l'exploitabilité de chaque code, calculées par sortie_noyau:codes_vers_json/5 DE L'ÉTAT (la traduction que la commande
% fait des codes du noyau ; aucune règle refaite) sur les codes de ce texte. Le verdict de chaque preuve y est « accepte » : un code conditionnel, etabli, etablissable
% ou candidat n'a ce statut que si codage.pl a fait accepter chacune de ses preuves par verificateur:verifier/6 (codage:statut/10). Une traduction qui échoue est
% écrite (champ usage_erreur du texte), jamais remplacée. `classe` : le champ usage.classe du code JSON (absent avant E1 : null), `exploitable` : exploitabilite.exploitable.
usages_du_texte(K, L, Res, Us, Err) :-
    (   is_list(Res)
    ->  findall(H-"accepte", ( member(code(_, S, Ps, _), Res), memberchk(S, [conditionnel, etabli, etablissable, candidat]), member(P, Ps), variant_sha1(P, H) ), Vs0),
        sort(Vs0, Vs),
        catch(( sortie_noyau:kctx_de(K, "normal", KCtx),
                sortie_noyau:codes_vers_json(L, reglage(0, 300000, [], Vs), Res, KCtx, sortie(Js, _, _, _)),
                findall(N-U, ( member(J, Js), atom_string(N, J.notation), usage_json(J, U) ), Us),
                Err = null ),
              E, ( sq(E, Err), Us = [] ))
    ;   Us = [], Err = null
    ).
usage_json(J, _{classe: Cl, exploitable: Ex}) :-
    ( get_dict(usage, J, U), get_dict(classe, U, Cl0) -> Cl = Cl0 ; Cl = null ),
    get_dict(exploitabilite, J, X), get_dict(exploitable, X, Ex).
avec_usage(Us, N, C0, C) :- ( memberchk(N-U, Us) -> C = C0.put(usage, U) ; C = C0 ).
"""
NOTE_ID = """% ADAPTATION A4 : sans objet dans cet état (la note renforcee(_), F-28, n'existe pas avant E4) : le code compact est inchangé
avec_note(_, _, C, C).
"""
NOTE_RENF = """% ADAPTATION A4 (E4 et suivants, F-28) : la note renforcee(_) de la compilation du code, lue par le prédicat de l'état (renforcement:part_compilee/2) dans
% les raisons de requetes_index:requete_compilee/8 ; `renf` : la liste des règles (vide : aucune note), null si la requête n'est pas dans l'index
avec_note(L, N, C0, C) :-
    (   requetes_index:requete_compilee(N, L, _, _, _, _, Raisons, _)
    ->  renforcement:part_compilee(Raisons, Part),
        (   Part = renforcee(Rs) -> maplist(s, Rs, Rf) ; Rf = [] )
    ;   Rf = null
    ),
    C = C0.put(renf, Rf).
"""
RAISONS = {
 'A0': "Racine du dépôt : le code chargé est celui du worktree de l'état (/home/user/wt/Ei) et non celui de /home/user/oedipamaas-mesure-wt (3 occurrences : file_search_path socle, use_module choix_k, commentaire).",
 'A1': "Texte absent : textes.json porte null pour les textes anglais positifs et négatifs (perdus, CAMPAGNE_C5_1912.md § 1). L'original lit `Fi.get(G)` et coderait la valeur null comme un texte ; la copie ne code que les textes non nuls.",
 'A2': "Le champ `autres` : les codes etabli, etablissable et candidat (suffisante établie, hors hypothèses) gardent leurs preuves compactes ; l'original ne garde que celles des `conditionnel`. Le champ `conditionnels` est inchangé (le contrôle de rejeu § 4.1 le lit).",
 'A3': "visee/5 : la copie reprend celle de outils/vertical/coder.pl de l'état (E5 et suivants : F-27, necessaire_etat, complet_diagnostic, necessaire_dite/3) ; l'original reprend celle de 6c9eadb. Aucune règle du noyau n'est refaite : c'est la copie du code de mesure de l'état.",
 'A5': "La classe d'usage et l'exploitabilité de chaque code (champs `usage`, par code compact ; `usage_erreur` par texte) : calculées par sortie_noyau:codes_vers_json/5 de l'état (la traduction de la commande), avec le verdict « accepte » pour chaque preuve d'un code conditionnel, etabli, etablissable ou candidat (statut/10 de codage.pl ne rend ces statuts que si le vérificateur accepte chaque preuve). Avant E1 la traduction ne porte pas de classe d'usage (classe : null) ; l'exploitabilité existe dès E0. Sans cette adaptation, la sortie de la phase B ne porte ni l'un ni l'autre.",
 'A4': "La note de renforcement (F-28) par code : `renf` (E4 et suivants), lue par renforcement:part_compilee/2 dans les raisons de la compilation ; pour E0 à E3, avec_note/4 est l'identité (la sortie de l'état ne porte pas la note).",
}

def generer(E):
    wt = '/home/user/wt/' + E
    s = ORIG
    s = rep(s, "c'est celui de /home/user/oedipamaas-mesure-wt, commit 6c9eadb).", "c'est celui de %s, commit %s ; copie adaptée pour la campagne c5 du 19/12 : voir ADAPTATIONS.md)." % (wt, COMMITS[E])) if False else s
    s = s.replace('/home/user/oedipamaas-mesure-wt', wt)
    s = rep(s, "commit 6c9eadb).", "commit %s ; copie adaptée pour la campagne c5 du 19/12 : voir ADAPTATIONS.md)." % COMMITS[E])
    s = rep(s, "textes(Fi, G, T) :- member(G, [positif, negatif, indetermine]), T = Fi.get(G).\n",
            "% ADAPTATION A1 (campagne c5 du 19/12) : un texte absent (null : les textes anglais positifs et négatifs sont perdus, CAMPAGNE_C5_1912.md § 1) n'est pas codé\n"
            "textes(Fi, G, T) :- member(G, [positif, negatif, indetermine]), T = Fi.get(G), T \\== null.\n")
    s = rep(s, """    ( is_list(Res) -> findall(E, member(code(E, etabli, _, _), Res), Es) ; Es = [] ),
    D0 = _{k: Kf, g: G, langue: L, notation: N, v: V, conditionnels: Cj, etablis: Es},""",
            """    ( is_list(Res) -> findall(E, member(code(E, etabli, _, _), Res), Es) ; Es = [] ),
""" + A_AUTRES + """    D0 = _{k: Kf, g: G, langue: L, notation: N, v: V, conditionnels: Cj, etablis: Es, autres: Au},""")
    n = int(E[1])
    s = rep(s, "    visee(N, Res, non_controle, Me, V),\n", "    visee(N, Res, non_controle, Me, V),\n    usages_du_texte(K, L, Res, Us, UsErr),\n")
    s = rep(s, "    ->  findall(C, ( member(code(Nc, conditionnel, Ps, _), Res), code_compact(K, _, Nc, Ps, C) ), Cj)",
               "    ->  findall(C, ( member(code(Nc, conditionnel, Ps, _), Res), code_compact(K, _, Nc, Ps, C0), avec_note(L, Nc, C0, C1), avec_usage(Us, Nc, C1, C) ), Cj)")
    s = rep(s, "conditionnels: Cj, etablis: Es, autres: Au},", "conditionnels: Cj, etablis: Es, autres: Au, usage_erreur: UsErr},")
    s = rep(s, "code_compact(K, _, Nc, Ps, _{n: Nc, ps: Pj}) :-", (NOTE_RENF if n >= 4 else NOTE_ID) + USAGE + "\ncode_compact(K, _, Nc, Ps, _{n: Nc, ps: Pj}) :-")
    if n >= 5:
        coder = open(wt + '/outils/vertical/coder.pl', encoding='utf-8').read()
        nd = coder[coder.index('% necessaire_dite(+Annexe'):coder.index('evaluer(M0, M) :-')]
        tail = coder[coder.index('hyp_derivations(toutes(Hs), Hs)'):]
        i = s.index('hyp_derivations(toutes(Hs), Hs)')
        s = s[:i] + tail
        s = rep(s, "evaluer(M0, M) :-", nd + "evaluer(M0, M) :-")
    # fidélité au code de mesure de l'état : le bloc coder_texte/visee de la copie doit être celui de coder.pl de l'état
    coder = open(wt + '/outils/vertical/coder.pl', encoding='utf-8').read()
    def bloc(t, nd_=''):
        b = t[t.index('coder_texte(T, L, Phrases, Mode, Res, Me) :-'):]
        b = b.replace(nd_, '') if nd_ else b
        b = re.sub(r"\nfiche\(Fi, Res, J\) :-.*?\n\n", "\n", b, flags=re.S)
        return [l.strip() for l in b.split('\n') if l.strip() and not l.strip().startswith('%')]
    if bloc(s, nd if n >= 5 else '') != bloc(coder, nd if n >= 5 else ''):
        raise SystemExit('%s : le bloc coder_texte de la copie diffère de coder.pl de l\'état' % E)
    d = R + '/' + E + '/scripts'
    os.makedirs(d, exist_ok=True)
    open(d + '/rejeu_phase_b.pl', 'w', encoding='utf-8').write(s)
    r = subprocess.run(['diff', R + '/scripts_communs/rejeu_phase_b.ORIGINAL.pl', d + '/rejeu_phase_b.pl'], capture_output=True, text=True)
    open(d + '/rejeu_phase_b.diff', 'w', encoding='utf-8').write(r.stdout)
    ids = ['A0', 'A1', 'A2', 'A4', 'A5'] + (['A3'] if n >= 5 else [])
    lignes = ["# Adaptations de rejeu_phase_b.pl pour %s (commit %s)\n" % (E, COMMITS[E]),
              "Original : `/home/user/donnees/campagnes_1912/sources_1412/bancs_phase1/v3/precision_codage_libre/scripts/rejeu_phase_b.pl` (copie : `../../scripts_communs/rejeu_phase_b.ORIGINAL.pl`). Diff : `rejeu_phase_b.diff`.\n",
              "Aucune règle du noyau n'est refaite ; aucun fichier du code de l'état n'est modifié.\n"]
    for a in sorted(set(ids)):
        if a == 'A4' and n < 4:
            lignes.append("- **A4** (sans objet pour cet état, identité) : " + RAISONS[a])
        else:
            lignes.append("- **%s** : %s" % (a, RAISONS[a]))
    open(d + '/ADAPTATIONS.md', 'w', encoding='utf-8').write('\n'.join(lignes) + '\n')
    print(E, 'ok', len(r.stdout.splitlines()), 'lignes de diff')

for E in sorted(COMMITS):
    generer(E)
