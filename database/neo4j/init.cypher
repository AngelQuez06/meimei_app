MATCH (n) DETACH DELETE n;

// Restricciones de unicidad de nodos
CREATE CONSTRAINT usuario_id_unique IF NOT EXISTS FOR (u:Usuario) REQUIRE u.cve_usuario IS UNIQUE;
CREATE CONSTRAINT juego_id_unique IF NOT EXISTS FOR (j:Juego) REQUIRE j.cve_juego IS UNIQUE;
CREATE CONSTRAINT genero_id_unique IF NOT EXISTS FOR (g:Genero) REQUIRE g.cve_genero IS UNIQUE;
CREATE CONSTRAINT logro_id_unique IF NOT EXISTS FOR (l:Logro) REQUIRE l.cve_logro IS UNIQUE;
CREATE CONSTRAINT grupo_id_unique IF NOT EXISTS FOR (g:Grupo) REQUIRE g.cve_grupo IS UNIQUE;
CREATE CONSTRAINT mensaje_id_unique IF NOT EXISTS FOR (m:Mensaje) REQUIRE m.cve_mensaje IS UNIQUE;
CREATE CONSTRAINT publicacion_id_unique IF NOT EXISTS FOR (p:Publicacion) REQUIRE p.id_publicacion IS UNIQUE;
CREATE CONSTRAINT busqueda_id_unique IF NOT EXISTS FOR (b:BusquedaMatch) REQUIRE b.id_busqueda IS UNIQUE;
CREATE CONSTRAINT partida_id_unique IF NOT EXISTS FOR (p:Partida) REQUIRE p.id_partida IS UNIQUE;

// 1. Usuarios
UNWIND [
  {id: 1, alias: 'DanSalazar', nombre: 'Daniel Salazar Mendez', bio: 'Especialista en arenas competitivas y DBA', pais: 'México', idioma: 'es', nivel: 6},
  {id: 2, alias: 'CharlieMex', nombre: 'Carlos Gomez Ruiz', bio: 'Jugador competitivo y estratega en México', pais: 'México', idioma: 'es', nivel: 5},
  {id: 3, alias: 'LauraEsp', nombre: 'Laura Torres Sanz', bio: 'Líder de soporte y jugadora europea', pais: 'España', idioma: 'es', nivel: 6},
  {id: 4, alias: 'mdelgado', nombre: 'Marco Delgado Rios', bio: 'Capitán de equipo y gestor de catálogos', pais: 'México', idioma: 'es', nivel: 6},
  {id: 5, alias: 'BrunoP', nombre: 'Bruno Pacheco Soto', bio: 'Jugador de asalto táctico y finanzas', pais: 'México', idioma: 'es', nivel: 7},
  {id: 6, alias: 'HectorIL', nombre: 'Hector Ibarra Luna', bio: 'Explorador y moderador comunitario', pais: 'México', idioma: 'es', nivel: 5},
  {id: 7, alias: 'SofiMadrid', nombre: 'Sofia Hernandez Lara', bio: 'Especialista en seguridad y FPS', pais: 'España', idioma: 'es', nivel: 7},
  {id: 8, alias: 'DiegoUSA', nombre: 'Diego Ramirez Vargas', bio: 'Competidor norteamericano de alta precisión', pais: 'Estados Unidos', idioma: 'en', nivel: 6},
  {id: 9, alias: 'ElenaQuebec', nombre: 'Elena Morales Pena', bio: 'Estratega táctica en Norteamérica', pais: 'Canadá', idioma: 'fr', nivel: 7},
  {id: 10, alias: 'MateoTokyo', nombre: 'Mateo Navarro Castro', bio: 'Competidor asiático de RPG y acción', pais: 'Japón', idioma: 'ja', nivel: 8},
  {id: 11, alias: 'ValeriaArg', nombre: 'Valeria Silva Mendoza', bio: 'Capitana de escuadrón sudamericano', pais: 'Argentina', idioma: 'es', nivel: 6},
  {id: 12, alias: 'AndresChile', nombre: 'Andres Rojas Ortega', bio: 'Reconocimiento y sigilo táctico', pais: 'Chile', idioma: 'es', nivel: 7},
  {id: 13, alias: 'CamilaCol', nombre: 'Camila Vega Flores', bio: 'Partidas rápidas y arena competitiva', pais: 'Colombia', idioma: 'es', nivel: 8},
  {id: 14, alias: 'SebasPeru', nombre: 'Sebastian Cruz Reyes', bio: 'Analista de datos y jugador cooperativo', pais: 'Perú', idioma: 'es', nivel: 5},
  {id: 15, alias: 'LuciaRoma', nombre: 'Lucia Conti Rossi', bio: 'Exploradora de mundos abiertos', pais: 'Italia', idioma: 'it', nivel: 6},
  {id: 16, alias: 'TiagoLisboa', nombre: 'Tiago Almeida Santos', bio: 'Aventurero digital europeo', pais: 'Portugal', idioma: 'pt', nivel: 7},
  {id: 17, alias: 'BramNL', nombre: 'Bram De Vries Bakker', bio: 'Ingeniero DevOps y jugador técnico', pais: 'Países Bajos', idioma: 'nl', nivel: 8},
  {id: 18, alias: 'AstridSwe', nombre: 'Astrid Lindqvist Berg', bio: 'Jugadora competitiva nórdica', pais: 'Suecia', idioma: 'sv', nivel: 6},
  {id: 19, alias: 'LukasSwiss', nombre: 'Lukas Keller Weber', bio: 'Estratega de precisión en Europa', pais: 'Suiza', idioma: 'de', nivel: 7},
  {id: 20, alias: 'KacperPol', nombre: 'Kacper Nowak Kowalski', bio: 'Coleccionista de logros y RPG', pais: 'Polonia', idioma: 'pl', nivel: 5},
  {id: 21, alias: 'LiamAus', nombre: 'Liam Murphy Wilson', bio: 'Explorador de Oceanía', pais: 'Australia', idioma: 'en', nivel: 7},
  {id: 22, alias: 'ChloeNZ', nombre: 'Chloe Taylor Brown', bio: 'Piloto y competidora de velocidad', pais: 'Nueva Zelanda', idioma: 'en', nivel: 8},
  {id: 23, alias: 'AaravInd', nombre: 'Aarav Sharma Patel', bio: 'Maestro de estrategia y MOBA', pais: 'India', idioma: 'hi', nivel: 6},
  {id: 24, alias: 'WeiBeijing', nombre: 'Wei Chen Wang', bio: 'Ingeniero de grafos y gamer', pais: 'China', idioma: 'zh', nivel: 7},
  {id: 25, alias: 'EthanSG', nombre: 'Ethan Tan Lim', bio: 'Competidor del sudeste asiático', pais: 'Singapur', idioma: 'en', nivel: 6},
  {id: 26, alias: 'SorenNor', nombre: 'Soren Hansen Larsen', bio: 'Coordinador regional y soporte', pais: 'Noruega', idioma: 'no', nivel: 5},
  {id: 27, alias: 'FrejaDen', nombre: 'Freja Jensen Nielsen', bio: 'Especialista en juegos tácticos', pais: 'Dinamarca', idioma: 'da', nivel: 7},
  {id: 28, alias: 'MikkoFin', nombre: 'Mikko Virtanen Korhonen', bio: 'Jugador técnico de simulación', pais: 'Finlandia', idioma: 'fi', nivel: 8},
  {id: 29, alias: 'NoahBel', nombre: 'Noah Peeters Janssens', bio: 'Jugador de equipo europeo', pais: 'Bélgica', idioma: 'nl', nivel: 6},
  {id: 30, alias: 'AoifeIre', nombre: 'Aoife Byrne Kelly', bio: 'Directora técnica y líder de clan', pais: 'Irlanda', idioma: 'en', nivel: 7}
] AS d
MERGE (u:Usuario {cve_usuario: d.id})
SET u.alias = d.alias,
    u.nombre_visible = d.nombre,
    u.biografia = d.bio,
    u.privacidad = 'PUBLICO',
    u.pais = d.pais,
    u.idioma = d.idioma,
    u.nivel = d.nivel,
    u.version = 1;

// 2. Juegos
UNWIND [
  {id: 1, nombre: 'Half-Life 3', modalidad: 'PAGO'},
  {id: 2, nombre: 'Portal Revolutions', modalidad: 'PAGO'},
  {id: 3, nombre: 'Counter-Strike 2', modalidad: 'GRATUITO'},
  {id: 4, nombre: 'Dota 2 Reborn', modalidad: 'GRATUITO'},
  {id: 5, nombre: 'Cyberpunk Odyssey', modalidad: 'PAGO'},
  {id: 6, nombre: 'The Witcher Realm', modalidad: 'PAGO'},
  {id: 7, nombre: 'Valorant Tactics', modalidad: 'GRATUITO'},
  {id: 8, nombre: 'League of Heroes', modalidad: 'GRATUITO'},
  {id: 9, nombre: 'Apex Champions', modalidad: 'GRATUITO'},
  {id: 10, nombre: 'Starfield Extended', modalidad: 'PAGO'},
  {id: 11, nombre: 'Elden Ring Shadow', modalidad: 'PAGO'},
  {id: 12, nombre: 'Grand Theft Online', modalidad: 'PAGO'},
  {id: 13, nombre: 'Overwatch Arena', modalidad: 'GRATUITO'},
  {id: 14, nombre: 'Destiny Guardians', modalidad: 'GRATUITO'},
  {id: 15, nombre: 'Baldurs Gate III', modalidad: 'PAGO'},
  {id: 16, nombre: 'Alan Wake Night', modalidad: 'PAGO'},
  {id: 17, nombre: 'Spider-Man Morales', modalidad: 'PAGO'},
  {id: 18, nombre: 'The Last Survival', modalidad: 'PAGO'},
  {id: 19, nombre: 'God of Ragnarok', modalidad: 'PAGO'},
  {id: 20, nombre: 'Horizon Forbidden', modalidad: 'PAGO'},
  {id: 21, nombre: 'Death Stranding 2', modalidad: 'PAGO'},
  {id: 22, nombre: 'Doom Eternal Dark', modalidad: 'PAGO'},
  {id: 23, nombre: 'Titanfall Frontier', modalidad: 'PAGO'},
  {id: 24, nombre: 'Fallout New Vegas 2', modalidad: 'PAGO'},
  {id: 25, nombre: 'Mass Effect Galaxy', modalidad: 'PAGO'},
  {id: 26, nombre: 'Persona Royal 6', modalidad: 'PAGO'},
  {id: 27, nombre: 'Silent Hill Remake', modalidad: 'PAGO'},
  {id: 28, nombre: 'Tekken Arena 8', modalidad: 'PAGO'},
  {id: 29, nombre: 'Stellaris Galaxy', modalidad: 'PAGO'},
  {id: 30, nombre: 'Hades Underworld', modalidad: 'PAGO'}
] AS d
MERGE (j:Juego {cve_juego: d.id})
SET j.nombre = d.nombre,
    j.modalidad = d.modalidad,
    j.version = 1;

// 3. Géneros
UNWIND [
  {id: 1, nombre: 'Acción'}, {id: 2, nombre: 'Aventura'}, {id: 3, nombre: 'RPG'},
  {id: 4, nombre: 'Estrategia'}, {id: 5, nombre: 'Deportes'}, {id: 6, nombre: 'Terror'},
  {id: 7, nombre: 'Simulación'}, {id: 8, nombre: 'Puzzle'}, {id: 9, nombre: 'Lucha'},
  {id: 10, nombre: 'Carreras'}, {id: 11, nombre: 'Plataformas'}, {id: 12, nombre: 'Supervivencia'},
  {id: 13, nombre: 'Sigilo'}, {id: 14, nombre: 'Mundo Abierto'}, {id: 15, nombre: 'MOBA'},
  {id: 16, nombre: 'Battle Royale'}, {id: 17, nombre: 'Cartas'}, {id: 18, nombre: 'Ritmo'},
  {id: 19, nombre: 'Construcción'}, {id: 20, nombre: 'Ciencia Ficción'}, {id: 21, nombre: 'Fantasía'},
  {id: 22, nombre: 'Cooperativo'}, {id: 23, nombre: 'Competitivo'}, {id: 24, nombre: 'Arcade'},
  {id: 25, nombre: 'Novela Visual'}, {id: 26, nombre: 'Táctico'}, {id: 27, nombre: 'Exploración'},
  {id: 28, nombre: 'Sandbox'}, {id: 29, nombre: 'Roguelike'}, {id: 30, nombre: 'Misterio'}
] AS d
MERGE (g:Genero {cve_genero: d.id})
SET g.nombre = d.nombre,
    g.version = 1;

// ES_DE_GENERO (Alineado con JUE_GEN de Oracle)
UNWIND [
  {j: 1, g: 1}, {j: 2, g: 8}, {j: 3, g: 1}, {j: 4, g: 4}, {j: 5, g: 3},
  {j: 6, g: 2}, {j: 7, g: 1}, {j: 8, g: 4}, {j: 9, g: 1}, {j: 10, g: 3},
  {j: 11, g: 3}, {j: 12, g: 14}, {j: 13, g: 1}, {j: 14, g: 20}, {j: 15, g: 3},
  {j: 16, g: 6}, {j: 17, g: 2}, {j: 18, g: 12}, {j: 19, g: 1}, {j: 20, g: 14},
  {j: 21, g: 2}, {j: 22, g: 1}, {j: 23, g: 1}, {j: 24, g: 3}, {j: 25, g: 3},
  {j: 26, g: 3}, {j: 27, g: 6}, {j: 28, g: 9}, {j: 29, g: 4}, {j: 30, g: 29}
] AS d
MATCH (j:Juego {cve_juego: d.j}), (g:Genero {cve_genero: d.g})
MERGE (j)-[:ES_DE_GENERO]->(g);

// 4. Logros y TIENE_LOGRO
UNWIND range(1, 30) AS id
MATCH (j:Juego {cve_juego: id})
MERGE (l:Logro {cve_logro: id})
SET l.nombre = 'Logro Maestro ' + toString(id),
    l.descripcion = 'Completa el desafío principal de ' + j.nombre,
    l.version = 1
MERGE (j)-[:TIENE_LOGRO]->(l);

// OBTUVO
UNWIND range(1, 30) AS id
MATCH (u:Usuario {cve_usuario: id}), (l:Logro {cve_logro: id})
MERGE (u)-[r:OBTUVO]->(l)
SET r.fecha = date('2026-10-25');

// JUEGA
UNWIND range(1, 30) AS id
MATCH (u:Usuario {cve_usuario: id}), (j:Juego {cve_juego: id})
MERGE (u)-[r:JUEGA]->(j)
SET r.horas = 40 + (id * 3);

// DESEA
UNWIND range(1, 30) AS id
WITH id, CASE WHEN id < 30 THEN id + 1 ELSE 1 END AS next_j
MATCH (u:Usuario {cve_usuario: id}), (j:Juego {cve_juego: next_j})
MERGE (u)-[r:DESEA]->(j)
SET r.fecha = date('2026-10-18');

// AMIGO_DE
UNWIND [
  {a: 1, b: 2}, {a: 1, b: 4}, {a: 1, b: 5}, {a: 1, b: 6}, {a: 2, b: 3},
  {a: 3, b: 7}, {a: 4, b: 5}, {a: 5, b: 6}, {a: 6, b: 8}, {a: 7, b: 8},
  {a: 8, b: 9}, {a: 9, b: 10}, {a: 10, b: 11}, {a: 11, b: 12}, {a: 12, b: 13},
  {a: 13, b: 14}, {a: 14, b: 15}, {a: 15, b: 16}, {a: 16, b: 17}, {a: 17, b: 18},
  {a: 18, b: 19}, {a: 19, b: 20}, {a: 20, b: 21}, {a: 21, b: 22}, {a: 22, b: 23},
  {a: 23, b: 24}, {a: 24, b: 25}, {a: 25, b: 26}, {a: 26, b: 27}, {a: 27, b: 28},
  {a: 28, b: 29}, {a: 29, b: 30}, {a: 30, b: 1}
] AS d
MATCH (a:Usuario {cve_usuario: d.a}), (b:Usuario {cve_usuario: d.b})
MERGE (a)-[r:AMIGO_DE]->(b)
SET r.fecha = date('2026-10-22'),
    r.estado = 'ACEPTADA';

// 5. Grupos, CREO_GRUPO y MIEMBRO_DE
UNWIND [
  {id: 1, nombre: 'LaSalle Devs', creador: 4},
  {id: 2, nombre: 'Linux Gamers MX', creador: 1},
  {id: 3, nombre: 'Quetzales MX', creador: 2},
  {id: 4, nombre: 'Iberia Squad', creador: 3},
  {id: 5, nombre: 'Shadow Raiders', creador: 5},
  {id: 6, nombre: 'Apex Hunters', creador: 6},
  {id: 7, nombre: 'Madrid Legends', creador: 7},
  {id: 8, nombre: 'Northern Lights', creador: 8},
  {id: 9, nombre: 'Quebec Frost', creador: 9},
  {id: 10, nombre: 'Pacific Ronin', creador: 10},
  {id: 11, nombre: 'Pampa Riders', creador: 11},
  {id: 12, nombre: 'Andes Eagles', creador: 12},
  {id: 13, nombre: 'Cafe Masters', creador: 13},
  {id: 14, nombre: 'Inca Guardians', creador: 14},
  {id: 15, nombre: 'Roma Legions', creador: 15},
  {id: 16, nombre: 'Luso Navigators', creador: 16},
  {id: 17, nombre: 'Orange Vanguard', creador: 17},
  {id: 18, nombre: 'Nordic Wolves', creador: 18},
  {id: 19, nombre: 'Alpine Titans', creador: 19},
  {id: 20, nombre: 'Vistula Knights', creador: 20},
  {id: 21, nombre: 'Southern Cross', creador: 21},
  {id: 22, nombre: 'Kiwi Aces', creador: 22},
  {id: 23, nombre: 'Bengal Tigers', creador: 23},
  {id: 24, nombre: 'Dragon Core', creador: 24},
  {id: 25, nombre: 'Lion City Ops', creador: 25},
  {id: 26, nombre: 'Fjord Raiders', creador: 26},
  {id: 27, nombre: 'Viking Shield', creador: 27},
  {id: 28, nombre: 'Suomi Sniper', creador: 28},
  {id: 29, nombre: 'Benelux Elite', creador: 29},
  {id: 30, nombre: 'Celtic Storm', creador: 30}
] AS d
MATCH (u:Usuario {cve_usuario: d.creador})
MERGE (g:Grupo {cve_grupo: d.id})
SET g.nombre = d.nombre,
    g.fecha = date('2026-10-20'),
    g.version = 1
MERGE (u)-[:CREO_GRUPO]->(g)
MERGE (u)-[m:MIEMBRO_DE]->(g)
SET m.rol = 'FUNDADOR',
    m.fecha = date('2026-10-20');

// Agregar miembros adicionales a clanes principales
UNWIND [
  {u: 1, g: 1}, {u: 5, g: 1}, {u: 6, g: 1},
  {u: 4, g: 2}, {u: 2, g: 2}, {u: 3, g: 4}
] AS d
MATCH (u:Usuario {cve_usuario: d.u}), (g:Grupo {cve_grupo: d.g})
MERGE (u)-[m:MIEMBRO_DE]->(g)
SET m.rol = 'MIEMBRO',
    m.fecha = date('2026-10-21');

// 6. Mensajes, ENVIO y DIRIGIDO_A
UNWIND range(1, 30) AS id
WITH id, CASE WHEN id < 30 THEN id + 1 ELSE 1 END AS receptor
MATCH (a:Usuario {cve_usuario: id}), (b:Usuario {cve_usuario: receptor})
MERGE (m:Mensaje {cve_mensaje: id})
SET m.contenido = 'Hola ' + b.alias + ', ¿entramos a partida competitiva?',
    m.fecha = date('2026-11-10'),
    m.version = 1
MERGE (a)-[:ENVIO]->(m)
MERGE (m)-[:DIRIGIDO_A]->(b);

// 7. RESENO
UNWIND range(1, 30) AS id
MATCH (u:Usuario {cve_usuario: id}), (j:Juego {cve_juego: id})
MERGE (u)-[r:RESENO]->(j)
SET r.fecha = date('2026-10-26'),
    r.recomienda = true,
    r.texto = 'Excelente experiencia competitiva y fluida.';

// 8. Publicaciones, PUBLICO, SOBRE_JUEGO y REACCIONO_A
UNWIND range(1, 30) AS id
WITH id, CASE WHEN id < 30 THEN id + 1 ELSE 1 END AS reactor
MATCH (u:Usuario {cve_usuario: id}), (r:Usuario {cve_usuario: reactor}), (j:Juego {cve_juego: id})
MERGE (p:Publicacion {id_publicacion: id})
SET p.texto = 'Busco equipo para jugar ' + j.nombre,
    p.fecha = date('2026-11-10'),
    p.version = 1
MERGE (u)-[:PUBLICO]->(p)
MERGE (p)-[:SOBRE_JUEGO]->(j)
MERGE (r)-[re:REACCIONO_A]->(p)
SET re.tipo = 'ME_GUSTA',
    re.fecha = date('2026-11-11');

// 9. BusquedaMatch, SOLICITO_MATCH y PARA_JUEGO
UNWIND [
  {id: 101, u: 1, reg: 'MX'}, {id: 102, u: 2, reg: 'MX'}, {id: 103, u: 3, reg: 'EU'},
  {id: 104, u: 4, reg: 'MX'}, {id: 105, u: 5, reg: 'MX'}, {id: 106, u: 6, reg: 'MX'},
  {id: 107, u: 7, reg: 'EU'}, {id: 108, u: 8, reg: 'NA'}, {id: 109, u: 9, reg: 'NA'},
  {id: 110, u: 10, reg: 'AS'}, {id: 111, u: 11, reg: 'SA'}, {id: 112, u: 12, reg: 'SA'},
  {id: 113, u: 13, reg: 'SA'}, {id: 114, u: 14, reg: 'SA'}, {id: 115, u: 15, reg: 'EU'},
  {id: 116, u: 16, reg: 'EU'}, {id: 117, u: 17, reg: 'EU'}, {id: 118, u: 18, reg: 'EU'},
  {id: 119, u: 19, reg: 'EU'}, {id: 120, u: 20, reg: 'EU'}, {id: 121, u: 21, reg: 'OC'},
  {id: 122, u: 22, reg: 'OC'}, {id: 123, u: 23, reg: 'AS'}, {id: 124, u: 24, reg: 'AS'},
  {id: 125, u: 25, reg: 'AS'}, {id: 126, u: 26, reg: 'EU'}, {id: 127, u: 27, reg: 'EU'},
  {id: 128, u: 28, reg: 'EU'}, {id: 129, u: 29, reg: 'EU'}, {id: 130, u: 30, reg: 'EU'}
] AS d
MATCH (u:Usuario {cve_usuario: d.u}), (j:Juego {cve_juego: 3})
MERGE (b:BusquedaMatch {id_busqueda: d.id})
SET b.modo = 'COMPETITIVO',
    b.nivel = u.nivel,
    b.region = d.reg,
    b.estado = 'ACTIVA',
    b.fecha = date('2026-11-12'),
    b.version = 1
MERGE (u)-[:SOLICITO_MATCH]->(b)
MERGE (b)-[:PARA_JUEGO]->(j);

// COMPATIBLE_CON
UNWIND [
  {a: 101, b: 102}, {a: 101, b: 104}, {a: 101, b: 105}, {a: 101, b: 106},
  {a: 102, b: 104}, {a: 104, b: 105}, {a: 104, b: 106}, {a: 105, b: 106},
  {a: 103, b: 107}, {a: 103, b: 115}, {a: 107, b: 116}, {a: 108, b: 109},
  {a: 110, b: 123}, {a: 110, b: 124}, {a: 111, b: 112}, {a: 113, b: 114},
  {a: 117, b: 118}, {a: 119, b: 120}, {a: 121, b: 122}, {a: 125, b: 124},
  {a: 126, b: 127}, {a: 128, b: 129}, {a: 129, b: 130}
] AS d
MATCH (b1:BusquedaMatch {id_busqueda: d.a}), (b2:BusquedaMatch {id_busqueda: d.b})
MERGE (b1)-[r:COMPATIBLE_CON]->(b2)
SET r.puntuacion = 100 - abs(b1.nivel - b2.nivel) * 10,
    r.motivo = 'Mismo juego, region y rango de nivel compatible';

// 10. Partidas, DE_JUEGO y PARTICIPA_EN
UNWIND range(1, 30) AS id
MATCH (u:Usuario {cve_usuario: id}), (j:Juego {cve_juego: id})
MERGE (p:Partida {id_partida: 500 + id})
SET p.modo = 'COMPETITIVO',
    p.estado = 'FINALIZADA',
    p.fecha = date('2026-11-11'),
    p.version = 1
MERGE (p)-[:DE_JUEGO]->(j)
MERGE (u)-[:PARTICIPA_EN]->(p);