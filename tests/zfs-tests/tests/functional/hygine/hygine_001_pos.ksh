#!/bin/ksh -p
# SPDX-License-Identifier: CDDL-1.0
#
# This file and its contents are supplied under the terms of the
# Common Development and Distribution License ("CDDL"), version 1.0.
# You may only use this file in accordance with the terms of version
# 1.0 of the CDDL.
#
# A full copy of the text of the CDDL should have accompanied this
# source.  A copy of the CDDL is also available via the Internet at
# https://opensource.org/license/CDDL-1.0.

# Copyright 2026 by Lawrence Livermore National Security, LLC

# This script creates a bunch of leftover test state for zfs_hygiene.ksh to
# catch.  It's basically a test case for zfs_hygiene.ksh.

. $STF_SUITE/include/libtest.shlib
read DISK0 DISK1 DISK2 <<< "$DISKS"
log_note "DISKS $DISKS, $DISK1, $DISK2"
# Set a tunable to a custom value without restoring it
log_must set_tunable32 READ_SIT_OUT_SECS 6

# Create a file-vdev pool and leave it active
log_must truncate -s 100M $TEST_BASE_DIR/vdev_file.0
log_must zpool create testpool1 $TEST_BASE_DIR/vdev_file.0

# Create a file-vdev pool and export it
log_must truncate -s 100M $TEST_BASE_DIR/non-standard-vdev-file-name
log_must zpool create testpool2 $TEST_BASE_DIR/non-standard-vdev-file-name
log_must zpool export testpool2

# Create pool on a loopback and leave it exported
log_must zpool create testpool3 $DISK1
log_must zpool export testpool3

# Create pool on a loopback and leave it active
log_must zpool create testpool4 $DISK2

# Create a zvol on testpool3
log_must zfs create -V 64M testpool4/vol

# Create s swap device on the zvol
swap_setup /dev/zd0

# Change a pool, vdev, and dataset property on $TESTPOOL that will
# persist to the next test.  Also create a new dataset.
log_must zpool set autoreplace=on $TESTPOOL
log_must zpool set slow_io_n=42 $TESTPOOL $DISK0
log_must zfs set copies=3 $TESTPOOL
log_must zfs create $TESTPOOL/ds1

# Leave injected errors
log_must zinject -d $DISK0 -f 0.0001 -T write $TESTPOOL

# Record current pool state to the logs
zpool status

log_pass "Created leftovers for zfs_hygine to detect"
