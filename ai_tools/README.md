# AI Tools (extension)

The app's AI extras screen (`lib/screens/ai_tools_screen.dart`) rebuilt as a
BuckMe extension: the same three cards — Savings coach, Budget Snap, smart
receipt parsing — with the same layout and colors, rendered by the
extension interpreter.

This is a **UI demo build**. The buttons produce sample data instead of
calling the real AI service, which is not reachable from the extension
sandbox. No camera, no OCR, no live model.

## What works

- All three cards render with the app's layout and theme colors.
- **Get this week's tip** returns a sample tip and posts it as a
  notification (the extension has the `notifications` permission).
- **Snap a price** and **Parse a receipt** fill in sample text and a parsed
  result (merchant, total, category, line items, raw OCR text).

## What does not

- "Add as expense" is disabled: writing transactions needs the
  `transactions` permission, which this build does not request.

## Publish

Tag `com.example.aitools@1.0.0` in `bytarchlabs/buckme-extensions`.
