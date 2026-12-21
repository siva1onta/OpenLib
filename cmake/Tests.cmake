include(CTest)
if(NOT BUILD_TESTING)
	return()
endif()

file(GLOB_RECURSE tests CONFIGURE_DEPENDS RELATIVE "${PROJECT_SOURCE_DIR}"
	"test/*.cc" "test/*.sh")
set(test_targets "")
foreach(path IN LISTS tests)
	if(path MATCHES "[.]cc$")
		string(MAKE_C_IDENTIFIER "${path}" id)
		if(TARGET "${id}")
			string(MD5 id "${path}")
		endif()
		set(target "${id}")
		get_filename_component(dir "${path}" DIRECTORY)
		get_filename_component(stem "${path}" NAME_WLE)
		add_executable(${target} "${path}")
		set_target_properties(${target} PROPERTIES OUTPUT_NAME "${stem}"
			RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/${dir}")
		target_link_libraries(${target} PRIVATE ${modules})
		list(APPEND test_targets ${target})
		add_test(NAME "${path}" COMMAND ${target})
	else()
		add_test(NAME "${path}" COMMAND sh "${path}")
	endif()
	set_tests_properties("${path}" PROPERTIES
		WORKING_DIRECTORY "${PROJECT_SOURCE_DIR}"
		ENVIRONMENT "PATH=${PROJECT_BINARY_DIR}/bin:$ENV{PATH};LD_LIBRARY_PATH=${PROJECT_BINARY_DIR}/lib:$ENV{LD_LIBRARY_PATH}")
endforeach()

add_custom_target(check
	COMMAND "${CMAKE_CTEST_COMMAND}" --output-on-failure
	DEPENDS ${modules} ${test_targets} USES_TERMINAL)
