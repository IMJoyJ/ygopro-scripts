--シャドウ・ダイバー
-- 效果：
-- 这张卡在墓地或者场上表侧表示存在的场合，当作通常怪兽使用。场上表侧表示存在的这张卡可以作当通常召唤使用的再度召唤，这张卡当作效果怪兽使用并得到以下效果。
-- ●选择自己场上表侧表示存在的1只暗属性·4星以下怪兽发动。选择怪兽这个回合可以直接攻击对方玩家。这个效果1回合只能使用1次。
function c57827484.initial_effect(c)
	-- 为这张卡添加二重怪兽属性（墓地和场上表侧表示当作通常怪兽，可再度召唤变成效果怪兽并获得以下效果）
	aux.EnableDualAttribute(c)
	-- ●选择自己场上表侧表示存在的1只暗属性·4星以下怪兽发动。选择怪兽这个回合可以直接攻击对方玩家。这个效果1回合只能使用1次。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(57827484,0))  --"直接攻击"
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(c57827484.condition)
	e1:SetTarget(c57827484.target)
	e1:SetOperation(c57827484.operation)
	-- 【真缺陷/YGO400】本效果为纯粹赋予“这个回合可以直接攻击对方玩家”的战阶临时起动效果，无其他附加效果；第19行 condition 仅校验了 PHASE_MAIN1 而未校验能否进入战斗阶段（Duel.IsAbleToEnterBP()）。据 ocgcore field.cpp:3671-3675，缺少该校验会导致先攻第1回合或玩家受 EFFECT_CANNOT_BP（如跳过/禁止战阶效果）影响时仍能错误发动此效果，应在 condition 中补充 Duel.IsAbleToEnterBP()（或改用 aux.bpcon）
	c:RegisterEffect(e1)
end
-- 发动条件函数：要求这张卡已处于再度召唤状态且当前为主要阶段1（缺陷：未校验 Duel.IsAbleToEnterBP()，无法进入战斗阶段时也会返回 true）
function c57827484.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 【真缺陷/YGO400 根源】检查处于二重再度召唤状态且当前处于主要阶段1；缺少先攻第1回合与 EFFECT_CANNOT_BP 限制校验，应补充 Duel.IsAbleToEnterBP()
	return aux.IsDualState(e) and Duel.GetCurrentPhase()==PHASE_MAIN1
end
-- 筛选可成为对象的怪兽：表侧表示、4星以下、暗属性，且当前不具有直接攻击能力
function c57827484.filter(c)
	return c:IsFaceup() and c:IsLevelBelow(4) and c:IsAttribute(ATTRIBUTE_DARK) and not c:IsHasEffect(EFFECT_DIRECT_ATTACK)
end
-- 取对象与发动检测函数：确认自己怪兽区存在符合条件的暗属性4星以下表侧怪兽，并选择1只作为对象
function c57827484.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and c57827484.filter(chkc) end
	-- 发动可行性检查（chk==0）：确认自己怪兽区存在至少1只符合 filter 条件且可成为对象的怪兽
	if chk==0 then return Duel.IsExistingTarget(c57827484.filter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向己方发送选择提示“请选择表侧表示的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让己方选择自己怪兽区1只符合条件的怪兽作为本效果的对象
	Duel.SelectTarget(tp,c57827484.filter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- 效果处理函数：确认目标怪兽仍表侧表示且与效果有联系时，赋予其直到回合结束时可直接攻击的能力
function c57827484.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本效果发动时选定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) then
		-- 选择怪兽这个回合可以直接攻击对方玩家。（注册 EFFECT_DIRECT_ATTACK，随标准离场/里侧或回合结束重置）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DIRECT_ATTACK)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
	end
end
