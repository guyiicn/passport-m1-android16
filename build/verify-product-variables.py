#!/usr/bin/env python3
"""Verify actual Soong dump variables before attempting Passport image builds."""
from pathlib import Path
import argparse,shlex,json
p=argparse.ArgumentParser();p.add_argument('variables',type=Path);p.add_argument('--out',type=Path,required=True);p.add_argument('--product',default='lineage_passport_m1_gapps');a=p.parse_args();values={}
for line in a.variables.read_text().splitlines():
    if '=' not in line:continue
    parts=shlex.split(line)
    if len(parts)!=1:raise RuntimeError('Unexpected dumpvars line: '+line)
    key,value=parts[0].split('=',1);values[key]=value
expected={'BUILDING_GSI':'true','BUILDING_LINEAGE_GSI':'true','TARGET_PRODUCT':a.product,'TARGET_DEVICE':'m1','PLATFORM_SDK_VERSION':'36','TARGET_ARCH':'arm64','TARGET_2ND_ARCH':'arm','PRODUCT_SHIPPING_API_LEVEL':'31','TARGET_COPY_OUT_PRODUCT':'product','TARGET_COPY_OUT_SYSTEM_EXT':'system/system_ext','BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE':'ext4','BOARD_PRODUCTIMAGE_FILE_SYSTEM_TYPE':'ext4','PRODUCT_BUILD_PRODUCT_IMAGE':'true','PRODUCT_BUILD_VENDOR_IMAGE':'false','PRODUCT_BUILD_BOOT_IMAGE':'false','WITH_GMS':'false','BOARD_SYSTEMIMAGE_PARTITION_SIZE':''}
for key,value in expected.items():
    if values.get(key)!=value:raise RuntimeError(f'{key}: expected {value!r}, got {values.get(key)!r}')
assert values['PLATFORM_VERSION'].startswith('16'),values['PLATFORM_VERSION']
packages=set(values['PRODUCT_PACKAGES'].split());common={'HarpocratLatinIME','PassportKeyboardSync','PassportDisplayOverlay'}
if a.product.endswith('_microg'):
 required=common|{'MicrogGmsCore','MicrogCompanion','AuroraStore','Droidify','Obtainium','Ntfy','FossifyMessages','PassportMicrogSmsOverlay','DAVx5','PassportMicrogWallpaperOverlay'};forbidden={'GmsCore','GoogleServicesFramework','Phonesky','PrebuiltGmsCore','Velvet','SetupWizardPrebuilt'}
else:
 required=common|{'GmsCore','GoogleServicesFramework','Phonesky','SetupWizard'};forbidden=set()
assert required<=packages,required-packages
assert not (forbidden&packages),forbidden&packages
assert set(values['BOARD_AVB_VBMETA_SYSTEM'].split())=={'system','product'}
props=values['PRODUCT_PRODUCT_PROPERTIES'].split()
for prop in ['ro.sf.lcd_density=412','persist.settings.large_screen_opt.enabled=false','persist.sys.passport.rotation.use_accel=true']:assert prop in props,prop
assert 'ro.passport.default_ime=com.blackberry.keyboard/com.blackberry.inputmethod.core.BlackBerryIME' in values['PRODUCT_SYSTEM_PROPERTIES'].split()
a.out.write_text(json.dumps({'status':'passed','scope':'configuration only; no compile/runtime claim','expected':expected,'required_packages':sorted(required),'properties_checked':True},indent=2)+'\n');print('Passport Android16 / inline GApps / AVB product variables passed')
