# FOSS app prebuilts (fetched 2026-12-28 by rom-host, F-Droid main repo)
| file | package | version | sha256 | signer sha256 | license | source code |
|---|---|---|---|---|---|---|
| AuroraStore.apk | com.aurora.store | 4.8.6 (78) | 83ead2873f1615e4ac87eafcba80dfb3f8c3969849f05faf1bcebeb9c1be2267 | 5c83c7672b929955dc0a1db89a5e6ae4389e2eae7ec939956041694e5815f532 | GPL-3.0-or-later | https://gitlab.com/AuroraOSS/AuroraStore |
| Droidify.apk | com.looker.droidify | 0.7.8 (780) | bb23d12e8b82a5cba906e61def49dc39c11468d2333633a72e107ca422e8f879 | b4f1c8a81e4b9f6e02638e93bead56656502c21fb95c8d3ec93d0cdd1f6e0d3f | GPL-3.0-or-later | https://github.com/Droid-ify/client |
| Obtainium.apk | dev.imranr.obtainium.fdroid | 1.7.4 (23623) | fe6fdfec826f50cd565e5480ae051cc5883fc65ab2ec89f3b6fd949f2e8d6e1f | b353601f6a1d5fd6603ae2f50be80cf301367b86b6ab8b1f66243da96cd57362 | GPL-3.0-only | https://github.com/ImranR98/Obtainium |
| Ntfy.apk | io.heckel.ntfy | 1.25.2 (63) | b4baa6f668bd57ad5df3b4e0e769165dcf25c5ee19fdb04f78077ee819616f2a | 76e94d8e04706c5b99064c23210d8ca9910608abae8f3e972b41e388391646e0 | Apache-2.0 | https://github.com/binwiederhier/ntfy-android |
| FossifyMessages.apk | org.fossify.messages | 1.10.3 (27) | 76cb0756d22fae9b8b24683d550d7391963b9b856d331dd536f74de8bf628674 | affdb124d3f4720c2f98dbca9eacba0514fba4306e20a2786c861c3c0d6ff292 | GPL-3.0 | https://github.com/FossifyOrg/Messages (tag 1.10.3, commit 60f3557be0cb5d8dfe472f2434a224236eb6620a) |
| DAVx5.apk | at.bitfire.davdroid | 4.5.24.1-ose (405240100) | 613c687e3e69a07509aac20daabc3a30bb6cf5bdc40cdddb77ae310f10ae7b8c | 8b48e676a6864967791783c1d8d0fc0dd6d2ce33e1fb36787793ecd086d44707 | GPL-3.0 | https://github.com/bitfireAT/davx5-ose (tag v4.5.24.1-ose, commit db126a24ae203219e0f674c652c0c91bffd60c8b) |

Verification: entry.jar signed by the F-Droid repo key (SHA-256 43:23:8D:51:...:C9:CC:AB);
entry.json index-v2 sha256 3e3a9cad... equals the downloaded index-v2.json; each APK sha256 equals index-v2.
F-Droid builds chosen (not GitHub releases) because Droid-ify updates from the same repo with the same signer.
GitHub builds of Droid-ify and ntfy are signed with different keys; Obtainium's GitHub and F-Droid signers match.
Aurora Store does not auto-login; the user chooses anonymous or a personal account.

FossifyMessages.apk: GitHub release asset messages-27-foss-release.apk and https://f-droid.org/repo/org.fossify.messages_27.apk are byte-identical (same sha256, same developer signer). APK Signature Scheme v2 only; extractNativeLibs=false with stored, 4-byte-aligned libs, so it runs as a bundled app without lib extraction. Default SMS role via PassportMicrogSmsOverlay (config_defaultSms), microG product only.

DAVx5.apk: https://f-droid.org/repo/at.bitfire.davdroid_405240100.apk (F-Droid build, signed by the F-Droid repo signer, APK Signature Scheme v2+v3). It matches the copy device-flash installed on the new M1 byte for byte. Stored, 4-byte-aligned arm64 libs, so no lib extraction is needed. Optional CalDAV/CardDAV sync tool: the ROM preconfigures no account, OAuth, sync or special permission, and it replaces neither Contacts nor Etar. Google sign-in happens on Google's own page and is sometimes refused; Google contact labels and sync are not claimed as tested.
