# Sakura Ice · 冰焰

**Model 3　/　1.3　/　Christoph**

## 1.3 车漆、后窗与灯组

车漆沿用原始 S3TC 涂装，使用 Godot 3 GLES2 着色器按车身局部法线和高度调整亮度。后窗采用单面深色玻璃，与窗框共用后盖铰链。日行灯和转向灯沿灯腔边缘铺设，随原厂灯组节点切换。侧标灯的静态底座采用深色材质。

## 冰焰特效

分支订阅地址为 `https://github.com/crssez/sakura-ice/tree/ice-flare`。左右侧焰分别沿固定侧裙和活动门板铺设。双尾管各有青色内焰和蓝色外焰。脚本读取原厂轮位及轮毂子节点的相对转动，以角速度控制焰长，连续 0.28 秒无转动时隐藏尾焰。

### 桌面诊断

`IceFlare` 提供两个默认关闭的开关。在测试场景里启用 `debug_force_flow` 可固定满强度检查渲染。关闭强制显示，启用 `debug_motion` 可每半秒记录采样节点、转轴、角度和间隔。车轮几何的局部 Z 轴沿轮轴方向，前轮的转向分量在父坐标系中过滤。

## 造型参考图（上一版离线渲染）

![樱雪左前视角](models/sakura/preview/spin_00.jpg)

珠光银车身搭配冰蓝线条与樱花涂装。左右蝴蝶门、前舱盖、后舱盖和充电盖按模型铰链开合。四个轮位沿用车辆场景的转向与滚动节点。

| 双门开启 | 前后舱开启 |
| --- | --- |
| ![蝴蝶门](models/sakura/preview/shot_doors.jpg) | ![前后舱](models/sakura/preview/shot_flaps.jpg) |
| **制动灯** | **充电盖** |
| ![制动灯](models/sakura/preview/shot_brake.jpg) | ![充电盖](models/sakura/preview/shot_charge_port.jpg) |

## 资源与版本

- 清单位于 `apviz.json`，模型标识为 `sakurafx`。
- 场景入口为 `models/sakura/resources/Ego/3/Model_3.tscn`。
- 网格、轮毂、制动组件与材质位于 `models/sakura/resources/Ego/Sakura/`。
- S3TC 纹理位于 `models/sakura/resources/.import/`。
- 预览包含 72 个环绕角度和 9 张状态图，沿用上版造型参考图。
- 对应原厂资源包 SHA-256 为 `396334a82f0b08d415c5f3b04ecd714c40a89b6377d26198f65b8e3441e5a75a`。

## 署名

原始几何模型由 [vecarz / heynic](https://sketchfab.com/3d-models/tesla-roadster-2020-wwwvecarzcom-fac3d813620f4c4a95da1933c2592069) 制作，依据 [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) 授权。改编内容包括网格优化、UV 与涂装、材质、活动面板、灯具和动画适配。
