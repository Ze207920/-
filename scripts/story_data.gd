# 原著序章剧本：以《盗墓笔记》七星鲁王宫为主线，串起本作的四位主角、
# 四类邪物与八关墓主，最后自然引出《神墓逃亡》的玩法。
#
# 每个节点是一份 Dictionary，字段含义：
#   id        节点唯一标识，choices 的 next 按它跳转
#   chapter   顶部章节名
#   bg        背景图键（study / tunnel / coffin / gate）
#   speaker   说话人（「旁白」时用旁白样式）
#   portrait  左侧主立绘文件名（不含扩展名），空串表示不显示
#   portrait2 右侧副立绘文件名，用于双人同框
#   text      正文，由 StoryScene 打字机逐字显示
#   term      本节点揭示的原著词条（见 TERMS），可空
#   fx        氛围效果：shake（墓室震动）/ alert（红雾）/ glow（蓝光）
#   choices   选项数组，每项 {"text", "next", "tag"}；非空时暂停主线等玩家选
#   next      下一节点 id；ending 节点为 ""
#   ending    是否结尾（显示「进入神墓逃亡」按钮）
class_name StoryData
extends RefCounted

## 原著名词速查：随剧情推进逐条弹出，帮助没读过原著的玩家入门。
const TERMS: Dictionary = {
	"土夫子": "旧时长沙一带对盗墓者的称呼。吴邪的爷爷吴老狗便是老九门出身的土夫子，吴家世代靠一门手艺吃饭。",
	"战国帛书": "五十年前长沙出土的战国帛书，牵出了一连串关于古墓与长生的谜团；吴邪手里的，是爷爷留下的残卷。",
	"吴山居": "吴邪在杭州经营的老古董店，也是他踏进地下世界前最后的安稳日子。",
	"老九门": "旧时长沙九门提督麾下的九大盗墓世家，吴家、张家皆在其列，彼此既合作又提防。",
	"七星疑棺": "七星鲁王宫主墓室里按北斗星位摆开的七口棺材，真棺混入疑棺之中，错开一口便是万劫不复。",
	"摸金符": "摸金校尉的护身符，常以穿山甲爪制成。胖子胸前那枚红绳挂坠，就是它的标志。",
	"黑金古刀": "张起灵随身携带的古刀，刀身乌黑沉厚，是他在墓里最信得过的一件家伙。",
	"尸蟞": "成群栖于古墓中的食腐甲虫，遇惊则涌，怕明火；被叮咬后往往毒性发作极快。",
	"粽子": "土夫子的行话，指尸变后僵硬如粽的古尸，多裹寿衣、额贴黄符，力大且凶。",
	"青铜门": "长白山深处的巨大青铜巨门，门后藏着关于「终极」与长生的秘密，也是张起灵守了许久的地方。",
	"禁婆": "墓中因怨气与尸毒异化的女子形邪物，长发如藤，最为缠人，常见于西沙一线的传闻。",
	"万奴王": "东夏国的古墓之主，与长白山青铜门、长生之谜紧密相连，是原著里最压迫人的墓主之一。",
	"鸡冠蛇": "头上生有赤红鸡冠的毒蛇，毒性烈、性子凶，常盘踞在潮湿的古墓暗处。",
	"海猴子": "形似猿猴的水陆两栖怪物，臂长力猛、爪牙锋利，出没于海滨与积水的墓室。",
}

static func nodes() -> Array[Dictionary]:
	return [
		# ---------------- 第一幕 · 战国帛书 ----------------
		{
			"id": "n01", "chapter": "序章 · 战国帛书", "bg": "study",
			"speaker": "旁白", "portrait": "", "portrait2": "",
			"text": "杭州，吴山居。雨打在窗上，吴邪从爷爷吴老狗留下的旧木箱底，翻出一册泛黄的笔记，里面夹着半卷战国帛书。",
			"term": "吴山居", "fx": "", "choices": [], "next": "n02", "ending": false,
		},
		{
			"id": "n02", "chapter": "序章 · 战国帛书", "bg": "study",
			"speaker": "旁白", "portrait": "", "portrait2": "",
			"text": "五十年前，长沙的土夫子挖出了这卷帛书，此后涉及它的人一个接一个失踪。爷爷临终只留下一句：时序不对，东西不能乱碰。",
			"term": "土夫子", "fx": "", "choices": [], "next": "n03", "ending": false,
		},
		{
			"id": "n03", "chapter": "序章 · 战国帛书", "bg": "study",
			"speaker": "吴邪", "portrait": "wuxie", "portrait2": "",
			"text": "「可帛书上明明标了一座墓……七星鲁王宫。三叔找上门那天，我就该知道，这店是待不下去了。」",
			"term": "战国帛书", "fx": "", "choices": [], "next": "n04", "ending": false,
		},
		{
			"id": "n04", "chapter": "第一幕 · 七星鲁王宫", "bg": "tunnel",
			"speaker": "旁白", "portrait": "", "portrait2": "",
			"text": "三叔吴三省带着潘子、大奎，又邀了张起灵与王胖子。一行人沿着石阶下到墓道，七盏青铜灯按星位亮着，冷光里浮着薄雾。",
			"term": "老九门", "fx": "", "choices": [], "next": "n05", "ending": false,
		},
		{
			"id": "n05", "chapter": "第一幕 · 七星鲁王宫", "bg": "tunnel",
			"speaker": "王胖子", "portrait": "wangpangzi", "portrait2": "",
			"text": "「乖乖，这排场比古董铺子气派多了！小三爷，摸金符戴稳了没有？待会儿可别腿软。」",
			"term": "摸金符", "fx": "", "choices": [], "next": "n06", "ending": false,
		},
		{
			"id": "n06", "chapter": "第一幕 · 七星鲁王宫", "bg": "tunnel",
			"speaker": "张起灵", "portrait": "zhangqiling", "portrait2": "wangpangzi",
			"text": "「别碰墙上的铃铛。这里的机关，没一样是给活人留余地的。」",
			"term": "", "fx": "", "choices": [], "next": "n07", "ending": false,
		},
		{
			"id": "n07", "chapter": "第一幕 · 七星鲁王宫", "bg": "tunnel",
			"speaker": "旁白", "portrait": "", "portrait2": "",
			"text": "主墓室门前，七口黑棺的轮廓隐在雾里。推门之前，你决定先做一件事——",
			"term": "七星疑棺", "fx": "",
			"choices": [
				{"text": "细看石壁七星壁画，找出真棺星位", "next": "c1a", "tag": "细察星位"},
				{"text": "蹲下检查门槛边的青铜铃铛", "next": "c1b", "tag": "探查机关"},
				{"text": "不废话，跟着小哥直接推门", "next": "c1c", "tag": "直入墓室"},
			],
			"next": "", "ending": false,
		},
		{
			"id": "c1a", "chapter": "第一幕 · 七星鲁王宫", "bg": "tunnel",
			"speaker": "旁白", "portrait": "zhangqiling", "portrait2": "",
			"text": "星位指向最角落那口无纹黑棺。张起灵顺着你的手指看了一眼，微微点头，反手握紧了背后的黑金古刀。",
			"term": "黑金古刀", "fx": "", "choices": [], "next": "n08", "ending": false,
		},
		{
			"id": "c1b", "chapter": "第一幕 · 七星鲁王宫", "bg": "tunnel",
			"speaker": "王胖子", "portrait": "wangpangzi", "portrait2": "",
			"text": "胖子一把按住你的手腕：「这铃铛连着底下的机关，一响，墓里躺着的各位可就该来点名了。」",
			"term": "", "fx": "", "choices": [], "next": "n08", "ending": false,
		},
		{
			"id": "c1c", "chapter": "第一幕 · 七星鲁王宫", "bg": "tunnel",
			"speaker": "张起灵", "portrait": "zhangqiling", "portrait2": "",
			"text": "门轴发出一声闷响，冷气扑面。小哥只把你们往身后拨了半步，吐出两个字：「退后。」",
			"term": "", "fx": "", "choices": [], "next": "n08", "ending": false,
		},

		# ---------------- 第二幕 · 棺室惊变 ----------------
		{
			"id": "n08", "chapter": "第二幕 · 棺室惊变", "bg": "coffin",
			"speaker": "旁白", "portrait": "", "portrait2": "",
			"text": "棺盖轰然滑开。湿冷尸气卷着黑压压的甲虫漫过石阶——那是尸蟞，食腐成群，唯独怕明火。",
			"term": "尸蟞", "fx": "alert", "choices": [], "next": "n09", "ending": false,
		},
		{
			"id": "n09", "chapter": "第二幕 · 棺室惊变", "bg": "coffin",
			"speaker": "旁白", "portrait": "zongzi", "portrait2": "",
			"text": "棺中古尸忽然坐起：寿衣僵直、额贴黄符、双眼泛青。土夫子把这种尸变的古尸叫作「粽子」，惹醒了便再没有商量余地。",
			"term": "粽子", "fx": "alert", "choices": [], "next": "n10", "ending": false,
		},
		{
			"id": "n10", "chapter": "第二幕 · 棺室惊变", "bg": "coffin",
			"speaker": "旁白", "portrait": "zongzi", "portrait2": "",
			"text": "青眼狐尸抬起双臂，尸蟞已经爬上鞋面。电光火石之间，你先出哪一招？",
			"term": "", "fx": "shake",
			"choices": [
				{"text": "拉开距离，让张起灵拔黑金古刀", "next": "c2a", "tag": "借刀退尸"},
				{"text": "让胖子划火柴，用火墙逼退尸蟞", "next": "c2b", "tag": "明火驱虫"},
				{"text": "举手电钉住额间黄符，抢一线生机", "next": "c2c", "tag": "照符争时"},
			],
			"next": "", "ending": false,
		},
		{
			"id": "c2a", "chapter": "第二幕 · 棺室惊变", "bg": "coffin",
			"speaker": "张起灵", "portrait": "zhangqiling", "portrait2": "",
			"text": "刀光一闪，血雾散开。小哥没回头，只把你往身后又拨了半步：「跟紧，别落单。」",
			"term": "", "fx": "shake", "choices": [], "next": "n11", "ending": false,
		},
		{
			"id": "c2b", "chapter": "第二幕 · 棺室惊变", "bg": "coffin",
			"speaker": "王胖子", "portrait": "wangpangzi", "portrait2": "",
			"text": "火苗一窜，尸蟞噼啪退散。胖子咧嘴一笑：「小三爷记好了，下墓第一条规矩——火，不能断！」",
			"term": "", "fx": "shake", "choices": [], "next": "n11", "ending": false,
		},
		{
			"id": "c2c", "chapter": "第二幕 · 棺室惊变", "bg": "coffin",
			"speaker": "吴邪", "portrait": "wuxie", "portrait2": "",
			"text": "光束死死钉在那道褪色的黄符上，古尸竟顿了半秒。半秒，足够胖子抡起杠杆砸断棺前的机括。",
			"term": "", "fx": "shake", "choices": [], "next": "n11", "ending": false,
		},
		{
			"id": "n11", "chapter": "第二幕 · 棺室惊变", "bg": "coffin",
			"speaker": "旁白", "portrait": "", "portrait2": "",
			"text": "整座墓室猛地一颤，石缝里渗出暗红的水。壁画上的七颗星接连熄灭，四面传来脚步声与甲壳摩擦声——墓，活过来了。",
			"term": "", "fx": "shake", "choices": [], "next": "n12", "ending": false,
		},
		{
			"id": "n12", "chapter": "第二幕 · 棺室惊变", "bg": "coffin",
			"speaker": "吴邪", "portrait": "wuxie", "portrait2": "",
			"text": "「三叔！这地方不对——出口在哪？！」手电光扫过尽头，一扇刻着麒麟古篆的青铜门，正缓缓裂开一道缝。",
			"term": "青铜门", "fx": "glow", "choices": [], "next": "n13", "ending": false,
		},

		# ---------------- 第三幕 · 青铜门之后 ----------------
		{
			"id": "n13", "chapter": "第三幕 · 神墓逃亡", "bg": "gate",
			"speaker": "旁白", "portrait": "", "portrait2": "",
			"text": "从七星鲁王宫到西沙海底，再到长白山深处：鸡冠蛇、海猴子、禁婆、万奴王……越往里走，墓主越多，能一起走出来的人却越少。",
			"term": "鸡冠蛇", "fx": "glow", "choices": [], "next": "n14", "ending": false,
		},
		{
			"id": "n14", "chapter": "第三幕 · 神墓逃亡", "bg": "gate",
			"speaker": "旁白", "portrait": "tumuboss", "portrait2": "",
			"text": "青铜门后，历代墓主依次苏醒。鲁殇王、积尸地母、鸡冠蛇王、万奴王……八座神墓，八位守门人，谁也不肯放活人出去。",
			"term": "万奴王", "fx": "glow", "choices": [], "next": "n15", "ending": false,
		},
		{
			"id": "n15", "chapter": "第三幕 · 神墓逃亡", "bg": "gate",
			"speaker": "黑瞎子", "portrait": "heixiazi", "portrait2": "",
			"text": "「别发愣了，小三爷。西沙那回连海猴子都撞见过，这回墨镜后可不等人——墓室一塌，八位墓主一起醒，想出去就得一路打出去。」",
			"term": "海猴子", "fx": "", "choices": [], "next": "n16", "ending": false,
		},
		{
			"id": "n16", "chapter": "第三幕 · 神墓逃亡", "bg": "gate",
			"speaker": "旁白", "portrait": "wuxie", "portrait2": "zhangqiling",
			"text": "吴邪、张起灵、王胖子、黑瞎子，四个人、一把手电、一座不断收缩的墓室。清光涌来的邪物，守住时间，斩落墓主，才能活着离开。",
			"term": "", "fx": "glow", "choices": [], "next": "n17", "ending": false,
		},
		{
			"id": "n17", "chapter": "第三幕 · 神墓逃亡", "bg": "gate",
			"speaker": "吴邪", "portrait": "wuxie", "portrait2": "heixiazi",
			"text": "「那就别废话了。抄家伙，往里走。」——这一次，带队的人是你。",
			"term": "", "fx": "glow", "choices": [], "next": "", "ending": true,
		},
	]


static func by_id(id: String) -> Dictionary:
	for node: Dictionary in nodes():
		if String(node.get("id", "")) == id:
			return node
	return {}


static func start_id() -> String:
	var all: Array[Dictionary] = nodes()
	return String(all[0]["id"]) if not all.is_empty() else ""


static func term_text(key: String) -> String:
	return String(TERMS.get(key, ""))
