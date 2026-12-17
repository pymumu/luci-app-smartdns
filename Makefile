# 
# Copyright 2018-2026 Nick Peng <pymumu@gmail.com>
# Licensed to the public under the GPL V3 License.

include $(TOPDIR)/rules.mk

PKG_NAME:=luci-app-smartdns
PKG_VERSION:=1.2026.48.3
PKG_RELEASE:=1

PKG_LICENSE:=GPL-3.0-or-later
PKG_MAINTAINER:=Nick Peng <pymumu@gmail.com>

LUCI_TITLE:=LuCI for smartdns
LUCI_DESCRIPTION:=Provides Luci for smartdns
LUCI_PKGARCH:=all
LUCI_DEPENDS:=+luci-base +smartdns \
	+PACKAGE_$(PKG_NAME)_INCLUDE_smartdns_ui:smartdns-ui

include $(INCLUDE_DIR)/package.mk

define Package/$(PKG_NAME)/config
# shown in make menuconfig <Help>
help
	$(LUCI_TITLE)
	Version: $(PKG_VERSION)-$(PKG_RELEASE)

config PACKAGE_$(PKG_NAME)_INCLUDE_smartdns_ui
	bool "Include smartdns-ui"
	default n
endef

define Package/$(PKG_NAME)/postinst
[ "$${IPKG_NO_SCRIPT}" = "1" ] && exit 0

# Remove files from the former Lua package that would shadow the JavaScript view.
rm -f "$${IPKG_INSTROOT}/usr/lib/lua/luci/controller/smartdns.lua" \
	"$${IPKG_INSTROOT}/usr/lib/lua/luci/model/smartdns.lua" \
	"$${IPKG_INSTROOT}/usr/lib/lua/luci/model/cbi/smartdns/smartdns.lua" \
	"$${IPKG_INSTROOT}/usr/lib/lua/luci/model/cbi/smartdns/upstream.lua" \
	"$${IPKG_INSTROOT}/usr/lib/lua/luci/view/smartdns/smartdns_status.htm"
rmdir "$${IPKG_INSTROOT}/usr/lib/lua/luci/model/cbi/smartdns" \
	"$${IPKG_INSTROOT}/usr/lib/lua/luci/view/smartdns" 2>/dev/null

[ -n "$${IPKG_INSTROOT}" ] || {
	rm -f /tmp/luci-indexcache*
	rm -rf /tmp/luci-modulecache/
	/etc/init.d/rpcd reload 2>/dev/null
}
exit 0
endef

include $(TOPDIR)/feeds/luci/luci.mk

# call BuildPackage - OpenWrt buildroot signature
