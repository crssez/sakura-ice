# Sakura Ice · 冰焰

**Model 3　/　1.2　/　Christoph**

## 1.2 中性白涂装

车漆使用中性白底图，保留冰蓝线条、人物和樱花。车身、前后舱盖、车门与充电盖的底色系数均为 0.09，采用默认镜面反射，关闭清漆。灯组沿用原有动作和独立颜色，装饰发光强度为 0.08。

## 冰焰特效

分支订阅地址为 `https://github.com/crssez/sakura-ice/tree/ice-flare`。两个车侧投影位于门槛外侧。后扩散器上方布置双钛色尾管，尾烟从浅蓝、冰蓝、深蓝过渡到白色。

`Ego/Sakura/Flare/Flare.gd` 读取两个后轮节点的局部旋转，连续采样到转动后显示尾烟，停转后淡出。投影和尾烟使用独立的透明材质。场景中原有的门、盖、转向、制动与车灯节点继续使用原路径。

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
