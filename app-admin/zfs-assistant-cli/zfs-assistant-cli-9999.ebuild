# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.89"

inherit cargo git-r3 optfeature

DESCRIPTION="ZFS Assistant helper and command line tool"
HOMEPAGE="https://zfsassistant.org/ https://gitlab.com/zfs-assistant/zfs-assistant"
IUSE+=" test"
EGIT_REPO_URI="https://gitlab.com/zfs-assistant/zfs-assistant.git"
S="${WORKDIR}/zfs-assistant-${PV}"

LICENSE="GPL-3+"
# Dependent crate licenses
LICENSE+=" Apache-2.0 MIT Unicode-3.0 ZLIB"
SLOT="0"
KEYWORDS="~amd64"
PROPERTIES="live"
RESTRICT="!test? ( test )"

RDEPEND="
	sys-apps/dbus
	sys-apps/util-linux
	sys-auth/polkit
	sys-fs/zfs
"
BDEPEND="
	test? ( sys-apps/dbus )
"

src_unpack() {
	git-r3_src_unpack
	cd "${S}" || die
	cargo_live_src_unpack
}

src_compile() {
	cargo_src_compile -p zfsa-helper -p zfsa-cli
}

src_install() {
	local targetdir
	targetdir="$(cargo_target_dir)"

	./install.sh \
		DESTDIR="${ED}" \
		PREFIX=/usr \
		LIBEXECDIR=/usr/lib/zfs-assistant \
		--data-only || die

	exeinto /usr/lib/zfs-assistant
	doexe "${targetdir}/zfs-assistant-helper"

	dobin "${targetdir}/zfsa"

	doman docs/man/zfsa*.1
	doman docs/man/zfs-assistant.toml.5
	doman docs/man/zfs-assistant-helper.8

	dodoc LICENSE README.md
}

pkg_postinst() {
	optfeature "scheduled snapshots, scrubs and trims on non-systemd systems" virtual/cron
	optfeature "copying snapshots to other machines" net-misc/openssh
}
