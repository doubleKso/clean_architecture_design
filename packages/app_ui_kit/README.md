# app_ui_kit

Reusable UI kit package for shared theming and design tokens.

## Includes

- `AppTheme`
- `AppColors`
- `AppSpacing`
- `AppTypography`
- `AppFontLicenses`

## Typography

The UI kit uses:
- `Poppins` for display and headline styles
- `OpenSans` for body and label styles

## Usage

```dart
import 'package:app_ui_kit/app_ui_kit.dart';
```

Register font licenses during bootstrap:

```dart
AppFontLicenses.register();
```
