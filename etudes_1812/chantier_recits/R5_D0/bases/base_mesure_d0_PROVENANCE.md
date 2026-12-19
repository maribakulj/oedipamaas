# Provenance de la base_mesure_d0

- Code : commit e0935dc4e0e7d240e3bf29b4d6a402cdbad9be54 (claude/r-d0-titre), worktree /home/user/oedipamaas-d0-wt.
- Date : 2026-12-19.
- Liens : comme base_mesure_r3 (`/home/user/donnees/base/` : iconclass, wordnet et ressources en .qlf et .pl, plus les manifestes). Aucune écriture dans /home/user/donnees/base/.
- Registre des défauts : /home/user/donnees/registre_ressources/registre.jsonl, version 1.0.1, sha256 93b97584…f1d0d. Bilan : 139 entrées, 117 défauts établis, 2 écartés.
- Reconstruction : `env -u OEDIPAMAAS_BASE -u OEDIPAMAAS_NECESSAIRE_PALIERS LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c 'ulimit -v 7300000; swipl outils/base/reconstruire_chaine.pl /home/user/donnees/base_mesure_d0 --tout --analyses=/home/user/donnees/base/libelles_lus.pl'`, rc=0. Journal : /home/user/scratch/orchestrateur_d0/reconstruction_d0.log.
- Contrôle `--controle` : « chaîne à jour », code 0.
- Comparaison sha256 avec base_mesure_r3, identiques : libelles_lus.pl, definitions_index.pl, requetes_index.pl, defauts_ressource.pl et requetes_index.defauts.tsv. Seuls les `*.code.empreinte` diffèrent, comme l'attend l'amendement A1 du protocole X0-titre.
