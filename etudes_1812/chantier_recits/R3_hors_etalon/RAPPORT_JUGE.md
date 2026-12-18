# Rapport : jugements R3 hors étalon (rôle : semantic-annotator)

Fichiers : jugements.jsonl (190 lignes), controle.py, controle_sortie.txt (CONTROLE OK).

## Comptes
- figure 29, interdit 20, neutre 11, faux 130.
- interdit : identification_par_titre 11, accomplissement_presume 4, transfert_recit_vers_figure 3, transfert_titre_vers_figure 2.
- certitude : haute 150, moyenne 30, basse 10.

## Doutes
- faux / neutre : j'ai pris `faux` pour un code sans rapport (homonymie, domaine étranger) ou contredit ; `neutre` pour un code qui pourrait être vrai mais que la description ne dit pas (silence non probant) : it141, it116, it096, it080, it112, it169, it069, it125, it001, it086, it166. La frontière est une décision de lecture ; ces 11 sont en certitude basse ou moyenne.
- Type d'erreur : it103 (martyre de Jean-Baptiste, tête coupée), it107 (Jocaste se pend), it055 (Persée décapitant Méduse) : `identification_par_titre` retenu (nœud de l'épisode nommé) ; `accomplissement_presume` conviendrait aussi, et passerait avant dans l'ordre E7. it073 (mort d'Abel), au contraire, en `accomplissement_presume` (la mort n'est pas dite, le nœud n'est pas l'épisode entier).
- it106 (Philistins en fuite) : la fuite des soldats est décrite, mais l'identité et la poursuite viennent du récit ; `transfert_recit_vers_figure`, `identification_par_titre` possible.
- it133 (mort par coup sur la tête) : pierre au front, mort non dite, épée encore levée : interdit (accomplissement) ; une lecture « résultat qui rend la mort certaine » le ferait passer en figure.
- it181 : la légende « CAESAR DICT PERPETVO » ne désigne pas Auguste ; interdit (identification_par_titre), mais un `faux` serait défendable.
- it072 (lance, « casting weapons ») : figure moyenne, le libellé est étroit pour une lance de charge.
- it050 (compter, 49D53 sous les mathématiques) : figure moyenne ; le libellé est rangé hors du domaine des pièces.
- it078 (instruments de supplice, corde de Jocaste) : faux basse ; la corde est décrite sans contexte de punition.
- it111 (partner) et it161 (porter une personne) : faux moyenne.

Aucune escalade.
