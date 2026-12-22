"""Lance une commande, écrit son temps mural et la mémoire de crête des processus fils. Usage : python3 -I mesure.py SORTIE.json CMD..."""
import json, resource, subprocess, sys, time
t = time.perf_counter()
rc = subprocess.run(sys.argv[2:]).returncode
json.dump({'rc': rc, 'mural_s': round(time.perf_counter() - t, 2),
           'ru_maxrss_ko_fils': resource.getrusage(resource.RUSAGE_CHILDREN).ru_maxrss}, open(sys.argv[1], 'w'))
sys.exit(rc)
