cmake_minimum_required(VERSION 3.20)
project(OpenLib VERSION 1.0.0 LANGUAGES CXX)

# Project settings
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON CACHE BOOL "Generate compile_commands.json")

# External libraries
# find_package(... REQUIRED)
# find_package(... REQUIRED COMPONENTS ...)

# Libraries
add_library(OpenLib SHARED src/OpenLib.cc)

# add_library(OpenLibUtils SHARED ...)
# add_library(OpenLibCore SHARED ...)

# Dependencies
# target_link_libraries(OpenLib PRIVATE ...)
# target_link_libraries(OpenLibCore PUBLIC OpenLibUtils)

# Common settings
include(cmake/Library.cmake)
if(modules)
	include(cmake/Tests.cmake)
	include(cmake/Install.cmake)
else()
	message(STATUS "List your .cc files in add_library(... SHARED ...) in CMakeLists.txt")
endif()
