# Quiz Time — Interactive Quiz App (Flutter)

## Get the APK without installing anything (GitHub)

1. Create a free account on github.com, then a **new public repository**.
2. Upload everything inside this folder (including the hidden `.github` folder).
3. Open the **Actions** tab and wait ~5 minutes for "Build APK" to turn green.
4. Open **Releases** (right side of the repo page) → download **QuizTime.apk** → install it on your phone.

## How to run on your computer (Android)

1. Create a new Flutter project:
   `flutter create quiz_app`
2. Replace the project's `lib` folder and `pubspec.yaml` with the ones from this zip.
3. Run `flutter pub get`
4. Connect an Android phone (USB debugging on) or start an emulator, then:
   `flutter run`
5. To build an APK: `flutter build apk` → the file is in `build/app/outputs/flutter-apk/app-release.apk`

## Files

| File | What it does |
|---|---|
| `lib/main.dart` | App entry point, light/dark theme |
| `lib/theme.dart` | Colors + dark mode button |
| `lib/models/question.dart` | Question and AnswerRecord classes |
| `lib/data/questions.dart` | 4 categories × 10 questions |
| `lib/data/score_store.dart` | Best score per category |
| `lib/widgets/common.dart` | Background, cards, pills, press animation, logo |
| `lib/widgets/category_card.dart` | Category cards on Home |
| `lib/widgets/quiz_widgets.dart` | Option button, timer ring, progress bar, feedback |
| `lib/screens/home_screen.dart` | Screen 1: name + category + Start |
| `lib/screens/quiz_screen.dart` | Screen 2: questions, timer, feedback |
| `lib/screens/result_screen.dart` | Screen 3: score and next actions |
| `lib/screens/review_screen.dart` | Screen 4: review every answer |

## Team split (4 members)

| Member | Screen | Interaction principles to explain |
|---|---|---|
| 1 | Home | Constraints (Start disabled), Visibility (hint text), User control (dark mode) |
| 2 | Quiz | Feedback (colors, vibration), Visibility (timer, progress), Error prevention (exit dialog) |
| 3 | Result | Navigation (Review / Play Again / Home), Feedback (message by score) |
| 4 | Review + shared widgets | Consistency, User control (filter), Flexibility (keyboard shortcuts) |

Search the code for `INTERACTIVE:` to find every place a principle is applied.
