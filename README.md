# Donjon en Direct

Roguelite tour par tour pour Android (Flutter). La Terre a été rachetée par un conglomérat galactique
du divertissement : vous êtes le candidat du jour d'un donjon filmé en direct, commenté par MAESTRO,
un animateur cabotin. Objectif : descendre le plus bas possible.

## Jouer

- **Tap** sur une case : déplacement automatique (s'arrête si un monstre apparaît).
- **Tap** sur une case voisine ou **swipe** : un pas / une attaque.
- **Tap sur soi** : attendre (ou descendre si on est sur l'escalier).
- **SAC** : équiper une arme / un accessoire, boire, jeter (chaque action prend un tour).
- **Coffre clignotant** (en bas à droite) : ouvrir ses loot boxes (gratuit, hors tour).
- Clavier (PC) : flèches / ZQSD / WASD, `Espace` attendre, `Entrée` descendre, `P` potion de soin,
  `I` sac, `B` loot box, `K` pouvoir, `H` coup lourd, `G` pousser, `F` parer, `T` tirer, `R` rejouer.
- **Trophée** (en haut) : tableau d'honneur des succès, commentés par MAESTRO. Toucher la notification
  d'un succès ouvre le tableau directement dessus.
- **BETES** (en haut) : le bestiaire. **Appui long** sur un monstre : sa fiche.
- **SORTS** (barre de combat) : le grimoire, dès qu'un sort est connu.
- **Barre du show** (sous les PV) : audience, hype, tours avant démolition, jauges des sponsors.
  La toucher ouvre la régie (sponsors, talents).
- Builds debug uniquement : appui long sur « ETAGE » = une loot box Or ; appui long sur la barre du
  show = téléportation sur l'escalier.

## Mécaniques

- **Fioles mystère** : 7 effets (régénération, force, robustesse, poison, téléportation, clairvoyance,
  rage) avec un aspect différent à chaque run ; on les identifie en les goûtant.
- **Loot boxes** Bronze / Argent / Or / Légendaire : gagnées par les succès, les montées de niveau,
  les coffres et les mimiques. Raretés Commun → Légendaire.
- **Succès** (81, dont des secrets) : combat, magie, artisanat, butin, exploration, un par évolution.
  Ils rapportent loot boxes, objets, composants ou or.
- **Mimiques** (dès l'étage 2) : des coffres avec des dents, indiscernables des vrais.
- **Le show** : la hype monte avec les combats, combos, risques et exploits, et retombe quand on
  traîne. L'audience suit la hype. Trop d'ennui et la régie lâche des monstres (rebondissement).
- **Sponsors** (3 par run parmi 8) : chacun a ses goûts (sang, potions, agonie, exploration, or,
  vitesse, shopping, exploits). Satisfaits, ils parachutent des loot boxes.
- **Fin d'épisode** : chaque étage a un compte à rebours ; à zéro, il est démoli (dégâts croissants).
- **Interview** à chaque sortie d'étage : 2 à 3 questions de MAESTRO, 3 réponses au choix, réaction du
  public et conséquences (hype, or, soins, sponsors, temps ou monstres en plus à l'étage suivant).
  Certaines questions dépendent de ce qui vient de se passer (poison, mimique, quasi-mort, carnage…).
- **Coulisses** : un talent parmi 3 (15 au total), infirmerie, boutique.

## Profondeur

- **5 zones** de 3 étages, chacune avec son décor, ses monstres et son boss : les Égouts, le Parc
  d'attractions abandonné, le Centre commercial, le Plateau télé, l'Administration infernale.
- **51 monstres** + **5 boss** (étages 3, 6, 9, 12, 15). Un boss garde l'escalier et le verrouille ;
  certains appellent des renforts ou s'enragent. Vaincre le Directeur des Programmes à l'étage 15
  gagne la saison.
- **Altérations** : poison, feu (dégâts par tour), étourdi (tour perdu), gêné (coups à moitié).
  Certaines armes les infligent, des bagues en immunisent, la potion de soin retire poison et feu,
  le pansement sponsorisé retire tout.

## Tutoriel

22 conseils de MAESTRO (`lib/content/tips.dart`) s'affichent chacun une seule fois, au moment où la
mécanique apparaît : déplacements, bandeau, premier monstre, pouvoir, potions, sac, loot box, coffres,
lieux, pièges, escalier, compte à rebours, hype, sponsors, altérations, boss, interview, coulisses, fin
de run, Loge. Le choix du conseil est fait par `nextInGameTip` (`lib/ui/tutorial.dart`). Réglages :
couper les conseils ou les revoir depuis le début.

## Combat tactique

- **Intentions** : une étiquette au-dessus de chaque monstre annonce son prochain geste (« ! » frappe,
  « ... » orange prépare un coup lourd, « !! » l'abat, « > » tire, « ... » gris recharge, « ** » explose,
  « + » soigne, « < » fuit, « z » sonné).
- **Endurance** (5 points, remonte seule, plus vite en attendant) et **barre de combat** : LOURD (2),
  POUSSER (1, projette de 2 cases et déséquilibre), PARER (2, bloque le prochain coup au contact et
  riposte à coup sûr), TIRER.
- **Distance** : emplacement dédié (lance-pierre de départ, arcs, arbalète, cloueuse, canon à confettis)
  avec munitions (cailloux, flèches), baguettes qui coûtent de la mana, objets à lancer
  (couteau, brique, bocal, bombe, sauce piquante) depuis le sac.
- Les tireurs ennemis rechargent après chaque tir et ne reculent jamais deux tours de suite.
- **Sac** : 12 places, +2 tous les 3 niveaux, banane de touriste (+3), sac de randonnée (+6), contrat
  « Poches cousues main » (+2 par niveau).

## Combat plus profond

- **Points faibles / résistances** : chaque monstre craint ou encaisse certains types de dégâts (tranchant,
  contondant, feu, froid, foudre, poison…) : x1,5 « FAIBLE ! » ou x0,5 « RESISTE ». Les découvertes sont
  notées dans le bestiaire.
- **Monstres endormis** (« z ») : 30 % dorment ; les frapper avant qu'ils se réveillent est une
  **embuscade** (critique assuré). Le bruit les réveille.
- **Combo** : frapper tour après tour fait monter un compteur qui ajoute des dégâts ; un gros coup encaissé
  le casse.
- **Champions** (dès l'étage 2) : plus gros, auréolés, avec un trait (épineux, vampire, explosif,
  fantomatique…). XP double et butin à la clé.
- **Chargeurs** : ils annoncent leur ligne de charge (cases rouges, « >> »), à esquiver ou à parer.
- **Objets cassables** : caisses et poubelles (bric-à-brac, or, objets) et **barils explosifs** qui
  explosent en chaîne. On peut tirer ou lancer dessus.

## Gestes d'armes

Chaque arme de contact a un geste propre (affiché dans sa fiche, onglet SAC) :

| Style | Armes (exemples) | Geste |
|---|---|---|
| Épée | épée de cosplay, baguette rassise | FENTE : avancer vers un ennemi à 2 cases = un pas + un coup |
| Lance | lance de parade, parapluie-hallebarde | ALLONGE : frappe à 2 cases, embroche celui de derrière |
| Balayage | serpillière, guitare | touche aussi les deux côtés de la cible |
| Dagues | couteau à beurre, agrafeuse, taser | deux coups à 55 % |
| Marteau | poêle, clavier, trophée | coup lourd : recul, ou écrasement contre le décor |
| Fouet | micro, poulet en caoutchouc | LASSO : tire un ennemi à 2 cases contre vous |
| Hache | machette, hache de bûcheron | achever un ennemi = coup gratuit sur un voisin |
| Bâton | bâton de stagiaire, sceptre | chaque coup rend 1 mana |

## Attaques de zone annoncées

Certains monstres (tampon géant, imprimante, cyclope, clown, parfumeuse…) et tous les boss marquent des cases
au sol (« ## » au-dessus d'eux) : au tour suivant, tout ce qui s'y trouve est frappé, monstres compris (tir
ami). Il faut bouger : croix, ligne, bloc 2x2, anneau ou damier, chaque forme a sa case de fuite. Les boss
enchaînent plusieurs motifs, plus vite quand ils sont blessés. Assommer le monstre annule son attaque.

## Défis du public

En combat, le public lance parfois un défi (bandeau doré, avec le temps restant) : éliminer un monstre sans
être touché, l'achever d'un coup lourd ou d'un sort, enchaîner les éliminations, faire un combo, toucher un
point faible, parer, envoyer un monstre dans le décor, esquiver une zone… Réussi : or et hype, et une loot box
tous les trois défis ; raté : le public soupire.

## Mana et sorts

Barre de mana sous l'endurance (6 de base, plus avec la Magie, l'équipement et certaines évolutions), qui
remonte avec le temps et plus vite en attendant. Neuf sorts, appris à l'atelier (branche Magie) ou par une
évolution : clignement, soin, bouclier, boule de feu, givre, éclair, malédiction, météore, foudre divine.

## Évolution au niveau 3

Au niveau 3, MAESTRO propose de changer de forme : deux évolutions « méritées » selon ce que vous avez fait
pendant la run (coups lourds, parades, sorts, artisanat, quêtes, vols de vie, cadeaux de sponsors…) et un
« choix du public » au hasard. Seize formes absurdes, chacune avec son sprite, ses stats et ses pouvoirs :
homme-Thor, ange de garde, mini-tiefling, alchimiste, forgeron, mage de bureau, slime, homme-rat,
star, cyborg de bricolage, fantôme en CDD, chevalier du caddie, elfe, sandwich, vampire, etc.

## Bestiaire

Une fiche drôle par monstre, rangée par zone puis « Têtes d'affiche » (boss). Les monstres jamais vus
restent des silhouettes « ??? » ; les stats s'affichent après 3 éliminations (1 pour un boss), les points
faibles une fois découverts. La progression est gardée d'une run à l'autre (menu : BESTIAIRE).

## Artisanat

- **Démonter** : dans le SAC, touchez un objet en trop puis DÉMONTER (gratuit, ne coûte pas de tour) pour
  le réduire en **composants** : ferraille, bois, tissu, os, gelée, poudre, cristal, circuit imprimé.
  Plus l'objet est rare, plus il rapporte. Les monstres en lâchent aussi parfois, les boss du cristal.
- Les composants vont dans la **bourse** et ne prennent pas de place dans le sac.
- **Bric-à-brac** : trombones, ficelle, piles, capsules… traînent par terre et sortent des caisses et des
  loot boxes ; ce sont aussi des composants.
- **Onglet ATELIER**, environ 48 recettes en quatre branches (1 tour par fabrication), chacune liée à
  une compétence qui progresse en fabriquant et débloque des recettes de plus haut niveau :
  - **Bricolage** : munitions, objets à lancer, gadgets ;
  - **Forge** : armes, protections, améliorations (jusqu'à +5, coût croissant) ;
  - **Alchimie** : potions, enduits de feu ou de venin, bombes ;
  - **Magie** : grimoires (sorts appris pour la run), baguettes, babioles enchantées.

## Compétences qui progressent

Huit branches gagnent de l'expérience à l'usage, le temps d'une run (niveau 10 maximum), visibles dans le
SAC, onglet STATS. Chaque montée est annoncée à l'écran et commentée par MAESTRO.

| Branche | Progresse en… | Bonus | Paliers |
|---|---|---|---|
| Bagarre | frappant au contact (x2 à mains nues) | dégâts +1 / 3 niv. | 3 : poings +2 · 5 : coup lourd à 1 · 8 : étourdit 1 fois sur 2 |
| Tir | tirant, lançant | dégâts +1 / 3 niv. | 3 : portée +1 · 6 : 1 munition sur 3 récupérée |
| Magie | lançant des sorts | dégâts +1 / 3 niv., mana max | 4 : baguette à 1 mana · 7 : portée +1 |
| Garde | parant, repoussant | DEF +1 / 4 niv. | 3 : parade à 1 · 6 : riposte renforcée |
| Bricolage | démontant, fabriquant des gadgets | +8 % de composant bonus / niv. | 7 : recettes moins chères |
| Forge | forgeant, améliorant | | 4 : améliorations -25 % |
| Alchimie | distillant | | potions parfois en double |
| Charisme | utilisant son pouvoir | recharge -4 % / niv. | 5 : +audience à chaque pouvoir |

## Quêtes des PNJ

Un personnage non joueur attend sur le premier étage, puis sur environ un étage sur deux (« ! » doré
au-dessus de lui). Marchez dessus pour lui parler : il propose une quête valable pour l'étage, à accepter ou
refuser. Le suivi s'affiche sous la barre d'audience ; une fois l'objectif atteint, revenez le voir pour la
récompense (or + bonus). En descendant, la quête en cours est perdue.

| PNJ | Quête | Récompense |
|---|---|---|
| Raymond, agent d'entretien | éliminer N monstres d'un type | sac +2 places |
| Gérard, stagiaire de la régie | abattre le monstre vedette étoilé | loot box en argent |
| Mamie Josette, ex-candidate | retrouver un objet perdu sur l'étage | soin complet, PV max +4 |
| Kévin, influenceur égaré | parades, coups lourds ou éliminations à distance | objet rare, audience |
| Odile, bricoleuse clandestine | donner des composants d'artisanat | amélioration gratuite de l'arme |

## Compétences et monstres tactiques

- **Bouton POUVOIR** : chaque rôle a une compétence avec temps de recharge (appui long = description).
  Coup de poing désespéré (lambda), Ronde de nuit (concierge), Live sauvage (influenceuse),
  Échauffement (prof de gym), Pot-de-vin (comptable), Plat du jour (chef), Roulade (cascadeur).
- **51 monstres** avec des comportements distincts (et des **chargeurs**) : **tireurs** à distance qui gardent leurs
  distances, **fuyards** (forain, acheteur compulsif) qui détalent blessés, **kamikazes** qui
  gonflent un tour (« !! ») avant d'exploser sur tout ce qui les entoure, **soigneurs** qui
  remettent leurs alliés sur pied depuis l'arrière.

## Variété

- **Décors** : chaque zone a ses sols, ses murs et son mobilier (meubles, pièces maîtresses, détails au
  sol, canaux d'eau dans les égouts), dans des salles de formes variées (grottes, piliers, croix…).
- **Butin varié** : le tirage évite de ressortir les objets déjà vus, et certains objets ont des
  suffixes (« … de la Mamie », « … Premium »…).
- **Lieux interactifs** (marqués d'un « ? ») : fontaine douteuse, autel de sponsor, distributeur
  automatique, bouche de la vérité. Les frapper ouvre un choix aux conséquences aléatoires.
- **Pièges cachés** : pics, canon à confettis, projecteur brûlant, trappe (chute à l'étage suivant,
  sans interview). On les repère parfois en passant à côté ; le déplacement auto évite ceux repérés.
- **Modificateurs d'étage** (environ 1 étage sur 3) : panne de courant, happy hour, pluie de pièces,
  double XP, monstre vedette doré (loot box Or), épisode écourté.
- **MAESTRO bavard** : commentaires spontanés, fausses coupures pub des sponsors, blagues après les
  éliminations, 24 questions d'interview.

## Animations

Particules cosmétiques (`lib/ui/render/fx.dart`, hasard séparé du moteur) : traits de coups, étincelles,
gouttes, débris à la mort, pièces, soins, confettis (loot box, succès, sponsors), gerbe de niveau,
explosions, poussière. Petit saut au déplacement, chiffres de dégâts qui « popent », respiration des
personnages, bulles de poison et fumée de brûlure, kamikazes qui clignotent (animation de repos à
~2 images/s pour épargner la batterie). Menu : monstres qui sautillent, point « EN DIRECT » qui clignote.

## Sons et musique

Bruitages et deux boucles chiptune (donjon, plateau) synthétisés pour le jeu par
`python tool/make_sounds.py` (aucune dépendance, écrit dans `assets/audio/`). Musique et effets se
coupent séparément dans les réglages ; tout se met en pause quand l'appli passe en arrière-plan.

## Sauvegarde

La partie en cours est sauvegardée dès que l'appli passe en arrière-plan, ou avec « Pause » (bouton
retour). Le menu propose alors « Reprendre ». La sauvegarde stocke la graine et la liste des actions,
et les rejoue à l'identique. Si le moteur change (`Game.saveVersion`), les anciennes sauvegardes sont
refusées proprement.

## Méta-progression (sauvegardée sur l'appareil)

- **Droits d'auteur** gagnés à chaque fin de run (étages, audience record, monstres, succès, bonus
  pour les succès obtenus pour la première fois, +50 % au défi du jour). Abandonner compte aussi.
- **Loge des stars** : signer de nouveaux **rôles** (7 : Candidat lambda, Concierge, Influenceuse,
  Prof de gym, Comptable, Chef de cantine, Cascadeur), acheter des **contrats** permanents
  (PV, potions, hype, or, temps d'antenne, loot box de bienvenue), revoir les **rediffusions**
  (15 dernières runs, records).
- **Défi du jour** : même donjon pour tout le monde ce jour-là, rôle de base et aucun contrat.
- **Tableau d'honneur** : les succès restent acquis d'une run à l'autre.

## Réglages

Roue crantée du menu : vibrations, croix directionnelle à l'écran, effacement de la progression.

## Développement

Le SDK Flutter de `C:\Program Files\flutter` n'est pas accessible en écriture : utiliser la copie
`C:\Users\Nicolas\flutter`.

```powershell
$env:PATH = "C:\Users\Nicolas\flutter\bin;$env:PATH"
flutter test
flutter run -d emulator-5554
```

Avast intercepte le HTTPS : Gradle échoue alors avec `PKIX path building failed`. Un magasin de
certificats Java contenant le certificat Avast a été créé dans `~\.gradle\truststore-avast.jks`
(copie du `cacerts` d'Android Studio + `C:\ProgramData\Avast Software\Avast\wscert.pem`). Avant un build :

```powershell
$env:JAVA_TOOL_OPTIONS = "-Djavax.net.ssl.trustStore=$env:USERPROFILE\.gradle\truststore-avast.jks -Djavax.net.ssl.trustStorePassword=changeit"
```

Équilibrage : `dart run tool/balance.dart 300 [role]` fait jouer 300 runs à un bot et affiche la
répartition des étages atteints, les causes de mort et le temps passé en hype VIRAL.
Icônes : `powershell -File tool\make_icons.ps1` régénère les icônes Android depuis le sprite de MAESTRO.

APK à installer sur un téléphone : `flutter build apk --release --split-per-abi`, puis
`build\app\outputs\flutter-apk\app-arm64-v8a-release.apk` (signé avec la clé de debug : suffisant
pour l'installer soi-même, pas pour le Play Store).

## Structure

- `lib/core/` : moteur pur Dart, déterministe par graine (génération, FOV, chemins, combat, tours).
- `lib/content/` : données (monstres, répliques de MAESTRO, index des sprites).
- `lib/ui/` : contrôleur d'animation, rendu pixel art (`render/`), écrans.
- `test/` : tests du moteur, du contenu et des écrans (`flutter test`).

## Crédits

- Sprites : [Tiny Dungeon](https://kenney.nl/assets/tiny-dungeon) par Kenney (CC0), plus 140 sprites
  dessinés pour le jeu (`lib/content/pixel_art.dart`, assemblés au chargement).
- Police : Press Start 2P par CodeMan38 (SIL OFL).
- Sons et musiques : synthétisés pour ce projet (`tool/make_sounds.py`).
