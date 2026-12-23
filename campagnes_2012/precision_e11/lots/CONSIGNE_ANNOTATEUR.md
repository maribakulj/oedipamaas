# Consigne commune aux annotateurs (précision E11, 23/12)

Chaque lot reprend mot pour mot la feuille du 19/12 : la question, la table des réponses, l'accompagnement et le format
de réponse. C'est le seul cadre qui fait foi. Pour chaque élément, tu juges si la description justifie la notation
proposée. Le libellé et les ancêtres donnent le sens de la notation.

- Tu travailles seul, à l'aveugle. Tu ne connais ni l'autre annotateur, ni le système qui a proposé les notations, ni
  aucune sortie d'outil. Ne cherche pas à les connaître.
- Tu peux lire Iconclass sous /home/user/donnees/iconclass-data pour préciser le sens d'une notation. Tu ne dois lire
  aucun autre fichier de precision_e11/ que ton lot et cette consigne : ni cle_privee.json, ni tirage.json, ni
  population_e11.jsonl, ni les lots de l'autre exemplaire, ni rien d'autre.
- Tu réponds à tous les éléments, sans exception : `indecidable` est une réponse, pas un oubli.
- La sortie est un fichier JSON valide (une liste d'objets, un par élément), écrit au chemin indiqué. Vérifie-le avec
  `python3 -c "import json;json.load(open(...))"`, puis vérifie que les identifiants sont exactement ceux du lot.
