# Passport-M1 default wallpaper: Passport Noir 03

- Input: `Passport-Noir-03-1440x1441.jpg`, 1440×1441, sRGB (ICC embedded), SHA-256 `e2b9dbcd4ce5772d21c91d9dc66304107a010084abb9043e1215b878005c7f45`. This is the final version the user approved on 2026-12-29: black Passport in the lower-right corner, blank screen, sunny window-blind reflections.
- Wiring: the static RRO `PassportMicrogWallpaperOverlay` (microG product only) replaces the framework `default_wallpaper` drawable in `nodpi`, `sw600dp-nodpi` and `sw720dp-nodpi` with byte-identical copies, so it still applies if the user changes display size. No first-boot script, ADB or root is involved. Android shows this default only while no user wallpaper is stored, so a home or lock wallpaper the user already chose is kept.

## Credits and licenses (see `Noir-03-photo-credit.txt`)
- Handset photo: "BlackBerry Passport (15358073442)" by Maurizio Pesce, via Wikimedia Commons, licensed CC BY 2.0 (https://creativecommons.org/licenses/by/2.0/). Source: https://commons.wikimedia.org/wiki/File:BlackBerry_Passport_(15358073442).jpg
  - Changes: equal-proportion scaling and rotation, crop/mask, on-screen UI removed, window reflections added inside the active display, compositing and grading.
- Wood texture: Wood051 by ambientCG, CC0 (https://ambientcg.com/view?id=Wood051).
- Unofficial design. BlackBerry and Passport are trademarks of their respective owners. This project is not affiliated with or endorsed by them.

---

# 中文对应

- 输入文件：`Passport-Noir-03-1440x1441.jpg`，1440×1441，sRGB（内嵌 ICC），SHA-256 `e2b9dbcd…7f45`。这是用户 12-29 批准的定稿：右下角黑色 Passport，熄屏无字，晴天百叶窗反光。
- 接入方式：只在 microG 产品里生效的静态 RRO `PassportMicrogWallpaperOverlay`，用逐字节相同的副本替换系统 `default_wallpaper` 的 nodpi、sw600dp-nodpi、sw720dp-nodpi 三个版本，所以用户改了显示大小也照样生效。不用首启脚本、ADB 或 root。系统只在没有存过用户壁纸时才显示这张默认图，用户已经选过的桌面或锁屏壁纸会保留。
- 署名：手机照片是 Maurizio Pesce 的作品，来自 Wikimedia Commons，许可 CC BY 2.0，改动说明见上文英文部分。木纹是 ambientCG 的 Wood051，许可 CC0。
- 这是非官方设计。BlackBerry 和 Passport 是各自所有者的商标，本项目与它们没有关联，也没有得到它们的背书。
