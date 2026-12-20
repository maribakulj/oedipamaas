"""Écrit etats/Ei/passe.json : commit, état du worktree, empreintes du K, de la base et des textes, durées, codes de sortie.
    python3 -I faire_passe.py Ei"""
import json, sys, os, hashlib, subprocess, re
E = sys.argv[1]
R = '/home/user/donnees/campagnes_1912/c5_ablations/etats'
D = os.path.join(R, E); WT = '/home/user/wt/' + E
def sha(f):
    h = hashlib.sha256()
    with open(f, 'rb') as fh:
        for b in iter(lambda: fh.read(1 << 20), b''): h.update(b)
    return h.hexdigest()
def lire(f):
    return open(f, encoding='utf-8').read().strip() if os.path.exists(f) else None
def git(*a):
    return subprocess.run(['git', '-C', WT] + list(a), capture_output=True, text=True).stdout.strip()
p = {'etat': E, 'commit': git('rev-parse', 'HEAD'), 'worktree_propre': git('status', '--porcelain') == '', 'worktree_statut': git('status', '--porcelain')[:2000],
     'swipl': subprocess.run(['swipl', '--version'], capture_output=True, text=True).stdout.strip(),
     'reglage': {'OEDIPAMAAS_DELAI': 300, 'pas': 1, 'fiches': 200, 'phases': 'b', 'ulimit_v_ko': 7300000, 'stack_limit': '3g', 'preference': 'defaut du code de l\'etat (historique des E3)'}}
man = lire(os.path.join(D, 'k/manifeste.pl'))
if man:
    m = re.search(r"empreinte_k\('?([0-9a-f]+)'?\)", man)
    p['K'] = {'empreinte_k': m.group(1) if m else None, 'k.pl_sha256': sha(os.path.join(D, 'k/k.pl')) if os.path.exists(os.path.join(D, 'k/k.pl')) else None,
              'manifeste.pl_sha256': sha(os.path.join(D, 'k/manifeste.pl')), 'configuration_sha256': sha(os.path.join(D, 'k_config/iconclass_04_aat202612.pl')),
              'graines_sha256': lire(os.path.join(D, 'graines/graines.pl.sha256')), 'violations': re.findall(r"^violations\(([0-9,]+)\)", man, re.M)}
    m = re.search(r"^empreinte_code\('([0-9a-f]+)'\)", man, re.M); p['K']['empreinte_code'] = m.group(1) if m else None
base = {}
for f in ('libelles_lus.pl', 'definitions_index.pl', 'requetes_index.pl', 'libelles_lus.code.empreinte', 'definitions_index.code.empreinte', 'requetes_index.code.empreinte'):
    q = os.path.join(D, 'base', f)
    if os.path.exists(q): base[f] = sha(q)
for f in ('defauts_ressource.pl', 'ressources.pl'):
    q = os.path.join(D, 'base', f)
    if os.path.exists(q): base[f] = sha(q)
p['base'] = base
p['textes_sha256'] = sha(os.path.join(R, 'textes/textes.json'))
p['codage_preuves_sha256'] = sha(os.path.join(D, 'codage_preuves.jsonl')) if os.path.exists(os.path.join(D, 'codage_preuves.jsonl')) else None
p['durees_et_codes'] = {n: lire(os.path.join(D, 'logs', n)) for n in ('chaine.code', 'k.code', 'coder.code')}
if os.path.exists(os.path.join(D, 'passe_rejeu.json')):
    pr = json.load(open(os.path.join(D, 'passe_rejeu.json'), encoding='utf-8'))
    p['rejeu'] = {'debut': pr.get('debut'), 'fin': pr.get('fin'), 'duree_s': (pr['fin'] - pr['debut']) if pr.get('fin') and pr.get('debut') else None, 'k_mode': pr.get('k_mode'), 'analyses': pr.get('analyses')}
json.dump(p, open(os.path.join(D, 'passe.json'), 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print(json.dumps(p, ensure_ascii=False, indent=1)[:1500])
