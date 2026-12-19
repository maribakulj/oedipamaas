# Consignes au juge

Le fichier `fiches.tsv` contient 180 fiches, mélangées, en français et en anglais. Chaque fiche donne une notation Iconclass, la langue, le libellé de cette notation, un mot-tête N et un complément X : le libellé contient N lié à X par « de », « of » ou « 's » (par exemple *N de X*, *N of X*, *X's N*). Jugez chaque fiche d'après le libellé seul ; ne consultez aucune autre source sur la fiche.

Deux questions par fiche.

1. **Colonne `tete_est_nom_d_action_O_D_N` : dans ce libellé, la tête N est-elle un nom d'action ?** Un nom d'action désigne, dans le libellé, une action, un événement ou un processus que l'on pourrait reformuler par un verbe avec ses participants.
   - **O** : oui.
   - **N** : non (objet, lieu, partie, personne, parenté, titre, texte, symbole, période, qualité, nom d'agent, etc.).
   - **D** : douteux (état ou attitude vécue, récit ou fête pris comme événement, verbe support, ou lecture incertaine). Écrivez la raison dans `note`.
   Le jugement porte sur l'emploi dans ce libellé, non sur le mot en général.
2. **Colonne `role_du_genitif` : le génitif exprime-t-il un rôle de la tête ?**
   - **agent** : X accomplit l'action.
   - **patient** : X subit l'action.
   - **theme** : X est le contenu ou le sujet de l'action ou de l'état (par exemple le contenu d'une annonce).
   - **autre** : lieu, source, nature, matière, ou toute autre relation.
   - Si N n'est pas un nom d'action (N), écrivez `autre` et, dans `note`, la nature du génitif (possession, partie, matière, apposition, parenté, lieu, etc.). Pour D, remplissez aussi la colonne.
   En cas d'hésitation entre agent et patient, notez l'ambiguïté dans `note` et choisissez la lecture la plus naturelle.

Remplissez uniquement les colonnes `tete_est_nom_d_action_O_D_N`, `role_du_genitif` et `note`. Ne modifiez ni l'ordre ni les autres colonnes. Les fiches ont été tirées au hasard : vous ne devez chercher aucune régularité dans leur ordre, qui est sans signification.
