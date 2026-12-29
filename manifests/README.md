# Source manifest

`passport-m1.xml` pins every project of the Android 16 source tree to an exact revision
(1194 projects; AOSP `android-16.0.0_r4`, crDroid `16.0`). `upstream-lock.json` pins the
crDroid manifest commit and the two TrebleDroid inputs that are not part of the manifest.

The tree used for r12-test matched this pin exactly (all 1194 project HEADs equal their pinned
revision, checked 2026-12-29). Every Passport and TrebleDroid change is applied on top by the
build pipeline; nothing is committed into the upstream projects.

```sh
mkdir android16 && cd android16
repo init -u https://github.com/crdroidandroid/android.git -b 16.0 --git-lfs
cp /path/to/passport-m1-android16/manifests/passport-m1.xml .repo/manifests/
repo init -m passport-m1.xml
repo sync -c -j8 --no-tags
```

Then clone the two inputs from `upstream-lock.json` at the given commits and run the pipeline
(see `build/README.md`).

**Reproducibility: not verified.** No fresh checkout has been rebuilt and compared with the
r12-test images yet. One change in the build tree is not produced by any patch:
`prebuilts/build-tools` had `path/*/date` and `path/*/tar` removed on the build host. It is
being documented or reverted before this claim can change.

---

# 源码清单

`passport-m1.xml` 把 Android 16 源码树里的每个项目都固定到确切版本（共 1194 个项目；AOSP
`android-16.0.0_r4`，crDroid `16.0`）。`upstream-lock.json` 固定 crDroid manifest 的提交，以及不在
manifest 里的两个 TrebleDroid 输入。

编译 r12-test 用的源码树跟这份清单完全一致（2026-12-29 核对，1194 个项目的 HEAD 都等于固定版本）。
Passport 和 TrebleDroid 的改动全部由构建流水线在其上打补丁，没有提交进上游项目。

下载命令见上方英文部分。拉完源码后，按 `upstream-lock.json` 的提交克隆那两个输入，再运行流水线
（见 `build/README.md`）。

**可复现性：未验证。** 还没有用全新检出重新编译，并跟 r12-test 镜像对比过。构建树里有一处改动不是
任何补丁产生的：构建机上的 `prebuilts/build-tools` 删除了 `path/*/date` 和 `path/*/tar`。这一处说明清楚或还原之前，
这条结论不变。
