EAPI=8

inherit linux-info systemd

DESCRIPTION="Little Snitch for Linux binary package"
HOMEPAGE="https://obdev.at/products/littlesnitch-linux/download.html"

MY_PKGREL=1
MY_PN="littlesnitch"

SRC_URI="
    amd64? ( https://obdev.at/downloads/littlesnitch-linux/${MY_PN}-${PV}-${MY_PKGREL}-x86_64.pkg.tar.zst )
    arm64? ( https://obdev.at/downloads/littlesnitch-linux/${MY_PN}-${PV}-${MY_PKGREL}-aarch64.pkg.tar.zst )
    riscv? ( https://obdev.at/downloads/littlesnitch-linux/${MY_PN}-${PV}-${MY_PKGREL}-riscv64.pkg.tar.zst )
"

LICENSE="LittleSnitch-Linux"
SLOT="0"
KEYWORDS="~amd64 ~arm64 ~riscv"
RESTRICT="bindist mirror strip"

BDEPEND="app-arch/zstd"

# Little Snitch loads eBPF CO-RE programs, which needs a kernel built with
# BTF plus the underlying BPF stack. Warn only: a missing option doesn't stop
# the package from building or installing, only the service from working.
CONFIG_CHECK="~DEBUG_INFO_BTF ~BPF_SYSCALL ~BPF_JIT ~BPF_LSM ~CGROUP_BPF ~NETFILTER_BPF_LINK"

WARNING_DEBUG_INFO_BTF="CONFIG_DEBUG_INFO_BTF is not set - Little Snitch needs BTF for its eBPF CO-RE programs to load."
WARNING_BPF_SYSCALL="CONFIG_BPF_SYSCALL is not set - Little Snitch's eBPF programs cannot be loaded."
WARNING_BPF_JIT="CONFIG_BPF_JIT is not set - Little Snitch's eBPF programs will not run."
WARNING_BPF_LSM="CONFIG_BPF_LSM is not set - Little Snitch cannot hook LSM events."
WARNING_CGROUP_BPF="CONFIG_CGROUP_BPF is not set - Little Snitch cannot attach cgroup-based eBPF programs."
WARNING_NETFILTER_BPF_LINK="CONFIG_NETFILTER_BPF_LINK is not set - Little Snitch cannot attach its netfilter eBPF hooks."

QA_PREBUILT="
    /usr/bin/littlesnitch
"

S="${WORKDIR}/${MY_PN}-${PV}"

src_unpack() {
    mkdir -p "${S}" || die

    local archive=
    if use amd64; then
	archive="${DISTDIR}/${MY_PN}-${PV}-${MY_PKGREL}-x86_64.pkg.tar.zst"
    elif use arm64; then
	archive="${DISTDIR}/${MY_PN}-${PV}-${MY_PKGREL}-aarch64.pkg.tar.zst"
    elif use riscv; then
	archive="${DISTDIR}/${MY_PN}-${PV}-${MY_PKGREL}-riscv64.pkg.tar.zst"
    else
	die "Unsupported ARCH"
    fi

    tar --zstd -xpf "${archive}" -C "${S}" || die "failed to unpack ${archive}"
}

src_install() {
    dobin "${S}"/usr/bin/littlesnitch

    systemd_dounit "${S}"/usr/lib/systemd/system/littlesnitch.service

    dodoc "${S}"/usr/share/doc/littlesnitch/copyright

    insinto /usr/share/metainfo
    doins "${S}"/usr/share/metainfo/at.obdev.littlesnitch.metainfo.xml
}

pkg_postinst() {
    elog "To use Little Snitch for Linux, enable and start the service:"
    elog "  systemctl enable --now littlesnitch.service"
    elog
    elog "Then start the UI with:"
    elog "  littlesnitch"
    elog "or open:"
    elog "  http://localhost:3031/"
}
