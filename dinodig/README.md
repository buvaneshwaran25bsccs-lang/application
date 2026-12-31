# DinoDig — Kids Fossil Excavation App

An interactive, colorful dinosaur fossil excavation and educational app built with **Flutter** and **Dart** for children.

## Features
- **Interactive Excavation Game (`DigSiteScreen`)**: Choose the right tool for each layer—**Pickaxe** (Rock), **Hammer** (Dirt), and **Brush** (Sand)—to chip away the 4×4 dig site grid and uncover hidden dinosaur fossils.
- **6 Prehistoric Creatures (`DinosaurData`)**: Tyrannosaurus Rex, Triceratops, Stegosaurus, Velociraptor, Brachiosaurus, and Pteranodon, complete with pronunciations, name meanings, eras, locations, sizes, diets, and fun facts.
- **Custom Vector Illustrations (`DinoIllustration`)**: Stylized dinosaurs and bone fossils drawn with Flutter `CustomPainter`—no external image downloads required.
- **Fossil Museum & Field Guide (`MuseumScreen`)**: Unlock dinosaurs as you excavate them and tap any card to open its kid-friendly field guide.
- **Dino Quiz (`QuizScreen`)**: Multiple-choice quiz with encouraging explanations and star rewards.
- **Explorer Badges (`BadgesScreen`)**: Earn ranks and badges for discoveries, layers dug, quiz scores, and stars.

## Getting Started

1. Ensure the [Flutter SDK](https://docs.flutter.dev/get-started/install) is installed and on your `PATH`.
2. Inside the `dinodig` folder, fetch packages:
   ```bash
   cd dinodig
   flutter pub get
   ```
3. **Run in Google Chrome**:
   ```bash
   flutter run -d chrome
   ```
4. **Build a Release APK for Android**:
   ```bash
   flutter build apk --release
   ```
   The generated APK will be at:
   `build/app/outputs/flutter-apk/app-release.apk`
5. **Run Widget Tests**:
   ```bash
   flutter test
   ```
