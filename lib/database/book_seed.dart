import '../models/book.dart';

class BookSeed {
  static Book _book(
    String title,
    String author,
    String category,
    String description,
    int year,
    int pages,
    int color,
    double height,
    int stock,
  ) {
    return Book(
      title: title,
      author: author,
      category: category,
      description: description,
      publicationYear: year,
      pages: pages,
      color: color,
      height: height,
      stock: stock,
    );
  }

  static final List<Book> books = [

    // FINANCES ET RICHESSE

    _book(
      'Rich Dad Poor Dad',
      'Robert Kiyosaki',
      'Finances et richesse',
      'Découvrez les principes de l’intelligence financière, des actifs et de l’indépendance financière.',
      1997, 336, 0xFF593C8F, 225, 8,
    ),

    _book(
      'The Psychology of Money',
      'Morgan Housel',
      'Finances et richesse',
      'Une exploration des comportements humains face à l’argent, à l’épargne et à l’investissement.',
      2020, 256, 0xFF245A43, 210, 6,
    ),

    _book(
      'Think and Grow Rich',
      'Napoleon Hill',
      'Finances et richesse',
      'Les principes de la réussite personnelle, de la détermination et de la réalisation des objectifs.',
      1937, 320, 0xFF8B2020, 220, 5,
    ),

    _book(
      'The Richest Man in Babylon',
      'George S. Clason',
      'Finances et richesse',
      'Des paraboles sur l’épargne, la gestion de l’argent et la construction du patrimoine.',
      1926, 144, 0xFF967025, 190, 7,
    ),

    _book(
      'The Millionaire Fastlane',
      'M. J. DeMarco',
      'Finances et richesse',
      'Une approche entrepreneuriale de la création de richesse et de la liberté financière.',
      2011, 336, 0xFF202A35, 230, 5,
    ),

    _book(
      'The Intelligent Investor',
      'Benjamin Graham',
      'Finances et richesse',
      'Une introduction aux principes de l’investissement axé sur la valeur et la maîtrise des risques.',
      1949, 640, 0xFF174C75, 235, 4,
    ),

    _book(
      'The Millionaire Next Door',
      'Thomas J. Stanley et William D. Danko',
      'Finances et richesse',
      'Une étude des habitudes financières des personnes ayant accumulé un patrimoine important.',
      1996, 272, 0xFF713D28, 215, 6,
    ),

    _book(
      'I Will Teach You to Be Rich',
      'Ramit Sethi',
      'Finances et richesse',
      'Des méthodes pratiques pour organiser ses finances personnelles et automatiser son épargne.',
      2009, 352, 0xFF376A55, 225, 7,
    ),

    _book(
      'Cashflow Quadrant',
      'Robert Kiyosaki',
      'Finances et richesse',
      'Une présentation des différentes manières de générer des revenus.',
      1998, 360, 0xFF563A79, 220, 5,
    ),

    _book(
      'Money: Master the Game',
      'Tony Robbins',
      'Finances et richesse',
      'Une exploration des stratégies de gestion financière et de préparation de l’avenir.',
      2014, 688, 0xFF782E36, 235, 4,
    ),

    _book(
      'The Simple Path to Wealth',
      'J. L. Collins',
      'Finances et richesse',
      'Une approche simplifiée de l’épargne et de l’investissement à long terme.',
      2016, 286, 0xFF286078, 210, 6,
    ),

    _book(
      'The Automatic Millionaire',
      'David Bach',
      'Finances et richesse',
      'Des habitudes financières fondées sur l’automatisation de l’épargne.',
      2004, 240, 0xFF9B722E, 205, 5,
    ),

    // BUSINESS ET ENTREPRENEURIAT

    _book(
      'Zero to One',
      'Peter Thiel et Blake Masters',
      'Business et entrepreneuriat',
      'Comment créer des entreprises innovantes et développer de nouvelles idées.',
      2014, 224, 0xFF246A87, 205, 6,
    ),

    _book(
      'The Lean Startup',
      'Eric Ries',
      'Business et entrepreneuriat',
      'Une méthode de développement entrepreneurial basée sur l’expérimentation.',
      2011, 336, 0xFF87642B, 225, 5,
    ),

    _book(
      'The 4-Hour Workweek',
      'Timothy Ferriss',
      'Business et entrepreneuriat',
      'Une réflexion sur la productivité, l’automatisation et la liberté professionnelle.',
      2007, 416, 0xFF8B3B24, 230, 7,
    ),

    _book(
      '\$100M Offers',
      'Alex Hormozi',
      'Business et entrepreneuriat',
      'Des techniques pour construire des offres commerciales attractives.',
      2021, 164, 0xFF234B39, 195, 8,
    ),

    _book(
      '\$100M Leads',
      'Alex Hormozi',
      'Business et entrepreneuriat',
      'Des méthodes pour attirer de nouveaux clients et développer une activité.',
      2023, 278, 0xFF782A35, 215, 8,
    ),

    _book(
      'Start with Why',
      'Simon Sinek',
      'Business et entrepreneuriat',
      'Comprendre le rôle de la vision et du sens dans le leadership.',
      2009, 256, 0xFF976C25, 210, 5,
    ),

    _book(
      'The Personal MBA',
      'Josh Kaufman',
      'Business et entrepreneuriat',
      'Une introduction aux concepts essentiels de la gestion des entreprises.',
      2010, 464, 0xFF243B55, 235, 4,
    ),

    _book(
      'Shoe Dog',
      'Phil Knight',
      'Business et entrepreneuriat',
      'Le récit de la création de Nike et des difficultés rencontrées par son fondateur.',
      2016, 400, 0xFF30343B, 225, 6,
    ),

    // AMOUR ET ROMANCE

    _book(
      'The Notebook',
      'Nicholas Sparks',
      'Amour et romance',
      'Une histoire d’amour qui traverse les années et les épreuves de la vie.',
      1996, 224, 0xFF9B4C65, 200, 8,
    ),

    _book(
      'It Ends with Us',
      'Colleen Hoover',
      'Amour et romance',
      'Une histoire sur l’amour, les relations difficiles et le courage de prendre ses propres décisions.',
      2016, 384, 0xFFB46A85, 225, 9,
    ),

    _book(
      'It Starts with Us',
      'Colleen Hoover',
      'Amour et romance',
      'Une nouvelle étape dans la vie de Lily, entre reconstruction et espoir.',
      2022, 336, 0xFF627EA4, 220, 7,
    ),

    _book(
      'Me Before You',
      'Jojo Moyes',
      'Amour et romance',
      'La rencontre de deux personnes dont les vies prennent une direction inattendue.',
      2012, 400, 0xFFA23B4A, 230, 6,
    ),

    _book(
      'Pride and Prejudice',
      'Jane Austen',
      'Amour et romance',
      'Un roman classique sur l’amour, les préjugés et les conventions sociales.',
      1813, 432, 0xFF76578D, 230, 5,
    ),

    _book(
      'A Walk to Remember',
      'Nicholas Sparks',
      'Amour et romance',
      'Une rencontre amoureuse qui transforme profondément la vie de deux jeunes personnes.',
      1999, 240, 0xFFAE7854, 200, 6,
    ),

    _book(
      'The Fault in Our Stars',
      'John Green',
      'Amour et romance',
      'Une histoire touchante sur l’amour, la maladie et la fragilité de la vie.',
      2012, 313, 0xFF357B9C, 215, 8,
    ),

    _book(
      'The Love Hypothesis',
      'Ali Hazelwood',
      'Amour et romance',
      'Une relation fictive dans le milieu universitaire qui évolue de manière inattendue.',
      2021, 384, 0xFFA76B92, 225, 7,
    ),

    _book(
      'The Spanish Love Deception',
      'Elena Armas',
      'Amour et romance',
      'Une comédie romantique autour d’une fausse relation et d’un mariage en Espagne.',
      2021, 480, 0xFFB06A50, 235, 5,
    ),

    _book(
      'November 9',
      'Colleen Hoover',
      'Amour et romance',
      'Deux personnes se retrouvent chaque année à la même date, entre amour et secrets.',
      2015, 320, 0xFF87415C, 215, 6,
    ),

    _book(
      'The Last Song',
      'Nicholas Sparks',
      'Amour et romance',
      'Une histoire de famille, de pardon et de premier amour.',
      2009, 400, 0xFF486D85, 225, 5,
    ),

    _book(
      'The Seven Husbands of Evelyn Hugo',
      'Taylor Jenkins Reid',
      'Amour et romance',
      'Une ancienne star hollywoodienne révèle les secrets de sa carrière et de sa vie amoureuse.',
      2017, 400, 0xFF28654C, 230, 8,
    ),

    // DÉVELOPPEMENT PERSONNEL

    _book(
      'Atomic Habits',
      'James Clear',
      'Développement personnel',
      'Comment construire de bonnes habitudes grâce à de petites améliorations quotidiennes.',
      2018, 320, 0xFF9A773E, 220, 10,
    ),

    _book(
      'Deep Work',
      'Cal Newport',
      'Développement personnel',
      'Développer sa concentration et travailler efficacement dans un monde rempli de distractions.',
      2016, 304, 0xFF254C78, 215, 6,
    ),

    _book(
      'The 48 Laws of Power',
      'Robert Greene',
      'Développement personnel',
      'Une analyse historique des stratégies de pouvoir et des relations humaines.',
      1998, 480, 0xFF8E2626, 235, 7,
    ),

    _book(
      'Can’t Hurt Me',
      'David Goggins',
      'Développement personnel',
      'Un récit autobiographique sur la discipline, la résilience et le dépassement de soi.',
      2018, 364, 0xFF343B43, 225, 8,
    ),

    _book(
      'The Power of Now',
      'Eckhart Tolle',
      'Développement personnel',
      'Une réflexion sur la conscience et l’importance de vivre dans le moment présent.',
      1997, 236, 0xFF396F8A, 200, 5,
    ),

    _book(
      'The 7 Habits of Highly Effective People',
      'Stephen R. Covey',
      'Développement personnel',
      'Sept habitudes pour développer son efficacité personnelle et professionnelle.',
      1989, 432, 0xFF713D28, 230, 6,
    ),

    _book(
      'Mindset',
      'Carol S. Dweck',
      'Développement personnel',
      'Comprendre comment notre état d’esprit influence notre apprentissage et notre progression.',
      2006, 320, 0xFF426E4C, 215, 7,
    ),

    _book(
      'The Mountain Is You',
      'Brianna Wiest',
      'Développement personnel',
      'Une réflexion sur les comportements d’autosabotage et la transformation personnelle.',
      2020, 248, 0xFF8A6680, 205, 8,
    ),

    // LITTÉRATURE ET FICTION

    _book(
      'Le Petit Prince',
      'Antoine de Saint-Exupéry',
      'Littérature et fiction',
      'Un voyage poétique sur l’amitié, l’amour et le sens de la vie.',
      1943, 96, 0xFF174C75, 190, 8,
    ),

    _book(
      'L’Étranger',
      'Albert Camus',
      'Littérature et fiction',
      'Un roman philosophique explorant l’absurde et les conventions sociales.',
      1942, 184, 0xFF7B2431, 215, 6,
    ),

    _book(
      '1984',
      'George Orwell',
      'Littérature et fiction',
      'Un roman dystopique sur la surveillance, le pouvoir et la liberté individuelle.',
      1949, 328, 0xFF244D3C, 205, 7,
    ),

    _book(
      'Les Misérables',
      'Victor Hugo',
      'Littérature et fiction',
      'Une grande fresque sociale sur la justice, la pauvreté et la rédemption.',
      1862, 1488, 0xFF63462D, 235, 4,
    ),

    _book(
      'Le Comte de Monte-Cristo',
      'Alexandre Dumas',
      'Littérature et fiction',
      'Une aventure mêlant injustice, évasion, vengeance et rédemption.',
      1844, 1276, 0xFF42316D, 230, 5,
    ),

    _book(
      'L’Alchimiste',
      'Paulo Coelho',
      'Littérature et fiction',
      'Le voyage initiatique d’un jeune berger à la recherche de son destin.',
      1988, 208, 0xFF966B24, 195, 8,
    ),

    _book(
      'Harry Potter à l’école des sorciers',
      'J. K. Rowling',
      'Littérature et fiction',
      'Un jeune garçon découvre un univers magique et une école de sorcellerie.',
      1997, 320, 0xFF243B55, 225, 9,
    ),

    _book(
      'La Peste',
      'Albert Camus',
      'Littérature et fiction',
      'Une réflexion sur la solidarité humaine face à une épidémie dans la ville d’Oran.',
      1947, 352, 0xFF713D28, 210, 6,
    ),
  ];
}