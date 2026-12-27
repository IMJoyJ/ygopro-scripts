--異端なるフォボスコボス
-- 效果：
-- 4星怪兽×2
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：以对方场上1只效果怪兽为对象才能发动（这张卡有幻想魔族怪兽在作为超量素材的场合，这个效果在对方回合也能发动）。作为对象的怪兽的效果无效。那只怪兽是这个回合已进行战斗的场合，可以再把那个控制权直到结束阶段得到。
-- ②：这张卡和怪兽进行战斗的场合，那2只不会被那次战斗破坏。
local s,id,o=GetID()
-- 注册超量召唤手续、苏生限制以及效果①（非幻想魔素材为起动效果e1，有幻想魔素材为诱发即时效果e2）和效果②（战斗破坏抗性e3）。[脚本漏写/YGO402] e1及其克隆的e2未在SetCategory中包含CATEGORY_CONTROL。
function s.initial_effect(c)
	-- 设置超量召唤手续：等级4的怪兽×2。
	aux.AddXyzProcedure(c,nil,4,2)
	c:EnableReviveLimit()
	-- ①：以对方场上1只效果怪兽为对象才能发动（这张卡有幻想魔族怪兽在作为超量素材的场合，这个效果在对方回合也能发动）。作为对象的怪兽的效果无效。那只怪兽是这个回合已进行战斗的场合，可以再把那个控制权直到结束阶段得到。[脚本漏写/YGO402] e1:SetCategory仅设置了CATEGORY_DISABLE，漏写了可选分支用到的CATEGORY_CONTROL，应改为CATEGORY_DISABLE+CATEGORY_CONTROL。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"效果无效"
	e1:SetCategory(CATEGORY_DISABLE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.discon1)
	e1:SetTarget(s.distg)
	e1:SetOperation(s.disop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER)
	e2:SetCondition(s.discon2)
	c:RegisterEffect(e2)
	-- ②：这张卡和怪兽进行战斗的场合，那2只不会被那次战斗破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e3:SetTarget(s.indtg)
	e3:SetValue(1)
	c:RegisterEffect(e3)
end
-- e1的发动条件：这张卡的超量素材中没有幻想魔族怪兽（此时为自己回合的起动效果）。
function s.discon1(e,tp,eg,ep,ev,re,r,rp)
	return not e:GetHandler():GetOverlayGroup():IsExists(Card.IsRace,1,nil,RACE_ILLUSION)
end
-- e2的发动条件：这张卡有幻想魔族怪兽作为超量素材（此时为二速诱发即时效果，对方回合也能发动）。
function s.discon2(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetOverlayGroup():IsExists(Card.IsRace,1,nil,RACE_ILLUSION)
end
-- ①效果的取对象检查与信息设置：选择对方场上1只表侧表示且未被无效的效果怪兽作为对象，并设置无效效果操作信息。
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 合法对象校验（chkc）：必须是对方怪兽区满足aux.NegateMonsterFilter条件的卡。
	if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_MZONE) and aux.NegateMonsterFilter(chkc) end
	-- 发动前检查：对方怪兽区是否存在至少1只满足aux.NegateMonsterFilter条件的怪兽。
	if chk==0 then return Duel.IsExistingTarget(aux.NegateMonsterFilter,tp,0,LOCATION_MZONE,1,nil) end
	-- 向玩家tp发送选择提示：请选择要无效的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)  --"请选择要无效的卡"
	-- 让玩家tp选择对方怪兽区1只满足aux.NegateMonsterFilter条件的怪兽作为对象。
	local g=Duel.SelectTarget(tp,aux.NegateMonsterFilter,tp,0,LOCATION_MZONE,1,1,nil)
	-- 设置操作信息：预计使对象卡片组g的效果无效（CATEGORY_DISABLE）。
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,1,0,0)
end
-- ①效果的处理：确认对象仍在场上表侧且可被无效后，无效其效果；若该怪兽本回合已进行过战斗且可变更控制权，可选直到结束阶段得到其控制权。
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁指定的对象怪兽tc。
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) and tc:IsCanBeDisabledByEffect(e,false) then
		-- 使与tc相关的连锁效果无效化（里侧表示时重置）。
		Duel.NegateRelatedChain(tc,RESET_TURN_SET)
		-- 作为对象的怪兽的效果无效（赋予EFFECT_DISABLE，重置条件为RESET_EVENT+RESETS_STANDARD）。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		-- 作为对象的怪兽的效果无效（赋予EFFECT_DISABLE_EFFECT，重置条件为RESET_EVENT+RESETS_STANDARD，盖放时重置）。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetValue(RESET_TURN_SET)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
		-- 检查对象怪兽本回合是否已进行战斗（GetBattledGroupCount()>0）、能否变更控制权，并询问玩家是否适用后续效果得到控制权。
		if tc:GetBattledGroupCount()>0 and tc:IsControlerCanBeChanged() and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then  --"是否得到控制权？"
			-- 中断当前效果处理（Duel.BreakEffect），使后续夺取控制权视为不同时处理。
			Duel.BreakEffect()
			-- 直到下次结束阶段得到对象怪兽tc的控制权。[脚本漏写/YGO402] 本效果调用了Duel.GetControl但e1（及克隆的e2）的SetCategory仅含CATEGORY_DISABLE而未包含CATEGORY_CONTROL，虽为可选追加分支，仍会影响依赖Effect.IsHasCategory(CATEGORY_CONTROL)的判定，建议在e1处补为CATEGORY_DISABLE+CATEGORY_CONTROL。
			Duel.GetControl(tc,tp,PHASE_END,1)
		end
	end
end
-- e3的适用目标过滤：仅适用这张卡自身（tc）以及与这张卡进行战斗的怪兽（tc:GetBattleTarget()）。
function s.indtg(e,c)
	local tc=e:GetHandler()
	return c==tc or c==tc:GetBattleTarget()
end
