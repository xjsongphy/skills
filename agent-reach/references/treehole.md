# 北大树洞 / PKU Treehole

北大校内匿名论坛（treehole.pku.edu.cn），需北大 IAAA 身份登录。适合查课程测评、考点/考试体验、校内生活情报等**北大学生一手讨论**。

> **认证边界**: 不替用户登录 IAAA。依赖用户 Chrome 里已有的树洞登录态
> （localStorage 存有 `token`，会话过期前一直有效）。未登录时页面只有空壳，
> 提示用户先在浏览器里登录一次即可。

## 无专用适配器 → opencli browser 驱动网页（已验证可用）

`opencli list` 里没有 treehole 适配器，直连 API 也被风控挡（见下），**唯一稳定路径是用 opencli browser 驱动网页 UI**：

```bash
# 1. 打开树洞（复用用户 Chrome 登录态；session 名随意，如 th）
opencli browser th open "https://treehole.pku.edu.cn/ch/web/pc/index"
sleep 6   # SPA 加载需要几秒

# 2. 确认已登录：能看到帖子流（最新 tab 有内容）即已登录
opencli browser th eval "JSON.stringify({ok: document.body.innerText.includes('北大树洞'), len: document.body.innerText.length})"

# 3. 找搜索框（placeholder=搜索内容 或 #PID，ref 通常是 [12]，以 state 为准）
opencli browser th state | grep "搜索内容"

# 4. 输入关键词并回车
opencli browser th type 12 "托福考点"
opencli browser th keys Enter
sleep 3

# 5. 提取结果（纯文本，直接存档）
opencli browser th eval "document.body.innerText" > /tmp/result.txt
```

结果为纯文本流：每条洞依次是 `回复数/星标数/点赞数` 三个数字（对应 UI 卡片右上角 💬☆♡，精确对应建议截图核对一次）、`#PID`、相对+绝对时间、正文、以及内联的前几条评论（`[Alice]/[Bob]...` 匿名，`[洞主]` 为楼主，`Re xx` 为楼中楼）。**一次搜索约返回 10 条洞**，无可靠的翻页/加载更多。

## 页面内直连 API（2026-08-25 已验证可用，批量检索首选）

**关键**：请求必须在树洞页面上下文内发出（`opencli browser th eval` 里写 async
fetch/XHR），复用页面自己的登录态；**不要在页面外裸 curl**（缺头会被风控，返回
`40002 请手机短信验证`）。

### 已验证的请求格式

```js
// 在 opencli browser th eval 中执行；token 取 localStorage，XSRF 取 cookie
code:
(async () => {
  const xsrf = (document.cookie.match(/XSRF-TOKEN=([^;]+)/)||[])[1];
  const hdrs = {
    'Accept':'application/json, text/plain, */*',
    'Authorization':'Bearer '+localStorage.getItem('token'),
    'uuid':'Web_PKUHOLE_2.0.0_WEB_UUID_1c95cc65-b5d9-4df6-a1cc-f86f602ce26e', // localStorage 无该 key 时从 app 请求头抓，见下
    'userAgent':'pku_web'
  };
  if(xsrf) hdrs['X-XSRF-TOKEN'] = decodeURIComponent(xsrf);
  const r = await fetch('/chapi/api/v3/hole/list_comments?page=1&limit=10&comment_limit=0&keyword='+encodeURIComponent('关键词')+'&comment_stream=1', {headers: hdrs});
  return (await r.text()).slice(0, 500);
})()
```

- **uuid**：localStorage 没有现成 key 时，先 patch `XMLHttpRequest.prototype.setRequestHeader`
  记录 app 自己请求的头，再点一次帖子即可抓到全部头（`Authorization`/`uuid`/`userAgent`/`X-XSRF-TOKEN`）。
- **常用端点**：搜索 `hole/list_comments?page=&limit=&comment_limit=0&keyword=&comment_stream=1`；
  单洞 `hole/one?pid=&add_history=1&comment_stream=1`；评论 `comment/list?pid=&page=&limit=10&sort=0`。
- **`code:20000` 不是错误**：响应仍带正常 `data`（如空列表或完整洞内容），按 `data` 字段判断。
- **列表项没有 `time_created`**，只有 `timestamp`（unix 秒）；北京时间 = `new Date((ts+8*3600)*1000)`。
- 搜索为多关键词 AND；`comment_limit=0` 可去掉内联评论减小响应。

### 批量检索模式（低频、按需）

只有在确有必要时才在一次 eval 里批量查询；不要并发、不要循环刷新。两次请求至少间隔 8 秒，
单批最多 4 个关键词、每个关键词最多 1 页，批次之间至少间隔 90 秒。优先复用已保存的结果，
不为了“补全”而遍历历史页面。出现任何反自动化/风控/浏览器警告、429、40002 或页面空壳时，立即
执行 `opencli browser <session> close`，停止本轮，不重试、不重开页面，等待用户明确要求后再恢复。

## 搜索技巧

- **支持空格分隔的多关键词 AND 检索**：`托福 考场` 会同时匹配包含「托福」和「考场」的洞，比单关键词「托福考点」结果更精准。调研时先用窄组合（多词 AND）锁定目标，再用单词兜底捞漏网内容。
- **`#PID` 跳转实测不可靠**：搜索框输入 `#8220065` 回车可能返回「暂无数据」。要看某条洞，改用页面内 API `hole/one?pid=...`（见上），或从搜索结果里点击它的卡片进入详情页。
- 不要高频连续搜索；页面/API 请求至少间隔 8 秒，优先使用缓存和窄关键词。

## 会话怪癖与重试链（按序执行，成功即停）

1. **标签页变 about:blank / eval 无输出**：树洞和 NEEA 等站点的受控标签页闲置后可能被重置。直接重新 `open` 原 URL 即可，**登录态在 localStorage 里不会丢**，无需用户重新登录。
2. **`type`/`click` 报 ref not found**：页面重渲染导致 ref 过期，重跑 `state` 拿新 ref 再操作。
3. **输入后搜索无反应**：搜索框是 combobox，可能弹出联想下拉吃掉了回车。改用原生 setter 注入后再点「搜索」按钮：

```bash
opencli browser th eval "
(() => { const inp=document.querySelector('input[placeholder*=搜索]');
  const set=Object.getOwnPropertyDescriptor(window.HTMLInputElement.prototype,'value').set;
  set.call(inp,'关键词'); inp.dispatchEvent(new Event('input',{bubbles:true})); return inp.value; })()"
# 再用 state 找到「搜索」按钮的 ref 并 click
```

4. **提取结果为空/只有 1 字节**：多半是标签页已重置（见第 1 条）。

## GitHub 现成工具（备选，未默认安装）

```bash
gh search repos "pku treehole" --sort stars --limit 10
```

- [SunVapor/pku_treehole_search_skill](https://github.com/SunVapor/pku_treehole_search_skill) — `thcli` 命令行：`thcli login` / `thcli search "kw" --all -o out.md` / `thcli post PID --with-comments`，适合大批量检索与全文存档
- [robin0505/PKU_Treehole.skill](https://github.com/robin0505/PKU_Treehole.skill) — 同类 Claude skill
- 其他：pku-treehole-search-agent（问答）、Woodpecker（下载器）、PkuHoleToolkit（本地归档迁移）

UI 驱动已够用时不必安装；需要批量拉全量评论再考虑 thcli。

## 注意事项

> **只读**：不发洞、不评论、不点赞。搜索+提取即可满足调研需求。
>
> **匿名体系**：评论人显示为 Alice/Bob/Carol…（同一洞内代号固定），无法追溯身份；交叉验证时以「多条独立洞相互印证 + 星标/点赞数」为可信度依据。
>
> **存档**：调研结果用 `document.body.innerText` 存纯文本即可（含 PID 和互动数，方便回溯验证）。
