@echo off
setlocal enabledelayedexpansion

echo Creando archivos de trading para CraftCPP...

if not exist src\trading mkdir src\trading

rem ========== TradingOffer.h ==========
(
echo #pragma once
echo #include "item/ItemStack.h"
echo.
echo struct TradingOffer {
echo     ItemStack inputA;
echo     ItemStack inputB;
echo     ItemStack output;
echo     int maxUses;
echo     int usesLeft;
echo     int villagerExp;
echo     float priceMultiplier;
echo     bool isPurchasing;
echo     TradingOffer() : maxUses(0), usesLeft(0), villagerExp(0), priceMultiplier(0.05f), isPurchasing(false) {}
echo     TradingOffer(ItemStack a, ItemStack b, ItemStack out, int uses, int exp, float mult = 0.05f, bool buy = false)
echo         : inputA(a), inputB(b), output(out), maxUses(uses), usesLeft(uses), villagerExp(exp), priceMultiplier(mult), isPurchasing(buy) {}
echo };
) > src\trading\TradingOffer.h

rem ========== VillagerProfession.h ==========
(
echo #pragma once
echo #include ^<string^>
echo #include ^<vector^>
echo #include "TradingOffer.h"
echo.
echo enum class Profession {
echo     NONE, ARMORER, BUTCHER, CARTOGRAPHER, CLERIC, FARMER, FISHERMAN,
echo     FLETCHER, LEATHERWORKER, LIBRARIAN, MASON, SHEPHERD, TOOLSMITH, WEAPONSMITH,
echo     WANDERING_TRADER
echo };
echo.
echo enum class VillagerLevel { NOVICE, APPRENTICE, JOURNEYMAN, EXPERT, MASTER };
echo.
echo class VillagerTrader {
echo public:
echo     VillagerTrader(Profession prof, const std::string^& name = "");
echo     VillagerLevel getLevel() const;
echo     int getCurrentExp() const { return m_exp; }
echo     void addExperience(int amount);
echo     const std::vector^<TradingOffer^>^& getActiveOffers() const { return m_activeOffers; }
echo     void resetOffers();
echo     bool canTrade(int offerIndex, const class Inventory^& playerInv) const;
echo     bool performTrade(int offerIndex, class Inventory^& playerInv);
echo     Profession getProfession() const { return m_prof; }
echo     const std::string^& getName() const { return m_name; }
echo private:
echo     Profession m_prof;
echo     std::string m_name;
echo     int m_exp;
echo     std::vector^<TradingOffer^> m_activeOffers;
echo     void selectOffersForLevel();
echo };
) > src\trading\VillagerProfession.h

rem ========== TradingManager.h ==========
(
echo #pragma once
echo #include "VillagerProfession.h"
echo #include ^<unordered_map^>
echo #include ^<vector^>
echo.
echo class TradingManager {
echo public:
echo     static TradingManager^& get();
echo     void registerOffers(Profession prof, VillagerLevel level, const std::vector^<TradingOffer^>^& offers);
echo     std::vector^<TradingOffer^> getOffersForLevel(Profession prof, VillagerLevel level) const;
echo private:
echo     std::unordered_map^<int, std::vector^<TradingOffer^>^> m_offers;
echo };
) > src\trading\TradingManager.h

rem ========== TradingManager.cpp ==========
(
echo #include "TradingManager.h"
echo.
echo TradingManager^& TradingManager::get() {
echo     static TradingManager instance;
echo     return instance;
echo }
echo.
echo void TradingManager::registerOffers(Profession prof, VillagerLevel level, const std::vector^<TradingOffer^>^& offers) {
echo     int key = (int)prof * 5 + (int)level;
echo     m_offers[key] = offers;
echo }
echo.
echo std::vector^<TradingOffer^> TradingManager::getOffersForLevel(Profession prof, VillagerLevel level) const {
echo     int key = (int)prof * 5 + (int)level;
echo     auto it = m_offers.find(key);
echo     if (it != m_offers.end()) return it-^>second;
echo     return {};
echo }
) > src\trading\TradingManager.cpp

rem ========== TradingData.cpp ==========
(
echo #include "TradingManager.h"
echo #include "item/ItemRegistry.h"
echo.
echo void registerAllTradingOffers() {
echo     auto^& tm = TradingManager::get();
echo     ItemID emerald = getItemId("Emerald");
echo     ItemID coal = getItemId("Coal");
echo.
echo     std::vector^<TradingOffer^> armorerNovice = {
echo         TradingOffer({coal, 15}, {}, {emerald, 1}, 16, 2, 0.05f, true),
echo         TradingOffer({emerald, 5}, {}, {getItemId("Iron Helmet"), 1}, 12, 1, 0.2f, false)
echo     };
echo     tm.registerOffers(Profession::ARMORER, VillagerLevel::NOVICE, armorerNovice);
echo.
echo     std::vector^<TradingOffer^> armorerApprentice = {
echo         TradingOffer({getItemId("Iron Ingot"), 4}, {}, {emerald, 1}, 12, 5, 0.05f, true),
echo         TradingOffer({emerald, 36}, {}, {getItemId("Bell"), 1}, 12, 5, 0.2f, false)
echo     };
echo     tm.registerOffers(Profession::ARMORER, VillagerLevel::APPRENTICE, armorerApprentice);
echo.
echo     std::vector^<TradingOffer^> librarianNovice = {
echo         TradingOffer({getItemId("Paper"), 24}, {}, {emerald, 1}, 16, 2, 0.05f, true),
echo         TradingOffer({emerald, 9}, {}, {getItemId("Bookshelf"), 1}, 12, 1, 0.2f, false)
echo     };
echo     tm.registerOffers(Profession::LIBRARIAN, VillagerLevel::NOVICE, librarianNovice);
echo }
) > src\trading\TradingData.cpp

echo Archivos de trading generados correctamente.
pause