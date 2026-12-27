/*  Traduction des rôles de VerbNet dans le vocabulaire du moteur (requetes:roles/1) : décision D-R1 (b) de SPEC P3 v0.3
    (table de l'étage 2 de la diathèse, § 4.1, pour les arguments ; NON BRANCHÉE : aucun producteur de Λ n'est encore écrit).

    PROVENANCE
      Noms de rôles lus dans les faits vn_role/4 de la version « cadres_0_3 » des cadres verbaux (docs/CADRES_VERBAUX.md),
      cadres_verbaux.pl SHA-256 a39151fe92433a8b98c10b30925e4154c806efd68376a52525c4cb1ea7cc778c, construits le 24/12/2026
      à partir de VerbNet 3.3 (lignée [verbnet, levin]).
      VerbNet 3.0 (or 3.X) Copyright 2009 by University of Colorado. All rights reserved. Licence et avertissement :
      docs/CADRES_VERBAUX.md, § 4. K. Kipper, A. Korhonen, N. Ryant, M. Palmer, « A Large-scale Classification of English
      Verbs », Language Resources and Evaluation Journal, 42(1), 2008.
      La correspondance elle-même n'est pas une donnée de VerbNet : c'est un choix du projet, à relire (ci-dessous).

    NOTE DE REVUE (à faire avant tout branchement)
      Un rôle de VerbNet absent de la table n'a pas de traduction : la diathèse met alors `bot` parmi les candidats
      (SPEC P3 v0.3, § 4.1), jamais une valeur par défaut.
      Nombre de faits vn_role/4 de cadres_0_3 par rôle (1 772 au total), traduits : Agent 451, Theme 359, Patient 122,
      Destination 66, Source 62, Location 54, Recipient 49, Topic 44, Instrument 43, Beneficiary 37, Co-Agent 29,
      Co-Theme 21.
      Non traduits : Result 63, Attribute 52, Initial_Location 51, Goal 37, Experiencer 36, Stimulus 31, Co-Patient 26,
      Trajectory 24, Causer 22, Pivot 17, Predicate 15, Asset 14, Value 8, Material 7, Product 7, Initial_State 6,
      Extent 5, Affector 3, Path 3, puis un fait chacun : Axis, Context, Duration, Final_Time, Manner, Precondition,
      Reflexive, Time.
      Points à trancher à la relecture :
        - Initial_Location (classe bring-11.3, par exemple) n'est pas rendu par `source`, ni Goal par `destination` ;
        - Co-Agent et Co-Theme sont rendus tous deux par `accompagnement` ; Co-Patient ne l'est pas ;
        - Experiencer et Stimulus n'ont pas d'équivalent dans le vocabulaire.  */
:- module(traduction_roles, [ traduction_role_vn/2 ]).     % traduction_role_vn(?RoleVerbNet, ?RoleDuMoteur)
:- encoding(utf8).

traduction_role_vn('Agent', agent).
traduction_role_vn('Patient', patient).
traduction_role_vn('Theme', theme).
traduction_role_vn('Instrument', instrument).
traduction_role_vn('Recipient', destinataire).
traduction_role_vn('Location', lieu).
traduction_role_vn('Destination', destination).
traduction_role_vn('Source', source).
traduction_role_vn('Co-Agent', accompagnement).
traduction_role_vn('Co-Theme', accompagnement).
traduction_role_vn('Beneficiary', beneficiaire).
traduction_role_vn('Topic', sujet).
