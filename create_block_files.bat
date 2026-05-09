@echo off
setlocal enabledelayedexpansion

echo Creando archivos de bloque para CraftCPP...

if not exist src\block mkdir src\block

rem ========== Block.h ==========
(
echo #pragma once
echo #include ^<string^>
echo #include ^<glm/glm.hpp^>
echo #include ^<cstdint^>
echo.
echo struct BlockProperties {
echo     std::string name;
echo     glm::vec2 texTop{0,0};
echo     glm::vec2 texSide{0,0};
echo     glm::vec2 texBottom{0,0};
echo     bool solid = true;
echo     bool transparent = false;
echo     float hardness = 1.0f;
echo     float blastResistance = 1.0f;
echo     bool gravity = false;
echo     bool fluid = false;
echo     bool opaque = true;
echo     int lightEmission = 0;
echo     bool isRedstoneSource = false;
echo     bool isRedstoneReceiver = false;
echo };
echo.
echo using BlockID = uint16_t;
echo constexpr BlockID AIR_ID = 0;
echo.
echo class Block {
echo public:
echo     Block(BlockID id, const BlockProperties^& props);
echo     BlockID getId() const;
echo     const std::string^& getName() const;
echo     const BlockProperties^& getProps() const;
echo     bool isSolid() const;
echo     bool isTransparent() const;
echo     bool isFluid() const;
echo     bool isOpaque() const;
echo     float getHardness() const;
echo     float getBlastResistance() const;
echo     bool hasGravity() const;
echo     int getLightEmission() const;
echo     bool isRedstoneSource() const;
echo     bool isRedstoneReceiver() const;
echo     glm::vec2 getUV(int face) const;
echo     virtual void setPowered(class World^& world, int x, int y, int z, bool powered);
echo private:
echo     BlockID m_id;
echo     BlockProperties m_props;
echo };
) > src\block\Block.h

rem ========== Block.cpp ==========
(
echo #include "Block.h"
echo.
echo Block::Block(BlockID id, const BlockProperties^& props) : m_id(id), m_props(props) {}
echo BlockID Block::getId() const { return m_id; }
echo const std::string^& Block::getName() const { return m_props.name; }
echo const BlockProperties^& Block::getProps() const { return m_props; }
echo bool Block::isSolid() const { return m_props.solid; }
echo bool Block::isTransparent() const { return m_props.transparent; }
echo bool Block::isFluid() const { return m_props.fluid; }
echo bool Block::isOpaque() const { return m_props.opaque; }
echo float Block::getHardness() const { return m_props.hardness; }
echo float Block::getBlastResistance() const { return m_props.blastResistance; }
echo bool Block::hasGravity() const { return m_props.gravity; }
echo int Block::getLightEmission() const { return m_props.lightEmission; }
echo bool Block::isRedstoneSource() const { return m_props.isRedstoneSource; }
echo bool Block::isRedstoneReceiver() const { return m_props.isRedstoneReceiver; }
echo.
echo glm::vec2 Block::getUV(int face) const {
echo     switch (face) {
echo         case 0: return m_props.texBottom;
echo         case 1: return m_props.texTop;
echo         default: return m_props.texSide;
echo     }
echo }
echo.
echo void Block::setPowered(World^& world, int x, int y, int z, bool powered) {}
) > src\block\Block.cpp

rem ========== BlockRegistry.h ==========
(
echo #pragma once
echo #include "Block.h"
echo #include ^<memory^>
echo #include ^<vector^>
echo #include ^<unordered_map^>
echo.
echo class BlockRegistry {
echo public:
echo     static BlockRegistry^& get();
echo     BlockID registerBlock(const BlockProperties^& props);
echo     const Block* getBlock(BlockID id) const;
echo     const Block* getBlockByName(const std::string^& name) const;
echo     const std::vector^<const Block*^>^& getAllBlocks() const;
echo private:
echo     BlockRegistry() = default;
echo     std::vector^<std::unique_ptr^<Block^>^> m_blocks;
echo     std::vector^<const Block*^> m_idToPtr;
echo     std::unordered_map^<std::string, BlockID^> m_nameToId;
echo };
echo.
echo inline const Block* getBlock(BlockID id) {
echo     return BlockRegistry::get().getBlock(id);
echo }
echo inline BlockID getBlockId(const std::string^& name) {
echo     auto* b = BlockRegistry::get().getBlockByName(name);
echo     return b ? b-^>getId() : AIR_ID;
echo }
) > src\block\BlockRegistry.h

rem ========== BlockRegistry.cpp ==========
(
echo #include "BlockRegistry.h"
echo.
echo BlockRegistry^& BlockRegistry::get() {
echo     static BlockRegistry instance;
echo     return instance;
echo }
echo.
echo BlockID BlockRegistry::registerBlock(const BlockProperties^& props) {
echo     BlockID id = static_cast^<BlockID^>(m_blocks.size() + 1);
echo     auto block = std::make_unique^<Block^>(id, props);
echo     m_nameToId[props.name] = id;
echo     m_blocks.push_back(std::move(block));
echo     m_idToPtr.push_back(m_blocks.back().get());
echo     return id;
echo }
echo.
echo const Block* BlockRegistry::getBlock(BlockID id) const {
echo     if (id == 0 ^|^| id ^> m_idToPtr.size()) return nullptr;
echo     return m_idToPtr[id - 1];
echo }
echo.
echo const Block* BlockRegistry::getBlockByName(const std::string^& name) const {
echo     auto it = m_nameToId.find(name);
echo     if (it == m_nameToId.end()) return nullptr;
echo     return getBlock(it-^>second);
echo }
echo.
echo const std::vector^<const Block*^>^& BlockRegistry::getAllBlocks() const {
echo     return m_idToPtr;
echo }
) > src\block\BlockRegistry.cpp

rem ========== AllBlocks.h ==========
(
echo #pragma once
echo.
echo void registerAllBlocks();
echo void registerWoodBlocks();
echo void registerStoneBlocks();
echo void registerMetalBlocks();
echo void registerTerracottaBlocks();
echo void registerWoolBlocks();
echo void registerGlassBlocks();
echo void registerDecorativeBlocks();
echo void registerRedstoneBlocks();
echo void registerPlantBlocks();
echo void registerFunctionalBlocks();
echo void registerMiscBlocks();
echo void registerCoralBlocks();
echo void registerRailBlocks();
echo void registerAdditionalFunctionalBlocks();
echo void registerBannerBlocks();
echo.
echo inline void registerAllBlocks() {
echo     registerWoodBlocks();
echo     registerStoneBlocks();
echo     registerMetalBlocks();
echo     registerTerracottaBlocks();
echo     registerWoolBlocks();
echo     registerGlassBlocks();
echo     registerDecorativeBlocks();
echo     registerRedstoneBlocks();
echo     registerPlantBlocks();
echo     registerFunctionalBlocks();
echo     registerMiscBlocks();
echo     registerCoralBlocks();
echo     registerRailBlocks();
echo     registerAdditionalFunctionalBlocks();
echo     registerBannerBlocks();
echo }
) > src\block\AllBlocks.h

rem ========== WoodBlocks.cpp ==========
(
echo #include "BlockRegistry.h"
echo.
echo void registerWoodBlocks() {
echo     auto^& reg = BlockRegistry::get();
echo     BlockProperties p;
echo     p.solid = true; p.transparent = false; p.hardness = 2.0f; p.blastResistance = 3.0f;
echo.
echo     const char* woods[] = {"Oak","Spruce","Birch","Jungle","Acacia","Dark Oak","Mangrove","Cherry","Pale Oak"};
echo     for (const char* w : woods) {
echo         std::string name = std::string(w) + " Log";
echo         p.name = name; p.texTop = {5,0}; p.texSide = {6,0}; p.texBottom = {5,0}; reg.registerBlock(p);
echo         name = std::string(w) + " Wood";
echo         p.name = name; p.texTop = {5,0}; p.texSide = {5,0}; p.texBottom = {5,0}; reg.registerBlock(p);
echo         name = std::string(w) + " Planks";
echo         p.name = name; p.texTop = {2,1}; p.texSide = {2,1}; p.texBottom = {2,1}; reg.registerBlock(p);
echo         name = std::string(w) + " Door";
echo         p.name = name; reg.registerBlock(p);
echo         name = std::string(w) + " Fence";
echo         p.name = name; reg.registerBlock(p);
echo         name = std::string(w) + " Fence Gate";
echo         p.name = name; reg.registerBlock(p);
echo         name = std::string(w) + " Stairs";
echo         p.name = name; reg.registerBlock(p);
echo         name = std::string(w) + " Slab";
echo         p.name = name; reg.registerBlock(p);
echo         name = std::string(w) + " Button";
echo         p.name = name; reg.registerBlock(p);
echo         name = std::string(w) + " Pressure Plate";
echo         p.name = name; reg.registerBlock(p);
echo         name = std::string(w) + " Sign";
echo         p.name = name; reg.registerBlock(p);
echo     }
echo }
) > src\block\WoodBlocks.cpp

rem ========== StoneBlocks.cpp ==========
(
echo #include "BlockRegistry.h"
echo.
echo void registerStoneBlocks() {
echo     auto^& reg = BlockRegistry::get();
echo     BlockProperties p;
echo     p.solid = true; p.transparent = false; p.hardness = 1.5f; p.blastResistance = 6.0f;
echo.
echo     p.name = "Stone"; p.texTop = {3,0}; p.texSide = {3,0}; p.texBottom = {3,0}; reg.registerBlock(p);
echo     p.name = "Cobblestone"; p.texTop = {3,1}; reg.registerBlock(p);
echo     p.name = "Smooth Stone"; p.texTop = {3,2}; reg.registerBlock(p);
echo     p.name = "Stone Bricks"; p.texTop = {3,3}; reg.registerBlock(p);
echo     p.name = "Cracked Stone Bricks"; p.texTop = {3,4}; reg.registerBlock(p);
echo     p.name = "Mossy Stone Bricks"; p.texTop = {3,5}; reg.registerBlock(p);
echo     p.name = "Chiseled Stone Bricks"; p.texTop = {3,6}; reg.registerBlock(p);
echo     p.name = "Granite"; p.texTop = {4,0}; reg.registerBlock(p);
echo     p.name = "Polished Granite"; p.texTop = {4,1}; reg.registerBlock(p);
echo     p.name = "Diorite"; p.texTop = {4,2}; reg.registerBlock(p);
echo     p.name = "Polished Diorite"; p.texTop = {4,3}; reg.registerBlock(p);
echo     p.name = "Andesite"; p.texTop = {4,4}; reg.registerBlock(p);
echo     p.name = "Polished Andesite"; p.texTop = {4,5}; reg.registerBlock(p);
echo     p.name = "Deepslate"; p.texTop = {7,0}; p.hardness = 3.0f; reg.registerBlock(p);
echo     p.name = "Cobbled Deepslate"; p.texTop = {7,1}; reg.registerBlock(p);
echo     p.name = "Polished Deepslate"; p.texTop = {7,2}; reg.registerBlock(p);
echo     p.name = "Deepslate Bricks"; p.texTop = {7,3}; reg.registerBlock(p);
echo     p.name = "Cracked Deepslate Bricks"; p.texTop = {7,4}; reg.registerBlock(p);
echo     p.name = "Deepslate Tiles"; p.texTop = {7,5}; reg.registerBlock(p);
echo     p.name = "Chiseled Deepslate"; p.texTop = {7,6}; reg.registerBlock(p);
echo     p.name = "Tuff"; p.texTop = {8,0}; reg.registerBlock(p);
echo     p.name = "Polished Tuff"; p.texTop = {8,1}; reg.registerBlock(p);
echo     p.name = "Tuff Bricks"; p.texTop = {8,2}; reg.registerBlock(p);
echo     p.name = "Blackstone"; p.texTop = {9,0}; reg.registerBlock(p);
echo     p.name = "Polished Blackstone"; p.texTop = {9,1}; reg.registerBlock(p);
echo     p.name = "Blackstone Bricks"; p.texTop = {9,2}; reg.registerBlock(p);
echo     p.name = "Basalt"; p.texTop = {10,0}; p.texSide = {10,1}; reg.registerBlock(p);
echo     p.name = "Smooth Basalt"; p.texTop = {10,2}; reg.registerBlock(p);
echo     p.name = "Polished Basalt"; p.texTop = {10,3}; reg.registerBlock(p);
echo     p.name = "Netherrack"; p.texTop = {11,0}; p.hardness = 0.4f; reg.registerBlock(p);
echo     p.name = "Nether Bricks"; p.texTop = {11,1}; reg.registerBlock(p);
echo     p.name = "End Stone"; p.texTop = {12,0}; reg.registerBlock(p);
echo     p.name = "End Stone Bricks"; p.texTop = {12,1}; reg.registerBlock(p);
echo     p.name = "Bedrock"; p.texTop = {13,0}; p.hardness = -1.0f; p.blastResistance = 3600000.0f; reg.registerBlock(p);
echo }
) > src\block\StoneBlocks.cpp

rem ========== MetalBlocks.cpp ==========
(
echo #include "BlockRegistry.h"
echo.
echo void registerMetalBlocks() {
echo     auto^& reg = BlockRegistry::get();
echo     BlockProperties p;
echo     p.solid = true; p.transparent = false; p.opaque = true; p.hardness = 3.0f;
echo.
echo     p.name = "Coal Ore"; p.texTop = {0,3}; reg.registerBlock(p);
echo     p.name = "Deepslate Coal Ore"; p.texTop = {0,4}; reg.registerBlock(p);
echo     p.name = "Iron Ore"; p.texTop = {1,3}; reg.registerBlock(p);
echo     p.name = "Deepslate Iron Ore"; p.texTop = {1,4}; reg.registerBlock(p);
echo     p.name = "Copper Ore"; p.texTop = {2,3}; reg.registerBlock(p);
echo     p.name = "Deepslate Copper Ore"; p.texTop = {2,4}; reg.registerBlock(p);
echo     p.name = "Gold Ore"; p.texTop = {3,3}; reg.registerBlock(p);
echo     p.name = "Deepslate Gold Ore"; p.texTop = {3,4}; reg.registerBlock(p);
echo     p.name = "Redstone Ore"; p.texTop = {4,3}; reg.registerBlock(p);
echo     p.name = "Deepslate Redstone Ore"; p.texTop = {4,4}; reg.registerBlock(p);
echo     p.name = "Emerald Ore"; p.texTop = {5,3}; reg.registerBlock(p);
echo     p.name = "Deepslate Emerald Ore"; p.texTop = {5,4}; reg.registerBlock(p);
echo     p.name = "Lapis Lazuli Ore"; p.texTop = {6,3}; reg.registerBlock(p);
echo     p.name = "Deepslate Lapis Lazuli Ore"; p.texTop = {6,4}; reg.registerBlock(p);
echo     p.name = "Diamond Ore"; p.texTop = {7,3}; reg.registerBlock(p);
echo     p.name = "Deepslate Diamond Ore"; p.texTop = {7,4}; reg.registerBlock(p);
echo     p.name = "Nether Quartz Ore"; p.texTop = {8,3}; reg.registerBlock(p);
echo     p.name = "Nether Gold Ore"; p.texTop = {8,4}; reg.registerBlock(p);
echo     p.name = "Ancient Debris"; p.texTop = {9,3}; p.hardness = 30.0f; p.blastResistance = 1200.0f; reg.registerBlock(p);
echo.
echo     p.hardness = 5.0f; p.blastResistance = 6.0f;
echo     p.name = "Iron Block"; p.texTop = {1,5}; reg.registerBlock(p);
echo     p.name = "Gold Block"; p.texTop = {2,5}; reg.registerBlock(p);
echo     p.name = "Diamond Block"; p.texTop = {3,5}; reg.registerBlock(p);
echo     p.name = "Emerald Block"; p.texTop = {4,5}; reg.registerBlock(p);
echo     p.name = "Lapis Lazuli Block"; p.texTop = {5,5}; reg.registerBlock(p);
echo     p.name = "Coal Block"; p.texTop = {0,5}; reg.registerBlock(p);
echo     p.name = "Redstone Block"; p.texTop = {6,5}; reg.registerBlock(p);
echo     p.name = "Netherite Block"; p.texTop = {7,5}; p.hardness = 50.0f; p.blastResistance = 1200.0f; reg.registerBlock(p);
echo     p.name = "Quartz Block"; p.texTop = {8,5}; p.hardness = 0.8f; reg.registerBlock(p);
echo     p.name = "Smooth Quartz Block"; p.texTop = {8,6}; reg.registerBlock(p);
echo     p.name = "Quartz Pillar"; p.texTop = {8,7}; p.texSide = {8,5}; reg.registerBlock(p);
echo     p.name = "Chiseled Quartz Block"; p.texTop = {8,8}; reg.registerBlock(p);
echo.
echo     p.hardness = 3.0f;
echo     p.name = "Copper Block"; p.texTop = {2,6}; reg.registerBlock(p);
echo     p.name = "Cut Copper"; p.texTop = {2,7}; reg.registerBlock(p);
echo     p.name = "Exposed Copper"; p.texTop = {2,8}; reg.registerBlock(p);
echo     p.name = "Exposed Cut Copper"; p.texTop = {2,9}; reg.registerBlock(p);
echo     p.name = "Weathered Copper"; p.texTop = {2,10}; reg.registerBlock(p);
echo     p.name = "Weathered Cut Copper"; p.texTop = {2,11}; reg.registerBlock(p);
echo     p.name = "Oxidized Copper"; p.texTop = {2,12}; reg.registerBlock(p);
echo     p.name = "Oxidized Cut Copper"; p.texTop = {2,13}; reg.registerBlock(p);
echo }
) > src\block\MetalBlocks.cpp

rem ========== TerracottaBlocks.cpp ==========
(
echo #include "BlockRegistry.h"
echo.
echo void registerTerracottaBlocks() {
echo     auto^& reg = BlockRegistry::get();
echo     BlockProperties p;
echo     p.solid = true; p.transparent = false; p.hardness = 1.25f; p.blastResistance = 4.2f;
echo.
echo     p.name = "Clay"; p.texTop = {0,6}; reg.registerBlock(p);
echo     p.name = "Terracotta"; p.texTop = {1,6}; reg.registerBlock(p);
echo.
echo     const char* colors[] = {"White","Light Gray","Gray","Black","Brown","Red","Orange","Yellow","Lime","Green","Cyan","Light Blue","Blue","Purple","Magenta","Pink"};
echo     for (int i = 0; i ^< 16; ++i) {
echo         p.name = std::string(colors[i]) + " Terracotta";
echo         p.texTop = {2+i,6}; p.texSide = {2+i,6}; p.texBottom = {2+i,6};
echo         reg.registerBlock(p);
echo         p.name = std::string(colors[i]) + " Glazed Terracotta";
echo         p.texTop = {2+i,7}; reg.registerBlock(p);
echo         p.name = std::string(colors[i]) + " Concrete Powder";
echo         p.texTop = {2+i,8}; p.gravity = true; reg.registerBlock(p);
echo         p.name = std::string(colors[i]) + " Concrete";
echo         p.texTop = {2+i,9}; p.gravity = false; reg.registerBlock(p);
echo     }
echo }
) > src\block\TerracottaBlocks.cpp

rem ========== WoolBlocks.cpp ==========
(
echo #include "BlockRegistry.h"
echo.
echo void registerWoolBlocks() {
echo     auto^& reg = BlockRegistry::get();
echo     BlockProperties p;
echo     p.solid = true; p.transparent = false; p.hardness = 0.8f; p.blastResistance = 0.8f;
echo.
echo     const char* colors[] = {"White","Light Gray","Gray","Black","Brown","Red","Orange","Yellow","Lime","Green","Cyan","Light Blue","Blue","Purple","Magenta","Pink"};
echo     for (int i = 0; i ^< 16; ++i) {
echo         p.name = std::string(colors[i]) + " Wool";
echo         p.texTop = {0,10}; reg.registerBlock(p);
echo         p.name = std::string(colors[i]) + " Carpet";
echo         reg.registerBlock(p);
echo     }
echo }
) > src\block\WoolBlocks.cpp

rem ========== GlassBlocks.cpp ==========
(
echo #include "BlockRegistry.h"
echo.
echo void registerGlassBlocks() {
echo     auto^& reg = BlockRegistry::get();
echo     BlockProperties p;
echo     p.solid = false; p.transparent = true; p.opaque = false; p.hardness = 0.3f; p.blastResistance = 0.3f;
echo.
echo     p.name = "Glass"; p.texTop = {0,11}; reg.registerBlock(p);
echo     p.name = "Glass Pane"; p.texTop = {0,12}; reg.registerBlock(p);
echo     const char* colors[] = {"White","Light Gray","Gray","Black","Brown","Red","Orange","Yellow","Lime","Green","Cyan","Light Blue","Blue","Purple","Magenta","Pink"};
echo     for (int i = 0; i ^< 16; ++i) {
echo         p.name = std::string(colors[i]) + " Stained Glass";
echo         p.texTop = {1+i,11}; reg.registerBlock(p);
echo         p.name = std::string(colors[i]) + " Stained Glass Pane";
echo         p.texTop = {1+i,12}; reg.registerBlock(p);
echo     }
echo }
) > src\block\GlassBlocks.cpp

rem ========== DecorativeBlocks.cpp ==========
(
echo #include "BlockRegistry.h"
echo.
echo void registerDecorativeBlocks() {
echo     auto^& reg = BlockRegistry::get();
echo     BlockProperties p;
echo     p.solid = true; p.transparent = false; p.hardness = 1.5f;
echo.
echo     p.name = "Bookshelf"; p.texTop = {0,13}; p.texSide = {1,13}; reg.registerBlock(p);
echo     p.name = "Ladder"; p.solid = false; p.transparent = true; p.texTop = {2,13}; reg.registerBlock(p);
echo     p.name = "Torch"; p.solid = false; p.transparent = true; p.lightEmission = 14; p.texTop = {3,13}; reg.registerBlock(p);
echo     p.name = "Lantern"; p.lightEmission = 15; p.texTop = {4,13}; reg.registerBlock(p);
echo     p.name = "Moss Block"; p.texTop = {5,13}; reg.registerBlock(p);
echo     p.name = "Moss Carpet"; reg.registerBlock(p);
echo     p.name = "Spore Blossom"; p.texTop = {6,13}; reg.registerBlock(p);
echo     p.name = "Leaf Litter"; p.texTop = {7,13}; reg.registerBlock(p);
echo }
) > src\block\DecorativeBlocks.cpp

rem ========== RedstoneBlocks.cpp ==========
(
echo #include "BlockRegistry.h"
echo.
echo void registerRedstoneBlocks() {
echo     auto^& reg = BlockRegistry::get();
echo     BlockProperties p;
echo     p.solid = false; p.transparent = true; p.hardness = 0.5f;
echo     p.name = "Redstone Wire"; p.texTop = {0,14}; reg.registerBlock(p);
echo.
echo     p.solid = true; p.transparent = false;
echo     p.name = "Redstone Torch"; p.lightEmission = 7; p.isRedstoneSource = true; p.texTop = {1,14}; reg.registerBlock(p);
echo     p.name = "Lever"; p.isRedstoneSource = true; p.texTop = {2,14}; reg.registerBlock(p);
echo     p.name = "Stone Button"; p.isRedstoneSource = true; p.texTop = {3,14}; reg.registerBlock(p);
echo     p.name = "Oak Button"; p.texTop = {3,14}; reg.registerBlock(p);
echo     p.name = "Stone Pressure Plate"; p.isRedstoneSource = true; p.texTop = {4,14}; reg.registerBlock(p);
echo     p.name = "Oak Pressure Plate"; p.texTop = {4,14}; reg.registerBlock(p);
echo     p.name = "Redstone Repeater"; p.texTop = {5,14}; reg.registerBlock(p);
echo     p.name = "Redstone Comparator"; p.texTop = {6,14}; reg.registerBlock(p);
echo     p.name = "Piston"; p.texTop = {7,14}; p.texSide = {8,14}; reg.registerBlock(p);
echo     p.name = "Sticky Piston"; p.texTop = {9,14}; p.texSide = {8,14}; reg.registerBlock(p);
echo     p.name = "Dispenser"; p.texTop = {10,14}; reg.registerBlock(p);
echo     p.name = "Dropper"; p.texTop = {11,14}; reg.registerBlock(p);
echo     p.name = "Observer"; p.texTop = {12,14}; p.texSide = {13,14}; reg.registerBlock(p);
echo     p.name = "Hopper"; p.texTop = {14,14}; reg.registerBlock(p);
echo }
) > src\block\RedstoneBlocks.cpp

rem ========== PlantBlocks.cpp ==========
(
echo #include "BlockRegistry.h"
echo.
echo void registerPlantBlocks() {
echo     auto^& reg = BlockRegistry::get();
echo     BlockProperties p;
echo     p.solid = false; p.transparent = true; p.opaque = false; p.hardness = 0.0f;
echo.
echo     const char* flowers[] = {"Dandelion","Poppy","Blue Orchid","Allium","Azure Bluet","Oxeye Daisy","Cornflower","Lily of the Valley","Wither Rose","Sunflower","Lilac","Rose Bush","Peony","Pink Petals","Torchflower","Open Eyeblossom","Closed Eyeblossom"};
echo     for (const char* f : flowers) {
echo         p.name = f; p.texTop = {0,15}; reg.registerBlock(p);
echo     }
echo     p.name = "Grass"; reg.registerBlock(p);
echo     p.name = "Tall Grass"; reg.registerBlock(p);
echo     p.name = "Fern"; reg.registerBlock(p);
echo     p.name = "Large Fern"; reg.registerBlock(p);
echo     p.name = "Dead Bush"; reg.registerBlock(p);
echo     p.name = "Vine"; reg.registerBlock(p);
echo     p.name = "Lily Pad"; reg.registerBlock(p);
echo     p.name = "Seagrass"; reg.registerBlock(p);
echo     p.name = "Tall Seagrass"; reg.registerBlock(p);
echo     p.name = "Kelp"; reg.registerBlock(p);
echo     p.name = "Cactus"; p.solid = true; p.transparent = false; reg.registerBlock(p);
echo     p.solid = false; p.transparent = true;
echo     p.name = "Sugar Cane"; reg.registerBlock(p);
echo     p.name = "Bamboo"; p.solid = true; reg.registerBlock(p);
echo     p.solid = false;
echo     p.name = "Sweet Berry Bush"; reg.registerBlock(p);
echo     p.name = "Glow Berry Vine"; reg.registerBlock(p);
echo     p.name = "Wheat"; reg.registerBlock(p);
echo     p.name = "Carrots"; reg.registerBlock(p);
echo     p.name = "Potatoes"; reg.registerBlock(p);
echo     p.name = "Beetroots"; reg.registerBlock(p);
echo     p.name = "Melon Stem"; reg.registerBlock(p);
echo     p.name = "Pumpkin Stem"; reg.registerBlock(p);
echo     p.name = "Nether Wart"; reg.registerBlock(p);
echo }
) > src\block\PlantBlocks.cpp

rem ========== FunctionalBlocks.cpp ==========
(
echo #include "BlockRegistry.h"
echo.
echo void registerFunctionalBlocks() {
echo     auto^& reg = BlockRegistry::get();
echo     BlockProperties p;
echo     p.solid = true; p.transparent = false; p.hardness = 3.5f;
echo.
echo     p.name = "Furnace"; p.texTop = {0,16}; p.texSide = {1,16}; reg.registerBlock(p);
echo     p.name = "Crafting Table"; p.texTop = {2,16}; p.texSide = {3,16}; reg.registerBlock(p);
echo     p.name = "Brewing Stand"; p.texTop = {4,16}; p.texSide = {5,16}; reg.registerBlock(p);
echo     p.name = "Enchanting Table"; p.texTop = {6,16}; p.texSide = {7,16}; reg.registerBlock(p);
echo     p.name = "Chest"; p.texTop = {8,16}; p.texSide = {9,16}; reg.registerBlock(p);
echo     p.name = "Anvil"; p.texTop = {10,16}; reg.registerBlock(p);
echo }
) > src\block\FunctionalBlocks.cpp

rem ========== MiscBlocks.cpp ==========
(
echo #include "BlockRegistry.h"
echo.
echo void registerMiscBlocks() {
echo     auto^& reg = BlockRegistry::get();
echo     BlockProperties p;
echo     p.solid = true; p.transparent = false; p.hardness = 0.5f;
echo.
echo     p.name = "Sand"; p.texTop = {0,17}; p.gravity = true; reg.registerBlock(p);
echo     p.name = "Red Sand"; p.texTop = {1,17}; p.gravity = true; reg.registerBlock(p);
echo     p.name = "Gravel"; p.texTop = {2,17}; p.gravity = true; reg.registerBlock(p);
echo     p.name = "Sandstone"; p.texTop = {3,17}; p.gravity = false; reg.registerBlock(p);
echo     p.name = "Red Sandstone"; p.texTop = {4,17}; reg.registerBlock(p);
echo     p.name = "Obsidian"; p.texTop = {0,18}; p.hardness = 50.0f; p.blastResistance = 1200.0f; reg.registerBlock(p);
echo     p.name = "Glowstone"; p.texTop = {2,18}; p.lightEmission = 15; p.transparent = true; reg.registerBlock(p);
echo     p.name = "Sea Lantern"; p.texTop = {3,18}; p.lightEmission = 15; p.transparent = true; reg.registerBlock(p);
echo     p.name = "Prismarine"; p.texTop = {4,18}; reg.registerBlock(p);
echo     p.name = "Prismarine Bricks"; p.texTop = {5,18}; reg.registerBlock(p);
echo     p.name = "Purpur Block"; p.texTop = {7,18}; reg.registerBlock(p);
echo     p.name = "End Stone"; p.texTop = {9,18}; reg.registerBlock(p);
echo     p.name = "Ice"; p.texTop = {0,19}; p.transparent = true; p.hardness = 0.5f; reg.registerBlock(p);
echo     p.name = "Packed Ice"; p.texTop = {1,19}; reg.registerBlock(p);
echo     p.name = "Blue Ice"; p.texTop = {2,19}; reg.registerBlock(p);
echo     p.name = "Snow Block"; p.texTop = {3,19}; p.hardness = 0.2f; reg.registerBlock(p);
echo     p.name = "Melon"; p.texTop = {5,19}; p.texSide = {6,19}; reg.registerBlock(p);
echo     p.name = "Pumpkin"; p.texTop = {7,19}; p.texSide = {8,19}; reg.registerBlock(p);
echo     p.name = "Carved Pumpkin"; p.texTop = {9,19}; p.texSide = {10,19}; reg.registerBlock(p);
echo     p.name = "Jack o'Lantern"; p.texTop = {11,19}; p.texSide = {12,19}; p.lightEmission = 15; reg.registerBlock(p);
echo }
) > src\block\MiscBlocks.cpp

rem ========== CoralBlocks.cpp ==========
(
echo #include "BlockRegistry.h"
echo.
echo void registerCoralBlocks() {
echo     auto^& reg = BlockRegistry::get();
echo     BlockProperties p;
echo     p.solid = true; p.transparent = false; p.hardness = 1.5f;
echo.
echo     const char* corals[] = {"Tube","Brain","Bubble","Fire","Horn"};
echo     for (int i = 0; i ^< 5; ++i) {
echo         p.name = std::string(corals[i]) + " Coral Block";
echo         p.texTop = {i,23}; reg.registerBlock(p);
echo         p.name = "Dead " + std::string(corals[i]) + " Coral Block";
echo         p.texTop = {i,24}; reg.registerBlock(p);
echo         p.name = std::string(corals[i]) + " Coral";
echo         p.solid = false; p.transparent = true; p.texTop = {i,25}; reg.registerBlock(p);
echo         p.name = "Dead " + std::string(corals[i]) + " Coral";
echo         p.texTop = {i,26}; reg.registerBlock(p);
echo         p.name = std::string(corals[i]) + " Coral Fan";
echo         reg.registerBlock(p);
echo     }
echo }
) > src\block\CoralBlocks.cpp

rem ========== RailBlocks.cpp ==========
(
echo #include "BlockRegistry.h"
echo.
echo void registerRailBlocks() {
echo     auto^& reg = BlockRegistry::get();
echo     BlockProperties p;
echo     p.solid = false; p.transparent = true; p.hardness = 0.7f;
echo.
echo     p.name = "Rail"; p.texTop = {0,27}; reg.registerBlock(p);
echo     p.name = "Powered Rail"; p.texTop = {1,27}; reg.registerBlock(p);
echo     p.name = "Detector Rail"; p.texTop = {2,27}; reg.registerBlock(p);
echo     p.name = "Activator Rail"; p.texTop = {3,27}; reg.registerBlock(p);
echo }
) > src\block\RailBlocks.cpp

rem ========== AdditionalFunctionalBlocks.cpp ==========
(
echo #include "BlockRegistry.h"
echo.
echo void registerAdditionalFunctionalBlocks() {
echo     auto^& reg = BlockRegistry::get();
echo     BlockProperties p;
echo     p.solid = true; p.transparent = false; p.hardness = 2.5f;
echo.
echo     p.name = "Beacon"; p.lightEmission = 15; p.texTop = {0,28}; p.texSide = {1,28}; reg.registerBlock(p);
echo     p.name = "Conduit"; p.lightEmission = 15; p.texTop = {2,28}; reg.registerBlock(p);
echo     p.name = "Daylight Detector"; p.texTop = {3,28}; p.texSide = {4,28}; reg.registerBlock(p);
echo     p.name = "Note Block"; p.texTop = {5,28}; reg.registerBlock(p);
echo     p.name = "Jukebox"; p.texTop = {6,28}; p.texSide = {7,28}; reg.registerBlock(p);
echo     p.name = "Composter"; p.texTop = {8,28}; p.texSide = {9,28}; reg.registerBlock(p);
echo     p.name = "Barrel"; p.texTop = {10,28}; p.texSide = {11,28}; reg.registerBlock(p);
echo     p.name = "Lectern"; p.texTop = {12,28}; p.texSide = {13,28}; reg.registerBlock(p);
echo     p.name = "Grindstone"; p.texTop = {14,28}; p.texSide = {15,28}; reg.registerBlock(p);
echo     p.name = "Stonecutter"; p.texTop = {0,29}; p.texSide = {1,29}; reg.registerBlock(p);
echo     p.name = "Loom"; p.texTop = {2,29}; p.texSide = {3,29}; reg.registerBlock(p);
echo     p.name = "Cartography Table"; p.texTop = {4,29}; p.texSide = {5,29}; reg.registerBlock(p);
echo     p.name = "Smithing Table"; p.texTop = {8,29}; p.texSide = {9,29}; reg.registerBlock(p);
echo     p.name = "Cauldron"; p.solid = false; p.transparent = true; p.texTop = {10,29}; p.texSide = {11,29}; reg.registerBlock(p);
echo }
) > src\block\AdditionalFunctionalBlocks.cpp

rem ========== BannerBlocks.cpp ==========
(
echo #include "BlockRegistry.h"
echo.
echo void registerBannerBlocks() {
echo     auto^& reg = BlockRegistry::get();
echo     BlockProperties p;
echo     p.solid = false; p.transparent = true; p.hardness = 1.0f;
echo.
echo     const char* colors[] = {"White","Light Gray","Gray","Black","Brown","Red","Orange","Yellow","Lime","Green","Cyan","Light Blue","Blue","Purple","Magenta","Pink"};
echo     for (int i = 0; i ^< 16; ++i) {
echo         p.name = std::string(colors[i]) + " Banner";
echo         p.texTop = {0,30}; reg.registerBlock(p);
echo         p.name = std::string(colors[i]) + " Bed";
echo         p.texTop = {1,30}; reg.registerBlock(p);
echo     }
echo }
) > src\block\BannerBlocks.cpp

echo Archivos de bloque generados correctamente.
pause