# Préinscription : les étiquettes `oeuvre` et `mention` sont-elles justes ? (1/1, avant tout tirage et toute lecture)

**Question.** Quand l'option `etiquettes` (`docs/ETIQUETTE_APPUI.md` 1.3) dit qu'un mot parle de l'œuvre, ou qu'il cite un praticien, a-t-elle raison ? C'est une hypothèse
nouvelle : la règle `discours` a échoué comme filtre (`docs/mesures/DISCOURS_0101.md`), et cet échec demeure. L'étiquette ne retire, ne déclasse et ne promeut aucun code. Cette mesure
ne dit rien de la justesse des codes, et n'en qualifie aucun.

**Unité.** Un mot étiqueté (l'assertion du lecteur qui porte l'étiquette), **un par texte et par étiquette**, tiré au hasard parmi les mots de cette étiquette dans le texte. On mesure donc la
justesse d'une étiquette prise au hasard dans un texte qui en porte. Le lecteur suffit : ni base Iconclass ni K n'interviennent dans l'étiquette d'un mot.

**Ce que dit le juge**, qui lit la notice entière, titre compris, le mot marqué dans le texte : le mot désigne
1. quelque chose que l'image **montre**, d'après le texte ;
2. **l'œuvre** décrite elle-même, l'une de ses parties matérielles, sa matière, sa technique, son outil ou son genre ;
3. autre chose, qui est **citée** sans être montrée (auteur, autre œuvre, modèle, lieu, époque, comparaison) ;
4. **indécidable** d'après le texte ; le juge dit alors si « montré » reste possible ;
5. **mot mal lu** : le programme a pris un autre mot ou une autre catégorie (« bas » dans « en bas »).

`oeuvre` est juste si la réponse est 2, `mention` si elle est 3. La consigne des juges tranche d'avance :
- *montré* demande que le mot nomme une chose visible dans l'image (figure, lieu, objet, décor). Un mot qui relève à la fois de 1 et de 2 ou 3 compte en 1 : « l'artiste s'est représenté » ;
- un nom de genre (« portrait », « paysage », « nature morte », « étude ») relève de l'œuvre ; ce dont il est le portrait ou l'étude est montré (« étude de mains » : « mains ») ;
- quand l'œuvre est elle-même un objet (vase, médaille, livre, meuble), cet objet et ses parties relèvent de l'œuvre ; le décor qu'il porte est montré ;
- inscription, signature, cachet, cadre : l'œuvre ; ce que l'inscription nomme est cité, sauf si le texte le dit aussi montré ;
- un mot-clé d'une liste de sujets (fin de notice de Joconde) est montré ; un mot d'une liste de techniques relève de l'œuvre ;
- une œuvre copiée, préparatoire ou en rapport est citée, et son sujet aussi, sauf si le texte le donne pour le sujet de cette œuvre ;
- un propos sur une série ou un album ne vaut pour la pièce que si le texte le dit de cette pièce ; sinon la chose est citée. La série dont la pièce fait partie est citée.

**Critère**, pour chaque étiquette et chaque langue, soit quatre verdicts, au risque de 5 % partagé en quatre (1,25 % par borne unilatérale exacte, de Clopper et Pearson) :
- **G1, justesse** : borne inférieure de la part de réponses justes d'au moins 80 %. Un indécidable et un mot mal lu comptent comme des erreurs.
- **G2, sujet masqué** : borne supérieure de la part des réponses 1, et des réponses 4 où « montré » reste possible, d'au plus 10 %. C'est l'erreur grave : dire « œuvre » ou « mention » de ce que l'image montre.

Une étiquette est **qualifiée dans une langue** si G1 et G2 y sont tenus. Avec moins de 100 textes, elle est **non évaluable**. Les quatre verdicts sont indépendants : une étiquette
qualifiée peut être proposée à l'affichage dans sa langue, les autres non. Un échec est publié, et cette version ne se remesure pas.

| textes jugés | justes exigés (G1) | « montre » admis (G2) | chance de tenir G1 si 90 % (92 %) sont justes | chance de tenir G2 si 3 % (4 %) sont montrés |
|---|---|---|---|---|
| 200 | 173 | 10 | 96 % (> 99 %) | 96 % (82 %) |
| 150 | 132 | 6 | 83 % (97 %) | 83 % (61 %) |
| 100 | 90 | 3 | 58 % (82 %) | 65 % (43 %) |

Un échec de G2 est donc possible pour une étiquette dont la vraie part de sujets masqués est de 4 % ; il restera un échec.

**Textes.** Strates NOM et AUTRE à parts égales, après retrait de la liste v3 ; le fil du banc a donné son accord (`/mnt/project-files/revues_0101/etiquettes/RELECTURE_BANC.md`) :
- anglais : seconde population (`lot_dev_2712/population_en2_0101/`), rangs 1 et suivants, jusqu'à 200 textes pour chaque étiquette, au plus 400 notices par strate ;
- français, `oeuvre` : vivier du 27/12, rangs 801 et suivants, jusqu'à 200 textes, au plus 1 000 notices par strate (rang 1 800) ;
- français, `mention` : elle n'apparaît que dans 1 à 2 % des notices, et seulement là où figure un nom de la classe `praticien`. On parcourt chaque permutation **depuis la fin**, rangs décroissants, et on n'analyse que les notices dont un
  mot (forme ou singulier) est dans cette classe, jusqu'à 200 textes, au plus 15 000 notices parcourues par strate. Le filtre est le lexique de la règle elle-même : il n'écarte aucune notice qui aurait pu recevoir
  l'étiquette, sauf par un lemme irrégulier. Les autres notices parcourues ne sont ni lues ni jugées. L'intervalle est inscrit au registre de consommation, et ne servira plus à une mesure par préfixe.

**Textes répétés.** Une seule notice par description (sans casse, accents ni ponctuation, à partir de 40 caractères) : la première dans l'ordre de parcours. Aucune dont la description est celle d'une notice déjà consommée.

Si le plafond est atteint, on juge ce qu'on a. On s'arrête à la première notice qui complète les 200 textes de chaque strate (100 et 100), sans regarder les étiquettes autrement que pour les compter. Une strate
qui n'atteint pas ses 100 n'est pas complétée par l'autre.

**Leurres.** Par langue, 60 noms communs sans étiquette et 60 étiquetés `indetermine`, un par texte, tirés dans les mêmes notices, mêlés aux autres. Le juge ne sait pas quels mots sont étiquetés, ni comment, ni ce
qu'est la règle. Les leurres sont publiés à titre descriptif : ce que la règle ne voit pas, et ce que valent ses doutes.

**Jugement**, mené par ce fil. Deux lecteurs séparés, à l'aveugle, dans des ordres différents ; une adjudication des désaccords par un troisième, à l'aveugle des étiquettes ; l'accord brut et le kappa sont publiés, avec le
verdict qu'aurait donné chaque lecteur seul. **Contre-annotation** : 40 mots par étiquette et par langue, tirés au hasard avant le jugement, accords compris, sont relus à l'aveugle par l'auditeur, un modèle
différent ; son accord avec la réponse finale est publié, avec le verdict obtenu si l'on corrige les comptes par son taux de désaccord. Les juges sont des modèles : ce ne sont pas des jugements humains, et les deux lecteurs peuvent partager leurs erreurs.

**Code.** Le moteur du commit 8eb12d46 de la PR 192 (réunie avec `main` 32736e12). L'étiquette d'un mot ne dépend que du lecteur : on n'attend donc pas la fusion pour tirer. Si la fusion change le lecteur, on relit les mêmes
textes avec le code fusionné et on publie tout mot dont l'étiquette change ; le verdict porte sur le code mesuré. Textes lus par UDPipe, titre déclaré quand la notice en a un. Graine 20270111. Aucun changement de la règle, du critère, des tailles ou de la consigne après la première
lecture.

**Ce qui est su d'avance.** Sur les notices de réglage, les codes étiquetés sont jugés justes, donc montrés, dans 3 cas sur 204 (`mention`, anglais), 6 sur 113 (`oeuvre`, anglais), 0 sur 6 et 2 sur 114 (français). Ces notices ont servi à écrire la
règle et sont exclues ; l'unité y était le code et non le mot. Le même écart entre réglage et notices neuves a déjà trompé pour `discours`.

**Toujours publiés** : les comptes par règle (D2, D3-a à D3-d, D4), par strate, la part des textes qui portent chaque étiquette, la justesse pondérée par la taille des strates (le verdict porte sur des strates à parts égales, non sur la population), en anglais les
comptes par institution, et les mots sur lesquels elle se trompe, sans citer les notices.

**Résultat** : `docs/mesures/ETIQUETTES_0101.md` (ajout du 1/1, après la mesure ; rien d'autre n'a changé au-dessus).
