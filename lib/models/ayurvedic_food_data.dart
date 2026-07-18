/// Ayurvedic Food Guidelines Data Model
/// Contains comprehensive food recommendations for each dosha type
class AyurvedicFoodData {
  static const Map<String, Map<String, Map<String, List<String>>>> foodData = {
    "vata": {
      "fruits": {
        "no": [
          "Dried Fruits",
          "Apples",
          "Cranberries", 
          "Pears",
          "Persimmon",
          "Pomegranate",
          "Watermelon"
        ],
        "yes": [
          "Sweet Fruits",
          "Apricots",
          "Avocado",
          "Bananas",
          "Berries",
          "Cherries",
          "Coconut",
          "Figs (fresh)",
          "Grapefruit",
          "Grapes",
          "Lemons",
          "Mango",
          "Melons (sweet)",
          "Oranges",
          "Papaya",
          "Peaches",
          "Pineapples",
          "Plums"
        ]
      },
      "vegetables": {
        "no": [
          "Raw Vegetables",
          "Broccoli",
          "Brussels Sprouts",
          "Cabbage",
          "Cauliflower",
          "Celery",
          "Eggplant",
          "Leafy Greens*",
          "Lettuce*",
          "Mushrooms",
          "Onions (raw)",
          "Parsley*",
          "Peas",
          "Peppers",
          "Potatoes (white)",
          "Spinach*",
          "Sprouts*",
          "Tomatoes",
          "(*These Vegetables are OK in moderation, with oil dressing)"
        ],
        "yes": [
          "Cooked Vegetables",
          "Asparagus",
          "Beets",
          "Carrots",
          "Cucumber",
          "Garlic",
          "Green Beans",
          "Okra (cooked)",
          "Onion (cooked)",
          "Potato (sweet)",
          "Radishes",
          "Zucchini"
        ]
      },
      "grains": {
        "no": ["Barley", "Buckwheat", "Corn", "Millet", "Oats (dry)", "Rye"],
        "yes": ["Oats (cooked)", "Rice", "Wheat"]
      },
      "non veg": {
        "no": ["Lamb", "Pork", "Rabbit", "Venison"],
        "yes": [
          "Beef",
          "Chicken or Turkey (white meat)",
          "Eggs (fried or scrambled)",
          "Seafood"
        ]
      },
      "legumes": {
        "no": ["No Legumes except Mung Beans, Tofu, Black & Red Lentils"],
        "yes": [
          "Mung Beans",
          "Tofu",
          "Black Lentils",
          "Red Lentils",
          "Seafood (Seafood is listed under legumes in image 0 column 1, might be a typo in source, but included here as written)"
        ]
      },
      "nuts & Seeds": {
        "no": [
          "All Nuts are OK in Small Quantities",
          "All Seeds are OK (in moderation)"
        ],
        "yes": ["All Nuts (Small Quantities)", "All Seeds (moderation)"]
      },
      "sweeteners": {
        "no": ["All Sweeteners are OK except White Sugar"],
        "yes": ["All Sweeteners (except White Sugar)"]
      },
      "condiments": {
        "no": [],
        "yes": ["All Spices are Good"]
      },
      "dairy": {
        "no": [],
        "yes": ["All Dairy Products are OK (in moderation)"]
      },
      "oils": {
        "no": [],
        "yes": ["All Oils are Good"]
      }
    },
    "pitta": {
      "fruits": {
        "no": [
          "Sour Fruits",
          "Apricots",
          "Berries",
          "Bananas",
          "Cherries",
          "Cranberries",
          "Grapefruit",
          "Grapes (green)",
          "Lemons",
          "Oranges (sour)",
          "Papaya",
          "Peaches",
          "Pineapples (sour)",
          "Plums (sour)"
        ],
        "yes": [
          "Sweet Fruits",
          "Apples",
          "Avocado",
          "Coconut",
          "Figs",
          "Grapes (dark)",
          "Mango",
          "Melons",
          "Oranges (sweet)",
          "Pears",
          "Pineapples (sweet)",
          "Plums (sweet)",
          "Pomegranate",
          "Prunes",
          "Raisins"
        ]
      },
      "vegetables": {
        "no": [
          "Pungent Vegetables",
          "Beets",
          "Carrots",
          "Eggplant",
          "Garlic",
          "Onions",
          "Peppers (hot)",
          "Radishes",
          "Spinach",
          "Tomatoes"
        ],
        "yes": [
          "Sweet & Bitter Vegetables",
          "Asparagus",
          "Broccoli",
          "Brussels Sprouts",
          "Cabbage",
          "Cucumber",
          "Cauliflower",
          "Celery",
          "Green Beans",
          "Leafy Greens",
          "Lettuce",
          "Mushrooms",
          "Okra",
          "Peas",
          "Parsley",
          "Peppers (green)",
          "Potatoes",
          "Sprouts",
          "Zucchini"
        ]
      },
      "grains": {
        "no": [
          "Buckwheat",
          "Corn",
          "Millet",
          "Oats (dry)",
          "Rice (brown)",
          "Rye"
        ],
        "yes": ["Barley", "Oats (cooked)", "Rice (basmati)", "Rice (white)", "Wheat"]
      },
      "non veg": {
        "no": ["Beef", "Eggs (yolk)", "Lamb", "Pork", "Seafood"],
        "yes": [
          "Chicken or Turkey (white meat)",
          "Eggs (white)",
          "Rabbit",
          "Shrimp (small amount)",
          "Venison"
        ]
      },
      "legumes": {
        "no": ["All Legumes OK except Lentils"],
        "yes": ["All Legumes (except Lentils)"]
      },
      "nuts & Seeds": {
        "no": ["No Nuts except Coconut", "No Seeds except Sunflower & Pumpkin"],
        "yes": ["Coconut", "Sunflower Seeds", "Pumpkin Seeds"]
      },
      "sweeteners": {
        "no": ["All Sweeteners are OK except Molasses & Honey"],
        "yes": ["All Sweeteners (except Molasses & Honey)"]
      },
      "condiments": {
        "no": [
          "No Spices except Coriander, Cinnamon, Cardamom, Fennel, Turmeric & a Small Amount of Black Pepper."
        ],
        "yes": [
          "Coriander",
          "Cinnamon",
          "Cardamom",
          "Fennel",
          "Turmeric",
          "Black Pepper (Small Amount)"
        ]
      },
      "dairy": {
        "no": ["Butter (salted)", "Cheese", "Sour Cream", "Yogurt"],
        "yes": ["Butter (unsalted)", "Cottage Cheese", "Ghee", "Milk"]
      },
      "oils": {
        "no": ["Almond", "Corn", "Safflower", "Sesame"],
        "yes": ["Coconut", "Olive", "Sunflower", "Soy"]
      }
    },
    "kapha": {
      "fruits": {
        "no": [
          "Sweet & Sour Fruits",
          "Avocado",
          "Bananas",
          "Coconut",
          "Figs (fresh)",
          "Grapefruit",
          "Grapes",
          "Lemons",
          "Melons",
          "Oranges",
          "Papaya",
          "Pineapples",
          "Plums"
        ],
        "yes": [
          "Apples",
          "Apricots",
          "Berries",
          "Cherries",
          "Cranberries",
          "Figs (dry)",
          "Mango",
          "Peaches",
          "Pears",
          "Persimmon",
          "Pomegranate",
          "Prunes",
          "Raisins"
        ]
      },
      "vegetables": {
        "no": [
          "Sweet & Juicy Vegetables",
          "Cucumber",
          "Potatoes (sweet)",
          "Tomatoes",
          "Zucchini"
        ],
        "yes": [
          "Pungent & Bitter Vegetables",
          "Asparagus",
          "Beets",
          "Broccoli",
          "Brussels Sprouts",
          "Cabbage",
          "Carrots",
          "Cauliflower",
          "Celery",
          "Eggplant",
          "Garlic",
          "Leafy Greens",
          "Lettuce",
          "Mushrooms",
          "Okra",
          "Onions",
          "Parsley",
          "Peas",
          "Peppers",
          "Potatoes (white)",
          "Radishes",
          "Spinach",
          "Sprouts"
        ]
      },
      "grains": {
        "no": ["Oats (cooked)", "Rice (brown)", "Rice (white)", "Wheat"],
        "yes": [
          "Barley",
          "Buckwheat",
          "Corn",
          "Millet",
          "Oats (dry)",
          "Rice (basmati, small amount)",
          "Rye"
        ]
      },
      "non veg": {
        "no": ["Beef", "Lamb", "Pork", "Seafood"],
        "yes": [
          "Chicken or Turkey (dark meat)",
          "Eggs (not fried scrambled)",
          "Rabbit",
          "Shrimp",
          "Venison"
        ]
      },
      "legumes": {
        "no": [
          "All Legumes are Good except Kidney Beans, Soy Beans, Black Lentils & Mung Beans"
        ],
        "yes": ["All Legumes (except Kidney, Soy, Black Lentils, Mung Beans)"]
      },
      "nuts & Seeds": {
        "no": ["No Nuts at All", "No Seeds except Sunflower & Pumpkin"],
        "yes": ["Sunflower Seeds", "Pumpkin Seeds"]
      },
      "sweeteners": {
        "no": ["No Sweeteners except Raw Honey"],
        "yes": ["Raw Honey"]
      },
      "condiments": {
        "no": ["All Spices are Good Except Salt"],
        "yes": ["All Spices (except Salt)"]
      },
      "dairy": {
        "no": ["No Dairy except Ghee & Goatmilk"],
        "yes": ["Ghee", "Goatmilk"]
      },
      "oils": {
        "no": ["No Oils except Almond, Corn or Sunflower in Small Amounts"],
        "yes": [
          "Almond Oil (Small Amounts)",
          "Corn Oil (Small Amounts)",
          "Sunflower Oil (Small Amounts)"
        ]
      }
    }
  };

  static const List<String> categoriesList = [
    "Fruits",
    "Vegetables", 
    "Grains",
    "non veg",
    "Legumes",
    "Nuts & Seeds",
    "Sweeteners",
    "Condiments",
    "Dairy",
    "Oils"
  ];

  /// Get food recommendations for a specific dosha and category
  static Map<String, List<String>>? getFoodRecommendations(String dosha, String category) {
    final doshaData = foodData[dosha.toLowerCase()];
    if (doshaData == null) return null;

    // Normalize both stored keys and requested category to allow flexible matching
    String normalize(String s) => s
        .toLowerCase()
        .replaceAll(RegExp(r"[&\s\-_.]"), '')
        .replaceAll(RegExp(r"[^a-z0-9]"), '');

    final requested = normalize(category);

    for (final entry in doshaData.entries) {
      if (normalize(entry.key) == requested) {
        return entry.value;
      }
    }

    return null;
  }

  /// Get all categories for a specific dosha
  static List<String> getCategoriesForDosha(String dosha) {
    final doshaData = foodData[dosha.toLowerCase()];
    if (doshaData == null) return [];
    
    return doshaData.keys.map((key) => _formatCategoryName(key)).toList();
  }

  /// Format category name for display
  static String _formatCategoryName(String category) {
    switch (category.toLowerCase()) {
      case 'non veg':
        return 'Non Veg';
      case 'nuts & seeds':
        return 'Nuts & Seeds';
      default:
        return category.split(' ').map((word) => 
          word.substring(0, 1).toUpperCase() + word.substring(1).toLowerCase()
        ).join(' ');
    }
  }

  /// Get category icon
  static String getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'fruits':
        return '🍎';
      case 'vegetables':
        return '🥬';
      case 'grains':
        return '🌾';
      case 'non veg':
        return '🍖';
      case 'legumes':
        return '🫘';
      case 'nuts & seeds':
        return '🥜';
      case 'sweeteners':
        return '🍯';
      case 'condiments':
        return '🧂';
      case 'dairy':
        return '🥛';
      case 'oils':
        return '🫒';
      default:
        return '🍽️';
    }
  }

  // --------- Compare Food Database ---------
  static const List<String> compareFoodDatabase = [
    // A
    'A2 Milk', 'Acai Berry', 'Adzuki Beans', 'Agar Agar', 'Agave Nectar', 'Ajwain', 'Alfalfa Sprouts', 'Almond Butter', 'Almond Milk', 'Almonds', 'Aloe Vera', 'Amaranth', 'Amla', 'Anchovies', 'Anise', 'Apple', 'Apple Cider Vinegar', 'Apricot', 'Arbi (Colocasia)', 'Areca Nut', 'Arrowroot', 'Artichoke', 'Arugula', 'Asafoetida (Hing)', 'Ash Gourd', 'Asparagus', 'Avocado', 'Avocado Oil',
    // B
    'Bacon', 'Bagel', 'Bajra (Pearl Millet)', 'Bamboo Shoots', 'Banana', 'Banana Flower', 'Banana Stem', 'Barley', 'Basil', 'Basmati Rice', 'Bay Leaf', 'Bean Sprouts', 'Beef', 'Beetroot', 'Bell Pepper', 'Bengal Gram', 'Berries', 'Besan (Chickpea Flour)', 'Betel Leaf', 'Bhindi (Okra)', 'Bitter Gourd (Karela)', 'Black Beans', 'Black Cardamom', 'Black Cumin', 'Black Eyed Peas', 'Black Gram', 'Black Pepper', 'Black Rice', 'Black Sesame', 'Black Tea', 'Blackberries', 'Blue Cheese', 'Blueberry', 'Boiled Egg', 'Bok Choy', 'Bombay Duck', 'Bottle Gourd (Lauki)', 'Brazil Nuts', 'Bread', 'Breadfruit', 'Broad Beans', 'Broccoli', 'Brown Rice', 'Brown Sugar', 'Brussels Sprouts', 'Buckwheat', 'Buffalo Ghee', 'Buffalo Milk', 'Bulgur', 'Butter', 'Buttermilk', 'Butternut Squash',
    // C
    'Cabbage', 'Cacao Nibs', 'Cactus Pear', 'Camomile Tea', 'Cantaloupe', 'Capsicum', 'Caraway Seeds', 'Cardamom', 'Carrot', 'Cashew', 'Cashew Butter', 'Cashew Milk', 'Cassava', 'Catfish', 'Cauliflower', 'Cayenne Pepper', 'Celery', 'Chana Dal', 'Cheddar Cheese', 'Cheese', 'Cherries', 'Chia Seeds', 'Chicken', 'Chicken Breast', 'Chicken Curry', 'Chicken Liver', 'Chickpeas', 'Chikoo (Sapodilla)', 'Chili Powder', 'Chives', 'Chocolate', 'Cilantro', 'Cinnamon', 'Clams', 'Clove', 'Cluster Beans', 'Cocoa Powder', 'Coconut', 'Coconut Milk', 'Coconut Oil', 'Coconut Water', 'Cod', 'Coffee', 'Collard Greens', 'Coriander', 'Coriander Seeds', 'Corn', 'Corn Flour', 'Corn Oil', 'Corn Syrup', 'Cottage Cheese (Paneer)', 'Couscous', 'Crab', 'Cranberries', 'Cranberry Juice', 'Cream', 'Cream Cheese', 'Cucumber', 'Cumin', 'Curd', 'Currants', 'Curry Leaves', 'Custard Apple',
    // D
    'Dahi (Yogurt)', 'Daikon Radish', 'Dal Makhani', 'Dark Chocolate', 'Dates', 'Dill', 'Dragon Fruit', 'Dried Figs', 'Drumstick', 'Duck', 'Duck Egg', 'Durian',
    // E
    'Edamame', 'Egg', 'Egg White', 'Egg Yolk', 'Eggplant', 'Elderberries', 'Elephant Yam', 'Endive', 'Escarole',
    // F
    'Fennel', 'Fennel Seeds', 'Fenugreek Leaves (Methi)', 'Fenugreek Seeds', 'Feta Cheese', 'Figs', 'Fish', 'Flax Seeds', 'Flaxseed Oil', 'French Beans', 'Frog Legs', 'Fruit Salad',
    // G
    'Garam Masala', 'Garbanzo Beans', 'Garlic', 'Ghee', 'Gherkins', 'Ginger', 'Ginger Tea', 'Goat Cheese', 'Goat Meat (Mutton)', 'Goat Milk', 'Goji Berries', 'Gooseberry', 'Graham Crackers', 'Granola', 'Grapefruit', 'Grapes', 'Green Beans', 'Green Cardamom', 'Green Chilies', 'Green Gram (Moong)', 'Green Onions', 'Green Peas', 'Green Tea', 'Groundnut Oil', 'Guava',
    // H
    'Haddock', 'Halibut', 'Ham', 'Hazelnut', 'Hazelnut Butter', 'Hemp Seeds', 'Herbal Tea', 'Herring', 'Honey', 'Honeydew Melon', 'Horse Gram', 'Horseradish', 'Hot Chocolate', 'Hummus',
    // I
    'Ice Cream', 'Iceberg Lettuce', 'Idli', 'Indian Gooseberry', 'Instant Coffee', 'Ivy Gourd',
    // J
    'Jaggery', 'Jalapeno', 'Jam', 'Jamun', 'Jasmine Rice', 'Jowar (Sorghum)', 'Jackfruit', 'Jalapeno',
    // K
    'Kale', 'Kangkong', 'Karela', 'Kefir', 'Ketchup', 'Kidney Beans (Rajma)', 'Kiwi', 'Kohlrabi', 'Kokum', 'Kombucha',
    // L
    'Lady Finger', 'Lamb', 'Lard', 'Lasagna', 'Leeks', 'Lemon', 'Lemon Grass', 'Lemon Juice', 'Lentils', 'Lettuce', 'Licorice', 'Lime', 'Linseeds', 'Litchi', 'Liver', 'Lobster', 'Long Beans', 'Lotus Root', 'Lotus Seeds',
    // M
    'Macadamia Nuts', 'Mackerel', 'Maida (Refined Flour)', 'Maize', 'Makhana', 'Malt', 'Mandarin', 'Mango', 'Mango Powder (Amchur)', 'Maple Syrup', 'Margarine', 'Marshmallow', 'Masoor Dal', 'Mayonnaise', 'Melon Seeds', 'Milk', 'Millet', 'Mint', 'Miso', 'Molasses', 'Moong Dal', 'Mozzarella', 'Muesli', 'Mulberries', 'Mung Bean', 'Mushroom', 'Mustard Greens', 'Mustard Oil', 'Mustard Seeds', 'Mutton',
    // N
    'Naan', 'Nachos', 'Nectarine', 'Neem Leaves', 'Nutmeg', 'Nutritional Yeast',
    // O
    'Oat Milk', 'Oats', 'Octopus', 'Oil', 'Okra', 'Olive Oil', 'Olives', 'Onion', 'Orange', 'Orange Juice', 'Oregano', 'Oysters',
    // P
    'Palm Oil', 'Palm Sugar', 'Paneer', 'Papaya', 'Paprika', 'Paratha', 'Parmesan', 'Parsley', 'Passion Fruit', 'Pasta', 'Peach', 'Peanut Butter', 'Peanut Oil', 'Peanuts', 'Pear', 'Pearl Barley', 'Pearl Millet', 'Peas', 'Pecan', 'Pepper', 'Peppermint', 'Persimmon', 'Pesto', 'Pickles', 'Pigeon Peas (Toor)', 'Pine Nuts', 'Pineapple', 'Pistachio', 'Pizza', 'Plantain', 'Plum', 'Pomegranate', 'Pomelo', 'Popcorn', 'Poppy Seeds', 'Pork', 'Porridge', 'Potato', 'Prawns', 'Prunes', 'Pumpkin', 'Pumpkin Seeds',
    // Q
    'Quail', 'Quail Egg', 'Quinoa',
    // R
    'Rabbit', 'Radish', 'Ragi (Finger Millet)', 'Raisins', 'Rajma', 'Raspberry', 'Raw Banana', 'Red Beans', 'Red Cabbage', 'Red Chilies', 'Red Lentils', 'Red Meat', 'Red Onions', 'Red Pepper', 'Red Rice', 'Red Wine', 'Refined Oil', 'Rice', 'Rice Bran Oil', 'Rice Flour', 'Rice Vinegar', 'Ricotta', 'Ridge Gourd', 'Roasted Gram', 'Rock Salt', 'Rocket Leaves', 'Rose Water', 'Rosemary', 'Roti', 'Rye',
    // S
    'Saffron', 'Sage', 'Sago (Sabudana)', 'Salmon', 'Salsa', 'Salt', 'Sambar', 'Sardines', 'Saurkraut', 'Sausage', 'Scallions', 'Scallops', 'Sea Salt', 'Seaweed', 'Seer Fish', 'Semolina (Sooji)', 'Sesame Oil', 'Sesame Seeds', 'Shallots', 'Shrimp', 'Snake Gourd', 'Snap Peas', 'Soda', 'Sour Cream', 'Soy Milk', 'Soy Sauce', 'Soya Beans', 'Soya Chunks', 'Spaghetti', 'Spinach', 'Split Peas', 'Spring Onions', 'Sprouts', 'Squash', 'Squid', 'Star Anise', 'Strawberries', 'String Beans', 'Sugar', 'Sugar Cane Juice', 'Sunflower Oil', 'Sunflower Seeds', 'Sushi', 'Sweet Corn', 'Sweet Lime (Mosambi)', 'Sweet Potato', 'Swiss Chard',
    // T
    'Tamarind', 'Tangerine', 'Tapioca', 'Taro Root', 'Tea', 'Tempeh', 'Thyme', 'Til (Sesame)', 'Tofu', 'Tomato', 'Tomato Sauce', 'Tonic Water', 'Toor Dal', 'Tortilla', 'Trout', 'Tuna', 'Turkey', 'Turmeric', 'Turnip',
    // U
    'Urad Dal',
    // V
    'Vanilla', 'Veal', 'Vegetable Broth', 'Vegetable Oil', 'Venison', 'Vermicelli', 'Vinegar',
    // W
    'Walnut', 'Walnut Oil', 'Wasabi', 'Water', 'Water Chestnuts', 'Watercress', 'Watermelon', 'Wheat', 'Wheat Bran', 'Wheat Flour', 'Wheat Germ', 'Wheatgrass', 'Whey Protein', 'White Chocolate', 'White Pepper', 'White Rice', 'Whole Wheat Bread', 'Wild Rice', 'Wine',
    // Y
    'Yam', 'Yeast', 'Yellow Moong Dal', 'Yellow Mustard', 'Yogurt',
    // Z
    'Zucchini',
  ];

  /// --------- Disclaimers (UI strings) ---------
      static const String categoryDisclaimer =
        'The foods listed here are general Ayurvedic guidelines for each dosha. Individual needs can differ based on factors like food allergies, digestive strength (agni), current season, lifestyle, and the level of dosha imbalance. For deeper guidance and a diet plan tailored specifically to you, we recommend consulting our experienced Ayurvedic practitioners and certified nutrition experts and we’ll help you personalize these recommendations safely and effectively.';

      static const String doshaResultDisclaimer =
        'This dosha result is a guided self-assessment, meant to help you understand your tendencies and make smarter food and lifestyle choices. It is not a medical diagnosis. Your dosha can shift with diet, stress, sleep, seasons, and habits, so the results may change over time. For deeper guidance, especially if you have health conditions, we recommend consulting our experienced Ayurvedic practitioners and certified nutrition experts for a personalized plan.';

      static const String foodCombinationDisclaimer =
        'These compatibility suggestions are designed to help you understand how certain food pairings may affect digestion over time. A “Generally Not Recommended Together” combination does not always cause an immediate reaction; problems usually come from frequent mixing that may lead to weak digestion, bloating, or toxin buildup over the long run. Results may differ from person to person depending on lifestyle, digestive strength, and eating habits. Our approach blends traditional wisdom with modern dietary understanding. For deeper guidance on your unique body type and food patterns, you can connect with our experienced Ayurvedic practitioners and certified nutrition experts directly inside the app.';

      static String getCategoryDisclaimer() => categoryDisclaimer;
      static String getDoshaResultDisclaimer() => doshaResultDisclaimer;
      static String getFoodCombinationDisclaimer() => foodCombinationDisclaimer;
}