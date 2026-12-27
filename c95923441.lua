--トラミッド・ハンター
-- 效果：
-- ①：场地魔法卡表侧表示存在的场合，自己在通常召唤外加上只有1次，自己主要阶段可以把1只岩石族怪兽召唤。
-- ②：对方回合1次，以自己场上1张「三形金字塔」场地魔法卡为对象才能发动。那张卡送去墓地，从卡组把和那张卡卡名不同的1张「三形金字塔」场地魔法卡发动。
function c95923441.initial_effect(c)
	-- ①：场地魔法卡表侧表示存在的场合，自己在通常召唤外加上只有1次，自己主要阶段可以把1只岩石族怪兽召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(95923441,1))  --"使用「三形金字塔的猎人」的效果召唤"
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(LOCATION_HAND+LOCATION_MZONE,0)
	e1:SetCode(EFFECT_EXTRA_SUMMON_COUNT)
	e1:SetCondition(c95923441.sumcon)
	-- 设置额外通常召唤效果的适用对象为岩石族怪兽
	e1:SetTarget(aux.TargetBoolFunction(Card.IsRace,RACE_ROCK))
	c:RegisterEffect(e1)
	-- ②：对方回合1次，以自己场上1张「三形金字塔」场地魔法卡为对象才能发动。那张卡送去墓地，从卡组把和那张卡卡名不同的1张「三形金字塔」场地魔法卡发动。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(95923441,0))  --"场地魔法卡发动"
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1)
	e2:SetHintTiming(0,TIMING_END_PHASE)
	e2:SetCondition(c95923441.condition)
	e2:SetTarget(c95923441.target)
	e2:SetOperation(c95923441.operation)
	c:RegisterEffect(e2)
end
-- 效果①的适用条件：检查双方场地区域是否存在至少1张表侧表示的场地魔法卡
function c95923441.sumcon(e)
	-- 检测双方场地区域（LOCATION_FZONE）中是否存在表侧表示的卡
	return Duel.IsExistingMatchingCard(Card.IsFaceup,0,LOCATION_FZONE,LOCATION_FZONE,1,nil)
end
-- 效果②的卡组检索过滤条件：「三形金字塔」场地魔法卡、其发动效果当前可由tp发动（忽略位置与对象限制），且卡名与被送墓的原场地魔法不同
function c95923441.filter(c,tp,code)
	return c:IsType(TYPE_FIELD) and c:IsSetCard(0xe2) and c:GetActivateEffect():IsActivatable(tp,true,true) and not c:IsCode(code)
end
-- 效果②的发动条件：检查当前是否为对方回合
function c95923441.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家是否不是效果控制者tp
	return Duel.GetTurnPlayer()~=tp
end
-- 效果②的发动检查与对象设置：获取自己场地区域的卡，验证其为表侧表示、属于「三形金字塔」、可送去墓地且可成为效果对象，并确认卡组有不同卡名的可发动「三形金字塔」场地魔法
function c95923441.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 获取自己场地区域（LOCATION_FZONE）第0格的场地魔法卡
	local tc=Duel.GetFieldCard(tp,LOCATION_FZONE,0)
	if chkc then return false end
	if chk==0 then return tc and tc:IsFaceup() and tc:IsSetCard(0xe2) and tc:IsAbleToGrave() and tc:IsCanBeEffectTarget(e)
		-- 确认自己卡组中存在至少1张与tc卡名不同且可发动的「三形金字塔」场地魔法卡
		and Duel.IsExistingMatchingCard(c95923441.filter,tp,LOCATION_DECK,0,1,nil,tp,tc:GetCode()) end
	-- 将自己场上的场地魔法卡tc设为当前连锁的对象卡
	Duel.SetTargetCard(tc)
	-- 设置操作信息：预计将对象卡tc送去墓地
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,tc,1,0,0)
end
-- 效果②的处理函数：将对象场地魔法送去墓地后，从卡组选择1张不同卡名的「三形金字塔」场地魔法表侧放置到自己场地区域，消耗其发动次数、执行其发动cost（如有）并触发场地魔法发动事件（4179255）
function c95923441.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取效果②发动时指定的对象场地魔法卡
	local tc=Duel.GetFirstTarget()
	-- 【真实脚本缺陷（YGO402）】确认对象卡tc仍与效果关联并将其以效果送去墓地，但效果e2注册时漏写了e2:SetCategory(CATEGORY_TOGRAVE)（尽管第43行已声明CATEGORY_TOGRAVE的SetOperationInfo）。影响：依赖IsHasCategory/GetCategory检测送墓分类的卡片或判定无法识别e2包含送墓效果。正确思路：在e2初始化处补齐e2:SetCategory(CATEGORY_TOGRAVE)
	if tc:IsRelateToEffect(e) and Duel.SendtoGrave(tc,REASON_EFFECT)~=0 then
		-- 向操作玩家发送选择提示信息：请选择要放置到场上的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)  --"请选择要放置到场上的卡"
		-- 让操作玩家从自己卡组选择1张满足filter的与tc卡名不同的「三形金字塔」场地魔法卡
		local g=Duel.SelectMatchingCard(tp,c95923441.filter,tp,LOCATION_DECK,0,1,1,nil,tp,tc:GetCode())
		if g:GetCount()>0 then
			local tc=g:GetFirst()
			-- 将选中的场地魔法卡以表侧表示移动到自己场地区域并立即适用其效果
			Duel.MoveToField(tc,tp,tp,LOCATION_FZONE,POS_FACEUP,true)
			local te=tc:GetActivateEffect()
			te:UseCountLimit(tp,1,true)
			local tep=tc:GetControler()
			local cost=te:GetCost()
			if cost then cost(te,tep,eg,ep,ev,re,r,rp,1) end
			-- 触发场地魔法卡发动相关事件（4179255），以通知其他监听场地魔法发动的效果
			Duel.RaiseEvent(tc,4179255,te,0,tp,tp,Duel.GetCurrentChain())
		end
	end
end
