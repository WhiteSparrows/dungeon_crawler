/// Fiches du bestiaire, rédigées par MAESTRO (qui n'a jamais rencontré un seul de ces monstres).
const bestiaryLore = <String, String>{
  // ---------------------------------------------------------------- Égouts
  'rat': "Syndiqué à la CGT des Égouts depuis trois générations. Il fait grève le mardi, mord le reste de la semaine. "
      "Régime : fromage, câbles électriques, orteils de candidats.",
  'bat': "Six expressos par nuit, zéro heure de sommeil depuis 2011. Elle vole en zigzag parce qu'elle ne sait plus "
      "dans quel sens est le haut.",
  'slime': "Servie tous les mardis à la cantine depuis 1987, elle a fini par développer une conscience. Et une rancune. "
      "Goût : fraise industrielle et désespoir.",
  'spider': "Huit pattes, quatre comptes, deux millions d'abonnés. Son contenu : des tutoriels pour empoisonner ses "
      "ex. Code promo ARAIGNEE10 en description.",
  'croc': "Jeté dans les toilettes bébé, il a grandi dans les canalisations en écoutant les conversations des "
      "salles de bains. Il en sait trop. Beaucoup trop.",
  'bandit': "Pillard en tongs, ancien vacancier qui a raté son bus en 2003. Il vole tout ce qui brille, sauf la "
      "crème solaire. Il aurait dû.",
  'spitter': "Crache à trois cases avec une précision olympique. Il a été disqualifié des Jeux pour « usage de "
      "salive améliorée ». Il fait appel.",
  'gasbag': "A mangé un burrito périmé trouvé dans le collecteur nord. Depuis, il gonfle. Ne restez pas à côté quand "
      "il atteint la taille d'un ballon de plage.",
  'cockroach': "Survivra à l'apocalypse, à la démolition de l'étage et probablement à vous. Il est d'astreinte ce "
      "week-end et il n'en est PAS content.",
  'plunger': "A débouché 40 000 toilettes avant de développer des sentiments. Il charge droit devant parce qu'il n'a "
      "jamais appris à tourner. Évitez-le d'un pas de côté.",
  'fatberg': "Douze tonnes de graisse, de lingettes « biodégradables » et de cotons-tiges. Lente, gluante, "
      "immortelle à coups de poing. Brûle merveilleusement bien.",
  'mimic': "Un coffre au trésor qui a fait un stage de développement personnel. Maintenant il a des dents et une "
      "faim insatiable de candidats cupides. Comme vous.",
  // ---------------------------------------------------------------- Parc d'attractions
  'clown': "Il a fait rire des enfants pendant vingt ans. Plus personne ne rit depuis la fermeture du parc. Il "
      "a gardé le nez rouge. Et la tronçonneuse, dans sa poche.",
  'mascot': "À l'intérieur du costume de nounours, il fait 52 °C. L'employé qui le portait n'en est jamais sorti. "
      "Le costume, lui, continue de faire des câlins. Fort.",
  'carny': "« Trois balles pour gagner une peluche ! » Aucune peluche n'a jamais été gagnée. Il fuit dès que les "
      "choses tournent mal, avec la caisse.",
  'firebat': "Une chauve-souris tombée dans le stock de feux d'artifice du 14 Juillet. Elle s'enflamme à chaque "
      "émotion. Elle est très émotive.",
  'ghost': "Le fantôme d'un stagiaire mort d'épuisement au stand de barbe à papa. Les coups le traversent, mais il "
      "redoute toujours les mails de son manager. Et la magie.",
  'juggler': "Jongle avec des couteaux depuis l'âge de six ans. Il en a perdu quatre doigts et toute notion de "
      "pitié. Il vous les lance avec le sourire.",
  'medic': "Secouriste diplômée du parc. Elle soigne les monstres, jamais les visiteurs. Question de « politique "
      "d'entreprise ». Abattez-la en premier.",
  'balloon': "Il a échappé à la main d'un enfant en 1994 et n'a jamais pardonné. Gonflé à l'hélium et à la "
      "rancune. Explose au contact. Une épingle suffit.",
  'teacup': "Tasse de manège possédée par un esprit qui adore tourner. Elle fonce en ligne droite en hurlant "
      "« WIIIIII ». Mettez un mur entre elle et vous.",
  'cottoncandy': "Sucre filé, colorants, et une mâchoire qui n'était pas prévue au cahier des charges. Elle colle, "
      "elle étourdit, elle carie. Le feu la caramélise.",
  // ---------------------------------------------------------------- Centre commercial
  'guard': "Vigile de galerie. Il fouille votre sac, puis vos poches, puis votre âme. Les coups de matraque "
      "ricochent sur son ventre. Il a peur de la magie (c'est pas dans le règlement).",
  'crab': "Agent de sécurité en CDI, carapace réglementaire. Il marche de côté pour surveiller deux rayons à la "
      "fois. Les lames glissent dessus, les marteaux, moins.",
  'shopper': "Il ne sait plus ce qu'il cherche, mais il le veut à -70 %. Il fuit quand il est blessé, en "
      "emportant trois télés.",
  'mannequin': "Mannequin de vitrine, lent mais inarrêtable. Personne ne l'a jamais vu bouger. Pourtant, il est "
      "toujours un peu plus près qu'avant.",
  'cyclops': "Videur de la boutique de luxe. Un seul œil, mais il vous a vu. Pas de baskets, pas de chance. Visez "
      "l'œil : c'est le seul.",
  'promoter': "« Une dégustation ? Une carte de fidélité ? UN COUPON ? » Il vous les lance au visage, avec la "
      "vélocité d'un commercial en fin de trimestre.",
  'drone': "Drone de surveillance du centre. Il filme, il identifie, il fonce et il explose. La politique "
      "anti-vol a été légèrement durcie.",
  'cart': "Caddie retourné à l'état sauvage après trente ans sur le parking. Il charge en ligne droite, une roue "
      "toujours bloquée. S'il rate, il s'encastre.",
  'santa': "Père Noël de galerie qui fait des heures sup' depuis 1998. Il reprend les cadeaux. Et l'or. Et la "
      "dignité. Son coup de hotte est préparé à l'avance.",
  'perfume': "« Vous voulez essayer ? » Ce n'était pas une question. Son vaporisateur empoisonne à trois cases. "
      "Elle esquive les coups de pied, pas les coups de poêle.",
  // ---------------------------------------------------------------- Plateau télé
  'cameraman': "Il filmait la saison 1. Il filme toujours, même mort. Surtout mort. Il cherche le bon angle pour "
      "votre agonie. Il n'aime pas le feu, ses câbles fondent.",
  'fan': "Elle vous adore. Elle veut un autographe. Elle veut une mèche de cheveux. Elle veut la tête entière, "
      "tant qu'à faire.",
  'stuntdouble': "Doublure cascade, 312 fractures au compteur. Les coups de marteau ne lui font plus rien, il en a "
      "vu d'autres.",
  'lightghost': "Esprit d'un technicien lumière électrocuté pendant la saison 3. Il vous éblouit, il vous brûle, "
      "et il refuse de remplir sa fiche d'accident.",
  'paparazzi': "Il vous mitraille de flashs à quatre cases. La photo est floue, mais le malaise est net. Un bon "
      "coup de poêle le remet à sa place.",
  'makeup': "Maquilleuse de plateau. Elle remet les monstres en beauté et en santé entre deux prises. Elle n'aime "
      "pas qu'on la brûle, ça abîme le fond de teint.",
  'boom': "Perchman de plateau. Il tient la perche depuis tellement longtemps qu'elle fait partie de son bras. Il "
      "prépare son coup de perche : écartez-vous.",
  'laugh': "Les rires enregistrés de 40 ans de sitcoms, fusionnés en une seule entité. Il rit de vous. Les armes "
      "normales le traversent ; la magie, non.",
  'dog': "Chien de plateau dressé pour rapporter les accessoires. Aujourd'hui, l'accessoire, c'est vous. Il charge "
      "en ligne droite et mord à l'arrivée.",
  // ---------------------------------------------------------------- Administration
  'clerk': "Fonctionnaire infernal. Lent, mais il ne lâche jamais un dossier. Votre dossier est incomplet. Il "
      "s'enflamme facilement, comme tout ce qui est en papier.",
  'stamp': "Démon tamponneur. Il tamponne « REFUSÉ » sur tout ce qui bouge. Il naît des flammes de l'Enfer, alors "
      "le feu, merci, très peu pour lui.",
  'printer': "Photocopieuse possédée. Bourrage papier permanent, toner brûlant. Elle crache des copies de vos "
      "pires souvenirs. L'électricité la dérègle.",
  'auditor': "Contrôleur fiscal. Il vous vole votre or « à titre de redressement ». Il prépare ses coups comme ses "
      "dossiers : longuement.",
  'archivist': "Archiviste lanceur de dossiers de 40 kilos. Chaque dossier étourdit. Chaque dossier est en "
      "papier. Vous voyez où je veux en venir.",
  'intern': "Stagiaire en burn-out. Non payé, non reconnu, non stable. Il explose au contact. On le comprend.",
  'shredder': "Broyeuse affamée. Elle a mangé 40 ans d'archives et trois directeurs. Elle prépare sa morsure, "
      "mais les lames ne l'entament pas.",
  'coffee': "Machine à café syndiquée. Elle soigne ses collègues monstres à grands coups d'expresso. Elle tombe "
      "en panne si on la secoue fort.",
  'form': "Le formulaire B-666, rempli au crayon par un démon. Il virevolte, il vous colle, il vous gêne. Il brûle "
      "très bien.",
  'manager': "Manager de proximité. Il fonce sur vous pour « faire un point rapide ». Un point de six heures. "
      "Évitez-le d'un pas de côté.",
  // ---------------------------------------------------------------- Boss
  'boss_ratking': "Le Roi Rat Syndical. Il a négocié la convention collective des Égouts avec les dents. Il "
      "appelle ses camarades en renfort. Il déteste le feu, comme tout le monde.",
  'boss_clown': "Bobo, clown pyromane. Son numéro de cracheur de feu a mal tourné en 1997. Depuis, il s'énerve "
      "quand il est blessé. Et il est très inflammable, mais pas lui.",
  'boss_guard': "Le Vigile Suprême. Il a gravi tous les échelons de la sécurité, du parking au rayon parfumerie. "
      "Il appelle ses collègues et frappe très, très fort.",
  'boss_host': "La Présentatrice rivale. Elle voulait votre place. Elle a eu la sienne, puis la vôtre, puis celle "
      "de MAESTRO. Elle appelle ses cameramen. Je la déteste.",
  'boss_director': "Le Directeur des Programmes. Personne ne l'a jamais vu sourire. Ses mails commencent par "
      "« Suite à notre échange ». Il appelle des fonctionnaires et s'énerve vite.",
};
