# Godot Modular Game Systems Library

A collection of independent, reusable building blocks for Godot projects.

## Project principles

- **Independent modules:** each module owns its own data and behavior.
- **Stable public APIs:** other systems interact through documented public methods and signals.
- **Loose coupling:** modules do not directly depend on other modules.
- **Replaceable connectors:** connectors bridge capabilities without requiring modules to know about one another.
- **Optional presentation:** gameplay logic must work without a UI.
- **Optional integration:** modules should not assume they are Autoloads or require every other module.

## Repository layout

- `addons/modular_game_systems/core/` — small shared contracts, data types, and utilities.
- `addons/modular_game_systems/modules/` — independent gameplay systems.
- `addons/modular_game_systems/connectors/` — reusable bridges between capabilities.
- `addons/modular_game_systems/ui/` — optional reusable presentation components.
- `examples/` — small, runnable demonstrations.
- `tests/` — isolated tests and test benches.
- `documentation/` — architecture and usage documentation.
- `templates/` — starting structures for new modules and connectors.

## Getting started

Open this folder in Godot using **Import** and select this `project.godot` file. The project is currently a development workspace; the actual reusable systems will live under `addons/modular_game_systems/`.

See `documentation/architecture/ARCHITECTURE.md` before adding a new system.
