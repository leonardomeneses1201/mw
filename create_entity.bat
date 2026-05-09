@echo off
setlocal enabledelayedexpansion

echo Creando archivos de entity para CraftCPP...

if not exist src\entity mkdir src\entity

rem ========== Entity.h ==========
(
echo #pragma once
echo #include ^<glm/glm.hpp^>
echo #include ^<cstdint^>
echo.
echo class World;
echo.
echo enum class EntityType {
echo     ZOMBIE, SKELETON, CREEPER, SPIDER, ENDERMAN, PLAYER
echo };
echo.
echo class Entity {
echo public:
echo     Entity(EntityType type, World* world);
echo     virtual ~Entity() = default;
echo     virtual void update(int deltaTicks);
echo     virtual void damage(int amount);
echo     virtual void kill();
echo.
echo     glm::vec3 getPosition() const { return position; }
echo     void setPosition(const glm::vec3^& pos) { position = pos; }
echo     glm::vec3 getVelocity() const { return velocity; }
echo     void setVelocity(const glm::vec3^& vel) { velocity = vel; }
echo     bool isAlive() const { return health ^> 0; }
echo     int getHealth() const { return health; }
echo     EntityType getType() const { return type; }
echo     World* getWorld() const { return world; }
echo.
echo     void setBoundingBox(float w, float h) { width = w; height = h; }
echo     bool intersects(const glm::vec3^& otherPos, float otherW, float otherH) const;
echo protected:
echo     EntityType type;
echo     World* world;
echo     glm::vec3 position;
echo     glm::vec3 velocity;
echo     int health;
echo     int maxHealth;
echo     float width;
echo     float height;
echo     bool removeFlag;
echo };
) > src\entity\Entity.h

rem ========== Entity.cpp ==========
(
echo #include "Entity.h"
echo #include "world/World.h"
echo #include ^<cmath^>
echo.
echo Entity::Entity(EntityType t, World* w)
echo     : type(t), world(w), position(0), velocity(0), health(20), maxHealth(20),
echo       width(0.6f), height(1.8f), removeFlag(false) {}
echo.
echo void Entity::update(int deltaTicks) {
echo     float dt = deltaTicks / 1000.0f;
echo     velocity.y -= 9.8f * dt;
echo     position += velocity * dt;
echo     if (world) {
echo         int bx = (int)floor(position.x);
echo         int by = (int)floor(position.y);
echo         int bz = (int)floor(position.z);
echo         if (world-^>getBlock(bx, by, bz) != 0) {
echo             position -= velocity * dt;
echo             velocity.y = 0;
echo         }
echo     }
echo     if (position.y ^< -64) kill();
echo }
echo.
echo void Entity::damage(int amount) {
echo     health -= amount;
echo     if (health ^<= 0) kill();
echo }
echo.
echo void Entity::kill() {
echo     health = 0;
echo     removeFlag = true;
echo }
echo.
echo bool Entity::intersects(const glm::vec3^& otherPos, float otherW, float otherH) const {
echo     return (std::abs(position.x - otherPos.x) * 2 ^< width + otherW) ^&^&
echo            (std::abs(position.y - otherPos.y) * 2 ^< height + otherH) ^&^&
echo            (std::abs(position.z - otherPos.z) * 2 ^< width + otherW);
echo }
) > src\entity\Entity.cpp

rem ========== Mob.h ==========
(
echo #pragma once
echo #include "Entity.h"
echo.
echo class Mob : public Entity {
echo public:
echo     Mob(EntityType type, World* world);
echo     virtual void update(int deltaTicks) override;
echo     virtual void damage(int amount) override;
echo     void setTarget(Entity* target);
echo     Entity* getTarget() const { return target; }
echo     void setHostile(bool hostile) { isHostile = hostile; }
echo     bool isHostile() const { return isHostile; }
echo protected:
echo     Entity* target;
echo     bool isHostile;
echo     float attackRange;
echo     float attackCooldown;
echo     float attackTimer;
echo     float moveSpeed;
echo     virtual void attackEntity(Entity* victim);
echo     virtual void moveTowards(const glm::vec3^& dest, float dt);
echo };
) > src\entity\Mob.h

rem ========== Mob.cpp ==========
(
echo #include "Mob.h"
echo #include ^<cmath^>
echo.
echo Mob::Mob(EntityType type, World* world)
echo     : Entity(type, world), target(nullptr), isHostile(true),
echo       attackRange(1.5f), attackCooldown(20), attackTimer(0), moveSpeed(0.25f) {}
echo.
echo void Mob::update(int deltaTicks) {
echo     if (!isAlive()) return;
echo     if (attackTimer ^> 0) attackTimer -= deltaTicks;
echo     if (target ^&^& target-^>isAlive()) {
echo         glm::vec3 diff = target-^>getPosition() - position;
echo         float dist = glm::length(diff);
echo         if (dist ^< attackRange ^&^& attackTimer ^<= 0) {
echo             attackEntity(target);
echo             attackTimer = attackCooldown;
echo         } else if (dist ^< 16.0f) {
echo             moveTowards(target-^>getPosition(), deltaTicks);
echo         }
echo     } else {
echo         static float wanderDir = 0;
echo         wanderDir += ((rand() %% 100) - 50) * 0.01f;
echo         glm::vec3 dir(cos(wanderDir), 0, sin(wanderDir));
echo         moveTowards(position + dir, deltaTicks);
echo     }
echo     Entity::update(deltaTicks);
echo }
echo.
echo void Mob::damage(int amount) {
echo     Entity::damage(amount);
echo }
echo.
echo void Mob::moveTowards(const glm::vec3^& dest, float dt) {
echo     glm::vec3 dir = dest - position;
echo     dir.y = 0;
echo     if (glm::length(dir) ^> 0.01f) dir = glm::normalize(dir);
echo     velocity.x = dir.x * moveSpeed;
echo     velocity.z = dir.z * moveSpeed;
echo }
echo.
echo void Mob::attackEntity(Entity* victim) {
echo     victim-^>damage(3);
echo }
echo.
echo void Mob::setTarget(Entity* t) {
echo     target = t;
echo }
) > src\entity\Mob.cpp

rem ========== Pathfinder.h ==========
(
echo #pragma once
echo #include ^<glm/glm.hpp^>
echo #include ^<vector^>
echo.
echo class World;
echo.
echo class Pathfinder {
echo public:
echo     Pathfinder(World* world);
echo     std::vector^<glm::ivec3^> findPath(const glm::ivec3^& start, const glm::ivec3^& goal, int maxSteps = 200);
echo     bool isWalkable(int x, int y, int z) const;
echo private:
echo     World* world;
echo     struct Node {
echo         glm::ivec3 pos;
echo         float g, h;
echo         float f() const { return g + h; }
echo         Node* parent;
echo         bool operator^>(const Node^& other) const { return f() ^> other.f(); }
echo     };
echo     float heuristic(const glm::ivec3^& a, const glm::ivec3^& b) const;
echo     std::vector^<glm::ivec3^> reconstructPath(Node* node);
echo };
) > src\entity\Pathfinder.h

rem ========== Pathfinder.cpp ==========
(
echo #include "Pathfinder.h"
echo #include "world/World.h"
echo #include "block/BlockRegistry.h"
echo #include ^<queue^>
echo #include ^<unordered_map^>
echo #include ^<cmath^>
echo #include ^<algorithm^>
echo.
echo Pathfinder::Pathfinder(World* w) : world(w) {}
echo.
echo bool Pathfinder::isWalkable(int x, int y, int z) const {
echo     if (y ^< 0 ^|^| y ^>= 256) return false;
echo     BlockID block = world-^>getBlock(x, y, z);
echo     const Block* blk = getBlock(block);
echo     if (!blk) return false;
echo     BlockID below = world-^>getBlock(x, y-1, z);
echo     const Block* blkBelow = getBlock(below);
echo     bool hasGround = (blkBelow ^&^& blkBelow-^>isSolid());
echo     return !blk-^>isSolid() ^&^& hasGround;
echo }
echo.
echo float Pathfinder::heuristic(const glm::ivec3^& a, const glm::ivec3^& b) const {
echo     return std::abs(a.x - b.x) + std::abs(a.y - b.y) + std::abs(a.z - b.z);
echo }
echo.
echo std::vector^<glm::ivec3^> Pathfinder::reconstructPath(Node* node) {
echo     std::vector^<glm::ivec3^> path;
echo     while (node) {
echo         path.push_back(node-^>pos);
echo         node = node-^>parent;
echo     }
echo     std::reverse(path.begin(), path.end());
echo     return path;
echo }
echo.
echo std::vector^<glm::ivec3^> Pathfinder::findPath(const glm::ivec3^& start, const glm::ivec3^& goal, int maxSteps) {
echo     using NodePtr = Node*;
echo     auto cmp = [](NodePtr a, NodePtr b) { return a-^>f() ^> b-^>f(); };
echo     std::priority_queue^<NodePtr, std::vector^<NodePtr^>, decltype(cmp)^> openSet(cmp);
echo     std::unordered_map^<uint64_t, Node^> allNodes;
echo.
echo     auto key = [](int x, int y, int z) -^> uint64_t {
echo         return ((uint64_t)(x ^& 0xFFFF) ^<^< 32) ^| ((uint64_t)(y ^& 0xFF) ^<^< 24) ^| (uint64_t)(z ^& 0xFFFFFF);
echo     };
echo.
echo     Node startNode;
echo     startNode.pos = start;
echo     startNode.g = 0;
echo     startNode.h = heuristic(start, goal);
echo     startNode.parent = nullptr;
echo     allNodes[key(start.x, start.y, start.z)] = startNode;
echo     openSet.push(^&allNodes[key(start.x, start.y, start.z)]);
echo.
echo     std::vector^<glm::ivec3^> dirs;
echo     for (int dx = -1; dx ^<= 1; ++dx)
echo         for (int dy = -1; dy ^<= 1; ++dy)
echo             for (int dz = -1; dz ^<= 1; ++dz)
echo                 if (dx != 0 ^|^| dy != 0 ^|^| dz != 0)
echo                     dirs.emplace_back(dx, dy, dz);
echo.
echo     int steps = 0;
echo     while (!openSet.empty() ^&^& steps ^< maxSteps) {
echo         NodePtr current = openSet.top(); openSet.pop();
echo         if (current-^>pos == goal) return reconstructPath(current);
echo         for (const auto^& off : dirs) {
echo             glm::ivec3 next = current-^>pos + off;
echo             if (!isWalkable(next.x, next.y, next.z)) continue;
echo             float newG = current-^>g + 1.0f;
echo             uint64_t k = key(next.x, next.y, next.z);
echo             auto it = allNodes.find(k);
echo             if (it == allNodes.end()) {
echo                 Node newNode;
echo                 newNode.pos = next;
echo                 newNode.g = newG;
echo                 newNode.h = heuristic(next, goal);
echo                 newNode.parent = current;
echo                 allNodes[k] = newNode;
echo                 openSet.push(^&allNodes[k]);
echo             } else if (newG ^< it-^>second.g) {
echo                 it-^>second.g = newG;
echo                 it-^>second.parent = current;
echo                 openSet.push(^&it-^>second);
echo             }
echo         }
echo         steps++;
echo     }
echo     return {};
echo }
) > src\entity\Pathfinder.cpp

rem ========== Zombie.h ==========
(
echo #pragma once
echo #include "Mob.h"
echo.
echo class Zombie : public Mob {
echo public:
echo     Zombie(World* world);
echo     virtual void update(int deltaTicks) override;
echo     virtual void attackEntity(Entity* victim) override;
echo };
) > src\entity\Zombie.h

rem ========== Zombie.cpp ==========
(
echo #include "Zombie.h"
echo #include "world/World.h"
echo #include ^<cmath^>
echo.
echo Zombie::Zombie(World* world) : Mob(EntityType::ZOMBIE, world) {
echo     health = 20; maxHealth = 20; moveSpeed = 0.23f;
echo     attackRange = 1.5f; attackCooldown = 20;
echo }
echo.
echo void Zombie::update(int deltaTicks) {
echo     Mob::update(deltaTicks);
echo     if (world) {
echo         int y = (int)floor(position.y);
echo         if (y ^> 60 ^&^& world-^>getLightLevel(position) ^> 8) {
echo             damage(1);
echo         }
echo     }
echo }
echo.
echo void Zombie::attackEntity(Entity* victim) {
echo     victim-^>damage(3);
echo }
) > src\entity\Zombie.cpp

rem ========== Skeleton.h ==========
(
echo #pragma once
echo #include "Mob.h"
echo.
echo class Skeleton : public Mob {
echo public:
echo     Skeleton(World* world);
echo     virtual void update(int deltaTicks) override;
echo     virtual void attackEntity(Entity* victim) override;
echo };
) > src\entity\Skeleton.h

rem ========== Skeleton.cpp ==========
(
echo #include "Skeleton.h"
echo #include "world/World.h"
echo #include ^<cmath^>
echo.
echo Skeleton::Skeleton(World* world) : Mob(EntityType::SKELETON, world) {
echo     health = 20; maxHealth = 20; moveSpeed = 0.25f;
echo     attackRange = 15.0f; attackCooldown = 40;
echo }
echo.
echo void Skeleton::update(int deltaTicks) {
echo     Mob::update(deltaTicks);
echo     if (world) {
echo         int y = (int)floor(position.y);
echo         if (y ^> 60 ^&^& world-^>getLightLevel(position) ^> 8) {
echo             damage(1);
echo         }
echo     }
echo }
echo.
echo void Skeleton::attackEntity(Entity* victim) {
echo     victim-^>damage(2);
echo }
) > src\entity\Skeleton.cpp

rem ========== Creeper.h ==========
(
echo #pragma once
echo #include "Mob.h"
echo.
echo class Creeper : public Mob {
echo public:
echo     Creeper(World* world);
echo     virtual void update(int deltaTicks) override;
echo     virtual void damage(int amount) override;
echo private:
echo     int fuseTimer;
echo     bool primed;
echo };
) > src\entity\Creeper.h

rem ========== Creeper.cpp ==========
(
echo #include "Creeper.h"
echo.
echo Creeper::Creeper(World* world) : Mob(EntityType::CREEPER, world), fuseTimer(-1), primed(false) {
echo     health = 20; maxHealth = 20; moveSpeed = 0.25f;
echo     attackRange = 3.0f; attackCooldown = 0;
echo }
echo.
echo void Creeper::update(int deltaTicks) {
echo     if (primed) {
echo         fuseTimer -= deltaTicks;
echo         if (fuseTimer ^<= 0) kill();
echo     } else {
echo         Mob::update(deltaTicks);
echo         if (target ^&^& glm::distance(position, target-^>getPosition()) ^< 3.0f) {
echo             primed = true;
echo             fuseTimer = 30;
echo         }
echo     }
echo }
echo.
echo void Creeper::damage(int amount) {
echo     Mob::damage(amount);
echo     if (!primed ^&^& isAlive()) {
echo         primed = true;
echo         fuseTimer = 30;
echo     }
echo }
) > src\entity\Creeper.cpp

rem ========== Spider.h ==========
(
echo #pragma once
echo #include "Mob.h"
echo.
echo class Spider : public Mob {
echo public:
echo     Spider(World* world);
echo     virtual void update(int deltaTicks) override;
echo };
) > src\entity\Spider.h

rem ========== Spider.cpp ==========
(
echo #include "Spider.h"
echo.
echo Spider::Spider(World* world) : Mob(EntityType::SPIDER, world) {
echo     health = 16; maxHealth = 16; moveSpeed = 0.3f;
echo     attackRange = 1.5f; attackCooldown = 20;
echo }
echo.
echo void Spider::update(int deltaTicks) {
echo     Mob::update(deltaTicks);
echo     // Puede escalar paredes (simplificado)
echo }
) > src\entity\Spider.cpp

rem ========== Enderman.h ==========
(
echo #pragma once
echo #include "Mob.h"
echo.
echo class Enderman : public Mob {
echo public:
echo     Enderman(World* world);
echo     virtual void update(int deltaTicks) override;
echo     virtual void damage(int amount) override;
echo };
) > src\entity\Enderman.h

rem ========== Enderman.cpp ==========
(
echo #include "Enderman.h"
echo.
echo Enderman::Enderman(World* world) : Mob(EntityType::ENDERMAN, world) {
echo     health = 40; maxHealth = 40; moveSpeed = 0.3f;
echo     attackRange = 1.5f; attackCooldown = 20;
echo }
echo.
echo void Enderman::update(int deltaTicks) {
echo     Mob::update(deltaTicks);
echo }
echo.
echo void Enderman::damage(int amount) {
echo     Mob::damage(amount);
echo }
) > src\entity\Enderman.cpp

rem ========== Animal.h ==========
(
echo #pragma once
echo #include "Entity.h"
echo.
echo class Animal : public Entity {
echo public:
echo     Animal(EntityType type, World* world);
echo     virtual void update(int deltaTicks) override;
echo     void setBreeding(bool breeding);
echo private:
echo     bool isBreeding;
echo };
) > src\entity\Animal.h

rem ========== Animal.cpp ==========
(
echo #include "Animal.h"
echo.
echo Animal::Animal(EntityType type, World* world) : Entity(type, world), isBreeding(false) {}
echo.
echo void Animal::update(int deltaTicks) {
echo     Entity::update(deltaTicks);
echo     // Implementación básica de movimiento pasivo
echo }
echo.
echo void Animal::setBreeding(bool breeding) { isBreeding = breeding; }
) > src\entity\Animal.cpp

rem ========== SpawnManager.h ==========
(
echo #pragma once
echo #include "Entity.h"
echo #include ^<vector^>
echo #include ^<memory^>
echo.
echo class SpawnManager {
echo public:
echo     void update(World* world, const glm::vec3^& playerPos, int deltaTicks);
echo private:
echo     void trySpawnHostile(World* world, int x, int z, int y);
echo     void trySpawnPassive(World* world, int x, int z, int y);
echo     int spawnTimer = 0;
echo };
) > src\entity\SpawnManager.h

rem ========== SpawnManager.cpp ==========
(
echo #include "SpawnManager.h"
echo #include "Zombie.h"
echo #include "Skeleton.h"
echo #include "world/World.h"
echo #include "block/BlockRegistry.h"
echo #include ^<cstdlib^>
echo.
echo void SpawnManager::update(World* world, const glm::vec3^& playerPos, int deltaTicks) {
echo     spawnTimer += deltaTicks;
echo     if (spawnTimer ^< 200) return;
echo     spawnTimer = 0;
echo     int px = (int)playerPos.x, pz = (int)playerPos.z;
echo     for (int dx = -8; dx ^<= 8; ++dx) {
echo         for (int dz = -8; dz ^<= 8; ++dz) {
echo             int x = px + dx, z = pz + dz;
echo             int y = world-^>getHeight(x, z);
echo             if (world-^>getLightLevel(x, y, z) ^< 8 ^&^& (rand() %% 100) ^< 5) {
echo                 trySpawnHostile(world, x, z, y + 1);
echo             }
echo         }
echo     }
echo }
echo.
echo void SpawnManager::trySpawnHostile(World* world, int x, int z, int y) {
echo     int r = rand() %% 3;
echo     if (r == 0) world-^>addEntity(std::make_unique^<Zombie^>(world));
echo     else if (r == 1) world-^>addEntity(std::make_unique^<Skeleton^>(world));
echo     world-^>getLastEntity()-^>setPosition(glm::vec3(x + 0.5f, y, z + 0.5f));
echo }
) > src\entity\SpawnManager.cpp

rem ========== EntityManager.h ==========
(
echo #pragma once
echo #include "Entity.h"
echo #include ^<vector^>
echo #include ^<memory^>
echo.
echo class EntityManager {
echo public:
echo     void update(int deltaTicks);
echo     void addEntity(std::unique_ptr^<Entity^> entity);
echo     void removeDeadEntities();
echo     void clear();
echo     const std::vector^<std::unique_ptr^<Entity^>^>^& getEntities() const { return entities; }
echo     Entity* getNearestHostile(const glm::vec3^& pos, float radius, EntityType excludeType);
echo private:
echo     std::vector^<std::unique_ptr^<Entity^>^> entities;
echo };
) > src\entity\EntityManager.h

echo Archivos de entity generados correctamente.
pause