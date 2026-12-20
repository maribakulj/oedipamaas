"""Manifeste d'identité des états mesurés (PROTOCOLE_C5_SUIVANTE_RAPPEL.md, § 11) : commit, état du worktree (git status vide exigé),
empreintes de K et de la base (fichier par fichier, cibles des liens comprises), analyseurs, machine, réglages lus par le moteur.

Justification du langage (docs/ARCHITECTURE_LANGAGES.md, § 5) : outil de mesure indépendant ; il lit des fichiers et interroge git.

    python3 -I manifeste_etats.py SORTIE.json NOM=WORKTREE=BASE=K [NOM=WORKTREE=BASE=K ...]
"""
import hashlib
import json
import os
import pathlib
import platform
import re
import subprocess
import sys


def sha(p):
    h = hashlib.sha256()
    with open(p, 'rb') as f:
        for b in iter(lambda: f.read(1 << 20), b''):
            h.update(b)
    return h.hexdigest()


def git(wt, *a):
    return subprocess.run(['git', '-C', wt, *a], capture_output=True, text=True).stdout.strip()


def etat(nom, wt, base, k):
    base, k = pathlib.Path(base), pathlib.Path(k)
    o = {'nom': nom, 'worktree': wt, 'commit': git(wt, 'rev-parse', 'HEAD'), 'git_status_porcelain': git(wt, 'status', '--porcelain'),
         'git_status_vide': git(wt, 'status', '--porcelain') == '', 'date_du_commit': git(wt, 'log', '-1', '--format=%cI'),
         'sujet_du_commit': git(wt, 'log', '-1', '--format=%s')}
    man = (k / 'manifeste.pl').read_text(encoding='utf-8')
    m = re.search(r"empreinte_k\('([0-9a-f]{64})'", man)
    mc = re.search(r"empreinte_code\('([0-9a-f]{64})'", man)
    o['K'] = {'dossier': str(k), 'empreinte_k': m.group(1) if m else None, 'empreinte_code_de_construction_du_k': mc.group(1) if mc else None, 'k.pl_sha256': sha(k / 'k.pl'), 'manifeste.pl_sha256': sha(k / 'manifeste.pl')}
    fich = {}
    for f in sorted(base.iterdir()):
        if f.is_file() or f.is_symlink():
            fich[f.name] = {'sha256': sha(f), 'cible_du_lien': os.readlink(f) if f.is_symlink() else None}
    o['base'] = {'dossier': str(base), 'fichiers': fich}
    return o


def main(sortie, *specs):
    out = {'machine': {'plateforme': platform.platform(), 'cpu': os.cpu_count(), 'python': sys.version.split()[0],
                       'swipl': subprocess.run(['swipl', '--version'], capture_output=True, text=True).stdout.strip()},
           'reglages_lus_par_le_moteur_au_moment_du_manifeste': {k: v for k, v in os.environ.items() if k.startswith('OEDIPAMAAS_')},
           'reglages_des_executions': {'OEDIPAMAAS_BASE': "la base de l'état (ra2_lancer.sh, ra2_complement.sh, ra1_lancer_requete_fermee.sh)",
                                       'OEDIPAMAAS_STANZA': '/home/user/donnees/stanza (définitions du banc, ra2_lancer.sh)',
                                       'OEDIPAMAAS_INFERENCES / OEDIPAMAAS_TEMPS': 'non définis : 10^9 inférences et 120 s par paire (valeurs par défaut de mesurer_moteur.pl et complement.pl)',
                                       'OEDIPAMAAS_ANALYSEUR': "non défini : UDPipe 1 pour les textes (comme la mesure NOYAU 0.4)", 'PATH': 'scripts/bin (swipl --stack-limit=3g) puis le venv de Stanza'},
           'ulimit_v_ko': 9 * 1024 * 1024, 'stack_limit': '3g',
           'analyseurs': {'textes': 'UDPipe 1 (OEDIPAMAAS_ANALYSEUR non défini)', 'definitions': 'Stanza (venv de la campagne)'},
           'etats': [etat(*s.split('=')) for s in specs]}
    try:
        v = subprocess.run(['/home/user/scratch/rappel-ra/venv_stanza/bin/python', '-c', 'import stanza,torch;print(stanza.__version__, torch.__version__)'],
                           capture_output=True, text=True).stdout.strip().splitlines()[-1]
        out['analyseurs']['stanza_torch'] = v
    except Exception as e:     # pas de repli silencieux : l'erreur est écrite
        out['analyseurs']['stanza_torch'] = 'erreur : %r' % e
    md = pathlib.Path('/home/user/donnees/stanza')
    out['analyseurs']['modeles_stanza_sha256'] = {str(f.relative_to(md)): sha(f) for f in sorted(md.rglob('*.pt'))}
    json.dump(out, open(sortie, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)


if __name__ == '__main__':
    main(*sys.argv[1:])
