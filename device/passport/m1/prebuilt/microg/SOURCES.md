# microG prebuilts (fetched 2026-12-28 by rom-host)
| file | package | version | source | sha256 | signer sha256 | license |
|---|---|---|---|---|---|---|
| GmsCore.apk | com.google.android.gms | 0.3.19.252432 (252432038) | https://microg.org/fdroid/repo/com.google.android.gms-252432038.apk | 9538d04e2a9dec0d4bc6bf1fdc6f10fa1d538633b5c2bef828f4225ab3fe2390 | 9bd06727e62796c0130eb6dab39b73157451582cbd138e86c468acc395d14165 | Apache-2.0 (github.com/microg/GmsCore) |
| MicrogCompanion.apk | com.android.vending | 0.3.19.52225 (85222538) | https://microg.org/fdroid/repo/com.android.vending-85222538.apk | 8d4cd000ea32321e6a26f5aa81781d38f9a245420a46061122564b7d284fc82e | 9bd06727e62796c0130eb6dab39b73157451582cbd138e86c468acc395d14165 | Apache-2.0 (github.com/microg/FakeStore) |

Verification: APK sha256 equals the hash in the repo index-v1.json; signer verified with apksigner and
equals the fingerprint published on https://microg.org/download.html and /fdroid.html.
index-v1.jar is signed by the repo key 9BD06727...D14165 (same as the APK signer) and its index-v1.json hashes match;
the JDK flags the jar signature algorithm as weak (SHA-1), so trust rests mainly on the APK v2/v3 signer check above.
lib/arm64/*.so are extracted unchanged from GmsCore.apk lib/arm64-v8a (LIBS-arm64.SHA256SUMS).
