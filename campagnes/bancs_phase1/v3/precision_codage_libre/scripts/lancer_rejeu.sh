#!/bin/bash
export LANG=C.UTF-8 LC_ALL=C.UTF-8
ulimit -v 7300000
cd /home/user/oedipamaas-mesure-wt
OEDIPAMAAS_DELAI=300 swipl --stack-limit=3g /tmp/claude-0/-home-user-oedipamaas/d0859811-5c3e-5c8f-a763-617b9258ee72/scratchpad/python-engineer_echantillon_precision/rejeu_phase_b.pl /home/user/donnees/base /home/user/donnees/vertical/textes.json /dev/null /tmp/claude-0/-home-user-oedipamaas/d0859811-5c3e-5c8f-a763-617b9258ee72/scratchpad/python-engineer_echantillon_precision/rejeu --phases b --k /home/user/donnees/k/iconclass_04 > /tmp/claude-0/-home-user-oedipamaas/d0859811-5c3e-5c8f-a763-617b9258ee72/scratchpad/python-engineer_echantillon_precision/rejeu/rejeu.out 2> /tmp/claude-0/-home-user-oedipamaas/d0859811-5c3e-5c8f-a763-617b9258ee72/scratchpad/python-engineer_echantillon_precision/rejeu/rejeu.err
echo "code $?" >> /tmp/claude-0/-home-user-oedipamaas/d0859811-5c3e-5c8f-a763-617b9258ee72/scratchpad/python-engineer_echantillon_precision/rejeu/rejeu.out
