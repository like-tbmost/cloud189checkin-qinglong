# Cloud189Checkin · 青龙面板部署版

> 天翼云盘每日自动签到（随机容量奖励），支持多账号、多种消息推送。
> 本仓库由 **[@like-tbmost](https://github.com/like-tbmost)** 整理，**重点补充青龙面板部署方式**，方便大家直接用青龙面板定时任务运行。

---

## ⚠️ 重要安全说明

1. **绝不提交 `.env` 和 `.token/`**：里面是你的天翼账号密码和登录令牌，仓库是公开的，提交即泄露。本项目已通过 `.gitignore` 屏蔽，请保持。
2. 账号密码请只填写在青龙面板的**环境变量**或本地 `.env`（不入库）中。
3. 因错误使用导致账号密码泄露或账号异常，责任自负。

---

## 一、青龙面板部署（本仓库重点）

### 1. 环境要求

- 青龙面板（推荐 `whyour/qinglong`）2.x，容器内需有 **Node.js 18+**（青龙 2.x 一般自带或可在「依赖管理 → Node.js」安装）
- 一个天翼云盘账号（手机号 + 密码）

### 2. 导入脚本

在青龙面板：**脚本管理 → 新建仓库（或上传文件）**，把本仓库导入到脚本目录。导入后目录结构应如下（假设目录名为 `Cloud189Checkin-main`）：

```
/ql/data/scripts/Cloud189Checkin-main/
├── cloud189checkin.sh   # 启动脚本
├── package.json
├── accounts.js
├── .env.example
├── src/
│   ├── app.js
│   ├── logger.js
│   ├── utils.js
│   └── push/
└── ...
```

> 本仓库的 `cloud189checkin.sh` 会自动以「脚本所在目录」为项目根目录，**放任意子目录都能运行**，不依赖固定路径。

### 3. 配置账号（环境变量）

在青龙面板：**环境变量 → 新增变量**：

| 变量名 | 值 | 说明 |
| --- | --- | --- |
| `TY_ACCOUNTS` | `[{"userName":"你的手机号","password":"你的密码"}]` | **必填**，多个账号写在**同一个 JSON 数组**里，写法见下方 |

#### 多账号怎么写

`TY_ACCOUNTS` 的值是一个 **JSON 数组字符串**：一个账号一个对象，对象之间用英文逗号分隔，最后一项**不要**加逗号。例如 3 个账号：

```json
[{"userName":"13800138000","password":"密码1"},{"userName":"13900139000","password":"密码2"},{"userName":"13700137000","password":"密码3"}]
```

各部署方式填法一致，都是把上面**整行**作为 `TY_ACCOUNTS` 的值：

- **青龙面板**：环境变量 → 新增变量，名称 `TY_ACCOUNTS`，值粘贴整行。密码含 `#`、`$`、`!` 等特殊字符时，用**单引号把整个值包起来**，例如：
  ```
  '[{"userName":"13800138000","password":"abc#123"}]'
  ```
  注意：单引号只是给 shell 用的，JSON 内部**必须**用双引号，不能写成 `'{userName:...}'`。密码里本身有双引号时要写成 `\"`。
- **本地 `.env`**：`TY_ACCOUNTS='[{"userName":"13800138000","password":"密码1"},{"userName":"13900139000","password":"密码2"}]'`
- **GitHub Actions**：Settings → Secrets and variables → Actions → Secrets 中新增一条 `TY_ACCOUNTS`，值就是上面那一行，**不要换行**。

多账号的实际行为：

- 账号按数组顺序**依次执行**，不是同时执行；`EXEC_THRESHOLD` 是**单个账号内部**的签到请求并发数，**不是账号数量**，多账号不需要调它。
- 每个账号的登录态独立保存在 `.token/<手机号>.json`，互不干扰。某个账号改了密码后如果报登录失败，删掉它对应的 `.token/<手机号>.json` 再跑一次即可。
- 推送消息会汇总所有账号的结果一起发送。

- 需要的推送变量（可选，见下文「推送配置」）也一并在此添加。

### 4. 安装依赖

青龙面板：**定时任务 → 新建任务**，先建一个一次性任务装依赖（装完可删）：

```sh
cd /ql/data/scripts/Cloud189Checkin-main && npm install
```

### 5. 新建定时签到任务

青龙面板：**定时任务 → 新建任务**：

- **名称**：`cloud189checkin`
- **命令**：
  ```sh
  sh /ql/data/scripts/Cloud189Checkin-main/cloud189checkin.sh
  ```
  或（等价写法，脚本内已自动 cd）：
  ```sh
  sh -c "cd /ql/data/scripts/Cloud189Checkin-main && npm start"
  ```
- **定时规则**：例如 `24 45 8 * * *`（每天 08:45:24），按你希望的时间设置

> `cloud189checkin.sh` 内置了依赖自检：`node_modules` 不存在时会自动执行一次 `npm install`，因此也可以省略第 4 步。

### 6. 测试与查看日志

在任务列表点「运行」手动测试一次，查看日志确认签到成功与推送结果。

---

## 二、推送配置（可选）

在青龙环境变量中添加对应变量，留空则不推送该渠道：

| 渠道 | 变量 |
| --- | --- |
| Server 酱 | `SENDKEY`（[获取地址](https://sct.ftqq.com/)） |
| Telegram Bot | `TELEGRAM_BOT_TOKEN`、`TELEGRAM_CHAT_ID` |
| 微信群机器人 | `WECOM_BOT_KEY`、`WECOM_BOT_TELPHONE` |
| WxPusher | `WX_PUSHER_APP_TOKEN`、`WX_PUSHER_UID` |
| PushPlus | `PUSH_PLUS_TOKEN`（[获取地址](https://www.pushplus.plus/uc.html)） |
| ShowDoc | `SHOWDOC_KEY`（[获取地址](https://push.showdoc.com.cn)） |
| Bark（iOS/Mac） | `BARK_KEY`，可选 `BARK_SERVER` |

可调项：

- `EXEC_THRESHOLD`：签到并发数。默认不开启（执行 1 次）；并发可能同时领到奖励但有风险，建议最多设为 `5`。

---

## 三、本地 / GitHub Actions 运行

<details>
<summary>展开查看本地运行步骤</summary>

环境：**Node.js 18+**

```bash
git clone https://github.com/like-tbmost/cloud189checkin-qinglong.git
cd cloud189checkin-qinglong
cp .env.example .env      # 然后编辑 .env 填写账号
npm install
npm start
```

</details>

<details>
<summary>展开查看 GitHub Actions 运行步骤</summary>

1. Fork 本仓库；
2. Settings → Actions → General → Workflow permissions 改为 **Read and write permissions**（签到后需要空提交保活）；
3. Settings → Secrets and variables → Actions → **Secrets** 添加 `TY_ACCOUNTS`（值格式同青龙环境变量，即 `[{"userName":"手机号","password":"密码"}]`）；
4. 需要推送就继续在同页面添加对应推送变量（如 `SENDKEY`）；想打开调试日志则在 **Variables** 中添加 `debug=1`；
5. 到 Actions 页启用 workflow，默认每天 02:35(UTC) 执行，也可手动 `Run workflow`。

</details>

---

## 四、目录说明（玄武面板）

玄武面板部署教程见 [`doc/xuanwu/README.md`](doc/xuanwu/README.md)。

---

## 📄 版权归属说明

- 本项目源代码基于开源项目 **[wes-lin/Cloud189Checkin](https://github.com/wes-lin/Cloud189Checkin)**，原作者 **WesLin**，采用 **MIT License** 开源，版权归原作者所有。
- 本仓库由 **[@like-tbmost](https://github.com/like-tbmost)** 整理，**仅补充/优化了青龙面板部署方式与使用文档**，源码著作权仍归原作者 WesLin。
- 原项目完整版权声明与许可条款见 [`LICENSE`](LICENSE) 文件，该声明与条款在任何分发中均予保留。
- 本仓库为个人使用整理分享，如有侵权请联系删除。
