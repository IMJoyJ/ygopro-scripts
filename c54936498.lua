--インフルーエンス・ドラゴン
-- 效果：
-- 1回合1次，选择自己场上表侧表示存在的1只怪兽才能发动。选择的怪兽直到结束阶段时变成龙族。
function c54936498.initial_effect(c)
	-- 1回合1次，选择自己场上表侧表示存在的1只怪兽才能发动。选择的怪兽直到结束阶段时变成龙族。【真实缺陷(YGO304)】tg函数第19行的if chkc对象转移校验漏写了chkc:IsControler(tp)，与卡文“自己场上”及同函数单侧SelectTarget矛盾。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(54936498,0))  --"种族变化"
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetCountLimit(1)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTarget(c54936498.tg)
	e1:SetOperation(c54936498.op)
	c:RegisterEffect(e1)
end
-- 目标怪兽过滤函数：筛选表侧表示且当前种族不是龙族的怪兽。
function c54936498.filter(c)
	return c:IsFaceup() and not c:IsRace(RACE_DRAGON)
end
-- 效果Target函数：包含对象转移校验（chkc）、发动合法性校验（chk==0）及选取自己场上1只符合条件怪兽为对象。
function c54936498.tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实缺陷(YGO304)】对象转移校验缺少chkc:IsControler(tp)限定！卡文规定只能选择“自己场上”的表侧表示怪兽，且同函数chk==0与SelectTarget均限定了tp单侧(LOCATION_MZONE,0)；漏写控制者检查会导致触发对象转移时可能错误选中对方场上的怪兽。应改为if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c54936498.filter(chkc) end。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c54936498.filter(chkc) end
	-- 发动前检查：自己怪兽区是否存在至少1只可成为对象的表侧表示非龙族怪兽。
	if chk==0 then return Duel.IsExistingTarget(c54936498.filter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向自己发送选择表侧表示怪兽的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让自己在自己怪兽区选择1只表侧表示非龙族怪兽作为效果对象。
	local g=Duel.SelectTarget(tp,c54936498.filter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- 效果处理函数：获取对象怪兽，若其仍为表侧表示且与效果关联，则给它赋予直到结束阶段变为龙族的效果。
function c54936498.op(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁所选取的第1个对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) then
		-- 选择的怪兽直到结束阶段时变成龙族。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CHANGE_RACE)
		e1:SetValue(RACE_DRAGON)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
	end
end
