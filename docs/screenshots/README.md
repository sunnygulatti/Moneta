# Capturing Screenshots for README

To populate the screenshot placeholders in `README.md`:

1. Run **Moneta** on an iOS Simulator (recommended: **iPhone 16** or **iPhone 17 Pro**) in **Demo Portfolio** mode.
2. Navigate to each tab and press `Cmd + S` in the Simulator (or run `xcrun simctl io booted screenshot <filename>.png`).
3. Save the resulting PNG files in this directory (`docs/screenshots/`) with the following names:
   - `dashboard.png`
   - `transactions.png`
   - `budgets.png`
   - `analytics.png`
   - `settings.png` (optional)
4. Commit the images and push to GitHub so `README.md` renders the full visual showcase.
