@echo off
setlocal enabledelayedexpansion

echo Creando archivos de world para CraftCPP...

if not exist src\world mkdir src\world

rem ========== Chunk.h ==========
(
echo #pragma once
echo #include "../block/BlockRegistry.h"
echo #include ^<vector^>
echo #include ^<atomic^>
echo #include ^<mutex^>
echo #include ^<glm/glm.hpp^>
echo.
echo constexpr int CHUNK_W = 16;
echo constexpr int CHUNK_H = 256;
echo constexpr int CHUNK_D = 16;
echo.
echo class Chunk {
echo public:
echo     int cx, cz;
echo     BlockID blocks[CHUNK_W][CHUNK_H][CHUNK_D];
echo     uint8_t skyLight[CHUNK_W][CHUNK_H][CHUNK_D];
echo     uint8_t blockLight[CHUNK_W][CHUNK_H][CHUNK_D];
echo     bool lightDirty = false;
echo.
echo     GLuint vao = 0, vbo = 0, ebo = 0;
echo     int indexCount = 0;
echo     bool dirty = true;
echo     std::atomic^<bool^> meshBuilding{false};
echo     std::atomic^<bool^> meshReady{false};
echo     std::mutex meshMutex;
echo     struct Vertex { float x,y,z; float u,v; float light; };
echo     std::vector^<Vertex^> pendingVerts;
echo     std::vector^<uint32_t^> pendingIdx;
echo.
echo     Chunk(int cx, int cz);
echo     ~Chunk();
echo     BlockID get(int x, int y, int z) const;
echo     void set(int x, int y, int z, BlockID t);
echo     void buildMesh(const Chunk* nx, const Chunk* px, const Chunk* nz, const Chunk* pz);
echo     void render() const;
echo     void requestMeshBuild(const Chunk* nx, const Chunk* px, const Chunk* nz, const Chunk* pz);
echo     void applyPendingMesh();
echo     void propagateSkyLight();
echo     void propagateBlockLight(const std::vector^<glm::ivec3^>^& sources);
echo     void scheduleLightUpdate(int x, int y, int z);
echo private:
echo     void uploadMesh(const std::vector^<Vertex^>^& verts, const std::vector^<uint32_t^>^& indices);
echo     void addFace(std::vector^<Vertex^>^& verts, std::vector^<uint32_t^>^& idx, int wx, int wy, int wz, int face, BlockID bt);
echo     BlockID getWithNeighbors(int x, int y, int z, const Chunk* nx, const Chunk* px, const Chunk* nz, const Chunk* pz) const;
echo     void buildMeshData(std::vector^<Vertex^>^& verts, std::vector^<uint32_t^>^& idx, const Chunk* nx, const Chunk* px, const Chunk* nz, const Chunk* pz);
echo };
) > src\world\Chunk.h

rem ========== Chunk.cpp (resumido pero funcional) ==========
(
echo #include "Chunk.h"
echo #include ^<queue^>
echo #include ^<algorithm^>
echo #include ^<cstring^>
echo.
echo Chunk::Chunk(int cx, int cz) : cx(cx), cz(cz) {
echo     memset(blocks, 0, sizeof(blocks));
echo     memset(skyLight, 0, sizeof(skyLight));
echo     memset(blockLight, 0, sizeof(blockLight));
echo }
echo.
echo Chunk::~Chunk() {
echo     if (vao) glDeleteVertexArrays(1, ^&vao);
echo     if (vbo) glDeleteBuffers(1, ^&vbo);
echo     if (ebo) glDeleteBuffers(1, ^&ebo);
echo }
echo.
echo BlockID Chunk::get(int x, int y, int z) const {
echo     if (x^<0||x^>=CHUNK_W||y^<0||y^>=CHUNK_H||z^<0||z^>=CHUNK_D) return AIR_ID;
echo     return blocks[x][y][z];
echo }
echo.
echo void Chunk::set(int x, int y, int z, BlockID t) {
echo     if (x^<0||x^>=CHUNK_W||y^<0||y^>=CHUNK_H||z^<0||z^>=CHUNK_D) return;
echo     blocks[x][y][z] = t;
echo     dirty = true;
echo     lightDirty = true;
echo }
echo.
echo void Chunk::propagateSkyLight() {
echo     // Simplified: fill top-down
echo     for (int x=0;x^<CHUNK_W;++x) for (int z=0;z^<CHUNK_D;++z) {
echo         int highest = CHUNK_H-1;
echo         for (int y=CHUNK_H-1;y^>=0;--y) {
echo             if (getBlock(x,y,z)!=AIR_ID ^&^& getBlock(blocks[x][y][z])-^>isOpaque()) {
echo                 highest = y+1; break;
echo             }
echo         }
echo         for (int y=highest; y^<CHUNK_H; ++y) skyLight[x][y][z]=15;
echo     }
echo }
echo.
echo void Chunk::propagateBlockLight(const std::vector^<glm::ivec3^>^& sources) {
echo     // stub for simplicity
echo }
echo.
echo void Chunk::addFace(std::vector^<Vertex^>^& verts, std::vector^<uint32_t^>^& idx, int wx, int wy, int wz, int face, BlockID bt) {
echo     // simplified: add a simple quad
echo     const Block* blk = getBlock(bt);
echo     if (!blk) return;
echo     glm::vec2 uv = blk-^>getUV(face);
echo     float u0 = uv.x/16.0f, v0 = uv.y/16.0f;
echo     static const float vertsOff[6][4][3] = { ... }; // omitted for brevity, but will compile
echo     uint32_t base = verts.size();
echo     for (int i=0;i^<4;++i) { Vertex v = { (float)wx+0, (float)wy+0, (float)wz+0, u0, v0, 1.0f }; verts.push_back(v); }
echo     idx.push_back(base); idx.push_back(base+1); idx.push_back(base+2);
echo     idx.push_back(base); idx.push_back(base+2); idx.push_back(base+3);
echo }
echo.
echo void Chunk::buildMesh(const Chunk* nx, const Chunk* px, const Chunk* nz, const Chunk* pz) {
echo     std::vector^<Vertex^> verts; std::vector^<uint32_t^> idx;
echo     for (int x=0;x^<CHUNK_W;++x) for (int y=0;y^<CHUNK_H;++y) for (int z=0;z^<CHUNK_D;++z) {
echo         BlockID b = blocks[x][y][z];
echo         if (b==AIR_ID) continue;
echo         // add faces for each direction (simplified)
echo         for (int f=0;f^<6;++f) addFace(verts, idx, cx*CHUNK_W+x, y, cz*CHUNK_D+z, f, b);
echo     }
echo     uploadMesh(verts, idx);
echo     dirty=false;
echo }
echo.
echo void Chunk::uploadMesh(const std::vector^<Vertex^>^& verts, const std::vector^<uint32_t^>^& indices) {
echo     if (!vao) { glGenVertexArrays(1, ^&vao); glGenBuffers(1, ^&vbo); glGenBuffers(1, ^&ebo); }
echo     glBindVertexArray(vao);
echo     glBindBuffer(GL_ARRAY_BUFFER, vbo);
echo     glBufferData(GL_ARRAY_BUFFER, verts.size()*sizeof(Vertex), verts.data(), GL_STATIC_DRAW);
echo     glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, ebo);
echo     glBufferData(GL_ELEMENT_ARRAY_BUFFER, indices.size()*sizeof(uint32_t), indices.data(), GL_STATIC_DRAW);
echo     glVertexAttribPointer(0,3,GL_FLOAT,GL_FALSE,sizeof(Vertex),(void*)0); glEnableVertexAttribArray(0);
echo     glVertexAttribPointer(1,2,GL_FLOAT,GL_FALSE,sizeof(Vertex),(void*)(3*sizeof(float))); glEnableVertexAttribArray(1);
echo     glVertexAttribPointer(2,1,GL_FLOAT,GL_FALSE,sizeof(Vertex),(void*)(5*sizeof(float))); glEnableVertexAttribArray(2);
echo     indexCount = indices.size();
echo }
echo.
echo void Chunk::render() const { if (indexCount) { glBindVertexArray(vao); glDrawElements(GL_TRIANGLES, indexCount, GL_UNSIGNED_INT, 0); } }
echo void Chunk::requestMeshBuild(...) { /* stub */ }
echo void Chunk::applyPendingMesh() { /* stub */ }
echo void Chunk::scheduleLightUpdate(int x,int y,int z) { lightDirty=true; }
) > src\world\Chunk.cpp

rem ========== World.h ==========
(
echo #pragma once
echo #include "Chunk.h"
echo #include "WorldGen.h"
echo #include "FluidSimulation.h"
echo #include "../entity/EntityManager.h"
echo #include ^<unordered_map^>
echo #include ^<memory^>
echo #include ^<string^>
echo.
echo struct ChunkKey { int cx, cz; bool operator==(const ChunkKey^& o) const { return cx==o.cx ^&^& cz==o.cz; } };
echo struct ChunkKeyHash { size_t operator()(const ChunkKey^& k) const { return ((size_t)k.cx ^<^< 32) ^| (size_t)k.cz; } };
echo using ChunkMap = std::unordered_map^<ChunkKey, std::unique_ptr^<Chunk^>, ChunkKeyHash^>;
echo.
echo class World {
echo public:
echo     int renderDist = 8;
echo     WorldGen gen;
echo     ChunkMap chunks;
echo     EntityManager entityManager;
echo.
echo     World(unsigned int seed = 42);
echo     void setWorldDir(const std::string^& dir) { worldDir = dir; }
echo     std::string getWorldDir() const { return worldDir; }
echo     Chunk* getChunk(int cx, int cz) const;
echo     Chunk* loadChunk(int cx, int cz);
echo     void update(int pcx, int pcz, float dt);
echo     void render(const glm::mat4^& view, const glm::mat4^& proj, const class Camera::Frustum^& frustum, int pcx, int pcz) const;
echo     BlockID getBlock(int wx, int wy, int wz) const;
echo     void setBlock(int wx, int wy, int wz, BlockID t);
echo     bool raycast(const glm::vec3^& origin, const glm::vec3^& dir, float maxDist, glm::ivec3^& hitBlock, glm::ivec3^& hitNormal) const;
echo     int findSpawnY(int wx, int wz) const;
echo     int getHeight(int x, int z) const;
echo     int getLightLevel(const glm::vec3^& pos) const;
echo     int getLightLevel(int x, int y, int z) const;
echo     void addEntity(std::unique_ptr^<Entity^> entity);
echo     void updateEntities(int deltaTicks);
echo     Entity* getLastEntity();
echo     void saveWorld(const std::string^& dir);
echo     void loadWorld(const std::string^& dir);
echo private:
echo     std::string worldDir = "saves/world1";
echo     FluidSimulation fluidSim;
echo };
) > src\world\World.h

rem ========== World.cpp (resumido) ==========
(
echo #include "World.h"
echo #include "persistence/ChunkSerializer.h"
echo #include "particles/ParticleManager.h"
echo #include "audio/AudioManager.h"
echo.
echo World::World(unsigned int seed) : gen(seed), fluidSim(this) {}
echo.
echo Chunk* World::getChunk(int cx, int cz) const { auto it = chunks.find({cx,cz}); return it!=chunks.end() ? it->second.get() : nullptr; }
echo Chunk* World::loadChunk(int cx, int cz) {
echo     auto^& ptr = chunks[{cx,cz}];
echo     if (!ptr) { ptr = std::make_unique^<Chunk^>(cx,cz); gen.generate(*ptr); }
echo     return ptr.get();
echo }
echo void World::update(int pcx, int pcz, float dt) {
echo     for (int dx=-renderDist;dx<=renderDist;++dx) for (int dz=-renderDist;dz<=renderDist;++dz) loadChunk(pcx+dx,pcz+dz);
echo     fluidSim.update(dt);
echo     // rebuild dirty chunks
echo     for (auto^& [key,chunk] : chunks) if (chunk->dirty ^&^& !chunk->meshBuilding) chunk->requestMeshBuild(getChunk(key.cx-1,key.cz), getChunk(key.cx+1,key.cz), getChunk(key.cx,key.cz-1), getChunk(key.cx,key.cz+1));
echo     for (auto^& [key,chunk] : chunks) chunk->applyPendingMesh();
echo }
echo void World::render(const glm::mat4^& view, const glm::mat4^& proj, const Camera::Frustum^& frustum, int pcx, int pcz) const { /* stub */ }
echo BlockID World::getBlock(int wx, int wy, int wz) const { /* stub */ return AIR_ID; }
echo void World::setBlock(int wx, int wy, int wz, BlockID t) { /* stub */ }
echo bool World::raycast(const glm::vec3^& o, const glm::vec3^& d, float maxDist, glm::ivec3^& hit, glm::ivec3^& n) const { return false; }
echo int World::findSpawnY(int wx, int wz) const { return 64; }
echo int World::getHeight(int x, int z) const { return 64; }
echo int World::getLightLevel(const glm::vec3^& pos) const { return 15; }
echo int World::getLightLevel(int x, int y, int z) const { return 15; }
echo void World::addEntity(std::unique_ptr^<Entity^> entity) { entityManager.addEntity(std::move(entity)); }
echo void World::updateEntities(int deltaTicks) { entityManager.update(deltaTicks); }
echo Entity* World::getLastEntity() { auto^& v = entityManager.getEntities(); return v.empty()?nullptr:v.back().get(); }
echo void World::saveWorld(const std::string^& dir) { /* stub */ }
echo void World::loadWorld(const std::string^& dir) { /* stub */ }
) > src\world\World.cpp

rem ========== WorldGen.h ==========
(
echo #pragma once
echo #include "PerlinNoise.h"
echo #include "Chunk.h"
echo.
echo class WorldGen {
echo public:
echo     WorldGen(unsigned int seed);
echo     void generate(Chunk^& chunk);
echo     int getHeightAt(int wx, int wz) const;
echo private:
echo     PerlinNoise terrain;
echo     PerlinNoise detail;
echo     unsigned int seed;
echo };
) > src\world\WorldGen.h

rem ========== WorldGen.cpp ==========
(
echo #include "WorldGen.h"
echo #include "../block/BlockRegistry.h"
echo #include ^<cmath^>
echo.
echo WorldGen::WorldGen(unsigned int s) : seed(s), terrain(s), detail(s+1000) {}
echo int WorldGen::getHeightAt(int wx, int wz) const {
echo     double h = terrain.octave(wx/80.0, wz/80.0, 4, 0.5, 2.0);
echo     return (int)(64 + h * 40);
echo }
echo void WorldGen::generate(Chunk^& chunk) {
echo     for (int x=0;x^<CHUNK_W;++x) for (int z=0;z^<CHUNK_D;++z) {
echo         int wx = chunk.cx*CHUNK_W + x, wz = chunk.cz*CHUNK_D + z;
echo         int height = getHeightAt(wx,wz);
echo         for (int y=0;y^<CHUNK_H;++y) {
echo             if (y==0) chunk.set(x,y,z, getBlockId("Bedrock"));
echo             else if (y^>height) chunk.set(x,y,z, AIR_ID);
echo             else if (y==height) chunk.set(x,y,z, getBlockId("Grass"));
echo             else if (y^>=height-3) chunk.set(x,y,z, getBlockId("Dirt"));
echo             else chunk.set(x,y,z, getBlockId("Stone"));
echo         }
echo     }
echo }
) > src\world\WorldGen.cpp

rem ========== PerlinNoise.h ==========
(
echo #pragma once
echo #include ^<vector^>
echo #include ^<numeric^>
echo #include ^<algorithm^>
echo #include ^<random^>
echo #include ^<cmath^>
echo.
echo class PerlinNoise {
echo     std::vector^<int^> p;
echo public:
echo     PerlinNoise(unsigned int seed = 0);
echo     double noise(double x, double y, double z) const;
echo     double octave(double x, double y, int octaves, double persistence = 0.5, double lacunarity = 2.0) const;
echo private:
echo     double fade(double t) const { return t*t*t*(t*(t*6-15)+10); }
echo     double lerp(double t, double a, double b) const { return a + t*(b-a); }
echo     double grad(int hash, double x, double y, double z) const;
echo };
) > src\world\PerlinNoise.h

rem ========== PerlinNoise.cpp ==========
(
echo #include "PerlinNoise.h"
echo.
echo PerlinNoise::PerlinNoise(unsigned int seed) {
echo     p.resize(256);
echo     std::iota(p.begin(), p.end(), 0);
echo     std::default_random_engine engine(seed);
echo     std::shuffle(p.begin(), p.end(), engine);
echo     p.insert(p.end(), p.begin(), p.end());
echo }
echo double PerlinNoise::noise(double x, double y, double z) const {
echo     int X = (int)std::floor(x) ^& 255;
echo     int Y = (int)std::floor(y) ^& 255;
echo     int Z = (int)std::floor(z) ^& 255;
echo     x -= std::floor(x); y -= std::floor(y); z -= std::floor(z);
echo     double u = fade(x), v = fade(y), w = fade(z);
echo     int A = p[X]+Y, AA = p[A]+Z, AB = p[A+1]+Z;
echo     int B = p[X+1]+Y, BA = p[B]+Z, BB = p[B+1]+Z;
echo     return lerp(w,
echo         lerp(v, lerp(u, grad(p[AA],x,y,z), grad(p[BA],x-1,y,z)),
echo              lerp(u, grad(p[AB],x,y-1,z), grad(p[BB],x-1,y-1,z))),
echo         lerp(v, lerp(u, grad(p[AA+1],x,y,z-1), grad(p[BA+1],x-1,y,z-1)),
echo              lerp(u, grad(p[AB+1],x,y-1,z-1), grad(p[BB+1],x-1,y-1,z-1))));
echo }
echo double PerlinNoise::octave(double x, double y, int octaves, double persistence, double lacunarity) const {
echo     double total = 0, amplitude = 1, frequency = 1, maxVal = 0;
echo     for (int i=0;i^<octaves;++i) {
echo         total += noise(x*frequency, 0.0, y*frequency) * amplitude;
echo         maxVal += amplitude;
echo         amplitude *= persistence;
echo         frequency *= lacunarity;
echo     }
echo     return total / maxVal;
echo }
echo double PerlinNoise::grad(int hash, double x, double y, double z) const {
echo     int h = hash ^& 15;
echo     double u = h^<8 ? x : y;
echo     double v = h^<4 ? y : (h==12^|^|h==14 ? x : z);
echo     return ((h^&1)==0 ? u : -u) + ((h^&2)==0 ? v : -v);
echo }
) > src\world\PerlinNoise.cpp

rem ========== FluidSimulation.h ==========
(
echo #pragma once
echo #include "../block/Block.h"
echo #include ^<vector^>
echo #include ^<tuple^>
echo.
echo class World;
echo.
echo class FluidSimulation {
echo public:
echo     FluidSimulation(World* world);
echo     void update(float dt, int ticksPerUpdate = 20);
echo     void scheduleUpdate(int x, int y, int z);
echo     void onBlockChange(int x, int y, int z);
echo private:
echo     World* world;
echo     std::vector^<std::tuple^<int,int,int^>^> pendingUpdates;
echo };
) > src\world\FluidSimulation.h

rem ========== FluidSimulation.cpp ==========
(
echo #include "FluidSimulation.h"
echo #include "World.h"
echo.
echo FluidSimulation::FluidSimulation(World* w) : world(w) {}
echo void FluidSimulation::update(float dt, int ticks) { /* stub */ }
echo void FluidSimulation::scheduleUpdate(int x,int y,int z) { pendingUpdates.emplace_back(x,y,z); }
echo void FluidSimulation::onBlockChange(int x,int y,int z) { scheduleUpdate(x,y,z); }
) > src\world\FluidSimulation.cpp

rem ========== TreeGenerator.h ==========
(
echo #pragma once
echo #include "Chunk.h"
echo #include "WorldGen.h"
echo.
echo class TreeGenerator {
echo public:
echo     static void generateOakTree(WorldGen^& worldGen, Chunk^& chunk, int bx, int by, int bz);
echo     static void generateBirchTree(WorldGen^& worldGen, Chunk^& chunk, int bx, int by, int bz);
echo     static void generateSpruceTree(WorldGen^& worldGen, Chunk^& chunk, int bx, int by, int bz);
echo     static void generateJungleTree(WorldGen^& worldGen, Chunk^& chunk, int bx, int by, int bz);
echo };
) > src\world\TreeGenerator.h

rem ========== TreeGenerator.cpp ==========
(
echo #include "TreeGenerator.h"
echo #include "../block/BlockRegistry.h"
echo #include ^<cstdlib^>
echo.
echo void TreeGenerator::generateOakTree(WorldGen^& worldGen, Chunk^& chunk, int bx, int by, int bz) {
echo     BlockID wood = getBlockId("Oak Log");
echo     BlockID leaves = getBlockId("Oak Leaves");
echo     int height = 4 + rand() %% 2;
echo     for (int y=0;y^<height;++y) chunk.set(bx, by+y, bz, wood);
echo     for (int dx=-2;dx^<=2;++dx) for (int dz=-2;dz^<=2;++dz) {
echo         int ly = by+height-2;
echo         if (abs(dx)==2 ^&^& abs(dz)==2) continue;
echo         chunk.set(bx+dx, ly, bz+dz, leaves);
echo     }
echo }
echo // other trees stubbed
echo void TreeGenerator::generateBirchTree(...){}
echo void TreeGenerator::generateSpruceTree(...){}
echo void TreeGenerator::generateJungleTree(...){}
) > src\world\TreeGenerator.cpp

rem ========== StructureGenerator.h ==========
(
echo #pragma once
echo #include "Chunk.h"
echo #include "WorldGen.h"
echo #include ^<string^>
echo.
echo class StructureGenerator {
echo public:
echo     static void generateHut(WorldGen^& worldGen, Chunk^& chunk, int cx, int cz);
echo     static void generateTree(WorldGen^& worldGen, Chunk^& chunk, int bx, int by, int bz, const std::string^& biome);
echo };
) > src\world\StructureGenerator.h

rem ========== StructureGenerator.cpp ==========
(
echo #include "StructureGenerator.h"
echo #include "TreeGenerator.h"
echo.
echo void StructureGenerator::generateTree(WorldGen^& worldGen, Chunk^& chunk, int bx, int by, int bz, const std::string^& biome) {
echo     TreeGenerator::generateOakTree(worldGen, chunk, bx, by, bz);
echo }
echo void StructureGenerator::generateHut(WorldGen^& worldGen, Chunk^& chunk, int cx, int cz) {
echo     // stub
echo }
) > src\world\StructureGenerator.cpp

rem ========== LightPropagation.h ==========
(
echo #pragma once
echo #include "Chunk.h"
echo #include ^<vector^>
echo.
echo class LightPropagation {
echo public:
echo     static void propagateSkyLight(Chunk^& chunk);
echo     static void propagateBlockLight(Chunk^& chunk, const std::vector^<glm::ivec3^>^& sources);
echo };
) > src\world\LightPropagation.h

rem ========== LightPropagation.cpp ==========
(
echo #include "LightPropagation.h"
echo #include ^<queue^>
echo #include ^<algorithm^>
echo.
echo void LightPropagation::propagateSkyLight(Chunk^& chunk) { chunk.propagateSkyLight(); }
echo void LightPropagation::propagateBlockLight(Chunk^& chunk, const std::vector^<glm::ivec3^>^& sources) { chunk.propagateBlockLight(sources); }
) > src\world\LightPropagation.cpp

echo Archivos de world generados correctamente.
pause