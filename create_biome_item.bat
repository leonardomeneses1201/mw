@echo off
setlocal enabledelayedexpansion

echo Creando archivos de biome e item para CraftCPP...

if not exist src\biome mkdir src\biome
if not exist src\item mkdir src\item

rem ========== BIOME Archivos ==========

rem ----- Biome.h -----
(
echo #pragma once
echo #include ^<string^>
echo #include ^<cstdint^>
echo.
echo struct BiomeProperties {
echo     std::string name;
echo     float temperature = 0.5f;
echo     float downfall = 0.5f;
echo     bool hasPrecipitation = true;
echo     uint32_t grassColor = 0x8EB971;
echo     uint32_t foliageColor = 0x48B518;
echo     uint32_t waterColor = 0x3F76E4;
echo     uint32_t waterFogColor = 0x050533;
echo     float fogDensity = 0.1f;
echo     uint32_t skyColor = 0x84A9E0;
echo     bool isNether = false;
echo     bool isEnd = false;
echo };
echo.
echo using BiomeID = uint16_t;
echo constexpr BiomeID INVALID_BIOME_ID = 0;
echo.
echo class Biome {
echo public:
echo     Biome(BiomeID id, const BiomeProperties^& props);
echo     BiomeID getId() const;
echo     const std::string^& getName() const;
echo     const BiomeProperties^& getProps() const;
echo     float getTemperature() const;
echo     float getDownfall() const;
echo     bool hasPrecipitation() const;
echo     bool isSnowy() const;
echo     bool isNether() const;
echo     bool isEnd() const;
echo     uint32_t getGrassColor() const;
echo     uint32_t getFoliageColor() const;
echo     uint32_t getWaterColor() const;
echo     uint32_t getWaterFogColor() const;
echo     uint32_t getSkyColor() const;
echo private:
echo     BiomeID m_id;
echo     BiomeProperties m_props;
echo };
) > src\biome\Biome.h

rem ----- Biome.cpp -----
(
echo #include "Biome.h"
echo.
echo Biome::Biome(BiomeID id, const BiomeProperties^& props) : m_id(id), m_props(props) {}
echo BiomeID Biome::getId() const { return m_id; }
echo const std::string^& Biome::getName() const { return m_props.name; }
echo const BiomeProperties^& Biome::getProps() const { return m_props; }
echo float Biome::getTemperature() const { return m_props.temperature; }
echo float Biome::getDownfall() const { return m_props.downfall; }
echo bool Biome::hasPrecipitation() const { return m_props.hasPrecipitation; }
echo bool Biome::isSnowy() const { return m_props.temperature ^< 0.15f ^&^& m_props.hasPrecipitation; }
echo bool Biome::isNether() const { return m_props.isNether; }
echo bool Biome::isEnd() const { return m_props.isEnd; }
echo uint32_t Biome::getGrassColor() const { return m_props.grassColor; }
echo uint32_t Biome::getFoliageColor() const { return m_props.foliageColor; }
echo uint32_t Biome::getWaterColor() const { return m_props.waterColor; }
echo uint32_t Biome::getWaterFogColor() const { return m_props.waterFogColor; }
echo uint32_t Biome::getSkyColor() const { return m_props.skyColor; }
) > src\biome\Biome.cpp

rem ----- BiomeRegistry.h -----
(
echo #pragma once
echo #include "Biome.h"
echo #include ^<memory^>
echo #include ^<vector^>
echo #include ^<unordered_map^>
echo.
echo class BiomeRegistry {
echo public:
echo     static BiomeRegistry^& get();
echo     BiomeID registerBiome(const BiomeProperties^& props);
echo     const Biome* getBiome(BiomeID id) const;
echo     const Biome* getBiomeByName(const std::string^& name) const;
echo     const std::vector^<const Biome*^>^& getAllBiomes() const;
echo private:
echo     BiomeRegistry() = default;
echo     std::vector^<std::unique_ptr^<Biome^>^> m_biomes;
echo     std::vector^<const Biome*^> m_idToPtr;
echo     std::unordered_map^<std::string, BiomeID^> m_nameToId;
echo };
echo.
echo inline const Biome* getBiome(BiomeID id) {
echo     return BiomeRegistry::get().getBiome(id);
echo }
echo inline BiomeID getBiomeId(const std::string^& name) {
echo     const Biome* b = BiomeRegistry::get().getBiomeByName(name);
echo     return b ? b-^>getId() : INVALID_BIOME_ID;
echo }
) > src\biome\BiomeRegistry.h

rem ----- BiomeRegistry.cpp -----
(
echo #include "BiomeRegistry.h"
echo.
echo BiomeRegistry^& BiomeRegistry::get() {
echo     static BiomeRegistry instance;
echo     return instance;
echo }
echo.
echo BiomeID BiomeRegistry::registerBiome(const BiomeProperties^& props) {
echo     BiomeID id = static_cast^<BiomeID^>(m_biomes.size() + 1);
echo     auto biome = std::make_unique^<Biome^>(id, props);
echo     m_nameToId[props.name] = id;
echo     m_biomes.push_back(std::move(biome));
echo     m_idToPtr.push_back(m_biomes.back().get());
echo     return id;
echo }
echo.
echo const Biome* BiomeRegistry::getBiome(BiomeID id) const {
echo     if (id == 0 ^|^| id ^> m_idToPtr.size()) return nullptr;
echo     return m_idToPtr[id - 1];
echo }
echo.
echo const Biome* BiomeRegistry::getBiomeByName(const std::string^& name) const {
echo     auto it = m_nameToId.find(name);
echo     if (it == m_nameToId.end()) return nullptr;
echo     return getBiome(it-^>second);
echo }
echo.
echo const std::vector^<const Biome*^>^& BiomeRegistry::getAllBiomes() const {
echo     return m_idToPtr;
echo }
) > src\biome\BiomeRegistry.cpp

rem ----- AllBiomes.h -----
(
echo #pragma once
echo.
echo void registerAllBiomes();
echo void registerOverworldBiomes();
echo void registerNetherBiomes();
echo void registerEndBiomes();
echo.
echo inline void registerAllBiomes() {
echo     registerOverworldBiomes();
echo     registerNetherBiomes();
echo     registerEndBiomes();
echo }
) > src\biome\AllBiomes.h

rem ----- GeneratedBiomes.cpp -----
(
echo #include "BiomeRegistry.h"
echo.
echo void registerOverworldBiomes() {
echo     auto^& reg = BiomeRegistry::get();
echo     BiomeProperties p;
echo.
echo     p.name = "Plains"; p.temperature = 0.8f; p.downfall = 0.4f;
echo     p.grassColor = 0x91BD59; p.foliageColor = 0x77AB2F; p.waterColor = 0x44AFF5;
echo     reg.registerBiome(p);
echo.
echo     p.name = "Desert"; p.temperature = 2.0f; p.downfall = 0.0f; p.hasPrecipitation = false;
echo     p.grassColor = 0xBE9B47; p.waterColor = 0x32A598;
echo     reg.registerBiome(p);
echo.
echo     p.name = "Forest"; p.temperature = 0.7f; p.downfall = 0.8f;
echo     p.grassColor = 0x79C05A; p.foliageColor = 0x59AE30;
echo     reg.registerBiome(p);
echo.
echo     // Más biomas pueden añadirse aquí
echo }
echo.
echo void registerNetherBiomes() {
echo     auto^& reg = BiomeRegistry::get();
echo     BiomeProperties p;
echo     p.hasPrecipitation = false; p.isNether = true; p.waterColor = 0x3F76E4;
echo     p.name = "Nether Wastes"; p.temperature = 2.0f;
echo     reg.registerBiome(p);
echo }
echo.
echo void registerEndBiomes() {
echo     auto^& reg = BiomeRegistry::get();
echo     BiomeProperties p;
echo     p.hasPrecipitation = false; p.isEnd = true; p.skyColor = 0x000000;
echo     p.name = "The End";
echo     reg.registerBiome(p);
echo }
) > src\biome\GeneratedBiomes.cpp

echo Archivos de bioma generados.

rem ========== ITEM Archivos ==========

rem ----- Item.h -----
(
echo #pragma once
echo #include ^<string^>
echo #include ^<cstdint^>
echo #include ^<glm/glm.hpp^>
echo.
echo using ItemID = uint16_t;
echo constexpr ItemID AIR_ITEM = 0;
echo.
echo struct ItemProperties {
echo     std::string name;
echo     int maxStackSize = 64;
echo     bool isBlock = false;
echo     BlockID linkedBlock = 0;
echo     glm::vec2 iconUV{0,0};
echo     std::string tooltip;
echo };
echo.
echo class Item {
echo public:
echo     Item(ItemID id, const ItemProperties^& props);
echo     ItemID getId() const;
echo     const std::string^& getName() const;
echo     const ItemProperties^& getProps() const;
echo     int getMaxStackSize() const;
echo     bool isBlock() const;
echo     BlockID getLinkedBlock() const;
echo private:
echo     ItemID m_id;
echo     ItemProperties m_props;
echo };
) > src\item\Item.h

rem ----- Item.cpp -----
(
echo #include "Item.h"
echo.
echo Item::Item(ItemID id, const ItemProperties^& props) : m_id(id), m_props(props) {}
echo ItemID Item::getId() const { return m_id; }
echo const std::string^& Item::getName() const { return m_props.name; }
echo const ItemProperties^& Item::getProps() const { return m_props; }
echo int Item::getMaxStackSize() const { return m_props.maxStackSize; }
echo bool Item::isBlock() const { return m_props.isBlock; }
echo BlockID Item::getLinkedBlock() const { return m_props.linkedBlock; }
) > src\item\Item.cpp

rem ----- ItemRegistry.h -----
(
echo #pragma once
echo #include "Item.h"
echo #include ^<memory^>
echo #include ^<vector^>
echo #include ^<unordered_map^>
echo.
echo class ItemRegistry {
echo public:
echo     static ItemRegistry^& get();
echo     ItemID registerItem(const ItemProperties^& props);
echo     const Item* getItem(ItemID id) const;
echo     const Item* getItemByName(const std::string^& name) const;
echo     const std::vector^<const Item*^>^& getAllItems() const;
echo private:
echo     ItemRegistry() = default;
echo     std::vector^<std::unique_ptr^<Item^>^> m_items;
echo     std::vector^<const Item*^> m_idToPtr;
echo     std::unordered_map^<std::string, ItemID^> m_nameToId;
echo };
echo.
echo inline const Item* getItem(ItemID id) {
echo     return ItemRegistry::get().getItem(id);
echo }
echo inline ItemID getItemId(const std::string^& name) {
echo     auto* it = ItemRegistry::get().getItemByName(name);
echo     return it ? it-^>getId() : AIR_ITEM;
echo }
) > src\item\ItemRegistry.h

rem ----- ItemRegistry.cpp -----
(
echo #include "ItemRegistry.h"
echo.
echo ItemRegistry^& ItemRegistry::get() {
echo     static ItemRegistry instance;
echo     return instance;
echo }
echo.
echo ItemID ItemRegistry::registerItem(const ItemProperties^& props) {
echo     ItemID id = static_cast^<ItemID^>(m_items.size() + 1);
echo     auto item = std::make_unique^<Item^>(id, props);
echo     m_nameToId[props.name] = id;
echo     m_items.push_back(std::move(item));
echo     m_idToPtr.push_back(m_items.back().get());
echo     return id;
echo }
echo.
echo const Item* ItemRegistry::getItem(ItemID id) const {
echo     if (id == 0 ^|^| id ^> m_idToPtr.size()) return nullptr;
echo     return m_idToPtr[id - 1];
echo }
echo.
echo const Item* ItemRegistry::getItemByName(const std::string^& name) const {
echo     auto it = m_nameToId.find(name);
echo     if (it == m_nameToId.end()) return nullptr;
echo     return getItem(it-^>second);
echo }
echo.
echo const std::vector^<const Item*^>^& ItemRegistry::getAllItems() const {
echo     return m_idToPtr;
echo }
) > src\item\ItemRegistry.cpp

rem ----- ItemStack.h -----
(
echo #pragma once
echo #include "Item.h"
echo.
echo struct ItemStack {
echo     ItemID id = AIR_ITEM;
echo     int count = 0;
echo.
echo     ItemStack() = default;
echo     ItemStack(ItemID id, int count) : id(id), count(count) {}
echo.
echo     bool isEmpty() const { return id == AIR_ITEM ^|^| count ^<= 0; }
echo     void clear() { id = AIR_ITEM; count = 0; }
echo     int getMaxStackSize() const {
echo         const Item* it = getItem(id);
echo         return it ? it-^>getMaxStackSize() : 0;
echo     }
echo     bool canMergeWith(const ItemStack^& other) const {
echo         return id == other.id ^&^& count + other.count ^<= getMaxStackSize();
echo     }
echo     int add(int amount) {
echo         int max = getMaxStackSize();
echo         int space = max - count;
echo         int added = std::min(amount, space);
echo         count += added;
echo         return added;
echo     }
echo };
) > src\item\ItemStack.h

rem ----- GeneratedItems.cpp -----
(
echo #include "ItemRegistry.h"
echo #include "block/BlockRegistry.h"
echo.
echo void registerAllItems() {
echo     auto^& reg = ItemRegistry::get();
echo     ItemProperties p;
echo.
echo     p.name = "Stick"; p.maxStackSize = 64; reg.registerItem(p);
echo     p.name = "Coal"; reg.registerItem(p);
echo     p.name = "Iron Ingot"; reg.registerItem(p);
echo     p.name = "Gold Ingot"; reg.registerItem(p);
echo     p.name = "Diamond"; reg.registerItem(p);
echo     p.name = "Emerald"; reg.registerItem(p);
echo     p.name = "Wooden Pickaxe"; p.maxStackSize = 1; reg.registerItem(p);
echo     p.name = "Stone Pickaxe"; reg.registerItem(p);
echo     p.name = "Iron Pickaxe"; reg.registerItem(p);
echo     p.name = "Diamond Pickaxe"; reg.registerItem(p);
echo     p.name = "Netherite Pickaxe"; reg.registerItem(p);
echo.
echo     p.maxStackSize = 64;
echo     p.name = "Apple"; reg.registerItem(p);
echo     p.name = "Bread"; reg.registerItem(p);
echo     p.name = "Steak"; reg.registerItem(p);
echo.
echo     p.isBlock = true;
echo     p.linkedBlock = getBlockId("Oak Planks");
echo     p.name = "Oak Planks"; reg.registerItem(p);
echo     p.linkedBlock = getBlockId("Crafting Table");
echo     p.name = "Crafting Table"; reg.registerItem(p);
echo     p.linkedBlock = getBlockId("Torch");
echo     p.name = "Torch"; reg.registerItem(p);
echo }
) > src\item\GeneratedItems.cpp

echo Archivos de item generados.

echo.
echo Archivos de biome e item creados correctamente.
pause