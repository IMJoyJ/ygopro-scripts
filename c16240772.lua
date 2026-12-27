--死の罪宝－ルシエラ
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：以自己场上1只7星以上的魔法师族怪兽为对象才能发动。以下效果各适用。
-- ●作为对象的表侧表示怪兽在这个回合不受其他怪兽的效果影响，下个回合的准备阶段送去墓地。
-- ●对方场上的全部怪兽的攻击力下降作为对象的怪兽的攻击力数值。这个效果让攻击力变成0的场合，再把那怪兽破坏。
local s,id,o=GetID()
-- 注册卡片的发动效果e1（以7星以上魔法师族怪兽为对象赋予抗性、下回合送墓并降低对方全体怪兽攻击力），限制1回合1张且可在伤害步骤计算前发动
function s.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：以自己场上1只7星以上的魔法师族怪兽为对象才能发动。以下效果各适用。（存在真实缺陷：SetCategory仅声明CATEGORY_ATKCHANGE，漏标了CATEGORY_DESTROY）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e1:SetHintTiming(TIMING_DAMAGE_STEP,TIMING_DAMAGE_STEP+TIMINGS_CHECK_MONSTER)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	-- 限制若在伤害步骤发动，则仅能在伤害计算前发动
	e1:SetCondition(aux.dscon)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
-- 对象怪兽过滤条件：自己场上表侧表示、7星以上的魔法师族怪兽
function s.filter(c)
	return c:IsFaceup() and c:IsLevelAbove(7) and c:IsRace(RACE_SPELLCASTER)
end
-- 发动效果的目标函数：检查自己场上是否存在符合条件的魔法师族怪兽并选择1只作为对象
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.filter(chkc) end
	-- 检查自己场上是否存在至少1只可作为对象的7星以上表侧表示魔法师族怪兽
	if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向自己发送选择表侧表示的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 选择自己场上1只符合条件的魔法师族怪兽作为效果对象
	Duel.SelectTarget(tp,s.filter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- 对方怪兽过滤条件：表侧表示且攻击力大于0的怪兽
function s.dfilter(c)
	-- 检查怪兽是否为表侧表示且当前攻击力大于0
	return c:IsFaceup() and aux.nzatk(c)
end
-- 发动效果的处理函数：赋予对象怪兽不受其他怪兽效果影响及下回合准备阶段送墓的效果，随后令对方攻击力大于0的怪兽下降攻击力并破坏降至0的怪兽
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时选择的自己场上那只魔法师族对象怪兽
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) then return end
	local chk
	if tc:IsFaceup() and not tc:IsImmuneToEffect(e) then
		-- 作为对象的表侧表示怪兽在这个回合不受其他怪兽的效果影响
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_IMMUNE_EFFECT)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e1:SetValue(s.efilter)
		tc:RegisterEffect(e1)
		-- 下个回合的准备阶段送去墓地（注册不入连锁的持续触发效果）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e2:SetCode(EVENT_PHASE+PHASE_STANDBY)
		e2:SetRange(LOCATION_MZONE)
		e2:SetCountLimit(1)
		-- 记录效果适用时的当前回合数用于判定下个回合
		e2:SetLabel(Duel.GetTurnCount())
		e2:SetCondition(s.tgcon)
		e2:SetOperation(s.tgop)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_STANDBY,2)
		tc:RegisterEffect(e2)
		chk=true
	end
	-- 获取对方场上所有表侧表示且攻击力大于0的怪兽
	local g=Duel.GetMatchingGroup(s.dfilter,tp,0,LOCATION_MZONE,nil)
	if tc:IsFaceup() and #g>0 then
		-- 若此前已成功对对象怪兽适用了抗性与送墓效果，则中断当前效果处理（使降攻与前述适用不同时处理）
		if chk then Duel.BreakEffect() end
		local atkd=tc:GetAttack()
		local dg=Group.CreateGroup()
		-- 遍历对方场上每只符合条件的表侧表示怪兽
		for sc in aux.Next(g) do
			local patk=sc:GetAttack()
			-- 对方场上的全部怪兽的攻击力下降作为对象的怪兽的攻击力数值（永续单体攻击力下降效果）
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_UPDATE_ATTACK)
			e1:SetValue(-atkd)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			sc:RegisterEffect(e1)
			if patk~=0 and sc:IsAttack(0) then dg:AddCard(sc) end
		end
		if #dg>0 then
			-- 中断当前效果处理，使之后的破坏操作与攻击力下降视为不同时处理
			Duel.BreakEffect()
			-- 【真实脚本缺陷/YGO402】将此次效果攻击力变为0的对方怪兽破坏；但效果e1的SetCategory仅声明了CATEGORY_ATKCHANGE，漏标了CATEGORY_DESTROY，属于分类漏标缺陷（可能影响依赖SetCategory判定破坏效果的连锁/检测）
			Duel.Destroy(dg,REASON_EFFECT)
		end
	end
end
-- 免疫效果的过滤函数：仅免疫自己以外的其他怪兽发动的效果
function s.efilter(e,te)
	return te:IsActiveType(TYPE_MONSTER) and te:GetOwner()~=e:GetHandler()
end
-- 送墓效果的触发条件：检查当前回合数是否已不同于记录的发动回合数
function s.tgcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判定当前回合数不等于记录的发动回合数（确保在下个回合的准备阶段触发）
	return Duel.GetTurnCount()~=e:GetLabel()
end
-- 送墓效果的处理函数：重置效果本身，在恰好为下个回合时提示卡名并将对象怪兽送去墓地
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	e:Reset()
	-- 若当前回合数不等于发动回合数加1（即已错过下个回合）则直接返回
	if Duel.GetTurnCount()~=e:GetLabel()+1 then return end
	-- 显示卡片发动的动画提示（不入连锁处理）
	Duel.Hint(HINT_CARD,0,id)
	-- 以效果原因将该对象怪兽送去墓地
	Duel.SendtoGrave(e:GetHandler(),REASON_EFFECT)
end
