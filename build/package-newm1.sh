#!/bin/bash
# r12-test daily build (microG; Unicom LTE-only 0021; 0019; 0020 diag off) for the NEW M1 unit, single package.
# out/ system/product/vbmeta_system + fb19 boot + the unit's own factory vendor_a/system_b/
# vbmeta_vendor_a and unit-specific root vbmeta_a (testkey, new-unit dtbo digest) from r8-newm1.
# Offline only; no device access.
set -euo pipefail
root=${PASSPORT_M1_ROOT}
src="$root/android16/source"
out="$src/out/target/product/m1"
unit="$root/android16/artifacts/android16-crdroid-20261225-k419-r8-newm1"
ref="$root/android16/artifacts/android16-crdroid-20261225-k419-r10-newm1"
dest="$root/android16/artifacts/android16-crdroid-20261229-k419-r12test-newm1"
fb19="$root/kernel419-upgrade-4.19.321/candidate-g0-gnu-fb19-20261228/g0-gnu-fb19-boot.signed.img"
export PATH="$src/out/host/linux-x86/bin:$PATH"
mkdir "$dest"; mkdir "$dest"/{inputs,avb}
for part in system product; do
    if file "$out/$part.img" | grep -q 'Android sparse image'; then
        simg2img "$out/$part.img" "$dest/inputs/${part}_a.img"
    else
        cp --reflink=auto --sparse=always "$out/$part.img" "$dest/inputs/${part}_a.img"
    fi
done
cp "$out/vbmeta_system.img" "$dest/vbmeta_system_a.img"
truncate --reference="$ref/vbmeta_system_a.img" "$dest/vbmeta_system_a.img"
cp --reflink=auto "$fb19" "$dest/boot_a.img"
cp --reflink=auto "$unit/vbmeta_a.img" "$dest/vbmeta_a.img"
cp --reflink=auto "$unit/vbmeta_vendor_a.img" "$dest/vbmeta_vendor_a.img"
for f in vendor_a.unit.img system_b.unit.img dtbo_a.unit.payload.img; do cp --reflink=auto "$unit/inputs/$f" "$dest/inputs/$f"; done
for p in boot vbmeta vbmeta_system vbmeta_vendor; do ln -s "../${p}_a.img" "$dest/avb/$p.img"; done
ln -s ../inputs/dtbo_a.unit.payload.img "$dest/avb/dtbo.img"
ln -s ../inputs/vendor_a.unit.img "$dest/avb/vendor.img"
ln -s ../inputs/system_a.img "$dest/avb/system.img"
ln -s ../inputs/product_a.img "$dest/avb/product.img"
avbtool verify_image --image "$dest/avb/vbmeta.img" --follow_chain_partitions > "$dest/avb/verification.log" 2>&1
python "$root/android15/build/pack_super.py" --system "$dest/inputs/system_a.img" --product "$dest/inputs/product_a.img" \
    --stock-vendor "$dest/inputs/vendor_a.unit.img" --stock-system-b "$dest/inputs/system_b.unit.img" \
    --expect-system-b-size 189734912 --output "$dest/super.img" --verify-unpack
( cd "$dest"; sha256sum boot_a.img vbmeta_a.img vbmeta_system_a.img vbmeta_vendor_a.img super.img > SHA256SUMS; sha256sum -c SHA256SUMS )
