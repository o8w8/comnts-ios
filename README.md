# Comnts — iOS Comments Prototype

SwiftUI prototype of the **Editor comments** flow: pins, thread sheet, invite by email, @mention picker, hide toast. Built for **iOS 26** Liquid Glass.

**Web preview (separate repo):** [o8w8/comnts-prototype](https://github.com/o8w8/comnts-prototype)

## Requirements

- **Xcode 26** (iOS 26 SDK)
- **iOS 26+** simulator or device
- Deployment target: **iOS 26.0**

Liquid Glass uses SwiftUI on iOS 26 — `.glassEffect`, `GlassEffectContainer`, `.buttonStyle(.glass)`.

## Open & run

1. Clone this repo
2. Open `Comnts.xcodeproj` in **Xcode 26**
3. Select an **iPhone** simulator (iOS 26)
4. Press **Run** (⌘R)

Set your Apple ID under **Signing & Capabilities** if Xcode asks for a Team.

## Try the flows

| Flow | How |
|------|-----|
| Enter commenting mode | Tap **comment** in the right toolbar (green badge) |
| Leave commenting mode | Tap **back** (chevron) |
| Hide comments on canvas | In commenting mode, tap **eye** → toast → back → pins hidden in editing |
| Open a thread | Tap a blue pin |
| Reply / @mention | Type in the composer → tap **@** → pick a person |
| **Invite by email** | In a thread → **Invite to collaborate** → enter email → **Viewer/Editor** → **Send Invite** → **Continue** |
| Invited email in picker | After invite, type **@** — the email appears with a dashed avatar |

## Project layout

```
Comnts/
  Models/CommentModels.swift
  ViewModels/CommentsViewModel.swift
  Views/Editor/          # canvas + chrome
  Views/Comments/        # pins, toast, thread sheet, invite sheet
  Views/Shared/          # LiquidGlassStyle helpers
```

## Figma source

Design file: Editor comments + invite flows (`k3DZte02jpRSskHvw1p5PT`).
