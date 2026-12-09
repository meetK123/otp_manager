• Architecture: Use clean folder separation (core/, data/, domain/, presentation/). Keep every Dart file under 200 lines.
• No Lazy Placeholders: Never write // TODO: implement this or // add logic here. Write complete, working code every single time.
• No Internet Permission: Never add android.permission.INTERNET or external HTTP packages (http, dio). Everything must run 100% locally.
• Fix Root Causes: If a build error happens, analyze why it broke before changing code. Do not repeat the same broken fix twice.
• Material 3 Only: Use modern Flutter Material 3 components (NavigationBar, Card.filled, SwitchListTile) with ColorScheme.fromSeed.