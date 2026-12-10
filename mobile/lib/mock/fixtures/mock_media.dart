// Photos des données simulées : les mêmes que les maquettes
// (previews/shared/img, crédits dans previews/shared/img/CREDITS.md),
// servies par Wikimedia Commons à 800 px de large.

const _files = <String, String>{
  'ndole': 'Ndolé_camerounais.JPG',
  'thieb': 'Ceebu_jen,_Senegalese_cuisine.JPG',
  'alloco': 'Aloko.jpg',
  'baobab':
      'Baobab_fruit,_mature,_split_detail_with_dry_pulp_-_'
      'Adansonia_digitata.jpg',
  'bissap': 'Sobolo.jpg',
  'moringa': 'Moringa_leaves_and_flowers.jpg',
  'yassa': 'Poulet_yassa_01.jpg',
  'fonio': 'Plat_de_fonio_décoré_avec_des_fromages_02.jpg',
  'gombo': 'Sauce_gombo_aux_crabes_avec_poisson.jpg',
  'poisson': 'Poisson_braisé,_accompagné_d’aloco.jpg',
  'sport':
      'Woman_performing_strength_training_exercises_in_a_fitness_center.jpg',
  'sport2': 'Woman_exercising_with_resistance_band_in_a_gym_setting.jpg',
};

/// Objet `Image` de l'API pour la photo [name] des maquettes (thieb, ndole…).
Map<String, Object?> mockPhoto(String name) => {
  'url': Uri.https(
    'commons.wikimedia.org',
    '/wiki/Special:FilePath/${_files[name]!}',
    {'width': '800'},
  ).toString(),
};
