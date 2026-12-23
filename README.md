# User Listing Application

A clean, responsive Flutter application built with Material 3, Provider state management, and REST API integration. It fetches user profiles from the JSONPlaceholder API, supports instant local search filtering, handles loading/error/empty states gracefully, and provides a detailed user profile view.

## Features

- **User Listing Screen**
  - Fetches user data from the REST API once on screen initialization.
  - Displays each user's **Full Name**, **Email Address**, and **Phone Number** in modern rounded cards with color-coded initials avatars and icons.
  - **Real-time Search**: Case-insensitive filtering by user name performed locally (no extra API calls).
  - **Loading State**: Shows a `CircularProgressIndicator` with status text while fetching data.
  - **Error State**: Displays a clear, user-friendly error message with a **Retry** button on request failure (HTTP errors, timeouts, network errors, or invalid JSON).
  - **Empty State**: Shows tailored messaging when no users are returned or when search yields no matches, with a quick **Clear search** action.
  - **Pull-to-Refresh**: Swipe down to refresh user data.
  - **Responsive Layout**: Single-column list on phones and multi-column grid on tablets/desktops.

- **User Details Screen**
  - Smooth navigation with a shared `Hero` avatar transition when tapping a user card.
  - Displays complete user information:
    - Name & Username
    - Email, Phone & Website
    - Complete Address (Street, Suite, City, Zipcode)
    - Company Name (plus catchphrase and business focus when available)
  - Selectable text values for easy copying.
  - Standard Material 3 back navigation.

- **Theming**
  - Modern Material 3 design with a professional slate-blue seed palette and automatic light/dark mode support.

## Technologies Used

- **Flutter** (`3.41.4`, Material 3)
- **Dart** (`^3.11.1`, sound null safety)
- **[provider](https://pub.dev/packages/provider)** — State management
- **[http](https://pub.dev/packages/http)** — REST API integration

## API Endpoint

```
GET https://jsonplaceholder.typicode.com/users
```

## Project Structure

```text
lib/
  main.dart                     # App entry point, Provider setup & Material 3 theme
  models/
    user_model.dart             # UserModel, Address & Company models with JSON parsing
  services/
    api_service.dart            # HTTP GET client, status code & exception handling
  providers/
    user_provider.dart          # ChangeNotifier managing fetch, search & UI states
  screens/
    user_list_screen.dart       # Searchable, responsive user listing screen
    user_detail_screen.dart     # Detailed user profile screen
  widgets/
    user_card.dart              # Reusable card displaying user summary & avatar
    search_field.dart           # Reusable Material 3 search input with clear button
    loading_widget.dart         # Reusable loading indicator view
    error_widget.dart           # Reusable error state with Retry action
test/
  widget_test.dart              # Unit & widget tests for model, service, provider & UI
```

## Installation Instructions

1. Ensure the **Flutter SDK** (3.x / Dart 3.11+) is installed and configured:
   ```bash
   flutter --version
   ```
2. Navigate to the project root directory:
   ```bash
   cd "UNVII IT SOLUTIONS LTD Task"
   ```
3. Install dependencies:
   ```bash
   flutter pub get
   ```

## Steps to Run the Application

1. Connect an Android/iOS device, launch an emulator/simulator, or enable desktop/web target:
   ```bash
   flutter devices
   ```
2. Run the app:
   ```bash
   flutter run
   ```
   *(Optional)* Run on a specific device or platform:
   ```bash
   flutter run -d chrome
   flutter run -d macos
   ```
3. Run static analysis and tests:
   ```bash
   flutter analyze
   flutter test
   ```
