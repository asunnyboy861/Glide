# App Icon

## Generation Prompt

```
Glide iOS app icon, abstract fluid wave shape flowing from left to right representing
smooth gliding motion and effortless progress, calm gradient blue color (#007AFF to
#5AC8FA), minimalist flat design, smooth curved swoosh forming subtle letter G silhouette,
soft rounded edges, peaceful and stress-free feeling, large dominant subject filling the
entire square frame, edge-to-edge composition, no padding, no margin, no empty space, no
transparent edges, solid very light blue gradient background (#F5F5F7 to #E3F2FD), flat
design, simple bold shapes, professional, clean, no text, no words, no letters, square
format, 1024x1024
```

## Generated Image

- **File**: `Glide/Assets.xcassets/AppIcon.appiconset/icon_1024.png` (1024×1024 RGBA PNG)
- **Style**: Abstract fluid wave in calming blue gradient with subtle "G" silhouette, light gradient background, evoking smooth gliding motion and stress-free progress
- **API**: Agnes Image 2.0 Flash (primary)
- **Attempts**: 1 (success on first attempt)
- **Source URL**: https://platform-outputs.agnes-ai.space/images/t2i/7593027b43814dad9a250be7240ab28f.png

## Post-Processing

- Downloaded raw 1024×1024 PNG (no transparency, no padding detected — bbox already covered full frame)
- Scaled subject to fill ~90% of frame (920/1024) with LANCZOS resampling
- Centered on a solid `#F5F5F7` canvas (matches Light Mode background color)
- Output: `icon_1024.png` (916 KB)

## Asset Catalog

- **AppIcon.appiconset configured**: ✅
- **All sizes generated**: ✅ (Xcode 15+ auto-generates all required sizes from single 1024×1024 source)
- **Dark Mode variant**: Auto-derived by Xcode from the light icon (no separate asset provided for MVP)
- **Tinted variant**: Auto-derived by Xcode from the light icon (no separate asset provided for MVP)

## Design Rationale

The icon visually communicates Glide's core brand promise:
- **Smooth motion** (fluid wave shape) — represents the 1-tap, frictionless check-in experience
- **Calm blue palette** (#007AFF Apple Blue → #5AC8FA Teal) — evokes trustworthiness and ADHD-friendly calm
- **Light background** (#F5F5F7) — matches Apple's system light grey for native feel
- **No stress imagery** — avoids checkmarks-in-circles (which could feel like "to-do" pressure) and streak chains (which the app explicitly rejects)
- **Letter G silhouette** (subtle, optional reading) — reinforces brand name without explicit text (App Store icons cannot contain text per HIG)
