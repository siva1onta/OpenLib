include(CMakePackageConfigHelpers)
set(package_dir "lib/cmake/${PROJECT_NAME}")
set(config_script "${PROJECT_NAME}-config")
set(env_script "${PROJECT_NAME}-env.sh")
set(script_permissions OWNER_READ OWNER_WRITE OWNER_EXECUTE GROUP_READ GROUP_EXECUTE
	WORLD_READ WORLD_EXECUTE)

# The build tree uses source headers. Installed scripts locate their own prefix.
# The shell script walks the public dependencies in reverse dependency order.
set(module_deps "")
set(ordered "")
set(pending ${modules})
while(pending)
	set(before "${pending}")
	foreach(name IN LISTS before)
		get_property(links TARGET ${name} PROPERTY INTERFACE_LINK_LIBRARIES)
		set(deps "")
		set(ready TRUE)
		foreach(dep IN LISTS links)
			if(dep IN_LIST modules)
				list(APPEND deps "${dep}")
				if(dep IN_LIST pending)
					set(ready FALSE)
				endif()
			endif()
		endforeach()
		if(ready)
			list(REMOVE_ITEM pending "${name}")
			list(APPEND ordered "${name}")
			string(JOIN " " deps ${deps})
			string(APPEND module_deps "deps[${name}]='${deps}'\n")
		endif()
	endforeach()
	if("${before}" STREQUAL "${pending}")
		message(FATAL_ERROR "Circular public dependencies: ${pending}")
	endif()
endwhile()
string(JOIN " " module_names ${ordered})
set(header_dir "${PROJECT_SOURCE_DIR}/include")
configure_file(cmake/config.in "bin/${config_script}" @ONLY FILE_PERMISSIONS ${script_permissions})
set(header_dir "$prefix/include")
configure_file(cmake/config.in "install/${config_script}" @ONLY)
configure_file(cmake/env.sh.in "bin/${env_script}" @ONLY FILE_PERMISSIONS ${script_permissions})

# Keep the existing flat public include directory.
file(GLOB_RECURSE headers CONFIGURE_DEPENDS "include/*.hh")
set(header_names "")
foreach(header IN LISTS headers)
	get_filename_component(base "${header}" NAME)
	if(base IN_LIST header_names)
		message(FATAL_ERROR "Duplicate public header: ${base}")
	endif()
	list(APPEND header_names "${base}")
endforeach()
configure_file(cmake/CheckHeaders.cmake.in CheckHeaders.cmake @ONLY)
install(SCRIPT "${PROJECT_BINARY_DIR}/CheckHeaders.cmake")
install(DIRECTORY DESTINATION include)
install(FILES ${headers} DESTINATION include)
string(REPLACE ";" "\n" header_list "${header_names}")
file(WRITE "${PROJECT_BINARY_DIR}/.${PROJECT_NAME}.headers" "${header_list}\n")
install(FILES "${PROJECT_BINARY_DIR}/.${PROJECT_NAME}.headers" DESTINATION lib)
install(TARGETS ${modules} EXPORT ${PROJECT_NAME}Targets LIBRARY DESTINATION lib)
install(PROGRAMS "${PROJECT_BINARY_DIR}/install/${config_script}"
	"${PROJECT_BINARY_DIR}/bin/${env_script}" DESTINATION bin)
# Optional handwritten manual pages
install(FILES "man/${PROJECT_NAME}.3" DESTINATION share/man/man3 OPTIONAL)
install(FILES "man/${config_script}.1" DESTINATION share/man/man1 OPTIONAL)

configure_package_config_file(cmake/Config.cmake.in "${PROJECT_NAME}Config.cmake"
	INSTALL_DESTINATION "${package_dir}")
write_basic_package_version_file("${PROJECT_NAME}ConfigVersion.cmake"
	COMPATIBILITY SameMajorVersion)
export(EXPORT ${PROJECT_NAME}Targets NAMESPACE ${PROJECT_NAME}:: FILE "${PROJECT_NAME}Targets.cmake")
install(EXPORT ${PROJECT_NAME}Targets NAMESPACE ${PROJECT_NAME}:: DESTINATION "${package_dir}")
install(FILES "${PROJECT_BINARY_DIR}/${PROJECT_NAME}Config.cmake"
	"${PROJECT_BINARY_DIR}/${PROJECT_NAME}ConfigVersion.cmake" DESTINATION "${package_dir}")

# Remember the staging root because CMake's manifest omits DESTDIR.
install(CODE [[
	file(WRITE "${CMAKE_CURRENT_LIST_DIR}/install_destdir.txt" "$ENV{DESTDIR}")
]])
add_custom_target(uninstall
	COMMAND "${CMAKE_COMMAND}" -P "${PROJECT_SOURCE_DIR}/cmake/Uninstall.cmake"
	WORKING_DIRECTORY "${PROJECT_BINARY_DIR}" VERBATIM)
