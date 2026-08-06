<!--
Thanks for contributing to Ink Realm. 感谢为墨界贡献代码。
Please fill in the sections below. Delete any that genuinely do not apply.
请填写以下各节，确实不适用的可删除。
-->

## What this changes / 本次改动

<!-- One or two sentences. What is different after this PR? / 一两句话说明合并后有何不同。 -->

## Why / 为什么

<!-- The problem this solves. Link the issue if there is one. / 解决了什么问题；如有 issue 请关联。 -->

Closes #

## Type of change / 改动类型

- [ ] Bug fix — 缺陷修复
- [ ] New feature — 新功能
- [ ] Visual / rendering change — 视觉或渲染改动
- [ ] Corpus addition — 语料库扩充
- [ ] Documentation — 文档
- [ ] Refactor / chore — 重构或杂项
- [ ] Breaking change — 破坏性变更

## Screenshots / 截图

<!--
Required for any visual change — before and after if possible.
视觉改动必填，尽量提供改动前后对比。
-->

## Checklist / 自查清单

- [ ] `flutter analyze` reports **zero** issues / 零问题
- [ ] `flutter test` passes / 测试通过
- [ ] Backend still boots and `GET /health` answers (if the server was touched) / 后端可启动且健康检查正常（若改动了服务端）
- [ ] Any new user-facing string is added in **both** Chinese and English in `ink_strings.dart` / 新增文案已在 `ink_strings.dart` 中补齐中英双语
- [ ] No real credentials, keys, keystores, or personal data are included / 未包含任何真实凭据、密钥、密钥库或个人数据
- [ ] I read the persona rules in `docs/AI_PERSONA.md` (if this touches dialogue) / 若涉及对话，已阅读人格设定

## Product-constraint check / 产品约束自查

<!-- Skip only if the change is purely internal (build, refactor, docs). -->

- [ ] Adds no trading advice and no market data / 未引入交易建议或行情数据
- [ ] Uses no financial terminology in user-facing text / 面向用户的文案未使用金融术语
- [ ] Preserves the deliberate pacing — transition damping, bounded dialogue turns, the unskippable four phases / 保留刻意的节奏：转场阻尼、有限对话轮次、不可跳过的四段式流程

## Notes for reviewers / 给评审者的说明

<!-- Anything non-obvious: trade-offs you made, things you're unsure about, what to look at first. -->
