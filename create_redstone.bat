@echo off
setlocal enabledelayedexpansion

echo Creando archivos de redstone para CraftCPP...

if not exist src\redstone mkdir src\redstone

rem ========== RedstoneWire.h ==========
(
echo #pragma once
echo #include "../block/Block.h"
echo.
echo class RedstoneWireBlock : public Block {
echo public:
echo     RedstoneWireBlock(BlockID id, const BlockProperties^& props);
echo     bool onInteract(class Player^& player, int wx, int wy, int wz) override;
echo     void update(class World^& world, int x, int y, int z) override;
echo     int getPower(int x, int y, int z, const World^& world) const;
echo };
) > src\redstone\RedstoneWire.h

rem ========== RedstoneWire.cpp ==========
(
echo #include "RedstoneWire.h"
echo #include "../world/World.h"
echo #include "../block/BlockRegistry.h"
echo.
echo RedstoneWireBlock::RedstoneWireBlock(BlockID id, const BlockProperties^& props)
echo     : Block(id, props) {}
echo.
echo bool RedstoneWireBlock::onInteract(Player^& player, int wx, int wy, int wz) {
echo     return false;
echo }
echo.
echo int RedstoneWireBlock::getPower(int x, int y, int z, const World^& world) const {
echo     BlockID block = world.getBlock(x, y, z);
echo     if (block == getId()) return 15;
echo     // Check adjacent redstone sources
echo     for (int dx = -1; dx ^<= 1; ++dx)
echo         for (int dz = -1; dz ^<= 1; ++dz) {
echo             if (dx == 0 ^&^& dz == 0) continue;
echo             BlockID neighbor = world.getBlock(x + dx, y, z + dz);
echo             const Block* blk = getBlock(neighbor);
echo             if (blk ^&^& blk-^>isRedstoneSource()) return 15;
echo         }
echo     return 0;
echo }
echo.
echo void RedstoneWireBlock::update(World^& world, int x, int y, int z) {
echo     // Simplified update: notify neighbors of power change
echo     int power = getPower(x, y, z, world);
echo     for (int dx = -1; dx ^<= 1; ++dx)
echo         for (int dz = -1; dz ^<= 1; ++dz) {
echo             if (dx == 0 ^&^& dz == 0) continue;
echo             int nx = x + dx, nz = z + dz;
echo             BlockID neighbor = world.getBlock(nx, y, nz);
echo             if (neighbor == getId()) {
echo                 // recursively update neighbor wires (avoid infinite loops)
echo                 world.updateBlock(nx, y, nz);
echo             } else {
echo                 const Block* blk = getBlock(neighbor);
echo                 if (blk ^&^& blk-^>isRedstoneReceiver())
echo                     const_cast^<Block*^>(blk)-^>setPowered(world, nx, y, nz, power ^> 0);
echo             }
echo         }
echo }
) > src\redstone\RedstoneWire.cpp

rem ========== RedstoneNetwork.h ==========
(
echo #pragma once
echo #include ^<cstring^>
echo.
echo struct RedstoneNetwork {
echo     bool wires[16][256][16];
echo     int power[16][256][16];
echo     void clear();
echo     void propagate(int cx, int cz, int x, int y, int z, int signal);
echo };
) > src\redstone\RedstoneNetwork.h

echo Archivos de redstone generados correctamente.
pause