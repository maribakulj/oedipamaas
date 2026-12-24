%   La table des sortes sur WordNet 3.0 (docs/ETAPE2_SENS_LIBELLES.md, § 4.3, § 6.1). Lue par oedipamaas/k/sortes.pl (lecture
%   contrôlée, jamais consultée), qui vérifie INV-S1 et INV-S2 au chargement. Les 15 sortes candidates du § 4.3 ; parmi leurs 105
%   paires, 74 passent INV-S1 et sont déclarées, 31 sont rejetées (un synset au moins est sous les deux ; le nombre et un exemple).
%   Statut (rectificatif § 4.7) : la liste d'axiomes est vide ; les 74 paires sont des indices, qui n'excluent rien. Les sortes ne
%   font que préférer (principes 1.1) ; INV-S1 et INV-S2 restent contrôlés, parce que la table sert encore la préférence.
%   Le fondement des paires n'est pas écrit ici : il vient de la configuration (question Q-B ; par défaut une hypothèse).
%   La correspondance lexfile -> sorte est celle des sondes S6 à S8 (annexe A, sortes_communes.pl) : 14 fichiers lexicographiques.
%   noun.object n'a pas de sorte ici (la question est remontée).

version_table('wordnet30-1.1').

sorte(personne, 100007846).
sorte(animal, 100015388).
sorte(plante, 100017222).
sorte(artefact, 100021939).
sorte(nourriture, 100021265).
sorte(partie_du_corps, 105220461).
sorte(lieu, 100027167).
sorte(substance, 100019613).
sorte(objet_naturel, 100019128).
sorte(sentiment, 100026192).
sorte(acte, 100030358).
sorte(evenement, 100029378).
sorte(attribut, 100024264).
sorte(communication, 100033020).
sorte(groupe, 100031264).

lexfile_sorte('noun.person', personne).
lexfile_sorte('noun.animal', animal).
lexfile_sorte('noun.plant', plante).
lexfile_sorte('noun.artifact', artefact).
lexfile_sorte('noun.food', nourriture).
lexfile_sorte('noun.body', partie_du_corps).
lexfile_sorte('noun.location', lieu).
lexfile_sorte('noun.substance', substance).
lexfile_sorte('noun.feeling', sentiment).
lexfile_sorte('noun.act', acte).
lexfile_sorte('noun.event', evenement).
lexfile_sorte('noun.attribute', attribut).
lexfile_sorte('noun.communication', communication).
lexfile_sorte('noun.group', groupe).

% --- paires disjointes dans WordNet (INV-S1 vérifié au chargement), avec leur statut (indice pour toutes) -------------------
paire_declaree(acte, animal, indice).
paire_declaree(acte, attribut, indice).
paire_declaree(acte, lieu, indice).
paire_declaree(acte, nourriture, indice).
paire_declaree(acte, objet_naturel, indice).
paire_declaree(acte, partie_du_corps, indice).
paire_declaree(acte, personne, indice).
paire_declaree(acte, plante, indice).
paire_declaree(acte, sentiment, indice).
paire_declaree(acte, substance, indice).
paire_declaree(animal, artefact, indice).
paire_declaree(animal, attribut, indice).
paire_declaree(animal, communication, indice).
paire_declaree(animal, evenement, indice).
paire_declaree(animal, lieu, indice).
paire_declaree(animal, nourriture, indice).
paire_declaree(animal, objet_naturel, indice).
paire_declaree(animal, partie_du_corps, indice).
paire_declaree(animal, personne, indice).
paire_declaree(animal, plante, indice).
paire_declaree(animal, sentiment, indice).
paire_declaree(animal, substance, indice).
paire_declaree(artefact, objet_naturel, indice).
paire_declaree(artefact, partie_du_corps, indice).
paire_declaree(artefact, personne, indice).
paire_declaree(artefact, plante, indice).
paire_declaree(artefact, sentiment, indice).
paire_declaree(attribut, communication, indice).
paire_declaree(attribut, groupe, indice).
paire_declaree(attribut, nourriture, indice).
paire_declaree(attribut, objet_naturel, indice).
paire_declaree(attribut, plante, indice).
paire_declaree(attribut, substance, indice).
paire_declaree(communication, nourriture, indice).
paire_declaree(communication, objet_naturel, indice).
paire_declaree(communication, partie_du_corps, indice).
paire_declaree(communication, plante, indice).
paire_declaree(communication, sentiment, indice).
paire_declaree(communication, substance, indice).
paire_declaree(evenement, lieu, indice).
paire_declaree(evenement, nourriture, indice).
paire_declaree(evenement, objet_naturel, indice).
paire_declaree(evenement, partie_du_corps, indice).
paire_declaree(evenement, personne, indice).
paire_declaree(evenement, plante, indice).
paire_declaree(evenement, sentiment, indice).
paire_declaree(evenement, substance, indice).
paire_declaree(groupe, objet_naturel, indice).
paire_declaree(groupe, partie_du_corps, indice).
paire_declaree(groupe, sentiment, indice).
paire_declaree(lieu, nourriture, indice).
paire_declaree(lieu, objet_naturel, indice).
paire_declaree(lieu, partie_du_corps, indice).
paire_declaree(lieu, personne, indice).
paire_declaree(lieu, plante, indice).
paire_declaree(lieu, sentiment, indice).
paire_declaree(lieu, substance, indice).
paire_declaree(nourriture, partie_du_corps, indice).
paire_declaree(nourriture, personne, indice).
paire_declaree(nourriture, plante, indice).
paire_declaree(nourriture, sentiment, indice).
paire_declaree(objet_naturel, personne, indice).
paire_declaree(objet_naturel, plante, indice).
paire_declaree(objet_naturel, sentiment, indice).
paire_declaree(partie_du_corps, personne, indice).
paire_declaree(partie_du_corps, plante, indice).
paire_declaree(partie_du_corps, sentiment, indice).
paire_declaree(partie_du_corps, substance, indice).
paire_declaree(personne, plante, indice).
paire_declaree(personne, sentiment, indice).
paire_declaree(personne, substance, indice).
paire_declaree(plante, sentiment, indice).
paire_declaree(plante, substance, indice).
paire_declaree(sentiment, substance, indice).

% --- paires rejetées : communs(Nombre, ExempleSynset, Mot) : le nombre de synsets sous les deux sortes, et l'un d'eux ---------------
paire_rejetee(acte, artefact, communs(3, 107186148, invitation)).
paire_rejetee(acte, communication, communs(30, 100547244, scat)).
paire_rejetee(acte, evenement, communs(6877, 100030358, act)).
paire_rejetee(acte, groupe, communs(13, 100296585, procession)).
paire_rejetee(animal, groupe, communs(1, 102472987, world)).
paire_rejetee(artefact, attribut, communs(38, 102700422, 'alto relievo')).
paire_rejetee(artefact, communication, communs(43, 102924554, bus)).
paire_rejetee(artefact, evenement, communs(27, 106613686, movie)).
paire_rejetee(artefact, groupe, communs(13, 102879087, bouquet)).
paire_rejetee(artefact, lieu, communs(13, 102746683, 'artist\'s loft')).
paire_rejetee(artefact, nourriture, communs(2, 107938007, multivitamin)).
paire_rejetee(artefact, substance, communs(46, 102677136, acrylic)).
paire_rejetee(attribut, evenement, communs(5, 114102454, 'coronary occlusion')).
paire_rejetee(attribut, lieu, communs(119, 102991711, cell)).
paire_rejetee(attribut, partie_du_corps, communs(10, 105279953, 'glenoid fossa')).
paire_rejetee(attribut, personne, communs(54, 109763349, acolyte)).
paire_rejetee(attribut, sentiment, communs(446, 100026192, feeling)).
paire_rejetee(communication, evenement, communs(31, 100547244, scat)).
paire_rejetee(communication, groupe, communs(55, 106285090, sentence)).
paire_rejetee(communication, lieu, communs(3, 108571459, 'finishing line')).
paire_rejetee(communication, personne, communs(1, 110375402, 'old man')).
paire_rejetee(evenement, groupe, communs(14, 100296585, procession)).
paire_rejetee(groupe, lieu, communs(45, 108505573, desert)).
paire_rejetee(groupe, nourriture, communs(1, 108385989, 'power breakfast')).
paire_rejetee(groupe, personne, communs(5, 109676490, 'Aborigine')).
paire_rejetee(groupe, plante, communs(3, 111856055, 'Agdestis')).
paire_rejetee(groupe, substance, communs(8, 114629561, astatine)).
paire_rejetee(nourriture, objet_naturel, communs(3, 107767344, olive)).
paire_rejetee(nourriture, substance, communs(348, 105399034, milk)).
paire_rejetee(objet_naturel, partie_du_corps, communs(27, 101458616, investment)).
paire_rejetee(objet_naturel, substance, communs(19, 101896031, feather)).
