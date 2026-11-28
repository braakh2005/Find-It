# FindIt architecture

The project follows a layered structure inspired by ExpenseManager while retaining FindIt's existing UI and in-memory data source.

- `screens/`: Flutter pages. `login_screen.dart` and `register_screen.dart` are separate entry screens and reuse the original `auth_screen.dart` UI so the visual design remains unchanged.
- `controllers/`: coordinates screen actions (`AuthController`, `ReportController`).
- `services/`: authentication validation and business rules (`AuthService`).
- `repositories/`: data access boundaries (`AuthRepository`, `ReportRepository`).
- `models/`: user and report data models.
- `data/`: current mock/in-memory data source (`MockData`).
- `widgets/`: reusable UI widgets.
- `core/`: shared app styling/constants.

The app continues to use `MockData`; this refactor does not introduce a real database or change persistence behavior.
