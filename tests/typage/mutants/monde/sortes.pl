%   Monde d'essai : la table des sortes, au format de oedipamaas/k/sortes_wordnet30.pl (lue, jamais consultée). § 4.7 :
%   toutes les paires sont des indices ; aucune n'exclut.
version_table('essai-2').
sorte(animal, 100000100).
sorte(personne, 100000200).
sorte(plante, 100000300).
sorte(artefact, 100000400).
lexfile_sorte('noun.animal', animal).
lexfile_sorte('noun.person', personne).
lexfile_sorte('noun.plant', plante).
lexfile_sorte('noun.artifact', artefact).
paire_declaree(animal, personne, indice).
paire_declaree(animal, plante, indice).
paire_declaree(personne, plante, indice).
paire_declaree(animal, artefact, indice).
