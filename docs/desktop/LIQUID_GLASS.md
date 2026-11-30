# Liquid Glass UI

The desktop UI uses a small glass kit in `desktop/qml/components/glass/`.
Requires **PySide6 6.5+** (uses `QtQuick.Effects`).

## Kit
- `Theme` - tokens (motion, radii, colours, font). Tune the whole look here.
- `AuroraBackground` - living backdrop; registers itself as `Theme.backdrop`.
- `GlassPanel` - blurred, shadowed glass surface (`frosted`, `elevated`, `interactive`, `clickable`).
- `GlassSurface` - the cheap glass skin (rim, specular, cursor sheen) used by buttons/fields.
- `GlassButton`, `GlassField`, `GlassOtpInput`, `GlassCheck`, `GlassLink`, `GlassNotice`, `SuccessMark`, `WindowGlyph`, `GlassText`.
- `Reveal` - staggered entrance wrapper. `GlassStackView` - page transitions.

`CustomButton` and `CustomTextField` still exist and now wrap the glass versions.

## Performance knobs
- `AuroraBackground.animated: false` freezes the backdrop.
- `GlassPanel.frosted: false` skips the backdrop blur (use on small cards).
- `GlassPanel.elevated: false` skips the shadow.

## Fixes made during the redesign
- Title bar "minimise" button actually maximised the window; it now minimises.
- `CustomTextField` lost its text binding after typing and reserved space for a
  hidden password button on normal fields.
- "Forgot password?" was not right-aligned (`Layout.*` used inside a `Row`).
- Window corners stayed rounded when maximised; they are now square.
- A saved session flashed the Welcome page before the dashboard; the stack now
  starts on the right page.
- Dashboard header was cut off at the top of the scroll area.
- `SavedAccountsPage` no longer errors when `AuthBackend` lacks
  `savedAccounts` / `loadSavedAccounts` / `removeSavedAccount`.
- Resize cursors no longer appear while the window is fixed-size (before sign-in).
- Dashboard shows "Signed in" when no email is known (saved-session start-up).
