#!/usr/bin/env python3
# DESCRIPTION: Verilator: Verilog Test driver/expect definition
#
# This program is free software; you can redistribute it and/or modify it
# under the terms of either the GNU Lesser General Public License Version 3
# or the Perl Artistic License Version 2.0.
# SPDX-FileCopyrightText: 2026 MinhazCodes-R
# SPDX-License-Identifier: LGPL-3.0-only OR Artistic-2.0

import vltest_bootstrap

test.scenarios('simulator')

# Reading a forced value wider than its storage is a misaligned load
sanitize = "-fsanitize=alignment -fno-sanitize-recover=alignment"
test.compile(verilator_flags2=(["-CFLAGS '" + sanitize + "' -LDFLAGS '" + sanitize +
                                "'"] if test.vlt_all else []))

test.execute()

test.passes()
