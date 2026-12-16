"""Lecture de /home/user/donnees/base/requetes_index.pl (faits requete_compilee/8) -> requetes.pkl (dans le brouillon).
    python3 -I requetes_lecture.py SORTIE.pkl
Les 7 premiers arguments de chaque fait sont lus (le 8e, la famille, n'est pas utilisé). Aucun fait n'est ignoré : une ligne illisible lève une erreur."""
import pickle, sys, time, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from termes import lire_requete_compilee

R = {}
n = 0
for ligne in open('/home/user/donnees/base/requetes_index.pl', encoding='utf-8'):
    if not ligne.startswith('requete_compilee('):
        continue
    a = lire_requete_compilee(ligne.rstrip())
    R.setdefault((a[0], a[1]), []).append(a[2:])     # (notation, langue) -> [ [type, suffisante, necessaire, statut, raisons], ... ]
    n += 1
print(n, 'faits lus ;', len(R), 'couples (notation, langue) ;', sum(1 for v in R.values() if len(v) > 1), 'couples à plusieurs faits')
pickle.dump(R, open(sys.argv[1], 'wb'))
