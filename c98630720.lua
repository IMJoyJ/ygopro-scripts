--ヴァレルエンド・ドラゴン
-- 效果：
-- 效果怪兽3只以上
-- 这个卡名的③的效果1回合只能使用1次。
-- ①：场上的这张卡不会被战斗·效果破坏，双方不能把这张卡作为怪兽的效果的对象。
-- ②：这张卡可以向对方怪兽全部各作1次攻击。
-- ③：自己·对方回合，以场上1只效果怪兽和自己墓地1只「弹丸」怪兽为对象才能发动（对方不能对应这个发动把卡的效果发动）。那只场上的怪兽的效果无效，那只墓地的怪兽特殊召唤。
function c98630720.initial_effect(c)
	-- 效果怪兽3只以上：添加连接召唤手续，使用至少3只连接类型为效果怪兽的怪兽作为素材
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkType,TYPE_EFFECT),3)
	c:EnableReviveLimit()
	-- ①：场上的这张卡不会被战斗·效果破坏
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e1:SetValue(1)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	c:RegisterEffect(e2)
	-- ①：双方不能把这张卡作为怪兽的效果的对象。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e3:SetRange(LOCATION_MZONE)
	e3:SetValue(c98630720.efilter)
	c:RegisterEffect(e3)
	-- ②：这张卡可以向对方怪兽全部各作1次攻击。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE)
	e4:SetCode(EFFECT_ATTACK_ALL)
	e4:SetValue(1)
	c:RegisterEffect(e4)
	-- 这个卡名的③的效果1回合只能使用1次。③：自己·对方回合，以场上1只效果怪兽和自己墓地1只「弹丸」怪兽为对象才能发动（对方不能对应这个发动把卡的效果发动）。那只场上的怪兽的效果无效，那只墓地的怪兽特殊召唤。（【真实缺陷/YGO307】无效化子效果 e2 缺少 SetValue(RESET_TURN_SET)，详见第84行说明）
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(98630720,0))
	e5:SetCategory(CATEGORY_DISABLE+CATEGORY_SPECIAL_SUMMON)
	e5:SetType(EFFECT_TYPE_QUICK_O)
	e5:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e5:SetCode(EVENT_FREE_CHAIN)
	e5:SetRange(LOCATION_MZONE)
	e5:SetCountLimit(1,98630720)
	e5:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e5:SetTarget(c98630720.distg)
	e5:SetOperation(c98630720.disop)
	c:RegisterEffect(e5)
end
-- 定义不可取对象过滤函数，当发动的效果类型为怪兽效果时返回 true
function c98630720.efilter(e,re,rp)
	return re:IsActiveType(TYPE_MONSTER)
end
-- 定义特召对象过滤函数，筛选卡名含有「弹丸」(0x102)且可被特殊召唤的怪兽
function c98630720.spfilter(c,e,tp)
	return c:IsSetCard(0x102) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 定义发动目标检查函数，确认自己怪兽区有空位且双方场上存在可被无效的效果怪兽、自己墓地存在可特召的「弹丸」怪兽
function c98630720.distg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 发动检查：确认自己怪兽区域至少有1个可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动检查：确认双方场上至少存在1只可成为对象且可被无效的表侧效果怪兽
		and Duel.IsExistingTarget(aux.NegateEffectMonsterFilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
		-- 发动检查：确认自己墓地至少存在1只可成为对象并可特召的「弹丸」怪兽
		and Duel.IsExistingTarget(c98630720.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向己方玩家发送选择提示信息“请选择要无效的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)  --"请选择要无效的卡"
	-- 从双方怪兽区域选择1只满足 aux.NegateEffectMonsterFilter 的效果怪兽作为无效对象
	local g1=Duel.SelectTarget(tp,aux.NegateEffectMonsterFilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	e:SetLabelObject(g1:GetFirst())
	-- 向己方玩家发送选择提示信息“请选择要特殊召唤的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己墓地选择1只满足 spfilter 的「弹丸」怪兽作为特殊召唤对象
	local g2=Duel.SelectTarget(tp,c98630720.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 登记操作信息：使所选的1只场上效果怪兽效果无效
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g1,1,0,0)
	-- 登记操作信息：特殊召唤所选的1只墓地「弹丸」怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g2,1,0,0)
	-- 设置连锁限制，禁止对方对应这个效果的发动把卡的效果发动
	Duel.SetChainLimit(c98630720.chlimit)
end
-- 定义连锁限制函数，仅允许发动方玩家自己（tp==ep）进行连锁
function c98630720.chlimit(e,ep,tp)
	return tp==ep
end
-- 定义效果处理函数，使所选场上怪兽的效果无效并特殊召唤所选墓地的「弹丸」怪兽
function c98630720.disop(e,tp,eg,ep,ev,re,r,rp)
	local hc=e:GetLabelObject()
	-- 获取本次连锁指定的全部对象卡片组（包含要无效的场上怪兽与要特召的墓地怪兽）
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	local tc=g:GetFirst()
	if tc==hc then tc=g:GetNext() end
	if hc:IsRelateToEffect(e) and hc:IsCanBeDisabledByEffect(e) then
		-- 使与该场上怪兽相关的连锁效果无效化，并在其变为里侧表示或离场等时重置
		Duel.NegateRelatedChain(hc,RESET_TURN_SET)
		local c=e:GetHandler()
		-- 那只场上的怪兽的效果无效（注册单卡 EFFECT_DISABLE，离开/变里侧等时重置）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		hc:RegisterEffect(e1)
		-- 那只场上的怪兽的效果无效（注册单卡 EFFECT_DISABLE_EFFECT，【真实缺陷/YGO307】缺少 e2:SetValue(RESET_TURN_SET)，详见第84行说明）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		-- 【真实缺陷/YGO307】e2 设置了 EFFECT_DISABLE_EFFECT 但未调用 e2:SetValue(RESET_TURN_SET)。据 ocgcore/processor.cpp，引擎派生 EFFECT_DISABLE_CHAIN 时以 RESET_EVENT|deffect->get_value() 作为重置标志；缺少 SetValue(RESET_TURN_SET) 时，若被无效的怪兽之后发动效果并在处理前变为里侧表示，派生的无效连锁效果无法正确重置，建议补上 e2:SetValue(RESET_TURN_SET)。
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		hc:RegisterEffect(e2)
		if tc:IsRelateToEffect(e) then
			-- 若墓地对象仍与效果保持联系，则将其表侧表示特殊召唤到自己场上
			Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
