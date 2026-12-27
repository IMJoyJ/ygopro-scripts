--巨大戦艦 ビッグ・コアMk－Ⅲ
-- 效果：
-- ①：只有对方场上才有怪兽存在的场合，这张卡可以从手卡守备表示特殊召唤。
-- ②：这张卡召唤·特殊召唤的场合发动。给这张卡放置3个指示物。
-- ③：这张卡不会被战斗破坏。
-- ④：这张卡进行战斗的伤害步骤结束时发动。这张卡1个指示物取除。不能取除的场合，这张卡破坏。
-- ⑤：把墓地的这张卡除外才能发动。自己墓地的「巨大战舰」怪兽全部回到卡组。
function c82821760.initial_effect(c)
	c:EnableCounterPermit(0x1f)
	-- ①：只有对方场上才有怪兽存在的场合，这张卡可以从手卡守备表示特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_SPSUM_PARAM)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetTargetRange(POS_FACEUP_DEFENSE,0)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(c82821760.sprcon)
	c:RegisterEffect(e1)
	-- ②：这张卡召唤·特殊召唤的场合发动。给这张卡放置3个指示物。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(82821760,0))
	e2:SetCategory(CATEGORY_COUNTER)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetTarget(c82821760.cttg)
	e2:SetOperation(c82821760.ctop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e3)
	-- ③：这张卡不会被战斗破坏。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE)
	e4:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e4:SetValue(1)
	c:RegisterEffect(e4)
	-- ④：这张卡进行战斗的伤害步骤结束时发动。这张卡1个指示物取除。不能取除的场合，这张卡破坏。
	aux.EnableBESRemove(c)
	-- ⑤：把墓地的这张卡除外才能发动。自己墓地的「巨大战舰」怪兽全部回到卡组。
	local e6=Effect.CreateEffect(c)
	e6:SetDescription(aux.Stringid(82821760,2))
	e6:SetCategory(CATEGORY_TODECK)
	e6:SetType(EFFECT_TYPE_IGNITION)
	e6:SetRange(LOCATION_GRAVE)
	-- 设置⑤效果的发动代价：将墓地的这张卡表侧表示除外。
	e6:SetCost(aux.bfgcost)
	e6:SetTarget(c82821760.tdtg)
	e6:SetOperation(c82821760.tdop)
	c:RegisterEffect(e6)
end
-- ①效果的规则特殊召唤条件检查：仅当自己怪兽区没有怪兽、对方怪兽区有怪兽且自己怪兽区有空位时才能从手卡守备表示特殊召唤。
function c82821760.sprcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 检查自己怪兽区域没有任何怪兽。
	return Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)==0
		-- 检查对方怪兽区域至少存在1只怪兽。
		and Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE)>0
		-- 检查自己怪兽区域至少有1个可用的空位。
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
end
-- ②效果的必发目标函数：强制发动并登记给自身放置3个指示物的操作信息。
function c82821760.cttg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置当前连锁的操作信息：放置3个 0x1f 类型指示物（CATEGORY_COUNTER）。
	Duel.SetOperationInfo(0,CATEGORY_COUNTER,nil,3,0,0x1f)
end
-- ②效果的处理：若这张卡仍与效果关联，则给自己放置3个 0x1f 类型指示物。
function c82821760.ctop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():IsRelateToEffect(e) then
		e:GetHandler():AddCounter(0x1f,3)
	end
end
-- 过滤⑤效果的墓地回收目标：筛选自己墓地中可返回卡组的「巨大战舰」卡片（注：此处缺少 c:IsType(TYPE_MONSTER) 判定，见第62行诊断）。
function c82821760.tdfilter(c)
	-- 【潜在脚本缺陷·YGO264】卡文⑤明确限定自己墓地的「巨大战舰」怪兽全部回到卡组，但墓地（非怪兽区）过滤函数 c82821760.tdfilter 仅检查了 c:IsSetCard(0x15) 与 c:IsAbleToDeck()，缺少 c:IsType(TYPE_MONSTER)；一旦「巨大战舰」字段存在或后续扩充魔法·陷阱卡，将会误检并错误将其一同洗回卡组，正确写法应补充 c:IsType(TYPE_MONSTER)。
	return c:IsSetCard(0x15) and c:IsAbleToDeck()
end
-- ⑤效果的发动合法性检查与操作信息登记：检查排除自身代价后墓地是否还有至少1张可回卡组的「巨大战舰」卡。
function c82821760.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己墓地除这张卡本身以外，是否存在至少1张满足 tdfilter 条件的卡可返回卡组。
	if chk==0 then return Duel.IsExistingMatchingCard(c82821760.tdfilter,tp,LOCATION_GRAVE,0,1,e:GetHandler()) end
	-- 获取自己墓地除这张卡以外所有满足 tdfilter 条件的卡组成的集合。
	local g=Duel.GetMatchingGroup(c82821760.tdfilter,tp,LOCATION_GRAVE,0,e:GetHandler())
	-- 设置当前连锁的操作信息：预计将墓地中筛选出的卡片全部返回卡组（CATEGORY_TODECK）。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,g:GetCount(),0,0)
end
-- ⑤效果的处理：获取墓地中所有满足条件的卡，进行王家长眠之谷无效检测后将其全部洗回卡组。
function c82821760.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取处理时自己墓地所有满足 tdfilter 条件的卡（此时本卡已因代价除外，无需再排除自身）。
	local g=Duel.GetMatchingGroup(c82821760.tdfilter,tp,LOCATION_GRAVE,0,nil)
	-- 检查这些卡片是否受到王家长眠之谷等墓地保护效果影响；若被无效则中断处理。
	if aux.NecroValleyNegateCheck(g) then return end
	-- 将筛选出的卡片全部返回持有者卡组并洗牌。
	Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
end
