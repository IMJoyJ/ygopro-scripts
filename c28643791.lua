--最後の進軍
-- 效果：
-- 选择自己场上表侧表示存在的1只名字带有「极神」的怪兽发动。直到这个回合的结束阶段时，选择的怪兽的效果无效化，不受这张卡以外的魔法·陷阱卡的效果影响。
function c28643791.initial_effect(c)
	-- 选择自己场上表侧表示存在的1只名字带有「极神」的怪兽发动。直到这个回合的结束阶段时，选择的怪兽的效果无效化，不受这张卡以外的魔法·陷阱卡的效果影响。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(c28643791.target)
	e1:SetOperation(c28643791.operation)
	c:RegisterEffect(e1)
end
-- 定义过滤条件：检查怪兽是否为表侧表示且卡名带有「极神」（字段 0x4b）。
function c28643791.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x4b)
end
-- 目标函数：检查发动时是否存在合法目标（以及在 chkc 分支下校验已选对象是否仍为自己怪兽区的表侧表示「极神」怪兽）。
function c28643791.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c28643791.filter(chkc) end
	-- 发动条件校验（chk==0）：确认自己怪兽区至少存在1只满足 filter 的表侧表示「极神」怪兽可作为对象。
	if chk==0 then return Duel.IsExistingTarget(c28643791.filter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向发动玩家发送提示信息：提示「请选择表侧表示的卡」。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让发动玩家从自己怪兽区选择1只满足 filter 的表侧表示「极神」怪兽，并设为本连锁的对象。
	local g=Duel.SelectTarget(tp,c28643791.filter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- 效果处理函数：获取之前选择的对象怪兽；若其仍表侧表示且与本效果有关联，则依次赋予「效果无效（EFFECT_DISABLE / EFFECT_DISABLE_EFFECT）」和「不受这张卡以外的魔法·陷阱卡效果影响（EFFECT_IMMUNE_EFFECT）」直到结束阶段。
function c28643791.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次发动时选择的唯一对象卡 tc。
	local tc=Duel.GetFirstTarget()
	local c=e:GetHandler()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) then
		-- 选择的怪兽的效果无效化（直到这个回合的结束阶段时）。通过 EFFECT_TYPE_SINGLE + EFFECT_DISABLE 使目标怪兽在场上的效果无效。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		-- 选择的怪兽的效果无效化（直到这个回合的结束阶段时）。通过 EFFECT_TYPE_SINGLE + EFFECT_DISABLE_EFFECT 使目标怪兽发动的效果也无效。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		-- 【真实脚本缺陷 / YGO307】EFFECT_DISABLE_EFFECT 缺少 e2:SetValue(RESET_TURN_SET)。经核查 ocgcore/processor.cpp:2060-2069，当怪兽在受 EFFECT_DISABLE_EFFECT 影响期间发动效果时，引擎会派生一个 EFFECT_DISABLE_CHAIN，其 reset_flag 设为 RESET_EVENT | deffect->get_value()；此处省略 SetValue 会导致 deffect->get_value() 为 0，即便 e2 本身包含 RESETS_STANDARD，派生出的 EFFECT_DISABLE_CHAIN 也缺少 RESET_TURN_SET，怪兽变为里侧表示时无法按标准规则重置该连锁无效状态。应补上 e2:SetValue(RESET_TURN_SET)。
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
		-- 不受这张卡以外的魔法·陷阱卡的效果影响（直到这个回合的结束阶段时）。通过 EFFECT_IMMUNE_EFFECT 配合 imfilter 实现对其他魔陷效果的免疫。
		local e3=Effect.CreateEffect(c)
		e3:SetType(EFFECT_TYPE_SINGLE)
		e3:SetCode(EFFECT_IMMUNE_EFFECT)
		e3:SetValue(c28643791.imfilter)
		-- 【真实脚本缺陷 / YGO334（无效死标志）】e3 的 owner 为本陷阱卡 c，而注册的 handler 为目标「极神」怪兽 tc（owner ~= handler）。经核查 ocgcore/effect.cpp:629-637，引擎在 effect::reset 中明确执行 if(owner != handler) reset_level &= ~RESET_DISABLE;，因此这里的 RESET_DISABLE 会被强行剥离、完全不起作用（属于冗余/误导性死标志，实际上也不希望 e3 因 e1/e2 无效化自身而提前消失）。正确写法应移除 RESET_DISABLE。
		e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e3)
	end
end
-- 免疫过滤函数 imfilter：当对方或己方的效果属于魔法·陷阱卡（TYPE_SPELL+TYPE_TRAP），且该效果的 owner 不是本卡（最后的进军）本身时返回 true，使目标怪兽不受其影响。
function c28643791.imfilter(e,re)
	return re:IsActiveType(TYPE_SPELL+TYPE_TRAP) and re:GetOwner()~=e:GetOwner()
end
