# Adaptations de rejeu_phase_b.pl pour E7 (commit 853b607)

Original : `/home/user/donnees/campagnes_1912/sources_1412/bancs_phase1/v3/precision_codage_libre/scripts/rejeu_phase_b.pl` (copie : `../../scripts_communs/rejeu_phase_b.ORIGINAL.pl`). Diff : `rejeu_phase_b.diff`.

Aucune règle du noyau n'est refaite ; aucun fichier du code de l'état n'est modifié.

- **A0** : Racine du dépôt : le code chargé est celui du worktree de l'état (/home/user/wt/Ei) et non celui de /home/user/oedipamaas-mesure-wt (3 occurrences : file_search_path socle, use_module choix_k, commentaire).
- **A1** : Texte absent : textes.json porte null pour les textes anglais positifs et négatifs (perdus, CAMPAGNE_C5_1912.md § 1). L'original lit `Fi.get(G)` et coderait la valeur null comme un texte ; la copie ne code que les textes non nuls.
- **A2** : Le champ `autres` : les codes etabli, etablissable et candidat (suffisante établie, hors hypothèses) gardent leurs preuves compactes ; l'original ne garde que celles des `conditionnel`. Le champ `conditionnels` est inchangé (le contrôle de rejeu § 4.1 le lit).
- **A3** : visee/5 : la copie reprend celle de outils/vertical/coder.pl de l'état (E5 et suivants : F-27, necessaire_etat, complet_diagnostic, necessaire_dite/3) ; l'original reprend celle de 6c9eadb. Aucune règle du noyau n'est refaite : c'est la copie du code de mesure de l'état.
- **A4** : La note de renforcement (F-28) par code : `renf` (E4 et suivants), lue par renforcement:part_compilee/2 dans les raisons de la compilation ; pour E0 à E3, avec_note/4 est l'identité (la sortie de l'état ne porte pas la note).
- **A5** : La classe d'usage et l'exploitabilité de chaque code (champs `usage`, par code compact ; `usage_erreur` par texte) : calculées par sortie_noyau:codes_vers_json/5 de l'état (la traduction de la commande), avec le verdict « accepte » pour chaque preuve d'un code conditionnel, etabli, etablissable ou candidat (statut/10 de codage.pl ne rend ces statuts que si le vérificateur accepte chaque preuve). Avant E1 la traduction ne porte pas de classe d'usage (classe : null) ; l'exploitabilité existe dès E0. Sans cette adaptation, la sortie de la phase B ne porte ni l'un ni l'autre.
