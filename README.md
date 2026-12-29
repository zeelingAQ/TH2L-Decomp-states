# TH2L 反编译复原 — states 包

官方 FreakEngine.exe 里属于 `states` 的类，与我方 exe 对比后缺失的方法清单。
方法名与**顺序**取自官方二进制（字符串池按 hxcpp 注册顺序排列），方法体需重写。

| 类 | 官方方法数 | 我方已有 | 缺 | 类型 |
|---|---|---|---|---|
| states.editors.EventEditorState | 134 | 0 | 134 | 整类缺失 |
| states.loading.LoadingState | 33 | 0 | 33 | 整类缺失 |
| states.ModsMenuState | 12 | 0 | 12 | 整类缺失 |
| states.editors.ChartingState | 80 | 72 | 8 | 补方法 |
| states.editors.EditorHistory | 7 | 0 | 7 | 整类缺失 |
| states.editors.EventEditorEventHandler | 7 | 0 | 7 | 整类缺失 |
| states.MenuButton | 6 | 0 | 6 | 整类缺失 |
| states.PreloadCache | 5 | 0 | 5 | 整类缺失 |
| states.OutdatedState | 4 | 0 | 4 | 整类缺失 |
| states.ZLoaderState | 4 | 0 | 4 | 整类缺失 |
| states.loading.LoadingUtils | 4 | 0 | 4 | 整类缺失 |
| states.editors.content.MetaNote | 14 | 11 | 3 | 补方法 |
| states.loading.MultiCallback | 3 | 0 | 3 | 整类缺失 |
| states.CreditsState | 6 | 5 | 1 | 补方法 |
| states.ModItem | 1 | 0 | 1 | 整类缺失 |
| states.editors.CharacterEditorState | 29 | 28 | 1 | 补方法 |
| states.editors.MasterEditorMenu | 5 | 4 | 1 | 补方法 |
| states.editors.NoteSplashEditorState | 22 | 22 | 1 | 补方法 |

合计缺 **235** 个方法，18 个类。

## 规矩
- 官方二进制不入库；只存名字清单与骨架。
- 方法顺序不要改：骨架里的顺序就是官方注册顺序（hxcpp 成员表/vtable 受影响）。
- 每个方法写完把 `throw new haxe.Exception("TODO ...")` 换成真实实现，并保留同名同序。
