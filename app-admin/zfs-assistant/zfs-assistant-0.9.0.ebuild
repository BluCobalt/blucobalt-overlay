# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake xdg-utils

DESCRIPTION="ZFS Assistant desktop application and tray"
HOMEPAGE="https://zfsassistant.org/ https://gitlab.com/zfs-assistant/zfs-assistant"
SRC_URI="https://gitlab.com/zfs-assistant/zfs-assistant/-/archive/${PV}/zfs-assistant-${PV}.tar.bz2"
S="${WORKDIR}/zfs-assistant-${PV}"
CMAKE_USE_DIR="${S}/gui"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

DEPEND="
	>=dev-qt/qtbase-6.4:6[dbus,widgets]
	>=dev-qt/qtsvg-6.4:6
	sys-apps/dbus
"
RDEPEND="
	~app-admin/zfs-assistant-cli-${PV}
	>=dev-qt/qtbase-6.4:6[dbus,widgets]
	>=dev-qt/qtsvg-6.4:6
	sys-apps/dbus
"
BDEPEND="
	>=dev-build/cmake-3.22
	>=dev-qt/qttools-6.4:6[linguist]
	virtual/pkgconfig
"

src_configure() {
	local mycmakeargs=(
		-DZFSA_BUILD_TESTS=OFF
	)

	cmake_src_configure
}

src_install() {
	cmake_src_install

	dodoc "${S}/LICENSE"
}

pkg_postinst() {
	xdg_desktop_database_update
	xdg_icon_cache_update
}

pkg_postrm() {
	xdg_desktop_database_update
	xdg_icon_cache_update
}
