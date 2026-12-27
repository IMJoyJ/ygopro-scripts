--クロック・ワイバーン
-- 效果：
-- 这个卡名的效果1回合只能使用1次。
-- ①：这张卡召唤·特殊召唤成功的场合才能发动。这张卡的攻击力变成一半，在自己场上把1只「时钟衍生物」（电子界族·风·1星·攻/守0）特殊召唤。
function c21830679.initial_effect(c)
	-- 这个卡名的效果1回合只能使用1次。①：这张卡召唤·特殊召唤成功的场合才能发动。这张卡的攻击力变成一半，在自己场上把1只「时钟衍生物」（电子界族·风·1星·攻/守0）特殊召唤。（注：e1仅设置CATEGORY_SPECIAL_SUMMON，未含CATEGORY_TOKEN，但target中登记了CATEGORY_TOKEN信息）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(21830679,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetCountLimit(1,21830679)
	e1:SetTarget(c21830679.target)
	e1:SetOperation(c21830679.operation)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
end
-- 效果的目标函数：发动时检查自己怪兽区有空位且能特殊召唤「时钟衍生物」，并登记特殊召唤与衍生物的操作信息。
function c21830679.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动时（chk==0）检查自己怪兽区是否至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 同时检查自己是否可以将「时钟衍生物」（21830680，电子界族·风·1星·攻/守0）以表侧表示特殊召唤。
		and Duel.IsPlayerCanSpecialSummonMonster(tp,21830680,0,TYPES_TOKEN_MONSTER,0,0,1,RACE_CYBERSE,ATTRIBUTE_WIND) end
	-- 登记操作信息：预计在自己场上特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,0)
	-- 登记操作信息：预计产生1只衍生物（CATEGORY_TOKEN）。
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,tp,0)
end
-- 效果的结算函数：若自身仍关联效果、表侧表示且不受此效果免疫，先注册令自身攻击力减半的效果（第33行漏写RESET_DISABLE，详见诊断注释），再在未受攻守倒置影响且满足空位与特召条件时生成并特殊召唤1只「时钟衍生物」。
function c21830679.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsFaceup() and not c:IsImmuneToEffect(e) then
		-- 这张卡的攻击力变成一半，（注：第33行缺少RESET_DISABLE，详见诊断注释）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SET_ATTACK_FINAL)
		e1:SetValue(math.ceil(c:GetAttack()/2))
		-- [真实缺陷/YGO401] 缺少 RESET_DISABLE：e1 是由自身诱发效果注册、仅作用于自身（owner==handler）的 EFFECT_TYPE_SINGLE 攻守变更效果。经核查官方 OCG FAQ 18191 与 ocgcore（effect.cpp:76、635），此类效果在被无限泡影/效果遮蒙者等无效时应停止适用且在回合结束临时无效解除后不会恢复；当前仅设 RESET_EVENT+RESETS_STANDARD，导致临时无效期间虽因 STATUS_DISABLED 暂时恢复原攻，但并未真正重置移除 e1，无效结束后攻击力会错误地再次掉回一半。应改为 e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)。
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e1)
		-- 确认这张卡未受到攻击力/守备力变化倒置效果（如天邪鬼的诅咒，即攻击力变化确实成功适用）的影响，且自己怪兽区仍有空位。
		if not c:IsHasEffect(EFFECT_REVERSE_UPDATE) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			-- 同时再次确认结算时自己仍可以特殊召唤「时钟衍生物」（21830680，电子界族·风·1星·攻/守0）。
			and Duel.IsPlayerCanSpecialSummonMonster(tp,21830680,0,TYPES_TOKEN_MONSTER,0,0,1,RACE_CYBERSE,ATTRIBUTE_WIND) then
			-- 创建1只「时钟衍生物」（卡号21830680）。
			local token=Duel.CreateToken(tp,21830680)
			-- 将创建的「时钟衍生物」以表侧表示特殊召唤到自己场上。
			Duel.SpecialSummon(token,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
