# CPack CPACK_PRE_BUILD_SCRIPTS entry: runs after the install step inside the
# CPack staging directory and before the generator packs it.
#
# The LoRaCore/CrossSerial dependency chain unconditionally installs its
# headers, static library and CMake package config into the prefix - useful
# for development, but none of it belongs in an end-user .msi/.deb. The
# packages must carry only the runnable app (bin/ + deployed Qt runtime on
# Windows).

# The staging directory is exposed as CPACK_TEMPORARY_DIRECTORY (the older
# CMAKE_INSTALL_PREFIX contract only holds for CPACK_INSTALL_SCRIPTS)
if(DEFINED CPACK_TEMPORARY_DIRECTORY)
    set(_lora_stage "${CPACK_TEMPORARY_DIRECTORY}")
elseif(DEFINED CMAKE_INSTALL_PREFIX)
    set(_lora_stage "${CMAKE_INSTALL_PREFIX}")
else()
    message(FATAL_ERROR "prune_staged_image.cmake: no staging directory known")
endif()

if(NOT IS_DIRECTORY "${_lora_stage}")
    message(FATAL_ERROR "prune_staged_image.cmake: staging directory '${_lora_stage}' does not exist")
endif()

foreach(_dir include
                lib/cmake
                lib64/cmake
                lib/pkgconfig
                lib64/pkgconfig)
    if(IS_DIRECTORY "${_lora_stage}/${_dir}")
        file(REMOVE_RECURSE "${_lora_stage}/${_dir}")
    endif()
endforeach()

file(GLOB _crossserial_libs
     "${_lora_stage}/lib/libcrossserial*"
     "${_lora_stage}/lib64/libcrossserial*")
if(_crossserial_libs)
    file(REMOVE_RECURSE ${_crossserial_libs})
endif()

# an empty lib dir is not worth shipping either
foreach(_dir lib lib64)
    if(IS_DIRECTORY "${_lora_stage}/${_dir}")
        file(GLOB _remaining "${_lora_stage}/${_dir}/*")
        if(NOT _remaining)
            file(REMOVE_RECURSE "${_lora_stage}/${_dir}")
        endif()
    endif()
endforeach()
