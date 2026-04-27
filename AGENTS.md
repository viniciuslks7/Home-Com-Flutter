# Agent Instructions — AuroraHub

## Package Manager
- Flutter/Dart: `flutter pub get`, `flutter run -d windows`, `flutter run -d chrome`
- Node (E2E only): `npm install`, `npx playwright test`

## Development Orchestra
1. Context read: `README.md`, `lib/app.dart`, `lib/features/home/home_page.dart`.
2. Data mode:
   - Products source of truth: JsonBin (`lib/features/products/product_repository.dart`).
   - JsonBin requires `AURORA_JSONBIN_MASTER_KEY` for list + CRUD.
   - Firestore remains for user profile/auth data (`usuarios/{uid}`), not product catalog.
3. Product surfaces:
   - Model: `lib/features/products/product.dart`
   - Data source: `lib/features/products/product_repository.dart`
   - UI/cart: `lib/features/products/products_section.dart`
   - CRUD form: `lib/features/products/product_form_sheet.dart`
4. Delivery mode: small focused edits, Portuguese UI text preserved.

## File-Scoped Commands
| Task | Command |
|------|---------|
| Format file | `dart format lib/path/file.dart` |
| Analyze file | `dart analyze lib/path/file.dart` |
| Run single test file | `flutter test test/widget_test.dart --no-pub` |
| Web smoke build | `flutter build web --no-pub` |

## Quality Gate
- `dart format lib test`
- `flutter analyze --no-pub`
- `flutter test --no-pub`
- `flutter build web --no-pub`

## Key Conventions
- Do not hardcode secrets; pass `AURORA_JSONBIN_MASTER_KEY` via `--dart-define`.
- JsonBin record keys: `id`, `nome`, `marca`, `descricao`, `preco`, `imagem`.
- Firestore keys: `nome`, `descricao`, `preco`, `imagemUrl`, `criadoEm`, `atualizadoEm`.
- Product image supports base64 Data URI and HTTP URL.
- Avoid unrelated refactors; keep changes surgical.

## Context Recovery Checklist
1. Read `README.md` section "Contexto rapido (recuperacao em 5 minutos)".
2. Confirm entry flow: `lib/main.dart` -> `lib/app.dart` (_AuthGate).
3. Confirm navigation hub: `lib/features/home/home_page.dart`.
4. Confirm product data path: `product_repository.dart` + `products_section.dart` + `storefront_section.dart`.
5. Confirm user data path: `register_page.dart` + profile sheet in `home_page.dart`.

## Commit Attribution
AI commits MUST include:
```
Co-authored-by: Copilot <223556219+Copilot@users.noreply.github.com>
```
