# ex3modules - Makefiles for installing software on the eX3 cluster
# Copyright (C) 2022 James D. Trotter
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program.  If not, see <https://www.gnu.org/licenses/>.
#
# Authors: James D. Trotter <james@simula.no>
#
# libdeflate-1.27

libdeflate-version = 1.27
libdeflate = libdeflate-$(libdeflate-version)
$(libdeflate)-description = Heavily optimized library for DEFLATE/zlib/gzip compression and decompression
$(libdeflate)-url = https://github.com/ebiggers/libdeflate
$(libdeflate)-srcurl = https://github.com/ebiggers/libdeflate/releases/download/v1.27/libdeflate-1.27.tar.gz
$(libdeflate)-builddeps = $(cmake)
$(libdeflate)-prereqs =
$(libdeflate)-src = $(pkgsrcdir)/$(notdir $($(libdeflate)-srcurl))
$(libdeflate)-srcdir = $(pkgsrcdir)/$(libdeflate)
$(libdeflate)-builddir = $($(libdeflate)-srcdir)/build
$(libdeflate)-modulefile = $(modulefilesdir)/$(libdeflate)
$(libdeflate)-prefix = $(pkgdir)/$(libdeflate)

$($(libdeflate)-src): $(dir $($(libdeflate)-src)).markerfile
	$(CURL) $(curl_options) --output $@ $($(libdeflate)-srcurl)

$($(libdeflate)-srcdir)/.markerfile:
	$(INSTALL) -d $(dir $@) && touch $@

$($(libdeflate)-prefix)/.markerfile:
	$(INSTALL) -d $(dir $@) && touch $@

$($(libdeflate)-prefix)/.pkgunpack: $$($(libdeflate)-src) $($(libdeflate)-srcdir)/.markerfile $($(libdeflate)-prefix)/.markerfile $$(foreach dep,$$($(libdeflate)-builddeps),$(modulefilesdir)/$$(dep))
	tar -C $($(libdeflate)-srcdir) --strip-components 1 -xz -f $<
	@touch $@

$($(libdeflate)-prefix)/.pkgpatch: $(modulefilesdir)/.markerfile $$(foreach dep,$$($(libdeflate)-builddeps),$(modulefilesdir)/$$(dep)) $($(libdeflate)-prefix)/.pkgunpack
	@touch $@

ifneq ($($(libdeflate)-builddir),$($(libdeflate)-srcdir))
$($(libdeflate)-builddir)/.markerfile: $($(libdeflate)-prefix)/.pkgunpack
	$(INSTALL) -d $(dir $@) && touch $@
endif

$($(libdeflate)-prefix)/.pkgbuild: $(modulefilesdir)/.markerfile $$(foreach dep,$$($(libdeflate)-builddeps),$(modulefilesdir)/$$(dep)) $($(libdeflate)-builddir)/.markerfile $($(libdeflate)-prefix)/.pkgpatch
	cd $($(libdeflate)-builddir) && \
		$(MODULESINIT) && \
		$(MODULE) use $(modulefilesdir) && \
		$(MODULE) load $($(libdeflate)-builddeps) && \
		$(CMAKE) .. \
			-DCMAKE_INSTALL_PREFIX=$($(libdeflate)-prefix) \
			-DCMAKE_INSTALL_LIBDIR=lib \
			-DCMAKE_BUILD_TYPE=Release && \
		$(MAKE)
	@touch $@

$($(libdeflate)-prefix)/.pkgcheck: $(modulefilesdir)/.markerfile $$(foreach dep,$$($(libdeflate)-builddeps),$(modulefilesdir)/$$(dep)) $($(libdeflate)-builddir)/.markerfile $($(libdeflate)-prefix)/.pkgbuild
	@touch $@

$($(libdeflate)-prefix)/.pkginstall: $(modulefilesdir)/.markerfile $$(foreach dep,$$($(libdeflate)-builddeps),$(modulefilesdir)/$$(dep)) $($(libdeflate)-builddir)/.markerfile $($(libdeflate)-prefix)/.pkgcheck
	cd $($(libdeflate)-builddir) && \
		$(MODULESINIT) && \
		$(MODULE) use $(modulefilesdir) && \
		$(MODULE) load $($(libdeflate)-builddeps) && \
		$(MAKE) install
	@touch $@

$($(libdeflate)-modulefile): $(modulefilesdir)/.markerfile $($(libdeflate)-prefix)/.pkginstall
	printf "" >$@
	echo "#%Module" >>$@
	echo "# $(libdeflate)" >>$@
	echo "" >>$@
	echo "proc ModulesHelp { } {" >>$@
	echo "     puts stderr \"\tSets up the environment for $(libdeflate)\\n\"" >>$@
	echo "}" >>$@
	echo "" >>$@
	echo "module-whatis \"$($(libdeflate)-description)\"" >>$@
	echo "module-whatis \"$($(libdeflate)-url)\"" >>$@
	printf "$(foreach prereq,$($(libdeflate)-prereqs),\n$(MODULE) load $(prereq))" >>$@
	echo "" >>$@
	echo "" >>$@
	echo "setenv LIBDEFLATE_ROOT $($(libdeflate)-prefix)" >>$@
	echo "setenv LIBDEFLATE_INCDIR $($(libdeflate)-prefix)/include" >>$@
	echo "setenv LIBDEFLATE_INCLUDEDIR $($(libdeflate)-prefix)/include" >>$@
	echo "setenv LIBDEFLATE_LIBDIR $($(libdeflate)-prefix)/lib" >>$@
	echo "setenv LIBDEFLATE_LIBRARYDIR $($(libdeflate)-prefix)/lib" >>$@
	echo "prepend-path PATH $($(libdeflate)-prefix)/bin" >>$@
	echo "prepend-path C_INCLUDE_PATH $($(libdeflate)-prefix)/include" >>$@
	echo "prepend-path CPLUS_INCLUDE_PATH $($(libdeflate)-prefix)/include" >>$@
	echo "prepend-path LIBRARY_PATH $($(libdeflate)-prefix)/lib" >>$@
	echo "prepend-path LD_LIBRARY_PATH $($(libdeflate)-prefix)/lib" >>$@
	echo "prepend-path PKG_CONFIG_PATH $($(libdeflate)-prefix)/lib/pkgconfig" >>$@
	echo "prepend-path CMAKE_PREFIX_PATH $($(libdeflate)-prefix)" >>$@
	echo "prepend-path MANPATH $($(libdeflate)-prefix)/share/man" >>$@
	echo "prepend-path INFOPATH $($(libdeflate)-prefix)/share/info" >>$@
	echo "set MSG \"$(libdeflate)\"" >>$@

$(libdeflate)-src: $$($(libdeflate)-src)
$(libdeflate)-unpack: $($(libdeflate)-prefix)/.pkgunpack
$(libdeflate)-patch: $($(libdeflate)-prefix)/.pkgpatch
$(libdeflate)-build: $($(libdeflate)-prefix)/.pkgbuild
$(libdeflate)-check: $($(libdeflate)-prefix)/.pkgcheck
$(libdeflate)-install: $($(libdeflate)-prefix)/.pkginstall
$(libdeflate)-modulefile: $($(libdeflate)-modulefile)
$(libdeflate)-clean:
	rm -rf $($(libdeflate)-modulefile)
	rm -rf $($(libdeflate)-prefix)
	rm -rf $($(libdeflate)-builddir)
	rm -rf $($(libdeflate)-srcdir)
	rm -rf $($(libdeflate)-src)
$(libdeflate): $(libdeflate)-src $(libdeflate)-unpack $(libdeflate)-patch $(libdeflate)-build $(libdeflate)-check $(libdeflate)-install $(libdeflate)-modulefile
