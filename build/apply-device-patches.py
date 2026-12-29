#!/usr/bin/env python3
"""Apply Passport patches after the reviewed upstream series."""
import argparse,subprocess,json
from pathlib import Path
p=argparse.ArgumentParser();p.add_argument('--source',required=True,type=Path);p.add_argument('--report',required=True,type=Path);a=p.parse_args();root=Path(__file__).resolve().parents[1];rows=[]
for name,project in [('0001-default-stock-ime.patch','frameworks/base'),('0002-accelerometer-rotation.patch','frameworks/base'),('0003-settings-optional-default.patch','device/phh/treble'),('0004-passport-runtime-identity.patch','device/phh/treble'),('0005-gapps-latinime-library.patch','vendor/gapps'),('0006-crdroid-google-sysconfig.patch','vendor/addons'),('0007-passport-mtk-wake-delay.patch','frameworks/native'),('0009-passport-drop-gamespace.patch','vendor/lineage'),('0010-passport-preserve-mtk-eaic.patch','device/phh/treble'),('0011-passport-lights-hal-error-no-crash.patch','frameworks/base'),('0012-passport-unicom-volte-carrier-config.patch','packages/apps/CarrierConfig'),('0013-passport-no-reject-all-migration-from-stock.patch','frameworks/base'),('0014-passport-china-mobile-volte-carrier-config.patch','packages/apps/CarrierConfig'),('0015-passport-china-telecom-volte-carrier-config.patch','packages/apps/CarrierConfig'),('0016-passport-microg-signer-only-spoofing.patch','frameworks/base'),('0017-passport-microg-no-google-sysconfig.patch','vendor/addons'),('0019-passport-preserve-incompatible-sms-db.patch','packages/providers/TelephonyProvider'),('0020-passport-ims-registration-diagnostics.patch','frameworks/opt/telephony'),('0021-passport-carrier-network-types-limit.patch','frameworks/opt/telephony')]:
 patch=root/'patches/passport'/name
 def check(reverse=False):return subprocess.run(['git','-C',str(a.source/project),'apply',*(['--reverse'] if reverse else []),'--check',str(patch)],capture_output=True,text=True)
 c=check()
 if c.returncode==0:subprocess.run(['git','-C',str(a.source/project),'apply',str(patch)],check=True);status='applied'
 elif check(True).returncode==0:status='already-present'
 else:
  rows.append({'patch':name,'project':project,'status':'conflict','error':c.stderr});a.report.write_text(json.dumps(rows,indent=2));raise SystemExit('Passport patch conflict: '+name)
 rows.append({'patch':name,'project':project,'status':status});a.report.write_text(json.dumps(rows,indent=2))
# Patches retired for the microG product (r11): reverse them if still present in the tree.
for name,project in [('0008-passport-gms-certified-props.patch','frameworks/base')]:
 patch=root/'patches/passport'/name
 r=subprocess.run(['git','-C',str(a.source/project),'apply','--reverse','--check',str(patch)],capture_output=True,text=True)
 if r.returncode==0:subprocess.run(['git','-C',str(a.source/project),'apply','--reverse',str(patch)],check=True);status='reverted'
 elif subprocess.run(['git','-C',str(a.source/project),'apply','--check',str(patch)],capture_output=True).returncode==0:status='absent'
 else:
  rows.append({'patch':name,'project':project,'status':'retire-conflict','error':r.stderr});a.report.write_text(json.dumps(rows,indent=2));raise SystemExit('Passport retire conflict: '+name)
 rows.append({'patch':name,'project':project,'status':status});a.report.write_text(json.dumps(rows,indent=2))
