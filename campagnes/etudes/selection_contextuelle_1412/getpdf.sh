#!/bin/bash
# usage: getpdf.sh NOM  -> copie le dernier PDF sauvegardé par WebFetch et l'extrait en texte
d=/root/.claude/projects/-home-user-oedipamaas/d0859811-5c3e-5c8f-a763-617b9258ee72/tool-results
f=$(ls -t $d/*.pdf | head -1)
cp "$f" /tmp/claude-0/-home-user-oedipamaas/d0859811-5c3e-5c8f-a763-617b9258ee72/scratchpad/researcher_selection_contextuelle/src/$1.pdf
pdftotext -layout "$f" /tmp/claude-0/-home-user-oedipamaas/d0859811-5c3e-5c8f-a763-617b9258ee72/scratchpad/researcher_selection_contextuelle/src/$1.txt
wc -l /tmp/claude-0/-home-user-oedipamaas/d0859811-5c3e-5c8f-a763-617b9258ee72/scratchpad/researcher_selection_contextuelle/src/$1.txt
