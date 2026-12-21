# OpenLib

OpenLib is a C++ shared library project for Linux. Applications can link
against OpenLib using CMake or obtain compiler and linker flags from
`OpenLib-config`.

The library provides a simple integer addition function. Save this example
as `main.cc` to try the build commands below.

```cpp
#include <OpenLib.hh>
#include <iostream>

int main() {
	std::cout << OpenLib::Add(2, 3) << '\n';
}
```

## Build and install

Building OpenLib requires CMake 3.20 or later and a C++ compiler
that supports the standard set in `CMakeLists.txt`.
The command-line tools require Bash 4.3 or later.

Run these commands from the OpenLib source directory to install under
`$HOME/.local`.

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$HOME/.local"
cmake --build build --parallel
cmake --install build
```

To use the installed tools and libraries in the current Bash session, run

```bash
source "$HOME/.local/bin/OpenLib-env.sh"
```

The script adds OpenLib to the search paths for commands, shared libraries,
manual pages, and CMake packages.

## Run tests

Tests are disabled by default. To build and run them in a separate directory, run

```bash
cmake -S . -B build-test -DBUILD_TESTING=ON
cmake --build build-test --target check --parallel
```

To disable tests in a previously configured build, run
`cmake -S . -B build -DBUILD_TESTING=OFF`.

## Use OpenLib with CMake

In your application's `CMakeLists.txt`, link the executable to the imported
target `OpenLib::OpenLib`. The target supplies the public header search path
and the location of the shared library.

```cmake
cmake_minimum_required(VERSION 3.20)
project(Client LANGUAGES CXX)

find_package(OpenLib CONFIG REQUIRED)

add_executable(client main.cc)
target_link_libraries(client PRIVATE OpenLib::OpenLib)
```

If you skipped the environment script, set `CMAKE_PREFIX_PATH` to the
OpenLib installation prefix when configuring your application.

```bash
cmake -S . -B build -DCMAKE_PREFIX_PATH="$HOME/.local"
cmake --build build --parallel
```

## Use OpenLib with g++

After sourcing the environment script, compile and run your application
with the flags reported by `OpenLib-config`.

```bash
g++ main.cc $(OpenLib-config --cflags --libs) -o client
./client
```

This command assumes the installation path contains no spaces.

| Command | Output |
| --- | --- |
| `OpenLib-config --version` | OpenLib version |
| `OpenLib-config --prefix` | Installation prefix |
| `OpenLib-config --modules` | Available library targets |
| `OpenLib-config --cflags` | Header search flags |
| `OpenLib-config --libs` | Library search and link flags |

## Versioning and upgrades

All shared libraries use the release version from `project(OpenLib VERSION ...)`
in the top-level `CMakeLists.txt`. Increment the patch version for compatible
fixes, the minor version for backward-compatible features, and the major
version for breaking API or ABI changes. Check ABI compatibility before
releasing an update within the same major version.

On Linux, release 1.2.3 installs the following files.

```text
libOpenLib.so -> libOpenLib.so.1
libOpenLib.so.1 -> libOpenLib.so.1.2.3
libOpenLib.so.1.2.3
```

The linker uses `libOpenLib.so`. Applications record the major version in
the library name they load at runtime, such as `libOpenLib.so.1`.

CMake accepts a requested minimum version within the same major series.
For example, `find_package(OpenLib 1.2 CONFIG REQUIRED)` accepts 1.2.3
and 1.3.0 but rejects 1.1.0 and 2.0.0. Add `EXACT` to require a specific
release. Run `OpenLib-config --version` to check the active installation.

To upgrade, rebuild and install to the same prefix. Installation updates
the symbolic links and keeps older versioned library files. Headers,
CMake package files, and scripts share the prefix. Use separate prefixes
to keep complete development installations side by side.

## Uninstall

From the OpenLib source directory, use the original build directory to
remove the files recorded in the most recent installation manifest.

```bash
cmake --build build --target uninstall
```
