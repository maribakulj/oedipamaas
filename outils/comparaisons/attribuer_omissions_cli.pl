/*  Le point d'entrée en ligne de commande de l'attribution des omissions (voir attribuer_omissions.pl, en-tête) :
        LANG=C.UTF-8 swipl outils/comparaisons/attribuer_omissions_cli.pl --entree OMISSIONS.jsonl --sortie ATTRIBUTION.jsonl \
            --base BASE --k DOSSIER_K --textes textes_c5.json --couples couples.jsonl --codage-preuves codage_preuves.jsonl \
            --textes-exclus textes_exclus.json [--alternatives alternatives.jsonl] [--vue-fichier NOM=CHEMIN.jsonl ...] \
            [--delai S] [--udpipe BIN] [--modeles DIR] [--ecraser]
    Code de sortie : 0 ; 1 sur une erreur (message sur la sortie d'erreur) ; 2 sans argument.  */
:- initialization(attribuer_omissions:main, main).
:- use_module(attribuer_omissions).
