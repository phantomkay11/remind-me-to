# Remind Me To — project brief

## What this is
An iPhone app for quick reminders. You type (or speak with the keyboard mic) "Remind me to ___ by/at/when I get to ___", and the app works out what, when, where and who, then sets a notification for that time or for when you arrive at a saved place. Notifications show on Apple Watch automatically. Built for busy parents and managers keeping track of lots of people: you can see everything waiting on each person.

iPhone only. No Siri, no accounts, no server. Everything stays on the phone.

## How to work with me (the owner)
- I'm a creative director, not an engineer. Explain what you're doing in plain words, one short paragraph at most.
- Plan first for anything big; wait for my OK before building it.
- Ask before adding any new library, service or paid tool.
- Keep things simple. Fewer files and fewer moving parts beats clever.
- After each working step, commit to git with a clear message.
- Builds happen on my Mac in Xcode (XcodeGen), not on paid GitHub runners.

## v1 (approved Nov 28, 2026)
Capture screen with "here's what I understood" preview; time and arrival notifications; saved Places; People view; List tabs (Today, Places, People, Done); "Add to calendar" via Apple's calendar sheet (never reads the calendar).
Later: text messages, a Watch app, smarter (AI) reading, shared lists, repeating reminders.

## Tech
Swift + SwiftUI + SwiftData, iOS 17+, no third-party libraries. Location permission is "while using" only. The app doesn't read contacts.

## Credit and fingerprints (owner's rule)
- Do not add "Co-Authored-By", "Claude-Session", "Generated with Claude" or any other Claude or Anthropic credit line to commit messages or pull requests.
- Do not put hidden markers, watermarks, or Claude or Anthropic names into source code, comments, file names or app text.
- Everything in this repository belongs to Kerry Laster / FatShiba LLC.
