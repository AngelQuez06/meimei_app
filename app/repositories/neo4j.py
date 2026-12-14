from __future__ import annotations

from app.config import Settings


class Neo4jRepository:
    def __init__(self, settings: Settings):
        self.settings = settings
        self._driver = None

    def _get_driver(self):
        if self._driver is None:
            if not all((self.settings.neo4j_uri, self.settings.neo4j_user, self.settings.neo4j_password)):
                raise RuntimeError("Falta configurar NEO4J_URI, NEO4J_USER o NEO4J_PASSWORD.")
            from neo4j import GraphDatabase
            self._driver = GraphDatabase.driver(
                self.settings.neo4j_uri,
                auth=(self.settings.neo4j_user, self.settings.neo4j_password),
            )
        return self._driver

    def query(self, cypher: str, **params) -> list[dict]:
        driver = self._get_driver()
        db_name = getattr(self.settings, "neo4j_database", None) or None
        with driver.session(database=db_name) as session:
            result = session.run(cypher, params)
            rows = []
            for record in result:
                rows.append(record.data())
            result.consume()
            return rows

    def health(self) -> dict:
        ok = self.query("RETURN 1 AS ok")[0]["ok"] == 1
        return {"connected": ok, "engine": "Neo4j"}

    def profile_by_alias(self, alias: str) -> dict | None:
        rows = self.query(
            """MATCH (u:Usuario {alias: $alias})
               RETURN u.cve_usuario AS id,
                      u.alias AS alias,
                      u.nombre_visible AS name,
                      u.biografia AS bio,
                      u.privacidad AS privacy,
                      u.pais AS country,
                      u.idioma AS language,
                      u.nivel AS level""",
            alias=alias,
        )
        if rows:
            return rows[0]
        return None

    def create_user(
        self,
        *,
        user_id: int,
        alias: str,
        nombre_visible: str,
        pais: str,
        idioma: str = "es",
        biografia: str = "",
        privacidad: str = "PUBLICO",
    ) -> dict:
        rows = self.query(
            """MERGE (u:Usuario {cve_usuario: $user_id})
               SET u.alias = $alias,
                   u.nombre_visible = $nombre_visible,
                   u.biografia = $biografia,
                   u.privacidad = $privacidad,
                   u.pais = $pais,
                   u.idioma = $idioma,
                   u.nivel = coalesce(u.nivel, 1),
                   u.version = 1
               RETURN u.cve_usuario AS id, u.alias AS alias""",
            user_id=user_id,
            alias=alias,
            nombre_visible=nombre_visible,
            pais=pais,
            idioma=idioma,
            biografia=biografia,
            privacidad=privacidad,
        )
        return rows[0]

    def update_user(
        self,
        user_id: int,
        *,
        alias: str,
        nombre_visible: str,
        pais: str,
    ) -> dict | None:
        rows = self.query(
            """MATCH (u:Usuario {cve_usuario: $user_id})
               SET u.alias = $alias,
                   u.nombre_visible = $nombre_visible,
                   u.pais = $pais,
                   u.version = coalesce(u.version, 0) + 1
               RETURN u.cve_usuario AS id, u.alias AS alias""",
            user_id=user_id,
            alias=alias,
            nombre_visible=nombre_visible,
            pais=pais,
        )
        if rows:
            return rows[0]
        return None

    def delete_user(self, user_id: int) -> dict:
        self.query(
            """MATCH (u:Usuario {cve_usuario: $user_id})
               OPTIONAL MATCH (u)-[:SOLICITO_MATCH]->(b:BusquedaMatch)
               DETACH DELETE u, b""",
            user_id=user_id,
        )
        return {"deleted": True, "user_id": user_id}

    def games(self) -> list[dict]:
        return self.query(
            """MATCH (j:Juego)
               OPTIONAL MATCH (j)-[:ES_DE_GENERO]->(g:Genero)
               RETURN j.cve_juego AS id,
                      j.nombre AS name,
                      j.modalidad AS mode,
                      coalesce(g.nombre, 'General') AS genre
               ORDER BY j.cve_juego ASC"""
        )

    def region_from_country(self, country: str | None) -> tuple[str, int]:
        mapping = {
            "México": ("MX", 28),
            "Mexico": ("MX", 28),
            "Estados Unidos": ("NA", 35),
            "Canadá": ("NA", 38),
            "Canada": ("NA", 38),
            "Brasil": ("SA", 48),
            "Argentina": ("SA", 52),
            "Chile": ("SA", 54),
            "Colombia": ("SA", 44),
            "Perú": ("SA", 46),
            "Peru": ("SA", 46),
            "España": ("EU", 62),
            "Espana": ("EU", 62),
            "Francia": ("EU", 64),
            "Alemania": ("EU", 65),
            "Reino Unido": ("EU", 61),
            "Italia": ("EU", 66),
            "Portugal": ("EU", 60),
            "Países Bajos": ("EU", 63),
            "Suecia": ("EU", 68),
            "Suiza": ("EU", 64),
            "Polonia": ("EU", 67),
            "Noruega": ("EU", 69),
            "Dinamarca": ("EU", 66),
            "Finlandia": ("EU", 70),
            "Bélgica": ("EU", 63),
            "Irlanda": ("EU", 61),
            "Japón": ("AS", 88),
            "Japon": ("AS", 88),
            "Corea del Sur": ("AS", 85),
            "China": ("AS", 90),
            "India": ("AS", 95),
            "Singapur": ("AS", 89),
            "Australia": ("OC", 92),
            "Nueva Zelanda": ("OC", 96),
        }
        return mapping.get((country or "").strip(), ("GLOBAL", 45))

    def queue(self, alias: str, country: str | None = None) -> dict:
        rows = self.query(
            """MATCH (u:Usuario {alias: $alias})-[:SOLICITO_MATCH]->(b:BusquedaMatch)
               OPTIONAL MATCH (b)-[:PARA_JUEGO]->(j:Juego)
               RETURN b.id_busqueda AS id,
                      b.estado AS status,
                      b.region AS region,
                      b.modo AS mode,
                      coalesce(j.cve_juego, 3) AS game_id,
                      coalesce(j.nombre, 'Counter-Strike 2') AS game,
                      u.pais AS country
               ORDER BY b.id_busqueda DESC LIMIT 1""",
            alias=alias,
        )
        default_reg, default_ping = self.region_from_country(country)
        if rows:
            row = rows[0]
            reg = row.get("region") or default_reg
            _, ping = self.region_from_country(row.get("country") or country)
            row["region"] = reg
            row["estimated_ping"] = self.estimated_latency(row.get("country") or country, reg)
            return row
        return {
            "id": 0,
            "status": "PAUSADA",
            "region": default_reg,
            "mode": "COMPETITIVO",
            "game_id": 3,
            "game": "Counter-Strike 2",
            "estimated_ping": default_ping,
        }

    def user_ids(self) -> set[int]:
        rows = self.query("MATCH (u:Usuario) RETURN u.cve_usuario AS id")
        ids = set()
        for row in rows:
            if row.get("id") is not None:
                ids.add(int(row["id"]))
        return ids

    def set_queue(
        self,
        alias: str,
        active: bool,
        region: str | None,
        country: str | None = None,
        game_id: int | None = None,
        user_id: int | None = None,
    ) -> dict:
        from secrets import randbits
        default_reg, _ = self.region_from_country(country)
        reg = (region or default_reg).upper()
        if reg not in ('MX', 'NA', 'EU', 'SA', 'AS', 'OC', 'GLOBAL'):
            raise ValueError('Region no valida.')
        if active:
            queue_status = 'ACTIVA'
        else:
            queue_status = 'PAUSADA'
        # Reuse the user's latest search or create a new one.
        rows = self.query(
            """MATCH (u:Usuario)
               WHERE ($user_id IS NOT NULL AND u.cve_usuario = $user_id) OR u.alias = $alias
               SET u.version=coalesce(u.version,0)+1
               WITH u
               OPTIONAL MATCH (u)-[:SOLICITO_MATCH]->(previous:BusquedaMatch)
               WITH u,previous ORDER BY previous.id_busqueda DESC LIMIT 1
               OPTIONAL MATCH (previous)-[:PARA_JUEGO]->(oldgame:Juego)
               WITH u,previous,coalesce($game_id,oldgame.cve_juego,3) AS selected
               MATCH (game:Juego {cve_juego:selected})
               MERGE (b:BusquedaMatch {id_busqueda:coalesce(previous.id_busqueda,$new_id)})
               SET b.estado=$status,b.region=$region,b.fecha=date(),
                   b.modo=coalesce(b.modo,'COMPETITIVO'),b.nivel=u.nivel
               MERGE (u)-[:SOLICITO_MATCH]->(b)
               WITH u,b,game
               OPTIONAL MATCH (b)-[old:PARA_JUEGO]->(:Juego)
               DELETE old
               MERGE (b)-[:PARA_JUEGO]->(game)
               RETURN b.id_busqueda AS id, u.alias AS alias""",
            alias=alias,
            user_id=user_id,
            status=queue_status,
            region=reg,
            game_id=game_id,
            new_id=randbits(52) + 1000,
        )
        if not rows:
            raise ValueError('Usuario o juego no encontrado.')
        return self.queue(rows[0]["alias"], country=country)

    def estimated_latency(self, country: str | None, server_region: str) -> int:
        home, _ = self.region_from_country(country)
        # Approximate example latencies between player region and server (ms).
        distances = {
            "MX": {
                "MX": 28,
                "NA": 55,
                "EU": 155,
                "SA": 115,
                "AS": 210,
                "OC": 230,
            },
            "NA": {
                "MX": 55,
                "NA": 35,
                "EU": 110,
                "SA": 150,
                "AS": 175,
                "OC": 195,
            },
            "EU": {
                "MX": 155,
                "NA": 110,
                "EU": 30,
                "SA": 185,
                "AS": 165,
                "OC": 250,
            },
            "SA": {
                "MX": 115,
                "NA": 150,
                "EU": 185,
                "SA": 45,
                "AS": 240,
                "OC": 220,
            },
            "AS": {
                "MX": 210,
                "NA": 175,
                "EU": 165,
                "SA": 240,
                "AS": 40,
                "OC": 110,
            },
            "OC": {
                "MX": 230,
                "NA": 195,
                "EU": 250,
                "SA": 220,
                "AS": 110,
                "OC": 35,
            },
        }
        region_table = distances.get(home, {})
        return region_table.get(server_region, 180)

    def players(self, alias: str) -> list[dict]:
        # Match players with an active search in the same game and mode.
        rows = self.query(
            """MATCH (me:Usuario {alias: $alias})-[:SOLICITO_MATCH]->(b1:BusquedaMatch)
               WITH me,b1 ORDER BY b1.id_busqueda DESC LIMIT 1
               MATCH (b1)-[:PARA_JUEGO]->(game:Juego)
               WHERE b1.estado='ACTIVA'
               MATCH (other:Usuario)-[:SOLICITO_MATCH]->(b2:BusquedaMatch)-[:PARA_JUEGO]->(game)
               WHERE other.cve_usuario<>me.cve_usuario AND b2.estado='ACTIVA'
                 AND b2.modo=b1.modo
                 AND NOT EXISTS {
                   MATCH (other)-[:SOLICITO_MATCH]->(newer:BusquedaMatch)
                   WHERE newer.id_busqueda>b2.id_busqueda
                 }
               OPTIONAL MATCH (other)-[:OBTUVO]->(l:Logro)
               RETURN other.cve_usuario AS id, other.alias AS alias,
                      other.nivel AS level, other.pais AS country,
                      me.pais AS my_country, me.nivel AS my_level,
                      b1.region AS region, count(DISTINCT l) AS achievements,
                      EXISTS { MATCH (me)-[f:AMIGO_DE]-(other)
                        WHERE coalesce(f.estado,'ACEPTADA')='ACEPTADA' } AS friend,
                      EXISTS { MATCH (me)-[f:AMIGO_DE]-(other)
                        WHERE f.estado='PENDIENTE' } AS invited""", alias=alias)
        # Compute max ping between both players and level-based compatibility.
        for row in rows:
            region = row['region']
            own_ping = self.estimated_latency(row.pop('my_country'), region)
            other_ping = self.estimated_latency(row.pop('country'), region)
            row['estimated_ping'] = max(own_ping, other_ping)
            gap = abs((row.pop('my_level') or 0) - (row['level'] or 0))
            row['compatibility'] = max(0, 100 - gap * 4 - row['estimated_ping'] // 10)
        def sort_key(row: dict):
            return (row["estimated_ping"], -row["compatibility"], row["alias"])

        rows.sort(key=sort_key)
        return rows

    def remove_friend(self, user_id: int, friend_id: int) -> dict:
        if user_id == friend_id or friend_id <= 0:
            raise ValueError('Usuario no valido.')
        self.query(
            """MATCH (me:Usuario {cve_usuario:$user_id})-[r:AMIGO_DE]-(other:Usuario {cve_usuario:$friend_id})
               WHERE coalesce(r.estado,'ACEPTADA')='ACEPTADA'
               DELETE r""",
            user_id=user_id,
            friend_id=friend_id,
        )
        return {'friend_id': friend_id, 'removed': True}

    def sent_invitations(self, user_id: int) -> list[dict]:
        return self.query(
            """MATCH (u:Usuario {cve_usuario:$user_id})-[r:AMIGO_DE]->(other:Usuario)
               WHERE r.estado='PENDIENTE'
               RETURN other.cve_usuario AS id, other.alias AS alias, r.estado AS status
               ORDER BY other.alias""", user_id=user_id)

    def friends(self, alias: str) -> list[dict]:
        return self.query(
            """MATCH (u:Usuario {alias: $alias})-[r:AMIGO_DE]-(f:Usuario)
               WHERE coalesce(r.estado, 'ACEPTADA') = 'ACEPTADA'
               RETURN DISTINCT f.cve_usuario AS id,
                      f.alias AS alias,
                      f.nombre_visible AS name,
                      f.pais AS country,
                      f.pais AS region
               ORDER BY f.alias""",
            alias=alias,
        )

    def invitations(self, alias: str) -> list[dict]:
        return self.query(
            """MATCH (sender:Usuario)-[r:AMIGO_DE]->(me:Usuario {alias: $alias})
               WHERE r.estado = 'PENDIENTE'
               RETURN sender.cve_usuario AS id,
                      sender.alias AS alias,
                      r.estado AS status,
                      toString(r.fecha) AS created_at
               ORDER BY r.fecha DESC""",
            alias=alias,
        )

    def invite(self, user_id: int, recipient_id: int, active: bool) -> dict:
        if user_id == recipient_id:
            raise ValueError("No puedes invitarte a ti mismo.")
        if active:
            rows = self.query(
                """MATCH (a:Usuario {cve_usuario: $user_id}), (b:Usuario {cve_usuario: $recipient_id})
                   MERGE (a)-[r:AMIGO_DE]->(b)
                   ON CREATE SET r.fecha = date(), r.estado = 'PENDIENTE'
                   ON MATCH SET r.estado = CASE WHEN coalesce(r.estado, 'ACEPTADA') = 'ACEPTADA' THEN 'ACEPTADA' ELSE 'PENDIENTE' END
                   RETURN b.cve_usuario AS recipient_id""",
                user_id=user_id,
                recipient_id=recipient_id,
            )
            if not rows:
                raise LookupError("Destinatario no encontrado.")
        else:
            self.query(
                """MATCH (a:Usuario {cve_usuario: $user_id})-[r:AMIGO_DE]->(b:Usuario {cve_usuario: $recipient_id})
                   WHERE r.estado = 'PENDIENTE'
                   DELETE r""",
                user_id=user_id,
                recipient_id=recipient_id,
            )
        return {"recipient_id": recipient_id, "invited": active}

    def respond_invite(self, user_id: int, sender_id: int, accept: bool) -> dict:
        if accept:
            rows = self.query(
                """MATCH (a:Usuario {cve_usuario: $sender_id})-[r:AMIGO_DE]->(b:Usuario {cve_usuario: $user_id})
                   WHERE r.estado = 'PENDIENTE'
                   SET r.estado = 'ACEPTADA', r.fecha = date()
                   RETURN r.estado AS status""",
                sender_id=sender_id,
                user_id=user_id,
            )
            if not rows:
                raise LookupError("No existe una invitación pendiente.")
            return {"status": "ACEPTADA"}
        self.query(
            """MATCH (a:Usuario {cve_usuario: $sender_id})-[r:AMIGO_DE]->(b:Usuario {cve_usuario: $user_id})
               WHERE r.estado = 'PENDIENTE'
               DELETE r""",
            sender_id=sender_id,
            user_id=user_id,
        )
        return {"status": "RECHAZADA"}

    def clans(self, alias: str) -> list[dict]:
        return self.query(
            """MATCH (u:Usuario {alias: $alias})-[:MIEMBRO_DE]->(g:Grupo)
               OPTIONAL MATCH (m:Usuario)-[:MIEMBRO_DE]->(g)
               RETURN g.cve_grupo AS id,
                      g.nombre AS name,
                      count(DISTINCT m) AS members
               ORDER BY g.nombre""",
            alias=alias,
        )

    def clan_members(self, clan_id: int) -> list[dict]:
        return self.query(
            """MATCH (u:Usuario)-[r:MIEMBRO_DE]->(g:Grupo {cve_grupo: $clan_id})
               RETURN u.alias AS alias,
                      r.rol AS role
               ORDER BY r.rol, u.alias""",
            clan_id=clan_id,
        )

    def messages(self, alias: str) -> list[dict]:
        rows = self.query(
            """MATCH (a:Usuario)-[:ENVIO]->(m:Mensaje)-[:DIRIGIDO_A]->(b:Usuario)
               WHERE a.alias = $alias OR b.alias = $alias
               RETURN m.cve_mensaje AS id,
                      a.alias AS author,
                      b.alias AS recipient,
                      m.contenido AS content,
                      toString(m.fecha) AS created_at,
                      a.cve_usuario AS sender_id
               ORDER BY m.cve_mensaje DESC LIMIT 50""",
            alias=alias,
        )
        return rows[::-1]

    def send_message(self, user_id: int, recipient_id: int, content: str) -> dict:
        if user_id == recipient_id:
            raise ValueError("Selecciona otro destinatario.")
        rows = self.query(
            """MATCH (a:Usuario {cve_usuario: $user_id}), (b:Usuario {cve_usuario: $recipient_id})
               OPTIONAL MATCH (all:Mensaje)
               WITH a, b, coalesce(max(all.cve_mensaje), 0) + 1 AS next_id
               CREATE (m:Mensaje {
                   cve_mensaje: next_id,
                   contenido: $content,
                   fecha: date(),
                   version: 1
               })
               MERGE (a)-[:ENVIO]->(m)
               MERGE (m)-[:DIRIGIDO_A]->(b)
               RETURN m.cve_mensaje AS id, m.contenido AS content""",
            user_id=user_id,
            recipient_id=recipient_id,
            content=content.strip(),
        )
        if not rows:
            raise LookupError("Usuario o destinatario no encontrado.")
        return rows[0]

    def feed(self, alias: str = "") -> list[dict]:
        return self.query(
            """MATCH (u:Usuario)-[:PUBLICO]->(p:Publicacion)
               OPTIONAL MATCH (p)-[:SOBRE_JUEGO]->(j:Juego)
               OPTIONAL MATCH (reactor:Usuario)-[r:REACCIONO_A]->(p)
               OPTIONAL MATCH (me:Usuario {alias: $alias})-[my_r:REACCIONO_A]->(p)
               RETURN p.id_publicacion AS id,
                      u.alias AS author,
                      p.texto AS content,
                      coalesce(j.nombre, '') AS game,
                      toString(p.fecha) AS created_at,
                      count(DISTINCT r) AS likes,
                      (my_r IS NOT NULL) AS liked
               ORDER BY p.id_publicacion DESC LIMIT 50""",
            alias=alias,
        )

    def react_post(self, user_id: int, post_id: int) -> dict:
        # Toggle reaction: remove if it already exists, otherwise create it.
        existing = self.query(
            """MATCH (u:Usuario {cve_usuario: $user_id})-[r:REACCIONO_A]->(p:Publicacion {id_publicacion: $post_id})
               DELETE r
               RETURN count(*) AS removed""",
            user_id=user_id,
            post_id=post_id,
        )
        if existing and existing[0]["removed"] > 0:
            return {"post_id": post_id, "liked": False}
        rows = self.query(
            """MATCH (u:Usuario {cve_usuario: $user_id}), (p:Publicacion {id_publicacion: $post_id})
               MERGE (u)-[r:REACCIONO_A]->(p)
               SET r.tipo = 'ME_GUSTA', r.fecha = date()
               RETURN p.id_publicacion AS post_id""",
            user_id=user_id,
            post_id=post_id,
        )
        if not rows:
            raise LookupError("Publicación o usuario no encontrado.")
        return {"post_id": post_id, "liked": True}

    def publish(self, user_id: int, content: str, game_id: int | None = None) -> dict:
        # Create post and link it to the game only if game_id was provided.
        rows = self.query(
            """MATCH (u:Usuario {cve_usuario: $user_id})
               OPTIONAL MATCH (j:Juego {cve_juego: $game_id})
               OPTIONAL MATCH (all:Publicacion)
               WITH u, j, coalesce(max(all.id_publicacion), 0) + 1 AS next_id
               CREATE (p:Publicacion {
                   id_publicacion: next_id,
                   texto: $content,
                   fecha: date(),
                   version: 1
               })
               MERGE (u)-[:PUBLICO]->(p)
               FOREACH (_ IN CASE WHEN j IS NOT NULL THEN [1] ELSE [] END |
                   MERGE (p)-[:SOBRE_JUEGO]->(j)
               )
               RETURN p.id_publicacion AS id, p.texto AS content""",
            user_id=user_id,
            game_id=game_id,
            content=content.strip(),
        )
        if not rows:
            raise LookupError("Usuario no encontrado.")
        return rows[0]

    def recent_matches(self, alias: str) -> list[dict]:
        return self.query(
            """MATCH (u:Usuario {alias: $alias})-[:PARTICIPA_EN]->(p:Partida)-[:DE_JUEGO]->(j:Juego)
               RETURN p.id_partida AS id,
                      j.nombre AS game,
                      p.modo AS mode,
                      p.estado AS status,
                      toString(p.fecha) AS date
               ORDER BY p.id_partida DESC LIMIT 10""",
            alias=alias,
        )

    def progress(self, alias: str) -> dict:
        hours_rows = self.query(
            """MATCH (u:Usuario {alias: $alias})
               OPTIONAL MATCH (u)-[j:JUEGA]->(:Juego)
               RETURN coalesce(sum(j.horas), 0) AS hours""",
            alias=alias,
        )
        ach_rows = self.query(
            """MATCH (u:Usuario {alias: $alias})
               OPTIONAL MATCH (u)-[:OBTUVO]->(l:Logro)
               OPTIONAL MATCH (all:Logro)
               RETURN count(DISTINCT l) AS obtained,
                      count(DISTINCT all) AS total""",
            alias=alias,
        )
        if hours_rows:
            hours = hours_rows[0]["hours"]
        else:
            hours = 0
        if ach_rows:
            obtained = ach_rows[0]["obtained"]
            total = ach_rows[0]["total"]
        else:
            obtained = 0
            total = 0
        return {
            "hours": hours,
            "obtained": obtained,
            "total": total,
            "matches": self.recent_matches(alias),
        }
