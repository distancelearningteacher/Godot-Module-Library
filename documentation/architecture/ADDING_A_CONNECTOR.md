# Adding a Connector

1. Copy `templates/connector_template/` into `addons/modular_game_systems/connectors/`.
2. Rename the folder and script.
3. State which public capabilities the connector expects.
4. Keep the connector's knowledge of each module limited to its public API.
5. Handle missing or optional capabilities gracefully.
6. Add a small example showing the connected systems working together.
7. Document setup, expected inputs, outputs, and failure behavior.

A connector coordinates systems; it should not become the owner of their data.
