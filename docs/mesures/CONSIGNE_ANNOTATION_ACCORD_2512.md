# Consigne d'annotation : un mot français et un concept de WordNet (25/12/2026)

Cette consigne est donnée mot pour mot à chaque annotateur. Il ne reçoit rien d'autre que son lot.

---

Vous jugez des couples (mot français, concept). Le concept est un synset de WordNet 3.0 (anglais), décrit par ses lemmes
anglais, sa définition, son fichier lexicographique (`noun.artifact`, `noun.person`…) et son hyperonyme direct.

La question : **quelle relation y a-t-il entre le mot français, pris dans l'un quelconque de ses sens usuels ou
spécialisés attestés (y compris en histoire de l'art, en religion, en mythologie), et ce concept ?** Le couple est jugé
hors contexte. Choisissez le sens du mot français qui va le mieux avec le concept, puis donnez une cote :

- **E (équivalence)** : dans ce sens, le mot français désigne ce concept, ni plus large ni plus étroit. Un dictionnaire
  bilingue sérieux pourrait donner les lemmes anglais comme traduction de ce sens. Une forme fléchie usuelle (pluriel
  courant, féminin d'un nom de personne) compte comme le mot.
- **G (le concept est plus général)** : le mot français désigne une espèce ou un cas particulier du concept, et aucun de
  ses sens ne couvre tout le concept (« vigne » pour *vine*, toute plante grimpante).
- **S (le concept est plus spécifique)** : le concept est une espèce ou un cas particulier de ce que désigne le mot, et
  aucun sens du mot ne s'y restreint (« montre » pour *wristwatch*).
- **C (simple compatibilité)** : le mot et le concept se touchent sans que l'un contienne l'autre : sens voisin,
  chevauchement, métonymie (le contenant pour le contenu), action pour résultat, ou catégorie grammaticale différente
  (un verbe ou un adjectif français pour un concept nominal).
- **X (faux)** : aucun sens du mot ne correspond au concept.

Donnez aussi une **certitude** : `sure`, ou `douteuse` quand vous hésitez entre deux cotes ou ne connaissez pas assez le
mot ou le concept. Une hésitation ne se cache pas : mieux vaut `douteuse` qu'une cote sûre au hasard.

Ne cherchez pas d'aide extérieure : jugez d'après votre connaissance du français et de l'anglais, et d'après la
définition donnée. Ne devinez pas comment le couple a été produit.

Rendez un fichier TSV, avec l'en-tête `id	cote	certitude	raison`, une ligne par couple, dans l'ordre du lot. La raison
tient en une courte phrase (le sens français retenu, ou ce qui manque).
