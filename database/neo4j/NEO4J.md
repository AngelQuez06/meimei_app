# Neo4j Graph Setup

The Cypher setup script for constraints and initial graph data is located at `database/neo4j/init.cypher` (corresponding to `docs/DiagramaNeo4J.pdf`):

- **Nodes**: `Usuario`, `Juego`, `Genero`, `Logro`, `Grupo`, `Mensaje`, `Publicacion`, `BusquedaMatch`, and `Partida`.
- **Relationships**: `ES_DE_GENERO`, `TIENE_LOGRO`, `OBTUVO`, `JUEGA`, `DESEA`, `AMIGO_DE`, `CREO_GRUPO`, `MIEMBRO_DE`, `ENVIO`, `DIRIGIDO_A`, `RESENO`, `PUBLICO`, `SOBRE_JUEGO`, `REACCIONO_A`, `SOLICITO_MATCH`, `PARA_JUEGO`, `COMPATIBLE_CON`, `DE_JUEGO`, and `PARTICIPA_EN`.

The application reads and writes to this graph through `app/repositories/neo4j.py`.
