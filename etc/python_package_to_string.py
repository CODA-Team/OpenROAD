#!/usr/bin/env python3
#
# SPDX-License-Identifier: BSD-3-Clause
# Copyright (c) 2026-2026, The OpenROAD Authors
#
# Encode Python package modules as base64 C string arrays.  The OpenROAD
# executable embeds these strings so the in-process Python interpreter can load
# the command facade without relying on PYTHONPATH.

import argparse
import base64
from pathlib import Path


def chunks(value, size=65536):
    return [value[i : i + size] for i in range(0, len(value), size)]


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--output", "-o", required=True)
    parser.add_argument("--namespace", "-n", required=True)
    parser.add_argument("--varname", "-v", required=True)
    parser.add_argument(
        "--module",
        action="append",
        nargs=2,
        metavar=("NAME", "PATH"),
        required=True,
        help="Python module name relative to openroad and source path",
    )
    args = parser.parse_args()

    output = Path(args.output)
    output.parent.mkdir(parents=True, exist_ok=True)

    with output.open("w") as out:
        out.write(f"namespace {args.namespace} {{\n")
        out.write(f"const char* {args.varname}_names[] = {{\n")
        for name, _ in args.module:
            out.write(f'"{name}",\n')
        out.write("nullptr};\n")
        out.write(f"const char* {args.varname}_sources[] = {{\n")
        for _, path in args.module:
            content = Path(path).read_bytes()
            encoded = base64.b64encode(content).decode("utf-8")
            out.write("".join(f'"{chunk}"\n' for chunk in chunks(encoded)))
            out.write(",\n")
        out.write("nullptr};\n")
        out.write(f"}} // end namespace {args.namespace}\n")


if __name__ == "__main__":
    main()
