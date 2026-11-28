# Zero PlayerBots

这是 AzerothCore PlayerBots 模块的配套客户端插件，适用于 WoW 3.3.5a（界面版本 30300）。

## 安装

将仓库内的 `ZeroPlayerBots` 文件夹复制到游戏目录下的 `Interface/AddOns/`。
确认插件清单位于 `Interface/AddOns/ZeroPlayerBots/ZeroPlayerBots.toc`，然后在角色选择界面启用插件。
服务端需要安装提供 `.pb add class`、`.pb add role`、`.pb init` 和 `.pb role set` 的 PlayerBots 模块。

## 使用

点击小地图旁的图标，或用 `/zpb` 打开面板。

- 点击职业按钮，召唤对应职业的 BOT（`.pb add class <职业>`）。
- 在「按角色召唤」一栏点击「输出」「坦克」或「治疗」，直接召唤并初始化对应角色的 BOT。
- 选中自己召唤的 BOT，点「初始化选中 BOT」（`.pb init`）。
- 清除目标后，点「初始化我的所有 BOT」（无目标时执行 `.pb init`）。
- 选中自己召唤的 BOT，点击「输出」「坦克」或「治疗」。服务器会从该角色支持的专精中随机选一个，
  重新初始化并更新 BOT 名称。

面板会显示服务器返回的操作结果。BOT 的归属、可召唤条件和初始化规则由服务端判定。
