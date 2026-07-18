<div align="center">

<img src="Assets/Images/Group 47414.png" alt="EatWisely Bro Logo" width="120" />

# 🌿 EatWisely Bro

### *Ayurvedic Food Wisdom — Know Your Body. Eat Right.*

[![Flutter](https://img.shields.io/badge/Flutter-3.5.4-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://firebase.google.com)
[![GetX](https://img.shields.io/badge/GetX-State_Management-9C27B0?style=for-the-badge)](https://pub.dev/packages/get)
[![Version](https://img.shields.io/badge/Version-1.0.3%2B6-80B851?style=for-the-badge)](#)

> *A 5000-year-old science. A modern app. One purpose — eat in harmony with your body.*

</div>

---

## 📖 About EatWisely Bro

**EatWisely Bro** is a Flutter-based Ayurvedic wellness application that helps individuals understand their unique body constitution (Dosha) and make smarter, personalised food choices based on ancient Ayurvedic principles.

The app goes beyond simple calorie counting — it identifies your **Prakriti** (birth constitution) and **Vikriti** (current state) through a 20-question Ayurvedic assessment, then gives you tailored food compatibility insights, food combination checks (Viruddha Ahara), and daily food wisdom.

---

## 🎨 Brand Identity

| Element | Value |
|---|---|
| **Primary Color** | `#80B851` — Ayurvedic Green |
| **Vata Color** | `#5B8DEF` — Calming Blue |
| **Pitta Color** | `#FF6B35` — Fiery Orange-Red |
| **Kapha Color** | `#52B788` — Earthy Green |
| **Font** | Poppins (Google Fonts) |
| **Design System** | Light + Dark mode with adaptive themes |

```
Brand Colors:
  ████  #80B851  Primary (Ayurvedic Green)
  ████  #5B8DEF  Vata (Air + Space)
  ████  #FF6B35  Pitta (Fire + Water)
  ████  #52B788  Kapha (Earth + Water)
  ████  #121212  Dark Background
  ████  #F5F5F5  Light Background
```

---

## ✨ Core Features

### 🔐 Authentication
- Email & Password sign-up / sign-in
- **Google Sign-In** integration
- **Anonymous / Guest** mode — explore without an account
- Forgot password with Firebase email reset
- Offline fallback session via SharedPreferences

### 🌿 Dosha Assessment
- **20-question** Ayurvedic quiz across 5 categories:
  - Physical Characteristics
  - Digestion & Appetite
  - Sleep & Energy
  - Mental & Emotional
  - Lifestyle & Habits
- Calculates **Vata / Pitta / Kapha** percentages
- Determines **Dosha Type**: Single, Dual, or Tri-Doshic
- Detects imbalances (>10% deviation from 33.3% baseline)
- Saves Prakriti (birth constitution) + Vikriti (current state) to Firestore

### 🍎 Food Compatibility (Viruddha Ahara)
- Type two food items and instantly check if they are safe to consume together
- Powered by the **Viruddha Ahara backend API**
- Returns:
  - Compatibility status (`Safe` / `Not Recommended`)
  - Health score (0–100)
  - Ayurvedic explanation
  - Warning level, Dosha impact, Time gap recommendations

### 📋 Food Category Guidelines
- Browse food categories: Fruits, Vegetables, Grains, Dairy, Non-Veg, Nuts, Spices, etc.
- Each category shows a personalised **✅ Recommended / ❌ Avoid** list based on your dosha
- Ayurvedic food data based on classical texts (Charaka Samhita, Bhavaprakasha)

### 💡 Daily Food Wisdom
- "Did You Know" card on the home screen
- Fetched from the backend `/food_fact` endpoint
- 1-hour cache via `CacheService`
- 30+ local fallback facts

### 👤 Profile & Dosha Profile
- View and edit user profile
- Full Dosha profile with Prakriti/Vikriti breakdowns
- Visual donut chart showing Vata/Pitta/Kapha balance
- Personalised dietary, lifestyle, exercise, and seasonal recommendations
- Option to retake assessment anytime

### 🌙 Dark / Light Mode
- System-aware with manual toggle
- Preference persisted to Firestore + SharedPreferences
- Adaptive color system via `AppColors`

### 📚 Information Hub (More Screen)
- About Ayurveda (detailed article)
- About Eat Wisely Bro
- Interactive App Tutorial
- FAQs (14 questions answered)
- Contact Us / Support
- Terms & Conditions
- Account deletion with re-authentication safety

---

## 🗺 App Navigation Flow

```mermaid
flowchart TD
    A([App Launch]) --> B{Auth Wrapper}
    B -->|Not logged in| C[Landing Page]
    B -->|Logged in - Tutorial pending| D[Tutorial Screen]
    B -->|Logged in - Setup complete| E[Home Screen]

    C --> F[Sign In Screen]
    C -->|Guest Mode| E

    F -->|New user| G[Sign Up Screen]
    F -->|Forgot password| H[Password Reset]
    F -->|Google Sign-In| E
    F -->|Success| E

    G -->|Registered| I[Basic Info Screen]
    I --> J[Dosha Questions Screen]
    J --> K[Dosha Results Screen]
    K --> E

    D -->|Complete| I

    E --> L[Home Screen]
    E --> M[Compare Screen]
    E --> N[More Screen]

    L --> O[Food Category Detail]
    L --> P[Profile Screen]
    P --> Q[Dosha Profile Screen]
    Q --> J

    N --> R[Tutorial Screen]
    N --> S[Info Detail\nAbout / FAQs / Support]
    N --> T[Terms & Conditions]
```

---

## 🗂 Route Table

| Route Constant | Path | Screen | Access |
|---|---|---|---|
| `AppRoutes.initial` | `/` | `AuthWrapper` | App start |
| `AppRoutes.landing` | `/landing` | `LandingPage` | Unauthenticated |
| `AppRoutes.signIn` | `/signin` | `SignInScreen` | Unauthenticated |
| `AppRoutes.signUp` | `/signup` | `SignUpScreen` | Unauthenticated |
| `AppRoutes.basicInfo` | `/basic-info` | `BasicInfoScreen` | Post sign-up onboarding |
| `AppRoutes.home` | `/home` | `HomeScreen` | Authenticated |
| `AppRoutes.tutorial` | `/tutorial` | `TutorialScreen` | Authenticated |

> Screens navigated imperatively (no named route): `DoshaQuestionsScreen`, `DoshaResultsScreen`, `DoshaProfileScreen`, `CompareProductsScreen`, `ProfileScreen`, `FoodCategoryDetailScreen`, `InfoDetailScreen`, `TermsAndConditionsScreen`

---

## 🏗 Project Architecture

```mermaid
graph TD
    subgraph Presentation["🖼 Presentation Layer"]
        SCR[Screens]
        WID[Widgets]
    end

    subgraph State["⚡ State Management - GetX"]
        UAC[UnifiedAuthController]
        HC[HomeController]
        TC[ThemeController]
    end

    subgraph Services["🔧 Services"]
        AC[ApiClient]
        CS[CacheService]
        DAS[DoshaAssessmentService]
        FFS[FoodFactsService]
        FS[FirestoreService]
        UPS[UserPreferencesService]
        FAS[FallbackAuthService]
    end

    subgraph Models["📦 Models"]
        DAM[DoshaAssessmentModel]
        CSM[CompareService]
        AFD[AyurvedicFoodData]
        UM[UserModel]
    end

    subgraph Backend["☁ Backend"]
        FB[Firebase Auth + Firestore]
        RND[Render.com Node.js API]
    end

    subgraph Config["⚙ Config & Constants"]
        APC[ApiConfig]
        APPC[AppColors / AppFonts / AppStrings / AppImages]
        APR[AppRoutes]
    end

    SCR --> State
    SCR --> Services
    State --> Services
    Services --> Backend
    Services --> Models
    WID --> State
    Config --> Services
    Config --> Presentation
```

---

## 📁 Folder Structure

```
lib/
├── main.dart                    # App entry, AuthWrapper
├── firebase_config.dart         # Firebase initialisation
├── firebase_options.dart        # FlutterFire-generated options
│
├── config/
│   └── api_config.dart          # Base URL, endpoints, timeouts
│
├── constants/
│   ├── app_colors.dart          # Brand & theme colors
│   ├── app_fonts.dart           # Font family & weights
│   ├── app_images.dart          # Asset paths
│   ├── app_strings.dart         # All UI strings
│   └── constants.dart           # Barrel export
│
├── routes/
│   └── app_routes.dart          # Named route constants + GetPage list
│
├── Controller/
│   ├── home_controller.dart     # Dosha data, user info
│   ├── theme_controller.dart    # Dark/light mode
│   └── unified_auth_controller.dart  # Firebase Auth + Google
│
├── models/
│   ├── ayurvedic_food_data.dart # Static dosha food lists
│   ├── compare_services.dart    # Food comparison API service
│   ├── dosha_assessment_model.dart  # Assessment data models
│   └── user_model.dart          # User POJO
│
├── services/
│   ├── api_client.dart          # Centralised HTTP + auth headers
│   ├── cache_service.dart       # TTL SharedPreferences cache
│   ├── dosha_assessment_service.dart  # 20 questions + scoring
│   ├── fallback_auth_service.dart     # Offline session management
│   ├── firestore_service.dart         # Scan history + allergens
│   ├── food_facts_service.dart        # Daily food facts
│   └── user_preferences_service.dart  # Prefs, allergens, dark mode
│
├── screens/
│   ├── landing_screen.dart
│   ├── signin_screen.dart
│   ├── signup_screen.dart
│   ├── basic_info_screen.dart
│   ├── tutorial_screen.dart
│   ├── home_screen.dart
│   ├── dosha_questions_screen.dart
│   ├── dosha_results_screen.dart
│   ├── dosha_profile_screen.dart
│   ├── food_category_detail_screen.dart
│   ├── compare.dart
│   ├── profile_screen.dart
│   ├── more_screen.dart
│   ├── info_detail_screen.dart
│   ├── terms_and_conditions_screen.dart
│   └── privacy_policy_screen.dart
│
├── widgets/
│   ├── bottom_nav.dart          # 3-tab bottom nav bar
│   ├── did_you_know_widget.dart # Animated food fact card
│   ├── disclaimer_dialog.dart   # Ayurvedic disclaimer popup
│   ├── dosha_balance_chart.dart # Custom donut chart
│   └── skeleton_loader.dart     # Shimmer loading placeholder
│
└── utils/
    └── app_logger.dart          # Structured logging utility
```

---

## 🔌 Backend API

**Base URL:** `https://eatwiselybro-backend.onrender.com`

| Endpoint | Method | Purpose |
|---|---|---|
| `/health` | GET | Server health check |
| `/analyze` | POST | Food analysis (barcode / image) |
| `/compare` | POST | Viruddha Ahara food compatibility check |
| `/food_fact` | GET | Random Ayurvedic food fact |
| `/get_user_scans` | GET | User scan history |
| `/get_user_today_scans` | GET | Today's scans |
| `/get_highest_scores` | GET | Top-scored scans |
| `/daily_nutrition_ai` | GET | AI daily nutrition insights |

All requests automatically include a **Firebase Bearer token** via `ApiClient`.

---

## 🔥 Tech Stack

```mermaid
mindmap
  root(EatWisely Bro)
    Frontend
      Flutter SDK stable
      GetX State Management
      Google Fonts - Poppins
      Flutter EasyLoading
    Backend
      Firebase Auth
      Cloud Firestore
      Firebase Storage
      Node.js on Render.com
    Storage
      Firestore - user data
      SharedPreferences - offline cache
    Auth
      Email and Password
      Google Sign-In
      Anonymous Guest Mode
    AI / Ayurveda
      Viruddha Ahara Engine
      Dosha Scoring Algorithm
      Food Compatibility API
```

---

## 📊 Dosha Assessment Algorithm

```
Input: 20 answers (each maps to vata / pitta / kapha with score 1-3)

1. Sum raw scores per dosha
2. Calculate percentages: (dosha_score / total) × 100
3. Round to 2 decimal places, adjust largest to ensure sum = 100.0
4. Sort: D1 (highest) → D2 → D3

Classification:
  ┌─────────────────────────────────────────────────────┐
  │ D1 - D2 ≥ 15%       →  Single Dosha (e.g. Vata)    │
  │ D1 - D2 < 15%                                       │
  │   AND D2 - D3 ≥ 10% →  Dual Dosha (e.g. Vata-Pitta)│
  │ D1 - D2 < 15%                                       │
  │   AND D2 - D3 < 10% →  Tri-Doshic (Balanced)       │
  └─────────────────────────────────────────────────────┘

Imbalance Detection:
  > 43.3% (33.3 + 10)  → Elevated dosha
  < 23.3% (33.3 - 10)  → Depleted dosha
```

---

## ⚙️ Getting Started

### Prerequisites
- Flutter SDK (stable channel)
- Dart SDK `>=3.4.0 <4.0.0`
- Android Studio / VS Code
- Firebase project configured (already done via `firebase_options.dart`)

### Installation

```bash
# 1. Clone the repository
git clone <repository-url>
cd eatwisely-main

# 2. Install dependencies
flutter pub get

# 3. Run the app
flutter run

# 4. Build release APK
flutter build apk --release
```

### Firebase Setup
Firebase is pre-configured. The `android/app/google-services.json` and `lib/firebase_options.dart` are already in place.

---

## 📦 Key Dependencies

| Package | Purpose |
|---|---|
| `get ^4.6.6` | State management, navigation, DI |
| `firebase_core ^3.14.0` | Firebase initialization |
| `firebase_auth ^5.6.0` | Authentication |
| `cloud_firestore ^5.6.9` | NoSQL database |
| `google_sign_in ^6.2.1` | Google OAuth |
| `shared_preferences ^2.5.3` | Local key-value storage |
| `google_fonts ^6.3.3` | Poppins font |
| `flutter_easyloading ^3.0.5` | Loading overlays |
| `http` | HTTP requests |
| `intl ^0.20.2` | Date formatting |
| `cached_network_image ^3.4.1` | Image caching |
| `url_launcher ^6.3.0` | External URL/email links |
| `logger ^2.0.2` | Structured logging |

---

## 📱 Supported Platforms

| Platform | Status |
|---|---|
| Android | ✅ Supported |
| iOS | ✅ Supported |
| Web | ✅ Supported (Firebase web config included) |
| macOS | ⚠️ Config present, not fully tested |
| Windows / Linux | ❌ Not configured |

---

## 🏛 Ayurvedic Foundation

> *"When diet is wrong, medicine is of no use. When diet is correct, medicine is of no need."*
> — Ancient Ayurvedic Proverb

EatWisely Bro is grounded in:

- **Charaka Samhita** — the foundational Ayurvedic text on internal medicine and diet
- **Bhavaprakasha** — classical reference for food properties and incompatibilities
- **Viruddha Ahara** — the Ayurvedic science of incompatible food combinations
- **Tridosha Theory** — Vata (Air + Space), Pitta (Fire + Water), Kapha (Earth + Water)
- **Agni** — digestive fire as the cornerstone of health

---

## 👨‍💻 Developer

<div align="center">

| | |
|---|---|
| **Name** | Prathamesh Raut |
| **Email** | [111975prathamesh@gmail.com](mailto:111975prathamesh@gmail.com) |
| **Support** | [support@eatwiselybro.com](mailto:support@eatwiselybro.com) |

</div>

---

## 📄 Legal

- **Terms & Conditions** — Available in-app (`/terms`)
- **Privacy Policy** — Available in-app and at `/web/privacy-policy.html`
- **Disclaimer** — EatWisely Bro is not a medical application. All Ayurvedic guidance is educational and does not replace professional medical advice.

---

<div align="center">

Made with 💚 and Ayurvedic wisdom

**EatWisely Bro** — *Eat in harmony with your body*

</div>
