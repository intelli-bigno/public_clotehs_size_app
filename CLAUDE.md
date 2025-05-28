# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

UN;BUTTY Size App (ddundddun) is a Flutter-based clothing size management application that allows users to photograph, categorize, and manage clothing items with detailed size measurements and attributes. The app uses Firebase Firestore for data storage and Cloudinary for image hosting.

## Key Architecture

The app follows a Provider-based state management pattern with clear separation of concerns:

- **State Management**: Provider pattern with ViewModels (`RadioViewModel`)
- **Business Logic**: Mixin pattern (`ImageDeletionMixin`) for shared functionality
- **Data Flow**: Pages → Widgets → Firebase/Cloudinary → UI updates
- **Image Management**: Cloudinary for storage, cached_network_image for efficient loading

## Common Development Commands

```bash
# Setup & Dependencies
flutter pub get                    # Install dependencies

# Running the App
flutter run                        # Run in debug mode
flutter run --release             # Run in release mode
flutter run -d chrome             # Run in Chrome (web)

# Building
flutter build apk                 # Build Android APK
flutter build appbundle          # Build Android App Bundle
flutter build ios                # Build iOS (requires macOS)
flutter build web                # Build for web

# Testing
flutter test                     # Run all tests

# Code Analysis
flutter analyze                  # Run static analysis
```

## Environment Setup

Create a `.env` file in the project root with:
```
API_KEY=your_cloudinary_api_key
API_SECRET=your_cloudinary_api_secret
CLOUD_NAME=your_cloudinary_cloud_name
CLOUDINARY_PRESET=your_upload_preset
APP_NAME=UN;BUTTY Size App
APP_MAIN_TITLE=UN;BUTTY Size App
```

## Key Features & Code Structure

### Category System
The app uses a hierarchical category system defined in `lib/models/category_form.dart`:
- 6 main categories: Outerwear, Tops, Dresses, Accessories, Pants, Skirts
- Each category has specific subcategories and detail fields
- Categories control which form fields are displayed

### Image Upload Flow
1. User takes/selects photo → `image_picker`
2. Upload to Cloudinary → `functions/image_deletion_mixin.dart`
3. Save metadata to Firestore → `photo_page.dart`
4. Display with caching → `widgets/optimized_cached_image.dart`

### Deletion Features
- Recent photos deletion (1-4 weeks) → `delete/delete_weekend_page.dart`
- Selective deletion → `delete/delete_selected_recent_photos_page.dart`
- Batch operations with Cloudinary API integration

### State Management
- `RadioViewModel` manages form state for radio button groups
- Provider pattern for reactive UI updates
- Form state persisted to Firestore

## Firebase Collections Structure

```
images/
  └── {imageId}
      ├── imageUrl: string
      ├── publicId: string
      ├── category: string
      ├── shoppingMall: string
      ├── uploadDate: timestamp
      └── attributes: map (size, texture, fit, etc.)
```

## Development Notes

- The app uses custom Korean and English fonts (`assets/fonts/`)
- Image optimization is crucial - use `OptimizedCachedImage` widget
- Cloudinary folder structure: `{shoppingMall}/{category}/`
- Firebase security rules should be configured for authenticated access
- The app supports iOS, Android, Web, and macOS platforms