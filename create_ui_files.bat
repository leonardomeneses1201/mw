@echo off
setlocal enabledelayedexpansion

echo Creando archivos UI para CraftCPP...

if not exist "src\ui" mkdir src\ui

:: ============================================================
:: 1. ImGuiManager.h
:: ============================================================
(
echo #pragma once
echo #include <GL/glew.h>
echo #include <GLFW/glfw3.h>
echo #include <imgui.h>
echo 
echo class ImGuiManager {
echo public:
echo     static void init(GLFWwindow* window);
echo     static void shutdown();
echo     static void newFrame();
echo     static void render();
echo };
) > "src\ui\ImGuiManager.h"

:: ============================================================
:: 2. ImGuiManager.cpp
:: ============================================================
(
echo #include "ImGuiManager.h"
echo #include "imgui_impl_glfw.h"
echo #include "imgui_impl_opengl3.h"
echo 
echo void ImGuiManager::init(GLFWwindow* window) {
echo     IMGUI_CHECKVERSION();
echo     ImGui::CreateContext();
echo     ImGui::StyleColorsDark();
echo     ImGui_ImplGlfw_InitForOpenGL(window, true);
echo     ImGui_ImplOpenGL3_Init("#version 330");
echo }
echo 
echo void ImGuiManager::shutdown() {
echo     ImGui_ImplOpenGL3_Shutdown();
echo     ImGui_ImplGlfw_Shutdown();
echo     ImGui::DestroyContext();
echo }
echo 
echo void ImGuiManager::newFrame() {
echo     ImGui_ImplOpenGL3_NewFrame();
echo     ImGui_ImplGlfw_NewFrame();
echo     ImGui::NewFrame();
echo }
echo 
echo void ImGuiManager::render() {
echo     ImGui::Render();
echo     ImGui_ImplOpenGL3_RenderDrawData(ImGui::GetDrawData());
echo }
) > "src\ui\ImGuiManager.cpp"

:: ============================================================
:: 3. InventoryWindow.h
:: ============================================================
(
echo #pragma once
echo #include "inventory/PlayerInventory.h"
echo 
echo class InventoryWindow {
echo public:
echo     void render(PlayerInventory& inv);
echo     void setShow(bool show) { m_show = show; }
echo     bool isVisible() const { return m_show; }
echo private:
echo     bool m_show = false;
echo     void drawSlot(const ItemStack& stack, int slotIndex, float size = 48.f);
echo };
) > "src\ui\InventoryWindow.h"

:: ============================================================
:: 4. InventoryWindow.cpp
:: ============================================================
(
echo #include "InventoryWindow.h"
echo #include "item/Item.h"
echo #include "imgui.h"
echo 
echo void InventoryWindow::drawSlot(const ItemStack& stack, int slotIndex, float size) {
echo     ImGui::PushID(slotIndex);
echo     ImVec4 bgColor = stack.isEmpty() ? ImVec4(0.2f,0.2f,0.2f,1.f) : ImVec4(0.1f,0.1f,0.1f,1.f);
echo     ImGui::PushStyleColor(ImGuiCol_Button, bgColor);
echo     if (ImGui::Button("##slot", ImVec2(size, size))) { }
echo     ImGui::PopStyleColor();
echo     if (!stack.isEmpty()) {
echo         const Item* it = getItem(stack.id);
echo         if (it) {
echo             ImGui::SameLine();
echo             ImGui::Text("%s", it->getName().c_str());
echo             if (stack.count > 1) ImGui::SameLine(); ImGui::Text("x%d", stack.count);
echo         }
echo     }
echo     ImGui::PopID();
echo }
echo 
echo void InventoryWindow::render(PlayerInventory& inv) {
echo     if (!m_show) return;
echo     ImGui::Begin("Inventory", &m_show);
echo     for (int i = 0; i < 9; ++i) { drawSlot(inv.getSlot(i), i); if (i < 8) ImGui::SameLine(); }
echo     for (int i = 9; i < 36; ++i) {
echo         drawSlot(inv.getSlot(i), i);
echo         if ((i+1) %% 9 != 0) ImGui::SameLine(); else ImGui::NewLine();
echo     }
echo     ImGui::End();
echo }
) > "src\ui\InventoryWindow.cpp"

:: ============================================================
:: 5. CraftingWindow.h
:: ============================================================
(
echo #pragma once
echo #include "inventory/Inventory.h"
echo 
echo class CraftingWindow {
echo public:
echo     void render(Inventory& playerInv, Inventory& craftingGrid);
echo     void setShow(bool show) { m_show = show; }
echo     bool isVisible() const { return m_show; }
echo private:
echo     bool m_show = false;
echo     ItemStack result;
echo     void updateResult(const Inventory& grid);
echo };
) > "src\ui\CraftingWindow.h"

:: ============================================================
:: 6. CraftingWindow.cpp
:: ============================================================
(
echo #include "CraftingWindow.h"
echo #include "crafting/CraftingManager.h"
echo #include "imgui.h"
echo 
echo void CraftingWindow::updateResult(const Inventory& grid) {
echo     std::vector<ItemStack> slots;
echo     for (int i = 0; i < 9; ++i) slots.push_back(grid.getSlot(i));
echo     const CraftingRecipe* recipe = CraftingManager::get().findRecipe(slots, 3, 3, true);
echo     if (recipe) result = ItemStack(recipe->result, recipe->resultCount);
echo     else result.clear();
echo }
echo 
echo void CraftingWindow::render(Inventory& playerInv, Inventory& craftingGrid) {
echo     if (!m_show) return;
echo     ImGui::Begin("Crafting", &m_show);
echo     for (int i = 0; i < 9; ++i) {
echo         ItemStack& slot = craftingGrid.getSlot(i);
echo         ImGui::PushID(i);
echo         ImGui::Button(slot.isEmpty() ? " " : getItem(slot.id)->getName().c_str(), ImVec2(50,50));
echo         if (ImGui::BeginDragDropTarget()) { ImGui::EndDragDropTarget(); }
echo         ImGui::PopID();
echo         if ((i+1) %% 3 != 0) ImGui::SameLine();
echo     }
echo     updateResult(craftingGrid);
echo     ImGui::SameLine();
echo     if (!result.isEmpty()) {
echo         ImGui::Button(getItem(result.id)->getName().c_str(), ImVec2(50,50));
echo         if (ImGui::IsItemClicked()) {
echo             playerInv.addItem(result.id, result.count);
echo             for (int i = 0; i < 9; ++i) craftingGrid.setSlot(i, ItemStack());
echo         }
echo     }
echo     ImGui::End();
echo }
) > "src\ui\CraftingWindow.cpp"

:: ============================================================
:: 7. FurnaceWindow.h
:: ============================================================
(
echo #pragma once
echo #include "inventory/Inventory.h"
echo 
echo class FurnaceWindow {
echo public:
echo     void render(int x, int y, int z, Inventory& playerInv);
echo     void setShow(bool show, int fx, int fy, int fz) { m_show = show; furnaceX=fx; furnaceY=fy; furnaceZ=fz; }
echo     bool isVisible() const { return m_show; }
echo private:
echo     bool m_show = false;
echo     int furnaceX, furnaceY, furnaceZ;
echo };
) > "src\ui\FurnaceWindow.h"

:: ============================================================
:: 8. FurnaceWindow.cpp
:: ============================================================
(
echo #include "FurnaceWindow.h"
echo #include "world/World.h"
echo #include "smelting/SmeltingManager.h"
echo #include "imgui.h"
echo 
echo void FurnaceWindow::render(int x, int y, int z, Inventory& playerInv) {
echo     if (!m_show) return;
echo     ImGui::Begin("Furnace", &m_show);
echo     ImGui::Text("Furnace at %d %d %d", x, y, z);
echo     ImGui::Text("Fuel: ...");
echo     ImGui::ProgressBar(0.5f);
echo     ImGui::End();
echo }
) > "src\ui\FurnaceWindow.cpp"

:: ============================================================
:: 9. BrewingStandWindow.h
:: ============================================================
(
echo #pragma once
echo #include "inventory/Inventory.h"
echo 
echo class BrewingStandWindow {
echo public:
echo     void render(int x, int y, int z, Inventory& playerInv);
echo     void setShow(bool show, int bx, int by, int bz) { m_show = show; standX=bx; standY=by; standZ=bz; }
echo     bool isVisible() const { return m_show; }
echo private:
echo     bool m_show = false;
echo     int standX, standY, standZ;
echo };
) > "src\ui\BrewingStandWindow.h"

:: ============================================================
:: 10. BrewingStandWindow.cpp
:: ============================================================
(
echo #include "BrewingStandWindow.h"
echo #include "imgui.h"
echo 
echo void BrewingStandWindow::render(int x, int y, int z, Inventory& playerInv) {
echo     if (!m_show) return;
echo     ImGui::Begin("Brewing Stand", &m_show);
echo     ImGui::Text("Brewing Stand at %d %d %d", x, y, z);
echo     ImGui::End();
echo }
) > "src\ui\BrewingStandWindow.cpp"

:: ============================================================
:: 11. EnchantingTableWindow.h
:: ============================================================
(
echo #pragma once
echo #include "inventory/Inventory.h"
echo 
echo class EnchantingTableWindow {
echo public:
echo     void render(int x, int y, int z, Inventory& playerInv);
echo     void setShow(bool show, int ex, int ey, int ez) { m_show = show; tableX=ex; tableY=ey; tableZ=ez; }
echo     bool isVisible() const { return m_show; }
echo private:
echo     bool m_show = false;
echo     int tableX, tableY, tableZ;
echo };
) > "src\ui\EnchantingTableWindow.h"

:: ============================================================
:: 12. EnchantingTableWindow.cpp
:: ============================================================
(
echo #include "EnchantingTableWindow.h"
echo #include "imgui.h"
echo 
echo void EnchantingTableWindow::render(int x, int y, int z, Inventory& playerInv) {
echo     if (!m_show) return;
echo     ImGui::Begin("Enchanting Table", &m_show);
echo     ImGui::Text("Enchanting Table at %d %d %d", x, y, z);
echo     ImGui::End();
echo }
) > "src\ui\EnchantingTableWindow.cpp"

:: ============================================================
:: 13. TradingWindow.h
:: ============================================================
(
echo #pragma once
echo #include "trading/VillagerProfession.h"
echo 
echo class TradingWindow {
echo public:
echo     void render(VillagerTrader& villager, Inventory& playerInv);
echo     void setShow(bool show) { m_show = show; }
echo     bool isVisible() const { return m_show; }
echo private:
echo     bool m_show = false;
echo };
) > "src\ui\TradingWindow.h"

:: ============================================================
:: 14. TradingWindow.cpp
:: ============================================================
(
echo #include "TradingWindow.h"
echo #include "imgui.h"
echo 
echo void TradingWindow::render(VillagerTrader& villager, Inventory& playerInv) {
echo     if (!m_show) return;
echo     ImGui::Begin("Trade", &m_show);
echo     ImGui::Text("Trading with %s", villager.getName().c_str());
echo     for (const auto& offer : villager.getActiveOffers()) {
echo         ImGui::Text("%d x %s", offer.inputA.count, getItem(offer.inputA.id)->getName().c_str());
echo         ImGui::SameLine();
echo         ImGui::Text(" -> ");
echo         ImGui::SameLine();
echo         ImGui::Text("%d x %s", offer.output.count, getItem(offer.output.id)->getName().c_str());
echo         if (ImGui::Button("Trade")) { villager.performTrade(0, playerInv); }
echo     }
echo     ImGui::End();
echo }
) > "src\ui\TradingWindow.cpp"

:: ============================================================
:: 15. UIManager.h
:: ============================================================
(
echo #pragma once
echo #include <functional>
echo 
echo enum class GameState { MAIN_MENU, PLAYING, PAUSED, OPTIONS };
echo 
echo class UIManager {
echo public:
echo     static UIManager& get();
echo     void render(GameState& state, std::function<void()> startNewGame, std::function<void()> saveAndQuit);
echo };
) > "src\ui\UIManager.h"

:: ============================================================
:: 16. UIManager.cpp
:: ============================================================
(
echo #include "UIManager.h"
echo #include "imgui.h"
echo #include <GLFW/glfw3.h>
echo 
echo UIManager& UIManager::get() { static UIManager instance; return instance; }
echo 
echo void UIManager::render(GameState& state, std::function<void()> startNewGame, std::function<void()> saveAndQuit) {
echo     if (state == GameState::MAIN_MENU) {
echo         ImGui::SetNextWindowPos(ImVec2(0,0));
echo         ImGui::SetNextWindowSize(ImGui::GetIO().DisplaySize);
echo         ImGui::Begin("MainMenu", nullptr, ImGuiWindowFlags_NoTitleBar);
echo         if (ImGui::Button("New Game", ImVec2(200,50))) startNewGame();
echo         if (ImGui::Button("Options", ImVec2(200,50))) state = GameState::OPTIONS;
echo         if (ImGui::Button("Exit", ImVec2(200,50))) glfwSetWindowShouldClose(glfwGetCurrentContext(), GLFW_TRUE);
echo         ImGui::End();
echo     } else if (state == GameState::PAUSED) {
echo         ImGui::Begin("Paused", nullptr);
echo         if (ImGui::Button("Resume")) state = GameState::PLAYING;
echo         if (ImGui::Button("Save and Quit")) { saveAndQuit(); state = GameState::MAIN_MENU; }
echo         ImGui::End();
echo     } else if (state == GameState::OPTIONS) {
echo         ImGui::Begin("Options");
echo         static bool vsync = true;
echo         ImGui::Checkbox("VSync", &vsync);
echo         if (ImGui::Button("Back")) state = GameState::MAIN_MENU;
echo         ImGui::End();
echo     }
echo }
) > "src\ui\UIManager.cpp"

:: ============================================================
:: 17. SettingsWindow.h
:: ============================================================
(
echo #pragma once
echo #include <string>
echo 
echo class SettingsWindow {
echo public:
echo     void render();
echo     void setShow(bool show) { m_show = show; }
echo     bool isVisible() const { return m_show; }
echo private:
echo     bool m_show = false;
echo     float masterVolume = 1.0f;
echo     int renderDistance = 8;
echo     bool vsync = true;
echo };
) > "src\ui\SettingsWindow.h"

echo Archivos UI generados correctamente.
pause