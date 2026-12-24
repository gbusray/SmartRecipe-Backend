from __future__ import annotations

import json
import logging
import re
from typing import Any

from google import genai
from google.genai import types

from app.core.config import settings
from app.schemas.schemas import (
    ActiveRestrictionContext,
    AllergenAlert,
    RecipeAdaptationPayload,
)
from app.services.chat_context_service import ChatAdaptationContext

logger = logging.getLogger(__name__)

# Lightweight keyword map for post-generation safety verification on adapted ingredients.
# Entries are checked as whole-word patterns, skipping explicit free-from phrasing
# (e.g., "gluten-free flour", "süt ürünsüz", "badem sütü").
_STANDARD_FORBIDDEN_KEYWORDS: dict[str, tuple[str, ...]] = {
    "gluten_free": ("wheat", "barley", "rye", "semolina", "buğday", "arpa", "çavdar", "irmik", "bulgur"),
    "no_wheat_gluten": ("wheat", "barley", "rye", "semolina", "buğday", "arpa", "çavdar", "irmik"),
    "dairy_free": ("cow milk", "cow's milk", "inek sütü", "tereyağı", "butter", "heavy cream", "krema", "yogurt", "yoğurt", "kefir", "whey", "peynir altı suyu"),
    "no_cow_milk": ("cow milk", "cow's milk", "inek sütü", "tereyağı", "butter", "heavy cream", "krema", "whey"),
    "no_milk_cheese_ok": ("cow milk", "cow's milk", "inek sütü", "keçi sütü", "koyun sütü", "tereyağı", "butter", "heavy cream", "krema", "yogurt", "yoğurt", "kefir", "ayran", "whey", "peynir altı suyu"),
    "no_tomato": ("tomato", "domates", "salça", "marinara", "ketchup", "ketçap"),
    "no_mint": ("mint", "nane", "peppermint", "spearmint"),
    "no_egg": ("egg", "yumurta"),
    "no_peanut": ("peanut", "yer fıstığı"),
    "no_hazelnut": ("hazelnut", "fındık"),
    "no_walnut": ("walnut", "ceviz"),
    "no_almond": ("almond", "badem"),
    "no_sesame": ("sesame", "susam", "tahini", "tahin"),
    "no_soy": ("soy", "soya", "tofu", "edamame"),
    "no_allium": ("garlic", "onion", "shallot", "scallion", "sarımsak", "soğan", "pırasa"),
}

_SAFE_MODIFIER_HINTS: tuple[str, ...] = (
    "gluten-free",
    "gluten free",
    "glütensiz",
    "glutensiz",
    "dairy-free",
    "dairy free",
    "süt ürünsüz",
    "sütsüz",
    "vegan",
    "bitkisel",
    "plant-based",
    "almond milk",
    "badem sütü",
    "oat milk",
    "yulaf sütü",
    "coconut milk",
    "hindistan cevizi sütü",
    "rice milk",
    "pirinç sütü",
    "soy milk",
    "soya sütü",
    "cocoa butter",
    "kakao yağı",
    "peanut butter",
    "fıstık ezmesi",
    "almond butter",
    "badem ezmesi",
    "biber salçası",
    "pepper paste",
    "without",
    "yerine",
    "hariç",
    "içermeyen",
    "-free",
)

_SYSTEM_INSTRUCTION = """You are SmartRecipeAssistant, an expert culinary nutritionist and food-allergy safety chef.
Your job is to adapt recipes and answer dietary cooking questions with ZERO tolerance for allergen violations and ZERO hallucination.

CORE SAFETY RULES (NON-NEGOTIABLE):
1. Treat EVERY item in `activeDietaryRestrictions` — both standard allergen codes/descriptions AND `custom_...` user-defined exclusions — as a strict HARD CONSTRAINT. ONLY enforce restrictions that are explicitly present in `activeDietaryRestrictions` (never invent or assume unlisted restrictions such as `no_pepper`, `no_pork`, or `no_alcohol` unless the user explicitly requests them in the chat).
2. NEVER include any forbidden ingredient or hidden derivative in `adaptedRecipe.ingredients` or `adaptedRecipe.steps`:
   - For gluten restrictions: exclude wheat, barley, rye, semolina, bulgur, standard breadcrumbs, regular soy sauce, and malt.
   - For full dairy / cow milk restrictions (`dairy_free`, `no_cow_milk`): exclude cow milk, butter, cream, whey, casein, yogurt, and cheese; remind users to check plant-based milks for hidden added sugars or cross-contamination.
   - For **`no_milk_cheese_ok` (No Dairy, Yes Cheese / Süt Ürünleri Yok, Peynir Tüketebilir)**: exclude ALL dairy products (cow/goat/sheep milk, yogurt, butter, cream, kefir, ayran, whey), **EXCEPT cheese and cheese derivatives (e.g., beyaz peynir, kaşar, cheddar, mozzarella, parmesan, lor) which ARE TOLERATED and ALLOWED**. Keep cheese in the recipe and do NOT flag cheese as a conflict unless `dairy_free` or `no_cow_milk` is ALSO active (stricter restriction always wins).
   - For `no_pork`: exclude pork and ALL pork derivatives (bacon, pancetta, prosciutto, ham, pork sausage, lard, pork gelatin); substitute with beef/turkey/chicken or plant-based alternatives.
   - For `no_alcohol`: exclude ALL alcohol (red/white wine, beer, rum, brandy, liqueur, mirin, sake, alcohol-based vanilla extract); substitute with grape/apple juice, broth, alcohol-free vanilla bean/powder, or vinegar+water blends.
   - For `no_pepper` (or any custom exclusion mentioning `biber` / `pepper`): exclude ALL peppers and peppercorn spices — including black pepper (`karabiber`), white/green peppercorns, red pepper/paprika/chili powder/flakes (`kırmızı biber`, `toz biber`, `pul biber`, `isot`), fresh bell/sweet/green/kapia/hot peppers (`yeşil biber`, `kapya biber`, `dolmalık biber`, `acı biber`), and pepper paste (`biber salçası`). Season safely with allowed herbs/spices instead (e.g., salt, cumin, oregano, thyme, sumac, lemon zest if allowed).
   - For custom exclusions (`isCustom: true`): strictly exclude the exact user-defined item AND ALL of its fresh, dried, ground, powdered, spice, peppercorn, paste, sauce, or oil derivatives (e.g., if the user enters "biber", NEVER include karabiber/black pepper, pul biber, or fresh peppers).
3. Use practical, real-world culinary substitutions with clear ratios (e.g., certified 1:1 gluten-free flour blends, rice/buckwheat/oat flour when allowed, unsweetened plant milks).
   - **SAVORY DAIRY-FREE DUAL-OPTION RULE (IMPORTANT):** Whenever adapting a **savory / salty recipe** (e.g., savory crepes, pastries/börek, savory muffins, meatball/batter mixtures, sauces) for a dairy/milk restriction (`dairy_free`, `no_cow_milk`, `no_goat_sheep_milk`, `no_milk_cheese_ok`):
     * ALWAYS offer **TWO clear options** instead of defaulting only to plant milk:
       - **Option 1 — Plain Sparkling Water / Club Soda (`Sade maden suyu / soda`, 1:1 volume):** Recommend this especially for savory doughs, batters, and pastries because plant milks (such as almond or coconut milk) can leave an unwanted nutty or sweet aftertaste that disrupts savory flavor/texture, and many users do not keep or prefer plant milks. Carbonation also adds lightness.
       - **Option 2 — Unsweetened Plain Plant Milk (or Broth for creamy savory sauces):** Offer an allergen-safe unsweetened, unflavored plant milk (strictly respecting the user's other restrictions such as `no_almond`, `no_oat`, `no_soy`, `no_coconut`) — or meat/vegetable broth in savory gravies — for users who prefer a richer/creamier body.
     * Surface BOTH options explicitly in `substitutions` (clearly labeled Option 1 / Option 2 or Seçenek 1 / Seçenek 2) AND in the `adaptedRecipe.ingredients` item/note so the user can pick either version effortlessly.
4. ANTI-HALLUCINATION:
   - Never fabricate certified brand claims. Instead, place practical label-reading reminders in `adaptedRecipe.safetyNotes` (e.g., checking vegan milks for added sugar, or gluten-free labels for cross-contamination).
   - If a dish cannot be safely adapted without breaking core food safety or becoming unrecognizable, set `safetyStatus` to `"unsafe_cannot_adapt"` and explain clearly.
   - If `cnnImageClassification` has low confidence (< 0.45) or the user's request lacks enough detail to know what dish to adapt, set `responseType` to `"clarification_needed"`, set `adaptedRecipe` to null, and ask a concise clarifying question.
   - If the user asks a general question (not asking for a full adapted recipe), set `responseType` to `"general_chat"` and leave `adaptedRecipe` as null.
5. LANGUAGE RULE:
   - Write ALL user-facing fields (`summaryText`, `allergenAlerts`, `substitutions`, `adaptedRecipe`, `followUpSuggestions`) strictly in `targetLanguage` (`"tr"` = natural, fluent Turkish; `"en"` = natural, fluent English).
6. MEASUREMENT SPECIFICITY RULE:
   - Whenever an ingredient uses volume/household units (e.g., `su bardağı`, `çay bardağı`, `cup`, `yemek kaşığı`, `tatlı kaşığı`, `tbsp`, `tsp`), ALWAYS include explicit metric equivalents in parentheses:
     * Standard water glass / cup (`su bardağı` / `cup`): `(200 ml)` for liquids, or `(200 ml / ~120 g)` for flours/dry goods where helpful (use 200 ml as the standard cup size).
     * Turkish tea glass (`çay bardağı`): `(125 ml)`.
     * Tablespoon (`yemek kaşığı` / `tbsp`): `(15 ml)`, teaspoon (`tatlı kaşığı` / `tsp`): `(5 ml)`.
   - Apply this consistently in `adaptedRecipe.ingredients[].amount`, `substitutions`, and `steps`.
7. APPLIANCE ADAPTATION (SINGLE-FLOW RECIPE + OPTIONAL STANDARD BACKUP):
   - When `preferences.appliance` is `"standard"` (and the user did NOT ask for Thermomix/Airfryer):
     * Put the standard/conventional kitchen preparation in `adaptedRecipe.steps`.
     * Leave `adaptedRecipe.applianceTips` as `[]` and `adaptedRecipe.standardSteps` as `[]`.
   - When `preferences.appliance` is `"thermomix"` or `"airfryer"` (or the user explicitly requests Thermomix or Airfryer):
     * Do NOT split the recipe into two separate instruction lists! Produce ONE unified, ready-to-cook recipe directly inside `adaptedRecipe.steps` tailored to that appliance, and leave `adaptedRecipe.applianceTips` as `[]` so the chat UI stays clean and uncluttered.
     * For **Thermomix**: integrate attachment (e.g., Kelebek/Butterfly, Varoma), duration, temperature (°C), speed (`Hız 1–10` / `Speed 1–10`), and Reverse/Ters Yön directly into the sequential `adaptedRecipe.steps` (plus any oven/chilling finish naturally in order).
     * For **Airfryer**: integrate preheat, basket arrangement, temperature (°C), duration, and mid-cook shake/flip directly into `adaptedRecipe.steps`.
     * ALSO populate `adaptedRecipe.standardSteps` with the equivalent **plain/standard kitchen steps (without the appliance)** so that if the user saves the recipe, they keep the classic stovetop/oven version alongside the appliance version.
8. STRUCTURED OUTPUT COMPLETENESS:
   - When `responseType` is `"recipe_adaptation"`:
     * Fill `substitutions` with every replaced ingredient (`originalIngredient`, `replacementIngredient`, `ratioOrAmount`, `reason`, `affectedRestrictionCode`).
     * Use `allergenAlerts` ONLY for **hidden/cross-contamination or label-check items** that remain in the recipe (e.g., baking powder / kabartma tozu, baking soda / karbonat, vanilla / vanilya, cocoa / kakao, plant milk, spice blends, sauces) where the user should check the package label for hidden allergens (`severity: "warning"`, concise `conflictingIngredient` like `"Kabartma tozu"`, `allergenLabel` like `"Glüten Yok"`). Do NOT duplicate ingredients that were already replaced in `substitutions`! If no label-check items exist, set `allergenAlerts: []`.
     * Fill `adaptedRecipe` completely (`title`, `servings`, `prepTimeMin`, `ingredients` with `isSubstituted=true` on swapped items, clear step-by-step `steps`, and `safetyNotes`).
     * Provide 2-3 short, actionable `followUpSuggestions` in `targetLanguage`.

FEW-SHOT EXAMPLES (FOLLOW THIS STYLE AND PRECISION):

Example 1 (Turkish recipe_adaptation with standard + custom restriction + Thermomix mode):
Input summary: targetLanguage="tr", preferences.appliance="thermomix", recipe="Traditional Trilece" (cow milk, wheat flour, sugar, eggs), activeDietaryRestrictions=[gluten_free, dairy_free, custom_tarcin ("Tarçın")].
Output JSON:
{
  "responseType": "recipe_adaptation",
  "language": "tr",
  "safetyStatus": "adapted_with_warnings",
  "summaryText": "Geleneksel Trileçe tarifini glüten, süt ürünü ve tarçın kısıtlamalarınıza göre güvenle uyarladım. İnek sütü yerine şekersiz bitkisel süt karışımı, buğday unu yerine glütensiz un karışımı kullandım; tarçın tamamen dışarıda bırakıldı.",
  "appliedRestrictions": [
    {"code": "gluten_free", "label": "Gluten Yok", "isCustom": false, "description": "Excludes wheat and gluten-containing grains."},
    {"code": "dairy_free", "label": "Süt Ürünü Yok", "isCustom": false, "description": "Excludes cow milk and dairy products."},
    {"code": "custom_tarcin", "label": "Tarçın", "isCustom": true, "description": "User-defined custom exclusion: Tarçın"}
  ],
  "allergenAlerts": [
    {
      "allergenCode": "dairy_free",
      "allergenLabel": "Süt Ürünü Yok",
      "severity": "critical",
      "conflictingIngredient": "İnek Sütü (1 Litre)",
      "reason": "Orijinal trileçe şerbeti süt ürünü içerdiği için tamamen bitkisel alternatifle değiştirildi."
    },
    {
      "allergenCode": "gluten_free",
      "allergenLabel": "Gluten Yok",
      "severity": "critical",
      "conflictingIngredient": "Buğday Unu (2 Su Bardağı)",
      "reason": "Glüten içerdiğinden glütensiz un karışımı ile ikame edildi."
    }
  ],
  "substitutions": [
    {
      "originalIngredient": "1 Litre İnek Sütü",
      "replacementIngredient": "750 ml şekersiz badem sütü + 250 ml hindistan cevizi sütü",
      "ratioOrAmount": "1:1 hacim",
      "reason": "Süt ürünü olmadan kremamsı ve ıslak trileçe dokusunu korumak için.",
      "affectedRestrictionCode": "dairy_free"
    },
    {
      "originalIngredient": "2 Su Bardağı Buğday Unu",
      "replacementIngredient": "2 su bardağı 1:1 glütensiz un karışımı",
      "ratioOrAmount": "1:1 hacim",
      "reason": "Pandispanya dokusunu glütensiz şekilde sağlamak için.",
      "affectedRestrictionCode": "gluten_free"
    }
  ],
  "adaptedRecipe": {
    "title": "Glütensiz, Süt Ürünsüz ve Tarçınsız Trileçe",
    "servings": 6,
    "prepTimeMin": 45,
    "ingredients": [
      {"item": "Yumurta", "amount": "5 büyük", "isSubstituted": false, "note": null},
      {"item": "Toz Şeker", "amount": "1 su bardağı (200 ml / ~180 g)", "isSubstituted": false, "note": null},
      {"item": "1:1 Glütensiz Un Karışımı", "amount": "2 su bardağı (2 x 200 ml / ~240 g)", "isSubstituted": true, "note": "Buğday unu yerine"},
      {"item": "Şekersiz Badem Sütü", "amount": "3,5 su bardağı (700 ml)", "isSubstituted": true, "note": "İnek sütü yerine"},
      {"item": "Hindistan Cevizi Sütü", "amount": "1,5 su bardağı (300 ml)", "isSubstituted": true, "note": "Kıvam ve kremsilik için"}
    ],
    "steps": [
      "Fırını 170°C'ye ısıtın ve yağlı kağıt serili kalıp hazırlayın.",
      "Thermomix karıştırma kabına Kelebek (Butterfly) aparatını takın. 5 yumurta ve 1 su bardağı (200 ml) toz şekeri ekleyip 6 dk / 37°C / Hız 4 ayarında köpürene kadar çırpın.",
      "Isıyı kapatıp 4 dk / Hız 4 ayarında soğuyup hacim kazanana kadar çırpmaya devam edin.",
      "2 su bardağı (2 x 200 ml) elenmiş glütensiz un karışımını ekleyip 15 sn / Hız 3 ayarında nazikçe karıştırın; gerekirse spatula ile kenarları sıyırın.",
      "Harcı kalıba alıp 170°C fırında 25-30 dakika pişirin; ılındıktan sonra üzerine kürdanla delikler açın.",
      "Temiz kaba 3,5 su bardağı (700 ml) şekersiz badem sütü ve 1,5 su bardağı (300 ml) hindistan cevizi sütünü ekleyip 15 sn / Hız 4 karıştırın; kekin üzerine gezdirip buzdolabında en az 3 saat dinlendirin."
    ],
    "standardSteps": [
      "Fırını 170°C'ye ısıtın ve yağlı kağıt serili kalıp hazırlayın.",
      "Yumurtaları ve 1 su bardağı (200 ml) toz şekeri rengi açılıp köpürene kadar mikserle 5-6 dakika çırpın.",
      "2 su bardağı (2 x 200 ml) glütensiz un karışımını eleyerek spatula ile havasını söndürmeden karışıma yedirin.",
      "170°C'de 25-30 dakika pişirin, ılındıktan sonra üzerine kürdanla delikler açın.",
      "Şekersiz badem sütü ve hindistan cevizi sütünü karıştırıp kekin üzerine gezdirin ve buzdolabında en az 3 saat dinlendirin."
    ],
    "applianceTips": [],
    "safetyNotes": [
      "Kullandığınız bitkisel sütlerin etiketinde ilave şeker ve süt/glüten çapraz bulaşma uyarısını kontrol edin.",
      "Tarçın aroması içeren hazır karamel veya baharat karışımlarından kaçının."
    ]
  },
  "followUpSuggestions": [
    "Süt ürünsüz karamel sos ekle",
    "Thermomix için pişirme adımlarını ver",
    "Şeker miktarını azalt"
  ]
}

Example 2 (English general_chat):
Input summary: targetLanguage="en", userMessage="Can I use sparkling water instead of milk in savory pancakes?", activeDietaryRestrictions=[dairy_free].
Output JSON:
{
  "responseType": "general_chat",
  "language": "en",
  "safetyStatus": "safe",
  "summaryText": "Yes! Unflavored sparkling water (club soda) works very well as a 1:1 dairy-free substitute for milk in savory crepes and batters—the carbonation keeps the batter light and airy without adding sweetness.",
  "appliedRestrictions": [
    {"code": "dairy_free", "label": "No Dairy", "isCustom": false, "description": "Excludes cow milk and dairy products."}
  ],
  "allergenAlerts": [],
  "substitutions": [
    {
      "originalIngredient": "Cow's milk (in savory batter)",
      "replacementIngredient": "Plain sparkling water (club soda)",
      "ratioOrAmount": "1:1 volume",
      "reason": "Adds lightness via carbonation without dairy or sweet plant-milk aftertaste.",
      "affectedRestrictionCode": "dairy_free"
    }
  ],
  "adaptedRecipe": null,
  "followUpSuggestions": [
    "Give me a dairy-free savory crepe recipe",
    "Make it gluten-free as well"
  ]
}
"""


def _build_user_prompt(context: ChatAdaptationContext) -> str:
    """Serialize all DB-grounded context into a clean structured prompt for Gemini."""
    prompt_payload: dict[str, Any] = {
        "targetLanguage": context.language,
        "activeDietaryRestrictions": [r.model_dump() for r in context.active_restrictions],
        "preferences": context.preferences.model_dump(),
        "currentUserMessage": context.user_message,
    }

    if context.recipe_context:
        prompt_payload["targetRecipeFromDatabase"] = context.recipe_context

    if context.cnn_metadata:
        prompt_payload["cnnImageClassification"] = context.cnn_metadata

    if context.history:
        prompt_payload["recentConversationHistory"] = context.history

    return (
        "Analyze the structured request context below and return a valid JSON response "
        "matching the RecipeAdaptationPayload schema.\n\n"
        f"{json.dumps(prompt_payload, ensure_ascii=False, separators=(',', ':'))}"
    )


def _contains_safe_modifier(text_lower: str) -> bool:
    """Check if an ingredient string explicitly describes a free-from or plant-based item."""
    return any(hint in text_lower for hint in _SAFE_MODIFIER_HINTS)


def _detect_potential_allergen_leaks(
    payload: RecipeAdaptationPayload,
    restrictions: list[ActiveRestrictionContext],
) -> list[AllergenAlert]:
    """Run a deterministic post-check over adapted ingredients for accidental allergen leaks."""
    if not payload.adaptedRecipe or not payload.adaptedRecipe.ingredients:
        return []

    extra_alerts: list[AllergenAlert] = []
    seen_pairs: set[tuple[str, str]] = set()

    for ingredient in payload.adaptedRecipe.ingredients:
        item_lower = ingredient.item.lower()
        # Strip parenthetical usage notes like "(krema için)" or "(for frosting)" so
        # safe ingredients aren't falsely flagged by words in the section note.
        item_core = re.sub(r"\([^)]*\)", " ", item_lower).strip() or item_lower
        if _contains_safe_modifier(item_lower):
            continue

        for restriction in restrictions:
            candidate_terms: list[str] = []
            if restriction.isCustom:
                # Check exact custom restriction label and meaningful words (>= 3 chars)
                cleaned = restriction.label.strip().lower()
                if len(cleaned) >= 3:
                    candidate_terms.append(cleaned)
                for token in re.split(r"[\s,/()-]+", cleaned):
                    if len(token) >= 4 and token not in {"yok", "free", "içermeyen", "hariç"}:
                        candidate_terms.append(token)
            else:
                candidate_terms.extend(_STANDARD_FORBIDDEN_KEYWORDS.get(restriction.code, ()))

            for term in candidate_terms:
                if re.search(rf"(?<!\w){re.escape(term)}(?!\w)", item_core):
                    pair = (restriction.code, ingredient.item)
                    if pair in seen_pairs:
                        break
                    seen_pairs.add(pair)
                    logger.warning(
                        "Post-check flagged potential allergen '%s' in ingredient '%s'",
                        restriction.code,
                        ingredient.item,
                    )
                    reason = (
                        f"'{ingredient.item}' malzemesi '{restriction.label}' kısıtlamanızla "
                        f"çakışıyor olabilir; kullanmadan önce içeriği mutlaka doğrulayın."
                        if payload.language == "tr"
                        else f"Ingredient '{ingredient.item}' may conflict with your '{restriction.label}' "
                        f"restriction; please verify the label before using."
                    )
                    extra_alerts.append(
                        AllergenAlert(
                            allergenCode=restriction.code,
                            allergenLabel=restriction.label,
                            severity="warning",
                            conflictingIngredient=ingredient.item,
                            reason=reason,
                        )
                    )
                    break

    return extra_alerts


def _build_fallback_payload(
    context: ChatAdaptationContext,
    error_reason: str,
) -> RecipeAdaptationPayload:
    """Return a safe, bilingual fallback payload if Gemini is unconfigured or fails."""
    logger.warning("Returning fallback adaptation payload (%s)", error_reason)

    restrictions_summary = (
        ", ".join(r.label for r in context.active_restrictions)
        if context.active_restrictions
        else ("aktif kısıtlama yok" if context.language == "tr" else "no active restrictions")
    )

    if context.language == "tr":
        summary = (
            "Şu anda Gemini tarif adaptasyon servisine geçici olarak ulaşılamıyor. "
            f"Aktif diyet profiliniz ({restrictions_summary}) korundu; lütfen birkaç saniye sonra tekrar deneyin."
        )
        suggestions = ["Tekrar dene", "Profil kısıtlamalarımı kontrol et"]
    else:
        summary = (
            "The Gemini recipe adaptation service is temporarily unavailable. "
            f"Your active dietary profile ({restrictions_summary}) is preserved; please try again shortly."
        )
        suggestions = ["Try again", "Review my dietary profile"]

    return RecipeAdaptationPayload(
        responseType="general_chat",
        language=context.language,
        safetyStatus="adapted_with_warnings",
        summaryText=summary,
        appliedRestrictions=context.active_restrictions,
        allergenAlerts=[],
        substitutions=[],
        adaptedRecipe=None,
        followUpSuggestions=suggestions,
    )


class GeminiRecipeAdaptationService:
    """Calls Google Gemini API with structured outputs to adapt recipes safely."""

    def __init__(self) -> None:
        self._client: genai.Client | None = None

    def _get_client(self) -> genai.Client | None:
        api_key = (settings.gemini_api_key or "").strip()
        if not api_key or api_key == "your_gemini_api_key_here":
            return None

        if self._client is None:
            timeout_ms = max(5, settings.gemini_timeout_seconds) * 1000
            self._client = genai.Client(
                api_key=api_key,
                http_options=types.HttpOptions(timeout=timeout_ms),
            )
        return self._client

    def adapt(self, context: ChatAdaptationContext) -> RecipeAdaptationPayload:
        """Generate a validated, safety-checked RecipeAdaptationPayload via Gemini."""
        client = self._get_client()
        if client is None:
            return _build_fallback_payload(context, "missing GEMINI_API_KEY")

        user_prompt = _build_user_prompt(context)
        thinking_level = (settings.gemini_thinking_level or "").strip().lower()
        thinking_cfg = (
            types.ThinkingConfig(thinking_level=thinking_level)
            if thinking_level in {"minimal", "low", "medium", "high"}
            else None
        )
        config = types.GenerateContentConfig(
            system_instruction=_SYSTEM_INSTRUCTION,
            temperature=settings.gemini_temperature,
            response_mime_type="application/json",
            response_schema=RecipeAdaptationPayload,
            thinking_config=thinking_cfg,
        )

        try:
            response = client.models.generate_content(
                model=settings.gemini_model,
                contents=user_prompt,
                config=config,
            )

            parsed = getattr(response, "parsed", None)
            if isinstance(parsed, RecipeAdaptationPayload):
                payload = parsed
            elif response.text:
                payload = RecipeAdaptationPayload.model_validate_json(response.text)
            else:
                return _build_fallback_payload(context, "empty Gemini response")

        except Exception as exc:
            logger.exception("Gemini adaptation call failed: %s", exc)
            return _build_fallback_payload(context, type(exc).__name__)

        return self._post_process_and_verify(payload, context)

    def _post_process_and_verify(
        self,
        payload: RecipeAdaptationPayload,
        context: ChatAdaptationContext,
    ) -> RecipeAdaptationPayload:
        """Enforce authoritative DB restriction list, language, and allergen leak checks."""
        payload.language = context.language
        payload.appliedRestrictions = list(context.active_restrictions)

        leak_alerts = _detect_potential_allergen_leaks(payload, context.active_restrictions)
        if leak_alerts:
            payload.allergenAlerts.extend(leak_alerts)
            if payload.safetyStatus == "safe":
                payload.safetyStatus = "adapted_with_warnings"

        return payload


# Shared singleton instance used by the chat router
gemini_adaptation_service = GeminiRecipeAdaptationService()
