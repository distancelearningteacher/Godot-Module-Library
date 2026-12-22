# Architecture Guidelines

## 1. Modules own their own systems

A module is responsible for its own data, rules, and public API. For example, an Inventory module owns item storage and inventory operations.

## 2. Modules do not depend on other modules

Avoid direct references such as an Inventory script calling a Quest script. Instead, expose a clear API and let a connector or the game layer coordinate the interaction.

## 3. Connectors translate between capabilities

A connector should depend on documented public capabilities, not private implementation details. It should be possible to replace a connector without rewriting the modules.

## 4. Keep shared core small

Only put genuinely shared contracts, data types, and utilities in `core/`. Do not turn it into a mandatory framework or a giant global manager.

## 5. Do not assume Autoloads

Document how a module is intended to be instantiated. Use an Autoload only when global lifetime/access is genuinely useful. Prefer ordinary Nodes or Resources when they fit better.

## 6. Separate logic from presentation

A module's core behavior must work without a UI. Optional UI scenes/scripts belong in the module's `ui/` folder or the shared `ui/` area when genuinely reusable.

## 7. Include a test bench

Each module should have a small example or test bench that demonstrates its public API without requiring unrelated modules.

## 8. Document the public API

Document setup, exported properties, public methods, signals, data formats, and a minimal usage example. Internal implementation details can change; the public API should change deliberately.

## 9. Keep packages portable

A module should be self-contained as far as practical. List any optional dependencies clearly. Avoid references to absolute paths or a particular game project.
