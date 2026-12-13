cmake_minimum_required(VERSION 3.15)
project(neuralcore C)

set(CMAKE_C_STANDARD 99)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

if(NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
  set(CMAKE_BUILD_TYPE Release CACHE STRING "Build type" FORCE)
  set_property(CACHE CMAKE_BUILD_TYPE PROPERTY STRINGS Debug Release RelWithDebInfo)
endif()

# Warning flags recommended by the book (Appendix B).
if(CMAKE_C_COMPILER_ID MATCHES "GNU|Clang|AppleClang")
  add_compile_options(-Wall -Wextra -Wfloat-equal -Wshadow)
  add_compile_options("$<$<CONFIG:Release>:-O2>")
  add_compile_options(
      "$<$<CONFIG:Debug>:-O0>"
      "$<$<CONFIG:Debug>:-g>"
      "$<$<CONFIG:Debug>:-fsanitize=address>"
      "$<$<CONFIG:Debug>:-fsanitize=undefined>"
  )
  add_link_options(
      "$<$<CONFIG:Debug>:-fsanitize=address>"
      "$<$<CONFIG:Debug>:-fsanitize=undefined>"
  )
elseif(MSVC)
  add_compile_options(/W4)
  add_compile_options($<$<CONFIG:Release>:/O2>)
endif()

# One executable per .c file under listings/.
# Target name mirrors the path: listings/ch01/001_perceptron.c -> ch01_001_perceptron
file(GLOB_RECURSE NEURALCORE_LISTINGS CONFIGURE_DEPENDS
     "${CMAKE_SOURCE_DIR}/listings/*.c")

foreach(src IN LISTS NEURALCORE_LISTINGS)
  file(RELATIVE_PATH rel "${CMAKE_SOURCE_DIR}/listings" "${src}")
  string(REGEX REPLACE "\\.c$" "" target "${rel}")
  string(REPLACE "/" "_" target "${target}")

  add_executable(${target} "${src}")
  set_target_properties(${target} PROPERTIES
      RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")
  if(NOT MSVC)
    target_link_libraries(${target} PRIVATE m)
  endif()
endforeach()

list(LENGTH NEURALCORE_LISTINGS NEURALCORE_LISTING_COUNT)
message(STATUS "neuralcore: ${NEURALCORE_LISTING_COUNT} listing(s) found under listings/")
