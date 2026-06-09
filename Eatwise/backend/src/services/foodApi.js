import axios from 'axios';

const UA = process.env.OPEN_FOOD_FACTS_UA || 'EatWiselyBro/1.0';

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
        timeout: 5000
      }
    );

    const product = res.data?.products?.[0];
    if (!product) {
      console.warn(`[FoodAPI] No product found for: ${foodName}`);
      return null;
    }

    const grade = product.nutriscore_grade || null;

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
      nova_group:   product.nova_group || null,
      calories:     product.nutriments?.['energy-kcal_100g'] || null,
      fat:          product.nutriments?.fat_100g             || null,
      sugar:        product.nutriments?.sugars_100g          || null,
      protein:      product.nutriments?.proteins_100g        || null,
      salt:         product.nutriments?.salt_100g            || null
    };
  } catch (e) {
    console.warn('[FoodAPI] Could not fetch data for:', foodName, e?.message);
    return null;
  }
}