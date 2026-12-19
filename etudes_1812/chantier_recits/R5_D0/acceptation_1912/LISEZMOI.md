# Tests d'acceptation D0 (19/12)

Exécution explicite, demandée par la propriétaire avant la fusion de la PR #62, du groupe figé `sans_titre_inchange` et
de toute la suite `tests/plunit/test_d0_titre.pl`, avec `OEDIPAMAAS_D0_ACCEPTATION=1`.

| code exécuté | base de la CI | résultat |
|---|---|---|
| e0935dc (tête de `claude/r-d0-titre`) | construite par `outils/ci/construire_base_ci.sh` de e0935dc | 64 tests et 4 sous-tests réussis, `sans_titre_inchange` exécuté et réussi |
| 916990a (fusion d'essai de e0935dc dans main 853b607, après #60, #61, #57) | construite par le script de 916990a | 64 tests et 4 sous-tests réussis, `sans_titre_inchange` exécuté et réussi |

Environnement : SWI-Prolog 11.0.3, Python 3.13.18, UDPipe 1 compilé depuis
le commit a0e72fcb (modèles french-gsd et english-ewt ud-2.5-191206), liens morphosémantiques de Princeton (sha256
6fd95478…). Locale `C.UTF-8` : sous la locale `C` du conteneur, 3 tests de `commande_a1` échouent par
`process_create/2` (caractère « é » non représentable) ; c'est une condition d'environnement, pas un défaut du lot, et
la CI tourne en UTF-8.

Commande :

    LANG=C.UTF-8 LC_ALL=C.UTF-8 OEDIPAMAAS_UDPIPE=… OEDIPAMAAS_MODELES=… OEDIPAMAAS_CI_BASE=<base> \
    OEDIPAMAAS_D0_ACCEPTATION=1 swipl -g "load_test_files([]),run_tests" -t halt tests/plunit/test_d0_titre.pl
