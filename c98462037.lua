--閃刀姫－アザレア
-- 效果：
-- 光·暗属性怪兽2只
-- 这张卡不用连接召唤不能特殊召唤，自己对「闪刀姬-阿泽莉娅」1回合只能有1次特殊召唤。
-- ①：这张卡特殊召唤的场合，以场上1张卡为对象才能发动。那张卡破坏。那之后，自己墓地的魔法卡是3张以下的场合，这张卡送去墓地。
-- ②：1回合1次，这张卡和对方怪兽进行战斗的伤害步骤开始时，从自己墓地把1张魔法卡除外才能发动。那只对方怪兽破坏。
function c98462037.initial_effect(c)
	c:SetSPSummonOnce(98462037)
	-- 连接召唤手续：指定连接素材为2只光或暗属性怪兽（Card.IsLinkAttribute匹配ATTRIBUTE_LIGHT+ATTRIBUTE_DARK，最少2只最多2只）。
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkAttribute,ATTRIBUTE_LIGHT+ATTRIBUTE_DARK),2,2)
	c:EnableReviveLimit()
	-- 这张卡不用连接召唤不能特殊召唤（搭配EnableReviveLimit限制仅能以连接召唤方式特殊召唤）。
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_SPSUMMON_CONDITION)
	-- 设置特殊召唤条件判定函数为aux.linklimit，仅允许连接召唤方式。
	e0:SetValue(aux.linklimit)
	c:RegisterEffect(e0)
	-- ①：这张卡特殊召唤的场合，以场上1张卡为对象才能发动。那张卡破坏。那之后，自己墓地的魔法卡是3张以下的场合，这张卡送去墓地。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(98462037,0))
	e1:SetCategory(CATEGORY_DESTROY+CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(c98462037.destg1)
	e1:SetOperation(c98462037.desop1)
	c:RegisterEffect(e1)
	-- ②：1回合1次，这张卡和对方怪兽进行战斗的伤害步骤开始时，从自己墓地把1张魔法卡除外才能发动。那只对方怪兽破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(98462037,1))
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_BATTLE_START)
	e2:SetCountLimit(1)
	e2:SetCost(c98462037.descost2)
	e2:SetTarget(c98462037.destg2)
	e2:SetOperation(c98462037.desop2)
	c:RegisterEffect(e2)
end
-- ①效果的目标选择与发动检测函数：确认双方场上有卡，选择1张作为对象并登记破坏操作信息。
function c98462037.destg1(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() end
	-- 发动检测：确认双方场上存在至少1张卡可供破坏。
	if chk==0 then return Duel.IsExistingTarget(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
	-- 提示玩家选择要破坏的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家从双方场上选择1张卡作为对象并记录到变量g。
	local g=Duel.SelectTarget(tp,aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
	-- 登记操作信息：预计破坏对象卡g，数量为1。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- ①效果的结算处理函数：破坏对象卡成功后，若自己仍在场上且墓地魔法卡在3张以下，则在断点后将这张卡自身送去墓地。
function c98462037.desop1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁的对象卡记为tc。
	local tc=Duel.GetFirstTarget()
	-- 检查对象卡仍与本效果相关联，以效果原因将其破坏且确认破坏成功。
	if tc:IsRelateToEffect(e) and Duel.Destroy(tc,REASON_EFFECT)>0
		and c:IsRelateToEffect(e)
		-- 确认自己墓地的魔法卡数量小于等于3张。
		and Duel.GetMatchingGroupCount(Card.IsType,tp,LOCATION_GRAVE,0,nil,TYPE_SPELL)<=3 then
		-- 插入处理断点，使后续自身送去墓地的操作与前面的破坏视为不同时处理。
		Duel.BreakEffect()
		-- 将这张卡自身以效果原因送去墓地。
		Duel.SendtoGrave(c,REASON_EFFECT)
	end
end
-- ②效果的发动代价过滤函数：筛选墓地中可以被除外的魔法卡（缺陷提示：使用了IsAbleToRemove而非IsAbleToRemoveAsCost，详见第55行说明）。
function c98462037.cfilter(c)
	-- 【缺陷警告 / YGO352 确认属真实缺陷】cost专属筛选函数使用了非代价谓词c:IsAbleToRemove()，但descost2实际执行的是Duel.Remove(g,POS_FACEUP,REASON_COST)；依据ocgcore源码card.cpp:3733-3750，is_removeable_as_cost才会额外校验EFFECT_CANNOT_USE_AS_COST并按REASON_COST检查可否除外，若存在禁止作为cost除外等限制会导致错误放行或筛选不一致，应改用c:IsAbleToRemoveAsCost()。
	return c:IsType(TYPE_SPELL) and c:IsAbleToRemove()
end
-- ②效果的发动代价函数：从自己墓地选择1张魔法卡并作为代价除外。
function c98462037.descost2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 代价检测：确认自己墓地存在至少1张符合cfilter的魔法卡。
	if chk==0 then return Duel.IsExistingMatchingCard(c98462037.cfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 提示玩家选择要除外的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家从自己墓地选择1张魔法卡记为g。
	local g=Duel.SelectMatchingCard(tp,c98462037.cfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 将所选魔法卡g表侧表示除外作为发动代价（REASON_COST）。
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- ②效果的目标与操作信息函数：确认战斗对象存在且由对方控制，并登记破坏该对方怪兽的操作信息。
function c98462037.destg2(e,tp,eg,ep,ev,re,r,rp,chk)
	local tc=e:GetHandler():GetBattleTarget()
	if chk==0 then return tc and tc:IsControler(1-tp) end
	-- 登记操作信息：预计破坏战斗对象怪兽tc，数量为1。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,tc,1,0,0)
end
-- ②效果的结算处理函数：确认对方怪兽仍处于战斗关系且归对方控制，将其破坏。
function c98462037.desop2(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetHandler():GetBattleTarget()
	if tc:IsRelateToBattle() and tc:IsControler(1-tp) then
		-- 将那只对方怪兽tc以效果原因破坏。
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
