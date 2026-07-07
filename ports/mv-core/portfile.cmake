set(VCPKG_BUILD_TYPE release)  # pre-built, no debug variant

vcpkg_from_github(
    OUT_SOURCE_PATH SOURCE_PATH
    REPO "ManiVaultStudio/core"
    REF "v${VERSION}"
    SHA512 "1b84cd69a28ca515bf4061e6beb539d3a6ca097870649a9fc3556720450f26c294561979c3a7e83ce88c2406ceb640648f0a8ad8cce5851e06e2219d0f56e385"
    HEAD_REF master
)

vcpkg_cmake_configure(
    SOURCE_PATH "${SOURCE_PATH}"
    OPTIONS
        "-DMV_INSTALL_DIR=${CURRENT_PACKAGES_DIR}"
        -DMV_USE_GTEST=OFF
        -DMV_USE_ERROR_LOGGING=OFF
        -DMV_USE_AVX=OFF
        -DMV_WARNINGS_AS_ERRORS=OFF
        -DMV_PRECOMPILE_HEADERS=OFF
        -DMV_UNITY_BUILD=OFF
        -DFETCHCONTENT_FULLY_DISCONNECTED=OFF
)

# Install only the public library components (not the application executable)
vcpkg_cmake_build()

message(STATUS "Installing ManiVault public headers...")
vcpkg_execute_required_process(
    COMMAND "${CMAKE_COMMAND}" --install "${CURRENT_BUILDTREES_DIR}/${TARGET_TRIPLET}-rel"
        --config Release
        --component MVPUBLIC_HEADERS
    WORKING_DIRECTORY "${CURRENT_BUILDTREES_DIR}/${TARGET_TRIPLET}-rel"
    LOGNAME "install-headers-${TARGET_TRIPLET}"
)

message(STATUS "Installing ManiVault public link library...")
vcpkg_execute_required_process(
    COMMAND "${CMAKE_COMMAND}" --install "${CURRENT_BUILDTREES_DIR}/${TARGET_TRIPLET}-rel"
        --config Release
        --component MVPUBLIC_LINKLIB
        --prefix "${CURRENT_PACKAGES_DIR}"
    WORKING_DIRECTORY "${CURRENT_BUILDTREES_DIR}/${TARGET_TRIPLET}-rel"
    LOGNAME "install-linklib-${TARGET_TRIPLET}"
)

message(STATUS "Installing ManiVault cmake export targets...")
vcpkg_execute_required_process(
    COMMAND "${CMAKE_COMMAND}" --install "${CURRENT_BUILDTREES_DIR}/${TARGET_TRIPLET}-rel"
        --config Release
        --component MVPUBLIC_EXPORT
        --prefix "${CURRENT_PACKAGES_DIR}"
    WORKING_DIRECTORY "${CURRENT_BUILDTREES_DIR}/${TARGET_TRIPLET}-rel"
    LOGNAME "install-export-${TARGET_TRIPLET}"
)

message(STATUS "Installing ManiVault cmake package config...")
vcpkg_execute_required_process(
    COMMAND "${CMAKE_COMMAND}" --install "${CURRENT_BUILDTREES_DIR}/${TARGET_TRIPLET}-rel"
        --config Release
        --component MVPUBLIC_PACKAGE
        --prefix "${CURRENT_PACKAGES_DIR}"
    WORKING_DIRECTORY "${CURRENT_BUILDTREES_DIR}/${TARGET_TRIPLET}-rel"
    LOGNAME "install-package-${TARGET_TRIPLET}"
)

message(STATUS "Installing ManiVault cmake helper files...")
vcpkg_execute_required_process(
    COMMAND "${CMAKE_COMMAND}" --install "${CURRENT_BUILDTREES_DIR}/${TARGET_TRIPLET}-rel"
        --config Release
        --component MVPUBLIC_CMAKE_HELPER
        --prefix "${CURRENT_PACKAGES_DIR}"
    WORKING_DIRECTORY "${CURRENT_BUILDTREES_DIR}/${TARGET_TRIPLET}-rel"
    LOGNAME "install-cmake-helper-${TARGET_TRIPLET}"
)

# -----------------------------------------------------------------------
# Post-install fixup: reorganise to standard vcpkg layout
# -----------------------------------------------------------------------

# 1. Move headers from Release/include/ → include/
if(EXISTS "${CURRENT_PACKAGES_DIR}/Release/include")
    file(COPY "${CURRENT_PACKAGES_DIR}/Release/include/" DESTINATION "${CURRENT_PACKAGES_DIR}/include")
    file(REMOVE_RECURSE "${CURRENT_PACKAGES_DIR}/Release/include")
endif()

# 2. Move library files from Release/ and Release/lib/ → lib/
file(MAKE_DIRECTORY "${CURRENT_PACKAGES_DIR}/lib")
foreach(_subdir "Release" "Release/lib")
    if(EXISTS "${CURRENT_PACKAGES_DIR}/${_subdir}")
        file(GLOB _lib_files
            "${CURRENT_PACKAGES_DIR}/${_subdir}/*.lib"
            "${CURRENT_PACKAGES_DIR}/${_subdir}/*.a"
            "${CURRENT_PACKAGES_DIR}/${_subdir}/*.so"
            "${CURRENT_PACKAGES_DIR}/${_subdir}/*.so.*"
            "${CURRENT_PACKAGES_DIR}/${_subdir}/*.dylib"
            "${CURRENT_PACKAGES_DIR}/${_subdir}/*.dll"
        )
        foreach(_lib ${_lib_files})
            get_filename_component(_lib_name "${_lib}" NAME)
            file(RENAME "${_lib}" "${CURRENT_PACKAGES_DIR}/lib/${_lib_name}")
        endforeach()
    endif()
endforeach()

# 3. Move cmake config files from cmake/mv/ → share/mv-core/
if(EXISTS "${CURRENT_PACKAGES_DIR}/cmake/mv")
    file(MAKE_DIRECTORY "${CURRENT_PACKAGES_DIR}/share/mv-core")
    file(COPY "${CURRENT_PACKAGES_DIR}/cmake/mv/" DESTINATION "${CURRENT_PACKAGES_DIR}/share/mv-core")
    file(REMOVE_RECURSE "${CURRENT_PACKAGES_DIR}/cmake")
endif()

# 4. Fix ManiVaultConfig.cmake so that ManiVault_CMAKE_DIR points to
#    the share/mv-core/ directory where all helper files now live.
set(_config_file "${CURRENT_PACKAGES_DIR}/share/mv-core/ManiVaultConfig.cmake")
if(EXISTS "${_config_file}")
    file(READ "${_config_file}" _config_content)
    # Replace the hard-coded cmake/mv path with the directory of the config file itself
    string(REPLACE
        "set_and_check(ManiVault_CMAKE_DIR \"\${PACKAGE_PREFIX_DIR}/cmake/mv\" CACHE INTERNAL \"\")"
        "set(ManiVault_CMAKE_DIR \"\${CMAKE_CURRENT_LIST_DIR}\")"
        _config_content "${_config_content}"
    )
    file(WRITE "${_config_file}" "${_config_content}")
endif()

# 5. Remove the now-empty Release/ directory (may contain the application
#    executable which we do not want in the vcpkg library package).
file(REMOVE_RECURSE "${CURRENT_PACKAGES_DIR}/Release")

# 6. vcpkg requires a copyright file
file(INSTALL "${SOURCE_PATH}/LICENSE"
     DESTINATION "${CURRENT_PACKAGES_DIR}/share/mv-core"
     RENAME copyright)
