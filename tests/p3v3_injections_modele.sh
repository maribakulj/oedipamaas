#!/bin/sh
# P3 v0.3 : les injections I1 à I9 (SPEC_P3_v03.md § 6.3) appliquées au faux moteur conforme (plunit/p3v3_modele.pl),
# pour montrer que les bancs des tests détectent chacune d'elles. Ce n'est PAS la preuve qu'ils les détectent dans le
# moteur : les injections du § 6.3 sont à porter dans outils/noyau/injection.py après l'implémentation.
# Usage : sh tests/p3v3_injections_modele.sh   (code de sortie 0 : témoin vert et chaque injection détectée)
cd "$(dirname "$0")/plunit" || exit 2
bancs="test_p3v3_roles test_p3v3_negation test_p3v3_preuves test_p3v3_inclusion test_p3v3_proprietes"
rc=0
lancer() {  # lancer <faute> : affiche, par banc, le nombre de tests en échec
    total=0
    detail=""
    for b in $bancs; do
        log=$(OEDIPAMAAS_P3_MOTEUR=faux OEDIPAMAAS_P3_FAUTE="$1" OEDIPAMAAS_CAS_P3="${OEDIPAMAAS_CAS_P3:-600}" \
              LANG=C.UTF-8 timeout 900 swipl -g run_tests -t halt "$b.pl" 2>&1)
        code=$?
        n=$(printf '%s\n' "$log" | sed -n 's/.*[^0-9]\([0-9][0-9]*\) tests\{0,1\} failed.*/\1/p' | tail -1)
        n=${n:-0}
        if [ "$code" -ne 0 ] && [ "$n" -eq 0 ]; then echo "  $b : arrêt anormal (code $code)"; rc=1; fi
        total=$((total + n))
        detail="$detail $b=$n"
    done
}
lancer aucune
echo "témoin (aucune faute) : $total échec(s) :$detail"
[ "$total" -eq 0 ] || rc=1
for f in i1 i2 i3 i4 i5 i6 i7 i8 i9; do
    lancer "$f"
    echo "$f : $total échec(s) :$detail"
    [ "$total" -gt 0 ] || rc=1
done
exit $rc
