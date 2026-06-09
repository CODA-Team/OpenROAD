load("@rules_python//python:defs.bzl", "py_library")

# SPDX-License-Identifier: BSD-3-Clause
# Copyright (c) 2025-2025, The OpenROAD Authors
load("@rules_python//python:packaging.bzl", "py_package", "py_wheel")

package(features = ["layering_check"])

py_library(
    name = "openroadpy",
    srcs = [
        "__init__.py",
        "_facade.py",
        "ant.py",
        "cgt.py",
        "commands.py",
        "core.py",
        "cts.py",
        "dbsta.py",
        "dft.py",
        "dpl.py",
        "drt.py",
        "dst.py",
        "est.py",
        "exa.py",
        "fin.py",
        "gpl.py",
        "grt.py",
        "gui.py",
        "ifp.py",
        "mpl.py",
        "odb.py",
        "odb_cmds.py",
        "pad.py",
        "par.py",
        "pdn.py",
        "ppl.py",
        "psm.py",
        "ram.py",
        "rcx.py",
        "rmp.py",
        "rsz.py",
        "sta.py",
        "stt.py",
        "tap.py",
        "utl.py",
        "utl_cmds.py",
        "upf.py",
        "web.py",
    ],
    imports = [".."],
    visibility = ["//visibility:public"],
    deps = [
        "//:openroad_py",
        "//src/odb:odb_py",
        "//src/utl:utl_py",
    ],
)

py_package(
    name = "openroad_pkg",
    deps = [
        ":openroadpy",
    ],
)

py_wheel(
    name = "openroad_wheel",
    abi = "abi3",
    distribution = "openroad",
    homepage = "https://github.com/The-OpenROAD-Project/OpenROAD",
    platform = "linux_x86_64",
    python_requires = ">=3.10",
    python_tag = "cp310",
    version = "0.0.1",
    deps = [
        ":openroad_pkg",
    ],
)
