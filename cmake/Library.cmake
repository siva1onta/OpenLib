if(CMAKE_SOURCE_DIR STREQUAL CMAKE_BINARY_DIR)
	message(FATAL_ERROR "Use an out-of-source build: cmake -S . -B build")
endif()

if(NOT PROJECT_NAME MATCHES "^[A-Za-z_][A-Za-z0-9_-]*$")
	message(FATAL_ERROR "Use a project name with letters, digits, underscores or hyphens")
endif()

# Collect only shared libraries declared in the top-level CMakeLists.txt.
get_property(targets DIRECTORY PROPERTY BUILDSYSTEM_TARGETS)
set(modules "")
foreach(name IN LISTS targets)
	get_target_property(kind "${name}" TYPE)
	if(NOT kind STREQUAL "SHARED_LIBRARY")
		continue()
	endif()
	if(NOT name MATCHES "^[A-Za-z_][A-Za-z0-9_-]*$")
		message(FATAL_ERROR "Invalid library name: ${name}")
	endif()
	list(APPEND modules "${name}")
	add_library(${PROJECT_NAME}::${name} ALIAS ${name})
	target_compile_features(${name} PUBLIC cxx_std_${CMAKE_CXX_STANDARD})
	target_include_directories(${name} PUBLIC
		"$<BUILD_INTERFACE:${PROJECT_SOURCE_DIR}/include>"
		"$<INSTALL_INTERFACE:include>")
	set_target_properties(${name} PROPERTIES
		VERSION "${PROJECT_VERSION}"
		SOVERSION "${PROJECT_VERSION_MAJOR}"
		LIBRARY_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/lib"
		INSTALL_RPATH "$ORIGIN")
endforeach()
