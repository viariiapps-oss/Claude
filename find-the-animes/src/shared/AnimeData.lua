-- AnimeData (ModuleScript en ReplicatedStorage.FindTheAnimes)
-- Lista de personajes que hay que encontrar. Para añadir uno nuevo, copia
-- una entrada, cambia el id (único) y su posición en el mapa.
--
-- Campos:
--   id          identificador único (también el nombre del modelo en Workspace)
--   name/title  nombre y título que se muestran al encontrarlo
--   rarity      Comun | Raro | Epico | Legendario | Mitico
--   zone/hint   zona del mapa y pista que se ve en el Índice
--   position    dónde van los pies del personaje
--   scale       tamaño (1 = normal)
--   skin, hair, outfit, outfit2 (pantalón), eyes, accent: colores
--   hairStyle   spiky | long | twintails | ponytail | bun | short | none
--   accessories sword, cape, staff, headband, mask, piratehat, gloves, wings,
--               halo, horns, crown, scarf, antenna, ears, tail, headset
--   badgeId     (opcional) insignia que se da al encontrarlo
--
-- ¿Quieres usar tus propios modelos? Pon un Model con el mismo nombre que el
-- id dentro de ServerStorage > AnimeModels y se usará en lugar del generado.

local C = Color3.fromRGB
local V = Vector3.new

local AnimeData = {}

-- Insignia por encontrarlos todos (0 = desactivada)
AnimeData.CompletionBadgeId = 0

AnimeData.Rarities = {
	Comun = { name = "Común", color = C(190, 190, 190), order = 1 },
	Raro = { name = "Raro", color = C(70, 150, 255), order = 2 },
	Epico = { name = "Épico", color = C(170, 80, 255), order = 3 },
	Legendario = { name = "Legendario", color = C(255, 190, 40), order = 4 },
	Mitico = { name = "Mítico", color = C(255, 60, 120), order = 5 },
}

local SKIN = C(255, 224, 196)

AnimeData.Characters = {
	{
		id = "hana", name = "Hana", title = "Maga del Cerezo", rarity = "Comun",
		zone = "Pueblo", hint = "Le gusta escuchar el agua de la fuente del pueblo.",
		position = V(14, 0, 6),
		skin = SKIN, hair = C(255, 170, 200), hairStyle = "long",
		outfit = C(255, 240, 245), outfit2 = C(240, 130, 170), eyes = C(230, 80, 140),
		accent = C(255, 120, 180), accessories = { "staff" },
	},
	{
		id = "pocho", name = "Pocho", title = "Espíritu Mascota", rarity = "Comun",
		zone = "Bosque", hint = "Algo pequeñito se esconde entre los arbustos del bosque.",
		position = V(-140, 0, 40), scale = 0.7,
		skin = C(255, 250, 240), hair = C(255, 255, 255), hairStyle = "short",
		outfit = C(250, 250, 255), outfit2 = C(235, 240, 255), eyes = C(80, 160, 255),
		accent = C(120, 200, 255), accessories = { "ears", "tail" },
	},
	{
		id = "taro", name = "Taro", title = "Pirata Novato", rarity = "Comun",
		zone = "Playa", hint = "Sueña con navegar. ¿Has mirado en su barco?",
		position = V(55, 2, 190),
		skin = SKIN, hair = C(90, 60, 40), hairStyle = "short",
		outfit = C(200, 40, 40), outfit2 = C(60, 90, 160), eyes = C(60, 40, 20),
		accent = C(40, 40, 40), accessories = { "piratehat", "sword" },
	},
	{
		id = "kenta", name = "Kenta", title = "Ninja de la Sombra", rarity = "Raro",
		zone = "Pueblo", hint = "Las sombras detrás de las casas del pueblo esconden algo.",
		position = V(-53, 0, -30),
		skin = SKIN, hair = C(40, 50, 90), hairStyle = "spiky",
		outfit = C(40, 40, 55), outfit2 = C(30, 30, 40), eyes = C(200, 30, 30),
		accent = C(90, 90, 120), accessories = { "mask", "headband", "sword" },
	},
	{
		id = "akira", name = "Akira", title = "Boxeador Relámpago", rarity = "Raro",
		zone = "Pueblo", hint = "Entrena en las alturas: sube por la escalera de una casa.",
		position = V(40, 15, -30),
		skin = SKIN, hair = C(255, 220, 60), hairStyle = "spiky",
		outfit = C(250, 250, 250), outfit2 = C(30, 30, 30), eyes = C(255, 200, 0),
		accent = C(220, 30, 30), accessories = { "gloves", "headband" },
	},
	{
		id = "coral", name = "Coral", title = "Sirena Guerrera", rarity = "Raro",
		zone = "Playa", hint = "Vive en la islita del lago.",
		position = V(0, 2, 245),
		skin = SKIN, hair = C(40, 200, 190), hairStyle = "long",
		outfit = C(255, 140, 120), outfit2 = C(40, 170, 170), eyes = C(40, 200, 190),
		accent = C(255, 200, 80), accessories = { "staff", "crown" },
	},
	{
		id = "kaze", name = "Kaze", title = "Samurái del Viento", rarity = "Raro",
		zone = "Montaña", hint = "Medita a la sombra de la montaña, por la parte de atrás.",
		position = V(232, 0, -120),
		skin = SKIN, hair = C(230, 230, 240), hairStyle = "ponytail",
		outfit = C(70, 110, 170), outfit2 = C(40, 40, 60), eyes = C(120, 200, 255),
		accent = C(200, 240, 255), accessories = { "sword", "scarf" },
	},
	{
		id = "chibi", name = "Chibi-Bot", title = "Robot Kawaii", rarity = "Raro",
		zone = "Pueblo", hint = "Alguien se refugia dentro de una de las casas.",
		position = V(43, 0.2, 20), scale = 0.8,
		skin = C(200, 210, 220), hair = C(200, 210, 220), hairStyle = "none",
		outfit = C(120, 180, 255), outfit2 = C(90, 100, 120), eyes = C(0, 255, 200),
		accent = C(0, 255, 200), accessories = { "antenna" },
	},
	{
		id = "yuki", name = "Yuki", title = "Sacerdotisa de Hielo", rarity = "Epico",
		zone = "Templo", hint = "Detrás del templo siempre está nevando...",
		position = V(20, 0, -258),
		skin = SKIN, hair = C(190, 230, 255), hairStyle = "long",
		outfit = C(255, 255, 255), outfit2 = C(200, 40, 60), eyes = C(100, 180, 255),
		accent = C(170, 230, 255), accessories = { "crown" },
	},
	{
		id = "ryuu", name = "Ryuu", title = "Espadachín de Fuego", rarity = "Epico",
		zone = "Templo", hint = "Custodia el templo en lo alto de las escaleras.",
		position = V(0, 15, -225),
		skin = SKIN, hair = C(230, 50, 30), hairStyle = "spiky",
		outfit = C(30, 30, 30), outfit2 = C(150, 30, 30), eyes = C(255, 140, 0),
		accent = C(255, 120, 0), accessories = { "sword", "cape" },
	},
	{
		id = "sora", name = "Sora", title = "Piloto de Mecha", rarity = "Epico",
		zone = "Montaña", hint = "Aterrizó en el primer nivel de la montaña.",
		position = V(147, 20, -60),
		skin = SKIN, hair = C(255, 140, 40), hairStyle = "short",
		outfit = C(255, 255, 255), outfit2 = C(60, 120, 255), eyes = C(60, 120, 255),
		accent = C(255, 60, 60), accessories = { "headset" },
	},
	{
		id = "rin", name = "Rin", title = "Cazadora de Demonios", rarity = "Epico",
		zone = "Bosque", hint = "Caza en la parte más profunda y oscura del bosque.",
		position = V(-235, 0, -60),
		skin = SKIN, hair = C(25, 25, 30), hairStyle = "twintails",
		outfit = C(40, 80, 60), outfit2 = C(30, 30, 30), eyes = C(180, 60, 200),
		accent = C(120, 200, 140), accessories = { "sword", "scarf" },
	},
	{
		id = "daichi", name = "Daichi", title = "Monje de Tierra", rarity = "Legendario",
		zone = "Montaña", hint = "Medita en la cima más alta del mapa.",
		position = V(180, 60, -80),
		skin = C(230, 190, 150), hair = C(0, 0, 0), hairStyle = "none",
		outfit = C(230, 130, 40), outfit2 = C(180, 90, 30), eyes = C(110, 70, 40),
		accent = C(255, 215, 80), accessories = { "staff", "halo" },
	},
	{
		id = "nyx", name = "Nyx", title = "Reina Vampira", rarity = "Legendario",
		zone = "Bosque", hint = "Una cripta oscura junto al bosque guarda a la reina de la noche.",
		position = V(-191, 0.2, 140),
		skin = C(245, 235, 240), hair = C(200, 170, 230), hairStyle = "long",
		outfit = C(40, 0, 30), outfit2 = C(90, 0, 40), eyes = C(255, 30, 60),
		accent = C(180, 0, 40), accessories = { "wings", "crown", "cape" },
	},
	{
		id = "mei", name = "Mei", title = "Chica Mágica Estelar", rarity = "Mitico",
		zone = "Cielo", hint = "Solo los más valientes llegan a las nubes. Busca las plataformas flotantes.",
		position = V(74, 68, 115),
		skin = SKIN, hair = C(255, 200, 90), hairStyle = "twintails",
		outfit = C(255, 120, 200), outfit2 = C(255, 255, 255), eyes = C(255, 90, 200),
		accent = C(255, 240, 120), accessories = { "staff", "wings", "halo" },
	},
}

function AnimeData.GetById(id)
	for _, def in ipairs(AnimeData.Characters) do
		if def.id == id then
			return def
		end
	end
	return nil
end

return AnimeData
