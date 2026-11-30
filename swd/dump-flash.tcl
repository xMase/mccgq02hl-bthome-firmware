# Copyright (C) 2026 xMase
# SPDX-License-Identifier: GPL-3.0-only
# Additional permission under GNU GPL version 3 section 7: see LICENSE-EXCEPTION.

# Read-only: halt the CPU right after a reset pulse, then dump the flash. Writes nothing to the chip.
# Run from the project folder: openocd -f swd/dump-flash.tcl   (dumps go to dumps/mccgq02hl-*.bin)
source swd/halt-after-reset.tcl
if {![halt_after_reset]} {
    echo "RESULT: could not halt the CPU"
    shutdown
}

# Series 2 DEVINFO: MSIZE at 0x0FE0800C, bits 15:0 = flash size in kB.
set msize [read_memory 0x0FE0800C 32 1]
set flash_kb [expr {$msize & 0xFFFF}]
echo [format "MSIZE 0x%08x: flash %d kB, RAM %d kB" $msize $flash_kb [expr {($msize >> 16) & 0x7FF}]]

dump_image dumps/mccgq02hl-devinfo.bin 0x0FE08000 0x400
dump_image dumps/mccgq02hl-userdata.bin 0x0FE00000 0x400
dump_image dumps/mccgq02hl-flash.bin 0x00000000 [expr {$flash_kb * 1024}]
echo "RESULT: dump done"

catch silabs_s2_dci_read_se_status
# Let the stock firmware run again.
resume
shutdown
