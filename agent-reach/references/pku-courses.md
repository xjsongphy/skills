# 北大选课网与课程测评

本参考覆盖三个互补来源：北大选课网（官方班次、时间、容量、已选名额）、北大树洞（近期学生讨论）、品质校园课程测评（结构化评分和历年测评）。课程排课与选课成功率应以官方选课网为准，树洞和品质校园只用于评价与经验交叉验证。

## 访问与登录边界

- 选课网：`http://elective.pku.edu.cn/elective2008/`。需要 PKU/IAAA 学生会话；Agent Reach 不代替用户输入账号、密码、验证码，也不绕过登录。依赖用户已在同一 Chrome 会话中登录。
- 树洞：`https://treehole.pku.edu.cn/ch/web/pc/index`。需要北大 IAAA 登录态；依赖用户 Chrome 中已有的 `localStorage.token`。若正文为空、出现登录提示或 API 返回 `40002`，提示用户手动登录/刷新，不反复重试。
- 品质校园：`https://courses.pinzhixiaoyuan.com/`。公开课程测评站，无需登录；课程详情通常可直接访问 `/courses/view/<course_id>`。

## 后台浏览器约定

不要干扰用户前台应用。浏览器访问统一使用后台模式；`--window` 优先级高于 `OPENCLI_WINDOW`，环境变量高于命令默认值：

```bash
export OPENCLI_WINDOW=background
opencli browser pku-courses open "https://courses.pinzhixiaoyuan.com/" --window background
```

长期使用时可由用户在 `~/.zshrc` 中设置 `export OPENCLI_WINDOW=background`，并从该终端启动 Agent。尽量复用同一个 owned session，例如连续使用 `pku-courses` 或 `research`，不要每访问一个 URL 就新建 session；访问完成后显式 `opencli browser <session> close`。

`background` 不是 headless：仍然使用真实 Chrome 页面、JS、Cookie 和登录态，只是不抢前台焦点。需要复用用户已登录的选课网/树洞标签页时，只有在用户明确允许控制该标签页时才使用 `bind`；否则等待用户登录后再用独立后台会话。所有页面变化后重新 `state`，不要复用旧 ref。

## 官方选课网：只读核验流程

```bash
export OPENCLI_WINDOW=background
opencli browser pku-elective open "http://elective.pku.edu.cn/elective2008/edu/pku/stu/elective/controller/electiveWork/election.jsp" --window background
opencli browser pku-elective state
```

常用入口：`ElectiveWorkController.jpf`（预选）、`showResults.do`（选课结果）、`ElectivePlanController.jpf`（培养计划）。若页面显示“您尚未登录或者会话超时”，这是登录态失败，不是课程为空；停止抓取并请用户在 Chrome 中完成 IAAA 登录。只读调研阶段不点击“选课/退课/提交”等写操作。

官方页面的容量、已选人数、班次时间、周次和任课教师是排课表的唯一直接依据。页面若需要翻页或筛选，先记录当前查询条件和结果，再低频翻页；不要并发请求或遍历所有课程。

## 品质校园：评价抓取流程

课程库主页的课程列表会请求 `POST https://api.pinzhixiaoyuan.com/api/courses/list`；OpenCLI 浏览器的 `network` 可查看已缓存的响应。课程详情可用课程 ID 直接访问：

```bash
export OPENCLI_WINDOW=background
opencli browser pku-review open "https://courses.pinzhixiaoyuan.com/courses/view/721" --window background
opencli browser pku-review wait selector "#courseStatsTitle" --timeout 20000
opencli browser pku-review extract --selector "#root"
```

主页搜索框是 React combobox：等待 `#react-select-2-input`，填写后等待 `[role=option]`，用 `find` 确认课程名称/学分/课程 ID，再访问详情页。优先使用已抓取的详情页和 network 缓存，避免重复打开同一课程。

品质校园显示的课程测评数量、评分区间、学期、教师、签到/作业/考核内容都要记录对应课程详情 URL；没有近期测评时标为“历史评价”，不要伪装成当前学期信息。站点页面可能显示数据更新学期，记录该更新时间。

## 树洞：课程经验检索

树洞的详细调用、token/XSRF/uuid 和 `hole/list_comments` 端点见 `treehole.md`。课程研究建议用窄关键词检索，例如“攀岩 课程”“苏联史专题”“通识核心 选课”，并保留 PID、北京时间、点赞数/回复数和原文摘要。

## 低频与缓存规则（强制）

- 三个平台一律串行访问，不并发开标签页、不循环刷新；同一 URL/关键词优先复用本地缓存或已抓取结果。
- 课程测评站和树洞的两次页面/API请求之间至少间隔 8 秒；批量任务每批不超过 4 个关键词或 6 个课程详情，批次之间至少间隔 90 秒。若只是整理数据，不再访问网站。
- 选课网只在需要确认班次/容量时访问，默认一次查询并保存结果；页面操作之间至少间隔 8 秒，不轮询名额变化，不连续跳转或重复绑定。用户未要求抢课时不得自动提交或反复刷新。
- 出现任何反刷课/反自动化提示、风控告警、`429`、`40002`、登录失效、页面空壳、Browser Bridge 重启或 Chrome/OpenCLI 警告时，立即执行 `opencli browser <session> close` 并停止本轮；不重试、不重新打开页面、不尝试绕过。只有用户明确要求恢复后才继续。
- 不使用 `curl` 绕过树洞登录态，也不抓取整站历史数据；不发布、评论、点赞或修改任何平台内容。

## 交叉验证要求

若用户要求“至少两个平台”，每个候选课程至少应有：官方选课网的班次/容量字段 + 树洞或品质校园中的评价证据。只有评价平台而没有官方班次的课程只能列为候选，不能排入确定课表；不同学期、不同教师或不同课程版本必须分开记录。
