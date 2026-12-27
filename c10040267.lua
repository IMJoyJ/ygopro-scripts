--新生代化石マシン スカルバギー
-- 效果：
-- 自己墓地的岩石族怪兽＋4星以下的怪兽
-- 这张卡用「化石融合」的效果才能从额外卡组特殊召唤。这个卡名的②的效果1回合只能使用1次。
-- ①：这张卡战斗破坏对方怪兽时才能发动。给与对方600伤害。
-- ②：把墓地的这张卡除外才能发动。从卡组把有「化石融合」的卡名记述的1只怪兽加入手卡。
function c10040267.initial_effect(c)
	-- 登记本卡效果文本中记述的卡名「化石融合」（59419719），供检索记述卡名的效果判定使用
	aux.AddCodeList(c,59419719)
	c:EnableReviveLimit()
	-- 定义融合召唤手续：以「自己墓地的岩石族怪兽」＋「4星以下的怪兽」为融合素材（允许使用代替融合素材）
	aux.AddFusionProcFun2(c,c10040267.matfilter,aux.FilterBoolFunction(Card.IsLevelBelow,4),true)
	-- 这张卡用「化石融合」的效果才能从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	-- 设置特殊召唤限制条件函数为 aux.FossilFusionLimit，限定从额外卡组特召时必须通过「化石融合」的效果
	e1:SetValue(aux.FossilFusionLimit)
	c:RegisterEffect(e1)
	-- ①：这张卡战斗破坏对方怪兽时才能发动。给与对方600伤害。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(10040267,0))
	e2:SetCategory(CATEGORY_DAMAGE)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetCode(EVENT_BATTLE_DESTROYING)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	-- 限定触发条件为本卡与对方怪兽进行战斗并参与本次战斗（aux.bdocon）
	e2:SetCondition(aux.bdocon)
	e2:SetTarget(c10040267.damtg)
	e2:SetOperation(c10040267.damop)
	c:RegisterEffect(e2)
	-- 这个卡名的②的效果1回合只能使用1次。②：把墓地的这张卡除外才能发动。从卡组把有「化石融合」的卡名记述的1只怪兽加入手卡。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(10040267,1))
	e3:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCountLimit(1,10040267)
	-- 以把墓地的这张卡除外作为发动代价（aux.bfgcost）
	e3:SetCost(aux.bfgcost)
	e3:SetTarget(c10040267.thtg)
	e3:SetOperation(c10040267.thop)
	c:RegisterEffect(e3)
end
-- 第1个融合素材过滤函数：须为当前融合怪兽控制者墓地中的岩石族怪兽
function c10040267.matfilter(c,fc)
	return c:IsRace(RACE_ROCK) and c:IsLocation(LOCATION_GRAVE) and c:IsControler(fc:GetControler())
end
-- ①效果的发动对象/操作信息设置函数：锁定对方玩家与600点伤害数值
function c10040267.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 将本次连锁的目标玩家设为对方（1-tp）
	Duel.SetTargetPlayer(1-tp)
	-- 将本次连锁的目标数值参数设为600
	Duel.SetTargetParam(600)
	-- 申报效果操作信息：预计对对方造成600点效果伤害
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,600)
end
-- ①效果的处理函数：读取连锁记录的目标玩家和伤害值并执行伤害
function c10040267.damop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中取出预先设定的目标玩家 p 与伤害数值 d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 以效果原因（REASON_EFFECT）给予玩家 p 共计 d 点伤害
	Duel.Damage(p,d,REASON_EFFECT)
end
-- ②效果的检索过滤函数：须为效果文本记述「化石融合」且可加入手卡的怪兽
function c10040267.thfilter(c)
	-- 判定卡片记述了「化石融合」（59419719）、属于怪兽卡且可以加入手卡
	return aux.IsCodeListed(c,59419719) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- ②效果的发动条件检测与操作信息申报函数：确认卡组存在可检索怪兽
function c10040267.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查自己卡组中是否至少有1只符合检索条件的怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c10040267.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 申报效果操作信息：预计从自己卡组将1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ②效果的处理函数：从卡组选择1只符合条件的怪兽加入手卡并向对方展示确认
function c10040267.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选择提示信息「请选择要加入手牌的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己卡组让玩家选择1只符合 thfilter 条件的怪兽
	local g=Duel.SelectMatchingCard(tp,c10040267.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		-- 将所选怪兽以效果原因加入其持有者手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 将加入手卡的怪兽展示给对方确认
		Duel.ConfirmCards(1-tp,g)
	end
end
