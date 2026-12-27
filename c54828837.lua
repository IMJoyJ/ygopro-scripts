--失楽の霹靂
-- 效果：
-- ①：「降雷皇 哈蒙」用自身的方法特殊召唤的场合，也能把自己场上的里侧表示的魔法卡送去墓地。
-- ②：1回合1次，自己场上有「降雷皇 哈蒙」攻击表示存在的场合，可以把对方发动的魔法·陷阱卡的效果无效。那之后，选自己场上1只「降雷皇 哈蒙」变成守备表示。
-- ③：自己场上的表侧表示的「神炎皇 乌利亚」「降雷皇 哈蒙」「幻魔皇 拉比艾尔」的其中任意种从场上离开的场合发动。这个回合，自己受到的全部伤害变成0。
function c54828837.initial_effect(c)
	-- 注册卡名列表，标记本卡文本记载了「神炎皇 乌利亚」「降雷皇 哈蒙」「幻魔皇 拉比艾尔」。
	aux.AddCodeList(c,6007213,32491822,69890967)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：「降雷皇 哈蒙」用自身的方法特殊召唤的场合，也能把自己场上的里侧表示的魔法卡送去墓地。（通过给玩家注册带自身卡号标记的玩家效果供哈蒙脚本检测）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetCode(54828837)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTargetRange(1,0)
	c:RegisterEffect(e2)
	-- ②：1回合1次，自己场上有「降雷皇 哈蒙」攻击表示存在的场合，可以把对方发动的魔法·陷阱卡的效果无效。那之后，选自己场上1只「降雷皇 哈蒙」变成守备表示。（以不入连锁的EFFECT_TYPE_CONTINUOUS方式在连锁处理时适用）
	local e3=Effect.CreateEffect(c)
	-- 【代码规范提示(YGO402/Info)】e3为不入连锁的EFFECT_TYPE_CONTINUOUS效果，在ocgcore中SetCategory仅用于入连锁发动的效果，此处设置CATEGORY_DISABLE+CATEGORY_POSITION属于冗余写法，不影响实际效果结算，可移除。
	e3:SetCategory(CATEGORY_DISABLE+CATEGORY_POSITION)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e3:SetCode(EVENT_CHAIN_SOLVING)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCondition(c54828837.negcon)
	e3:SetOperation(c54828837.negop)
	c:RegisterEffect(e3)
	-- ③：自己场上的表侧表示的「神炎皇 乌利亚」「降雷皇 哈蒙」「幻魔皇 拉比艾尔」的其中任意种从场上离开的场合发动。这个回合，自己受到的全部伤害变成0。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(54828837,1))  --"全部伤害变成0"
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e4:SetCode(EVENT_LEAVE_FIELD)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCondition(c54828837.protcon)
	e4:SetOperation(c54828837.protop)
	c:RegisterEffect(e4)
end
-- 辅助过滤函数：筛选表侧攻击表示的「降雷皇 哈蒙」。
function c54828837.cfilter(c)
	return c:IsFaceup() and c:IsCode(32491822) and c:IsAttackPos()
end
-- 效果②的适用条件函数：确认自己场上有表侧攻击表示的「降雷皇 哈蒙」、对方发动了魔法·陷阱卡的效果、该连锁可被无效且尚未被无效，且本卡本回合尚未适用过此效果。
function c54828837.negcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区是否存在至少1只表侧攻击表示的「降雷皇 哈蒙」。
	return Duel.IsExistingMatchingCard(c54828837.cfilter,tp,LOCATION_MZONE,0,1,nil)
		and rp==1-tp and re:IsActiveType(TYPE_SPELL+TYPE_TRAP)
		-- 检查当前处理中的连锁（ev）能否被无效，且目前未被无效。
		and Duel.IsChainDisablable(ev) and not Duel.IsChainDisabled(ev)
		and e:GetHandler():GetFlagEffect(54828837)<=0
end
-- 效果②的处理函数：询问是否适用，若选择是则显示发动动画，无效对方魔法·陷阱效果后选自己场上1只攻击表示「降雷皇 哈蒙」变为守备表示，并登记本回合已使用标记。
function c54828837.negop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local rc=re:GetHandler()
	-- 询问自己是否选择适用「失乐之霹雳」的②效果。
	if Duel.SelectEffectYesNo(tp,c) then
		-- 向双方播放「失乐之霹雳」不入连锁效果适用的卡片提示动画。
		Duel.Hint(HINT_CARD,0,54828837)
		-- 尝试无效对方当前连锁（ev）的效果，若成功且自己场上仍有表侧攻击表示的「降雷皇 哈蒙」则进入后续表示形式变更处理。
		if Duel.NegateEffect(ev) and Duel.IsExistingMatchingCard(c54828837.cfilter,tp,LOCATION_MZONE,0,1,nil) then
			-- 中断当前效果处理，使后续改变表示形式视为与无效效果不同时处理（遵循卡文“那之后”）。
			Duel.BreakEffect()
			-- 向自己发送选择要改变表示形式怪兽的提示信息。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)  --"请选择要改变表示形式的怪兽"
			-- 让自己在场上选择1只表侧攻击表示的「降雷皇 哈蒙」。
			local g=Duel.SelectMatchingCard(tp,c54828837.cfilter,tp,LOCATION_MZONE,0,1,1,nil)
			-- 播放所选怪兽的广义选中提示动画。
			Duel.HintSelection(g)
			-- 将所选的「降雷皇 哈蒙」变为表侧守备表示。
			Duel.ChangePosition(g:GetFirst(),POS_FACEUP_DEFENSE)
		end
		c:RegisterFlagEffect(54828837,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
	end
end
-- 效果③的离场卡过滤函数：检查卡片此前位于自己场上且为表侧表示，离场前卡名为「神炎皇 乌利亚」「降雷皇 哈蒙」或「幻魔皇 拉比艾尔」之一。
function c54828837.protfilter(c,tp)
	return c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsPreviousPosition(POS_FACEUP) and c:IsPreviousControler(tp)
		and (c:GetPreviousCodeOnField()==32491822 or c:GetPreviousCodeOnField()==6007213 or c:GetPreviousCodeOnField()==69890967)
end
-- 效果③的发动条件函数：检查离场卡片组（eg）中是否存在满足条件的自己场上表侧表示三幻魔怪兽。
function c54828837.protcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c54828837.protfilter,1,nil,tp)
end
-- 效果③的处理函数：给玩家自己注册直到回合结束时受到的全部战斗伤害和效果伤害变为0的效果。
function c54828837.protop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 这个回合，自己受到的全部伤害变成0。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_CHANGE_DAMAGE)
	e1:SetTargetRange(1,0)
	e1:SetValue(0)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 向自己注册直到回合结束时有效、将受到的战斗伤害（EFFECT_CHANGE_DAMAGE）改为0的永续效果。
	Duel.RegisterEffect(e1,tp)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_NO_EFFECT_DAMAGE)
	e2:SetReset(RESET_PHASE+PHASE_END)
	-- 向自己注册直到回合结束时有效、不受效果伤害（EFFECT_NO_EFFECT_DAMAGE）的永续效果。
	Duel.RegisterEffect(e2,tp)
end
