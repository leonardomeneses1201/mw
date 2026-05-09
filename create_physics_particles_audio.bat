@echo off
setlocal enabledelayedexpansion

echo Creando archivos de physics, particles y audio para CraftCPP...

if not exist src\physics mkdir src\physics
if not exist src\particles mkdir src\particles
if not exist src\audio mkdir src\audio

rem ========== PHYSICS ==========

rem ----- PhysicsEngine.h -----
(
echo #pragma once
echo #include ^<glm/glm.hpp^>
echo #include "../world/World.h"
echo.
echo class PhysicsEngine {
echo public:
echo     static void updateEntity(Entity^& entity, World^& world, float dt);
echo     static bool checkCollision(const glm::vec3^& pos, const glm::vec3^& size, const World^& world);
echo };
) > src\physics\PhysicsEngine.h

rem ----- PhysicsEngine.cpp -----
(
echo #include "PhysicsEngine.h"
echo #include "../entity/Entity.h"
echo #include "../block/BlockRegistry.h"
echo #include ^<cmath^>
echo.
echo void PhysicsEngine::updateEntity(Entity^& entity, World^& world, float dt) {
echo     // gravity
echo     glm::vec3 vel = entity.getVelocity();
echo     vel.y -= 9.8f * dt;
echo     glm::vec3 newPos = entity.getPosition() + vel * dt;
echo     // simple ground collision
echo     int bx = (int)floor(newPos.x);
echo     int by = (int)floor(newPos.y - 0.1f);
echo     int bz = (int)floor(newPos.z);
echo     if (world.getBlock(bx, by, bz) != AIR_ID) {
echo         newPos.y = by + 1.1f;
echo         vel.y = 0;
echo     }
echo     entity.setPosition(newPos);
echo     entity.setVelocity(vel);
echo }
echo.
echo bool PhysicsEngine::checkCollision(const glm::vec3^& pos, const glm::vec3^& size, const World^& world) {
echo     int minX = (int)floor(pos.x - size.x/2);
echo     int maxX = (int)floor(pos.x + size.x/2);
echo     int minY = (int)floor(pos.y);
echo     int maxY = (int)floor(pos.y + size.y);
echo     int minZ = (int)floor(pos.z - size.z/2);
echo     int maxZ = (int)floor(pos.z + size.z/2);
echo     for (int x = minX; x ^<= maxX; ++x)
echo         for (int y = minY; y ^<= maxY; ++y)
echo             for (int z = minZ; z ^<= maxZ; ++z)
echo                 if (world.getBlock(x, y, z) != AIR_ID)
echo                     return true;
echo     return false;
echo }
) > src\physics\PhysicsEngine.cpp

rem ----- Collision.h -----
(
echo #pragma once
echo #include ^<glm/glm.hpp^>
echo.
echo class Collision {
echo public:
echo     static bool aabbIntersect(const glm::vec3^& minA, const glm::vec3^& maxA, const glm::vec3^& minB, const glm::vec3^& maxB);
echo     static glm::vec3 resolveCollision(const glm::vec3^& pos, const glm::vec3^& size, const glm::vec3^& vel, const class World^& world);
echo };
) > src\physics\Collision.h

rem ----- Collision.cpp -----
(
echo #include "Collision.h"
echo #include "../world/World.h"
echo #include "../block/BlockRegistry.h"
echo #include ^<algorithm^>
echo.
echo bool Collision::aabbIntersect(const glm::vec3^& minA, const glm::vec3^& maxA, const glm::vec3^& minB, const glm::vec3^& maxB) {
echo     return (minA.x ^<= maxB.x ^&^& maxA.x ^>= minB.x) ^&^&
echo            (minA.y ^<= maxB.y ^&^& maxA.y ^>= minB.y) ^&^&
echo            (minA.z ^<= maxB.z ^&^& maxA.z ^>= minB.z);
echo }
echo.
echo glm::vec3 Collision::resolveCollision(const glm::vec3^& pos, const glm::vec3^& size, const glm::vec3^& vel, const World^& world) {
echo     // stub
echo     return vel;
echo }
) > src\physics\Collision.cpp

echo Archivos de physics generados.

rem ========== PARTICLES ==========

rem ----- Particle.h -----
(
echo #pragma once
echo #include ^<glm/glm.hpp^>
echo #include ^<cstdint^>
echo.
echo enum class ParticleType {
echo     BLOCK_BREAK, SMOKE, FLAME, WATER_SPLASH, ENCHANT_SPARKLE
echo };
echo.
echo struct Particle {
echo     ParticleType type;
echo     glm::vec3 position;
echo     glm::vec3 velocity;
echo     float life;
echo     float maxLife;
echo     float size;
echo     uint32_t color;
echo     int textureIndex;
echo     bool active;
echo     Particle() : active(false) {}
echo     Particle(ParticleType t, const glm::vec3^& pos, const glm::vec3^& vel, float lifeTime, float sz = 0.1f, uint32_t col = 0xFFFFFFFF);
echo };
) > src\particles\Particle.h

rem ----- ParticleManager.h -----
(
echo #pragma once
echo #include "Particle.h"
echo #include ^<vector^>
echo #include ^<glm/glm.hpp^>
echo.
echo class ParticleManager {
echo public:
echo     static ParticleManager^& get();
echo     void update(float dt);
echo     void render(const glm::mat4^& view, const glm::mat4^& proj);
echo     void spawnBlockBreak(const glm::vec3^& pos, uint32_t blockColor);
echo     void spawnSmoke(const glm::vec3^& pos, float intensity = 1.0f);
echo     void spawnFlame(const glm::vec3^& pos);
echo     void clear();
echo private:
echo     ParticleManager() = default;
echo     std::vector^<Particle^> particles;
echo     GLuint particleVAO, particleVBO;
echo     void initBuffers();
echo     void updateParticleMesh(const Particle^& p, std::vector^<float^>^& vertices);
echo     uint32_t getParticleColor(ParticleType type, float lifeFactor);
echo };
) > src\particles\ParticleManager.h

rem ----- ParticleManager.cpp -----
(
echo #include "ParticleManager.h"
echo #include ^<GL/glew.h^>
echo #include ^<glm/gtc/matrix_transform.hpp^>
echo #include ^<cstdlib^>
echo #include ^<algorithm^>
echo.
echo ParticleManager^& ParticleManager::get() { static ParticleManager instance; return instance; }
echo.
echo void ParticleManager::initBuffers() {
echo     glGenVertexArrays(1, ^&particleVAO);
echo     glGenBuffers(1, ^&particleVBO);
echo     glBindVertexArray(particleVAO);
echo     glBindBuffer(GL_ARRAY_BUFFER, particleVBO);
echo     glBufferData(GL_ARRAY_BUFFER, 0, nullptr, GL_DYNAMIC_DRAW);
echo     glVertexAttribPointer(0, 3, GL_FLOAT, GL_FALSE, 8 * sizeof(float), (void*)0);
echo     glEnableVertexAttribArray(0);
echo     glVertexAttribPointer(1, 2, GL_FLOAT, GL_FALSE, 8 * sizeof(float), (void*)(3 * sizeof(float)));
echo     glEnableVertexAttribArray(1);
echo     glVertexAttribPointer(2, 4, GL_UNSIGNED_BYTE, GL_TRUE, 8 * sizeof(float), (void*)(5 * sizeof(float)));
echo     glEnableVertexAttribArray(2);
echo     glBindVertexArray(0);
echo }
echo.
echo void ParticleManager::spawnBlockBreak(const glm::vec3^& pos, uint32_t blockColor) {
echo     for (int i = 0; i ^< 8; ++i) {
echo         glm::vec3 vel(((rand() %% 100) - 50) * 0.02f,
echo                       ((rand() %% 100) + 20) * 0.03f,
echo                       ((rand() %% 100) - 50) * 0.02f);
echo         float life = 0.5f + (rand() %% 100) * 0.005f;
echo         particles.emplace_back(ParticleType::BLOCK_BREAK, pos, vel, life, 0.08f, blockColor);
echo     }
echo }
echo.
echo void ParticleManager::spawnSmoke(const glm::vec3^& pos, float intensity) {
echo     int count = 3 + (int)(intensity * 5);
echo     for (int i = 0; i ^< count; ++i) {
echo         glm::vec3 vel(((rand() %% 100) - 50) * 0.01f, (rand() %% 100) * 0.02f, ((rand() %% 100) - 50) * 0.01f);
echo         float life = 1.0f + (rand() %% 100) * 0.01f;
echo         particles.emplace_back(ParticleType::SMOKE, pos, vel, life, 0.12f, 0xAAAAAAAA);
echo     }
echo }
echo.
echo void ParticleManager::spawnFlame(const glm::vec3^& pos) {
echo     glm::vec3 vel(0, ((rand() %% 50) + 20) * 0.01f, 0);
echo     particles.emplace_back(ParticleType::FLAME, pos, vel, 0.8f, 0.05f, 0xFFAA3300);
echo }
echo.
echo void ParticleManager::update(float dt) {
echo     for (auto it = particles.begin(); it != particles.end(); ) {
echo         it-^>life -= dt;
echo         if (it-^>life ^<= 0.0f) { it = particles.erase(it); continue; }
echo         it-^>position += it-^>velocity * dt;
echo         it-^>velocity.y -= 2.0f * dt;
echo         ++it;
echo     }
echo }
echo.
echo void ParticleManager::render(const glm::mat4^& view, const glm::mat4^& proj) { /* stub */ }
echo void ParticleManager::clear() { particles.clear(); }
echo uint32_t ParticleManager::getParticleColor(ParticleType type, float lifeFactor) { return 0xFFFFFFFF; }
echo void ParticleManager::updateParticleMesh(const Particle^& p, std::vector^<float^>^& vertices) {}
) > src\particles\ParticleManager.cpp

rem ----- ParticleShader.h -----
(
echo #pragma once
echo #include "../Shader.h"
echo.
echo inline const char* PARTICLE_VERT = R"glsl(
echo #version 330 core
echo layout(location = 0) in vec3 aPos;
echo layout(location = 1) in vec2 aUV;
echo layout(location = 2) in vec4 aColor;
echo uniform mat4 uMVP;
echo out vec2 vUV;
echo out vec4 vColor;
echo void main() {
echo     gl_Position = uMVP * vec4(aPos, 1.0);
echo     vUV = aUV;
echo     vColor = aColor;
echo }
echo )glsl";
echo.
echo inline const char* PARTICLE_FRAG = R"glsl(
echo #version 330 core
echo in vec2 vUV;
echo in vec4 vColor;
echo out vec4 FragColor;
echo void main() {
echo     FragColor = vColor;
echo }
echo )glsl";
) > src\particles\ParticleShader.h

echo Archivos de particles generados.

rem ========== AUDIO ==========

rem ----- AudioManager.h -----
(
echo #pragma once
echo #include ^<string^>
echo #include ^<unordered_map^>
echo #include ^<AL/al.h^>
echo #include ^<AL/alc.h^>
echo.
echo class AudioManager {
echo public:
echo     static AudioManager^& get();
echo     bool init();
echo     void shutdown();
echo     void playSound(const std::string^& name, float volume = 1.0f, float pitch = 1.0f, bool loop = false);
echo     void playSound3D(const std::string^& name, float x, float y, float z, float volume = 1.0f, float pitch = 1.0f);
echo     void setListenerPosition(float x, float y, float z, float velX = 0, float velY = 0, float velZ = 0);
echo     void update();
echo private:
echo     AudioManager() = default;
echo     ALCdevice* device;
echo     ALCcontext* context;
echo     struct SoundData { ALuint buffer; int refCount; };
echo     std::unordered_map^<std::string, SoundData^> sounds;
echo     bool loadSound(const std::string^& name, const std::string^& filepath);
echo };
) > src\audio\AudioManager.h

rem ----- AudioManager.cpp -----
(
echo #include "AudioManager.h"
echo #include ^<sndfile.h^>
echo #include ^<vector^>
echo #include ^<iostream^>
echo.
echo AudioManager^& AudioManager::get() { static AudioManager instance; return instance; }
echo bool AudioManager::init() { /* stub */ return true; }
echo void AudioManager::shutdown() {}
echo void AudioManager::playSound(const std::string^& name, float vol, float pitch, bool loop) {}
echo void AudioManager::playSound3D(const std::string^& name, float x, float y, float z, float vol, float pitch) {}
echo void AudioManager::setListenerPosition(float x, float y, float z, float vx, float vy, float vz) {}
echo void AudioManager::update() {}
echo bool AudioManager::loadSound(const std::string^& name, const std::string^& filepath) { return false; }
) > src\audio\AudioManager.cpp

rem ----- SoundEvent.h -----
(
echo #pragma once
echo #include ^<string^>
echo.
echo enum class SoundEvent {
echo     BLOCK_BREAK, BLOCK_PLACE, BLOCK_STEP,
echo     ENTITY_HURT, ENTITY_DEATH,
echo     UI_CLICK, CRAFTING, FURNACE_SMELT,
echo     PLAYER_JUMP, PLAYER_DAMAGE
echo };
echo.
echo struct SoundDefinition {
echo     SoundEvent event;
echo     std::string filename;
echo     float volume;
echo     float pitchVariation;
echo     bool loop;
echo };
) > src\audio\SoundEvent.h

rem ----- MusicPlayer.h -----
(
echo #pragma once
echo #include ^<string^>
echo #include ^<vector^>
echo.
echo class MusicPlayer {
echo public:
echo     static MusicPlayer^& get();
echo     void play(const std::string^& track);
echo     void stop();
echo     void setVolume(float vol);
echo     void update(float dt);
echo     void playBiomeMusic(const std::string^& biomeName);
echo private:
echo     MusicPlayer() = default;
echo     std::string currentTrack;
echo     float volume;
echo     float trackTimer;
echo     std::vector^<std::string^> overworldTracks;
echo };
) > src\audio\MusicPlayer.h

rem ----- MusicPlayer.cpp -----
(
echo #include "MusicPlayer.h"
echo #include ^<cstdlib^>
echo.
echo MusicPlayer^& MusicPlayer::get() { static MusicPlayer instance; return instance; }
echo void MusicPlayer::playBiomeMusic(const std::string^& biomeName) {
echo     if (overworldTracks.empty()) overworldTracks = {"music_overworld_1"};
echo     play(overworldTracks[0]);
echo }
echo void MusicPlayer::play(const std::string^& track) { currentTrack = track; trackTimer = 0; }
echo void MusicPlayer::stop() { currentTrack.clear(); }
echo void MusicPlayer::setVolume(float vol) { volume = vol; }
echo void MusicPlayer::update(float dt) { if (!currentTrack.empty()) trackTimer += dt; }
) > src\audio\MusicPlayer.cpp

echo Archivos de audio generados.

echo.
echo Todos los archivos de physics, particles y audio se han creado correctamente.
pause