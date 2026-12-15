# Philosophy

The design considerations behind AXComponentKit

## Overview

AXComponentKit reduces boilerplate in UI automation tests using familiar Swift patterns. You still have direct access to XCTest and get clear failure messages when elements or screens do not appear.

### Identity

AXComponentKit follows the Page Object Model (POM) pattern. Each **screen model** represents one screen. App and UI test targets share these models as a single source of truth. Each model declares **components** with static or dynamic accessibility identifiers for elements on that screen.

Screen models opt in to shared capabilities through protocol composition. For example, a screen can adopt a tab bar or navigation bar protocol only when that UI is present.

### Navigation

Moving through complex view hierarchies often leads to fragile test helpers. Each screen model has a **navigator** (`AXScreenNavigator`) that groups UI actions into operations. The `navigate` method verifies the source and destination screens and returns a navigator for the destination, letting you chain steps across multiple screens.

### Safety

Slow transitions, CI load, or simulator differences can make tests flaky when they interact with elements before they appear.

An `element` query waits for the element to exist. Use `assumedElement` for a lookup without that check. Navigation applies the same check to whole screens. When a timeout expires, AXComponentKit throws an error with the caller's file and line. Uncaught errors fail the test, while caught errors let you recover.


