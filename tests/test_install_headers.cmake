# SPDX-License-Identifier: MIT
# Copyright (c) 2004-2026 Manvel Avetisian

# An install has the public headers, those of include/rove/, and no other: src/ also holds the Python bindings', which need nanobind.
#
#   cmake -DBUILD=<rove's build> -DCONFIG=<its configuration> -DSOURCE=<rove> -DSCRATCH=<dir> -P test_install_headers.cmake

foreach(needed BUILD SOURCE SCRATCH)
    if("${${needed}}" STREQUAL "")
        message(FATAL_ERROR "test_install_headers.cmake: -D${needed}= is needed")
    endif()
endforeach()

file(REMOVE_RECURSE ${SCRATCH})
execute_process(COMMAND ${CMAKE_COMMAND} --install ${BUILD} --config "${CONFIG}" --prefix ${SCRATCH} OUTPUT_QUIET RESULT_VARIABLE failed)
if(failed)
    message(FATAL_ERROR "the install failed: ${failed}")
endif()

file(GLOB_RECURSE installed ${SCRATCH}/vec.h)
list(FILTER installed INCLUDE REGEX "/rove/vec\\.h$")
list(LENGTH installed count)
if(NOT count EQUAL 1)
    message(FATAL_ERROR "one rove/vec.h expected in ${SCRATCH}: ${installed}")
endif()
get_filename_component(installed_dir ${installed} DIRECTORY)
file(GLOB have RELATIVE ${installed_dir} ${installed_dir}/*.h)
file(GLOB public RELATIVE ${SOURCE}/include/rove ${SOURCE}/include/rove/*.h)
if(NOT public OR NOT have STREQUAL public)
    message(FATAL_ERROR "installed: ${have}\npublic: ${public}")
endif()
