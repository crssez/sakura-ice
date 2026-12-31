# Sakura Ice · 冰焰

**Model 3　/　1.4　/　Christoph**

中性白车漆，左右冰蓝地面投影，车尾扩散器处设有轮速联动的青蓝双尾焰。

## 订阅

[https://github.com/crssez/sakura-ice/tree/ice-flare](https://github.com/crssez/sakura-ice/tree/ice-flare)

模型 ID 为 `sakurafx`，分支为 `ice-flare`。清单位于 [apviz.json](apviz.json)。

| 左前 45° | 左后 45° |
| --- | --- |
| ![左前视角](docs/front-14.jpg) | ![左后视角](docs/rear-14.jpg) |

浅灰背景，Godot 3.2.2 GLES2 离屏渲染，默认亮度 0.80。尾焰由模拟车轮转动触发。

## 冰焰

投影固定在地面高度 0.012 m，沿车辆左右两侧从 |Z| 0.45 m 延伸到 1.48 m。亮带中心沿用 1.2 的曲线，约在 |Z| 0.92 m。车门开合时投影保持原位。

双尾焰从扩散器鳍片处伸出。脚本读取轮位和轮毂子节点的相对转动，按角速度调整青色内焰与深蓝外焰的长度。连续 0.28 秒无转动时隐藏尾焰。桌面测试可分别启用 `IceFlare.debug_force_flow` 和 `IceFlare.debug_motion` 检查渲染与采样，两个开关默认关闭。

## 车漆与玻璃

`Paint.shader` 按局部法线和高度区分顶面、肩线与侧面。白色底漆使用 `white_limit`，三档为 0.72、0.80、0.88。彩色图案沿用原有 S3TC 纹理和明暗曲线。

车窗引用原厂 `res://shaders/glass_skybox.shader`，保留默认背面剔除。前挡与门窗用普通玻璃，车顶、后侧固定窗与后盖玻璃使用深色玻璃。单层后窗随原有后盖铰链开合。

## 资源

- 场景入口为 `models/sakura/resources/Ego/3/Model_3.tscn`。
- 模型资源位于 `models/sakura/resources/Ego/Sakura/`。
- 订阅清单中的 72 张环绕图与 9 张状态图沿用早期造型预览。本页上方为 1.4 实际渲染。
- 原厂资源包 SHA-256 为 `396334a82f0b08d415c5f3b04ecd714c40a89b6377d26198f65b8e3441e5a75a`。

## 署名

原始几何模型由 [vecarz / heynic](https://sketchfab.com/3d-models/tesla-roadster-2020-wwwvecarzcom-fac3d813620f4c4a95da1933c2592069) 制作，依据 [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) 授权。改编内容包括网格优化、UV 与涂装、材质、活动面板、灯具和动画适配。
