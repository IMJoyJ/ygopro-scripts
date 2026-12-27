--セイバー・シャーク
-- 效果：
-- 这张卡不能作为同调素材。自己的主要阶段时，可以选择场上1只鱼族怪兽，从以下效果选择1个发动。这个效果1回合可以使用最多2次。这个效果发动的回合，自己不能把水属性以外的怪兽特殊召唤。
-- ●选择的怪兽的等级上升1星。
-- ●选择的怪兽的等级下降1星。
function c63193879.initial_effect(c)
	-- 自己的主要阶段时，可以选择场上1只鱼族怪兽，从以下效果选择1个发动。这个效果1回合可以使用最多2次。这个效果发动的回合，自己不能把水属性以外的怪兽特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(63193879,0))  --"效果发动"
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(2)
	e1:SetCost(c63193879.cost)
	e1:SetTarget(c63193879.target)
	e1:SetOperation(c63193879.operation)
	c:RegisterEffect(e1)
	-- 这张卡不能作为同调素材。（注册不可无效、不可复制的EFFECT_CANNOT_BE_SYNCHRO_MATERIAL永续效果）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_CANNOT_BE_SYNCHRO_MATERIAL)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	-- 【静态诊断 YGO346 - 真实裁定边界缺陷】注册自定义活动计数器（ACTIVITY_SPSUMMON），用于判定本回合发动前是否已特召过水属性以外的怪兽。但 counterfilter 未校验 c:IsFaceup()：按 OCG 裁定里侧表示特殊召唤的怪兽不具备公开属性，若本回合曾里侧特召水属性怪兽会漏计而误允许发动，建议补充 c:IsFaceup() 判定
	Duel.AddCustomActivityCounter(63193879,ACTIVITY_SPSUMMON,c63193879.counterfilter)
end
-- 自定义特召计数器过滤函数counterfilter：判定怪兽是否为水属性（缺少IsFaceup()校验，参见第23行说明）
function c63193879.counterfilter(c)
	return c:IsAttribute(ATTRIBUTE_WATER)
end
-- 发动代价cost：发动前检查本回合是否未特召过水属性以外的怪兽，并注册誓约限制直到回合结束禁止特召水属性以外的怪兽
function c63193879.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动合法性检查：确认本回合己方非水属性特殊召唤计数器（63193879）为0
	if chk==0 then return Duel.GetCustomActivityCount(63193879,tp,ACTIVITY_SPSUMMON)==0 end
	-- 这个效果发动的回合，自己不能把水属性以外的怪兽特殊召唤。（注册带EFFECT_FLAG_OATH的全局EFFECT_CANNOT_SPECIAL_SUMMON效果，限制持续至回合结束）
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c63193879.splimit)
	-- 向己方注册限制特殊召唤水属性以外怪兽的誓约效果e1
	Duel.RegisterEffect(e1,tp)
end
-- 特召限制目标函数splimit：决定哪些怪兽被禁止特殊召唤
function c63193879.splimit(e,c)
	-- 【静态诊断 YGO392 - 需区分说明】卡文为「水属性以外」，此处写为 c:GetAttribute()~=ATTRIBUTE_WATER。依据官方 FAQ fid=23509，同时拥有水属性与其他属性的多属性怪兽既视作水属性也视作水属性以外，因此 c:GetAttribute()~=ATTRIBUTE_WATER 返回 true 实际上符合多属性裁定；但面对无属性（0）等情形与标准 API 语义不一致，推荐改用 c:IsNonAttribute(ATTRIBUTE_WATER) 或 c:IsAttribute(ATTRIBUTE_ALL-ATTRIBUTE_WATER) 以保持严谨
	return c:GetAttribute()~=ATTRIBUTE_WATER
end
-- 定义取对象过滤函数filter：场上表侧表示、种族为鱼族且当前等级大于0（排除超量/连接等无等级怪兽）的怪兽
function c63193879.filter(c)
	return c:IsFaceup() and c:IsRace(RACE_FISH) and c:GetLevel()>0
end
-- 效果目标函数target：检查并选择场上1只符合filter的鱼族怪兽，再根据其等级决定可选「上升1星」或「上升1星/下降1星」
function c63193879.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c63193879.filter(chkc) end
	-- 发动合法性检查：双方场上是否存在至少1只满足filter且可成为对象的鱼族怪兽
	if chk==0 then return Duel.IsExistingTarget(c63193879.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向玩家发送提示消息：请选择表侧表示的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 从双方场上选择1只满足filter的鱼族怪兽作为对象
	local g=Duel.SelectTarget(tp,c63193879.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	local op=0
	-- 若所选怪兽当前为1星（无法再下降等级），则仅提供选项「等级上升1星」
	if g:GetFirst():IsLevel(1) then op=Duel.SelectOption(tp,aux.Stringid(63193879,1))  --"等级上升1星"
	-- 否则提供「等级上升1星」与「等级下降1星」两个选项
	else op=Duel.SelectOption(tp,aux.Stringid(63193879,1),aux.Stringid(63193879,2)) end  --"等级上升1星/等级下降1星"
	e:SetLabel(op)
end
-- 效果处理函数operation：若对象怪兽仍表侧表示且与本效果关联，则依据e:GetLabel()使其等级上升或下降1星
function c63193879.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象怪兽tc
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) then
		-- ●选择的怪兽的等级上升1星。●选择的怪兽的等级下降1星。（赋予不可被无效、重置为RESET_EVENT+RESETS_STANDARD的EFFECT_UPDATE_LEVEL）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetCode(EFFECT_UPDATE_LEVEL)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		if e:GetLabel()==0 then
			e1:SetValue(1)
		else e1:SetValue(-1) end
		tc:RegisterEffect(e1)
	end
end
