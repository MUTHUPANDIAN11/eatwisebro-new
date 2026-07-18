import { callLLM } from './llm.js';
import { getDidYouKnowContext } from './ragLoader.js';

const FALLBACK_FOOD_FACTS = [
  "Cumin seeds (Jeera) are traditionally used to help reduce bloating and aid digestion after a heavy meal.",
  "Drinking warm water with lemon in the morning helps flush out toxins and kickstart digestion.",
  "Cardamom is a natural breath freshener and also helps reduce acidity.",
  "According to Ayurveda, heating honey destroys its beneficial properties; it is best consumed raw.",
  "Black pepper helps the body absorb curcumin, the active compound found in turmeric.",
  "Fennel seeds (Saunf) have a cooling effect and help settle the stomach after spicy food.",
  "Asafoetida (Hing) is commonly added to lentil dishes to reduce gas and make them easier to digest.",
  "Coriander seeds are known for their cooling properties and can help manage excess body heat.",
  "Chewing on a small piece of fresh ginger with salt before a meal can stimulate appetite.",
  "Cloves are traditionally used to relieve tooth pain and support oral hygiene.",
  "Cinnamon is a warming spice that helps support healthy blood sugar levels.",
  "Saffron is considered a mood booster and is often added to milk for better sleep.",
  "Fenugreek seeds (Methi) are bitter but are excellent for digestion and sugar balance.",
  "Mint leaves have a calming effect on the stomach and can help relieve nausea.",
  "Rock salt (Sendha Namak) is considered lighter and better for digestion than common table salt.",
  "Nutmeg is a natural sedative and a pinch in warm milk can help induce sleep.",
  "Carom seeds (Ajwain) are a classic home remedy for settling an upset stomach.",
  "Tulsi leaves are traditionally chewed to support immunity and respiratory health.",
  "Curry leaves are rich in iron and support healthy hair and digestion.",
  "Mustard seeds provide a warming energy to the body, making them great for winter dishes.",
  "Eating while distracted, like watching TV, can lead to overeating and poor digestion.",
  "Ayurveda suggests filling the stomach one-third with food, one-third with liquid, and leaving one-third empty.",
  "Sitting cross-legged (Sukhasana) while eating naturally aids the digestion process.",
  "Taking a short, slow walk (100 steps) after a meal helps food settle comfortably.",
  "Eating in a calm, peaceful environment helps your body focus energy on digestion.",
  "Constant snacking prevents the digestive fire from fully processing the previous meal.",
  "Burping is a natural signal from the body that you have eaten enough.",
  "Eating with your hands connects your sense of touch to the food, preparing the stomach for digestion.",
  "A regular routine of waking up and sleeping helps regulate bowel movements.",
  "Avoid drinking large amounts of cold water during meals, as it can dampen digestive fire.",
  "Taking a few deep breaths before eating can switch the body from 'stress mode' to 'digest mode.'",
  "Lunch is often recommended as the heaviest meal because digestion is strongest at noon.",
  "Dinner should ideally be light and eaten at least 2–3 hours before bedtime.",
  "Expressing gratitude for your food can improve your relationship with eating.",
  "Reheating food multiple times can reduce its nutritional value and make it harder to digest.",
  "Eating locally grown food ensures you are in sync with the environment and season.",
  "Leftovers older than 24 hours are considered heavy and harder to digest in Ayurveda.",
  "Rushing through a meal can cause you to swallow air, leading to bloating.",
  "Sipping warm water throughout the day keeps the digestive tract hydrated and clean.",
  "Consistently skipping breakfast can aggravate Vata dosha and cause restlessness.",
  "Moong Dal is one of the easiest lentils to digest and balances all three doshas.",
  "Khichdi is considered the ultimate comfort food because it gives the digestive system a rest.",
  "Buttermilk (Chaas) with spices is a probiotic drink that cools the body and aids digestion.",
  "Amla (Indian Gooseberry) is one of the richest natural sources of Vitamin C.",
  "Cow's ghee is believed to improve memory and lubricate the body's tissues.",
  "Sweet potatoes are grounding and excellent for balancing Vata energy.",
  "Bitter gourd (Karela), though bitter, is excellent for cleansing the blood.",
  "Bottle gourd (Lauki) is cooling, hydrating, and very easy on the stomach.",
  "Almonds provide sustained energy, especially when soaked and peeled.",
  "Dates are a natural energy booster and are high in fiber and iron.",
  "Jaggery is a traditional digestive aid often eaten in small amounts after meals.",
  "Coconut water is nature's electrolyte drink and instantly cools the body.",
  "Papaya contains natural enzymes that help break down proteins and support digestion.",
  "Ragi (Finger Millet) is rich in calcium and is very grounding for the body.",
  "Sesame seeds are warming and are often eaten in winter to generate body heat.",
  "Raisins soaked in water overnight can help relieve constipation.",
  "Makhanas (Fox Nuts) are a light, crunchy snack that is easy to digest.",
  "Fresh seasonal leafy greens provide essential minerals and help detoxify the body.",
  "Watermelon is hydrating but should be eaten alone to prevent digestive fermentation.",
  "Desi corn is fiber-rich but can be drying; it is best eaten with a little ghee or butter.",
  "In summer, cooling foods like cucumber and mint help keep Pitta dosha in balance.",
  "In winter, warming foods like soups and stews help keep Vata dosha grounded.",
  "In spring, lighter and spicy foods help clear out accumulated Kapha heaviness.",
  "People with a Vata (air) constitution benefit from warm, oily, and cooked foods.",
  "People with a Pitta (fire) constitution should avoid excessively spicy or sour foods.",
  "People with a Kapha (earth) constitution benefit from light, dry, and warm foods.",
  "Dry skin and cracking joints can be a sign that you need more healthy fats in your diet.",
  "Acid reflux or heartburn may indicate that you have eaten too many heating foods.",
  "Feeling heavy and sluggish after eating may mean the meal was too rich for your body type.",
  "Drinking water from a copper vessel is traditional for supporting immunity and digestion.",
  "Scraping the tongue in the morning removes toxins (Ama) accumulated overnight.",
  "Oil pulling (swishing oil in the mouth) is a traditional practice for oral health.",
  "Abhyanga (self-massage with oil) before a bath helps calm the nervous system.",
  "Sleeping during the late afternoon is generally discouraged as it increases sluggishness.",
  "Eating sour fruits with milk is considered an incompatible combination in Ayurveda.",
  "Fish and milk are traditionally avoided together as they may disturb digestion.",
  "Equal parts of Ghee and Honey are considered a difficult combination for the body to process.",
  "Cold milk can increase mucus, while warm turmeric milk supports healing.",
  "Raw salads are best eaten at lunch when digestion is strong, rather than at dinner.",
  "The gut is often called the 'second brain' because digestion affects your mood.",
  "Your body repairs itself most actively while you are in deep sleep.",
  "Hunger is the body's signal that the previous meal has been fully digested.",
  "Excessive salt intake can lead to water retention and increase blood pressure.",
  "Natural sugar from fruit comes with fiber, which slows down sugar absorption.",
  "Dark leafy greens are best eaten cooked to make their nutrients easier to absorb.",
  "Laughing helps reduce stress hormones and relaxes the muscles, indirectly aiding digestion.",
  "Sunlight provides Vitamin D, which is essential for bone health and immunity.",
  "Probiotics found in curd and pickles support the healthy bacteria in your gut.",
  "Highly processed foods often lack the 'Prana' (life force) found in fresh foods.",
  "Your skin is the largest organ and often reflects the health of your digestion.",
  "Listening to your body's unique hunger cues is the best diet plan you can follow.",
  "Cooking in clay pots (earthenware) adds a unique flavor and helps neutralize acidity in food.",
  "Tempering spices (Tadka/Chhonk) in hot oil releases their essential oils and deepens flavor.",
  "Fermenting batter for Idli and Dosa naturally increases its vitamin B content and digestibility.",
  "Homemade pickles (Achar) are a traditional source of probiotics that support gut health.",
  "Gulkand (rose petal jam) is a traditional cooling remedy often used in summer.",
  "Sattu (roasted gram flour) is a cooling superfood known for providing instant energy in heat.",
  "Using ghee for high-heat cooking is safer than many oils because it has a high smoke point.",
  "Freshly ground spices retain their therapeutic oils better than pre-packaged powders.",
  "Kokum is a cooling fruit used in coastal curries to prevent acidity and add tanginess.",
  "Pomegranate is considered one of the best fruits for balancing Pitta and building blood health.",
  "Okra (Bhindi) contains a slimy substance called mucilage that is soothing for the gut.",
  "Jowar (Sorghum) is a gluten-free grain that is cooling and easier to digest than wheat.",
  "Bajra (Pearl Millet) is a warming grain, making it an excellent staple for winter diets.",
  "Black chickpeas (Kala Chana) are high in protein and fiber, providing long-lasting energy.",
  "Spinach is rich in iron, but adding a squeeze of lemon helps your body absorb it better."
];

const isValidFact = (fact) => {
  if (!fact || typeof fact !== 'string') return false;
  const trimmed = fact.trim();
  const words = trimmed.split(/\s+/);
  if (words.length < 6) return false;
  if (trimmed.length > 250) return false;

  const sentences = trimmed.split(/[.!?]+/).filter(Boolean);
  if (sentences.length === 0 || sentences.length > 2) return false;

  const lower = trimmed.toLowerCase();
  const absolutes = ['always', 'never', 'guarantee', 'must', 'will definitely', 'will certainly', 'absolutely'];
  if (absolutes.some((a) => lower.includes(a))) return false;

  const medicalTerms = [
    'cure', 'heal', 'treat', 'prevent', 'diagnose', 'disease', 'illness', 'cancer', 'diabetes',
    'heart disease', 'blood pressure', 'cholesterol', 'medicine', 'medication', 'consult your doctor',
    'medical advice', 'doctor', 'physician', 'emergency', 'seek medical', 'call your doctor'
  ];
  if (medicalTerms.some((t) => lower.includes(t))) return false;

  const fearTerms = [
    'dangerous', 'deadly', 'fatal', 'toxic', 'poisonous', 'kill', 'death', 'die', 'suffer',
    'severe', 'warning', 'caution', 'beware', 'scary', 'frightening', 'alarming'
  ];
  if (fearTerms.some((t) => lower.includes(t))) return false;

  return true;
};

const getFoodFact = async () => {
  let pdfContext = '';
  try {
    pdfContext = await getDidYouKnowContext();
  } catch (e) {
    console.warn('[RAG] Could not load Did You Know PDF context:', e?.message);
  }

  const ragSection = pdfContext
    ? `KNOWLEDGE BASE (from our approved content guide):\n${pdfContext.slice(0, 3000)}\n\nUsing themes and examples from the above knowledge base,`
    : 'Based on Ayurvedic food wisdom,';

  const prompt = `You are a food knowledge assistant for EatWisely Bro app.

${ragSection} generate ONE interesting "Did You Know?" fact for today.

Rules:
- 1-2 sentences only
- Simple everyday language (no academic or medical terms)
- Focus on Indian food, Ayurveda, digestion, or food wisdom
- No medical claims
- No words like "always", "never", "cures", "treats", "prevents disease"
- Should feel surprising or useful to a general Indian audience

Output only the fact text. No quotes, no labels, nothing else.`;

  try {
    const aiFactRaw = await callLLM(prompt, { maxTokens: 120, temperature: 0.7 });

    if (aiFactRaw && typeof aiFactRaw === 'string') {
      let aiFact = aiFactRaw.trim();
      aiFact = aiFact.replace(/^\s*"|"\s*$/g, '');
      aiFact = aiFact.replace(/^\s*'|'\s*$/g, '');
      aiFact = aiFact.replace(/^did you know[?:,\-\s]*/i, '').trim();

      if (isValidFact(aiFact)) {
        return { fact: aiFact, source: 'ai_rag' };
      }

      console.warn('[RAG] AI fact failed validation, using fallback.');
    }
  } catch (e) {
    console.warn('[RAG] AI fact generation failed:', e?.message);
  }

  const today = new Date();
  const dayOfYear = Math.floor(
    (today - new Date(today.getFullYear(), 0, 0)) / 86400000
  );
  const fallback = FALLBACK_FOOD_FACTS[dayOfYear % FALLBACK_FOOD_FACTS.length];
  return { fact: fallback, source: 'fallback' };
};

export { getFoodFact, isValidFact, FALLBACK_FOOD_FACTS };