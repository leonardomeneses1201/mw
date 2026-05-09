@echo off
setlocal enabledelayedexpansion

echo Creando archivos de persistence para CraftCPP...

if not exist src\persistence mkdir src\persistence

rem ========== ChunkSerializer.h ==========
(
echo #pragma once
echo #include "../world/Chunk.h"
echo #include ^<string^>
echo.
echo class ChunkSerializer {
echo public:
echo     static bool save(const Chunk^& chunk, const std::string^& worldDir);
echo     static bool load(Chunk^& chunk, const std::string^& worldDir);
echo     static bool exists(int cx, int cz, const std::string^& worldDir);
echo };
) > src\persistence\ChunkSerializer.h

rem ========== ChunkSerializer.cpp ==========
(
echo #include "ChunkSerializer.h"
echo #include ^<fstream^>
echo #include ^<filesystem^>
echo.
echo bool ChunkSerializer::save(const Chunk^& chunk, const std::string^& worldDir) {
echo     // stub
echo     return true;
echo }
echo bool ChunkSerializer::load(Chunk^& chunk, const std::string^& worldDir) {
echo     // stub
echo     return false;
echo }
echo bool ChunkSerializer::exists(int cx, int cz, const std::string^& worldDir) {
echo     return false;
echo }
) > src\persistence\ChunkSerializer.cpp

rem ========== WorldSave.h ==========
(
echo #pragma once
echo #include "../world/World.h"
echo #include ^<string^>
echo.
echo class WorldSave {
echo public:
echo     static bool save(World^& world, const std::string^& worldDir);
echo     static bool load(World^& world, const std::string^& worldDir);
echo };
) > src\persistence\WorldSave.h

rem ========== WorldSave.cpp ==========
(
echo #include "WorldSave.h"
echo.
echo bool WorldSave::save(World^& world, const std::string^& worldDir) {
echo     return true;
echo }
echo bool WorldSave::load(World^& world, const std::string^& worldDir) {
echo     return true;
echo }
) > src\persistence\WorldSave.cpp

rem ========== PlayerSave.h ==========
(
echo #pragma once
echo #include "../player/Player.h"
echo #include ^<string^>
echo.
echo class PlayerSave {
echo public:
echo     static bool save(const Player^& player, const std::string^& worldDir);
echo     static bool load(Player^& player, const std::string^& worldDir);
echo };
) > src\persistence\PlayerSave.h

rem ========== PlayerSave.cpp ==========
(
echo #include "PlayerSave.h"
echo #include ^<fstream^>
echo.
echo bool PlayerSave::save(const Player^& player, const std::string^& worldDir) {
echo     // stub
echo     return true;
echo }
echo bool PlayerSave::load(Player^& player, const std::string^& worldDir) {
echo     // stub
echo     return false;
echo }
) > src\persistence\PlayerSave.cpp

rem ========== EntitySave.h ==========
(
echo #pragma once
echo #include "../entity/EntityManager.h"
echo #include ^<string^>
echo.
echo class EntitySave {
echo public:
echo     static bool save(const EntityManager^& manager, const std::string^& worldDir);
echo     static bool load(EntityManager^& manager, const std::string^& worldDir);
echo };
) > src\persistence\EntitySave.h

rem ========== EntitySave.cpp ==========
(
echo #include "EntitySave.h"
echo.
echo bool EntitySave::save(const EntityManager^& manager, const std::string^& worldDir) {
echo     return true;
echo }
echo bool EntitySave::load(EntityManager^& manager, const std::string^& worldDir) {
echo     return true;
echo }
) > src\persistence\EntitySave.cpp

rem ========== BlockEntitySave.h ==========
(
echo #pragma once
echo #include "../world/World.h"
echo #include ^<string^>
echo.
echo class BlockEntitySave {
echo public:
echo     static bool save(const World^& world, const std::string^& worldDir);
echo     static bool load(World^& world, const std::string^& worldDir);
echo };
) > src\persistence\BlockEntitySave.h

rem ========== BlockEntitySave.cpp ==========
(
echo #include "BlockEntitySave.h"
echo.
echo bool BlockEntitySave::save(const World^& world, const std::string^& worldDir) {
echo     return true;
echo }
echo bool BlockEntitySave::load(World^& world, const std::string^& worldDir) {
echo     return true;
echo }
) > src\persistence\BlockEntitySave.cpp

echo Archivos de persistence generados correctamente.
pause