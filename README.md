# 🐬 Dolphy - Votre Compagnon de Voyage Intelligent

Dolphy est une application mobile Flutter moderne conçue pour transformer l'expérience aéroportuaire. Grâce à l'intelligence artificielle de Google Gemini, Dolphy guide les voyageurs étape par étape, de l'enregistrement jusqu'à l'embarquement.

## ✨ Fonctionnalités Clés

- **Guidage Intelligent** : Un parcours personnalisé généré en fonction de votre numéro de vol et de votre destination.
- **Assistant IA (Dolphy)** : Un chat interactif alimenté par Gemini 2.5 Flash pour répondre à toutes vos questions en temps réel (WiFi, Salons, Bagages, etc.).
- **Interface Premium** : Design "Total Blue" élégant, minimaliste et intuitif.
- **Onboarding Interactif** : Une introduction en 3 étapes pour une prise en main immédiate.

## 🚀 Installation et Démarrage

### Prérequis
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (dernière version stable)
- Une clé API Google Gemini ([Google AI Studio](https://aistudio.google.com/))

### Configuration
1. Clonez le dépôt :
   ```bash
   git clone <votre-url-github>
   cd "App Fly"
   ```
2. Créez un fichier `.env` à la racine du projet :
   ```env
   GEMINI_API_KEY=VOTRE_CLE_API_ICI
   ```
3. Installez les dépendances :
   ```bash
   flutter pub get
   ```
4. Lancez l'application :
   ```bash
   flutter run
   ```

## 🛠 Stack Technique

- **Framework** : Flutter (Dart)
- **IA** : Google Gemini API (Modèles dynamiques)
- **State Management** : Riverpod
- **UI/UX** : Google Fonts (Outfit), Custom Animations, Glassmorphism
- **Configuration** : Flutter Dotenv

## 📦 Build de Production

Pour générer l'application finale :
```bash
# Android (APK)
flutter build apk --release

# iOS
flutter build ios --release
```

## 📄 Documentation Git

### Commandes utiles pour ce projet
- `git status` : Vérifier les fichiers modifiés.
- `git add .` : Ajouter toutes les modifications au prochain commit.
- `git commit -m "Message"` : Enregistrer vos modifications.
- `git push origin main` : Envoyer vos modifications sur GitHub.

---
Développé avec ❤️ pour une expérience de voyage sans stress.
