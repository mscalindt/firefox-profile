# src/ creation process:
# -> create a new profile (make NAME=<profile_name> new)
# -> run release.sh on the profile first (make PROFILE_DIR=<path> rel)
# -> run the profile (make NAME=<profile_name> run)
# -> exit the profile
# -> run release.sh on the profile again (make PROFILE_DIR=<path> rel)
# -> copy the profile to src/ (make PROFILE_DIR=<path> copy)
# -> src/ is now the new release!
#
# optional goodies/convenience:
# -> try the current src/ over a profile (make PROFILE_DIR=<path> replace)
# -> re-run release.sh on the copied profile (src/) if needed (`make`)
# -> delete a stale/old profile if needed (make NAME=<profile_name> del)
#
# CONTROVERSIAL CONFIGURATION:
#
# "SmartBlock stands in for common tracking scripts, which are blocked in
# Private Browsing mode and in Enhanced Tracking Protection strict level. By
# doing so, it lets pages load more fully, with less breakage, without you
# having to do anything – all while keeping those tracking scripts blocked"
# "These fixes are there to make certain sites users have reported to us (via
# webcompat.com for instance) more usable and less broken, so you'll probably
# want to keep them enabled. They only kick in when you visit an affected site."
# "If you do want to disable an entire category for some reason, you can use
# the prefs you mentioned. Or if you want to disable just one specific fix in
# any category for testing, you can use about:compat, which lasts until you
# restart Firefox. There is also a way to disable one for good if a specific
# one is causing issues, but please let us know why in that case so we're aware
# and can hopefully fix any problems instead."
# - user_pref("extensions.webcompat.enable_shims", true);
# - user_pref("extensions.webcompat.perform_injections", true);

set -e

[ "$1" ] || { printf "%s\n" '$1/PROFILE_DIR is empty.'; exit 2; }

PREFS="$1"/prefs.js

# This only cleans prefs.js; no configuration modification is expected.
if [ -f "$PREFS" ]; then
CLEANED_PREFS=$(
    while IFS= read -r LINE; do
        case "$LINE" in
            # Remove values matching our user.js configuration. Some values
            # may not match our configuration due to hardcoded overrides; they
            # will remain in prefs.js as-is.
            'user_pref("accessibility.force_disabled", 1);' | \
            'user_pref("app.normandy.enabled", false);' | \
            'user_pref("app.normandy.first_run", false);' | \
            'user_pref("app.shield.optoutstudies.enabled", false);' | \
            'user_pref("app.update.auto", false);' | \
            'user_pref("apz.one_touch_pinch.enabled", false);' | \
            'user_pref("browser.aboutConfig.showWarning", false);' | \
            'user_pref("browser.aboutwelcome.enabled", false);' | \
            'user_pref("browser.cache.disk.enable", false);' | \
            'user_pref("browser.cache.memory.enable", false);' | \
            'user_pref("browser.contentblocking.category", "strict");' | \
            'user_pref("browser.ctrlTab.sortByRecentlyUsed", true);' | \
            'user_pref("browser.display.document_color_use", 0);' | \
            'user_pref("browser.display.use_document_fonts", 0);' | \
            'user_pref("browser.download.dir", "/tmp");' | \
            'user_pref("browser.download.folderList", 2);' | \
            'user_pref("browser.download.open_pdf_attachments_inline", true);' | \
            'user_pref("browser.ipProtection.enabled", false);' | \
            'user_pref("browser.ipProtection.autoStartEnabled", false);' | \
            'user_pref("browser.ipProtection.autoStartPrivateEnabled", false);' | \
            'user_pref("browser.ipProtection.autoRestoreEnabled", false);' | \
            'user_pref("browser.ipProtection.userEnabled", false);' | \
            'user_pref("browser.laterrun.enabled", false);' | \
            'user_pref("browser.ml.chat.enabled", false);' | \
            'user_pref("browser.ml.chat.menu", false);' | \
            'user_pref("browser.ml.chat.page", false);' | \
            'user_pref("browser.ml.enable", false);' | \
            'user_pref("browser.ml.linkPreview.enabled", false);' | \
            'user_pref("browser.newtabpage.activity-stream.asrouter.userprefs.cfr.addons", false);' | \
            'user_pref("browser.newtabpage.activity-stream.asrouter.userprefs.cfr.features", false);' | \
            'user_pref("browser.newtabpage.activity-stream.feeds.smartshortcutsfeed", false);' | \
            'user_pref("browser.newtabpage.activity-stream.feeds.telemetry", false);' | \
            'user_pref("browser.newtabpage.activity-stream.feeds.topsites", false);' | \
            'user_pref("browser.newtabpage.activity-stream.images.smart", false);' | \
            'user_pref("browser.newtabpage.activity-stream.showSponsoredCheckboxes", false);' | \
            'user_pref("browser.newtabpage.activity-stream.showSponsoredTopSites", false);' | \
            'user_pref("browser.newtabpage.activity-stream.system.showWeatherOptIn", false);' | \
            'user_pref("browser.newtabpage.activity-stream.telemetry", false);' | \
            'user_pref("browser.nova.enabled", false);' | \
            'user_pref("browser.places.speculativeConnect.enabled", false);' | \
            'user_pref("browser.preferences.experimental.hidden", false);' | \
            'user_pref("browser.safebrowsing.allowOverride", false);' | \
            'user_pref("browser.safebrowsing.blockedURIs.enabled", false);' | \
            'user_pref("browser.safebrowsing.downloads.enabled", false);' | \
            'user_pref("browser.safebrowsing.downloads.remote.enabled", false);' | \
            'user_pref("browser.safebrowsing.malware.enabled", false);' | \
            'user_pref("browser.safebrowsing.phishing.enabled", false);' | \
            'user_pref("browser.sessionstore.interval", 120000);' | \
            'user_pref("browser.sessionstore.max_tabs_undo", 10);' | \
            'user_pref("browser.sessionstore.privacy_level", 2);' | \
            'user_pref("browser.smartwindow.agent.enabled", false);' | \
            'user_pref("browser.smartwindow.aitab.enabled", false);' | \
            'user_pref("browser.smartwindow.enabled", false);' | \
            'user_pref("browser.smartwindow.endpoint", "");' | \
            'user_pref("browser.smartwindow.firstrun.explainerURL", "");' | \
            'user_pref("browser.smartwindow.searchQuery.endpointURL", "");' | \
            'user_pref("browser.startup.page", 3);' | \
            'user_pref("browser.tabs.delayHidingAudioPlayingIconMS", 0);' | \
            'user_pref("browser.tabs.groups.enabled", false);' | \
            'user_pref("browser.tabs.groups.smart.enabled", false);' | \
            'user_pref("browser.tabs.groups.smart.userEnabled", false);' | \
            'user_pref("browser.tabs.splitView.enabled", false);' | \
            'user_pref("browser.theme.content-theme", 0);' | \
            'user_pref("browser.theme.toolbar-theme", 0);' | \
            'user_pref("browser.toolbars.bookmarks.visibility", "never");' | \
            'user_pref("browser.uiCustomization.state", "{\"placements\":{\"widget-overflow-fixed-list\":[],\"unified-extensions-area\":[],\"nav-bar\":[\"back-button\",\"forward-button\",\"vertical-spacer\",\"urlbar-container\",\"downloads-button\",\"reset-pbm-toolbar-button\",\"unified-extensions-button\",\"library-button\"],\"toolbar-menubar\":[\"menubar-items\"],\"TabsToolbar\":[\"tabbrowser-tabs\",\"new-tab-button\",\"smartwindow-group-tabs-button\",\"ai-window-toggle\"],\"vertical-tabs\":[],\"PersonalToolbar\":[\"import-button\",\"personal-bookmarks\"]},\"seen\":[\"reset-pbm-toolbar-button\",\"smartwindow-group-tabs-button\",\"ai-window-toggle\",\"developer-button\"],\"dirtyAreaCache\":[\"nav-bar\",\"TabsToolbar\",\"vertical-tabs\",\"PersonalToolbar\",\"toolbar-menubar\"],\"currentVersion\":28,\"newElementCount\":9}");' | \
            'user_pref("browser.uidensity", 1);' | \
            'user_pref("browser.urlbar.showSearchSuggestionsFirst", false);' | \
            'user_pref("browser.urlbar.speculativeConnect.enabled", false);' | \
            'user_pref("browser.urlbar.suggest.engines", false);' | \
            'user_pref("browser.urlbar.suggest.openpage", false);' | \
            'user_pref("browser.urlbar.suggest.quickactions", false);' | \
            'user_pref("browser.urlbar.suggest.recentsearches", false);' | \
            'user_pref("browser.warnOnQuitShortcut", false);' | \
            'user_pref("datareporting.healthreport.uploadEnabled", false);' | \
            'user_pref("datareporting.policy.dataSubmissionEnabled", false);' | \
            'user_pref("datareporting.usage.uploadEnabled", false);' | \
            'user_pref("devtools.accessibility.enabled", false);' | \
            'user_pref("doh-rollout.disable-heuristics", true);' | \
            'user_pref("dom.allow_cut_copy", false);' | \
            'user_pref("dom.security.https_only_mode", true);' | \
            'user_pref("dom.security.https_only_mode_ever_enabled", true);' | \
            'user_pref("dom.serviceWorkers.enabled", false);' | \
            'user_pref("extensions.activeThemeID", "firefox-compact-dark@mozilla.org");' | \
            'user_pref("extensions.formautofill.addresses.enabled", false);' | \
            'user_pref("extensions.formautofill.creditCards.enabled", false);' | \
            'user_pref("extensions.ml.enabled", false);' | \
            'user_pref("extensions.pictureinpicture.enable_picture_in_picture_overrides", false);' | \
            'user_pref("extensions.ui.dictionary.hidden", true);' | \
            'user_pref("extensions.ui.extension.hidden", false);' | \
            'user_pref("extensions.ui.locale.hidden", true);' | \
            'user_pref("extensions.ui.mlmodel.hidden", true);' | \
            'user_pref("extensions.ui.sitepermission.hidden", true);' | \
            'user_pref("extensions.webcompat.enable_shims", true);' | \
            'user_pref("extensions.webcompat.perform_injections", true);' | \
            'user_pref("font.default.x-cyrillic", "sans-serif");' | \
            'user_pref("font.default.x-western", "sans-serif");' | \
            'user_pref("font.language.group", "x-western");' | \
            'user_pref("font.minimum-size.x-cyrillic", 13);' | \
            'user_pref("font.minimum-size.x-western", 13);' | \
            'user_pref("font.name.monospace.x-cyrillic", "Source Code Pro");' | \
            'user_pref("font.name.monospace.x-western", "Source Code Pro");' | \
            'user_pref("font.size.monospace.x-cyrillic", 13);' | \
            'user_pref("font.size.monospace.x-western", 13);' | \
            'user_pref("general.smoothScroll", false);' | \
            'user_pref("media.autoplay.default", 5);' | \
            'user_pref("media.navigator.enabled", false);' | \
            'user_pref("media.peerconnection.enabled", false);' | \
            'user_pref("media.videocontrols.picture-in-picture.enabled", false);' | \
            'user_pref("media.videocontrols.picture-in-picture.video-toggle.enabled", false);' | \
            'user_pref("middlemouse.paste", false);' | \
            'user_pref("mousebutton.4th.enabled", false);' | \
            'user_pref("mousebutton.5th.enabled", false);' | \
            'user_pref("mousewheel.min_line_scroll_amount", 15);' | \
            'user_pref("network.dns.disablePrefetch", true);' | \
            'user_pref("network.http.speculative-parallel-limit", 0);' | \
            'user_pref("network.lna.blocking", true);' | \
            'user_pref("network.lna.block_trackers", true);' | \
            'user_pref("network.lna.enabled", true);' | \
            'user_pref("network.predictor.enabled", false);' | \
            'user_pref("network.prefetch-next", false);' | \
            'user_pref("network.protocol-handler.external.mailto", false);' | \
            'user_pref("network.proxy.socks5_remote_dns", false);' | \
            'user_pref("network.trr.mode", 5);' | \
            'user_pref("nimbus.telemetry.targetingContextEnabled", false);' | \
            'user_pref("permissions.default.desktop-notification", 2);' | \
            'user_pref("permissions.default.xr", 2);' | \
            'user_pref("privacy.bounceTrackingProtection.mode", 1);' | \
            'user_pref("privacy.globalprivacycontrol.enabled", true);' | \
            'user_pref("privacy.trackingprotection.allow_list.baseline.enabled", false);' | \
            'user_pref("privacy.trackingprotection.enabled", true);' | \
            'user_pref("reader.parse-on-load.enabled", false);' | \
            'user_pref("screenshots.browser.component.enabled", false);' | \
            'user_pref("security.OCSP.enabled", 0);' | \
            'user_pref("sidebar.visibility", "hide-sidebar");' | \
            'user_pref("signon.management.page.breach-alerts.enabled", false);' | \
            'user_pref("signon.rememberSignons", false);' | \
            'user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);' | \
            'user_pref("toolkit.telemetry.archive.enabled", false);' | \
            'user_pref("toolkit.telemetry.bhrPing.enabled", false);' | \
            'user_pref("toolkit.telemetry.enabled", false);' | \
            'user_pref("toolkit.telemetry.firstShutdownPing.enabled", false);' | \
            'user_pref("toolkit.telemetry.newProfilePing.enabled", false);' | \
            'user_pref("toolkit.telemetry.reportingpolicy.firstRun", false);' | \
            'user_pref("toolkit.telemetry.server", "");' | \
            'user_pref("toolkit.telemetry.shutdownPingSender.enabled", false);' | \
            'user_pref("toolkit.telemetry.unified", false);' | \
            'user_pref("trailhead.firstrun.didSeeAboutWelcome", true);' | \
            'user_pref("ui.key.menuAccessKey", 0);' | \
            'user_pref("ui.key.menuAccessKeyFocuses", false);')
                continue
            ;;
            # Stripped garbage values:
            'user_pref("app.normandy.migrationsApplied"'* | \
            'user_pref("app.normandy.user_id"'* | \
            'user_pref("app.update.lastUpdateTime.addon-background-update-timer"'* | \
            'user_pref("app.update.lastUpdateTime.browser-cleanup-thumbnails"'* | \
            'user_pref("app.update.lastUpdateTime.glean-addons-daily"'* | \
            'user_pref("app.update.lastUpdateTime.recipe-client-addon-run"'* | \
            'user_pref("app.update.lastUpdateTime.region-update-timer"'* | \
            'user_pref("app.update.lastUpdateTime.rs-experiment-loader-timer"'* | \
            'user_pref("app.update.lastUpdateTime.search-engine-update-timer"'* | \
            'user_pref("app.update.lastUpdateTime.services-settings-poll-changes"'* | \
            'user_pref("app.update.lastUpdateTime.suggest-ingest"'* | \
            'user_pref("app.update.lastUpdateTime.telemetry_modules_ping"'* | \
            'user_pref("app.update.lastUpdateTime.xpi-signature-verification"'* | \
            'user_pref("browser.bookmarks.defaultLocation"'* | \
            'user_pref("browser.bookmarks.editDialog.confirmationHintShowCount"'* | \
            'user_pref("browser.contentblocking.report.hide_vpn_banner"'* | \
            'user_pref("browser.contextual-services.contextId"'* | \
            'user_pref("browser.contextual-services.contextId.timestamp-in-seconds"'* | \
            'user_pref("browser.download.lastDir"'* | \
            'user_pref("browser.download.save_converter_index"'* | \
            'user_pref("browser.download.viewableInternally.typeWasRegistered.avif"'* | \
            'user_pref("browser.download.viewableInternally.typeWasRegistered.webp"'* | \
            'user_pref("browser.eme.ui.firstContentShown"'* | \
            'user_pref("browser.engagement.library-button.has-used"'* | \
            'user_pref("browser.firefox-view.feature-tour"'* | \
            'user_pref("browser.firefox-view.view-count"'* | \
            'user_pref("browser.ipProtection.locationListCache"'* | \
            'user_pref("browser.laterrun.bookkeeping.profileCreationTime"'* | \
            'user_pref("browser.laterrun.bookkeeping.sessionCount"'* | \
            'user_pref("browser.migration.version"'* | \
            'user_pref("browser.ml.chat.nimbus"'* | \
            'user_pref("browser.newtabpage.activity-stream.impressionId"'* | \
            'user_pref("browser.newtabpage.activity-stream.newtabWallpapers.user.enabled.migrated"'* | \
            'user_pref("browser.newtabpage.pinned"'* | \
            'user_pref("browser.newtabpage.storageVersion"'* | \
            'user_pref("browser.pageActions.persistedActions"'* | \
            'user_pref("browser.pagethumbnails.storage_version"'* | \
            'user_pref("browser.region.update.updated"'* | \
            'user_pref("browser.rights.3.shown"'* | \
            'user_pref("browser.safebrowsing.provider.google4.lastupdatetime"'* | \
            'user_pref("browser.safebrowsing.provider.google4.nextupdatetime"'* | \
            'user_pref("browser.safebrowsing.provider.mozilla.lastupdatetime"'* | \
            'user_pref("browser.safebrowsing.provider.mozilla.nextupdatetime"'* | \
            'user_pref("browser.search.region"'* | \
            'user_pref("browser.search.serpEventTelemetryCategorization.regionEnabled"'* | \
            'user_pref("browser.search.totalSearches"'* | \
            'user_pref("browser.sessionstore.upgradeBackup.latestBuildID"'* | \
            'user_pref("browser.shell.mostRecentDateSetAsDefault"'* | \
            'user_pref("browser.startup.couldRestoreSession.count"'* | \
            'user_pref("browser.startup.homepage_override.buildID"'* | \
            'user_pref("browser.startup.homepage_override.mstone"'* | \
            'user_pref("browser.startup.lastColdStartupCheck"'* | \
            'user_pref("browser.startup.upgradeDialog.version"'* | \
            'user_pref("browser.tabs.firefox-view.ui-state.opentabs.open"'* | \
            'user_pref("browser.tabs.firefox-view.ui-state.syncedtabs.open"'* | \
            'user_pref("browser.tabs.firefox-view.ui-state.tab-pickup.open"'* | \
            'user_pref("browser.tabs.inTitlebar"'* | \
            'user_pref("browser.termsofuse.prefMigrationCheck"'* | \
            'user_pref("browser.translations.mostRecentTargetLanguages"'* | \
            'user_pref("browser.translations.panelShown"'* | \
            'user_pref("browser.urlbar.lastUrlbarSearchSeconds"'* | \
            'user_pref("browser.urlbar.quicksuggest.migrationVersion"'* | \
            'user_pref("browser.urlbar.quicksuggest.scenario"'* | \
            'user_pref("browser.urlbar.recentsearches.lastDefaultChanged"'* | \
            'user_pref("captchadetection.hasUnsubmittedData"'* | \
            'user_pref("captchadetection.lastSubmission"'* | \
            'user_pref("datareporting.dau.cachedUsageProfileGroupID"'* | \
            'user_pref("datareporting.dau.cachedUsageProfileID"'* | \
            'user_pref("datareporting.policy.dataSubmissionPolicyAcceptedVersion"'* | \
            'user_pref("datareporting.policy.dataSubmissionPolicyNotifiedTime"'* | \
            'user_pref("devtools.debugger.pending-selected-location"'* | \
            'user_pref("devtools.everOpened"'* | \
            'user_pref("distribution.archlinux.bookmarksProcessed"'* | \
            'user_pref("distribution.iniFile.exists.appversion"'* | \
            'user_pref("distribution.iniFile.exists.value"'* | \
            'user_pref("doh-rollout.home-region"'* | \
            'user_pref("dom.push.userAgentID"'* | \
            'user_pref("extensions.blocklist.pingCountVersion"'* | \
            'user_pref("extensions.colorway-builtin-themes-cleanup"'* | \
            'user_pref("extensions.databaseSchema"'* | \
            'user_pref("extensions.formautofill.creditCards.reauth.optout"'* | \
            'user_pref("extensions.getAddons.cache.lastUpdate"'* | \
            'user_pref("extensions.getAddons.databaseSchema"'* | \
            'user_pref("extensions.lastAppBuildId"'* | \
            'user_pref("extensions.lastAppVersion"'* | \
            'user_pref("extensions.lastPlatformVersion"'* | \
            'user_pref("extensions.quarantinedDomains.list"'* | \
            'user_pref("extensions.systemAddonSet"'* | \
            'user_pref("extensions.ui.lastCategory"'* | \
            'user_pref("extensions.webextensions.uuids"'* | \
            'user_pref("identity.fxaccounts.commands.missed.last_fetch"'* | \
            'user_pref("identity.fxaccounts.lastSignedInUserHash"'* | \
            'user_pref("identity.fxaccounts.toolbar.accessed"'* | \
            'user_pref("identity.fxaccounts.toolbar.syncSetup.panelAccessed"'* | \
            'user_pref("idle.lastDailyNotification"'* | \
            'user_pref("media.gmp-gmpopenh264.abi"'* | \
            'user_pref("media.gmp-gmpopenh264.hashValue"'* | \
            'user_pref("media.gmp-gmpopenh264.lastDownload"'* | \
            'user_pref("media.gmp-gmpopenh264.lastDownloadFailReason"'* | \
            'user_pref("media.gmp-gmpopenh264.lastDownloadFailed"'* | \
            'user_pref("media.gmp-gmpopenh264.lastInstallStart"'* | \
            'user_pref("media.gmp-gmpopenh264.lastUpdate"'* | \
            'user_pref("media.gmp-gmpopenh264.version"'* | \
            'user_pref("media.gmp-manager.buildID"'* | \
            'user_pref("media.gmp-manager.lastCheck"'* | \
            'user_pref("media.gmp-manager.lastEmptyCheck"'* | \
            'user_pref("media.gmp-widevinecdm.abi"'* | \
            'user_pref("media.gmp-widevinecdm.hashValue"'* | \
            'user_pref("media.gmp-widevinecdm.lastDownload"'* | \
            'user_pref("media.gmp-widevinecdm.lastDownloadFailReason"'* | \
            'user_pref("media.gmp-widevinecdm.lastDownloadFailed"'* | \
            'user_pref("media.gmp-widevinecdm.lastInstallStart"'* | \
            'user_pref("media.gmp-widevinecdm.lastUpdate"'* | \
            'user_pref("media.gmp-widevinecdm.version"'* | \
            'user_pref("media.gmp.storage.version.observed"'* | \
            'user_pref("network.cookie.CHIPS.lastMigrateDatabase"'* | \
            'user_pref("network.cookie.validation.lastEpoch"'* | \
            'user_pref("nimbus.firstUpdateComplete"'* | \
            'user_pref("nimbus.migrations.after-remote-settings-update"'* | \
            'user_pref("nimbus.migrations.after-store-initialized"'* | \
            'user_pref("nimbus.migrations.init-started"'* | \
            'user_pref("nimbus.profileId"'* | \
            'user_pref("pdfjs.enabledCache.state"'* | \
            'user_pref("pdfjs.migrationVersion"'* | \
            'user_pref("places.database.lastMaintenance"'* | \
            'user_pref("pref.privacy.disable_button.cookie_exceptions"'* | \
            'user_pref("pref.privacy.disable_button.tracking_protection_exceptions"'* | \
            'user_pref("privacy.purge_trackers.date_in_cookie_database"'* | \
            'user_pref("privacy.purge_trackers.last_purge"'* | \
            'user_pref("privacy.trackingprotection.allow_list.hasMigratedCategoryPrefs"'* | \
            'user_pref("security.sandbox.content.tempDirSuffix"'* | \
            'user_pref("services.settings.base_attachments_url"'* | \
            'user_pref("services.settings.blocklists.addons-bloomfilters.last_check"'* | \
            'user_pref("services.settings.blocklists.gfx.last_check"'* | \
            'user_pref("services.settings.clock_skew_seconds"'* | \
            'user_pref("services.settings.last_etag"'* | \
            'user_pref("services.settings.last_update_seconds"'* | \
            'user_pref("services.settings.main.addons-data-leak-blocker-domains.last_check"'* | \
            'user_pref("services.settings.main.addons-manager-settings.last_check"'* | \
            'user_pref("services.settings.main.ai-window-prompts.last_check"'* | \
            'user_pref("services.settings.main.anti-tracking-url-decoration.last_check"'* | \
            'user_pref("services.settings.main.bounce-tracking-protection-exceptions.last_check"'* | \
            'user_pref("services.settings.main.cfr.last_check"'* | \
            'user_pref("services.settings.main.cookie-banner-rules-list.last_check"'* | \
            'user_pref("services.settings.main.crash-reports-ondemand.last_check"'* | \
            'user_pref("services.settings.main.devtools-compatibility-browsers.last_check"'* | \
            'user_pref("services.settings.main.devtools-devices.last_check"'* | \
            'user_pref("services.settings.main.doh-config.last_check"'* | \
            'user_pref("services.settings.main.doh-providers.last_check"'* | \
            'user_pref("services.settings.main.fingerprinting-protection-overrides.last_check"'* | \
            'user_pref("services.settings.main.fxmonitor-breaches.last_check"'* | \
            'user_pref("services.settings.main.hijack-blocklists.last_check"'* | \
            'user_pref("services.settings.main.language-dictionaries.last_check"'* | \
            'user_pref("services.settings.main.message-groups.last_check"'* | \
            'user_pref("services.settings.main.moz-essential-domain-fallbacks.last_check"'* | \
            'user_pref("services.settings.main.ms-action-allowlists.last_check"'* | \
            'user_pref("services.settings.main.ms-language-packs.last_check"'* | \
            'user_pref("services.settings.main.newtab-frecency-boosted-sponsors.last_check"'* | \
            'user_pref("services.settings.main.newtab-section-layouts.last_check"'* | \
            'user_pref("services.settings.main.newtab-sections-ordering.last_check"'* | \
            'user_pref("services.settings.main.newtab-wallpapers-v2.last_check"'* | \
            'user_pref("services.settings.main.nimbus-desktop-experiments.last_check"'* | \
            'user_pref("services.settings.main.nimbus-secure-experiments.last_check"'* | \
            'user_pref("services.settings.main.normandy-recipes-capabilities.last_check"'* | \
            'user_pref("services.settings.main.partitioning-exempt-urls.last_check"'* | \
            'user_pref("services.settings.main.password-recipes.last_check"'* | \
            'user_pref("services.settings.main.password-rules.last_check"'* | \
            'user_pref("services.settings.main.pioneer-study-addons-v1.last_check"'* | \
            'user_pref("services.settings.main.public-suffix-list.last_check"'* | \
            'user_pref("services.settings.main.query-stripping.last_check"'* | \
            'user_pref("services.settings.main.remote-permissions.last_check"'* | \
            'user_pref("services.settings.main.search-categorization.last_check"'* | \
            'user_pref("services.settings.main.search-config-icons.last_check"'* | \
            'user_pref("services.settings.main.search-config-overrides-v2.last_check"'* | \
            'user_pref("services.settings.main.search-config-overrides.last_check"'* | \
            'user_pref("services.settings.main.search-config-v2.last_check"'* | \
            'user_pref("services.settings.main.search-config-v3.last_check"'* | \
            'user_pref("services.settings.main.search-config.last_check"'* | \
            'user_pref("services.settings.main.search-default-override-allowlist.last_check"'* | \
            'user_pref("services.settings.main.search-telemetry-v2.last_check"'* | \
            'user_pref("services.settings.main.sites-classification.last_check"'* | \
            'user_pref("services.settings.main.third-party-cookie-blocking-exempt-urls.last_check"'* | \
            'user_pref("services.settings.main.tippytop.last_check"'* | \
            'user_pref("services.settings.main.top-sites.last_check"'* | \
            'user_pref("services.settings.main.tracking-protection-lists.last_check"'* | \
            'user_pref("services.settings.main.translations-identification-models.last_check"'* | \
            'user_pref("services.settings.main.translations-models.last_check"'* | \
            'user_pref("services.settings.main.translations-models-v2.last_check"'* | \
            'user_pref("services.settings.main.translations-wasm.last_check"'* | \
            'user_pref("services.settings.main.url-classifier-exceptions.last_check"'* | \
            'user_pref("services.settings.main.url-classifier-skip-urls.last_check"'* | \
            'user_pref("services.settings.main.url-parser-default-unknown-schemes-interventions.last_check"'* | \
            'user_pref("services.settings.main.urlbar-persisted-search-terms.last_check"'* | \
            'user_pref("services.settings.main.vpn-serverlist.last_check"'* | \
            'user_pref("services.settings.main.webcompat-interventions.last_check"'* | \
            'user_pref("services.settings.main.websites-with-shared-credential-backends.last_check"'* | \
            'user_pref("services.settings.main.whats-new-panel.last_check"'* | \
            'user_pref("services.settings.security-state.cert-revocations.last_check"'* | \
            'user_pref("services.settings.security-state.intermediates.last_check"'* | \
            'user_pref("services.settings.security-state.onecrl.last_check"'* | \
            'user_pref("services.sync.clients.lastSync"'* | \
            'user_pref("services.sync.globalScore"'* | \
            'user_pref("services.sync.lastversion"'* | \
            'user_pref("services.sync.nextSync"'* | \
            'user_pref("sidebar.backupState"'* | \
            'user_pref("sidebar.main.tools"'* | \
            'user_pref("sidebar.nimbus"'* | \
            'user_pref("sidebar.notification.badge.aichat"'* | \
            'user_pref("signon.management.page.os-auth.optout"'* | \
            'user_pref("signon.storage.rust.restoreAttemptsVersion"'* | \
            'user_pref("signon.storage.rust.restoreVersion"'* | \
            'user_pref("storage.vacuum.last.content-prefs.sqlite"'* | \
            'user_pref("storage.vacuum.last.index"'* | \
            'user_pref("storage.vacuum.last.places.sqlite"'* | \
            'user_pref("toolkit.profiles.storeID"'* | \
            'user_pref("toolkit.startup.last_success"'* | \
            'user_pref("toolkit.telemetry.cachedClientID"'* | \
            'user_pref("toolkit.telemetry.cachedProfileGroupID"'* | \
            'user_pref("toolkit.telemetry.pioneer-new-studies-available"'* | \
            'user_pref("toolkit.telemetry.previousBuildID"'*)
                continue
            ;;
        esac

        printf "%s\n" "$LINE"
    done < "$PREFS"
)
fi

# Profile directory cleanup.
if [ "$CLEANED_PREFS" ]; then
    printf "%s\n" "$CLEANED_PREFS" > "$PREFS"
fi
rm -rf \
    "$1"/bookmarkbackups \
    "$1"/crashes \
    "$1"/datareporting \
    "$1"/extensions \
    "$1"/extension-store \
    "$1"/extension-store-menus \
    "$1"/gmp-gmpopenh264 \
    "$1"/gmp-widevinecdm \
    "$1"/minidumps \
    "$1"/saved-telemetry-pings \
    "$1"/security_state \
    "$1"/sessionstore-backups \
    "$1"/sessionstore-logs \
    "$1"/settings \
    "$1"/storage \
    "$1"/.parentlock \
    "$1"/addons.json \
    "$1"/addonStartup.json.lz4 \
    "$1"/AlternateServices.bin \
    "$1"/bounce-tracking-protection.sqlite \
    "$1"/broadcast-listeners.json \
    "$1"/cert9.db \
    "$1"/cert_override.txt \
    "$1"/chat-store.sqlite \
    "$1"/chat-store.sqlite-wal \
    "$1"/compatibility.ini \
    "$1"/containers.json \
    "$1"/content-prefs.sqlite \
    "$1"/content-prefs.sqlite-wal \
    "$1"/cookies.sqlite \
    "$1"/cookies.sqlite-wal \
    "$1"/domain_to_categories.sqlite \
    "$1"/domain_to_categories.sqlite-journal \
    "$1"/enumerate_devices.txt \
    "$1"/ExperimentStoreData.json \
    "$1"/extension-preferences.json \
    "$1"/extension-settings.json \
    "$1"/extensions.json \
    "$1"/favicons.sqlite \
    "$1"/favicons.sqlite-wal \
    "$1"/formhistory.sqlite \
    "$1"/handlers.json \
    "$1"/key4.db \
    "$1"/lock \
    "$1"/logins.db \
    "$1"/permissions.sqlite \
    "$1"/pkcs11.txt \
    "$1"/places.sqlite \
    "$1"/places.sqlite-wal \
    "$1"/protections.sqlite \
    "$1"/search.json.mozlz4 \
    "$1"/sessionCheckpoints.json \
    "$1"/sessionstore.jsonlz4 \
    "$1"/SiteSecurityServiceState.bin \
    "$1"/storage-sync-v2.sqlite \
    "$1"/storage.sqlite \
    "$1"/suggest.sqlite \
    "$1"/suggest.sqlite-shm \
    "$1"/suggest.sqlite-wal \
    "$1"/webappsstore.sqlite \
    "$1"/webappsstore.sqlite-wal \
    "$1"/xulstore.json

# Our configuration.
[ ! -e "$1"/chrome ] && mkdir "$1"/chrome || :
printf "%s" \
'/* Remove close button from tabs */
.tabbrowser-tab:not([pinned]) .tab-close-button { display:none !important; }

/* Remove fullscreen transition animation */
#navigator-toolbox[fullscreenShouldAnimate] { transition:none !important; }

/* Remove close button at the end of toolbar */
.titlebar-close,
#titlebar .titlebar-close,
.titlebar-buttonbox .titlebar-close {
  display: none !important;
  visibility: hidden !important;
  pointer-events: none !important;
}

/* Remove navigation controls from the context menu */
#context-navigation,
#context-sep-navigation {
  display: none !important;
}

/* Remove "Print Selection" from the context menu */
#context-print-selection {
  display: none !important;
}

/* Remove "Send to Mobile" from the context menu */
#context-sendpagetodevice,
#context-sep-sendpagetodevice,
#context-sendlinktodevice,
#context-sep-sendlinktodevice,
#context_sendTabToDevice,
#context_sendTabToDeviceSeparator {
  display: none !important;
}

/* Remove rounded corners */
:root {
  --border-radius-small: 0 !important;
  --border-radius-medium: 0 !important;
  --border-radius-large: 0 !important;
  --border-radius-xlarge: 0 !important;
  --border-radius-circle: 0 !important;
}

/* Tabs/Navbar/Bar color */
#navigator-toolbox,
#nav-bar,
#TabsToolbar,
#PersonalToolbar,
#titlebar {
    background: #131215 !important;
}

/* Active tab border color */
#TabsToolbar .tabbrowser-tab[selected] .tab-background {
    border-color: #287D96 !important;
}

/* Remove address bar focused border/color */
.urlbar {
    --urlbar-input-container-border-width-open: 0px !important;
}

/* Tabs size */
#tabbrowser-tabs,
#tabbrowser-tabs > .tabbrowser-arrowscrollbox,
#tabbrowser-tabs .tabbrowser-tab,
.tab-stack,
.tab-content,
#TabsToolbar {
    min-height: 32px !important;
    max-height: 32px !important;
    height: 32px !important;
}

#nav-bar {
    min-height: 21px !important;
    height: 21px !important;
    padding-block: 0 !important;
}

/* Address bar size */
#urlbar {
    min-height: 21px !important;
    height: 21px !important;
}

/* Remove clock icon from website icons in Firefox Suggest */
.urlbarView-row[type*="history"] {
    & .urlbarView-favicon {
        mask-image: none !important;
    }
    & .urlbarView-type-icon {
        display: none !important;
    }
}
' > "$1"/chrome/userChrome.css
printf "%s" \
'{
  "key_newNavigatorTab": {
    "modifiers": "alt",
    "key": "Z"
  },
  "key_restoreLastClosedTabOrWindowOrSession": {
    "modifiers": "alt",
    "key": "X"
  },
  "key_toggleMute": {
    "modifiers": "alt",
    "key": "A"
  },
  "key_close": {
    "modifiers": "alt",
    "key": "Q"
  },
  "key_selectLastTab": {
    "modifiers": "accel",
    "keycode": "VK_TAB"
  }
}
' > "$1"/customKeys.json
printf "%s" \
'user_pref("accessibility.force_disabled", 1);
user_pref("app.normandy.enabled", false);
user_pref("app.normandy.first_run", false);
user_pref("app.shield.optoutstudies.enabled", false);
user_pref("app.update.auto", false);
user_pref("apz.one_touch_pinch.enabled", false);
user_pref("browser.aboutConfig.showWarning", false);
user_pref("browser.aboutwelcome.enabled", false);
user_pref("browser.cache.disk.enable", false);
user_pref("browser.cache.memory.enable", false);
user_pref("browser.contentblocking.category", "strict");
user_pref("browser.ctrlTab.sortByRecentlyUsed", true);
user_pref("browser.display.document_color_use", 0);
user_pref("browser.display.use_document_fonts", 0);
user_pref("browser.download.dir", "/tmp");
user_pref("browser.download.folderList", 2);
user_pref("browser.download.open_pdf_attachments_inline", true);
user_pref("browser.ipProtection.enabled", false);
user_pref("browser.ipProtection.autoStartEnabled", false);
user_pref("browser.ipProtection.autoStartPrivateEnabled", false);
user_pref("browser.ipProtection.autoRestoreEnabled", false);
user_pref("browser.ipProtection.userEnabled", false);
user_pref("browser.laterrun.enabled", false);
user_pref("browser.ml.chat.enabled", false);
user_pref("browser.ml.chat.menu", false);
user_pref("browser.ml.chat.page", false);
user_pref("browser.ml.enable", false);
user_pref("browser.ml.linkPreview.enabled", false);
user_pref("browser.newtabpage.activity-stream.asrouter.userprefs.cfr.addons", false);
user_pref("browser.newtabpage.activity-stream.asrouter.userprefs.cfr.features", false);
user_pref("browser.newtabpage.activity-stream.feeds.smartshortcutsfeed", false);
user_pref("browser.newtabpage.activity-stream.feeds.telemetry", false);
user_pref("browser.newtabpage.activity-stream.feeds.topsites", false);
user_pref("browser.newtabpage.activity-stream.images.smart", false);
user_pref("browser.newtabpage.activity-stream.showSponsoredCheckboxes", false);
user_pref("browser.newtabpage.activity-stream.showSponsoredTopSites", false);
user_pref("browser.newtabpage.activity-stream.system.showWeatherOptIn", false);
user_pref("browser.newtabpage.activity-stream.telemetry", false);
user_pref("browser.nova.enabled", false);
user_pref("browser.places.speculativeConnect.enabled", false);
user_pref("browser.preferences.experimental.hidden", false);
user_pref("browser.safebrowsing.allowOverride", false);
user_pref("browser.safebrowsing.blockedURIs.enabled", false);
user_pref("browser.safebrowsing.downloads.enabled", false);
user_pref("browser.safebrowsing.downloads.remote.enabled", false);
user_pref("browser.safebrowsing.malware.enabled", false);
user_pref("browser.safebrowsing.phishing.enabled", false);
user_pref("browser.sessionstore.interval", 120000);
user_pref("browser.sessionstore.max_tabs_undo", 10);
user_pref("browser.sessionstore.privacy_level", 2);
user_pref("browser.smartwindow.agent.enabled", false);
user_pref("browser.smartwindow.aitab.enabled", false);
user_pref("browser.smartwindow.enabled", false);
user_pref("browser.smartwindow.endpoint", "");
user_pref("browser.smartwindow.firstrun.explainerURL", "");
user_pref("browser.smartwindow.searchQuery.endpointURL", "");
user_pref("browser.startup.page", 3);
user_pref("browser.tabs.delayHidingAudioPlayingIconMS", 0);
user_pref("browser.tabs.groups.enabled", false);
user_pref("browser.tabs.groups.smart.enabled", false);
user_pref("browser.tabs.groups.smart.userEnabled", false);
user_pref("browser.tabs.splitView.enabled", false);
user_pref("browser.theme.content-theme", 0);
user_pref("browser.theme.toolbar-theme", 0);
user_pref("browser.toolbars.bookmarks.visibility", "never");
user_pref("browser.uiCustomization.state", "{\"placements\":{\"widget-overflow-fixed-list\":[],\"unified-extensions-area\":[],\"nav-bar\":[\"back-button\",\"forward-button\",\"vertical-spacer\",\"urlbar-container\",\"downloads-button\",\"reset-pbm-toolbar-button\",\"unified-extensions-button\",\"library-button\"],\"toolbar-menubar\":[\"menubar-items\"],\"TabsToolbar\":[\"tabbrowser-tabs\",\"new-tab-button\",\"smartwindow-group-tabs-button\",\"ai-window-toggle\"],\"vertical-tabs\":[],\"PersonalToolbar\":[\"import-button\",\"personal-bookmarks\"]},\"seen\":[\"reset-pbm-toolbar-button\",\"smartwindow-group-tabs-button\",\"ai-window-toggle\",\"developer-button\"],\"dirtyAreaCache\":[\"nav-bar\",\"TabsToolbar\",\"vertical-tabs\",\"PersonalToolbar\",\"toolbar-menubar\"],\"currentVersion\":28,\"newElementCount\":9}");
user_pref("browser.uidensity", 1);
user_pref("browser.urlbar.showSearchSuggestionsFirst", false);
user_pref("browser.urlbar.speculativeConnect.enabled", false);
user_pref("browser.urlbar.suggest.engines", false);
user_pref("browser.urlbar.suggest.openpage", false);
user_pref("browser.urlbar.suggest.quickactions", false);
user_pref("browser.urlbar.suggest.recentsearches", false);
user_pref("browser.warnOnQuitShortcut", false);
user_pref("datareporting.healthreport.uploadEnabled", false);
user_pref("datareporting.policy.dataSubmissionEnabled", false);
user_pref("datareporting.usage.uploadEnabled", false);
user_pref("devtools.accessibility.enabled", false);
user_pref("doh-rollout.disable-heuristics", true);
user_pref("dom.allow_cut_copy", false);
user_pref("dom.security.https_only_mode", true);
user_pref("dom.security.https_only_mode_ever_enabled", true);
user_pref("dom.serviceWorkers.enabled", false);
user_pref("extensions.activeThemeID", "firefox-compact-dark@mozilla.org");
user_pref("extensions.formautofill.addresses.enabled", false);
user_pref("extensions.formautofill.creditCards.enabled", false);
user_pref("extensions.ml.enabled", false);
user_pref("extensions.pictureinpicture.enable_picture_in_picture_overrides", false);
user_pref("extensions.ui.dictionary.hidden", true);
user_pref("extensions.ui.extension.hidden", false);
user_pref("extensions.ui.locale.hidden", true);
user_pref("extensions.ui.mlmodel.hidden", true);
user_pref("extensions.ui.sitepermission.hidden", true);
user_pref("extensions.webcompat.enable_shims", true);
user_pref("extensions.webcompat.perform_injections", true);
user_pref("font.default.x-cyrillic", "sans-serif");
user_pref("font.default.x-western", "sans-serif");
user_pref("font.language.group", "x-western");
user_pref("font.minimum-size.x-cyrillic", 13);
user_pref("font.minimum-size.x-western", 13);
user_pref("font.name.monospace.x-cyrillic", "Source Code Pro");
user_pref("font.name.monospace.x-western", "Source Code Pro");
user_pref("font.size.monospace.x-cyrillic", 13);
user_pref("font.size.monospace.x-western", 13);
user_pref("general.smoothScroll", false);
user_pref("media.autoplay.default", 5);
user_pref("media.navigator.enabled", false);
user_pref("media.peerconnection.enabled", false);
user_pref("media.videocontrols.picture-in-picture.enabled", false);
user_pref("media.videocontrols.picture-in-picture.video-toggle.enabled", false);
user_pref("middlemouse.paste", false);
user_pref("mousebutton.4th.enabled", false);
user_pref("mousebutton.5th.enabled", false);
user_pref("mousewheel.min_line_scroll_amount", 15);
user_pref("network.dns.disablePrefetch", true);
user_pref("network.http.speculative-parallel-limit", 0);
user_pref("network.lna.blocking", true);
user_pref("network.lna.block_trackers", true);
user_pref("network.lna.enabled", true);
user_pref("network.predictor.enabled", false);
user_pref("network.prefetch-next", false);
user_pref("network.protocol-handler.external.mailto", false);
user_pref("network.proxy.socks5_remote_dns", false);
user_pref("network.trr.mode", 5);
user_pref("nimbus.telemetry.targetingContextEnabled", false);
user_pref("permissions.default.desktop-notification", 2);
user_pref("permissions.default.xr", 2);
user_pref("privacy.bounceTrackingProtection.mode", 1);
user_pref("privacy.globalprivacycontrol.enabled", true);
user_pref("privacy.trackingprotection.allow_list.baseline.enabled", false);
user_pref("privacy.trackingprotection.enabled", true);
user_pref("reader.parse-on-load.enabled", false);
user_pref("screenshots.browser.component.enabled", false);
user_pref("security.OCSP.enabled", 0);
user_pref("sidebar.visibility", "hide-sidebar");
user_pref("signon.management.page.breach-alerts.enabled", false);
user_pref("signon.rememberSignons", false);
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
user_pref("toolkit.telemetry.archive.enabled", false);
user_pref("toolkit.telemetry.bhrPing.enabled", false);
user_pref("toolkit.telemetry.enabled", false);
user_pref("toolkit.telemetry.firstShutdownPing.enabled", false);
user_pref("toolkit.telemetry.newProfilePing.enabled", false);
user_pref("toolkit.telemetry.reportingpolicy.firstRun", false);
user_pref("toolkit.telemetry.server", "");
user_pref("toolkit.telemetry.shutdownPingSender.enabled", false);
user_pref("toolkit.telemetry.unified", false);
user_pref("trailhead.firstrun.didSeeAboutWelcome", true);
user_pref("ui.key.menuAccessKey", 0);
user_pref("ui.key.menuAccessKeyFocuses", false);
' > "$1"/user.js
