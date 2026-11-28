# Remind Me To

## Run it on your iPhone
1. Install XcodeGen once: `brew install xcodegen`
2. In Terminal:
   ```
   git clone https://github.com/phantomkay11/remind-me-to
   cd remind-me-to
   xcodegen generate
   open RemindMeTo.xcodeproj
   ```
3. In Xcode: click **RemindMeTo** → **Signing & Capabilities** → pick your name under **Team**.
4. Plug in your iPhone, pick it at the top, press **▶ Play**.
5. To run the checks: **Product → Test** (⌘U).

Run `xcodegen generate` again whenever new files are added.

## Try it
1. **Places** tab → **+** → name it "Work" → tap the map or "Use where I am now" → Save.
2. **Capture** tab → type "Ask Sam about the invoice when I get to work" → check the preview → Save.
3. Arrival reminders need location set to "While Using" and notifications allowed.
