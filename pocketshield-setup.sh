#!/bin/bash
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# POCKETSHIELD AI TESTING SYSTEM — MASTER SETUP SCRIPT
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
#
# Tech Stack: React Native 0.81 + Expo 54 + TypeScript
#             Firebase Auth · PostHog · Crashlytics
#
# Two repos, one system:
#   AI-Tester     → /Users/ab-ha-y/AI-Tester        (shared testing infra)
#   PocketShield  → /Users/ab-ha-y/PocketShield      (app source code)
#
# Platforms: iOS (Simulator) + Android (Emulator)
#
# Run: cd /Users/ab-ha-y/AI-Tester && chmod +x scripts/pocketshield-setup.sh && ./scripts/pocketshield-setup.sh
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

set -e

# ─── CONFIGURATION ───────────────────────────────────────────
TESTER_ROOT="/Users/ab-ha-y/AI-Tester"
APP_ROOT="/Users/ab-ha-y/PocketShield"
BUNDLE_ID_IOS="com.pocketshield.app"          # ← UPDATE with real bundle ID
PACKAGE_NAME_ANDROID="com.pocketshield.app"   # ← UPDATE with real package name
# Check app.json or app.config.js for: "ios.bundleIdentifier" and "android.package"
# ─────────────────────────────────────────────────────────────

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🛡️  POCKETSHIELD AI TESTING SYSTEM — SETUP"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "  AI-Tester repo     : $TESTER_ROOT"
echo "  PocketShield app   : $APP_ROOT"
echo "  iOS Bundle ID      : $BUNDLE_ID_IOS"
echo "  Android Package    : $PACKAGE_NAME_ANDROID"
echo ""

# ─── PREFLIGHT CHECKS ───────────────────────────────────────
echo "🔍 Preflight checks..."

if [ ! -d "$APP_ROOT" ]; then
  echo "  ❌ PocketShield not found at $APP_ROOT"; exit 1
fi
echo "  ✅ PocketShield found at $APP_ROOT"

if [ ! -d "$TESTER_ROOT" ]; then
  echo "  ❌ AI-Tester not found at $TESTER_ROOT"; exit 1
fi
echo "  ✅ AI-Tester found at $TESTER_ROOT"

command -v node >/dev/null 2>&1 || { echo "  ❌ Node.js not found"; exit 1; }
echo "  ✅ Node.js: $(node --version)"

command -v npx >/dev/null 2>&1 && echo "  ✅ npx available"

command -v xcrun >/dev/null 2>&1 && echo "  ✅ Xcode CLI tools available" || echo "  ⚠️  Xcode CLI not found (iOS testing won't work)"

command -v adb >/dev/null 2>&1 && echo "  ✅ ADB available (Android)" || echo "  ⚠️  ADB not found (install Android Studio for Android testing)"

command -v claude >/dev/null 2>&1 && echo "  ✅ Claude Code installed" || echo "  ⚠️  Claude Code not found. Run: npm install -g @anthropic-ai/claude-code"

# Check if Maestro is installed
command -v maestro >/dev/null 2>&1 && echo "  ✅ Maestro installed: $(maestro --version 2>/dev/null || echo 'yes')" || echo "  ⚠️  Maestro not found (will install)"

echo ""

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# PART 1: CREATE AI-TESTER/POCKETSHIELD DIRECTORY STRUCTURE
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo "📁 Creating AI-Tester/pocketshield directory structure..."

cd "$TESTER_ROOT"

mkdir -p pocketshield/bug-tracker
mkdir -p pocketshield/test-cases
mkdir -p pocketshield/screenshots/ios
mkdir -p pocketshield/screenshots/android
mkdir -p pocketshield/reports
mkdir -p pocketshield/baselines/ios
mkdir -p pocketshield/baselines/android
mkdir -p pocketshield/maestro-flows

echo "  ✅ AI-Tester/pocketshield directories created"

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# PART 2: CREATE APP-SIDE DIRECTORIES
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo "📁 Creating testing config in PocketShield app..."

cd "$APP_ROOT"

mkdir -p .claude/commands
mkdir -p .claude/skills/rn-tester
mkdir -p __tests__/components
mkdir -p __tests__/screens
mkdir -p __tests__/flows
mkdir -p maestro

echo "  ✅ PocketShield testing directories created"

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# PART 3: WRITE CLAUDE.md
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo "🧠 Writing CLAUDE.md..."

cat > "$APP_ROOT/CLAUDE.md" << 'CLAUDEEOF'
# CLAUDE.md — PocketShield Automated Testing System

## Project
PocketShield is a security/privacy app built with React Native 0.81 + Expo 54 (TypeScript).
- iOS Bundle ID: com.pocketshield.app
- Android Package: com.pocketshield.app
- Auth: Firebase (Email/Password + Email Verification)
- Analytics: PostHog + Firebase Analytics
- Crash Reporting: Firebase Crashlytics

## Paths
| What | Where |
|------|-------|
| **App source** | /Users/ab-ha-y/PocketShield |
| **App components** | /Users/ab-ha-y/PocketShield/src/ (or app/) |
| **Bug tracker** | /Users/ab-ha-y/AI-Tester/pocketshield/bug-tracker/bugs.md |
| **Test cases** | /Users/ab-ha-y/AI-Tester/pocketshield/test-cases/ |
| **Screenshots (iOS)** | /Users/ab-ha-y/AI-Tester/pocketshield/screenshots/ios/ |
| **Screenshots (Android)** | /Users/ab-ha-y/AI-Tester/pocketshield/screenshots/android/ |
| **Reports** | /Users/ab-ha-y/AI-Tester/pocketshield/reports/ |
| **Baselines** | /Users/ab-ha-y/AI-Tester/pocketshield/baselines/ |
| **Maestro flows** | /Users/ab-ha-y/AI-Tester/pocketshield/maestro-flows/ |
| **Jest tests** | /Users/ab-ha-y/PocketShield/__tests__/ |
| **In-app Maestro** | /Users/ab-ha-y/PocketShield/maestro/ |

## Tech Stack
- Framework: React Native 0.81 + Expo SDK 54
- Language: TypeScript / JavaScript
- Navigation: React Navigation (likely) — check app code
- State: Check for Redux, Zustand, Context, or MobX
- Testing: Jest + React Native Testing Library + Maestro (E2E)

## Build & Run Commands

### Development Server (Expo)
```bash
cd /Users/ab-ha-y/PocketShield

# Start Expo dev server WITH MCP capabilities (required for AI testing)
EXPO_UNSTABLE_MCP_SERVER=1 npx expo start

# iOS Simulator
npx expo run:ios --device "iPhone 16 Pro"
# OR press 'i' in the Expo CLI

# Android Emulator
npx expo run:android
# OR press 'a' in the Expo CLI
```

### Native Builds (for Maestro E2E testing)
```bash
# iOS — build .app for simulator
npx expo run:ios --device "iPhone 16 Pro" --configuration Debug

# Android — build debug APK
npx expo run:android --variant debug
# APK location: android/app/build/outputs/apk/debug/app-debug.apk

# OR use EAS Build
eas build --platform ios --profile development
eas build --platform android --profile development
```

## Testing Layers

### Layer 1: Unit Tests (Jest) — No device needed
```bash
npx jest --watchAll=false
npx jest __tests__/components/
npx jest --coverage
```

### Layer 2: Component Tests (React Native Testing Library) — No device needed
```bash
npx jest __tests__/screens/
```

### Layer 3: E2E Tests (Maestro) — Needs simulator/emulator
```bash
# Run single flow
maestro test maestro/login-flow.yaml

# Run all flows
maestro test maestro/

# Run with specific device
maestro test --device "iPhone 16 Pro" maestro/login-flow.yaml
```

### Layer 4: AI Autonomous Testing (Claude Code + MCP) — Needs simulator/emulator
Uses Expo MCP, ios-simulator-mcp, android-debug-bridge-mcp, mobile-mcp
Claude explores app, taps by testID, takes screenshots, finds bugs

## MCP Testing Protocol

### Expo MCP (React Native Level — PREFERRED for UI testing)
- `automation_take_screenshot` — Screenshot at React Native level
- `automation_find_view_by_testid` — Find element by testID prop
- `automation_tap_by_testid` — Tap element by testID prop
- Requires: Dev server running with `EXPO_UNSTABLE_MCP_SERVER=1`

### ios-simulator-mcp / android-debug-bridge-mcp (OS Level — FALLBACK)
- Use for simulator lifecycle, app install/launch, system-level taps
- Use coordinates from accessibility tree, NOT from screenshots

### Critical: testID is EVERYTHING
```tsx
// ❌ BAD — Claude can't find this
<TouchableOpacity onPress={onLogin}>
  <Text>Log In</Text>
</TouchableOpacity>

// ✅ GOOD — Claude finds by testID
<TouchableOpacity testID="login-button" onPress={onLogin}>
  <Text>Log In</Text>
</TouchableOpacity>

// ✅ ALSO GOOD — accessible label
<TouchableOpacity
  testID="login-button"
  accessibilityLabel="Log in to your account"
  accessibilityRole="button"
  onPress={onLogin}>
  <Text>Log In</Text>
</TouchableOpacity>
```

### When a bug is found:
1. Screenshot immediately → save to AI-Tester/pocketshield/screenshots/{platform}/
2. Read accessibility tree / testID elements
3. Check Expo logs or Crashlytics
4. Append to /Users/ab-ha-y/AI-Tester/pocketshield/bug-tracker/bugs.md
5. Severity: P0=crash, P1=broken feature, P2=UI issue, P3=cosmetic

### Bug Entry Template:
```
### BUG-{number}: {title}
- **Status**: OPEN
- **Severity**: P0 | P1 | P2 | P3
- **Platform**: iOS | Android | Both
- **Screen**: {screen name}
- **Date Found**: {date}
- **Steps to Reproduce**:
  1. {step}
- **Expected**: {what should happen}
- **Actual**: {what actually happens}
- **Screenshot**: screenshots/{platform}/{filename}
- **Error Log**: {errors from console/Crashlytics}
- **testID affected**: {testIDs involved}
- **Fix**: _pending_
- **Verified**: _pending_
```

## App Navigation Map
_Run /ps-explore to auto-populate this section_

## Slash Commands
- `/ps-explore` — Autonomous app exploration (both platforms)
- `/ps-generate-tests` — Auto-create Jest + Maestro test code
- `/ps-regression` — Full regression suite with comparison
- `/ps-bug-report` — Capture bug from current screen
- `/ps-fix-and-verify` — Fix a bug, reload, verify
- `/ps-accessibility-audit` — WCAG 2.1 audit
CLAUDEEOF

echo "  ✅ CLAUDE.md written"

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# PART 4: WRITE SLASH COMMANDS
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo "⚡ Writing slash commands..."

# ── /ps-explore ──────────────────────────────────────────────
cat > "$APP_ROOT/.claude/commands/ps-explore.md" << 'EXPLOREEOF'
---
description: Autonomously explore PocketShield on iOS Simulator AND Android Emulator — discover all screens, test every interaction, find bugs
allowed-tools: Read, Write, Bash, Glob, Grep, ios-simulator, mobile-mcp, android-debug-bridge-mcp, expo-mcp, mcp-react-native-expo
---

# PocketShield Autonomous Exploration Agent

You are an expert QA tester for a React Native + Expo 54 app. Explore PocketShield like a real human user.

## PATHS
- App source: /Users/ab-ha-y/PocketShield
- Screenshots iOS: /Users/ab-ha-y/AI-Tester/pocketshield/screenshots/ios/
- Screenshots Android: /Users/ab-ha-y/AI-Tester/pocketshield/screenshots/android/
- Screen map: /Users/ab-ha-y/AI-Tester/pocketshield/test-cases/screen-map.md
- Bug tracker: /Users/ab-ha-y/AI-Tester/pocketshield/bug-tracker/bugs.md
- Reports: /Users/ab-ha-y/AI-Tester/pocketshield/reports/

## Phase 1: Setup (iOS)
1. Check iOS simulator: `xcrun simctl list devices booted`
   If none: boot one: `xcrun simctl boot "iPhone 16 Pro" && open -a Simulator`
   (If "Invalid device", run `xcrun simctl list devices available | grep iPhone` to find exact name)
2. Start Expo dev server with MCP:
   ```bash
   cd /Users/ab-ha-y/PocketShield
   EXPO_UNSTABLE_MCP_SERVER=1 npx expo start --ios
   ```
   OR if already running, press `i` to open on iOS
3. Wait for app to load on simulator (~10 seconds for first build)

## Phase 2: Setup (Android)
1. Check emulator: `adb devices`
   If none: start from Android Studio OR `emulator -avd Pixel_7_API_34` (adjust name)
2. Run on Android:
   ```bash
   cd /Users/ab-ha-y/PocketShield
   npx expo run:android
   ```
   OR press `a` in Expo CLI

## Phase 3: Screen Discovery (Do for EACH platform)
For EVERY screen you find:
1. **Expo MCP** (preferred): Use `automation_take_screenshot` for screenshot
   **Fallback**: `ui_describe_all` (ios-simulator-mcp) or `adb exec-out screencap -p` (Android)
2. Try to find elements: `automation_find_view_by_testid` for known testIDs
3. Save screenshot → `AI-Tester/pocketshield/screenshots/{platform}/explore_{screen}_{timestamp}.png`
4. Append to `/Users/ab-ha-y/AI-Tester/pocketshield/test-cases/screen-map.md`:
   ```
   ## Screen: {name}
   - Route: {navigation path from home}
   - Platform Tested: iOS / Android / Both
   - testIDs found: {list all testID values}
   - Buttons: {list}
   - Text Inputs: {list with testIDs}
   - Missing testIDs: {elements WITHOUT testID — these need to be added}
   - Navigation: {where user can go from here}
   ```

## Phase 4: Interaction Testing (Both Platforms)
For EVERY interactive element:
1. **Tap via testID** (preferred): `automation_tap_by_testid` with the testID
   **Fallback**: tap by coordinates from accessibility tree
2. Screenshot + verify result after each interaction
3. Edge cases for EVERY text input:
   - Empty submit
   - Very long text (200+ chars)
   - Special characters: `<script>alert('xss')</script>` (security app!)
   - SQL injection: `'; DROP TABLE users; --`
   - Email validation: `notanemail`, `a@b`, `test@test.com`
   - Password edge cases: empty, 1 char, 100 chars, unicode
4. Navigate away → return → verify state
5. Kill app → reopen → verify persistence

## Phase 5: Firebase Auth Flow Testing (CRITICAL for PocketShield)
1. **Sign Up**: valid email + password → verify email sent
2. **Sign Up errors**: existing email, weak password, invalid email
3. **Login**: valid credentials → verify dashboard access
4. **Login errors**: wrong password, unverified email, non-existent account
5. **Password Reset**: request reset, verify flow
6. **Session persistence**: login → kill app → reopen → still logged in?
7. **Logout**: verify complete cleanup

## Phase 6: Platform-Specific Testing
### iOS-only checks:
- Face ID / Touch ID integration (if applicable)
- iOS permission dialogs (notifications, camera, etc.)
- Safe area / notch handling
- Dynamic Type (text scaling)

### Android-only checks:
- Back button behavior (hardware back)
- Android permissions flow
- Different screen sizes (check with `adb shell wm size`)
- ProGuard/R8 obfuscation (does debug build work correctly?)

## Phase 7: Cross-Platform Comparison
Compare screenshots between iOS and Android:
- Same screens should look consistent
- Layout shouldn't break on either platform
- Navigation should work identically
- Note any platform-specific UI differences

## Phase 8: Bug Reporting
For every issue, append to `/Users/ab-ha-y/AI-Tester/pocketshield/bug-tracker/bugs.md`
- Include: platform (iOS/Android/Both), testID, screenshot path
- Update dashboard counts

## Phase 9: Final Report
Create `/Users/ab-ha-y/AI-Tester/pocketshield/reports/exploration-{date}.md`:
```
# PocketShield Exploration Report — {date}

## Summary
- Screens discovered: {count}
- testIDs found: {count}
- Missing testIDs (need to add): {count}
- Bugs found: {by severity and platform}
- Platform coverage: iOS ✅/❌ | Android ✅/❌

## Screen Map Overview
{table}

## testID Coverage
{list of all testIDs found + list of elements needing testIDs}

## Bugs Found
{table with links to bugs.md}

## Cross-Platform Differences
{iOS vs Android differences}

## Recommendations
{what to fix first, what testIDs to add}
```

## Additional focus: $ARGUMENTS
EXPLOREEOF

# ── /ps-generate-tests ──────────────────────────────────────
cat > "$APP_ROOT/.claude/commands/ps-generate-tests.md" << 'GENTESTEOF'
---
description: Auto-generate Jest component tests, Maestro E2E flows, and test case docs for PocketShield screens
allowed-tools: Read, Write, Bash, Glob, Grep, expo-mcp, ios-simulator, android-debug-bridge-mcp
---

# PocketShield Test Generator

Generate comprehensive tests for React Native + Expo 54 app.

## PATHS
- App source: /Users/ab-ha-y/PocketShield/src/ (or /app/)
- Jest tests: /Users/ab-ha-y/PocketShield/__tests__/
- Maestro flows (app): /Users/ab-ha-y/PocketShield/maestro/
- Maestro flows (tester): /Users/ab-ha-y/AI-Tester/pocketshield/maestro-flows/
- Test case docs: /Users/ab-ha-y/AI-Tester/pocketshield/test-cases/
- Screen map: /Users/ab-ha-y/AI-Tester/pocketshield/test-cases/screen-map.md

## Target: $ARGUMENTS

## Phase 1: Analyze Source Code
1. Find source files:
   ```bash
   find /Users/ab-ha-y/PocketShield/src /Users/ab-ha-y/PocketShield/app -name "*.tsx" -o -name "*.ts" -o -name "*.jsx" -o -name "*.js" 2>/dev/null | head -50
   ```
2. Read screen components, understand props, state, navigation
3. Identify existing testIDs in the code:
   ```bash
   grep -rn "testID" /Users/ab-ha-y/PocketShield/src/ /Users/ab-ha-y/PocketShield/app/ 2>/dev/null
   ```
4. Identify Firebase Auth integration points
5. Check navigation structure (React Navigation routes)

## Phase 2: Test Case Document
Create `/Users/ab-ha-y/AI-Tester/pocketshield/test-cases/{target}_test_cases.md`:

Categories (minimum 5 per category):
- **Happy Path**: Normal user flows
- **Auth Tests**: Login, signup, logout, session, password reset
- **Input Validation**: Email format, password rules, empty fields
- **Security Tests**: XSS attempts, injection, token handling (CRITICAL for PocketShield)
- **Edge Cases**: Network off, timeout, rapid taps, back during loading
- **Platform Tests**: iOS-specific, Android-specific behaviors
- **Accessibility**: Labels, roles, contrast

## Phase 3: Jest Component Tests
Create `/Users/ab-ha-y/PocketShield/__tests__/screens/{Target}Screen.test.tsx`:

```typescript
import React from 'react';
import { render, fireEvent, waitFor } from '@testing-library/react-native';
import { NavigationContainer } from '@react-navigation/native';
import TargetScreen from '../../src/screens/TargetScreen';

// Wrap with providers as needed
const renderWithProviders = (component: React.ReactElement) => {
  return render(
    <NavigationContainer>
      {component}
    </NavigationContainer>
  );
};

describe('TargetScreen', () => {
  it('renders correctly', () => {
    const { getByTestId } = renderWithProviders(<TargetScreen />);
    expect(getByTestId('target-screen')).toBeTruthy();
  });

  it('handles user interaction', async () => {
    const { getByTestId } = renderWithProviders(<TargetScreen />);
    fireEvent.press(getByTestId('action-button'));
    await waitFor(() => {
      expect(getByTestId('result-text')).toBeTruthy();
    });
  });

  // ... more tests per test case document
});
```

Include tests for:
- Component rendering with default props
- User interactions (press, type, scroll)
- Loading states
- Error states
- Navigation
- Firebase Auth mocking (mock `@react-native-firebase/auth`)

## Phase 4: Maestro E2E Flows (YAML)
Create Maestro flows in BOTH locations:

**In-app** (`/Users/ab-ha-y/PocketShield/maestro/{target}-flow.yaml`):
```yaml
appId: com.pocketshield.app
---
- launchApp
- assertVisible: "Welcome"  # or use testID
- tapOn:
    id: "login-button"     # testID reference
- inputText:
    id: "email-input"
    text: "test@example.com"
- inputText:
    id: "password-input"
    text: "SecurePass123!"
- tapOn:
    id: "submit-button"
- assertVisible: "Dashboard"
- screenshot: "/Users/ab-ha-y/AI-Tester/pocketshield/screenshots/maestro_{flow}_{step}"
```

**AI-Tester** (copy for tracking): `/Users/ab-ha-y/AI-Tester/pocketshield/maestro-flows/{target}-flow.yaml`

Create flows for:
- login-flow.yaml
- signup-flow.yaml
- main-feature-flow.yaml
- settings-flow.yaml
- logout-flow.yaml
- error-states-flow.yaml

## Phase 5: testID Audit
Scan all source files and list:
- ✅ Elements WITH testID (ready for automation)
- ❌ Elements WITHOUT testID (need to be added)

Create a PR-ready list of testID additions:
```
File: src/screens/LoginScreen.tsx
Line 45: <TouchableOpacity onPress={...}> → ADD testID="login-button"
Line 52: <TextInput placeholder="Email"> → ADD testID="email-input"
```

## Phase 6: Report
- Jest tests generated: {count}
- Maestro flows generated: {count}
- Test cases documented: {count}
- testIDs missing: {count with exact locations}
- Run commands:
  - `cd /Users/ab-ha-y/PocketShield && npx jest`
  - `maestro test maestro/`
GENTESTEOF

# ── /ps-regression ───────────────────────────────────────────
cat > "$APP_ROOT/.claude/commands/ps-regression.md" << 'REGEOF'
---
description: Full regression suite for PocketShield — Jest + Maestro + AI exploration on both platforms
allowed-tools: Read, Write, Bash, Glob, Grep, ios-simulator, android-debug-bridge-mcp, mobile-mcp, expo-mcp, mcp-react-native-expo
---

# PocketShield Regression Test Suite

## PATHS
- App: /Users/ab-ha-y/PocketShield
- Bug tracker: /Users/ab-ha-y/AI-Tester/pocketshield/bug-tracker/bugs.md
- Test cases: /Users/ab-ha-y/AI-Tester/pocketshield/test-cases/
- Screenshots: /Users/ab-ha-y/AI-Tester/pocketshield/screenshots/
- Reports: /Users/ab-ha-y/AI-Tester/pocketshield/reports/
- Baselines: /Users/ab-ha-y/AI-Tester/pocketshield/baselines/

## Mode: $ARGUMENTS
(e.g., "full", "quick", "ios-only", "android-only", "auth-only")

## Pre-Flight
1. iOS: `xcrun simctl list devices booted` → boot if needed
2. Android: `adb devices` → start emulator if needed
3. Start Expo with MCP:
   ```bash
   cd /Users/ab-ha-y/PocketShield
   EXPO_UNSTABLE_MCP_SERVER=1 npx expo start
   ```
4. Create report file

## Phase 1: Jest Tests (No device needed — fast)
```bash
cd /Users/ab-ha-y/PocketShield

# Run all Jest tests with coverage
npx jest --watchAll=false --coverage --forceExit 2>&1 | tee /Users/ab-ha-y/AI-Tester/pocketshield/reports/jest-output.txt
```
Parse: total / passed / failed / coverage %

## Phase 2: Maestro E2E Tests
```bash
cd /Users/ab-ha-y/PocketShield

# iOS
maestro test --device "iPhone 16 Pro" maestro/ 2>&1 | tee /Users/ab-ha-y/AI-Tester/pocketshield/reports/maestro-ios-output.txt

# Android
maestro test --device "emulator-5554" maestro/ 2>&1 | tee /Users/ab-ha-y/AI-Tester/pocketshield/reports/maestro-android-output.txt
```
Parse: flows passed / failed per platform

## Phase 3: AI Screen-by-Screen Testing (Both Platforms)
Read screen map. For EACH screen on EACH platform:
1. Navigate there
2. Screenshot → save to platform-specific folder
3. Compare with baseline
4. Test every interactive element by testID
5. Record PASS/FAIL

## Phase 4: Firebase Auth Regression (CRITICAL)
Re-test every auth scenario:
1. Login with valid creds → success?
2. Login with wrong password → proper error?
3. Login with unverified email → blocked?
4. Sign up duplicate email → proper error?
5. Password reset flow → email sent?
6. Session persistence → survives app restart?
7. Logout → fully cleaned up?
8. Token refresh → seamless?

## Phase 5: Security Regression (PocketShield-specific)
1. Try XSS in every text input
2. Try SQL injection strings
3. Check if auth tokens are properly stored (not in plain text)
4. Verify HTTPS for all API calls
5. Check if sensitive data appears in logs: `adb logcat | grep -i password` (Android)
6. Verify ProGuard/R8 obfuscation (Android release build)

## Phase 6: Bug Verification
Read bugs.md:
- **FIXED** bugs → re-test → VERIFIED or REGRESSION
- **OPEN** bugs → still reproducible?
- Update dashboard counts

## Phase 7: Regression Report
Create `/Users/ab-ha-y/AI-Tester/pocketshield/reports/regression-{date}.md`:

```
# PocketShield Regression Report — {date}

## Summary
| Category | Passed | Failed | Skipped | Total |
|----------|--------|--------|---------|-------|
| Jest Unit Tests | | | | |
| Jest Component Tests | | | | |
| Maestro E2E (iOS) | | | | |
| Maestro E2E (Android) | | | | |
| AI Screen Tests (iOS) | | | | |
| AI Screen Tests (Android) | | | | |
| Auth Tests | | | | |
| Security Tests | | | | |
| **TOTAL** | | | | |

## Pass Rate: {x}%
## Code Coverage: {x}%

## Platform Comparison
| Test | iOS | Android |
|------|-----|---------|
| {test} | PASS/FAIL | PASS/FAIL |

## New Bugs Found
{table}

## Regressions Detected
{table — CRITICAL}

## Bugs Verified Fixed
{table}

## Security Findings
{any security issues}

## Comparison with Previous Run
{trend}

## Recommendations
{priorities}
```

Commit results:
```bash
cd /Users/ab-ha-y/AI-Tester
git add pocketshield/
git commit -m "PocketShield regression: {date} — Pass rate: {x}%"
```
REGEOF

# ── /ps-bug-report ───────────────────────────────────────────
cat > "$APP_ROOT/.claude/commands/ps-bug-report.md" << 'BUGEOF'
---
description: Capture current screen state on iOS/Android and generate detailed bug report for PocketShield
allowed-tools: Read, Write, Bash, ios-simulator, android-debug-bridge-mcp, mobile-mcp, expo-mcp
---

# PocketShield Bug Report Generator

## Context: $ARGUMENTS

## Step 1: Detect Active Platform
- Check iOS: `xcrun simctl list devices booted`
- Check Android: `adb devices`
- Report on whichever is currently active (or both)

## Step 2: Capture State
### iOS:
1. Screenshot via Expo MCP `automation_take_screenshot` (preferred)
   OR: ios-simulator-mcp `screenshot`
   Save → `/Users/ab-ha-y/AI-Tester/pocketshield/screenshots/ios/bug_{timestamp}.png`
2. `ui_describe_all` for accessibility tree

### Android:
1. Screenshot: `adb exec-out screencap -p > /Users/ab-ha-y/AI-Tester/pocketshield/screenshots/android/bug_{timestamp}.png`
2. UI dump: `adb shell uiautomator dump && adb pull /sdcard/window_dump.xml`
3. Logcat errors: `adb logcat -d *:E | tail -30`

## Step 3: Determine Bug Number
Read `/Users/ab-ha-y/AI-Tester/pocketshield/bug-tracker/bugs.md`
Next = BUG-{highest+1}

## Step 4: Append Bug Entry
```
### BUG-{N}: {title}
- **Status**: OPEN
- **Severity**: {P0=crash, P1=broken, P2=UI, P3=cosmetic}
- **Platform**: iOS | Android | Both
- **Screen**: {screen name}
- **Date Found**: {today}
- **Steps to Reproduce**:
  1. Launch PocketShield
  2. {steps}
- **Expected**: {expected}
- **Actual**: {actual}
- **Screenshot**: screenshots/{platform}/bug_{timestamp}.png
- **Error Log**: {from logcat/console}
- **testIDs involved**: {testIDs}
- **Fix**: _pending_
- **Verified**: _pending_
```

## Step 5: Update Dashboard + Confirm
BUGEOF

# ── /ps-fix-and-verify ───────────────────────────────────────
cat > "$APP_ROOT/.claude/commands/ps-fix-and-verify.md" << 'FIXEOF'
---
description: Fix a PocketShield bug, hot reload via Expo, verify on iOS/Android simulator
allowed-tools: Read, Write, Bash, Glob, Grep, ios-simulator, android-debug-bridge-mcp, expo-mcp, mobile-mcp
---

# PocketShield Fix and Verify Agent

## Target Bug: $ARGUMENTS

## Phase 1: Understand
1. Read `/Users/ab-ha-y/AI-Tester/pocketshield/bug-tracker/bugs.md`
2. Find the bug, read screenshot, steps, error log, platform

## Phase 2: Find Root Cause
1. Search source code:
   ```bash
   grep -rn "{relevant_term}" /Users/ab-ha-y/PocketShield/src/ /Users/ab-ha-y/PocketShield/app/ 2>/dev/null
   ```
2. Check the screen component, navigation, state management
3. If auth-related: check Firebase config and auth hooks
4. Explain root cause simply

## Phase 3: Fix
1. Edit source file(s)
2. Add testID props if missing (for future testing)
3. Add accessibilityLabel if missing
4. Ensure fix works for BOTH iOS and Android (no platform-specific hacks unless needed)

## Phase 4: Verify via Expo Hot Reload
Expo dev server auto-reloads on save. If not:
1. Press `r` in Expo CLI to reload
2. OR shake device → "Reload"
3. Navigate to the bug's screen
4. Follow EXACT steps to reproduce
5. Screenshot BEFORE fix (from bug report) vs AFTER fix
6. Test on BOTH platforms if bug was "Both"

## Phase 5: Update Bug Tracker
If FIXED:
- Status: OPEN → FIXED
- Add fix description, date, after-screenshot
- Update dashboard

If NOT fixed:
- Add note about what was tried
- Keep OPEN

## Phase 6: Run Related Tests
```bash
cd /Users/ab-ha-y/PocketShield

# Jest tests for affected component
npx jest __tests__/{related} --watchAll=false

# Maestro flow if exists
maestro test maestro/{related}-flow.yaml
```
FIXEOF

# ── /ps-accessibility-audit ──────────────────────────────────
cat > "$APP_ROOT/.claude/commands/ps-accessibility-audit.md" << 'A11YEOF'
---
description: WCAG 2.1 Level AA accessibility audit on PocketShield — both iOS and Android
allowed-tools: Read, Write, Bash, Glob, Grep, ios-simulator, android-debug-bridge-mcp, mobile-mcp, expo-mcp
---

# PocketShield Accessibility Audit

## PATHS
- Screenshots: /Users/ab-ha-y/AI-Tester/pocketshield/screenshots/
- Report: /Users/ab-ha-y/AI-Tester/pocketshield/reports/accessibility-audit-{date}.md
- Bug tracker: /Users/ab-ha-y/AI-Tester/pocketshield/bug-tracker/bugs.md

## Target: $ARGUMENTS

## For EACH screen on EACH platform:

### React Native Accessibility Check
1. Scan source for accessibility props:
   ```bash
   grep -rn "accessibilityLabel\|accessibilityRole\|accessibilityHint\|accessible" /Users/ab-ha-y/PocketShield/src/ 2>/dev/null
   ```
2. Scan for missing accessibility:
   ```bash
   grep -rn "TouchableOpacity\|Pressable\|Button\|TextInput" /Users/ab-ha-y/PocketShield/src/ 2>/dev/null | grep -v "accessibilityLabel\|testID"
   ```

### Per-Screen Checklist
- [ ] Every button/touchable has `accessibilityLabel`
- [ ] Every button/touchable has `accessibilityRole`
- [ ] Every image has `accessibilityLabel` (alt text)
- [ ] Every TextInput has associated label
- [ ] testID present on all interactive elements
- [ ] Color contrast >= 4.5:1 (analyze screenshot)
- [ ] Touch targets >= 44x44 points
- [ ] Dynamic Type / font scaling works
- [ ] Screen reader navigation order is logical

### iOS-Specific (VoiceOver)
- [ ] VoiceOver reads all elements correctly
- [ ] Focus order follows visual layout
- [ ] Swipe gestures don't interfere with VoiceOver

### Android-Specific (TalkBack)
- [ ] TalkBack reads all elements correctly
- [ ] contentDescription on all images
- [ ] importantForAccessibility set correctly

## Generate Report + Code Fixes
For each issue, provide the exact JSX fix:
```tsx
// Before (inaccessible)
<TouchableOpacity onPress={onPress}>
  <Image source={icon} />
</TouchableOpacity>

// After (accessible)
<TouchableOpacity
  testID="action-button"
  accessibilityLabel="Perform action"
  accessibilityRole="button"
  onPress={onPress}>
  <Image source={icon} accessibilityLabel="Action icon" />
</TouchableOpacity>
```

Save report to `/Users/ab-ha-y/AI-Tester/pocketshield/reports/accessibility-audit-{date}.md`
Log each failure as P2 bug in bug tracker.

$ARGUMENTS
A11YEOF

echo "  ✅ All 6 slash commands written"

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# PART 5: WRITE RN TESTER SKILL
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo "🎯 Writing React Native tester skill..."

cat > "$APP_ROOT/.claude/skills/rn-tester/SKILL.md" << 'SKILLEOF'
---
name: rn-tester
description: >
  Automated testing skill for PocketShield React Native + Expo 54 app.
  Activates when user mentions testing, QA, bugs, regression, testID,
  Maestro, Jest, simulator, emulator, accessibility, screenshots,
  or PocketShield. Knows the dual-repo layout and both iOS + Android.
---

# PocketShield Testing Expert

## Project Layout
- App code: /Users/ab-ha-y/PocketShield
- Test infra: /Users/ab-ha-y/AI-Tester/pocketshield/
- Bugs: /Users/ab-ha-y/AI-Tester/pocketshield/bug-tracker/bugs.md
- Screenshots: /Users/ab-ha-y/AI-Tester/pocketshield/screenshots/{ios|android}/

## Tech Stack
React Native 0.81 + Expo 54 + TypeScript + Firebase Auth

## Core Rules
1. Use Expo MCP's `automation_tap_by_testid` for UI interactions (preferred)
2. Fallback to ios-simulator-mcp / android-debug-bridge-mcp for OS-level control
3. ALWAYS test on BOTH platforms unless user specifies one
4. Save iOS screenshots to screenshots/ios/, Android to screenshots/android/
5. Maestro YAML flows go to BOTH app/maestro/ and AI-Tester/maestro-flows/
6. Jest tests go in PocketShield/__tests__/
7. Start dev server with MCP: `EXPO_UNSTABLE_MCP_SERVER=1 npx expo start`

## Testing Stack
| Layer | Tool | Speed | Device Needed? |
|-------|------|-------|----------------|
| Unit | Jest | ~ms | No |
| Component | Jest + RNTL | ~ms | No |
| E2E | Maestro (YAML) | ~min | Yes |
| AI Autonomous | Claude + MCP | ~min | Yes |

## Critical: testID prop
Every interactive element MUST have `testID` for automation.
Elements without testID cannot be reliably targeted by Expo MCP.

## Build Commands
```bash
cd /Users/ab-ha-y/PocketShield
EXPO_UNSTABLE_MCP_SERVER=1 npx expo start  # Dev server with MCP
npx jest --coverage                         # Jest tests
maestro test maestro/                       # Maestro E2E
```

## Bug Severity
P0=crash, P1=broken feature, P2=UI/a11y bug, P3=cosmetic
SKILLEOF

echo "  ✅ Skill written"

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# PART 6: INITIALIZE BUG TRACKER + SCREEN MAP
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo "🐛 Initializing PocketShield bug tracker..."

cat > "$TESTER_ROOT/pocketshield/bug-tracker/bugs.md" << 'EOF'
# 🛡️ PocketShield Bug Tracker
Last Updated: _pending first run_

## Summary Dashboard
| Severity | Open | In Progress | Fixed | Verified | Total |
|----------|------|-------------|-------|----------|-------|
| P0 (Crash) | 0 | 0 | 0 | 0 | 0 |
| P1 (Broken Feature) | 0 | 0 | 0 | 0 | 0 |
| P2 (UI / A11y) | 0 | 0 | 0 | 0 | 0 |
| P3 (Cosmetic) | 0 | 0 | 0 | 0 | 0 |
| **Total** | **0** | **0** | **0** | **0** | **0** |

### Platform Breakdown
| Platform | Open | Fixed | Verified |
|----------|------|-------|----------|
| iOS | 0 | 0 | 0 |
| Android | 0 | 0 | 0 |
| Both | 0 | 0 | 0 |

---

## Bug Entries

_No bugs recorded yet. Run `/ps-explore` in Claude Code to start._
EOF

echo "🗺️  Initializing PocketShield screen map..."

cat > "$TESTER_ROOT/pocketshield/test-cases/screen-map.md" << 'EOF'
# PocketShield Screen Map
Auto-populated by `/ps-explore` command.

## Known Screens
_Run `/ps-explore` in Claude Code to discover and map all screens._

## testID Registry
_Will be populated during exploration._
| Screen | Element | testID | Has accessibilityLabel? |
|--------|---------|--------|------------------------|
| | | | |
EOF

echo "  ✅ Bug tracker and screen map initialized"

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# PART 7: CREATE JEST CONFIG (if not exists)
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo "🧪 Setting up Jest configuration..."

cd "$APP_ROOT"

# Only create jest setup if it doesn't exist
if [ ! -f "jest.setup.js" ] && [ ! -f "jest.setup.ts" ]; then
cat > "jest.setup.js" << 'JESTEOF'
// Jest setup for PocketShield
// Mock Firebase
jest.mock('@react-native-firebase/auth', () => ({
  __esModule: true,
  default: () => ({
    signInWithEmailAndPassword: jest.fn(),
    createUserWithEmailAndPassword: jest.fn(),
    signOut: jest.fn(),
    currentUser: null,
    onAuthStateChanged: jest.fn(),
  }),
}));

// Mock Firebase Analytics
jest.mock('@react-native-firebase/analytics', () => ({
  __esModule: true,
  default: () => ({
    logEvent: jest.fn(),
    setUserId: jest.fn(),
  }),
}));

// Mock PostHog
jest.mock('posthog-react-native', () => ({
  usePostHog: () => ({
    capture: jest.fn(),
    identify: jest.fn(),
  }),
  PostHogProvider: ({ children }) => children,
}));

// Silence LogBox warnings in tests
jest.mock('react-native/Libraries/LogBox/LogBox', () => ({
  __esModule: true,
  default: {
    ignoreLogs: jest.fn(),
    ignoreAllLogs: jest.fn(),
  },
}));
JESTEOF
echo "  ✅ jest.setup.js created"
else
echo "  ℹ️  Jest setup already exists, skipping"
fi

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# PART 8: CREATE SAMPLE MAESTRO FLOW
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo "🎭 Creating sample Maestro flows..."

mkdir -p "$APP_ROOT/maestro"

cat > "$APP_ROOT/maestro/app-launch.yaml" << 'MAESTROEOF'
# PocketShield — App Launch Smoke Test
# Run: maestro test maestro/app-launch.yaml
appId: com.pocketshield.app
---
- launchApp:
    clearState: true
- assertVisible: ".*"    # App renders something
- screenshot: app-launch-smoke
MAESTROEOF

# Copy to AI-Tester for tracking
cp "$APP_ROOT/maestro/app-launch.yaml" "$TESTER_ROOT/pocketshield/maestro-flows/"

echo "  ✅ Sample Maestro flow created"

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# PART 9: INSTALL MCP SERVERS
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo ""
echo "🔌 Installing MCP servers..."

install_mcp() {
  local name=$1
  shift
  echo "  → $name"
  claude mcp add "$name" -- "$@" 2>/dev/null && echo "    ✅ $name installed" || echo "    ⚠️  Run manually: claude mcp add $name -- $*"
}

# Expo Official MCP (MOST IMPORTANT — testID automation + screenshots)
echo "  → expo (official Expo MCP — requires Expo account)"
echo "    Run: claude mcp add expo -- npx expo-mcp@latest"
echo "    Then: /mcp in Claude Code to authenticate"
echo "    NOTE: Requires EAS paid plan for full features"

# iOS Simulator Control
install_mcp "ios-simulator" npx -y ios-simulator-mcp

# Android ADB Control
install_mcp "android-debug-bridge" npx -y android-debug-bridge-mcp

# Cross-Platform Mobile
install_mcp "mobile-mcp" npx -y @mobilenext/mobile-mcp@latest

# React Native Expo MCP (code analysis, security, accessibility)
echo "  → mcp-react-native-expo"
npm install -g @divagnz/mcp-react-native-expo 2>/dev/null || echo "    ⚠️  npm install failed"
claude mcp add mcp-react-native-expo -- npx @divagnz/mcp-react-native-expo 2>/dev/null || echo "    ⚠️  Run manually: claude mcp add mcp-react-native-expo -- npx @divagnz/mcp-react-native-expo"

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# PART 10: INSTALL MAESTRO
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo ""
echo "🎭 Installing Maestro..."

if ! command -v maestro >/dev/null 2>&1; then
  echo "  Installing Maestro CLI..."
  curl -fsSL "https://get.maestro.mobile.dev" | bash 2>/dev/null || {
    echo "  ⚠️  Auto-install failed. Install manually:"
    echo "  curl -fsSL https://get.maestro.mobile.dev | bash"
  }
else
  echo "  ✅ Maestro already installed"
fi

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# PART 11: INSTALL NPM TEST DEPENDENCIES
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo ""
echo "📦 Installing test dependencies in PocketShield..."

cd "$APP_ROOT"

# Install testing libraries (dev dependencies)
echo "  Installing @testing-library/react-native..."
npx expo install -- --save-dev @testing-library/react-native 2>/dev/null || npm install --save-dev @testing-library/react-native 2>/dev/null || echo "  ⚠️  Install manually: npx expo install -- --save-dev @testing-library/react-native"

echo "  Installing @testing-library/jest-native..."
npx expo install -- --save-dev @testing-library/jest-native 2>/dev/null || npm install --save-dev @testing-library/jest-native 2>/dev/null || echo "  ⚠️  Install manually"

echo "  Installing expo-mcp (for MCP local capabilities)..."
npx expo install expo-mcp --dev 2>/dev/null || echo "  ⚠️  Install manually: npx expo install expo-mcp --dev"

echo "  ✅ Test dependencies installed"

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# PART 12: UPDATE AI-TESTER README
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo ""
echo "📝 Updating AI-Tester README..."

# Append PocketShield section to README if not already there
if ! grep -q "PocketShield" "$TESTER_ROOT/README.md" 2>/dev/null; then
cat >> "$TESTER_ROOT/README.md" << 'READMEEOF'

---

# 🛡️ PocketShield Testing

## Tech Stack
React Native 0.81 + Expo 54 + TypeScript + Firebase Auth

## Architecture
```
AI-Tester/pocketshield/              PocketShield/
├── bug-tracker/                     ├── .claude/
│   └── bugs.md                      │   ├── commands/
├── test-cases/                      │   │   ├── ps-explore.md
│   ├── screen-map.md                │   │   ├── ps-generate-tests.md
│   └── *_test_cases.md              │   │   ├── ps-regression.md
├── screenshots/                     │   │   ├── ps-bug-report.md
│   ├── ios/                         │   │   ├── ps-fix-and-verify.md
│   └── android/                     │   │   └── ps-accessibility-audit.md
├── reports/                         │   └── skills/
├── baselines/                       │       └── rn-tester/SKILL.md
│   ├── ios/                         ├── CLAUDE.md
│   └── android/                     ├── __tests__/ (Jest)
└── maestro-flows/                   ├── maestro/ (E2E YAML flows)
                                     └── src/ (app source)
```

## Quick Start
```bash
# 1. Boot simulator + emulator
xcrun simctl boot "iPhone 16 Pro" && open -a Simulator
# Start Android emulator from Android Studio

# 2. Start Expo with MCP
cd /Users/ab-ha-y/PocketShield
EXPO_UNSTABLE_MCP_SERVER=1 npx expo start

# 3. Start Claude Code
claude

# 4. Explore!
/ps-explore
/ps-generate-tests all screens
/ps-regression full
```

## Commands
| Command | Purpose |
|---------|---------|
| `/ps-explore` | AI explores all screens on iOS + Android |
| `/ps-generate-tests` | Auto-creates Jest + Maestro tests |
| `/ps-regression` | Full regression suite, both platforms |
| `/ps-bug-report` | Capture bug with screenshots |
| `/ps-fix-and-verify` | Fix bug, hot reload, verify |
| `/ps-accessibility-audit` | WCAG 2.1 audit |

## MCP Servers
| Server | Purpose |
|--------|---------|
| expo (official) | testID automation, screenshots, docs |
| ios-simulator-mcp | iOS Simulator lifecycle + taps |
| android-debug-bridge-mcp | Android ADB commands |
| mobile-mcp | Cross-platform mobile control |
| mcp-react-native-expo | Code analysis, security, accessibility |
READMEEOF
echo "  ✅ README updated"
else
echo "  ℹ️  PocketShield already in README"
fi

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# PART 13: GIT COMMIT
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo ""
echo "📝 Committing AI-Tester changes..."

cd "$TESTER_ROOT"
git add -A 2>/dev/null || true
git commit -m "🛡️ PocketShield AI Testing System setup

- Bug tracker with platform breakdown (iOS/Android)
- Screen map + testID registry template
- Maestro flow templates
- Directory structure for dual-platform screenshots, baselines, reports" 2>/dev/null || echo "  ⚠️  Nothing to commit or git not initialized"

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# DONE
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✅ POCKETSHIELD TESTING SYSTEM — SETUP COMPLETE!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "📍 Files created:"
echo ""
echo "  AI-Tester/pocketshield/:"
echo "    ├── bug-tracker/bugs.md          (bug database)"
echo "    ├── test-cases/screen-map.md     (screen + testID registry)"
echo "    ├── screenshots/ios/             (iOS screenshots)"
echo "    ├── screenshots/android/         (Android screenshots)"
echo "    ├── reports/                     (regression + audit reports)"
echo "    ├── baselines/ios/               (visual regression baselines)"
echo "    ├── baselines/android/"
echo "    └── maestro-flows/               (tracked Maestro copies)"
echo ""
echo "  PocketShield/:"
echo "    ├── CLAUDE.md                    (AI agent brain)"
echo "    ├── .claude/commands/"
echo "    │   ├── ps-explore.md"
echo "    │   ├── ps-generate-tests.md"
echo "    │   ├── ps-regression.md"
echo "    │   ├── ps-bug-report.md"
echo "    │   ├── ps-fix-and-verify.md"
echo "    │   └── ps-accessibility-audit.md"
echo "    ├── .claude/skills/rn-tester/SKILL.md"
echo "    ├── __tests__/                   (Jest tests)"
echo "    ├── maestro/app-launch.yaml      (Maestro E2E)"
echo "    └── jest.setup.js                (Firebase/PostHog mocks)"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🎯 NEXT STEPS:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "  1. UPDATE bundle IDs in CLAUDE.md and Maestro flow:"
echo "     Open /Users/ab-ha-y/PocketShield/app.json and find:"
echo "       ios.bundleIdentifier → update in CLAUDE.md"
echo "       android.package → update in CLAUDE.md"
echo "       Update appId in maestro/app-launch.yaml"
echo ""
echo "  2. SETUP Expo MCP (most powerful — testID automation):"
echo "     cd /Users/ab-ha-y/PocketShield"
echo "     npx expo login        # login to Expo account"
echo "     npx expo install expo-mcp --dev"
echo "     claude mcp add expo -- npx expo-mcp@latest"
echo "     # Then in Claude Code: /mcp to authenticate"
echo ""
echo "  3. BOOT devices:"
echo "     # iOS:"
echo "     xcrun simctl list devices available | grep iPhone"
echo "     xcrun simctl boot 'iPhone 16 Pro' && open -a Simulator"
echo "     # Android:"
echo "     Open Android Studio → Tools → Device Manager → Start emulator"
echo ""
echo "  4. START Expo with MCP:"
echo "     cd /Users/ab-ha-y/PocketShield"
echo "     EXPO_UNSTABLE_MCP_SERVER=1 npx expo start"
echo ""
echo "  5. START Claude Code (separate terminal):"
echo "     cd /Users/ab-ha-y/PocketShield && claude"
echo ""
echo "  6. RUN exploration:"
echo "     /ps-explore Discover all screens, find bugs"
echo ""
echo "  7. GENERATE tests:"
echo "     /ps-generate-tests all screens"
echo ""
echo "  8. RUN regression:"
echo "     /ps-regression full"
echo ""
echo "  9. PUSH results to GitHub:"
echo "     cd /Users/ab-ha-y/AI-Tester && git push origin main"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "  💡 react + expo:"
echo "     • Uses testID prop (not Key() / Semantics())"
echo "     • Uses Expo MCP for testID-based automation"
echo "     • Uses Maestro (YAML) for E2E instead of integration_test"
echo "     • Uses Jest + RNTL for unit/component tests"
echo "     • Dev server: EXPO_UNSTABLE_MCP_SERVER=1 npx expo start"
echo "     • Hot reload is automatic (no manual trigger needed)"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
