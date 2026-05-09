@echo off
setlocal enabledelayedexpansion

echo Creando archivos de player para CraftCPP...

if not exist src\player mkdir src\player

rem ========== Player.h ==========
(
echo #pragma once
echo #include "../inventory/PlayerInventory.h"
echo #include "../entity/Entity.h"
echo #include "../effect/PotionEffect.h"
echo #include ^<vector^>
echo #include ^<glm/glm.hpp^>
echo.
echo class World;
echo.
echo class Player {
echo public:
echo     Player();
echo     void update(int deltaTicks, World^& world);
echo     void damage(int amount);
echo     void heal(int amount);
echo     void addExperience(int amount);
echo     void addExperienceLevel(int levels);
echo     int getExperienceLevel() const { return experienceLevel; }
echo     float getExperienceProgress() const { return experienceProgress; }
echo     void setPosition(const glm::vec3^& pos) { position = pos; }
echo     glm::vec3 getPosition() const { return position; }
echo     void addEffect(const PotionEffect^& effect);
echo     void removeEffect(EffectType type);
echo     void updateEffects(int deltaTicks);
echo     bool hasEffect(EffectType type) const;
echo     bool isAlive() const { return health ^> 0; }
echo     int getHealth() const { return health; }
echo     int getMaxHealth() const { return maxHealth; }
echo     int getHunger() const { return hunger; }
echo     void setHunger(int value);
echo     void addExhaustion(float amount);
echo     bool removeItem(ItemID id, int count);
echo     void addItem(ItemID id, int count);
echo     ItemStack^& getSelectedItem();
echo     void setSelectedItem(const ItemStack^& stack);
echo     int getSelectedHotbar() const { return inventory.getSelectedHotbarSlot(); }
echo     World* getWorld() const { return worldPtr; }
echo     void setWorld(World* w) { worldPtr = w; }
echo     PlayerInventory inventory;
echo private:
echo     glm::vec3 position;
echo     int health;
echo     int maxHealth;
echo     int hunger;
echo     float exhaustion;
echo     float saturation;
echo     int experienceLevel;
echo     float experienceProgress;
echo     int totalExperience;
echo     std::vector^<PotionEffect^> activeEffects;
echo     World* worldPtr;
echo     void applyEffect(const PotionEffect^& effect);
echo     void checkDeath();
echo     void spawnDrops();
echo     void reset();
echo };
) > src\player\Player.h

rem ========== Player.cpp ==========
(
echo #include "Player.h"
echo #include "../world/World.h"
echo #include "../item/ItemRegistry.h"
echo #include ^<algorithm^>
echo.
echo Player::Player() : position(0,80,0), health(20), maxHealth(20), hunger(20),
echo     exhaustion(0), saturation(5), experienceLevel(0), experienceProgress(0),
echo     totalExperience(0), worldPtr(nullptr) {}
echo.
echo void Player::update(int deltaTicks, World^& world) {
echo     if (!isAlive()) return;
echo     updateEffects(deltaTicks);
echo     if (deltaTicks ^> 0) {
echo         exhaustion += deltaTicks * 0.01f;
echo         while (exhaustion ^>= 4.0f ^&^& hunger ^> 0) {
echo             exhaustion -= 4.0f;
echo             hunger -= 1;
echo             if (hunger == 0) damage(1);
echo         }
echo     }
echo }
echo.
echo void Player::damage(int amount) {
echo     if (!isAlive()) return;
echo     health -= amount;
echo     if (health ^<= 0) { health = 0; checkDeath(); }
echo }
echo.
echo void Player::heal(int amount) {
echo     if (!isAlive()) return;
echo     health = std::min(maxHealth, health + amount);
echo }
echo.
echo void Player::addExperience(int amount) {
echo     totalExperience += amount;
echo     while (true) {
echo         int required = (experienceLevel == 0) ? 7 : (experienceLevel * experienceLevel + 6 * experienceLevel);
echo         if (totalExperience ^>= required) {
echo             totalExperience -= required;
echo             experienceLevel++;
echo             experienceProgress = 0;
echo         } else {
echo             experienceProgress = (float)totalExperience / required;
echo             break;
echo         }
echo     }
echo }
echo.
echo void Player::addExperienceLevel(int levels) {
echo     experienceLevel += levels;
echo     if (experienceLevel ^< 0) experienceLevel = 0;
echo     totalExperience = 0;
echo     experienceProgress = 0;
echo }
echo.
echo void Player::addEffect(const PotionEffect^& effect) {
echo     for (auto^& e : activeEffects) {
echo         if (e.type == effect.type) {
echo             if (effect.amplifier ^> e.amplifier ^|^| (effect.amplifier == e.amplifier ^&^& effect.duration ^> e.duration))
echo                 e = effect;
echo             return;
echo         }
echo     }
echo     activeEffects.push_back(effect);
echo     applyEffect(effect);
echo }
echo.
echo void Player::removeEffect(EffectType type) {
echo     activeEffects.erase(std::remove_if(activeEffects.begin(), activeEffects.end(),
echo         [type](const PotionEffect^& e) { return e.type == type; }), activeEffects.end());
echo }
echo.
echo void Player::updateEffects(int deltaTicks) {
echo     for (auto it = activeEffects.begin(); it != activeEffects.end(); ) {
echo         it-^>duration -= deltaTicks;
echo         if (it-^>duration ^<= 0) it = activeEffects.erase(it);
echo         else ++it;
echo     }
echo }
echo.
echo bool Player::hasEffect(EffectType type) const {
echo     for (const auto^& e : activeEffects) if (e.type == type) return true;
echo     return false;
echo }
echo.
echo void Player::applyEffect(const PotionEffect^& effect) { /* stub */ }
echo void Player::checkDeath() { if (health ^<= 0) { spawnDrops(); reset(); } }
echo void Player::spawnDrops() { inventory.clear(); }
echo void Player::reset() { health = maxHealth; hunger = 20; exhaustion = 0; saturation = 5; }
echo.
echo bool Player::removeItem(ItemID id, int count) { return inventory.removeItem(id, count) == count; }
echo void Player::addItem(ItemID id, int count) { inventory.addItem(id, count); }
echo ItemStack^& Player::getSelectedItem() { return inventory.getSelectedItem(); }
echo void Player::setSelectedItem(const ItemStack^& stack) { inventory.setSelectedItem(stack); }
echo void Player::setHunger(int value) { hunger = std::clamp(value, 0, 20); if (hunger == 0) damage(1); }
echo void Player::addExhaustion(float amount) { exhaustion += amount; }
) > src\player\Player.cpp

rem ========== PlayerEffects.h ==========
(
echo #pragma once
echo #include "../effect/PotionEffect.h"
echo #include ^<functional^>
echo.
echo class PlayerEffects {
echo public:
echo     static void applyEffect(Player^& player, const PotionEffect^& effect);
echo     static void updateEffects(Player^& player, int deltaTicks);
echo };
) > src\player\PlayerEffects.h

echo Archivos de player generados correctamente.
pause