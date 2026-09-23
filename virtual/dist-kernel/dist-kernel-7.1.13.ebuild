# Copyright 2021-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Virtual to depend on any Distribution Kernel"
# The :asahi slot is what sys-boot/m1n1 and media-libs/asahi-audio depend on.
# This virtual takes it over from ::asahi so that those packages are satisfied
# by the locally built fairydust kernel instead of sys-kernel/asahi-kernel.
# Requires virtual/dist-kernel::asahi to be masked, otherwise a newer version
# from that repo would win the slot again and pull in sys-kernel/asahi-kernel.
SLOT="asahi/${PVR}"
KEYWORDS="~arm64"

RDEPEND="
	~sys-kernel/fairydust-kernel-${PV}
"
