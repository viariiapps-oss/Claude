# FIND THE ANIMES (Roblox)

Juego de Roblox estilo "Find the …": hay **15 personajes anime** escondidos por el mapa y tienes que encontrarlos todos.

## Qué incluye

- **Mapa generado automáticamente** con 6 zonas: Pueblo (spawn con fuente y casas), Bosque con cripta, Templo con torii y zona nevada, Montaña de 3 niveles con escaleras, Playa con barco e isla, y un camino de plataformas flotantes hasta las nubes.
- **15 personajes originales de estilo anime**, construidos con bloques (cabeza grande, ojos anime con brillo, pelo y accesorios como espadas, capas, alas, aureolas…).
- **5 rarezas**: Común, Raro, Épico, Legendario y Mítico, cada una con su color, luz y destellos.
- **Para encontrar a un personaje** basta con tocarlo o pulsar **E** (también funciona en móvil).
- **Contador** con barra de progreso y **leaderstats** ("Encontrados").
- **Índice** (botón 📖) con todos los personajes: los que no has encontrado aparecen como `???` con una **pista**.
- Aviso animado al encontrar uno, mensajes globales cuando alguien encuentra uno Legendario o Mítico o los encuentra todos, y celebración final.
- **Guardado del progreso** con DataStore, con autoguardado cada 60 s y al salir.
- Comprobación de distancia en el servidor (anti-trampas).
- Insignias opcionales (`badgeId` por personaje y `CompletionBadgeId`).

## Instalación

### Opción A: con Rojo (recomendado)

```bash
cd find-the-animes
```

```bash
rojo serve
```

En Roblox Studio, abre el plugin de Rojo y pulsa **Connect**. O genera directamente un archivo de lugar:

```bash
rojo build -o FindTheAnimes.rbxlx
```

### Opción B: copiar y pegar en Studio

1. En **ReplicatedStorage** crea una carpeta `FindTheAnimes` y dentro un **ModuleScript** `AnimeData` con el contenido de `src/shared/AnimeData.lua`.
2. En **ServerScriptService** crea una carpeta `FindTheAnimes` con:
   - un **Script** `Main` → `src/server/Main.server.lua`
   - un **ModuleScript** `MapBuilder` → `src/server/MapBuilder.lua`
   - un **ModuleScript** `CharacterBuilder` → `src/server/CharacterBuilder.lua`
3. En **StarterPlayer > StarterPlayerScripts** crea un **LocalScript** `AnimeUI` → `src/client/AnimeUI.client.lua`.
4. Borra la Baseplate y el SpawnLocation del lugar vacío (el juego crea los suyos) y pulsa **Play**.

> Para que se guarde el progreso en Studio, publica el juego y activa
> *Game Settings > Security > Enable Studio Access to API Services*.

## Personalizar

- **Añadir o editar personajes:** en `AnimeData.lua`. Cada entrada tiene nombre, rareza, zona, pista, posición, colores, peinado y accesorios.
- **Usar tus propios modelos:** pon un `Model` dentro de `ServerStorage > AnimeModels` con el mismo nombre que el `id` del personaje (por ejemplo `hana`). Se usará en lugar del generado.
- **Colocarlos a mano:** crea `Workspace > AnimeSpawns` y dentro Parts con el nombre del `id`. El personaje aparecerá encima de cada Part.
- **Tu propio mapa:** si existe una carpeta `Workspace > Map`, no se genera el mapa automático.
- **Insignias:** pon el ID en `AnimeData.CompletionBadgeId` o en el `badgeId` de cada personaje.

## Personajes

| Rareza | Personajes |
| --- | --- |
| Común | Hana, Pocho, Taro |
| Raro | Kenta, Akira, Coral, Kaze, Chibi-Bot |
| Épico | Yuki, Ryuu, Sora, Rin |
| Legendario | Daichi, Nyx |
| Mítico | Mei |

Los personajes son originales y de inspiración anime. Si los sustituyes por personajes de series reales, ten en cuenta las normas de Roblox sobre propiedad intelectual: lo más seguro es usar diseños propios.
