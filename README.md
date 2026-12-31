# Sakura Ice · Aero 测试版

**0.2　/　Christoph**

## 订阅

[https://github.com/crssez/sakura-ice/tree/ice-aero-test](https://github.com/crssez/sakura-ice/tree/ice-aero-test)

模型 ID 为 `sakuraaero`，分支为 `ice-aero-test`。订阅清单见 [apviz.json](apviz.json)。

## 0.2 更新

- 两侧地面灯带从车头的蓝色渐变到车尾的粉色。各段亮度在 65% 至 100% 之间跳动，光带轮廓保持笔直。
- 左右前门沿用原有外侧涂装。开门后，内板和折边呈深色哑光，四周带有浅色包边。
- 前后刹车钳采用亮红色，轮辐、轮筒和轮缘采用模拟环境反射的银色镀铬材质。

## 灯光与尾翼

灯带固定在离地 0.012 m 的平面上，X 从 1.10 m 延伸至 −1.17 m。每侧投影范围为 |Z| 0.45 至 1.48 m，亮带中心位于 |Z| 0.92 m。车门开合时灯带保持原位。

扩散器处的双尾焰随轮速变化，并配有火花和马赫环。连续 0.28 秒无转动时尾焰隐藏。尾翼按轮速变化响应减速，后舱盖打开时收起。

## 资源

模型资源位于 `models/sakura/resources/Ego/Sakura/`。车窗沿用原厂 `res://shaders/glass_skybox.shader`。订阅列表中的 72 张环绕图和 9 张状态图沿用早期造型预览。

## 署名

原始几何模型由 [vecarz / heynic](https://sketchfab.com/3d-models/tesla-roadster-2020-wwwvecarzcom-fac3d813620f4c4a95da1933c2592069) 制作，依据 [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) 授权。改编内容包括网格优化、UV 与涂装、材质、活动面板、灯具和动画适配。
