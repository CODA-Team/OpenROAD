# SPDX-License-Identifier: BSD-3-Clause
# Copyright (c) 2026-2026, The OpenROAD Authors


def export_commands(namespace, names):
    """Populate a module namespace with command implementations."""
    from . import commands

    for name in names:
        namespace[name] = getattr(commands, name)
