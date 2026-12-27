--ジェノサイドキングデーモン
-- 效果：
-- 这张卡仅当自己场上存在名称中含有「恶魔」字样的怪兽卡时才能进行召唤·反转召唤。这张卡的控制者在自己的每1个准备阶段支付800基本分。当这张卡成为对方所控制的卡的效果对象时，在效果处理时掷1次骰子，若掷出2或5，则使此效果无效并将其破坏。被这张卡战斗破坏的效果怪兽的效果无效化。
function c35975813.initial_effect(c)
	-- 这张卡仅当自己场上存在名称中含有「恶魔」字样的怪兽卡时才能进行召唤·反转召唤。（注册不能召唤的限制效果e1）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_CANNOT_SUMMON)
	e1:SetCondition(c35975813.excon)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_CANNOT_FLIP_SUMMON)
	c:RegisterEffect(e2)
	-- 这张卡的控制者在自己的每1个准备阶段支付800基本分。（并处理「万魔殿-恶魔的巢窟-」免支付替代与无力支付时自毁）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e3:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	e3:SetCondition(c35975813.mtcon)
	e3:SetOperation(c35975813.mtop)
	c:RegisterEffect(e3)
	-- 当这张卡成为对方所控制的卡的效果对象时，在效果处理时掷1次骰子，若掷出2或5，则使此效果无效并将其破坏。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	-- 【脚本冗余/YGO402】无效声明：e4为不入连锁的EFFECT_TYPE_CONTINUOUS效果，SetCategory仅对入连锁发动效果有效，此处设置CATEGORY_DICE不会参与效果分类判定，属于模板残留/冗余写法，可删除。
	e4:SetCategory(CATEGORY_DICE)
	e4:SetCode(EVENT_CHAIN_SOLVING)
	e4:SetRange(LOCATION_MZONE)
	e4:SetOperation(c35975813.disop)
	c:RegisterEffect(e4)
	-- 被这张卡战斗破坏的效果怪兽的效果无效化。
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e5:SetCode(EVENT_BATTLED)
	-- 【脚本冗余/YGO332】无效SetRange：e5为EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS且未设置EFFECT_FLAG_SINGLE_RANGE。经核实ocgcore（effect.cpp:345），引擎仅在带有EFFECT_FLAG_SINGLE_RANGE时检查SINGLE效果的range，因此此处SetRange(LOCATION_MZONE)不生效；因EVENT_BATTLED本身只在战斗时触发故未引发bug，但建议删除无效声明。
	e5:SetRange(LOCATION_MZONE)
	e5:SetOperation(c35975813.disop2)
	c:RegisterEffect(e5)
end
-- 过滤器：筛选表侧表示的「恶魔」怪兽
function c35975813.exfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x45)
end
-- 召唤·反转召唤限制条件函数：自己场上没有表侧「恶魔」怪兽时返回true
function c35975813.excon(e)
	-- 检查自己怪兽区是否存在至少1只表侧表示的「恶魔」怪兽，不存在则禁止召唤·反转召唤
	return not Duel.IsExistingMatchingCard(c35975813.exfilter,e:GetHandlerPlayer(),LOCATION_MZONE,0,1,nil)
end
-- 维持代价触发条件函数（e3的Condition）
function c35975813.mtcon(e,tp,eg,ep,ev,re,r,rp)
	-- 仅在自己的回合触发准备阶段维持代价
	return Duel.GetTurnPlayer()==tp
end
-- 准备阶段维持代价处理函数：支付800基本分，若有万魔殿可选择不支付，不能支付则破坏自身
function c35975813.mtop(e,tp,eg,ep,ev,re,r,rp)
	-- 检查控制者能否支付800基本分，或者是否受「万魔殿-恶魔的巢窟-」影响
	if Duel.CheckLPCost(tp,800) or Duel.IsPlayerAffectedByEffect(tp,94585852) then
		-- 检查是否不受「万魔殿-恶魔的巢窟-」影响
		if not Duel.IsPlayerAffectedByEffect(tp,94585852)
			-- 若受万魔殿影响，询问玩家是否使用万魔殿效果免除支付800基本分
			or not Duel.SelectEffectYesNo(tp,e:GetHandler(),aux.Stringid(94585852,1)) then  --"是否使用「万魔殿-恶魔的巢窟-」的效果不支付基本分？"
			-- 让控制者支付800基本分
			Duel.PayLPCost(tp,800)
		end
	else
		-- 无法支付800基本分且无万魔殿免支付时，以REASON_COST破坏这张卡
		Duel.Destroy(e:GetHandler(),REASON_COST)
	end
end
-- 取对象效果无效与破坏的连续处理函数（e4的Operation）
function c35975813.disop(e,tp,eg,ep,ev,re,r,rp)
	if ep==tp then return end
	if not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return false end
	-- 获取当前正在处理的对方连锁的效果对象卡片组
	local tg=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	-- 【脚本缺陷/YGO387】缺少关联检查：仅检查tg:IsContains(e:GetHandler())而未检查e:GetHandler():IsRelateToEffect(re)。若本卡成为对象后离场又回场（如暂时除外后返回）导致与原连锁失联，IsContains仍可能为true从而误掷骰子并无效破坏对方卡片（同类问题见ygopro-scripts #2577）。正确写法应补充and e:GetHandler():IsRelateToEffect(re)。
	if not tg or not tg:IsContains(e:GetHandler()) or not Duel.IsChainDisablable(ev) then return false end
	local rc=re:GetHandler()
	-- 自己掷1次骰子并将点数记录到dc
	local dc=Duel.TossDice(tp,1)
	if dc~=2 and dc~=5 then return end
	-- 使该对方连锁的效果无效（第二个参数true为强制/关联标记处理）；若无效成功且发动源卡仍与该效果相关联则进入破坏
	if Duel.NegateEffect(ev,true) and rc:IsRelateToEffect(re) then
		-- 将作为效果源头的对方卡片以效果破坏
		Duel.Destroy(rc,REASON_EFFECT)
	end
end
-- 战斗破坏怪兽效果无效化处理函数（e5的Operation）
function c35975813.disop2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=c:GetBattleTarget()
	if tc and tc:IsType(TYPE_EFFECT) and tc:IsStatus(STATUS_BATTLE_DESTROYED) then
		-- 被这张卡战斗破坏的效果怪兽的效果无效化。（给被战破的效果怪兽附加EFFECT_DISABLE使其效果无效）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+0x17a0000)
		tc:RegisterEffect(e1)
		-- 被这张卡战斗破坏的效果怪兽的效果无效化。（附加EFFECT_DISABLE_EFFECT使其已发动效果也无效化）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+0x17a0000)
		tc:RegisterEffect(e2)
	end
end
