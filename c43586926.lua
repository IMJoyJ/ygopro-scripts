--ドル・ドラ
-- 效果：
-- 这个卡名的效果在决斗中只能使用1次。
-- ①：场上的这张卡被破坏送去墓地的回合的结束阶段才能发动。这张卡从墓地特殊召唤。这个效果特殊召唤的这张卡的攻击力·守备力变成1000。
function c43586926.initial_effect(c)
	-- 注册送墓时监听标记效果，用于记录本回合场上被破坏送墓的状态（注：卡文开头「这个卡名的效果在决斗中只能使用1次。」在regop注册的触发效果e1中通过EFFECT_COUNT_CODE_DUEL限制）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetCode(EVENT_TO_GRAVE)
	e1:SetOperation(c43586926.regop)
	c:RegisterEffect(e1)
end
-- 定义送墓监听操作函数：若因破坏原因且先前在场上，则在自身上注册本回合结束阶段可在墓地发动的特殊召唤诱发选发效果
function c43586926.regop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsReason(REASON_DESTROY) and c:IsPreviousLocation(LOCATION_ONFIELD) then
		-- ①：场上的这张卡被破坏送去墓地的回合的结束阶段才能发动。这张卡从墓地特殊召唤。这个效果特殊召唤的这张卡的攻击力·守备力变成1000。（注：spop中攻守变成1000的e1/e2存在YGO401真缺陷，官方FAQ 18191直接点名例举本卡）
		local e1=Effect.CreateEffect(c)
		e1:SetDescription(aux.Stringid(43586926,0))  --"特殊召唤"
		e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
		e1:SetRange(LOCATION_GRAVE)
		e1:SetCode(EVENT_PHASE+PHASE_END)
		e1:SetCountLimit(1,43586926+EFFECT_COUNT_CODE_DUEL)
		e1:SetTarget(c43586926.sptg)
		e1:SetOperation(c43586926.spop)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
	end
end
-- 定义特殊召唤效果的target函数：检查能否从墓地特殊召唤自身并设置操作信息
function c43586926.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置操作信息：告知引擎预计特殊召唤墓地的这张卡自身
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 定义特殊召唤效果的op函数：以SpecialSummonStep特召自身并施加攻守变成1000的单卡效果（注：e1及Clone的e2存在YGO401缺陷）
function c43586926.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查自身是否仍与效果关联并执行SpecialSummonStep特殊召唤自身至自己场上表侧表示
	if c:IsRelateToEffect(e) and Duel.SpecialSummonStep(c,0,tp,tp,false,false,POS_FACEUP) then
		-- 这个效果特殊召唤的这张卡的攻击力·守备力变成1000。（真实缺陷/YGO401：e1设置了EFFECT_FLAG_CANNOT_DISABLE且未包含RESET_DISABLE，Clone出的e2同步受影响，直接违反官方FAQ 18191）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SET_ATTACK)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetValue(1000)
		-- 【真实缺陷 / YGO401】仅作用于自身的怪兽攻守变化效果（spop的e1：EFFECT_SET_ATTACK及第43行Clone出的e2：EFFECT_SET_DEFENSE，owner==handler）在第39行误设EFFECT_FLAG_CANNOT_DISABLE且本行缺少+RESET_DISABLE。官方OCG FAQ 18191直接点名例举「ドル・ドラ」：被此效果特召的自身受到无限泡影/效果遮蒙者/技能抽取等无效时，攻守变成1000的适用应永久消失（恢复原本1500/1200），且无效结束后也不再恢复为1000。据ocgcore(effect.cpp:74-76, card.cpp:1750/2145)，当前写法会导致被无效时仍错误维持1000/1000。应移除EFFECT_FLAG_CANNOT_DISABLE并将本行改为e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_SET_DEFENSE)
		c:RegisterEffect(e2)
	end
	-- 结束分步特殊召唤流程，触发召唤成功等相关时点
	Duel.SpecialSummonComplete()
end
