# Extrait de WOLF

**Licence : CeCILL-C** (texte : `LICENSE`, copié de `omw-1.4/fra/LICENSE`).

WOLF, le Wordnet Libre du Français : Benoît Sagot, Darja Fišer (Inria, ALPAGE), <http://alpage.inria.fr/~sagot/wolf-en.html>,
dans l'édition de l'Open Multilingual Wordnet 1.4 (`omw-1.4/fra/wn-data-fra.tab`).

**Notice des modifications (CeCILL-C).** `wn-data-fra.tab` est une version MODIFIÉE : seules y figurent l'en-tête de la source et
les lignes (`offset-pos`, `fra:lemma`, lemme) dont le synset est l'un de ceux de `../wordnet/` ou dont le lemme a la clé d'un
lemme que K lit (inventaire des sens, `docs/SPECIFICATION_K.md`, § 7.1). Aucune ligne n'est modifiée, aucune n'est ajoutée ; l'ordre de
la source est gardé. Le fichier est produit par `outils/ci/extraire_donnees_ci.py` (empreintes dans `../MANIFESTE.json`) et reste
soumis à la CeCILL-C.
