@echo off
setlocal enabledelayedexpansion

echo Creando archivos de inventory para CraftCPP...

if not exist src\inventory mkdir src\inventory

rem ========== Inventory.h ==========
(
echo #pragma once
echo #include "item/ItemStack.h"
echo #include ^<array^>
echo.
echo class Inventory {
echo public:
echo     static constexpr int HOTBAR_SIZE = 9;
echo     static constexpr int MAIN_SIZE = 27;
echo     static constexpr int TOTAL_SLOTS = HOTBAR_SIZE + MAIN_SIZE;
echo.
echo     Inventory();
echo     ItemStack^& getSlot(int index);
echo     const ItemStack^& getSlot(int index) const;
echo     void setSlot(int index, const ItemStack^& stack);
echo     int addItem(ItemID id, int amount);
echo     int removeItem(ItemID id, int amount);
echo     bool hasItem(ItemID id, int minCount = 1) const;
echo     void swapSlots(int a, int b);
echo     void clear();
echo private:
echo     std::array^<ItemStack, TOTAL_SLOTS^> m_slots;
echo };
) > src\inventory\Inventory.h

rem ========== Inventory.cpp ==========
(
echo #include "Inventory.h"
echo #include "item/Item.h"
echo #include ^<algorithm^>
echo.
echo Inventory::Inventory() {}
echo.
echo ItemStack^& Inventory::getSlot(int index) { return m_slots[index]; }
echo const ItemStack^& Inventory::getSlot(int index) const { return m_slots[index]; }
echo void Inventory::setSlot(int index, const ItemStack^& stack) { m_slots[index] = stack; }
echo.
echo int Inventory::addItem(ItemID id, int amount) {
echo     if (amount ^<= 0) return 0;
echo     int remaining = amount;
echo     const Item* it = getItem(id);
echo     if (!it) return 0;
echo     int maxStack = it-^>getMaxStackSize();
echo     // Primero intenta apilar en slots existentes
echo     for (int i = 0; i ^< TOTAL_SLOTS ^&^& remaining ^> 0; ++i) {
echo         if (m_slots[i].id == id ^&^& m_slots[i].count ^< maxStack) {
echo             int space = maxStack - m_slots[i].count;
echo             int add = (remaining ^< space) ? remaining : space;
echo             m_slots[i].count += add;
echo             remaining -= add;
echo         }
echo     }
echo     // Luego en slots vacios
echo     for (int i = 0; i ^< TOTAL_SLOTS ^&^& remaining ^> 0; ++i) {
echo         if (m_slots[i].isEmpty()) {
echo             int add = (remaining ^< maxStack) ? remaining : maxStack;
echo             m_slots[i] = ItemStack(id, add);
echo             remaining -= add;
echo         }
echo     }
echo     return amount - remaining;
echo }
echo.
echo int Inventory::removeItem(ItemID id, int amount) {
echo     int removed = 0;
echo     for (int i = 0; i ^< TOTAL_SLOTS ^&^& removed ^< amount; ++i) {
echo         if (m_slots[i].id == id) {
echo             int take = (amount - removed ^< m_slots[i].count) ? (amount - removed) : m_slots[i].count;
echo             m_slots[i].count -= take;
echo             removed += take;
echo             if (m_slots[i].count == 0) m_slots[i].clear();
echo         }
echo     }
echo     return removed;
echo }
echo.
echo bool Inventory::hasItem(ItemID id, int minCount) const {
echo     int total = 0;
echo     for (const auto^& s : m_slots) if (s.id == id) total += s.count;
echo     return total ^>= minCount;
echo }
echo.
echo void Inventory::swapSlots(int a, int b) {
echo     std::swap(m_slots[a], m_slots[b]);
echo }
echo.
echo void Inventory::clear() {
echo     for (auto^& s : m_slots) s.clear();
echo }
) > src\inventory\Inventory.cpp

rem ========== PlayerInventory.h ==========
(
echo #pragma once
echo #include "Inventory.h"
echo.
echo class PlayerInventory : public Inventory {
echo public:
echo     int getSelectedHotbarSlot() const { return m_selectedHotbar; }
echo     void setSelectedHotbarSlot(int slot);
echo     ItemStack^& getSelectedItem() { return getSlot(m_selectedHotbar); }
echo private:
echo     int m_selectedHotbar = 0;
echo };
) > src\inventory\PlayerInventory.h

echo Archivos de inventory generados correctamente.
pause