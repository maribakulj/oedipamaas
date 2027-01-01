/*  Les phrases de tests/plunit/test_etiquettes.pl et les attentes, tirées de la seule spécification
    docs/ETIQUETTE_APPUI.md 1.3 (avec docs/DISCOURS_SUR_L_OEUVRE.md, § 2, pour les noms reconnus). Phrases construites.

    doc(Id, Langue, Genre, Texte, Extras)     Extras : [titre(T)], [strict]
    mention(Regle, Id, Mot), oeuvre(Regle, Id, Mot), indetermine(Regles, Id, Mot)
                                              Mot, ou Mot-K pour la K-ième occurrence
    sans_etiquette(Regle, Id, Mot)            le mot a un témoin « represente » et n'a pas d'étiquette
    sans_temoin_etiquete(Regle, Id, Mot)      aucune étiquette sur le mot, sans exiger de témoin (portée autre que
                                              « represente », ancrage requis)  */

% =====================================================================================================================
% § 2 : D2 -> mention
% =====================================================================================================================
doc(d2_des_en, en, description, "The artist holds a lion.", []).
doc(d2_des_fr, fr, description, "L'artiste tient un lion.", []).
doc(d2_pos_en, en, description, "His sculptor holds a rose.", []).
doc(d2_pos_fr, fr, description, "Son sculpteur tient une rose.", []).
doc(d2_app_en, en, description, "Tovan, a painter, holds a lion.", []).
doc(d2_app_fr, fr, description, "Tovan, peintre, tient un lion.", []).
doc(d2_comp_en, en, description, "The painter Tovan holds a rose.", []).
doc(d2_comp_fr, fr, description, "Le peintre Delorme tient une rose.", []).
doc(d2_attr_en, en, description, "Tovan is a sculptor.", []).
doc(d2_attr_fr, fr, description, "Delorme est un sculpteur.", []).
doc(d2_as_en, en, description, "Tovan works as a printmaker.", []).
doc(d2_as_fr, fr, description, "Delorme travaille en tant que peintre.", []).
doc(d2_prop_fr, fr, description, "Le célèbre artiste tient un lion.", []).
doc(d2_plur_en, en, description, "The artists hold a lion.", []).
doc(d2_plur_fr, fr, description, "Les artistes tiennent un lion.", []).

mention('D2', d2_des_en, artist).          sans_etiquette('D2', d2_des_en, lion).
mention('D2', d2_des_fr, artiste).         sans_etiquette('D2', d2_des_fr, lion).
mention('D2', d2_pos_en, sculptor).        sans_etiquette('D2', d2_pos_en, rose).
mention('D2', d2_pos_fr, sculpteur).       sans_etiquette('D2', d2_pos_fr, rose).
mention('D2', d2_app_en, painter).  sans_etiquette('D2', d2_app_en, lion).
mention('D2', d2_app_fr, peintre).  sans_etiquette('D2', d2_app_fr, lion).
mention('D2', d2_comp_en, painter).        sans_etiquette('D2', d2_comp_en, rose).
mention('D2', d2_comp_fr, peintre).  sans_etiquette('D2', d2_comp_fr, rose).
mention('D2', d2_attr_en, sculptor).
mention('D2', d2_attr_fr, sculpteur).
mention('D2', d2_as_en, printmaker).
mention('D2', d2_as_fr, peintre).
mention('D2', d2_prop_fr, artiste).
mention('D2', d2_prop_fr, 'célèbre').      % « les mêmes assertions (entité, nom/4, propriétés) »
% (1.3) Un nom propre ne compte pas comme autre entité : d2_app, d2_attr et d2_comp restent des mentions.
% limite : un pluriel reconnu par D2 reste une mention (E-pluriel ne vaut que pour D3-b ou D3-d)
mention('D2', d2_plur_en, artists).
mention('D2', d2_plur_fr, artistes).

% voisins : un praticien que D2 ne reconnaît pas, ou ancré
doc(d2n_chevalet_en, en, description, "A painter at his easel.", []).
doc(d2n_chevalet_fr, fr, description, "Un peintre à son chevalet.", []).
doc(d2n_paris_en, en, description, "A Paris painter holds a lion.", []).
doc(d2n_venise_fr, fr, description, "Un peintre de Venise tient un lion.", []).
doc(d2n_modele_en, en, description, "Anna paints her brother as a sculptor.", []).
doc(d2n_modele_fr, fr, description, "Anna peint son frère en sculpteur.", []).
doc(d2n_ancre_en, en, description, "This image depicts the performance artist Tovan.", []).
doc(d2n_ancre_fr, fr, description, "La gravure représente le peintre Marc Delorme.", []).

sans_etiquette('D2', d2n_chevalet_en, painter).
sans_etiquette('D2', d2n_chevalet_fr, peintre).
sans_etiquette('D2', d2n_paris_en, painter).
sans_etiquette('D2', d2n_venise_fr, peintre).
sans_etiquette('D2', d2n_modele_en, sculptor).
sans_etiquette('D2', d2n_modele_fr, sculpteur).
sans_etiquette('D2', d2n_ancre_en, artist).
sans_etiquette('D2', d2n_ancre_fr, peintre).

% =====================================================================================================================
% § 2 : D3-a, D3-b, D3-c, D3-d -> oeuvre (au singulier ; les pluriels sont sous E-pluriel)
% =====================================================================================================================
doc(d3a_en, en, description, "This cup is decorated with a lion.", []).
doc(d3a_fr, fr, description, "Cette coupe est ornée d'un lion.", []).
doc(d3an_indef_en, en, description, "A cup stands on a table. This cup holds a rose.", []).
doc(d3an_indef_fr, fr, description, "Une coupe est sur une table. Cette coupe contient une rose.", []).
doc(d3a_ancre_en, en, description, "The photograph shows this cup.", []).
doc(d3a_ancre_fr, fr, description, "La photographie montre cette assiette.", []).

indetermine(['D3-a', 'E-sens'], d3a_en, cup).       sans_etiquette('D3-a', d3a_en, lion).
indetermine(['D3-a', 'E-sens'], d3a_fr, coupe).     sans_etiquette('D3-a', d3a_fr, lion).
sans_etiquette('D3-a', d3an_indef_en, cup-1).  sans_etiquette('D3-a', d3an_indef_en, cup-2).
sans_etiquette('D3-a', d3an_indef_fr, coupe-1).  sans_etiquette('D3-a', d3an_indef_fr, coupe-2).
sans_etiquette('D3-a', d3a_ancre_en, cup).
sans_etiquette('D3-a', d3a_ancre_fr, assiette).

doc(d3b_en, en, description, "The sculpture stands in a garden.", []).
doc(d3b_fr, fr, description, "La sculpture se dresse dans un jardin.", []).
doc(d3b_her_en, en, description, "Her statues stand in a garden.", []).
doc(d3b_ses_fr, fr, description, "Ses statues se dressent dans un jardin.", []).
doc(d3b_each_en, en, description, "Each statue holds a rose.", []).
doc(d3b_chaque_fr, fr, description, "Chaque statue tient une rose.", []).
doc(d3bn_indef_en, en, description, "A sculpture stands in a garden.", []).
doc(d3bn_indef_fr, fr, description, "Une sculpture se dresse dans un jardin.", []).
doc(d3b_ancre_en, en, description, "The photograph shows the sculpture.", []).
doc(d3b_ancre_fr, fr, description, "La photographie montre la sculpture.", []).

oeuvre('D3-b', d3b_en, sculpture).       sans_etiquette('D3-b', d3b_en, garden).
oeuvre('D3-b', d3b_fr, sculpture).       sans_etiquette('D3-b', d3b_fr, jardin).
% un pluriel que D3-b reconnaît (sans D3-a) : E-pluriel
indetermine(['D3-b', 'E-pluriel'], d3b_her_en, statues).
indetermine(['D3-b', 'E-pluriel'], d3b_ses_fr, statues).
oeuvre('D3-b', d3b_each_en, statue).     sans_etiquette('D3-b', d3b_each_en, rose).
oeuvre('D3-b', d3b_chaque_fr, statue).   sans_etiquette('D3-b', d3b_chaque_fr, rose).
sans_etiquette('D3-b', d3bn_indef_en, sculpture).
sans_etiquette('D3-b', d3bn_indef_fr, sculpture).
sans_etiquette('D3-b', d3b_ancre_en, sculpture).
sans_etiquette('D3-b', d3b_ancre_fr, sculpture).

doc(d3c_en, en, description, "This set of fan paintings shows a ship.", []).
doc(d3c_fr, fr, description, "Cette série de gravures montre un navire.", []).
doc(d3c_ancre_en, en, description, "The photograph shows this set of fan paintings.", []).
doc(d3c_ancre_fr, fr, description, "La photographie montre cette série de gravures.", []).

oeuvre('D3-a', d3c_en, set).
indetermine(['D3-c', 'E-complement'], d3c_en, paintings).
indetermine(['D3-c', 'E-complement'], d3c_en, fan).
sans_etiquette('D3-c', d3c_en, ship).
indetermine(['D3-a', 'E-sens'], d3c_fr, 'série').
oeuvre('D3-c', d3c_fr, gravures).
sans_etiquette('D3-c', d3c_fr, navire).
sans_etiquette('D3-c', d3c_ancre_en, paintings).
sans_etiquette('D3-c', d3c_ancre_fr, gravures).

doc(d3d_sous_en, en, description, "A dog is under the painting.", []).
doc(d3d_sous_fr, fr, description, "Un chien est couché sous le tableau.", []).
doc(d3d_photo_en, en, description, "In a photograph, a lion sleeps.", []).
doc(d3d_fresque_fr, fr, description, "Dans une fresque, un lion est couché.", []).
doc(d3d_admire_en, en, description, "A woman admires the statue.", []).
doc(d3d_admire_fr, fr, description, "Une femme admire la statue.", []).
doc(d3dn_foret_en, en, description, "In a forest, a lion sleeps.", []).
doc(d3dn_foret_fr, fr, description, "Dans une forêt, un lion est couché.", []).
doc(d3dn_brule_en, en, description, "A man burns the painting.", []).
doc(d3dn_brule_fr, fr, description, "Un homme brûle le tableau.", []).

indetermine(['D3-d', 'E-coref'], d3d_sous_en, painting).  sans_etiquette('D3-d', d3d_sous_en, dog).
oeuvre('D3-d', d3d_sous_fr, tableau).      sans_etiquette('D3-d', d3d_sous_fr, chien).
oeuvre('D3-d', d3d_photo_en, photograph).  sans_etiquette('D3-d', d3d_photo_en, lion).
oeuvre('D3-d', d3d_fresque_fr, fresque).   sans_etiquette('D3-d', d3d_fresque_fr, lion).
oeuvre('D3-d', d3d_admire_en, statue).     sans_etiquette('D3-d', d3d_admire_en, woman).
oeuvre('D3-d', d3d_admire_fr, statue).     sans_etiquette('D3-d', d3d_admire_fr, femme).
sans_etiquette('D3-d', d3dn_foret_en, forest).
sans_etiquette('D3-d', d3dn_foret_fr, 'forêt').
sans_etiquette('D3-d', d3dn_brule_en, painting).
sans_etiquette('D3-d', d3dn_brule_fr, tableau).

% =====================================================================================================================
% § 2 : E-pluriel, un pluriel que seules D3-b ou D3-d reconnaissent ; voisins au singulier : les d3b_* et d3d_* ci-dessus
% =====================================================================================================================
doc(ep_sous_en, en, description, "A dog is under the paintings.", []).
doc(ep_sous_fr, fr, description, "Un chien est couché sous les tableaux.", []).
doc(ep_admire_en, en, description, "A woman admires the statues.", []).
doc(ep_admire_fr, fr, description, "Une femme admire les statues.", []).
doc(ep_photo_en, en, description, "In photographs, a lion sleeps.", []).

indetermine(['D3-d', 'E-coref', 'E-pluriel'], ep_sous_en, paintings).
indetermine(['D3-d', 'E-pluriel'], ep_sous_fr, tableaux).
indetermine(['D3-d', 'E-pluriel'], ep_admire_en, statues).
indetermine(['D3-d', 'E-pluriel'], ep_admire_fr, statues).
indetermine(['D3-d', 'E-pluriel'], ep_photo_en, photographs).
sans_etiquette('E-pluriel', ep_sous_en, dog).
sans_etiquette('E-pluriel', ep_photo_en, lion).

% D3-d, les exemples de la spécification (« in the photographs »)
doc(ep_les_photos_en, en, description, "In the photographs, a lion sleeps.", []).
doc(ep_les_photos_fr, fr, description, "Dans les photographies, un lion est couché.", []).
indetermine(['D3-d', 'E-pluriel'], ep_les_photos_en, photographs).
indetermine(['D3-d', 'E-pluriel'], ep_les_photos_fr, photographies).

% D3-b : le sujet défini (« les tableaux » ; voisins possédés d3b_her_en, d3b_ses_fr)
doc(ep_sujet_en, en, description, "The sculptures stand in a garden.", []).
doc(ep_sujet_fr, fr, description, "Les sculptures se dressent dans un jardin.", []).
doc(ep_tableaux_en, en, description, "The paintings hang on a wall.", []).
doc(ep_tableaux_fr, fr, description, "Les tableaux sont accrochés au mur.", []).
indetermine(['D3-b', 'E-pluriel'], ep_sujet_en, sculptures).
indetermine(['D3-b', 'E-pluriel'], ep_sujet_fr, sculptures).
indetermine(['D3-b', 'E-pluriel'], ep_tableaux_en, paintings).
indetermine(['D3-b', 'E-pluriel'], ep_tableaux_fr, tableaux).

% D3-b et D3-d à la fois (sujet défini d'une figuration) : § 3, D3-d ne figure pas ; au singulier, « oeuvre » par D3-b
doc(ep_figure_sing_en, en, description, "The engraving shows a lion.", []).
doc(ep_figure_sing_fr, fr, description, "La gravure montre un lion.", []).
doc(ep_figure_en, en, description, "The engravings show a lion.", []).
doc(ep_figure_fr, fr, description, "Les gravures montrent un lion.", []).
oeuvre('D3-b', ep_figure_sing_en, engraving).
oeuvre('D3-b', ep_figure_sing_fr, gravure).
indetermine(['D3-b', 'E-pluriel'], ep_figure_en, engravings).
indetermine(['D3-b', 'E-pluriel'], ep_figure_fr, gravures).

% l'autre côté : le démonstratif (D3-a) et la fiche technique (D4) au pluriel ne reçoivent pas E-pluriel (« cups » et
% « coupes », qui ne nomment pas une œuvre, reçoivent E-sens)
doc(ep_dem_prints_en, en, description, "These prints show a lion.", []).
doc(ep_dem_engr_en, en, description, "These engravings show a lion.", []).
doc(ep_dem_grav_fr, fr, description, "Ces gravures montrent un lion.", []).
doc(ep_dem_cups_en, en, description, "These cups are decorated with a lion.", []).
doc(ep_dem_coupes_fr, fr, description, "Ces coupes sont ornées d'un lion.", []).
oeuvre('D3-a', ep_dem_prints_en, prints).
oeuvre('D3-a', ep_dem_engr_en, engravings).
oeuvre('D3-a', ep_dem_grav_fr, gravures).
indetermine(['D3-a', 'E-sens'], ep_dem_cups_en, cups).   sans_etiquette('E-pluriel', ep_dem_cups_en, lion).
indetermine(['D3-a', 'E-sens'], ep_dem_coupes_fr, coupes). sans_etiquette('E-pluriel', ep_dem_coupes_fr, lion).

% (le pluriel n'est pas en tête de phrase : un pluriel à majuscule initiale n'appuie aucun code dans la base)
doc(ep_d4_wools_en, en, description, "Silk and wools.", []).
doc(ep_d4_laines_fr, fr, description, "Soie et laines.", []).
doc(ep_d4_drawings_en, en, description, "Two drawings of a lion.", []).
doc(ep_d4_dessins_fr, fr, description, "Deux dessins d'un lion.", []).
oeuvre('D4', ep_d4_wools_en, wools).
oeuvre('D4', ep_d4_laines_fr, laines).
oeuvre('D4', ep_d4_drawings_en, drawings).  sans_etiquette('E-pluriel', ep_d4_drawings_en, lion).
oeuvre('D4', ep_d4_dessins_fr, dessins).    sans_etiquette('E-pluriel', ep_d4_dessins_fr, lion).

% =====================================================================================================================
% § 2 : D4 -> oeuvre ; D4 ne regarde pas l'ancre
% =====================================================================================================================
doc(d4_pencil_en, en, description, "Pencil on paper.", []).
doc(d4_silk_en, en, description, "Silk and wool.", []).
doc(d4_plume_fr, fr, description, "Plume et encre brune.", []).
doc(d4_soie_fr, fr, description, "Soie et laine.", []).
doc(d4_dessin_fr, fr, description, "Dessin d'un lion.", []).
doc(d4_fond_en, en, description, "Silk and wool in the foreground.", []).
doc(d4_fond_fr, fr, description, "Soie et laine au premier plan.", []).
doc(d4n_phrase_en, en, description, "The pencil lies on the paper.", []).
doc(d4n_phrase_fr, fr, description, "Le crayon roule sur le papier.", []).

oeuvre('D4', d4_pencil_en, 'Pencil').
% limite : une assertion de portée « oeuvre » (le support dans la lecture de base) ne reçoit pas d'étiquette
sans_temoin_etiquete('D4', d4_pencil_en, paper).
oeuvre('D4', d4_silk_en, 'Silk').      oeuvre('D4', d4_silk_en, wool).
oeuvre('D4', d4_plume_fr, 'Plume').
oeuvre('D4', d4_soie_fr, 'Soie').      oeuvre('D4', d4_soie_fr, laine).
oeuvre('D4', d4_dessin_fr, 'Dessin').  sans_etiquette('D4', d4_dessin_fr, lion).
oeuvre('D4', d4_fond_en, 'Silk').      oeuvre('D4', d4_fond_en, wool).
oeuvre('D4', d4_fond_fr, 'Soie').      oeuvre('D4', d4_fond_fr, laine).
sans_etiquette('D4', d4n_phrase_en, pencil).
sans_etiquette('D4', d4n_phrase_fr, crayon).

% =====================================================================================================================
% § 2 : conflit (oeuvre et mention) -> indetermine. « sketcher » : un sens de dessinateur (D2) et un sens d'instrument
% d'écriture (D4, matière ou outil). En français, aucun mot de ce genre n'a été trouvé dans WOLF.
% =====================================================================================================================
doc(conflit_en, en, description, "Silk, wool and her sketcher.", []).
doc(conflitn_en, en, description, "Her sketcher holds a rose.", []).

indetermine(['D2', 'D4'], conflit_en, sketcher).
oeuvre('D4', conflit_en, 'Silk').
oeuvre('D4', conflit_en, wool).
mention('D2', conflitn_en, sketcher).

% =====================================================================================================================
% § 3 : un code appuyé par des preuves de plusieurs mots
% =====================================================================================================================
doc(s3_mixte_en, en, description, "The artist holds a lion. This sculpture stands in a garden.", []).
doc(s3_mixte_fr, fr, description, "L'artiste tient un lion. Cette sculpture se dresse dans un jardin.", []).
doc(s3_mention_en, en, description, "The artist holds a lion. The sculptor holds a rose.", []).
doc(s3_mention_fr, fr, description, "L'artiste tient un lion. Le sculpteur tient une rose.", []).

mention('D2', s3_mixte_en, artist).      oeuvre('D3-a', s3_mixte_en, sculpture).
mention('D2', s3_mixte_fr, artiste).     oeuvre('D3-a', s3_mixte_fr, sculpture).
mention('D2', s3_mention_en, artist).    mention('D2', s3_mention_en, sculptor).
mention('D2', s3_mention_fr, artiste).   mention('D2', s3_mention_fr, sculpteur).

% =====================================================================================================================
% § 2 : E-sujet. S1 : un nom de la classe autoportrait
% =====================================================================================================================
doc(es1_obj_en, en, description, "The artist drew a self-portrait.", []).
doc(es1_obj_fr, fr, description, "L'artiste dessine un autoportrait.", []).
doc(es1_loin_en, en, description, "The artist holds a lion. A self-portrait is on the wall.", []).
doc(es1_loin_fr, fr, description, "L'artiste tient un lion. Un autoportrait est accroché au mur.", []).
doc(es1_plur_fr, fr, description, "Le peintre Delorme tient une rose. Des autoportraits sont accrochés au mur.", []).
doc(es1_tout_en, en, description, "The sculptor holds a lion. The artist drew a self-portrait.", []).
doc(es1n_paysage_en, en, description, "The artist holds a lion. A landscape is on the wall.", []).
doc(es1n_paysage_fr, fr, description, "L'artiste tient un lion. Un paysage est accroché au mur.", []).
doc(es1n_portrait_en, en, description, "The artist holds a lion. A portrait is on the wall.", []).
doc(es1n_portrait_fr, fr, description, "L'artiste tient un lion. Un portrait est accroché au mur.", []).

indetermine(['D2', 'E-sujet'], es1_obj_en, artist).
indetermine(['D2', 'E-sujet'], es1_obj_fr, artiste).
indetermine(['D2', 'E-sujet'], es1_loin_en, artist).
indetermine(['D2', 'E-sujet'], es1_loin_fr, artiste).
indetermine(['D2', 'E-sujet'], es1_plur_fr, peintre).
indetermine(['D2', 'E-sujet'], es1_tout_en, sculptor).
indetermine(['D2', 'E-sujet'], es1_tout_en, artist).
mention('D2', es1n_paysage_en, artist).
mention('D2', es1n_paysage_fr, artiste).
mention('D2', es1n_portrait_en, artist).      % un « portrait » sans complément n'est ni S1 ni S2
mention('D2', es1n_portrait_fr, artiste).

% S2 : un « portrait » dont le complément est un nom de D2, ou partage un nom propre avec le groupe d'un nom de D2
doc(es2_d2_en, en, description, "A portrait of the artist is on the wall. The painter Tovan holds a rose.", []).
doc(es2_d2_fr, fr, description, "Un portrait de l'artiste est accroché au mur. Le peintre Delorme tient une rose.", []).
doc(es2_poss_en, en, description, "Tovan's portrait is on the wall. The painter Tovan holds a rose.", []).
doc(es2_nom_fr, fr, description, "Le portrait de Tovan est accroché au mur. Le peintre Tovan tient une rose.", []).
doc(es2_flat_en, en, description, "Portrait of Elmer Tovan. Tovan, a painter, holds a rose.", []).
doc(es2_accent_fr, fr, description, "Un portrait de Remy est accroché au mur. Le peintre Rémy tient une rose.", []).
doc(es2_trois_en, en, description, "Portrait of Lee. The painter Lee holds a rose.", []).
doc(es2n_deux_en, en, description, "Portrait of Wu. The painter Wu holds a rose.", []).
doc(es2n_tiers_en, en, description, "Portrait of a lady. The painter Tovan holds a rose.", []).
doc(es2n_tiers_fr, fr, description, "Portrait d'une dame. Son photographe tient une rose.", []).
doc(es2n_autre_en, en, description, "Orsini's portrait is on the wall. The painter Tovan holds a rose.", []).
doc(es2n_autre_fr, fr, description, "Le portrait d'Orsini est accroché au mur. Le peintre Delorme tient une rose.", []).
doc(es2n_marchand_en, en, description, "A portrait of a merchant is on the wall. The artist holds a brush.", []).
doc(es2n_marchand_fr, fr, description, "Un portrait d'un marchand est accroché au mur. L'artiste tient un pinceau.", []).

indetermine(['D2', 'E-sujet'], es2_d2_en, painter).
indetermine(['D2', 'E-sujet'], es2_d2_fr, peintre).
indetermine(['D2', 'E-sujet'], es2_poss_en, painter).
indetermine(['D2', 'E-sujet'], es2_nom_fr, peintre).
indetermine(['D2', 'E-sujet'], es2_flat_en, painter).
indetermine(['D2', 'E-sujet'], es2_accent_fr, peintre).
indetermine(['D2', 'E-sujet'], es2_trois_en, painter).
mention('D2', es2n_deux_en, painter).          % « les mots d'au moins trois lettres »
mention('D2', es2n_tiers_en, painter).
mention('D2', es2n_tiers_fr, photographe).
mention('D2', es2n_autre_en, painter).
mention('D2', es2n_autre_fr, peintre).
mention('D2', es2n_marchand_en, artist).
mention('D2', es2n_marchand_fr, artiste).

% S3 : un nom de D2 objet d'un verbe de figuration, sujet de son passif ou complément en « as » / « comme » ; ou ce verbe,
% ou « present » / « présenter », a un objet réfléchi
doc(es3_obj_en, en, description, "The face represents the artist.", []).
doc(es3_obj_fr, fr, description, "Le visage représente l'artiste.", []).
doc(es3_tout_en, en, description, "The statue depicts the sculptor. The painter Tovan holds a rose.", []).
doc(es3_tout_fr, fr, description, "La statue représente le sculpteur. Son peintre tient une rose.", []).
doc(es3_himself_en, en, description, "He represents himself. The artist holds a brush.", []).
doc(es3_herself_en, en, description, "She depicts herself with a lyre. The artist holds a brush.", []).
doc(es3_as_en, en, description, "He presents himself as a hunter. The artist holds a brush.", []).
doc(es3_shows_en, en, description, "He shows himself. The artist holds a brush.", []).
doc(es3_se_fr, fr, description, "Il se représente. L'artiste tient un pinceau.", []).
doc(es3_montre_fr, fr, description, "Il se montre. L'artiste tient un pinceau.", []).
doc(es3n_marchand_en, en, description, "The statue depicts a merchant. The artist holds a brush.", []).
doc(es3n_marchand_fr, fr, description, "La statue représente un marchand. L'artiste tient un pinceau.", []).
doc(es3n_chasseur_en, en, description, "He presents a hunter. The artist holds a brush.", []).
doc(es3n_chasseur_fr, fr, description, "Il représente un chasseur. L'artiste tient un pinceau.", []).
doc(es3n_lave_en, en, description, "He washes himself near a well. The artist holds a brush.", []).
doc(es3n_lave_fr, fr, description, "Il se lave près d'un puits. L'artiste tient un pinceau.", []).
doc(es3n_admire_en, en, description, "A woman admires the sculptor. The painter Tovan holds a rose.", []).
doc(es3n_admire_fr, fr, description, "Une femme admire le sculpteur. Son peintre tient une rose.", []).

indetermine(['D2', 'E-sujet'], es3_obj_en, artist).
indetermine(['D2', 'E-sujet'], es3_obj_fr, artiste).
indetermine(['D2', 'E-sujet'], es3_tout_en, painter).
indetermine(['D2', 'E-sujet'], es3_tout_fr, peintre).
indetermine(['D2', 'E-sujet'], es3_himself_en, artist).
indetermine(['D2', 'E-sujet'], es3_herself_en, artist).
indetermine(['D2', 'E-sujet'], es3_as_en, artist).
indetermine(['D2', 'E-sujet'], es3_shows_en, artist).
indetermine(['D2', 'E-sujet'], es3_se_fr, artiste).
indetermine(['D2', 'E-sujet'], es3_montre_fr, artiste).
mention('D2', es3n_marchand_en, artist).
mention('D2', es3n_marchand_fr, artiste).
mention('D2', es3n_chasseur_en, artist).
mention('D2', es3n_chasseur_fr, artiste).
mention('D2', es3n_lave_en, artist).
mention('D2', es3n_lave_fr, artiste).
mention('D2', es3n_admire_en, painter).
mention('D2', es3n_admire_fr, peintre).

% sujet du passif ; voisin : le sujet du passif d'un autre verbe
doc(es3_passif_en, en, description, "The sculptor is depicted with a dog. The painter Tovan holds a rose.", []).
doc(es3_passif_fr, fr, description, "Le sculpteur est représenté avec un chien. Son peintre tient une rose.", []).
doc(es3n_passif_en, en, description, "The sculptor is admired by a woman. The painter Tovan holds a rose.", []).
doc(es3n_passif_fr, fr, description, "Le sculpteur est admiré par une femme. Son peintre tient une rose.", []).
indetermine(['D2', 'E-sujet'], es3_passif_en, painter).
indetermine(['D2', 'E-sujet'], es3_passif_fr, peintre).
mention('D2', es3n_passif_en, painter).
mention('D2', es3n_passif_fr, peintre).

% complément en « as » / « comme » d'un praticien, reconnu ou non par D2. Voisin : le même complément d'un verbe qui ne
% figure pas. Rien n'est attendu sur le mot en « as » lui-même : D2 ne le retire pas au passif (constaté avec `discours`).
doc(es3_art_en, en, description, "The model is depicted as the artist. The painter Tovan holds a rose.", []).
doc(es3_art_fr, fr, description, "Le modèle est représenté comme l'artiste. Son peintre tient une rose.", []).
indetermine(['D2', 'E-sujet'], es3_art_en, painter).
indetermine(['D2', 'E-sujet'], es3_art_fr, peintre).
doc(es3_comme_en, en, description, "Tovan is depicted as a sculptor. The painter Lee holds a rose.", []).
doc(es3_comme_fr, fr, description, "Tovan est représenté comme un sculpteur. Son peintre tient une rose.", []).
doc(es3_comme_actif_en, en, description, "The picture shows the model as the artist. The painter Tovan holds a rose.", []).
doc(es3n_comme_en, en, description, "Tovan works as a sculptor. The painter Lee holds a rose.", []).
doc(es3n_comme_fr, fr, description, "Tovan travaille comme sculpteur. Son peintre tient une rose.", []).
doc(es3n_comme_actif_en, en, description, "The picture shows the model as a hunter. The painter Tovan holds a rose.", []).
indetermine(['D2', 'E-sujet'], es3_comme_en, painter).
indetermine(['D2', 'E-sujet'], es3_comme_fr, peintre).
indetermine(['D2', 'E-sujet'], es3_comme_actif_en, painter).
mention('D2', es3n_comme_en, sculptor).
mention('D2', es3n_comme_en, painter).
mention('D2', es3n_comme_fr, sculpteur).
mention('D2', es3n_comme_fr, peintre).
mention('D2', es3n_comme_actif_en, painter).

% un praticien que D2 ne reconnaît pas (indéfini, sans nom propre) : signe quand même, et lui-même sans étiquette.
% Voisin : un nom qui n'est pas de la classe praticien (es3n_marchand_*, es3n_indef_*)
doc(es3_indef_obj_en, en, description, "The statue depicts a sculptor. The painter Tovan holds a rose.", []).
doc(es3_indef_obj_fr, fr, description, "La statue représente un sculpteur. Son peintre tient une rose.", []).
doc(es3_indef_passif_en, en, description, "A sculptor is depicted with a dog. The painter Tovan holds a rose.", []).
doc(es3_indef_passif_fr, fr, description, "Un sculpteur est représenté avec un chien. Son peintre tient une rose.", []).
doc(es3_indef_comme_en, en, description, "The model is depicted as a sculptor. The painter Tovan holds a rose.", []).
doc(es3_indef_comme_fr, fr, description, "Le modèle est représenté comme un sculpteur. Son peintre tient une rose.", []).
doc(es3n_indef_obj_en, en, description, "The statue depicts a hunter. The painter Tovan holds a rose.", []).
doc(es3n_indef_passif_en, en, description, "A merchant is depicted with a dog. The painter Tovan holds a rose.", []).
doc(es3n_indef_passif_fr, fr, description, "Un marchand est représenté avec un chien. Son photographe tient une rose.", []).
doc(es3n_indef_comme_en, en, description, "The model is depicted as a merchant. The painter Tovan holds a rose.", []).
doc(es3n_indef_comme_fr, fr, description, "Le modèle est représenté comme un marchand. Son photographe tient une rose.", []).
indetermine(['D2', 'E-sujet'], es3_indef_obj_en, painter).
indetermine(['D2', 'E-sujet'], es3_indef_obj_fr, peintre).
indetermine(['D2', 'E-sujet'], es3_indef_passif_en, painter).
indetermine(['D2', 'E-sujet'], es3_indef_passif_fr, peintre).
indetermine(['D2', 'E-sujet'], es3_indef_comme_en, painter).
indetermine(['D2', 'E-sujet'], es3_indef_comme_fr, peintre).
sans_etiquette('D2', es3_indef_obj_en, sculptor).
sans_etiquette('D2', es3_indef_obj_fr, sculpteur).
mention('D2', es3n_indef_obj_en, painter).
mention('D2', es3n_indef_passif_en, painter).
mention('D2', es3n_indef_passif_fr, photographe).
mention('D2', es3n_indef_comme_en, painter).
mention('D2', es3n_indef_comme_fr, photographe).

% « se présenter » ; voisin : « présenter » sans objet réfléchi, même avec un nom de D2 pour objet
doc(es3_presenter_fr, fr, description, "Il se présente en chasseur. L'artiste tient un pinceau.", []).
doc(es3n_presenter_fr, fr, description, "Il présente un chasseur. L'artiste tient un pinceau.", []).
doc(es3n_presente_d2_en, en, description, "She presents the sculptor to a king. The painter Tovan holds a rose.", []).
doc(es3n_presente_d2_fr, fr, description, "Elle présente le sculpteur à un roi. Son peintre tient une rose.", []).
indetermine(['D2', 'E-sujet'], es3_presenter_fr, artiste).
mention('D2', es3n_presenter_fr, artiste).
mention('D2', es3n_presente_d2_en, painter).
mention('D2', es3n_presente_d2_fr, peintre).

% S4 : le titre déclaré contient un nom propre du groupe d'un nom de D2 ; sans casse ni accents, trois lettres au moins
doc(es4_en, en, description, "Paul Signac, a painter, holds a rose.", [titre("Paul Signac")]).
doc(es4_fr, fr, description, "Paul Signac, peintre, tient une rose.", [titre("Paul Signac")]).
doc(es4_casse_en, en, description, "The painter Paul Signac holds a brush.", [titre("SIGNAC")]).
doc(es4_accent_fr, fr, description, "Le peintre Édouard Vidal tient une rose.", [titre("EDOUARD VIDAL")]).
doc(es4_accent2_fr, fr, description, "Le peintre Edouard Vidal tient une rose.", [titre("Édouard")]).
doc(es4_dates_fr, fr, description, "Le peintre Édouard Vidal tient une rose.", [titre("Vidal, Édouard (1891-1950)")]).
doc(es4_trois_en, en, description, "The painter Lee holds a rose.", [titre("Lee")]).
doc(es4_attr_en, en, description, "Tovan is a sculptor.", [titre("Tovan")]).
doc(es4_as_en, en, description, "Tovan works as a printmaker.", [titre("Tovan")]).
doc(es4n_sans_fr, fr, description, "Le peintre Édouard Vidal tient une rose.", []).
doc(es4n_autre_en, en, description, "Paul Signac, a painter, holds a rose.", [titre("Camille Roux")]).
doc(es4n_autre_fr, fr, description, "Paul Signac, peintre, tient une rose.", [titre("Camille Roux")]).
doc(es4n_generique_en, en, description, "The painter Tovan holds a rose.", [titre("The painter")]).
doc(es4n_deux_en, en, description, "The painter Wu holds a rose.", [titre("Wu")]).
doc(es4n_lieu_en, en, description, "The painter Tovan holds a rose near Signac.", [titre("Signac")]).
doc(es4n_designe_en, en, description, "Tovan holds a lion. The artist holds a brush.", [titre("Tovan")]).
doc(es4n_objet_en, en, description, "This cup is decorated with a lion.", [titre("Signac")]).

indetermine(['D2', 'E-sujet'], es4_en, painter).
indetermine(['D2', 'E-sujet'], es4_fr, peintre).
indetermine(['D2', 'E-sujet'], es4_casse_en, painter).
indetermine(['D2', 'E-sujet'], es4_accent_fr, peintre).
indetermine(['D2', 'E-sujet'], es4_accent2_fr, peintre).
indetermine(['D2', 'E-sujet'], es4_dates_fr, peintre).
indetermine(['D2', 'E-sujet'], es4_trois_en, painter).
indetermine(['D2', 'E-sujet'], es4_attr_en, sculptor).
indetermine(['D2', 'E-sujet'], es4_as_en, printmaker).
mention('D2', es4n_sans_fr, peintre).
mention('D2', es4n_autre_en, painter).
mention('D2', es4n_autre_fr, peintre).
mention('D2', es4n_generique_en, painter).
mention('D2', es4n_deux_en, painter).
mention('D2', es4n_lieu_en, painter).          % « Signac » n'est pas du groupe
mention('D2', es4n_designe_en, artist).        % « the artist », désigné, n'a pas de nom propre dans son groupe
indetermine(['D3-a', 'E-sens'], es4n_objet_en, cup).

% S2 étendu : un nom d'œuvre autre que « portrait », par le seul complément en « of » / « de » ; « portrait », tout complément
doc(es2_photo_en, en, description, "A photograph of the artist is on the wall. His painter holds a rose.", []).
doc(es2_photo_fr, fr, description, "Une photographie de l'artiste est accrochée au mur. Son peintre tient une rose.", []).
doc(es2_dessin_en, en, description, "A drawing of the painter is on the wall. His printmaker holds a rose.", []).
doc(es2_photonom_en, en, description, "A photograph of Tovan is on the wall. The painter Tovan holds a rose.", []).
doc(es2_parportrait_en, en, description, "A portrait by the artist is on the wall. His painter holds a rose.", []).
doc(es2n_by_en, en, description, "A drawing by the artist is on the wall. His painter holds a rose.", []).
doc(es2n_par_fr, fr, description, "Un dessin par l'artiste est accroché au mur. Son peintre tient une rose.", []).
doc(es2n_lettre_en, en, description, "A letter of the artist is on the table. His painter holds a rose.", []).
indetermine(['D2', 'E-sujet'], es2_photo_en, painter).
indetermine(['D2', 'E-sujet'], es2_photo_fr, peintre).
indetermine(['D2', 'E-sujet'], es2_dessin_en, printmaker).
indetermine(['D2', 'E-sujet'], es2_photonom_en, painter).
indetermine(['D2', 'E-sujet'], es2_parportrait_en, painter).
mention('D2', es2n_by_en, painter).
mention('D2', es2n_par_fr, peintre).
mention('D2', es2n_lettre_en, painter).

% réfléchis reconnus à la forme, et praticien sujet d'un verbe à objet réfléchi anglais
doc(es3_presents_en, en, description, "He presents himself. The artist holds a brush.", []).
doc(es3_portrays_en, en, description, "The artist portrays himself.", []).
doc(es3_themselves_en, en, description, "They depict themselves. The artist holds a brush.", []).
doc(es3_sest_fr, fr, description, "Il s'est représenté. L'artiste tient un pinceau.", []).
doc(es3_painted_en, en, description, "The sculptor has painted himself. His printmaker holds a rose.", []).
doc(es3_paints_en, en, description, "The artist has painted himself.", []).
doc(es3n_painted_en, en, description, "The sculptor has painted a hunter. His printmaker holds a rose.", []).
doc(es3n_ilpaint_en, en, description, "He has painted himself. His printmaker holds a rose.", []).
doc(es3n_sepeint_fr, fr, description, "Le sculpteur s'est peint. Son peintre tient une rose.", []).
indetermine(['D2', 'E-sujet'], es3_presents_en, artist).
indetermine(['D2', 'E-sujet'], es3_portrays_en, artist).
indetermine(['D2', 'E-sujet'], es3_themselves_en, artist).
indetermine(['D2', 'E-sujet'], es3_sest_fr, artiste).
indetermine(['D2', 'E-sujet'], es3_painted_en, printmaker).
indetermine(['D2', 'E-sujet'], es3_paints_en, artist).
mention('D2', es3n_painted_en, printmaker).
mention('D2', es3n_ilpaint_en, printmaker).
mention('D2', es3n_sepeint_fr, peintre).               % limite écrite : en français, « l'artiste se peint » reste mention

% participe passé, relative passive, « en », conjoint
doc(es3_participe_en, en, description, "The sculptor depicted with a lyre stands in a garden. His printmaker holds a rose.", []).
doc(es3_participe_fr, fr, description, "Le sculpteur représenté avec une lyre est assis. Son peintre tient une rose.", []).
doc(es3_relative_en, en, description, "The sculptor who is depicted with a lyre stands in a garden. His printmaker holds a rose.", []).
doc(es3_relative_fr, fr, description, "Le sculpteur qui est représenté avec une lyre est assis. Son peintre tient une rose.", []).
doc(es3_en_fr, fr, description, "Le modèle est représenté en sculpteur. Son peintre tient une rose.", []).
doc(es3_conjoint_en, en, description, "The statue depicts a merchant and the sculptor. His printmaker holds a rose.", []).
doc(es3_conjoint_fr, fr, description, "La statue représente un marchand et le sculpteur. Son peintre tient une rose.", []).
doc(es3n_participe_en, en, description, "The sculptor admired by a woman stands in a garden. His printmaker holds a rose.", []).
doc(es3n_participe_fr, fr, description, "Le sculpteur admiré par une femme est assis. Son peintre tient une rose.", []).
doc(es3n_relative_en, en, description, "The sculptor who is admired by a woman stands in a garden. His printmaker holds a rose.", []).
doc(es3n_en_fr, fr, description, "Le modèle travaille en sculpteur. Son peintre tient une rose.", []).
doc(es3n_conjoint_en, en, description, "The statue depicts a merchant and a hunter. His printmaker holds a rose.", []).
indetermine(['D2', 'E-sujet'], es3_participe_en, printmaker).
indetermine(['D2', 'E-sujet'], es3_participe_fr, peintre).
indetermine(['D2', 'E-sujet'], es3_relative_en, printmaker).
indetermine(['D2', 'E-sujet'], es3_relative_fr, peintre).
indetermine(['D2', 'E-sujet'], es3_en_fr, peintre).
indetermine(['D2', 'E-sujet'], es3_conjoint_en, printmaker).
indetermine(['D2', 'E-sujet'], es3_conjoint_fr, peintre).
mention('D2', es3n_participe_en, printmaker).
mention('D2', es3n_participe_fr, peintre).
mention('D2', es3n_relative_en, printmaker).
mention('D2', es3n_en_fr, peintre).
mention('D2', es3n_conjoint_en, printmaker).

% S4 : un mot des classes autoportrait ou portrait dans le titre
doc(es4_auto_en, en, description, "The artist wears a hat.", [titre("Self-Portrait")]).
doc(es4_auto_fr, fr, description, "L'artiste porte un chapeau.", [titre("Autoportrait")]).
doc(es4_portrait_en, en, description, "The artist wears a hat.", [titre("Portrait")]).
doc(es4n_paysage_en, en, description, "The artist wears a hat.", [titre("Landscape")]).
doc(es4n_paysage_fr, fr, description, "L'artiste porte un chapeau.", [titre("Paysage")]).
doc(es4n_compose_en, en, description, "The painter Tovan holds a rose.", [titre("Camille Roux")]).
doc(es4n_photographe_fr, fr, description, "Son photographe tient une rose.", [titre("Camille Roux")]).
indetermine(['D2', 'E-sujet'], es4_auto_en, artist).
indetermine(['D2', 'E-sujet'], es4_auto_fr, artiste).
indetermine(['D2', 'E-sujet'], es4_portrait_en, artist).
mention('D2', es4n_paysage_en, artist).
mention('D2', es4n_paysage_fr, artiste).
mention('D2', es4n_compose_en, painter).
mention('D2', es4n_photographe_fr, photographe).

% S5 : un praticien à l'indéfini, ni attribut, ni apposé, ni complément en « as » / « comme »
doc(es5_assis_en, en, description, "A painter sits at an easel. His printmaker holds a rose.", []).
doc(es5_assis_fr, fr, description, "Un peintre est assis à un chevalet. Son photographe tient une rose.", []).
doc(es5_reprise_en, en, description, "A painter sits at an easel. The painter wears a hat.", []).
doc(es5_reprise_fr, fr, description, "Un peintre est assis à un chevalet. Le peintre porte un chapeau.", []).
doc(es5n_chasseur_en, en, description, "A hunter sits at an easel. His sculptor holds a rose.", []).
doc(es5n_chasseur_fr, fr, description, "Un chasseur est assis à un chevalet. Son photographe tient une rose.", []).
doc(es5n_appose_en, en, description, "Tovan, a printmaker, holds a lion. His painter holds a rose.", []).
doc(es5n_comme_en, en, description, "Tovan works as a printmaker. His painter holds a rose.", []).
doc(es5n_attribut_en, en, description, "Tovan is an engraver. His painter holds a rose.", []).
indetermine(['D2', 'E-sujet'], es5_assis_en, printmaker).
indetermine(['D2', 'E-sujet'], es5_assis_fr, photographe).
indetermine(['D2', 'E-sujet'], es5_reprise_en, painter-2).
indetermine(['D2', 'E-sujet'], es5_reprise_fr, peintre-2).
mention('D2', es5n_chasseur_en, sculptor).
mention('D2', es5n_chasseur_fr, photographe).
mention('D2', es5n_appose_en, painter).
mention('D2', es5n_comme_en, painter).
mention('D2', es5n_attribut_en, painter).

% S6 : un nom de D2 attribut d'un sujet nom commun, ou apposé d'un nom commun. Voisin : le sujet est un nom propre
doc(es6_attr_en, en, description, "The man in the red hat is the artist. His painter holds a rose.", []).
doc(es6_attr_fr, fr, description, "L'homme au chapeau rouge est l'artiste. Son peintre tient une rose.", []).
doc(es6_app_en, en, description, "The woman, the artist, is seated. His painter holds a rose.", []).
doc(es6_app_fr, fr, description, "Une femme, l'artiste, est assise. Son peintre tient une rose.", []).
doc(es6n_attr_en, en, description, "Tovan is the artist. His painter holds a rose.", []).
doc(es6n_attr_fr, fr, description, "Delorme est l'artiste. Son peintre tient une rose.", []).
doc(es6n_app_en, en, description, "Tovan, the artist, holds a lion. His painter holds a rose.", []).
indetermine(['D2', 'E-sujet'], es6_attr_en, painter).
indetermine(['D2', 'E-sujet'], es6_attr_fr, peintre).
indetermine(['D2', 'E-sujet'], es6_app_en, painter).
indetermine(['D2', 'E-sujet'], es6_app_fr, peintre).
mention('D2', es6n_attr_en, painter).
mention('D2', es6n_attr_fr, peintre).
mention('D2', es6n_app_en, painter).

% E-sujet ne change que D2
doc(es_d3_en, en, description, "This cup is decorated with a lion. The artist drew a self-portrait.", []).
indetermine(['D3-a', 'E-sens'], es_d3_en, cup).
indetermine(['D2', 'E-sujet'], es_d3_en, artist).

doc(es_d3_oeuvre_en, en, description, "This sculpture stands in a garden. The artist drew a self-portrait.", []).
doc(es4n_objet_oeuvre_en, en, description, "This sculpture stands in a garden.", [titre("Signac")]).
oeuvre('D3-a', es_d3_oeuvre_en, sculpture).
indetermine(['D2', 'E-sujet'], es_d3_oeuvre_en, artist).
oeuvre('D3-a', es4n_objet_oeuvre_en, sculpture).

% =====================================================================================================================
% § 2 : E-sens. Un nom de D3-a ou D3-d qui ne nomme pas une œuvre (D3-b) et n'est pas une œuvre certaine. Les classes des
% noms employés ont été vérifiées dans la ressource avec les définitions existantes (discours:nomme_une_oeuvre/2,
% interpretation:l_oeuvre_certaine/1) : period, période, bombardment, way, chemin, island, île, report, rapport, silk,
% soie, cup, coupe, série ne sont ni l'un ni l'autre ; composition est une œuvre certaine qui ne nomme pas une œuvre ;
% painting et tableau nomment une œuvre ; set aussi.
% 1.3 : la liste des mots de l'objet ne suffit plus (state, title, état, titre, cadre, composition : douteux) ; work et
% œuvre sont le nom même de l'œuvre, artwork a un lien certain. Un nom que D4 reconnaît aussi échappe à E-sens (ese_d4_*),
% et à E-pluriel.
% =====================================================================================================================
doc(ese_period_en, en, description, "This period was difficult.", []).
doc(ese_period_fr, fr, description, "Cette période fut difficile.", []).
doc(ese_bomb_en, en, description, "Those bombardments destroyed a city.", []).
doc(ese_bomb_fr, fr, description, "Ces bombardements détruisent une ville.", []).
doc(ese_way_en, en, description, "This way leads to a garden.", []).
doc(ese_way_fr, fr, description, "Ce chemin mène à un jardin.", []).
doc(ese_island_en, en, description, "This island is beautiful.", []).
doc(ese_island_fr, fr, description, "Cette île est belle.", []).
indetermine(['D3-a', 'E-sens'], ese_period_en, period).
indetermine(['D3-a', 'E-sens'], ese_period_fr, 'période').
indetermine(['D3-a', 'E-sens'], ese_bomb_en, bombardments).      % au pluriel, mais D3-a : pas d'E-pluriel
indetermine(['D3-a', 'E-sens'], ese_bomb_fr, bombardements).
indetermine(['D3-a', 'E-sens'], ese_way_en, way).
indetermine(['D3-a', 'E-sens'], ese_way_fr, chemin).
indetermine(['D3-a', 'E-sens'], ese_island_en, island).
indetermine(['D3-a', 'E-sens'], ese_island_fr, 'île').

% D3-d (sujet d'une figuration, sens d'écrit) ; au pluriel, les doutes se cumulent ; avec le démonstratif, D3-a seule
doc(ese_rapport_en, en, description, "A report shows a lion.", []).
doc(ese_rapport_fr, fr, description, "Un rapport montre un lion.", []).
doc(ese_cumul_en, en, description, "The reports show a lion.", []).
doc(ese_cumul_fr, fr, description, "Les rapports montrent un lion.", []).
doc(ese_dem_en, en, description, "These reports show a lion.", []).
indetermine(['D3-d', 'E-sens'], ese_rapport_en, report).
indetermine(['D3-d', 'E-sens'], ese_rapport_fr, rapport).
indetermine(['D3-d', 'E-pluriel', 'E-sens'], ese_cumul_en, reports).
indetermine(['D3-d', 'E-pluriel', 'E-sens'], ese_cumul_fr, rapports).
indetermine(['D3-a', 'E-sens'], ese_dem_en, reports).

% l'autre côté : un nom d'œuvre ; « composition », de la seule liste de X2, est douteux
doc(ese_tableau_en, en, description, "This painting shows a lion.", []).
doc(ese_tableau_fr, fr, description, "Ce tableau montre un lion.", []).
doc(ese_compo_en, en, description, "This composition shows a lion.", []).
doc(ese_compo_fr, fr, description, "Cette composition montre un lion.", []).
doc(ese_compo_d_en, en, description, "A composition shows a lion.", []).
doc(ese_compo_d_fr, fr, description, "Une composition montre un lion.", []).
oeuvre('D3-a', ese_tableau_en, painting).
oeuvre('D3-a', ese_tableau_fr, tableau).
indetermine(['D3-a', 'E-sens'], ese_compo_en, composition).
indetermine(['D3-a', 'E-sens'], ese_compo_fr, composition).
indetermine(['D3-d', 'E-sens'], ese_compo_d_en, composition).
indetermine(['D3-d', 'E-sens'], ese_compo_d_fr, composition).

% le même nom avec et sans fiche technique : la fiche ôte le doute du démonstratif
doc(ese_d4_en, en, description, "Wool and this silk.", []).
doc(ese_d4_fr, fr, description, "Laine et cette soie.", []).
doc(ese_sans_d4_en, en, description, "This silk is on a table.", []).
doc(ese_sans_d4_fr, fr, description, "Cette soie est sur une table.", []).
oeuvre('D4', ese_d4_en, silk).
oeuvre('D4', ese_d4_fr, soie).
indetermine(['D3-a', 'E-coref', 'E-sens'], ese_sans_d4_en, silk).      % attribut « on a table »
indetermine(['D3-a', 'E-coref', 'E-sens'], ese_sans_d4_fr, soie).

% E-sens resserré : les mots de la seule liste de X2, contre le nom même de l'œuvre
doc(ese_state_en, en, description, "In this state, a lion sleeps.", []).
doc(ese_state_fr, fr, description, "Dans cet état, un lion dort.", []).
doc(ese_title_en, en, description, "This title was held by his father.", []).
doc(ese_title_fr, fr, description, "Ce titre de noblesse est ancien.", []).
doc(ese_cadre_fr, fr, description, "Ce cadre montagneux plaît aux bergers.", []).
doc(ese_work_en, en, description, "This work shows a lion.", []).
doc(ese_work_fr, fr, description, "Cette œuvre montre un lion.", []).
doc(ese_artwork_en, en, description, "This artwork shows a lion.", []).
indetermine(['D3-d', 'E-sens'], ese_state_en, state).      % pas de sens d'artefact : D3-d (contenant de la scène)
indetermine(['D3-a', 'E-sens'], ese_state_fr, 'état').
indetermine(['D3-a', 'E-sens'], ese_title_en, title).
indetermine(['D3-a', 'E-sens'], ese_title_fr, titre).
indetermine(['D3-d', 'E-sens'], ese_cadre_fr, cadre).       % sens de personne : D3-a écartée
oeuvre('D3-a', ese_work_en, work).
oeuvre('D3-a', ese_work_fr, 'œuvre').
oeuvre('D3-a', ese_artwork_en, artwork).

% =====================================================================================================================
% § 2 : E-complement (D4 et D3-c). Voisins : « with », « à », « sur », « by » et le composé direct
% =====================================================================================================================
doc(ec_of_en, en, description, "Drawing of a pen.", []).
doc(ec_de_fr, fr, description, "Dessin d'une plume.", []).
doc(ec_du_fr, fr, description, "Dessin du pinceau.", []).
doc(ec_des_fr, fr, description, "Dessin des plumes.", []).
doc(ec_with_en, en, description, "Drawing with a pen.", []).
doc(ec_a_fr, fr, description, "Peinture à la plume.", []).
doc(ec_by_en, en, description, "Drawing by pen.", []).
doc(ec_direct_en, en, description, "Black pen drawing.", []).
doc(ec_sur_fr, fr, description, "Peinture sur soie.", []).
doc(ec_on_en, en, description, "Painting on silk.", []).
indetermine(['D4', 'E-complement'], ec_of_en, pen).
indetermine(['D4', 'E-complement'], ec_de_fr, plume).
indetermine(['D4', 'E-complement'], ec_du_fr, pinceau).
indetermine(['D4', 'E-complement'], ec_des_fr, plumes).
oeuvre('D4', ec_with_en, pen).
oeuvre('D4', ec_a_fr, 'Peinture').
sans_temoin_etiquete('D4', ec_a_fr, plume).   % « à la plume » : déjà de portée « oeuvre » dans la lecture, sans étiquette
oeuvre('D4', ec_by_en, pen).
indetermine(['D4', 'E-complement'], ec_direct_en, pen).
oeuvre('D4', ec_sur_fr, soie).
oeuvre('D4', ec_on_en, silk).

doc(ec_photo_en, en, description, "This photograph of a sculpture shows a lion.", []).
doc(ec_photo_fr, fr, description, "Cette photographie d'une sculpture montre un lion.", []).
doc(ec_set_en, en, description, "This set of lion paintings is small.", []).
doc(ec_lion_en, en, description, "This photograph of a lion sculpture is small.", []).
doc(ecn_lion_en, en, description, "This lion sculpture stands in a garden.", []).
doc(ec_bronze_en, en, description, "This bronze sculpture stands in a garden.", []).
indetermine(['D3-c', 'E-complement'], ec_photo_en, sculpture).
indetermine(['D3-c', 'E-complement'], ec_photo_fr, sculpture).
oeuvre('D3-a', ec_photo_en, photograph).
oeuvre('D3-a', ec_photo_fr, photographie).
indetermine(['D3-c', 'E-complement'], ec_set_en, lion).
indetermine(['D3-c', 'E-complement'], ec_set_en, paintings).
indetermine(['D3-c', 'E-complement'], ec_lion_en, lion).       % composé d'un complément en « of »
indetermine(['D3-c', 'E-complement'], ec_lion_en, sculpture).
sans_etiquette('D3-c', ecn_lion_en, lion).
oeuvre('D3-a', ecn_lion_en, sculpture).
oeuvre('D3-c', ec_bronze_en, bronze).                         % composé nom d'œuvre, sans complément en « of »
oeuvre('D3-a', ec_bronze_en, sculpture).

% =====================================================================================================================
% § 2 : E-reprise. Voisins : un autre lemme à l'indéfini, ou l'indéfini après
% =====================================================================================================================
doc(er_painting_en, en, description, "A man looks at a painting. The painting shows a ship.", []).
doc(er_painting_fr, fr, description, "Un homme regarde un tableau. Le tableau montre un navire.", []).
doc(er_photo_en, en, description, "A woman holds a photograph. In the photograph, a man sits.", []).
doc(er_photo_fr, fr, description, "Une femme tient une photographie. Dans la photographie, un homme est assis.", []).
doc(er_statue_en, en, description, "A statue stands in a garden. The statue holds a lion.", []).
doc(er_statue_fr, fr, description, "Une statue se dresse dans un jardin. La statue tient un lion.", []).
doc(er_nie_en, en, description, "The garden does not have a sculpture. The sculpture stands outside.", []).
doc(er_nie_fr, fr, description, "Le jardin n'a pas de sculpture. La sculpture se dresse dehors.", []).
doc(ern_autre_en, en, description, "A man looks at a statue. The painting shows a ship.", []).
doc(ern_autre_fr, fr, description, "Un homme regarde une statue. Le tableau montre un navire.", []).
doc(ern_apres_en, en, description, "The painting shows a ship. A man looks at a painting.", []).
indetermine(['D3-b', 'E-reprise'], er_painting_en, painting-2).
indetermine(['D3-b', 'E-reprise'], er_painting_fr, tableau-2).
indetermine(['D3-d', 'E-reprise'], er_photo_en, photograph-2).
indetermine(['D3-d', 'E-reprise'], er_photo_fr, photographie-2).
indetermine(['D3-b', 'E-reprise'], er_statue_en, statue-2).
indetermine(['D3-b', 'E-reprise'], er_statue_fr, statue-2).
indetermine(['D3-b', 'E-reprise'], er_nie_en, sculpture-2).     % le premier est nié : seul le second appuie le code
indetermine(['D3-b', 'E-reprise'], er_nie_fr, sculpture-2).
oeuvre('D3-b', ern_autre_en, painting).
oeuvre('D3-b', ern_autre_fr, tableau).
oeuvre('D3-b', ern_apres_en, painting-1).

% =====================================================================================================================
% § 2 : E-coref seule (une autre entité, sans étiquette, que le lecteur pose la même). Voisins : sans elle
% =====================================================================================================================
doc(ek_attr_en, en, description, "This sculpture is a statue.", []).
doc(ek_app_fr, fr, description, "Une statue, cette sculpture, tient un lion.", []).
doc(ekn_seul_en, en, description, "This sculpture holds a lion.", []).
doc(ekn_seul_fr, fr, description, "Cette sculpture tient un lion.", []).
indetermine(['D3-a', 'E-coref'], ek_attr_en, sculpture).
indetermine(['D3-a', 'E-coref'], ek_app_fr, sculpture).
oeuvre('D3-a', ekn_seul_en, sculpture).
oeuvre('D3-a', ekn_seul_fr, sculpture).

% =====================================================================================================================
% § 2 : « quand l'ancrage est acquis par construction ; sans effet sinon »
% =====================================================================================================================
doc(ar_notice_fr, fr, notice, "Soie et laine au premier plan.", []).
doc(ar_notice_en, en, notice, "Silk and wool in the foreground.", []).
doc(ar_cartel_en, en, cartel, "Silk and wool in the foreground.", []).
doc(ar_savant_fr, fr, savant, "Soie et laine au premier plan.", []).
doc(ar_strict_en, en, inconnu, "Silk and wool in the foreground.", [strict]).
doc(ar_notice_cup_en, en, notice, "This cup is decorated with a lion.", []).
doc(ar_notice_art_en, en, notice, "The artist drew a self-portrait.", []).
% positif voisin : genre inconnu non strict, lu comme une description
doc(ar_inconnu_en, en, inconnu, "This cup is decorated with a lion.", []).

sans_etiquette('ancrage', ar_notice_fr, 'Soie').
sans_etiquette('ancrage', ar_notice_en, 'Silk').
sans_etiquette('ancrage', ar_cartel_en, 'Silk').
sans_etiquette('ancrage', ar_savant_fr, 'Soie').
sans_etiquette('ancrage', ar_strict_en, 'Silk').
sans_temoin_etiquete('ancrage', ar_notice_cup_en, cup).
sans_temoin_etiquete('ancrage', ar_notice_art_en, artist).
indetermine(['D3-a', 'E-sens'], ar_inconnu_en, cup).

% =====================================================================================================================
% § 2 : E-coref, le nom propre ne compte pas, mais l'identité se suit à travers lui
% =====================================================================================================================
doc(d2_appthe_en, en, description, "Tovan, the painter, holds a lion.", []).
doc(d2_appthe_fr, fr, description, "Delorme, le peintre, tient un lion.", []).
mention('D2', d2_appthe_en, painter).        sans_etiquette('D2', d2_appthe_en, lion).
mention('D2', d2_appthe_fr, peintre).        sans_etiquette('D2', d2_appthe_fr, lion).

% L'homme au chapeau, le nom propre, le praticien. E-sujet est admis et non exigé : S6 dit « attribut » ou « apposé d'un nom
% commun », et le praticien est ici apposé au nom propre, lui-même attribut. En français, « Paul Signac » et non « Delorme » :
% UDPipe lit « Delorme » en adjectif après « est », et le lecteur ne pose alors aucune identité.
doc(ek_np_en, en, description, "The man in the hat is Tovan, the painter.", []).
doc(ek_np_fr, fr, description, "L'homme au chapeau est Paul Signac, le peintre.", []).
indetermine(['D2', 'E-coref', admis('E-sujet')], ek_np_en, painter).
indetermine(['D2', 'E-coref', admis('E-sujet')], ek_np_fr, peintre).

% « De même si l'autre a une étiquette différente » : les deux noms sont reconnus. « cup » est douteux (E-sens), « statue »
% ne l'est pas. Sur « cup », E-coref est admis : l'autre (« sculpture », oeuvre) diffère aussi.
doc(ekd_en, en, description, "This sculpture is this cup.", []).
doc(ekd_fr, fr, description, "Cette sculpture est cette coupe.", []).
doc(ekm_en, en, description, "This sculpture is this statue.", []).
doc(ekm_fr, fr, description, "Cette sculpture est cette statue.", []).
indetermine(['D3-a', 'E-coref'], ekd_en, sculpture).
indetermine(['D3-a', 'E-coref'], ekd_fr, sculpture).
indetermine(['D3-a', 'E-sens', admis('E-coref')], ekd_en, cup).
indetermine(['D3-a', 'E-sens', admis('E-coref')], ekd_fr, coupe).
oeuvre('D3-a', ekm_en, sculpture).           oeuvre('D3-a', ekm_en, statue).
oeuvre('D3-a', ekm_fr, sculpture).           oeuvre('D3-a', ekm_fr, statue).
% coref_entre_reconnus(Doc, Mot1, Mot2) : le lecteur les pose la même entité, et « discours » retire les deux
coref_entre_reconnus(ekd_en, sculpture, cup).
coref_entre_reconnus(ekd_fr, sculpture, coupe).
coref_entre_reconnus(ekm_en, sculpture, statue).
coref_entre_reconnus(ekm_fr, sculpture, statue).

% =====================================================================================================================
% § 2 : E-complement, ce qui dépend du complément, et les composés
% =====================================================================================================================
doc(ec_dep_en, en, description, "Small engraving of a woman with a pen.", []).
doc(ec_dep_fr, fr, description, "Gravure d'une femme avec un pinceau.", []).
doc(ecn_dep_fr, fr, description, "Gravure avec un pinceau.", []).          % voisin anglais : ec_with_en
indetermine(['D4', 'E-complement'], ec_dep_en, pen).          oeuvre('D4', ec_dep_en, engraving).
indetermine(['D4', 'E-complement'], ec_dep_fr, pinceau).      oeuvre('D4', ec_dep_fr, 'Gravure').
oeuvre('D4', ecn_dep_fr, pinceau).

% composés reconnus par D4 sous un nom d'œuvre ; voisin : le composé est un nom d'œuvre
doc(ec_silk_en, en, description, "Small silk drawing.", []).
doc(ec_wood_en, en, description, "Black wood engraving.", []).
doc(ecn_bronze_d4_en, en, description, "Small bronze sculpture.", []).
indetermine(['D4', 'E-complement'], ec_silk_en, silk).
indetermine(['D4', 'E-complement'], ec_wood_en, wood).
oeuvre('D4', ecn_bronze_d4_en, bronze).      oeuvre('D4', ecn_bronze_d4_en, sculpture).

% composé qui est un nom d'œuvre, mais dépend du complément (« this set of lion paintings » : d3c_en, ec_set_en)
doc(ec_set_bronze_en, en, description, "This set of bronze sculptures.", []).
indetermine(['D3-c', 'E-complement'], ec_set_bronze_en, bronze).
indetermine(['D3-c', 'E-complement'], ec_set_bronze_en, sculptures).
oeuvre('D3-a', ec_set_bronze_en, set).

% « flower drawings » (exemple de la spécification) : D4 (DISCOURS_SUR_L_OEUVRE § 2) ne retient des compléments que la
% matière ou l'outil, et « flower » n'en est pas. Sous les deux lectures, il n'est jamais « oeuvre ».
doc(ec_flower_en, en, description, "Black flower drawings.", []).
oeuvre('D4', ec_flower_en, drawings).
jamais_oeuvre('E-complement', ec_flower_en, flower).

% =====================================================================================================================
% § 2 : E-coref, un titre compte (« saint Luc est peintre »). Voisin : le même nom propre sans titre
% =====================================================================================================================
% E-sujet est admis et non exigé : S6 vise l'attribut d'un sujet nom commun, et « saint » peut être lu ainsi.
doc(ek_saint_en, en, description, "Saint Luke is a painter.", []).
doc(ek_saint_fr, fr, description, "Saint Luc est peintre.", []).
doc(ekn_saint_en, en, description, "Luke is a painter.", []).
doc(ekn_saint_fr, fr, description, "Luc est peintre.", []).
indetermine(['D2', 'E-coref', admis('E-sujet')], ek_saint_en, painter).   sans_etiquette('D2', ek_saint_en, 'Saint').
indetermine(['D2', 'E-coref', admis('E-sujet')], ek_saint_fr, peintre).   sans_etiquette('D2', ek_saint_fr, 'Saint').
mention('D2', ekn_saint_en, painter).
mention('D2', ekn_saint_fr, peintre).

% =====================================================================================================================
% § 2 : les mots des classes et les noms d'œuvre se cherchent aussi par le singulier (S1, S2). Voisins : un autre mot, un
% autre complément
% =====================================================================================================================
doc(es1_auto_plur_en, en, description, "Self-portraits. The artist holds a lion.", []).
doc(es1_auto_plur_fr, fr, description, "Autoportraits. L'artiste tient un lion.", []).
doc(es1n_paysages_en, en, description, "Landscapes. The artist holds a lion.", []).
doc(es1n_paysages_fr, fr, description, "Paysages. L'artiste tient un lion.", []).
indetermine(['D2', 'E-sujet'], es1_auto_plur_en, artist).
indetermine(['D2', 'E-sujet'], es1_auto_plur_fr, artiste).
mention('D2', es1n_paysages_en, artist).
mention('D2', es1n_paysages_fr, artiste).

% « Bronzes » : UDPipe en garde le pluriel au lemme
doc(es2_sing_en, en, description, "Photographs of the artist. His painter holds a rose.", []).
doc(es2_sing_fr, fr, description, "Dessins de l'artiste. Son peintre tient une rose.", []).
doc(es2_bronzes_fr, fr, description, "Bronzes de l'artiste. Son peintre tient une rose.", []).
doc(es2n_sing_en, en, description, "Photographs of a merchant. His painter holds a rose.", []).
doc(es2n_sing_fr, fr, description, "Dessins d'un marchand. Son peintre tient une rose.", []).
doc(es2n_bronzes_fr, fr, description, "Bronzes d'un marchand. Son peintre tient une rose.", []).
indetermine(['D2', 'E-sujet'], es2_sing_en, painter).         indetermine(['D2', 'E-sujet'], es2_sing_en, artist).
indetermine(['D2', 'E-sujet'], es2_sing_fr, peintre).         indetermine(['D2', 'E-sujet'], es2_sing_fr, artiste).
indetermine(['D2', 'E-sujet'], es2_bronzes_fr, peintre).      indetermine(['D2', 'E-sujet'], es2_bronzes_fr, artiste).
mention('D2', es2n_sing_en, painter).
mention('D2', es2n_sing_fr, peintre).
mention('D2', es2n_bronzes_fr, peintre).

% =====================================================================================================================
% § 2 : E-reprise après un numéral. Voisins : le numéral porte sur un autre lemme
% =====================================================================================================================
doc(er_num_en, en, description, "Two paintings are on a wall. The paintings show a ship.", []).
doc(er_num_fr, fr, description, "Deux tableaux sont accrochés au mur. Les tableaux montrent un navire.", []).
doc(er_num1_en, en, description, "One painting is on a wall. The painting shows a ship.", []).
doc(ern_num_en, en, description, "Two drawings are on a wall. The paintings show a ship.", []).
doc(ern_num_fr, fr, description, "Deux dessins sont accrochés au mur. Les tableaux montrent un navire.", []).
doc(ern_num1_en, en, description, "One drawing is on a wall. The painting shows a ship.", []).
indetermine(['D3-b', 'E-pluriel', 'E-reprise'], er_num_en, paintings-2).
indetermine(['D3-b', 'E-pluriel', 'E-reprise'], er_num_fr, tableaux-2).
indetermine(['D3-b', 'E-reprise'], er_num1_en, painting-2).
indetermine(['D3-b', 'E-pluriel'], ern_num_en, paintings).
indetermine(['D3-b', 'E-pluriel'], ern_num_fr, tableaux).
oeuvre('D3-b', ern_num1_en, painting).

% =====================================================================================================================
% Le générateur : des fragments (un fragment, une phrase), composés au hasard
% =====================================================================================================================
% praticien(Langue, Fragment, Mot, NomPropreDuGroupe ou aucun) : un nom de D2 non ancré
praticien(en, "The artist holds a lion.", artist, aucun).
praticien(en, "His sculptor holds a rose.", sculptor, aucun).
praticien(en, "The painter Tovan holds a rose.", painter, "Tovan").
praticien(en, "Tovan works as a printmaker.", printmaker, "Tovan").
praticien(fr, "L'artiste tient un lion.", artiste, aucun).
praticien(fr, "Son sculpteur tient une rose.", sculpteur, aucun).
praticien(fr, "Le peintre Delorme tient une rose.", peintre, "Delorme").
praticien(fr, "Son photographe tient une rose.", photographe, aucun).
praticien(fr, "Delorme est un sculpteur.", sculpteur, "Delorme").
% signe(Langue, Fragment, Signe)
signe(en, "A self-portrait is on the wall.", s1).
signe(en, "A portrait of the artist is on the wall.", s2).
signe(en, "The face represents the artist.", s3).
signe(en, "He represents himself.", s3).
signe(en, "The statue depicts a sculptor.", s3).
signe(en, "A photograph of the artist is on the wall.", s2).
signe(en, "A painter sits at an easel.", s5).
signe(en, "The man in the red hat is the artist.", s6).
signe(fr, "Un autoportrait est accroché au mur.", s1).
signe(fr, "Un portrait de l'artiste est accroché au mur.", s2).
signe(fr, "Le visage représente l'artiste.", s3).
signe(fr, "Il se représente.", s3).
signe(fr, "La statue représente un sculpteur.", s3).
signe(fr, "Une photographie de l'artiste est accrochée au mur.", s2).
signe(fr, "Un peintre est assis à un chevalet.", s5).
signe(fr, "L'homme au chapeau rouge est l'artiste.", s6).
% voisin(Langue, Fragment) : le même genre de phrase, sans signe
voisin(en, "A landscape is on the wall.").
voisin(en, "A portrait of a merchant is on the wall.").
voisin(en, "The statue depicts a merchant.").
voisin(en, "He washes himself near a well.").
voisin(en, "A drawing by the artist is on the wall.").
voisin(fr, "Un paysage est accroché au mur.").
voisin(fr, "Un portrait d'un marchand est accroché au mur.").
voisin(fr, "La statue représente un marchand.").
voisin(fr, "Il se lave près d'un puits.").
voisin(fr, "Un dessin par l'artiste est accroché au mur.").
% objet(Langue, Fragment, Mot, Etiquette) : un nom de D3 ; E-sujet ne le touche pas
objet(en, "This cup is decorated with a lion.", cup, indetermine).
objet(en, "A dog is under the paintings.", paintings, indetermine).
objet(en, "A woman admires the statue.", statue, oeuvre).
objet(en, "The sculptures stand in a garden.", sculptures, indetermine).
objet(en, "These prints show a lion.", prints, oeuvre).
objet(fr, "Cette coupe est ornée d'un lion.", coupe, indetermine).
objet(fr, "Un chien est couché sous les tableaux.", tableaux, indetermine).
objet(fr, "Une femme admire la statue.", statue, oeuvre).
objet(fr, "Les sculptures se dressent dans un jardin.", sculptures, indetermine).
objet(fr, "Ces gravures montrent un lion.", gravures, oeuvre).
