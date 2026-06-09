import axios from 'axios';

// No API key needed — Open Food Facts is completely free and open
const UA = process.env.OPEN_FOOD_FACTS_UA || 'EatWiselyBro/1.0';

/**
 * Fetches nutrition and health score for a food from Open Food Facts.
 * Returns null gracefully if the food is not found or the request fails —
 * so the rest of the compatibility check still works without nutrition data.
 *
 * @param {string} foodName - e.g. "banana", "cold coffee", "samosa"
 * @returns {object|null}
 */
export async function getFoodHealthData(foodName) {
  try {
    const res = await axios.get(
      'https://world.openfoodfacts.org/cgi/search.pl',
      {
        params: {
          search_terms: foodName,
          json:         1,
          page_size:    1
        },
        headers: { 'User-Agent': UA },
        timeout: 5000 // 5 second timeout — never blocks the response
      }
    );

    const product = res.data?.products?.[0];
    if (!product) {
      console.warn(`[FoodAPI] No product found for: ${foodName}`);
      return null;
    }

    const grade = product.nutriscore_grade || null; // 'a', 'b', 'c', 'd', 'e'

    const labelMap = {
      a: 'Very healthy',
      b: 'Healthy',
      c: 'Moderate',
      d: 'Less healthy',
      e: 'Unhealthy'
    };

    return {
      name:         product.product_name || foodName,
      nutriscore:   grade,
      health_label: labelMap[grade] || 'Unknown',
      is_healthy:   ['a', 'b'].includes(grade),
      // NOVA group: 1 = unprocessed, 2 = processed ingredient, 3 = processed, 4 = ultra-processed
      nova_group:   product.nova_group || null,
      calories:     product.nutriments?.['energy-kcal_100g'] || null,
      fat:          product.nutriments?.fat_100g             || null,
      sugar:        product.nutriments?.sugars_100g          || null,
      protein:      product.nutriments?.proteins_100g        || null,
      salt:         product.nutriments?.salt_100g            || null
    };
  } catch (e) {
    // Fail silently — nutrition data is a bonus, not a blocker
    console.warn('[FoodAPI] Could not fetch data for:', foodName, e?.message);
    return null;
  }
}
