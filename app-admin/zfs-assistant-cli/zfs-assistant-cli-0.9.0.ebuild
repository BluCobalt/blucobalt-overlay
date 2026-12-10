# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

CRATES="
	anstream@1.0.0
	anstyle-parse@1.0.0
	anstyle-query@1.1.5
	anstyle-wincon@3.0.11
	anstyle@1.0.14
	async-trait@0.1.92
	autocfg@1.5.1
	bit-set@0.11.1
	bit-vec@0.10.2
	bitflags@2.13.2
	borsh-derive@1.8.1
	borsh@1.8.1
	bumpalo@3.20.4
	bytes@1.12.2
	cfg-if@1.0.5
	cfg_aliases@0.2.2
	chacha20@0.10.2
	clap@4.6.10
	clap_builder@4.6.10
	clap_complete@4.6.12
	clap_derive@4.6.9
	clap_lex@1.1.2
	clap_mangen@0.3.4
	colorchoice@1.0.5
	core_detect@1.0.0
	cpufeatures@0.3.1
	deranged@0.5.9
	endi@1.1.1
	equivalent@1.0.3
	errno@0.3.15
	fastrand@2.5.0
	fnv@1.0.7
	foldhash@0.2.0
	futures-core@0.3.34
	futures-io@0.3.34
	futures-task@0.3.34
	futures-util@0.3.34
	getrandom@0.4.3
	hashbrown@0.17.1
	heck@0.5.0
	hex@0.4.3
	hostname@0.4.2
	indexmap@2.14.2
	is_terminal_polyfill@1.70.2
	itoa@1.0.19
	jiff-core@1.1.0
	jiff-static@1.1.0
	jiff@1.1.0
	js-sys@0.3.107
	lazy_static@1.5.1
	libc@0.2.191
	linux-raw-sys@0.12.1
	log@0.4.35
	memchr@2.8.3
	memoffset@0.9.1
	mio@1.2.5
	num-conv@0.2.2
	num-traits@0.2.19
	num_threads@0.1.8
	once_cell@1.21.4
	once_cell_polyfill@1.70.2
	ordered-stream@0.2.0
	pin-project-lite@0.2.19
	portable-atomic-util@0.2.8
	portable-atomic@1.15.0
	powerfmt@0.2.1
	proc-macro-crate@3.5.0
	proc-macro2@1.0.107
	proptest@1.12.0
	quick-error@1.2.3
	quote@1.0.47
	r-efi@6.0.0
	rand@0.10.4
	rand_core@0.10.1
	rand_xorshift@0.5.0
	regex-syntax@0.8.12
	roff@1.1.1
	rustix@1.1.6
	rustversion@1.0.23
	rusty-fork@0.3.1
	serde@1.0.229
	serde_core@1.0.229
	serde_derive@1.0.229
	serde_json@1.0.157
	serde_repr@0.1.21
	sharded-slab@0.1.7
	signal-hook-registry@1.4.8
	slab@0.4.12
	socket2@0.6.5
	strsim@0.11.1
	syn@2.0.119
	syn@3.0.10
	syslog@7.0.0
	tempfile@3.27.0
	thiserror-impl@2.0.21
	thiserror@2.0.21
	thread_local@1.1.10
	time-core@0.1.9
	time-macros@0.2.32
	time@0.3.55
	tokio-macros@2.7.2
	tokio@1.54.1
	toml_datetime@1.1.3+spec-1.1.0
	toml_edit@0.25.21+spec-1.1.0
	toml_parser@1.1.7+spec-1.1.0
	toml_writer@1.2.0+spec-1.1.0
	tracing-attributes@0.1.31
	tracing-core@0.1.36
	tracing-journald@0.3.2
	tracing-subscriber@0.3.23
	tracing@0.1.44
	uds_windows@1.2.1
	unarray@0.1.4
	unicode-ident@1.0.27
	utf8parse@0.2.2
	uuid@1.29.3
	valuable@0.1.1
	wait-timeout@0.2.1
	wasi@0.11.1+wasi-snapshot-preview1
	wasm-bindgen-macro-support@0.2.130
	wasm-bindgen-macro@0.2.130
	wasm-bindgen-shared@0.2.130
	wasm-bindgen@0.2.130
	windows-link@0.2.1
	windows-sys@0.61.2
	winnow@1.0.5
	zbus@6.6.0
	zbus_macros@6.6.0
	zbus_utils@6.2.0
	zcheapstr@1.4.0
	zeroize@1.9.2
	zmij@1.0.23
	zruntime@0.2.3
"

RUST_MIN_VER="1.89.0"

inherit cargo optfeature

DESCRIPTION="ZFS Assistant helper and command line tool"
HOMEPAGE="https://zfsassistant.org/ https://gitlab.com/zfs-assistant/zfs-assistant"
IUSE+=" test"
SRC_URI="
	https://gitlab.com/zfs-assistant/zfs-assistant/-/archive/${PV}/zfs-assistant-${PV}.tar.bz2
	${CARGO_CRATE_URIS}
"
S="${WORKDIR}/zfs-assistant-${PV}"

LICENSE="GPL-3+"
# Dependent crate licenses
LICENSE+=" Apache-2.0 MIT Unicode-3.0 ZLIB"
SLOT="0"
KEYWORDS="~amd64"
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

src_compile() {
	cargo_src_compile --locked -p zfsa-helper -p zfsa-cli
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
