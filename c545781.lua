--妖竜マハーマ
-- 效果：
-- ①：对方回合，自己或者对方受到战斗伤害时才能发动。这张卡从手卡特殊召唤。那之后，从以下效果选1个适用。
-- ●自己基本分回复那次战斗伤害的数值。
-- ●给与对方那次战斗伤害数值的伤害。
function c545781.initial_effect(c)
	-- ①：对方回合，自己或者对方受到战斗伤害时才能发动。这张卡从手卡特殊召唤。那之后，从以下效果选1个适用。●自己基本分回复那次战斗伤害的数值。●给与对方那次战斗伤害数值的伤害。【静态诊断缺陷(YGO402)】e1:SetCategory仅设置了CATEGORY_SPECIAL_SUMMON，漏写了CATEGORY_RECOVER和CATEGORY_DAMAGE。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(545781,0))  --"回复基本分"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
	e1:SetRange(LOCATION_HAND)
	e1:SetCode(EVENT_BATTLE_DAMAGE)
	e1:SetCondition(c545781.sumcon)
	e1:SetTarget(c545781.sumtg)
	e1:SetOperation(c545781.sumop)
	c:RegisterEffect(e1)
end
-- 效果①的发动条件函数：仅在对方回合才能发动。
function c545781.sumcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家是否为对方（1-tp）。
	return Duel.GetTurnPlayer()==1-tp
end
-- 效果①的发动对象/合法性校验函数：检查自己怪兽区有空位且这张卡可以从手卡特殊召唤。
function c545781.sumtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查：自己主要/额外怪兽区是否还有可用空位（大于0）。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记操作信息：预计特殊召唤效果处理卡（此卡自身）1只。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 效果①的处理函数：若自身仍与效果相关联则特殊召唤到自己场上，成功后让玩家选择回复自身等量基本分或给与对方等量效果伤害。
function c545781.sumop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 尝试将这张卡以表侧表示特殊召唤到自己场上，并判断是否特殊召唤成功（数量大于0）。
	if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 then
		-- 中断当前效果处理，使后续的回复基本分或给与伤害视为与特殊召唤不同时处理（遵循卡文“那之后”）。
		Duel.BreakEffect()
		-- 向自己发送选择效果的提示信息。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EFFECT)  --"请选择要发动的效果"
		-- 让自己在“回复基本分”和“给与伤害”两个选项中选择1个适用。
		local opt=Duel.SelectOption(tp,aux.Stringid(545781,0),aux.Stringid(545781,1))  --"回复基本分/给与伤害"
		if opt==0 then
			-- 选项0：使自己基本分回复那次战斗伤害数值（ev）。【真实缺陷(YGO402)】e1:SetCategory未包含CATEGORY_RECOVER，可能导致依赖Effect.IsHasCategory(CATEGORY_RECOVER)的连锁/检测逻辑漏判；建议将e1的SetCategory改为CATEGORY_SPECIAL_SUMMON+CATEGORY_RECOVER+CATEGORY_DAMAGE。
			Duel.Recover(tp,ev,REASON_EFFECT)
		else
			-- 选项1：给与对方那次战斗伤害数值（ev）的效果伤害。【真实缺陷(YGO402)】e1:SetCategory未包含CATEGORY_DAMAGE，可能导致依赖Effect.IsHasCategory(CATEGORY_DAMAGE)的连锁/检测逻辑漏判；建议将e1的SetCategory改为CATEGORY_SPECIAL_SUMMON+CATEGORY_RECOVER+CATEGORY_DAMAGE。
			Duel.Damage(1-tp,ev,REASON_EFFECT)
		end
	end
end
