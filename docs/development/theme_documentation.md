# 🎨 SmartYaps Premium Theme Documentation

This document outlines the centralized theme system implemented in SmartYaps.

## 🌟 Core Concept: Glassmorphism & Aurora
The application uses a "Premium Glassmorphism" design language, characterized by:
- **Dark Mode First**: Optimized for OLED screens with deep violet/navy backgrounds.
- **Aurora Gradients**: fluid, animated background gradients.
- **Glass Cards**: Translucent containers with `BackdropFilter` blur and subtle white borders.
- **Neon Accents**: High-contrast Violet, Cyan, and Pink accents for interactivity.

## 🛠 Usage Guide

### 1. Colors (`AppTheme`)
Instead of hardcoding `Color(0xFF...)`, use:

| Role | Accessor | Value |
|------|----------|-------|
| **Primary** (Violet) | `AppTheme.primary` | `0xFF8B5CF6` |
| **Secondary** (Cyan) | `AppTheme.secondary` | `0xFF06B6D4` |
| **Accent** (Pink) | `AppTheme.accent` | `0xFFF472B6` |
| **Success** (Green) | `AppTheme.success` | `0xFF10B981` |
| **Error** (Red) | `AppTheme.error` | `0xFFEF4444` |
| **Surface** (Glass) | `AppTheme.surface` | `Colors.white` (adjusted alpha) |

### 2. Gradients
Pre-defined gradients for consistency:
```dart
Container(
  gradient: AppTheme.primaryGradient, // Violet -> Cyan
)

Container(
  gradient: AppTheme.triColorGradient, // Violet -> Cyan -> Pink (Brand)
)

Container(
  gradient: AppTheme.darkBackgroundGradient, // Deep Space -> Navy
)
```

### 3. Glass Effects
Helper method for consistent glass containers:
```dart
Container(
  decoration: AppTheme.glassDecoration(
    isDark: true, // or false
    color: AppTheme.primary.withValues(alpha: 0.1), // Optional tint
  ),
  child: ...
)
```

### 4. Text Styles
Use standard `Theme.of(context).textTheme` which is mapped to `GoogleFonts.outfit`:

- `displayLarge`: Large hero text (Timer, etc.)
- `headlineLarge`: Page titles
- `titleLarge`: Card titles
- `bodyMedium`: Standard text

## 📂 File Structure
- `lib/presentation/themes/app_theme.dart`: **Single Source of Truth**
- `lib/presentation/widgets/premium_buttons.dart`: Reusable themed buttons
- `lib/presentation/widgets/gemini_feedback_sheet.dart`: Themed feedback UI

## 🔄 Migration Status
✅ **Completed**:
- `login_page.dart`
- `home_page.dart`
- `mode_1_page.dart`
- `mode_2_page.dart`
- `history_page.dart`
- All widgets (`widgets/`)

## 🚀 Best Practices
1. **Never** hardcode colors. Add to `AppTheme` if a new specific color is needed.
2. Use `withValues(alpha: ...)` instead of `withOpacity`.
3. Use `AppTheme.primaryGradient` for main actions.
