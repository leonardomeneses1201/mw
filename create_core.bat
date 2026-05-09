@echo off
setlocal enabledelayedexpansion

echo Creando archivos principales de src para CraftCPP...

if not exist src mkdir src

rem ========== main.cpp ==========
(
echo #include "Game.h"
echo.
echo int main() {
echo     try {
echo         Game game;
echo         game.run();
echo     } catch (const std::exception^& e) {
echo         return -1;
echo     }
echo     return 0;
echo }
) > src\main.cpp

rem ========== Game.h ==========
(
echo #pragma once
echo #include ^<GL/glew.h^>
echo #include ^<GLFW/glfw3.h^>
echo #include ^<memory^>
echo #include ^<glm/glm.hpp^>
echo #include "Camera.h"
echo #include "player/Player.h"
echo #include "world/World.h"
echo #include "ui/ImGuiManager.h"
echo #include "ui/InventoryWindow.h"
echo #include "ui/CraftingWindow.h"
echo #include "ui/FurnaceWindow.h"
echo #include "ui/BrewingStandWindow.h"
echo #include "ui/EnchantingTableWindow.h"
echo #include "ui/TradingWindow.h"
echo #include "ui/UIManager.h"
echo #include "inventory/Inventory.h"
echo.
echo class Game {
echo public:
echo     Game();
echo     ~Game();
echo     void run();
echo private:
echo     void init();
echo     void processInput(float dt);
echo     void update(float dt);
echo     void render();
echo     void renderUI();
echo     void keyCallback(int key, int action);
echo     void mouseButtonCallback(int button, int action);
echo     void cursorPosCallback(double xpos, double ypos);
echo     void scrollCallback(double yoffset);
echo     void framebufferSizeCallback(int width, int height);
echo.
echo     static void glfwKeyCallback(GLFWwindow* w, int key, int scancode, int action, int mods);
echo     static void glfwMouseButtonCallback(GLFWwindow* w, int button, int action, int mods);
echo     static void glfwCursorPosCallback(GLFWwindow* w, double xpos, double ypos);
echo     static void glfwScrollCallback(GLFWwindow* w, double xoffset, double yoffset);
echo     static void glfwFramebufferSizeCallback(GLFWwindow* w, int width, int height);
echo.
echo     GLFWwindow* window;
echo     int width, height;
echo     float lastTime;
echo     double lastMouseX, lastMouseY;
echo     bool firstMouse;
echo     bool mouseCaptured;
echo.
echo     std::unique_ptr^<Camera^> camera;
echo     std::unique_ptr^<World^> world;
echo     std::unique_ptr^<Player^> player;
echo     Inventory craftingGrid;
echo.
echo     std::unique_ptr^<InventoryWindow^> invWindow;
echo     std::unique_ptr^<CraftingWindow^> craftWindow;
echo     std::unique_ptr^<FurnaceWindow^> furnaceWindow;
echo     std::unique_ptr^<BrewingStandWindow^> brewingWindow;
echo     std::unique_ptr^<EnchantingTableWindow^> enchantingWindow;
echo     std::unique_ptr^<TradingWindow^> tradingWindow;
echo.
echo     bool eKeyPressed;
echo     int selectedFurnaceX, selectedFurnaceY, selectedFurnaceZ;
echo     bool showFurnaceWindow;
echo };
) > src\Game.h

rem ========== Game.cpp ==========
(
echo #include "Game.h"
echo #include "block/AllBlocks.h"
echo #include "biome/AllBiomes.h"
echo #include "item/GeneratedItems.h"
echo #include "crafting/CraftingData.h"
echo #include "smelting/SmeltingData.h"
echo #include "brewing/BrewingData.h"
echo #include "enchantment/EnchantmentData.h"
echo #include "trading/TradingData.h"
echo #include "persistence/PlayerSave.h"
echo #include "particles/ParticleManager.h"
echo #include "audio/AudioManager.h"
echo #include "audio/MusicPlayer.h"
echo #include ^<iostream^>
echo.
echo Game::Game() : width(1280), height(720), lastTime(0), lastMouseX(0), lastMouseY(0),
echo     firstMouse(true), mouseCaptured(true), eKeyPressed(false), showFurnaceWindow(false) { init(); }
echo.
echo Game::~Game() {
echo     AudioManager::get().shutdown();
echo     ImGuiManager::shutdown();
echo     glfwDestroyWindow(window);
echo     glfwTerminate();
echo }
echo.
echo void Game::init() {
echo     if (!glfwInit()) throw std::runtime_error("glfwInit failed");
echo     glfwWindowHint(GLFW_CONTEXT_VERSION_MAJOR, 3);
echo     glfwWindowHint(GLFW_CONTEXT_VERSION_MINOR, 3);
echo     glfwWindowHint(GLFW_OPENGL_PROFILE, GLFW_OPENGL_CORE_PROFILE);
echo     window = glfwCreateWindow(width, height, "CraftCPP", nullptr, nullptr);
echo     if (!window) throw std::runtime_error("glfwCreateWindow failed");
echo     glfwMakeContextCurrent(window);
echo     glfwSwapInterval(1);
echo     glewExperimental = GL_TRUE;
echo     if (glewInit() != GLEW_OK) throw std::runtime_error("glewInit failed");
echo     glEnable(GL_DEPTH_TEST);
echo     glEnable(GL_CULL_FACE);
echo     glEnable(GL_BLEND);
echo     glBlendFunc(GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA);
echo.
echo     registerAllBlocks();
echo     registerAllBiomes();
echo     registerAllItems();
echo     registerCraftingRecipes();
echo     registerSmeltingRecipes();
echo     registerFuels();
echo     registerBrewingRecipes();
echo     registerEnchantments();
echo     registerAllTradingOffers();
echo.
echo     ImGuiManager::init(window);
echo     AudioManager::get().init();
echo     MusicPlayer::get();
echo.
echo     player = std::make_unique^<Player^>();
echo     world = std::make_unique^<World^>(12345u);
echo     world-^>setWorldDir("saves/world1");
echo     PlayerSave::load(*player, world-^>getWorldDir());
echo.
echo     for (int dx = -3; dx ^<= 3; ++dx)
echo         for (int dz = -3; dz ^<= 3; ++dz)
echo             world-^>loadChunk(dx, dz);
echo.
echo     camera = std::make_unique^<Camera^>(glm::vec3(8.5f, 80.0f, 8.5f));
echo.
echo     invWindow = std::make_unique^<InventoryWindow^>();
echo     craftWindow = std::make_unique^<CraftingWindow^>();
echo     furnaceWindow = std::make_unique^<FurnaceWindow^>();
echo     brewingWindow = std::make_unique^<BrewingStandWindow^>();
echo     enchantingWindow = std::make_unique^<EnchantingTableWindow^>();
echo     tradingWindow = std::make_unique^<TradingWindow^>();
echo.
echo     glfwSetWindowUserPointer(window, this);
echo     glfwSetKeyCallback(window, glfwKeyCallback);
echo     glfwSetMouseButtonCallback(window, glfwMouseButtonCallback);
echo     glfwSetCursorPosCallback(window, glfwCursorPosCallback);
echo     glfwSetScrollCallback(window, glfwScrollCallback);
echo     glfwSetFramebufferSizeCallback(window, glfwFramebufferSizeCallback);
echo     glfwSetInputMode(window, GLFW_CURSOR, GLFW_CURSOR_DISABLED);
echo.
echo     lastTime = (float)glfwGetTime();
echo }
echo.
echo void Game::run() {
echo     while (!glfwWindowShouldClose(window)) {
echo         float now = (float)glfwGetTime();
echo         float dt = std::min(now - lastTime, 0.05f);
echo         lastTime = now;
echo         processInput(dt);
echo         update(dt);
echo         render();
echo         glfwSwapBuffers(window);
echo         glfwPollEvents();
echo     }
echo     world-^>saveWorld(world-^>getWorldDir());
echo     PlayerSave::save(*player, world-^>getWorldDir());
echo }
echo.
echo void Game::processInput(float dt) {
echo     glm::vec3 move = {0,0,0};
echo     if (glfwGetKey(window, GLFW_KEY_W) == GLFW_PRESS) move += camera-^>front;
echo     if (glfwGetKey(window, GLFW_KEY_S) == GLFW_PRESS) move -= camera-^>front;
echo     if (glfwGetKey(window, GLFW_KEY_A) == GLFW_PRESS) move -= camera-^>right;
echo     if (glfwGetKey(window, GLFW_KEY_D) == GLFW_PRESS) move += camera-^>right;
echo     if (glm::length(move) ^> 0) move = glm::normalize(move);
echo     float speed = camera-^>speed;
echo     if (glfwGetKey(window, GLFW_KEY_LEFT_CONTROL) == GLFW_PRESS) speed *= 3.0f;
echo     camera-^>pos += move * speed * dt;
echo     if (glfwGetKey(window, GLFW_KEY_E) == GLFW_PRESS ^&^& !eKeyPressed) {
echo         invWindow-^>setShow(!invWindow-^>isVisible());
echo         eKeyPressed = true;
echo     } else if (glfwGetKey(window, GLFW_KEY_E) == GLFW_RELEASE) eKeyPressed = false;
echo }
echo.
echo void Game::update(float dt) {
echo     int pcx = (int)std::floor(camera-^>pos.x / 16.0f);
echo     int pcz = (int)std::floor(camera-^>pos.z / 16.0f);
echo     world-^>update(pcx, pcz, dt);
echo     player-^>update((int)(dt*1000), *world);
echo     ParticleManager::get().update(dt);
echo     MusicPlayer::get().update(dt);
echo }
echo.
echo void Game::render() {
echo     glClearColor(0.47f, 0.73f, 1.0f, 1.0f);
echo     glClear(GL_COLOR_BUFFER_BIT ^| GL_DEPTH_BUFFER_BIT);
echo     int pcx = (int)std::floor(camera-^>pos.x / 16.0f);
echo     int pcz = (int)std::floor(camera-^>pos.z / 16.0f);
echo     float aspect = (float)width / std::max(height, 1);
echo     glm::mat4 view = camera-^>getView();
echo     glm::mat4 proj = camera-^>getProjection(aspect);
echo     Camera::Frustum frustum = camera-^>getFrustum(aspect, 0.05f, 600.0f);
echo     world-^>render(view, proj, frustum, pcx, pcz);
echo     ParticleManager::get().render(view, proj);
echo     renderUI();
echo }
echo.
echo void Game::renderUI() {
echo     ImGuiManager::newFrame();
echo     if (invWindow ^&^& invWindow-^>isVisible()) invWindow-^>render(player-^>inventory);
echo     if (craftWindow ^&^& craftWindow-^>isVisible()) craftWindow-^>render(player-^>inventory, craftingGrid);
echo     if (showFurnaceWindow) furnaceWindow-^>render(selectedFurnaceX, selectedFurnaceY, selectedFurnaceZ, player-^>inventory);
echo     UIManager::get().render();
echo     ImGuiManager::render();
echo }
echo.
echo void Game::keyCallback(int key, int action) {
echo     if (action == GLFW_PRESS) {
echo         if (key == GLFW_KEY_ESCAPE) {
echo             mouseCaptured = !mouseCaptured;
echo             glfwSetInputMode(window, GLFW_CURSOR, mouseCaptured ? GLFW_CURSOR_DISABLED : GLFW_CURSOR_NORMAL);
echo         }
echo         if (key == GLFW_KEY_Q) glfwSetWindowShouldClose(window, GLFW_TRUE);
echo     }
echo }
echo.
echo void Game::mouseButtonCallback(int button, int action) {
echo     if (!mouseCaptured) return;
echo     if (action == GLFW_PRESS) {
echo         if (button == GLFW_MOUSE_BUTTON_LEFT) {
echo             glm::ivec3 hit, normal;
echo             if (world-^>raycast(camera-^>pos, camera-^>front, 6.0f, hit, normal)) {
echo                 world-^>setBlock(hit.x, hit.y, hit.z, AIR_ID);
echo                 ParticleManager::get().spawnBlockBreak(glm::vec3(hit.x+0.5f, hit.y+0.5f, hit.z+0.5f), 0xCC8866);
echo                 AudioManager::get().playSound("break_stone", 0.8f);
echo             }
echo         } else if (button == GLFW_MOUSE_BUTTON_RIGHT) {
echo             glm::ivec3 hit, normal;
echo             if (world-^>raycast(camera-^>pos, camera-^>front, 6.0f, hit, normal)) {
echo                 glm::ivec3 place = hit + normal;
echo                 if (place.y ^> 0 ^&^& place.y ^< 256) {
echo                     ItemStack selected = player-^>getSelectedItem();
echo                     if (selected.id != AIR_ITEM) {
echo                         const Item* it = getItem(selected.id);
echo                         if (it ^&^& it-^>getProps().isBlock) {
echo                             world-^>setBlock(place.x, place.y, place.z, it-^>getProps().linkedBlock);
echo                             AudioManager::get().playSound("place_stone", 0.9f);
echo                         }
echo                     }
echo                 }
echo             }
echo         }
echo     }
echo }
echo.
echo void Game::cursorPosCallback(double xpos, double ypos) {
echo     if (firstMouse) {
echo         lastMouseX = xpos; lastMouseY = ypos;
echo         firstMouse = false;
echo     }
echo     if (mouseCaptured) {
echo         camera-^>processMouseMovement((float)(xpos - lastMouseX), (float)(lastMouseY - ypos));
echo     }
echo     lastMouseX = xpos; lastMouseY = ypos;
echo }
echo.
echo void Game::scrollCallback(double yoffset) {
echo     if (mouseCaptured) {
echo         camera-^>fov -= (float)yoffset * 2.0f;
echo         camera-^>fov = std::clamp(camera-^>fov, 30.0f, 110.0f);
echo     }
echo }
echo.
echo void Game::framebufferSizeCallback(int w, int h) {
echo     width = w; height = h;
echo     glViewport(0, 0, w, h);
echo }
echo.
echo void Game::glfwKeyCallback(GLFWwindow* w, int key, int scancode, int action, int mods) {
echo     static_cast^<Game*^>(glfwGetWindowUserPointer(w))-^>keyCallback(key, action);
echo }
echo void Game::glfwMouseButtonCallback(GLFWwindow* w, int button, int action, int mods) {
echo     static_cast^<Game*^>(glfwGetWindowUserPointer(w))-^>mouseButtonCallback(button, action);
echo }
echo void Game::glfwCursorPosCallback(GLFWwindow* w, double xpos, double ypos) {
echo     static_cast^<Game*^>(glfwGetWindowUserPointer(w))-^>cursorPosCallback(xpos, ypos);
echo }
echo void Game::glfwScrollCallback(GLFWwindow* w, double xoffset, double yoffset) {
echo     static_cast^<Game*^>(glfwGetWindowUserPointer(w))-^>scrollCallback(yoffset);
echo }
echo void Game::glfwFramebufferSizeCallback(GLFWwindow* w, int width, int height) {
echo     static_cast^<Game*^>(glfwGetWindowUserPointer(w))-^>framebufferSizeCallback(width, height);
echo }
) > src\Game.cpp

rem ========== Camera.h ==========
(
echo #pragma once
echo #include ^<glm/glm.hpp^>
echo #include ^<glm/gtc/matrix_transform.hpp^>
echo #include ^<algorithm^>
echo #include ^<cmath^>
echo.
echo class Camera {
echo public:
echo     glm::vec3 pos;
echo     float yaw;
echo     float pitch;
echo     float fov;
echo     float speed;
echo     float sensitivity;
echo     glm::vec3 front;
echo     glm::vec3 up;
echo     glm::vec3 right;
echo.
echo     Camera(glm::vec3 startPos = glm::vec3(0.0f, 80.0f, 0.0f));
echo     void processMouseMovement(float dx, float dy);
echo     glm::mat4 getView() const;
echo     glm::mat4 getProjection(float aspect) const;
echo     struct Frustum { glm::vec4 planes[6]; };
echo     Frustum getFrustum(float aspect, float nearPlane, float farPlane) const;
echo private:
echo     void updateVectors();
echo };
) > src\Camera.h

rem ========== Camera.cpp ==========
(
echo #include "Camera.h"
echo.
echo Camera::Camera(glm::vec3 startPos) : pos(startPos), yaw(-90.0f), pitch(0.0f),
echo     fov(70.0f), speed(8.0f), sensitivity(0.12f), front(0,0,-1), up(0,1,0), right(1,0,0) {
echo     updateVectors();
echo }
echo.
echo void Camera::processMouseMovement(float dx, float dy) {
echo     yaw += dx * sensitivity;
echo     pitch = std::clamp(pitch - dy * sensitivity, -89.0f, 89.0f);
echo     updateVectors();
echo }
echo.
echo glm::mat4 Camera::getView() const {
echo     return glm::lookAt(pos, pos + front, up);
echo }
echo.
echo glm::mat4 Camera::getProjection(float aspect) const {
echo     return glm::perspective(glm::radians(fov), aspect, 0.05f, 600.0f);
echo }
echo.
echo void Camera::updateVectors() {
echo     float yr = glm::radians(yaw);
echo     float pr = glm::radians(pitch);
echo     front.x = std::cos(yr) * std::cos(pr);
echo     front.y = std::sin(pr);
echo     front.z = std::sin(yr) * std::cos(pr);
echo     front = glm::normalize(front);
echo     right = glm::normalize(glm::cross(front, {0,1,0}));
echo     up = glm::normalize(glm::cross(right, front));
echo }
echo.
echo Camera::Frustum Camera::getFrustum(float aspect, float nearDist, float farDist) const {
echo     Frustum f;
echo     float tanHalfFov = tan(glm::radians(fov) * 0.5f);
echo     float nearH = tanHalfFov * nearDist;
echo     float nearW = nearH * aspect;
echo     float farH = tanHalfFov * farDist;
echo     float farW = farH * aspect;
echo     glm::vec3 forward = front;
echo     glm::vec3 rightVec = glm::normalize(glm::cross(forward, up));
echo     glm::vec3 upVec = glm::normalize(glm::cross(rightVec, forward));
echo     glm::vec3 nearCenter = pos + forward * nearDist;
echo     glm::vec3 farCenter = pos + forward * farDist;
echo     f.planes[0] = glm::vec4(forward, -glm::dot(nearCenter, forward));
echo     f.planes[1] = glm::vec4(-forward, glm::dot(farCenter, forward));
echo     glm::vec3 leftNormal = glm::normalize(glm::cross((nearCenter - rightVec * nearW) - pos, upVec));
echo     f.planes[2] = glm::vec4(leftNormal, -glm::dot(pos, leftNormal));
echo     glm::vec3 rightNormal = glm::normalize(glm::cross(upVec, (nearCenter + rightVec * nearW) - pos));
echo     f.planes[3] = glm::vec4(rightNormal, -glm::dot(pos, rightNormal));
echo     glm::vec3 topNormal = glm::normalize(glm::cross((nearCenter + upVec * nearH) - pos, rightVec));
echo     f.planes[4] = glm::vec4(topNormal, -glm::dot(pos, topNormal));
echo     glm::vec3 bottomNormal = glm::normalize(glm::cross(rightVec, (nearCenter - upVec * nearH) - pos));
echo     f.planes[5] = glm::vec4(bottomNormal, -glm::dot(pos, bottomNormal));
echo     return f;
echo }
) > src\Camera.cpp

rem ========== Shader.h ==========
(
echo #pragma once
echo #include ^<GL/glew.h^>
echo #include ^<string^>
echo #include ^<stdexcept^>
echo #include ^<glm/glm.hpp^>
echo #include ^<glm/gtc/type_ptr.hpp^>
echo.
echo class Shader {
echo public:
echo     GLuint id;
echo     Shader(const char* vertSrc, const char* fragSrc);
echo     ~Shader();
echo     void use() const;
echo     void setMat4(const char* name, const float* v) const;
echo     void setInt(const char* name, int v) const;
echo     void setFloat(const char* name, float v) const;
echo     void setVec3(const char* name, float x, float y, float z) const;
echo     void setVec4(const char* name, float x, float y, float z, float w) const;
echo private:
echo     GLuint compile(GLenum type, const char* src);
echo };
echo.
echo inline const char* CHUNK_VERT = R"glsl(
echo #version 330 core
echo layout(location = 0) in vec3 aPos;
echo layout(location = 1) in vec2 aUV;
echo layout(location = 2) in float aLight;
echo uniform mat4 uMVP;
echo uniform vec3 uCamPos;
echo uniform float uFogStart;
echo uniform float uFogEnd;
echo out vec2 vUV;
echo out float vLight;
echo out float vFog;
echo void main() {
echo     gl_Position = uMVP * vec4(aPos, 1.0);
echo     vUV = aUV;
echo     vLight = aLight;
echo     float dist = length(aPos - uCamPos);
echo     vFog = clamp((dist - uFogStart) / (uFogEnd - uFogStart), 0.0, 1.0);
echo }
echo )glsl";
echo.
echo inline const char* CHUNK_FRAG = R"glsl(
echo #version 330 core
echo in vec2 vUV;
echo in float vLight;
echo in float vFog;
echo uniform sampler2D uAtlas;
echo uniform vec3 uFogColor;
echo out vec4 FragColor;
echo void main() {
echo     vec4 tex = texture(uAtlas, vUV);
echo     if (tex.a ^< 0.1) discard;
echo     vec3 col = tex.rgb * vLight;
echo     col = mix(col, uFogColor, vFog);
echo     FragColor = vec4(col, tex.a);
echo }
echo )glsl";
) > src\Shader.h

echo Archivos principales de src generados correctamente.
pause