# chrono_proc.py DELAI_S SORTIE_TIME CMD... : exécute CMD (stdout/stderr hérités), mesure
# temps réel, CPU utilisateur/système et RSS maximal (ru_maxrss des fils attendus,
# y compris bzcat/unzip) ; tue la commande au bout de DELAI_S. Python stdlib seulement.
import resource, subprocess, sys, time
delai = float(sys.argv[1]); sortie = sys.argv[2]; cmd = sys.argv[3:]
t0 = time.time()
p = subprocess.Popen(cmd)
statut = None
try:
    p.wait(timeout=delai)
    statut = p.returncode
except subprocess.TimeoutExpired:
    p.kill(); p.wait(); statut = "TIMEOUT_%ds" % delai
t1 = time.time()
ru = resource.getrusage(resource.RUSAGE_CHILDREN)
with open(sortie, "w") as f:
    f.write("code_sortie=%s\nreel_s=%.3f\ncpu_utilisateur_s=%.3f\ncpu_systeme_s=%.3f\nrss_max_ko=%d\n"
            % (statut, t1 - t0, ru.ru_utime, ru.ru_stime, ru.ru_maxrss))
sys.exit(0 if statut == 0 else 1)
