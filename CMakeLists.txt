# test_Phonecam: smoke tests of the CameraPhoneDesktop repository (PhoneCam).
# The program files live in a SIBLING repository (src_Phonecam); the documentation in doc_Phonecam.
# The original repository had NO tests and NO CMakeLists.txt (Phase 1 of the roadmap not started: the desktop app
# is not written yet). The tests here are static smoke tests of the scripts and of the repository layout; they need
# no GPU, phone, adb, scrcpy or v4l2loopback. Nothing is compiled.
#
#   cmake -S test_Phonecam -B build && ctest --test-dir build --output-on-failure
cmake_minimum_required(VERSION 3.22)
project(camera_phone_desktop_tests VERSION 1.0.0 LANGUAGES NONE)

set(CPD_SRC_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../src_Phonecam" CACHE PATH
    "Path of the CameraPhoneDesktop source repository (src_Phonecam)")
set(CPD_DOC_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../doc_Phonecam" CACHE PATH
    "Path of the CameraPhoneDesktop documentation repository (doc_Phonecam)")
get_filename_component(CPD_SRC_DIR "${CPD_SRC_DIR}" ABSOLUTE BASE_DIR "${CMAKE_BINARY_DIR}")
get_filename_component(CPD_DOC_DIR "${CPD_DOC_DIR}" ABSOLUTE BASE_DIR "${CMAKE_BINARY_DIR}")
if(NOT EXISTS "${CPD_SRC_DIR}/scripts/bootstrap.sh")
  message(FATAL_ERROR
    "test_Phonecam: the program (src_Phonecam) was not found at '${CPD_SRC_DIR}'.\n"
    "Clone/place src_Phonecam next to test_Phonecam, or pass -DCPD_SRC_DIR=/path/to/src_Phonecam.")
endif()
if(NOT EXISTS "${CPD_DOC_DIR}/docs")
  message(STATUS "test_Phonecam: doc_Phonecam not found at '${CPD_DOC_DIR}' (no test needs it).")
endif()

find_package(Python3 REQUIRED COMPONENTS Interpreter)
find_program(BASH_EXECUTABLE bash REQUIRED)
enable_testing()

# bash -n of every shell script (the originals had no test; same check used for the baseline)
set(_sh scripts/bootstrap.sh scripts/check-pins.sh scripts/linux/build.sh scripts/linux/run.sh
        scripts/android/build.sh)
foreach(s ${_sh})
  string(MAKE_C_IDENTIFIER "${s}" _id)
  add_test(NAME cpd_bash_syntax_${_id} COMMAND ${BASH_EXECUTABLE} -n "${CPD_SRC_DIR}/${s}")
endforeach()

# The prototype lives in this repository (prototype/): it is not a product.
add_test(NAME cpd_bash_syntax_prototype_phone_cam COMMAND ${BASH_EXECUTABLE} -n "${CMAKE_CURRENT_SOURCE_DIR}/prototype/phone-cam")
add_test(NAME cpd_static_check
         COMMAND ${Python3_EXECUTABLE} -B -I ${CMAKE_CURRENT_SOURCE_DIR}/tests/static_check.py "${CPD_SRC_DIR}")

# The Linux build script must fail with a clear message while Phase 1 (root CMakeLists.txt) does not exist.
# If a CMakeLists.txt appears in src_, this test is the reminder to replace it with real tests.
if(NOT EXISTS "${CPD_SRC_DIR}/CMakeLists.txt")
  add_test(NAME cpd_build_script_reports_missing_cmakelists
           COMMAND ${BASH_EXECUTABLE} "${CPD_SRC_DIR}/scripts/linux/build.sh" --debug)
  set_tests_properties(cpd_build_script_reports_missing_cmakelists PROPERTIES
      PASS_REGULAR_EXPRESSION "CMakeLists.txt is missing")
endif()

# Behavior of prototype/phone-cam: --help and the argument validation paths (no hardware needed).
add_test(NAME cpd_phone_cam_behavior
         COMMAND ${Python3_EXECUTABLE} -B -I ${CMAKE_CURRENT_SOURCE_DIR}/tests/phone_cam_behavior.py "${CMAKE_CURRENT_SOURCE_DIR}")
