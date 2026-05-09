@echo off
setlocal enabledelayedexpansion

echo Creando archivos de network y utils para CraftCPP...

if not exist src\network mkdir src\network
if not exist src\utils mkdir src\utils

rem ========== NETWORK ==========

rem ----- Server.h -----
(
echo #pragma once
echo #include ^<string^>
echo #include ^<vector^>
echo #include ^<thread^>
echo.
echo class Server {
echo public:
echo     bool start(int port);
echo     void stop();
echo     void update();
echo     bool isRunning() const { return running; }
echo private:
echo     bool running = false;
echo     std::thread serverThread;
echo };
) > src\network\Server.h

rem ----- Server.cpp -----
(
echo #include "Server.h"
echo.
echo bool Server::start(int port) { running = true; return true; }
echo void Server::stop() { running = false; }
echo void Server::update() { }
) > src\network\Server.cpp

rem ----- Client.h -----
(
echo #pragma once
echo #include ^<string^>
echo.
echo class Client {
echo public:
echo     bool connect(const std::string^& address, int port);
echo     void disconnect();
echo     void update();
echo     bool isConnected() const { return connected; }
echo private:
echo     bool connected = false;
echo };
) > src\network\Client.h

rem ----- Client.cpp -----
(
echo #include "Client.h"
echo.
echo bool Client::connect(const std::string^& address, int port) { connected = true; return true; }
echo void Client::disconnect() { connected = false; }
echo void Client::update() { }
) > src\network\Client.cpp

rem ----- Packet.h -----
(
echo #pragma once
echo #include ^<vector^>
echo #include ^<cstdint^>
echo.
echo enum class PacketType { CONNECT, DISCONNECT, CHUNK_DATA, BLOCK_UPDATE, ENTITY_UPDATE };
echo.
echo struct Packet {
echo     PacketType type;
echo     std::vector^<uint8_t^> data;
echo };
) > src\network\Packet.h

echo Archivos de network generados.

rem ========== UTILS ==========

rem ----- Random.h -----
(
echo #pragma once
echo #include ^<random^>
echo #include ^<chrono^>
echo.
echo class Random {
echo public:
echo     static int getInt(int min, int max);
echo     static float getFloat(float min, float max);
echo     static double getDouble(double min, double max);
echo private:
echo     static std::mt19937^& getEngine();
echo };
) > src\utils\Random.h

rem ----- Random.cpp (necesario para que compile, aunque no se listó, lo creamos igual) -----
(
echo #include "Random.h"
echo.
echo std::mt19937^& Random::getEngine() {
echo     static std::mt19937 engine((unsigned)std::chrono::steady_clock::now().time_since_epoch().count());
echo     return engine;
echo }
echo int Random::getInt(int min, int max) {
echo     std::uniform_int_distribution^<int^> dist(min, max);
echo     return dist(getEngine());
echo }
echo float Random::getFloat(float min, float max) {
echo     std::uniform_real_distribution^<float^> dist(min, max);
echo     return dist(getEngine());
echo }
echo double Random::getDouble(double min, double max) {
echo     std::uniform_real_distribution^<double^> dist(min, max);
echo     return dist(getEngine());
echo }
) > src\utils\Random.cpp

rem ----- MathUtils.h -----
(
echo #pragma once
echo #include ^<cmath^>
echo #include ^<glm/glm.hpp^>
echo.
echo class MathUtils {
echo public:
echo     static float lerp(float a, float b, float t);
echo     static glm::vec3 lerp(const glm::vec3^& a, const glm::vec3^& b, float t);
echo     static float clamp(float value, float min, float max);
echo     static int clamp(int value, int min, int max);
echo     static float smoothstep(float edge0, float edge1, float x);
echo };
) > src\utils\MathUtils.h

rem ----- MathUtils.cpp -----
(
echo #include "MathUtils.h"
echo.
echo float MathUtils::lerp(float a, float b, float t) { return a + t * (b - a); }
echo glm::vec3 MathUtils::lerp(const glm::vec3^& a, const glm::vec3^& b, float t) { return a + t * (b - a); }
echo float MathUtils::clamp(float value, float min, float max) { return fmaxf(min, fminf(max, value)); }
echo int MathUtils::clamp(int value, int min, int max) { return (value ^< min) ? min : (value ^> max) ? max : value; }
echo float MathUtils::smoothstep(float edge0, float edge1, float x) {
echo     float t = clamp((x - edge0) / (edge1 - edge0), 0.0f, 1.0f);
echo     return t * t * (3.0f - 2.0f * t);
echo }
) > src\utils\MathUtils.cpp

rem ----- FileUtils.h -----
(
echo #pragma once
echo #include ^<string^>
echo #include ^<vector^>
echo.
echo class FileUtils {
echo public:
echo     static bool exists(const std::string^& path);
echo     static bool readFile(const std::string^& path, std::vector^<uint8_t^>^& out);
echo     static bool writeFile(const std::string^& path, const std::vector^<uint8_t^>^& data);
echo     static bool createDirectory(const std::string^& path);
echo     static std::string getExtension(const std::string^& filename);
echo };
) > src\utils\FileUtils.h

rem ----- FileUtils.cpp -----
(
echo #include "FileUtils.h"
echo #include ^<fstream^>
echo #include ^<filesystem^>
echo.
echo bool FileUtils::exists(const std::string^& path) { return std::filesystem::exists(path); }
echo bool FileUtils::readFile(const std::string^& path, std::vector^<uint8_t^>^& out) { return false; }
echo bool FileUtils::writeFile(const std::string^& path, const std::vector^<uint8_t^>^& data) { return false; }
echo bool FileUtils::createDirectory(const std::string^& path) { return std::filesystem::create_directories(path); }
echo std::string FileUtils::getExtension(const std::string^& filename) {
echo     size_t dot = filename.find_last_of('.');
echo     return (dot != std::string::npos) ? filename.substr(dot) : "";
echo }
) > src\utils\FileUtils.cpp

rem ----- DeveloperGuide.md -----
(
echo # CraftCPP Developer Guide
echo.
echo ## Adding a New Block
echo 1. Add entry to BlockType enum in Block.h
echo 2. Add texture coordinates in BlockData array
echo 3. Register in AllBlocks.h
echo.
echo ## Adding a New Biome
echo 1. Add entry in GeneratedBiomes.cpp
echo 2. Set temperature, downfall, colors
echo.
echo ## Adding a Crafting Recipe
echo 1. Add pattern and key in CraftingData.cpp
echo 2. Set result and count.
echo.
echo ## Adding a Smelting Recipe
echo 1. Add input, output, experience in SmeltingData.cpp
echo.
echo ## Building
echo Windows: build.bat
echo Linux/macOS: see setup scripts.
) > src\utils\DeveloperGuide.md

echo Archivos de utils generados.

echo.
echo Todos los archivos de network y utils se han creado correctamente.
pause