# 🤖 AI-Tester

**Autonomous mobile app testing powered by Claude Code + MCP servers.**

Claude AI acts as a QA engineer — it explores your app on real simulators/emulators, taps every button, fills every form, finds bugs, writes test code, and tracks issues to closure. All autonomously.

---

## Table of Contents

- [What Is This?](#what-is-this)
- [Architecture](#architecture)
- [Supported App Types](#supported-app-types)
- [Prerequisites](#prerequisites)
- [Quick Start — 10 Minutes](#quick-start--10-minutes)
  - [For Flutter Apps (Repzey)](#for-flutter-apps-repzey)
  - [For React Native + Expo Apps (PocketShield)](#for-react-native--expo-apps-pocketshield)
- [How to Customize for YOUR App](#how-to-customize-for-your-app)
- [Slash Commands Reference](#slash-commands-reference)
- [MCP Servers Explained](#mcp-servers-explained)
- [How the Bug Tracker Works](#how-the-bug-tracker-works)
- [Daily Workflow](#daily-workflow)
- [Directory Structure](#directory-structure)
- [Troubleshooting](#troubleshooting)
- [FAQ](#faq)

---

## What Is This?

AI-Tester is a **testing infrastructure repo** that sits alongside your app repo. It stores all testing artifacts — bug reports, screenshots, test cases, regression reports, and visual baselines — while Claude Code (Anthropic's CLI coding agent) does the actual testing work.

**What Claude does as your AI tester:**

1. **Explores** — Opens your app on a simulator/emulator, navigates every screen, taps every button, tries every edge case
2. **Tests** — Generates unit tests, component tests, integration tests, and E2E test flows automatically
3. **Finds Bugs** — Screenshots issues, reads error logs, files detailed bug reports with steps to reproduce
4. **Tracks to Closure** — Re-tests fixed bugs during regression runs, marks them verified or flags regressions
5. **Audits Accessibility** — Checks every screen against WCAG 2.1 Level AA standards

**What YOU do:**

1. Run the setup script (once)
2. Type slash commands in Claude Code (e.g., `/explore`, `/regression`)
3. Review the reports and fix the bugs Claude finds

---

## Architecture

```
YOUR MAC
├── AI-Tester/                          ← This repo (testing infra)
│   ├── {app-name}/                     ← One folder per app you test
│   │   ├── bug-tracker/bugs.md         ← Bug database (Markdown)
│   │   ├── test-cases/                 ← Test case docs + screen map
│   │   ├── screenshots/{platform}/     ← Evidence screenshots
│   │   ├── reports/                    ← Regression + audit reports
│   │   ├── baselines/{platform}/       ← Visual regression baselines
│   │   └── maestro-flows/              ← E2E flow copies (RN only)
│   ├── scripts/                        ← Setup scripts
│   └── README.md                       ← You're reading this
│
├── your-app/                           ← Your app repo
│   ├── CLAUDE.md                       ← Teaches Claude about YOUR app
│   ├── .claude/commands/               ← Slash commands for testing
│   ├── .claude/skills/                 ← Auto-triggered testing skill
│   ├── test/ or __tests__/             ← Generated test code
│   └── src/ or lib/                    ← Your app source code
│
└── Claude Code                         ← The AI agent (CLI tool)
    ├── MCP Servers                     ← Bridge to simulator/emulator
    │   ├── ios-simulator-mcp           ← Tap, swipe, screenshot on iOS
    │   ├── android-debug-bridge-mcp    ← ADB commands for Android
    │   ├── expo-mcp                    ← Expo testID automation (RN)
    │   ├── dart mcp-server             ← Flutter hot reload (Flutter)
    │   └── mobile-mcp                  ← Cross-platform fallback
    └── Observe → Think → Act loop      ← Claude's autonomous testing
```

---

## Supported App Types

| Framework | Script | Platforms | Testing Tools |
|-----------|--------|-----------|---------------|
| **Flutter** (Dart) | `scripts/setup.sh` | iOS | Widget tests + Integration tests + AI exploration |
| **React Native + Expo** (TS/JS) | `scripts/pocketshield-setup.sh` | iOS + Android | Jest + Maestro + AI exploration |

Want to add another framework? See [How to Customize for YOUR App](#how-to-customize-for-your-app).

---

## Prerequisites

### Required (All Apps)

| Tool | Install | Verify |
|------|---------|--------|
| **macOS** | You need a Mac | — |
| **Node.js** (v18+) | `brew install node` | `node --version` |
| **Claude Code** | `npm install -g @anthropic-ai/claude-code` | `claude --version` |
| **Anthropic API key** | [console.anthropic.com](https://console.anthropic.com) | Claude Code prompts on first run |

### For iOS Testing

| Tool | Install | Verify |
|------|---------|--------|
| **Xcode** (15+) | App Store | `xcode-select --version` |
| **iOS Simulator** | Comes with Xcode | `xcrun simctl list devices` |
| **Facebook IDB** (optional, Flutter) | `pip3 install fb-idb` | `idb --help` |

### For Android Testing

| Tool | Install | Verify |
|------|---------|--------|
| **Android Studio** | [developer.android.com](https://developer.android.com/studio) | Open Android Studio |
| **Android Emulator** | Android Studio → Tools → Device Manager | `adb devices` |
| **ADB** | Comes with Android Studio | `adb --version` |

### For Flutter Apps

| Tool | Install | Verify |
|------|---------|--------|
| **Flutter SDK** | [flutter.dev/docs/get-started/install](https://flutter.dev/docs/get-started/install) | `flutter doctor` |
| **Dart SDK** | Comes with Flutter | `dart --version` |

### For React Native + Expo Apps

| Tool | Install | Verify |
|------|---------|--------|
| **Expo CLI** | `npm install -g expo-cli` (or use `npx expo`) | `npx expo --version` |
| **Maestro** | `curl -fsSL https://get.maestro.mobile.dev \| bash` | `maestro --version` |
| **Expo Account** (for Expo MCP) | [expo.dev/signup](https://expo.dev/signup) | `npx expo whoami` |

---

## Quick Start — 10 Minutes

### For Flutter Apps (Repzey)

**Step 1: Clone AI-Tester**
```bash
git clone https://github.com/fitaiapp/AI-Tester.git
cd AI-Tester
```

**Step 2: Configure paths**

Open `scripts/setup.sh` and edit the top section:
```bash
# ─── CONFIGURATION ─── (Edit these 4 lines)
TESTER_ROOT="/Users/YOUR_USERNAME/AI-Tester"      # ← Path to this repo
APP_ROOT="/Users/YOUR_USERNAME/your-flutter-app"   # ← Path to your Flutter app
BUNDLE_ID="com.yourcompany.app"                    # ← Your iOS bundle ID
SIMULATOR_DEVICE="iPhone 16 Pro"                   # ← Your simulator name
```

**How to find your values:**
```bash
# Your username
whoami

# Your bundle ID (Flutter)
grep "PRODUCT_BUNDLE_IDENTIFIER" your-flutter-app/ios/Runner.xcodeproj/project.pbxproj | head -1

# Available simulator names
xcrun simctl list devices available | grep iPhone
```

**Step 3: Run setup**
```bash
chmod +x scripts/setup.sh
./scripts/setup.sh
```

**Step 4: Boot simulator**
```bash
# Use the EXACT name from 'xcrun simctl list devices available'
xcrun simctl boot "iPhone 16 Pro" && open -a Simulator
```

**Step 5: Start Claude Code**
```bash
cd /path/to/your-flutter-app
claude
```

**Step 6: Explore!**
```
/explore Discover all screens and find bugs
```

---

### For React Native + Expo Apps (PocketShield)

**Step 1: Clone AI-Tester**
```bash
git clone https://github.com/fitaiapp/AI-Tester.git
cd AI-Tester
```

**Step 2: Configure paths**

Open `scripts/pocketshield-setup.sh` and edit the top section:
```bash
# ─── CONFIGURATION ─── (Edit these 4 lines)
TESTER_ROOT="/Users/YOUR_USERNAME/AI-Tester"           # ← Path to this repo
APP_ROOT="/Users/YOUR_USERNAME/your-react-native-app"  # ← Path to your RN app
BUNDLE_ID_IOS="com.yourcompany.app"                    # ← iOS bundle ID
PACKAGE_NAME_ANDROID="com.yourcompany.app"             # ← Android package name
```

**How to find your values:**
```bash
# Your username
whoami

# Your bundle ID + package name (React Native + Expo)
cat your-react-native-app/app.json | grep -A1 "bundleIdentifier\|package"
# OR
cat your-react-native-app/app.config.js  # Look for ios.bundleIdentifier and android.package
```

**Step 3: Run setup**
```bash
chmod +x scripts/pocketshield-setup.sh
./scripts/pocketshield-setup.sh
```

**Step 4: Boot devices**
```bash
# iOS Simulator
xcrun simctl list devices available | grep iPhone     # Find exact name
xcrun simctl boot "iPhone 16 Pro" && open -a Simulator

# Android Emulator
# Open Android Studio → Tools → Device Manager → Press Play on an emulator
# OR if you have an AVD configured:
emulator -avd Pixel_7_API_34 &
```

**Step 5: Start Expo dev server WITH MCP**
```bash
cd /path/to/your-react-native-app
EXPO_UNSTABLE_MCP_SERVER=1 npx expo start
```

> ⚠️ The `EXPO_UNSTABLE_MCP_SERVER=1` flag is **required** for AI testing. Without it, Claude cannot tap elements by testID or take screenshots through Expo MCP.

**Step 6: Start Claude Code (separate terminal)**
```bash
cd /path/to/your-react-native-app
claude
```

**Step 7: Explore!**
```
/ps-explore Discover all screens on both platforms
```

---

## How to Customize for YOUR App

### If You're Using an Existing Script

All you need to change are the **4 variables at the top** of the setup script:

```bash
TESTER_ROOT="/Users/YOUR_USERNAME/AI-Tester"   # Where this repo lives
APP_ROOT="/Users/YOUR_USERNAME/your-app"        # Where your app code lives
BUNDLE_ID="com.your.app"                        # From app.json / Xcode project
SIMULATOR_DEVICE="iPhone 16 Pro"                # From: xcrun simctl list devices
```

After changing these, run the script. It automatically:
- Creates all directories
- Writes CLAUDE.md with your paths
- Creates slash commands with your paths hardcoded
- Installs MCP servers
- Initializes bug tracker and screen map

### If You Want to Add a New App

1. **Copy an existing script** and rename it:
   ```bash
   cp scripts/pocketshield-setup.sh scripts/my-new-app-setup.sh
   ```

2. **Edit the config section** at the top with your paths and bundle IDs

3. **Update the CLAUDE.md section** in the script:
   - Change the project description
   - Update build/run commands for your app
   - Update the navigation map section

4. **Update slash command prefixes** (optional):
   - Find/replace `/ps-` with `/myapp-` (or any prefix)
   - This prevents conflicts if testing multiple apps

5. **Update the skill file** with your tech stack and project details

6. **Run the script**:
   ```bash
   chmod +x scripts/my-new-app-setup.sh
   ./scripts/my-new-app-setup.sh
   ```

### Making Your App Testable by Claude

The most important thing: **Claude needs identifiers on your UI elements.**

**Flutter:**
```dart
// Add Key() to every interactive widget
ElevatedButton(
  key: const Key('loginButton'),
  onPressed: () => login(),
  child: Text('Login'),
)

// Add Semantics() for accessibility
Semantics(
  label: 'Login Button',
  button: true,
  child: ElevatedButton(...)
)
```

**React Native:**
```tsx
// Add testID to every interactive element
<TouchableOpacity testID="login-button" onPress={onLogin}>
  <Text>Login</Text>
</TouchableOpacity>

// Add accessibilityLabel for screen readers
<TouchableOpacity
  testID="login-button"
  accessibilityLabel="Log in to your account"
  accessibilityRole="button"
  onPress={onLogin}>
  <Text>Login</Text>
</TouchableOpacity>
```

> 💡 **Rule of thumb:** If a human can tap it, Claude needs a `testID` (RN) or `Key()` (Flutter) to find it.

---

## Slash Commands Reference

### Flutter Apps (Repzey)

| Command | What It Does |
|---------|-------------|
| `/explore` | AI walks through every screen, taps everything, finds edge cases, logs bugs |
| `/generate-tests {target}` | Reads source code → generates widget tests + integration tests + test case docs |
| `/regression {full\|quick}` | Runs all tests, AI re-tests every screen, verifies fixed bugs, compares with last run |
| `/bug-report {description}` | Screenshots current state, reads accessibility tree, creates bug entry |
| `/fix-and-verify {BUG-ID}` | Reads bug, finds root cause, patches code, hot reloads, verifies fix |
| `/accessibility-audit` | WCAG 2.1 Level AA audit on every screen with code fix suggestions |

### React Native + Expo Apps (PocketShield)

| Command | What It Does |
|---------|-------------|
| `/ps-explore` | Same as above, but tests on **both iOS + Android** simultaneously |
| `/ps-generate-tests {target}` | Generates **Jest + Maestro YAML** tests + test case docs |
| `/ps-regression {full\|quick}` | Jest + Maestro + AI testing on both platforms + security regression |
| `/ps-bug-report {description}` | Captures bug with **platform tag** (iOS / Android / Both) |
| `/ps-fix-and-verify {BUG-ID}` | Fixes bug, Expo hot reloads automatically, verifies on both platforms |
| `/ps-accessibility-audit` | Audits both platforms, checks `testID`, `accessibilityLabel`, contrast |

### Example Prompts (Paste into Claude Code)

```
# First-time exploration
/ps-explore Discover all screens, test every button, find bugs

# Generate tests for a specific screen
/ps-generate-tests login screen

# Generate tests for everything
/ps-generate-tests all screens

# Quick regression after a code change
/ps-regression quick — focus on auth flows

# Full weekly regression
/ps-regression full

# Fix a specific bug
/ps-fix-and-verify BUG-3

# Chaos/monkey testing
/ps-explore Perform chaos testing — random taps, rapid interactions, 
XSS in text fields, try to crash the app

# First-time user experience test
/ps-explore Act as a first-time user who knows nothing about the app.
Go through onboarding, note every moment of confusion.
```

---

## MCP Servers Explained

MCP (Model Context Protocol) servers are the **bridge** between Claude and your simulator/emulator. They give Claude the ability to tap, type, swipe, and take screenshots.

| MCP Server | What It Does | For |
|------------|-------------|-----|
| **expo-mcp** (official) | Tap by testID, screenshots, find elements, Expo docs | React Native + Expo 54 |
| **ios-simulator-mcp** | Boot/kill simulator, tap by coordinates, swipe, type, screenshot, accessibility tree | iOS (any framework) |
| **android-debug-bridge-mcp** | ADB commands — tap, type, screenshot, install APK, UI dump | Android (any framework) |
| **mobile-mcp** | Cross-platform mobile control | iOS + Android |
| **dart mcp-server** | Hot reload, widget tree, dependencies | Flutter |
| **testwire_mcp** | Step-by-step Flutter integration tests with retry | Flutter |
| **mcp-react-native-expo** | Code analysis, security audit, accessibility, refactoring | React Native |

### How to verify MCP servers are working

```bash
# Inside Claude Code, run:
/mcp

# You should see all installed servers listed with ✅ status
```

### How to reinstall a server

```bash
claude mcp remove server-name
claude mcp add server-name -- npx -y server-package-name
```

---

## How the Bug Tracker Works

Every bug goes through this lifecycle:

```
╔══════════╗    ╔══════════════╗    ╔═══════╗    ╔══════════╗
║   OPEN   ║ →  ║ IN_PROGRESS  ║ →  ║ FIXED ║ →  ║ VERIFIED ║ ✅
╚══════════╝    ╚══════════════╝    ╚═══════╝    ╚══════════╝
                                        │
                                        ↓ (if /regression finds it broken again)
                                   ╔════════════╗
                                   ║ REGRESSION ║ 🔴
                                   ╚════════════╝
```

- **OPEN** → Bug discovered, not yet being worked on
- **IN_PROGRESS** → Someone is fixing it
- **FIXED** → Code change made, awaiting verification
- **VERIFIED** → `/regression` confirmed the fix holds
- **REGRESSION** → Was fixed, but broke again (highest priority!)

### Severity Levels

| Level | Meaning | Example |
|-------|---------|---------|
| **P0** | App crash / data loss | Tap login → app crashes |
| **P1** | Feature broken | Cannot submit form, navigation dead |
| **P2** | UI or accessibility issue | Button overlaps text, missing label |
| **P3** | Cosmetic | Wrong color, minor spacing |

The bug tracker file (`bugs.md`) has a dashboard at the top with counts, automatically updated by the slash commands.

---

## Daily Workflow

### After Every Code Change

```bash
# Terminal 1: Your app running
cd /path/to/your-app
EXPO_UNSTABLE_MCP_SERVER=1 npx expo start   # (RN) or just have simulator open (Flutter)

# Terminal 2: Claude Code
cd /path/to/your-app
claude

# In Claude Code:
/ps-regression quick    # (or /regression quick for Flutter)
```

### Weekly Full Suite

```
/ps-explore Focus on edge cases and stress testing
/ps-regression full
/ps-accessibility-audit all screens
```

### After a Bug Fix

```
/ps-fix-and-verify BUG-5
```

### Commit Test Results

```bash
cd /path/to/AI-Tester
git add -A
git commit -m "Regression: 2026-02-24 — Pass rate: 94%"
git push origin main
```

---

## Directory Structure

### AI-Tester (This Repo)
```
AI-Tester/
├── README.md                            ← You're reading this
├── scripts/
│   ├── setup.sh                         ← Flutter (Repzey) setup
│   └── pocketshield-setup.sh            ← React Native (PocketShield) setup
│
├── pocketshield/                        ← PocketShield testing artifacts
│   ├── bug-tracker/
│   │   └── bugs.md                      ← Bug database with dashboard
│   ├── test-cases/
│   │   ├── screen-map.md                ← All screens + testID registry
│   │   ├── login_test_cases.md          ← (generated by /ps-generate-tests)
│   │   └── ...
│   ├── screenshots/
│   │   ├── ios/                         ← iOS screenshots
│   │   └── android/                     ← Android screenshots
│   ├── reports/
│   │   ├── exploration-2026-02-24.md    ← (generated by /ps-explore)
│   │   ├── regression-2026-02-24.md     ← (generated by /ps-regression)
│   │   └── accessibility-audit-....md   ← (generated by /ps-accessibility-audit)
│   ├── baselines/
│   │   ├── ios/                         ← Visual regression baselines
│   │   └── android/
│   └── maestro-flows/                   ← Copies of Maestro YAML flows
│
├── repzey/                              ← (created by setup.sh for Flutter app)
│   ├── bug-tracker/
│   ├── test-cases/
│   ├── screenshots/
│   ├── reports/
│   └── baselines/
│
└── .gitignore
```

### Your App Repo (Created by Setup Script)
```
your-app/
├── CLAUDE.md                            ← AI agent brain — paths, commands, protocols
├── .claude/
│   ├── commands/
│   │   ├── ps-explore.md                ← /ps-explore slash command
│   │   ├── ps-generate-tests.md
│   │   ├── ps-regression.md
│   │   ├── ps-bug-report.md
│   │   ├── ps-fix-and-verify.md
│   │   └── ps-accessibility-audit.md
│   └── skills/
│       └── rn-tester/                   ← (or ios-tester for Flutter)
│           └── SKILL.md                 ← Auto-invoked testing skill
├── __tests__/                           ← (RN) or test/ (Flutter) — generated tests
├── maestro/                             ← (RN only) Maestro E2E YAML flows
├── jest.setup.js                        ← (RN only) Firebase/PostHog mocks
├── test_driver/                         ← (Flutter only) Integration test driver
└── src/ or lib/                         ← Your app source code
```

---

## Troubleshooting

### "Invalid device or device pair"
The simulator name doesn't match exactly. Find the correct name:
```bash
xcrun simctl list devices available | grep iPhone
```
Use the **exact** name shown (e.g., `iPhone 16 Pro`, not `iPhone16Pro`).

### "No connected devices" / "No emulator running"
```bash
# iOS
xcrun simctl boot "iPhone 16 Pro" && open -a Simulator

# Android
adb devices                          # Check if emulator is listed
# If empty, start from Android Studio or:
emulator -list-avds                  # List available AVDs
emulator -avd YOUR_AVD_NAME &       # Start one
```

### MCP server not connecting
```bash
# Check status
claude
/mcp

# Reinstall
claude mcp remove server-name
claude mcp add server-name -- npx -y server-package-name

# Restart Claude Code after adding servers
exit
claude
```

### Expo MCP not working (React Native)
1. Make sure dev server is running with `EXPO_UNSTABLE_MCP_SERVER=1`
2. Make sure you're logged in: `npx expo whoami`
3. Make sure `expo-mcp` is installed: `npx expo install expo-mcp --dev`
4. Reconnect in Claude Code: `/mcp`

### "Cannot find testID / element not found"
Your UI element doesn't have a `testID` (RN) or `Key()` (Flutter). Add one:

**React Native:**
```tsx
<TouchableOpacity testID="my-button" onPress={onPress}>
```

**Flutter:**
```dart
ElevatedButton(key: const Key('myButton'), onPressed: onPress, ...)
```

### Claude takes wrong action / taps wrong place
- **iOS**: The simulator renders at 3x Retina scale, but taps use 1x logical points. Claude should use `ui_describe_all` for positions, not screenshot pixels.
- **Android**: Use `adb shell uiautomator dump` for element positions.
- **React Native**: Use Expo MCP's `automation_tap_by_testid` instead of coordinate-based taps.

### "pumpAndSettle timed out" (Flutter only)
The widget has an ongoing animation. Use:
```dart
await tester.pump(const Duration(seconds: 2)); // Instead of pumpAndSettle
```

### Jest tests fail with import errors (React Native)
Check `jest.setup.js` for missing mocks. Common ones needed:
- `@react-native-firebase/auth`
- `@react-native-firebase/analytics`
- `react-native-reanimated`
- `expo-router`

---

## FAQ

**Q: Do I need to pay for anything?**
A: Claude Code requires an Anthropic API key (paid). Expo MCP's full features require an EAS paid plan. Maestro, MCP servers, and all testing tools are free.

**Q: Can I use this on Windows/Linux?**
A: Android testing works on any OS. iOS testing requires macOS (Xcode + iOS Simulator).

**Q: How does Claude interact with the simulator?**
A: Through MCP (Model Context Protocol) servers. These run locally on your Mac and expose tools like "tap at coordinates", "take screenshot", "read accessibility tree" to Claude via a standardized protocol.

**Q: Will Claude break my app code?**
A: The `/fix-and-verify` command does edit source code. You can review all changes before committing. Claude Code shows diffs and asks for approval before making edits (unless you've configured auto-approve).

**Q: Can I test multiple apps from the same AI-Tester repo?**
A: Yes! Each app gets its own folder inside AI-Tester (e.g., `pocketshield/`, `repzey/`). Slash commands use different prefixes (`/ps-` vs `/`) to avoid conflicts.

**Q: How accurate is Claude's bug finding?**
A: Claude is excellent at finding crashes, broken navigation, missing labels, and edge case failures. It's less reliable at subjective UI opinions (e.g., "this color looks off"). Use it as a first pass, then review its reports.

**Q: Can I run this in CI/CD?**
A: The Maestro flows (React Native) and Flutter integration tests can run in CI. The AI autonomous exploration requires Claude Code running interactively, so it's best for local development. For CI, use the generated test code.

**Q: What models does Claude Code use?**
A: Claude Opus 4.6 and Sonnet 4.5. Opus is used by default for complex reasoning (like autonomous testing). Sonnet is used when Opus usage is high.

---

## Contributing

To add support for a new framework:

1. Create a new setup script in `scripts/`
2. Follow the pattern: config section → directory creation → CLAUDE.md → slash commands → skill → MCP servers
3. The key framework-specific pieces are:
   - Build/run commands (in CLAUDE.md)
   - Element targeting strategy (testID vs Key vs accessibilityLabel)
   - Test code generation (Jest vs Flutter test vs XCTest)
   - E2E framework (Maestro vs integration_test vs Detox)
4. Submit a PR

---

## License

MIT — Use freely, modify freely, test everything.

---

*Built by [Abhay Kumar Prasad](https://iabhay.com) — Staff Engineer, Security & Compliance*
