import 'items.dart';
import 'sprites.dart';

/// Succès débloquables pendant une run. Chacun rapporte quelque chose : une loot box, de l'or,
/// de la hype ou un objet précis (pour ne pas crouler sous les loot boxes).
class AchievementDef {
  const AchievementDef(this.id, this.name, this.desc, this.reward, this.flavor,
      {this.secret = false, this.gold = 0, this.item, this.hype = 0});
  final String id;
  final String name;

  /// Condition, en clair.
  final String desc;

  /// Loot box offerte (null : la récompense est ailleurs).
  final BoxTier? reward;

  /// Or offert.
  final int gold;

  /// Objet offert (identifiant).
  final String? item;

  /// Hype offerte.
  final double hype;

  /// Couleur du cadre (celle de la loot box, sinon or / violet).
  int get color => reward?.color ?? (item != null ? 0xFF5EC8FF : (gold > 0 ? 0xFFFFD84D : 0xFFE07BFF));

  /// Récompense en toutes lettres, pour la police pixel (sans accents).
  String get rewardLabel {
    final r = reward;
    if (r != null) return r.label.toUpperCase().replaceAll('É', 'E');
    if (item != null) return 'OBJET';
    if (gold > 0) return '+$gold OR';
    return 'HYPE';
  }

  int get rewardSprite {
    if (reward != null) return Sprites.chest;
    if (item != null) return itemById(item!).sprite;
    if (gold > 0) return Sprites.coin;
    return Sprites.maestro;
  }

  /// Le commentaire (déplacé) de MAESTRO, affiché une fois le succès obtenu.
  final String flavor;

  /// Succès secret : la condition reste cachée tant qu'il n'est pas obtenu.
  final bool secret;
}

const achievementDefs = <AchievementDef>[
  AchievementDef('first_blood', 'Premier sang', 'Éliminer un premier monstre.', BoxTier.bronze,
      "Félicitations ! Vous avez ôté une vie. Notre service comptabilité vous ouvre officiellement un "
          "dossier « Prédateur ». Le monstre, lui, avait un crédit immobilier sur vingt ans."),
  AchievementDef('rat_catcher', 'Dératiseur agréé', "Éliminer 5 rats d'égout.", BoxTier.bronze,
      "Cinq rats syndiqués de moins. Le syndicat a déposé un préavis de grève, une plainte, et un "
          "petit bouquet de fleurs sur votre oreiller. Dormez bien."),
  AchievementDef('food_critic', 'Critique gastronomique', 'Éliminer 3 gelées de cantine.', BoxTier.bronze,
      "Trois gelées de cantine terrassées. Le chef les avait servies le mardi depuis 1987. Vous venez "
          "de détruire un patrimoine culinaire. Et franchement, merci."),
  AchievementDef('thirsty', 'Sobriété ? Connais pas', 'Boire 4 potions dans la même run.', BoxTier.bronze,
      "Quatre flacons trouvés PAR TERRE, dans un DONJON, avalés sans hésiter. Votre foie a envoyé une "
          "lettre de démission. Nous l'avons transmise à vos ayants droit, par anticipation."),
  AchievementDef('poisoned', 'Ça avait un goût bizarre', 'Boire du poison sans le savoir.', BoxTier.bronze,
      "Le poison avait un arrière-goût de noisette, de regret et de mauvaise décision. Le public a "
          "voté : c'est le meilleur moment de la semaine. Vous pouvez le revoir en boucle sur notre chaîne.",
      secret: true),
  AchievementDef('pacifist', 'Pacifiste (temporaire)', 'Descendre un étage sans rien tuer.', BoxTier.bronze,
      "Un étage entier sans une goutte de sang. Les monstres ont trouvé ça vexant. Les sponsors ont "
          "trouvé ça suspect. Moi, j'ai trouvé ça long."),
  AchievementDef('taster', 'Goûteur officiel', 'Identifier 3 fioles mystère.', BoxTier.argent,
      "Trois fioles mystère identifiées par la méthode scientifique la plus ancienne : boire et voir. "
          "Marie Curie serait fière. Enfin, Marie Curie serait surtout inquiète."),
  AchievementDef('genius', 'Coup de génie', 'Placer 5 coups critiques.', BoxTier.argent,
      "Cinq coups critiques ! Nos analystes ont étudié votre technique : c'est de la chance. Pure, "
          "brute, honteuse. Le public adore la chance. Ça lui donne de l'espoir."),
  AchievementDef('miracle', 'Miraculé', 'Survivre avec 3 PV ou moins.', BoxTier.argent,
      "Trois points de vie. TROIS. Nous avions déjà imprimé l'avis de décès, réservé la fanfare et "
          "loué votre appartement. Vous nous devez une fanfare."),
  AchievementDef('express', 'Descente express', 'Descendre moins de 40 tours après être arrivé.', BoxTier.argent,
      "Arrivé, repéré l'escalier, parti. Vous avez traversé l'étage comme un livreur de pizza un "
          "vendredi soir. Les monstres n'ont même pas eu le temps de se maquiller."),
  AchievementDef('tax_exile', 'Évadé fiscal', 'Posséder 150 pièces.', BoxTier.argent,
      "Cent cinquante pièces dans les poches, dans un donjon où rien ne s'achète, sauf en coulisses, "
          "à des prix que je fixe moi-même. Je vous aime bien, vous. Vous êtes un client."),
  AchievementDef('butter', 'Tartinade', 'Éliminer 5 monstres au couteau à beurre.', BoxTier.argent,
      "Cinq victimes au couteau à beurre. Les fabricants de couverts ont appelé, ils veulent vous "
          "signer comme égérie. Le beurre, lui, refuse de commenter.",
      secret: true),
  AchievementDef('tourist', 'Touriste consciencieux', 'Explorer entièrement un étage.', BoxTier.argent,
      "Vous avez visité chaque recoin. CHAQUE recoin. Même celui où le stagiaire caméraman pleurait. "
          "Il vous dit merci pour la compagnie, et adieu."),
  AchievementDef('carnage', 'Carnage télévisuel', 'Éliminer 3 monstres en 6 tours.', BoxTier.or,
      "Trois éliminations en six tours ! La régie a dû rajouter des cadavres au générique de fin. Le "
          "comité d'éthique s'est réuni en urgence, puis s'est dissous faute de motivation."),
  AchievementDef('mimic', 'Ce coffre avait des dents', 'Éliminer une mimique.', BoxTier.or,
      "Vous avez tué un meuble. Un meuble qui voulait vous manger, certes. Mais un meuble. Ikea "
          "galactique a émis une alerte de sécurité concernant votre personne.",
      secret: true),
  AchievementDef('deep', 'Spéléologue amateur', "Atteindre l'étage 5.", BoxTier.or,
      "Étage 5 ! Vous êtes officiellement plus profond que 94 % des candidats et que 100 % des "
          "émissions culturelles. Les parieurs qui avaient misé sur vous sont riches. Ils ne vous remercieront pas."),
  AchievementDef('just_in_time', 'Juste à temps', 'Descendre à 10 tours ou moins de la démolition.',
      BoxTier.argent,
      "Vous avez quitté l'étage au moment où le bulldozer passait la première. Le conducteur est déçu. "
          "Il vous avait gardé une place sous les gravats."),
  AchievementDef('sponsored', 'Homme-sandwich', 'Recevoir un premier colis de sponsor.', BoxTier.argent,
      "Un sponsor vous a envoyé un colis. Vous êtes désormais un panneau publicitaire ambulant. "
          "Petit conseil : ne mourez pas en tenant la marque à l'envers, c'est dans le contrat."),
  AchievementDef('viral', 'Viral', 'Atteindre le niveau de hype VIRAL.', BoxTier.or,
      "VOUS ÊTES VIRAL ! Votre tête tourne sur six milliards d'écrans, dans quarante dimensions. "
          "Quelque part, une méduse cosmique a fait de vous son fond d'écran. Ne la décevez pas."),
  AchievementDef('talk_show', 'Bête de plateau', 'Faire applaudir le public 3 fois en interview.',
      BoxTier.argent,
      "Trois salves d'applaudissements sur MON plateau. Attention, candidat : il n'y a de place que pour "
          "une seule star ici. Et ce n'est pas celle qui saigne sur ma moquette."),
  AchievementDef('boss_slayer', 'Tueur de têtes d\'affiche', 'Vaincre un boss de zone.', BoxTier.or,
      "Vous avez éliminé une tête d'affiche. Son agent a appelé : il vous représente, désormais. "
          "Vingt pour cent de tout ce que vous tuerez. C'est le métier."),
  AchievementDef('sick', 'Malade imaginaire', 'Subir 3 altérations en même temps.', BoxTier.bronze,
      "Empoisonné, en feu, étourdi et gêné, ou presque. Vous êtes un catalogue de pharmacie ambulant. "
          "Notre médecin de plateau refuse de vous approcher, il dit que c'est contagieux. C'est faux. Probablement.",
      secret: true),
  AchievementDef('season_win', 'Fin de saison', 'Vaincre le Directeur des Programmes.', BoxTier.legendaire,
      "Vous avez vaincu le Directeur. Félicitations : vous êtes renouvelé pour une saison 2. Ce n'était pas "
          "une récompense. C'était une menace. On se revoit à la rentrée.",
      secret: true),
  AchievementDef('showstopper', "Numéro d'acteur", 'Utiliser 10 fois votre compétence dans une run.',
      BoxTier.argent,
      "Dix fois le même numéro, et le public en redemande. Vous êtes officiellement un personnage récurrent. "
          "Les scénaristes vous détestent, ils vont devoir vous écrire des répliques."),
  AchievementDef('defused', 'Démineur amateur', "Échapper à l'explosion d'un kamikaze.", BoxTier.bronze,
      "Il a gonflé, il a explosé, et vous étiez déjà ailleurs. Le kamikaze est mort pour rien. "
          "Comme tous les kamikazes, me direz-vous. Mais lui, en plus, c'était un rat.",
      secret: true),
  AchievementDef('good_deed', 'Bonne action', "Accomplir la quête d'un PNJ.", BoxTier.bronze,
      "Vous avez aidé quelqu'un sans rien attendre en retour ! Enfin, en attendant une récompense. "
          "Mais c'est l'intention qui compte. Non, en fait, c'est la récompense."),
  AchievementDef('social_worker', 'Assistant social du donjon', 'Accomplir 5 quêtes dans une même run.', BoxTier.or,
      "Cinq PNJ aidés ! Le syndicat des PNJ vous nomme membre d'honneur. Les avantages : aucun. "
          "Les cotisations : élevées."),
  AchievementDef('specialist', 'Spécialiste autoproclamé', 'Monter une compétence au niveau 6.', BoxTier.argent,
      "Niveau 6 dans une compétence ! Vous êtes officiellement un expert. Notre service juridique précise que "
          "« expert » n'engage à rien et ne protège pas des monstres."),
  AchievementDef('jack_of_all', 'Couteau suisse', 'Toutes les compétences au niveau 2.', BoxTier.argent,
      "Un peu de tout, beaucoup de rien ! Le public adore les profils polyvalents. Les monstres aussi : "
          "il y a plus de saveurs."),
  AchievementDef('crafter', 'Bricoleur du dimanche', "Fabriquer 5 choses à l'atelier.", BoxTier.bronze,
      "Cinq créations faites main ! Notre émission de déco a appelé, elle veut vous voir. Vous n'irez pas, "
          "vous serez mort, mais c'est gentil de leur part."),
  AchievementDef('recycler', 'Recyclage militant', 'Démonter 10 objets.', BoxTier.bronze,
      "Dix objets réduits en pièces détachées. Les écologistes applaudissent. Les objets, eux, ne disent rien. "
          "Ils ne peuvent plus."),
  AchievementDef('corruption', 'Corruption passive', 'Soudoyer un monstre.', BoxTier.bronze,
      "Vous avez payé un monstre pour qu'il s'en aille. Il a accepté. Le donjon est donc un lieu de travail "
          "comme un autre. Les syndicats de monstres saluent une « négociation constructive ».",
      secret: true),
  // ------------------------------------------------------------ Combat
  AchievementDef('combo5', 'Enchaînement télévisuel', 'Atteindre un combo de 5.', null,
      "Cinq tours d'affilée à distribuer des coups ! Le réalisateur a dû changer de caméra trois fois.",
      gold: 40),
  AchievementDef('combo10', 'Chorégraphie de la douleur', 'Atteindre un combo de 10.', BoxTier.or,
      "Dix ! Le public pense que c'est répété. Ça ne l'est pas. C'est pire : c'est du talent."),
  AchievementDef('sneaky', 'Réveil difficile', 'Réussir une embuscade sur un monstre endormi.', null,
      "Il dormait paisiblement. Vous l'avez réveillé avec un critique. Le public est partagé entre rire et "
          "indignation. Surtout rire.",
      item: 'espresso'),
  AchievementDef('ninja', 'Ninja de supérette', 'Réussir 8 embuscades dans une run.', BoxTier.argent,
      "Huit monstres réveillés à coups de critique. Les syndicats de monstres exigent des réveils en douceur."),
  AchievementDef('champion', 'Tueur de champions', 'Vaincre un monstre champion.', null,
      "Un champion ! Avec une aura et tout. Il avait un agent, un coach et une ligne de vêtements. Plus maintenant.",
      gold: 50),
  AchievementDef('champion5', 'Chasseur de primes', 'Vaincre 5 champions dans une run.', BoxTier.or,
      "Cinq champions ! Le circuit professionnel des monstres vous a mis sur liste noire."),
  AchievementDef('boom', 'Artificier du dimanche', 'Faire exploser un baril.', null,
      "KABOUM ! Le service de sécurité rappelle que les barils rouges sont rouges pour une raison.",
      hype: 15),
  AchievementDef('demolition', 'Expert en démolition', 'Faire exploser 5 barils dans une run.', null,
      "Cinq barils. Le budget pyrotechnie de la saison est épuisé. Merci.",
      item: 'fire_oil'),
  AchievementDef('weakspot', 'Œil de lynx', 'Toucher 10 points faibles dans une run.', BoxTier.argent,
      "Dix points faibles trouvés ! Vous ne frappez plus fort, vous frappez juste. Enfin, fort ET juste."),
  AchievementDef('crate_breaker', 'Déménageur brutal', 'Casser 15 décors dans une run.', null,
      "Caisses, poubelles, barils : rien ne vous résiste. Le service des objets trouvés a démissionné.",
      gold: 35),
  AchievementDef('bullfighter', 'Torero', "Faire foncer un fonceur dans le décor.", null,
      "Olé ! Il a chargé, vous vous êtes écarté, le mur ne s'est pas écarté. Physique élémentaire.",
      hype: 20, secret: true),
  AchievementDef('angel_save', 'Sauvé par le gong céleste', 'Survivre à un coup fatal grâce à vos ailes.', null,
      "Le Ciel a une clause « une fois par étage ». Lisez bien vos contrats.",
      item: 'grand_elixir', secret: true),
  // ------------------------------------------------------------ Magie
  AchievementDef('first_spell', 'Abracadabrant', 'Lancer un premier sort.', null,
      "Des étincelles ! Une odeur de brûlé ! C'est de la magie, ou un court-circuit. Les deux, probablement.",
      item: 'mana_potion'),
  AchievementDef('archmage', 'Archimage en CDD', 'Lancer 20 sorts dans une run.', BoxTier.or,
      "Vingt sorts ! La guilde des mages vous propose un contrat. Ils paient en paillettes."),
  AchievementDef('spellbook', 'Grimoire bien rempli', 'Connaître 5 sorts en même temps.', null,
      "Cinq sorts en tête. Vous ne vous souvenez plus de votre code de carte bleue, mais ça, si.",
      item: 'mana_ring'),
  AchievementDef('magic_lvl', 'Apprenti sorcier', 'Monter la magie au niveau 4.', null,
      "Niveau 4 en magie. Vos sorts coûtent moins cher. Votre dignité, elle, n'a pas de prix (elle est à zéro).",
      gold: 30),
  // ------------------------------------------------------------ Artisanat
  AchievementDef('forge5', 'Chef-d\'œuvre', 'Améliorer un équipement jusqu\'à +5.', BoxTier.or,
      "+5 ! À ce stade, ce n'est plus un objet, c'est une relique. Avec du scotch."),
  AchievementDef('forge_lvl', 'Marteau d\'or', 'Monter la forge au niveau 4.', null,
      "Niveau 4 à la forge. Vos voisins de plateau portent des bouchons d'oreilles.",
      item: 'frying_pan'),
  AchievementDef('alchemy_lvl', 'Chimiste amateur', "Monter l'alchimie au niveau 4.", null,
      "Niveau 4 en alchimie. Vos potions soignent mieux. Et elles ne fument presque plus.",
      item: 'herbal_tea'),
  AchievementDef('tinker_lvl', 'MacGyver du pauvre', 'Monter le bricolage au niveau 4.', null,
      "Un trombone, un élastique, une chaussette : vous pouvez tout faire. Sauf un vrai métier.",
      item: 'squeaky_duck'),
  AchievementDef('junk_collector', 'Brocanteur', 'Récupérer 40 composants dans une run.', null,
      "Quarante pièces de bric-à-brac ! Votre bourse fait un bruit de vide-grenier à chaque pas.",
      gold: 40),
  AchievementDef('crafted20', 'Usine à lui tout seul', "Fabriquer 20 choses dans une run.", BoxTier.or,
      "Vingt créations ! L'atelier vous propose un CDI. Vous refusez : vous êtes dans un donjon."),
  // ------------------------------------------------------------ Butin
  AchievementDef('suffix', 'Objet de caractère', 'Équiper un objet à suffixe.', null,
      "« ...du lundi matin », « ...de la tata » : vos objets ont désormais une personnalité. Pas toujours bonne.",
      gold: 25),
  AchievementDef('legendary', 'Légende vivante', 'Équiper un objet légendaire.', null,
      "Un objet légendaire ! Le public retient son souffle. Les monstres aussi, mais eux c'est la peur.",
      hype: 25),
  AchievementDef('lotto', 'Le gros lot', 'Gagner le jackpot au ticket à gratter.', BoxTier.or,
      "JACKPOT ! Les chances étaient d'une sur vingt. Notre service juridique enquête.",
      secret: true),
  AchievementDef('birthday', 'Joyeux non-anniversaire', "Manger le gâteau d'anniversaire.", null,
      "Tout le monde a chanté. Faux. Très faux. Mais vous avez mangé tout le gâteau.",
      item: 'donut', secret: true),
  AchievementDef('rich300', 'Exilé fiscal de luxe', 'Posséder 300 pièces.', null,
      "Trois cents pièces ! Le fisc du donjon a ouvert un dossier à votre nom.",
      item: 'plastic_crown'),
  AchievementDef('teetotal', 'Sobre comme un chameau', "Atteindre l'étage 6 sans rien boire ni manger.", BoxTier.or,
      "Six étages sans boire ni manger. Votre médecin est horrifié. Votre public, impressionné."),
  // ------------------------------------------------------------ Exploration
  AchievementDef('naturalist', 'Naturaliste', 'Croiser 15 espèces de monstres dans une run.', null,
      "Quinze espèces ! Vous remplissez le bestiaire plus vite qu'un stagiaire du muséum.",
      item: 'oracle_duck'),
  AchievementDef('zoologist', 'Zoologiste de l\'extrême', 'Croiser 30 espèces de monstres dans une run.',
      BoxTier.legendaire, "Trente espèces ! Un documentaire animalier vous attend. Narration par MAESTRO, évidemment."),
  AchievementDef('level8', 'Vétéran du direct', 'Atteindre le niveau 8.', null,
      "Niveau 8 ! Vous êtes plus expérimenté que la moitié de l'équipe de production.",
      gold: 60),
  AchievementDef('floor10', 'Abysses télévisuelles', "Atteindre l'étage 10.", BoxTier.or,
      "Étage 10. Ici, même le Wi-Fi a peur. Le public ne vous voit plus qu'en basse définition."),
  // ------------------------------------------------------------ Évolutions
  AchievementDef('evolved', 'Mutation contractuelle', 'Évoluer pour la première fois.', null,
      "Vous avez changé de forme ! Notre service RH met à jour votre badge. Il n'y a pas la case « gelée ».",
      hype: 15),
  AchievementDef('evo_thor', 'Marteau de remplacement', 'Devenir Homme-Thor.', null,
      "Le vrai est en congé. Personne ne verra la différence. Sauf les éclairs, qui sont plus petits.", gold: 30),
  AchievementDef('evo_angel', 'Auréole en kit', "Devenir Ange de la régie.", null,
      "Vos ailes sont fixées avec quatre vis. Il en manquait une. Volez prudemment.", gold: 30),
  AchievementDef('evo_tiefling', 'Petit diable', 'Devenir Mini-tiefling.', null,
      "Petites cornes, grande ambition. L'Enfer vous envoie une carte de fidélité.", gold: 30),
  AchievementDef('evo_alchemist', 'Sang à 40 % potion', 'Devenir Alchimiste instable.', null,
      "Vous tintez quand vous marchez. C'est normal. C'est le contenu de votre estomac.", gold: 30),
  AchievementDef('evo_smith', 'Bras de fer', 'Devenir Forgeron du dimanche.', null,
      "Le dimanche, vous forgez. Le lundi aussi. Vous n'avez plus de jours de repos.", gold: 30),
  AchievementDef('evo_mage', 'Transition en fondu', 'Devenir Mage de PowerPoint.', null,
      "Vos sorts ont des transitions en étoile. C'est puissant. C'est surtout ringard.", gold: 30),
  AchievementDef('evo_slime', 'Tremblotant', 'Devenir Homme-gelée.', null,
      "Vous êtes translucide. On voit votre déjeuner. C'était un rat.", gold: 30),
  AchievementDef('evo_ratman', 'Carte du syndicat', 'Devenir Rat-garou syndiqué.', null,
      "Cotisation : un fromage par mois. Avantages : aucun rat ne vous mordra plus. En principe.", gold: 30),
  AchievementDef('evo_star', 'Égo surdimensionné', 'Devenir Star du direct.', null,
      "MAESTRO n'est pas jaloux. MAESTRO va très bien. MAESTRO a juste besoin d'une minute.", gold: 30),
  AchievementDef('evo_cyborg', 'Une vis en trop', 'Devenir Cyborg de bricolage.', null,
      "Vous bipez au portique de sécurité. Et quand vous éternuez. Surtout quand vous éternuez.", gold: 30),
  AchievementDef('evo_ghost', 'Transparent', 'Devenir Fantôme en CDD.', null,
      "Personne ne vous remarque. Comme avant, en fait. Mais maintenant c'est un super-pouvoir.", gold: 30),
  AchievementDef('evo_cartknight', 'Chevalier des soldes', 'Devenir Chevalier du caddie.', null,
      "Votre destrier a une roue voilée. Il tourne à gauche. Toujours. Vous aussi, désormais.", gold: 30),
  AchievementDef('evo_elf', 'Oreilles pointues', 'Devenir Elfe de banlieue.', null,
      "Les elfes de la forêt vous snobent. Ceux du parc vous ont offert un survêtement.", gold: 30),
  AchievementDef('evo_gnome', 'Céramique et fierté', 'Devenir Nain de jardin.', null,
      "Personne ne comprend pourquoi. Le public a voté. La démocratie a parlé. Elle a parlé bizarrement.",
      gold: 30, secret: true),
  AchievementDef('evo_sandwich', 'Panneau publicitaire', 'Devenir Homme-sandwich.', null,
      "Vous êtes un panneau. Littéralement. Les sponsors louent votre dos à la semaine.", gold: 30),
  AchievementDef('evo_vampire', 'Stage non rémunéré', 'Devenir Vampire stagiaire.', null,
      "Nourri, logé dans un cercueil, payé en expérience. Comme tous les stages.", gold: 30),
  // Gestes d'armes, attaques de zone, défis du public
  AchievementDef('skewer', 'Brochette party', 'Embrocher deux ennemis d\'un coup de lance.', null,
      "Deux pour le prix d'un. Le sponsor barbecue a pleuré de joie.", gold: 35),
  AchievementDef('sweep3', 'Coup de balai', 'Toucher trois ennemis d\'un seul balayage.', BoxTier.argent,
      "Le service de nettoyage vous propose un CDI. Vous refusez : vous avez une carrière."),
  AchievementDef('wall_smash', 'Démolisseur de cloisons', 'Écraser 5 ennemis contre le décor au marteau.', null,
      "Les murs du donjon portent désormais la forme exacte de plusieurs monstres.", gold: 40),
  AchievementDef('lasso', 'Cow-boy du couloir', 'Attraper 5 ennemis au lasso.', null,
      "Yiiihaaa. Le poulet en caoutchouc n'avait jamais servi à ça. Il ne s'en remettra pas.", gold: 40),
  AchievementDef('lunge', 'Escrimeur de supérette', 'Réussir 10 fentes à l\'épée.', null,
      "En garde ! Prêt ? Fente ! Le public a appris trois mots de vocabulaire.", gold: 40),
  AchievementDef('dodger', 'Danseuse étoile', 'Esquiver 10 attaques de zone annoncées.', BoxTier.argent,
      "Pas chassé, pas chassé, demi-tour. Les cases rouges vous ratent avec une régularité vexante."),
  AchievementDef('challenge1', 'Le public a parlé', 'Réussir un défi du public.', null,
      "Le public lance un défi, vous le relevez. C'est presque de la démocratie participative.", gold: 25),
  AchievementDef('challenge10', 'Chouchou du public', 'Réussir 10 défis du public.', BoxTier.or,
      "Les spectateurs inventent des défis juste pour vous voir les réussir. C'est beau. C'est malsain."),
  AchievementDef('friendly_fire', 'Dommages collatéraux', 'Laisser une attaque de zone tuer un monstre.', null,
      "Il visait vous. Il a eu son collègue. Le département RH ouvre une enquête.", gold: 30, secret: true),
];

AchievementDef achievementById(String id) => achievementDefs.firstWhere((a) => a.id == id);
