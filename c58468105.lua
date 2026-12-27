--デンジャラス・デストーイ・ナイトメアリー
-- 效果：
-- 「锋利小鬼」怪兽＋「毛绒动物」怪兽×2
-- ①：这张卡的攻击力在自己回合内上升自己墓地的天使族·恶魔族怪兽数量×300。
-- ②：融合召唤的这张卡战斗破坏怪兽时才能发动。把那只怪兽的等级数量的「魔玩具」、「毛绒动物」、「锋利小鬼」怪兽从卡组送去墓地。
-- ③：场上的这张卡为对象的对方的效果发动时，从额外卡组把1只「魔玩具」怪兽除外才能发动。那个效果无效。
function c58468105.initial_effect(c)
	c:EnableReviveLimit()
	-- 注册融合召唤手续：「锋利小鬼」(0xc3)怪兽1只＋「毛绒动物」(0xa9)怪兽2只，允许使用融合替代素材
	aux.AddFusionProcFunFunRep(c,aux.FilterBoolFunction(Card.IsFusionSetCard,0xc3),aux.FilterBoolFunction(Card.IsFusionSetCard,0xa9),2,2,true)
	-- ①：这张卡的攻击力在自己回合内上升自己墓地的天使族·恶魔族怪兽数量×300。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetValue(c58468105.value)
	c:RegisterEffect(e1)
	-- ②：融合召唤的这张卡战斗破坏怪兽时才能发动。把那只怪兽的等级数量的「魔玩具」、「毛绒动物」、「锋利小鬼」怪兽从卡组送去墓地。（真实缺陷[YGO359]：tgtg中Duel.IsExistingMatchingCard漏填了o参数0，误把lv传给对方区域掩码o，会导致按对方区域的卡误判能否发动）
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_TOGRAVE)
	e2:SetCode(EVENT_BATTLE_DESTROYING)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCondition(c58468105.tgcon)
	e2:SetTarget(c58468105.tgtg)
	e2:SetOperation(c58468105.tgop)
	c:RegisterEffect(e2)
	-- ③：场上的这张卡为对象的对方的效果发动时，从额外卡组把1只「魔玩具」怪兽除外才能发动。那个效果无效。
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_DISABLE)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(c58468105.discon)
	e3:SetCost(c58468105.discost)
	e3:SetTarget(c58468105.distg)
	e3:SetOperation(c58468105.disop)
	c:RegisterEffect(e3)
end
-- 筛选种族为天使族或恶魔族的怪兽
function c58468105.atkfilter(c)
	return c:IsRace(RACE_FAIRY+RACE_FIEND)
end
-- ①效果的攻击力增益计算函数：仅在自己回合内，返回自己墓地天使族·恶魔族怪兽数量×300
function c58468105.value(e,c)
	local tp=c:GetControler()
	-- 如果当前不是控制者的回合，攻击力上升值为0
	if Duel.GetTurnPlayer()~=tp then return 0 end
	-- 统计自己墓地中天使族·恶魔族怪兽的数量并乘以300作为攻击力增益
	return Duel.GetMatchingGroupCount(c58468105.atkfilter,tp,LOCATION_GRAVE,0,nil)*300
end
-- ②效果的发动条件检查：这张卡必须是以融合召唤方式出场的，且本次战斗成功破坏了对方怪兽
function c58468105.tgcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查这张卡是否属于融合召唤出场，并且满足aux.bdocon（与对方怪兽战斗并破坏）
	return e:GetHandler():IsSummonType(SUMMON_TYPE_FUSION) and aux.bdocon(e,tp,eg,ep,ev,re,r,rp)
end
-- 筛选属于「锋利小鬼」(0xc3)、「毛绒动物」(0xa9)或「魔玩具」(0xad)的怪兽且能够被送去墓地
function c58468105.tgfilter(c)
	return c:IsSetCard(0xc3,0xa9,0xad) and c:IsType(TYPE_MONSTER) and c:IsAbleToGrave()
end
-- ②效果的对象检测与信息设置：获取被战斗破坏怪兽的等级lv并记录到Label，随后检查卡组是否存在lv张可送墓的对应怪兽（存在参数错位Bug）
function c58468105.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local bc=e:GetHandler():GetBattleTarget()
	local lv=bc:GetLevel()
	e:SetLabel(lv)
	-- 真实缺陷[YGO359]：漏填对方区域掩码参数o=0，误将变量lv传到了o参数位置（实际签名应为(f,player,s,o,count,ex)）；lv作为位掩码会错误地把对方卡组/手卡/怪兽区/魔陷区也纳入统计，导致自己卡组数量不足时仍可能非法发动；应改为Duel.IsExistingMatchingCard(c58468105.tgfilter,tp,LOCATION_DECK,0,lv,nil)
	if chk==0 then return Duel.IsExistingMatchingCard(c58468105.tgfilter,tp,LOCATION_DECK,lv,lv,nil) end
	-- 设置当前连锁将从自己卡组把卡送去墓地的操作信息（注：count固定写了1而非lv）
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
end
-- ②效果处理函数：按Label记录的等级lv，从自己卡组选择恰好lv张符合条件的怪兽并送去墓地
function c58468105.tgop(e,tp,eg,ep,ev,re,r,rp)
	-- 提示发动玩家选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	local lv=e:GetLabel()
	-- 从自己卡组选择恰好lv张满足tgfilter条件的怪兽
	local g=Duel.SelectMatchingCard(tp,c58468105.tgfilter,tp,LOCATION_DECK,0,lv,lv,nil)
	if g:GetCount()>0 then
		-- 将选中的怪兽以效果原因送去墓地
		Duel.SendtoGrave(g,REASON_EFFECT)
	end
end
-- 筛选卡名属于「魔玩具」(0xad)且可以作为代价除外的怪兽
function c58468105.costfilter(c)
	return c:IsSetCard(0xad) and c:IsAbleToRemoveAsCost()
end
-- ③效果的发动代价函数：检查并从额外卡组选择1只「魔玩具」怪兽除外
function c58468105.discost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己额外卡组是否存在至少1只可作为代价除外的「魔玩具」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c58468105.costfilter,tp,LOCATION_EXTRA,0,1,nil) end
	-- 提示发动玩家选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 从自己额外卡组选择1只满足costfilter条件的「魔玩具」怪兽
	local g=Duel.SelectMatchingCard(tp,c58468105.costfilter,tp,LOCATION_EXTRA,0,1,1,nil)
	-- 以表侧表示、代价原因将选择的怪兽除外
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- ③效果的发动条件检查：对方发动取对象效果且对象包含场上的这张卡（自身未被战斗破坏）、并且该连锁效果可以被无效
function c58468105.discon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if rp~=1-tp or not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) or c:IsStatus(STATUS_BATTLE_DESTROYED) then return false end
	-- 获取触发连锁ev所指定的全部对象卡
	local tg=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	-- 检查对象卡组存在且包含这张卡自身，并且该连锁效果可被无效
	return tg and tg:IsContains(c) and Duel.IsChainDisablable(ev)
end
-- ③效果发动时的检测与信息设置：恒允许发动并声明使触发连锁的效果无效的操作信息
function c58468105.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置当前连锁将使eg中的效果无效的操作信息
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
end
-- ③效果处理函数：使触发连锁ev的效果无效
function c58468105.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 使连锁序号为ev的对方效果无效
	Duel.NegateEffect(ev)
end
