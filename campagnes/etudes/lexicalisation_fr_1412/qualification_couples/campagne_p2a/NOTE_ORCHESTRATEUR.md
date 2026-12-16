# Notes de l'orchestrateur, campagne P2a

- 14/12 : P2a gelée par `21_adjudication_p2a.py finaliser` : 687 unités (643 concordantes, 44 adjudiquées) ; 599 oui, 84 non (77 sens_voisin, 5 sans_rapport, 1 autre, 1 forme_fautive), 4 indecidable.
- `adjudication/verification.json` est le procès-verbal d'AVANT remise à l'adjudicateur (357 contrôles, 0 échec). Après l'adjudication, je l'ai relancé par erreur : il échoue alors normalement (`dossier_auditeur_contenu_exact`, les réponses sont dans le dossier) et il a écrasé le fichier. Je l'ai régénéré en retirant provisoirement les deux fichiers de l'adjudicateur : de nouveau 357 contrôles, 0 échec. Seul le champ `detail` du dossier de brouillon diffère. L'empreinte dans SHA256SUMS.txt est mise à jour en conséquence.
- Défauts de consigne relevés par l'adjudicateur, à reporter au bilan :
  1. « même chose dans la même phrase » contre `sens_voisin` (trop précis ou trop général) ;
  2. casse d'une langue à l'autre ;
  3. « indecidable » en cas de double lecture (partie commune) contre « choisir une règle » (adjudication) ;
  4. existence du mot français non jugée ;
  5. `autre_categorie` contre `sens_voisin` pour un adjectif employé comme nom.
  Lecture large retenue (35 oui sur 44) ; une lecture stricte du défaut 1 ferait passer à non plusieurs éléments `equivalent_moins_courant` (sensibilité à calculer).
