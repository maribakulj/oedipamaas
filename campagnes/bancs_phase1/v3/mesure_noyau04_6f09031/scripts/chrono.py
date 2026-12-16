"""Lance une commande et écrit sa durée (mur), son temps CPU et le pic de mémoire résidente (ko) de ses descendants (getrusage).
    python3 -I chrono.py SORTIE.json -- COMMANDE ARGS…     (le code de sortie de la commande est rendu)"""
import json, resource, subprocess, sys, time
i = sys.argv.index("--")
t0 = time.time()
p = subprocess.run(sys.argv[i + 1:])
r = resource.getrusage(resource.RUSAGE_CHILDREN)
json.dump({"commande": sys.argv[i + 1:], "code": p.returncode, "duree_s": round(time.time() - t0, 1), "cpu_utilisateur_s": round(r.ru_utime, 1),
           "cpu_systeme_s": round(r.ru_stime, 1), "pic_memoire_residente_Go": round(r.ru_maxrss / 1048576, 2)},
          open(sys.argv[1], "w"), indent=1)
sys.exit(p.returncode)
