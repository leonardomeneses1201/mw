@echo off
setlocal enabledelayedexpansion

echo Creando estructura de directorios y archivos vacios para CraftCPP...

REM Directorios principales
mkdir assets\textures\gui 2>nul
mkdir assets\sounds\block 2>nul
mkdir assets\sounds\mob 2>nul
mkdir assets\sounds\ui 2>nul
mkdir assets\sounds\music 2>nul
mkdir assets\fonts 2>nul
mkdir assets\shaders 2>nul

mkdir src\block 2>nul
mkdir src\biome 2>nul
mkdir src\item 2>nul
mkdir src\crafting 2>nul
mkdir src\smelting 2>nul
mkdir src\brewing 2>nul
mkdir src\enchantment 2>nul
mkdir src\trading 2>nul
mkdir src\inventory 2>nul
mkdir src\entity 2>nul
mkdir src\world 2>nul
mkdir src\physics 2>nul
mkdir src\particles 2>nul
mkdir src\audio 2>nul
mkdir src\redstone 2>nul
mkdir src\ui 2>nul
mkdir src\player 2>nul
mkdir src\persistence 2>nul
mkdir src\network 2>nul
mkdir src\utils 2>nul

mkdir tests 2>nul
mkdir docs 2>nul

REM Archivos raíz
type nul > build.bat
type nul > CMakeLists.txt
type nul > setup_windows.ps1
type nul > setup_linux.sh
type nul > setup_mac.command
type nul > README.md
type nul > README_Windows.md
type nul > README_Linux.md
type nul > README_Mac.md

REM Archivos de assets (solo los .png y placeholders, se pueden crear vacíos)
type nul > assets\textures\block_atlas.png
type nul > assets\textures\item_atlas.png
REM No se crean archivos dentro de gui, sounds, fonts, shaders (son directorios vacíos)

REM Archivos src raíz
type nul > src\main.cpp
type nul > src\Game.h
type nul > src\Game.cpp
type nul > src\Camera.h
type nul > src\Camera.cpp
type nul > src\Shader.h

REM Archivos block
for %%f in (Block.h Block.cpp BlockRegistry.h BlockRegistry.cpp AllBlocks.h WoodBlocks.cpp StoneBlocks.cpp MetalBlocks.cpp TerracottaBlocks.cpp WoolBlocks.cpp GlassBlocks.cpp DecorativeBlocks.cpp RedstoneBlocks.cpp PlantBlocks.cpp FunctionalBlocks.cpp MiscBlocks.cpp CoralBlocks.cpp RailBlocks.cpp AdditionalFunctionalBlocks.cpp BannerBlocks.cpp) do type nul > src\block\%%f

REM Archivos biome
for %%f in (Biome.h Biome.cpp BiomeRegistry.h BiomeRegistry.cpp AllBiomes.h GeneratedBiomes.cpp) do type nul > src\biome\%%f

REM Archivos item
for %%f in (Item.h Item.cpp ItemRegistry.h ItemRegistry.cpp ItemStack.h GeneratedItems.cpp) do type nul > src\item\%%f

REM Archivos crafting
for %%f in (CraftingRecipe.h CraftingManager.h CraftingManager.cpp CraftingData.cpp) do type nul > src\crafting\%%f

REM Archivos smelting
for %%f in (SmeltingRecipe.h SmeltingManager.h SmeltingManager.cpp SmeltingData.cpp FuelData.cpp) do type nul > src\smelting\%%f

REM Archivos brewing
for %%f in (BrewingRecipe.h BrewingManager.h BrewingManager.cpp BrewingData.cpp) do type nul > src\brewing\%%f

REM Archivos enchantment
for %%f in (Enchantment.h EnchantmentManager.h EnchantmentManager.cpp EnchantmentData.cpp) do type nul > src\enchantment\%%f

REM Archivos trading
for %%f in (TradingOffer.h VillagerProfession.h TradingManager.h TradingManager.cpp TradingData.cpp) do type nul > src\trading\%%f

REM Archivos inventory
for %%f in (Inventory.h Inventory.cpp PlayerInventory.h) do type nul > src\inventory\%%f

REM Archivos entity
for %%f in (Entity.h Entity.cpp Mob.h Mob.cpp Pathfinder.h Pathfinder.cpp Zombie.h Zombie.cpp Skeleton.h Skeleton.cpp Creeper.h Creeper.cpp Spider.h Spider.cpp Enderman.h Enderman.cpp Animal.h Animal.cpp SpawnManager.h SpawnManager.cpp EntityManager.h) do type nul > src\entity\%%f

REM Archivos world
for %%f in (Chunk.h Chunk.cpp World.h World.cpp WorldGen.h WorldGen.cpp PerlinNoise.h FluidSimulation.h FluidSimulation.cpp TreeGenerator.h TreeGenerator.cpp StructureGenerator.h StructureGenerator.cpp LightPropagation.h LightPropagation.cpp) do type nul > src\world\%%f

REM Archivos physics
for %%f in (PhysicsEngine.h PhysicsEngine.cpp Collision.h Collision.cpp) do type nul > src\physics\%%f

REM Archivos particles
for %%f in (Particle.h ParticleManager.h ParticleManager.cpp ParticleShader.h) do type nul > src\particles\%%f

REM Archivos audio
for %%f in (AudioManager.h AudioManager.cpp SoundEvent.h MusicPlayer.h MusicPlayer.cpp) do type nul > src\audio\%%f

REM Archivos redstone
for %%f in (RedstoneWire.h RedstoneWire.cpp RedstoneNetwork.h) do type nul > src\redstone\%%f

REM Archivos ui
for %%f in (ImGuiManager.h ImGuiManager.cpp InventoryWindow.h InventoryWindow.cpp CraftingWindow.h CraftingWindow.cpp FurnaceWindow.h FurnaceWindow.cpp BrewingStandWindow.h BrewingStandWindow.cpp EnchantingTableWindow.h EnchantingTableWindow.cpp TradingWindow.h TradingWindow.cpp UIManager.h UIManager.cpp SettingsWindow.h) do type nul > src\ui\%%f

REM Archivos player
for %%f in (Player.h Player.cpp PlayerEffects.h) do type nul > src\player\%%f

REM Archivos persistence
for %%f in (ChunkSerializer.h ChunkSerializer.cpp WorldSave.h WorldSave.cpp PlayerSave.h PlayerSave.cpp EntitySave.h EntitySave.cpp BlockEntitySave.h BlockEntitySave.cpp) do type nul > src\persistence\%%f

REM Archivos network
for %%f in (Server.h Server.cpp Client.h Client.cpp Packet.h) do type nul > src\network\%%f

REM Archivos utils
for %%f in (Random.h MathUtils.h FileUtils.h DeveloperGuide.md) do type nul > src\utils\%%f

REM docs
type nul > docs\crafting_guide.pdf

echo Estructura creada con exito. Todos los archivos estan vacios.