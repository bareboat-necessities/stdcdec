cmake_minimum_required(VERSION 3.14)

project(stdcdec LANGUAGES CXX)

set(CMAKE_INCLUDE_CURRENT_DIR ON)
set(CMAKE_CXX_STANDARD 11)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
if(CMAKE_INSTALL_PREFIX_INITIALIZED_TO_DEFAULT)
    set(CMAKE_INSTALL_PREFIX "/usr/")
endif()

find_package(PkgConfig REQUIRED)
pkg_check_modules(ALSA REQUIRED IMPORTED_TARGET alsa)
pkg_check_modules(AUDIOFILE REQUIRED IMPORTED_TARGET audiofile)

set(CMAKE_INSTALL_RPATH_USE_LINK_PATH TRUE)
add_executable(stdc_demod stdc_demod.cpp)
add_executable(stdc_decoder stdc_decoder.cpp)
add_executable(stdc_parser stdc_parser.cpp)
target_link_libraries(stdc_demod PRIVATE PkgConfig::ALSA PkgConfig::AUDIOFILE)

option(STDCDEC_USE_BUNDLED_INMARSATC "Build with the bundled inmarsatc sources" OFF)
if(STDCDEC_USE_BUNDLED_INMARSATC)
    find_package(Threads REQUIRED)
    add_library(inmarsatc_bundled STATIC
        third_party/inmarsatc/inmarsatc_demodulator.cpp
        third_party/inmarsatc/inmarsatc_decoder.cpp
        third_party/inmarsatc/inmarsatc_parser.cpp
    )
    target_include_directories(inmarsatc_bundled PUBLIC third_party/inmarsatc)
    target_link_libraries(inmarsatc_bundled PRIVATE Threads::Threads)
    target_link_libraries(stdc_demod PRIVATE inmarsatc_bundled)
    target_link_libraries(stdc_decoder PRIVATE inmarsatc_bundled)
    target_link_libraries(stdc_parser PRIVATE inmarsatc_bundled)
else()
    target_link_libraries(stdc_demod PRIVATE inmarsatc_demodulator)
    target_link_libraries(stdc_decoder PRIVATE inmarsatc_decoder)
    target_link_libraries(stdc_parser PRIVATE inmarsatc_parser)
endif()

install(TARGETS stdc_demod stdc_decoder stdc_parser DESTINATION bin)
