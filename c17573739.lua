--神禽王アレクトール
-- 效果：
-- 对方场上相同属性的怪兽表侧表示2只以上存在的场合，这张卡可以从手卡特殊召唤。1回合1次选择场上表侧表示存在的1张卡。选择的卡的效果在那个回合中无效。「神禽王 亚力克特」在场上只能有1张表侧表示存在。
function c17573739.initial_effect(c)
	c:SetUniqueOnField(1,1,17573739)
	-- 对方场上相同属性的怪兽表侧表示2只以上存在的场合，这张卡可以从手卡特殊召唤。（注册不可复制的手卡特殊召唤手续）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(c17573739.spcon)
	c:RegisterEffect(e1)
	-- 1回合1次选择场上表侧表示存在的1张卡。选择的卡的效果在那个回合中无效。（注：「神禽王 亚力克特」在场上只能有1张表侧表示存在已在第5行通过 SetUniqueOnField 实现）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(17573739,0))  --"效果无效"
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetTarget(c17573739.distg)
	e2:SetOperation(c17573739.disop)
	c:RegisterEffect(e2)
end
-- 筛选函数1：判断目标卡是否为表侧表示，且对方怪兽区另存在至少1只与该卡属性相同的表侧表示怪兽。
function c17573739.spfilter1(c,tp)
	-- 检查当前卡为表侧表示，并排除自身后在对方怪兽区查找是否存在至少1只相同属性的表侧表示怪兽。
	return c:IsFaceup() and Duel.IsExistingMatchingCard(c17573739.spfilter2,tp,0,LOCATION_MZONE,1,c,c:GetAttribute())
end
-- 筛选函数2：判断目标卡是否为表侧表示且属于指定属性 att。
function c17573739.spfilter2(c,att)
	return c:IsFaceup() and c:IsAttribute(att)
end
-- 特殊召唤手续条件函数：检查自己怪兽区有空位，且对方场上存在至少2只相同属性的表侧表示怪兽。
function c17573739.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 检查自己怪兽区是否有至少1个可用空位。
	return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查对方怪兽区是否存在满足 spfilter1 的怪兽（即存在2只以上同属性表侧表示怪兽）。
		and	Duel.IsExistingMatchingCard(c17573739.spfilter1,tp,0,LOCATION_MZONE,1,nil,tp)
end
-- 效果对象检查与选择函数：限定对象为场上任意1张表侧表示的卡，提示并选择1张作为对象。
function c17573739.distg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and chkc:IsFaceup() end
	-- 发动前检查场上是否存在至少1张可成为对象的表侧表示的卡。
	if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
	-- 向操作玩家发送选择提示信息：“请选择表侧表示的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让操作玩家选择双方场上1张表侧表示的卡作为本效果的对象。
	Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
end
-- 效果处理函数：确认对象仍为表侧表示、与本效果有联系且可被无效后，对其施加直到回合结束的 EFFECT_DISABLE、EFFECT_DISABLE_EFFECT（以及陷阱怪兽专用的 EFFECT_DISABLE_TRAPMONSTER）。
function c17573739.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁指定的第1个对象卡。
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) and tc:IsCanBeDisabledByEffect(e,false) then
		-- 选择的卡的效果在那个回合中无效。（施加 EFFECT_DISABLE 使该卡的怪兽效果在回合结束或标准重置前无效）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		-- 选择的卡的效果在那个回合中无效。（施加 EFFECT_DISABLE_EFFECT 使该卡发动的效果在回合结束或标准重置前无效；注：本效果缺少 SetValue(RESET_TURN_SET)，见诊断项）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		-- [静态诊断YGO307-确认真实脚本缺陷] 单卡无效化效果 e2 (EFFECT_DISABLE_EFFECT) 缺少 e2:SetValue(RESET_TURN_SET)。按 ocgcore/processor.cpp:2060-2069 与 4109-4117，目标卡在受此效果影响期间发动效果时生成的 EFFECT_DISABLE_CHAIN 会以 RESET_EVENT | deffect->get_value() 作为重置标志；缺少 RESET_TURN_SET 会导致目标怪兽发动效果后被翻为里侧表示时，其连锁无效状态无法随 RESET_TURN_SET 正确重置。
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
		if tc:IsType(TYPE_TRAPMONSTER) then
			-- 选择的卡的效果在那个回合中无效。（若对象是陷阱怪兽，则追加施加 EFFECT_DISABLE_TRAPMONSTER 使其在回合结束或标准重置前无效）
			local e3=Effect.CreateEffect(c)
			e3:SetType(EFFECT_TYPE_SINGLE)
			e3:SetCode(EFFECT_DISABLE_TRAPMONSTER)
			e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e3)
		end
	end
end
