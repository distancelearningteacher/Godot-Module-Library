# Adding a Module

1. Copy `templates/module_template/` into `addons/modular_game_systems/modules/`.
2. Rename the folder to a short `snake_case` module name.
3. Rename the script and class to match the module.
4. Implement the module's own data and behavior; do not call other modules directly.
5. Define and document a small public API.
6. Add a test bench under `examples/` or `tests/`.
7. Test the module by itself before building connectors for it.
8. Update the module documentation and root README.

Do not add a module to an Autoload list by default. Decide and document the appropriate setup for that module.
