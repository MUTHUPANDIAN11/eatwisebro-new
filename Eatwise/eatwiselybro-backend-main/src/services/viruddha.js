import { callLLM } from './llm.js';
import { getFoodCompatibilityContext } from './ragLoader.js';
import { getFoodHealthData } from './foodApi.js';

const normalize = (value) => {
  if (!value || typeof value !== 'string') return '';
  return value.trim().toLowerCase().replace(/\s+/g, ' ').replace(/[-_]/g, ' ');
};

const FALLBACK_DOSHA_SENSITIVITY = {
  vata:  { guru: -1, ruksha: 2, sheeta: 2, laghu: 1 },
  pitta: { ushna: 2, amla: 2, katu: 2, sheeta: -1 },
  kapha: { guru: 2, snigdha: 2, sheeta: 2, madhura: 1, laghu: -1, ushna: -1 }
};

// ─── SAMYOGA VIRUDDHA ─────────────────────────────────────────────────────
const SAMYOGA_VIRUDDHA = [
  { foods: ['milk', 'fish'],          viruddha_type: 'Samyoga Viruddha', reason: 'Milk + Fish creates opposing energies, disturbs digestion and may cause skin disorders',        effects: ['Skin rashes or eruptions', 'Toxin (Ama) formation', 'Digestive disruption'],        gap_hours: 3, gap_note: 'Maintain at least 3 hours gap between fish and milk.' },
  { foods: ['milk', 'meat'],          viruddha_type: 'Samyoga Viruddha', reason: 'Milk + Meat have opposing digestive properties and overload digestion',                        effects: ['Heavy digestion', 'Toxin formation', 'Fatigue after eating'],                       gap_hours: 3, gap_note: 'Maintain at least 3 hours gap between meat and milk.' },
  { foods: ['milk', 'banana'],        viruddha_type: 'Samyoga Viruddha', reason: 'Milk + Banana is heavy, promotes mucus and can cause sluggish digestion',                      effects: ['Mucus production', 'Heaviness', 'Sluggish digestion'],                             gap_hours: 2, gap_note: 'Maintain at least 2 hours gap between banana and milk.' },
  { foods: ['milk', 'sour fruits'],   viruddha_type: 'Samyoga Viruddha', reason: 'Milk + Sour fruits causes milk to curdle inside the stomach',                                 effects: ['Curdling in stomach', 'Nausea', 'Indigestion', 'Mucus formation'],                 gap_hours: 2, gap_note: 'Maintain at least 2 hours gap between sour fruits and milk.' },
  { foods: ['milk', 'orange'],        viruddha_type: 'Samyoga Viruddha', reason: 'Milk + Orange: sour citrus curdles milk in the stomach',                                      effects: ['Stomach curdling', 'Bloating', 'Indigestion'],                                      gap_hours: 2, gap_note: 'Maintain at least 2 hours gap between orange and milk.' },
  { foods: ['milk', 'lemon'],         viruddha_type: 'Samyoga Viruddha', reason: 'Milk + Lemon: acid causes immediate curdling',                                                effects: ['Curdling', 'Gut discomfort', 'Bloating'],                                          gap_hours: 2, gap_note: 'Maintain at least 2 hours gap between lemon and milk.' },
  { foods: ['milk', 'salt'],          viruddha_type: 'Samyoga Viruddha', reason: 'Milk + Salt disturbs the molecular balance of milk',                                          effects: ['Skin issues with regular use', 'Long-term imbalance'],                             gap_hours: 1, gap_note: 'Avoid combining salt directly with milk.' },
  { foods: ['milk', 'curd'],          viruddha_type: 'Samyoga Viruddha', reason: 'Milk + Curd: fresh and fermented dairy together causes digestive confusion',                  effects: ['Bloating and gas', 'Excessive mucus', 'Digestive heaviness'],                      gap_hours: 2, gap_note: 'Maintain at least 2 hours gap between fresh milk and curd.' },
  { foods: ['milk', 'yogurt'],        viruddha_type: 'Samyoga Viruddha', reason: 'Milk + Yogurt: same as milk + curd incompatibility',                                         effects: ['Bloating and gas', 'Excessive mucus'],                                             gap_hours: 2, gap_note: 'Maintain at least 2 hours gap between fresh milk and yogurt.' },
  { foods: ['milk', 'alcohol'],       viruddha_type: 'Samyoga Viruddha', reason: 'Milk + Alcohol: opposing Virya (thermal potency) creates toxic byproducts',                  effects: ['Liver overload', 'Toxic byproduct formation', 'Nausea'],                           gap_hours: 3, gap_note: 'Maintain at least 3 hours gap between alcohol and milk.' },
  { foods: ['milk', 'melon'],         viruddha_type: 'Samyoga Viruddha', reason: 'Milk + Melon: melon digests fast, milk is slow — they ferment together',                     effects: ['Fermentation in gut', 'Bloating', 'Loose stools possible'],                       gap_hours: 2, gap_note: 'Maintain at least 2 hours gap. Melon is best eaten alone.' },
  { foods: ['milk', 'garlic'],        viruddha_type: 'Virya Viruddha',   reason: 'Milk + Raw Garlic: garlic is heating (ushna virya), milk is cooling — opposing potencies',   effects: ['Pitta aggravation', 'Skin eruptions', 'Digestive imbalance'],                      gap_hours: 2, gap_note: 'Avoid combining raw garlic with milk. Cooked garlic is less problematic.' },
  { foods: ['milk', 'onion'],         viruddha_type: 'Virya Viruddha',   reason: 'Milk + Raw Onion: raw onion is heating and pungent, conflicts with cooling milk',            effects: ['Pitta aggravation', 'Bloating', 'Digestive discomfort'],                           gap_hours: 2, gap_note: 'Avoid combining raw onion with milk.' },
  { foods: ['milk', 'radish'],        viruddha_type: 'Samyoga Viruddha', reason: 'Radish + Milk: pungent heating radish conflicts with cooling milk',                          effects: ['Pitta aggravation', 'Skin issues', 'Digestive discomfort'],                       gap_hours: 2, gap_note: 'Maintain at least 2 hours gap between radish and milk.' },
  { foods: ['milk', 'sesame'],        viruddha_type: 'Samyoga Viruddha', reason: 'Sesame seeds + Milk: incompatible combination per classical Ayurveda',                       effects: ['Digestive disruption', 'Ama formation'],                                           gap_hours: 2, gap_note: 'Avoid combining sesame seeds with milk.' },
  { foods: ['milk', 'sesame seeds'],  viruddha_type: 'Samyoga Viruddha', reason: 'Sesame seeds + Milk: incompatible combination per classical Ayurveda',                       effects: ['Digestive disruption', 'Ama formation'],                                           gap_hours: 2, gap_note: 'Avoid combining sesame seeds with milk.' },
  { foods: ['milk', 'leafy vegetables'], viruddha_type: 'Samyoga Viruddha', reason: 'Raw leafy vegetables + Milk: enzyme-rich raw greens conflict with milk digestion',        effects: ['Fermentation', 'Bloating', 'Gas'],                                                 gap_hours: 2, gap_note: 'Avoid combining raw leafy greens with milk.' },
  { foods: ['curd', 'fish'],          viruddha_type: 'Samyoga Viruddha', reason: 'Curd + Fish: both heat-generating, creates toxic load and skin issues',                      effects: ['Skin eruptions', 'Inflammation', 'Digestive toxins'],                             gap_hours: 3, gap_note: 'Maintain at least 3 hours gap between fish and curd.' },
  { foods: ['curd', 'meat'],          viruddha_type: 'Samyoga Viruddha', reason: 'Curd + Meat: extremely heavy combination causing deep digestive imbalance',                  effects: ['Very heavy digestion', 'Toxin formation', 'Lethargy'],                             gap_hours: 3, gap_note: 'Maintain at least 3 hours gap between meat and curd.' },
  { foods: ['curd', 'milk'],          viruddha_type: 'Samyoga Viruddha', reason: 'Curd + Milk: fresh and fermented dairy together causes digestive confusion',                 effects: ['Bloating and gas', 'Excessive mucus', 'Digestive heaviness'],                      gap_hours: 2, gap_note: 'Maintain at least 2 hours gap between curd and fresh milk.' },
  { foods: ['curd', 'hot food'],      viruddha_type: 'Samyoga Viruddha', reason: 'Curd + Hot foods: heating curd destroys its probiotic properties and creates imbalance',     effects: ['Pitta aggravation', 'Digestive disruption', 'Ama formation'],                      gap_hours: 0, gap_note: 'Never heat curd or mix it with hot foods directly.' },
  { foods: ['honey', 'ghee'],         viruddha_type: 'Matra Viruddha',   reason: 'Honey + Ghee in equal quantities is Matra Viruddha (quantity incompatibility)',              effects: ['Toxic metabolic reaction in equal quantity'],                                       gap_hours: 0, gap_note: 'Never consume honey and ghee in equal quantities. Unequal quantities are safe.' },
  { foods: ['ghee', 'honey'],         viruddha_type: 'Matra Viruddha',   reason: 'Ghee + Honey in equal quantities creates a toxic combination',                               effects: ['Toxic metabolic reaction in equal quantity'],                                       gap_hours: 0, gap_note: 'Never consume in equal quantities.' },
  { foods: ['oil', 'ghee'],           viruddha_type: 'Matra Viruddha',   reason: 'Oil + Ghee in excessive equal mixing is considered Matra Viruddha',                         effects: ['Heavy digestion', 'Toxin formation', 'Liver overload'],                            gap_hours: 0, gap_note: 'Avoid using oil and ghee in equal excessive quantities together.' },
  { foods: ['honey', 'hot water'],    viruddha_type: 'Sanskara Viruddha', reason: 'Honey + Hot water: heating honey changes its molecular structure and makes it toxic',       effects: ['Formation of toxic compound (HMF)', 'Long-term digestive damage'],                  gap_hours: 0, gap_note: 'Never add honey to hot liquids. Use lukewarm or cool water only.' },
  { foods: ['honey', 'hot food'],     viruddha_type: 'Sanskara Viruddha', reason: 'Honey + Hot food: cooking or heating honey converts it into a harmful substance',          effects: ['HMF toxin formation', 'Digestive damage', 'Ama accumulation'],                     gap_hours: 0, gap_note: 'Never cook or heat honey. Add it only to cooled or lukewarm food.' },
  { foods: ['honey', 'alcohol'],      viruddha_type: 'Samyoga Viruddha', reason: 'Honey + Alcohol: both fermented/heating substances create toxic metabolic load',            effects: ['Liver overload', 'Toxic byproducts', 'Nausea'],                                    gap_hours: 3, gap_note: 'Avoid combining honey and alcohol.' },
  { foods: ['honey', 'radish'],       viruddha_type: 'Samyoga Viruddha', reason: 'Radish + Honey: opposing potencies create digestive incompatibility',                       effects: ['Digestive disruption', 'Pitta aggravation'],                                       gap_hours: 2, gap_note: 'Avoid combining radish and honey.' },
  { foods: ['sesame', 'honey'],       viruddha_type: 'Samyoga Viruddha', reason: 'Sesame seeds + Honey: both heating, combined they excessively aggravate Pitta',             effects: ['Pitta aggravation', 'Skin inflammation', 'Excess heat'],                          gap_hours: 2, gap_note: 'Avoid combining sesame seeds and honey.' },
  { foods: ['sesame seeds', 'honey'], viruddha_type: 'Samyoga Viruddha', reason: 'Sesame seeds + Honey: both heating, combined they excessively aggravate Pitta',             effects: ['Pitta aggravation', 'Skin inflammation', 'Excess heat'],                          gap_hours: 2, gap_note: 'Avoid combining sesame seeds and honey.' },
  { foods: ['fish', 'milk'],          viruddha_type: 'Virya Viruddha',   reason: 'Fish + Milk: opposing thermal potencies cause skin disorders and Ama buildup',              effects: ['Skin disorders', 'Toxin (Ama) buildup', 'Digestive disruption'],                   gap_hours: 3, gap_note: 'Maintain at least 3 hours gap between fish and any milk product.' },
  { foods: ['fish', 'curd'],          viruddha_type: 'Samyoga Viruddha', reason: 'Fish + Curd: both Pitta-aggravating, combined they overload digestion',                     effects: ['Inflammation', 'Skin issues', 'Pitta overload'],                                   gap_hours: 3, gap_note: 'Maintain at least 3 hours gap between fish and curd.' },
  { foods: ['fish', 'sweet foods'],   viruddha_type: 'Samyoga Viruddha', reason: 'Fish + Sweet milk desserts: opposing properties cause digestive incompatibility',           effects: ['Digestive disruption', 'Ama formation', 'Skin issues'],                            gap_hours: 3, gap_note: 'Avoid combining fish with sweet milk-based desserts.' },
  { foods: ['meat', 'milk'],          viruddha_type: 'Samyoga Viruddha', reason: 'Meat + Milk: opposing digestive properties and overload digestion',                         effects: ['Heavy digestion', 'Toxin formation', 'Fatigue'],                                   gap_hours: 3, gap_note: 'Maintain at least 3 hours gap between meat and milk.' },
  { foods: ['meat', 'curd'],          viruddha_type: 'Samyoga Viruddha', reason: 'Meat + Curd: extremely heavy combination causing deep digestive imbalance',                 effects: ['Very heavy digestion', 'Toxin formation', 'Lethargy'],                             gap_hours: 3, gap_note: 'Maintain at least 3 hours gap between meat and curd.' },
  { foods: ['banana', 'curd'],        viruddha_type: 'Samyoga Viruddha', reason: 'Banana + Curd: heavy sweet-sour combination',                                               effects: ['Heaviness', 'Mucus increase', 'Dullness'],                                         gap_hours: 2, gap_note: 'Maintain at least 2 hours gap between banana and curd.' },
  { foods: ['banana', 'buttermilk'],  viruddha_type: 'Samyoga Viruddha', reason: 'Banana + Buttermilk: opposing properties cause digestive imbalance',                       effects: ['Digestive imbalance', 'Heaviness'],                                                gap_hours: 2, gap_note: 'Maintain at least 2 hours gap between banana and buttermilk.' },
  { foods: ['urad dal', 'milk'],      viruddha_type: 'Samyoga Viruddha', reason: 'Black gram (Urad dal) + Milk: very heavy combination, creates Ama',                         effects: ['Extreme heaviness', 'Gas and bloating', 'Ama formation'],                          gap_hours: 3, gap_note: 'Maintain at least 3 hours gap between urad dal and milk.' },
  { foods: ['black gram', 'milk'],    viruddha_type: 'Samyoga Viruddha', reason: 'Black gram + Milk: very heavy, opposing digestive properties',                              effects: ['Extreme heaviness', 'Gas and bloating'],                                           gap_hours: 3, gap_note: 'Maintain at least 3 hours gap between black gram and milk.' },
  { foods: ['black gram', 'curd'],    viruddha_type: 'Samyoga Viruddha', reason: 'Black gram + Curd: both heavy and hard to digest together',                                 effects: ['Extreme heaviness', 'Ama formation', 'Bloating'],                                  gap_hours: 3, gap_note: 'Maintain at least 3 hours gap between black gram and curd.' },
  { foods: ['black gram', 'fish'],    viruddha_type: 'Samyoga Viruddha', reason: 'Black gram + Fish: both heavy proteins create excessive digestive load',                    effects: ['Heavy digestion', 'Toxin formation', 'Lethargy'],                                  gap_hours: 3, gap_note: 'Avoid combining black gram and fish in the same meal.' },
  { foods: ['urad dal', 'curd'],      viruddha_type: 'Samyoga Viruddha', reason: 'Urad dal + Curd: both heavy, opposing digestive properties',                               effects: ['Extreme heaviness', 'Ama formation', 'Bloating'],                                  gap_hours: 3, gap_note: 'Maintain at least 3 hours gap between urad dal and curd.' },
  { foods: ['urad dal', 'fish'],      viruddha_type: 'Samyoga Viruddha', reason: 'Urad dal + Fish: both heavy proteins, excessive digestive load',                           effects: ['Heavy digestion', 'Toxin formation'],                                              gap_hours: 3, gap_note: 'Avoid combining urad dal and fish in the same meal.' },
  { foods: ['sprouts', 'milk'],       viruddha_type: 'Samyoga Viruddha', reason: 'Raw Sprouts + Milk: enzyme-rich raw food conflicts with milk digestion',                   effects: ['Gut fermentation', 'Bloating', 'Gas'],                                             gap_hours: 2, gap_note: 'Maintain at least 2 hours gap between raw sprouts and milk.' },
  { foods: ['sprouts', 'curd'],       viruddha_type: 'Samyoga Viruddha', reason: 'Raw Sprouts + Curd: enzyme-rich sprouts with fermented dairy causes gut fermentation',     effects: ['Fermentation', 'Bloating', 'Gas'],                                                 gap_hours: 2, gap_note: 'Maintain at least 2 hours gap between raw sprouts and curd.' },
  { foods: ['fruit', 'milk'],         viruddha_type: 'Samyoga Viruddha', reason: 'Most fruits + Milk: fast-digesting fruit gets trapped with slow milk causing fermentation', effects: ['Gut fermentation', 'Bloating', 'Gas'],                                             gap_hours: 2, gap_note: 'Maintain at least 2 hours gap between fruits and milk.' },
  { foods: ['fruit', 'curd'],         viruddha_type: 'Samyoga Viruddha', reason: 'Most fruits + Curd: increases Pitta and causes digestive imbalance',                       effects: ['Acidity', 'Pitta aggravation', 'Bloating'],                                        gap_hours: 2, gap_note: 'Maintain at least 2 hours gap between fruits and curd.' },
  { foods: ['fruit', 'cooked food'],  viruddha_type: 'Samyoga Viruddha', reason: 'Fruits + Cooked grains/dals: different digestion speeds cause fermentation',               effects: ['Fermentation', 'Bloating', 'Digestive discomfort'],                                gap_hours: 1, gap_note: 'Eat fruits separately from cooked meals.' },
];

// ─── VIRYA VIRUDDHA ───────────────────────────────────────────────────────
const VIRYA_VIRUDDHA = [
  { foods: ['garlic', 'milk'],     viruddha_type: 'Virya Viruddha', reason: 'Raw Garlic (hot) + Milk (cold): opposing thermal potencies disturb digestion',  effects: ['Pitta aggravation', 'Skin eruptions', 'Digestive imbalance'], gap_hours: 2, gap_note: 'Avoid combining raw garlic with milk.' },
  { foods: ['onion', 'milk'],      viruddha_type: 'Virya Viruddha', reason: 'Raw Onion (hot) + Milk (cold): opposing potencies cause digestive disruption',   effects: ['Pitta aggravation', 'Bloating', 'Discomfort'],               gap_hours: 2, gap_note: 'Avoid combining raw onion with milk.' },
  { foods: ['sour fruits', 'milk'],viruddha_type: 'Virya Viruddha', reason: 'Sour fruits (hot/sour) + Milk (cold/sweet): opposing potencies curdle milk',    effects: ['Curdling', 'Nausea', 'Indigestion'],                         gap_hours: 2, gap_note: 'Maintain at least 2 hours gap between sour fruits and milk.' },
  { foods: ['alcohol', 'milk'],    viruddha_type: 'Virya Viruddha', reason: 'Alcohol (hot) + Milk (cold): extreme potency opposition creates toxic load',     effects: ['Liver overload', 'Toxic byproducts', 'Nausea'],              gap_hours: 3, gap_note: 'Maintain at least 3 hours gap between alcohol and milk.' },
];

// ─── SANSKARA VIRUDDHA ────────────────────────────────────────────────────
const SANSKARA_VIRUDDHA = [
  { foods: ['honey', 'heat'],         viruddha_type: 'Sanskara Viruddha', reason: 'Heated honey becomes toxic — processing destroys beneficial properties and creates HMF',   effects: ['HMF toxin formation', 'Digestive damage', 'Ama accumulation'],         gap_hours: 0, gap_note: 'Never heat, cook, or bake with honey. Use only raw honey at room temperature.' },
  { foods: ['ghee', 'reheated'],      viruddha_type: 'Sanskara Viruddha', reason: 'Repeatedly reheated ghee develops harmful compounds',                                      effects: ['Oxidized fats', 'Digestive imbalance', 'Toxin formation'],             gap_hours: 0, gap_note: 'Use freshly heated ghee. Avoid reheating multiple times.' },
  { foods: ['milk', 'overboiled'],    viruddha_type: 'Sanskara Viruddha', reason: 'Milk boiled multiple times loses its nutritional value and becomes harder to digest',       effects: ['Reduced nutrition', 'Heaviness', 'Digestive difficulty'],             gap_hours: 0, gap_note: 'Boil milk only once. Repeated boiling changes its properties.' },
  { foods: ['oil', 'reused'],         viruddha_type: 'Sanskara Viruddha', reason: 'Reused frying oil develops trans fats and toxic oxidized compounds',                       effects: ['Trans fat accumulation', 'Inflammatory response', 'Digestive damage'], gap_hours: 0, gap_note: 'Never reuse oil that has been used for frying.' },
  { foods: ['meat', 'burnt'],         viruddha_type: 'Sanskara Viruddha', reason: 'Burnt or over-charred meat creates carcinogenic compounds (PAHs)',                          effects: ['Carcinogen exposure', 'Digestive irritation', 'Toxin load'],          gap_hours: 0, gap_note: 'Avoid charred or burnt meat. Cook to proper doneness without burning.' },
  { foods: ['food', 'overfermented'], viruddha_type: 'Sanskara Viruddha', reason: 'Over-fermented food becomes excessively sour and difficult to digest',                     effects: ['Pitta aggravation', 'Acidity', 'Digestive disruption'],               gap_hours: 0, gap_note: 'Use properly fermented foods. Avoid overly sour or over-fermented preparations.' },
];

// ─── KALA VIRUDDHA ────────────────────────────────────────────────────────
const KALA_VIRUDDHA = [
  { food: 'curd',        unsafeTiming: 'night',  reason: 'Curd at night is heavy for digestion, increases Kapha and mucus',                              effects: ['Mucus increase', 'Congestion', 'Weight gain'],              gap_note: 'Consume curd only during the day, preferably at lunch.' },
  { food: 'yogurt',      unsafeTiming: 'night',  reason: 'Yogurt at night aggravates Kapha',                                                             effects: ['Mucus increase', 'Kapha aggravation'],                      gap_note: 'Consume yogurt only during daytime.' },
  { food: 'heavy meal',  unsafeTiming: 'night',  reason: 'Heavy meals at night slow digestion and disturb sleep',                                        effects: ['Poor digestion', 'Weight gain', 'Disturbed sleep'],         gap_note: 'Keep dinner light. Eat heavy meals during the day.' },
  { food: 'honey',       unsafeTiming: 'summer', reason: 'Honey in summer midday is heating and may aggravate Pitta excessively',                        effects: ['Pitta aggravation', 'Excess body heat', 'Irritability'],    gap_note: 'Avoid honey during summer midday. Use in small amounts in the morning instead.' },
  { food: 'sour foods',  unsafeTiming: 'autumn', reason: 'Sour foods in autumn (Sharad ritu) aggravate Pitta which is already elevated in this season', effects: ['Pitta aggravation', 'Acidity', 'Skin issues'],              gap_note: 'Reduce sour foods during autumn season.' },
  { food: 'ice cold food', unsafeTiming: 'morning', reason: 'Ice-cold foods early morning extinguish digestive fire (Agni) before it has warmed up',    effects: ['Weak digestion all day', 'Bloating', 'Kapha increase'],     gap_note: 'Avoid ice-cold foods and drinks first thing in the morning. Prefer warm foods.' },
];

const ruleMatches = (ruleFoods, foodA, foodB) => {
  const set = new Set([foodA, foodB]);
  return ruleFoods.every((f) => set.has(f));
};

// ─── CLASSICAL CHECK ──────────────────────────────────────────────────────
const checkClassicalViruddha = (food1, food2, context) => {
  const f1 = normalize(food1);
  const f2 = normalize(food2);

  // Check Samyoga Viruddha
  for (const rule of SAMYOGA_VIRUDDHA) {
    if (ruleMatches(rule.foods, f1, f2)) {
      return {
        status:          'Unsafe',
        reason:          'Classical Viruddha Ahara (Ayurvedic Incompatibility)',
        viruddha_type:   rule.viruddha_type,
        warning_level:   'HIGH',
        specific_reason: rule.reason,
        what_can_happen: rule.effects || [],
        gap_hours:       rule.gap_hours ?? null,
        gap_note:        rule.gap_note || '',
        analysis_layer:  'classical_viruddha'
      };
    }
  }

  // Check Virya Viruddha
  for (const rule of VIRYA_VIRUDDHA) {
    if (ruleMatches(rule.foods, f1, f2)) {
      return {
        status:          'Unsafe',
        reason:          'Classical Viruddha Ahara (Ayurvedic Incompatibility)',
        viruddha_type:   rule.viruddha_type,
        warning_level:   'HIGH',
        specific_reason: rule.reason,
        what_can_happen: rule.effects || [],
        gap_hours:       rule.gap_hours ?? null,
        gap_note:        rule.gap_note || '',
        analysis_layer:  'classical_viruddha'
      };
    }
  }

  // Check context-based Kala Viruddha
  if (context) {
    const ctx = normalize(context);
    for (const rule of KALA_VIRUDDHA) {
      if ((normalize(rule.food) === f1 || normalize(rule.food) === f2) && ctx === rule.unsafeTiming) {
        return {
          status:          'Unsafe',
          reason:          'Classical Viruddha Ahara (Ayurvedic Incompatibility)',
          viruddha_type:   'Kala Viruddha',
          warning_level:   'HIGH',
          specific_reason: rule.reason,
          what_can_happen: rule.effects || [],
          gap_hours:       null,
          gap_note:        rule.gap_note || '',
          analysis_layer:  'classical_viruddha'
        };
      }
    }
  }

  return null;
};

// ─── AYURVEDIC ATTRIBUTES VIA LLM ────────────────────────────────────────
const getAyurvedicAttributesViaLLM = async (food) => {
  const prompt = `You are an Ayurveda assistant.

Return only a JSON object with:
- guna (list of words like guru, laghu, snigdha, ruksha, ushna, sheeta)
- virya (ushna/sheeta/neutral)
- vipaka (madhura/amla/katu)
- dosha_effect (vata/pitta/kapha each increase/decrease/neutral)

Food: ${food}

Return only JSON.`;

  try {
    const response = await callLLM(prompt, { maxTokens: 250, temperature: 0 });
    const match = response.match(/\{[\s\S]*\}/);
    if (match) return JSON.parse(match[0]);
  } catch (e) {
    // fall through to default
  }

  return {
    guna:         ['laghu'],
    virya:        'neutral',
    vipaka:       'madhura',
    dosha_effect: { vata: 'neutral', pitta: 'neutral', kapha: 'neutral' }
  };
};

// ─── DOSHA IMPACT EXTRACTOR ───────────────────────────────────────────────
const extractDoshaImpact = (attrs1, attrs2, userDosha) => {
  if (!userDosha || !FALLBACK_DOSHA_SENSITIVITY[userDosha]) return null;

  const sensitivity = FALLBACK_DOSHA_SENSITIVITY[userDosha];
  let score = 0;

  const applyAttrs = (attrs) => {
    (attrs.guna || []).forEach((g) => {
      if (typeof sensitivity[g] === 'number') score += sensitivity[g];
    });
    if (sensitivity[attrs.virya]) score += sensitivity[attrs.virya];
  };

  applyAttrs(attrs1);
  applyAttrs(attrs2);

  let impact = 'Neutral';
  let note   = `This combination has a neutral impact on ${userDosha} dosha.`;

  if (score >= 3) {
    impact = 'Aggravating';
    note   = `This combination may increase ${userDosha} dosha. Consume mindfully and observe how you feel.`;
  } else if (score <= -2) {
    impact = 'Balancing';
    note   = `This combination may help balance ${userDosha} dosha.`;
  } else if (score === 2) {
    impact = 'Mildly Aggravating';
    note   = `This combination may mildly increase ${userDosha} dosha.`;
  }

  return { impact, note, score };
};

const nutritionSummary = (n, name) => {
  if (!n) return `No nutrition data found for ${name}.`;
  return (
    `${name}: Nutri-Score ${(n.nutriscore || 'unknown').toUpperCase()} (${n.health_label}), ` +
    `NOVA group ${n.nova_group || '?'}, ${n.calories || '?'} kcal, ` +
    `fat ${n.fat || '?'}g, sugar ${n.sugar || '?'}g per 100g.`
  );
};

const buildHealthObj = (n) => {
  if (!n) return null;
  return {
    nutriscore:   n.nutriscore,
    health_label: n.health_label,
    is_healthy:   n.is_healthy,
    calories:     n.calories,
    nova_group:   n.nova_group
  };
};

// ─── AI COMPATIBILITY CHECK ───────────────────────────────────────────────
const digestCompatibilityViaAI = async (food1, food2, nutrition1, nutrition2) => {
  let pdfContext = '';
  try {
    pdfContext = await getFoodCompatibilityContext();
  } catch (e) {
    console.warn('[RAG] Could not load PDF context, falling back to plain prompt:', e?.message);
  }

  const ragSection = pdfContext
    ? `KNOWLEDGE BASE (Ayurvedic reference):\n${pdfContext.slice(0, 3000)}\n\n`
    : '';

  const prompt = `You are a food compatibility expert for EatWisely Bro app.

${ragSection}NUTRITION DATA:
- ${nutritionSummary(nutrition1, food1)}
- ${nutritionSummary(nutrition2, food2)}

Assess whether "${food1}" and "${food2}" are suitable to eat together.

Assess based on:
- Digestive load when eaten together
- Potency contrast (cooling vs heating effects)
- Heaviness, oiliness, and processing level
- Common digestive responses (bloating, heaviness, acidity, discomfort)

Respond in this exact format:
Status: [Generally Not Recommended Together OR Generally Safe to Consume Together]
Explanation: <2-3 sentences, simple everyday language, no jargon>
WhatCanHappen: <comma-separated list of possible effects, or "None" if safe>
GapNote: <one sentence about timing or gap, or "No specific restriction" if safe>`;

  try {
    const response = await Promise.race([
      callLLM(prompt, { maxTokens: 400, temperature: 0 }),
      new Promise((_, reject) => setTimeout(() => reject(new Error('LLM timeout')), 8000))
    ]);

    const statusMatch      = response.match(/Status:\s*(.*)/i);
    const explanationMatch = response.match(/Explanation:\s*([^\n]+)/i);
    const effectsMatch     = response.match(/WhatCanHappen:\s*(.*)/i);
    const gapMatch         = response.match(/GapNote:\s*(.*)/i);

    const status      = statusMatch?.[1]?.trim()      ?? 'Generally Safe to Consume Together';
    const explanation = explanationMatch?.[1]?.trim() ?? 'No obvious digestive concerns identified.';
    const effectsRaw  = effectsMatch?.[1]?.trim()     ?? '';
    const gapNote     = gapMatch?.[1]?.trim()         ?? 'No specific restriction';

    const effects = (effectsRaw && effectsRaw.toLowerCase() !== 'none')
      ? effectsRaw.split(',').map(e => e.trim()).filter(Boolean)
      : [];

    return { status, explanation, effects, gapNote };
  } catch (err) {
    console.error('[COMPARE] AI unavailable:', err.message);
    return {
      status:      'Generally Safe to Consume Together',
      explanation: 'AI service is temporarily unavailable. Basic compatibility analysis returned.',
      effects:     [],
      gapNote:     'No specific restriction'
    };
  }
};

// ─── MAIN EXPORT ──────────────────────────────────────────────────────────
const analyzeCompatibility = async (food1, food2, userDosha, context) => {
  const classical = checkClassicalViruddha(food1, food2, context);

  if (classical) {
    const [food1Attrs, food2Attrs, nutrition1, nutrition2] = await Promise.all([
      getAyurvedicAttributesViaLLM(food1),
      getAyurvedicAttributesViaLLM(food2),
      getFoodHealthData(food1),
      getFoodHealthData(food2)
    ]);

    const doshaImpact       = userDosha ? extractDoshaImpact(food1Attrs, food2Attrs, userDosha) : null;
    const simpleExplanation = classical.specific_reason || 'This combination may be difficult to digest together.';

    return {
      ...classical,
      food1,
      food2,
      safe_to_consume:    false,
      safety_level:       'Generally Not Recommended Together',
      simple_status:      'Generally Not Recommended Together',
      simple_explanation: simpleExplanation,
      ayurvedic_note:     `According to classical Ayurveda, this food combination is considered Viruddha Ahara (${classical.viruddha_type}). ${simpleExplanation} Such combinations disturb digestion (Agni) and may lead to toxin formation (Ama) over time.`,
      dosha_impact:       doshaImpact,
      food1_attributes:   food1Attrs,
      food2_attributes:   food2Attrs,
      food1_health:       buildHealthObj(nutrition1),
      food2_health:       buildHealthObj(nutrition2)
    };
  }

  const [food1Attrs, food2Attrs, nutrition1, nutrition2] = await Promise.all([
    getAyurvedicAttributesViaLLM(food1),
    getAyurvedicAttributesViaLLM(food2),
    getFoodHealthData(food1),
    getFoodHealthData(food2)
  ]);

  const { status, explanation, effects, gapNote } =
    await digestCompatibilityViaAI(food1, food2, nutrition1, nutrition2);

  const safe        = status === 'Generally Safe to Consume Together';
  const doshaImpact = userDosha ? extractDoshaImpact(food1Attrs, food2Attrs, userDosha) : null;

  return {
    status,
    reason:              `No classical Viruddha Ahara found. ${explanation}`,
    simple_status:       status,
    simple_explanation:  explanation,
    viruddha_type:       null,
    warning_level:       safe ? 'LOW' : 'MEDIUM',
    ayurvedic_note:      `This combination does not correspond to classical Viruddha Ahara. ${explanation}`,
    food1,
    food2,
    safe_to_consume:     safe,
    safety_level:        status,
    compatibility_score: safe ? 85 : 45,
    time_gap:            safe ? 'No waiting time required' : 'Consider consuming separately or in smaller quantities',
    effects:             safe ? [] : effects,
    what_can_happen:     safe ? [] : effects,
    gap_note:            safe ? 'No specific restriction.' : gapNote,
    gap_hours:           safe ? 0 : null,
    recommendations:     explanation,
    analysis_layer:      'ai_digestive_assessment_rag',
    food1_attributes:    food1Attrs,
    food2_attributes:    food2Attrs,
    dosha_impact:        doshaImpact,
    food1_health:        buildHealthObj(nutrition1),
    food2_health:        buildHealthObj(nutrition2)
  };
};

export { analyzeCompatibility };