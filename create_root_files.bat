@echo off
setlocal enabledelayedexpansion

echo Creando archivos raiz para CraftCPP...

rem ========== build.bat ==========
(
echo @echo off
echo setlocal enabledelayedexpansion
echo.
echo set BUILD_TYPE=Release
echo set BUILD_DIR=build
echo.
echo if /I "%%1"=="debug" set BUILD_TYPE=Debug
echo if /I "%%1"=="clean" (
echo     if exist %%BUILD_DIR%% rmdir /s /q %%BUILD_DIR%%
echo )
echo.
echo set TOOLCHAIN_FILE=
echo if exist ".vcpkg_toolchain" (
echo     set /p TOOLCHAIN_FILE=<.vcpkg_toolchain
echo )
echo.
echo set VSWHERE="%%ProgramFiles(x86)%%\Microsoft Visual Studio\Installer\vswhere.exe"
echo if exist %%VSWHERE%% (
echo     for /f "usebackq tokens=*" %%%%i in (`%%VSWHERE%% -latest -property installationPath`) do set VS_PATH=%%%%i
echo     set VCVARS=!VS_PATH!\VC\Auxiliary\Build\vcvars64.bat
echo     if exist "!VCVARS!" call "!VCVARS!" >nul 2^>^&1
echo )
echo.
echo if not exist %%BUILD_DIR%% mkdir %%BUILD_DIR%%
echo.
echo if defined TOOLCHAIN_FILE (
echo     cmake -S . -B %%BUILD_DIR%% -G "Visual Studio 17 2022" -A x64 -DCMAKE_BUILD_TYPE=%%BUILD_TYPE%% -DCMAKE_TOOLCHAIN_FILE="%%TOOLCHAIN_FILE%%" -DVCPKG_TARGET_TRIPLET=x64-windows
echo ) else (
echo     cmake -S . -B %%BUILD_DIR%% -G "Visual Studio 17 2022" -A x64 -DCMAKE_BUILD_TYPE=%%BUILD_TYPE%%
echo )
echo if errorlevel 1 pause ^& exit /b 1
echo.
echo cmake --build %%BUILD_DIR%% --config %%BUILD_TYPE%% --parallel
echo if errorlevel 1 pause ^& exit /b 1
echo.
echo set EXE_PATH=
echo for /r %%BUILD_DIR%% %%%%f in (CraftCPP.exe) do set EXE_PATH=%%%%f
echo if not defined EXE_PATH (
echo     echo [WARN] CraftCPP.exe not found
echo     pause
echo     exit /b 1
echo )
echo.
echo echo Build successful! Executable: !EXE_PATH!
echo.
echo set /p RUN_NOW="Launch CraftCPP now? [Y/n]: "
echo if /I not "!RUN_NOW!"=="n" start "" "!EXE_PATH!"
echo.
echo endlocal
) > build.bat

rem ========== CMakeLists.txt ==========
(
echo cmake_minimum_required(VERSION 3.18)
echo project(CraftCPP CXX)
echo.
echo set(CMAKE_CXX_STANDARD 17)
echo set(CMAKE_CXX_STANDARD_REQUIRED ON)
echo.
echo if(MSVC)
echo     add_compile_options(/W3 /MP /utf-8)
echo     add_compile_definitions(_CRT_SECURE_NO_WARNINGS)
echo     set(CMAKE_MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>")
echo endif()
echo.
echo find_package(OpenGL REQUIRED)
echo find_package(GLEW REQUIRED)
echo find_package(glfw3 REQUIRED)
echo find_package(glm REQUIRED)
echo find_package(OpenAL REQUIRED)
echo find_package(SndFile REQUIRED)
echo find_package(imgui REQUIRED)
echo.
echo add_executable(CraftCPP
echo     src/main.cpp src/Game.cpp src/Camera.cpp src/Shader.cpp
echo     src/block/Block.cpp src/block/BlockRegistry.cpp src/block/WoodBlocks.cpp src/block/StoneBlocks.cpp src/block/MetalBlocks.cpp
echo     src/block/TerracottaBlocks.cpp src/block/WoolBlocks.cpp src/block/GlassBlocks.cpp src/block/DecorativeBlocks.cpp
echo     src/block/RedstoneBlocks.cpp src/block/PlantBlocks.cpp src/block/FunctionalBlocks.cpp src/block/MiscBlocks.cpp
echo     src/block/CoralBlocks.cpp src/block/RailBlocks.cpp src/block/AdditionalFunctionalBlocks.cpp src/block/BannerBlocks.cpp
echo     src/biome/Biome.cpp src/biome/BiomeRegistry.cpp src/biome/GeneratedBiomes.cpp
echo     src/item/Item.cpp src/item/ItemRegistry.cpp src/item/GeneratedItems.cpp
echo     src/crafting/CraftingManager.cpp src/crafting/CraftingData.cpp
echo     src/smelting/SmeltingManager.cpp src/smelting/SmeltingData.cpp src/smelting/FuelData.cpp
echo     src/brewing/BrewingManager.cpp src/brewing/BrewingData.cpp
echo     src/enchantment/EnchantmentManager.cpp src/enchantment/EnchantmentData.cpp
echo     src/trading/TradingManager.cpp src/trading/TradingData.cpp
echo     src/inventory/Inventory.cpp src/inventory/PlayerInventory.cpp
echo     src/entity/Entity.cpp src/entity/Mob.cpp src/entity/Pathfinder.cpp src/entity/Zombie.cpp src/entity/Skeleton.cpp src/entity/Creeper.cpp src/entity/EntityManager.cpp
echo     src/world/Chunk.cpp src/world/World.cpp src/world/WorldGen.cpp src/world/FluidSimulation.cpp src/world/TreeGenerator.cpp src/world/StructureGenerator.cpp
echo     src/particles/ParticleManager.cpp
echo     src/audio/AudioManager.cpp src/audio/MusicPlayer.cpp
echo     src/redstone/RedstoneWire.cpp
echo     src/ui/ImGuiManager.cpp src/ui/InventoryWindow.cpp src/ui/CraftingWindow.cpp src/ui/FurnaceWindow.cpp src/ui/BrewingStandWindow.cpp
echo     src/ui/EnchantingTableWindow.cpp src/ui/TradingWindow.cpp src/ui/UIManager.cpp
echo     src/player/Player.cpp
echo     src/persistence/ChunkSerializer.cpp src/persistence/WorldSave.cpp src/persistence/PlayerSave.cpp
echo )
echo.
echo target_include_directories(CraftCPP PRIVATE src)
echo target_link_libraries(CraftCPP PRIVATE OpenGL::GL GLEW::GLEW glfw glm::glm OpenAL::OpenAL SndFile::sndfile imgui::imgui)
echo if(UNIX AND NOT APPLE) target_link_libraries(CraftCPP PRIVATE dl) endif()
echo if(WIN32) target_link_libraries(CraftCPP PRIVATE gdi32 user32 shell32) endif()
echo if(NOT CMAKE_BUILD_TYPE) set(CMAKE_BUILD_TYPE Release) endif()
echo if(NOT MSVC)
echo     target_compile_options(CraftCPP PRIVATE $<$<CONFIG:Release>:-O3 -march=native> $<$<CONFIG:Debug>:-g -O0>)
echo endif()
echo if(MSVC)
echo     target_compile_options(CraftCPP PRIVATE $<$<CONFIG:Release>:/O2 /Ob2 /DNDEBUG> $<$<CONFIG:Debug>:/Od /Zi>)
echo endif()
echo message(STATUS "Build type : ${CMAKE_BUILD_TYPE}")
) > CMakeLists.txt

rem ========== setup_windows.ps1 ==========
(
echo `$ErrorActionPreference = "Stop"
echo Write-Host "CraftCPP Windows Setup" -ForegroundColor Cyan
echo if (-not (Get-Command git -ErrorAction SilentlyContinue)) { Write-Host "[ERROR] Git missing" -ForegroundColor Red; exit 1 }
echo if (-not (Get-Command cmake -ErrorAction SilentlyContinue)) { Write-Host "[ERROR] CMake missing" -ForegroundColor Red; exit 1 }
echo `$VcpkgDir = "`$PSScriptRoot\vcpkg"
echo if (Test-Path "`$VcpkgDir\vcpkg.exe") { Push-Location `$VcpkgDir; git pull --quiet; Pop-Location }
echo else { git clone https://github.com/microsoft/vcpkg.git `$VcpkgDir --depth=1 --quiet; ^& "`$VcpkgDir\bootstrap-vcpkg.bat" -disableMetrics ^| Out-Null }
echo `$vcpkg = "`$VcpkgDir\vcpkg.exe"
echo `$packages = @("glfw3","glew","glm","openal-soft","libsndfile","imgui")
echo foreach (`$pkg in `$packages) { ^& `$vcpkg install "`$pkg:x64-windows" --recurse }
echo ^& `$vcpkg integrate install
echo "`$VcpkgDir\scripts\buildsystems\vcpkg.cmake" ^| Out-File -FilePath ".vcpkg_toolchain" -Encoding ascii
echo Write-Host "Setup complete. Run build.bat" -ForegroundColor Green
) > setup_windows.ps1

rem ========== setup_linux.sh ==========
(
echo #!/bin/bash
echo set -e
echo echo "CraftCPP Linux Setup"
echo sudo apt update
echo sudo apt install -y build-essential cmake git libgl1-mesa-dev libglu1-mesa-dev libx11-dev libxrandr-dev libxinerama-dev libxcursor-dev libxi-dev libopenal-dev libsndfile1-dev
echo VCPKG_DIR="$HOME/vcpkg"
echo if [ ! -d "$VCPKG_DIR" ]; then
echo     git clone https://github.com/microsoft/vcpkg.git "$VCPKG_DIR" --depth=1
echo     cd "$VCPKG_DIR"
echo     ./bootstrap-vcpkg.sh -disableMetrics
echo fi
echo export VCPKG_ROOT="$VCPKG_DIR"
echo export PATH="$VCPKG_DIR:$PATH"
echo vcpkg install glfw3 glew glm openal-soft libsndfile imgui --triplet=x64-linux
echo vcpkg integrate install
echo echo "$VCPKG_DIR/scripts/buildsystems/vcpkg.cmake" > .vcpkg_toolchain
echo echo "Setup complete. Now run: mkdir build && cd build && cmake .. -DCMAKE_TOOLCHAIN_FILE=$VCPKG_DIR/scripts/buildsystems/vcpkg.cmake && make -j"
) > setup_linux.sh

rem ========== setup_mac.command ==========
(
echo #!/bin/bash
echo set -e
echo echo "CraftCPP macOS Setup"
echo if ! command -v brew ^&> /dev/null; then echo "Homebrew required"; exit 1; fi
echo brew install glfw glew glm openal-soft libsndfile cmake git
echo VCPKG_DIR="$HOME/vcpkg"
echo if [ ! -d "$VCPKG_DIR" ]; then
echo     git clone https://github.com/microsoft/vcpkg.git "$VCPKG_DIR" --depth=1
echo     cd "$VCPKG_DIR"
echo     ./bootstrap-vcpkg.sh -disableMetrics
echo fi
echo export VCPKG_ROOT="$VCPKG_DIR"
echo export PATH="$VCPKG_DIR:$PATH"
echo vcpkg install imgui --triplet=x64-osx
echo echo "$VCPKG_DIR/scripts/buildsystems/vcpkg.cmake" > .vcpkg_toolchain
echo echo "Setup complete. Now run: mkdir build && cd build && cmake .. -DCMAKE_TOOLCHAIN_FILE=$VCPKG_DIR/scripts/buildsystems/vcpkg.cmake && make -j"
) > setup_mac.command

rem ========== README.md ==========
(
echo # CraftCPP
echo.
echo Minecraft-style voxel engine in C++17.
echo.
echo ## Build
echo Windows: run setup_windows.ps1 as Admin, then build.bat
echo Linux/macOS: see setup scripts.
echo.
echo ## Controls
echo WASD move, mouse look, left click break, right click place, E inventory.
) > README.md

rem ========== README_Windows.md ==========
(
echo # CraftCPP for Windows
echo.
echo See main README for controls.
echo Run setup_windows.ps1 first, then build.bat.
) > README_Windows.md

rem ========== README_Linux.md ==========
(
echo # CraftCPP on Linux
echo.
echo See setup_linux.sh for automatic installation of dependencies.
echo After setup, run:
echo mkdir build ^&^& cd build
echo cmake .. -DCMAKE_TOOLCHAIN_FILE=~/vcpkg/scripts/buildsystems/vcpkg.cmake
echo make -j
) > README_Linux.md

rem ========== README_Mac.md ==========
(
echo # CraftCPP on macOS
echo.
echo See setup_mac.command for automatic installation.
echo After setup, run:
echo mkdir build ^&^& cd build
echo cmake .. -DCMAKE_TOOLCHAIN_FILE=~/vcpkg/scripts/buildsystems/vcpkg.cmake
echo make -j
) > README_Mac.md

echo Archivos raiz generados correctamente.
pause