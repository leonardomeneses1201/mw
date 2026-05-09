@echo off
setlocal disabledelayedexpansion

echo Creando archivos de crafting, smelting, brewing y enchantment para CraftCPP...

if not exist src\crafting mkdir src\crafting
if not exist src\smelting mkdir src\smelting
if not exist src\brewing mkdir src\brewing
if not exist src\enchantment mkdir src\enchantment

rem ========== CRAFTING ==========

rem ----- CraftingRecipe.h -----
(
echo #pragma once
echo #include "item/ItemStack.h"
echo #include ^<vector^>
echo #include ^<string^>
echo #include ^<unordered_map^>
echo.
echo struct CraftingIngredient {
echo     ItemID item = AIR_ITEM;
echo     int count = 1;
echo };
echo.
echo struct CraftingRecipe {
echo     std::string name;
echo     std::vector^<std::string^> pattern;
echo     std::unordered_map^<char, CraftingIngredient^> key;
echo     ItemID result;
echo     int resultCount = 1;
echo     bool shapeless = false;
echo     bool requiresCraftingTable = true;
echo };
) > src\crafting\CraftingRecipe.h

rem ----- CraftingManager.h -----
(
echo #pragma once
echo #include "CraftingRecipe.h"
echo #include ^<vector^>
echo.
echo class CraftingManager {
echo public:
echo     static CraftingManager^& get();
echo     void addRecipe(const CraftingRecipe^& recipe);
echo     const CraftingRecipe* findRecipe(const std::vector^<ItemStack^>^& grid, int width, int height, bool useCraftingTable) const;
echo     const std::vector^<CraftingRecipe^>^& getAllRecipes() const;
echo private:
echo     CraftingManager() = default;
echo     std::vector^<CraftingRecipe^> m_recipes;
echo     bool matchesPattern(const CraftingRecipe^& recipe, const std::vector^<ItemStack^>^& grid, int width, int height) const;
echo };
) > src\crafting\CraftingManager.h

rem ----- CraftingManager.cpp -----
(
echo #include "CraftingManager.h"
echo #include ^<algorithm^>
echo.
echo CraftingManager^& CraftingManager::get() {
echo     static CraftingManager instance;
echo     return instance;
echo }
echo.
echo void CraftingManager::addRecipe(const CraftingRecipe^& recipe) {
echo     m_recipes.push_back(recipe);
echo }
echo.
echo bool CraftingManager::matchesPattern(const CraftingRecipe^& recipe, const std::vector^<ItemStack^>^& grid, int width, int height) const {
echo     if (recipe.shapeless) {
echo         std::vector^<ItemStack^> required;
echo         for (const auto^& pair : recipe.key) {
echo             required.push_back(ItemStack(pair.second.item, pair.second.count));
echo         }
echo         std::vector^<ItemStack^> available;
echo         for (int i = 0; i ^< width * height; ++i) {
echo             if (!grid[i].isEmpty()) available.push_back(grid[i]);
echo         }
echo         if (required.size() != available.size()) return false;
echo         for (const auto^& req : required) {
echo             bool found = false;
echo             for (size_t j = 0; j ^< available.size(); ++j) {
echo                 if (available[j].id == req.id ^&^& available[j].count ^>= req.count) {
echo                     available[j].count -= req.count;
echo                     found = true;
echo                     break;
echo                 }
echo             }
echo             if (!found) return false;
echo         }
echo         return true;
echo     }
echo.
echo     int recipeHeight = (int)recipe.pattern.size();
echo     int recipeWidth = recipeHeight ^> 0 ? (int)recipe.pattern[0].size() : 0;
echo     if (width ^< recipeWidth ^|^| height ^< recipeHeight) return false;
echo.
echo     for (int offY = 0; offY ^<= height - recipeHeight; ++offY) {
echo         for (int offX = 0; offX ^<= width - recipeWidth; ++offX) {
echo             bool match = true;
echo             for (int ry = 0; ry ^< recipeHeight ^&^& match; ++ry) {
echo                 for (int rx = 0; rx ^< recipeWidth ^&^& match; ++rx) {
echo                     char c = recipe.pattern[ry][rx];
echo                     if (c == ' ') continue;
echo                     ItemStack^& slot = grid[(offY + ry) * width + (offX + rx)];
echo                     auto it = recipe.key.find(c);
echo                     if (it == recipe.key.end() ^|^| slot.isEmpty() ^|^| slot.id != it-^>second.item ^|^| slot.count ^< it-^>second.count) {
echo                         match = false;
echo                     }
echo                 }
echo             }
echo             if (match) return true;
echo         }
echo     }
echo     return false;
echo }
echo.
echo const CraftingRecipe* CraftingManager::findRecipe(const std::vector^<ItemStack^>^& grid, int width, int height, bool useCraftingTable) const {
echo     for (const auto^& recipe : m_recipes) {
echo         if (recipe.requiresCraftingTable ^&^& !useCraftingTable) continue;
echo         if (matchesPattern(recipe, grid, width, height)) {
echo             return ^&recipe;
echo         }
echo     }
echo     return nullptr;
echo }
echo.
echo const std::vector^<CraftingRecipe^>^& CraftingManager::getAllRecipes() const {
echo     return m_recipes;
echo }
) > src\crafting\CraftingManager.cpp

rem ----- CraftingData.cpp -----
(
echo #include "CraftingManager.h"
echo #include "item/ItemRegistry.h"
echo.
echo void registerCraftingRecipes() {
echo     auto^& cm = CraftingManager::get();
echo.
echo     CraftingRecipe workbench;
echo     workbench.name = "Crafting Table";
echo     workbench.pattern = {"WW", "WW"};
echo     workbench.key = {{'W', {getItemId("Oak Planks"), 1}}};
echo     workbench.result = getItemId("Crafting Table");
echo     workbench.resultCount = 1;
echo     workbench.requiresCraftingTable = false;
echo     cm.addRecipe(workbench);
echo.
echo     CraftingRecipe stick;
echo     stick.name = "Stick";
echo     stick.pattern = {"W", "W"};
echo     stick.key = {{'W', {getItemId("Oak Planks"), 1}}};
echo     stick.result = getItemId("Stick");
echo     stick.resultCount = 4;
echo     stick.requiresCraftingTable = false;
echo     cm.addRecipe(stick);
echo.
echo     CraftingRecipe woodPick;
echo     woodPick.name = "Wooden Pickaxe";
echo     woodPick.pattern = {"WWW", " S ", " S "};
echo     woodPick.key = {{'W', {getItemId("Oak Planks"), 1}}, {'S', {getItemId("Stick"), 1}}};
echo     woodPick.result = getItemId("Wooden Pickaxe");
echo     woodPick.resultCount = 1;
echo     woodPick.requiresCraftingTable = true;
echo     cm.addRecipe(woodPick);
echo }
) > src\crafting\CraftingData.cpp

echo Archivos de crafting generados.

rem ========== SMELTING ==========

rem ----- SmeltingRecipe.h -----
(
echo #pragma once
echo #include "item/Item.h"
echo.
echo enum class FurnaceType { NORMAL, BLAST_FURNACE, SMOKER };
echo.
echo struct SmeltingRecipe {
echo     ItemID input;
echo     ItemID output;
echo     int outputCount = 1;
echo     float experience = 0.0f;
echo     int cookTime = 200;
echo     FurnaceType type = FurnaceType::NORMAL;
echo };
) > src\smelting\SmeltingRecipe.h

rem ----- SmeltingManager.h -----
(
echo #pragma once
echo #include "SmeltingRecipe.h"
echo #include ^<vector^>
echo #include ^<unordered_map^>
echo.
echo class SmeltingManager {
echo public:
echo     static SmeltingManager^& get();
echo     void addRecipe(const SmeltingRecipe^& recipe);
echo     const SmeltingRecipe* findRecipe(ItemID input, FurnaceType type) const;
echo     int getFuelBurnTime(ItemID fuelItem) const;
echo     void addFuel(ItemID fuelItem, int burnTimeTicks);
echo private:
echo     SmeltingManager() = default;
echo     std::vector^<SmeltingRecipe^> m_recipes;
echo     std::unordered_map^<ItemID, int^> m_fuelBurnTimes;
echo };
) > src\smelting\SmeltingManager.h

rem ----- SmeltingManager.cpp -----
(
echo #include "SmeltingManager.h"
echo.
echo SmeltingManager^& SmeltingManager::get() {
echo     static SmeltingManager instance;
echo     return instance;
echo }
echo.
echo void SmeltingManager::addRecipe(const SmeltingRecipe^& recipe) {
echo     m_recipes.push_back(recipe);
echo }
echo.
echo const SmeltingRecipe* SmeltingManager::findRecipe(ItemID input, FurnaceType type) const {
echo     for (const auto^& rec : m_recipes) {
echo         if (rec.input == input ^&^& (type == FurnaceType::NORMAL ^|^| rec.type == type)) {
echo             return ^&rec;
echo         }
echo     }
echo     return nullptr;
echo }
echo.
echo int SmeltingManager::getFuelBurnTime(ItemID fuelItem) const {
echo     auto it = m_fuelBurnTimes.find(fuelItem);
echo     return it != m_fuelBurnTimes.end() ? it-^>second : 0;
echo }
echo.
echo void SmeltingManager::addFuel(ItemID fuelItem, int burnTimeTicks) {
echo     m_fuelBurnTimes[fuelItem] = burnTimeTicks;
echo }
) > src\smelting\SmeltingManager.cpp

rem ----- SmeltingData.cpp -----
(
echo #include "SmeltingManager.h"
echo #include "item/ItemRegistry.h"
echo.
echo void registerSmeltingRecipes() {
echo     auto^& sm = SmeltingManager::get();
echo.
echo     // Ores
echo     struct Ore { const char* input; const char* output; float exp; };
echo     Ore ores[] = {
echo         {"Raw Iron", "Iron Ingot", 0.7f},
echo         {"Raw Copper", "Copper Ingot", 0.7f},
echo         {"Raw Gold", "Gold Ingot", 1.0f},
echo         {"Ancient Debris", "Netherite Scrap", 2.0f},
echo         {"Iron Ore", "Iron Ingot", 0.7f},
echo         {"Copper Ore", "Copper Ingot", 0.7f},
echo         {"Gold Ore", "Gold Ingot", 1.0f},
echo         {"Nether Gold Ore", "Gold Ingot", 1.0f}
echo     };
echo     for (auto^& r : ores) {
echo         SmeltingRecipe rec;
echo         rec.input = getItemId(r.input);
echo         rec.output = getItemId(r.output);
echo         rec.experience = r.exp;
echo         rec.type = FurnaceType::BLAST_FURNACE;
echo         sm.addRecipe(rec);
echo     }
echo.
echo     // Food
echo     struct Food { const char* input; const char* output; float exp; };
echo     Food foods[] = {
echo         {"Potato", "Baked Potato", 0.35f},
echo         {"Kelp", "Dried Kelp", 0.1f},
echo         {"Raw Beef", "Steak", 0.35f},
echo         {"Raw Porkchop", "Cooked Porkchop", 0.35f},
echo         {"Raw Chicken", "Cooked Chicken", 0.35f},
echo         {"Raw Cod", "Cooked Cod", 0.35f},
echo         {"Raw Salmon", "Cooked Salmon", 0.35f}
echo     };
echo     for (auto^& r : foods) {
echo         SmeltingRecipe rec;
echo         rec.input = getItemId(r.input);
echo         rec.output = getItemId(r.output);
echo         rec.experience = r.exp;
echo         rec.type = FurnaceType::SMOKER;
echo         sm.addRecipe(rec);
echo     }
echo.
echo     // Furnace-only
echo     struct FurnaceOnly { const char* input; const char* output; float exp; };
echo     FurnaceOnly furnaceOnly[] = {
echo         {"Cobblestone", "Stone", 0.1f},
echo         {"Stone", "Smooth Stone", 0.1f},
echo         {"Sand", "Glass", 0.1f},
echo         {"Cobbled Deepslate", "Deepslate", 0.1f},
echo         {"Clay", "Terracotta", 0.35f},
echo         {"Netherrack", "Nether Brick", 0.1f}
echo     };
echo     for (auto^& r : furnaceOnly) {
echo         SmeltingRecipe rec;
echo         rec.input = getItemId(r.input);
echo         rec.output = getItemId(r.output);
echo         rec.experience = r.exp;
echo         rec.type = FurnaceType::NORMAL;
echo         sm.addRecipe(rec);
echo     }
echo }
) > src\smelting\SmeltingData.cpp

rem ----- FuelData.cpp -----
(
echo #include "SmeltingManager.h"
echo #include "item/ItemRegistry.h"
echo.
echo void registerFuels() {
echo     auto^& sm = SmeltingManager::get();
echo     sm.addFuel(getItemId("Coal"), 80 * 20);
echo     sm.addFuel(getItemId("Charcoal"), 80 * 20);
echo     sm.addFuel(getItemId("Oak Log"), 15 * 20);
echo     sm.addFuel(getItemId("Oak Planks"), 15 * 20);
echo     sm.addFuel(getItemId("Stick"), 5 * 20);
echo     sm.addFuel(getItemId("Lava Bucket"), 1000 * 20);
echo }
) > src\smelting\FuelData.cpp

echo Archivos de smelting generados.

rem ========== BREWING ==========

rem ----- BrewingRecipe.h -----
(
echo #pragma once
echo #include "item/Item.h"
echo.
echo struct BrewingRecipe {
echo     ItemID input;
echo     ItemID ingredient;
echo     ItemID output;
echo     int brewTime = 400;
echo };
) > src\brewing\BrewingRecipe.h

rem ----- BrewingManager.h -----
(
echo #pragma once
echo #include "BrewingRecipe.h"
echo #include ^<vector^>
echo.
echo class BrewingManager {
echo public:
echo     static BrewingManager^& get();
echo     void addRecipe(const BrewingRecipe^& recipe);
echo     const BrewingRecipe* findRecipe(ItemID input, ItemID ingredient) const;
echo private:
echo     std::vector^<BrewingRecipe^> m_recipes;
echo };
) > src\brewing\BrewingManager.h

rem ----- BrewingManager.cpp -----
(
echo #include "BrewingManager.h"
echo.
echo BrewingManager^& BrewingManager::get() {
echo     static BrewingManager instance;
echo     return instance;
echo }
echo.
echo void BrewingManager::addRecipe(const BrewingRecipe^& recipe) {
echo     m_recipes.push_back(recipe);
echo }
echo.
echo const BrewingRecipe* BrewingManager::findRecipe(ItemID input, ItemID ingredient) const {
echo     for (const auto^& r : m_recipes) {
echo         if (r.input == input ^&^& r.ingredient == ingredient) return ^&r;
echo     }
echo     return nullptr;
echo }
) > src\brewing\BrewingManager.cpp

rem ----- BrewingData.cpp -----
(
echo #include "BrewingManager.h"
echo #include "item/ItemRegistry.h"
echo.
echo void registerBrewingRecipes() {
echo     auto^& brew = BrewingManager::get();
echo     ItemID waterBottle = getItemId("Water Bottle");
echo     ItemID awkward = getItemId("Awkward Potion");
echo     ItemID netherWart = getItemId("Nether Wart");
echo.
echo     brew.addRecipe({waterBottle, netherWart, awkward, 400});
echo.
echo     struct Effect { const char* ingredient; const char* result; };
echo     Effect effects[] = {
echo         {"Sugar", "Potion of Swiftness"},
echo         {"Rabbit's Foot", "Potion of Leaping"},
echo         {"Glistering Melon Slice", "Potion of Healing"},
echo         {"Spider Eye", "Potion of Poison"},
echo         {"Blaze Powder", "Potion of Strength"},
echo         {"Golden Carrot", "Potion of Night Vision"},
echo         {"Ghast Tear", "Potion of Regeneration"},
echo         {"Pufferfish", "Potion of Water Breathing"},
echo         {"Magma Cream", "Potion of Fire Resistance"},
echo         {"Turtle Shell", "Potion of the Turtle Master"},
echo         {"Phantom Membrane", "Potion of Slow Falling"}
echo     };
echo     for (auto^& e : effects) {
echo         brew.addRecipe({awkward, getItemId(e.ingredient), getItemId(e.result), 400});
echo     }
echo }
) > src\brewing\BrewingData.cpp

echo Archivos de brewing generados.

rem ========== ENCHANTMENT ==========

rem ----- Enchantment.h -----
(
echo #pragma once
echo #include ^<string^>
echo #include ^<vector^>
echo #include "item/Item.h"
echo.
echo enum class EnchantmentType {
echo     SHARPNESS, SMITE, BANE_OF_ARTHROPODS, PROTECTION, FIRE_PROTECTION,
echo     BLAST_PROTECTION, PROJECTILE_PROTECTION, FEATHER_FALLING, RESPIRATION,
echo     AQUA_AFFINITY, THORNS, DEPTH_STRIDER, FROST_WALKER, SOUL_SPEED,
echo     SWIFT_SNEAK, EFFICIENCY, FORTUNE, SILK_TOUCH, UNBREAKING, MENDING,
echo     POWER, PUNCH, FLAME, INFINITY, LOYALTY, IMPALING, RIPTIDE, CHANNELING,
echo     MULTISHOT, PIERCING, QUICK_CHARGE, LOOTING, KNOCKBACK, FIRE_ASPECT,
echo     SWEEPING_EDGE, WIND_BURST, BREACH, DENSITY
echo };
echo.
echo struct Enchantment {
echo     EnchantmentType type;
echo     std::string name;
echo     int maxLevel;
echo     bool treasure;
echo     bool curse;
echo     std::vector^<ItemID^> primaryItems;
echo     std::vector^<ItemID^> secondaryItems;
echo     std::vector^<EnchantmentType^> incompatibleWith;
echo };
) > src\enchantment\Enchantment.h

rem ----- EnchantmentManager.h -----
(
echo #pragma once
echo #include "Enchantment.h"
echo #include ^<vector^>
echo #include ^<unordered_map^>
echo.
echo class EnchantmentManager {
echo public:
echo     static EnchantmentManager^& get();
echo     void registerEnchantment(const Enchantment^& e);
echo     const Enchantment* getEnchantment(EnchantmentType type) const;
echo     bool isCompatible(EnchantmentType a, EnchantmentType b) const;
echo     bool canApplyToItem(EnchantmentType e, ItemID item, bool fromTable) const;
echo private:
echo     std::vector^<Enchantment^> m_enchantments;
echo     std::unordered_map^<EnchantmentType, int^> m_indexMap;
echo };
) > src\enchantment\EnchantmentManager.h

rem ----- EnchantmentManager.cpp -----
(
echo #include "EnchantmentManager.h"
echo.
echo EnchantmentManager^& EnchantmentManager::get() {
echo     static EnchantmentManager instance;
echo     return instance;
echo }
echo.
echo void EnchantmentManager::registerEnchantment(const Enchantment^& e) {
echo     m_indexMap[e.type] = (int)m_enchantments.size();
echo     m_enchantments.push_back(e);
echo }
echo.
echo const Enchantment* EnchantmentManager::getEnchantment(EnchantmentType type) const {
echo     auto it = m_indexMap.find(type);
echo     if (it == m_indexMap.end()) return nullptr;
echo     return ^&m_enchantments[it-^>second];
echo }
echo.
echo bool EnchantmentManager::isCompatible(EnchantmentType a, EnchantmentType b) const {
echo     if (a == b) return false;
echo     const Enchantment* ea = getEnchantment(a);
echo     const Enchantment* eb = getEnchantment(b);
echo     if (!ea ^|^| !eb) return true;
echo     for (auto inc : ea-^>incompatibleWith) if (inc == b) return false;
echo     for (auto inc : eb-^>incompatibleWith) if (inc == a) return false;
echo     return true;
echo }
echo.
echo bool EnchantmentManager::canApplyToItem(EnchantmentType e, ItemID item, bool fromTable) const {
echo     const Enchantment* enc = getEnchantment(e);
echo     if (!enc) return false;
echo     const auto^& list = fromTable ? enc-^>primaryItems : enc-^>secondaryItems;
echo     for (auto i : list) if (i == item) return true;
echo     return false;
echo }
) > src\enchantment\EnchantmentManager.cpp

rem ----- EnchantmentData.cpp -----
(
echo #include "EnchantmentManager.h"
echo #include "item/ItemRegistry.h"
echo.
echo void registerEnchantments() {
echo     auto^& em = EnchantmentManager::get();
echo     ItemID sword = getItemId("Wooden Sword");
echo     ItemID pick = getItemId("Wooden Pickaxe");
echo     ItemID bow = getItemId("Bow");
echo     ItemID helmet = getItemId("Leather Helmet");
echo.
echo     Enchantment e;
echo     e.type = EnchantmentType::SHARPNESS; e.name = "Sharpness"; e.maxLevel = 5;
echo     e.primaryItems = {sword}; e.incompatibleWith = {EnchantmentType::SMITE, EnchantmentType::BANE_OF_ARTHROPODS};
echo     em.registerEnchantment(e);
echo.
echo     e.type = EnchantmentType::EFFICIENCY; e.name = "Efficiency"; e.maxLevel = 5;
echo     e.primaryItems = {pick}; e.incompatibleWith = {};
echo     em.registerEnchantment(e);
echo.
echo     e.type = EnchantmentType::POWER; e.name = "Power"; e.maxLevel = 5;
echo     e.primaryItems = {bow}; e.incompatibleWith = {};
echo     em.registerEnchantment(e);
echo.
echo     e.type = EnchantmentType::PROTECTION; e.name = "Protection"; e.maxLevel = 4;
echo     e.primaryItems = {helmet}; e.incompatibleWith = {EnchantmentType::FIRE_PROTECTION, EnchantmentType::BLAST_PROTECTION, EnchantmentType::PROJECTILE_PROTECTION};
echo     em.registerEnchantment(e);
echo }
) > src\enchantment\EnchantmentData.cpp

echo Archivos de enchantment generados.

echo.
echo Todos los archivos de crafting, smelting, brewing y enchantment se han creado correctamente.
pause